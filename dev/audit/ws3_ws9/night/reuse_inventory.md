Unchanged reuse covers **9 of 18 areas** with a smoke-passed component. No whole area is qualified.  
Bounded adaptation covers **17 of 18 areas**, about 510 to 880 lines.  
New implementation covers **16 of 18 areas**, about 450 to 750 lines. The counts overlap.  
New and adapted logic totals **960 to 1,630 lines** against the earlier 1,520 to 2,330. Frozen copies and metadata are separate.  
**The largest uncertainty is the cost of qualifying private inputs and observers and measuring all cold reads and reconstruction workspace.**

# Campaign preparation 16 | Reuse inventory

**Reviewer's note (WS3/WS9 agent, 2026-12-30).** A working inventory drafted
by Codex, the source for the consolidated budget, not a budget and not a
decision document. Read it with these limits:

- Every line count, hour and day figure is Codex's planning estimate. None
  is measured or rehearsed. The 48 to 92 hours are for all eighteen areas,
  which is more than the two accepted nights contain; the budget prices the
  nights block by block.
- The smoke runs used the installed `40343f75` (schema 136). The accepted
  Cut 64 tree is schema 137, so a pass here says the tool runs, not that it
  runs on the candidate.
- Eight of the fifteen failures are the Cut 52 scripts reading
  `timing_arm.txt`. The shared runner writes that file when it installs an
  arm (`runner.R`), so those cells fail only when called outside the
  runner. The Cut 56 sweep digest, the two schema pins of the tiny-open
  spike, the schema 133 pin of the inspection spike, the mixed-store
  builder and one removed private function are real stops on this build.
- **Private locations, not for delegated sessions.** Some sources named
  below sit in the private repository: the two rows marked
  "private-relative" (the H1 observer in block 2 and the 26-fold study in
  block 9), and the raw slots behind the calibration rows 33a, 33b and 33w,
  which the Cut 33 evidence README locates in the private repository's
  scratch area. A reviewer or delegated session works from the committed
  aggregates in this repository only and opens, lists or searches nothing
  in the private repository and nothing under the private data root. A
  check that needs those raw slots stays with the operator.
- Checked by me: the stamp is written by the runner; the calibration rows
  R19 and R19s agree with the A/A ratios the Cut 43 gate script prints
  (0.9958, 0.9996, 0.9939, 0.9884). Not checked by me: the other
  calibration rows, the line references and the private-side statements.

The first eleven blocks follow the maintainer's order. Blocks 12 to 18 separate later work. Historical signals are counted once in block 4. The estimates below are mine. The earlier script estimate includes workload copies (N/measurement_scope.md:1,11,31-33). The authority is L/maintainer_instruction_campaign_reuse.md:23-81,98-145,153-165 and L/maintainer_decisions_campaign_revision4.md:21-128.

## Reading the evidence

References give paths and line numbers. Adjacent files share the preceding directory. L is `faf90ade:dev/release/v0.3.0` on `origin/plan/release-v0.3.0`. A is `dev/audit/ws3_ws9`, N is `A/night`, P is `A/protocol_draft`, B is `dev/bench`, T is `B/timing`, U is `T/protocols`, S is `dev/spikes`, F is `dev/audit/cut58/ws114` and H is `B/v0_2_3_cut52_helpers`.

D means N/measurement_decisions.md, M means A/campaign_minimum.md, X means A/measurement_matrix.md, E means N/measurement_scope.md, V means L/protocol_review_ws3_integrated_1.md and J means inst/design/manual/benchmark_methodology.qmd. **Log** means N/reuse_inventory_smoke.csv. A pass refers only to the command's own checks. A build or schema described as unpinned has no fixed value in the cited entry point. Unless flagged, the route uses installed ledgr or processes records. Sourcing a workload alone does not load package source.

The smoke target was installed 40343f75, schema 136, DuckDB 2.0.1 and TTR 0.24.4. One R process at a time ran on Balanced. Scratch stayed under `E:/ledgr-tmp/night-prep/inventory/`. For commands without a library argument, the installed target was selected through the library search path where needed. No smoke duration is evidence. **24 of 39 commands passed and 15 failed** (Log:2-40). The count includes a driver self-test, a historical record replay and an instrumented control. Those have narrower uses than a product qualification. The error column retains the first failure. No failed tool was patched. No private inputs, installation, formal window or budget rehearsals were used.

## 1. Shared process management

| Tool and original scope | Smoke and limits |
|---|---|
| A/tools/run_workloads.R:22-49,51-85 selects the installed library, sources a workload and runs a single cell or serial children. Build and schema are arguments or runtime choices. | Single-cell mode passed on multiple protocols (Log:12-14,16-23). Reuse dispatch and error capture. The outer launcher was unnecessary for one process at a time. |
| A/tools/guarded_run.R:1-12,23-48 supervises a child with temporary storage, time and memory limits. A/tools/install_build.R:15-35 archives a commit, installs and stamps it. Both are build independent. | Neither verified here. The guard adds a supervisor R process and the installer writes a library. |
| N/night.R:1-8,331-363 and N/night_selftest.R:1-3,31-93 exercise dry-run dependencies and refusals. The host executable is fixed at line 8 (path redacted). | Dry run passed (Log:9). Live host changes were excluded. Fix attempt references and sampler dependencies (D:38-44). |
| T/protocol.R:9-14,48-120, T/runner.R:118-142,223-295 and T/check.R:77-119,273-319 freeze, launch and verify paired attempts across builds. | No full window. It installs arms and requires a different host plan (V:55-56). Equality of work strings alone says nothing about omitted fields. |

## 2. H1 resource qualification

| Tool and original scope | Smoke and limits |
|---|---|
| Private-relative `experiments/v0_2_2-reference/h1/rev3/driver.py` registers, measures and replays native counters. Public evidence only (E:19, H/README.md:1692-1727,1738-1750). Cut 52 used 19c05266 and e4c46f11, schemas 130 and 131. | Unverified and outside this checkout. Source loading and observer internals cannot be certified from prose. Requalify full-history W1, adapter, worker libraries, heap controls, reader and dispatch on e9b46a70 and the joint build (D:9,102). |
| A/tools/guarded_run.R:32-48 supplies process limits. J:405-452 defines the live-parent and native job observations. | A guard or sampled sum cannot prove descendant coverage or the final counter after teardown. Keep all five integer tests, three alternating pairs per workflow, 12 jobs, and the 10% staged-copy referral (E:19). |

## 3. Schur comparison

| Tool and original scope | Smoke and limits |
|---|---|
| U/cut52-helpers-1/workloads.R:33-111,121-151 supplies four instruments, 252 weekdays, handwritten and composed rules, construction and an economic projection. Original arms as in block 2 (U/cut52-helpers-1/protocol.md:3, H/README.md:1738-1750). | Both cells failed opening the arm file (Log:7-8). U/cut52-helpers-1/workloads.R:159 reads `readLines(file.path(lib, "timing_arm.txt"))`. No stamp was added. Lines 132-137 switch the rule with the build. Lines 196-213 use `assign("ledgr_fold_envelope", fn, ns)` at 201. Replace that instrumentation. |
| H/schur-live.R:1-8,35-39 probes live strategy calls on the same pair. H/admission-components.R:1-10 checks the old arms. | Both failed on the arm file (Log:29-30). The first uses `assign("ledgr_call_strategy_fn",f,ns)` at 39. Neither supplies a compliant isolated fold clock. |

Use handwritten code on both builds for 32 slots. Take five retained composed observations per clock separately. Compare each pair of the three cases on both clocks with identical economics. Any ratio above 1.00 calls for a full repeat. Confirm only a reproducible excess beyond demonstrated variation for the same comparison and clock in two valid records. Refer confirmed cases including composed-only ones, and return ambiguity to the maintainer (E:20, L/maintainer_decisions_campaign_revision4.md:30-46). The historical exception stays historical (H/README.md:2184-2202).

## 4. Historical signal construction and promotion

| Tool and original scope | Smoke and limits |
|---|---|
| U/cut52-helpers-1/workloads.R:119-151,169-193,224-249 and matrix.csv:3,6,16 in that folder define construction, signal work and selection on the Cut 52 pair. | Three arm-file failures (Log:4-6). Old repeated plain construction and signal execution do not isolate first and warm setup or prove reuse of one reviewed selection. |
| H/attribution.R:5-18,68-98,131 profiles historical seams and compares saved work. H/audit-profile.R:3-40 profiles fresh and repeated promotions. | First failed on the arm file. Second reached `ledgr:::ledgr_candidate_summary_json` at 40 and failed there (Log:31-32). No credit for the remainder. |
| H/economics.R:21-40,60,94-111 compares normalized ledgers and diagnostics with `x$schema_version==if (base) 130 else 131` and multiple workers. H/call-probe.R:1-30,54-73 verifies sourced strategy calls against S/strategy_bytecode/evidence/work.csv. | The pinned multiworker comparison was excluded. The script probe passed (Log:35). It traces calls in a separate diagnostic and checks 70 calls and the frozen economic digest. |

**One folder and one self-contained workload file can serve both comparisons.** Use the same 19c05266 and joint libraries and eight pairs throughout. Register two handwritten cells and four separate cells for first setup, warm setup, plain construction and repeated promotion. Select disjoint cell lists for separate attempts, clocks, work proofs, reviews and decisions. Keep composed observations outside those pairs. The shared harness requires a common pair count and supports subsets (T/protocol.R:75-108). If either arm, frozen input or pair count must differ, freeze separate copies. Do not source a mutable historical file. Keep the 64 signal slots, at least four separate connection profiles, checks at every connection and script verification (D:13,156-164,294-298).

## 5. Verified opening

| Tool and original scope | Smoke and limits |
|---|---|
| B/cut57/build-public.R:1-40 makes tiny sealed bars and facts. U/cut57-snapshot/protocol.md:6-8 identifies be7c1d87 and e9b46a70, schemas 134 and 135. | Tiny production passed (Log:2). Line 46 restricts larger inputs to `stopifnot(schema %in% c(134L, 135L))`. |
| P/ws9-verified-open-1/workloads.R:13-49,64-108 and U/cut57-snapshot/workloads.R:13-49,64-108 verify opening, threads, root and peak by runtime schema. P/ws9-verified-open-1/matrix.csv:2-7 sets six cells. N/night_selftest.R:81-90 checks that both workload files match. | Both tiny cells passed (Log:13-14). Private default, one and four threads and 800,000 facts need rebuilt stores. Matched opener traces are part of this design (D:103). |
| P/ws9-verified-open-1-check-pairs.R:13-19,29-44 checks attempt associations and calibration. | No eligible attempt pair. It reuses the comparison ordinal for calibration. Validate each separately before six cells times twelve pairs on each window (D:12,38). |
| S/tiny_open/measure.R:3-31 times first and twenty forced opens. S/tiny_open/audit.R:5-12 counts verification. S/tiny_open/check.R:1-47 coordinates historical libraries. | Both workers failed on `schema == if (a[4] == "base") 134L else 135L` (Log:10,36). No three-library replay. Add a new warm experiment on the unchanged verified handle and a complete durable book before the forced batch. Record individual opens and closes plus batch wall including closes. Audit hashes separately (D:24,248-260). |
| B/cut57/inspect-cost.R:1-36 and B/cut57/profile-open.R:1-54 inspect held-connection hash work on Cut 57 fixtures. B/cut57/check-pairs.R:11-15,26-45 binds old attempts. | Both diagnostics passed on tiny bars (Log:38-39). The profile uses `assignInNamespace(name, function(...) clock(label, fn(...)), ns = "ledgr")` at 31 and a schema-135 label at 15. Exclude its wrappers. No installed-target paired record for the historical checker. |

## 6. Short-book investigation

| Tool and original scope | Smoke and limits |
|---|---|
| P/ws3-integrated-1/workloads.R:59-135,155-186 builds a public 12 by 90 book and repeats it. Build pair 4bbd890d and 7539be45 with public adapters and no schema pin (P/README.md:13-20). | Existing cold and series checks passed (Log:20-21). Correct block 18 first. Add each book's clock and evidence, early and late tens, and reset at 51 (D:104-107). |
| S/persisted_data_placement/probe.R:1-18,38-75,137-165 runs one disposable book with or without a database ledger. Installed build supplied, no schema pin. | Plain and ledger passed (Log:25-26). Only the plain route is a reusable control. Ledger uses `assign(fn, wrapper, envir = dbi)` at 71. It cannot provide the retained audit unchanged. |

Time eight pairs of 100 books and two reset series per build. Use separate alternating profiles, at least two per arm, for setup, history, registration, execution, publication, reads and close. Count connections, marker checks, table appends, diagnostics, version and feature work, transactions and checkpoints. Include flat and ordinary price controls. Record rows, bytes and used/free blocks at 0, 10, 50 and 100. Interrupt on both sides of every actual commit on both arms including reset. Check persisted state, reopen, retry and refusals. Reset spread supports a within-series observation only (D:104-107).

## 7. Cut 56 assembly

