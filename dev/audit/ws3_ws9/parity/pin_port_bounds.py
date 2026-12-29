"""Usage: imported by pin_port_attention.py; python pin_port_bounds.py <capture-dir> [...]

Preparation 5/6 arithmetic, with no decimal or relative tolerance. All numeric
rows are kept. NaN bounds mean missing derivation, never an inferred tolerance.
Only the fixture's own price rounding supplies a primitive difference.
"""
import csv
import json
import math
import pathlib
import re
from collections import defaultdict, deque

NAN = float('nan')
METRICS = ('final_equity total_return annualized_return volatility sharpe_ratio '
           'max_drawdown n_trades win_rate avg_trade time_in_market '
           'frozen_instrument_sessions max_frozen_equity_weight frozen_at_end_value '
           'assumed_terminal_outcomes').split()

def number(x):
    try:
        return float(x)
    except (ValueError, TypeError):
        return NAN

def norm(x):
    if isinstance(x, str) and re.match(r'^\d{4}-\d\d-\d\d', x):
        x = x.replace('.000000Z', 'Z')
        if len(x) == 10:
            x += 'T00:00:00Z'
    return x

def same(a, b):
    if norm(a) == norm(b):
        return True
    x, y = number(a), number(b)
    return math.isfinite(x) and math.isfinite(y) and x == y

def ulp(x):
    return math.ulp(abs(x)) if math.isfinite(x) else NAN

def fp(*xs):
    return 4 * ulp(max(map(abs, xs), default=0.0))

def addb(*xs):
    return sum(xs) if all(math.isfinite(x) for x in xs) else NAN

def product(q0, q1, p0, p1, dq, dp):
    return addb(abs(q0) * dp, abs(p1) * dq, fp(q0*p0, q1*p1))

def quotient(a0, a1, b0, b1, da, db):
    if not b0 or not b1:
        return NAN
    return addb(da / abs(b0), abs(a1) * db / abs(b0*b1), fp(a0/b0, a1/b1))

def inside(a, b, bound):
    return same(a, b) or (math.isfinite(bound) and abs(number(a)-number(b)) <= bound)

def price_bound(a, b):
    a, b = number(a), number(b)
    if a == b:
        return 0.0
    if math.isfinite(a) and math.isfinite(b) and abs(a-round(b, 8)) <= fp(a, b):
        return abs(b-round(b, 8)) + fp(a, b)
    return NAN

def rows(x):
    return x if isinstance(x, list) else []

def load_captures(folders):
    out = {}
    for folder in folders:
        for path in sorted(pathlib.Path(folder).glob('*_tables.json')):
            out[path.name.removesuffix('_tables.json')] = json.loads(path.read_text(encoding='utf-8'))
    return out

class Flat:
    """The recorded a0_flat prefix-free codec; never eval recorded source."""
    def __init__(self, text):
        self.s, self.i = text, 0

    def string(self):
        if self.s[self.i] == '~':
            self.i += 1
            return None
        j = self.s.index(':', self.i)
        n = int(self.s[self.i:j]); self.i = j+1
        out = self.s[self.i:self.i+n]; self.i += n
        return out

    def value(self):
        tag = self.s[self.i]; self.i += 1
        if tag in 'NFE':
            return None if tag == 'N' else '<'+tag+'>'
        if tag == 'C':
            self.i += 1
            out = [self.string(), self.string()]; self.i += 1
            return out
        if tag not in 'AL':
            raise ValueError('unexpected flat tag '+tag)
        cls = self.string()
        assert self.s[self.i] == '['
        j = self.s.index(']', self.i); n = int(self.s[self.i+1:j]); self.i = j+2
        keys, values = [], []
        for _ in range(n):
            key = None
            if self.s[self.i] == '@':
                self.i += 1; key = self.string()
            elif self.s[self.i] == '#':
                self.i += 1
            value = self.value() if tag == 'L' else self.string()
            if tag == 'A' and cls in ('numeric', 'integer') and value is not None:
                value = number(value)
            if tag == 'A' and cls == 'logical' and value is not None:
                value = value == 'TRUE'
            keys.append(key); values.append(value)
        assert self.s[self.i] == ')'; self.i += 1
        if any(k is not None for k in keys):
            return dict(zip(keys, values))
        if tag == 'A' and n == 1:
            return values[0]
        return values

