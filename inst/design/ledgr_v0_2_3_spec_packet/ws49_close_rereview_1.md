Type 1 close re-review of workstream 49, round 2.

Verdict: **CHANGES_REQUIRED**.

Reviewed commit: `3311dbc3c25d8e749e0d46590c98e3aa815b293d`, detached worktree `C:/Users/maxth/ledgr-wt/ws49-close`. Base: `pre-lean-core`, `0277f184bc87a0be07b8e10fb6cd395ea351aed0`. Standard: LDG-3293's workstream-49 close-review reason at `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:5670`, with amendment_ws49h's C2 scope decision applied as instructed.

Round 1's C1 is fixed and C2 is settled. The permitted execution checks passed. Two close-evidence issues remain blocking below; neither is an observed product correctness failure. No design concern requiring NEEDS_TYPE_2 was established. I wrote none of the implementation and changed no tracked file.

**R1. Blocking: the resource evidence is attributed to the wrong candidate build.**

`tickets.yml:10240` says `Resource gates (item 8): i8/ (bc3791bd)`. The cited record explicitly says otherwise: `dev/lean_core/parity/evidence/ldg3292/i8/README.md:42-49` identifies `aeeb87d7`, installed at `cut28-lib-final`, and describes the inline hold fast path that establishes it predates C1. Its final maintainer item repeats this at lines 264-265. The actual `run_workers.csv` and `sweeps.csv` use `cut28-lib-final/ledgr`, rdb MD5 `e30c44ced6efdeeaabb78f76245ef3ab`, debug FALSE; the candidate commit marker is NA. They do not use `cut28-lib-final2`. The pin's marker, path and rdb MD5 are separately recorded.

This matters because LDG-3292 requires the deferred resource proof on the final candidate. The record itself flags that its assumed unchanged R/ premise was false. The private G3/G13 summary in interface 19.16 does name bc3791bd, but that does not change the build measured by the portable i8 cells. Amendment_ws49h expressly preserves the aeeb87d7 timing and H1 records; it does not expressly dispose of the later portable i8 build discrepancy. Amendment_ws49j disposes of the failed cell and residual observations, without addressing this discrepancy. A corrected label alone must not imply the patched candidate was measured.

Exact fix: correct the ticket evidence to name aeeb87d7 and its actual installed library. Have the maintainer explicitly decide whether those resource results apply after C1, with that source delta and the actual measured identity stated, or supply the required measurements on the patched candidate. Record that decision in the close record. Do not relabel the old measurements as bc3791bd. This blocks the present final-candidate resource-completeness claim, not the already dispositioned G1/G2 miss.

**R2. Blocking: the expanded item-9 record lacks the dense-peer runs or a maintainer disposition deferring them.**

Amendment_ws49g (`tickets.yml:5219`) explicitly adds SMA5/10 dense-peer cells at 12x90 and 500x1260, cold and warm, on v0.2.2, the pin and the switched candidate. `dev/bench/timing/records/cut28-switch-1/README.md:59-76` says these did not run: the first switched 12x90 worker stopped, and the pin and v0.2.2 attempts were skipped. The retained stderr confirms `ledgr_invalid_strategy_state` for the undeclared `usable` field. The source recipe also retains the old state-table assumption described by the record.

The failure is disclosed honestly. However, disclosure and the route in `ldg3293/routed.md:50-61` are not a recorded maintainer decision superseding ws49g. I found no such decision in the amendments through ws49j or interface 19.16. LDG-3292 is marked complete and its item-9 evidence line does not state this outstanding requirement. The original shared-harness timing, subtraction and scan acceptance is otherwise satisfied; this finding concerns the accepted expansion, not a speed threshold.

Exact fix: either provide the ws49g records after the separately scoped peer-suite repair, or record an explicit maintainer disposition deferring these cells to that repair, naming the missing arms/shapes and updating LDG-3292's completion/evidence statement accordingly. No timing rerun is requested from this reviewer. This blocks closing the expanded evidence obligation as currently written; it is not a failed performance gate and does not require changing the accepted execution design.

**R3. Nonblocking: the routed error-masking entry cites an unavailable probe.**

`dev/lean_core/parity/evidence/ldg3293/routed.md:15-16` says `mask_probe.R` shows that a dbExecute refusal preserves the original error. No file of that name exists in this repository, and no repository record of that named control is identified. The reader cannot check that particular assertion from the cited evidence.

The underlying routed defect is independently supported: `ldg3292/i6/registered_faults_d0.csv` records the original duplicate-key error in `first_append_error`, the replacement aborted-transaction error in `user_condition_message`, and zero retained ledger rows. Amendment_ws49d (10) explicitly routes its fix. Thus this missing auxiliary probe does not reopen the product issue or block close by itself.

