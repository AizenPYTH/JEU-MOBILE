#!/usr/bin/env python3
"""The App Store page of HIDEOUT, filled from docs/appstore/fiche.json of the game's own repository.

The logs are public: only states and yes/no are printed, never a contact detail.

  fiche.py etat <app>                         reads only
  fiche.py nom <app> <folder>                 names only: Apple says at once when one is taken
  fiche.py textes <app> <folder>              names, texts, links, categories, age answers, notes, content rights
  fiche.py pays <app> <folder>                free, in the countries of fiche.json
  fiche.py captures <app> <folder>            replaces the pictures of each language
  fiche.py contact <app> <other-app>          review contact taken from another app of the same account, never shown
  fiche.py build <app> <folder> <number>      waits for the build, then attaches it
  fiche.py soumettre <app> <folder> <number>  sends the version to Apple's review, with that build and no other
  fiche.py retirer <app>                      takes it back before Apple starts
"""
import hashlib
import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

import asc

EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY"}
DISPLAY = "APP_IPHONE_67"
DISPLAY_IPAD = "APP_IPAD_PRO_3GEN_129"
problems: list[str] = []


def call(method: str, path: str, body: dict | None = None) -> dict:
    request = urllib.request.Request(f"https://api.appstoreconnect.apple.com/{path}", method=method,
                                     data=json.dumps(body).encode() if body else None,
                                     headers={"Authorization": f"Bearer {asc.token()}", "Content-Type": "application/json"})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                raw = response.read()
                return json.loads(raw) if raw else {}
        except urllib.error.HTTPError as error:
            text = error.read().decode(errors="replace")
            if error.code >= 500 and method == "GET" and attempt < 3:
                time.sleep(5)
                continue
            try:
                def one(e: dict) -> str:
                    more = [x for l in ((e.get("meta") or {}).get("associatedErrors") or {}).values() for x in l]
                    return " ".join([e.get("detail") or e.get("title", "")] + [one(x) for x in more])
                text = "; ".join(one(e) for e in json.loads(text)["errors"])
            except (ValueError, KeyError):
                text = text[:300]
            return {"error": f"{error.code} {text}"}
    return {"error": "no answer"}


def must(answer: dict, what: str) -> dict:
    if "error" in answer:
        asc.fail(f"{what}: {answer['error']}")
    return answer


def say(what: str, answer: dict) -> dict:
    print(f"{what}:", answer.get("error", "ok"), flush=True)
    if "error" in answer:
        problems.append(what)
    return answer


def patch(what: str, kind: str, id_: str, attributes: dict | None = None, relationships: dict | None = None) -> dict:
    data: dict = {"type": kind, "id": id_}
    if attributes:
        data["attributes"] = attributes
    if relationships:
        data["relationships"] = relationships
    return say(what, call("PATCH", f"v1/{kind}/{id_}", {"data": data}))


def state(v: dict) -> str:
    return v["attributes"].get("appVersionState") or v["attributes"].get("appStoreState") or v["attributes"].get("state") or ""


def version(app: str) -> dict:
    found = must(call("GET", f"v1/apps/{app}/appStoreVersions?filter[platform]=IOS&limit=10"), "versions")["data"]
    good = [v for v in found if state(v) in EDITABLE]
    if not good:
        asc.fail(f"No version can be edited: {[(v['attributes']['versionString'], state(v)) for v in found]}")
    return good[0]


def info(app: str) -> dict:
    found = must(call("GET", f"v1/apps/{app}/appInfos"), "app info")["data"]
    return next((i for i in found if state(i) in EDITABLE), None) or asc.fail("No app information can be edited.")


def sheet(folder: str) -> dict:
    text = (Path(folder) / "fiche.json").read_text(encoding="utf-8")
    return json.loads(text.replace("{{SITE}}", os.environ.get("SITE", "").rstrip("/")))


def upsert(what: str, kind: str, parent: tuple[str, str, str], locale: str, attributes: dict) -> dict:
    name, parent_kind, parent_id = parent
    there = must(call("GET", f"v1/{parent_kind}/{parent_id}/{kind}?limit=50"), what)["data"]
    match = [x for x in there if x["attributes"]["locale"] == locale]
    if match:
        return patch(f"[{locale}] {what}", kind, match[0]["id"], attributes)
    return say(f"[{locale}] {what} (new)", call("POST", f"v1/{kind}", {"data": {"type": kind, "attributes": {"locale": locale} | attributes,
               "relationships": {name: {"data": {"type": parent_kind, "id": parent_id}}}}}))


def nom(app: str, folder: str) -> None:
    i = info(app)
    for locale, t in sheet(folder)["langues"].items():
        upsert("name", "appInfoLocalizations", ("appInfo", "appInfos", i["id"]), locale, {"name": t["name"]})


