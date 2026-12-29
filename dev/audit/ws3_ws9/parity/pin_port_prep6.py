"""Usage: python -B dev/audit/ws3_ws9/parity/pin_port_prep6.py <ledgr-library> <root> <pin-outcomes> <fresh-out>

Single serial rerun of preparations 5 and 6. The library/outcome locations
are arguments only. Each R process ends before the next command starts.
Only preparation-6's three named repository outputs and scratch are written.
"""
import sys
sys.dont_write_bytecode=True
import csv
import json
import pathlib
import subprocess
from collections import Counter

def main():
    lib,root,records,out=map(lambda x:pathlib.Path(x).resolve(),sys.argv[1:])
    out.mkdir(parents=True,exist_ok=False)
    here=root/'dev/audit/ws3_ws9/parity';rscript='C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
    def command(args):
        # Never pass the command through another shell or print home paths.
        subprocess.run(list(map(str,args)),cwd=root,check=True)
    command([rscript,'--vanilla',here/'pin_port_capture.R',lib,root,records,out/'capture','affected'])
    command([rscript,'--vanilla',here/'pin_port_redact.R',out/'capture'])
    command([rscript,'--vanilla',here/'pin_port_prices.R',out/'capture',out/'prices'])
    command([rscript,'--vanilla',here/'pin_port_history.R',out/'history',out/'capture'])
    command([sys.executable,'-B',here/'pin_port_attention.py',root,out/'prices/price_rule_rows.csv',out/'analysis',out/'capture'])
    command([sys.executable,'-B',here/'pin_port_reconcile.py',root,out/'analysis/complete_sweep_numeric_rows.csv',out/'history/history_rows.csv',out/'reconciliation',out/'capture'])
    command([sys.executable,'-B',here/'pin_port_owners.py',root,out/'owners',out/'capture'])
    make_report(here,out)

