# Review of the assembly protocol before its first registration, 2027-01-01

Role: record. `ws3-assembly-1` at `c99b1df3d`, reviewed by a fresh Codex Astra
session. The reviewer answered NOT CONFIRMED with two findings. The release
lead disposed of both by text, without a code change, as below.

| Point | Disposition |
| --- | --- |
| Finding 1: both arms emit ledgr's advisory about missing precomputed features, 48 in the window | Accepted as known. "No warning" was a criterion of the release lead's review brief, not of the protocol. The workload is unprecomputed on purpose, both arms emit the same advisory the same number of times, and the work is equal. The protocol states it. |
| Finding 2: after a ratio above the bound the row stops before the summary command | The reviewer's remedy is taken as an operator step: the evidence files stay, and `cut56_summary.R` is run on them the next morning. The gate verdict stays as the checker gave it. No driver change. |
| Note: clocked slots use DuckDB 2.0.1 | Same as the original Cut 56 record (`session.csv`: duckdb 2.0.1). Both arms use the same version. The protocol states it. The other night 2 rows use 2.0.0, so results are not compared across them. |
| Note: the protocol says UTC, the host runs on Vienna time | The phrase comes from the original Cut 56 protocol, whose fixture timestamps are UTC. Work is identical in both settings. `TZ` stays unset, because the night runner's end time is local. The protocol states it. |
| Limitation: the candidate archive digest was not recomputed by the reviewer | The release lead recomputed it from git: `049a23b2f605fe0ae4d1ea0e0c2041f4eb3ddbc00b75249d62f5075c9151c3a4`, equal to the pin. |

The reviewer's main result: only the permitted identities moved, and the
feature-engine fingerprint has exactly one cause across 70 commits, the
approved lint cleanup (`c5495908b`).

## The review

NOT CONFIRMED

### Findings

1. **The requested warning-free qualification fails.** `workloads.R:151,162`, `R/sweep.R:222` (historical), `R/sweep.R:232` (candidate), `R/precompute-features.R:382–395`. Both arms emit `ledgr_missing_precomputed_features_warning` once per sweep and twice per walk. That is 48 warnings across an ordinary 32-slot window. `run_workloads.R:64–71` discards them from its batch report, and `runner.R:240–243` retains only unsuccessful slot logs. The economic checks pass, but the evidence cannot establish warning-free execution. Explicitly approve and account for this existing advisory, or narrowly handle that warning class while refusing unexpected warnings. Preserve the unprecomputed workload.

2. **A valid performance miss skips the required workload summary.** `night2.csv:4`, `night.R:319–341,412–414`, `protocol.md:1212–1215`. Either median ratio exceeding 1.000 makes `check.R` return 1. The driver recognizes `gate_miss` and breaks before command 26, despite having completed all slots. The required independent summary and its economic limitation are consequently absent. Run the summary after a ratio-only miss while preserving the original gate verdict. I reproduced this route with simulated command results through the actual execution function.

### Notes

- **Diff scope passes.** Three changed files, only candidate identity substitutions, corresponding example labels, and the authorized slot-evidence change. Historical pins, snapshot hashes, reference blocks, economic expectations, matrix and thresholds are unchanged.
- **Fingerprint attribution passes.** I reconstructed the formals and bodies of all 171 bound functions, including adapter bindings, across 70 intervening commits and their parents. Only `ledgr_feature_adapter_ttr_candidates` changed, at `R/indicator-ttr.R:1221–1223`. `c5495908b` adds braces around the existing `else identical(def$history_source, "catalogue")` expression.
- `3f3d2db8b` carries that change against its first parent, and `ebc9cb24a` against its second parent. Neither introduces another cause. Whitespace cleanup `e16e36adb` and snapshot cleanup `839487d2f` leave the fingerprint unchanged.
- **DuckDB is consistent between clocked arms.** `night2.csv:4` selects `host`. `night.R:291–295` therefore does not prepend the 2.0.0 pin. The documented launch setting (`wiring_report.md:48`) puts the declaration dependency library in `R_LIBS`. Both clocked arms consequently use **2.0.1** on this host. Independent namespace probes confirmed that resolution.
- The explicit 2.0.0 argument belongs to the preceding grids and profiles. Declaration changes its own `.libPaths()` only. Neither supplied arm preflight selects dependencies for the runner. Both product DESCRIPTION files require DuckDB ≥2.0.0. Assembly specifies no exact DuckDB version or 16-thread assertion. Both versions gave identical work and results under affinity 0xFFFF. This establishes functional parity, without establishing timing equivalence.
- `night2.csv:3,5` still contain PENDING commands. `night.R:363–372` refuses the entire live sheet until resolved. This is a known launch prerequisite separate from registration.
- `protocol.md:8` specifies UTC. The ordinary host probe reported Europe/Vienna with `TZ` unset. Set UTC for the assembly children while keeping the night driver's local cutoff intact. The tested work matched in both environments.
- A failed runner in this `script` row skips its diagnostic checker (`night.R:330–340`). A previous attempt, existing registry or sidecar, unavailable compiler, failed fresh installation, host/affinity failure, or earlier grid/profile failure can also prevent completion.
- The summary checks uniqueness and verdicts but does not independently establish 32-slot completeness or reconcile files with `raw.csv`. Preserve and reconcile both inventories. The supplied-library preflights also do not independently prove what the runner later installs.
- **Archive verification limitation.** I compared the candidate archive pin with the preparation report but did not independently reproduce its digest. An initial Git tree-name inventory encountered an excluded path name and I stopped the archive check before opening its contents or exporting the archive. I should have restricted that inventory beforehand.
- No tracked files or power settings changed. No live night or timed harness window was launched.

### Row trace

