"""Usage: python -B pin_parity_34_columns.py <fresh directory below prep34/columns>
A single ordered first pass over the 499 residual columns using saved witnesses.
No product workload, new replay, endpoint discovery or private worker capture.
"""
from pathlib import Path
from collections import Counter, defaultdict
from functools import lru_cache
import csv
import hashlib
import json
import sys
from pin_port_bounds import Flat, decode
from pin_direct_2_compare import read, write

BASE = Path("E:/ledgr-tmp/pin-port-all")
CONFIRMED = "confirmed attribution"
OPEN = "unresolved observed difference"
UNAVAILABLE = "unavailable evidence"
ABSENT = object()
PRICE_OWNER = "Cut 44 LDG-3346/3347 tickets.yml:22926-22936,23011-23022"
SHAPE_OWNER = "Cut 52 LDG-3377 tickets.yml:25692; Cut 54 LDG-3398:27143-27149; Cut 55 LDG-3409:27780"
SHAPE_FILE = "prep22/identity/attribute_shapes.csv"
PRICE_FILE = "prep22/replay/complete_event_prices.csv"
REPLAY_FILE = "prep22/replay/exact_rows.csv"
INPUTS = {}


def records(file):
    INPUTS[str(file.relative_to(BASE))] = hashlib.sha256(file.read_bytes()).hexdigest()
    return read(file)


def norm(x):
    return x.replace(".000000Z", "Z") if isinstance(x,str) else x


def show(x):
    return "<absent>" if x is ABSENT else json.dumps(x,ensure_ascii=True,separators=(",",":"))


def same(a,b):
    if a is ABSENT or b is ABSENT:
        return a is b
    if a is None or b is None:
        return a is b
    if isinstance(a,(dict,list)) or isinstance(b,(dict,list)):
        return type(a)==type(b) and a==b
    try:
        return float(a)==float(b)
    except (ValueError,TypeError):
        return norm(a)==norm(b)


def index(rows, columns):
    d = {}
    for row in rows:
        key = tuple(norm(row[c]) for c in columns)
        if key in d:
            raise ValueError(("duplicate key",columns,key))
        d[key] = row
    return d


@lru_cache(maxsize=4)
def capture(workload):
    files = [BASE / "prep22" / sub / (workload+"_tables.json")
             for sub in ("capture","fact-endpoints","opened")]
    files = [f for f in files if f.is_file()]
    if not files:
        return None,None
    file = files[0]
    INPUTS[str(file.relative_to(BASE))] = hashlib.sha256(file.read_bytes()).hexdigest()
    return json.loads(file.read_bytes()),str(file.relative_to(BASE))


def typed(text):
    """Retain the original flat-codec class, member names and vector order."""
    parser = Flat(text)
    def value():
        tag = parser.s[parser.i];parser.i+=1
        if tag in "NFE":
            return {"@type":tag}
        if tag=="C":
            assert parser.s[parser.i]=="(";parser.i+=1
            r = {"@type":"C","class":parser.string(),"message":parser.string()}
            assert parser.s[parser.i]==")";parser.i+=1
            return r
        assert tag in "AL"
        cls = parser.string()
        assert parser.s[parser.i]=="["
        j=parser.s.index("]",parser.i);n=int(parser.s[parser.i+1:j]);parser.i=j+2
        names,items = [],{}
        for i in range(n):
            key = None
            if parser.s[parser.i]=="@":
                parser.i+=1;key=parser.string()
            elif parser.s[parser.i]=="#":
                parser.i+=1
            label = str(i) if key is None else key
            assert label not in items
            names.append(label)
            items[label] = value() if tag=="L" else parser.string()
        assert parser.s[parser.i]==")";parser.i+=1
        return {"@type":tag+":"+cls,"@order":names,"items":items}
    r=value()
    assert parser.i==len(text)
    return r


def differences(a,b,path="$"):
    if isinstance(a,dict) and isinstance(b,dict):
        for k in sorted(a.keys() | b.keys()):
            yield from differences(a.get(k,ABSENT),b.get(k,ABSENT),path+"/"+k)
    elif not same(a,b):
        yield path,a,b


def repr_key(row,tab):
    fields = [k for k in ("run_id","candidate_id","ts_utc","instrument_id","event_seq",
                         "diagnostic_seq","trade_seq","seq") if k in row]
    return ";".join(k+"="+str(norm(row[k])) for k in fields)


def proof_key(row):
    return tuple(sorted((k,norm(v)) for k,v in (part.split("=",1) for part in row.split(";"))))


def witness_matches(r,a,b,col):
    for k,v in proof_key(r["key"]):
        if k not in a or k not in b or str(norm(a[k]))!=v or str(norm(b[k]))!=v:
            return False
    return (r["exact"]=="TRUE" and r["target_verified"]=="TRUE" and
            r["standing"]=="exact conditional arithmetic" and
            same(a[col],r["replayed"]) and same(b[col],r["current_replayed"]))


