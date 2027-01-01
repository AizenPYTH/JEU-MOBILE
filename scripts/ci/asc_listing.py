#!/usr/bin/env python3
"""The App Store listing: reads what is filled in, chooses the build, and puts the screenshots of docs/appstore/screenshots.

Same credentials as asc.py. The logs are public: only states and yes/no are printed, never a
contact detail. Only « submit » sends a version to Apple's review, when the developer has asked for it.

  asc_listing.py status <app-id>
  asc_listing.py screenshots <app-id> <locale> <folder> [replace]   (without « replace », does nothing when the listing already has some)
  asc_listing.py fill <app-id> <locale> <APP_STORE_METADATA.md>   (name, texts, categories, age answers)
  asc_listing.py create <app-id>   (opens this branch's version on the listing, when the last one is on sale)
  asc_listing.py page <app-id> <locale> <document>   (adds or updates the page of another language)
  asc_listing.py version <app-id>   (the version being prepared takes this branch's number, before its first release)
  asc_listing.py manual <app-id>   (the approved version waits for the developer's release)
  asc_listing.py automatic <app-id>   (the approved version goes on sale by itself)
  asc_listing.py submit <app-id> <build-number>   (this branch's version, with that build and no other, goes to review)
  asc_listing.py withdraw <app-id>   (takes the version back from Apple's review, before its answer)
  asc_listing.py testflight <app-id> <build-number> <document>   (« what to test » of a build, and who can install it)
  asc_listing.py build <app-id> <build-number> <minutes>   (waits for Apple's processing, then chooses it)
"""
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

import asc

EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY"}
DISPLAY = "APP_IPHONE_67"  # the 6.9-inch pictures (1320 x 2868) go in this set