`A` = `dev/audit/ws3_ws9`, `N` = `A/night`, `T` = `A/tools`, `B` = `dev/bench/timing`, `P` = `A/protocol_draft/ws3-assembly-1`.
`S` = `<report>/synthetic_grids`, `D` = `S/cut56`, `L` = `ed259ed0-candidate`, `O` = `D/L`, `F` = `O/attempt-1`.
`H` = `ed259ed09d3a11afc1d09ec6399ad7e741a5df32`, `C` = `<candidate>` = `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`.
`U` = `<candidate-library>`, `K` = `<duckdb-2.0.0-lib>`, `I` = `S/input.rds`, `G` = `S/grids`, `R` = `S/results`, `Q` = `S/profiles`.

| Commands | Arguments and evidence flow |
|---|---|
| Driver | `night.R:139–165,277–315` fills seven placeholders, tokenizes 26 separate Rscript calls, creates `S/temp`, `S/observations`, exports `WS3_SIDECAR` to the latter, writes `S/command-1.log` through `command-26.log`. Campaign D, host, script, gate=no, 94/188 minutes, 24 GiB. |
| 1 | `measure/grids.R init U K C I G S/fixture` creates verified `fixture/dense.duckdb`, `I`, `G/{10,100,1000}.csv`. |
| 2 | `grids.R dispatch U K C I G R 10,100 5` writes `expected.csv`, 30 `n{n}_w{w}_r{r}.rds`, corresponding launch CSVs and stdout/stderr logs, `checked-work-plans`, `summary.csv`. Workers 1,2,4, five repetitions. |
| 3–17 | `night_wiring_inputs.R booked-grid U K C I G/1000.csv R/n1000_w{w}_r{r}.rds w` invokes `grids.R run` with those seven arguments plus `booked`. Fifteen results and `.launch.csv` files, repetition outermost. |
| 18 | `grids.R check U K C I G R 10,100,1000 5` reads all 45 results and launches, grids, descriptor and store, validates parity, rewrites checked plans and summary. |
| 19–20 | `grid-phases.R profile U K C I G/100.csv Q 1`, then `check` with the same arguments plus `R/n100_w1_r1.rds`. Two profile RDS files, each with `.Rprof`, `.phases.csv`, `.functions.csv`, `.launch.csv` and process logs. |
| 21 | `night_wiring_inputs.R cut56-declare <cut56-dependency-library> D P H C L` writes `D/reference-registry.csv` pointing to `N/cut56_fields/base-sweep.csv`, sets `LEDGR_DECLARE_COMMAND` to command 24. |
| Declaration | `--vanilla N/declare.R <cut56-dependency-library> D/reference-registry.csv . H C D/archive-precheck.csv 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 0xFFFF L O precheck`. Reads registry metadata, packages/imports, compiler settings, Git identities, attributes, archive member lists and attempt inventory. Writes `archive-precheck.csv`. Temporary ZIPs are removed. |
| 22–23 | `T/cut56_preflight.R <cut56-base-library> P`, then `<cut56-candidate-library> P`. Reads namespace location, commit stamp, installed files, workload and embedded pins. Prints root and label-check verdict. |
| 24 | `B/runner.R --protocol=P --base=H --candidate=C --label=L --out=O`. Verifies committed inputs and host, independently archives and installs each arm into temporary libraries, writes `timing_arm.txt`, freezes six harness and four protocol files under `F`. |
| Slots | Frozen `measure.R --no-init-file` with `--protocol`, `--lib`, `--slot`, `--pair`, `--arm`, `--cell`, `--out`, `--work`. Reads frozen inputs and arm stamp, creates disposable `book.duckdb`, writes temporary row/log and `S/observations/slot_<n>.csv`. Runner persists `F/{session,plan,host,raw}.csv` and failed-slot logs. |
| 25–26 | `B/check.R --protocol=P --record=F` reads frozen inputs, Git evidence and four record CSVs. On pass, `T/cut56_summary.R S/observations` reads numeric slot CSVs and prints the workload verdict and limitation. |
| Morning | Driver writes `steps.csv`, `not_reached.csv`, `actions.csv`, `preflight.csv`, `morning.txt` under `<report>`. |

### Checks run

| Check | Result |
|---|---|
| Git candidate R / src | `28d82df93b5a7b1f2fc76834abf0e473b807ed1f` / `b8e90af3c4a5592f4e411e01c2cc7ccfc0699a1a` |
| DESCRIPTION / NAMESPACE | `371dbe2c426e4a798392a2f671c109978dac2d89` / `479086294008efabc2214420bfc2889c7eef940a` |
| Independent candidate install root, 1,484 files | `afc07c5ab72aa70eab042ae4befef058e6d760d1dcc1bfa8d5cc0166e742040a` |
| Installed and reconstructed candidate engine | `26290fb945f8b745d297d6751c660a6fd8cd13d97c52c0020bbfeb406a3c23b2` |
| Historical root and engine, both standalone preflights | PASS, exact pins |
| Ten committed harness/protocol inputs, embedded reference, 32-slot plan | PASS |
| Sweep, both arms, DuckDB 2.0.0 and 2.0.1 | PASS economics and identical work, one warning each |
| Walk, both arms, both versions | PASS 18,000 train and 18 test rows, identical work, two warnings each |
| Planted +1 equity and altered walk score in scratch copies | Both refused, zero evidence files |
| Second write to slot 3 | Refused, original SHA-256 unchanged |
| Reused PID / duplicate slot-kind-build | Accepted / refused |
| Simulated command routing | PASS reaches 26, runner failure stops at 24, ratio miss stops at 25 |

The fixture primarily qualifies assembly and provides limited independent economic assurance because none of its candidates closes a trade.
