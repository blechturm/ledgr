"""Usage: python -B pin_direct_3_compare.py <prep23/3> <fresh-review-1-name> <prices.csv>"""
from collections import Counter
from pathlib import Path
import sys
from pin_direct_2_compare import indexed, same, read, write

A, M, D, U, T = ("independently established agreement", "both missing",
                 "attributed difference", "unavailable evidence", "untested behaviour")
base = Path(sys.argv[1])
review = base.parent / "review-1"
out = review / sys.argv[2]
assert base.resolve() == Path("E:/ledgr-tmp/pin-port-all/prep23/3").resolve() and out.resolve().parent == review.resolve()
out.mkdir()
left, right, prior = [read(base / (a + "-full") / "endpoints.csv") for a in ("pin", "integrated", "prior")]
pin, earlier = indexed(left), indexed(prior)
keys = ("workload", "path", "table", "key", "field")
roots = indexed(read(Path(sys.argv[3])))
assert len(roots) == 40
original = indexed(read(base / "comparison/keyed_values.csv"))
for k, proof in roots.items():
    assert proof["pin_exact"] == proof["integrated_exact"] == "TRUE"
    assert float(proof["pin_rule"]) == float(pin[k]["value"])
downstream = {
    "ledger_events": {"cash_delta", "fee"},
    "equity_curve": {"equity", "cash", "positions_value", "realized_pnl", "unrealized_pnl"},
    "reconciliation": {"cash_before", "recorded_final_cash", "virtual_final_cash", "actual_gross_exposure",
                       "intended_gross_exposure", "post_risk_gross_exposure"},
}
metrics = {"annualized_return", "volatility", "sharpe_ratio", "final_equity", "max_drawdown", "total_return"}


def attribution(k, x, y):
    table, key, field = k[-3:]
    if k in roots:
        z = roots[k]
        if float(x["value"]) == float(z["pin_rule"]) and float(y["value"]) == float(z["integrated_rule"]):
            return "Cut 44 LDG-3346/3347 tickets.yml:22926-22936,23011-23022", "price reproduced under both rules"
        return "", ""
    # Freeze the original set. Do not assign new discrepancies a cause by field.
    r = original.get(k)
    if not r or r["state"] != D or (x["value"], y["value"]) != (r["pin"], r["integrated"]):
        return "", ""
    if table == "wf_scores" and field == "execution_seed":
        return "Cut 54 LDG-3398 tickets.yml:27133-27149,27180-27184", "seed rule not regenerated"
    if field in downstream.get(table, ()) or (
            table == "wf_scores" and field == "metric_value" and key.split(";")[-1] in metrics):
        return "Cut 44 LDG-3346/3347 tickets.yml:13041 (downstream only)", "downstream of the demonstrated price differences, not replayed"
    return "", ""


def save(name, rows):
    write(out / (name + ".csv"), rows, list(rows[0]))


def compare(values, name):
    current = indexed(values)
    rows = []
    for k in sorted(pin.keys() | current.keys()):
        x, y, z = pin.get(k), current.get(k), earlier.get(k)
        why = who = ""
        if x is None or y is None:
            state = U
            why = "no pin field" if x is None else "no integrated row or field"
        elif same(x, y):
            state = M if x["missing"] == "TRUE" else A
        else:
            if z and same(y, z) and x["missing"] == y["missing"] == "FALSE":
                who, why = attribution(k, x, y)
            state = D if who else "possible behavioural difference"
        row = dict(zip(keys, k))
        for side, r in (("pin", x), ("integrated", y), ("prior", z)):
            row[side] = r["value"] if r else "<unavailable>"
            row[side + "_type"] = r["type"] if r else "<unavailable>"
        rows.append(dict(row, state=state, owner=who, reason=why))
        if state == "possible behavioural difference":
            save(name, rows)
            return state
    save(name, rows)
    return rows


rows = compare(right, "keyed_values")
if isinstance(rows, str):
    raise SystemExit(rows)
counts = Counter((r["workload"], r["table"], r["state"]) for r in rows)
split = Counter((r["table"],r["reason"]) for r in rows if r["state"] == D)
save("state_counts", [dict(workload=w, kind=t, **{s: counts[w, t, s] for s in (A, M, D, U, T)},
                           seeds=split[t,"seed rule not regenerated"],
                           prices_reproduced=split[t,"price reproduced under both rules"],
                           downstream_replayed=0, downstream_not_replayed=split[t,"downstream of the demonstrated price differences, not replayed"])
                      for w, t in sorted({k[:2] for k in counts})])
save("downstream", [r for r in rows if r["reason"].startswith("downstream")])
i = next(i for i, r in enumerate(right) if r["table"] == "equity_curve" and r["field"] == "equity")
probes = []
for name in ("substitution", "removal", "duplicate"):
    test = right.copy()
    if name == "substitution":
        test[i] = dict(test[i], value=str(float(test[i]["value"]) + 1))
    elif name == "removal":
        del test[i]
    else:
        test.append(test[i])
    save(name + "_inputs", test)
    try:
        result = compare(test, name)
    except ValueError as exc:
        if name != "duplicate" or str(exc) != "Duplicated endpoint key":
            raise
        result = str(exc)
    if name == "removal":
        assert sum(r["state"] == U for r in result) == 1 + sum(r["state"] == U for r in rows)
        result = U
    assert result == {"substitution": "possible behavioural difference", "removal": U,
                      "duplicate": "Duplicated endpoint key"}[name]
    probes.append(dict(probe=name, key=right[i]["key"], field="equity", observed=result))
save("guards", probes)
print(Counter(r["state"] for r in rows))