def call(method: str, path: str, body: dict | None = None):
    request = urllib.request.Request(f"https://api.appstoreconnect.apple.com/{path}", method=method,
                                     data=json.dumps(body).encode() if body else None,
                                     headers={"Authorization": f"Bearer {asc.token()}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            raw = response.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as error:
        details = error.read().decode(errors="replace")
        try:
            details = "; ".join(e.get("detail", e.get("title", "")) for e in json.loads(details)["errors"])
        except (ValueError, KeyError):
            details = details[:300]
        return {"error": f"{error.code} {details}"}


def version_of(app: str, reading: bool = False) -> dict:
    found = call("GET", f"v1/apps/{app}/appStoreVersions?filter[platform]=IOS&limit=10")
    if "error" in found:
        asc.fail(found["error"])
    for v in found["data"]:
        a = v["attributes"]
        print(f"Version {a['versionString']}: {a.get('appStoreState')} / {a.get('appVersionState')}, release {a.get('releaseType')}, copyright {a.get('copyright')}")
    editable = [v for v in found["data"] if a_state(v) in EDITABLE]
    if not editable:
        if reading and found["data"]:
            return found["data"][0]
        asc.fail("No version of the app can be edited.")
    return editable[0]


def a_state(version: dict) -> str:
    return version["attributes"].get("appVersionState") or version["attributes"].get("appStoreState") or ""


def filled(attributes: dict, keys: list[str]) -> str:
    return ", ".join(f"{k}: {len(attributes[k]) if attributes.get(k) else 'EMPTY'}" for k in keys)


def status(app: str) -> None:
    info = call("GET", f"v1/apps/{app}")["data"]["attributes"]
    print("App:", info["name"], "| primary language", info["primaryLocale"], "| content rights", info.get("contentRightsDeclaration"))
    version = version_of(app, reading=True)
    vid = version["id"]
    for loc in call("GET", f"v1/appStoreVersions/{vid}/appStoreVersionLocalizations")["data"]:
        print(f"[{loc['attributes']['locale']}]", filled(loc["attributes"], ["description", "keywords", "promotionalText", "supportUrl", "marketingUrl", "whatsNew"]))
        for s in call("GET", f"v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets?include=appScreenshots")["data"]:
            print("   screenshots", s["attributes"]["screenshotDisplayType"], len(s["relationships"]["appScreenshots"].get("data", [])))
    build = call("GET", f"v1/appStoreVersions/{vid}/build")
    print("Build chosen:", (build.get("data") or {}).get("attributes", {}).get("version", "NONE"))
    review = call("GET", f"v1/appStoreVersions/{vid}/appStoreReviewDetail").get("data")
    print("Review details:", {k: bool(v) for k, v in review["attributes"].items()} if review else "NONE")
    for i in call("GET", f"v1/apps/{app}/appInfos").get("data", []):
        print("App info:", i["attributes"].get("state"), "| age", i["attributes"].get("appStoreAgeRating"))
        for name in ["primaryCategory", "primarySubcategoryOne", "primarySubcategoryTwo", "secondaryCategory"]:
            print("  ", name, (call("GET", f"v1/appInfos/{i['id']}/{name}").get("data") or {}).get("id", "NONE"))
        for loc in call("GET", f"v1/appInfos/{i['id']}/appInfoLocalizations").get("data", []):
            a = loc["attributes"]
            print(f"   [{a['locale']}] name {a.get('name')} | subtitle {a.get('subtitle')} | privacy URL {bool(a.get('privacyPolicyUrl'))}")
        age = call("GET", f"v1/appInfos/{i['id']}/ageRatingDeclaration")
        if age.get("data"):
            print("   age answers:", {k: v for k, v in age["data"]["attributes"].items() if v not in (None, False, "NONE")})
            print("   age answers missing:", [k for k, v in age["data"]["attributes"].items() if v is None])
    price = call("GET", f"v1/apps/{app}/appPriceSchedule?include=baseTerritory,manualPrices&limit[manualPrices]=50")
    print("Price schedule:", price.get("error", "set"))
    if "error" not in price:
        print("   base country", (price["data"]["relationships"].get("baseTerritory", {}).get("data") or {}).get("id"))
        manual = call("GET", f"v1/appPriceSchedules/{app}/manualPrices?include=appPricePoint,territory&limit=50")
        for x in manual.get("included", []):
            if x["type"] == "appPricePoints":
                print("   price", x["attributes"].get("customerPrice"))
        print("   entries", manual.get("error") or len(manual["data"]))
    where = call("GET", f"v1/apps/{app}/appAvailabilityV2")
    print("Availability:", where.get("error") or where["data"]["attributes"])
    if "error" not in where:
        path, open_, closed = f"v2/appAvailabilities/{where['data']['id']}/territoryAvailabilities?include=territory&limit=200", [], []
        lands = call("GET", path)
        for t in lands.get("data", []):
            (open_ if t["attributes"].get("available") else closed).append(
                f"{t['relationships']['territory']['data']['id']} {t['attributes'].get('contentStatuses')}")
        print("   open:", lands.get("error") or open_, "| closed:", len(closed), "| Monaco in the list:", any("MCO" in t for t in open_ + closed))
    print("Purchases:", {k: (lambda r: r.get("error") or len(r["data"]))(call("GET", f"v1/apps/{app}/{k}?limit=5")) for k in ["inAppPurchasesV2", "subscriptionGroups"]})
    print("Encryption, custom licence:", {k: (lambda r: r.get("error") or bool(r.get("data")))(call("GET", f"v1/apps/{app}/{k}")) for k in ["appEncryptionDeclarations", "endUserLicenseAgreement"]})
    sent = call("GET", f"v1/reviewSubmissions?filter[app]={app}&limit=10")
    print("Submissions:", sent.get("error") or [x["attributes"].get("state") for x in sent["data"]])
    print("Accessibility labels:", (lambda r: r.get("error") or [x["attributes"] for x in r["data"]])(call("GET", f"v1/apps/{app}/accessibilityDeclarations")))
    for v in call("GET", f"v1/apps/{app}/appStoreVersions?limit=1").get("data", []):
        print("Version details:", {k: v["attributes"].get(k) for k in ["downloadable", "earliestReleaseDate", "usesIdfa", "reviewType"]})
    # What Apple made of the last uploads (it can take over 20 min), with its reasons when one is refused.
    uploads = call("GET", f"v1/apps/{app}/buildUploads?limit=5&sort=-uploadedDate")
    for u in uploads.get("data", []):
        x = u["attributes"]
        print("Upload", x.get("cfBundleShortVersionString"), x.get("cfBundleVersion"), x.get("uploadedDate"), json.dumps(x.get("state")))
    if "error" in uploads:
        print("Uploads:", uploads["error"])
    builds = call("GET", f"v1/builds?filter[app]={app}&sort=-uploadedDate&limit=3&include=preReleaseVersion")
    for b in builds.get("data", []):
        a = b["attributes"]
        print("Build", a["version"], a["processingState"], "expired" if a["expired"] else "valid", a["uploadedDate"], "| encryption", a.get("usesNonExemptEncryption"))


def screenshots(app: str, locale: str, folder: str, mode: str = "") -> None:
    version = version_of(app, reading=True)
    if a_state(version) not in EDITABLE:
        print("The version is with Apple: screenshots left as they are.")
        return
    locales = call("GET", f"v1/appStoreVersions/{version['id']}/appStoreVersionLocalizations")["data"]
    match = [l for l in locales if l["attributes"]["locale"] == locale]
    if not match:
        asc.fail(f"The listing has no {locale} page (it has {[l['attributes']['locale'] for l in locales]}).")
    lid = match[0]["id"]
    sets = [s for s in call("GET", f"v1/appStoreVersionLocalizations/{lid}/appScreenshotSets")["data"]
            if s["attributes"]["screenshotDisplayType"] == DISPLAY]
    if sets:
        sid = sets[0]["id"]
        there = call("GET", f"v1/appScreenshotSets/{sid}/appScreenshots")["data"]
        if there and mode == "replace":
            for old in there:
                print("taken off", old["attributes"]["fileName"], call("DELETE", f"v1/appScreenshots/{old['id']}").get("error", "ok"))
        elif there:
            print("Already there, nothing changed: " + ", ".join(s["attributes"]["fileName"] for s in there))
            return
    else:
        made = call("POST", "v1/appScreenshotSets", {"data": {"type": "appScreenshotSets", "attributes": {"screenshotDisplayType": DISPLAY},
                    "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": lid}}}}})
        if "error" in made:
            asc.fail(made["error"])
        sid = made["data"]["id"]
    ids = []
    for name in sorted(f for f in os.listdir(folder) if f.endswith((".jpg", ".png"))):
        data = open(os.path.join(folder, name), "rb").read()
        shot = call("POST", "v1/appScreenshots", {"data": {"type": "appScreenshots", "attributes": {"fileName": name, "fileSize": len(data)},
                    "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": sid}}}}})
        if "error" in shot:
            asc.fail(f"{name}: {shot['error']}")
        shot = shot["data"]
        for op in shot["attributes"]["uploadOperations"]:
            part = data[op["offset"]:op["offset"] + op["length"]]
            urllib.request.urlopen(urllib.request.Request(op["url"], data=part, method=op["method"],
                                   headers={h["name"]: h["value"] for h in op["requestHeaders"]}), timeout=120).read()
        done = call("PATCH", f"v1/appScreenshots/{shot['id']}", {"data": {"type": "appScreenshots", "id": shot["id"],
                    "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
        if "error" in done:
            asc.fail(f"{name}: {done['error']}")
        ids.append((name, shot["id"]))
        print("sent", name)
    for name, sid_ in ids:
        for _ in range(30):
            state = call("GET", f"v1/appScreenshots/{sid_}")["data"]["attributes"]["assetDeliveryState"]
            if state["state"] in ("COMPLETE", "FAILED"):
                break
            time.sleep(4)
        print(name, state["state"], state.get("errors") or "")
        if state["state"] != "COMPLETE":
            asc.fail(f"{name} was not accepted.")


SITE = "https://aizenpyth.github.io/JEU-MOBILE/"

# The answers of docs/appstore/APP_STORE_METADATA.md (« Âge »).
AGE = dict.fromkeys(["advertising", "ageAssurance", "datingAndRelationships", "gambling", "healthOrWellnessTopics", "lootBox",
                     "messagingAndChat", "parentalControls", "sharedLocation", "socialMedia", "socialMediaAgeRestricted",
                     "unrestrictedWebAccess", "userGeneratedContent"], False)
AGE |= dict.fromkeys(["contests", "gamblingSimulated", "gunsOrOtherWeapons", "medicalOrTreatmentInformation",
                      "sexualContentGraphicAndNudity", "sexualContentOrNudity", "violenceCartoonOrFantasy",
                      "violenceRealisticProlongedGraphicOrSadistic"], "NONE")
AGE |= dict.fromkeys(["alcoholTobaccoOrDrugUseOrReferences", "horrorOrFearThemes", "matureOrSuggestiveThemes",
                      "profanityOrCrudeHumor", "violenceRealistic"], "INFREQUENT_OR_MILD")


def branch_version() -> str:
    config = (Path(__file__).parents[2] / "Configs/Screenshot.xcconfig").read_text()
    return re.search(r"^MARKETING_VERSION = (\S+)", config, re.M).group(1)


def set_version(app: str) -> None:
    """The version being prepared takes this branch's number; a build of another number has to leave it first."""
    version, mine = version_of(app), branch_version()
    if version["attributes"]["versionString"] == mine:
        print("Already", mine)
        return
    path = f"v1/appStoreVersions/{version['id']}"
    body = {"data": {"type": "appStoreVersions", "id": version["id"], "attributes": {"versionString": mine}}}
    done = call("PATCH", path, body)
    if "error" in done:
        print("First try:", done["error"])
        print("Build taken off:", call("PATCH", path + "/relationships/build", {"data": None}).get("error", "ok"))
        done = call("PATCH", path, body)
    if "error" in done:
        asc.fail(done["error"])
    print("Version being prepared:", done["data"]["attributes"]["versionString"])


def create(app: str) -> None:
    """Opens this branch's version on the listing: Apple copies the pages of the one on sale. Never released by itself."""
    mine = branch_version()
    found = call("GET", f"v1/apps/{app}/appStoreVersions?filter[platform]=IOS&limit=10")
    if "error" in found:
        asc.fail(found["error"])
    states = {v["attributes"]["versionString"]: a_state(v) for v in found["data"]}
    print("Versions:", states)
    if mine in states:
        print("Already there:", mine)
        return
    made = call("POST", "v1/appStoreVersions", {"data": {"type": "appStoreVersions",
                "attributes": {"platform": "IOS", "versionString": mine, "releaseType": "MANUAL"},
                "relationships": {"app": {"data": {"type": "apps", "id": app}}}}})
    if "error" in made:
        asc.fail(made["error"])
    print("Version opened:", mine, a_state(made["data"]))


def block_of(text: str, title: str) -> str:
    return re.search(r"^## " + re.escape(title) + r".*?```\n(.*?)\n```", text, re.S | re.M).group(1)


def cell_of(text: str, title: str) -> str:
    return re.search(r"^\| " + re.escape(title) + r"[^|]*\| `([^`]*)`", text, re.M).group(1)


def upsert(what: str, kind: str, parent: tuple[str, str, str], locale: str, attributes: dict) -> None:
    """Writes one language of a listing part, made first when it does not exist yet."""
    name, parent_kind, parent_id = parent
    there = call("GET", f"v1/{parent_kind}/{parent_id}/{kind}?limit=50")
    if "error" in there:
        asc.fail(f"{what}: {there['error']}")
    match = [x for x in there["data"] if x["attributes"]["locale"] == locale]
    if match:
        answer = call("PATCH", f"v1/{kind}/{match[0]['id']}", {"data": {"type": kind, "id": match[0]["id"], "attributes": attributes}})
    else:
        answer = call("POST", f"v1/{kind}", {"data": {"type": kind, "attributes": {"locale": locale} | attributes,
                      "relationships": {name: {"data": {"type": parent_kind, "id": parent_id}}}}})
    print(f"[{locale}] {what}:", answer.get("error", "ok"))
    if "error" in answer:
        asc.fail(f"Refused by Apple: {what}")


def page(app: str, locale: str, document: str) -> None:
    """The page of another language (the English one), from docs/appstore/FICHE_1_3.md."""
    text = open(document, encoding="utf-8").read()
    version, mine = version_of(app), branch_version()
    if version["attributes"]["versionString"] != mine:
        asc.fail(f"The listing being edited is {version['attributes']['versionString']}, this branch is {mine}: nothing written.")
    info = next(i for i in call("GET", f"v1/apps/{app}/appInfos")["data"] if i["attributes"].get("state") in EDITABLE)
    upsert("name, subtitle, privacy link", "appInfoLocalizations", ("appInfo", "appInfos", info["id"]), locale,
           {"name": cell_of(text, "Name"), "subtitle": cell_of(text, "Subtitle"), "privacyPolicyUrl": cell_of(text, "Privacy URL")})
    upsert("texts", "appStoreVersionLocalizations", ("appStoreVersion", "appStoreVersions", version["id"]), locale,
           {"description": block_of(text, "Description"), "keywords": block_of(text, "Keywords"),
            "promotionalText": block_of(text, "Promotional text"), "whatsNew": block_of(text, "What's New"),
            "supportUrl": cell_of(text, "Support URL"), "marketingUrl": SITE + "en/index.html"})


def fill(app: str, locale: str, document: str) -> None:
    text = open(document, encoding="utf-8").read()

    def block(title: str) -> str:
        return block_of(text, title)

    def cell(title: str) -> str:
        return cell_of(text, title)

    # Apple opens these links during review: never write one that does not answer.
    for path in ["", "confidentialite.html", "assistance.html", "en/index.html", "en/privacy.html", "en/support.html"]:
        with urllib.request.urlopen(SITE + path, timeout=20) as page:
            print(page.status, page.url)
            if "CONCLUDE" not in page.read().decode("utf-8"):
                asc.fail("Not our page: " + page.url)

    problems = []

    def patch(what: str, kind: str, id_: str, attributes: dict | None = None, relationships: dict | None = None) -> dict:
        data = {"type": kind, "id": id_}
        if attributes:
            data["attributes"] = attributes
        if relationships:
            data["relationships"] = relationships
        answer = call("PATCH", f"v1/{kind}/{id_}", {"data": data})
        print(what + ":", answer.get("error", "ok"))
        if "error" in answer:
            problems.append(what)
        return answer

    version = version_of(app)
    # Never write this branch's texts on the listing of another version (the 1.0 while it is being released).
    mine = branch_version()
    if version["attributes"]["versionString"] != mine:
        asc.fail(f"The listing being edited is {version['attributes']['versionString']}, this branch is {mine}: nothing written.")
    patch("version and copyright", "appStoreVersions", version["id"], {"copyright": cell("Copyright")})
    page = next(l for l in call("GET", f"v1/appStoreVersions/{version['id']}/appStoreVersionLocalizations")["data"] if l["attributes"]["locale"] == locale)
    patch("description, keywords, promotional text", "appStoreVersionLocalizations", page["id"],
          {"description": block("Description"), "keywords": block("Mots-clés"), "promotionalText": block("Texte promotionnel"),
           "whatsNew": block("Nouveautés"),
           "supportUrl": SITE + "assistance.html", "marketingUrl": SITE})
    info = next(i for i in call("GET", f"v1/apps/{app}/appInfos")["data"] if i["attributes"].get("state") in EDITABLE)
    names = next(l for l in call("GET", f"v1/appInfos/{info['id']}/appInfoLocalizations")["data"] if l["attributes"]["locale"] == locale)
    patch("name", "appInfoLocalizations", names["id"], {"name": cell("Nom")})
    patch("subtitle", "appInfoLocalizations", names["id"], {"subtitle": cell("Sous-titre")})
    patch("privacy link", "appInfoLocalizations", names["id"], {"privacyPolicyUrl": SITE + "confidentialite.html"})
    patch("categories", "appInfos", info["id"], relationships={
        name: {"data": {"type": "appCategories", "id": value}} for name, value in
        [("primaryCategory", "GAMES"), ("primarySubcategoryOne", "GAMES_PUZZLE"), ("primarySubcategoryTwo", "GAMES_ADVENTURE")]})
    age = call("GET", f"v1/appInfos/{info['id']}/ageRatingDeclaration")["data"]
    patch("age answers", "ageRatingDeclarations", age["id"], {k: v for k, v in AGE.items() if k in age["attributes"]})
    review = call("GET", f"v1/appStoreVersions/{version['id']}/appStoreReviewDetail").get("data")
    if review:
        # The notes only: the contact is the developer's own.
        patch("review notes", "appStoreReviewDetails", review["id"], {"notes": block("Notes pour l'équipe")})
    else:
        made = call("POST", "v1/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails",
                    "attributes": {"notes": block("Notes pour l'équipe"), "demoAccountRequired": False},
                    "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": version["id"]}}}}})
        print("review notes:", made.get("error", "ok"))
        if "error" in made:
            problems.append("review notes")
    if problems:
        asc.fail("Refused by Apple: " + ", ".join(problems))


