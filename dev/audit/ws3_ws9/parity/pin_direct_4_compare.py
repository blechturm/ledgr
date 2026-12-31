"""Usage: python -B pin_direct_4_compare.py <prep23/4> <fresh-output-name>"""
import collections
import json
import sys
from pathlib import Path
from pin_port_bounds import Flat
from pin_direct_2_compare import read, write, indexed, same

base = Path(sys.argv[1])
out = base / sys.argv[2]
assert base.resolve() == Path("E:/ledgr-tmp/pin-port-all/prep23/4").resolve() and out.resolve().parent == base.resolve()
out.mkdir()
old = base.parent.parent
A, M, D, U, T = ("independently established agreement", "both missing",
                 "attributed difference", "unavailable evidence", "untested behaviour")
unknown = "possible behavioural difference"
fields = ("workload", "path", "table", "key", "field")
coords = {"ledger": "event_seq", "fills": "event_seq action", "equity": "ts_utc",
          "balances": "pulse instrument_id", "lots": "pulse instrument_id fifo",
          "decisions": "pulse instrument_id", "diagnostics": "diagnostic_seq"}


def save(name, rows):
    write(out / (name + ".csv"), rows, list(rows[0]))


def index(rows, columns):
    z = {tuple(r[k] for k in columns.split()): r for r in rows}
    assert len(z) == len(rows)
    return z


def retained(d):
    result = {}
    for r in read(d / "diagnostics.csv"):
        f = Flat(r["diagnostics"])
        x = f.value()
        assert f.i == len(f.s)
        if not x:
            continue
        seq = x["diagnostic_seq"]
        for i, s in enumerate(seq if isinstance(seq, list) else [seq]):
            k = r["candidate_row"], str(int(s))
            assert k not in result
            result[k] = {j: v[i] if isinstance(v, list) else v for j, v in x.items()}
    return result


def cell(value, typ):
    if value is None or value == "<missing>":
        return dict(value="<missing>", missing="TRUE", type=typ)
    return dict(value=str(value), missing="FALSE", type=typ)


