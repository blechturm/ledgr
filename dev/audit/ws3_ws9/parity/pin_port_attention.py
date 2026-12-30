"""Usage: python -B dev/audit/ws3_ws9/parity/pin_port_attention.py <root> <price-rows.csv> <fresh-analysis-out> <capture-dir> [...]

All comparisons, exceptions and count replays go to the fresh analysis folder.
The preserved preparation-5 CSVs are read, never rewritten.
"""
import sys
sys.dont_write_bytecode = True
import csv
import json
import math
import pathlib
from collections import Counter, defaultdict
from pin_port_bounds import *

class PinAuditPopulationError(ValueError):
    """Refuse an ambiguous grid or an omitted committed run population."""

def write_csv(path, data, fields):
    with path.open('w', encoding='utf-8', newline='') as f:
        w=csv.DictWriter(f, fieldnames=fields, extrasaction='ignore');w.writeheader()
        w.writerows({k:('NA' if isinstance(v,float) and not math.isfinite(v) else v) for k,v in row.items()} for row in data)

def text(x):
    return json.dumps(x, sort_keys=True, ensure_ascii=True, separators=(',',':')) if isinstance(x,(list,dict)) else str(x)

def context(a,b):
    return text({side:{c:r.get(c) for c in ('price','target','target_before_risk','target_after_risk','quantity','position_before','position_after') if c in r}
                 for side,r in [('recorded',a or {}),('current',b or {})]})

def discrete_payload(x):
    x=decode(x)
    if isinstance(x,dict):return {k:discrete_payload(v) for k,v in x.items()}
    if isinstance(x,list):return [discrete_payload(v) for v in x]
    if isinstance(x,bool):return x
    if isinstance(x,(int,float)):return '<continuous>'
    if isinstance(x,str) and ',' in x and all(z.strip() in ('NA','NaN','Inf','-Inf') or math.isfinite(number(z)) for z in x.split(',')):
        return ['<continuous>' if math.isfinite(number(z)) else z.strip() for z in x.split(',')]
    return x

def align_candidate_names(d):
    """Generated labels changed; original candidate_row is the grid identity.
    Match on the supplied row, and retain every raw label in an inventory.
    This does not infer a candidate coordinate from the current view position.
    """
    inventory=[]; si=0
    for path,old in (d.get('oracle') or {}).items():
        if not isinstance(old,dict) or 'sweep' not in old:continue
        now=(d.get('now') or {}).get(path,{})
        if not isinstance(now,dict):continue
        for grid in (rows(old.get('sweep')),rows(now.get('sweep'))):
            if len({str(r.get('candidate_row')) for r in grid})!=len(grid) or len({r.get('candidate_id') for r in grid})!=len(grid):
                raise PinAuditPopulationError('Duplicate raw candidate grid: '+path)
        byrow={str(r.get('candidate_row')):r for r in rows(old.get('sweep'))}
        mapping={}
        for r in rows(now.get('sweep')):
            prior=byrow.get(str(r.get('candidate_row')))
            if prior:
                mapping[r['candidate_id']]=prior['candidate_id']
                inventory.append((path,r.get('candidate_row'),prior['candidate_id'],r['candidate_id']))
        for tab in ('sweep','sweep_returns','sweep_trades'):
            for r in rows(now.get(tab)):
                if r.get('candidate_id') in mapping:r['candidate_id']=mapping[r['candidate_id']]
        probes=d.get('probes') or []
        if si<len(probes) and isinstance(probes[si],dict):probes[si]={mapping.get(k,k):v for k,v in probes[si].items()}
        si+=1
    return inventory

def cap_for(w):
    return {'s2_sizing_batch':.25,'s2_sizing_combo':.25,'s2_sizing_risk':.25,'s2_risk_chain':.3,'s3_stale_reduction':.3}.get(w)

def restrict(tabs,rid):
    return {t:[r for r in rows(rs) if str(r.get('run_id'))==str(rid)] for t,rs in tabs.items()}