def testflight(app: str, number: str, document: str) -> None:
    """« What to test » of the build, then the state of the internal test: is it processed, is it given to a group."""
    text = open(document, encoding="utf-8").read()
    build = None
    for _ in range(40):
        found = call("GET", f"v1/builds?filter[app]={app}&filter[version]={number}&limit=1&include=preReleaseVersion")
        if "error" in found:
            asc.fail(found["error"])
        build = (found["data"] or [None])[0]
        if build and build["attributes"]["processingState"] != "PROCESSING":
            break
        time.sleep(60)
    if not build or build["attributes"]["processingState"] != "VALID":
        asc.fail(f"Build {number}: {build['attributes']['processingState'] if build else 'not found'}")
    for locale in ("fr-FR", "en-US"):
        upsert("what to test", "betaBuildLocalizations", ("build", "builds", build["id"]), locale, {"whatsNew": block_of(text, locale)})
    detail = call("GET", f"v1/builds/{build['id']}/buildBetaDetail").get("data", {}).get("attributes", {})
    print("Build", number, build["attributes"]["processingState"], "internal:", detail.get("internalBuildState"), "expires:", build["attributes"].get("expirationDate"))
    groups = call("GET", f"v1/betaGroups?filter[app]={app}&limit=20")
    for g in groups.get("data", []):
        a = g["attributes"]
        if not a.get("isInternalGroup"):
            continue
        testers = len(call("GET", f"v1/betaGroups/{g['id']}/betaTesters?limit=50").get("data", []))
        print("Internal group: every build by itself:", a.get("hasAccessToAllBuilds"), "testers:", testers)
        if not a.get("hasAccessToAllBuilds"):
            given = call("POST", f"v1/betaGroups/{g['id']}/relationships/builds", {"data": [{"type": "builds", "id": build["id"]}]})
            print("Given to the group:", given.get("error", "ok"))


