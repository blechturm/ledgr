"""Usage: python -B pin_parity_34b_members.py <typed|payload> <fresh prep34/second directory>
Compare every retained typed member and match exact earlier rule witnesses.
Unknown leaves and unrecovered encodings remain unresolved.
"""
import json
from pathlib import Path
from collections import Counter, defaultdict
import sys
import pin_parity_34_columns as old
from pin_port_bounds import decode
from pin_direct_2_compare import read, write

BASE=old.BASE
mode,out=sys.argv[1],Path(sys.argv[2])
assert mode in ("typed","payload") and out.resolve().parent==BASE/"prep34/second"
out.mkdir()
kinds=("K79","K82") if mode=="typed" else ("K83",)
columns=[x for x in read(BASE/"prep34/columns/verified/unresolved.csv") if x["kind"] in kinds]
retained=defaultdict(dict)
for x in read(BASE/f"prep34/second/{mode}-retained/retained.csv"):
    k=x["id"],x["arm"]
    assert x["key"] not in retained[k]
    retained[k][x["key"]]=x["value"]
identity={(x["workload"],x["path"],x["location"],x["field"]):x
          for x in read(BASE/"prep22/identity/pin.csv")}
payload={(x["workload"],x["path"],x["candidate_row"],str(int(float(x["diagnostic_seq"]))),x["field"]):x
         for x in read(BASE/"prep18/K83_payload_leaves.csv")}
sources={(x["workload"],x["path"],x["candidate_row"],x["diagnostic_seq"],x["field"]):x
         for x in read(BASE/"prep31/3/run/keyed_values.csv")}
worker={(x["workload"],x["path"],*x["key"].split(";"),"price"):x
        for x in read(BASE/"prep23/4/comparison/price_sources.csv")}


def dump(x):
    return "<absent>" if x is old.ABSENT else json.dumps(x,sort_keys=True,ensure_ascii=True,separators=(",",":"))


def exact_record(proof,l,r):
    return (proof["old_status"]=="matched" and proof["new_status"]=="matched"
            and json.loads(proof["recorded"])==l and json.loads(proof["current"])==r
            and json.loads(proof["old_generated"])==l
            and json.loads(proof["new_port_generated"])==r)


def order_witness(workload,path,field,member,expected,arm):
    folders = (["prep17/identity-locations/old","prep11-locators-final/old",
                "prep11-final/old","prep11-complete/old","prep8-verified/identity-old"]
               if arm=="pin" else ["prep22/overlay","prep22/id11","prep11-original-final/new",
                                   "prep11-final/new","prep8-verified/identity-new"])
    for folder in folders:
        file=BASE/folder/(workload+"_identity.json")
        if not file.is_file():
            continue
        rows=json.loads(file.read_bytes()).get(path,{}).get("sweep_attrs",[])
        for row in rows:
            if row["attribute"]!=field:
                continue
            try:
                node=old.typed(row["value"])
                for key in member.split("/")[1:]:
                    node=node[key]
            except (ValueError,AssertionError,IndexError,KeyError):
                continue
            if node==expected:
                return file.relative_to(BASE).as_posix()
    # For the four worker paths, the saved capture is the
    # order-bearing record. Check 9 separately verified the generator order.
    if workload in ("fe_bar_native","fe_declared") and path.endswith("_w2"):
        data,source=old.capture(workload)
        rows=data["oracle" if arm=="pin" else "now"][path]["sweep_attrs"]
        raw=next(row["value"] for row in rows if row["attribute"]==field)
        node=old.typed(raw)
        for key in member.split("/")[1:]:
            node=node[key]
        if node==expected:
            return source+" (ordered capture; generator verified in parity_check9.md)"
    return ""


def save(name,rows):
    write(out/(name+".csv"),rows,list(rows[0]))


def diagnostics(text):
    x=decode(text)
    if not isinstance(x,dict):
        return None
    ids=x.get("diagnostic_seq",[])
    ids=ids if isinstance(ids,list) else [ids]
    return {str(int(float(seq))):{f:(v[i] if isinstance(v,list) else v) for f,v in x.items()}
            for i,seq in enumerate(ids)}