def run_pairs(w,d):
    for path,now in (d.get('now') or {}).items():
        if not isinstance(now,dict) or 'ledger_events' not in now:continue
        old=(d.get('oracle') or {}).get(path,{})
        ids=lambda tabs:{str(r['run_id']) for rs in tabs.values() for r in rows(rs) if isinstance(r,dict) and 'run_id' in r}
        if ids(now)-ids(old):
            raise PinAuditPopulationError('Current-only committed run ID: '+w+'/'+path)
    for path,old in (d.get('oracle') or {}).items():
        now=(d.get('now') or {}).get(path,{})
        if not isinstance(old,dict) or not isinstance(now,dict):continue
        if 'run_diagnostics' in old or 'ledger_events' in old:
            ids=list(dict.fromkeys(r.get('run_id') for rs in old.values() for r in rows(rs) if isinstance(r,dict) and 'run_id' in r))
            for rid in ids:
                yield path,str(rid),restrict(old,rid),restrict(now,rid),False
    sweeps=[(p,ts) for p,ts in (d.get('oracle') or {}).items() if isinstance(ts,dict) and 'sweep' in ts]
    for si,(path,old) in enumerate(sweeps):
        probes=d.get('probes') or []
        probes=probes[si] if si<len(probes) else {}
        if not isinstance(probes,dict):probes={}
        for c in rows(old.get('sweep')):
            cid=c['candidate_id']; probe=probes.get(cid,{})
            if not isinstance(probe,dict):probe={}
            oldtabs={t:[r for r in rows(old.get(m)) if r.get('run_id')==cid] for t,m in
                     [('ledger_events','memory_events'),('equity_curve','memory_equity'),('fills','memory_fills'),('run_diagnostics','memory_diagnostics')]}
            # A0 also recorded each candidate as a committed run. Reuse that
            # complete trace only after its full retained equity and closed
            # trade projections match, on the recorded side independently.
            committed=(d.get('oracle') or {}).get('run',{})
            rids={r.get('run_id') for r in rows(committed.get('equity_curve')) if str(r.get('run_id')).endswith('-'+cid)}
            retained=[r for r in rows(old.get('sweep_returns')) if r.get('candidate_id')==cid]
            for oldrid in rids:
                candidate=restrict(committed,oldrid)
                emap={norm(r['ts_utc']):r['equity'] for r in candidate.get('equity_curve',[])}
                closed=[r for r in candidate.get('fills',[]) if r.get('action')=='CLOSE']
                retained_trades=[r for r in rows(old.get('sweep_trades')) if r.get('candidate_id')==cid]
                if retained and len(emap)==len(retained) and all(same(r['equity'],emap.get(norm(r['ts_utc']))) for r in retained) and len(closed)==len(retained_trades) and all(same(a['realized_pnl'],b['realized_pnl']) for a,b in zip(closed,retained_trades)):
                    oldtabs={t:[dict(r,run_id=cid) for r in rs] for t,rs in candidate.items()}
                    oldtabs['_complete_recorded_witness']=True
                    break
            # Public witness run IDs are locators, not candidate identity.
            newtabs={t:[dict(r,run_id=cid) for r in rows(rs)] for t,rs in probe.items() if isinstance(rs,list) and t!='public_completion'}
            yield path,cid,oldtabs,newtabs,True