def column_pairs(c,data):
    w,path = c["case"].split("/",1)
    tab,col=c["table"],c["column"]
    path,_,rid = path.partition("/")
    actual_tab = tab.split(",")[0]
    a = data["oracle"].get(path,{}).get(actual_tab)
    b = data["now"].get(path,{}).get(actual_tab)
    if not isinstance(a,list) or not isinstance(b,list):
        return None
    if rid:
        a,b = ([x for x in z if x.get("run_id")==rid] for z in (a,b))
    if tab.startswith("run_diagnostics,"):
        a,b = ([x for x in z if x.get("stage")=="decision" and x.get("instrument_id")] for z in (a,b))
        columns = ["run_id","decision_ts_utc","instrument_id"]
    else:
        columns = {"ledger_events":["run_id","event_seq"],
                   "fills":["run_id","event_seq","action"],"trades":["run_id","event_seq","action"],
                   "run_diagnostics":["run_id","diagnostic_seq"],"sweep":["candidate_row"],
                   "sweep_attrs":["attribute"]}[tab]
    if not a or not b:
        return None
    if tab=="sweep_attrs":
        for rows in (a,b):
            names=[x["attribute"] for x in rows]
            assert names==sorted(names), "noncanonical attribute order"
    ai,bi = (index(z,columns) for z in (a,b))
    pairs=[]
    for key in sorted(ai.keys() | bi.keys()):
        x,y = ai.get(key,{}),bi.get(key,{})
        pairs.append((repr(key),x,y,x.get(col,ABSENT),y.get(col,ABSENT)))
    return pairs


def match_numeric(c,pairs,prices,replays):
    w,path=c["case"].split("/",1)
    tab,col=c["table"].split(",")[0],c["column"]
    details=[]
    for key,a,b,x,y in pairs:
        if same(x,y):
            continue
        owner=witness=""
        if ABSENT in (x,y):
            state=UNAVAILABLE
        else:
            state=OPEN
            if col=="price" and tab in ("ledger_events","fills","trades"):
                event = a["event_seq"]+(" "+a["action"] if tab!="ledger_events" else "")
                pk=(w,path,a["run_id"],tab,event)
                old,new=prices.get((*pk,"rounded")),prices.get((*pk,"current"))
                if old and new and old["exact"]==new["exact"]=="TRUE" and (
                        same(x,old["replayed"]) and same(y,new["replayed"])
                        and same(x,old["target"]) and same(y,new["target"])):
                    state,owner,witness=CONFIRMED,PRICE_OWNER,PRICE_FILE+"#"+repr(pk)
            if state==OPEN:
                for r in replays.get((w,path,tab,col),[]):
                    if witness_matches(r,a,b,col):
                        state,owner,witness=CONFIRMED,"Cut 44 LDG-3346/3347 tickets.yml:13041",REPLAY_FILE+"#"+r["key"]
                        break
        details.append(dict(key=key,member=col,pin=show(x),integrated=show(y),state=state,
                            owner=owner,witness=witness))
    return details


def match_compound(c,pairs,shape):
    w,path=c["case"].split("/",1)
    tab,col=c["table"],c["column"]
    details=[]
    if c["kind"]=="K81":
        a=[x[1] for x in pairs if x[1]]
        b=[x[2] for x in pairs if x[2]]
        names_a,names_b=sorted(x["attribute"] for x in a),sorted(x["attribute"] for x in b)
        proof=shape[w,path]
        added,removed=json.loads(proof["added"]),json.loads(proof["removed"])
        owner_map=json.loads(proof["owners"])
        ok=(set(added)==set(names_b)-set(names_a) and set(removed)==set(names_a)-set(names_b)
            and all(k in owner_map and owner_map[k] for k in added+removed)
            and len(names_a)==int(proof["old_rows"]) and len(names_b)==int(proof["new_rows"]))
        assert ok
        # The full attribute vector is canonical alphabetical order in these captures.
        details.append(dict(key="attribute names",member="ordered canonical names",
                            pin=show(names_a),integrated=show(names_b),
                            state=CONFIRMED,owner=SHAPE_OWNER,witness=SHAPE_FILE+"#"+w+"/"+path))
        return details
    for key,a,b,x,y in pairs:
        if x is ABSENT or y is ABSENT:
            details.append(dict(key=key,member="$",pin=show(x),integrated=show(y),
                                state=UNAVAILABLE,owner="",witness=""))
            continue
        if x==y:
            continue
        try:
            tx,ty=typed(x),typed(y)
        except (ValueError,AssertionError,IndexError):
            # Earlier capture redaction can invalidate the flat-codec lengths.
            # Preserve the observed encoded difference without inferring members.
            details.append(dict(key=key,member="$encoded",pin=show(x),integrated=show(y),
                                state=OPEN,owner="",witness="retained codec lengths invalid; typed attribution open"))
            continue
        for member,l,r in differences(tx,ty):
            details.append(dict(key=key,member=member,pin=show(l),integrated=show(r),
                                state=OPEN,owner="",witness="typed member compared; no complete rule witness"))
    return details


