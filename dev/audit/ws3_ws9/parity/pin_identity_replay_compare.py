"""Usage: python -B pin_identity_replay_compare.py <checkout> <prep6-capture> <prep8> <old-dir> <new-dir> <fresh-out> [new-overlay] [old-overlay] [union-checks.csv]
Or: python -B pin_identity_replay_compare.py --union-inputs <original-new-dir> <identity-checks.csv> <fresh-output.json>
Reuse prep 8's projection/comparison, then dispose each remaining occurrence.
No numerical tolerance, path normalization, or digest-gate exemption.
"""
import collections
import contextlib
import csv
import io
import json
import pathlib
import runpy
import sys

sys.dont_write_bytecode = True
if len(sys.argv)>1 and sys.argv[1]=='--union-inputs':
    sys.path.insert(0,str(pathlib.Path(__file__).parent))
    from pin_port_bounds import decode
    base, checks, target=map(pathlib.Path,sys.argv[2:])
    assert not target.exists() and target.as_posix().startswith('E:/ledgr-tmp/pin-port-all/')
    inputs=[]
    for r in csv.DictReader(checks.open(encoding='utf-8-sig')):
        if r['field']!='feature_union_hash' or not r['method'].startswith('public snapshot'):continue
        data=json.loads((base/(r['workload']+'_inputs.json')).read_text(encoding='utf-8'))
        port=json.loads((base/(r['workload']+'_identity.json')).read_text(encoding='utf-8'))
        paths=[p for p,t in port.items() if isinstance(t,dict) and 'sweep' in t]
        features=data['sweeps'][paths.index(r['path'])]['original_features']
        cf=decode(next(x['value'] for x in features['sweep_attrs'] if x['attribute']=='candidate_features'))
        def flatten(x):
            if isinstance(x,list):return [v for a in x for v in flatten(a)]
            return [] if x is None else [x]
        inputs.append(dict(workload=r['workload'],path=r['path'],fingerprints=flatten(cf['feature_fingerprints']),expected=json.loads(r['current'])))
    assert len(inputs)==6
    target.write_text(json.dumps(inputs,indent=2),encoding='utf-8')
    sys.exit()
root, capture, prep8, old, new, out = map(pathlib.Path, sys.argv[1:7])
overlay = pathlib.Path(sys.argv[7]) if len(sys.argv) > 7 else new
old_overlay = pathlib.Path(sys.argv[8]) if len(sys.argv) > 8 else old
unions={}
if len(sys.argv)>9:
    for r in csv.DictReader(open(sys.argv[9],encoding='utf-8-sig')):
        k=(r['workload'],r['path'])
        assert k not in unions and r['equal']=='TRUE'
        unions[k]=r
out.mkdir(parents=True, exist_ok=False)
support = root / 'dev/audit/ws3_ws9/parity'
sys.path.insert(0, str(support))
from pin_port_bounds import decode, load_captures, Flat
from pin_port_attention import write_csv

saved_args = sys.argv[:]
sys.argv = [str(support / 'pin_capture_priority_identity_compare.py'), str(root), str(capture),
            str(prep8 / 'identity-old'), str(prep8 / 'identity-new'), str(out / 'prep8-reused')]
with contextlib.redirect_stdout(io.StringIO()):
    prior = runpy.run_path(str(support / 'pin_capture_priority_identity_compare.py'))
sys.argv = saved_args
project = prior['project']
inventory = prior['inventory']
assert sorted(inventory, key=lambda r: tuple(r.values())) == sorted(list(csv.DictReader((prep8 / 'identity-analysis/changed_identity_inventory.csv').open(encoding='utf-8'))), key=lambda r: tuple(r.values()))
captures = load_captures([capture])
previous = {(r['workload'], r['path'], r['location'], r['field'], r['build']): r for r in prior['checks']}
gate = list(csv.DictReader((old / 'table_digests.csv').open(encoding='utf-8')))
if old_overlay != old:
    extra=list(csv.DictReader((old_overlay/'table_digests.csv').open(encoding='utf-8')))
    replaced={r['workload'] for r in extra}
    gate=[r for r in gate if r['workload'] not in replaced]+extra
