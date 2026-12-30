"""Usage: python -B pin_parity_31_leaves.py <fresh directory below prep31/3>
Finish the seed field join and follow the remaining K83 leaves in saved captures.
"""
import json
import sys
from pathlib import Path
from pin_port_bounds import Flat
from pin_direct_2_compare import read, write

base = Path("E:/ledgr-tmp/pin-port-all")
root = base / "prep31"
out = Path(sys.argv[1])
assert out.resolve().parent == root / "3"
out.mkdir(parents=True)


def save(name, rows):
    write(out / (name + ".csv"), rows, list(rows[0]))


def one(rows):
    x, = rows
    return x


def seeds(arm):
    rows = read(root / "2" / arm / "fields.csv")
    d = {(x["fold_seq"], x["window"], x["candidate_label"] if x["window"] == "train" else "test_run",
          x["metric"]): x["regenerated"] for x in rows}
    assert len(d) == len(rows) == 54
    return d


a, b = seeds("pin"), seeds("integrated")
rows = []
for r in read(base / "prep23/review-2/walk/keyed_values.csv"):
    if r["field"] == "execution_seed":
        k = tuple(r["key"].split(";"))
        assert a[k] == r["pin"] != r["integrated"] == b[k] == r["prior"]
        rows.append(dict(key=r["key"], pin=a[k], integrated=b[k], state="attributed difference",
                         owner="Cut 52 LDG-3378:25843-25846, Cut 54 LDG-3394/3398:26892,27143-27149"))
assert len(rows) == 54
save("seed_join", rows)


def diagnostic(group, path, candidate, seq):
    row = one(x for x in group[path]["sweep"] if x["candidate_row"] == candidate)
    flat = Flat(row["diagnostics"])
    d = flat.value()
    assert flat.i == len(flat.s)
    ids = d["diagnostic_seq"]
    j = one(i for i, v in enumerate(ids if isinstance(ids, list) else [ids]) if v == seq)
    return {f: v[j] if isinstance(v, list) else v for f, v in d.items()
            if f not in ("feature_identity", "detail")}


def norm(ts):
    return ts.replace(".000000Z", "Z")


def decision(group, d):
    check = lambda x: x["run_id"] == "a0-dense_risk_features-tight" and norm(x["ts_utc"]) == d["ts_utc"]
    row = one(x for x in group["run"]["run_diagnostics"] if check(x) and x["stage"] == "decision"
              and x["instrument_id"] == d["instrument_id"])
    e = one(x for x in group["run"]["equity_curve"] if check(x))
    value = min(float(row["target_before_risk"]), .3 * float(e["equity"]) / float(row["price"]))
    assert float(row["target_before_risk"]) == d["target_before_risk"] == 30
    assert value == float(row["target_after_risk"])
    return row["diagnostic_seq"], e["equity"], row["price"], value


previous = {(x["workload"],x["path"],x["key"]) for x in read(base / "prep23/4/comparison/price_sources.csv")}
assert len(previous) == 26
checked, reused = [], set()
for x in read(base / "prep18/K83_payload_leaves.csv"):
    if x["standing"] != "different":
        continue
    w, path, cand, seq, field = (x[f] for f in ("workload","path","candidate_row","diagnostic_seq","field"))
    seq = int(float(seq))
    k = (w, path, f"{cand};{seq}")
    if k in previous:
        assert field == "price"
        reused.add(k)
        continue
    data = json.loads((base / "prep22/capture" / (w + "_tables.json")).read_bytes())
    pin, now = (diagnostic(data[side], path, cand, seq) for side in ("oracle","now"))
    assert all(pin[f] == now[f] for f in ("instrument_id","ts_utc","stage","mark_source","mark_age"))
    instrument, pulse = pin["instrument_id"], pin["ts_utc"]
    if field == "price":
        source = max((z for z in data["bars"][0] if z["instrument_id"] == instrument and
                      z["close"] is not None and norm(z["ts_utc"]) <= pulse), key=lambda z:z["ts_utc"])
        assert pin["mark_source"] in ("frozen_close","stale_close")
        raw = float(source["close"])
        old, new = round(raw,8), raw
        origin = source["ts_utc"]
        inputs = source["close"]
        owner = "Cut 44 LDG-3346 tickets.yml:22926-22936"
    else:
        assert field in ("target","target_after_risk") and pin["run_id"] == now["run_id"] == "tight"
        l, r = decision(data["oracle"],pin), decision(data["now"],now)
        assert l[0] == r[0] and l[2] == r[2]
        origin = "a0-dense_risk_features-tight/decision/" + l[0]
        inputs = "min(30,0.3*equity/" + l[2] + "), equity pin=" + l[1] + ", integrated=" + r[1]
        old, new = l[3], r[3]
        owner = "Cut 44 LDG-3346/3347 tickets.yml:13041, K35"
    ok = old == pin[field] == float(x["recorded"]) != float(x["current"]) == now[field] == new
    checked.append(dict(workload=w,path=path,candidate_row=cand,diagnostic_seq=seq,field=field,
                        instrument=instrument,pulse=pulse,mark=pin["mark_source"],age=pin["mark_age"],
                        source=origin,inputs=inputs,pin=pin[field],pin_rule=old,integrated=now[field],
                        integrated_rule=new,state="attributed difference" if ok else "not reproduced",
                        owner=owner if ok else ""))
    if not ok:
        save("stop",checked[-1:])
        raise SystemExit("Possible behavioural difference")
assert reused == previous and len(checked)==30
save("keyed_values",checked)
save("guards",[dict(field=f,original=z["integrated"],changed=z["integrated"]+1,
                    detected=z["integrated_rule"]!=z["integrated"]+1)
               for f in ("price","target") for z in [next(x for x in checked if x["field"]==f)]])