Exact fix: commit/link the probe and its result, or remove the unavailable-probe claim and cite the existing item-6 rows and amendment_ws49d (10). Do not claim the unrecorded dbExecute comparison was independently verified here.

Round 1 findings checked:

- C1: `b2949cae` makes the aligned, finite double-vector fast path the first branch of `ledgr_pulse_context_current_targets()` and makes the fold helper call that owner. The other helper constructor already calls it. Comparing the base and final owner confirms the refusal/alignment suffix is unchanged, including messages, classes and precedence. The only relocation within that body is the earlier read of positions. No new refusal logic was added.
- LTB-0570 / LCL-0552 counts the owner through a pass-through mock for both constructors, once per aligned hold call. This detects the old bypass even when values agree. It also checks aligned, sparse and NULL positions, and numeric, finite-value and outside-universe refusals. `final2/ltb0570_cut28-lib-final.log` records failure on the pre-fix library; the final2 companion records success, both with actual debug off. The red transcript omits the assertion-level detail, but the pre-fix source explains the failed owner count. I independently ran the test on the new review install in both modes: 10 expectations, zero failures/errors/skips each time.
- C2: amendment_ws49h records the maintainer's decision as requested: one fold body at each revision, no second working engine; the unbound fallback names in 2dd1cc4a are accepted for that one revision; no history rewrite. I scanned all 28 R-changing revisions strictly after 0c5ba08c through the reviewed head for `lean_pin_envelope`, `lean_hooks` and `lean_loop_coverage`: no matches. I did not reopen the decision.

Round 1's execution list, items 1-7:

| Item | Assessment of the committed execution record |
| --- | --- |
| 1. Final switch_check | `switch_check_final2/switch_check_final2.log` has exactly 33 unique problems. Its set equals both `comparison.csv` and `ldg3287/switch_check_final/explained_differences.csv`, with none added or missing. The five marked approvals are recorded under ws49e (1). README_o1 identifies the final2 install and bc3791bd source. The checker compares installed placement owners to source definitions. Its log does not print the actual library path, source revision or debug mode; that provenance is supplied by the README rather than a self-identifying run header. This is a static namespace/source check, not a debug-on/off fold proof. I did not rerun it. |
| 2. Install and full suite | `final2_driver.log` records archive bc3791bd, install exit 0, then 236 files / 1,369 blocks in each mode, zero failing, with 3 off-mode and 1 on-mode skips. Both CSVs contain zero failures/errors and include LTB-0570. `run_file.R` prepends cut28-lib-final2 and uses `load_package = "installed"`, from a neutral working directory. The committed summaries print the requested environment mode, not the observed banner. Actual-mode support comes from `helper-debug-mode.R`, which executes before tests and stops on a namespace-mode mismatch or incorrect retained-guard behavior; successful suite completion therefore checks the actual mode. The archive/install log establishes the build, but no rdb digest or installed commit marker is retained in this suite record. |
| 3. R CMD check | `final2/check6_check.log` ends Status: OK. The driver records build exit 0 and a successful build with vignettes before check. Its script uses the same archived source, neutral check directory, and debug 0. The log is a real check transcript; it is not the earlier feature-cut check. I did not run build/check. |
| 4. O1 and O4 | O1's per-mode candidate logs identify cut28-lib-final2 and observed FALSE/TRUE. Each has 233 workloads, points 38/38, worker populations 18/18; worker-origin and mode controls pass (7/7 per mode). Check CSVs have 3,064 IDENTICAL, 489 ACCEPTED, 2 RETIRED, 56 DISPOSITION and one cut18 SKIPPED, no FAIL. The acceptance CSV and both check CSVs are byte-identical to o1_final. O4 logs independently name that install and observed mode: 136 cases per mode, 264 IDENTICAL, 8 ACCEPTED, 18 RETIRED, no FAIL, six controls passing. Its frozen eight acceptance rows equal o4_final. All rerun-summary exits are zero. I reran oracle_check once on the preserved final2 O1 debug-off outcomes; it passed and its output CSV is byte-identical to committed check_d0.csv. No candidate workloads were regenerated. |
| 5. Installed retired controls and identity | `probes_final2` logs identify the install, actual debug mode and neutral directory. Each 113-row file consists of 98 negative refusals, five successful controls and ten INFO rows for ordinary R unused-argument errors. It is not 113 negative refusals. All five keys, both values and NULL, are checked at experiment/config arguments, config control, and experiment control at run/sweep. Refusals have zero fold entries. Stored-config cases check identity 5 and both stale engine fields at the validator and run_open. The standalone probe script does not cover missing/future/wrongly typed identity rules; LTB-0264 in the final suite supplies missing, prior and wrongly typed identity evidence. My independent probes additionally refused missing, 5L, 7L, double 6 and character "6" with ledgr_invalid_config. |
| 6. Store-version and fingerprint | Six marker mutations are checked through seven store/run/read entrances in each mode: old 125, new 127, missing and malformed version, missing fingerprint and mismatched fingerprint. All 42 negative rows per mode have the matching cause, ledgr_store_rebuild_required / ledgr_invalid_store, no fold entry, and TRUE for both unchanged bytes and unchanged content. The unmodified-store control succeeds. My own old-version, missing-version and mismatched-fingerprint snapshot_open probes passed with unchanged file MD5s. |
| 7. FIFO, merge and placement applicability | `git diff bc3791bd 3311dbc3 -- R src tests` is empty. From aeeb87d7 to this head, the only product delta is C1 in the two context-helper files. Lot arithmetic, refusal/placement owners and the envelope body did not change, so the earlier execution-backed O3, item-10 placement and 19.12 proofs do not require a new kernel/placement run for this patch. The affected hold ownership has LTB-0570 plus refreshed O1/O4 and suite evidence. No FIFO or placement run was performed here. |

