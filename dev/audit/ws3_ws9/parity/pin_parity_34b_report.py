"""Usage: python -B pin_parity_34b_report.py <fresh prep34/second report directory>
Aggregate saved checks by original column ID. Earlier evidence is read only.
"""
import csv
import hashlib
from collections import Counter
from pathlib import Path
import sys
from pin_direct_2_compare import read,write

base=Path("E:/ledgr-tmp/pin-port-all")
root=base/"prep34/second";out=Path(sys.argv[1])
assert out.resolve().parent==root
out.mkdir()
runs=["K19","K26","K20","K28-keyed","K32-target","K34","K38","K40","K46","typed-guarded","payload-guarded"]
columns=read(base/"prep34/columns/verified/columns.csv")
index={r["id"]:dict(r) for r in columns}
updates=[];examples=[];guards=[];cells=[];members=[]
for name in runs:
    rows=read(root/name/"columns.csv")
    numeric=name.startswith("K")
    if numeric:
        proof=read(root/name/"cells.csv")
        assert not any(x["state"]=="replay failed" for x in proof)
        cells.extend(proof)
        guard=read(root/name/"guards.csv")
    else:
        proof=read(root/name/"members.csv")
        members.extend(proof)
        guard=read(root/name/"guards.csv")
    for g in guard:
        guards.append(dict(kind=rows[0]["kind"] if numeric else g["kind"],probe="changed recorded field" if numeric else g["probe"],
                           detected=g.get("detected",""),source=name+"/guards.csv"))
    for r in rows:
        k=r["id"]
        assert k in index and not any(x["id"]==k for x in updates)
        old=index[k]["state"]
        index[k].update(state=r["state"],owner=r["owner"],second_pass=name+"/columns.csv",
                        prior_state=old,pin_failed=r.get("pin_failed","0"),integrated_failed=r.get("integrated_failed","0"),
                        second_pass_reason=("ordering owner open" if r.get("ordering_owner_open")=="TRUE" else
                          "rule not rebuilt for all differing keys or members" if r["state"]!="confirmed attribution" else
                          "both sides reproduced on every differing key"))
        updates.append(r)
        if r["state"]=="confirmed attribution":
            if numeric:
                assert all(x["state"]=="reproduced" for x in proof if x["id"]==k)
            else:
                assert all(x["state"]=="confirmed attribution" for x in proof if x["id"]==k)
        else:
            group=[x for x in proof if x["id"]==k]
            candidates=[x for x in group if x["state"] not in ("reproduced","confirmed attribution")]
            if not candidates:
                candidates=group  # Both sides reproduce; event-order attribution remains open.
            unique={}
            for x in candidates:
                key=x["key"],x.get("member",x.get("field",""))
                unique.setdefault(key,[]).append(x)
            for i,(key,ls) in enumerate(list(unique.items())[:3],1):
                examples.append(dict(id=k,kind=r["kind"],case=r["case"],example=i,key=key[0],member=key[1],
                    pin=next((x.get("expected") for x in ls if x.get("arm")=="pin"),ls[0].get("pin","")),
                    integrated=next((x.get("expected") for x in ls if x.get("arm")=="integrated"),ls[0].get("integrated","")),
                    failed_side="none; rule not found or ordering/member ownership open",source=name+"/"+
                     ("cells.csv" if numeric else "members.csv")))
assert len(updates)==303
for r in index.values():
    r.setdefault("second_pass","not in the 303-column second-pass population")
    r.setdefault("prior_state",r["state"])
    r.setdefault("pin_failed","0");r.setdefault("integrated_failed","0")
    r.setdefault("second_pass_reason","first-pass result retained")
rows=list(index.values())
counts=Counter(r["state"] for r in rows)
assert counts=={"confirmed attribution":355,"unresolved observed difference":124,"unavailable evidence":20}
def save(name,rs):
    fields=list(dict.fromkeys(k for r in rs for k in r))
    write(out/(name+".csv"),rs,fields)
save("columns",rows)
save("unresolved",[x for x in rows if x["state"]=="unresolved observed difference"])
save("examples",examples)
save("numeric_cells",cells)
save("members",members)
save("guards",guards)
counts=Counter((r["kind"],r["state"]) for r in updates)
save("counts",[dict(kind=k[0],state=k[1],columns=n) for k,n in counts.items()])
save("failed_replays",[dict(kind="all completed numeric kinds",failed_columns=0,pin_failed=0,integrated_failed=0)])
save("inputs",[dict(file=str((root/name/file).relative_to(base)),sha256=hashlib.sha256((root/name/file).read_bytes()).hexdigest())
               for name in runs for file in ("columns.csv","cells.csv" if name.startswith("K") else "members.csv")])
print(Counter(r["state"] for r in rows))
print(Counter(x["state"] for x in cells))
print(Counter((x["kind"],x["state"]) for x in members))