def match_shifted(c,pairs):
    result=[]
    for key,a,b,x,y in pairs:
        if same(x,y):
            continue
        result.append(dict(key=key,member=c["column"],pin=show(x),integrated=show(y),
                           state=UNAVAILABLE if ABSENT in (x,y) else OPEN,owner="",
                           witness="diagnostic key comparison; original positional column changed"))
    if not result:
        result.append(dict(key="all diagnostic keys",member=c["column"],pin="shared keys",integrated="shared keys",
                           state=OPEN,owner="",witness="positional mismatch disappears on shared keys; missing rows remain separate"))
    return result


def main(out):
    assert out.resolve().parent==BASE/"prep34/columns"
    out.mkdir(parents=True)
    columns=[x for x in records(BASE/"prep23/review-2/integrated/port_review.csv")
             if x["build"]=="5bec69a3e" and x["state"]=="untested behaviour"
             and x["kind"] not in ("K115","K117","K118")]
    def priority(c):
        return 2 if c["kind"] in ("K79","K81","K82") else 3 if c["case"].startswith("failures/") else 4 if c["kind"]=="K83" else 1
    columns.sort(key=lambda c:(priority(c),c["case"],c["table"],c["column"]))
    assert len(columns)==499 and Counter(priority(c) for c in columns)=={1:316,2:141,3:20,4:22}
    prices={(x["workload"],x["path"],x["run_id"],x["table"],x["key"],x["arm"]):x
            for x in records(BASE/PRICE_FILE)}
    replays=defaultdict(list)
    for r in records(BASE/REPLAY_FILE):
        replays[r["workload"],r["path"],r["table"],r["column"]].append(r)
    shape={(x["workload"],x["path"]):x for x in records(BASE/SHAPE_FILE)}
    inventory,leaves,examples,guards=[],[],[],[]
    for i,c in enumerate(columns,1):
        w=c["case"].split("/")[0]
        data,file=capture(w)
        pairs=column_pairs(c,data) if data else None
        if not pairs:
            detail=[dict(key="column",member=c["column"],pin="recorded column summary",
                         integrated="<not retained>",state=UNAVAILABLE,owner="",witness="no retained two-sided table")]
        elif priority(c)==1:
            detail=match_numeric(c,pairs,prices,replays)
        elif priority(c)==2:
            detail=match_compound(c,pairs,shape)
        elif priority(c)==3:
            detail=match_shifted(c,pairs)
        else:
            detail=match_compound(c,pairs,shape)
        assert detail,(i,c)
        states={x["state"] for x in detail}
        state=OPEN if OPEN in states else UNAVAILABLE if UNAVAILABLE in states else CONFIRMED
        if state==CONFIRMED and priority(c)==1:
            assert len(detail)==int(c["differing"]), "uncovered historical differing keys"
        owners="; ".join(sorted({x["owner"] for x in detail if x["owner"]}))
        inventory.append(dict(id=i,priority=priority(c),case=c["case"],table=c["table"],column=c["column"],
                              kind=c["kind"],historical_differing=c["differing"],state=state,
                              owner=owners if state==CONFIRMED else "",
                              witness="; ".join(sorted({x["witness"].split("#")[0] for x in detail if x["witness"]})),
                              source=file or "no retained capture",leaves=len(detail),
                              unresolved=sum(x["state"]==OPEN for x in detail),
                              unavailable=sum(x["state"]==UNAVAILABLE for x in detail)))
        leaves.extend(dict(id=i,**x) for x in detail)
        candidates=[x for x in detail if x["state"]==state]
        examples.extend(dict(id=i,example=j,**x) for j,x in enumerate(candidates[:3],1))
    write(out/"columns.csv",inventory,list(inventory[0]))
    write(out/"leaves.csv",leaves,list(leaves[0]))
    write(out/"examples.csv",examples,list(examples[0]))
    unresolved=[x for x in inventory if x["state"]==OPEN]
    write(out/"unresolved.csv",unresolved,list(inventory[0]))
    for probe in ("changed value","removed key","duplicate key"):
        if probe=="changed value":
            x=next(r for r in leaves if r["state"]==CONFIRMED and r["member"]=="price")
            value=json.loads(x["integrated"])
            detected=not same(float(value)+1,value)
        elif probe=="removed key":
            detected=not same(ABSENT,"1")
        else:
            try:
                index([{"key":"1"},{"key":"1"}],["key"])
            except ValueError:
                detected=True
        guards.append(dict(probe=probe,detected=detected))
    assert all(x["detected"] for x in guards)
    write(out/"guards.csv",guards,list(guards[0]))
    write(out/"inputs.csv",[dict(file=k,sha256=v) for k,v in INPUTS.items()],["file","sha256"])
    counts=Counter(x["state"] for x in inventory)
    print(counts,"unresolved",len(unresolved))
    write(out/"stop.csv",[dict(reason="more than ten unresolved columns after first pass",unresolved=len(unresolved),
                               stopped=len(unresolved)>10,processed=len(inventory))],
          ["reason","unresolved","stopped","processed"])
    return inventory


if __name__=="__main__":
    main(Path(sys.argv[1]))
