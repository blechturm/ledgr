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
runs=["K19","K26","K20","K28-keyed","K32-target","K34","K38","K40","K46","typed-ordered","payload-guarded"]
columns=read(base/"prep34/columns/check9-corrected/columns.csv")
for row in columns:
    for name in ("leaves","unresolved","unavailable","witness"):
        row["first_pass_"+name]=row.pop(name)
index={r["id"]:dict(r,first_pass_owner=r["owner"]) for r in columns}
visible=read(root/"visible-notes/cells.csv")
operand_file=Path("E:/ledgr-tmp/parity-check-9/inputs.csv")
conditional={row["column_id"] for row in read(operand_file)}
assert len(conditional)==34
visible_by_id={key:[x for x in visible if x["id"]==key] for key in {x["id"] for x in visible}}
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
        extra=visible_by_id.get(k,[])
        if extra:
            assert len(extra)==2*int(r["differing_keys"]) and all(
                x["state"]=="reproduced" and float(x["replayed"])==float(x["expected"]) for x in extra)
            owners=sorted({x["owner"] for x in extra})
            r["state"]="confirmed attribution" if all(owners) else "unresolved observed difference"
            r["owner"]=" | ".join(owners)
        old=index[k]["state"]
        index[k].update(state=r["state"],owner=r["owner"],second_pass="visible-notes/cells.csv" if extra else name+"/columns.csv",
                        prior_state=old,pin_failed=r.get("pin_failed","0"),integrated_failed=r.get("integrated_failed","0"),
                        second_pass_reason=("reproduced on both sides; no named owner for rejection comparison" if extra and not r["owner"] else "ordering owner open" if not extra and r.get("ordering_owner_open")=="TRUE" else
                          "rule not rebuilt for all differing keys or members" if r["state"]!="confirmed attribution" else
                          "both sides reproduced on every differing key"))
        updates.append(r)
        if r["state"]=="confirmed attribution":
            if numeric:
                assert all(x["state"]=="reproduced" for x in (extra or proof) if x["id"]==k)
            else:
                assert all(x["state"]=="confirmed attribution" for x in proof if x["id"]==k)
        else:
            group=extra or [x for x in proof if x["id"]==k]
            if extra:
                unlinked={x["key"] for x in proof if x["id"]==k and x["state"]=="no rule found"}
                group=[x for x in extra if x["key"] in unlinked]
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
                    failed_side="none; rule not found or ordering/member ownership open",source="visible-notes/cells.csv" if extra else name+"/"+
                     ("cells.csv" if numeric else "members.csv")))
assert len(updates)==303
for r in index.values():
    r["evidence_label"]=("conditional witness: differing recorded non-price operands" if r["id"] in conditional
                         else "conditional witness: recorded rejection keys" if r["id"]=="284"
                         else "other")
    r.setdefault("second_pass","not in the 303-column second-pass population")
    r.setdefault("prior_state",r["state"])
    r.setdefault("pin_failed","0");r.setdefault("integrated_failed","0")
    r.setdefault("second_pass_reason","first-pass result retained")
rows=list(index.values())
counts=Counter(r["state"] for r in rows)
assert counts=={"confirmed attribution":363,"unresolved observed difference":116,"unavailable evidence":20}
def save(name,rs):
    fields=list(dict.fromkeys(k for r in rs for k in r))
    write(out/(name+".csv"),rs,fields)
save("first_pass_columns",columns)
save("columns",rows)
save("unresolved",[x for x in rows if x["state"]=="unresolved observed difference"])
save("examples",examples)
replacement={(x["id"],x["key"],x["arm"]):x for x in visible}
save("numeric_cells",[dict(x,**replacement.get((x["id"],x["key"],x["arm"]),{})) for x in cells])
save("members",members)
save("guards",guards)
counts=Counter((r["kind"],r["state"],index[r["id"]]["evidence_label"]) for r in updates)
save("counts",[dict(kind=k[0],state=k[1],evidence_label=k[2],columns=n) for k,n in counts.items()])
save("conditional_witnesses",[r for r in rows if r["evidence_label"].startswith("conditional witness")])
save("failed_replays",[dict(kind="all completed numeric kinds",failed_columns=0,pin_failed=0,integrated_failed=0)])
save("inputs",[dict(file="prep34/second/visible-notes/cells.csv",sha256=hashlib.sha256((root/"visible-notes/cells.csv").read_bytes()).hexdigest())]+[dict(file=str((root/name/file).relative_to(base)),sha256=hashlib.sha256((root/name/file).read_bytes()).hexdigest())
               for name in runs for file in ("columns.csv","cells.csv" if name.startswith("K") else "members.csv")])
print(Counter(r["state"] for r in rows))
print(Counter(replacement.get((x["id"],x["key"],x["arm"]),x)["state"] for x in cells))
print(Counter((x["kind"],x["state"]) for x in members))
