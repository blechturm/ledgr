"""Usage: python -B pin_capture_priority_identity_compare.py <checkout> <prep6-capture> <old-dir> <new-dir> <fresh-out>
Compare regenerated identity fields to their own endpoint, without accepting
an unchanged hash string as a recomputation. Inventory all affected scopes.
"""
import csv
import json
import pathlib
import sys
sys.dont_write_bytecode = True
from pin_port_bounds import decode, load_captures
from pin_port_attention import write_csv
from collections import Counter

root, capture, old, new, out = map(pathlib.Path, sys.argv[1:])
out.mkdir(parents=True,exist_ok=False)
owners = list(csv.DictReader((root/'dev/audit/ws3_ws9/parity/pin_port_attention_owners.csv').open(encoding='utf-8')))
fields = {r['field'] for r in owners if r['status']=='undisposed'}
missing = {r['field'] for r in csv.DictReader((root/'dev/audit/ws3_ws9/parity/pin_capture_identity.csv').open(encoding='utf-8')) if r['old_rule']=='missing input'}

def project(tabs):
    attrs = {r['attribute']:decode(r['value']) for r in tabs['sweep_attrs']}
    result = {('attribute',f):v for f,v in attrs.items() if f in fields}
    cf = attrs.get('candidate_features',{})
    if isinstance(cf,dict):result.update({('candidate_features',f):v for f,v in cf.items() if f in fields})
    for ci,row in enumerate(tabs['sweep']):
        prov = decode(row['provenance'])
        if isinstance(prov,dict):result.update({('provenance/'+str(ci+1),f):v for f,v in prov.items() if f in fields})
    return result

inventory = []; checks = []
for w,d in load_captures([capture]).items():
    actual = {}
    if w in ('fe_bar_native','fe_declared'):
        for side,folder in [('old',old),('new',new)]:
            actual[side] = json.loads((folder/(w+'_identity.json')).read_text(encoding='utf-8'))
    for p,t in (d.get('oracle') or {}).items():
        if not isinstance(t,dict) or 'sweep' not in t:continue
        o = project(t); n = project(d['now'][p])
        for key in o.keys() | n.keys():
            if o.get(key)==n.get(key):continue
            loc,f = key
            if f not in missing:continue
            inventory.append(dict(workload=w,path=p,location=loc,field=f))
            if not actual:continue
            route = p.removesuffix('_w2')
            for side,expected in [('old',o),('new',n)]:
                generated = project(actual[side][route])
                checks.append(dict(workload=w,path=p,location=loc,field=f,build=side,
                    equal=key in generated and key in expected and generated[key]==expected[key],
                    actual=json.dumps(generated.get(key),sort_keys=True,ensure_ascii=True),
                    expected=json.dumps(expected.get(key),sort_keys=True,ensure_ascii=True)))
write_csv(out/'changed_identity_inventory.csv',inventory,['workload','path','location','field'])
write_csv(out/'identity_checks.csv',checks,['workload','path','location','field','build','equal','actual','expected'])
summary = []
for f in sorted(missing):
    z = [r for r in inventory if r['field']==f]
    item = dict(field=f,changed_occurrences=len(z))
    for side in ('old','new'):
        c = [r for r in checks if r['field']==f and r['build']==side]
        item[side+'_checks']=len(c); item[side+'_equal']=sum(r['equal'] for r in c)
        item[side+'_status']='no' if any(not r['equal'] for r in c) else 'yes' if len(c)==len(z) and c else 'missing input'
    summary.append(item)
write_csv(out/'identity_status.csv',summary,list(summary[0]))
print(json.dumps(summary,indent=2))
