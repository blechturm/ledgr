"""Usage: python -B pin_direct_4_public.py [--guards] after --traced and --plain exports."""
import csv
import json
import sys
from pathlib import Path
from collections import Counter
from pin_direct_2_compare import read, write

base = Path("E:/ledgr-tmp/pin-port-all/prep23")
root = base / "review-1"
out = root / "public"
assert sys.argv[1:] in ([], ["--guards"])
keys = {"sweep": ["candidate_id"], "sweep_attrs": ["attribute"],
        "sweep_returns": ["candidate_id", "ts_utc"], "sweep_trades": ["candidate_id", "seq"]}
rows = []
paths = {f.parent.relative_to(base / "4/integrated") for f in (base / "4/integrated").glob("*/*/workers.csv")}
assert len(paths) == 7
for arm in ("plain", "traced"):
    assert {f.parent.relative_to(root / arm) for f in (root / arm).glob("*/*/sweep.csv")} == paths


def indexed(records, tab):
    data = {}
    for row in records:
        key = tuple(row[j] for j in keys[tab])
        if key in data:
            raise ValueError("Duplicate public key")
        data[key] = row
    return data


def values(folder, tab):
    types = {x["field"]: x["type"] for x in read(folder / (tab + "-types.csv"))}
    with (folder / (tab + ".csv")).open(encoding="utf-8", newline="") as fp:
        reader = csv.DictReader(fp)
        assert list(types) == reader.fieldnames
        return types, indexed(reader, tab)


def fields(tab, types, x, y):
    for key in sorted(x.keys() | y.keys()):
        for j in types:
            if j in keys[tab]:
                continue
            a, b = x.get(key, {}).get(j), y.get(key, {}).get(j)
            state = "difference" if a != b else "both missing" if a == "<missing>" else "agreement"
            yield dict(key=json.dumps(key), field=j, type=types[j], traced=a, plain=b, state=state)


def guards():
    folder = out / "guards"
    folder.mkdir()
    path = Path("fe_bar_native/implicit_w2")
    tab = "sweep_returns"
    types, x = values(root / "traced" / path, tab)
    original = read(root / "plain" / path / (tab + ".csv"))
    results = []
    for name in ("substitution", "removal", "duplicate"):
        test = original.copy()
        if name == "substitution":
            test[0] = dict(test[0], equity=str(float(test[0]["equity"]) + 1))
        elif name == "removal":
            del test[0]
        else:
            test.append(test[0])
        write(folder / (name + ".csv"), test, list(types))
        try:
            y = indexed(test, tab)
        except ValueError as exc:
            assert name == "duplicate" and str(exc) == "Duplicate public key"
            observed = str(exc)
        else:
            bad = [v for v in fields(tab, types, x, y) if v["state"] == "difference"]
            assert name != "duplicate" and len(bad) == (1 if name == "substitution" else 3)
            assert {v["key"] for v in bad} == {json.dumps([original[0][j] for j in keys[tab]])}
            observed = ", ".join(v["field"] for v in bad)
        results.append(dict(path=path.as_posix(), table=tab, probe=name, observed=observed))
    write(folder / "results.csv", results, list(results[0]))


counts = []
for path in sorted(paths):
    for name in ("diagnostics.csv", "closed.csv", "status.csv"):
        assert (base / "4/integrated" / path / name).read_bytes() == (root / "traced" / path / name).read_bytes()
    for tab in keys:
        left, x = values(root / "traced" / path, tab)
        right, y = values(root / "plain" / path, tab)
        assert left == right
        count = Counter()
        for v in fields(tab, left, x, y):
            rows.append(dict(workload=path.parts[0], path=path.parts[1], table=tab, **v))
            if v["state"] == "difference":
                out.mkdir(exist_ok=True)
                write(out / "stop.csv", rows[-1:], list(rows[-1]))
                raise SystemExit("Possible behavioural difference " + str((path, tab, v["key"], v["field"])))
            count[v["state"]] += 1
        counts.append(dict(workload=path.parts[0], path=path.parts[1], table=tab, keys=len(x),
                           agreement=count["agreement"], both_missing=count["both missing"], different=0))
if sys.argv[1:]:
    assert rows == read(out / "values.csv")
    assert [{k: str(v) for k, v in row.items()} for row in counts] == read(out / "counts.csv")
else:
    out.mkdir()
    write(out / "values.csv", rows, list(rows[0]))
    write(out / "counts.csv", counts, list(counts[0]))
guards()
print(sum(r["keys"] for r in counts), Counter(r["state"] for r in rows))
