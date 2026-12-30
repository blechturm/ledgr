"""Usage: python -B pin_parity_31_join.py <fresh directory below prep31/5>"""
from collections import Counter
import json
from pathlib import Path
import sys
from pin_port_bounds import decode
from pin_direct_2_compare import read, write

base = Path("E:/ledgr-tmp/pin-port-all")
root = base / "prep31/5"
out = Path(sys.argv[1])
assert out.resolve().parent == root
out.mkdir()
A,M,D = "independently established agreement","both missing","attributed difference"
owner = "Cut 58 LDG-3437 tickets.yml:29279-29300, 67690c1ee"
tables = {"sweep":(), "sweep_returns":("ts_utc",), "sweep_trades":("trade_seq","seq")}
economic = {"equity","period_return","realized_pnl"}


def generated(folder):
    x = read(root / folder / "generated.csv")
    d = {r["label"]:(int(r["rsi_n"]),int(r["bb_n"]),float(r["k"])) for r in x}
    assert len(d)==len(set(d.values()))==len(x)==2
    return d


def indexed(rows, labels, tab):
    z = {}
    for x in rows:
        identity = labels[x["candidate_id"]]
        if tab=="sweep":
            f, s = decode(x["feature_params"]),decode(x["params"])
            assert (f["rsi_n"],f["bb_n"],s["k"])==identity
            assert x["feature_params"].count("A7:integer")==2 and "A7:numeric" in x["params"]
        key = (identity, *(x[k] for k in tables[tab]))
        if key in z:
            raise ValueError("duplicate identity")
        z[key] = x
    return z


def literal(a,b,field):
    if field in economic and None not in (a,b):
        return float(a)==float(b)
    return a==b


def save(name, records):
    write(out/(name+".csv"),records,list(records[0]))


pin, current = generated("pin-grid"),generated("integrated")
assert set(pin.values())==set(current.values())
witnesses = {(x["workload"],x["path"],x["table"],x["key"],x["column"]):x
             for x in read(base/"prep22/replay/pin.csv") if x["workload"] in ("fe_bar_native","fe_declared")}
joined = []
for w in ("fe_bar_native","fe_declared"):
    data = json.loads((base/"prep22/capture"/(w+"_tables.json")).read_bytes())
    prior = json.loads((base/"attention6-final-2/capture"/(w+"_tables.json")).read_bytes())
    for path in ("implicit","implicit_w2","reuse","reuse_w2"):
        for tab, cols in tables.items():
            original = read(root/"pin-grid"/f"{w}-{path}-{tab}.csv")
            left = indexed([{f:None if v=="<missing>" else v for f,v in x.items()} for x in original],pin,tab)
            right = indexed(data["now"][path][tab],current,tab)
            previous = indexed(prior["now"][path][tab],current,tab)
            assert left.keys()==right.keys()==previous.keys()
            for k, x in left.items():
                y = right[k]
                suffix = "".join(";"+c+"="+x[c] for c in cols)
                lookup = "candidate_id="+x["candidate_id"]+suffix
                fields = ["candidate_id"] if tab=="sweep" else list(x)
                for f in fields:
                    a,b = x[f],y[f]
                    assert b==previous[k][f]
                    reason = ""
                    if f=="candidate_id" and a!=b:
                        state,reason = D,owner
                    elif literal(a,b,f):
                        state = M if a is None else A
                    else:
                        z = witnesses.get((w,path,tab,lookup,f))
                        if (not z or z["state"]!=D or z["exact"]!="TRUE" or
                            not literal(a,z["recorded"],f) or not literal(b,z["current"],f)):
                            save("stop",[dict(workload=w,path=path,table=tab,key=lookup,field=f,pin=a,integrated=b)])
                            raise SystemExit("Possible behavioural difference")
                        state,reason = D,z["owner"]
                    joined.append(dict(workload=w,path=path,table=tab,rsi_n=k[0][0],bb_n=k[0][1],strategy_k=k[0][2],
                                       suffix=suffix,pin_label=x["candidate_id"],integrated_label=y["candidate_id"],
                                       field=f,pin=a,integrated=b,state=state,owner=reason))

save("keyed_values",joined)
counts = Counter((x["table"],"label" if x["field"]=="candidate_id" else "other",x["state"]) for x in joined)
save("counts",[dict(table=t,part=p,state=s,count=n) for (t,p,s),n in counts.items()])
print(counts)
guards = []
for name in ("duplicate","remove","wrong label","changed pnl"):
    test = [dict(x) for x in original]
    if name=="duplicate":
        test.append(test[0])
    elif name=="remove":
        del test[0]
    elif name=="wrong label":
        test[0]["candidate_id"] = "unknown"
    else:
        test[0]["realized_pnl"] = str(float(test[0]["realized_pnl"])+1)
    try:
        g = indexed(test,pin,"sweep_trades")
    except (ValueError, KeyError) as e:
        assert name in ("duplicate","wrong label")
        observed = type(e).__name__
    else:
        if name=="remove":
            assert len(left.keys()-g.keys())==1
            observed = "missing key"
        else:
            assert name=="changed pnl" and sum(not literal(g[k]["realized_pnl"],left[k]["realized_pnl"],
                                                           "realized_pnl") for k in g)==1
            observed = "different"
    guards.append(dict(probe=name,observed=observed))
save("guards",guards)
