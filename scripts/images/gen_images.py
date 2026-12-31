#!/usr/bin/env python3
"""Photos and portraits of the cases, made with OpenAI's image API.

  python3 scripts/images/gen_images.py --case case_001 --dry-run   # list and cost, nothing sent
  python3 scripts/images/gen_images.py --case case_001             # makes the missing pictures
  python3 scripts/images/gen_images.py --only p_parking --force    # another take (3 at most)
  python3 scripts/images/gen_images.py --case case_001 --sheet     # contact sheet, side by side
  python3 scripts/images/gen_images.py --case case_001 --install   # light copies into the app

Reads scripts/images/images.json (case, id, kind, prompt, format, take kept). Raw takes go to
scripts/images/out/ (not committed). What every take really cost is kept in costs.json; the script
stops before the budget is passed (and at the warning level first, unless --past-warning).
« ref » : a picture of the same case shown to the model, so that an object stays the same from one
photo to the next. « made_by » : finished by another script from a « base » picture. The key comes from OPENAI_API_KEY and is never printed or written.
"""
import argparse, base64, json, os, sys, threading, time, urllib.error, urllib.request, uuid
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE / "out"
LIST = HERE / "images.json"
COSTS = HERE / "costs.json"
ART = HERE.parents[1] / "ScreenshotKit/Sources/ScreenshotUI/Resources/Art.xcassets"
MAX_TAKES = 3
SIZES = {"portrait": "1152x1536", "landscape": "1536x1152", "id": "1024x1280"}
# Dollars per million tokens. The text price is an upper bound (it weighs less than 2 % of a picture).
PRICE_IMAGE, PRICE_TEXT = 30.0, 8.0
# Image tokens of a 1024 x 1024 picture, rounded up from real calls; only used for the estimate.
ESTIMATE = {"low": 300, "medium": 700, "high": 2800}
lock = threading.Lock()
# The account may ask for 20 pictures a minute: one start every PACE seconds keeps under it.
PACE = 3.6
next_start = 0.0


def wait_turn():
    global next_start
    with lock:
        start = max(time.monotonic(), next_start)
        next_start = start + PACE
    time.sleep(max(0, start - time.monotonic()))


def load(path, default=None):
    return json.loads(path.read_text()) if path.exists() else default