def manual(app: str) -> None:
    """Once approved, the version waits for the developer to release it."""
    version = version_of(app)
    done = call("PATCH", f"v1/appStoreVersions/{version['id']}", {"data": {"type": "appStoreVersions", "id": version["id"],
                "attributes": {"releaseType": "MANUAL", "earliestReleaseDate": None}}})
    if "error" in done:
        asc.fail(done["error"])
    print("release:", done["data"]["attributes"]["releaseType"], done["data"]["attributes"].get("earliestReleaseDate"))


def automatic(app: str) -> None:
    """Once approved, the version goes on sale by itself."""
    version = version_of(app, reading=True)
    # Also while Apple is looking at it: only this branch's version, never one already on sale.
    mine, state = version["attributes"]["versionString"], a_state(version)
    if mine != branch_version() or state not in EDITABLE | {"WAITING_FOR_REVIEW", "IN_REVIEW"}:
        asc.fail(f"Version {mine} is {state}: its release is not changed.")
    done = call("PATCH", f"v1/appStoreVersions/{version['id']}", {"data": {"type": "appStoreVersions", "id": version["id"],
                "attributes": {"releaseType": "AFTER_APPROVAL", "earliestReleaseDate": None}}})
    if "error" in done:
        asc.fail(done["error"])
    print("release:", done["data"]["attributes"]["releaseType"])


