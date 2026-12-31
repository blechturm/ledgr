"""Usage: python -B pin_direct_2_check.py <pin-export> <current-export> <fresh-out>
Gutted endpoint, duplicate-key and missing-side probes on scratch CSVs only.
"""
import csv
import pathlib
import subprocess
import sys

pin, current, out = map(pathlib.Path, sys.argv[1:])
out.mkdir(parents=True, exist_ok=False)
with (current / "endpoints.csv").open(encoding="utf-8-sig", newline="") as f:
    reader = csv.DictReader(f)
    fields, rows = reader.fieldnames, list(reader)
script = pathlib.Path(__file__).with_name("pin_direct_2_compare.py")
results = []
for probe in ("one_unit", "duplicate", "missing_side"):
    changed = [dict(r) for r in rows]
    if probe == "one_unit":
        r = next(r for r in changed if r["path"] == "run" and r["table"] == "equity_curve" and r["field"] == "equity")
        r["value"] = format(float(r["value"]) + 1, ".17g")
    elif probe == "duplicate":
        changed.append(dict(changed[0]))
    else:
        changed.pop(0)
    source = out / (probe + "_source")
    source.mkdir()
    with (source / "endpoints.csv").open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(changed)
    target = out / probe
    process = subprocess.run([sys.executable, "-B", str(script), str(pin), str(source), target.as_posix()], capture_output=True, text=True)
    if probe == "missing_side":
        assert process.returncode == 0
        with (target / "keyed_values.csv").open(newline="") as f:
            assert sum(r["state"] == "unavailable evidence" for r in csv.DictReader(f)) == 1
    else:
        assert process.returncode != 0
        assert ("possible behavioural difference" if probe == "one_unit" else "Duplicated endpoint key") in process.stderr
    results.append(dict(probe=probe, observed="refused" if process.returncode else "one unavailable endpoint", expected_observed=True))
with (out / "guard_observations.csv").open("w", encoding="utf-8", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=list(results[0]))
    writer.writeheader()
    writer.writerows(results)
print(results)