def decode(x):
    if not isinstance(x, str):
        return x
    try:
        if re.match(r'^[AL]\d+:', x) or x == 'N':
            p = Flat(x); v = p.value(); assert p.i == len(x); return v
        return json.loads(x)
    except (ValueError, IndexError, AssertionError, TypeError):
        return x

def keyed(rs, columns):
    out = defaultdict(list)
    for r in rows(rs):
        out[tuple(norm(r.get(c)) for c in columns)].append(r)
    return {k+(i,): r for k, group in out.items() for i, r in enumerate(group)}

def pair_rows(a, b, columns):
    x, y = keyed(a, columns), keyed(b, columns)
    for k in dict.fromkeys(list(x)+list(y)):
        yield k, x.get(k), y.get(k)

def fields_key(r):
    return ';'.join(f'{k}={norm(r[k])}' for k in (
        'run_id', 'candidate_id', 'ts_utc', 'instrument_id', 'event_seq',
        'diagnostic_seq', 'trade_seq', 'seq', 'metric') if k in r)

class RunBounds:
    def __init__(self, workload, old, now, bars, cap=None, fraction=.9):
        self.workload, self.old, self.now = workload, old, now
        self.cap, self.fraction = cap, fraction
        self.bound = {}; self.formula = {}; self.equity = {}; self.pnl = {};self.positions={}
        self.bar = {(norm(r['ts_utc']), r['instrument_id']): r for group in bars for r in rows(group)}
        self.build()

    def put(self, table, row, column, bound, formula):
        self.bound[(table, fields_key(row), column)] = bound
        self.formula[(table, fields_key(row), column)] = formula

    def get(self, table, row, column):
        return self.bound.get((table, fields_key(row), column), NAN)

    def build(self):
        # A run pair is already restricted to one candidate/run. Match events
        # economically, so Cut 57 fact ordering is not a quantity derivation.
        o, n = self.old, self.now
        diag = list(pair_rows(o.get('run_diagnostics'), n.get('run_diagnostics'),
                              ['ts_utc', 'instrument_id', 'stage']))
        decisions = defaultdict(list)
        for _, a, b in diag:
            if a and b:
                decisions[norm(a['ts_utc'])].append((a, b))
        events = defaultdict(list)
        for _, a, b in pair_rows(o.get('ledger_events'), n.get('ledger_events'),
                                 ['ts_utc', 'instrument_id', 'event_type', 'side', 'source', 'source_fact_id']):
            if a and b:
                events[norm(a['ts_utc'])].append((a, b))
        eq_pairs = list(pair_rows(o.get('equity_curve'), n.get('equity_curve'), ['ts_utc']))
        eq_by = {norm(a['ts_utc']):(a,b) for _,a,b in eq_pairs if a and b}
        firsteq=eq_by[min(eq_by)] if eq_by else ({},{})
        cash0,cash1=number(firsteq[0].get('cash')),number(firsteq[1].get('cash'))
        held0, held1, heldb = defaultdict(float), defaultdict(float), defaultdict(float)
        targetb = {}; cashb = 0.0; lots = defaultdict(deque)
        # Opening quantities are explicit ledger evidence, not guessed from a
        # first equity value. They are processed once below.
        for ts in sorted(set(eq_by) | set(events) | set(decisions)):
            for a,b in sorted(events[ts], key=lambda z:number(z[0].get('event_seq', 0))):
                iid = a.get('instrument_id'); q0,q1 = number(a.get('qty')),number(b.get('qty'))
                p0,p1 = number(a.get('price')),number(b.get('price'))
                f0,f1 = number(a.get('fee')),number(b.get('fee'))
                isfill = a.get('event_type') == 'FILL'
                qb = 0.0 if q0 == q1 else NAN
                if isfill and q0 != q1:
                    # The prior decision's risk target minus the independently
                    # accumulated holding is the execution quantity.
                    prior = [(dt, aa, bb) for dt, pairs in decisions.items() if dt < ts
                             for aa,bb in pairs if aa.get('stage')=='decision' and aa.get('instrument_id')==iid]
                    if prior:
                        dt,aa,bb = max(prior, key=lambda x:x[0])
                        h0,h1 = held0[iid],held1[iid]
                        t0,t1 = number(aa.get('target_after_risk')),number(bb.get('target_after_risk'))
                        if abs(q0-abs(t0-h0)) <= fp(t0,h0) and abs(q1-abs(t1-h1)) <= fp(t1,h1):
                            qb = addb(targetb.get((dt,iid),NAN), heldb[iid], fp(t0,h0,t1,h1))
                pb = price_bound(p0,p1)
                fb = 0.0 if f0 == f1 else NAN
                bar = self.bar.get((ts,iid))
                if isfill and bar:
                    op = number(bar.get('open')); sign = 1 if a.get('side')=='BUY' else -1
                    spread = self.workload in ('s2_cost_chain','s2_cost_spread','s2_sizing_batch','s2_sizing_combo','s5_workers_sizing','dense_risk_features')
                    factor = 1+sign*10/20000 if spread else 1
                    u0,u1 = round(op,8)*factor,op*factor
                    if abs(p0-round(u0,8)) <= fp(p0,u0) and abs(p1-u1) <= fp(p1,u1):
                        pb = abs(u1-round(u0,8))+fp(u0,u1)
                    fee_chain = self.workload in ('s2_cost_chain','s2_sizing_batch','s2_sizing_combo','s5_workers_sizing')
                    if fee_chain or self.workload == 's2_cost_notional':
                        fixed = 1 if fee_chain else 0
                        if abs(f0-(fixed+abs(q0*u0)*5/10000)) <= fp(f0,q0*u0) and abs(f1-(fixed+abs(q1*u1)*5/10000)) <= fp(f1,q1*u1):
                            fb = addb(product(q0,q1,u0,u1,qb,abs(u1-u0)+fp(u0,u1))*5/10000, fp(f0,f1))
                cb = 0.0 if same(a.get('cash_delta'),b.get('cash_delta')) else NAN
                if isfill:
                    cb = addb(product(q0,q1,p0,p1,qb,pb), fb,
                              fp(number(a.get('cash_delta')),number(b.get('cash_delta'))))
                # Cash accumulation rounds at the cash balance's magnitude,
                # not at the often much smaller event delta's magnitude.
                cashb = addb(cashb, cb, fp(cash0,cash1,cash0+number(a.get('cash_delta')),cash1+number(b.get('cash_delta'))))
                cash0+=number(a.get('cash_delta'));cash1+=number(b.get('cash_delta'))
                for col,v,formula in [('qty',qb,'Q abs(risk target - held), propagated sizing/cap/held bounds'),
                                      ('price',pb,'P abs(T(open1)-round(T(round(open1,8)),8))'),
                                      ('fee',fb,'F fixed + abs(q*T(open))*bps/10000 before booking'),
                                      ('cash_delta',cb,'C product(q,booked price)+fee')]:
                    self.put('ledger_events',a,col,v,formula)
                pd0,pd1 = number(a.get('position_delta')),number(b.get('position_delta'))
                pdb = qb if isfill else (0.0 if pd0==pd1 else NAN)
                self.put('ledger_events',a,'position_delta',pdb,'held +/- fill quantity')
                if iid and math.isfinite(pd0) and math.isfinite(pd1):
                    held0[iid] += pd0; held1[iid] += pd1
                    heldb[iid] = addb(heldb[iid],pdb,fp(held0[iid],held1[iid]))
                if isfill and all(math.isfinite(z) for z in [q0,q1,p0,p1,f0,f1]):
                    if a.get('side') == 'BUY':
                        lots[iid].append([q0,q1,qb,p0,p1,pb,f0,f1,fb])
                    else:
                        rem0,rem1,remb=q0,q1,qb; pnlb=fb
                        while lots[iid] and (rem0>0 or rem1>0):
                            lot=lots[iid][0]; l0,l1,lb,ep0,ep1,epb,ef0,ef1,efb=lot
                            if l0<=0 or l1<=0:
                                # Different exhaustion topology needs a
                                # separate matched-leg proof, not division
                                # by an exhausted lot or a widened bound.
                                pnlb=NAN
                                break
                            use0,use1=min(rem0,l0),min(rem1,l1); ub=max(remb,lb) if math.isfinite(remb) and math.isfinite(lb) else NAN
                            ab=quotient(use0,use1,l0,l1,ub,lb)
                            allocated=product(ef0,ef1,use0/l0,use1/l1,efb,ab) if l0 and l1 else NAN
                            pnlb=addb(pnlb,product(use0,use1,p0-ep0,p1-ep1,ub,addb(pb,epb,fp(p0,ep0,p1,ep1))),allocated,fp(use0*(p0-ep0),use1*(p1-ep1)))
                            rem0-=use0; rem1-=use1; remb=addb(remb,ub,fp(q0,q1,l0,l1))
                            lot[0]-=use0;lot[1]-=use1;lot[2]=addb(lb,ub,fp(l0,l1))
                            lot[6]-=ef0*use0/l0;lot[7]-=ef1*use1/l1;lot[8]=addb(efb,allocated,fp(ef0,ef1))
                            if lot[0] <= fp(l0) and lot[1] <= fp(l1): lots[iid].popleft()
                            else: break
                        if rem0 > fp(q0) or rem1 > fp(q1): pnlb=NAN
                        self.pnl[(ts,iid,str(a.get('event_seq')))]=pnlb
                elif a.get('source')=='opening_position' and all(math.isfinite(z) for z in [q0,q1,p0,p1]):
                    lots[iid].append([q0,q1,qb,p0,p1,pb,0.,0.,0.])
            if ts in eq_by:
                self.positions[ts]=(dict(held0),dict(held1),dict(heldb))
                a,b=eq_by[ts]; vb=0.; pv0=pv1=0.; valid=True;terms0=[];terms1=[]
                for iid in sorted(set(held0)|set(held1)):
                    if not held0[iid] and not held1[iid]: continue
                    marks=[(aa,bb) for aa,bb in decisions[ts] if aa.get('stage')=='decision' and aa.get('instrument_id')==iid]
                    if marks:
                        aa,bb=marks[-1];m0,m1=number(aa.get('price')),number(bb.get('price'))
                    else:
                        bar=self.bar.get((ts,iid))
                        if bar:m1=number(bar.get('close'))
                        else:
                            current=[r for r in rows(n.get('run_diagnostics')) if norm(r.get('ts_utc'))==ts and r.get('instrument_id')==iid and r.get('stage')=='decision']
                            if current:m1=number(current[-1].get('price'))
                            else:
                                preceding=[(bt,br) for (bt,bi),br in self.bar.items() if bi==iid and bt<=ts]
                                if not preceding:valid=False;continue
                                m1=number(max(preceding,key=lambda x:x[0])[1].get('close'))
                        m0=round(m1,8)
                    if not math.isfinite(m0) or not math.isfinite(m1): valid=False;continue
                    pb=price_bound(m0,m1)
                    pv0+=held0[iid]*m0;pv1+=held1[iid]*m1
                    terms0.append(held0[iid]*m0);terms1.append(held1[iid]*m1)
                    vb=addb(vb,product(held0[iid],held1[iid],m0,m1,heldb[iid],pb),fp(pv0,pv1))
                # R's sum accumulates beyond double precision. An unordered
                # Python running sum is neither that rule nor deterministic.
                # Check endpoints with a deterministic compensated sum; the
                # propagated four-ULP-per-operation bound is unchanged.
                pv0=math.fsum(terms0);pv1=math.fsum(terms1)
                if not valid or abs(pv0-number(a.get('positions_value'))) > fp(pv0,number(a.get('positions_value'))) or abs(pv1-number(b.get('positions_value'))) > fp(pv1,number(b.get('positions_value'))): vb=NAN
                cb=cashb
                eb=addb(cb,vb,fp(number(a.get('cash')),number(b.get('cash')),pv0,pv1))
                self.equity[ts]=(number(a['equity']),number(b['equity']),eb)
                for col,bound,formula in [('cash',cb,'C sum of derived prior cash-event bounds + 4 ULP per addition'),('positions_value',vb,'V sum(q0*dMark+abs(mark1)*dHeld)+4 ULP per product/sum'),('equity',eb,'E C+V+4 ULP')]: self.put('equity_curve',a,col,bound,formula)
            eb=self.equity.get(ts,(NAN,NAN,NAN))[2]
            for aa,bb in decisions[ts]:
                iid=aa.get('instrument_id'); stage=aa.get('stage')
                p0,p1=number(aa.get('price')),number(bb.get('price'));pb=price_bound(p0,p1)
                if stage in ('decision','sizing'): self.put('run_diagnostics',aa,'price',pb,'P own decision mark rounding')
                if stage!='decision' or not iid: continue
                t0,t1=number(aa.get('target_before_risk')),number(bb.get('target_before_risk'))
                tb=0. if t0==t1 else NAN
                if t0==number(aa.get('position_before')) and t1==number(bb.get('position_before')): tb=heldb[iid]
                a0,a1=number(aa.get('target_after_risk')),number(bb.get('target_after_risk'))
                ab=tb
                if self.cap is not None and ts in self.equity and p0>0 and p1>0:
                    e0,e1,_=self.equity[ts];c0,c1=self.cap*e0/p0,self.cap*e1/p1
                    if abs(a0-min(max(t0,0),c0))<=fp(a0,t0,c0) and abs(a1-min(max(t1,0),c1))<=fp(a1,t1,c1):
                        capb=quotient(self.cap*e0,self.cap*e1,p0,p1,addb(self.cap*eb,fp(self.cap*e0,self.cap*e1)),pb)
                        ab=max(tb,capb) if math.isfinite(tb) and math.isfinite(capb) else NAN
                if a0==a1: ab=0.
                targetb[(ts,iid)]=ab
                for col,v in [('target',tb),('target_before_risk',tb),('target_after_risk',ab),('quantity',heldb[iid]),('position_before',heldb[iid]),('position_after',heldb[iid])]:self.put('run_diagnostics',aa,col,v,'Q hold or min(raw,cap*E/P); own pulse E/P and prior held bounds')
        # Fill/trade readers project the same event, sometimes twice for a
        # close/open action. Preserve each row and its own numeric columns.
        emap={(norm(a['ts_utc']),a.get('instrument_id'),str(a.get('event_seq'))):a for pairs in events.values() for a,b in pairs}
        for tab in ('fills','trades'):
            for a in rows(o.get(tab)):
                ts=norm(a.get('ts_utc') or a.get('close_ts_utc'));iid=a.get('instrument_id');seq=str(a.get('event_seq'))
                ev=emap.get((ts,iid,seq))
                for col in ('qty','price','fee'):
                    if ev:self.put(tab,a,col,self.get('ledger_events',ev,col),'same keyed booked event')
                self.put(tab,a,'realized_pnl',self.pnl.get((ts,iid,seq),0. if number(a.get('realized_pnl'))==0 else NAN),'L matched FIFO quantities, entry/exit prices and allocated entry/exit fees')

    def metric_bounds(self, old_returns, now_returns):
        er=[]
        for _,a,b in pair_rows(old_returns,now_returns,['ts_utc']):
            if a and b:
                ts=norm(a['ts_utc']);er.append((number(a['equity']),number(b['equity']),self.equity.get(ts,(NAN,NAN,NAN))[2]))
        return metric_bounds(er)

    def numeric_bound(self,table,a,b,col):
        if same(a.get(col),b.get(col)):return 0.,'equal values or paired missing values'
        direct=self.get(table,a,col)
        if math.isfinite(direct):return direct,self.formula.get((table,fields_key(a),col),'derived dependency')
        if table=='run_diagnostics':
            ts=norm(a.get('decision_ts_utc') or a.get('ts_utc'));iid=a.get('instrument_id');stage=a.get('stage')
            if col in ('quantity','position_before','position_after') and ts in self.positions:
                h0,h1,hb=self.positions[ts]
                if same(a.get(col),h0.get(iid,0)) and same(b.get(col),h1.get(iid,0)):return hb.get(iid,0),'Q independently accumulated held position at the keyed pulse'
            if stage=='risk':
                dec=[(aa,bb) for _,aa,bb in pair_rows(self.old.get('run_diagnostics'),self.now.get('run_diagnostics'),['diagnostic_seq']) if aa and bb and aa.get('stage')=='decision' and norm(aa.get('ts_utc'))==ts and aa.get('instrument_id')==iid]
                for aa,bb in dec:
                    for field in ('target_after_risk','target_before_risk','position_before'):
                        if same(a.get(col),aa.get(field)) and same(b.get(col),bb.get(field)):return self.get('run_diagnostics',aa,field),'risk diagnostic projects keyed decision '+field
            if stage=='execution':
                dec=[(aa,bb) for _,aa,bb in pair_rows(self.old.get('run_diagnostics'),self.now.get('run_diagnostics'),['diagnostic_seq']) if aa and bb and aa.get('stage')=='decision' and norm(aa.get('ts_utc'))==ts and aa.get('instrument_id')==iid]
                fills=[(aa,bb) for _,aa,bb in pair_rows(self.old.get('ledger_events'),self.now.get('ledger_events'),['event_seq']) if aa and bb and str(aa.get('event_seq'))==str(a.get('event_seq'))]
                if col in ('price','quantity') and fills:
                    aa,bb=fills[0];field='qty' if col=='quantity' else 'price'
                    if same(a.get(col),aa.get(field)) and same(b.get(col),bb.get(field)):return self.get('ledger_events',aa,field),'execution projects keyed fill '+field
                if dec:
                    aa,bb=dec[0]
                    for field in ('target_after_risk','target_before_risk','position_before','position_after'):
                        if same(a.get(col),aa.get(field)) and same(b.get(col),bb.get(field)):return self.get('run_diagnostics',aa,field),'execution projects keyed decision '+field
            if stage=='sizing' and col in ('target','target_before_risk') and ts in self.equity:
                e0,e1,de=self.equity[ts];p0,p1=number(a.get('price')),number(b.get('price'));dp=price_bound(p0,p1)
                weights={'A':.3,'B':.3,'C':.2};beta=weights.get(iid,0)*self.fraction
                if self.workload=='s3_sizing_unpriced':beta=.3
                if self.workload=='s2_sizing_reasons':
                    dates=sorted(self.equity);k=dates.index(ts)+1
                    beta=({'A':.3,'B':.3,'C':0} if k==1 else {'A':.001,'B':0,'C':.0001}).get(iid,0)*.9
                if self.workload=='s2_sizing_notice':beta=.3*.9
                q0,q1=number(a.get(col)),number(b.get(col))
                if p0 and p1 and abs(q0-beta*e0/p0)<=fp(q0,beta*e0/p0) and abs(q1-beta*e1/p1)<=fp(q1,beta*e1/p1):return quotient(beta*e0,beta*e1,p0,p1,addb(beta*de,fp(beta*e0,beta*e1)),dp),'Q beta*E/P, beta from authored sizing weights and invest_fraction; both endpoints checked'
                if self.workload=='s2_sizing_adjust' and iid in ('B','C') and p0 and p1:
                    value={'B':300,'C':150}[iid];h0,h1,hb=self.positions[ts];v0=h0.get(iid,0)+value/p0;v1=h1.get(iid,0)+value/p1
                    if abs(q0-v0)<=fp(q0,v0) and abs(q1-v1)<=fp(q1,v1):return addb(hb.get(iid,0),quotient(value,value,p0,p1,0.,dp),fp(v0,v1)),'Q held+authored add_value/P; both endpoints checked'
        if table=='metrics' and col=='value':
            eq=[self.equity[t] for t in sorted(self.equity)];mb=metric_bounds(eq,.04 if self.workload=='dense_risk_features' else 0.)
            m=a.get('metric')
            if m=='avg_trade':
                legs=[self.get('fills',r,'realized_pnl') for r in rows(self.old.get('fills')) if r.get('action')=='CLOSE']
                if legs:mb[m]=addb(sum(legs)/len(legs),fp(number(a.get(col)),number(b.get(col))))
            return mb.get(m,NAN),'M complete own equity/FIFO dependencies: '+str(m)
        return NAN,'no derived own-row dependency bound'