def textes(app: str, folder: str) -> None:
    f, v, i = sheet(folder), version(app), info(app)
    for t in f["langues"].values():   # Apple opens these links during review
        for k in ("privacyPolicyUrl", "supportUrl"):
            with urllib.request.urlopen(t[k], timeout=20) as page:
                if "Hide &amp; Sauce" not in page.read().decode("utf-8"):
                    asc.fail("Not the right page: " + k)
                print(k, page.status)
    patch("version, copyright, release", "appStoreVersions", v["id"],
          {"versionString": f["version"], "copyright": f["copyright"], "releaseType": f["sortie"]})
    for locale, t in f["langues"].items():
        upsert("name, subtitle, privacy link", "appInfoLocalizations", ("appInfo", "appInfos", i["id"]), locale,
               {k: t[k] for k in ("name", "subtitle", "privacyPolicyUrl")})
        upsert("texts", "appStoreVersionLocalizations", ("appStoreVersion", "appStoreVersions", v["id"]), locale,
               {k: t[k] for k in ("description", "keywords", "promotionalText", "supportUrl")})
    patch("categories", "appInfos", i["id"], relationships={k: {"data": {"type": "appCategories", "id": x}} for k, x in f["categories"].items()})
    age = must(call("GET", f"v1/appInfos/{i['id']}/ageRatingDeclaration"), "age")["data"]
    missing = [k for k in age["attributes"] if k not in f["age"]]
    print("age questions without an answer in the sheet:", missing)
    patch("age answers", "ageRatingDeclarations", age["id"], {k: x for k, x in f["age"].items() if k in age["attributes"]})
    patch("content rights", "apps", app, {"contentRightsDeclaration": f["droits"]})
    review = call("GET", f"v1/appStoreVersions/{v['id']}/appStoreReviewDetail").get("data")
    notes = {"notes": f["notes"], "demoAccountRequired": False}
    if review:
        patch("review notes", "appStoreReviewDetails", review["id"], notes)
    else:
        say("review notes", call("POST", "v1/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails", "attributes": notes,
            "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": v["id"]}}}}}))


def contact(app: str, other: str) -> None:
    keys, found = ("contactFirstName", "contactLastName", "contactPhone", "contactEmail"), None
    for v in must(call("GET", f"v1/apps/{other}/appStoreVersions?limit=10"), "other app")["data"]:
        r = call("GET", f"v1/appStoreVersions/{v['id']}/appStoreReviewDetail").get("data")
        if r and all(r["attributes"].get(k) for k in keys):
            found = {k: r["attributes"][k] for k in keys}
            break
    if not found:
        asc.fail("The other app has no complete contact.")
    v = version(app)
    review = call("GET", f"v1/appStoreVersions/{v['id']}/appStoreReviewDetail").get("data")
    answer = call("PATCH", f"v1/appStoreReviewDetails/{review['id']}", {"data": {"type": "appStoreReviewDetails", "id": review["id"], "attributes": found}}) if review else {"error": "write the texts first"}
    print("review contact:", "refused (reason hidden, it could quote the contact)" if "error" in answer else "ok")
    if "error" in answer:
        problems.append("contact")


def pays(app: str, folder: str) -> None:
    f = sheet(folder)
    base, closed = f["pays"]["base"], set(f["pays"]["sauf"])  # open everywhere but there
    points = must(call("GET", f"v1/apps/{app}/appPricePoints?filter[territory]={base}&limit=10"), "price points")["data"]
    free = next((p["id"] for p in points if float(p["attributes"]["customerPrice"]) == 0), None) or asc.fail("No free price.")
    say("free", call("POST", "v1/appPriceSchedules", {"data": {"type": "appPriceSchedules", "relationships": {
        "app": {"data": {"type": "apps", "id": app}}, "baseTerritory": {"data": {"type": "territories", "id": base}},
        "manualPrices": {"data": [{"type": "appPrices", "id": "${p}"}]}}},
        "included": [{"type": "appPrices", "id": "${p}", "attributes": {"startDate": None},
                      "relationships": {"appPricePoint": {"data": {"type": "appPricePoints", "id": free}}}}]}))
    there = call("GET", f"v1/apps/{app}/appAvailabilityV2")
    if "error" in there:
        lands = [t["id"] for t in must(call("GET", "v1/territories?limit=200"), "countries")["data"]]
        say("countries", call("POST", "v2/appAvailabilities", {"data": {"type": "appAvailabilities", "attributes": {"availableInNewTerritories": False},
            "relationships": {"app": {"data": {"type": "apps", "id": app}},
                              "territoryAvailabilities": {"data": [{"type": "territoryAvailabilities", "id": "${" + t + "}"} for t in lands]}}},
            "included": [{"type": "territoryAvailabilities", "id": "${" + t + "}", "attributes": {"available": t not in closed},
                          "relationships": {"territory": {"data": {"type": "territories", "id": t}}}} for t in lands]}))
    else:
        rows = must(call("GET", f"v2/appAvailabilities/{there['data']['id']}/territoryAvailabilities?include=territory&limit=200"), "countries")["data"]
        names = {t["relationships"]["territory"]["data"]["id"] for t in rows}
        if closed - names:
            asc.fail(f"Unknown countries: {sorted(closed - names)}")
        for t in rows:
            land = t["relationships"]["territory"]["data"]["id"]
            if bool(t["attributes"].get("available")) != (land not in closed):
                patch(f"country {land}", "territoryAvailabilities", t["id"], {"available": land not in closed})
        print(len(names), "countries,", len(names) - len(closed), "open")


