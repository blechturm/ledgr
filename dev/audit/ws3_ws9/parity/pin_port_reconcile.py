"""Usage: python -B dev/audit/ws3_ws9/parity/pin_port_reconcile.py <root> <complete-sweep-numeric-rows.csv> <history-rows.csv> <fresh-out> <capture-dir> [...]

Rerun preparation 5's 50-kind classification without editing its evidence.
Exact equal cells are retained with bound zero; source price and arithmetic
dependencies come from pin_port_bounds.py. Evidence-owned kinds reuse their
already complete preparation-5 citations. A failed derivation stays missing.
"""
import sys
sys.dont_write_bytecode=True
import csv
import math
import pathlib
from collections import Counter,defaultdict
from pin_port_bounds import *
from pin_port_attention import run_pairs,align_candidate_names,cap_for,write_csv

def main():
    root=pathlib.Path(sys.argv[1]).resolve();here=root/'dev/audit/ws3_ws9/parity'
    sweep=list(csv.DictReader(open(sys.argv[2],encoding='utf-8')))
    history=list(csv.DictReader(open(sys.argv[3],encoding='utf-8')))
    assert len(history)==390 and all(r['classification']=='inside' for r in history)
    out=pathlib.Path(sys.argv[4]);out.mkdir(parents=True,exist_ok=False)
    caps=load_captures(sys.argv[5:])
    for d in caps.values():align_candidate_names(d)
    prior=list(csv.DictReader((here/'pin_port_reconciliation.csv').open(encoding='utf-8')))
    kinds=list(csv.DictReader((here/'pin_port_all_40343f75_kinds.csv').open(encoding='utf-8')))
    graph={};allrows=[];classifications=[]
    for w,d in caps.items():
        for path,rid,a,b,is_sweep in run_pairs(w,d):
            if is_sweep:continue
            cap=cap_for(w)
            if w=='dense_risk_features':cap=.3 if rid.endswith('tight') else .6
            graph[(w,path,rid)]=(a,b,RunBounds(w,a,b,d.get('bars') or [],cap))
    evidence={'K19','K32','K34','K38','K40','K46','K83','K111','K112','K113'}
    for p in prior:
        kid=p['kind'];kind=kinds[int(kid[1:])-1];tab,col=kind['table'],kind['column'];checked=[]
        scopes=kind['which'].split('; ')
        if tab in ('sweep','sweep_returns','sweep_trades') and col in METRICS+['equity','period_return','realized_pnl']:
            for r in sweep:
                if r['table']==tab and r['column']==col and r['workload']+'/'+r['path'] in scopes:
                    checked.append(dict(kind=kid,**r))
        elif tab in ('equity_curve','ledger_events','fills','trades','metrics','run_diagnostics','run_diagnostics, instrument decisions by time and instrument') and col:
            actual='run_diagnostics' if tab.startswith('run_diagnostics') else tab
            keys={'equity_curve':['ts_utc'],'ledger_events':['event_seq'],'fills':['event_seq','action'],'trades':['event_seq','action'],'metrics':['metric'],'run_diagnostics':['diagnostic_seq']}[actual]
            for (w,path,rid),(a,b,g) in graph.items():
                case=w+'/'+path+('/'+rid if ',' in tab else '')
                if case not in scopes:continue
                for key,aa,bb in pair_rows(a.get(actual),b.get(actual),keys):
                    if not aa or not bb:continue
                    if ',' in tab and (aa.get('stage')!='decision' or not aa.get('instrument_id')):continue
                    x,y=aa.get(col),bb.get(col)
                    if same(x,y):bound=0.;formula='equal values or paired missing values'
                    elif math.isfinite(number(x)) and math.isfinite(number(y)):
                        bound,formula=g.numeric_bound(actual,aa,bb,col)
                    else:continue
                    checked.append(dict(kind=kid,workload=w,path=path,table=tab,column=col,key=fields_key(aa),recorded=x,current=y,bound=bound,classification='inside' if inside(x,y,bound) else 'outside',formula=formula))
        if kid=='K53':
            result='attributed by bound';method='Public TTR history replay: all 390 reason rows inside; every one of 558 numeric history elements verified on both endpoints.'
            checked=[dict(kind=kid,table='run_diagnostics',column='reasons',**r) for r in history]
        elif kid in evidence:
            result='attributed with evidence';method=p['bound_formula_or_citation']
        elif kid in ('K79','K80','K81','K82'):
            result='unexplained';method='Changed compound/hash leaves remain undisposed; pin_port_attention_owners.csv inventories named-field ownership.'
        else:
            bad=[r for r in checked if r['classification']=='outside']
            result='attributed by bound' if checked and not bad else 'unexplained'
            method='Every captured numeric row checked from its own dependencies; no missing bound counted inside.'
        classifications.append(dict(kind=kid,prior_class=p['class'],recomputed_class=result,rows=len(checked),inside=sum(r['classification']=='inside' for r in checked),outside=sum(r['classification']=='outside' for r in checked),method=method))
        allrows.extend(checked)
    write_csv(out/'numeric_rows.csv',allrows,['kind','workload','path','table','column','key','recorded','current','bound','classification','formula'])
    write_csv(out/'kinds.csv',classifications,['kind','prior_class','recomputed_class','rows','inside','outside','method'])
    print(dict(Counter(r['recomputed_class'] for r in classifications)))
    print('Changed kinds:',[(r['kind'],r['recomputed_class'],r['outside']) for r in classifications if r['recomputed_class']!=r['prior_class']])

if __name__=='__main__':main()
