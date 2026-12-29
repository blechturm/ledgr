# Usage: Rscript --vanilla pin_identity_replay_report.R <checkout> <analysis> <base-run> <locator-run> <restart-run>
# Render only this task's two result files from retained comparisons.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L)
support <- file.path(a[[1L]], "dev/audit/ws3_ws9/parity")
summary <- read.csv(file.path(a[[2L]], "identity_summary.csv"))
checks <- read.csv(file.path(a[[2L]], "identity_checks.csv"))
exceptions <- read.csv(file.path(a[[2L]], "exceptions.csv"))
gate <- read.csv(file.path(a[[3L]], "old/table_digests.csv"))
locators <- read.csv(file.path(a[[4L]], "old/digest_differences.csv"))
restarts <- read.csv(file.path(a[[5L]], "restart/restart_checks.csv"))
shapes <- read.csv(file.path(a[[2L]], "attribute_shapes.csv"))
stopifnot(nrow(checks) == 650L, nrow(exceptions) == 103L, nrow(shapes) == 47L,
  sum(summary$old_matched) == 600L, sum(summary$new_matched) == 603L,
  sum(summary$port_effects) == 47L, sum(summary$unreplayed) == 50L,
  all(summary$mismatches == 0L), nrow(locators) == 9L, all(locators$only_db_locators),
  nrow(restarts) == 8L, all(restarts$class[restarts$step == "admission"] == "ledgr_strategy_tier3"),
  all(restarts$class[restarts$step == "same_params"] == "ledgr_strategy_error"),
  all(restarts$class[restarts$step == "changed_params"] == "ledgr_run_hash_mismatch"))