Those provenance limitations are stated so that requested environment settings are not mistaken for directly retained observations. They do not establish a wrong execution result: the suite's mandatory helper checks the mode, and the final2 archive/install plus the named library connect the correctness batch to the patched code. They should not be presented as cryptographic install attestations.

Item 8's criteria and dispositions:

- `gates.csv` retains the original criteria and names their sources. `results.csv` retains the two G1/G2 FAIL rows, not a rewritten pass: momentum 500 x 1,260 is 1.034 in one process and 1.104 in two. ws49j (1) explicitly accepts that workload cell in those measurements and routes it to LDG-3210. It does not cover 2,520/5,040, H1 or any other workload. The older 456/455 MiB waiver is expressly not generalized. The other momentum cells meet the <=1.000 bound.
- G3: interface 19.16 supplies the later private result on bc3791bd, ledgr-research d51ebe6: three alternating repetitions, arm-specific libraries for all 18 workers, preparation-peak ratios 0.652 and 0.651, meeting <=1.000. The older i8 README still says it was not run there; the close record supplies the supplement, as the ticket says.
- G4 fetch shares 0.8/0.4/0.2 meet the no-whole-history criterion. G10 uses the corrected private H1 record 3abf009, with all five ratios <=1.10. G11 outcome agreement and G14 daemon-origin checks pass in the portable record. G12 preserves the decision threshold: portable 0.0585 is below 0.10; private H1 about 0.126 is routed by ws49j (2), not converted into a pass or a shared-memory implementation decision.
- G7's missing retained-view measurement is expressly dispositioned to WS9b by ws49j (4). G5/G6/G8/G9/G14 and G16-G19 observations are acknowledged in ws49j (5), with the higher validation/read peaks routed using their recorded numbers. G15's run-peak observation is included in G6; it has no separate bound. D3 capacity, terminal, finalization and reader records have no invented numeric ceiling.
- G13's later private read-side observation is in 19.16: maximum ratio 1.016, median 0.932, with repetition spread disclosed. There is no numeric gate to waive. G20's roughly half-driver GC finalization is retained as an observation, with explicit shutdown routed under ws49j (6).

Every criterion-bearing resource result is either met or explicitly dispositioned, and the single-cell waiver remains confined. R1 concerns candidate applicability and the false build label, not a broadened waiver. I read only the repository summaries for private cells; I cannot independently attest to private samples or commits from this checkout.

Item 9's original descriptive acceptance is supported. There are three shared-harness paired records: pin/switched and lean/switched each have 192 successful rows across 12 clock cells, and v0.2.2/switched has 128 across its eight supported crossover cells. Each arm has eight observations per cell; all exit statuses are zero, each cell's work string is equal, the fixed commits/overlay tree are recorded, affinity is 65535 and the recorded power plan is consistent. The protocol snapshots equal the current protocol files. The two idle ark processes are disclosed as foreign R. No new timing threshold was introduced: the large harness bound is explicitly a harness formality.