def main():
    root=pathlib.Path(sys.argv[1]).resolve();here=root/'dev/audit/ws3_ws9/parity'
    prices=list(csv.DictReader(open(sys.argv[2],encoding='utf-8')))
    out=pathlib.Path(sys.argv[3]);out.mkdir(parents=True,exist_ok=False)
    captures=load_captures(sys.argv[4:]);exceptions=[];discrete=[];coverage=[];numeric=[];ranks=[];retained=[]
    labels=[dict(workload=w,path=p,candidate_row=row,recorded=a,current=b) for w,d in captures.items() for p,row,a,b in align_candidate_names(d)]
    write_csv(out/'candidate_label_alignment.csv',labels,['workload','path','candidate_row','recorded','current'])
    def exception(point,w,key,a,b,tried,**kw):
        exceptions.append(dict(point=point,workload=w,key=key,recorded=text(a),current=text(b),what_was_tried=tried,**kw))
    # Point 1 uses the saved R arithmetic replay, including literal bitwise
    # numeric equality flags. Every failed reconstruction is kept.
    for r in prices:
        if r['recorded_reproduced']!='TRUE' or r['current_reproduced']!='TRUE':
            exception(1,r['workload'],r['key']+'/'+r['column'],r['recorded'],r['current'],
                      'full rounded-open/mark/booked-price trajectory and full exact trajectory; literal equality; '+text(r))
    pricework=set()
    for w,d in captures.items():
        for path,old in (d.get('oracle') or {}).items():
            now=(d.get('now') or {}).get(path,{})
            if not isinstance(old,dict) or not isinstance(now,dict):continue
            for tab,cols in [('fills',['price','qty','fee']),('trades',['realized_pnl','qty','fee']),('ledger_events',['cash_delta','qty','position_delta','fee']),('equity_curve',['equity','cash']),('sweep',METRICS),('sweep_returns',['equity'])]:
                for a,b in zip(rows(old.get(tab)),rows(now.get(tab))):
                    if any(not same(a.get(c),b.get(c)) and math.isfinite(number(a.get(c))) and math.isfinite(number(b.get(c))) for c in cols):pricework.add(w)
    graphs={}
    for w,d in captures.items():
        for path,rid,old,now,is_sweep in run_pairs(w,d):
            if rows(old.get('equity_curve')) and rows(now.get('equity_curve')):
                cap=cap_for(w)
                if w=='dense_risk_features':cap=.3 if rid.endswith('tight') else .6
                graphs[(w,path,rid)]=RunBounds(w,old,now,d.get('bars') or [],cap)
            if w not in pricework:continue
            od,nd=rows(old.get('run_diagnostics')),rows(now.get('run_diagnostics'))
            of,nf=rows(old.get('fills')),rows(now.get('fills'))
            if w=='failures':od=[r for r in od if not (r.get('run_id')=='a0-failures-bad' and str(r.get('diagnostic_seq'))=='1')]
            complete=not is_sweep or old.get('_complete_recorded_witness',False)
            # Recorded memory_diagnostics is a retained tail, not a full trace.
            # Compare exactly that tail against the keyed public witness; never
            # interpret absent earlier rows as a different decision.
            if is_sweep and not complete:
                oldseq={str(r.get('diagnostic_seq')) for r in od}
                full_new=len(nd);nd=[r for r in nd if str(r.get('diagnostic_seq')) in oldseq]
                coverage.append(dict(workload=w,path=path,candidate=rid,recorded_diagnostics=len(od),current_diagnostics=full_new,
                                     limitation='recorded retained tail only; earlier decision/holding/diagnostic rows unavailable'))
                if not of and nf:
                    coverage.append(dict(workload=w,path=path,candidate=rid,recorded_diagnostics=0,current_diagnostics=len(nf),limitation='recorded worker fills unavailable; public witness fills cannot substitute for them'))
                    of,nf=[],[]
            def compare(kind,key,a,b,va,vb):
                eq=va==vb
                row=dict(workload=w,path=path,run_or_candidate=rid,kind=kind,key=text(key),recorded=text(va),current=text(vb),equal=eq,continuous_values=context(a,b))
                discrete.append(row)
                if not eq:exception(2,w,path+'/'+rid+'/'+kind+'/pulse='+str(norm((a or b or {}).get('ts_utc')))+'/'+text(key),va,vb,
                                    'keyed discrete comparison; continuous endpoint context '+context(a,b)+'; no price threshold is inferred from size')
            completion0=rows(old.get('run_completion'))
            completion1=rows(now.get('public_completion'))
            if completion0 and completion1 and isinstance(completion1[0].get('completion'),dict):
                a=completion0[0];b=completion1[0]['completion']
                va=(a.get('intended_terminal_status'),a.get('stop_reason'),norm(a.get('achieved_end_utc')))
                vb=(b.get('completion_status'),b.get('stop_reason'),norm(b.get('achieved_end_utc')))
                compare('committed completion status/stop',rid,a,b,va,vb)
            for k,a,b in pair_rows(of,nf,['event_seq','action']):
                compare('fill instrument/side/time/quantity',k,a,b,tuple(norm((a or {}).get(c)) for c in ['ts_utc','instrument_id','side'])+(number((a or {}).get('qty')),),tuple(norm((b or {}).get(c)) for c in ['ts_utc','instrument_id','side'])+(number((b or {}).get('qty')),))
            for k,a,b in pair_rows(od,nd,['diagnostic_seq']):
                cols=['ts_utc','instrument_id','stage','outcome','reason_code','mark_source','mark_age']
                compare('diagnostic categorical fields',k,a,b,tuple(norm((a or {}).get(c)) for c in cols),tuple(norm((b or {}).get(c)) for c in cols))
                compare('diagnostic reason structure/text',k,a,b,discrete_payload((a or {}).get('reasons')),discrete_payload((b or {}).get('reasons')))
                if a and b and a.get('stage')=='decision' and a.get('instrument_id'):
                    flags=lambda r:tuple((number(r.get(c))>0)-(number(r.get(c))<0) for c in ['target_before_risk','target_after_risk','position_before','position_after'])+(not same(r.get('target_before_risk'),r.get('target_after_risk')),)
                    compare('decision signs and risk-binding flag',k,a,b,flags(a),flags(b))
                if a and b and a.get('stage')=='sizing' and a.get('reason_code') not in ('sizing_intent_unavailable',):
                    compare('sizing executable whole quantity',k,a,b,a.get('quantity'),b.get('quantity'))
                if (a or {}).get('outcome') in ('stopped','error') or (b or {}).get('outcome') in ('stopped','error'):
                    compare('stop',k,a,b,tuple((a or {}).get(c) for c in ['stage','outcome','reason_code','execution_ts_utc']),tuple((b or {}).get(c) for c in ['stage','outcome','reason_code','execution_ts_utc']))
            def sets(diag):
                res=defaultdict(lambda:[set(),set()])
                for r in diag:
                    if r.get('stage')!='decision' or not r.get('instrument_id'):continue
                    ts=norm(r['ts_utc']);res[ts][0].add(r['instrument_id'])
                    if number(r.get('position_after'))!=0 and math.isfinite(number(r.get('position_after'))):res[ts][1].add(r['instrument_id'])
                return res
            os,ns=sets(od),sets(nd)
            for ts in sorted(set(os)|set(ns)):
                for i,label in enumerate(['instruments decided at pulse','instruments held at pulse']):
                    compare(label,ts,None,None,sorted(os[ts][i]),sorted(ns[ts][i]))
    # Point 3: every retained row and each metric cell, including exact equals.
    for w,d in captures.items():
        for path,old in (d.get('oracle') or {}).items():
            if not isinstance(old,dict) or 'sweep' not in old:continue
            now=(d.get('now') or {}).get(path,{})
            if not isinstance(now,dict):now={}
            oc,nc=rows(old.get('sweep')),rows(now.get('sweep'))
            ranks.append(dict(workload=w,path=path,recorded=[r.get('candidate_id') for r in oc],current=[r.get('candidate_id') for r in nc],criteria=0,selection='recipe performs no selection or promotion'))
            if ranks[-1]['recorded']!=ranks[-1]['current']:exception(4,w,path+'/candidate table order',ranks[-1]['recorded'],ranks[-1]['current'],'stored candidate row order; no authored ranking criterion')
            for _,c0,c1 in pair_rows(oc,nc,['candidate_id']):
                cid=(c0 or c1)['candidate_id'];g=graphs.get((w,path,cid))
                if w in pricework and c0 and c1:
                    comp=decode(c0.get('completion_json'))
                    if isinstance(comp,dict):
                        va=(comp.get('intended_terminal_status'),comp.get('stop_reason'),norm(comp.get('achieved_end_utc')))
                        vb=(c1.get('completion_status'),c1.get('stop_reason'),norm(c1.get('achieved_end_utc')))
                        equal=va==vb
                        discrete.append(dict(workload=w,path=path,run_or_candidate=cid,kind='sweep completion status/stop',key='candidate_id='+cid,recorded=text(va),current=text(vb),equal=equal,continuous_values=context(c0,c1)))
                        if not equal:exception(2,w,path+'/'+cid+'/sweep completion status/stop',va,vb,'parsed recorded completion_json versus typed current completion fields; '+context(c0,c1))
                ro=[r for r in rows(old.get('sweep_returns')) if r.get('candidate_id')==cid]
                rn=[r for r in rows(now.get('sweep_returns')) if r.get('candidate_id')==cid]
                if w=='s5_workers_missing':
                    source=captures.get('s3_missing_sweep',{})
                    so=(source.get('oracle') or {}).get('sweep',{});sn=(source.get('now') or {}).get('sweep',{})
                    sr0=[r for r in rows(so.get('sweep_returns')) if r.get('candidate_id')==cid]
                    sr1=[r for r in rows(sn.get('sweep_returns')) if r.get('candidate_id')==cid]
                    signature=lambda rs:[tuple(norm(r.get(k)) for k in ('ts_utc','equity','period_return')) for r in rs]
                    if signature(ro)==signature(sr0) and signature(rn)==signature(sr1):g=graphs.get(('s3_missing_sweep','sweep',cid))
                eq=[];eb={};proof='missing old per-instrument fills/holdings/marks or unmatched public witness'
                witness=True
                if g:
                    gp={norm(r['ts_utc']):number(r['equity']) for r in rows(g.now.get('equity_curve'))}
                    witness=all(same(r.get('equity'),gp.get(norm(r['ts_utc']))) for r in rn)
                    if witness:eb={ts:v[2] for ts,v in g.equity.items()};proof='E from own ledger/quantity/mark dependencies; public committed equity matches retained equity'
                # The fixed-quantity worker recipe has no old worker trace.
                # Its complete formula can still be checked on both endpoints.
                if w=='witness_sweep_workers' and d.get('bars'):
                    q={'a':1,'b':2}[cid];bs=[r for r in d['bars'][0] if r['instrument_id']=='A'];bs.sort(key=lambda r:norm(r['ts_utc']))
                    by={norm(r['ts_utc']):r for r in bs};opening=number(bs[1]['open'])
                    for j,(_,a,b) in enumerate(pair_rows(ro,rn,['ts_utc'])):
                        if not a or not b:continue
                        ts=norm(a['ts_utc']);cl=number(by[ts]['close']);v0=5000 if j==0 else 5000+q*(round(cl,8)-round(opening,8));v1=5000 if j==0 else 5000+q*(cl-opening)
                        if abs(number(a['equity'])-v0)<=fp(v0) and abs(number(b['equity'])-v1)<=fp(v1):eb[ts]=0. if j==0 else addb(q*(abs(cl-round(cl,8))+abs(opening-round(opening,8))),fp(cl,opening),fp(q*(cl-opening)),fp(v0,v1))
                    proof='E=5000+q*(close_t-second_open), q=1/2; both endpoints checked'
                erpairs=list(pair_rows(ro,rn,['ts_utc']))
                for _,a,b in erpairs:
                    if a and b:eq.append((number(a['equity']),number(b['equity']),eb.get(norm(a['ts_utc']),NAN)))
                mb=metric_bounds(eq,.04 if w=='dense_risk_features' else 0.)
                # Maximum frozen weight: all frozen pulses, independently
                # checked against the two retained maxima before bounding.
                if g:
                    frozens=defaultdict(list)
                    for r in rows(g.now.get('run_diagnostics')):
                        if r.get('stage')=='decision' and r.get('mark_source')=='frozen_close':frozens[norm(r['ts_utc'])].append(r)
                    ratios=[]
                    for ts,rs in frozens.items():
                        if ts not in g.positions or ts not in g.equity:continue
                        h0,h1,hb=g.positions[ts];v0=v1=vb=0.
                        for r in rs:
                            iid=r['instrument_id'];p1=number(r['price']);p0=round(p1,8)
                            v0+=abs(h0.get(iid,0)*p0);v1+=abs(h1.get(iid,0)*p1)
                            vb=addb(vb,product(h0.get(iid,0),h1.get(iid,0),p0,p1,hb.get(iid,0),abs(p1-p0)),fp(v0,v1))
                        e0,e1,de=g.equity[ts];ratios.append((v0/e0,v1/e1,quotient(v0,v1,e0,e1,vb,de)))
                    if ratios and abs(max(x[0] for x in ratios)-number((c0 or {}).get('max_frozen_equity_weight')))<=fp(*(x[0] for x in ratios)) and abs(max(x[1] for x in ratios)-number((c1 or {}).get('max_frozen_equity_weight')))<=fp(*(x[1] for x in ratios)):
                        mb['max_frozen_equity_weight']=max(x[2] for x in ratios) if all(math.isfinite(x[2]) for x in ratios) else NAN
                closed=[]
                if g:
                    for a in rows(g.old.get('fills')):
                        if a.get('action')=='CLOSE':closed.append((norm(a['ts_utc']),number(a.get('event_seq')),g.get('fills',a,'realized_pnl'),number(a.get('realized_pnl'))))
                    closed.sort()
                tr0=[r for r in rows(old.get('sweep_trades')) if r.get('candidate_id')==cid]
                tr1=[r for r in rows(now.get('sweep_trades')) if r.get('candidate_id')==cid]
                tradebounds=[]
                for j,(k,a,b) in enumerate(pair_rows(tr0,tr1,['seq'])):
                    bound=NAN
                    if a and b and j<len(closed) and same(a.get('realized_pnl'),closed[j][3]):bound=closed[j][2]
                    tradebounds.append(bound)
                    for col in ['realized_pnl']:
                        check=dict(workload=w,path=path,table='sweep_trades',column=col,key=fields_key(a or b),recorded=(a or {}).get(col),current=(b or {}).get(col),bound=bound,formula='L keyed matched FIFO closed fill; own quantity/price/fee bounds')
                        numeric.append(check)
                if tradebounds and all(math.isfinite(x) for x in tradebounds):mb['avg_trade']=addb(sum(tradebounds)/len(tradebounds),fp(number((c0 or {}).get('avg_trade')),number((c1 or {}).get('avg_trade'))))
                for col in METRICS:
                    if col not in (c0 or {}) and col not in (c1 or {}):continue
                    numeric.append(dict(workload=w,path=path,table='sweep',column=col,key='candidate_id='+cid,recorded=(c0 or {}).get(col),current=(c1 or {}).get(col),bound=mb.get(col,NAN),formula=proof+'; M '+col+' from complete own equity/FIFO bounds'))
                prev=None
                for k,a,b in erpairs:
                    if a and b:
                        ts=norm(a['ts_utc']);ebound=eb.get(ts,NAN)
                        rb=NAN
                        if prev:
                            pa,pb,pe=prev;rb=addb(quotient(number(a['equity']),number(b['equity']),number(pa['equity']),number(pb['equity']),ebound,pe),fp(number(a.get('period_return')),number(b.get('period_return'))))
                        prev=a,b,ebound
                    else:ebound=rb=NAN
                    for col,bound in [('equity',ebound),('period_return',rb)]:numeric.append(dict(workload=w,path=path,table='sweep_returns',column=col,key=fields_key(a or b),recorded=(a or {}).get(col),current=(b or {}).get(col),bound=bound,formula=proof+'; quotient of adjacent equities' if col=='period_return' else proof))
    for r in numeric:
        if same(r['recorded'],r['current']):r['bound']=0.;r['classification']='inside'
        else:r['classification']='inside' if inside(r['recorded'],r['current'],r['bound']) else 'outside'
        if r['classification']=='outside':exception(3,r['workload'],r['path']+'/'+r['table']+'/'+r['key']+'/'+r['column'],r['recorded'],r['current'],r['formula']+('; no derived bound' if not math.isfinite(r['bound']) else '; own-row bound exceeded'),bound=r['bound'])
    # Keep both complete retained rows as well as their numeric vectors.
    # Time, status and win/loss are exact discrete checks, without tolerances.
    for w,d in captures.items():
        for path,old in (d.get('oracle') or {}).items():
            now=(d.get('now') or {}).get(path,{})
            if not isinstance(old,dict) or not isinstance(now,dict) or 'sweep' not in old:continue
            for tab,keys,continuous in [('sweep_returns',['candidate_id','ts_utc'],['equity','period_return']),('sweep_trades',['candidate_id','seq'],['realized_pnl'])]:
                for k,a,b in pair_rows(old.get(tab),now.get(tab),keys):
                    shared=[c for c in (a or {}) if c in (b or {}) and c not in continuous]
                    equal=bool(a is not None and b is not None and all(same(a[c],b[c]) for c in shared))
                    retained.append(dict(workload=w,path=path,table=tab,key=fields_key(a or b),recorded=text(a),current=text(b),shared_discrete_fields=text(shared),discrete_equal=equal))
                    if not equal:exception(3,w,path+'/'+tab+'/'+text(k)+'/discrete fields',a,b,'complete retained row: exact shared time/status/sequence/win-loss fields; numeric values bounded separately')
    write_csv(out/'complete_sweep_numeric_rows.csv',numeric,['workload','path','table','column','key','recorded','current','bound','classification','formula'])
    write_csv(out/'complete_retained_rows.csv',retained,['workload','path','table','key','recorded','current','shared_discrete_fields','discrete_equal'])
    write_csv(out/'discrete_rows.csv',discrete,['workload','path','run_or_candidate','kind','key','recorded','current','equal','continuous_values'])
    write_csv(out/'diagnostic_coverage.csv',coverage,['workload','path','candidate','recorded_diagnostics','current_diagnostics','limitation'])
    write_csv(out/'candidate_orders.csv',ranks,['workload','path','recorded','current','criteria','selection'])
    write_csv(out/'exceptions.csv',exceptions,['point','workload','key','recorded','current','bound','what_was_tried'])
    # These are the preserved reconciliation's counts, independently recounted
    # from its 50 per-kind rows. Numeric rechecks above never mutate that record.
    rec=list(csv.DictReader((here/'pin_port_reconciliation.csv').open(encoding='utf-8')))
    counts=Counter(r['class'] for r in rec)
    assert len(rec)==50 and counts=={'attributed with evidence':10,'attributed by bound':26,'unexplained':14}
    write_csv(out/'reconciliation_count_replay.csv',rec,list(rec[0]))
    summary=dict(workloads=len(captures),price_workloads=len(pricework),preserved_prep5_counts=dict(counts),point1_rows=len(prices),point1_reproduced=sum(r['recorded_reproduced']=='TRUE' and r['current_reproduced']=='TRUE' for r in prices),point1_by_field=dict(Counter((r['column'],r['recorded_reproduced'],r['current_reproduced']) for r in prices)),point2_rows=len(discrete),point2_differences=sum(not r['equal'] for r in discrete),point2_counts=dict(Counter(r['kind'] for r in discrete)),point2_coverage_rows=len(coverage),point3_rows=len(numeric),point3_inside=sum(r['classification']=='inside' for r in numeric),point3_missing=sum(r['classification']=='outside' and not math.isfinite(r['bound']) for r in numeric),point3_exceeded=sum(r['classification']=='outside' and math.isfinite(r['bound']) for r in numeric),point4_sweeps=len(ranks),point4_candidates=sum(len(r['recorded']) for r in ranks),exception_counts=dict(Counter(r['point'] for r in exceptions)))
    summary['point1_by_field']={str(k):v for k,v in Counter((r['column'],r['recorded_reproduced'],r['current_reproduced']) for r in prices).items()}
    summary['complete_retained_rows']=len(retained)
    summary['retained_discrete_differences']=sum(not r['discrete_equal'] for r in retained)
    prior_rows=list(csv.DictReader((here/'pin_port_reconciliation_rows.csv').open(encoding='utf-8')))
    sig=lambda r:(r['workload'],r['table'],r['column'],number(r['recorded']),number(r['current']))
    prior_unproved=Counter(sig(r) for r in prior_rows if not r['evidence'])
    current_unproved=Counter(sig(r) for r in numeric if r['classification']=='outside')
    summary['unproved_rows_only_in_preparation5']=sum((prior_unproved-current_unproved).values())
    summary['unproved_rows_only_in_preparation6']=sum((current_unproved-prior_unproved).values())
    (out/'summary.json').write_text(json.dumps(summary,indent=2),encoding='utf-8')
    print(json.dumps(summary,indent=2))

