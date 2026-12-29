"""Usage: python -B pin_capture_priority_analysis.py <checkout> <pin-capture> <prep6-capture> <fresh-out>
Reuse preparation 6's row derivations and four-ULP arithmetic unchanged.
Only the old trace provider changes; all prior reports stay read-only.
"""
import csv
import json
import pathlib
import shutil
import sys
sys.dont_write_bytecode = True
import pin_port_attention as attention
from pin_port_bounds import *

root, pin, current, out = map(pathlib.Path, sys.argv[1:])
out.mkdir(parents=True, exist_ok=False)
scratchroot = out / 'report-root'
scratchhere = scratchroot / 'dev/audit/ws3_ws9/parity'
scratchhere.mkdir(parents=True)
for name in ('pin_port_reconciliation.csv', 'pin_port_reconciliation_rows.csv'):
    shutil.copyfile(root / 'dev/audit/ws3_ws9/parity' / name, scratchhere / name)
(out / 'prices.csv').write_text('recorded_reproduced,current_reproduced\n', encoding='utf-8')
captures = {}
oldprobes = {}
checks = []
for file in sorted(pin.glob('*_pin_traces.json')):
    w = file.name.removesuffix('_pin_traces.json')
    d = json.loads((current / (w + '_tables.json')).read_text(encoding='utf-8'))
    oldprobes[w] = json.loads(file.read_text(encoding='utf-8'))['probes']
    attention.align_candidate_names(d)
    sweeps = [(p, ts) for p, ts in d['oracle'].items() if 'sweep' in ts]
    for si, (p, ts) in enumerate(sweeps):
        now = d['now'][p]
        for c in ts['sweep']:
            cid = c['candidate_id']; probe = d['probes'][si][cid]
            er = sorted([r for r in now['sweep_returns'] if r['candidate_id'] == cid], key=lambda r:norm(r['ts_utc']))
            eq = sorted(rows(probe.get('equity_curve')), key=lambda r:norm(r['ts_utc']))
            tr = [r for r in now['sweep_trades'] if r['candidate_id'] == cid]
            cl = [r for r in rows(probe.get('fills')) if r.get('action') == 'CLOSE']
            eqok = len(er) == len(eq) and all(same(a['equity'], b['equity']) and norm(a['ts_utc']) == norm(b['ts_utc']) for a,b in zip(er,eq))
            trok = len(tr) == len(cl) and all(same(a['realized_pnl'], b['realized_pnl']) and norm(a['close_ts_utc']) == norm(b['ts_utc']) for a,b in zip(tr,cl))
            checks.append(dict(workload=w,path=p,candidate=cid,equity_rows=len(er),trade_rows=len(tr),equity_equal=eqok,trades_equal=trok))
    captures[w] = d
attention.write_csv(out / 'current_witness_checks.csv', checks, list(checks[0]))
if not all(r['equity_equal'] and r['trades_equal'] for r in checks):
    raise ValueError('Current witness differs from retained candidate; no graph substituted')
coverage = list(csv.DictReader((current.parent/'analysis-delivery/diagnostic_coverage.csv').open(encoding='utf-8')))
supplied = {(r['workload'],r['path'],r['candidate']) for r in checks}
resolved_coverage = [r for r in coverage if (r['workload'],r['path'],r['candidate']) in supplied]
assert len(coverage)==54 and len(resolved_coverage)==44
assert len({(r['workload'],r['path'],r['candidate']) for r in resolved_coverage})==22
attention.write_csv(out/'resolved_coverage.csv',resolved_coverage,list(coverage[0]))

def run_pairs(w, d):
    si = 0
    for path, ts in d['oracle'].items():
        if 'sweep' not in ts: continue
        for c in ts['sweep']:
            cid = c['candidate_id']
            old = {t:[dict(r,run_id=cid) for r in rows(rs)] for t,rs in oldprobes[w][cid].items() if isinstance(rs,list)}
            now = {t:[dict(r,run_id=cid) for r in rows(rs)] for t,rs in d['probes'][si][cid].items() if isinstance(rs,list)}
            old['_complete_recorded_witness'] = True
            yield path,cid,old,now,True
        si += 1

attention.run_pairs = run_pairs
attention.load_captures = lambda folders: captures
sys.argv = [__file__, str(scratchroot), str(out / 'prices.csv'), str(out / 'analysis'), str(current)]
attention.main()
numeric = list(csv.DictReader((out / 'analysis/complete_sweep_numeric_rows.csv').open(encoding='utf-8')))
prior = list(csv.DictReader((root / 'dev/audit/ws3_ws9/parity/pin_port_attention_rows.csv').open(encoding='utf-8')))
priority = {'fe_bar_native','fe_declared','s5_workers_sizing'}
unbounded = [r for r in prior if r['point'] == '3' and r['workload'] in priority]
sig = lambda r:(r['workload'],number(r['recorded']),number(r['current']))
from collections import Counter
want = Counter(sig(r) for r in unbounded)
found = Counter(sig(r) for r in numeric if r['workload'] in priority)
assert not (want-found), 'A previously unbounded row was omitted'
# Join the earlier complete kind evidence by every row key and endpoint,
# replacing only the sweep rows newly supplied by these pin traces.
signature = lambda r:tuple(r[k] for k in ('workload','path','table','column','key','recorded','current'))
replacements = {signature(r):r for r in numeric}
prior_vectors = list(csv.DictReader((current.parent/'analysis-delivery/complete_sweep_numeric_rows.csv').open(encoding='utf-8')))
merged = [replacements.get(signature(r),r) for r in prior_vectors]
assert len(merged)==3601 and sum(signature(r) in replacements for r in prior_vectors)==1645
attention.write_csv(out/'all_sweep_numeric_rows.csv',merged,list(merged[0]))
prior_evidence = current.parent / 'reconciliation-delivery/numeric_rows.csv'
kindrows = list(csv.DictReader(prior_evidence.open(encoding='utf-8')))
resolved = 0
for r in kindrows:
    new = replacements.get(signature(r))
    if new:
        resolved += r['classification']=='outside' and new['classification']=='inside'
        for f in ('bound','classification','formula'):r[f]=new[f]
assert resolved == 1227, 'Every previously unbounded kind row needs its exact-key derivation'
prior_classes = list(csv.DictReader((root/'dev/audit/ws3_ws9/parity/pin_port_reconciliation.csv').open(encoding='utf-8')))
classes = []
for p in prior_classes:
    z = [r for r in kindrows if r['kind']==p['kind']]
    klass = p['class']
    if klass=='unexplained' and z and all(r['classification']=='inside' for r in z):klass='attributed by bound'
    classes.append(dict(kind=p['kind'],previous=p['class'],current=klass,rows=len(z),inside=sum(r['classification']=='inside' for r in z)))
attention.write_csv(out/'kinds.csv',classes,list(classes[0]))
attention.write_csv(out/'kind_rows.csv',kindrows,list(kindrows[0]))
print('Updated 50 kinds:',dict(Counter(r['current'] for r in classes)))
summary = {w:dict(rows=len(z),bounded=sum(math.isfinite(number(r['bound'])) for r in z),
    inside=sum(r['classification']=='inside' for r in z),
    outside=sum(r['classification']=='outside' and math.isfinite(number(r['bound'])) for r in z),
    missing=sum(not math.isfinite(number(r['bound'])) for r in z))
    for w in captures for z in [[r for r in numeric if r['workload']==w]]}
(out/'workload_counts.json').write_text(json.dumps(summary,indent=2),encoding='utf-8')
print(json.dumps(summary,indent=2))
