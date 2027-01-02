"""Countries where the app is sold: shows the list, opens the ones asked for, reads the list again. Never closes one.

  pays.py <app-id> [USA GBR ...]
"""
import json, sys, time, urllib.error, urllib.request
from asc import token, fail
HOST = "https://api.appstoreconnect.apple.com"


def call(method, url, body=None):
    url = url if url.startswith("http") else f"{HOST}/{url}"
    request = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body else None,
                                     headers={"Authorization": f"Bearer {token()}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=40) as answer:
            return json.loads(answer.read() or b"{}")
    except urllib.error.HTTPError as error:
        fail(f"{method} {error.code}: " + "; ".join(e.get("detail", "") for e in json.loads(error.read() or b"{}").get("errors", []))[:400])


def countries(app):
    where = call("GET", f"v1/apps/{app}/appAvailabilityV2")["data"]
    path, found = f"v2/appAvailabilities/{where['id']}/territoryAvailabilities?include=territory&limit=200", {}
    while path:
        page = call("GET", path)
        for t in page["data"]:
            found[t["relationships"]["territory"]["data"]["id"]] = (t["id"], t["attributes"])
        path = page.get("links", {}).get("next")
    return where["attributes"], found


app, wanted = sys.argv[1], sys.argv[2:]
settings, before = countries(app)
opened = {c for c, (_, a) in before.items() if a["available"]}
print("New countries open by themselves:", settings.get("availableInNewTerritories"))
print("Before, open:", sorted(opened), "of", len(before))
for c in wanted:
    if c not in before:
        fail(f"unknown country {c}")
    print("  ", c, before[c][1].get("contentStatuses"))
for c in wanted:
    if c not in opened:
        call("PATCH", f"v1/territoryAvailabilities/{before[c][0]}",
             {"data": {"type": "territoryAvailabilities", "id": before[c][0], "attributes": {"available": True}}})
if wanted:
    time.sleep(8)
    _, after = countries(app)
    now = {c for c, (_, a) in after.items() if a["available"]}
    print("After, open:", sorted(now))
    for c in sorted(now):
        print("  ", c, after[c][1].get("contentStatuses"), after[c][1].get("releaseDate"))
    if now != opened | set(wanted):
        fail("the list is not the expected one")
