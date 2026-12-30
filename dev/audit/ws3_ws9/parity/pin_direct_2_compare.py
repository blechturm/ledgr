"""Usage: python -B pin_direct_2_compare.py <pin-export> <current-export> <fresh-out>
Compare actual endpoints by unique key and exact value. Stop on any unowned
difference. Exported numeric strings round-trip their recorded doubles.
"""
import collections
import csv
import pathlib
import sys


def read(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def write(path, rows, fields):
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)


def indexed(rows):
    result = {}
    for r in rows:
        key = tuple(r[k] for k in ("workload", "path", "table", "key", "field"))
        if key in result:
            raise ValueError("Duplicated endpoint key")
        result[key] = r
    return result


def same(a, b):
    if a["missing"] == "TRUE" or b["missing"] == "TRUE":
        return a["missing"] == b["missing"]
    if a["type"] in ("numeric", "integer") and b["type"] in ("numeric", "integer"):
        return float(a["value"]) == float(b["value"])
    return a["value"] == b["value"]


def main():
    old, new, out = map(pathlib.Path, sys.argv[1:])
    if not out.as_posix().startswith("E:/ledgr-tmp/pin-port-all/prep20/review-1/"):
        raise ValueError("Output must be in comparison-2 scratch")
    out.mkdir(parents=True, exist_ok=False)
    left = indexed(read(old / "endpoints.csv"))
    right = indexed(read(new / "endpoints.csv"))
    rows = []
    for key in sorted(left.keys() | right.keys()):
        a, b = left.get(key), right.get(key)
        state = ("unavailable evidence" if a is None or b is None else
                 "both missing" if a["missing"] == b["missing"] == "TRUE" else
                 "independently established agreement" if same(a, b) else "possible behavioural difference")
        row = dict(zip(("workload", "path", "table", "key", "field"), key))
        row.update(recorded=a["value"] if a else "<unavailable>", current=b["value"] if b else "<unavailable>",
                   recorded_type=a["type"] if a else "<unavailable>", current_type=b["type"] if b else "<unavailable>",
                   both_missing=bool(a and b and a["missing"] == b["missing"] == "TRUE"), state=state, owner="",
                   reason="pin side never recorded" if a is None else "current side not retained" if b is None else "")
        rows.append(row)
        if state == "possible behavioural difference":
            write(out / "keyed_values.csv", rows, list(rows[0]))
            raise SystemExit("possible behavioural difference: stopped at " + repr(key))
    write(out / "keyed_values.csv", rows, list(rows[0]))
    counts = collections.Counter((r["path"], r["table"], r["state"]) for r in rows)
    write(out / "state_counts.csv", [dict(path=p, table=t, state=s, count=n) for (p, t, s), n in sorted(counts.items())],
          ["path", "table", "state", "count"])
    if len(rows) == 252 and all(r["state"] in ("independently established agreement", "both missing") for r in rows):
        coverage = [r for r in rows if r["table"] == "ledger_events" and r["field"] == "position_delta"]
        original = read(pathlib.Path("E:/ledgr-tmp/pin-port-all/prep18/ledger_delta_records.csv"))
        for path in ("attempt1", "run"):
            prior = [r for r in original if r["workload"] == "s5_recover_completion" and r["path"] == path]
            assert len(prior) == 1 and int(prior[0]["unavailable"]) == sum(r["path"] == path for r in coverage) == 4
        write(out / "delta_coverage.csv", coverage, list(rows[0]))
    print(dict(collections.Counter(r["state"] for r in rows)))


if __name__ == "__main__":
    main()
