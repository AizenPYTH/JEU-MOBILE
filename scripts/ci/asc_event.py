#!/usr/bin/env python3
"""The event of the App Store page, from docs/appstore/event (event.json, card.jpg, page.jpg).

  asc_event.py draft  <app-id> <folder>                       makes or updates the draft; sends nothing
  asc_event.py submit <app-id> <folder> <start> <end>         ISO 8601 times; sends it to Apple's review
  asc_event.py status <app-id>
"""
import json
import os
import sys
import time
import urllib.request

import asc
from asc_listing import call

IMAGES = {"EVENT_CARD": "card.jpg", "EVENT_DETAILS_PAGE": "page.jpg"}
FREE = {"DRAFT", "READY_FOR_REVIEW", "REJECTED"}


def ok(answer: dict, what: str) -> dict:
    if "error" in answer:
        asc.fail(f"{what}: {answer['error']}")
    return answer


def events(app: str) -> list[dict]:
    found = ok(call("GET", f"v1/apps/{app}/appEvents?limit=50"), "events")["data"]
    for e in found:
        a = e["attributes"]
        print("Event", a["referenceName"], a.get("eventState"), a.get("badge"), a.get("deepLink"), a.get("territorySchedules"))
    return found


def draft(app: str, folder: str) -> dict:
    wanted = json.load(open(os.path.join(folder, "event.json"), encoding="utf-8"))
    attributes = {k: v for k, v in wanted.items() if k not in ("texts", "territories")}
    mine = [e for e in events(app) if e["attributes"]["referenceName"] == wanted["referenceName"]]
    if mine:
        event = mine[0]
        if event["attributes"]["eventState"] not in FREE:
            asc.fail(f"The event is {event['attributes']['eventState']}: nothing changed.")
        ok(call("PATCH", f"v1/appEvents/{event['id']}", {"data": {"type": "appEvents", "id": event["id"], "attributes": attributes}}), "event")
    else:
        event = ok(call("POST", "v1/appEvents", {"data": {"type": "appEvents", "attributes": attributes,
                        "relationships": {"app": {"data": {"type": "apps", "id": app}}}}}), "event")["data"]
    there = {x["attributes"]["locale"]: x["id"] for x in localizations(event["id"])}
    for locale, texts in wanted["texts"].items():
        if locale in there:
            ok(call("PATCH", f"v1/appEventLocalizations/{there[locale]}", {"data": {"type": "appEventLocalizations", "id": there[locale], "attributes": texts}}), locale)
        else:
            ok(call("POST", "v1/appEventLocalizations", {"data": {"type": "appEventLocalizations", "attributes": {"locale": locale} | texts,
                    "relationships": {"appEvent": {"data": {"type": "appEvents", "id": event["id"]}}}}}), locale)
    for page in localizations(event["id"]):
        pictures(page, folder)
    return event


def localizations(event: str) -> list[dict]:
    return ok(call("GET", f"v1/appEvents/{event}/localizations?limit=50"), "languages")["data"]


def pictures(page: dict, folder: str) -> None:
    there = ok(call("GET", f"v1/appEventLocalizations/{page['id']}/appEventScreenshots"), "pictures")["data"]
    for kind, name in IMAGES.items():
        if any(s["attributes"]["appEventAssetType"] == kind and (s["attributes"].get("assetDeliveryState") or {}).get("state") == "COMPLETE" for s in there):
            print(page["attributes"]["locale"], name, "already there")
            continue
        data = open(os.path.join(folder, name), "rb").read()
        shot = ok(call("POST", "v1/appEventScreenshots", {"data": {"type": "appEventScreenshots",
                       "attributes": {"fileName": name, "fileSize": len(data), "appEventAssetType": kind},
                       "relationships": {"appEventLocalization": {"data": {"type": "appEventLocalizations", "id": page["id"]}}}}}), name)["data"]
        for op in shot["attributes"]["uploadOperations"]:
            part = data[op["offset"]:op["offset"] + op["length"]]
            urllib.request.urlopen(urllib.request.Request(op["url"], data=part, method=op["method"],
                                   headers={h["name"]: h["value"] for h in op["requestHeaders"]}), timeout=120).read()
        ok(call("PATCH", f"v1/appEventScreenshots/{shot['id']}", {"data": {"type": "appEventScreenshots", "id": shot["id"],
                "attributes": {"uploaded": True}}}), name)
        state = {}
        for _ in range(30):
            state = ok(call("GET", f"v1/appEventScreenshots/{shot['id']}"), name)["data"]["attributes"]["assetDeliveryState"]
            if state["state"] in ("COMPLETE", "FAILED"):
                break
            time.sleep(4)
        print(page["attributes"]["locale"], name, state.get("state"), state.get("errors") or "")
        if state.get("state") != "COMPLETE":
            asc.fail(f"{name} was not accepted.")


def submit(app: str, folder: str, start: str, end: str) -> None:
    """Only for a game already on sale with the link: Apple touches « Open »."""
    wanted = json.load(open(os.path.join(folder, "event.json"), encoding="utf-8"))
    event = draft(app, folder)
    schedule = [{"territories": wanted["territories"], "publishStart": start, "eventStart": start, "eventEnd": end}]
    ok(call("PATCH", f"v1/appEvents/{event['id']}", {"data": {"type": "appEvents", "id": event["id"],
            "attributes": {"territorySchedules": schedule}}}), "dates")
    sid = ok(call("POST", "v1/reviewSubmissions", {"data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
                  "relationships": {"app": {"data": {"type": "apps", "id": app}}}}}), "submission")["data"]["id"]
    ok(call("POST", "v1/reviewSubmissionItems", {"data": {"type": "reviewSubmissionItems", "relationships": {
            "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sid}},
            "appEvent": {"data": {"type": "appEvents", "id": event["id"]}}}}}), "not ready for review")
    sent = ok(call("PATCH", f"v1/reviewSubmissions/{sid}", {"data": {"type": "reviewSubmissions", "id": sid, "attributes": {"submitted": True}}}), "not submitted")
    print("Submitted to review: the event", sent["data"]["attributes"].get("state"))


def status(app: str) -> None:
    for event in events(app):
        for page in localizations(event["id"]):
            a = page["attributes"]
            shots = ok(call("GET", f"v1/appEventLocalizations/{page['id']}/appEventScreenshots"), "pictures")["data"]
            print(" ", a["locale"], "|", a.get("name"), "|", a.get("shortDescription"), "|", a.get("longDescription"), "|",
                  [(s["attributes"]["appEventAssetType"], s["attributes"]["assetDeliveryState"]["state"]) for s in shots])


if __name__ == "__main__":
    {"draft": draft, "submit": submit, "status": status}[sys.argv[1]](*sys.argv[2:])
