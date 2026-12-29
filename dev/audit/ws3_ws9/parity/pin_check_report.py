"""Usage: python -B pin_check_report.py <checkout> <completed-prep17-output>
Render the five-class table, the <=80-line answer and quantity comparison.
Earlier result files other than maintainer_table.md are never rewritten.
"""
import collections
import csv
import pathlib
import sys

root, out = map(pathlib.Path, sys.argv[1:])
here = root/'dev/audit/ws3_ws9/parity'

def read(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

def write(path, rows):
    with path.open('w',encoding='utf-8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)

def link(label, leaf):
    return f'[{label}]({out.as_posix()}/{leaf})'

rows=read(out/'replay/exact_rows.csv')
summary=read(out/'replay/pin_exact_replay.csv')
prices=read(out/'replay/complete_event_prices.csv')
qty=read(out/'direct/pin_quantity_comparison.csv')
events=read(out/'direct/event_rows.csv')
injections=read(out/'injections/injections.csv')
lookups=read(out/'injections/lookup_injections.csv')
identities=read(out/'identity-joins/identity_checks.csv')
facts=read(out/'fact-joins/fact_id_joins.csv')
fact_paths=read(out/'fact-joins/fact_path_checks.csv')
kinds=read(here/'pin_port_all_40343f75_kinds.csv')
classes=read(here/'pin_port_classes.csv')
assert len(rows)==14645 and len(summary)==458 and len({r['workload'] for r in rows})==63
assert all(r['target_verified']=='TRUE' for r in rows)
counts=collections.Counter(r['standing'] for r in rows)
assert counts=={'exact conditional arithmetic':13298,'direct reason equality':286,'both missing':1061}
assert all(r['exact']=='TRUE' for r in prices)
assert len(injections)==48 and not any(r['standing']=='passed' for r in injections)
assert all(r['refused']=='TRUE' for r in lookups)
assert len(identities)==650 and all(r['old_status']=='matched' for r in identities)
assert collections.Counter(r['new_status'] for r in identities)=={'matched':603,'port effect':47}
assert len(facts)==108 and all(r['regenerated']=='TRUE' for r in facts)
assert len(fact_paths)==23 and all(r['economic_fact_multiset_equal']=='TRUE' for r in fact_paths)
for path,total in [('identity-locations/old/table_digests.csv',90),('fact-locations/old/table_digests.csv',388)]:
    d=read(out/path); assert len(d)==total and all(r['equal']=='TRUE' for r in d)

replay_workloads={r['workload'] for r in rows}
feedback={'s2_sizing_batch','s2_sizing_combo','s2_sizing_risk','s2_risk_chain','s3_stale_reduction','dense_risk_features'}
fixed=replay_workloads-feedback
qfixed=[r for r in qty if r['workload'] in fixed]
assert len(qfixed)==57
assert sum(int(r['fill_quantity_equal']) for r in qfixed)==1859
assert not any(int(r['fill_quantity_different']) or int(r['fill_quantity_not_available']) or int(r['opening_quantity_not_available']) for r in qfixed)
# Extend the capture-level record to every recorded workload. Existing port
# column records are literal comparisons (compare.R), and establish a subset
# only when the complete quantity column AND its row keys were equal.
port_sources=[here/'pin_port_all_40343f75.csv',
 pathlib.Path('E:/ledgr-tmp/pin-port-all/prep13/restart-full-port/pin_port_all_40343f75.csv'),
 pathlib.Path('E:/ledgr-tmp/pin-port-all/prep13/crossover/pin_port_40343f75.csv')]
port=[]
for source in port_sources:
    new=read(source)
    if source==port_sources[1]:
        replaced={r['case'] for r in new}
        port=[r for r in port if r['case'] not in replaced]
    port.extend(dict(r,record=source.as_posix()) for r in new)
recorded=read(out/'recorded_quantities.csv')
qby={r['workload']:r for r in qty}; port_rows=[]
for c in classes:
    w=c['workload']
    if w in qby:
        qby[w]['evidence']='direct/event_rows.csv; direct/event_scope.csv'
        continue
    result={k:'0' for k in qty[0]}; result['workload']=w
    records=set()
    for r in recorded:
        if r['workload']!=w:continue
        prefix=r['kind']; n=int(r['rows'])
        case=w if c['step']=='0' and r['path']=='run' else w+'/'+r['path']
        rs=[x for x in port if x['case']==case and x['table']==r['table']]
        keys=['run_id','event_seq','ts_utc','instrument_id','side']+(['action'] if r['table'] in ('fills','memory_fills') else ['event_type','source'])
        complete=all(any(x['column']==col and x['status']=='same' and x['rows_oracle']==x['rows_now']==r['table_rows'] for x in rs) for col in ['qty']+keys)
        standing='equal' if complete else 'not_available'
        for suffix,add in [('rows',n),('compared',n if complete else 0),('equal',n if complete else 0),('not_available',0 if complete else n)]:
            key=prefix+'_'+suffix; result[key]=str(int(result[key])+add)
        records.update(x['record'] for x in rs)
        port_rows.append(dict(workload=w,path=r['path'],table=r['table'],kind=prefix,rows=n,standing=standing,
          comparison_record='; '.join(sorted({x['record'] for x in rs})) if rs else 'none',
          comparison_key='case='+case+';table='+r['table']+';column=qty + '+','.join(keys),
          basis='Literal full-column quantity and key equality' if complete else 'No full-column literal quantity/key comparison available'))
    result['scope']='Recorded committed and memory rows inventoried; only complete literal quantity/key port comparisons credited; other quantities unavailable'
    result['evidence']='; '.join(sorted(records)) if records else 'No current port comparison; recorded_quantities.csv counts only'
    qby[w]=result
qty=[qby[c['workload']] for c in classes]
assert len(qty)==235
write(out/'quantity_port_rows.csv',port_rows)
write(here/'pin_quantity_comparison.csv',qty)

# One home per original difference kind. Supplemental witnesses may be cited
# from another home; this never turns a conditional result into direct parity.
numeric={int(r['kind'][1:]) for r in rows}
kind_home={i:2 for i in numeric|{18,19,20,21,23,26,28,32,34,38,40,46}}
kind_home.update({i:1 for i in range(55,63)})
kind_home.update({i:3 for i in [54,77,78,79,82,85,93,115,116,117,118]})
kind_home.update({i:4 for i in list(range(3,13))+list(range(63,77))+[80,81,83,111,112,113]})
kind_home.update({i:5 for i in [1,2,13,14,15,29]+list(range(96,111))})
assert len(kind_home)==118 and set(kind_home)==set(range(1,119))
overflow={'ovf_delta_then_lot','ovf_hold_1.9','ovf_lot_then_delta','ovf_sell_1.9','ovf_sell_10'}
work_home={r['workload']:5 if r['ported']!='yes' else 3 if r['workload'] in overflow else 2 if r['workload'] in replay_workloads else 1 for r in classes}
assert len(work_home)==235
homes=['Independently compared economic events','Arithmetic conditional on those events','Identity reconciliation','Structural differences','Outstanding coverage']
lines=['# Parity evidence in the maintainer\'s five classes','',
 'Role: preparation 17 evidence, 2026-12-29. Pin `7f65733f`; compared installed build `40343f75`. No acceptability judgement. The joint Cut 64 comparison remains owed.', '',
 'Each original kind and workload has exactly one reporting home below. A home states the evidence available, not complete equality of that workload. Other sections may cite its witnesses or its outstanding fields; these are not additional classifications. The original 118-kind taxonomy is preserved. Earlier result files are historical and are superseded only to the extent explicitly stated here.', '',
 '| Class | Kinds | Workloads |','| --- | ---: | ---: |']
for n,name in enumerate(homes,1):lines.append(f'| {n}. {name} | {sum(v==n for v in kind_home.values())} | {sum(v==n for v in work_home.values())} |')
lines += ['', 'New outputs live under `E:/ledgr-tmp/pin-port-all/prep17/`. Scripts contain usage lines; run one R parent at a time. Pin and current product sessions remain separate. The audit replay loads no ledgr namespace; its row loops expose the existing arithmetic order and add no execution engine. No product code, tests or design files changed.', '',
 'Final evidence directories are `direct/`, `replay/`, `injections/`, `identity-locations/`, `identity-joins/`, `fact-locations/` and `fact-joins/`; the `*-1`/`*-2` attempts are not the standing. Reruns need fresh output directories. `pin_exact_replay.R` takes checkout, preparation-6 captures, preparation-8 evidence and fresh output. `pin_port_attention.py --direct` takes checkout, those captures, prep7-final, prep8-complete/capture and fresh output. `pin_replay_injections.R` takes checkout, the same captures, prep8-complete and fresh output. `pin_port_inventory.R --quantities` takes read-only outcomes and a fresh CSV.', '',
 'For locator gates, first run `pin_owed_facts.R --locations` with read-only outcomes and fresh probe output. Then use `pin_identity_replay.ps1` with the pin library/source/outcomes and installed lib-40343f75, `-RecordedLocations -PinOnly -Workloads` for the five overflow names, or `-RecordedLocations -FactsOnly -Workloads` for the K54 names; `-LocationBaseline` admits reruns only where the saved probe saw no existing store. Preserve original separator spelling. `pin_identity_replay_compare.py` takes the earlier old/new directories, prep11-original-final/new as new overlay and the new overflow old directory as old overlay. `pin_owed_fact_joins.R` takes the prep15/fact-endpoints, new gated pin facts and unchanged prep15/facts-new. Finally `pin_check_report.py` reads completed preparation-17 evidence. Every constructor, seal and whole-outcome digest gate is retained.', '']

def kind_inventory(home):
    lines.extend(['','| Kind | Original table / field | Standing / owner |','| --- | --- | --- |'])
    for i,k in enumerate(kinds,1):
        if kind_home[i]!=home:continue
        if home==1:
            desc='Keyed economic permutation, Cut 57 / LDG-3426; earlier exact economic-key reconciliation' if i<=58 else 'Restart shared successful-attempt values directly compared in prep13/restart; failed raw attempt remains outside this comparison'
        elif home==2:
            z=[r for r in rows if r['kind']=='K'+str(i)]
            if z:
                c=collections.Counter(r['standing'] for r in z)
                desc=f"{len(z)} rows: {c['exact conditional arithmetic']} conditional exact, {c['direct reason equality']} direct text, {c['both missing']} both missing, {c['not established']} not established"
            else:desc='Earlier owned evidence: Cut 44 / LDG-3346, LDG-3347; dense-risk target branches Cut 54 / LDG-3398; K19/K46 also Cut 57 economic ordering. Supplemental complete event prices are literal own-rule checks, not a second numeric inventory.'
        elif home==3:
            desc={54:'54 pin + 54 current fact references regenerated; all 23 economic-fact multisets equal',77:'81 effective candidates per arm; both seed formulas, 324 evaluations, 162 own-rule seed matches (prep15)',78:'87 candidates per arm joined to executed hash replays, 174 matches (prep13)',79:'All changed inventoried leaves regenerated or named port effects; previously withheld 15 leaves released',82:'All changed inventoried leaves regenerated or named port effects; previously withheld 35 leaves released',85:'Six capture repairs: 64 captured entries, 127 typed candidate-entry comparisons identical; changed parameter identity stays a port effect (prep15)',93:'All ten fingerprint lists checked under both rules (prep13)',115:'Generated labels: Cut 58 / LDG-3437; candidate-row alignment retained',116:'87 typed parameter pairs preserve member bytes; 16 change root order (prep13)',117:'Generated candidate labels: Cut 58 / LDG-3437',118:'Generated candidate labels: Cut 58 / LDG-3437'}[i]
        elif home==4:
            desc='Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail' if 5<=i<=12 else 'Public-reader projection owner: pin_port_all.R/compare.R; raw pin table lacks running_max/drawdown, no value equality claim' if i in (3,4) else 'Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields' if 63<=i<=76 else 'Complete +9/-3 attribute-name comparison; field owners below' if i in (80,81) else 'Cut 55 / LDG-3406: native diagnostic detail; shape only, not blanket value equality' if i==83 else 'Cut 57 / LDG-3423, commit e9b46a70: literal in existing finite guards changed, guard order unchanged; same class, changed message'
        else:
            desc='Recorded by pin, not compared: 5,017 values (4,997 original plus 20 restart values)' if i in (1,2) else {13:'10 of original 30 equity rows unread; 20 restart shared rows compared',14:'18 of original 28 ledger rows unread; 10 restart rows compared',15:'69 of original 159 diagnostic rows unread; 90 restart shared rows compared',29:'Current-only reader refusal, no omitted pin value established',109:'No decisions on either side; absence only',110:'Tag lookup on an unregistered run; no pin value established'}.get(i,'Same one failed strategy row recorded by pin, not compared: a0-failures-bad/diagnostic_seq=1; these 13 kinds overlap')
        lines.append(f"| K{i} | `{k['table']}.{k['column']}` | {desc} |")

def workload_inventory(home):
    lines.extend(['','| Workload (single reporting home) | Compared scope / limitation |','| --- | --- |'])
    for r in classes:
        w=r['workload']
        if work_home[w]!=home:continue
        desc='Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv' if home==2 else 'Literal-location pin rerun: all 18 tables reproduce; identity joins released' if home==3 else r['reason'] if home==5 else '480 shared-column crossover comparisons across five workloads; raw tables omitted' if r['step']=='0' else 'Public port comparison; projections and unread values remain limited as recorded below'
        lines.append(f'| `{w}` | {desc} |')

lines += ['## 1. Independently compared economic events','',
 'Recorded and current quantities are compared with literal numeric equality, with unique event keys and explicit missing sides. '+link('Every captured event/field','direct/event_rows.csv')+'; '+link('per-path trace scope','direct/event_scope.csv')+'; [per-workload counts for all 235 workloads](pin_quantity_comparison.csv). All 87 saved-capture workloads, including all 63 arithmetic workloads, have row-level comparisons. For the other workloads, existing port records are credited only when the full quantity column and run/event/action keys compare literally equal with equal row counts; missing comparisons remain unavailable. '+link('Every reused port-column witness and unavailable count','quantity_port_rows.csv')+'. This reuses comparisons rather than implying fresh execution.', '',
 'For the 57 workloads whose replay consumes supplied fill quantities, all 1,859 ledger fill quantities and all 1,859 fill-reader quantities compare directly equal. Their captured event streams contain zero opening lots: zero is an observed count, not a missing value. The six feedback workloads contribute 113 differing ledger quantities and 113 differing fill-reader quantities; these remain differences, with their Cut 44 arithmetic attribution in class 2. Across all 87 captures, 3,899 quantity occurrences compare equal, 226 differ and 61 are unavailable on one side. Opening lot quantities, bases, sides, instruments, times and position deltas are included where present; unavailable worker/overflow read surfaces remain explicit in the row file.', '',
 'The existing discrete comparator now includes fill quantity with instrument, side and time. The fresh direct-event mode uses the same captures and reports literal values, with no bound. Existing discrete witnesses are reused in their scope: 46,458 / 2,362 / 9,058 checks with 15 / 0 / 0 differences, and 47 candidate table orders. The 15 seed-branch differences belong to Cut 54 / LDG-3398. No authored ranking or promotion is inferred from candidate order.', '',
 'K53 is homed in class 2 as a mixed kind: 286 nonempty recorded/current reason strings compare directly equal; 62 differing history strings are rebuilt from bars under each rule; 42 empty pairs are both missing. None of the 328 former copy checks is now credited merely for copying. '+link('Fresh endpoints and reason standings','replay/exact_rows.csv')+'.', '',
 'Restart evidence remains: same strategy, empty params, run ID and seed 21 on both attempts, FAILED then DONE. The authorized caller-scoped withRestarts/findRestart marker replaces only the refused option trigger. Shared second-attempt equity 20, ledger 10, diagnostics 90, fills eight, trades two and metrics 18 compare equal. Failed-attempt raw rows and projection-only P&L remain unread. See `E:/ledgr-tmp/pin-port-all/prep13/restart/` and `restart-full-port/`; [strategy reproducibility](../../../../inst/design/contracts.md#contract-strategy-reproducibility), [recovery](../../../../inst/design/contracts.md#contract-persistence-telemetry-and-recovery).']
lines += ['', '| Quantity surface, all 235 workloads | Recorded/captured row occurrences | Compared | Equal | Different | Both missing | Not available on one side |',
 '| --- | ---: | ---: | ---: | ---: | ---: | ---: |']
for prefix in ('ledger_fill_quantity','fill_quantity','opening_quantity'):
    ns=[sum(int(r[prefix+'_'+suffix]) for r in qty) for suffix in ('rows','compared','equal','different','both_missing','not_available')]
    lines.append('| '+prefix+' | '+' | '.join(map(str,ns))+' |')
lines += ['', 'These are separate surfaces, with repeated path/witness observations: ledger and reader rows must not be added as distinct economic fills. Genuine missing cells in the opening side field (27 captured pairs) are labelled both missing, not equal. Unavailable rows include recorded memory traces, unported recipes and refused public readers; their quantity counts do not close those gaps.']
kind_inventory(1);workload_inventory(1)
lines += ['', '## 2. Arithmetic conditional on those events','',
 '**Exact, given the current build\'s event sequence; in 57 workloads also given its fill quantities, which are compared separately in [pin_quantity_comparison.csv](pin_quantity_comparison.csv).** This is conditional arithmetic evidence, not independent construction of the event sequence. The six feedback workloads retain the existing target/holding arithmetic. No replay input is taken from the pin economic output under comparison.', '',
 'The 36-kind inventory has 14,645 rows: 13,298 conditional exact arithmetic rows, 286 independently equal nonempty reason strings and 1,061 both-missing rows (1,019 numeric, 42 empty text). Zero not established in that inventory; no bound is credited. Both-missing rows are excluded from exact counts. '+link('Per-kind/workload counts','replay/pin_exact_replay.csv')+'; '+link('all fresh target comparisons','replay/exact_rows.csv')+'; '+link('cash/position reconstructions','replay/equity_reconstruction.csv')+'. The historical checked-in pin_exact_replay.csv is unchanged and no longer supplies the standing.', '',
 'Every target is read from the tables on each invocation, then compared with the saved inventory before replay comparison. Any disagreement refuses as stale inventory. Missing or duplicate lookup keys and invalid indexed lookups refuse; a genuine missing cell remains distinguishable from a failed lookup. The baseline verifies all 14,645 saved targets.', '',
 f'Complete event-price checks extend beyond the 36 kinds: {len(prices)} literal own-rule checks in committed runs, zero differences. '+link('All event price checks','replay/complete_event_prices.csv')+'. In particular, s2_sizing_risk event 4 and s2_cost_chain event 7 are checked in ledger_events and their fill/trade projections by event_seq (+ action for reader rows), on both arms. Cost-chain event 1 qty is covered by `direct/event_rows.csv`, workload/path/run, kind=ledger fill or fill reader, key=(1[, action]), field=qty; the original port also compares all 313 quantities in each ledger/fill column.', '',
 '| Additional arm difference | Owner and standing |','| --- | --- |',
 '| Live lot quantities re-summed on current arm | Cut 44 / LDG-3353, [fill and lot validity](../../../../inst/design/contracts.md#contract-execution-fills-and-lots). Existing implementation retained; shared lot reduction is separate from price rounding. Forcing it on both arms changed zero inventoried comparisons in the independent check. |',
 '| Copied disposition price rounded on pin arm | Intended price owner Cut 44 / LDG-3346 and LDG-3347, but no independently supplied disposition price input established that copy transformation. No disposition exists in these inputs. The unused branch was removed; replay now refuses a disposition rather than crediting copied-price rounding. |', '',
 'The capture-level injections mutate one arm at a time and rerun the corrected replay and direct-event comparator. '+link('Injection locations, stale refusals and flag counts','injections/injections.csv')+'; '+link('lookup refusals','injections/lookup_injections.csv')+'. Fee-free risk and the cost-chain with no eligible two-lot close are marked inapplicable. These are capture defects, not injected product-engine faults. The three formerly passing fields are now flagged.']
kind_inventory(2);workload_inventory(2)
lines += ['', '## 3. Identity reconciliation','',
 '**650/650 pin occurrences now match their own rule; 603/650 current occurrences match their own rule and 47 are documented port effects. Zero inventoried identity occurrences remain withheld.** The 47 are six candidate_features, six strategy_preflight, nine execution_assumptions and 26 strategy_hash occurrences. Six added params leaves are separately recorded, not extra members of the 650. '+link('Every identity occurrence','identity-joins/identity_checks.csv')+'; '+link('port effects with changed inputs','identity-joins/exceptions.csv')+'.', '',
 'The recorded database files were absent but their parent locations were accessible. Reruns at `<recorded location>` preserve the original mixed separator spelling in db_path and data.snapshot_db_path; dirname() had normalized that spelling in the first attempt. All five overflow workloads now reproduce 90/90 complete-table digests, including config_json with both locators unchanged. The unchanged whole-outcome digest condition releases their 50 identity occurrences (15 K79 and 35 K82 leaves). No locator exclusion or extra canonicalization was used. '+link('Overflow digest gate','identity-locations/old/table_digests.csv')+'.', '',
 'The 23 fact workloads reproduce 388/388 complete-table digests. All 54 pin and 54 current ledger fact references regenerate under their own fact-ID rules, join to economic assertions and compare equal as economic-fact multisets across all 23 paths. This releases the distinct 50 formerly withheld pin references. '+link('Fact digest gate','fact-locations/old/table_digests.csv')+'; '+link('all fact references','fact-joins/fact_id_joins.csv')+'; '+link('path multisets','fact-joins/fact_path_checks.csv')+'.', '',
 'K77, K78, K85, K93 and K116 retain their preparation-13/15 checks with the counts below. Field rules: Cut 54 / LDG-3398, [native parameter identity](../../../../inst/design/contracts.md#contract-native-parameter-identity); Cut 55 / LDG-3404, LDG-3409, [execution identity](../../../../inst/design/contracts.md#contract-execution-identity); Cut 57 / LDG-3426, [snapshot identity](../../../../inst/design/contracts.md#contract-snapshot-identity-and-verification); Cut 52 strategy admission and identity. Changed port strategies and captured params remain port effects, not original-input matches.', '',
 'Pin source, installed library and recorded outcomes were read-only. Relative-path/size/mtime before/after inventories agree for both new pin supervisors. These inventories do not establish historical byte identity. The historical recipes temporarily rebind snapshot construction for fixed IDs, count/delegate worker dispatch and wrap fold/memory observation seats; "unchanged pin" means the on-disk library, not the in-memory namespace. No later product source is loaded into the pin. Location-probe diagnostics are redacted; no personal locator is written into the checkout.']
kind_inventory(3);workload_inventory(3)
lines += ['', '## 4. Structural differences','',
 'Added, removed and renamed fields have named owners; ownership alone never establishes their economic values. The native diagnostic replacements belong to Cut 55 / LDG-3406 under [result read surfaces](../../../../inst/design/contracts.md#contract-result-read-surfaces). Completion_json becomes the typed completion fields of K64-K76 under Cut 55 / LDG-3408 and [completion evidence](../../../../inst/design/contracts.md#contract-persistence-completion-evidence).', '',
 '| Structural surface | Changes | Owners |','| --- | --- | --- |',
 '| All 47 attribute sets | +candidate_seed_contract, pulse_seed_contract, sweep_definitions; -seed_contract | Cut 54 / LDG-3398 |',
 '| All 47 attribute sets | +strategy_identity, strategy_source | Cut 52 / LDG-3377; Cut 55 typed component identity |',
 '| All 47 attribute sets | +strategy_record, reproducibility_level, cost_plan, risk_plan; -cost_plan_json, risk_plan_json | Cut 55 / LDG-3409 |',
 '| candidate_features, 14 to 17 columns | +definition_links, candidate_row, feature_params_hash, alias_identity_map; -alias_map_json | LDG-3398 definition links / typed parameter fingerprints; LDG-3395 candidate row; LDG-3409 native alias identity. Full named-field evidence in pin_port_attention_owners.csv, not inferred from version alone. |',
 '| Provenance v2 to v5 | +strategy_identity, alias_map, alias_identity_map, candidate_seed_contract, pulse_seed_contract, params_hash, feature_params_hash, cost_plan, risk_plan; -alias_map_json, seed_contract, cost_plan_json, risk_plan_json | Cut 52 / LDG-3377; Cut 54 / LDG-3398; Cut 55 / LDG-3404 and LDG-3409. Changed identity leaves checked separately in class 3. |', '',
 link('All 47 attribute shapes and owners','identity-joins/attribute_shapes.csv')+'; [named-field owners](pin_port_attention_owners.csv). See [native sweep inputs](../../../../inst/design/contracts.md#contract-native-sweep-inputs), [native parameter storage](../../../../inst/design/contracts.md#contract-native-parameter-storage) and [candidate evidence](../../../../inst/design/contracts.md#contract-promotion-candidate-evidence). The +9/-3 change is structural evidence, not a blanket content equality.']
kind_inventory(4)
lines += ['', '## 5. Outstanding coverage','',
 '**Recorded by the pin, not compared:** K1/K2 each omit 5,017 P&L values (4,997 original plus 20 restart values); K13/K14/K15 still omit 10/18/69 original rows respectively. K96-K108 all refer to the same one failed strategy diagnostic row, not 13 distinct rows. The 14 healthy diagnostics were compared. K29 is current-only; K109 has no decision rows on either side; K110 is a tag lookup on an unregistered run. None closes missing pin values. [Original field/path omissions](E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/omissions.csv).', '',
 'The 1,239 excluded table/path entries are 1,065 durable metadata/completion/diagnostic-pair/coverage/summary/provenance/telemetry/promotion entries and 174 memory-state/event/diagnostic/completion/equity/fill probe entries. Counts are inventories, not implied comparisons. Five crossover reruns on 40343f75 compare 480 shared columns; 50 raw table instances and 30 old-only/30 current-only column instances stay outside equality. Failed/incomplete raw data remain outside public-reader coverage.', '',
 '| Public path / remaining witness | Obstruction / exact remaining scope |','| --- | --- |',
 '| Recovery after durable completion | The recorded s5_recover_completion replaces private ledgr_run_finalize() after durable completion. No exported fault argument/callback reaches that point. Strategy-stage failure is earlier and is not a cover. |',
 '| Two-fold walk-forward selection | Both exported list makers impose a one-second training/test boundary gap; both recorded folds require 86,400 seconds. Single ledgr_fold() objects match, but the explicit fold-list constructor is not exported. Recorded test spans are three and five days. No substitute windows compared. |',
 '| 63 engine-internal workloads | 0 covered, 17 partly covered, 46 uncovered. Each original row names its public behavior, any compared public witness and all remaining assertions in [internal_workload_map.csv](internal_workload_map.csv). None is called ported. |',
 '| Full actual two-worker traces | fe_bar_native and fe_declared implicit_w2/reuse_w2, s5_workers_sizing, s5_workers_missing, witness_sweep_workers: no exported reader returns actual worker complete ledger/events, all fills/open FIFO lots, cash/position equity decomposition or all-pulse decision/risk/sizing/valuation marks and holdings. Sweep readers return retained net equity/returns, closed trades and selected diagnostic rows. Both arms\' expanded traces are committed witnesses, not actual worker observations. |',
 '| Other unported workloads | Ten mutable-environment strategies are refused by admission; two retired controls have no established portable equivalent. |',
 '| Joint Cut 64 build | This task uses installed 40343f75. Joint-candidate parity and all applicable qualifications remain owed. |', '',
 'No identity or fact-reference occurrence remains withheld by the locator gate. All unread stored values, unavailable actual worker traces, unported recipes/internal assertions and the joint-build comparison remain withheld as parity evidence. Constructor and reader limitations are witnessed under `E:/ledgr-tmp/pin-port-all/prep15/paths-final/` and `surfaces/`; no new engine, private current hook or admission workaround was introduced.']
kind_inventory(5);workload_inventory(5)
lines += ['', '## Questions for the maintainer','', '| Question | Options left by the evidence |','| --- | --- |',
 '| Which uncovered internal assertions remain release obligations? | Require faithful witnesses for all; require the public economics plus named internal invariants; or explicitly disposition individual assertions in the 63-row map. |',
 '| How are omitted stored values to be verified? | Supply another exported reader; authorize a separate read-only stored-table audit; or explicitly disposition named values. Existing projections do not choose among these. |',
 '| How are actual worker paths and the two blocked public paths to be witnessed? | Authorize a suitable observation/injection/constructor route, or explicitly disposition each gap. Committed witnesses and substitute folds do not discharge them. |',
 '| What parity evidence is required on the joint Cut 64 candidate? | Apply the established applicability/invalidation rules to retained evidence and repeat invalidated comparisons, or require the full comparison again. This build supplies no joint-candidate result. |', '',
 'The former locator-exclusion question is discharged by literal-location reruns. No relaxation, acceptance of remaining gaps or supported recommendation is implied. Earlier result files other than this table were left unchanged; no commit, push, branch or Git-configuration change was made.']
(here/'maintainer_table.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')

answer=['# Answer to the exact-replay check','',
 'Preparation 17, 2026-12-29. Pin 7f65733f; current installed 40343f75. Capture-level injections only. No disposition of parity gaps.', '',
 '| Item | Status | Result / evidence under E:/ledgr-tmp/pin-port-all/prep17/ |','| --- | --- | --- |',
 '| 1. Fill quantities / opening lots | done; unavailable sides counted | All 235 workloads inventoried from captures and literal port-column/key records. All 57 supplied-quantity workloads: 1,859 ledger + 1,859 reader quantities literally equal; zero opening lots observed there. Across 87 captures: 3,899 equal, 226 different, 61 unavailable quantity occurrences. pin_quantity_comparison.csv; direct/event_rows.csv, event_scope.csv, quantity_port_rows.csv. Fill quantity added to the discrete comparison. |',
 '| 2. K53 reason text | done | 286 nonempty strings directly equal, 62 rebuilt from bars under each rule, 42 both empty. Zero neither equal nor rebuilt. replay/exact_rows.csv. |',
 '| 3. Both missing | done | 1,019 numeric + 42 empty-text pairs counted separately: 1,061 both missing, excluded from exact. |',
 '| 4. Stale targets | done | All 14,645 endpoints read from captured tables on every run, saved inventory checked against them; discrepancies refuse. Injections retain the stale-target refusal and rerun with refreshed table targets. |',
 '| 5. Previously passing fields / lookups | done | complete_event_prices.csv literally checks risk event 4 and cost-chain event 7 prices on both arms; direct/event_rows.csv checks cost-chain event 1 qty. All three injected defects now flagged. Duplicate/unmatched keys and invalid indices refuse, with lookup_injections.csv. |',
 '| 6. Other arm differences | done | Current live-lot re-sum: Cut 44 / LDG-3353. Copied disposition-price round: no independent input established it; no disposition occurs here, so unused branch removed and future dispositions refuse. Intended price owners LDG-3346/3347; no unused rule credited. |',
 '| 7. Locator fields | done | Preserve mixed separator spelling at <recorded location>: overflow 90/90 tables and K54 388/388 tables reproduce under unchanged digest condition. All 650 pin identity occurrences now match; 603 current matches + 47 port effects. All 54+54 fact references join; 23 economic multisets equal. No locator exclusions. |',
 '| 8. Injections | done | All applicable scenarios below flagged. Fee-free risk and no eligible cost-chain two-lot close marked inapplicable. Complete keys, stale refusals and per-comparison flags: injections/injections.csv; helper refusals: injections/lookup_injections.csv. |', '',
 'The five-class table gives every one of the 118 kinds and 235 workloads one reporting home; it states remaining stored-value, public-path, internal, worker and joint-build gaps explicitly. Arithmetic: 13,298 conditional exact + 286 direct-text + 1,061 both missing = 14,645, zero not established within that inventory.', '',
 'Injection counts below are replay / complete-event-price / targeted-direct-quantity flags. Both arms are listed separately. Every defect location is retained in the linked CSV; fee deferral uses the first two charged events, lot swap the first eligible partial two-lot close, mark the first held pulse with a next bar, and cash the final row. Previous prices use risk/batch/combo event 4 and cost-chain event 7; quantity uses event 1. These are explicitly located reruns of the reviewer\'s defect classes, not a claim of identical unspecified scratch edits.', '',
 '| Workload | Side | Injected defect / where | Flagged by replay / prices / direct, or inapplicable |','| --- | --- | --- | --- |']
for r in injections:
    flag=f"{r['replay_flags']} / {r['price_flags']} / {r['direct_flags']}" if r['standing']=='flagged' else r['standing']
    answer.append(f"| {r['workload']} | {'pin' if r['arm']=='oracle' else 'current'} | {r['defect']}; {r['where']} | {flag} |")
answer += ['', 'The three formerly passing fields are included on both sides: risk previous-price event 4, cost-chain previous-price event 7, and cost-chain quantity event 1. Earlier outputs other than maintainer_table.md are unchanged; scripts were corrected in place. No commit was made.']
assert len(answer)<=80
(here/'replay_check_answer.md').write_text('\n'.join(answer)+'\n',encoding='utf-8')
print('Rendered five classes:',dict(collections.Counter(kind_home.values())),dict(collections.Counter(work_home.values())))
print('Answer lines:',len(answer),'direct quantities:',len(qty),'workloads')
