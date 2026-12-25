"""Featuring nomination and answers to App Store reviews. Never touches a version, a build or the page.
  apple.py nominate   (sends mise-en-avant.json once: does nothing if a nomination of that name was already sent)
  apple.py reviews    (lists the reviews, then sends the answers of reponses.json, {review id: text})"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts/ci"))
import asc
from asc_listing import call
APP, HERE = "6815301974", Path(__file__).parent

def nominate():
    want = json.loads((HERE / "mise-en-avant.json").read_text())
    assert len(want["name"]) <= 60 and len(want["description"]) <= 1000 and len(want.get("notes", "")) <= 500
    known = []
    for state in ("DRAFT", "SUBMITTED", "ARCHIVED"):   # one state per question
        found = call("GET", f"v1/nominations?filter[state]={state}&limit=200")
        if "error" in found: asc.fail(f"reading {state}: {found['error']}")
        known += found["data"]
    same = [n for n in known if n["attributes"]["name"] == want["name"]]
    if any(n["attributes"]["state"] != "DRAFT" for n in same): return print("Already sent:", [n["attributes"]["state"] for n in same])
    if not same:
        lands = want.pop("territories")
        made = call("POST", "v1/nominations", {"data": {"type": "nominations", "attributes": {**want, "submitted": False}, "relationships": {
            "relatedApps": {"data": [{"type": "apps", "id": APP}]}, "supportedTerritories": {"data": [{"type": "territories", "id": x} for x in lands]}}}})
        if "error" in made: asc.fail("creating: " + made["error"])
        same = [made["data"]]; print("Draft kept")
    sent = call("PATCH", f"v1/nominations/{same[0]['id']}", {"data": {"type": "nominations", "id": same[0]["id"], "attributes": {"submitted": True}}})
    if "error" in sent: asc.fail("sending: " + sent["error"])
    a = sent["data"]["attributes"]; print("Nomination:", a["name"], a["type"], a["state"], a.get("submittedDate"))

def reviews():
    found = call("GET", f"v1/apps/{APP}/customerReviews?limit=200&sort=-createdDate&include=response")
    if "error" in found: asc.fail(found["error"])
    answers = json.loads((HERE / "reponses.json").read_text()); print(len(found["data"]), "review(s)")
    for r in found["data"]:
        a = r["attributes"]; done = (r["relationships"].get("response") or {}).get("data")
        print(json.dumps({"id": r["id"], "stars": a["rating"], "title": a["title"], "text": a["body"], "country": a["territory"], "date": a["createdDate"], "answered": bool(done)}, ensure_ascii=False))
        if r["id"] in answers and not done:
            sent = call("POST", "v1/customerReviewResponses", {"data": {"type": "customerReviewResponses", "attributes": {"responseBody": answers[r["id"]]}, "relationships": {"review": {"data": {"type": "customerReviews", "id": r["id"]}}}}})
            print("  answer:", sent.get("error") or sent["data"]["attributes"]["state"])

{"nominate": nominate, "reviews": reviews}[sys.argv[1]]()
