"""Usage: python -B pin_check_inventory.py <checkout> <prep6-capture> <prep7-final> <fresh-out> <prep11-result>
Recount omissions and join already saved dual-rule risk hashes to actual
candidate columns. No execution result is inferred from a missing reader.
"""
import collections
import csv
import json
import pathlib
import sys
sys.dont_write_bytecode = True
from pin_port_bounds import decode, rows, same

root, capture, prep7, out, prep11 = map(pathlib.Path, sys.argv[1:])
out.mkdir(parents=True, exist_ok=False)
here = root / 'dev/audit/ws3_ws9/parity'

def read(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

def write(name, data, fields):
    with (out / name).open('w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(data)

kinds = read(here / 'pin_port_all_40343f75_kinds.csv')
comparisons = read(here / 'pin_port_all_40343f75.csv')
omissions = []
for i in [1, 2, 13, 14, 15, 59, 60, 61] + list(range(96, 109)):
    kind = kinds[i-1]
    for r in comparisons:
        if (r['table'], r['column'], r['status']) != (kind['table'], kind['column'], kind['status']):
            continue
        # K96-K108 all refer to the same one missing failed diagnostic row,
        # not fifteen unread rows or thirteen distinct missing diagnostics.
        missing = 1 if i >= 96 else int(r['rows_oracle'])
        if i in (59, 60, 61) or (i in (13, 14, 15) and r['case'].endswith('/run') and
                                  r['case'].startswith(('s5_restart_opening/', 's5_restart_plain/'))):
            standing = 'compared shared values in prep13/restart; projection columns remain separate'
        else:
            standing = 'recorded by the pin, not compared'
        omissions.append(dict(kind='K'+str(i), case=r['case'], table=r['table'], column=r['column'],
                              recorded_values=missing, standing=standing))
write('omissions.csv', omissions, list(omissions[0]))
excluded = read(here / 'pin_port_all_40343f75_not_compared.csv')
write('excluded_classes.csv', [dict(table=k, entries=n) for k,n in sorted(collections.Counter(r['table'] for r in excluded).items())],
      ['table','entries'])

recomputed = {arm: read(prep7 / ('identity-'+arm) / 'identity_recomputed.csv') for arm in ('old', 'new')}
hashchecks = []
featurechecks = []
for file in sorted(capture.glob('*_tables.json')):
    w = file.name.removesuffix('_tables.json')
    d = json.loads(file.read_text(encoding='utf-8'))
    for path, old in (d.get('oracle') or {}).items():
        if not isinstance(old, dict) or 'sweep' not in old:
            continue
        current = d['now'][path]
        byrow = {str(r['candidate_row']):r for r in rows(current['sweep'])}
        for r in rows(old['sweep']):
            n = byrow[str(r['candidate_row'])]
            for arm, endpoint in [('old', r), ('new', n)]:
                candidates = [z for z in recomputed[arm] if z['workload']==w and z['path']==path and
                              z['field']=='risk_chain_hash' and z['method']=='ledgr_experiment; recorded risk_plan_json via public constructors']
                assert len(candidates)==1, (w,path,arm)
                actual = json.loads(candidates[0]['actual'])
                hashchecks.append(dict(workload=w,path=path,candidate_row=r['candidate_row'],arm=arm,
                    replayed=actual,recorded=endpoint['risk_chain_hash'],equal=actual==endpoint['risk_chain_hash']))
            # The flat codec is prefix-free and preserves storage classes.
            # Sort only the top-level list keys; do not erase nested order or
            # numeric/integer type distinctions.
            # Avoid importing the script with top-level execution: the small
            # prefix-free decoder retains each member's exact substring.
            from pin_port_bounds import Flat
            def members(text):
                p=Flat(text); p.i=1; p.string()
                end=text.index(']',p.i); count=int(text[p.i+1:end]); p.i=end+2
                result={}
                for _ in range(count):
                    marker=text[p.i];p.i+=1
                    name=p.string() if marker=='@' else None
                    start=p.i;p.value();result[name]=text[start:p.i]
                return result
            featurechecks.append(dict(workload=w,path=path,candidate_row=r['candidate_row'],
                equal=members(r['feature_params'])==members(n['feature_params']),
                root_order_changed=r['feature_params']!=n['feature_params']))
write('risk_hash_checks.csv',hashchecks,list(hashchecks[0]))
write('feature_params_checks.csv',featurechecks,list(featurechecks[0]))
assert len(hashchecks)==174 and all(r['equal'] for r in hashchecks)
assert len(featurechecks)==87 and all(r['equal'] for r in featurechecks)
fingerprints = []
for r in read(prep11 / 'identity_checks.csv'):
    if r['field'] != 'feature_fingerprints':
        continue
    d=json.loads((capture / (r['workload']+'_tables.json')).read_text(encoding='utf-8'))
    def field(tabs):
        attrs={z['attribute']:decode(z['value']) for z in tabs['sweep_attrs']}
        return attrs['candidate_features']['feature_fingerprints']
    old_target, new_target = field(d['oracle'][r['path']]), field(d['now'][r['path']])
    old_equal = r['old_status']=='matched' and json.loads(r['old_generated'])==old_target
    new_equal = r['new_status']=='matched' and json.loads(r['new_original_generated'])==new_target
    fingerprints.append(dict(workload=r['workload'],path=r['path'],old_equal=old_equal,new_equal=new_equal,
        source='Executed prep11 dual-rule replay, joined to actual captured endpoint lists'))
assert len(fingerprints)==10 and all(r['old_equal'] and r['new_equal'] for r in fingerprints)
write('fingerprint_checks.csv',fingerprints,list(fingerprints[0]))
print('Risk-chain hashes:', len(hashchecks), 'literal matches; feature params:',len(featurechecks),'typed matches')
print('Omissions:',dict(collections.Counter(r['kind'] for r in omissions)), 'excluded entries:',len(excluded))