| Tool and original scope | Smoke and limits |
|---|---|
| U/cut56-assembly/workloads.R:2-35,38-78 constructs a sealed public sweep and two-fold walk. U/cut56-assembly/protocol.md:3-5 and B/cut56/README.md:3-8,107 identify ed259ed0 and schema 134. | Walk passed. Sweep failed the exact digest (Log:11-12). The 46-column check and `identical(hash, expected[[kind]])` at 40-66 are historical obligations. Handle cleanup at 34 needs current lifecycle review. |
| B/cut56/verify.R:16-25,51-87 checks saved, reopened, ranked and subset results plus fold ledgers. | Sweep stopped at the same digest before reference creation (Log:27). Walk passed against its own scratch reference (Log:40). This tests the assertions and round trip only. No historical cross-build replay. |

Diff every field against the original before requesting a replacement expectation. Explain identity and time differences individually. Only explicit maintainer approval permits a replacement digest. Preserve fixture, quantities, economics, row order, seeds 12 and 42, one common work string per cell and both 1.000 bounds (D:20, E:24, U/cut56-assembly/workloads.R:15-67).

## 8. Inspection and reconstruction

| Tool and original scope | Smoke and limits |
|---|---|
| F/README.md:3-22 and F/fixtures.R:12-39,50-165 build public, stopped, inactive and damaged controls for Cut 58 base d22beb29. F/oracle_check.R:1-24,33-70 compares focused and full results. Schema follows the installed build. | Public construction passed. The oracle passed on stored historical controls only (Log:24,37). It did not compare the rebuilt fixtures. |
| F/controls.R:20-34,228-233 supports libraries or `pkgload::load_all(target, export_all = FALSE, compile = FALSE, quiet = TRUE)` at 27. dev/audit/ws11a/round3/probes/common.R:31,46 uses `assignInNamespace(name, f, ns = "ledgr")` for counts. | No controls run. The library route writes the target path into evidence. Only fixture helpers ran, with no counter replacement. |
| S/inspection_cost/build.R:12-20 and fixtures.R:2,25-29 in the same folder supply Cut 55 shapes. The latter asserts `ledgr_experiment_store_schema_version == 133L` and uses `assignInNamespace("ledgr_walk_forward_session_identity", function(exp, grid, ...) {`. | Failed the schema check (Log:15). S/inspection_cost/measure.R:1-3,43-65,86 targets retired pre-Cut 58 reads and uses `assignInNamespace(name, f, ns = "ledgr")`. S/inspection_cost/core.R:4,13-19,35-37 assumes schema 133 and a research projection. No follow-on without that store. |
| B/v0_2_3_diagnostic_reader_reuse/build_run.R:6-12,63 and measure_surface.R:7,23-47 in that folder build and read 500 by 7,200. The latter calls `pkgload::load_all(source_root, quiet = TRUE)` and `utils::assignInNamespace("ledgr_diagnostic_decision_order_bad", replacement, ns = "ledgr")`. | Source-root comparison only. B/long_window/lw_readers.R:8,25-26 also calls `pkgload::load_all` and substitutes `assign("ledgr_snapshot_hash", function(con, snapshot_id, ...) stored, envir = ns)`. Neither is an installed verified reader. |
| S/spike-fills-reconstruction-scaling.R:1-6,19-28,40 uses synthetic legacy events and `pkgload::load_all(".", quiet = TRUE)`. S/persisted_data_placement/retrieval.R:1-15 measures SQL retrieval alone. | Neither runs a real installed ledgr read against a durable ledger. Reuse only fresh-process high-water practice and B/cut56/verify.R:16-20. |

## 9. Walk-forward

| Tool and original scope | Smoke and limits |
|---|---|
| U/cut56-assembly/workloads.R:2-35,53-67 and B/cut56/verify.R:48-80 supply rolling folds, session, grid, linked runs and test evidence on ed259ed0, schema 134. | Walk passed (Log:12,40). Require current fold alignment, complete reviewed populations and close only live handles. |
| U/cut52-helpers-1/workloads.R:190-193,242-249 and H/audit-profile.R:36-40 supply Cut 52 selection and promotion precedents. Private-relative `w4_wf` supplies the 26-fold design (E:27). | Historical failures (Log:6,32). Private implementation, build and schema unverified. Keep five rolling, two private and five extraction/promotion processes at 100 candidates. Restore anchored, carry and 10/1,000 extraction on the specified trigger (D:44). |

## 10. Synthetic and private grids

| Tool and original scope | Smoke and limits |
|---|---|
| U/cut43-diagnostic-records-1/protocol.md:9-10,191-194 and workloads.R:1-47 in that folder define momentum, windows and verified inputs by schema for dfda8552, product 2fc398a0. A/tools/cut43_exercise.R:1-39 invokes an installed cell. | Dense run and sweep passed (Log:33-34). Keep the dense producer (Log:3). The historical watcher at U/cut43-diagnostic-records-1/workloads.R:53-71,117-132 uses `assign(name, watched, envir = ns)`. Exclude that wrapper from qualification. Use the frozen `cut33_momentum` recipe (U/cut33-snapshot-1/workloads.R:1-8, D:110). The small sweep cannot establish whole-grid worker parity. |
| B/v0_2_2_residual_performance/run_worker_scaling.R:1-13 and worker_scaling_h1.R:35-36 in that folder sample descendants with a fixed library and `pkgload::load_all(ledgr_src, quiet = TRUE, compile = FALSE)`. | No private or multiworker run. The v0.2.2 source route cannot qualify installed workers. |
| S/history_mirai_payload_attribution/common.R:53 calls `pkgload::load_all(package_root, quiet = TRUE, compile = FALSE)`. Its arm_worker.R:63-72,86-91 replaces dispatch with `assign(parallel_name, replacement, envir = ns)`. | Prototype excluded. Attribute real serialized bytes and unused native action columns on production transport. Separate daemon start, replication, dispatch, first/later jobs and collection at two and four workers. Review both settings for confirmation before any job-size study (E:25, D:19,25). |

Use one prepared experiment per input and a shared full comparison for the nine synthetic cells (10/100/1,000 candidates by 1/2/4 workers, five each), private grids, parity and sampler checks. The 24 private launches include full-history 10 at each worker count five times, five-year 10 at four workers five times, full-history 100 once per worker count and five-year 1,000 once at four. Add both missing worker counts for both five-year grids as untimed parity. No inferred sequential speedup. Keep two one-worker phase profiles each at synthetic 100 and private 10. Review overlap, native job commit, parent and concurrent worker memory, engine threads and eight-worker margin. Preserve failure, scaled-cost and matched-grid triggers (M:86-87,169-176, D:43,108-111,192-207).

## 11. Snapshot growth

| Tool and original scope | Smoke and limits |
|---|---|
| B/v0_2_3_cut33_snapshot/run-growth.R:1-19,24-59 runs three alternating pairs per size and computes endpoint exponents. U/cut33-snapshot-1/workloads.R:10-29,33-59,68-74 selects runtime schema and traces open, close and available planning calls. Confirm matched instrumentation before relying on unchanged reuse. Original 71d2684c and f5930476 used 127 and 128 (B/v0_2_3_cut33_snapshot/evidence/README.md:5-12). | Unverified. No rebuilt registry and no 66-launch rehearsal. Check both installed libraries, path, source, verified roots, one thread and observations. Keep the candidate limit of 1.10 for each series (D:14). Producer work is in block 16. |

## 12. Sampler neutrality

| Tool and original scope | Smoke and limits |
|---|---|
| N/night2.csv:3-4 contains the placeholder. E:11,23 and D:108,280-288 describe the private observer and grid dependency. No installed schema-specific sampler is evidenced here. | Unverified. Move the same five unsampled synthetic 100-candidate four-worker observations first. Then alternate four on/off observations. Absolute median difference must be strictly below that five-run range. Require separate overlap review including simultaneous activity, intervals, cadence and phase peaks (D:188-190). |

## 13. Separate sampler compatibility record

| Tool and original scope | Smoke and limits |
|---|---|
| T/protocol.R:48-120, T/check.R:273-319 and N/night.R:331-363 provide generic pairing, validation and dependency mechanics. D:18,40-41,284-288 specifies the missing record. | No instrumented record available. Run 16 slots on the same retained build in distinct installed libraries with sampling on both arms and no overlay. Require the shared same-build checker. Bind nonempty samples to each slot, start and stop times, enabled state, creation time, parent and worker identities and phases. Keep them outside the useful-work string (D:144). |

Both tests must pass before sampling timed grids. Use compatibility samples for the moved cell. Either failure keeps grid clocks unsampled and invokes the separate memory window. Keep actual job peaks distinct from sampled working-set sums. Preserve failed attempts (D:108,283-288).

## 14. Second reconstruction size and workspace

| Tool and original scope | Smoke and limits |
|---|---|
| B/cut56/verify.R:16-20 checks `peak_wset` and `peak_pagefile`. S/persisted_data_placement/retrieval.R:1-15 is the SQL precedent in block 8. | Neither identifies reconstruction workspace. No second matched ledger or qualified phase observer. Repeat reconstruction and large cold read twice each at each size with the same content pattern and chunk setting. Record output rows and bytes separately from live native and R phase allocation (D:211-215). |

## 15. Complete cold-reader inventory

| Tool and original scope | Smoke and limits |
|---|---|
| R/backtest-results.R:950-983 defines overview and four focused selectors. F/fixtures.R:72-165 and F/oracle_check.R:33-70 supply controls. U/cut43-diagnostic-records-1/matrix.csv:8-11 identifies completed real reads. | No current first-reader and peak sequence verified. Completed real diagnostics cannot cover cold summary, inactive controls or preparation (M:185, D:270-278). |

Each entry below is a separate first reader on a copy in a new process. Open the specified durable run by identity. Capture process peaks live at cold completion, then repeat on the same handle. A later lifetime peak covers both. Prepare answers independently before launching readers. Require complete equality to the corresponding public overview component, including class, order, identities and inactive cases. Compare overview itself to the saved full public result and metric context (F/README.md:12-22, X:174-185, D:274-278).

| First reader | 200 x 1,000 | 1,000 x 1,000 | 1 x 10,000 | 1,000 candidates, two folds | Largest private run | Independent answer |
|---|---|---|---|---|---|---|
| Overview | run | run | run | held-out run | run | full summary and metrics |
| Completion | run | run | run | held-out run | run | status and completion fields |
| Valuation | run | run | run | held-out run | run | valuation results |
| Actions | run | run | run | held-out run | run | corporate actions including empty output |
| Sizing | run | run | run | held-out run | run | sizing diagnostics |

I count 25 surface and scale combinations using one named held-out run for the session scale. A session is not itself a backtest. Freeze the fold identity before pricing. Separate coverage of both test runs would mean 30 combinations. At five repetitions this is 125 or 150 launches. Only the five largest-private overviews have an initial allowance. The other 120 or 145 launches need pricing. Neither count is a booking (D:26,272-278).

Keep the following additional surfaces distinct from the five summary selectors. Each named combination needs its own unit if timed cold. Retain all separate count work, even where additional timings are conditional (X:179-185, E:26, M:169-176,185).

| Surface | Applicable fixtures and controls | Comparison |
|---|---|---|
| Full diagnostics, one decision, one instrument history and successive decisions | Each completed run scale above, plus stopped and true no-action runs. Preserve scheduled full and unscheduled real cases. | Project ordered rows from the full table. Check actual emptiness and refusals. |
| Folds and scores by identifier and opened session | Two-fold synthetic and private 26-fold sessions | Match links, repeated seed derivation, selections and ordered scores. |
| Promotion context by handle and run identifier | Promoted synthetic and private selections with a durable run | Compare the same reviewed view and reacquired connection. |
| Explicit grid | Both session sizes | Check parameter order, identities and used/free blocks. |
| List and run information | Accumulating series, including reset, at 0/10/50/100 where applicable | Match durable run identities and count whole-ledger replays. No run lookup at zero. |
| Fills | Empty, one batch and large output, including fill-heavy 100 x 756 and large ledger | Check ordered quantities, append, temporary table and cleanup apart from accounting replay. |

## 16. Snapshot rebuild commands

| Tool and original scope | Smoke and limits |
|---|---|
| A/tools/cut43_dense_input.R:12-53 makes seed-420 dense 100 by 756, seals, verifies and registers the installed schema. B/cut57/build-public.R:21-40 makes tiny inputs. | Both passed (Log:2-3). Keep the registry and root checks. |
| B/v0_2_3_cut33_snapshot/build-public.R:49-61 uses positional `INSERT INTO snapshot_instruments VALUES` on old stores. B/cut57/build-public.R:43-76 uses `schema %in% c(134L, 135L)`. | Neither large producer verified for 136. Full input builds are budget rehearsals. B/cut57/attribution.R:7-16 requires the large facts input. |
| A/tools/cut69_cost.R:1-18,33-48 builds a 7.5 million membership case. B/cut57/companions.R:1-12 requires private adapter sources. | Large rebuild and private adapter excluded. Membership alone does not reproduce mixed or growth inputs. |
| B/cut57/costs.R:5-9,24-45 selects typed evidence only for `ledgr_experiment_store_schema_version == 135L`. | Mixed construction failed on encoded metadata (Log:28). Rebuild using current typed fields. No old-format fallback. |

Capture build and input identity, ingest, validation, seal, hash, verified reopening and fact read-back during each rebuild against be7c1d87. Rebuild all stores after Cut 64. Direct-driver behaviour and timing remain pending (D:219-225, M:193-203, L/maintainer_decisions_campaign_revision4.md:59-67).

## 17. Allocation commands

