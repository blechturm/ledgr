"""Usage: python -B pin_direct_1_check.py <checkout> <fresh-out> <baseline> <union_values.csv>
Rerun the stored comparator, diff the evidence and check read-only inputs.
Also write the four-state counts by kind/workload and distinct physical cell.
"""
import collections
import csv
import hashlib
import pathlib
import subprocess
import sys

root, out, baseline, unions = map(pathlib.Path, sys.argv[1:])
root = root.resolve()
scratch = pathlib.Path("E:/ledgr-tmp/pin-port-all")
if (scratch / "prep20/review-1").resolve() not in out.resolve().parents:
    raise SystemExit("output outside comparison 1")
out.mkdir(parents=True, exist_ok=False)
here = root / "dev/audit/ws3_ws9/parity"


def write(name, rows, fields):
    with (out / name).open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)


def read(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


inputs = {"records": root.parent / "pin-outcomes-7f65733f", "pin_library": root.parent / "pin-lib-7f65733f",
          "pin_source": root.parent / "pin-src-7f65733f", "current_library": root.parent / "ws3-ws9-env/lib-40343f75",
          "prior_scratch": scratch / "prep13/restart"}
for group in ("session_14ff8296f22a2", "session_7f7472884e6c", "session_e25866f27eff",
              "attention6-final-2/capture", "prep15/fact-endpoints", "prep13/inventory-complete",
              "prep17/replay"):
    inputs[group] = scratch / group
for folder in scratch.glob("reconciliation-prep5-*"):
    if folder.is_dir():
        inputs[folder.name] = folder


def inventory():
    return [dict(input=name, path=f.relative_to(folder).as_posix(), bytes=f.stat().st_size,
                 modified=f.stat().st_mtime_ns) for name, folder in inputs.items()
            for f in sorted(folder.rglob("*")) if f.is_file()]


before = inventory()
write("readonly_before.csv", before, ["input", "path", "bytes", "modified"])
cmd = ["C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe", "--vanilla", str(here / "pin_direct_1_stored.R"),
       str(inputs["current_library"]), str(root), str(inputs["records"]), (out / "rerun").as_posix()]
result = subprocess.run(cmd, check=False)
after = inventory()
write("readonly_after.csv", after, ["input", "path", "bytes", "modified"])
if before != after:
    raise SystemExit("read-only input inventory changed")
if result.returncode:
    raise SystemExit(result.returncode)
diffs = []
for name in ("keyed_values.csv", "scope_counts.csv", "recorded_digests.csv", "current_sources.csv",
             "table_field_inventory.csv", "state_counts.csv", "s2_cost_chain_realized_pnl_rules.csv",
             "s2_cost_chain_unrealized_pnl_rules.csv"):
    a, b = (baseline / name).read_bytes(), (out / "rerun" / name).read_bytes()
    diffs.append(dict(file=name, baseline_sha256=hashlib.sha256(a).hexdigest(),
                      rerun_sha256=hashlib.sha256(b).hexdigest(), identical=a == b))
write("evidence_diff.csv", diffs, ["file", "baseline_sha256", "rerun_sha256", "identical"])
assert {d["file"] for d in diffs if not d["identical"]} <= {"keyed_values.csv","state_counts.csv"}
rows = read(out / "rerun/keyed_values.csv")
original = read(baseline / "keyed_values.csv")
for r in original:
    if r["both_missing"] == "TRUE":
        r["state"] = "both missing"
assert original == rows
counts = collections.Counter((r["kind"], r["workload"], r["state"]) for r in rows)
scope = {(r["kind"], r["workload"]) for r in read(out / "rerun/scope_counts.csv")}
hashes = read(unions)
assert len(hashes) == 47 and len({r["workload"] for r in hashes}) == 45
for r in hashes:
    scope.add(("feature_union_hash", r["workload"]))
    counts["feature_union_hash", r["workload"], r["state"]] += 1
states = ("independently established agreement", "attributed difference",
          "unavailable evidence", "untested behaviour", "both missing")
assert all((k, w) in scope and s in states for k, w, s in counts)
write("state_counts.csv", [dict(kind=k, workload=w, state=s, count=counts[k, w, s])
                           for k, w in sorted(scope) for s in states],
      ["kind", "workload", "state", "count"])
physical = {}
for r in rows:
    key = tuple(r[k] for k in ("workload", "path", "table", "key", "field"))
    if key in physical:
        assert all(physical[key][k] == r[k] for k in ("state", "recorded", "current", "both_missing"))
    physical[key] = r
write("physical_values.csv", list(physical.values()), list(rows[0]))
print("unchanged endpoints; read-only inventories identical; physical states",
      dict(collections.Counter(r["state"] for r in physical.values())))
