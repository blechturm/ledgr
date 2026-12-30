"""Usage: python -B pin_parity_34_verify.py <prep34/columns/verified> <fresh prep34/checks directory>
Validate the saved first-pass result and plant defects without extending it.
"""
import copy
import hashlib
import json
from pathlib import Path
import sys
from collections import Counter
import pin_parity_34_columns as m
from pin_direct_2_compare import read, write

source,out=map(Path,sys.argv[1:])
assert source.resolve()==m.BASE/"prep34/columns/verified" and out.resolve().parent==m.BASE/"prep34/checks"
out.mkdir(parents=True)
columns=read(source/"columns.csv")
assert len(columns)==499
assert Counter(x["state"] for x in columns)=={m.CONFIRMED:176,m.OPEN:303,m.UNAVAILABLE:20}
for row in read(source/"inputs.csv"):
    assert hashlib.sha256((m.BASE/row["file"]).read_bytes()).hexdigest()==row["sha256"]
examples=read(source/"examples.csv")
leaves=read(source/"leaves.csv")
for col in columns:
    detail=[x for x in leaves if x["id"]==col["id"]]
    state=m.OPEN if any(x["state"]==m.OPEN for x in detail) else m.UNAVAILABLE if any(x["state"]==m.UNAVAILABLE for x in detail) else m.CONFIRMED
    assert state==col["state"] and len(detail)==int(col["leaves"])
    e=[x for x in examples if x["id"]==col["id"]]
    relevant=[x for x in detail if x["state"]==state]
    assert len(e)==min(3,len(relevant))
    if state==m.OPEN:
        assert not col["owner"]
    else:
        assert all(not x["owner"] for x in detail if x["state"]==m.UNAVAILABLE)

prices={(x["workload"],x["path"],x["run_id"],x["table"],x["key"],x["arm"]):x
        for x in read(m.BASE/m.PRICE_FILE)}
c=next(x for x in columns if x["kind"]=="K18" and x["state"]==m.CONFIRMED)
data,_=m.capture(c["case"].split("/")[0])
pairs=m.column_pairs(c,data)
assert all(x["state"]==m.CONFIRMED for x in m.match_numeric(c,pairs,prices,{}))
probes=[]
# Change an actual endpoint and feed it to the same attribution matcher.
changed=copy.deepcopy(pairs)
j=next(i for i,(_,a,b,x,y) in enumerate(changed) if not m.same(x,y))
key,a,b,x,y=changed[j]
altered=str(float(y)+1)
b[c["column"]]=altered
changed[j]=(key,a,b,x,altered)
result=m.match_numeric(c,changed,prices,{})
assert any(x["state"]==m.OPEN for x in result)
probes.append(dict(result="numeric attribution",probe="changed integrated price",observed=m.OPEN))
removed=copy.deepcopy(pairs)
key,a,b,x,y=removed[j]
removed[j]=(key,a,{},x,m.ABSENT)
assert any(x["state"]==m.UNAVAILABLE for x in m.match_numeric(c,removed,prices,{}))
probes.append(dict(result="numeric attribution",probe="removed endpoint",observed=m.UNAVAILABLE))
try:
    m.index([a,a],list(a)[:1])
except ValueError:
    probes.append(dict(result="numeric attribution",probe="duplicate key",observed="duplicate key refused"))
else:
    raise AssertionError("duplicate was missed")

shapes={(x["workload"],x["path"]):x for x in read(m.BASE/m.SHAPE_FILE)}
c=next(x for x in columns if x["kind"]=="K81")
w,path=c["case"].split("/",1)
data,_=m.capture(w)
for side in ("oracle","now"):
    names=[x["attribute"] for x in data[side][path]["sweep_attrs"]]
    assert names==sorted(names)
bad=copy.deepcopy(shapes)
bad[w,path]["added"]=json.dumps(json.loads(bad[w,path]["added"])+["planted"])
try:
    m.match_compound(c,m.column_pairs(c,data),bad)
except AssertionError:
    probes.append(dict(result="attribute names",probe="changed name-set witness",observed="shape refused"))
else:
    raise AssertionError("shape defect missed")

unions=read(m.BASE/"prep34/unions/integrated/outcomes.csv")
cls="ledgr_strategy_tier3/ledgr_strategy_preflight_error/rlang_error/error/condition"
msg=("Strategy preflight classified this strategy as tier_3, so ledgr will not execute it. "
     "Unresolved symbol(s): kept. Reason: kept resolves to user data. Use params or a causal feature. "
     "Move external values into `params`, qualify package calls with `pkg::fn()`, or use ledgr's exported helpers. "
     "There is no force override on `ledgr_run()` or `ledgr_sweep()`.")
def admission(x):
    return x["stage"]=="experiment admission" and x["state"]=="refused" and x["class"]==cls and x["message"]==msg
assert len(unions)==2 and all(admission(x) for x in unions)
for x in unions:
    changed=dict(x,**{"class":"planted"})
    assert not admission(changed)
    probes.append(dict(result=x["workload"],probe="changed refusal class",observed="admission check failed"))
digests=read(m.BASE/"prep34/unions/pin-verified/digests.csv")
assert len(digests)==23 and all(x["recorded"]==x["regenerated"] for x in digests)
for x in read(m.BASE/"prep34/unions/pin-verified/guards.csv"):
    assert x["detected"]=="TRUE"
    probes.append(dict(result=x["workload"],probe=x["probe"],observed="union hash check failed"))

write(out/"guards.csv",probes,list(probes[0]))
counts=Counter((x["priority"],x["state"]) for x in columns)
write(out/"counts.csv",[dict(priority=k[0],state=k[1],columns=n) for k,n in counts.items()],
      ["priority","state","columns"])
owners=Counter(x["owner"] for x in columns if x["state"]==m.CONFIRMED)
write(out/"owners.csv",[dict(owner=k,columns=n) for k,n in owners.items()],["owner","columns"])
print("Verified 499 saved states and 91 input hashes; eight planted checks detected.")
