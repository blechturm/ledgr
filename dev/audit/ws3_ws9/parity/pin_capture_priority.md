All five recorded runners start against pin 7f65733f (ledgr 0.2.2, DuckDB 2.0.1); no dependency-version refusal occurs.

| Workload | Recorded outcome tables compared | Equal digests | Public committed witness |
| --- | ---: | ---: | --- |
| fe_bar_native | 16 | 16 | Every candidate reproduces retained equity and closed trades |
| fe_declared | 16 | 16 | Every candidate reproduces retained equity and closed trades |
| s5_workers_sizing | 10 | 10 | Every candidate reproduces retained equity and closed trades |
| s5_workers_missing | 10 | 10 | Every candidate reproduces retained equity and closed trades |
| witness_sweep_workers | 10 | 10 | Every candidate reproduces retained equity and closed trades |
No outcome table differs, and none was excluded. Digests cover canonical column names, values and recorded types, ordered by the recorded runner's declared keys.
[Digests](E:/ledgr-tmp/pin-port-all/prep8-complete/feasibility/table_digests.csv) and [witness checks](E:/ledgr-tmp/pin-port-all/prep8-complete/capture/witness_checks.csv) retain every comparison; current witnesses independently match their retained equity and closed trades too.

The recording commit is e3751521a8d7db72df459e2d94cd5017d1cbfa17: dev/lean_core/parity/evidence/ldg3282/README.md identifies the gate dump, corpus and toolchain. LDG-3281's adjacent README identifies the two feature routes on 7f65733f; bba035de2 introduced their runner.
The supervisor extracts 15 runner/fixture files from that commit with git show into scratch. corpus.R is a fixture/feature builder, and helper-availability-v0-2-0-1-witnesses.R is a test helper. No later product source is loaded. corpus.R's e2e MACD expansion calls the pin library's own helper, not a copied implementation.
Feasibility invokes the recorded pin recipes literally, including their existing memory/parallel observers and fixed-snapshot-id wrapper. No lean install or added pin hook is used. Trace capture uses public ledgr_run() and the recorded read helpers; the fixed snapshot ID is supplied directly to the fixture's public constructor call, without rebinding a pin function.

| Workload | Feasibility elapsed / self CPU minutes | Capture elapsed / self CPU minutes | Parent process peak MiB at feasibility / capture | Sampled parent + worker R peak MiB |
| --- | ---: | ---: | ---: | ---: |
| fe_bar_native | 0.0847 / 0.0637 | 0.0800 / 0.1068 | 301.77 / 348.96 | 610.31 |
| fe_declared | 0.0750 / 0.0598 | 0.0787 / 0.1108 | 308.78 / 381.22 | 641.34 |
| s5_workers_sizing | 0.0337 / 0.0298 | 0.0578 / 0.0793 | 359.66 / 547.31 | 636.44 |
| s5_workers_missing | 0.0240 / 0.0135 | 0.0450 / 0.0642 | 417.04 / 554.28 | not measured |
| witness_sweep_workers | 0.0203 / 0.0105 | 0.0422 / 0.0592 | 417.04 / 554.28 | not measured |
Parent peaks are cumulative Windows process peaks, including setup. The last column is a separate one-workload-per-session measurement: an external ToolHelp observer sums live working sets of that R parent and its descendant R workers, with 100 ms sleeps between observations. It witnesses three R processes for each priority workload. These are sampled peaks, not continuous maxima; worker CPU is not measured. No pin function is patched. Only one parent R session runs at a time; recipes launch only their recorded workers.
The memory reruns independently reproduce all 42 recorded outcome tables (16 + 16 + 10). [Memory costs](E:/ledgr-tmp/pin-port-all/prep8-complete/memory/process_memory.csv) retain the observer's peak, sample count, process count and whole-process elapsed minutes; per-workload digests are in the same folder. That elapsed boundary includes R startup and setup.

1645 numeric sweep cells checked: 1645 bounded, 1645 inside, 0 outside a finite bound, 0 without a bound.

| Workload | All numeric rows bounded / inside | Previously unbounded rows now bounded / inside |
| --- | ---: | ---: |
| fe_bar_native | 828 / 828 | 756 / 756 |
| fe_declared | 456 / 456 | 328 / 328 |
| s5_workers_sizing | 169 / 169 | 143 / 143 |
| s5_workers_missing | 108 / 108 | 0 / 0 |
| witness_sweep_workers | 84 / 84 | 0 / 0 |
All 1,227 previously unbounded priority rows are joined back by full key and both endpoint values. With earlier evidence reused, all 3601 sweep cells are bounded and inside; 0 remain without a bound.
Formulas are preparation 6's unchanged derivations: d(q*p) <= abs(q0)*dP+abs(p1)*dQ; cash sums event bounds, position value sums held/mark bounds, equity adds cash and position value; FIFO propagates matched quantities, both prices and allocated fees. Sizing retains its authored whole-unit targets; no fractional quantity difference is inferred from size.
Metrics use the same adjacent-equity quotient, mean, standard-deviation, annualization, prefix-maximum drawdown, FIFO average and frozen-weight formulas. Exactly four ULPs per operation at the larger operand propagate onward; equal cells and paired missing values have zero bound. No formula or allowance changed. Python reuses the saved arithmetic rather than translating it; package execution is R.
[Every numeric row and bound](E:/ledgr-tmp/pin-port-all/prep8-complete/bounds/analysis/complete_sweep_numeric_rows.csv); [all 3,601 cells with earlier evidence](E:/ledgr-tmp/pin-port-all/prep8-complete/bounds/all_sweep_numeric_rows.csv).