gated = {w: all(r['equal'] == 'TRUE' for r in gate if r['workload'] == w) for w in {r['workload'] for r in gate}}
missing = object()

def read(folder, name):
    path = folder / name
    return json.loads(path.read_text(encoding='utf-8')) if path.exists() else {}

def dump(value):
    return '<not regenerated>' if value is missing else json.dumps(value, sort_keys=True, ensure_ascii=True)

def key(r):
    return r['workload'], r['path'], r['location'], r['field']

def generated(tabs, loc, field):
    return project(tabs).get((loc, field), missing)

def flat_member(text, name):
    """Keep the existing codec's literal type/name bytes for an input member."""
    p = Flat(text)
    assert text[0] == 'L'
    p.i = 1
    p.string()
    end = text.index(']', p.i)
    count = int(text[p.i + 1:end])
    p.i = end + 2
    for _ in range(count):
        marker = text[p.i]
        p.i += 1
        key_name = p.string() if marker == '@' else None
        start = p.i
        p.value()
        if key_name == name:
            return text[start:p.i]
    raise KeyError(name)

def input_evidence(data, sweep, field, port_tabs):
    index = int(sweep['input_index']) - 1
    inp = data['inputs'][index]
    if field in ('candidate_features', 'params'):
        original = sweep.get('original_features') or sweep['original']
        get_cf = lambda t: next(r['value'] for r in t['sweep_attrs'] if r['attribute'] == 'candidate_features')
        return dump({'original_params_canonical': flat_member(get_cf(original), 'params'),
                     'port_params_canonical': flat_member(get_cf(port_tabs), 'params')})
    return dump({k: inp[k] for k in ('original_strategy', 'port_strategy', 'extra_params', 'original_admission')})