| Tool and original scope | Smoke and limits |
|---|---|
| B/cut57/mixed-cost.R:6-24 reads snapshot rows and distinct block identifiers read-only. `if (id == 135L)` at 16 gates the old reader. | Unverified because mixed production failed (Log:28). Add category bytes, used/free blocks, reconciliation of shared blocks and the 7.6 MB explanation. Check facts and fields against rebuilt content (D:221-223). |

## 18. Protocol review corrections

| Tool and original scope | Smoke and limits |
|---|---|
| P/ws3-integrated-1/workloads.R:50-68,71-135,155-221 implements eight public version comparisons on the pair in block 6. P/ws3-integrated-1/thresholds.csv:2-9 uses 1000 throughout. | All eight existing checks passed (Log:16-23). No corrected comparison has passed. The sentinel checks validity only (V:58-65). |

1. Pin random generator kind and compare canonical bars and universe digests. Check the full equity axis and finite final value. Preserve exact fill quantities and values instead of `as.character` formatting (V:41-45,74).
2. Reject missing statuses. Require exactly one row per separate call, submitted parameters in order, and trade counts equal to the independent book. Prove actual execution counts outside the clock or describe 100 economically identical submissions. Qualify both arms first and check every slot after its clock (V:44-45,75).
3. Record effective DuckDB, TTR, threads, startup settings and debug off per slot. Check host idleness manually. State adapter cost, lazy loading, backtest close and possible checkpoint. Cold starts after bar generation with snapshot creation in an existing process. First grid starts after verified opening. Warm series time calls 2 through 100. Describe aggregate position value accurately (V:49-56,76,79).
4. Use `--cells=run_10x7200,book_12x90_cold,sweeps_12x90_n100` for calibration only. This gives 48 slots and leaves all 128 comparison slots. The maintainer must predeclare the margin and reliance rule. Reinstate omitted cells for ratios in [0.90, 1.10] or either spread above 5%. Low spread cannot exclude stable bias (V:64-65,77, D:42-44).

Correct these shared checks before deriving short books, synthetic and private grids, worker parity, their phases and both sampler tests. Apply the same dependency to any reader or reconstruction projection borrowing these helpers (L/maintainer_instruction_campaign_reuse.md:153-165, E:24-26). Cut 52 and Cut 56 keep their own independent oracles.

## Classification and effort

Each row refers to its numbered evidence block above. A dash means no credit in that column. Unverified means the reason in that block applies. Estimates count changed or new lines once. Hours cover hands-on rehearsal, qualification, registration where needed and independent review. The last column names additional dependencies. All release records require the joint Cut 64 candidate, qualified rebuilds and the applicable authorization (E:5, M:193-222). A freeze means exactly `matrix.csv`, `thresholds.csv`, `workloads.R` and `protocol.md` together, with committed inputs verified before and after the window and again on replay (T/protocol.R:9-14,48-86, J:250-270,321-327).

| Area | Usable unchanged | Bounded adaptation, lines | New implementation and gap, lines | Immutable copies | Remaining hours and basis | Dependencies |
|---|---|---|---|---|---|---|
| 1 Process | single-cell launch, dry self-test | 20-40 wire attempts and dependencies | - | shared harness only | 1-2 replay faults and review ordering | approved attempts |
| 2 H1 | observer unverified | 20-40 map private commands | 20-30 missing attempt and referral mapping | private registration | 2-4 qualify five counters and replay | observer, W1, baseline, approval |
| 3 Schur | unverified | 35-60 separate build and rule | 15-25 compliant fold clock absent | shared freeze with 4 | 1.5-3 three-way equality and clock review | baseline and fold seam |
| 4 Signals | script verification | 40-70 split setup and promotion | 20-35 same-view proof and connection attribution absent | same freeze as 3 | 2-4 four cells and profiles | baseline, retained selection |
| 5 Opening | tiny builder and open, held hash trace | 25-45 fix pins, attempts and forced loop | 35-55 missing warm book and order proof | freeze corrected opening draft | 2-3 six cells and two tiny controls | W1, facts, both schemas |
| 6 Short books | plain disposable control | 45-75 per-book and reset clocks | 75-115 no commit interruption map or storage series | freeze corrected book recipe | 3-5 review both builds and fault points | 18 first, pinned 2.0.0 |
| 7 Assembly | walk and snapshot recipe | 25-45 lifecycle and approved expectations | 10-20 missing field-delta evidence | freeze Cut 56 copy | 2-4 diff two workflows and register | ed259ed0 and explicit approval |
| 8 Inspection | public fixture functions | 70-110 current projections and safe counts | 60-100 missing lifecycle and reconstruction workflows | - | 3-5 compare outputs, counts and peaks | rebuilt private and large ledgers |
| 9 Walk-forward | synthetic walk | 35-60 align folds and handles | 20-35 reviewed-view reuse proof absent | reuse 7 where frozen | 2-4 three recipes and parity | private 26-fold adapter |
| 10 Grids | dense builder only | 60-100 share worker route and comparator | 80-130 phase, overlap and byte evidence missing | use 13 for sampled record | 3-5 compare full grids and phases | 18 first, private grids, observer |
| 11 Growth | companion unverified | - | - | pin historical companion and inputs | 1-2 qualify series and exponent replay | 16 and both libraries |
| 12 Neutrality | unverified | 15-25 alternate existing launch | 15-25 strict saved-range comparison missing | - | 1-2 range and fallback review | 10, private observer |
| 13 Compatibility | unverified | 10-20 pair same workload | 25-40 no slot-linked sample proof | freeze grid copy | 1-2 checker and failure injection | distinct libraries, observer |
| 14 Second size | unverified | 10-20 parameterize 8 | 20-40 no native and R workspace separation | - | 1-2 review matched phase evidence | second ledger, allocation seam |
| 15 Cold reads | unverified | 15-25 select runs and projections | 20-35 first-reader and peak isolation missing | - | 2-4 validate coverage and answers | private copy, test-run identity |
| 16 Rebuild | tiny and dense producers | 25-45 update physical and typed producers | 10-20 stage and read-back record missing | freeze input registry per protocol | 1.5-3 reconcile roots and facts | adapters, be7c1d87, joint schema |
| 17 Allocation | unverified | 15-25 current tables and counts | 15-25 category byte reconciliation missing | - | 1-2 explain block totals | mixed rebuild |
| 18 Protocol review | corrected checks unverified | 45-75 fix comparator and run sheet | 10-20 missing execution and environment proof | freeze corrected version draft | 2-3 fault cases, margin and review | 2.0.0 pin and maintainer decision |

### Comparator coverage

The following judgments apply to the cited tools in each block. A reusable fragment earns no implied parity credit. Where a tool observes infrastructure only, trading quantities, outcomes, seeds and order belong to the named workload.

| Area | Quantities and economic outcomes | Execution seeds, order and identities |
|---|---|---|
| 1 | Work-string equality only | Validates slot and build identity. Payload must encode the rest. |
| 2 | Native counters alone cannot prove trades or reader parity | Requalify exact job results, dispatch order, worker seeds and input identities. |
| 3 | Ordered fills include quantity, price and realized profit. Equity has its time axis. | Bind seed and rule, input and run identities separately across all three cases. |
| 4 | Script digest covers one book. Add full promotion economics. | Check selected parameters, row, seed, complete reviewed order, audit and completed-run reuse. |
| 5 | Root checks cover input only. Verify durable fills, cash, holdings and equity on warm use. | Match seal and handle, warm seed, ordered results and each forced verification. |
| 6 | Existing last equity and formatted fills are insufficient. Compare all four durable outputs on every book. | Bind seeds, timestamps and unique run identities across reset and retry. |
| 7 | Counts, equity, scores and linked ledgers go beyond the digest. Sweep remains unresolved. | Preserve row, candidate and fold keys, all seeds, ties and links. Review every field difference. |
| 8 | Public oracle checks focused projections. Add ordered reconstructed quantities and durable economics. | Match run, event and fold identity, seeds and complete row order through reopen. |
| 9 | Compare held-out fills, equity and ledger plus every score. | Compare contiguous reviewed order, selected keys, seeds, fold and promoted run links. |
| 10 | Compare entire results, including exact quantities and economics across workers. | Match submitted order, parameters and execution seeds. Explain each generated time or identity exclusion. |
| 11 | No trading. Verify layout, row counts, roots and exponent inputs. | Preserve source, schema, physical order and alternating arm identity. |
| 12 | Require block 10 equality on and off as well as range. | Same seed, order, inputs and worker count throughout. |
| 13 | Checker alone cannot prove samples or economics. Require block 10. | Bind slots to live processes and phases in addition to block 10. |
| 14 | Compare retained output and durable quantities at each size. | Hold chunk setting and pattern fixed. Check event sequence, seed and run identity per size. |
| 15 | Check exact focused and full answers, including empty cases. | Match source run, test fold, order and seeds where exposed. |
| 16 | No trading. Require exact fact counts, values and verified output. | Bind fixture seed, universe, order, build, schema, source and root. |
| 17 | No trading. Reconcile category rows, bytes and allocation with the rebuilt store. | Match store, table and block identities. No execution seed or trading order. |
| 18 | Correct exact fill, equity and trade comparisons before reuse. | Require canonical input, submitted rows, order and seed proof. A work-string match cannot prove execution count. |

### Preparation forecast

My estimate adds 350-500 unchanged workload lines for immutable copies to the 960-1,630 logic lines. This gives **1,310-2,130 script lines** on the earlier counting basis. Four additional folders at 35-65 metadata lines each add 140-260, giving **1,450-2,390 physical lines**. This assumes one shared historical folder, short books, assembly and sampler compatibility. It excludes already drafted files and counts changes to them once. The older estimate covered three new folders (E:1,31-33).

The table sums to **32-59 productive hours** after coding. For a planning estimate I allow another 16-33 hands-on hours for edits and local checks at roughly 50-60 reviewed logic lines per hour, excluding independent review already counted. That gives **48-92 productive hours**, about **6-12 eight-hour working days** with one person and prompt access. This replaces the earlier 20-hour assumption on a wider scope (L/maintainer_instruction_campaign_reuse.md:98-121). It is not a measured rate. Private interface changes, additional instrumentation and waiting for exclusive windows can extend elapsed time. The earliest credible finish still depends on joint-build parity, rebuilt stores, observer qualification, field-diff approval and independent review. No calendar finish or shorter release path follows from line savings. Refer each unobtainable figure with its obligation, smallest required instrumentation and price (D:15,176-182).

## Unit costs still missing

No rehearsals below were run. Exclusive means use the machine alone for reliable timing or peak pricing. Shared means a daytime functional or counting rehearsal can run without that reservation. Numbers are existing allowances or explicit extrapolations, never observations from the smoke log. Repeat on joint means repeat the applicable rehearsal or replace it with a qualified joint-build observation before relying on its price. Reuse an unchanged historical baseline only after matching the frozen input and environment (M:193-222, D:32-34,290-302).

| Missing unit | Smallest useful rehearsal | Machine alone | Expected duration | Repeat on joint |
|---|---|---|---|---|
| Growth by size, layout and arm | Run each of 0.5/1/2/5 million bars in instrument and date order and 100/400/800 thousand facts on each build. Include launches and registry checks. | Yes | Unknown. Three pairs per size give 66 launches (D:168-170). | Yes |
| First setup, warm setup, plain setup, repeated promotion | One fresh full invocation per arm per cell, preserving first use. Scale each separately to eight pairs. | Yes | Workload unknown. Add 7.2 minutes overhead for 64 slots (D:156-164). | Yes |
| Connection, calendar and verification controls | Two alternating profile passes per arm plus script verification | Shared | Five or more launches, minutes unknown (D:160-162) | Yes |
| Every cold combination in block 15 | One fresh copy and live peak per matrix entry followed by its repeat. Record each unit separately, including startup and copy. | Yes | All 25 units unknown. At the planning average only, 120 extra launches cost 360 minutes. Both folds separately would add 145 launches or 435 minutes (D:274-278). | Yes, every entry |
| Other reader workflows in block 15 | Price each applicable full, point, history, stopped, inactive, lifecycle, fill-heavy and conditional session, listing or fills route separately. Count statements, proofs, decoded and used rows apart. | Yes for clocks, shared for counts | 19 timing launches share 40 minutes including the first five summaries. Five count launches unpriced. Conditional envelope about 41 extra launches and 20 minutes (D:292). | Yes |
| Tiny bars and tiny facts | First verified open, new experiment with preparation and features, whole durable warm book, then 20 forced open/close operations. Report order and closes. Audit hashes apart. | Yes for clocks, shared for hash audit | Warm and forced costs unknown for each. Seven processes each share eight minutes (D:248-260,294). | Yes |
| Reconstruction and large cold read | Two fresh processes per workflow per ledger size. Price copying, lifetime peaks, native and R phase evidence and retained bytes separately. | Yes for peaks, shared for instrumentation tests | Four launches and 20 minutes per size provisionally. Second size and workspace passes unknown (D:211-215,296). | Yes, both sizes |
| Sampler and compatibility | Reuse the five unsampled runs, alternate four observations, then exercise the separate 16-slot record and checker. Test active overlap at two workers. | Yes for comparisons, shared for sample plumbing | Four extra launches allowed two minutes and 16 allowed 12 minutes. Actual observer overhead and overlap qualification unknown (D:188-190,283-288,296). | Yes |
| Worker-memory fallback | Price synthetic and private 100 at one, two and four workers, including simultaneous peaks. | Yes | About 65 minutes if triggered. Fit of 30 launches unknown (D:242-246,288). | Yes if triggered |
| Rebuilds and allocation | Rebuild one of each registered tiny, dense, layout, facts, mixed, private history/window, study and ledger input per applicable schema. Verify, copy and read back. Run allocation separately per mixed store. | Shared for preparation and counts, isolated for comparable stage clocks | All per-store durations unknown. Stage capture adds no launch if integrated. Allocation launch count unknown (D:218-225). | Yes, all candidate stores |
| Private parity and dispatch | Run the missing one/two-worker results on both five-year grids. Separate dispatch from launch and staging at two and four. Review repeat adequacy. | Shared parity, exclusive phase clocks | Four parity jobs about 111.6 minutes by inverse scaling. Two dispatch jobs about six minutes and two more if needed. Payload and column counts unknown (D:192-200,262-268,296-298). | Yes |
| Remaining controls and triggers | Replay observer registration, fault tests, counts, short-book interruption map and profiles. Price reinstated cells and confirmation separately. | Shared controls, exclusive confirmations | Unknown except a full Schur repeat at 42 launches and 12 minutes. Direct driver remains pending (D:10,34,43-44,225). | Yes as applicable |

