# Usage: Rscript --vanilla pin_capture_report.R <checkout> <completed-prep7-out>
# Writes exactly the three preparation-7 result files, never earlier results.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
here <- file.path(a[[1L]], "dev/audit/ws3_ws9/parity")
out <- a[[2L]]
read <- function(p) read.csv(file.path(out, p), stringsAsFactors = FALSE)
gate <- read("feasibility/feasibility.csv")
digests <- read("feasibility/table_digests.csv")
witness <- read("capture/witness_checks.csv")
discrete <- read("analysis/discrete_rows.csv")
stopifnot(all(discrete$equal %in% c("True", "False", "TRUE", "FALSE")))
discrete$equal <- discrete$equal %in% c("True", "TRUE")
old <- read("identity-old/identity_recomputed.csv")
new <- read("identity-new/identity_recomputed.csv")
owners <- read.csv(file.path(here, "pin_port_attention_owners.csv"))
fields <- owners$field[owners$status == "undisposed"]
stopifnot(length(fields) == 21L, nrow(digests) == 56L, all(digests$equal),
  nrow(witness) == 10L, all(witness$equity_equal), all(witness$closed_trades_equal))
missing <- c(
  alias_map_hash = "Full feature declarations/functions needed by public precompute; old alias maps alone do not supply the new alias identity map",
  candidate_features = "Original feature definitions and closure captures, including the absent fe_bar_native/fe_declared source recipes",
  candidate_label = "Original feature grid declarations and typed constructor inputs for the two absent feature recipes",
  execution_assumptions = "Original strategy/captures, universe and policy preimages of nested promotion identities; hash strings are not preimages",
  feature_fingerprints = "Original feature functions, captured bindings and complete declarations for the two absent feature recipes",
  feature_ids = "Original parameterised feature definitions and alias declarations for the two absent feature recipes",
  feature_set_hash = "Original feature definitions needed by public precompute to regenerate the changed fingerprint inputs; no exported standalone set hasher",
  feature_union = "Original feature declarations needed by public precompute to regenerate the changed union fingerprint inputs",
  feature_union_hash = "Original feature declarations needed by public precompute to regenerate the changed union fingerprint inputs; no exported standalone set hasher",
  snapshot_hash = "Complete sealed snapshot input tables and metadata, including original availability facts, for all affected snapshots",
  strategy_hash = "Original strategy definitions and captured environments for the absent feature recipes; recorded digests cannot reconstruct functions",
  strategy_preflight = "Original strategy definitions and captured environments for the absent feature recipes"
)
id <- lapply(fields, function(field) {
  o <- old[old$field == field, , drop = FALSE]
  n <- new[new$field == field, , drop = FALSE]
  absent <- field %in% names(missing)
  os <- if (absent) "missing input" else if (nrow(o) && all(o$equal)) "yes" else "no"
  ns <- if (absent) "missing input" else if (nrow(n) && all(n$equal)) "yes" else "no"
  citation <- if (absent) "" else "inst/design/contracts.md#contract-execution-identity; inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27509-27574 (LDG-3404)"
  ticket <- if (absent || field == "params") "" else "Cut 55 / LDG-3404"
  if (field == "identity_rule_version") citation <- paste(citation, "NEWS.md:144-150; rule 5 -> 9 includes earlier rule bumps", sep = "; ")
  if (field == "params") citation <- "pin_port_all.R repair_strategy() and params_for(); inst/design/contracts.md#contract-native-parameter-identity"
  explanation <- if (absent) missing[[field]] else if (field == "params")
    "All 47 original parameter grids reproduced on the pin. The same original params reproduce 41/47 current records; six current port records add .pin_port closure captures. This is a changed input, not a hash-rule attribution." else
    paste0("Literal equality for all ", nrow(o), " old and ", nrow(n), " new occurrences; both functions called on the same recorded component/context/schedule inputs, or input-free build metadata")
  data.frame(field = field, old_rule = os, new_rule = ns, old_checks = nrow(o), old_equal = sum(o$equal),
    new_checks = nrow(n), new_equal = sum(n$equal), citation = citation, ticket = ticket, missing_input_or_result = explanation)
})
id <- do.call(rbind, id)
write.csv(id, file.path(here, "pin_capture_identity.csv"), row.names = FALSE, fileEncoding = "UTF-8")
diff <- discrete[!discrete$equal, , drop = FALSE]
exceptions <- data.frame(workload = diff$workload, table = rep("discrete", nrow(diff)), column = diff$kind,
  key = paste(diff$candidate, diff$key, sep = "/"), recorded = diff$recorded, current = diff$current,
  difference = rep(NA_real_, nrow(diff)), bound = rep(NA_real_, nrow(diff)), evidence = diff$continuous_values)
