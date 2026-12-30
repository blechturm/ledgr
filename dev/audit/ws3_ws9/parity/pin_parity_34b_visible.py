"""Usage: python -B pin_parity_34b_visible.py <fresh directory under prep34/second>
Replay the eight remaining numeric columns from retained rows.
"""
from datetime import date
import json
from pathlib import Path
import sys
from pin_direct_2_compare import read, write

BASE = Path("E:/ledgr-tmp/pin-port-all")
ROOT = BASE / "prep34/second"
out = Path(sys.argv[1])
assert out.resolve().parent == ROOT
prior = read(ROOT / "report-verified/numeric_cells.csv")
posting = "Cut 57 WS111 e8287b3bd LDG-3417/3419/3422 integration tickets.yml:28699,28873,29036; contracts.md:1445-1450; cut57_design.md:110-132"
seed_owner = "Cut 54 b41c7aeea LDG-3394/3398 tickets.yml:27127-27147; contracts.md native parameter identity"
price_owner = "Cut 44 LDG-3346/3347 tickets.yml:22926-22936,23011-23022"
ids = {"10", "11", "13", "14", "272", "273", "274", "284"}


def fmix(h):
    h = ((h ^ (h >> 16)) * 2246822507) & 0xffffffff
    h = ((h ^ (h >> 13)) * 3266489909) & 0xffffffff
    return h ^ (h >> 16)


def capture(name, folder="capture"):
    return json.loads((BASE / "prep22" / folder / (name + "_tables.json")).read_bytes())


def block(data, arm, acquisition):
    ledger = data[arm]["run"]["ledger_events"]
    keys = range(5, 7) if acquisition else range(10, 18)
    rows = [e for e in ledger if int(e["event_seq"]) in keys]
    assert len(rows) == len(keys) and len({e["ts_utc"] for e in rows}) == 1
    # In these equal-entitlement blocks the distinct parents settle the
    # integrated ordering before the remaining tie-breakers can apply.
    assert len({e["instrument_id"] for e in rows}) == len(rows)
    ordered = sorted(rows[::-1], key=lambda e: e["source_fact_id" if arm == "oracle" else "instrument_id"])
    assert ordered == rows
    result = {}
    for e in ordered:
        if acquisition:
            mark = next(b for b in data["bars"][0] if b["instrument_id"] == e["instrument_id"] and
                        b["ts_utc"].replace(".000000Z","Z") == e["mark_source_ts_utc"].replace(".000000Z","Z"))
            price = float(mark["close"])
            if arm == "oracle":
                price = round(price, 8)
            cash = float(e["qty"]) * price - float(e["fee"])
        else:
            price = None
            cash = float(e["entitled_quantity"]) * float(e["gross_cash_per_parent_unit"])
        result[e["event_seq"]] = (e["instrument_id"], price, cash)
    return result


acq, div = (capture(w, "fact-endpoints") for w in ("s4_acq_held", "s4_dividend_mixed"))
blocks = {(w, arm): block(d, arm, is_acq) for w,d,is_acq in
          (("s4_acq_held",acq,True),("s4_dividend_mixed",div,False)) for arm in ("oracle","now")}
for w in ("s4_acq_held","s4_dividend_mixed"):
    assert sorted(blocks[w,"oracle"].values()) == sorted(blocks[w,"now"].values())

dense = capture("dense_risk_features")
tight = capture("tight_cash")
rejections = {}
for arm in ("oracle","now"):
    cash = 100.0
    positions = dict(A=0,B=0,C=0)
    diag = tight[arm]["run"]["run_diagnostics"]
    for day,plan in zip((6,8,10,12), (dict(A=3,B=2,C=2),dict(A=0,C=3),dict(A=5,B=4,C=4),dict(B=0))):
        for instrument in sorted(plan, key=lambda x:(plan[x]>=positions[x],x)):
            row = next(r for r in diag if r["stage"]=="execution" and r["instrument_id"]==instrument and
                       r["execution_ts_utc"].startswith(f"2021-01-{day:02d}"))
            bar = next(r for r in tight["bars"][0] if r["instrument_id"]==instrument and
                       r["ts_utc"].startswith(f"2021-01-{day:02d}"))
            price = float(bar["open"])
            if arm=="oracle":
                price = round(price,8)
            delta = -(plan[instrument]-positions[instrument])*price
            refused = cash + delta < 0
            assert refused == (row["reason_code"]=="insufficient_cash")
            if refused:
                rejections[arm,row["diagnostic_seq"]] = (price, bar["open"], bar["ts_utc"])
            else:
                cash += delta
                positions[instrument] = plan[instrument]

results = []
for r in prior:
    if r["id"] not in ids:
        continue
    arm = "oracle" if r["arm"]=="pin" else "now"
    rid,key,*_ = r["key"].split(";")
    raw,bar_time,location="","",""
    if r["id"] in {"272","273","274"}:
        w=r["case"].split("/")[0]
        _,price,cash=blocks[w,arm][key]
        value = price if r["kind"]=="K46" else cash
        owner,rule=posting,"entitlement block sorted by fact ID or parent, then recorded posting arithmetic"
    elif r["id"]=="284":
        if (arm,key) in rejections:
            value,raw,bar_time=rejections[arm,key]
            location=("7f65733f:R/snapshot_adapters.R:123-127; R/cost-model.R:415-432" if arm=="oracle"
                      else "5bec69a3e:R/snapshot_adapters.R:127-129,153-156; R/cost-model.R:401-416")
        else:
            value=float(r["replayed"])
        owner,rule=price_owner,"session open under own import and booking rule, conditional on recorded rejection key"
    elif rid.endswith("-loose"):
        seed = int(next(x["execution_seed"] for x in dense[arm]["sweep_w1"]["sweep"] if x["candidate_id"]=="loose"))
        derived = (1478138463310 if arm=="oracle" else 1789470331) % 2147483647 + 1
        assert seed==derived
        if r["kind"] in {"K32","K34"}:
            row=next(x for x in dense[arm]["run"]["run_diagnostics"] if x["run_id"]==rid and x["diagnostic_seq"]==key)
            key=row["ts_utc"]
        pulse=(date.fromisoformat(key[:10])-date(2020,1,1)).days+1
        value=-5.0 if (fmix(fmix(seed)^pulse)%2147483647+1)%2==0 else 0.0
        owner,rule=seed_owner,"recorded candidate seed and pulse rule 2 for flat BBB"
    else:
        value=float(r["replayed"])
        owner,rule=price_owner,"existing exact own-equity risk-cap replay"
    assert value==float(r["expected"]), (r["id"],r["key"],r["arm"])
    results.append(dict(id=r["id"],kind=r["kind"],case=r["case"],key=r["key"],arm=r["arm"],field=r["field"],
                        expected=r["expected"],replayed=repr(value),state="reproduced",owner=owner,rule=rule,raw_open=raw,bar_time=bar_time,rule_location=location))
assert len(results)==146
out.mkdir()
write(out/"cells.csv",results,list(results[0]))
print("Reproduced all 146 side values across the eight columns")
