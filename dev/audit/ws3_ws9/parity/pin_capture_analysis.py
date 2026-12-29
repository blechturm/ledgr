"""Usage: python -B pin_capture_analysis.py inputs <current-capture-dir> <fresh-out>
Usage: python -B pin_capture_analysis.py compare <pin-traces-dir> <current-capture-dir> <fresh-out>
Uses the saved preparation-6 codec and discrete projections unchanged.
"""
import sys
sys.dont_write_bytecode = True
import csv
import json
import pathlib
from collections import Counter, defaultdict
from pin_port_attention import discrete_payload, context
from pin_port_bounds import decode, rows, pair_rows, norm, number, same, load_captures

def write(path, records, fields):
    with path.open('w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(records)

mode = sys.argv[1]
out = pathlib.Path(sys.argv[-1])
out.mkdir(parents=True, exist_ok=False)
if mode == 'inputs':
    result = []
    for w, d in load_captures([sys.argv[2]]).items():
        for path, old in (d.get('oracle') or {}).items():
            if not isinstance(old, dict) or 'sweep' not in old:
                continue
            now = (d.get('now') or {}).get(path, {})
            attrs = lambda x: {r['attribute']: decode(r['value']) for r in rows(x.get('sweep_attrs'))}
            result.append(dict(workload=w, path=path, old=attrs(old), new=attrs(now),
                old_candidates=[{k:decode(v) for k,v in r.items()} for r in rows(old.get('sweep'))],
                new_candidates=[{k:decode(v) for k,v in r.items()} for r in rows(now.get('sweep'))]))
    (out/'identity_inputs.json').write_text(json.dumps(result, ensure_ascii=True), encoding='utf-8')
    print('Sweep attribute input records:', len(result))
    for field in ('metric_context', 'feature_union', 'candidate_features', 'execution_assumptions', 'strategy_schedule'):
        example = next((r['old'][field] for r in result if r['old'].get(field)), None)
        print(field, json.dumps(example, ensure_ascii=True)[:3500])
elif mode == 'compare':
    discrete = []
    captures = load_captures([sys.argv[3]])
    for file in sorted(pathlib.Path(sys.argv[2]).glob('*_pin_traces.json')):
        w = file.name.removesuffix('_pin_traces.json')
        probes = json.loads(file.read_text(encoding='utf-8'))['probes']
        newprobes = captures[w]['probes'][0]
        for cid, old in probes.items():
            now = newprobes[cid]
            def compare(kind, key, a, b, va, vb):
                discrete.append(dict(workload=w, candidate=cid, kind=kind, key=str(key),
                    recorded=json.dumps(va, sort_keys=True), current=json.dumps(vb, sort_keys=True),
                    equal=va == vb, continuous_values=context(a,b)))
            of, nf = rows(old.get('fills')), rows(now.get('fills'))
            od, nd = rows(old.get('run_diagnostics')), rows(now.get('run_diagnostics'))
            oc, nc = rows(old.get('run_completion')), rows(now.get('public_completion'))
            if len(oc) != 1 or len(nc) != 1 or not isinstance(nc[0].get('completion'), dict):
                raise ValueError('Missing completion witness: '+w+'/'+cid)
            ca,cb = oc[0],nc[0]['completion']
            compare('completion status/stop',cid,ca,cb,
                [ca.get('intended_terminal_status'),ca.get('stop_reason'),norm(ca.get('achieved_end_utc'))],
                [cb.get('completion_status'),cb.get('stop_reason'),norm(cb.get('achieved_end_utc'))])
            for key, a, b in pair_rows(of, nf, ['event_seq', 'action']):
                compare('fill instrument/side/time', key, a,b,
                    [norm((a or {}).get(k)) for k in ('ts_utc','instrument_id','side')],
                    [norm((b or {}).get(k)) for k in ('ts_utc','instrument_id','side')])
            for key,a,b in pair_rows(od,nd,['diagnostic_seq']):
                cols = ('ts_utc','instrument_id','stage','outcome','reason_code','mark_source','mark_age')
                compare('diagnostic categorical fields',key,a,b,
                    [norm((a or {}).get(k)) for k in cols], [norm((b or {}).get(k)) for k in cols])
                compare('diagnostic reason structure/text',key,a,b,
                    discrete_payload((a or {}).get('reasons')), discrete_payload((b or {}).get('reasons')))
                if (a or {}).get('outcome') in ('stopped','error') or (b or {}).get('outcome') in ('stopped','error'):
                    cols = ('stage','outcome','reason_code','execution_ts_utc')
                    compare('stop',key,a,b,[(a or {}).get(k) for k in cols],[(b or {}).get(k) for k in cols])
            def sets(diag):
                result = defaultdict(lambda: [set(),set()])
                for r in diag:
                    if r.get('stage') != 'decision' or not r.get('instrument_id'): continue
                    ts = norm(r['ts_utc']); result[ts][0].add(r['instrument_id'])
                    if number(r.get('position_after')) != 0 and number(r.get('position_after')) == number(r.get('position_after')):
                        result[ts][1].add(r['instrument_id'])
                return result
            os,ns = sets(od),sets(nd)
            for ts in sorted(set(os)|set(ns)):
                for i,kind in enumerate(('instruments decided at pulse','instruments held at pulse')):
                    compare(kind,ts,None,None,sorted(os[ts][i]),sorted(ns[ts][i]))
    fields = ['workload','candidate','kind','key','recorded','current','equal','continuous_values']
    write(out/'discrete_rows.csv', discrete, fields)
    write(out/'discrete_differences.csv', [r for r in discrete if not r['equal']], fields)
    print('Discrete comparisons:', len(discrete), 'differences:', sum(not r['equal'] for r in discrete))
    print(dict(Counter(r['kind'] for r in discrete)))
else:
    raise ValueError(mode)
