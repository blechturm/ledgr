"""Usage: python -B pin_check_report.py <checkout> <completed-prep13-out>
Render the table and answer from completed evidence; earlier results stay read-only.
"""
import collections
import csv
import pathlib
import shutil
import sys

root, out = map(pathlib.Path, sys.argv[1:])
here = root / 'dev/audit/ws3_ws9/parity'

def read(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

summary = read(out/'replay/pin_exact_replay.csv')
exact = read(out/'replay/exact_rows.csv')
assert len(exact)==14645 and all(r['exact']=='TRUE' for r in exact)
assert len(summary)==458 and len({r['workload'] for r in summary})==63
assert sum(int(r['exact']) for r in summary)==14645
assert all(int(r['not_established'])==0 and int(r['inside_fault_sensitive_bound'])==0 for r in summary)
restarts=read(out/'restart/restart_status.csv')
assert len(restarts)==4 and all(r['equal']=='TRUE' and r['params_unchanged']=='TRUE' for r in restarts)
restart_cmp=read(out/'restart-full-port/pin_port_all_40343f75.csv')
assert not any(r['status'].startswith('values differ') or r['status']=='row count differs' for r in restart_cmp)
cross=read(out/'crossover/pin_port_40343f75.csv')
assert collections.Counter(r['status'] for r in cross)=={
    'same':480,'column only in the oracle':30,'column only on this build':30,'no counterpart read on this build':50}
hashes=read(out/'inventory-complete/risk_hash_checks.csv')
feature_params=read(out/'inventory-complete/feature_params_checks.csv')
fingerprints=read(out/'inventory-complete/fingerprint_checks.csv')
assert len(hashes)==174 and all(r['equal']=='True' for r in hashes)
assert len(feature_params)==87 and all(r['equal']=='True' for r in feature_params)
assert len(fingerprints)==10 and all(r['old_equal']=='True' and r['new_equal']=='True' for r in fingerprints)
shutil.copyfile(out/'replay/pin_exact_replay.csv',here/'pin_exact_replay.csv')
link=lambda label,leaf:f'[{label}]({out.as_posix()}/{leaf})'
kindcounts=collections.Counter()
workcounts=collections.defaultdict(lambda:[0,0])
for r in summary:
    kindcounts[r['kind']]+=int(r['rows'])
    workcounts[r['workload']][0]+=1
    workcounts[r['workload']][1]+=int(r['rows'])
lines=[
    '# Parity against the pin outcomes: where every workload and every difference stands',
    '',
    'Role: maintainer evidence table, preparation 13, 2026-12-29. Compared build: `40343f75` (`lib-40343f75`); pin outcomes: `7f65733f`. Earlier result files remain historical evidence. This revision replaces their bound classification and restart comparison; it makes no disposition. The joint Cut 64 comparison remains owed.',
    '',
    '## 1. The 235 recorded workloads',
    '',
    '| Workloads | State | Record |',
    '| ---: | --- | --- |',
    f'| 5 | Crossover reruns on 40343f75: 480 shared-column comparisons equal. Ten raw table types per workload (50 table instances) omitted; 30 old-only and 30 current-only column instances stay outside equality. | {link("rerun", "crossover/pin_port_40343f75.csv")} |',
    '| 155 | Public ports compared. The original two difference-free workloads were refusal paths. The two restart successes now compare too; the 118-kind taxonomy below retains its original IDs rather than silently recounting a new taxonomy. | `pin_port_all_40343f75*.csv`; prep13 restart evidence |',
    '| 63 | Engine-internal recipes remain unported. An exhaustive behavior-to-ported-witness mapping has not been completed in this run. The two additional public paths (completion recovery after a durable-completion fault; two-fold walk-forward selection) remain unported and uncompared. | `pin_port_classes.csv`, `pin_port_map.md`; independent check section 8 |',
    '| 10 | Recorded mutable-environment strategies remain unported; admission refuses them. | `pin_port_all_adapters.R`; original port run records |',
    '| 2 | Recorded control retired at the switch; no portable equivalent established. | `pin_port_map.md` |',
    '',
    'Both restart recipes now use the helper-workloads.R caller-scoped `withRestarts()` / `findRestart()` marker. Each retains one strategy, empty params, run ID and seed 21 across attempts: first FAILED, second DONE. Completed shared equity (10 rows each), ledger (6 opening / 4 plain), diagnostics (45 each), fills (4 each), trades (1 each) and metrics (9 each) compare equal. First-attempt status and the injected condition compare; failed-attempt raw rows remain unread, not equal. The injection mechanism differs from the recorded option switch. Direct `getOption()` is refused by strategy reproducibility; moving that switch into params changes identity. The authorized marker replaces only the fault trigger.',
    f'Restart evidence: {link("statuses", "restart/restart_status.csv")}, {link("all table/column comparisons", "restart/restart_comparisons.csv")}, {link("shared runner rerun", "restart-full-port/pin_port_all_40343f75.csv")}. The common adapters now use this port, without editing recorded recipes or outcomes.',
    'The refusal follows [strategy reproducibility](../../../../inst/design/contracts.md#contract-strategy-reproducibility); same-identity fresh replacement follows [telemetry and recovery](../../../../inst/design/contracts.md#contract-persistence-telemetry-and-recovery); a changed parameter conflicts under [native parameter identity](../../../../inst/design/contracts.md#contract-native-parameter-identity).',
    '',
    '## 2. The 118 original kinds of difference',
    '',
    '| Kinds | Class and standing | Evidence / limitation |',
    '| ---: | --- | --- |',
    '| 23 | Projection effects remain partly or wholly not compared | Explicit omitted-value counts below; neither a field owner nor a reader refusal establishes equality. |',
    '| 4 | Restart differences closed on compared values: K59-K62 | Fills, trades, metrics and successful-attempt conditions now compare equal. Raw tables and equity P&L columns remain separate omissions. |',
    '| 41 | Owned by a cut; not a blanket equality claim | Earlier named-field/value evidence remains. K78 and K116 are execution-reconciled. K93 now has all ten fingerprint-list replays joined. K54, K77 and K85 still lack the further execution checks named below. |',
    '| 12 | Attributed with evidence | Earlier 10 plus preparation 11\'s K80/K81 complete structural reconciliation. |',
    '| 36 | **Exact**, every inventoried row reproduced | 14,645 row comparisons from current-side inputs; no credited bound, zero not established within this group. |',
    '| 2 | **Not established**: K79/K82 | Fifty identity occurrences remain withheld by the pin digest condition. |',
    '',
    'The arithmetic replay receives only current-side tables, fixture bars and constructor inputs. Opening cash is read from the recipe constants, never either equity output. Input opens and marks are rounded to eight decimals for the pin rule; transformed booking prices round again after fees are calculated. Quantity feedback uses the reconstructed cash/holdings/marks and the authored cap and sizing rules. FIFO readers report gross realization, with fees separate; book realization subtracts fees. All sums and formulas use R arithmetic in their stated order. Equality is literal, including missing values and the full history-reason strings. The public metrics rule withholds annualized fields for an incomplete requested window; sweep metrics retain their native rule. No pin output supplies a replay input; pin keys serve only alignment and pin values serve only comparison.',
    'Cash, position value and equity are independently reconstructed on both arms: the recorded equity and current equity each equal their reconstructed cash plus reconstructed position value on all 1,517 K17 rows. K16 checks 1,520 cash rows; K27 checks 920 position-value rows. The former 324 sizing checks are included in the broader replay. K53\'s 390 full reason strings are exact, including the 558 numeric history elements previously bounded. This does not claim comparison of omitted equity P&L columns.',
    f'Per kind/workload: [pin_exact_replay.csv](pin_exact_replay.csv) (458 groups across 63 affected numeric workloads, a different set from the 63 internal workloads). {link("Every row, endpoints, replays and result", "replay/exact_rows.csv")}; {link("cash-plus-position reconstructions", "replay/equity_reconstruction.csv")}. No fault-sensitive bound remains; its smallest rejected defect is inapplicable. Nonmatches are retained as not established by the script, never assigned a tolerance.',
    '',
    '| Kind | Rows | Standing |',
    '| --- | ---: | --- |']
lines += [f'| {k} | {kindcounts[k]} | exact |' for k in sorted(kindcounts,key=lambda k:int(k[1:]))]
lines += [
    '',
    '| Workload | Kinds moved from bound to exact | Rows |',
    '| --- | ---: | ---: |']
lines += [f'| {w} | {v[0]} | {v[1]} |' for w,v in sorted(workcounts.items())]
lines += [
    '',
    'Discrete evidence is reused within its compared scope: 46,458 / 2,362 / 9,058 keyed comparisons with 15 / 0 / 0 differences, and 47 candidate table orders. The 15 are the already evidenced dense-risk seed branches; no ranking, selection or promotion was authored by those sweeps. Current priority traces are serial or committed candidate witnesses gated by retained equity and close P&L/time. **Full current two-worker traces have not been compared.** Neither the exact replay nor the old discrete counts closes that gap.',
    '',
    '| Former reading-only kind | Standing now |',
    '| --- | --- |',
    f'| K78 risk_chain_hash | Reconciled by execution: all 87 candidate columns match each arm\'s saved dual-rule replay (174 checks), freshly joined. {link("checks", "inventory-complete/risk_hash_checks.csv")} |',
    f'| K116 feature_params | Reconciled: all 87 pairs preserve typed member bytes after root-key ordering; 16 records change root order. {link("checks", "inventory-complete/feature_params_checks.csv")} |',
    f'| K93 feature_fingerprints | Reconciled by execution: all ten lists under both rules, including both dense-risk pin lists. Preparation 11\'s executed, digest-gated replays were joined back to the actual lists here. {link("checks", "inventory-complete/fingerprint_checks.csv")} |',
    '| K54 source_fact_id | Not established by complete execution: every old/new ID still needs regeneration and an economic-fact join, across the 23 differing paths. |',
    '| K77 execution_seed | Not established by complete execution: both seed formulas still need evaluation on every effective candidate record in all 44 differing paths, including port captures. The 15 branch witnesses cover only their stated subset. |',
    '| K85 params | Input change identified, equivalence not established: the six added capture records still need comparison against the original closure captures. Root ordering and the earlier 47 pin / 41 current original-grid matches do not supply that check. |',
    '',
    '### Recorded values omitted by projections',
    '',
    '| Kind | Recorded values now compared or not compared |',
    '| --- | --- |',
    '| K1 | 4,997 realized-P&L values in the original group: **recorded by the pin, not compared**. The two newly readable restart successes add 20 more omitted values of this class. |',
    '| K2 | 4,997 unrealized-P&L values in the original group: **recorded by the pin, not compared**. The restart successes add 20 more. |',
    '| K13 | Original 30 equity rows: 20 restart-success rows compare on shared columns; remaining 10 rows **recorded by the pin, not compared**. Old-only P&L columns remain omitted separately. |',
    '| K14 | Original 28 ledger rows: 10 restart-success rows compare; remaining 18 rows **recorded by the pin, not compared**. |',
    '| K15 | Original 159 diagnostic rows: 90 restart-success rows compare on shared fields; remaining 69 rows **recorded by the pin, not compared**. |',
    '| K59 | All eight recorded restart-success fill rows now compared and equal. |',
    '| K60 | Both recorded restart-success trade rows now compared and equal. |',
    '| K61 | All 18 recorded restart-success metric rows now compared and equal. |']
lines += [f'| K{k} | failures/run: the same one failed strategy row is **recorded by the pin, not compared**'+
          (' (row-presence/count assertion).' if k==96 else f' in `{["run_id","diagnostic_seq","ts_utc","instrument_id","stage","outcome","reason_code","mark_source","mark_age","decision_ts_utc","execution_ts_utc","event_seq"][k-97]}`.')+' |' for k in range(96,109)]
lines += [
    '',
    f'These thirteen failure kinds overlap the same omitted row `a0-failures-bad/diagnostic_seq=1`; the 14 healthy keyed rows are compared, and the failed row is not. {link("Original omissions by path/field", "inventory-complete/omissions.csv")}. K3/K4/K29 are current-only surfaces, K109 has no decision rows on either side, and K110 is a tag lookup on an unregistered run; none verifies an omitted pin value.',
    'The 1,239 not-compared table/path entries are 1,065 durable run metadata/completion/diagnostic-pair/coverage/summary/provenance/telemetry/promotion entries and 174 memory-state/event/diagnostic/completion/equity/fill probe entries; these counts overlap neither a claim of compared stored values nor one of equality.',
    '',
    '## 3. Changed identity values',
    '',
    'Preparation 11 supersedes the older claim that 490 occurrences lack original inputs: 600/650 pin occurrences are credited and 603 current occurrences match their own rule; 47 current occurrences are documented port effects, not original-input rule matches. K80/K81 are attributed with complete structure evidence; K79/K82 retain their withheld leaves.',
    'The 50 withheld occurrences belong to `ovf_delta_then_lot`, `ovf_hold_1.9`, `ovf_lot_then_delta`, `ovf_sell_1.9` and `ovf_sell_10` (ten each). Their 85/90 table digests match. The five differing tables are `run/runs`, solely `runs.config_json` fields `db_path` and `data.snapshot_db_path`; **every other table and field is equal** in the saved locator diagnosis. No strategy, parameter, snapshot-fact or policy input is missing. A literal match would require recreating the original absolute database locations, their nested config locator values and resulting canonical config bytes, while preserving all other inputs. That location is not recreated under the required scratch root. None of these 50 occurrences is credited. Removing the locators diagnoses the difference only.',
    'Evidence: [pin_identity_replay.md](pin_identity_replay.md), `prep11-result/identity_checks.csv`, `prep11-final/old/table_digests.csv` and `prep11-locators-final/old/digest_differences.csv` under the shared scratch root.',
    '',
    '## 4. How the pin was used',
    '',
    'The earlier ten pin reruns reproduce all 118 recorded outcome tables by the unchanged digest condition (56 + 62); this run reuses that evidence and does not rerun or modify the pin. “Without any change to the pin” refers to the **on-disk installed library**. The historical recipes temporarily rebind `ledgr_snapshot_from_df` in memory to supply a fixed snapshot ID, and `ledgr_sweep_eval_candidate_tasks_parallel` to count and delegate worker dispatch. Their fold/memory observers also wrap internal observation seats. These are historical recipe bindings, not an unchanged in-memory namespace. No later product source is loaded into the pin.',
    'The earlier size/mtime before/after inventories support unchanged on-disk files during those runs; they do not prove historical byte identity. Pin source, library and recorded outcomes were read-only throughout this task. Current execution uses the installed library through exports; standalone audit arithmetic loads no product namespace.',
    '',
    '## 5. What is still owed',
    '',
    'This run prioritised points 1 and 2 as the brief directs. Still owed: K54 complete fact-ID/economic-fact joins; K77 both formulas over all effective candidate records; K85 the six closure-capture equivalence checks; the reviewed 63-row internal behavior/ported-name/uncovered-assertion mapping; the public completion-recovery and two-fold walk-forward ports and comparisons; and the joint Cut 64 comparison. Full current two-worker trace comparison is not done. Omitted stored values remain unverified where explicitly counted above. The 50 overflow identity occurrences remain withheld, not an input-recovery failure.',
    '',
    'Reproduce one R parent at a time; each output directory must be fresh. Scripts contain their usage lines. Arithmetic replay reuses the saved current captures; restart and crossover commands execute 40343f75 anew. Earlier development attempts under prep13 are superseded by `replay`, `restart`, `restart-full-port`, `crossover` and `inventory-complete`.',
    '```powershell',
    "& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_exact_replay.R . E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep8-complete E:/ledgr-tmp/pin-port-all/prep13-rerun/replay",
    "& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_check_restart.R ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep13-rerun/restart",
    "& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep13-rerun/restart-full-port s5_restart_opening,s5_restart_plain",
    'New-Item -ItemType Directory E:/ledgr-tmp/pin-port-all/prep13-rerun/crossover',
    "& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_port.R ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep13-rerun/crossover",
    'python -B dev/audit/ws3_ws9/parity/pin_check_inventory.py . E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep7-final E:/ledgr-tmp/pin-port-all/prep13-rerun/inventory-complete E:/ledgr-tmp/pin-port-all/prep11-result',
    'python -B dev/audit/ws3_ws9/parity/pin_check_report.py . E:/ledgr-tmp/pin-port-all/prep13-rerun',
    '```',
    'The audit arithmetic uses row loops to expose the operation order; it is not shipped ingest/fold/reader code or a second package execution entry point. Corrections before final classification: session-open lookup must use the same close-stamped session bar, fill P&L is gross rather than net of the separately reported fee, sizing missing fields remain missing, candidate caps use the current grid key, and incomplete public metric withholding differs from native sweep metrics. No correction widens a tolerance; no tolerance is used.',
    '',
    '## 6. Questions for the maintainer',
    '',
    '| Question | Options left by the evidence |',
    '| --- | --- |',
    '| Which uncovered internal assertions remain release obligations? | Require faithful witnesses for all; require the public economics plus named internal invariants; or explicitly disposition particular remaining assertions after the 63-row mapping. No whole-set disposition is established here. |',
    '| How are omitted stored values to be verified? | Add another exported read route; authorize a separate read-only stored-table audit; or explicitly disposition named stored values. Current projection equality does not choose among them. |',
    '| Are the two overflow locator fields excluded from canonical parity? | Preserve the literal digest condition and recreate original locations, or explicitly authorize a comparison excluding only those fields. This run keeps the literal condition and credits none of the 50 withheld occurrences. |',
    '| How are actual current worker traces to be verified? | Compare full two-worker traces through an authorized observation route, or disposition this gap explicitly. The retained-value witness gates do not establish full-trace equality. |',
]
(here/'maintainer_table.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')

answer=[
    '# Answer to the independent parity-table check',
    '',
    'Role: preparation 13 result, 2026-12-29. The check was read verbatim from `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`. IDs below split its numbered findings where the execution status differs. No parity disposition is made.',
    '',
    '| Check finding | Status | Result / evidence |',
    '| --- | --- | --- |',
    '| 1: numeric graph depends on pin outputs and admits real defects | done | Replaced the 36 bound standings with exact replay: 14,645/14,645 rows; 458 kind/workload groups. No pin value enters replay. `pin_exact_replay.csv`; prep13/replay/exact_rows.csv. |',
    '| 1: equity not checked against reconstructed cash plus positions | done | Both endpoints reconstructed and literally checked on all 1,517 K17 equity rows; cash K16 1,520 and positions K27 920 also exact. prep13/replay/equity_reconstruction.csv and exact_rows.csv. |',
    '| 1: 324 sizing and 558 history-element evidence | done | Broader replay includes the sizing chain and all 390 full reason strings, including those 558 elements. No four-ULP acceptance remains. |',
    '| 1: bounds admit quantity, next-mark, dollar and FIFO faults | done | No bound remains credited; smallest rejected bound defect is inapplicable. Every nonmatching replay is scripted as not established. No claim is made that engine fault injections were run. |',
    '| 2: original option strategy refuses | done | Retained distinction: getOption is Tier 3 under strategy reproducibility. Caller-scoped marker is a different, explicitly authorized mechanism. |',
    '| 2: port parameter repair causes restart mismatch | done | Common adapters replace that repair for both recipes. Same strategy, params, run ID and seed; FAILED then DONE. prep13/restart/restart_status.csv; restart-full-port run. |',
    '| 2: successful second attempts absent | done | Eight fills, two trades, 18 metrics, 20 shared equity rows, ten ledger events and 90 shared diagnostic rows compare equal. First-attempt statuses/conditions compare; failed raw tables remain omitted. |',
    '| 3: K54 complete old/new fact-ID reconciliation | not done | After priority points 1/2, regeneration and economic-fact joins across all 23 differing paths remain owed. K54 source_fact_id is not promoted to complete execution evidence. |',
    '| 3: K77 both seed formulas on effective candidates | not done | All 44 changed paths, including repaired parameters, still require both formula evaluations. Existing dense-risk branch proof is a subset. |',
    '| 3: K78 reading-only label stale | done | All 87 candidates join to each arm\'s saved executed replay, 174 literal matches. prep13/inventory-complete/risk_hash_checks.csv. |',
    '| 3: K85 six repaired capture equivalences | not done | Port effects remain identified; original closure values versus all six added params records still need execution. Unchanged-grid checks do not prove equivalence. |',
    '| 3: K93 two pin fingerprint lists missing | done | Preparation 11 already executed both; joined all ten dual-rule list replays back to endpoint lists here. fingerprint_checks.csv. |',
    '| 3: K116 typed feature params | done | All 87 typed pairs checked; 16 root-key order changes. feature_params_checks.csv. |',
    '| 4: 21 projection kinds omit pin values | done | Each is individually listed with counts in maintainer_table.md. K59-K61 now fully compared; K13-K15 partly repaired by restarts. Other omissions explicitly say recorded by the pin, not compared. |',
    '| 4: failures/run failed strategy row unread | done | Explicitly not compared: a0-failures-bad/diagnostic_seq=1. K96-K108 overlap that one row; 14 healthy keyed rows remain the compared scope. |',
    '| 4: other projection kinds | done | K3/K4/K29 current-only; K109 no decisions; K110 lookup on an unregistered run. None closes omitted pin fields. |',
    '| 5: digest and installed-file evidence scope | done | Reuse unchanged 56+62 table-digest evidence; no new pin execution. Size/mtime inventories do not establish historical byte identity. |',
    '| 5: in-memory recipe rebinding omitted from wording | done | Table names fixed-ID snapshot-constructor rebinding, worker-dispatch counting/delegation, and historical observation seats. On-disk library is the unchanged object. |',
    '| 6: 490 identity occurrences called missing inputs | done | Preparation 11 attempted them: 440 additionally gated, 50 withheld. Whole inventory: 600/650 credited pin, 603 current matches, 47 documented port effects. |',
    '| 6: overflow digest condition | done | Exactly runs.config_json db_path and data.snapshot_db_path differ; every other field/table equal. Original absolute locations/config bytes would need recreation. All 50 occurrences remain withheld; locator exclusion is the maintainer\'s question. |',
    '| 6: K79-K82 standing | done | K80/K81 complete structure evidence; K79/K82 not established for withheld leaves. Older aggregate four-unexplained wording replaced. |',
    '| 7: 235 workload and 118-kind counts | done | Retained original taxonomy; 23 projection + 4 restart-closed + 41 owned + 12 evidence + 36 exact + 2 not established = 118. No claim of whole-workload equality from projected counts. |',
    '| 7: crossover comparison on wrong build | done | Reran all five on lib-40343f75: 480 shared-column equalities; 50 raw table instances omitted; 30 old-only/30 current-only column instances. prep13/crossover/. |',
    '| 7: failed/incomplete raw data omitted | done | Corrected scope and counted remaining K13-K15 rows (10/18/69); successful restart data now compared, failed-attempt raw evidence still unread. |',
    '| 7: 1,239 excluded entries unclassified | done | 1,065 durable run metadata/completion/diagnostic/provenance/telemetry/promotion entries plus 174 memory/probe entries; table-class inventory retained. |',
    '| 7: full current two-worker trace gap | done | Explicitly stated as not compared. Exact arithmetic uses current serial/committed witnesses, not full worker traces. This is the brief\'s permitted scope statement, not a closed trace gap. |',
    '| 8: all 63 internal behaviors mapped to named public ports and uncovered assertions | not done | Exhaustive reviewed mapping remains after the priority work; all 63 remain unported. No sampled counterpart is promoted into complete coverage. |',
    '| 8: failure after durable completion followed by recovery | not done | Public port and comparison remain owed; restart after absent completion is a different path and is not substituted. |',
    '| 8: two-fold walk-forward selection | not done | Public port and comparison remain owed. The recorded recipe uses an unexported explicit fold-list constructor with unequal test windows; no substitute windows were compared. |',
    '| Maintainer: repeat joint Cut 64 candidate | not done | This task compares installed 40343f75 only; joint candidate evidence must be produced separately. |',
    '',
    'The revised table ends with options on internal obligations, omitted stored values, locator exclusion and current worker traces, without an unsupported recommendation. Commands and arithmetic corrections are recorded there. Scripts have usage lines; earlier results except the requested table were left untouched. No product/test/design files changed and no commit was made.',
]
assert len(answer)<=120
(here/'parity_check_answer.md').write_text('\n'.join(answer)+'\n',encoding='utf-8')
print('Rendered table, answer and exact replay summary; all 36 kinds exact.')
