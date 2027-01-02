#!/usr/bin/env python3
"""The Apple side of a new game: its identifier, its App Store profile, its App Store Connect page.

  signature.py look <bundle-id> <certificate-serial>              reads only, says what exists
  signature.py make <bundle-id> <name> <certificate-serial> <out> creates what is missing, writes the profile to <out>
  signature.py testers <bundle-id> <known-bundle-id>              opens the internal test to the developer, known from another of their apps

Never deletes or changes anything at Apple, and only touches the given bundle id.
"""
import base64
import datetime
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

import asc


def call(method: str, path: str, params: dict | None = None, body: dict | None = None) -> dict:
    url = f"{asc.API}/{path}" + (f"?{urllib.parse.urlencode(params)}" if params else "")
    request = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body else None,
                                     headers={"Authorization": f"Bearer {asc.token()}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        text = error.read().decode(errors="replace")
        try:
            text = "; ".join(e.get("detail") or e.get("title", "") for e in json.loads(text)["errors"])
        except (ValueError, KeyError):
            text = text[:300]
        return {"error": f"{error.code} {text}"}


def ok(answer: dict, what: str) -> dict:
    if "error" in answer:
        asc.fail(f"{what}: {answer['error']}")
    return answer


def certificate(serial: str) -> str:
    for c in ok(call("GET", "certificates", {"limit": 200}), "certificates")["data"]:
        a = c["attributes"]
        if (a.get("serialNumber") or "").lstrip("0").upper() == serial.lstrip("0").upper():
            print(f"Certificate: {a['certificateType']}, valid until {a['expirationDate'][:10]}")
            return c["id"]
    asc.fail("Apple does not list the certificate kept in the secrets (revoked, or the key cannot see it).")


def identifier(bundle: str) -> str | None:
    found = ok(call("GET", "bundleIds", {"filter[identifier]": bundle, "limit": 200}), "identifiers")["data"]
    return next((b["id"] for b in found if b["attributes"]["identifier"] == bundle), None)   # the filter also matches prefixes


def profile(bid: str, cert: str) -> dict | None:
    for p in ok(call("GET", f"bundleIds/{bid}/profiles", {"limit": 200}), "profiles")["data"]:
        a = p["attributes"]
        if a["profileType"] == "IOS_APP_STORE" and a["profileState"] == "ACTIVE":
            certs = ok(call("GET", f"profiles/{p['id']}/certificates", {"limit": 200}), "profile certificates")["data"]
            if cert in [c["id"] for c in certs]:
                return a
    return None


def app(bundle: str) -> None:
    data = ok(call("GET", "apps", {"filter[bundleId]": bundle}), "apps")["data"]
    found = next((a for a in data if a["attributes"]["bundleId"] == bundle), None)
    print(f"App Store Connect page: {found['attributes']['name']} ({found['id']})" if found else "App Store Connect page: MISSING")
    if found and os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as out:
            out.write(f"app_id={found['id']}\n")


def look(bundle: str, serial: str) -> None:
    cert, bid = certificate(serial), identifier(bundle)
    print("Identifier:", "exists" if bid else "MISSING")
    print("Profile:", "exists" if bid and profile(bid, cert) else "MISSING")
    app(bundle)


def make(bundle: str, name: str, serial: str, out: str) -> None:
    cert, bid = certificate(serial), identifier(bundle)
    if not bid:
        bid = ok(call("POST", "bundleIds", body={"data": {"type": "bundleIds", "attributes": {
            "identifier": bundle, "name": name, "platform": "IOS"}}}), "the identifier could not be created")["data"]["id"]
        print("Identifier: created")
    else:
        print("Identifier: exists")
    p = profile(bid, cert)
    if not p:
        title = f"{name} App Store {datetime.date.today():%Y-%m-%d}"
        p = ok(call("POST", "profiles", body={"data": {"type": "profiles",
            "attributes": {"name": title, "profileType": "IOS_APP_STORE"},
            "relationships": {"bundleId": {"data": {"type": "bundleIds", "id": bid}},
                              "certificates": {"data": [{"type": "certificates", "id": cert}]}}}}),
            "the profile could not be created")["data"]["attributes"]
        print("Profile: created")
    print(f"Profile: {p['name']}, valid until {p['expirationDate'][:10]}")
    with open(out, "wb") as f:
        f.write(base64.b64decode(p["profileContent"]))
    app(bundle)


def internal(bundle: str) -> tuple[str, list[dict]]:
    apps = ok(call("GET", "apps", {"filter[bundleId]": bundle}), "apps")["data"]
    found = next((a["id"] for a in apps if a["attributes"]["bundleId"] == bundle), None)
    if not found:
        asc.fail(f"no App Store Connect page for {bundle}")
    groups = ok(call("GET", "betaGroups", {"filter[app]": found, "limit": 50}), "groups")["data"]
    return found, [g for g in groups if g["attributes"].get("isInternalGroup")]


def people(group: str) -> list[str]:
    return [t["id"] for t in ok(call("GET", f"betaGroups/{group}/betaTesters", {"limit": 200}), "testers")["data"]]


def testers(bundle: str, known: str) -> None:
    """Only reads the known app. Public logs: counts only, never a name or an address."""
    app_id, groups = internal(bundle)
    for b in ok(call("GET", "builds", {"filter[app]": app_id, "limit": 3, "sort": "-uploadedDate"}), "builds")["data"]:
        print("Build", b["attributes"]["version"], b["attributes"]["processingState"])
    if groups and people(groups[0]["id"]):
        print("Internal test: open, testers:", len(people(groups[0]["id"])))
        return
    ids = {t for g in internal(known)[1] for t in people(g["id"])}
    if len(ids) != 1:
        print(f"::warning::Internal test not opened: {len(ids)} testers on the known app, the developer chooses by hand.")
        return
    group = groups[0]["id"] if groups else ok(call("POST", "betaGroups", body={"data": {"type": "betaGroups",
        "attributes": {"name": "Interne", "isInternalGroup": True, "hasAccessToAllBuilds": True},
        "relationships": {"app": {"data": {"type": "apps", "id": app_id}}}}}), "the group could not be created")["data"]["id"]
    added = call_empty(f"betaGroups/{group}/relationships/betaTesters", {"data": [{"type": "betaTesters", "id": t} for t in ids]})
    if not added:   # a new app does not know the tester yet: invited with the address Apple already has for them (never printed)
        a = ok(call("GET", f"betaTesters/{next(iter(ids))}"), "tester")["data"]["attributes"]
        sent = call("POST", "betaTesters", body={"data": {"type": "betaTesters",
            "attributes": {k: a[k] for k in ("email", "firstName", "lastName") if a.get(k)},
            "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": group}]}}}})
        added = "error" not in sent
        if not added:
            print("Apple:", sent["error"].replace(a.get("email") or "\0", "(address)"))
    print("Internal test: opened to the developer" if added else "::warning::The developer could not be added to the test.")


def call_empty(path: str, body: dict) -> bool:
    """A POST to which Apple answers with nothing (204)."""
    request = urllib.request.Request(f"{asc.API}/{path}", method="POST", data=json.dumps(body).encode(),
                                     headers={"Authorization": f"Bearer {asc.token()}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=60):
            return True
    except urllib.error.HTTPError as error:
        print("Apple:", error.code, "; ".join(e.get("title", "") for e in json.loads(error.read() or b'{"errors":[]}')["errors"]))
        return False


if __name__ == "__main__":
    commands = {"look": (look, 2), "make": (make, 4), "testers": (testers, 2)}
    if len(sys.argv) < 2 or sys.argv[1] not in commands or len(sys.argv) - 2 != commands[sys.argv[1]][1]:
        print(__doc__)
        sys.exit(2)
    commands[sys.argv[1]][0](*sys.argv[2:])