proof = index([r for r in read(old / "prep22/replay/pin.csv") if r["kind"] == "K86"], "workload path key")
prices = index(read(old / "prep18/K83_payload_leaves.csv"), "workload path candidate_row diagnostic_seq field")
types = index(read(base / "integrated-trace/inventory.csv"), "workload path candidate_row kind field")
left, right, prior, owners, marks = [], [], {}, {}, []
for file in sorted((base / "pin").glob("*/*/diagnostics.csv")):
    folder = file.parent
    w, path = folder.parent.name, folder.name
    pin = retained(folder)
    new = retained(base / "integrated" / w / path)
    assert pin.keys() == new.keys()
    trades = index(read(folder / "closed.csv"), "candidate_row seq")
    now = index(read(base / "integrated" / w / path / "closed.csv"), "candidate_row seq")
    assert trades.keys() == now.keys()
    bars = json.loads((old / "prep22/capture" / (w + "_tables.json")).read_bytes())["bars"][0]
    for cand in ("1", "2"):
        for tab, cols in coords.items():
            src = Path(w, path, cand, tab + ".csv")
            key_fields = cols.split()
            rows = index(read(base / "integrated-trace" / src), cols)
            prev = base / "prior-trace" / src
            previous = index(read(prev), cols) if prev.exists() else {}
            seq = 0
            for key, r in rows.items():
                stem = dict(workload=w, path=path, table=tab, key=";".join((cand, *key)))
                values = {}
                if tab == "diagnostics" and (cand, key[0]) in pin:
                    a, b = pin[cand, key[0]], new[cand, key[0]]
                    for j in a.keys() & b.keys() - {"run_id", "diagnostic_seq"}:
                        typ = types[w, path, cand, tab, j]["type"]
                        assert same(cell(r[j], typ), cell(b[j], typ))
                        values[j] = cell(a[j], typ)
                    assert a["feature_identity_json"] is None and b["feature_identity"] is None
                    left.append(dict(stem, field="feature_identity", **cell(None, "JSON")))
                    right.append(dict(stem, field="feature_identity", **cell(None, "list")))
                    detail = json.loads(a["detail_json"])
                    assert detail == (b["detail"] or {})
                    for j, v in detail.items():
                        typ = "logical" if isinstance(v, bool) else "numeric" if isinstance(v, (float, int)) else "character"
                        z = v if typ != "logical" else str(v).upper()
                        left.append(dict(stem, field="detail." + j, **cell(z, typ)))
                        dest = b["detail"][j]
                        right.append(dict(stem, field="detail." + j, **cell(str(dest).upper() if typ == "logical" else dest, typ)))
                    if a["price"] != b["price"]:
                        prior_leaf = prices[w, path, cand, str(float(key[0])), "price"]
                        source = max((x for x in bars if x["instrument_id"] == a["instrument_id"] and
                                      x["ts_utc"].replace(".000000Z", "Z") <= a["ts_utc"] and x["close"] is not None),
                                     key=lambda x: x["ts_utc"])
                        if (float(source["close"]) == b["price"] == float(prior_leaf["current"])
                                and a["price"] == float(prior_leaf["recorded"])
                                and a["mark_source"] in ("frozen_close", "stale_close")):
                            owners[w, path, tab, stem["key"], "price"] = "Cut 44 LDG-3346 tickets.yml:22926-22936, pin R/snapshot_adapters.R:126"
                            marks.append(dict(stem, instrument=a["instrument_id"], mark=a["mark_source"], age=a["mark_age"],
                                              pulse=a["ts_utc"], source=source["ts_utc"], raw=source["close"],
                                              pin=repr(a["price"]), integrated=repr(b["price"])))
                if tab == "fills" and r["action"] == "CLOSE":
                    seq += 1
                    a, b = trades[cand, str(seq)], now[cand, str(seq)]
                    assert r["ts_utc"] == b["close_ts_utc"] and float(r["realized_pnl"]) == float(b["realized_pnl"])
                    assert a["trade_seq"] == b["trade_seq"] == str(seq)
                    values["ts_utc"] = cell(a["close_ts_utc"], "POSIXct/POSIXt")
                    values["realized_pnl"] = cell(a["realized_pnl"], "numeric")
                    left.append(dict(stem, field="win_loss", **cell(a["win_loss"], "character")))
                    right.append(dict(stem, field="win_loss", **cell(b["win_loss"], "character")))
                    proof_key = "candidate_id={candidate_id};trade_seq={trade_seq};seq={seq}".format(**a)
                    z = proof[w, path, proof_key]
                    if (z["state"] == D and z["exact"] == "TRUE" and float(a["realized_pnl"]) == float(z["recorded"])
                            and float(b["realized_pnl"]) == float(z["current"])):
                        owners[w, path, tab, stem["key"], "realized_pnl"] = "Cut 44 LDG-3346/3347 tickets.yml:13041, prep22 K86 " + proof_key
                for j, v in r.items():
                    if j in key_fields or j in ("run_id", "event_id"):
                        continue
                    typ = types[w, path, cand, tab, j]["type"]
                    # No value is credited for unused sparse diagnostic storage slots.
                    if tab == "diagnostics" and j not in values and v == "<missing>":
                        continue
                    right.append(dict(stem, field=j, **cell(v, typ)))
                    if j in values:
                        left.append(dict(stem, field=j, **values[j]))
                    if key in previous:
                        prior[w, path, tab, stem["key"], j] = cell(previous[key][j], typ)
            if tab == "fills":
                assert seq == sum(k[0] == cand for k in trades)
            if tab == "diagnostics":
                assert all((s,) in rows for c, s in pin if c == cand)
save("price_sources", marks)
save("pin_endpoints", left)
save("worker_endpoints", right)
ref = indexed(left)


def compare(values, name):
    current = indexed(values)
    result = []
    for k in sorted(ref.keys() | current.keys()):
        x, y, z = ref.get(k), current.get(k), prior.get(k)
        why = who = ""
        if not x or not y:
            state = U
            why = "no actual pin worker field at this key" if y else "integrated worker key absent"
        elif same(x, y):
            state = M if x["missing"] == "TRUE" else A
        else:
            if z and same(y, z):
                who = owners.get(k, "")
            state = D if who else unknown
        row = dict(zip(fields, k))
        for side, r in (("pin", x), ("integrated", y), ("prior", z)):
            row[side] = r["value"] if r else "<unavailable>"
            row[side + "_type"] = r["type"] if r else "<unavailable>"
        result.append(dict(row, state=state, owner=who, reason=why))
        if state == unknown:
            save(name, result)
            return state
    save(name, result)
    return result


results = compare(right, "keyed_values")
if isinstance(results, str):
    raise SystemExit(results)
counts = collections.Counter((r["workload"], r["path"], r["table"], r["state"]) for r in results)
save("state_counts", [dict(workload=w, path=p, kind=t, **{s: counts[w, p, t, s] for s in (A, M, D, U, T)})
                      for w, p, t in sorted({k[:3] for k in counts})])
i = next(i for i, row in enumerate(right) if row["field"] == "realized_pnl" and tuple(row[k] for k in fields) in owners)
checks = []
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
        assert sum(r["state"] == U for r in result) == 1 + sum(r["state"] == U for r in results)
        result = U
    assert result == {"substitution": unknown, "removal": U, "duplicate": "Duplicated endpoint key"}[name]
    checks.append(dict(probe=name, **{k: right[i][k] for k in fields}, observed=result))
save("guards", checks)
print(collections.Counter(r["state"] for r in results))