The record has the synthetic stage profile, repository summaries of the private real-data/worker profiles, per-file `lines_numstat.txt`, and the switched-root hot-path scan with the fold rows explained individually and other reachable rows explained by group. The subtraction table describes the pre-C1 measured tree (624 fewer production lines) and separately records C1's net six added production lines; the final base-to-head diff is 618 fewer lines. The switch-cost audit's eight additions and six per-pulse removals are present; E and terminal removals are separately identified. Its old hold-location note is historical and is superseded by C1. ws49f explicitly routes A1-A4 fixes; it does not claim they shipped in this cut. I did not rerun timing, a timing checker, profiling, the hot-path scanner or a resource gate. R2 is the remaining accepted dense-peer expansion.

O2 is private and was assessed only as recorded in interface 19.16 and the ticket: part A 10b39b4 reports 193 identical / 14 accepted / zero differing tables; part B 3abf009 reports the corrected H1 pairing with exact fill, equity and candidate agreement and five passing resource ratios. The invalid e836cb7 sweep comparison is expressly superseded, and the source-directory launcher guard and worker profiles are named. ws49h explicitly preserves these aeeb87d7 timing/H1 records. The qlcal host-drift explanation remains disclosed. No private repository, data, E: path or vendor source was opened.

The close-record paths named for LDG-3287 through LDG-3292 all exist, including move/name maps, 19.12, O3/O4, probes, i10, inventory application files, row decisions, identity diff, i6/o6, final2 and item-9 records. Their named local commits resolve. The statuses are complete for LDG-3287 through LDG-3292 and open for LDG-3293, appropriately leaving review/merge outstanding. The existing O6/O8 dispositions and routed defects were not treated as new implementation promises. The exceptions to evidence/completeness are R1-R3. In particular, private references are maintainer attestations in this repository, not locally inspectable private evidence.

**Commands and execution limits.**

All working directories supplied to tools were `C:/Users/maxth/ledgr-wt/ws49-close-out`. All git invocations used `git -C C:/Users/maxth/ledgr-wt/ws49-close`. Ownership initially refused; subsequent calls set `GIT_CONFIG_GLOBAL` to the permitted existing `C:/Users/maxth/ledgr-wt/ws49-close-out/review_gitconfig`. No repository or user-global config was edited. The first read-only status/rev-parse invocation used a semicolon between those two git commands before the refusal; subsequent shell commands used separate lines.

Key git commands executed:

```powershell
$env:GIT_CONFIG_GLOBAL='C:/Users/maxth/ledgr-wt/ws49-close-out/review_gitconfig'
git -C C:/Users/maxth/ledgr-wt/ws49-close status --short
git -C C:/Users/maxth/ledgr-wt/ws49-close rev-parse HEAD
git -C C:/Users/maxth/ledgr-wt/ws49-close diff --stat bc3791bd 3311dbc3 -- R src tests
git -C C:/Users/maxth/ledgr-wt/ws49-close diff --name-only bc3791bd 3311dbc3 -- R src tests
git -C C:/Users/maxth/ledgr-wt/ws49-close log --oneline 8ad6641f..3311dbc3
git -C C:/Users/maxth/ledgr-wt/ws49-close show b2949cae -- R/fold-loop.R R/pulse-context.R tests/testthat/test-hold-owner.R tests/claims.yml
git -C C:/Users/maxth/ledgr-wt/ws49-close log --oneline 0c5ba08c..3311dbc3 -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close rev-list --reverse 0c5ba08c..3311dbc3 -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close grep -n -E 'lean_pin_envelope|lean_hooks|lean_loop_coverage' <each returned revision> -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close show 0277f184:R/pulse-context.R
git -C C:/Users/maxth/ledgr-wt/ws49-close diff aeeb87d7 3311dbc3 -- R src
git -C C:/Users/maxth/ledgr-wt/ws49-close diff --no-renames --numstat 0277f184 3311dbc3 -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close cat-file -t <local commit cited in ticket evidence>
git -C C:/Users/maxth/ledgr-wt/ws49-close archive --format=tar --output=C:/Users/maxth/ledgr-wt/ws49-close-out/review-src-3311dbc3.tar 3311dbc3
```

File reads/discovery used absolute-path `rg --files`, `rg -n`, `Get-Content`/`Select-Object`, and literal inline Python through `python -` (`pathlib`, `csv`, `collections`, `subprocess`, `re`). Python compared the complete switch problem sets, frozen/check CSV bytes, refusal suffixes, suite populations, probe results, timing populations/protocol snapshots, path existence and source line counts. These were read-only analyses, not execution of package gates. Some initial guessed amendment-file paths and PowerShell wildcard/quoting forms failed; the amendments were then read from tickets.yml and discovery used directory-level rg. No dependencies were installed.