def captures(app: str, folder: str) -> None:
    v = version(app)
    for loc in must(call("GET", f"v1/appStoreVersions/{v['id']}/appStoreVersionLocalizations"), "languages")["data"]:
        base = Path(folder) / "captures" / loc["attributes"]["locale"]
        for display, place in ((DISPLAY, base), (DISPLAY_IPAD, base / "ipad")):
            files = sorted(place.glob("*.jpg")) + sorted(place.glob("*.png")) if place.is_dir() else []
            print(loc["attributes"]["locale"], display, len(files), "pictures")
            if not files:
                continue
            for s in must(call("GET", f"v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets"), "sets")["data"]:
                if s["attributes"]["screenshotDisplayType"] == display:
                    must(call("DELETE", f"v1/appScreenshotSets/{s['id']}"), "old pictures")
            sid = must(call("POST", "v1/appScreenshotSets", {"data": {"type": "appScreenshotSets", "attributes": {"screenshotDisplayType": display},
                       "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": loc["id"]}}}}}), "set")["data"]["id"]
            sent = []
            for file in files:
                data = file.read_bytes()
                shot = must(call("POST", "v1/appScreenshots", {"data": {"type": "appScreenshots", "attributes": {"fileName": file.name, "fileSize": len(data)},
                            "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": sid}}}}}), file.name)["data"]
                for op in shot["attributes"]["uploadOperations"]:
                    urllib.request.urlopen(urllib.request.Request(op["url"], data=data[op["offset"]:op["offset"] + op["length"]], method=op["method"],
                                           headers={h["name"]: h["value"] for h in op["requestHeaders"]}), timeout=120).read()
                must(call("PATCH", f"v1/appScreenshots/{shot['id']}", {"data": {"type": "appScreenshots", "id": shot["id"],
                     "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}}), file.name)
                sent.append((file.name, shot["id"]))
            for name, id_ in sent:
                for _ in range(45):
                    got = must(call("GET", f"v1/appScreenshots/{id_}"), name)["data"]["attributes"]["assetDeliveryState"]
                    if got["state"] in ("COMPLETE", "FAILED"):
                        break
                    time.sleep(4)
                print("  ", name, got["state"], got.get("errors") or "", flush=True)
                if got["state"] != "COMPLETE":
                    problems.append(name)


def build(app: str, folder: str, number: str) -> None:
    v, limit = version(app), time.time() + 45 * 60
    while True:
        found = must(call("GET", f"v1/builds?filter[app]={app}&filter[version]={number}"), "builds")["data"]
        now = found[0]["attributes"]["processingState"] if found else "not listed yet"
        print("Build", number, now, flush=True)
        if now == "VALID":
            break
        if now in ("FAILED", "INVALID") or time.time() > limit:
            asc.fail(f"Build {number}: {now}")
        time.sleep(30)
    must(call("PATCH", f"v1/appStoreVersions/{v['id']}/relationships/build", {"data": {"type": "builds", "id": found[0]["id"]}}), "attach")
    print("Attached to", v["attributes"]["versionString"])


def soumettre(app: str, folder: str, number: str) -> None:
    v = version(app)
    chosen = (call("GET", f"v1/appStoreVersions/{v['id']}/build").get("data") or {}).get("attributes", {}).get("version")
    if chosen != number or v["attributes"]["versionString"] != sheet(folder)["version"]:
        asc.fail(f"On the page: version {v['attributes']['versionString']}, build {chosen}. Nothing submitted.")
    before = must(call("GET", f"v1/reviewSubmissions?filter[app]={app}&filter[platform]=IOS&limit=10"), "submissions")["data"]
    draft = next((x for x in before if x["attributes"].get("state") == "READY_FOR_REVIEW"), None)
    sid = draft["id"] if draft else must(call("POST", "v1/reviewSubmissions", {"data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
          "relationships": {"app": {"data": {"type": "apps", "id": app}}}}}), "submission")["data"]["id"]
    if not call("GET", f"v1/reviewSubmissions/{sid}/items").get("data"):
        must(call("POST", "v1/reviewSubmissionItems", {"data": {"type": "reviewSubmissionItems", "relationships": {
             "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sid}},
             "appStoreVersion": {"data": {"type": "appStoreVersions", "id": v["id"]}}}}}), "Not ready for review")
    sent = must(call("PATCH", f"v1/reviewSubmissions/{sid}", {"data": {"type": "reviewSubmissions", "id": sid, "attributes": {"submitted": True}}}), "Not submitted")
    print("Submitted:", number, sent["data"]["attributes"].get("state"), sent["data"]["attributes"].get("submittedDate"))


def retirer(app: str) -> None:
    for x in must(call("GET", f"v1/reviewSubmissions?filter[app]={app}&filter[platform]=IOS&limit=10"), "submissions")["data"]:
        if x["attributes"].get("state") in ("WAITING_FOR_REVIEW", "UNRESOLVED_ISSUES"):
            patch("taken back", "reviewSubmissions", x["id"], {"canceled": True})


def etat(app: str) -> None:
    a = must(call("GET", f"v1/apps/{app}"), "app")["data"]["attributes"]
    print("App:", a["name"], "|", a["bundleId"], "|", a["primaryLocale"], "| content rights", a.get("contentRightsDeclaration"))
    for v in must(call("GET", f"v1/apps/{app}/appStoreVersions?limit=5"), "versions")["data"]:
        x = v["attributes"]
        print("Version", x["versionString"], state(v), "| release", x.get("releaseType"), "|", x.get("copyright"), "| build", (call("GET", f"v1/appStoreVersions/{v['id']}/build").get("data") or {}).get("attributes", {}).get("version"))
        for loc in call("GET", f"v1/appStoreVersions/{v['id']}/appStoreVersionLocalizations").get("data", []):
            n = sum(len(s["relationships"]["appScreenshots"].get("data", [])) for s in call("GET", f"v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets?include=appScreenshots").get("data", []))
            print("  ", loc["attributes"]["locale"], {k: len(loc["attributes"].get(k) or "") for k in ("description", "keywords", "promotionalText", "supportUrl")}, "pictures", n)
        r = call("GET", f"v1/appStoreVersions/{v['id']}/appStoreReviewDetail").get("data")
        print("   review details:", {k: bool(y) for k, y in r["attributes"].items()} if r else "none")
    for i in call("GET", f"v1/apps/{app}/appInfos").get("data", []):
        print("Info", state(i), "| age", i["attributes"].get("appStoreAgeRating"), "|", [(call("GET", f"v1/appInfos/{i['id']}/{k}").get("data") or {}).get("id") for k in ("primaryCategory", "primarySubcategoryOne", "primarySubcategoryTwo")])
        for loc in call("GET", f"v1/appInfos/{i['id']}/appInfoLocalizations").get("data", []):
            x = loc["attributes"]
            print("  ", x["locale"], "|", x.get("name"), "|", x.get("subtitle"), "| privacy link", bool(x.get("privacyPolicyUrl")))
        age = call("GET", f"v1/appInfos/{i['id']}/ageRatingDeclaration").get("data")
        if age:
            print("   age:", age["attributes"])
    price = call("GET", f"v1/apps/{app}/appPriceSchedule")
    print("Price:", price.get("error", "set"))
    where = call("GET", f"v1/apps/{app}/appAvailabilityV2")
    if "error" in where:
        print("Countries:", where["error"])
    else:
        lands = call("GET", f"v2/appAvailabilities/{where['data']['id']}/territoryAvailabilities?include=territory&limit=200").get("data", [])
        print("Countries open:", [(t["relationships"]["territory"]["data"]["id"], t["attributes"].get("contentStatuses")) for t in lands if t["attributes"].get("available")])
    print("Submissions:", [x["attributes"].get("state") for x in call("GET", f"v1/reviewSubmissions?filter[app]={app}&limit=10").get("data", [])])
    for b in call("GET", f"v1/builds?filter[app]={app}&sort=-uploadedDate&limit=4").get("data", []):
        print("Build", b["attributes"]["version"], b["attributes"]["processingState"], b["attributes"]["uploadedDate"])


if __name__ == "__main__":
    {f.__name__: f for f in (etat, nom, textes, pays, captures, contact, build, soumettre, retirer)}[sys.argv[1]](*sys.argv[2:])
    if problems:
        asc.fail("Refused by Apple: " + ", ".join(problems))