def metric_bounds(eq,annual_rf=0.):
    out={m:NAN for m in METRICS}
    if len(eq)<2:return out
    a0,a1,da=eq[-1];b0,b1,db=eq[0]
    ratio=quotient(a0,a1,b0,b1,da,db)
    out['final_equity']=da;out['total_return']=addb(ratio,fp(a0/b0,a1/b1))
    alpha=252/(len(eq)-1)
    out['annualized_return']=addb(abs(alpha)*max((a0/b0)**(alpha-1),(a1/b1)**(alpha-1))*ratio,fp((a0/b0)**alpha,(a1/b1)**alpha)) if a0>0 and a1>0 else NAN
    rr=[]
    for (p0,p1,dp),(e0,e1,de) in zip(eq,eq[1:]):rr.append((e0/p0-1,e1/p1-1,addb(quotient(e0,e1,p0,p1,de,dp),fp(e0/p0,e1/p1))))
    m=len(rr)
    if m>1:
        means=[sum(r[i] for r in rr)/m for i in [0,1]]
        sd=[math.sqrt(sum((r[i]-means[i])**2 for r in rr)/(m-1)) for i in [0,1]]
        dr=[r[2] for r in rr];ds=addb(math.sqrt(sum(x*x for x in dr)/(m-1)),fp(*sd))
        dm=addb(sum(dr)/m,fp(*means))
        out['volatility']=addb(math.sqrt(252)*ds,fp(*(s*math.sqrt(252) for s in sd)))
        rf=(1+annual_rf)**(1/252)-1
        excess=[mu-rf for mu in means]
        dm=addb(dm,fp(*excess))
        if sd[0] and sd[1]:out['sharpe_ratio']=addb(math.sqrt(252)*(dm/abs(sd[0])+abs(excess[1])*ds/abs(sd[0]*sd[1])),fp(*(math.sqrt(252)*excess[i]/sd[i] for i in [0,1])))
    peak0=peak1=-math.inf;peakb=0.;dds=[]
    for e0,e1,de in eq:
        peak0=max(peak0,e0);peak1=max(peak1,e1);peakb=max(peakb,de) if math.isfinite(de) and math.isfinite(peakb) else NAN
        dds.append(addb(quotient(e0,e1,peak0,peak1,de,peakb),fp(e0/peak0,e1/peak1)))
    out['max_drawdown']=max(dds) if all(math.isfinite(x) for x in dds) else NAN
    return out

if __name__ == '__main__':
    import sys
    d=load_captures(sys.argv[1:])
    print(len(d),'captured workloads; imported arithmetic helpers ready')
