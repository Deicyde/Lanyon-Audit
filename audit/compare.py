"""Compare a fresh replay log with the checked-in per-file results."""

import json
from pathlib import Path
import sys


def entries(lines):
    results = {}
    for line in lines:
        if not line.startswith("RESULT "):
            continue
        item = json.loads(line[7:])
        key = item["repo"] + "/" + item["path"]
        if key in results:
            raise SystemExit(f"Duplicate record for {key}")
        results[key] = item
    if not results:
        raise SystemExit("No RESULT records")
    return results


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: python3 audit/compare.py REPLAY_LOG")
    snapshot = Path(__file__).with_name("results.jsonl")
    expected = entries("RESULT " + line for line in snapshot.read_text().splitlines())
    observed = entries(Path(sys.argv[1]).read_text().splitlines())
    changed = [k for k in sorted(expected.keys() | observed.keys())
               if expected.get(k) != observed.get(k)]
    if changed:
        raise SystemExit("Different or missing results for\n" + "\n".join(changed))
    print(f"All {len(expected)} file results match, including the recorded proof failures.")
