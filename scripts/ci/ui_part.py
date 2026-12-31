#!/usr/bin/env python3
"""The UI tests of one part of the series: ui_part.py <1…4>. Every test of MainFlowTests is in exactly one part."""
import pathlib
import re
import sys

PARTS = 4
# Seconds seen on GitHub's Macs, to share the work evenly; a test that is not listed counts for 120.
SECONDS = {
    "testCases002To006OpenTheirOwnPhone": 400, "testCases007To011OpenTheirOwnPhone": 400, "testCases012To016OpenTheirOwnPhone": 400,
    "testCases017To020OpenTheirOwnPhone": 330, "testCases021To024OpenTheirOwnPhone": 330,
    "testMainPathSolvedEarly": 317, "testChallengeLevelsAndReplay": 292,
    "testStoryFirstChapter": 279, "testTimeUpWrongConclusionThenRetry": 279, "testFirstLaunchToTheBureau": 260,
    "testConfrontation": 223, "testCalmInvestigationThenShare": 222, "testLivingPhone": 216,
    "testResumeAfterQuittingTheApp": 178, "testEnglish": 156,
}


def parts():
    source = pathlib.Path(__file__).resolve().parents[2] / "ScreenshotUITests" / "MainFlowTests.swift"
    tests = re.findall(r"func (test\w+)\(\)", source.read_text())
    shares = [[] for _ in range(PARTS)]
    loads = [0] * PARTS
    for test in sorted(tests, key=lambda t: (-SECONDS.get(t, 120), t)):
        lightest = loads.index(min(loads))
        shares[lightest].append(test)
        loads[lightest] += SECONDS.get(test, 120)
    return shares


if __name__ == "__main__":
    print("\n".join(parts()[int(sys.argv[1]) - 1]))