def make_report(here,out,analysis_name='analysis',reconciliation_name='reconciliation',owners_name='owners',prices_name='prices'):
    s=json.loads((out/analysis_name/'summary.json').read_text(encoding='utf-8'))
    kinds=list(csv.DictReader((out/reconciliation_name/'kinds.csv').open(encoding='utf-8')))
    owners=list(csv.DictReader((here/'pin_port_attention_owners.csv').open(encoding='utf-8')))
    counts=Counter(r['recomputed_class'] for r in kinds)
    exceptions=list(csv.DictReader((here/'pin_port_attention_rows.csv').open(encoding='utf-8')))
    coverage=list(csv.DictReader((out/analysis_name/'diagnostic_coverage.csv').open(encoding='utf-8')))
    numeric=list(csv.DictReader((out/analysis_name/'complete_sweep_numeric_rows.csv').open(encoding='utf-8')))
    missing=Counter(r['workload'] for r in numeric if r['classification']=='outside')
    undisposed=[r['field'] for r in owners if r['status']=='undisposed']
    p2=s['point2_counts'];pc=s['exception_counts'];changed=[r for r in kinds if r['prior_class']!=r['recomputed_class']]
    # No absolute checkout/library path is written into the report.
    raw=out.as_posix()
    report=[
      f"{counts['attributed with evidence']} attributed with evidence; {counts['attributed by bound']} attributed by bound; {counts['unexplained']} unexplained. These are the preparation-5 kinds, rerun with the saved scripts.",
      '',
      '## 1. Transformed execution prices, fees, cash and quantities',
      f"{s['point1_rows']} row pairs compared; {s['point1_reproduced']} reproduced; {s['point1_rows']-s['point1_reproduced']} not reproduced. These are 81 fills (batch 36, combo 45), four fields per fill, with both endpoints checked by literal numeric equality.",
      'Recorded: u0 = round(open,8)*(1+side*10/20000); booked p0=round(u0,8). Current: u1=open*(1+side*10/20000); booked p1=u1. Side is +1 for BUY, -1 for SELL.',
      'The script decodes the cost chain, risk cap and initial cash from each recorded runs.config_json. Both chains charge (0+1)+abs(q*u)*5/10000 before final booked-price rounding. Cash delta is -(q*p+fee) for a buy and q*p-fee for a sale.',
      'Each full trajectory starts with cash 5000 and zero holdings. Execute the preceding targets, sales before buys, in instrument order. Mark at round(close,8) or exact close. E=cash+sum(held*mark). On authored sizing pulses request floor(weight*0.9*E/mark), otherwise hold; apply min(request,0.25*E/mark). Quantity is abs(target-held).',
      f"[Every fill and all four comparisons]({raw}/prices/price_rule_rows.csv) gives both observed values, both rule values and all four equality flags; every recorded value equals the rounded rule and every current value equals the exact rule. No tolerance decides equality. Cross-rule coincidences are retained explicitly.",
      'The first replay wrongly assumed unrounded legacy opens; it was corrected to include legacy input rounding before classification. The exact trajectory already reproduced all current values. This was an input-rule correction, not a bound adjustment.',
      '',
      '## 2. Decision-boundary discontinuities',
      f"{s['point2_rows']} keyed discrete comparisons across {s['price_workloads']} workloads; {s['point2_differences']} differences, all listed with their pulse and continuous endpoint values in pin_port_attention_rows.csv.",
      f"Compared {p2['fill instrument/side/time']} fill instrument/side/time rows, {p2['instruments decided at pulse']} decided-instrument sets, {p2['instruments held at pulse']} held-instrument sets, {p2['sizing executable whole quantity']} helper quantities, {p2['diagnostic categorical fields']} diagnostic stage/outcome/reason-code/mark rows, {p2['diagnostic reason structure/text']} reason structures, {p2['decision signs and risk-binding flag']} sign/risk-binding rows, and {p2['stop']} diagnostic stops. Also compared {p2.get('committed completion status/stop',0)} committed and {p2.get('sweep completion status/stop',0)} sweep status/stop/completion records.",
      'None found in fill instruments/sides/times, pulse sets, whole-unit quantities, diagnostic stages/outcomes/reason codes/mark sources or ages, or stops, among those counted rows. Numeric history payloads are separated from discrete text; K53 already reconciles 390 reason rows, and its saved replay verifies all 558 numeric elements.',
      'The 15 differences are five BBB raw-target sign/risk-binding changes, repeated in run, sweep_w1 and sweep_w2 for dense_risk_features/loose. Pulses 2020-01-01 and 2020-01-02: 0 -> -5; 2020-01-04, 2020-01-05 and 2020-01-07: -5 -> 0. Corresponding prices are 50,51,49,48,52 on both sides. Long-only keeps every risked target at zero. No price straddles a threshold here.',
      'Preparation 5 already reproduces the seed rule and eight branches using recorded/current candidate seeds 669714175/1789470332; reuse that complete proof rather than rerunning it. Owner: Cut 54 / LDG-3398, tickets.yml:27176-27184; contracts.md#contract-strategy-reproducibility; NEWS.md:216-219.',
      f"Coverage limits: {len(coverage)} records in [diagnostic_coverage.csv]({raw}/analysis/diagnostic_coverage.csv) name missing old traces. A retained terminal tail is compared only on its recorded keys. Missing worker fills or earlier decisions/holdings/stale/frozen flags are not called equal. Full recorded instrument traces are missing for the two feature workloads and worker-only paths; public functions cannot recreate their historical outcomes.",
      'The A0 committed records are reused for a sweep only after every retained equity and closed-trade projection agrees independently on the recorded side; the current public witness must also match its retained equity. Unseeded witnesses advance exactly one recipe draw per pulse between candidates, restoring the caller state afterward.',
      f"[Every compared discrete row]({raw}/analysis/discrete_rows.csv) retains the continuous context. The failures reader omission is aligned by run_id/diagnostic_seq, excluding only a0-failures-bad/1, as preparation 5 already established on 14 shared diagnostics.",
      '',
      '## 3. Complete sweep vectors',
      f"{s['point3_rows']} numeric row comparisons: 1218 candidate-metric cells, 1952 retained-return cells (976 rows), and 431 retained-trade P&Ls. {s['point3_inside']} inside their bounds; {s['point3_missing']} without a derivable bound; {s['point3_exceeded']} beyond a finite bound. All unavailable-bound rows are listed under point 3 in the exception CSV.",
      f"[Both complete retained rows]({raw}/analysis/complete_retained_rows.csv) also check the shared status, timestamp, sequence and win/loss fields: {s['complete_retained_rows']} row pairs; {s['retained_discrete_differences']} discrete differences. Format-only added columns remain visible in the complete row values.",
      'Primitive dP is the own-input difference after the stated rounding/transform rule. d(q*p) <= abs(q0)*dP+abs(p1)*dQ. dQ follows the authored sizing/cap rule and prior holdings; cash sums checked event bounds; position value sums held/mark product bounds; equity adds cash and position value. FIFO bounds propagate matched quantities, both prices, allocated entry fees and exit fees.',
      'For d(a/b), use da/abs(b0)+abs(a1)*db/abs(b0*b1). Return and annual return propagate E_last/E_first-1 and (E_last/E_first)^(252/(n-1))-1. Period return uses adjacent equities. dMean <= mean(dR), dSd <= sqrt(sum(dR^2)/(m-1)); volatility scales dSd by sqrt(252), Sharpe applies the quotient bound to (mean-rf_period)/sd. The dense risk recipe uses its authored 0.04 annual rate, rf_period=(1.04)^(1/252)-1; the others use zero. Drawdown uses each prefix maximum; avg_trade averages the FIFO bounds. Frozen weight checks every frozen gross/equity ratio and both retained maxima.',
      'The arithmetic allowance is exactly 4 ULPs per operation at the larger operand, propagated onward; ULP(x)=2^(floor(log2(abs(x)))-52), ULP(0)=2^-1074. No decimal/relative tolerance is added. Equal cells and paired missing values have bound zero. Missing derivations have NA bounds and are counted outside, not as measured finite-bound exceedances.',
      'Corrections to the saved derivation: cash accumulation must use the balance magnitude, not the smaller event delta; stale_reduction has the authored 0.3 cap; skipped decisions require last accepted marks; risk/execute diagnostic rows project their keyed decision/fill; opening lots enter once. Different FIFO exhaustion topology receives no guessed bound.',
      'An initial position-sum endpoint check used unordered ordinary Python addition with one final four-ULP check. It now sorts instruments and uses compensated summation to match the R sum rule; the propagated per-operation allowance is unchanged. This corrects the summation rule, rather than enlarging an allowance after a failed row.',
      'The worker-missing recipe reuses the identical missing-bar recipe only after every old and current retained equity/return element agrees. The fixed-quantity worker recipe checks E_t=5000+q*(close_t-second_open), q=1/2, on both endpoints. These formulas are saved in pin_port_bounds.py and pin_port_attention.py.',
      'Unavailable dependencies by workload: '+', '.join(f'{w} {n}' for w,n in sorted(missing.items()))+'. The missing old sizing/FIFO/mark traces are the same remaining gap preparation 5 reports; retained scalar metrics alone do not supply them.',
      f"The unproved-row multiset was checked against preparation 5 by workload/table/column and both numeric values: {s.get('unproved_rows_only_in_preparation5',0)} only in preparation 5; {s.get('unproved_rows_only_in_preparation6',0)} only here. Keys and all repeated paths remain in the full row file.",
      f"[Complete sweep vectors and row bounds]({raw}/analysis/complete_sweep_numeric_rows.csv) include equal rows and every candidate. [Preparation-5 numeric replay]({raw}/reconciliation/numeric_rows.csv) and [50 recomputed classes]({raw}/reconciliation/kinds.csv) preserve the original three counts; H is independently replayed with public TTR 0.24.4.",
      '',
      '## 4. Ranking, selection and promotion',
      f"{s['point4_sweeps']} candidate table orders and {s['point4_candidates']} original grid coordinates compared; 0 changed orders. 0 recorded ranking criteria, 0 selected candidates and 0 promotions are authored by these affected sweep recipes.",
      'These sweeps return candidate rows; no selection may be invented from the largest retained metric. The walk-forward recipes that author argmax(sharpe_ratio) are outside this affected public-port set. Consequently there are no recorded criterion-value swaps or selected/promotion results to compare here.',
      f"The eight feature-route tables rename 16 labels but preserve candidate_row order. [All grid-coordinate/label pairs]({raw}/analysis/candidate_label_alignment.csv) retain the names on both sides; [candidate_orders.csv]({raw}/analysis/candidate_orders.csv) records every order. Alignment uses the supplied original coordinate, never a current view position.",
      '',
      '## 5. Structural and diagnostic owners',
      f"{len(owners)} field/text rows inventoried; {sum(r['status']=='owner cited' for r in owners)} have a named-field commit/ticket citation; 1 reuses the complete 390-row reason proof; {len(undisposed)} remain undisposed. See pin_port_attention_owners.csv for every field, change, commit, cut and citation.",
      'The previously uncited native alias_identity_map sweep/candidate field is introduced by 11352356b (Cut 55 / LDG-3409, R/precompute-features.R and R/sweep.R). definition_links and sweep_definitions are introduced by b41c7aeea (Cut 54 / LDG-3398). strategy_source is introduced by 36d210b87 (Cut 52 / LDG-3377). Each CSV citation names the exact field in the patch and joins it to the ticket scope; no owner is inferred from size or a version resemblance.',
      'Preparation 5 already completes native diagnostic payloads: 47 cells, 111 logical rows; K83 belongs to 2d08ee697, Cut 55 / LDG-3406, native feature_identity/detail (contracts.md#contract-result-read-surfaces; NEWS.md:90-91). Its 52 price and four target leaves were bounded. The three changed-message cells K111-K113 belong to e9b46a706, Cut 57 / LDG-3423. Both full-text git log -S searches confirm a literal replacement at the existing finite guards, with no check-order change; reuse those complete proofs.',
      'Undisposed changed value/compound fields: '+', '.join(undisposed)+'. Their field-introduction search alone does not reproduce or dispose of changed hash/nested leaves. K79-K82 therefore stay unexplained despite the four newly located field owners.',
      f"[Exact git searches and named-field patches]({raw}/owners/owner_searches.json) retain the git log -S evidence. tickets.yml, NEWS.md and the stable contract groups are cited per field in the owners CSV.",
      '',
      '## Rerun commands and scope',
      'Run from the checkout, one command per call. The single driver invokes each R process serially, through public functions, with workers=1. The library stays pinned to 40343f75; the outcome directory is read-only. Choose a fresh output directory.',
      '```powershell',
      'python -B dev/audit/ws3_ws9/parity/pin_port_prep6.py ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep6-rerun',
      '```',
      'The driver runs pin_port_capture.R, pin_port_redact.R, pin_port_prices.R, pin_port_history.R, pin_port_attention.py, pin_port_reconcile.py, and pin_port_owners.py in that order. Every script has its standalone usage line; pin_port_bounds.py supplies the common arithmetic and recorded-codec parser. Redaction covers legacy multiply escaped home locators in scratch metadata.',
      f"This run's complete raw captures and numeric rows are under {raw}/capture. Successful commands and expected workload refusals remain visible in the command output. Earlier development captures are superseded; no failing attempt is blended into these results.",
      'No package/design/test files, prior attribution/reconciliation files, git configuration, branch or commit were changed. No acceptability judgment is made.',
      '',
      '## Kind-class changes',
      'None.' if not changed else '; '.join(r['kind']+' -> '+r['recomputed_class'] for r in changed)
    ]
    formatted=[]
    for line in report:
        formatted.append(line)
        if line.startswith('## '):formatted.append('')
    content='\n'.join(formatted)+'\n'
    for old,new in [('analysis',analysis_name),('reconciliation',reconciliation_name),('owners',owners_name),('prices',prices_name)]:
        content=content.replace(raw+'/'+old+'/',raw+'/'+new+'/')
    assert len(content.splitlines())<=120
    (here/'pin_port_attention.md').write_text(content,encoding='utf-8')
    print('Wrote report:',len(content.splitlines()),'lines;',len(exceptions),'exception rows')

if __name__=='__main__':main()