def direct_events(root, capture, pin7, pin8, out, captures_override=None):
    """Usage: python -B pin_port_attention.py --direct <root> <capture> <pin7> <pin8> <fresh-out>
    Literal event comparisons only; no arithmetic bounds or report overwrites.
    Pin traces are the previously whole-outcome-digest-gated committed witnesses,
    not actual worker observations. Retained projections are gated again here.
    """
    out.mkdir(parents=True, exist_ok=False)
    captures=load_captures([capture]) if captures_override is None else captures_override
    checks=[]; scopes=[]
    pin={f.name.removesuffix('_pin_traces.json'):json.loads(f.read_text(encoding='utf-8'))['probes']
         for folder in (pin7,pin8) for f in folder.glob('*_pin_traces.json')}
    def unique(rs, keys):
        result={}
        for r in rows(rs):
            k=tuple(norm(r.get(c)) for c in keys)
            if k in result:raise ValueError('Duplicated direct-event key '+str(k))
            result[k]=r
        return result
    def gate(tabs, retained, cid):
        e=unique(rows(tabs.get('equity_curve')),['ts_utc'])
        er=[r for r in rows(retained.get('sweep_returns')) if r['candidate_id']==cid]
        tr=[r for r in rows(retained.get('sweep_trades')) if r['candidate_id']==cid]
        cl=[r for r in rows(tabs.get('fills')) if r.get('action')=='CLOSE']
        return bool(er) and len(e)==len(er) and all((norm(r['ts_utc']),) in e and number(r['equity'])==number(e[(norm(r['ts_utc']),)]['equity']) for r in er) and len(tr)==len(cl) and all(number(a['realized_pnl'])==number(b['realized_pnl']) and norm(a['close_ts_utc'])==norm(b['ts_utc']) for a,b in zip(tr,cl))
    for w,d in captures.items():
        align_candidate_names(d)
        for path,rid,old,now,sweep in run_pairs(w,d):
            scope='committed run'
            if sweep:
                scope='committed candidate witness; not actual worker trace'
                if w in pin and rid in pin[w]:
                    old=pin[w][rid]
                    if not gate(old,d['oracle'][path],rid) or not gate(now,d['now'][path],rid):
                        raise ValueError('Retained witness gate differs '+w+'/'+path+'/'+rid)
            for tab,kind,keys in [('ledger_events','ledger fill',['event_seq']),('ledger_events','ledger delta',['event_seq']),('ledger_events','opening lot',['event_seq']),('fills','fill reader',['event_seq','action'])]:
                def subset(t):
                    rs=rows(t.get(tab))
                    if kind=='ledger fill':rs=[r for r in rs if r.get('event_type')=='FILL']
                    if kind=='opening lot':rs=[r for r in rs if r.get('source')=='opening_position']
                    return unique(rs,keys)
                left,right=subset(old),subset(now)
                scopes.append(dict(workload=w,path=path,run_or_candidate=rid,kind=kind,recorded=len(left),current=len(right),scope=scope))
                for k in dict.fromkeys(list(left)+list(right)):
                    x,y=left.get(k),right.get(k)
                    for field in (['position_delta'] if kind=='ledger delta' else ['qty','price','instrument_id','side','ts_utc','position_delta'] if kind=='opening lot' else ['qty','instrument_id','side','ts_utc']):
                        v0=(x or {}).get(field);v1=(y or {}).get(field)
                        available=x is not None and y is not None and field in x and field in y and v0 is not None and v1 is not None
                        if field in ('qty','price','position_delta'):
                            equal=available and number(v0)==number(v1)
                        else:equal=available and norm(v0)==norm(v1)
                        both_missing=x is not None and y is not None and field in x and field in y and v0 is None and v1 is None
                        checks.append(dict(workload=w,path=path,run_or_candidate=rid,kind=kind,key=text(k),field=field,recorded=v0,current=v1,standing='both missing' if both_missing else 'equal' if equal else 'different' if available else 'not available on one side',scope=scope))
    write_csv(out/'event_rows.csv',checks,['workload','path','run_or_candidate','kind','key','field','recorded','current','standing','scope'])
    write_csv(out/'event_scope.csv',scopes,['workload','path','run_or_candidate','kind','recorded','current','scope'])
    summary=[]
    for w in captures:
        row=dict(workload=w)
        for kind,prefix in [('ledger fill','ledger_fill_quantity'),('fill reader','fill_quantity'),('opening lot','opening_quantity')]:
            z=[r for r in checks if r['workload']==w and r['kind']==kind and r['field']=='qty']
            row.update({prefix+'_rows':len(z),prefix+'_compared':sum(r['standing'] in ('equal','different') for r in z),prefix+'_equal':sum(r['standing']=='equal' for r in z),prefix+'_different':sum(r['standing']=='different' for r in z),prefix+'_both_missing':sum(r['standing']=='both missing' for r in z),prefix+'_not_available':sum(r['standing']=='not available on one side' for r in z)})
        row['scope']='captured runs and gated candidate witnesses; see event_scope.csv'
        summary.append(row)
    write_csv(out/'pin_quantity_comparison.csv',summary,list(summary[0]))
    print(json.dumps(dict(workloads=len(summary),checks=len(checks),standings=dict(Counter(r['standing'] for r in checks)),quantity_standings=dict(Counter(r['standing'] for r in checks if r['field']=='qty'))),indent=2))