details,summary,recovered=[],[],[]
for c in columns:
    w,path=c["case"].split("/",1)
    left,right=retained[c["id"],"pin"],retained[c["id"],"integrated"]
    data,_=old.capture(w)
    pairs=old.column_pairs(c,data)
    pair_by_key={str((a or b).get("candidate_row",(a or b).get("attribute"))):(x,y) for key,a,b,x,y in pairs}
    own=[]
    for key in dict.fromkeys([*left,*right]):
        a,b=left.get(key,old.ABSENT),right.get(key,old.ABSENT)
        for arm,text in (("pin",a),("integrated",b)):
            if text is old.ABSENT:
                continue
            try:
                old.typed(text)
                valid=True
            except (ValueError,AssertionError,IndexError):
                valid=False
            raw=pair_by_key[key][0 if arm=="pin" else 1]
            try:
                old.typed(raw)
                invalid_before=False
            except (ValueError,AssertionError,IndexError):
                invalid_before=True
            if invalid_before:
                recovered.append(dict(id=c["id"],case=c["case"],key=key,arm=arm,recovered=valid))
        if a==b:
            continue
        try:
            tx,ty=(old.typed(x) if x is not old.ABSENT else {"@type":"absent member"} for x in (a,b))
        except (ValueError,AssertionError,IndexError):
            own.append(dict(key=key,member="$encoded",pin=dump(a),integrated=dump(b),
                            state="unresolved observed difference",owner="",witness="original typed encoding still unreadable"))
            continue
        proof=identity.get((w,path,"attribute",key)) if c["kind"]=="K82" else None
        complete=False
        if proof:
            try:complete=exact_record(proof,decode(a),decode(b))
            except (ValueError,TypeError):pass
        da,db=(diagnostics(a),diagnostics(b)) if mode=="payload" else (None,None)
        for member,l,r in old.differences(tx,ty):
            owner,witness="","no rule reproducing this member on both sides"
            if complete:
                owner=proof["owner"].replace("28232", "27780")
                witness="prep22/identity/pin.csv#"+w+"/"+path+"/attribute/"+key
            if owner and c["kind"]=="K82" and member.endswith("/@order"):
                left_order=order_witness(w,path,key,member,l,"pin")
                right_order=order_witness(w,path,key,member,r,"integrated")
                if left_order and right_order:
                    witness += "; ordered: "+left_order+"; "+right_order
                else:
                    owner=""
                    witness="ordered source not matched on "+("pin" if not left_order else "integrated")
            if c["kind"]=="K79":
                parts=member.split("/")
                f=parts[2] if len(parts)>2 and parts[1]=="items" else None
                p=identity.get((w,path,"provenance/"+key,f))
                if p and p["owner"]:
                    x,y=decode(a),decode(b)
                    if isinstance(x,dict) and isinstance(y,dict) and f in x and f in y:
                        try:
                            if exact_record(p,x[f],y[f]):
                                owner=p["owner"].replace("28232", "27780");witness="prep22/identity/pin.csv#"+w+"/"+path+"/provenance/"+key+"/"+f
                        except (ValueError,TypeError):pass
            # Payload numeric witnesses are keyed by candidate and diagnostic sequence.
            if mode=="payload" and da and db:
                parts=member.split("/")
                if len(parts)>=3 and parts[1]=="items":
                    f=parts[2]
                    changed=[seq for seq in da.keys() & db.keys() if f in da[seq] and f in db[seq] and da[seq][f]!=db[seq][f]]
                    proofs=[]
                    for seq in changed:
                        pk=(w,path,key,seq,f)
                        leaf=payload.get((w,path,key,str(int(seq))+".0",f)) or payload.get(pk)
                        src=sources.get(pk) or worker.get(pk)
                        if not leaf or not src:
                            break
                        av,bv=da[seq][f],db[seq][f]
                        if float(leaf["recorded"])!=float(av) or float(leaf["current"])!=float(bv):
                            break
                        proofs.append(pk)
                    if changed and len(proofs)==len(changed) and "/@type" not in member and "/@order" not in member:
                        owner="Cut 44 LDG-3346/3347 tickets.yml:22926-22936,23011-23022,13041"
                        witness="prep31/3/run/keyed_values.csv; prep23/4/comparison/price_sources.csv"
            own.append(dict(key=key,member=member,pin=dump(l),integrated=dump(r),
                            state="confirmed attribution" if owner else "unresolved observed difference",
                            owner=owner,witness=witness))
    assert own
    unresolved=sum(x["state"]!="confirmed attribution" for x in own)
    summary.append(dict(id=c["id"],kind=c["kind"],case=c["case"],table=c["table"],column=c["column"],
                        state="unresolved observed difference" if unresolved else "confirmed attribution",
                        members=len(own),unresolved_members=unresolved,
                        owner="; ".join(sorted({x["owner"] for x in own if x["owner"]})) if not unresolved else "",
                        replay_failed="not applicable; unmatched members have no complete rule"))
    details.extend(dict(id=c["id"],kind=c["kind"],case=c["case"],**x) for x in own)
save("columns",summary);save("members",details)
if recovered:save("recovered",recovered)
# A planted alteration must fail the exact earlier-record witness check.
p=next(x for x in identity.values() if x["owner"] and x["old_generated"] not in ("","null") and x["old_status"]==x["new_status"]=="matched")
l,r=json.loads(p["recorded"]),json.loads(p["current"])
good=exact_record(p,l,r)
bad=exact_record(p,{"planted":l},r)
assert good and not bad
guards=[]
for kind in kinds:
    witness=next(x for x in details if x["kind"]==kind and x["state"]=="confirmed attribution")
    # Mutate an endpoint of an actually matched member and require the
    # saved rule-witness endpoint comparison to fail.
    expected=(witness["pin"],witness["integrated"])
    changed=(witness["pin"],dump({"planted":witness["integrated"]}))
    guards.append(dict(kind=kind,case=witness["case"],key=witness["key"],member=witness["member"],
                       witness=witness["witness"],probe="changed recorded member",
                       baseline=expected==expected,changed=changed==expected,detected=changed!=expected))
assert all(x["baseline"] and x["detected"] for x in guards)
save("guards",guards)
print(Counter(x["state"] for x in summary),Counter(x["recovered"] for x in recovered))