The prior 668.2-681.2 minutes plus growth and signal work is a partial allowance. It excludes the missing cold coverage, unpriced daytime work and conditional windows. There is no complete elapsed measurement budget yet (D:32-34,298-302).

## Calibration evidence

Same-build calibration (A/A) measures validity and noise on that desktop. The manual uses elapsed wall time, fresh alternating pairs, at least eight pairs, installed pinned arms, a registered host and frozen inputs. It targets roughly three seconds per timed section. For short warm paths it permits a frozen repetition count with distinct identifiers. A cold first use gets one call per process and its own calibration. Invalid attempts fail before ratios count. Preserve every attempt and never drop, retry or re-pair slots. The same-build checker reports observations only. A gate requires different builds (J:250-270,274-320,321-356). Native memory needs a separate named companion (J:357-363). These are historical data, with no proposed margin.

**How to read the single table.** Each bold source key defines the path for the line ranges below it. A range spans the first through last row for that cell. Select by cell, window and measure within it. The two middle values are base and candidate medians in seconds unless labelled. The ratio divides candidate by base using unrounded inputs where available. Displayed medians may be rounded. Each spread is (maximum minus minimum) divided by that arm's median, as a fraction. A and B in older probes mean base and candidate. Sidecars, CPU and memory figures are separate measures of the same observations. They add no pairs.

A dash means unavailable or inapplicable. For incomplete attempts the pair column gives complete pairs/planned pairs and then usable base and candidate counts. Values there describe all successful rows per arm only. No incomplete or invalid attempt qualifies. Harness tests are shown for completeness. The cross-library product control used different commits. It is labelled separately. The asterisk denotes a dependency reported for the cut without a retained session pin. Aggregate-only sources often report a median absolute paired difference in milliseconds. That cannot recover the two spreads or the ratio. Where both arm medians survive, ratios use those medians, even when the source also prints a paired statistic. The durable-run checker takes medians of paired ratios (B/v0_2_2_durable_run_memory/check_record.R:49-51). Rows D1 here instead divide arm medians. The last eight exercise rows are single calls, with zero pairs and no calibration inference.

The table covers the shared records, earlier paired benches, aggregate reports and the retained audit baseline. The Cut 33 warm rerun reused its earlier calibration (B/v0_2_3_cut33_snapshot/evidence/final-reprofile.md:105-109,147). Cut 42 describes Cut 41's windows (B/v0_2_3_cut42_roaring_stopgap/README.md:248-251). Single-arm repetition sizing, alternate-implementation pilots and unpaired profiles supply no same-build arm distribution (B/v0_2_3_cut24_feature/README.md:10-13, B/v0_2_2_workstream10/check_scaling_gates.R:13,31-32, B/notes/rehash_tax_findings.md:94-96). The helper review gives batch ranges without a recoverable paired calibration there (B/v0_2_3_helper/results/ws35_close_review_round2.md:51).

