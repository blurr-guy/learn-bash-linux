#!/usr/bin/env python3
"""Record one exercise result in workspace/.lab-results.json.

Usage: record_result.py FILE EXERCISE_ID pass|fail PASSED_CHECKS TOTAL_CHECKS

The web app reads this file (via the "Sync terminal results" button) so a PASS in the
terminal shows up in the browser. Keys are sorted and the write is atomic.
"""

from __future__ import annotations

import json
import os
import sys
from datetime import datetime, timezone


def main(argv: list[str]) -> int:
    if len(argv) != 5:
        print("usage: record_result.py FILE ID pass|fail PASSED TOTAL", file=sys.stderr)
        return 2
    path, ex_id, state, passed_s, total_s = argv
    try:
        passed = int(passed_s)
        total = int(total_s)
    except ValueError:
        print("record_result: PASSED and TOTAL must be integers", file=sys.stderr)
        return 2
    data: dict = {}
    if os.path.exists(path):
        try:
            with open(path, encoding="utf-8") as fh:
                loaded = json.load(fh)
            if isinstance(loaded, dict):
                data = loaded
        except (OSError, json.JSONDecodeError):
            data = {}
    data[ex_id] = {
        "passed": state == "pass",
        "passed_checks": passed,
        "total_checks": total,
        "at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    tmp = f"{path}.tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, sort_keys=True)
        fh.write("\n")
    os.replace(tmp, path)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