9058 keyed discrete comparisons, 0 differences; another 849 complete retained return/trade rows compare their shared discrete fields, with 0 differences.
committed completion status/stop: 22; decision signs and risk-binding flag: 1464; diagnostic categorical fields: 2878; diagnostic reason structure/text: 2878; fill instrument/side/time: 750; instruments decided at pulse: 488; instruments held at pulse: 488; sizing executable whole quantity: 60; stop: 8; sweep completion status/stop: 22
There are ten distinct committed pin witnesses and 22 candidate/path gates (the four feature routes reuse a candidate witness only after each retained projection matches). Full ledger, fill, equity, decoded mark/holding and diagnostic traces are retained. The 44 coverage inventory entries still missing after preparation 7 are supplied by these 22 candidate paths; no previously missing path remains in that inventory.
[Every discrete comparison](E:/ledgr-tmp/pin-port-all/prep8-complete/bounds/analysis/discrete_rows.csv). pin_capture_priority_rows.csv contains every numeric exception and discrete difference; an empty body means none in the compared rows.

Identity replay regenerates the original feature declarations, strategy, grids, bars and facts in separate pin/current sessions through public constructors, precompute and sweep. The current arm expands the original MACD bundle with exported ledgr_feature_map(); no current internal function is called. Implicit and reused-precompute assumptions are replayed separately; worker-route identities are checked against the corresponding route, not assumed equal.
The following statuses cover the changed occurrences inventoried from all 47 sweep paths. Missing input means other original recipes/preimages have not been replayed for those occurrences; the feature subset's matches do not establish the whole field.

| Previously missing field | Old matched / checked | New matched / checked | Inventoried changed occurrences | Old / new status |
| --- | ---: | ---: | ---: | --- |
| alias_map_hash | 24 / 24 | 24 / 24 | 24 | yes / yes |
| candidate_features | 8 / 8 | 8 / 8 | 47 | missing input / missing input |
| candidate_label | 8 / 8 | 8 / 8 | 8 | yes / yes |
| execution_assumptions | 8 / 8 | 8 / 8 | 47 | missing input / missing input |
| feature_fingerprints | 8 / 8 | 8 / 8 | 10 | missing input / missing input |
| feature_ids | 8 / 8 | 8 / 8 | 8 | yes / yes |
| feature_set_hash | 24 / 24 | 24 / 24 | 134 | missing input / missing input |
| feature_union | 8 / 8 | 8 / 8 | 10 | missing input / missing input |
| feature_union_hash | 8 / 8 | 8 / 8 | 47 | missing input / missing input |
| snapshot_hash | 24 / 24 | 24 / 24 | 134 | missing input / missing input |
| strategy_hash | 24 / 24 | 24 / 24 | 134 | missing input / missing input |
| strategy_preflight | 8 / 8 | 8 / 8 | 47 | missing input / missing input |
alias_map_hash, candidate_label and feature_ids change from missing input to yes under both rules. All other fields in the table have only partial replay; the inventory names every unreplayed workload/path. In particular feature_fingerprints and feature_union still lack the two dense_risk_features sweep replays; feature-set hashes lack the other original feature/empty-set inputs; the remaining compound fields lack their non-feature strategy, parameter, snapshot or policy preimages.
[Every recomputed value, endpoint and location](E:/ledgr-tmp/pin-port-all/prep8-complete/identity-analysis/identity_checks.csv); [complete changed-occurrence inventory](E:/ledgr-tmp/pin-port-all/prep8-complete/identity-analysis/changed_identity_inventory.csv). No unreplayed occurrence is called equal.
Feature-set/fingerprint/union and alias identities: contracts.md#contract-execution-identity; Cut 55 / LDG-3404, tickets.yml:27509-27574 (checked XDR component bodies), and LDG-3409, :27780-27823 (native alias and candidate-feature representation). Generated labels and feature IDs additionally use Cut 54 / LDG-3398, :27119-27261 (typed admission and labels after construction), contracts.md#contract-native-parameter-identity. These citations accompany actual endpoint regeneration, not field-introduction inference.
The feature-subset snapshot hashes also regenerate under each arm's own sealing rule (contract-snapshot-identity-and-verification; LDG-3328 rule 5). Strategy hash/preflight and execution assumptions regenerate only for the feature subset here; the remaining original strategies, closure captures, policies and snapshot fact inputs are not substituted by the feature fixture. Their whole-field status stays unresolved. Preparation 7's other nine fields retain its recorded statuses, including the six changed params inputs.

The 50-kind counts are 10 attributed with evidence, 36 attributed by bound, 4 unexplained.
Changed to attributed by bound: K84, K86, K87, K88, K89, K90, K91, K92, K94, K95. K79, K80, K81 and K82 remain unexplained: compound identity/structure leaves are not all disposed. No other kind changes class.
[All 50 classifications](E:/ledgr-tmp/pin-port-all/prep8-complete/bounds/kinds.csv) and [keyed kind evidence](E:/ledgr-tmp/pin-port-all/prep8-complete/bounds/kind_rows.csv).

Reproduce from the checkout with a fresh scratch output (each script has a usage line):
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File dev/audit/ws3_ws9/parity/pin_capture_priority.ps1 ../pin-lib-7f65733f ../pin-src-7f65733f ../pin-outcomes-7f65733f ../ws3-ws9-env/lib-40343f75 E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep8-rerun
```
The supervisor compares relative-path/size/mtime inventories of the read-only pin library, source and recorded outcomes before and after; they match. Earlier result files are untouched. Only the two named prep-8 results and their scripts were added. No commit, push, branch or git configuration change was made.