| Source and lines | Cell or measure | Pairs | Build | DuckDB | Base | Candidate | Ratio | Base spread | Candidate spread |
|---|---|---:|---|---|---:|---:|---:|---:|---:|
| **R01** | T/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R01:2-227 | prep_5040 | 8 | d5b3a151 | 2.0.0 | 2.85058 | 2.89335 | 1.015003 | 0.020235 | 0.040779 |
| R01:4-229 | r1_5040 | 8 | d5b3a151 | 2.0.0 | 0.187755 | 0.187123 | 0.996635 | 0.053140 | 0.069282 |
| R01:6-231 | r2_5040 | 8 | d5b3a151 | 2.0.0 | 2.51081 | 2.51822 | 1.002952 | 0.023656 | 0.032335 |
| R01:8-233 | r3_5040 | 8 | d5b3a151 | 2.0.0 | 1.28942 | 1.2801 | 0.992777 | 0.051223 | 0.045549 |
| R01:10-235 | r4_5040 | 8 | d5b3a151 | 2.0.0 | 0.936473 | 0.931984 | 0.995206 | 0.054377 | 0.051290 |
| R01:12-237 | r5_5040 | 8 | d5b3a151 | 2.0.0 | 0.0993012 | 0.103796 | 1.045263 | 0.184067 | 0.172072 |
| R01:14-239 | r6_5040 | 8 | d5b3a151 | 2.0.0 | 0.175789 | 0.176543 | 1.004294 | 0.188333 | 0.241779 |
| R01:16-241 | prep_h1 | 8 | d5b3a151 | 2.0.0 | 10.6291 | 10.7486 | 1.011240 | 0.040544 | 0.043004 |
| R01:18-243 | r1_h1 | 8 | d5b3a151 | 2.0.0 | 0.48992 | 0.48915 | 0.998429 | 0.071394 | 0.094539 |
| R01:20-245 | r2_h1 | 8 | d5b3a151 | 2.0.0 | 4.31233 | 4.29383 | 0.995709 | 0.026373 | 0.040416 |
| R01:22-247 | r3_h1 | 8 | d5b3a151 | 2.0.0 | 2.02019 | 2.01626 | 0.998055 | 0.029329 | 0.012438 |
| R01:24-249 | r4_h1 | 8 | d5b3a151 | 2.0.0 | 1.47098 | 1.47752 | 1.004449 | 0.025976 | 0.036390 |
| R01:26-251 | r5_h1 | 8 | d5b3a151 | 2.0.0 | 0.170899 | 0.176465 | 1.032568 | 0.245246 | 0.182896 |
| R01:28-253 | r6_h1 | 8 | d5b3a151 | 2.0.0 | 0.268877 | 0.261518 | 0.972630 | 0.151464 | 0.143171 |
| R01:30-255 | prep_i5 | 8 | d5b3a151 | 2.0.0 | 3.1842 | 3.18824 | 1.001267 | 0.043211 | 0.029714 |
| R01:32-257 | prep_i20 | 8 | d5b3a151 | 2.0.0 | 2.08166 | 2.09626 | 1.007014 | 0.039166 | 0.046272 |
| **R02** | T/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R02:2-87 | run_10x7200 | 8 | b33e01d7 | 2.0.0 | 6.60321 | 6.61109 | 1.001193 | 0.043182 | 0.045269 |
| R02:4-89 | sweep_10x7200 | 8 | b33e01d7 | 2.0.0 | 7.16295 | 7.12416 | 0.994584 | 0.049946 | 0.040747 |
| R02:6-91 | run_500x1260 | 8 | b33e01d7 | 2.0.0 | 4.65258 | 4.6566 | 1.000864 | 0.034283 | 0.152843 |
| R02:8-93 | sweep_500x1260 | 8 | b33e01d7 | 2.0.0 | 5.1902 | 5.17403 | 0.996886 | 0.050938 | 0.060177 |
| R02:10-95 | run_1166x252 | 8 | b33e01d7 | 2.0.0 | 4.16408 | 4.16265 | 0.999658 | 0.046160 | 0.047239 |
| R02:12-97 | sweep_1166x252 | 8 | b33e01d7 | 2.0.0 | 4.83144 | 4.8412 | 1.002020 | 0.046397 | 0.054959 |
| **R03** | T/records/cut24-feature-1/aa-base/attempt-1/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R03:2-227 | run_10x7200 | 8 | ea580bc6 | 2.0.1 | 2.82467 | 2.8231 | 0.999446 | 0.033164 | 0.047076 |
| R03:4-229 | sweep_10x7200 | 8 | ea580bc6 | 2.0.1 | 3.11081 | 3.14431 | 1.010770 | 0.060285 | 0.036067 |
| R03:6-231 | run_500x1260 | 8 | ea580bc6 | 2.0.1 | 5.72079 | 5.64984 | 0.987597 | 0.071054 | 0.032186 |
| R03:8-233 | sweep_500x1260 | 8 | ea580bc6 | 2.0.1 | 6.83675 | 6.86732 | 1.004471 | 0.029547 | 0.054720 |
| R03:10-235 | run_1166x252 | 8 | ea580bc6 | 2.0.1 | 5.89153 | 5.87619 | 0.997397 | 0.034970 | 0.026209 |
| R03:12-237 | sweep_1166x252 | 8 | ea580bc6 | 2.0.1 | 5.96172 | 5.95345 | 0.998613 | 0.031117 | 0.050682 |
| R03:14-239 | certify_run | 8 | ea580bc6 | 2.0.1 | 2.62833 | 2.62521 | 0.998814 | 0.045837 | 0.037536 |
| R03:16-241 | certify_sweep | 8 | ea580bc6 | 2.0.1 | 2.94138 | 2.92375 | 0.994007 | 0.034317 | 0.017561 |
| R03:18-243 | adm_custom_run | 8 | ea580bc6 | 2.0.1 | 5.59993 | 5.59817 | 0.999686 | 0.041632 | 0.024718 |
| R03:20-245 | adm_custom_sweep | 8 | ea580bc6 | 2.0.1 | 5.58989 | 5.56427 | 0.995417 | 0.027655 | 0.032534 |
| R03:22-247 | adm_zero_run | 8 | ea580bc6 | 2.0.1 | 5.78091 | 5.78763 | 1.001161 | 0.027376 | 0.025775 |
| R03:24-249 | adm_zero_sweep | 8 | ea580bc6 | 2.0.1 | 6.73057 | 6.73947 | 1.001322 | 0.023612 | 0.047517 |
| R03:26-251 | adm_low_run | 8 | ea580bc6 | 2.0.1 | 5.78789 | 5.82147 | 1.005801 | 0.014710 | 0.023717 |
| R03:28-253 | adm_low_sweep | 8 | ea580bc6 | 2.0.1 | 6.92668 | 6.89011 | 0.994721 | 0.059459 | 0.061252 |
| R03:30-255 | adm_pit_run | 8 | ea580bc6 | 2.0.1 | 5.62014 | 5.61293 | 0.998716 | 0.040920 | 0.053124 |
| R03:32-257 | adm_pit_sweep | 8 | ea580bc6 | 2.0.1 | 6.81187 | 6.73128 | 0.988169 | 0.033941 | 0.084478 |
| **R04** | T/records/cut24-feature-1/ldg3265-xlib-aa/attempt-1/raw.csv and session.csv:2-34 in that directory, complete product only | | | | | | | | |
| R04:2-45 | adm_custom_sweep | 8 | 2dee0f98/0ef76b77 | 2.0.1 | 5.6364 | 5.63817 | 1.000314 | 0.089683 | 0.029113 |
| R04:4-47 | adm_zero_run | 8 | 2dee0f98/0ef76b77 | 2.0.1 | 5.88471 | 5.84276 | 0.992871 | 0.036709 | 0.042435 |
| R04:6-49 | adm_zero_sweep | 8 | 2dee0f98/0ef76b77 | 2.0.1 | 6.92918 | 6.93914 | 1.001436 | 0.046064 | 0.058507 |
| **R05** | T/records/cut52-helpers-1/calibration/attempt-1/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R05:2-575 | preflight_plain | 12 | 19c05266 | 2.0.1 | 3.36199 | 3.37748 | 1.004608 | 0.025805 | 0.036357 |
| R05:4-577 | construct_plain | 12 | 19c05266 | 2.0.1 | 4.23297 | 4.16822 | 0.984702 | 0.068496 | 0.087370 |
| R05:6-579 | run_plain | 12 | 19c05266 | 2.0.1 | 3.32043 | 3.30857 | 0.996430 | 0.087299 | 0.058244 |
| R05:8-581 | repeat_plain | 12 | 19c05266 | 2.0.1 | 3.12853 | 3.13308 | 1.001456 | 0.063737 | 0.066795 |
| R05:10-583 | run_signal | 12 | 19c05266 | 2.0.1 | 3.76651 | 3.7074 | 0.984306 | 0.066419 | 0.118804 |
| R05:12-585 | run_10x7200 | 12 | 19c05266 | 2.0.1 | 2.82225 | 2.83755 | 1.005421 | 0.049930 | 0.057777 |
| R05:14-587 | fold_10x7200 | 12 | 19c05266 | 2.0.1 | 4.1871 | 4.19861 | 1.002751 | 0.054944 | 0.031071 |
| R05:16-589 | run_500x1260 | 12 | 19c05266 | 2.0.1 | 4.84573 | 4.86004 | 1.002953 | 0.054697 | 0.041644 |
| R05:18-591 | fold_500x1260 | 12 | 19c05266 | 2.0.1 | 2.80408 | 2.80863 | 1.001622 | 0.027970 | 0.042147 |
| R05:20-593 | sweep1_plain | 12 | 19c05266 | 2.0.1 | 3.3666 | 3.38308 | 1.004894 | 0.065537 | 0.060841 |
| R05:22-595 | sweep2_plain | 12 | 19c05266 | 2.0.1 | 4.40576 | 4.39711 | 0.998035 | 0.047141 | 0.051584 |
| R05:24-597 | walk_plain | 12 | 19c05266 | 2.0.1 | 3.09835 | 3.08721 | 0.996405 | 0.079606 | 0.045604 |
| R05:26-599 | save_plain | 12 | 19c05266 | 2.0.1 | 3.60584 | 3.62176 | 1.004414 | 0.159676 | 0.087693 |
| R05:28-601 | select_plain | 12 | 19c05266 | 2.0.1 | 5.44478 | 5.39943 | 0.991672 | 0.141087 | 0.100156 |
| R05:30-603 | promote_plain | 12 | 19c05266 | 2.0.1 | 3.46787 | 3.43434 | 0.990331 | 0.050312 | 0.062790 |
| R05:32-605 | inspect_plain | 12 | 19c05266 | 2.0.1 | 3.72085 | 3.64593 | 0.979867 | 0.103540 | 0.119195 |
| R05:34-607 | trust_plain | 12 | 19c05266 | 2.0.1 | 3.64697 | 3.65668 | 1.002663 | 0.095400 | 0.101776 |
| R05:36-609 | repair_plain | 12 | 19c05266 | 2.0.1 | 3.05968 | 3.07067 | 1.003591 | 0.069926 | 0.026266 |
| R05:38-611 | run_transition | 12 | 19c05266 | 2.0.1 | 3.05198 | 3.08488 | 1.010780 | 0.066753 | 0.053121 |
| R05:40-613 | fold_transition | 12 | 19c05266 | 2.0.1 | 2.92856 | 2.94401 | 1.005274 | 0.034984 | 0.036383 |
| R05:42-615 | sweep1_transition | 12 | 19c05266 | 2.0.1 | 3.01067 | 3.00439 | 0.997913 | 0.088939 | 0.049866 |
| R05:44-617 | sweep2_transition | 12 | 19c05266 | 2.0.1 | 3.28852 | 3.3066 | 1.005496 | 0.057830 | 0.041498 |
| R05:46-619 | run_schur | 12 | 19c05266 | 2.0.1 | 2.90157 | 2.92066 | 1.006578 | 0.137884 | 0.042095 |
| R05:48-621 | fold_schur | 12 | 19c05266 | 2.0.1 | 3.1041 | 3.10122 | 0.999072 | 0.037507 | 0.039171 |
| R05:50-623 | sweep1_schur | 12 | 19c05266 | 2.0.1 | 3.19324 | 3.19043 | 0.999118 | 0.061124 | 0.032071 |
| R05:52-625 | sweep2_schur | 12 | 19c05266 | 2.0.1 | 4.05083 | 4.01855 | 0.992032 | 0.060113 | 0.062645 |
| **R06** | T/records/cut57-snapshot/calibration/attempt-1/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R06:2-245 | tiny_bars | 12 | be7c1d87 | 2.0.1 | 0.114006 | 0.119674 | 1.049713 | 1.492601 | 1.100966 |
| R06:4-247 | tiny_facts | 12 | be7c1d87 | 2.0.1 | 0.118737 | 0.115384 | 0.971761 | 0.665568 | 0.195694 |
| R06:6-249 | sharadar_default | 12 | be7c1d87 | 2.0.1 | 3.51741 | 3.51029 | 0.997976 | 0.035754 | 0.016025 |
| R06:8-251 | sharadar_one | 12 | be7c1d87 | 2.0.1 | 5.90699 | 5.91979 | 1.002167 | 0.016626 | 0.019230 |
| R06:10-253 | sharadar_four | 12 | be7c1d87 | 2.0.1 | 3.75722 | 3.74574 | 0.996945 | 0.022917 | 0.020279 |
| R06:12-255 | dense_default | 12 | be7c1d87 | 2.0.1 | 0.136716 | 0.138401 | 1.012318 | 0.296657 | 0.524934 |
| R06:14-257 | large_facts | 12 | be7c1d87 | 2.0.1 | 0.61505 | 0.622191 | 1.011610 | 0.167126 | 0.201884 |
| R06:16-259 | warm_dense_run | 12 | be7c1d87 | 2.0.1 | 1.50069 | 1.50033 | 0.999759 | 0.073038 | 0.145823 |
| R06:18-261 | warm_dense_sweep | 12 | be7c1d87 | 2.0.1 | 2.15919 | 2.15756 | 0.999246 | 0.038153 | 0.039986 |
| R06:20-263 | warm_sharadar_run | 12 | be7c1d87 | 2.0.1 | 8.08422 | 8.07661 | 0.999059 | 0.053008 | 0.041948 |
| R06:22-265 | warm_sharadar_sweep | 12 | be7c1d87 | 2.0.1 | 8.34793 | 8.36981 | 1.002621 | 0.032213 | 0.033993 |
| **R06s** | B/cut57/evidence/calibration-observations.csv linked by slot to R06 | | | | | | | | |
| R06s:2-245 | tiny_bars peak bytes | 12 | be7c1d87 | 2.0.1 | 1.62966e+08 | 1.62988e+08 | 1.000138 | 0.030513 | 0.015229 |
| R06s:4-247 | tiny_facts peak bytes | 12 | be7c1d87 | 2.0.1 | 1.64336e+08 | 1.63752e+08 | 0.996448 | 0.022607 | 0.013607 |
| R06s:6-249 | sharadar_default peak bytes | 12 | be7c1d87 | 2.0.1 | 1.26981e+09 | 1.2742e+09 | 1.003460 | 0.050562 | 0.053599 |
| R06s:8-251 | sharadar_one peak bytes | 12 | be7c1d87 | 2.0.1 | 1.16775e+09 | 1.17385e+09 | 1.005232 | 0.007464 | 0.009383 |
| R06s:10-253 | sharadar_four peak bytes | 12 | be7c1d87 | 2.0.1 | 1.16448e+09 | 1.16301e+09 | 0.998737 | 0.081063 | 0.069501 |
| R06s:12-255 | dense_default peak bytes | 12 | be7c1d87 | 2.0.1 | 2.22587e+08 | 2.22622e+08 | 1.000156 | 0.027363 | 0.027378 |
| R06s:14-257 | large_facts peak bytes | 12 | be7c1d87 | 2.0.1 | 3.99182e+08 | 3.96612e+08 | 0.993561 | 0.025334 | 0.037272 |
| R06s:16-259 | warm_dense_run peak bytes | 12 | be7c1d87 | 2.0.1 | 3.63827e+08 | 3.64612e+08 | 1.002156 | 0.064892 | 0.070706 |
| R06s:18-261 | warm_dense_sweep peak bytes | 12 | be7c1d87 | 2.0.1 | 3.21745e+08 | 3.25177e+08 | 1.010668 | 0.050757 | 0.030080 |
| R06s:20-263 | warm_sharadar_run peak bytes | 12 | be7c1d87 | 2.0.1 | 1.43641e+09 | 1.43643e+09 | 1.000014 | 0.026628 | 0.016525 |
| R06s:22-265 | warm_sharadar_sweep peak bytes | 12 | be7c1d87 | 2.0.1 | 1.30435e+09 | 1.30268e+09 | 0.998717 | 0.056032 | 0.046161 |
| **R07** | T/records/cut57-snapshot/calibration/attempt-2/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R07:2-245 | tiny_bars | 12 | be7c1d87 | 2.0.1 | 0.111108 | 0.104437 | 0.939963 | 0.431714 | 0.356997 |
| R07:4-247 | tiny_facts | 12 | be7c1d87 | 2.0.1 | 0.110154 | 0.110018 | 0.998766 | 0.487328 | 1.168342 |
| R07:6-249 | sharadar_default | 12 | be7c1d87 | 2.0.1 | 3.41938 | 3.42717 | 1.002276 | 0.026060 | 0.036008 |
| R07:8-251 | sharadar_one | 12 | be7c1d87 | 2.0.1 | 5.75466 | 5.77438 | 1.003428 | 0.058235 | 0.032399 |
| R07:10-253 | sharadar_four | 12 | be7c1d87 | 2.0.1 | 3.68715 | 3.69487 | 1.002093 | 0.040545 | 0.058363 |
| R07:12-255 | dense_default | 12 | be7c1d87 | 2.0.1 | 0.135366 | 0.140658 | 1.039097 | 1.171506 | 0.836649 |
| R07:14-257 | large_facts | 12 | be7c1d87 | 2.0.1 | 0.599347 | 0.597966 | 0.997697 | 0.141219 | 0.054525 |
| R07:16-259 | warm_dense_run | 12 | be7c1d87 | 2.0.1 | 1.44841 | 1.44758 | 0.999429 | 0.088409 | 0.059356 |
| R07:18-261 | warm_dense_sweep | 12 | be7c1d87 | 2.0.1 | 2.11409 | 2.11824 | 1.001962 | 0.069481 | 0.052681 |
| R07:20-263 | warm_sharadar_run | 12 | be7c1d87 | 2.0.1 | 7.81621 | 7.88064 | 1.008243 | 0.029762 | 0.033818 |
| R07:22-265 | warm_sharadar_sweep | 12 | be7c1d87 | 2.0.1 | 8.11142 | 8.09288 | 0.997715 | 0.048574 | 0.051105 |
| **R07s** | B/cut57/evidence/calibration-2-observations.csv linked by slot to R07 | | | | | | | | |
| R07s:2-245 | tiny_bars peak bytes | 12 | be7c1d87 | 2.0.1 | 1.61735e+08 | 1.62478e+08 | 1.004597 | 0.048144 | 0.022714 |
| R07s:4-247 | tiny_facts peak bytes | 12 | be7c1d87 | 2.0.1 | 1.63553e+08 | 1.63189e+08 | 0.997771 | 0.024793 | 0.021059 |
| R07s:6-249 | sharadar_default peak bytes | 12 | be7c1d87 | 2.0.1 | 1.27535e+09 | 1.27481e+09 | 0.999582 | 0.071322 | 0.052401 |
| R07s:8-251 | sharadar_one peak bytes | 12 | be7c1d87 | 2.0.1 | 1.16721e+09 | 1.17428e+09 | 1.006059 | 0.009468 | 0.006599 |
| R07s:10-253 | sharadar_four peak bytes | 12 | be7c1d87 | 2.0.1 | 1.18681e+09 | 1.19204e+09 | 1.004411 | 0.079379 | 0.078385 |
| R07s:12-255 | dense_default peak bytes | 12 | be7c1d87 | 2.0.1 | 2.235e+08 | 2.23382e+08 | 0.999469 | 0.034894 | 0.014211 |
| R07s:14-257 | large_facts peak bytes | 12 | be7c1d87 | 2.0.1 | 3.94801e+08 | 3.96823e+08 | 1.005120 | 0.037536 | 0.027973 |
| R07s:16-259 | warm_dense_run peak bytes | 12 | be7c1d87 | 2.0.1 | 3.60694e+08 | 3.62252e+08 | 1.004321 | 0.058892 | 0.076809 |
| R07s:18-261 | warm_dense_sweep peak bytes | 12 | be7c1d87 | 2.0.1 | 3.2178e+08 | 3.21542e+08 | 0.999262 | 0.048549 | 0.037910 |
| R07s:20-263 | warm_sharadar_run peak bytes | 12 | be7c1d87 | 2.0.1 | 1.43374e+09 | 1.43489e+09 | 1.000808 | 0.022686 | 0.033296 |
| R07s:22-265 | warm_sharadar_sweep peak bytes | 12 | be7c1d87 | 2.0.1 | 1.30672e+09 | 1.30779e+09 | 1.000818 | 0.062083 | 0.035933 |
| **R08** | T/records/smoke-1/frozen-inputs-demo/attempt-1/raw.csv and session.csv:2-31 in that directory, invalid harness test | | | | | | | | |
| R08:2-31 | small_cold | 8 | 21d9566e | 2.0.0 | 1.50617 | 1.48863 | 0.988357 | 0.079870 | 0.037089 |
| R08:4-33 | small_warm | 8 | 21d9566e | 2.0.0 | 0.902597 | 0.886394 | 0.982048 | 0.382668 | 0.086381 |
| **R09** | T/records/smoke-1/interrupt-demo/attempt-1/raw.csv and session.csv:2-28 in that directory, invalid harness test | | | | | | | | |
| R09:2-31 | small_cold | 1/8 (1,1) | af58ea35 | 2.0.0 | 1.51822 | 1.5229 | 1.003084 | - | - |
| R09:4-33 | small_warm | 0/8 (0,0) | af58ea35 | 2.0.0 | - | - | - | - | - |
| **R10** | T/records/smoke-1/interrupt-demo/attempt-2/raw.csv and session.csv:2-31 in that directory, invalid harness test | | | | | | | | |
| R10:2-31 | small_cold | 1/8 (1,1) | 1f3ddb95 | 2.0.0 | 1.61074 | 1.60124 | 0.994105 | - | - |
| R10:4-33 | small_warm | 0/8 (0,0) | 1f3ddb95 | 2.0.0 | - | - | - | - | - |
| **R11** | T/records/smoke-1/interrupt-demo/attempt-3/raw.csv and session.csv:2-33 in that directory, invalid harness test | | | | | | | | |
| R11:2-31 | small_cold | 1/8 (1,1) | 7f3eeecb | 2.0.0 | 1.5492 | 1.51197 | 0.975971 | - | - |
| R11:4-33 | small_warm | 0/8 (0,0) | 7f3eeecb | 2.0.0 | - | - | - | - | - |
| **R12** | T/records/smoke-1/smoke-aa/attempt-1/raw.csv and session.csv:2-28 in that directory, superseded harness test. Runner changed during execution (T/records/smoke-1/smoke-aa/attempt-2/session.csv:8) | | | | | | | | |
| R12:2-31 | small_cold | 8 | 4aa2694a | 2.0.0 | 1.54844 | 1.54019 | 0.994669 | 0.066871 | 0.077790 |
| R12:4-33 | small_warm | 8 | 4aa2694a | 2.0.0 | 0.907179 | 0.939918 | 1.036088 | 0.146069 | 0.086720 |
| **R13** | T/records/smoke-1/smoke-aa/attempt-2/raw.csv and session.csv:2-28 in that directory, complete harness test | | | | | | | | |
| R13:2-31 | small_cold | 8 | 75d93257 | 2.0.0 | 1.54642 | 1.56034 | 1.009002 | 0.195701 | 0.071024 |
| R13:4-33 | small_warm | 8 | 75d93257 | 2.0.0 | 0.917691 | 0.926764 | 1.009886 | 0.079355 | 0.135828 |
| **R14** | T/records/smoke-1/smoke-aa-r1/attempt-1/raw.csv and session.csv:2-31 in that directory, complete harness test | | | | | | | | |
| R14:2-31 | small_cold | 8 | 9f97d490 | 2.0.0 | 1.47034 | 1.46956 | 0.999464 | 0.174186 | 0.022559 |
| R14:4-33 | small_warm | 8 | 9f97d490 | 2.0.0 | 0.868795 | 0.86976 | 1.001110 | 0.072536 | 0.073496 |
| **R15** | T/records/smoke-1/smoke-aa-r2/attempt-1/raw.csv and session.csv:2-33 in that directory, complete harness test | | | | | | | | |
| R15:2-31 | small_cold | 8 | 7f3eeecb | 2.0.0 | 1.49214 | 1.49582 | 1.002466 | 0.040637 | 0.311576 |
| R15:4-33 | small_warm | 8 | 7f3eeecb | 2.0.0 | 0.876662 | 0.890658 | 1.015965 | 0.061043 | 0.062427 |
| **R16** | T/records/ws2-timing-1/base-aa/attempt-1/raw.csv and session.csv:2-33 in that directory, invalid | | | | | | | | |
| R16:2-143 | dense_run_seeded | 0/8 (1,0) | 9b8ee18f | 2.0.0 | 4.9245 | - | - | - | - |
| R16:4-145 | dense_sweep_seeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:6-147 | dense_run_unseeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:8-149 | dense_sweep_unseeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:10-151 | timing_run_seeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:12-153 | timing_sweep_seeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:14-155 | timing_run_unseeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:16-157 | timing_sweep_unseeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:18-159 | stochastic_run_seeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| R16:20-161 | stochastic_sweep_seeded | 0/8 (0,0) | 9b8ee18f | 2.0.0 | - | - | - | - | - |
| **R17** | T/records/ws2-timing-1/base-aa/attempt-2/raw.csv and session.csv:2-32 in that directory, invalid | | | | | | | | |
| R17:2-143 | dense_run_seeded | 3/8 (3,3) | 1072a785 | 2.0.0 | 4.80989 | 4.86553 | 1.011567 | 0.010042 | 0.015550 |
| R17:4-145 | dense_sweep_seeded | 3/8 (3,3) | 1072a785 | 2.0.0 | 3.87665 | 3.88006 | 1.000881 | 0.005089 | 0.005711 |
| R17:6-147 | dense_run_unseeded | 3/8 (3,3) | 1072a785 | 2.0.0 | 4.48953 | 4.49108 | 1.000347 | 0.013104 | 0.027287 |
| R17:8-149 | dense_sweep_unseeded | 3/8 (3,3) | 1072a785 | 2.0.0 | 3.50766 | 3.50352 | 0.998821 | 0.002176 | 0.013354 |
| R17:10-151 | timing_run_seeded | 3/8 (3,3) | 1072a785 | 2.0.0 | 3.55535 | 3.56342 | 1.002268 | 0.003775 | 0.010257 |
| R17:12-153 | timing_sweep_seeded | 3/8 (3,3) | 1072a785 | 2.0.0 | 3.72354 | 3.74455 | 1.005643 | 0.009803 | 0.005563 |
| R17:14-155 | timing_run_unseeded | 2/8 (2,2) | 1072a785 | 2.0.0 | 3.45138 | 3.46451 | 1.003802 | 0.005569 | 0.003899 |
| R17:16-157 | timing_sweep_unseeded | 2/8 (2,2) | 1072a785 | 2.0.0 | 3.58864 | 3.60085 | 1.003403 | 0.007042 | 0.004449 |
| R17:18-159 | stochastic_run_seeded | 2/8 (2,2) | 1072a785 | 2.0.0 | 7.23792 | 7.27914 | 1.005696 | 0.001067 | 0.013596 |
| R17:20-161 | stochastic_sweep_seeded | 2/8 (2,2) | 1072a785 | 2.0.0 | 5.91536 | 5.92008 | 1.000799 | 0.000383 | 0.002376 |
| **R18** | T/records/ws2-timing-1/base-aa/attempt-3/raw.csv and session.csv:2-32 in that directory, complete | | | | | | | | |
| R18:2-143 | dense_run_seeded | 8 | 38d44a20 | 2.0.0 | 4.8396 | 4.84338 | 1.000781 | 0.032517 | 0.006923 |
| R18:4-145 | dense_sweep_seeded | 8 | 38d44a20 | 2.0.0 | 3.87748 | 3.88067 | 1.000822 | 0.011297 | 0.016823 |
| R18:6-147 | dense_run_unseeded | 8 | 38d44a20 | 2.0.0 | 4.49956 | 4.4945 | 0.998874 | 0.041731 | 0.013845 |
| R18:8-149 | dense_sweep_unseeded | 8 | 38d44a20 | 2.0.0 | 3.53373 | 3.53097 | 0.999220 | 0.016040 | 0.016786 |
| R18:10-151 | timing_run_seeded | 8 | 38d44a20 | 2.0.0 | 3.57109 | 3.57283 | 1.000488 | 0.014483 | 0.021856 |
| R18:12-153 | timing_sweep_seeded | 8 | 38d44a20 | 2.0.0 | 3.74294 | 3.73459 | 0.997767 | 0.017630 | 0.016280 |
| R18:14-155 | timing_run_unseeded | 8 | 38d44a20 | 2.0.0 | 3.44076 | 3.45428 | 1.003929 | 0.013834 | 0.022421 |
| R18:16-157 | timing_sweep_unseeded | 8 | 38d44a20 | 2.0.0 | 3.58201 | 3.58744 | 1.001517 | 0.012992 | 0.012364 |
| R18:18-159 | stochastic_run_seeded | 8 | 38d44a20 | 2.0.0 | 7.24293 | 7.23701 | 0.999183 | 0.015865 | 0.009363 |
| R18:20-161 | stochastic_sweep_seeded | 8 | 38d44a20 | 2.0.0 | 5.88843 | 5.8886 | 1.000028 | 0.040891 | 0.055570 |
| **R19** | A/cut43_baseline/raw.csv and session.csv:2-34 in that directory, complete | | | | | | | | |
| R19:2-143 | run_sharadar_long | 8 | a4813f38 | 2.0.1 | 10.8811 | 10.9099 | 1.002652 | 0.004707 | 0.015091 |
| R19:4-145 | run_sharadar_short | 8 | a4813f38 | 2.0.1 | 7.40306 | 7.45659 | 1.007231 | 0.058850 | 0.064863 |
| R19:6-147 | run_dense | 8 | a4813f38 | 2.0.1 | 1.46208 | 1.46614 | 1.002780 | 0.022034 | 0.036163 |
| R19:8-149 | sweep_sharadar_short | 8 | a4813f38 | 2.0.1 | 7.84082 | 7.82532 | 0.998023 | 0.016118 | 0.013856 |
| R19:10-151 | sweep_dense | 8 | a4813f38 | 2.0.1 | 2.15897 | 2.17558 | 1.007691 | 0.036837 | 0.039889 |
| R19:12-153 | run_sharadar_long_unscheduled | 8 | a4813f38 | 2.0.1 | 23.4533 | 23.4585 | 1.000221 | 0.023489 | 0.040458 |
| R19:14-155 | read_full_unscheduled | 8 | a4813f38 | 2.0.1 | 2.96403 | 2.94607 | 0.993940 | 0.018588 | 0.028745 |
| R19:16-157 | read_history_unscheduled | 8 | a4813f38 | 2.0.1 | 3.26533 | 3.22757 | 0.988436 | 0.071384 | 0.032124 |
| R19:18-159 | read_point_unscheduled | 8 | a4813f38 | 2.0.1 | 1.41328 | 1.42996 | 1.011806 | 0.158978 | 0.079060 |
| R19:20-161 | read_full_scheduled | 8 | a4813f38 | 2.0.1 | 0.734477 | 0.74835 | 1.018888 | 0.057056 | 0.130146 |
| **R19s** | A/cut43_baseline/observations.csv linked by slot to R19 | | | | | | | | |
| R19s:25-1691 | read_full_scheduled later_s | 8 | a4813f38 | 2.0.1 | 0.392892 | 0.386958 | 0.984897 | 0.086110 | 0.110859 |
| R19s:132-1611 | read_full_unscheduled later_s | 8 | a4813f38 | 2.0.1 | 2.21504 | 2.20569 | 0.995777 | 0.033476 | 0.016392 |
| R19s:164-1643 | read_history_unscheduled later_s | 8 | a4813f38 | 2.0.1 | 2.24564 | 2.24474 | 0.999601 | 0.075681 | 0.063008 |
| R19s:196-1675 | read_point_unscheduled later_s | 8 | a4813f38 | 2.0.1 | 0.674934 | 0.679885 | 1.007335 | 0.085805 | 0.020045 |
| R19s:8-1508 | run_sharadar_long peak_bytes | 8 | a4813f38 | 2.0.1 | 1.2428e+09 | 1.25478e+09 | 1.009645 | 0.017194 | 0.017311 |
| R19s:15-1571 | sweep_dense peak_bytes | 8 | a4813f38 | 2.0.1 | 3.13842e+08 | 3.13879e+08 | 1.000117 | 0.048550 | 0.030497 |
| R19s:29-1695 | read_full_scheduled peak_bytes | 8 | a4813f38 | 2.0.1 | 1.24382e+09 | 1.24731e+09 | 1.002809 | 0.025456 | 0.041295 |
| R19s:52-1522 | run_sharadar_short peak_bytes | 8 | a4813f38 | 2.0.1 | 1.38803e+09 | 1.38852e+09 | 1.000348 | 0.074526 | 0.036735 |
| R19s:66-1536 | run_dense peak_bytes | 8 | a4813f38 | 2.0.1 | 3.53817e+08 | 3.53397e+08 | 0.998813 | 0.024450 | 0.023552 |
| R19s:80-1550 | sweep_sharadar_short peak_bytes | 8 | a4813f38 | 2.0.1 | 1.3135e+09 | 1.31027e+09 | 0.997536 | 0.041250 | 0.041905 |
| R19s:101-1585 | run_sharadar_long_unscheduled peak_bytes | 8 | a4813f38 | 2.0.1 | 1.59333e+09 | 1.56286e+09 | 0.980879 | 0.050312 | 0.098197 |
| R19s:136-1615 | read_full_unscheduled peak_bytes | 8 | a4813f38 | 2.0.1 | 3.37264e+09 | 3.37219e+09 | 0.999866 | 0.013064 | 0.065814 |
| R19s:168-1647 | read_history_unscheduled peak_bytes | 8 | a4813f38 | 2.0.1 | 1.2424e+09 | 1.24825e+09 | 1.004703 | 0.032217 | 0.029401 |
| R19s:200-1679 | read_point_unscheduled peak_bytes | 8 | a4813f38 | 2.0.1 | 1.2368e+09 | 1.24212e+09 | 1.004304 | 0.087017 | 0.031165 |
| **W** | B/v0_2_3_ws1_timing/records/base_aa/raw.csv and adjacent meta.csv:8-20, earlier harness | | | | | | | | |
| W:2-255 | dense_cost/run | 8 | 07dbbc87 | 2.0.0 | 0.574302 | 0.56175 | 0.978144 | 0.071396 | 0.033385 |
| W:4-257 | dense_cost/sweep | 8 | 07dbbc87 | 2.0.0 | 0.177529 | 0.180317 | 1.015704 | 0.142038 | 0.062029 |
| W:6-259 | dense_risk_features/run | 8 | 07dbbc87 | 2.0.0 | 0.401099 | 0.409643 | 1.021303 | 0.051202 | 0.134632 |
| W:8-261 | dense_risk_features/sweep | 8 | 07dbbc87 | 2.0.0 | 0.144811 | 0.143703 | 0.992345 | 0.144941 | 0.077611 |
| W:10-263 | dense_dividend_state/run | 8 | 07dbbc87 | 2.0.0 | 0.421551 | 0.41874 | 0.993332 | 0.077108 | 0.149062 |
| W:12-265 | dense_dividend_state/sweep | 8 | 07dbbc87 | 2.0.0 | 0.148469 | 0.142161 | 0.957519 | 0.162392 | 0.113176 |
| W:14-267 | avail_terminal_resume/run | 8 | 07dbbc87 | 2.0.0 | 0.26694 | 0.26579 | 0.995690 | 0.131326 | 0.140811 |
| W:16-269 | avail_terminal_resume/sweep | 8 | 07dbbc87 | 2.0.0 | 0.154094 | 0.155438 | 1.008725 | 0.161740 | 0.175401 |
| W:18-271 | avail_acquisition/run | 8 | 07dbbc87 | 2.0.0 | 0.472235 | 0.477476 | 1.011099 | 0.069633 | 0.055354 |
| W:20-273 | avail_acquisition/sweep | 8 | 07dbbc87 | 2.0.0 | 0.165866 | 0.166592 | 1.004380 | 0.061616 | 0.048509 |
| W:22-275 | avail_incomplete/run | 8 | 07dbbc87 | 2.0.0 | 0.464777 | 0.454343 | 0.977552 | 0.067431 | 0.081878 |
| W:24-277 | avail_incomplete/sweep | 8 | 07dbbc87 | 2.0.0 | 0.16284 | 0.165858 | 1.018531 | 0.078126 | 0.123046 |
| W:26-279 | walk_forward/run | 8 | 07dbbc87 | 2.0.0 | 0.503038 | 0.513446 | 1.020690 | 0.104163 | 0.127478 |
| W:28-281 | walk_forward/sweep | 8 | 07dbbc87 | 2.0.0 | 0.203395 | 0.18814 | 0.924994 | 0.174994 | 0.145367 |
| W:30-283 | timing_scale/run | 8 | 07dbbc87 | 2.0.0 | 0.8984 | 0.902749 | 1.004841 | 0.035687 | 0.040507 |
| W:32-285 | timing_scale/sweep | 8 | 07dbbc87 | 2.0.0 | 0.623795 | 0.625438 | 1.002635 | 0.070876 | 0.034587 |
| W:34-287 | dense_scale_50x1260/run | 8 | 07dbbc87 | 2.0.0 | 4.92433 | 4.89756 | 0.994564 | 0.034766 | 0.038625 |
| W:36-289 | dense_scale_50x1260/sweep | 8 | 07dbbc87 | 2.0.0 | 3.86127 | 3.88703 | 1.006673 | 0.027995 | 0.059020 |
| **C** | T/records/clock-probe/results.csv and adjacent README.md:3-13, same library | | | | | | | | |
| C:2-31 | dense_run_seeded wall | 8 | 9b8ee18f | - | 4.77587 | 4.79575 | 1.004163 | 0.013382 | 0.019827 |
| C:4-33 | timing_sweep_unseeded wall | 8 | 9b8ee18f | - | 0.615583 | 0.622837 | 1.011784 | 0.047873 | 0.060792 |
| C:2-31 | dense_run_seeded cpu | 8 | 9b8ee18f | - | 4.855 | 4.905 | 1.010299 | 0.070031 | 0.026504 |
| C:4-33 | timing_sweep_unseeded cpu | 8 | 9b8ee18f | - | 0.62 | 0.61 | 0.983871 | 0.145161 | 0.065574 |
| **S** | B/v0_2_2_pre_cran_removal/schema_validation/aa.csv and adjacent README.md:3-12 | | | | | | | | |
| S:2-35 | open_validate | 6 | 0a3f2d29 | 1.5.6.9000 | 0.237252 | 0.239048 | 1.007568 | 0.030402 | 0.052608 |
| S:3-36 | db_init | 6 | 0a3f2d29 | 1.5.6.9000 | 0.0650594 | 0.063992 | 0.983593 | 0.053060 | 0.105640 |
| S:4-37 | small_snapshot | 6 | 0a3f2d29 | 1.5.6.9000 | 0.205254 | 0.209617 | 1.021255 | 0.025389 | 0.050085 |
| **H** | B/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv and B/v0_2_3_cut24_feature/README.md:10-14, R heap bytes | | | | | | | | |
| H:2-17 | 500x1260/run/heap | 8 | ea580bc6 | - | 2.70628e+08 | 2.70628e+08 | 1.000000 | 0.000000 | 0.000000 |
| H:18-21 | 500x1260/run/heap_extra | 2 | ea580bc6 | - | 2.79017e+08 | 2.79017e+08 | 1.000000 | 0.000000 | 0.000000 |
| H:22-37 | 500x1260/sweep/heap | 8 | ea580bc6 | - | 2.88019e+08 | 2.88019e+08 | 1.000000 | 0.000000 | 0.000000 |
| H:38-41 | 500x1260/sweep/heap_extra | 2 | ea580bc6 | - | 2.88028e+08 | 2.88028e+08 | 1.000000 | 0.000000 | 0.000000 |
| H:42-57 | 1166x252/run/heap | 8 | ea580bc6 | - | 1.70176e+08 | 1.70176e+08 | 1.000000 | 0.000000 | 0.000000 |
| H:58-61 | 1166x252/run/heap_extra | 2 | ea580bc6 | - | 1.78565e+08 | 1.78565e+08 | 1.000000 | 0.000000 | 0.000000 |
| H:62-77 | 1166x252/sweep/heap | 8 | ea580bc6 | - | 1.90024e+08 | 1.90024e+08 | 1.000000 | 0.000803 | 0.000803 |
| H:78-81 | 1166x252/sweep/heap_extra | 2 | ea580bc6 | - | 1.98636e+08 | 1.98106e+08 | 0.997335 | 0.000000 | 0.005345 |
| **38** | B/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv and adjacent README.md:3-6,55-63 | | | | | | | | |
| 38:2-113 | run_sharadar_long seconds | 12 | c3e0d4af | 2.0.1 | 16.9857 | 17.0466 | 1.003586 | 0.025312 | 0.022565 |
| 38:4-115 | run_sharadar_short seconds | 12 | c3e0d4af | 2.0.1 | 9.1122 | 9.17599 | 1.007000 | 0.022551 | 0.024450 |
| 38:6-117 | run_dense seconds | 12 | c3e0d4af | 2.0.1 | 1.74825 | 1.75083 | 1.001480 | 0.031635 | 0.033531 |
| 38:8-119 | sweep_sharadar_short seconds | 12 | c3e0d4af | 2.0.1 | 9.4629 | 9.47624 | 1.001410 | 0.039695 | 0.024736 |
| 38:10-121 | sweep_dense seconds | 12 | c3e0d4af | 2.0.1 | 2.26748 | 2.24424 | 0.989751 | 0.023041 | 0.023444 |
| 38:2-113 | run_sharadar_long peak_bytes | 12 | c3e0d4af | 2.0.1 | 1.9977e+09 | 2.06449e+09 | 1.033433 | 0.082029 | 0.081950 |
| 38:4-115 | run_sharadar_short peak_bytes | 12 | c3e0d4af | 2.0.1 | 1.85841e+09 | 1.86245e+09 | 1.002172 | 0.131424 | 0.095225 |
| 38:6-117 | run_dense peak_bytes | 12 | c3e0d4af | 2.0.1 | 4.42821e+08 | 4.39556e+08 | 0.992628 | 0.068920 | 0.043899 |
| 38:8-119 | sweep_sharadar_short peak_bytes | 12 | c3e0d4af | 2.0.1 | 1.4325e+09 | 1.4318e+09 | 0.999512 | 0.044557 | 0.047357 |
| 38:10-121 | sweep_dense peak_bytes | 12 | c3e0d4af | 2.0.1 | 3.09533e+08 | 3.08828e+08 | 0.997724 | 0.024282 | 0.022905 |
| **D1** | B/v0_2_2_durable_run_memory/evidence/current_tree_baseline/measurements.csv and adjacent README.md:3-26, unmarked observations only | | | | | | | | |
| D1:2-11 | persistence off elapsed_s | 5 | e3c31f12 | 1.5.6.9000 | 26.84 | 27 | 1.005961 | 0.018629 | 0.012963 |
| D1:14-23 | persistence on elapsed_s | 5 | e3c31f12 | 1.5.6.9000 | 33.41 | 33.53 | 1.003592 | 0.005388 | 0.013421 |
| D1:2-11 | persistence off peak_rss_bytes | 5 | e3c31f12 | 1.5.6.9000 | 1.20867e+09 | 1.20402e+09 | 0.996150 | 0.005968 | 0.008981 |
| D1:14-23 | persistence on peak_rss_bytes | 5 | e3c31f12 | 1.5.6.9000 | 1.45119e+09 | 1.45012e+09 | 0.999261 | 0.002478 | 0.011228 |
| **33a/b** | B/v0_2_3_cut33_snapshot/evidence/cold-attempt-1.csv and cold-attempt-2.csv respectively, adjacent README.md:5-18,113-121 | | | | | | | | |
| 33a:2 | tiny_bars (14.402509 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33a:3 | tiny_facts (3.832102 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33a:4 | sharadar_default (52.716970 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33a:5 | sharadar_one (88.585019 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33a:6 | sharadar_four (76.753855 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33a:7 | dense_default (2.761483 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33b:2 | tiny_bars (2.663016 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33b:3 | tiny_facts (2.321005 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33b:4 | sharadar_default (39.858937 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| 33b:5 | sharadar_one (26.849508 ms noise) | 12 | 71d2684c | 2.0.1 | - | - | - | - | - |
| **33w** | B/v0_2_3_cut33_snapshot/evidence/README.md:246-258 and final-reprofile.md:104-118,147,159-167 in that directory | | | | | | | | |
| 33w:255 | warm_dense_run (26.5 ms noise) | 12 | 6f8e7012 | 2.0.1 | - | - | - | - | - |
| 33w:256 | warm_dense_sweep (10.4 ms noise) | 12 | 6f8e7012 | 2.0.1 | - | - | - | - | - |
| 33w:257 | warm_sharadar_run (102.5 ms noise) | 12 | 6f8e7012 | 2.0.1 | - | - | - | - | - |
| 33w:258 | warm_sharadar_sweep (127.8 ms noise) | 12 | 6f8e7012 | 2.0.1 | - | - | - | - | - |
| 33w repeat:159-167 | warm_sharadar_run (82.9 ms noise) | 12 | 6f8e7012 | 2.0.1 | - | - | - | - | - |
| **34** | B/v0_2_3_cut34_publication/evidence/aggregates.csv and adjacent README.md:3-6,43-48 | | | | | | | | |
| 34:2 | run_sharadar_long (137.62283 ms noise) | 12 | 5f90ad6a | 2.0.1 | - | - | - | - | - |
| 34:3 | run_sharadar_short (107.75018 ms noise) | 12 | 5f90ad6a | 2.0.1 | - | - | - | - | - |
| 34:4 | run_dense (12.18104 ms noise) | 12 | 5f90ad6a | 2.0.1 | - | - | - | - | - |
| 34:5 | sweep_sharadar_short (106.48596 ms noise) | 12 | 5f90ad6a | 2.0.1 | - | - | - | - | - |
| 34:6 | sweep_dense (16.76261 ms noise) | 12 | 5f90ad6a | 2.0.1 | - | - | - | - | - |
| **35** | B/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv and adjacent README.md:3-6,50-51,94-98 | | | | | | | | |
| 35:2 | run_sharadar_long (57.11865 ms noise) | 12 | 46cd0745 | 2.0.1 | - | - | - | - | - |
| 35:3 | run_sharadar_short (141.23940 ms noise) | 12 | 46cd0745 | 2.0.1 | - | - | - | - | - |
| 35:4 | run_dense (12.61151 ms noise) | 12 | 46cd0745 | 2.0.1 | - | - | - | - | - |
| 35:5 | sweep_sharadar_short (103.06752 ms noise) | 12 | 46cd0745 | 2.0.1 | - | - | - | - | - |
| 35:6 | sweep_dense (11.11102 ms noise) | 12 | 46cd0745 | 2.0.1 | - | - | - | - | - |
| **36** | B/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv and adjacent README.md:3-6,88,161-164,183-187 | | | | | | | | |
| 36:2 | run_sharadar_long (127.97654 ms noise) | 12 | 4a4655cc | 2.0.1 | - | - | - | - | - |
| 36:3 | run_sharadar_short (53.83289 ms noise) | 12 | 4a4655cc | 2.0.1 | - | - | - | - | - |
| 36:4 | run_dense (10.54263 ms noise) | 12 | 4a4655cc | 2.0.1 | - | - | - | - | - |
| 36:5 | sweep_sharadar_short (72.25406 ms noise) | 12 | 4a4655cc | 2.0.1 | - | - | - | - | - |
| 36:6 | sweep_dense (30.07162 ms noise) | 12 | 4a4655cc | 2.0.1 | - | - | - | - | - |
| 36 stopped:183-187 | 11 slots before restart, allocation unknown | -/12 | 4a4655cc | 2.0.1 | - | - | - | - | - |
| **39** | B/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv and adjacent README.md:3-6,98-101 | | | | | | | | |
| 39:2 aa | run_sharadar_long | 12 | cd056d51 | 2.0.1 | 16.4976 | 16.4094 | 0.994656 | - | - |
| 39:2 aa | run_sharadar_long peak MiB | 12 | cd056d51 | 2.0.1 | 1835.69 | 1829.64 | 0.996705 | - | - |
| 39:3 aa | run_sharadar_short | 12 | cd056d51 | 2.0.1 | 8.75046 | 8.77065 | 1.002308 | - | - |
| 39:3 aa | run_sharadar_short peak MiB | 12 | cd056d51 | 2.0.1 | 1580.72 | 1583.47 | 1.001743 | - | - |
| 39:4 aa | run_dense | 12 | cd056d51 | 2.0.1 | 1.73316 | 1.72859 | 0.997361 | - | - |
| 39:4 aa | run_dense peak MiB | 12 | cd056d51 | 2.0.1 | 410.815 | 407.246 | 0.991314 | - | - |
| 39:5 aa | sweep_sharadar_short | 12 | cd056d51 | 2.0.1 | 9.51937 | 9.48054 | 0.995921 | - | - |
| 39:5 aa | sweep_sharadar_short peak MiB | 12 | cd056d51 | 2.0.1 | 1305.22 | 1308.25 | 1.002319 | - | - |
| 39:6 aa | sweep_dense | 12 | cd056d51 | 2.0.1 | 2.22922 | 2.22375 | 0.997545 | - | - |
| 39:6 aa | sweep_dense peak MiB | 12 | cd056d51 | 2.0.1 | 294.984 | 294.773 | 0.999285 | - | - |
| **39c** | B/v0_2_3_cut39_quiet_pulses/evidence/README.md:263-275, independent control calibration | | | | | | | | |
| 39c:271 | run_sharadar_long (66.0 ms noise) | 12 | 6e516740 | 2.0.1 | - | - | - | - | - |
| 39c:272 | run_sharadar_short (85.1 ms noise) | 12 | 6e516740 | 2.0.1 | - | - | - | - | - |
| 39c:273 | sweep_sharadar_short (61.2 ms noise) | 12 | 6e516740 | 2.0.1 | - | - | - | - | - |
| 39c:274 | run_dense (16.0 ms noise) | 12 | 6e516740 | 2.0.1 | - | - | - | - | - |
| 39c:275 | sweep_dense (25.7 ms noise) | 12 | 6e516740 | 2.0.1 | - | - | - | - | - |
| **40** | B/v0_2_3_cut40_removals/evidence/aggregates.csv and adjacent README.md:3-6,77-82 | | | | | | | | |
| 40:2 aa | run_dense | 12 | 3e570a11 | 2.0.1 | 1.72717 | 1.7298 | 1.001523 | - | - |
| 40:2 aa | run_dense peak MiB | 12 | 3e570a11 | 2.0.1 | 404.154 | 401.289 | 0.992911 | - | - |
| 40:3 aa | run_sharadar_long | 12 | 3e570a11 | 2.0.1 | 13.753 | 13.748 | 0.999636 | - | - |
| 40:3 aa | run_sharadar_long peak MiB | 12 | 3e570a11 | 2.0.1 | 1948.4 | 1952.22 | 1.001957 | - | - |
| 40:4 aa | run_sharadar_short | 12 | 3e570a11 | 2.0.1 | 8.29522 | 8.30965 | 1.001740 | - | - |
| 40:4 aa | run_sharadar_short peak MiB | 12 | 3e570a11 | 2.0.1 | 1658.64 | 1665.14 | 1.003918 | - | - |
| 40:5 aa | sweep_dense | 12 | 3e570a11 | 2.0.1 | 2.20835 | 2.2132 | 1.002198 | - | - |
| 40:5 aa | sweep_dense peak MiB | 12 | 3e570a11 | 2.0.1 | 295.572 | 294.775 | 0.997304 | - | - |
| 40:6 aa | sweep_sharadar_short | 12 | 3e570a11 | 2.0.1 | 8.5405 | 8.57418 | 1.003943 | - | - |
| 40:6 aa | sweep_sharadar_short peak MiB | 12 | 3e570a11 | 2.0.1 | 1244.43 | 1241.65 | 0.997768 | - | - |
| 40:12 aa-rerun | run_dense | 12 | 3e570a11 | 2.0.1 | 1.71562 | 1.71452 | 0.999360 | - | - |
| 40:12 aa-rerun | run_dense peak MiB | 12 | 3e570a11 | 2.0.1 | 396.781 | 406.865 | 1.025415 | - | - |
| 40:13 aa-rerun | run_sharadar_long | 12 | 3e570a11 | 2.0.1 | 13.6956 | 13.6204 | 0.994513 | - | - |
| 40:13 aa-rerun | run_sharadar_long peak MiB | 12 | 3e570a11 | 2.0.1 | 1954.36 | 1951.69 | 0.998635 | - | - |
| 40:14 aa-rerun | run_sharadar_short | 12 | 3e570a11 | 2.0.1 | 8.27633 | 8.27827 | 1.000234 | - | - |
| 40:14 aa-rerun | run_sharadar_short peak MiB | 12 | 3e570a11 | 2.0.1 | 1667.2 | 1662.17 | 0.996983 | - | - |
| 40:15 aa-rerun | sweep_dense | 12 | 3e570a11 | 2.0.1 | 2.184 | 2.18595 | 1.000892 | - | - |
| 40:15 aa-rerun | sweep_dense peak MiB | 12 | 3e570a11 | 2.0.1 | 294.207 | 295.606 | 1.004753 | - | - |
| 40:16 aa-rerun | sweep_sharadar_short | 12 | 3e570a11 | 2.0.1 | 8.52206 | 8.55547 | 1.003921 | - | - |
| 40:16 aa-rerun | sweep_sharadar_short peak MiB | 12 | 3e570a11 | 2.0.1 | 1242.23 | 1242.61 | 1.000302 | - | - |
| **41** | B/v0_2_3_cut41_reading_removals/evidence/aggregates.csv and adjacent README.md:3-9,178-189 | | | | | | | | |
| 41:2 aa | run_sharadar_long | 12 | 0b2525b1 | 2.0.1 | 12.8543 | 12.9163 | 1.004822 | - | - |
| 41:2 aa | run_sharadar_long peak MiB | 12 | 0b2525b1 | 2.0.1 | 1819.44 | 1823 | 1.001957 | - | - |
| 41:3 aa | run_sharadar_short | 12 | 0b2525b1 | 2.0.1 | 8.28357 | 8.26362 | 0.997592 | - | - |
| 41:3 aa | run_sharadar_short peak MiB | 12 | 0b2525b1 | 2.0.1 | 1637.88 | 1639.44 | 1.000950 | - | - |
| 41:4 aa | run_dense | 12 | 0b2525b1 | 2.0.1 | 1.74739 | 1.73644 | 0.993735 | - | - |
| 41:4 aa | run_dense peak MiB | 12 | 0b2525b1 | 2.0.1 | 418.311 | 406.078 | 0.970758 | - | - |
| 41:5 aa | sweep_sharadar_short | 12 | 0b2525b1 | 2.0.1 | 8.3344 | 8.3226 | 0.998584 | - | - |
| 41:5 aa | sweep_sharadar_short peak MiB | 12 | 0b2525b1 | 2.0.1 | 1265.75 | 1269.14 | 1.002680 | - | - |
| 41:6 aa | sweep_dense | 12 | 0b2525b1 | 2.0.1 | 2.21334 | 2.20393 | 0.995748 | - | - |
| 41:6 aa | sweep_dense peak MiB | 12 | 0b2525b1 | 2.0.1 | 296.248 | 296.295 | 1.000158 | - | - |
| 41:7 aa | run_sharadar_long_unscheduled | 12 | 0b2525b1 | 2.0.1 | 33.1837 | 33.0543 | 0.996101 | - | - |
| 41:7 aa | run_sharadar_long_unscheduled peak MiB | 12 | 0b2525b1 | 2.0.1 | 5503.85 | 5518.87 | 1.002730 | - | - |
| **41p** | B/v0_2_3_cut41_reading_removals/evidence/README.md:3-9,406-413 and U/cut41-reading-removals-1/matrix.csv:2-7 | | | | | | | | |
| 41p matrix:2 | run_sharadar_long | 12 | fb4b2113 | 2.0.1 | - | - | - | - | - |
| 41p matrix:3 | run_sharadar_short | 12 | fb4b2113 | 2.0.1 | - | - | - | - | - |
| 41p matrix:4 | run_dense | 12 | fb4b2113 | 2.0.1 | - | - | - | - | - |
| 41p matrix:5 | sweep_sharadar_short | 12 | fb4b2113 | 2.0.1 | - | - | - | - | - |
| 41p matrix:6 | sweep_dense | 12 | fb4b2113 | 2.0.1 | - | - | - | - | - |
| 41p matrix:7 | run_sharadar_long_unscheduled | 12 | fb4b2113 | 2.0.1 | - | - | - | - | - |
| **43** | B/v0_2_3_cut43_diagnostic_records/README.md:42-43,515-555 and timing/gates.R:6-9,48-61 there. U/cut43-diagnostic-records-1/matrix.csv:2-11 | | | | | | | | |
| 43:550 | run_sharadar_long (54 ms noise) | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:551 | run_sharadar_short (53 ms noise) | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:552 | run_dense (10 ms noise) | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:553 | sweep_sharadar_short (45 ms noise) | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:554 | sweep_dense (10 ms noise) | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:555 | run_sharadar_long_unscheduled (98 ms noise) | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:521-545 | read_full_unscheduled first | 8 | dfda8552 | 2.0.1 | - | - | 1.0040 | - | - |
| 43:521-545 | read_full_unscheduled later | 8 | dfda8552 | 2.0.1 | - | - | 1.0003 | - | - |
| 43:521-545 | read_history_unscheduled first | 8 | dfda8552 | 2.0.1 | - | - | 1.0009 | - | - |
| 43:521-545 | read_history_unscheduled later | 8 | dfda8552 | 2.0.1 | - | - | 1.0155 | - | - |
| 43:521-545 | read_point_unscheduled first | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:521-545 | read_point_unscheduled later | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:521-545 | read_full_scheduled first | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| 43:521-545 | read_full_scheduled later | 8 | dfda8552 | 2.0.1 | - | - | - | - | - |
| **44** | B/v0_2_3_cut44_precision/timing/record.csv and B/v0_2_3_cut44_precision/README.md:494,976-990,1002-1007. U/cut44-precision-1/matrix.csv:2-6 | | | | | | | | |
| 44:2 | run_rebalance_bars | 8 | 717a258e | 2.0.1* | 2.619964 | 2.601388 | 0.992910 | - | - |
| 44:3 | run_adjust_bars | 8 | 717a258e | 2.0.1* | 2.274975 | 2.295223 | 1.008901 | - | - |
| 44:4 | run_rebalance_sessions | 8 | 717a258e | 2.0.1* | 2.059978 | 2.054533 | 0.997357 | - | - |
| 44:5 | sweep_rebalance_bars | 8 | 717a258e | 2.0.1* | 3.292870 | 3.309239 | 1.004971 | - | - |
| 44:6 | run_rebalance_fractional | 8 | 717a258e | 2.0.1* | 2.611013 | 2.616903 | 1.002256 | - | - |
| **Exercise** | P/README.md:13-20,49-68,79-83. Single calls only, base 7539be45 and release 4bbd890d, shared host on Balanced. | | | | | | | | |
| Exercise:61 | run_10x7200 warm, 1 book | 0 | 7539be45/4bbd890d | 2.0.0 | 12.5 | 3.4 | - | - | - |
| Exercise:62 | run_1166x252 warm, 1 book | 0 | 7539be45/4bbd890d | 2.0.0 | 12.5 | 2.5 | - | - | - |
| Exercise:63 | run_500x1260 warm, 1 book | 0 | 7539be45/4bbd890d | 2.0.0 | 23.9 | 3.3 | - | - | - |
| Exercise:64 | run_20x23400 warm, 1 book | 0 | 7539be45/4bbd890d | 2.0.0 | 45.4 | 11.2 | - | - | - |
| Exercise:65 | book_12x90_cold cold | 0 | 7539be45/4bbd890d | 2.0.0 | 1.5 | 1.6 | - | - | - |
| Exercise:66 | books_12x90_n100 warm, 99 books | 0 | 7539be45/4bbd890d | 2.0.0 | 58.8 (0.59 per book) | 87.3 (0.88 per book) | - | - | - |
| Exercise:67 | sweeps_12x90_n100 warm, 99 sweeps | 0 | 7539be45/4bbd890d | 2.0.0 | 33.0 | 31.6 | - | - | - |
| Exercise:68 | grid_12x90_n100 first, 1 sweep of 100 | 0 | 7539be45/4bbd890d | 2.0.0 | 14.7 | 5.6 | - | - | - |
