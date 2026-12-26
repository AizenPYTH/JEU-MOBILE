#!/usr/bin/env python3
"""English content of the game, made from the French one.

The French JSON stays the only structure: ids, times, links and rules are never copied by hand.
`scripts/translate/en/<file>.tsv` holds one line per French text: French <TAB> English ("⏎" = new line).
A path at the start (`@messages.m_ines_008.text`) translates one place only, when the same French words need two.

    translate.py list  <file>    texts not translated yet, numbered
    translate.py merge <file> <numbered English>   adds them to the .tsv
    translate.py build           writes Resources/*/en
    translate.py check           fails if a text is missing or a build is out of date
"""
import json, re, sys, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "ScreenshotKit/Sources"
TR = pathlib.Path(__file__).resolve().parent / "translate/en"
SETS = {"CaseLibrary/Resources/Cases": "CaseLibrary/Resources/CasesEn", "CaseLibrary/Resources/Daily": "CaseLibrary/Resources/DailyEn",
        "StoryLibrary/Resources/Story": "StoryLibrary/Resources/StoryEn"}
# Never shown, or the same in every language.
KEEP = set("""id mode at message person from to minimalPath model wallpaper phone email birthday participants photo contact direction
kind point points place_id track takenAt source_kind scene style receivedAt start end createdAt modifiedAt folder fromAddress attachments url
level conversation opens deletesMessage culprit importance suspects refs evidence audio accepts app code deletedAt sharingStoppedAt
alibiEvidence pieces_ref suspect piece phoneStartTime subjectContact proof question revealedBy tone lastContact""".split())
STORY = {"campaign.json", "characters.json", "locations.json", "npcs.json", "chapter_01.json", "chapter_02.json"}
def files():
    for a, b in SETS.items():
        for f in sorted((SRC / a).rglob("*.json")): yield f, SRC / b / f.relative_to(SRC / a)
def shown(path, text, name):
    """Is this string read by the player?"""
    key = path[-1]; up = path[-2] if len(path) > 1 else ""
    if not re.search(r"[A-Za-zÀ-ÿ]", text): return False
    if name in STORY: return key in ("title", "synopsis", "summary", "summaryUnsolved", "note", "name", "provenance", "role", "bio", "label", "text",
                                     "remember", "place", "description", "hint")
    if name == "daily.json": return key not in ("id", "kind", "icon", "type", "answer", "format")
    if key == "from" and up in ("solved", "solvedSilent", "wrong", "timeout"): return True
    if key == "message": return False
    if key == "place" and up in ("points",): return False
    if key == "source": return False
    if key == "pieces": return False
    return key not in KEEP
def walk(o, path, name, fn, ident=""):
    if isinstance(o, dict):
        i = o.get("id", ident)
        return {k: walk(v, path + [k], name, fn, i) for k, v in o.items()}
    if isinstance(o, list): return [walk(v, path, name, fn, ident) for v in o]
    if isinstance(o, str) and shown(path, o, name): return fn(o, f"@{ident}.{path[-1]}")
    return o
def table(name):
    f = TR / (name + ".tsv"); t = {}
    if f.exists():
        for l in f.read_text(encoding="utf-8").splitlines():
            if "\t" in l: a, b = l.split("\t", 1); t[a.replace("⏎", "\n")] = b.replace("⏎", "\n")
    return t
def key(f): return f.name
def missing(f):
    t = table(key(f)); seen = {}; 
    walk(json.loads(f.read_text(encoding="utf-8")), [], f.name, lambda s, p: seen.setdefault(s, p) and s if s not in t and p not in t else s)
    return list(seen)
def recorded(o):
    """The English recordings: how long each one is, and one take where French needs three (le premier, la première…)."""
    if isinstance(o, list): return [recorded(v) for v in o]
    if not isinstance(o, dict): return o
    o = {k: recorded(v) for k, v in o.items()}
    if "seconds" in o and o.get("audio") in SECONDS: o["seconds"] = SECONDS[o["audio"]]
    if isinstance(o.get("voice"), str): o["voice"] = o["voice"].replace("_{g:m|f|n}", "")
    return o
SECONDS = json.loads((TR / "voices.json").read_text(encoding="utf-8"))
def translated(f):
    t = table(key(f)); return recorded(walk(json.loads(f.read_text(encoding="utf-8")), [], f.name, lambda s, p: t.get(p + "\n" + s, t.get(p, t.get(s, s)))))
def dump(d): return json.dumps(d, ensure_ascii=False, indent=1) + "\n"
if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "list":
        f = next(f for f, _ in files() if f.stem == sys.argv[2])
        todo = {s: i for i, s in enumerate(missing(f))}; done = set()
        def show(o, where="", who=""):
            """Every text once, under the place where it first appears, with who writes it."""
            if isinstance(o, dict):
                who = o.get("from", who) if isinstance(o.get("from"), str) else who
                if "id" in o and ("messages" in o or "statements" in o): print("#", o["id"], ",".join(o.get("participants", [])))
                for k, v in o.items(): show(v, k, who)
            elif isinstance(o, list):
                for v in o: show(v, where, who)
            elif isinstance(o, str) and o in todo and o not in done:
                done.add(o); tag = who if where == "text" else where
                print(f"{todo[o]}|{o}".replace("\n", "⏎") + (f"   «{tag}»" if tag else ""))
        show(json.loads(f.read_text(encoding="utf-8")))
    elif cmd == "merge":
        f = next(f for f, _ in files() if f.stem == sys.argv[2]); m = missing(f); TR.mkdir(parents=True, exist_ok=True); got = {}
        for l in open(sys.argv[3], encoding="utf-8"):
            l = l.rstrip("\n")
            if re.match(r"\d+\|", l): a, b = l.split("|", 1); got[int(a)] = b
        assert max(got) < len(m), "number out of range"
        with open(TR / (key(f) + ".tsv"), "a", encoding="utf-8") as o:
            for i, s in enumerate(m): 
                if i in got: o.write(s.replace("\n", "⏎") + "\t" + got[i] + "\n")
        print(f.stem, "added", len(got), "left", len(missing(f)))
        # what must not move between the two languages
        for i, s in enumerate(m):
            if i not in got: continue
            if s.count("\n") != got[i].count("⏎"): print("lines", i, s[:50])
            nums = lambda x: sorted(re.findall(r"\d+", x))
            if nums(s) != nums(got[i]): print("numbers", i, nums(s), nums(got[i]), s[:60])
    else:
        bad = []
        for f, out in files():
            m = missing(f); bad += [f"{f.name}: {len(m)} texts to translate, first: {m[0][:60]!r}"] if m else []
            new = dump(translated(f))
            if cmd == "build": out.parent.mkdir(parents=True, exist_ok=True); out.write_text(new, encoding="utf-8")
            elif not out.exists() or out.read_text(encoding="utf-8") != new: bad.append(f"{out.name}: run translate.py build")
        print("\n".join(bad) or "ok"); sys.exit(bool(bad) and cmd == "check")