allchecks = []
exceptions = []
cache = {}
for r in inventory:
    w, p, loc, field = key(r)
    endpoint = captures[w]
    expected_old = generated(endpoint['oracle'][p], loc, field)
    expected_new = generated(endpoint['now'][p], loc, field)
    assert expected_old is not missing and expected_new is not missing
    old_value = new_value = port_value = missing
    input_change = ''
    old_status = new_status = 'unreplayed'
    reason = ''
    method = ''
    previous_old = previous.get((*key(r), 'old'))
    if previous_old:
        old_value = json.loads(previous_old['actual'])
        new_value = json.loads(previous[(*key(r), 'new')]['actual'])
        port_value = new_value
        old_status = 'matched' if old_value == expected_old else 'mismatch'
        new_status = 'matched' if new_value == expected_new else 'mismatch'
        method = 'prep8 feature replay; unchanged prior digest gate and literal endpoint checks'
    else:
        if w not in cache:
            folder = overlay if (overlay / (w + '_inputs.json')).exists() else new
            data = read(folder, w + '_inputs.json')
            port_tabs = read(folder, w + '_identity.json')
            paths = [path for path, tabs in port_tabs.items() if isinstance(tabs, dict) and 'sweep' in tabs]
            assert len(paths) == len(data.get('sweeps', [])), (w, paths, len(data.get('sweeps', [])))
        old_folder = old_overlay if (old_overlay/(w+'_identity.json')).exists() else old
        cache[w] = (read(old_folder, w + '_identity.json'), port_tabs, data, dict(zip(paths, data.get('sweeps', []))))
        old_tabs, port_tabs, data, sweeps = cache[w]
        if gated.get(w):
            old_value = generated(old_tabs[p], loc, field)
            old_status = 'matched' if old_value == expected_old else 'mismatch'
        else:
            reason = 'Pin rerun withheld: run/runs.config_json differs in absolute db_path and data.snapshot_db_path; recipe has scratch-relative work, not the recorded locator. No identity preimage is missing; the required whole-outcome digest gate fails.'
        if p in sweeps:
            sweep = sweeps[p]
            original = sweep['original']
            port_value = generated(port_tabs[p], loc, field)
            if 'refusal' not in original:
                new_value = generated(original, loc, field)
                method = 'current public sweep with original strategy/grid'
            else:
                # The snapshot constructor and feature inputs are unchanged.
                # Feature-only precompute uses the original grid, so captured
                # port params cannot silently count as original feature inputs.
                features = sweep.get('original_features')
                if features:
                    new_value = generated(features, loc, field)
                    if field == 'snapshot_hash':
                        new_value = generated(features, 'attribute', field)
                    if field == 'feature_set_hash' and loc.startswith('provenance/'):
                        cf = decode(features['sweep_attrs'][0]['value'])
                        hashes = cf['feature_set_hash']
                        if not isinstance(hashes, list): hashes = [hashes]
                        new_value = hashes[int(loc.split('/')[1]) - 1]
                    if field == 'feature_union_hash':
                        cf0 = decode(features['sweep_attrs'][0]['value'])
                        cf1 = decode(next(x['value'] for x in port_tabs[p]['sweep_attrs'] if x['attribute'] == 'candidate_features'))
                        assert cf0['feature_fingerprints'] == cf1['feature_fingerprints']
                        def flatten(x):
                            if isinstance(x,list):return [v for a in x for v in flatten(a)]
                            return [] if x is None else [x]
                        if (w,p) not in unions:
                            raise ValueError('Missing regenerated feature union check: '+w+'/'+p+'; run --union-inputs and pin_owed_surfaces.R --unions first')
                        u=unions[(w,p)]
                        assert json.loads(u['fingerprints'])==flatten(cf0['feature_fingerprints'])
                        new_value = u['regenerated']
                        assert new_value==expected_new
                    method = 'public snapshot constructor / original-grid feature precompute; repaired strategy ancillary to these fields'
                    if field == 'feature_union_hash':method += '; union hash regenerated from original-grid fingerprint union under the current record rule'
                if field in ('strategy_hash', 'strategy_preflight', 'execution_assumptions'):
                    inp = data['inputs'][int(sweep['input_index']) - 1]
                    new_value = decode(inp['original_preflight']) if field == 'strategy_preflight' and 'original_preflight' in inp else original['refusal']
                    method = 'original strategy admission refuses; current port sweep checked separately'
            if new_value is not missing:
                new_status = 'matched' if new_value == expected_new else 'mismatch'
            if new_status != 'matched' and port_value == expected_new:
                inp = data['inputs'][int(sweep['input_index']) - 1]
                if inp['changed'] and field in ('strategy_hash', 'strategy_preflight', 'execution_assumptions', 'candidate_features'):
                    new_status = 'port effect'
                    input_change = input_evidence(data, sweep, field, port_tabs[p])
        if new_status == 'unreplayed' and not reason:
            reason = 'No generated value from the exported current recipe route.'
    item = dict(r, old_status=old_status, new_status=new_status,
                recorded=dump(expected_old), current=dump(expected_new), old_generated=dump(old_value),
                new_original_generated=dump(new_value), new_port_generated=dump(port_value),
                input_change=input_change, limitation=reason, method=method)
    allchecks.append(item)
    if old_status != 'matched' or new_status != 'matched':
        exceptions.append(item)