write.csv(exceptions, file.path(here, "pin_capture_rows.csv"), row.names = FALSE, fileEncoding = "UTF-8")
prior <- read.csv(file.path(here, "pin_port_reconciliation.csv"))
counts <- table(prior$class)
stopifnot(nrow(prior) == 50L, counts[["attributed with evidence"]] == 10L,
  counts[["attributed by bound"]] == 26L, counts[["unexplained"]] == 14L)
cost <- read("capture/capture_cost.csv")
eligible <- gate[gate$same_run == "yes", ]
leaf <- sub(".*/", "", gsub("\\\\", "/", out))
link <- paste0("E:/ledgr-tmp/pin-port-all/", leaf)
lines <- c(
  "fe_bar_native cannot start from the supplied pin source: its workload definition and loop_workloads_features.R are absent. No outcome comparison or capture was made.",
  "fe_declared has the same source gap. Neither absent recipe was rebuilt from current code.",
  "s5_workers_sizing reached its two-worker sweep in the mistaken probe below, with no startup dependency refusal. It is not comparable under the unchanged serial rule: its recorded recipe explicitly uses workers=2. Its output tables were not compared and none of its traces were retained.",
  "An initial probe mistakenly invoked that two-worker recipe, then stopped before saving or comparing its result. That attempt violated the serial rule and supplies no evidence. The saved supervisor now refuses all three explicitly two-worker recipes before invocation.",
  "The pin loads with ledgr 0.2.2 and DuckDB 2.0.1. No older dependency requirement was demonstrated; the blockers above are source availability and the worker rule, not a guessed DuckDB incompatibility.",
  "For these three workloads, authorised execution time is zero after those blockers; workload peak memory is unavailable. The final feasibility process reached 126.85 MiB during setup before their guards. This is not a workload peak. The mistaken initial worker attempt was not instrumented.",
  "",
  "s2_sizing_sweep, s3_missing_sweep, witness_backstop_sweep, witness_caught_backstop_sweep and witness_caught_rethrow_sweep start from the supplied pin source and reproduce every recorded outcome table.",
  "There are 56 table comparisons, all equal, including the memory tables and both RNG tables where recorded. Each SHA-256 digest includes all canonical column names, values and recorded types, after ordering by the runner's declared keys. No table differs; no cell or outcome table was excluded.",
  paste0("[Per-table digests](", link, "/feasibility/table_digests.csv) and [feasibility/costs](", link, "/feasibility/feasibility.csv) retain the evidence."),
  sprintf("Those five recipe reruns used %.4f elapsed R minutes and %.4f self CPU minutes. The process peak was %.2f MiB; this is a cumulative process peak, not five independent workload peaks.",
    sum(eligible$elapsed_minutes), sum(eligible$cpu_minutes), max(eligible$peak_working_set_mib)),
  "The runner's pin-arm definitions and source calls are evaluated literally, without installing its lean arm. Its original memory observer is used only for the recorded-run equality check. No extra pin hook is installed; committed witness capture uses public ledgr_run() and the recorded runner's read helpers.",
  "",
  sprintf("Ten public committed witnesses reproduced %d retained equity rows and %d retained closed trades by exact numeric-string equality, including close timestamps; no tolerance was used. Full ledger, equity, decoded diagnostics and public fill/trade tables were saved only after every candidate in its workload matched.", sum(witness$equity_rows), sum(witness$closed_trade_rows)),
  "Candidate parameters and execution seeds come from the original grid and recorded sweep rows. For unseeded backstop recipes, the script executes the original entry draw and advances one evidenced recipe draw per pulse between candidates, as preparation 6 does. The pin's functions are not edited or replaced for these witnesses.",
  paste0("[Witness gates](", link, "/capture/witness_checks.csv) and the five *_pin_traces.json files contain the candidate-keyed traces. Marks and holdings are the decoded instrument/pulse price, mark_source, position_before and position_after fields, with the ledger and equity at their recorded keys."),
  sprintf("The committed witnesses used %.4f elapsed R minutes and %.4f self CPU minutes; their process peak was %.2f MiB.", sum(cost$elapsed_minutes), sum(cost$cpu_minutes), max(cost$process_peak_working_set_mib)),
  sprintf("There are %d discrete row comparisons and %d differences: 112 fill instrument/side/time rows, 936 diagnostic stage/outcome/reason-code/mark-source/age rows, 936 reason structures, 184 decided sets, 184 held sets and 10 completion status/stop records. No diagnostic stopped/error rows occur in these witnesses; their absence is not additional stop coverage.", nrow(discrete), nrow(diff)),
  paste0("[Every discrete comparison](", link, "/analysis/discrete_rows.csv) retains both endpoints and continuous context. pin_capture_rows.csv has only its header because no newly compared row differs and no new finite bound is exceeded."),
  "These captures resolve 10 of preparation 6's 54 missing-trace inventory entries. The remaining 44 entries represent 22 candidate paths: the two absent feature workloads and s5_workers_sizing, s5_workers_missing and witness_sweep_workers. The latter three explicitly launch two workers and were not rerun by the serial supervisor.",
  "",
  "No priority workload cleared feasibility, so zero of its previously unbounded rows received a new bound: zero newly inside and zero measured outside a finite bound. All 1,227 remain without a derivation: fe_bar_native 756, fe_declared 328, s5_workers_sizing 143. They are not called equal.",
  "The five captured workloads already had complete finite sweep-vector derivations in preparation 6. Their retained numeric inputs reproduced exactly, so that existing proof is reused rather than rerun. No bound formula or four-ULP allowance changed; this task supplies their previously missing discrete traces.",
  "",
  "The 21 identity fields follow. Yes means every inventoried occurrence was regenerated to its endpoint value. Missing input means no complete permitted replay was established; it is not an inferred match.",
  "| Field | Old | New | Checks or missing input |",
  "| --- | --- | --- | --- |",
  vapply(seq_len(nrow(id)), function(i) paste0("| ", id$field[i], " | ", id$old_rule[i], " | ", id$new_rule[i], " | ",
    if (id$old_rule[i] == "yes" && id$new_rule[i] == "yes") paste0(id$old_checks[i], " per build; LDG-3404") else id$missing_input_or_result[i], " |"), ""),
  "",
  "The eight fully regenerated fields have 235 attribute occurrences, 174 cost/risk provenance occurrences and five schedule occurrences per build, all equal. pin_capture_identity.csv gives exact counts, the rule citation and ticket for each field. LDG-3404 (Cut 55, tickets.yml:27509-27574) explicitly switches metric context and every component including cost, risk, schedule and feature to the checked XDR identity body; contracts.md#contract-execution-identity states the ordered domain/version/payload rule and versions. Earlier execution-rule bumps remain part of the 5-to-9 chain.",
  "Both processes call only exported package functions. Recorded cost/risk/context payloads are reconstructed through public constructors; hashes are projected from ledgr_experiment() or ledgr_metric_context_hash(). The snapshot and hold strategy used to reach component outputs are ancillary and are not claimed as snapshot/strategy identity replays. The original declared-session snapshot recipe supplies the schedule context. Input-free build versions are read through public ledgr_sweep() metadata and checked against all 47 attributes.",
  "The same recorded params reproduce all 47 pin grids and 41 current grids. Six current grids contain the port adapter's added .pin_port captures (s2_sizing_sweep, s3_sched_sweep, s4_facts_sweep, s5_workers_dividend, s5_workers_facts, s5_workers_sizing); unchanged original params do not regenerate those six values. No product ticket is claimed for a harness input transformation.",
  paste0("[Old identity checks](", link, "/identity-old/identity_recomputed.csv) and [new identity checks](", link, "/identity-new/identity_recomputed.csv) retain every tested value and its actual function route. The remaining 12 fields name missing inputs in the CSV; current-only feature/source payloads were not substituted for missing recorded inputs."),
  "",
  "The 50-kind counts stay 10 attributed with evidence, 26 attributed by bound, 14 unexplained. No kind changes class. K79-K82 still include unresolved compound leaves; the newly regenerated fields do not dispose of a whole kind. The ten unexplained numeric kinds still include the three blocked workloads.",
  "",
  "Reproduce from the checkout with a fresh output directory (the scripts have standalone usage lines):",
  "```powershell",
  "powershell.exe -NoProfile -ExecutionPolicy Bypass -File dev/audit/ws3_ws9/parity/pin_capture_prep7.ps1 ../pin-lib-7f65733f ../pin-src-7f65733f ../pin-outcomes-7f65733f ../ws3-ws9-env/lib-40343f75 E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep7-rerun",
  "```",
  "The supervisor puts R's startup temporary directories under its fresh output, runs the pin and current libraries in separate sequential processes, and checks relative-path/size/mtime inventories of the three read-only inputs before and after. The initial mistaken worker attempt and superseded probes are excluded from this supervisor's evidence. Its inventories match.",
  "Only these three result files and the five pin_capture_* scripts were added to the checkout. Earlier result files were not edited. No commit, branch, push or persistent git configuration change was made."
)
# This value comes from the actual run rather than the earlier development probe.
setup_peak <- gate$peak_working_set_mib[gate$workload == "s5_workers_sizing"]
lines <- sub("126.85 MiB during setup", sprintf("%.2f MiB during setup", setup_peak), lines, fixed = TRUE)
stopifnot(length(lines) <= 120L)
writeLines(enc2utf8(lines), file.path(here, "pin_capture.md"), useBytes = TRUE)
cat("Wrote preparation-7 report, identity CSV and exception CSV.\n")