Install preparation created the two output directories with New-Item. The first `tar -xf` used the Unix tar on PATH, which misread the drive-letter path; the following install attempt found an empty directory and refused before installing a package. Python `tarfile.extractall(..., filter="data")` then unpacked the archive into the output directory. There was one successful package installation:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/R.exe' CMD INSTALL --no-multiarch --library=C:/Users/maxth/ledgr-wt/ws49-close-out/lib2 C:/Users/maxth/ledgr-wt/ws49-close-out/src-3311dbc3
```

It completed with `* DONE (ledgr)`. Compiled files were created only in the extracted output copy. The installed rdb MD5 is `09d7564597aa87e599e65409685f9234`.

LTB-0570 was run twice, each as one literal script piped to `C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe -`. The successful script was as below, with the first line set to "0" and then "1":

```r
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
.libPaths(c("C:/Users/maxth/ledgr-wt/ws49-close-out/lib2", .libPaths()))
library(ledgr)
cat("origin:", getNamespaceInfo("ledgr", "path"), "debug:", get(".ledgr_debug", asNamespace("ledgr")), "\n")
r <- testthat::test_file("C:/Users/maxth/ledgr-wt/ws49-close/tests/testthat/test-hold-owner.R", package = "ledgr", load_package = "installed", reporter = "summary", stop_on_failure = TRUE)
print(as.data.frame(r)[, c("test", "nb", "failed", "error", "skipped")])
```

The first successful off-mode script also printed the installed rdb MD5. An earlier `-e` attempt lost its string quotes through Windows argument handling and stopped at parsing `.libPaths`; no test ran in that attempt. All actual R launches used the required executable and neutral working directory. Startup locale warnings did not prevent the successful install/checker/spot checks.

One oracle checker invocation was executed:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' C:/Users/maxth/ledgr-wt/ws49-close/dev/lean_core/parity/oracle_check.R --records=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --manifest=C:/Users/maxth/ledgr-wt/ws49-close/dev/lean_core/parity/evidence/ldg3282 --candidate=C:/Users/maxth/ledgr-wt/cut28-scratch/rerun_final2/o1/final_d0 --accepted=C:/Users/maxth/ledgr-wt/ws49-close/dev/lean_core/parity/evidence/ldg3292/o1_final2/accepted.csv --dispositions=C:/Users/maxth/ledgr-wt/ws49-close/dev/lean_core/parity/evidence/ldg3285/dispositions.csv --gate-only=1 --out=C:/Users/maxth/ledgr-wt/ws49-close-out/oracle_check_d0.csv
```

The candidate RDS outcomes are preserved at the README's external scratch location; the committed directory holds their check/observation records rather than the RDS files. Only those existing outcomes were read. The checker loads neither package build. The pin outcome archive and pin library were not modified.

One additional literal R script, also piped to that Rscript executable, made a fresh output-local sealed snapshot using `ledgr_sim_bars(2L, 8L, seed=31L, start="2021-01-04", instrument_prefix="P")`, with a hold strategy, cash 1e4 and zero costs. It performed these calls:

- `do.call(ledgr_experiment, ...)` with each of the five retired keys present with NULL, and `ledgr_run()` with each same key present with NULL in experiment control: ten classed refusals.
- `ledgr:::ledgr_config()` on the clean snapshot followed by `ledgr:::validate_ledgr_config()` on copies with identity NULL, 5L, 7L, numeric 6 and character "6": five ledgr_invalid_config refusals; the clean config's identity was exactly 6L.
- On three output-local copies of the closed current store, DBI/duckdb executed respectively `UPDATE ledgr_schema_metadata SET value = '125' WHERE key = 'experiment_store_schema_version'`, `DELETE FROM ledgr_schema_metadata WHERE key = 'experiment_store_schema_version'`, and `UPDATE ledgr_schema_metadata SET value = '{}' WHERE key = 'format_fingerprint'`. After explicit connection/driver shutdown, `ledgr_snapshot_open()` refused each with ledgr_store_rebuild_required, causes older, missing_marker and fingerprint_mismatch. Each file's MD5 stayed unchanged across the rejected open. The script ended `SPOT PROBES PASS`.

No full suite, R CMD check, switch_check, timing run, resource gate, full FIFO check, pkgload::load_all, sleep, removal command, private-data access, commit or push was performed. R execution was far below the 30-minute allowance. The source worktree remained clean.

For the maintainer: resolve R1's measured-build applicability and R2's missing dense-peer disposition before accepting close. Correct R3's unavailable reference. Preserve the narrow W3 waiver and all existing routes; neither C1 nor C2 needs reopening. Private O2/G3/G13 results remain your recorded attestations, within this review's repository-only access limit.