def delta_injections(root, capture, pin7, pin8, out):
    """Usage: python -B pin_port_attention.py --delta-injections <root> <capture> <pin7> <pin8> <fresh-out>"""
    import copy
    out.mkdir(parents=True, exist_ok=False)
    original=load_captures([capture])['s2_cost_spread']
    checks=[]
    for arm in ('oracle','now'):
        d=copy.deepcopy(original)
        ev=[r for r in rows(d[arm]['run']['ledger_events']) if number(r['event_seq'])==1]
        assert len(ev)==1
        ev[0]['position_delta']=number(ev[0]['position_delta'])+1
        direct_events(root,capture,pin7,pin8,out/arm,{'s2_cost_spread':d})
        found=list(csv.DictReader((out/arm/'event_rows.csv').open(encoding='utf-8')))
        flagged=[r for r in found if r['kind']=='ledger delta' and r['key']==text(('1',)) and r['standing']=='different']
        assert len(flagged)==1
        checks.append(dict(workload='s2_cost_spread',path='run',event_seq=1,arm=arm,
          defect='position_delta +1 only',comparison='direct ledger delta',flags=len(flagged),standing='flagged'))
    write_csv(out/'delta_injections.csv',checks,list(checks[0]))

if __name__=='__main__':
    if len(sys.argv)>1 and sys.argv[1]=='--delta-injections':delta_injections(*map(pathlib.Path,sys.argv[2:]))
    elif len(sys.argv)>1 and sys.argv[1]=='--direct':direct_events(*map(pathlib.Path,sys.argv[2:]))
    else:main()
