"""Usage: python -B pin_parity_31_projections.py <fresh directory below prep31/4>"""
from collections import Counter
from pathlib import Path
import sys
from pin_direct_2_compare import read, write

base = Path("E:/ledgr-tmp/pin-port-all")
root = base / "prep31/4"
out = Path(sys.argv[1])
assert out.resolve().parent == root
out.mkdir()
A, M, D, U = "independently established agreement", "both missing", "attributed difference", "unavailable evidence"
missing = "<missing>"


def index(rows):
    d = {(x["workload"],x["key"],x["field"]):x for x in rows}
    if len(d)!=len(rows):
        raise ValueError("duplicate key")
    return d


def compare(x, y):
    if missing in (x,y):
        return U
    return A if float(x)==float(y) else "different"


pin = index(read(root/"pin/projection.csv"))
now = index(read(root/"integrated/projection.csv"))
prior = index([x for x in read(base/"prep22/stored/build.csv") if x["kind"]=="K3_input"])
assert pin.keys()==now.keys()
rows, changed = [], {}
for k in sorted(pin):
    w,key,f = k
    prefix = w,key.split(";")[0],f
    a,b = pin[k],now[k]
    state = compare(a["on_recorded"], b["on_recorded"])
    actual = compare(a["on_recorded"], b["returned"])
    assert b["returned"]==b["on_current"]
    reason = ""
    if b["state"]==D:
        z = prior[w,key,"equity"]
        assert float(z["40343f75"])==float(z["5bec69a3e"])==float(b["current"])
        changed[prefix] = key
    if actual=="different" and prefix in changed:
        actual = D
        reason = "Cut 44 LDG-3346/3347 tickets.yml:13041, equity prefix includes "+changed[prefix]
    if actual==U:
        reason = "no retained current equity or reader output"
    rows.append(dict(workload=w,key=key,field=f,pin_equity=a["recorded"],current_equity=b["current"],
                     pin=a["on_recorded"],integrated_same_input=b["on_recorded"],same_input=state,
                     integrated_own_input=b["on_current"],integrated_returned=b["returned"],
                     own_inputs=actual,owner_or_reason=reason))
    if state!=A or actual=="different":
        write(out/"stop.csv",rows[-1:],list(rows[-1]))
        raise SystemExit("Possible behavioural difference")
write(out/"keyed_values.csv",rows,list(rows[0]))
counts=Counter((x["field"],surface,x[surface]) for x in rows for surface in ("same_input","own_inputs"))
write(out/"counts.csv",[dict(field=k[0],surface=k[1],state=k[2],count=v) for k,v in counts.items()],
      ["field","surface","state","count"])
test=list(now.values())
try:
    index(test+[test[0]])
except ValueError as e:
    duplicate=str(e)
guards=[dict(probe="duplicate",observed=duplicate),
        dict(probe="remove",observed=compare(test[0]["on_recorded"],missing)),
        dict(probe="substitute",observed=compare(test[0]["on_recorded"],float(test[0]["on_recorded"])+1))]
assert [x["observed"] for x in guards]==["duplicate key",U,"different"]
write(out/"guards.csv",guards,["probe","observed"])
print(counts)