# Retain the six already-established params port effects as distinct leaves
# within K82, with the original and changed input rather than a rule match.
for w, (_, port_tabs, data, sweeps) in cache.items():
    for p, sweep in sweeps.items():
        if sweep['original_params'] == sweep['port_params']:
            continue
        endpoint = captures[w]
        original_params = decode(next(r['value'] for r in endpoint['oracle'][p]['sweep_attrs'] if r['attribute'] == 'candidate_features'))['params']
        current_params = decode(next(r['value'] for r in endpoint['now'][p]['sweep_attrs'] if r['attribute'] == 'candidate_features'))['params']
        # The canonical flat codec preserves names/types; use it for endpoint
        # equality. JSON input displays supplement, never replace, that check.
        current_cf = decode(next(r['value'] for r in port_tabs[p]['sweep_attrs'] if r['attribute'] == 'candidate_features'))
        original_cf = decode(sweep['original_features']['sweep_attrs'][0]['value'])
        assert current_cf['params'] == current_params
        exceptions.append(dict(workload=w,path=p,location='candidate_features',field='params',
            old_status='matched (prep7)',new_status='port effect',recorded=dump(original_params),current=dump(current_params),
            old_generated=dump(original_params),new_original_generated=dump(original_cf['params']),new_port_generated=dump(current_cf['params']),
            input_change=input_evidence(data,sweep,'params',port_tabs[p]),limitation='',method='prep7 original-grid check; prep11 port-grid replay'))

columns = list(allchecks[0])
write_csv(out / 'identity_checks.csv', allchecks, columns)
write_csv(out / 'exceptions.csv', exceptions, columns)
summary = []
for field in sorted({r['field'] for r in inventory}):
    z = [r for r in allchecks if r['field'] == field]
    summary.append(dict(field=field,occurrences=len(z),earlier=sum((*key(r),'old') in previous for r in z),
        old_matched=sum(r['old_status']=='matched' for r in z),new_matched=sum(r['new_status']=='matched' for r in z),
        port_effects=sum(r['new_status']=='port effect' for r in z),
        unreplayed=sum(r['old_status']=='unreplayed' or r['new_status']=='unreplayed' for r in z),
        mismatches=sum(r['old_status']=='mismatch' or r['new_status']=='mismatch' for r in z)))
write_csv(out / 'identity_summary.csv', summary, list(summary[0]))

# Check the complete structural surfaces, not just the previously missing
# names. This is supplementary: it never overrides a failed pin digest gate.
surfaces = []
for w, (old_tabs, new_tabs, data, sweeps) in cache.items():
    for p in sweeps:
        endpoint = captures[w]
        for side, tabs, expected in [('old', old_tabs, endpoint['oracle']), ('new_port', new_tabs, endpoint['now'])]:
            for table, column in [('sweep_attrs','attribute'),('sweep_attrs','value'),('sweep','provenance')]:
                available = p in tabs and table in tabs[p]
                actual = [r[column] for r in tabs[p][table]] if available else None
                target = [r[column] for r in expected[p][table]]
                surfaces.append(dict(workload=w,path=p,build=side,table=table,column=column,
                    digest_gate=(side!='old' or gated[w]),checked=available,equal=available and actual==target))
write_csv(out / 'structural_surfaces.csv', surfaces, list(surfaces[0]))
shape_rows = []
owners = {r['field']: r for r in csv.DictReader((support / 'pin_port_attention_owners.csv').open(encoding='utf-8'))}
for w, p in sorted({(r['workload'], r['path']) for r in inventory}):
    old_names = [r['attribute'] for r in captures[w]['oracle'][p]['sweep_attrs']]
    new_names = [r['attribute'] for r in captures[w]['now'][p]['sweep_attrs']]
    added = sorted(set(new_names) - set(old_names))
    removed = sorted(set(old_names) - set(new_names))
    assert len(new_names) - len(old_names) == 6
    for field in added + removed:
        assert owners[field]['status'] == 'owner cited', field
    shape_rows.append(dict(workload=w,path=p,old_rows=len(old_names),new_rows=len(new_names),
        added=dump(added),removed=dump(removed),owners=dump({f: owners[f]['ticket_or_cut'] for f in added + removed})))
write_csv(out / 'attribute_shapes.csv', shape_rows, list(shape_rows[0]))
print(json.dumps(summary, indent=2))
print('Exceptional occurrences:', len(exceptions))