for (folder in a[3:5]) {
  before <- read.csv(file.path(folder, "readonly_before.csv"))
  after <- read.csv(file.path(folder, "readonly_after.csv"))
  stopifnot(identical(before, after))
}
file.copy(file.path(a[[2L]], "exceptions.csv"), file.path(support, "pin_identity_replay.csv"), overwrite = TRUE)
link <- function(label, folder, leaf) paste0("[", label, "](", folder, "/", leaf, ")")
table <- vapply(seq_len(nrow(summary)), function(i) {
  r <- summary[i, ]
  sprintf("| %s | %d | %d | %d | %d | %d | %d |", r$field, r$occurrences, r$earlier,
    r$old_matched, r$new_matched, r$port_effects, r$unreplayed)
}, "")
lines <- c(
  "600 of 650 inventoried occurrences match their recorded endpoint under the pin rule; 603 match the current endpoint under the current rule. Another 47 are shown port effects, not rule matches. Fifty pin occurrences remain withheld by the unchanged digest gate.",
  "", "All 490 previously unreplayed occurrences were attempted: 440 clear the pin gate; 50 do not. Preparation 8 supplies the other 160, reused without editing its results. No compared, unaccounted identity mismatch remains.",
  "", "| Field | Occurrences | Earlier | Pin matched | Current matched | Port effects | Withheld pin |",
  "| --- | ---: | ---: | ---: | ---: | ---: | ---: |", table,
  "", "The three earlier-complete fields are included to account for the whole inventory. Preparation 7's other eight complete fields retain their earlier evidence; params retains 47 pin matches, 41 current matches and six port effects.",
  "", "The original recipes regenerate bars, facts, snapshots, policies, strategies and grids through public constructors in separate pin/current sessions. Current execution uses exports only. The prep-8 extractor, digest implementation and identity projection are reused; no later product source is loaded into the pin.",
  "For refused captured strategies, original-grid public precompute independently regenerates feature records and snapshot identity. The repaired strategy is ancillary to those feature-only checks. Strategy admission/preflight refusals themselves are retained, never counted as a matching strategy identity.",
  "", "Twenty-eight non-feature workloads reproduce every one of their 432 recorded tables by digest. The five overflow recipes reproduce 85/90; the two restart recipes reproduce 54/58. All nine differing tables are runs, solely their config_json db_path and data.snapshot_db_path locators. Removing those two fields establishes only the diagnosis; the original digests remain unequal and no replay is credited from those seven reruns.",
  "The 50 withheld identity occurrences are ten each in ovf_delta_then_lot, ovf_hold_1.9, ovf_lot_then_delta, ovf_sell_1.9 and ovf_sell_10. No strategy, parameter, snapshot-fact or policy input is missing: the recipe supplies them. The blocked input is the original absolute database location, which its work-relative builder does not recreate under the required scratch root. No substitute location or additional canonicalization is accepted as equality.",
  paste0("Evidence: ", link("digests", a[[3L]], "old/table_digests.csv"), "; ", link("locator diagnosis", a[[4L]], "old/digest_differences.csv"), "; ", link("all endpoint checks", a[[2L]], "identity_checks.csv"), "."),
  "", "The six captured-strategy ports are s2_sizing_sweep, s3_sched_sweep, s4_facts_sweep, s5_workers_dividend, s5_workers_facts and s5_workers_sizing. Each replaces captured plan/mode data with .pin_port parameters. They account for six candidate_features, six strategy_preflight, six execution_assumptions and 17 strategy_hash occurrences, plus the six params leaves already identified in preparation 7.",
  "Three more ports, witness_backstop_sweep, witness_caught_backstop_sweep and witness_caught_rethrow_sweep, inline the %||% helper. Their original strategies are admitted, but their original hashes differ: nine strategy_hash and three execution_assumptions occurrences are port effects. The CSV shows both strategy bodies, captures and endpoint values per occurrence; parameter changes retain the canonical type/name bytes.",
  "The 103 CSV rows are 50 withheld occurrences, 47 port effects and six additional params leaves. These are distinct occurrences. Field matches use literal endpoint equality; no tolerance is applied.",
  "", "Feature/component rules: [execution identity](../../../../inst/design/contracts.md#contract-execution-identity), Cut 55 / LDG-3404 and LDG-3409; [native parameter identity](../../../../inst/design/contracts.md#contract-native-parameter-identity), Cut 54 / LDG-3398. Snapshot sealing: [snapshot identity](../../../../inst/design/contracts.md#contract-snapshot-identity-and-verification), LDG-3328 rule 5. Strategy admission/identity: [reproducibility](../../../../inst/design/contracts.md#contract-strategy-reproducibility), Cut 52 / LDG-3376 and LDG-3377. The earlier capture reports retain their named-field ticket citations.",
  "", "| Kind | Class | Reason |",
  "| --- | --- | --- |",
  "| K79 provenance values | unexplained | Fifteen changed leaves in the five overflow provenance records lack a credited pin replay. All other inventoried provenance leaves are regenerated or shown port effects. |",
  "| K80 attribute row counts | attributed with evidence | All 47 paths add nine named rows and remove three, exactly +6: 43 go 25 to 31, three 24 to 30, one 27 to 33. |",
  "| K81 attribute names | attributed with evidence | Every added/removed name has a cited owner; the complete names, not an aligned excerpt, were compared on all 47 paths. |",
  "| K82 attribute values | unexplained | Thirty-five changed attribute/candidate-feature leaves in the five overflow paths lack a credited pin replay. Captured params and changed strategy bodies are separately shown port effects. |",
  "", "Added rows: candidate_seed_contract, pulse_seed_contract (Cut 54 / LDG-3398), sweep_definitions (same ticket), strategy_identity and strategy_source (Cut 52 / LDG-3377), strategy_record, reproducibility_level, cost_plan and risk_plan (Cut 55 / LDG-3409). Removed: seed_contract (LDG-3398), cost_plan_json and risk_plan_json (LDG-3409). See [native sweep inputs](../../../../inst/design/contracts.md#contract-native-sweep-inputs) and [native parameter storage](../../../../inst/design/contracts.md#contract-native-parameter-storage).",
  paste0("The structural comparison retains ", link("all 47 shapes and their owners", a[[2L]], "attribute_shapes.csv"), " and ", link("complete regenerated surfaces", a[[2L]], "structural_surfaces.csv"), ". Within the former 50-kind group: 12 attributed with evidence, 36 attributed by bound, two unexplained. Only K80 and K81 change class."),
  "", "The restart recipes on the pin use ten bars from 2020-01-01, zero cost, seed 21, run IDs s5-s5_restart_plain / s5-s5_restart_opening and 10,000 cash. Opening additionally holds A=3/B=1 at bases 30/44. The same experiment and empty params are used twice. Only the first invocation sets ledgr.s5_fail=TRUE; its wrapper restores the previous option before the second. ledgr.s5_replay_forbidden stays unset.",
  "The strategy targets A=5 on day 2, C=3 or 2 from one runif draw on day 3, B=2 on day 4 and A=1 on day 7. On day 5 the first invocation raises s5 probe failure, wrapped as ledgr_strategy_error. The pin records FAILED, then DONE with no condition on the second invocation. Plain has 0 then 4 ledger rows; opening has 2 then 6. Both completed records have four fills and ten equity rows. This describes the recorded files, not a credited restart rerun.",
  "", "With unchanged identity and absent completion evidence, current execution replaces derived output and starts at pulse one, preserving admission and seeded initialization: [telemetry and recovery](../../../../inst/design/contracts.md#contract-persistence-telemetry-and-recovery) and [native run parameters](../../../../inst/design/contracts.md#contract-native-run-parameters). Witness: tests/testthat/test-native-run-parameters.R:364, a nonterminal restart keeps its admission and starts again on pulse one. The seeded pin-economics witness is tests/testthat/test-strategy-reproducibility.R:432.",
  "With changed params, [run lifecycle](../../../../inst/design/contracts.md#contract-persistence-run-lifecycle) and [native parameter identity](../../../../inst/design/contracts.md#contract-native-parameter-identity) require ledgr_run_hash_mismatch before changing the attempt. Witnesses: tests/testthat/test-native-run-parameters.R:17 and :62; tests/testthat/test-persistence-run-lifecycle.R:89 covers unfinished-attempt conflicts.",
  "", "Execution on both current fixtures refuses the literal option-reading strategy at construction with ledgr_strategy_tier3. The parameter port with fail=TRUE raises the original day-5 strategy error on both attempts when params remain unchanged. Changing fail from TRUE to NULL instead raises ledgr_run_hash_mismatch; the stored FAILED status and original params remain unchanged.",
  "No faithful port retaining the recorded option-controlled failure is admitted: direct getOption is forbidden by the reproducibility rule group. Moving the switch to params changes identity; retaining it repeats the failure. No alternative ambient switch, mutable environment, namespace hook or weakened failure condition was used. The existing seeded_restart_run() test helper substitutes a findRestart fault marker; that is a different injection, not the recorded option recipe, and is not substituted under this brief's no-workaround rule. No current successful second-attempt tables are claimed or compared.",
  paste0("Restart evidence: ", link("current refusals", a[[5L]], "restart/restart_checks.csv"), "; ", link("recorded statuses and conditions", a[[5L]], "restart/recorded_restart.json"), "."),
  "", "Reproduce serially into a fresh output (the pin's recorded recipes alone may start their own workers):",
  "```powershell",
  "powershell.exe -NoProfile -ExecutionPolicy Bypass -File dev/audit/ws3_ws9/parity/pin_identity_replay.ps1 ../pin-lib-7f65733f ../pin-src-7f65733f ../pin-outcomes-7f65733f ../ws3-ws9-env/lib-40343f75 E:/ledgr-tmp/pin-port-all/prep11-rerun",
  "python -B dev/audit/ws3_ws9/parity/pin_identity_replay_compare.py . E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep8-complete E:/ledgr-tmp/pin-port-all/prep11-rerun/old E:/ledgr-tmp/pin-port-all/prep11-rerun/new E:/ledgr-tmp/pin-port-all/prep11-rerun/analysis",
  "& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_identity_replay_report.R . E:/ledgr-tmp/pin-port-all/prep11-rerun/analysis E:/ledgr-tmp/pin-port-all/prep11-rerun E:/ledgr-tmp/pin-port-all/prep11-rerun E:/ledgr-tmp/pin-port-all/prep11-rerun",
  "```",
  "The reported run reuses prep11-final plus the targeted prep11-original-final, prep11-locators-final and prep11-restarts continuations after audit-script corrections. Read-only pin library/source/outcome inventories agree before and after each continuation. This task edits only its two new results and six scripts; it does not edit earlier results or product files. Other work appeared in night/measurement_decisions.md and night/codex_report_prep_12.md during the audit and was left untouched. No commit, push, branch or git configuration change was made."
)
stopifnot(length(lines) <= 80L, !any(grepl("[A-Za-z]:[/\\\\]Users[/\\\\]", lines, ignore.case = TRUE)))
writeLines(enc2utf8(lines), file.path(support, "pin_identity_replay.md"), useBytes = TRUE)
cat("Report lines:", length(lines), "; exceptional occurrences:", nrow(exceptions), "\n")
