#!/usr/bin/env python3
"""Reads the sales reports of App Store Connect and prints them ENCRYPTED. The only thing it creates
there is the request for the analytics reports.

The repository and its logs are public: no figure is ever printed in clear. The reports are encrypted
for scripts/ci/rapports.crt, whose private key is not in the repository.
Without ASC_VENDOR_NUMBER, only says whether the key is allowed to read the sales.
"""
import datetime
import gzip
import json
import os
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request

import asc

VENDOR = os.environ.get("ASC_VENDOR_NUMBER", "").strip()
BASE = "https://api.appstoreconnect.apple.com/v1"


def get(path: str, params: dict, accept: str = "application/json") -> tuple[int, bytes]:
    request = urllib.request.Request(f"{BASE}/{path}?{urllib.parse.urlencode(params)}",
                                     headers={"Authorization": f"Bearer {asc.token()}", "Accept": accept})
    try:
        with urllib.request.urlopen(request, timeout=60) as answer:
            return answer.status, answer.read()
    except urllib.error.HTTPError as error:
        return error.code, error.read()


def ask_analytics() -> None:
    """Asks Apple once for the analytics reports (sources, page views). Nothing of the app changes."""
    for kind in ("ONGOING", "ONE_TIME_SNAPSHOT"):
        status, body = get("apps/6815301974/analyticsReportRequests", {"filter[accessType]": kind})
        if status == 200 and json.loads(body).get("data"):
            print(f"analytics {kind}: already asked")
            continue
        order = {"data": {"type": "analyticsReportRequests", "attributes": {"accessType": kind},
                          "relationships": {"app": {"data": {"type": "apps", "id": "6815301974"}}}}}
        request = urllib.request.Request(f"{BASE}/analyticsReportRequests", json.dumps(order).encode(),
                                         {"Authorization": f"Bearer {asc.token()}",
                                          "Content-Type": "application/json"}, method="POST")
        try:
            with urllib.request.urlopen(request, timeout=60) as answer:
                print(f"analytics {kind}: asked, HTTP {answer.status}")
        except urllib.error.HTTPError as error:
            print(f"analytics {kind}: HTTP {error.code} {codes(error.read())}")


def codes(body: bytes) -> list[str]:
    try:
        return [e.get("code", "?") for e in json.loads(body).get("errors", [])]
    except ValueError:
        return []


def day(date: datetime.date) -> tuple[int, bytes]:
    return get("salesReports", {
        "filter[frequency]": "DAILY", "filter[reportType]": "SALES", "filter[reportSubType]": "SUMMARY",
        "filter[reportDate]": date.isoformat(), "filter[vendorNumber]": VENDOR or "80000000"},
        "application/a-gzip, application/json")


def main(days: int) -> None:
    today = datetime.date.today()
    status, body = get("apps/6815301974/analyticsReportRequests", {"limit": 5})
    count = len(json.loads(body).get("data", [])) if status == 200 else 0
    print(f"analytics: HTTP {status} {codes(body)}, requests: {count}")
    ask_analytics()
    if not VENDOR:
        status, body = day(today - datetime.timedelta(days=2))
        print(f"sales, no vendor number yet: HTTP {status} {codes(body)}")
        return
    text = []
    for back in range(1, days + 1):
        date = today - datetime.timedelta(days=back)
        status, body = day(date)
        print(f"{date}: HTTP {status} {codes(body) if status != 200 else ''}")
        if status == 200:
            text.append(f"### {date}\n{gzip.decompress(body).decode()}")
    result = subprocess.run(["openssl", "cms", "-encrypt", "-aes-256-cbc", "-binary", "-outform", "PEM",
                             "scripts/ci/rapports.crt"], input="\n".join(text).encode(),
                            capture_output=True, check=True)
    print(result.stdout.decode())


if __name__ == "__main__":
    main(int(sys.argv[1]) if len(sys.argv) > 1 else 8)