def submit(app: str, number: str) -> None:
    """Sends this branch's version to Apple's review, only with the build named."""
    version, mine = version_of(app), branch_version()
    if version["attributes"]["versionString"] != mine:
        asc.fail(f"The version being prepared is {version['attributes']['versionString']}, not {mine}: nothing submitted.")
    chosen = (call("GET", f"v1/appStoreVersions/{version['id']}/build").get("data") or {}).get("attributes", {}).get("version")
    if chosen != number:
        asc.fail(f"The build on the page is {chosen}, not {number}: nothing submitted.")
    before = call("GET", f"v1/reviewSubmissions?filter[app]={app}&filter[platform]=IOS&limit=10")
    if "error" in before:
        asc.fail(before["error"])
    # A draft left by an earlier try is taken up again: Apple allows only one.
    drafts = [x for x in before["data"] if x["attributes"].get("state") == "READY_FOR_REVIEW"]
    if drafts:
        sid = drafts[0]["id"]
    else:
        made = call("POST", "v1/reviewSubmissions", {"data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
                    "relationships": {"app": {"data": {"type": "apps", "id": app}}}}})
        if "error" in made:
            asc.fail(made["error"])
        sid = made["data"]["id"]
    if not call("GET", f"v1/reviewSubmissions/{sid}/items").get("data"):
        item = call("POST", "v1/reviewSubmissionItems", {"data": {"type": "reviewSubmissionItems", "relationships": {
                    "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sid}},
                    "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version["id"]}}}}})
        if "error" in item:
            asc.fail("Not ready for review: " + item["error"])
    sent = call("PATCH", f"v1/reviewSubmissions/{sid}", {"data": {"type": "reviewSubmissions", "id": sid, "attributes": {"submitted": True}}})
    if "error" in sent:
        asc.fail("Not submitted: " + sent["error"])
    print("Submitted to review:", mine, number, sent["data"]["attributes"].get("state"), sent["data"]["attributes"].get("submittedDate"))


def withdraw(app: str) -> None:
    """Takes back what is waiting for Apple's review, and waits until the page can be edited again."""
    sent = call("GET", f"v1/reviewSubmissions?filter[app]={app}&filter[platform]=IOS&limit=10")
    if "error" in sent:
        asc.fail(sent["error"])
    waiting = [x for x in sent["data"] if x["attributes"].get("state") in ("WAITING_FOR_REVIEW", "IN_REVIEW", "UNRESOLVED_ISSUES")]
    if not waiting:
        asc.fail(f"Nothing to take back: {[x['attributes'].get('state') for x in sent['data']]}")
    if any(x["attributes"].get("state") == "IN_REVIEW" for x in waiting):
        asc.fail("Apple has already started its review: nothing taken back.")
    for x in waiting:
        done = call("PATCH", f"v1/reviewSubmissions/{x['id']}", {"data": {"type": "reviewSubmissions", "id": x["id"], "attributes": {"canceled": True}}})
        if "error" in done:
            asc.fail("Not taken back: " + done["error"])
    for _ in range(30):
        states = [a_state(v) for v in call("GET", f"v1/apps/{app}/appStoreVersions?filter[platform]=IOS&limit=10").get("data", [])]
        if any(s in EDITABLE for s in states):
            print("Taken back:", states)
            return
        time.sleep(4)
    asc.fail(f"Asked, but the version is still {states}.")


def choose_build(app: str, number: str, minutes: str) -> None:
    """Waits until Apple has processed the build, then attaches it to the editable version. Submits nothing."""
    version = version_of(app)
    limit = time.time() + 60 * int(minutes)
    while True:
        found = call("GET", f"v1/builds?filter[app]={app}&filter[version]={number}&include=preReleaseVersion").get("data", [])
        state = found[0]["attributes"]["processingState"] if found else "not listed yet"
        print("Build", number, state, flush=True)
        if state == "VALID":
            break
        if state in ("FAILED", "INVALID") or time.time() > limit:
            asc.fail(f"Build {number}: {state}")
        time.sleep(30)
    done = call("PATCH", f"v1/appStoreVersions/{version['id']}/relationships/build", {"data": {"type": "builds", "id": found[0]["id"]}})
    if "error" in done:
        asc.fail(done["error"])
    chosen = call("GET", f"v1/appStoreVersions/{version['id']}/build")["data"]["attributes"]["version"]
    print("Attached to version", version["attributes"]["versionString"] + ":", chosen)


if __name__ == "__main__":
    {"create": create, "testflight": testflight, "page": page, "build": choose_build, "version": set_version, "manual": manual, "automatic": automatic, "submit": submit, "withdraw": withdraw, "status": status, "screenshots": screenshots, "fill": fill}[sys.argv[1]](*sys.argv[2:])