def dump(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def takes(entry):
    return sorted(OUT.glob(f"{entry['case']}_{entry['id']}_take*.png"))


def kept(entry):
    found = takes(entry)
    if entry.get("take"):
        found = [p for p in found if p.stem.endswith(f"_take{entry['take']}")]
    return found[-1] if found else None


def estimate(entry, settings):
    w, h = map(int, SIZES[entry["format"]].split("x"))
    return ESTIMATE[settings["quality"]] * w * h / (1024 * 1024) * PRICE_IMAGE / 1e6 + 0.002


def multipart(fields, image):
    edge = uuid.uuid4().hex
    body = b"".join(f'--{edge}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode() for k, v in fields.items())
    body += f'--{edge}\r\nContent-Disposition: form-data; name="image"; filename="ref.png"\r\nContent-Type: image/png\r\n\r\n'.encode()
    return body + image + f"\r\n--{edge}--\r\n".encode(), "multipart/form-data; boundary=" + edge


def generate(entry, settings, take, reference=None):
    style = [settings["style_" + entry["kind"]]]
    if entry["kind"] == "photo" and entry["source"] == "camera":
        style.append(settings["case_style"].get(entry["case"], ""))
    prompt = " ".join(style + [entry["prompt"], settings["avoid"]])
    body = {"model": settings["model"], "prompt": prompt, "n": 1, "size": SIZES[entry["format"]],
            "quality": settings["quality"], "output_format": "png"}
    route, data, kind = "generations", json.dumps(body).encode(), "application/json"
    if reference:
        route = "edits"
        data, kind = multipart(body, reference.read_bytes())
    request = urllib.request.Request("https://api.openai.com/v1/images/" + route, data,
                                     {"Authorization": "Bearer " + os.environ["OPENAI_API_KEY"], "Content-Type": kind})
    for attempt in range(4):
        wait_turn()
        try:
            answer = json.load(urllib.request.urlopen(request, timeout=300))
            break
        except urllib.error.HTTPError as error:
            message = error.read().decode(errors="replace")
            if "rate_limit_exceeded" not in message or attempt == 3:
                raise RuntimeError(f"HTTP {error.code} : {message}")
            time.sleep(20)
    use = answer["usage"]
    cost = (use["output_tokens"] * PRICE_IMAGE + use["input_tokens"] * PRICE_TEXT) / 1e6
    (OUT / f"{entry['case']}_{entry['id']}_take{take}.png").write_bytes(base64.b64decode(answer["data"][0]["b64_json"]))
    with lock:
        ledger = load(COSTS)
        ledger["calls"].append({"case": entry["case"], "id": entry["id"], "take": take, "model": answer.get("model", settings["model"]),
                                "output_tokens": use["output_tokens"], "input_tokens": use["input_tokens"], "usd": round(cost, 5)})
        ledger["total_usd"] = round(sum(c["usd"] for c in ledger["calls"]), 5)
        dump(COSTS, ledger)
    print(f"✓ {entry['id']} prise {take} : {cost:.4f} $")


def sheet(entries, target):
    from PIL import Image, ImageDraw
    cell, pad, columns = 460, 12, 4
    rows = (len(entries) + columns - 1) // columns
    page = Image.new("RGB", (columns * (cell + pad) + pad, rows * (cell + 34 + pad) + pad), "#1a140f")
    draw = ImageDraw.Draw(page)
    for i, entry in enumerate(entries):
        x, y = pad + i % columns * (cell + pad), pad + i // columns * (cell + 34 + pad)
        path = kept(entry)
        if path:
            image = Image.open(path).convert("RGB")
            image.thumbnail((cell, cell))
            page.paste(image, (x + (cell - image.width) // 2, y + (cell - image.height) // 2))
        draw.text((x + 4, y + cell + 6), entry["id"] + (f"  ({path.stem.rsplit('_', 1)[1]})" if path else "  (absente)"), fill="#efebe3", font_size=18)
    page.save(target, quality=88)
    print(target)


def imageset(group, name, image, quality):
    folder = ART / group / f"{name}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    image.save(folder / f"{name}.jpg", quality=quality, optimize=True, progressive=True)
    dump(folder / "Contents.json", {"images": [{"filename": f"{name}.jpg", "idiom": "universal"}], "info": {"author": "xcode", "version": 1}})
    dump(ART / group / "Contents.json", {"info": {"author": "xcode", "version": 1}})
    return (folder / f"{name}.jpg").stat().st_size


def install(entries):
    from PIL import Image
    total = 0
    for entry in entries:
        if entry.get("base"):
            continue
        path = kept(entry)
        if not path:
            sys.exit(f"{entry['id']} : aucune image à installer")
        image = Image.open(path).convert("RGB")
        number = entry["number"]
        if entry["kind"] == "photo":
            image.thumbnail((1200, 1200), Image.LANCZOS)
            total += imageset("Photos", f"photo_{number}_{entry['id']}", image, 74)
        elif entry["case"] == "search":
            total += imageset("Search", f"search_{entry['id']}", image.resize((400, 500), Image.LANCZOS), 78)
        elif entry["case"] == "subject":  # what the case is about, when it is not a person
            total += imageset("Subjects", f"subject_{entry['id']}", image.resize((480, 600), Image.LANCZOS), 80)
        elif entry["case"] == "players":
            total += imageset("Players", entry["id"], image.resize((480, 600), Image.LANCZOS), 82)
        else:
            who = entry["id"].removeprefix("portrait_")
            total += imageset("Portraits", f"portrait_{number}_{who}", image.resize((480, 600), Image.LANCZOS), 80)
            x, y, side = entry["face"]
            total += imageset("Avatars", f"avatar_{number}_{who}", image.crop((x, y, x + side, y + side)).resize((256, 256), Image.LANCZOS), 80)
    print(f"{len(entries)} images installées, {total / 1024:.0f} Ko")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--case")
    parser.add_argument("--only", nargs="*")
    for flag in ("dry-run", "force", "sheet", "install", "past-warning"):
        parser.add_argument("--" + flag, action="store_true")
    args = parser.parse_args()
    data = load(LIST)
    settings = data["settings"]
    entries = [e for e in data["images"] if (not args.case or e["case"] == args.case) and (not args.only or e["id"] in args.only)]
    cases = HERE.parents[1] / "ScreenshotKit/Sources/CaseLibrary/Resources/Cases"
    photos = {(c, p["id"]): p for c in {e["case"] for e in entries} - {"players", "search", "subject"} for d in load(cases / f"{c}.json")["devices"] for p in d["photos"]}
    for entry in entries:
        entry["source"] = photos.get((entry["case"], entry["id"]), {}).get("source", "camera")
    OUT.mkdir(exist_ok=True)
    if args.sheet:
        return sheet(entries, OUT / f"sheet_{args.case or 'all'}.jpg")
    if args.install:
        return install(entries)

    jobs = []
    for entry in entries:
        if entry.get("made_by"):
            continue
        done = len(takes(entry))
        if done and not args.force:
            print(f"= {entry['id']} existe déjà (--force pour une autre prise)")
        elif done >= MAX_TAKES:
            print(f"! {entry['id']} : {MAX_TAKES} prises déjà faites, arrêt")
        else:
            jobs.append((entry, done + 1))
    ledger = load(COSTS, {"budget_usd": settings["budget_usd"], "total_usd": 0, "calls": []})
    dump(COSTS, ledger)
    expected = sum(estimate(e, settings) for e, _ in jobs)
    print(f"À faire : {len(jobs)} image(s), coût estimé au plus {expected:.2f} $ · déjà dépensé {ledger['total_usd']:.2f} $ sur {settings['budget_usd']} $")
    if ledger["total_usd"] + expected > settings["budget_usd"]:
        sys.exit("Arrêt : le budget serait dépassé.")
    if ledger["total_usd"] + expected > settings["warn_usd"] and not args.past_warning:
        sys.exit("Arrêt : le seuil d'alerte serait dépassé (--past-warning avec l'accord du porteur de projet).")
    if args.dry_run or not jobs:
        return
    if not os.environ.get("OPENAI_API_KEY"):
        sys.exit("OPENAI_API_KEY n'est pas définie.")
    failed = []
    # The pictures shown as a reference to others are made first.
    for wave in ([j for j in jobs if not j[0].get("ref")], [j for j in jobs if j[0].get("ref")]):
        with ThreadPoolExecutor(8) as pool:
            started = []
            for entry, take in wave:
                other = next((e for e in data["images"] if e["case"] == entry["case"] and e["id"] == entry.get("ref")), None)
                started.append((entry, pool.submit(generate, entry, settings, take, kept(other) if other else None)))
            for entry, future in started:
                try:
                    future.result()
                except Exception as error:
                    failed.append(entry["id"])
                    print(f"✗ {entry['id']} : {error}")
    print(f"Total dépensé : {load(COSTS)['total_usd']:.3f} $")
    if failed:
        sys.exit("Échec : " + ", ".join(failed))


if __name__ == "__main__":
    main()
