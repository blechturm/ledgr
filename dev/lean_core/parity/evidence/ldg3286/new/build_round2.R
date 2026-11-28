# LDG-3286 correction round 2: the decisions for every unit census_round1.R
# reports as "new" (a subject pair that neither census3286.R reached nor an
# inventory row or census disposition names). Writes
# census_round1_dispositions.csv (columns of census_dispositions.csv) and
# new_rows_round2.csv (columns of new_rows.csv). The rule decisions are
# mechanical, with the criteria in census_round1.R's triage column; every
# unit the triage marks "read" has a decision written here by hand after
# reading the unit and its subject's code.
#   Rscript build_round2.R <ldg3286 dir>
a <- commandArgs(TRUE)
d <- if (length(a)) a[[1L]] else "C:/Users/maxth/Documents/GitHub/ledgr/dev/lean_core/parity/evidence/ldg3286"
nd <- file.path(d, "new")
res <- utils::read.csv(file.path(nd, "census_round1.csv"), stringsAsFactors = FALSE, colClasses = "character")
pr <- utils::read.csv(file.path(nd, "census_round1_pairs.csv"), stringsAsFactors = FALSE, colClasses = "character")
u <- res[res$status == "new", ]

rule_rc <- paste(
  "Rule RC (round 2): %s changes only by removing retired controls (LR-12, LR-20, LR-27; switch_list.csv authority",
  "'a function that carries a retired control'): the execution_mode/checkpoint_every/telemetry_stride argument,",
  "config, store and reader fields, the db_live write branch and the sampled telemetry. The unit uses it plainly",
  "(a call, or through a helper) and, with its helpers, passes or reads no retired control (census3286.R's",
  "retired_control pattern finds none), scans or mocks none of its bodies, pins no hash literal and makes no",
  "print/column-shape assertion on an experiment, run info, run list or comparison. Its fixture and oracle do",
  "not see the removal.")
rc_census <- paste(
  "The unit names a retired control, so census.csv already holds it under retired_control (%s). The change",
  "of %s is that control's removal, which that decision covers; the unit's other subjects are as before.")

shape_reason <- paste(
  "Plain ledgr_experiment() call (no retired control). The unit prints or formats results and was read line",
  "by line: each assertion matches a named line or value, compares two prints, or checks a run status. None",
  "counts the lines of an experiment, run-info or run-list print, none indexes them by position from the top,",
  "and none names Mode/Execution Mode/execution_mode. print.ledgr_experiment loses only its 'Mode:' line",
  "(R/experiment.R:697), print.ledgr_run_info its 'Execution Mode' line (R/run-store.R:1057) and the run",
  "list/comparison their execution_mode column (LR-12).")
hash_fp <- paste(
  "Pins indicator fingerprints and feature-set hashes. ledgr_feature_set_hash() hashes the sorted indicator",
  "fingerprints only (R/precompute-features.R:628-637); neither config identity nor ledgr_feature_engine_version()",
  "enters them, so LR-12's config change and A H1's engine digest leave the pins true (R219 keeps the indicator",
  "pins for the same reason). The ledgr_experiment() call passes no retired control.")
formals_reason <- paste(
  "Reads formals(ledgr_experiment) for one other argument (membership or one default). Removing the retired",
  "execution_mode formal keeps each assertion true and the detector still fails if the named argument returns.")
docall_reason <- paste(
  "Calls ledgr_experiment through do.call() with an argument list built in the unit or its helper; the list",
  "holds no retired key (census3286.R's retired_control pattern finds none). Rule RC applies.")
string_reason <- paste(
  "Names ledgr_experiment only in a string: a test title, the kept class name 'ledgr_experiment', documentation",
  "text, or (qlcal) the source of a fresh-process script that builds an experiment without a retired key. The",
  "name and class are kept (plan: change, not delete), so the strings stay true.")

D <- list()
add <- function(file, test_re, decision, row_id, reason) D[[length(D) + 1L]] <<- list(file = file, re = test_re, decision = decision, row_id = row_id, reason = reason)

# --- the review's three named blocks ---------------------------------------
add("test-execution-spec.R", "^\\[LTB-0015\\]", "no_change", "", paste(
  "Captures ledgr_execution_spec and ledgr_execute_fold and mocks both with pass-through counters; expects 2 and 2",
  "(one run, one sweep candidate). After the switch both stay on that path: ledgr_execution_spec is 'change' (A H6",
  "drops unread fields, A H8 one compiled-plan check), ledgr_execute_fold is 'unchanged' and is the 3-line wrapper",
  "whose ledgr_fold_envelope binding the lean envelope replaces underneath; their production callers",
  "ledgr_run_fold_impl (R/backtest-runner.R:794, :847) and ledgr_sweep_candidate_execution (R/sweep.R:1723,",
  "ledgr_execute_fold at :1827) keep their bodies apart from retired controls; the LDG-3285 baseline marks all four",
  "reached in production after the switch. The mocks pass through, so the dropped fields do not matter. A mock",
  "that fired zero times would fail the block, not pass it. Probe probes_round2/ltb0015_probe.R: on the pin both",
  "count 2, an off-path control counts 0, and the static conditions hold. The post-switch count is a Cut 28 gate",
  "the block itself runs."))
add("test-accounting-core-consolidation.R", "^\\[LTB-0021\\]", "no_change", "", paste(
  "Compares ledgr_run_fills() (the chunked reader, R/backtest-fills.R:157, which calls",
  "ledgr_accounting_fills_from_replay per fetch block) with one whole call of ledgr_accounting_fills_from_replay on",
  "50002 hand-written ledger rows. The fee-split amendment changes that function for both sides alike (it calls",
  "ledgr_fill_leg_fees()), so chunked == whole stays the oracle and a chunk-boundary defect still breaks it. The",
  "fixture has fee = 0, so this block does not witness the split; the new fee-split block R227 does. Fixture and",
  "oracle unchanged."))
add("test-setwise-scale-repairs.R", "^\\[LTB-0485\\]", "no_change", "", paste(
  "Counts occurrences of 'ledgr_run_store_equity_stats' in body(ledgr_run_store_fetch) (expects 1). The function",
  "changes only by losing the execution_mode field (R/run-store.R:116, :136, :195, :231; LR-12); the one",
  "equity-stats call is elsewhere in the body and stays, and ledgr_run_store_equity_stats is 'unchanged'. The",
  "oracle stays 1 and a second grouping call would still make it 2. Cut 28 implementer check: the edit must not",
  "move that call."))
# --- other subjects read one by one ----------------------------------------
add("test-api-exports.R", "^exported API surface is locked$", "covered", "R197", paste(
  "R197 holds the block's retired-validator edit. The new strings (ledgr_execution_spec, ledgr_output_handler,",
  "ledgr_output_sink_duckdb absent from exports; ledgr_run_prepare_engine and ledgr_execution_spec in",
  "internal_boundaries) name kept functions (plan: change), so they stay true."))
add("test-availability-economics.R", "^prepared valuation and linear event growth", "covered", "R010", paste(
  "R010 replaces the handler-capacity mock of ledgr_output_handler with the seam observation of the fold's fill",
  "record; the captured ledgr:::ledgr_output_handler goes with it."))
add("test-corporate-action-recovery.R", "^\\[LTB-0055\\]", "covered", "R020", paste(
  "R020 rebuilds the handler observation (S1 wrapping mock of append_event_rows). The no-rollback assertion",
  "deparses ledgr_output_handler; the RC edit removes the db_live branch and adds no transaction machinery, so",
  "that half stays true."))
add("test-diagnostic-decoder.R", "^\\[LTB-0554\\]", "covered", "R024", paste(
  "R024 remaps the R/ file census to the post-switch file list (the three file-name strings found here). The",
  "memory-writer check mocks the unchanged ledgr_diagnostic_implicit_columns to stop if called; B H5 sizes the",
  "publish writer's chunk and drops buffers on release, it adds no implicit buffer, so the negative control stays."))
add("test-history-substrate.R", "^\\[LTB-0293\\]", "covered", "R047", "R047 rebuilds the block (one fold reader built in E); its readLines of R/backtest-runner.R and R/sweep.R are part of that rebuild.")
add("test-history-substrate.R", "^\\[LTB-0332\\]", "covered", "R213", paste(
  "R213 holds the block. The string ledgr_sweep_candidate_execution names a kept function whose removed-token",
  "checks stay true: the RC edit only removes code."))
add("test-schema-current.R", "^\\[LTB-0258\\]", "covered", "R103", "R103 regenerates the schema catalogue for the successor of schema 125; the R/db-schema-current.R string and the ledgr_current_schema_definition() call are that oracle.")
add("test-typed-accounting-boundary.R", "^\\[LTB-0550\\]", "covered", "R128", "R128 holds the block (schema pin, debug witnesses, boundary census re-derived after Cut 28); the fill-payload and handler names are entries of that census.")
add("test-ledger-writer.R", "^\\[LTB-0518\\]", "covered", "R066", "R066 re-freezes the handler and sink method sets against the switched handler; source_of(ledgr_output_sink_duckdb) is that ownership check.")
add("test-ledger-writer.R", "^\\[LTB-0135\\]", "covered", "R052", paste(
  "R052 holds the block. Its direct ledgr_fill_event_payload call builds the expected rows; LR-18 moves only the",
  "payload's input checks to debug, the rows are unchanged."))
add("test-ledger-writer.R", "^\\[LTB-0188\\]", "no_change", "", paste(
  "Deparses ledgr_output_handler and ledgr_output_sink_memory and pins 'pending_fills <<- block',",
  "'pending_legs <<- legs' and the event-buffer setv call. Those are the staging path (R/output-handler.R:521,",
  ":235), which the lean terminal transfer keeps calling (R159: flush_pulse_events stays); the RC edit removes the",
  "write_fill_live branch (:545-557). The sink is 'unchanged'. Pins and the capacity bound stay true. Cut 28",
  "implementer check: the edit leaves the staging statements."))
add("test-strategy-schedule.R", "^\\[LTB-0504\\]", "covered", "R112", paste(
  "R112 retargets the stage scan. The runner and sweep scans count ledgr_compile_strategy_schedule once in",
  "ledgr_run_fold_impl (R/backtest-runner.R:702, after the NULL-substrate branch at :621-662 that A H4 removes) and",
  "once in ledgr_sweep_candidate_execution (RC edit only); both counts stay 1. Cut 28 implementer check."))
add("test-strategy-schedule.R", "^\\[LTB-0508\\]", "no_change", "", paste(
  "Counts ledgr_compile_strategy_schedule in body(ledgr_sweep_candidate_execution) (expects 1). The RC edit",
  "removes checkpoint_every/telemetry_stride/event_mode arguments (R/sweep.R:1734-1755) and leaves the compile",
  "call, so the count stays 1."))
add("test-strict-ttr-cleanup.R", "^\\[LTB-0276\\]", "covered", "R219", paste(
  "R219 holds the digest. The block also matches 'ledgr_history_precompute_payload' and 'feature_engine_version'",
  "in body(ledgr_sweep_impl); the RC edit touches only execution_mode (R/sweep.R:427), so both matches stay. Its",
  "ledgr_run_fold_impl match was decided in census_dispositions.csv."))
add("test-proof-baseline-trims.R", "^\\[LTB-0393\\]", "no_change", "", paste(
  "Captures ledgr_sweep_candidate_execution and mocks it for ledgr_pulse_snapshot (R/pulse-snapshot.R:413,",
  "'unchanged'); pins the 'rm(payload)' / gc statement in body(ledgr_sweep_impl) (R/sweep.R:294-296). The RC",
  "edits do not touch either: the candidate function keeps its name and caller, and ledgr_sweep_impl loses only",
  "execution_mode at :427. A mock that did not fire leaves seen$inspect_* NULL and fails the block."))
add("test-run-continuity.R", "^\\[LTB-0555\\]", "no_change", "", paste(
  "Wraps ledgr_output_handler to count handler$seed_event_boundary: called once by ledgr_run_fold_impl",
  "(R/backtest-runner.R:557), which stays the runner after the switch; the wrapper passes through. The schema",
  "assertion (no strategy_state table) is unaffected by LR-12, which removes columns. A wrapper that did not fire",
  "fails expect_identical(seeded$n, 1L)."))
add("test-runner.R", "^\\[LTB-0007\\]", "covered", "R212", paste(
  "R212 adds the prepared substrate. The block mocks ledgr_finalize_fold_telemetry: called by ledgr_run_fold_impl",
  "(R/backtest-runner.R:850-891) and run-finalize.R, both kept; the function stays in fold-engine.R with an RC",
  "edit, so the injected post-fold failure still fires."))
add("test-output-handler-sinks.R", "^\\[LTB-0520\\]", "no_change", "", paste(
  "Rebinds ledgr_output_handler in the namespace (helpers covered by R070) to capture memory-sink surfaces in a",
  "sequential sweep. ledgr_sweep_candidate_execution still builds its handler through",
  "ledgr_output_handler(ledgr_output_sink_memory(...)) (R/sweep.R:1656). If the observer did not fire, native[[id]]",
  "is NULL and nrow() comparisons fail; the block cannot pass vacuously."))
add("test-availability-state.R", "^retired valuation entry points remain unavailable$", "no_change", "", "Asserts 'valuation_state' is not a formal of ledgr_execution_spec. A H6 removes unread fields; it adds none, so the assertion stays true and still fails if the field returns.")
add("test-availability-fold-witnesses.R", "^availability_v201_run_scenarios$", "no_change", "", "Reaches ledgr_fold_diagnostic_writer and ledgr_experiment only through availability_v201_run_case, whose decision is in census_dispositions.csv (tracer still overrides chunk_rows).")
add("test-config-object.R", "^ledgr_config is a validated internal S3 object$", "no_change", "", "Builds a config without a retired control; asserts the class and that print shows 'ledgr_config' and 'Timing Model:'. The RC edit leaves both.")
add("test-execution-spec.R", "^execution specs are serializable worker payloads$", "no_change", "", "Its spec comes from ledgr_test_execution_spec (row R182, A H6 field drops); the new hit is the kept class string 'ledgr_execution_spec'.")
add("test-fill-model.R", "^execution epochs stay doubles", "no_change", "", "Calls ledgr_fill_event_payload and the memory handler directly and asserts the epoch types of the block and the published row. LR-18 moves only the payload's input checks to debug; the types are unchanged.")
add("test-sweep.R", "^memory output handler (preserves full event columns|stores typed events)", "no_change", "", "Builds payload blocks with ledgr_fill_event_payload and publishes them through the memory handler; asserts the published columns. LR-18 moves only the payload's input checks to debug.")
add("test-availability-execution-timing.R", "^timing version enters active identity", "no_change", "", "Builds ledgr_walk_forward_base_config(exp, meta) and compares hashes with a copy that drops the timing field (relative). The RC edit removes retired fields from both sides alike.")
add("test-terminal-policy-identity.R", "^\\[LTB-0159\\]", "no_change", "", "Reads availability$valuation_policy from ledgr_walk_forward_base_config(); prints a valuation policy. The RC edit leaves both.")
add("test-terminal-policy-identity.R", "^\\[LTB-0158\\]", "no_change", "", formals_reason)
add("test-corporate-action-policy.R", "^\\[LTB-0032\\]", "covered", "R019", paste("R019 holds the block.", formals_reason))
add("test-current-only-records.R", "^\\[LTB-0265\\]", "no_change", "", formals_reason)
add("test-feature-retention-removal.R", "^deleted feature-retention surfaces cannot return$", "no_change", "", formals_reason)
add("test-fingerprint-stability.R", "^feature-factory sweep identity remains stable$", "no_change", "", hash_fp)
add("test-indicator-history.R", "^\\[LTB-0309\\]", "no_change", "", hash_fp)
add("test-pulse-seed-v2.R", "^seeded configuration identity changes by the rule field only$", "covered", "R080", "R080 re-records the config-hash goldens and run ids that LR-12 changes.")
add("test-availability-parity.R", "^\\[LTB-0064\\]", "covered", "R012", "R012 removes 'Execution Mode:' from the expected print labels.")
add("test-context-frame-retirement.R", "^\\[LTB-0546\\]", "covered", "R017", paste("R017 holds the block.", shape_reason))
add("test-sweep-retention.R", "^completed retention exposes long and wide return series$", "covered", "R124", paste("R124 holds the block.", shape_reason))
add("test-history-policy-disclosure.R", "^\\[LTB-0406\\]", "no_change", "", paste(
  "Indexes the experiment print relative to the 'Price basis:' line (+1:2 = Valuation, History); the removed",
  "'Mode:' line comes before 'Clock:' and 'Price basis:' (R/experiment.R:697-699), so the relative position holds.",
  shape_reason))
add("test-selection-visibility.R", "^\\[LTB-0178\\]", "no_change", "", paste(
  "Prints a run list and a comparison and asserts the count lines and the full-table footer. LR-12 drops the",
  "execution_mode column from both curated views; the footer still prints because the identity and telemetry",
  "columns remain on the tibble.", shape_reason))
add("test-indicator-dispatch.R", "^(\\[LTB-0321\\]|cut23_configs$)", "no_change", "", docall_reason)
add("test-corporate-action-refused-facts.R", "^refused_fact_experiment$", "no_change", "", docall_reason)
add("test-indicator-evidence.R", "^\\[LTB-0567\\]", "no_change", "", paste(docall_reason, shape_reason))
add("test-documentation-contracts.R", "^v0.2.0 workflow teaching includes the survivorship journey$", "no_change", "", paste(
  "Reads R/run-store.R among the workflow sources and matches documentation text; no matched text names a",
  "retired control (the unit has no retired_control hit), and the RC edit only removes execution_mode text.",
  string_reason))
# --- test-ws4a-carrier.R: rowed blocks, scan constants and their helpers ----
ws4a <- function(re, row, why) add("test-ws4a-carrier.R", re, "covered", row, why)
ws4a("^\\[WS4a compiled overflow\\]", "R166", "R166 drops the counted() handler mock with the compiled-arm count; ledgr:::ledgr_output_handler is captured only for that mock.")
ws4a("^\\[WS4a D1 publication\\]", "R158", "R158 re-derives the closure list and exceptions on LDG-3290's terminal code; write_fill_live leaves with LR-12. The allowance lists are permissive (setdiff): statements the RC and LR-18 edits remove cannot add hits.")
ws4a("^(ws4a_d1_pub_allowed|ws4a_d1_pub_loops|ws4a_d1_pub_hits)$", "R158", "Scan constant/helper of D1 publication; R158 re-derives its entries on the switched code; the sink$write_fill_live entries leave with LR-12.")
ws4a("^(ws4a_pub_fns|ws4a_pub_closures|ws4a_publication)$", "R158 R159", "Shared closure list of D1 publication and D3 3167; R158 and R159 drop sink$write_fill_live (LR-12) and keep the handler closures the terminal transfer calls.")
ws4a("^\\[WS4a D3 3167\\]", "R159", "R159 retargets P4 and keeps the handler census entries; sink$write_fill_live leaves with LR-12.")
ws4a("^ws4a_d3_3167$", "R159", "Census constant of D3 3167; its handler and sink entries are on the staging path the terminal transfer keeps (R159).")
ws4a("^\\[WS4a D10\\]", "R171", "R171 retargets the static ownership census to the lean stages and sinks; the storage allowances are permissive (setdiff), so the RC edit of the handler and the DuckDB sink cannot add hits.")
ws4a("^(ws4a_d10_examined|ws4a_d10_storage)$", "R171", "Scan constant of D10; R171 retargets it; the handler and sink entries name kept functions.")
ws4a("^\\[WS4a D3\\] the lot kernel", "R131", "R131 drops the deleted names, re-checks the changed region functions (run, sweep, handler) on their final bodies and keeps the compiled wrappers (decision 10). ledgr_carrier_settlement_install (LR-18 debug check) gains no name-keyed lookup.")
ws4a("^(ws4a_d3_whole|ws4a_d3_region|ws4a_d3_hits)$", "R131", "Scan constant/helper of D3; R131 holds its edit (deleted names out, kernel names in, changed region bodies re-checked).")
ws4a("^\\[WS4a D17 F4.35\\]", "R215", "R215 holds the block and its shared constant.")
ws4a("^\\[WS4a D8\\] no fill-intent", "R151", "R151 rebuilds D8 on the seams and retargets its static region to the lean stages; the kept handler, sinks and payload stay in it.")
ws4a("^ws4a_d8_regions$", "R151", "Scan constant of D8; R151 retargets it (deleted stages out); ledgr_write_fill_events leaves with LR-12.")
ws4a("^(ws4a_d6_routed|ws4a_d6_hits)$", "R160", "Scan constant/helper of D6; all its entries name deleted stage functions, which R160 retargets.")
ws4a("^\\[WS4a D22\\]", "R153", "R153 holds the block; ledgr_fill_event_payload is called through the fill fixture, which LR-18 leaves unchanged in its output.")
ws4a("^\\[WS4a V-book F4.12\\]", "R137", "R137 keeps the compiled-unpack assertion (decision 10, keep_inert).")
add("test-ws4a-carrier.R", "^\\[WS4a D9\\]", "new_row", "R231", "Source scan of the publication functions for per-fill and per-leg lists. Still true and detecting after the switch (all five examined functions kept; the RC and LR-18 edits only remove statements), but the switch moves publication into the terminal transfer, which the examined set does not reach. R231.")
add("test-ws4a-carrier.R", "^\\[WS4a D11\\]", "new_row", "R232", "Requires every named source in ws4a_d11_sources to be a write in its function (exact). ledgr_carrier_settlement_install became 'change' after R133 was written (LR-18, supplement review F4): its shape check goes to debug and R133 calls those entries unchanged. R232.")
add("test-ws4a-carrier.R", "^(ws4a_d11_sources|ws4a_d11_hits)$", "new_row", "R232", "Scan constant/helper of D11; its three settlement_install entries are R232's subject.")
add("test-ws4a-carrier.R", "^\\[WS4a D2\\]", "new_row", "R233", "D2's static half scans ws4a_d2_examined, which holds three kept functions beside the deleted stages: ledgr_output_handler, ledgr_output_sink_memory and ledgr_columnar_diagnostic_writer (changed by B H5). R170 retargets the scan to loop.R/marks.R/facts.R and does not say the kept members stay. R233.")
add("test-ws4a-carrier.R", "^ws4a_d2_examined$", "new_row", "R233", "Scan constant of D2; R233 keeps its kept members.")

match_d <- function(file, test) {
  k <- which(vapply(D, function(x) x$file == file && grepl(x$re, test), logical(1)))
  if (length(k)) D[[k[[1L]]]] else NULL
}
out <- do.call(rbind, lapply(seq_len(nrow(u)), function(j) {
  p <- pr[pr$file == u$file[j] & pr$test == u$test[j] & pr$kind == u$kind[j] & pr$status == "new", ]
  subs <- paste(sort(unique(p$subject)), collapse = ", ")
  m <- match_d(u$file[j], u$test[j])
  st <- if (nzchar(u$census_status[j])) u$census_status[j] else "round 2 only"
  rows <- u$row_id[j]
  if (!is.null(m)) {
    dec <- m$decision; rid <- m$row_id; why <- m$reason
  } else if (u$triage[j] %in% c("rc_rule_plain_use", "rc_rule_plain_use_helper")) {
    dec <- "no_change"; rid <- rows; why <- sprintf(rule_rc, subs)
  } else if (u$triage[j] == "rc_family_in_census") {
    dec <- if (nzchar(rows)) "covered" else "no_change"; rid <- rows
    why <- sprintf(rc_census, if (nzchar(rows)) paste("row", rows) else paste("disposition", u$disposition[j]), subs)
  } else if (u$triage[j] == "read" && all(p$subject == "ledgr_experiment")) {
    sp <- unique(p$spelling[p$how == "direct"])
    shape <- any(p$unit_shape == "TRUE")
    why <- paste(c(
      if (any(sp %in% c("call", "ns_call")) || any(p$how == "inherited")) if (shape) shape_reason else sprintf(rule_rc, subs),
      if (any(sp %in% c("string", "mock_string"))) string_reason,
      if (any(sp == "arg_name")) "ledgr_experiment is a list name for its help topic's article links; the help page and topic stay."
    ), collapse = " ")
    if (!nzchar(why)) stop("no reason composed for ", u$test[j])
    dec <- "no_change"; rid <- rows
  } else {
    stop("no decision for ", u$file[j], " :: ", u$test[j], " (", u$triage[j], ": ", subs, ")")
  }
  data.frame(file = u$file[j], test = u$test[j], kind = u$kind[j], status = st, decision = dec, row_id = rid,
    reason = paste0("[", subs, "] ", why), stringsAsFactors = FALSE)
}))
unused <- vapply(D, function(x) !any(out$file == x$file & grepl(x$re, out$test)), logical(1))
if (any(unused)) stop("decisions matching no new unit: ", paste(vapply(D[unused], `[[`, "", "re"), collapse = "; "))
utils::write.csv(out, file.path(nd, "census_round1_dispositions.csv"), row.names = FALSE)
print(table(out$decision, out$kind))
cat("units decided:", nrow(out), "\n")

# --- new rows ----------------------------------------------------------------
cols <- names(utils::read.csv(file.path(nd, "new_rows.csv"), nrows = 1L, check.names = FALSE))
row <- function(...) { x <- list(...); stopifnot(setequal(names(x), cols)); as.data.frame(x[cols], stringsAsFactors = FALSE) }
rows <- rbind(
  row(row_id = "R231", file = "test-ws4a-carrier.R",
    test = "[WS4a D9] publication stages no per-fill or per-leg list; the routed metadata is retained",
    claim = "WS4a D9",
    asserts = paste("Static scan of ledgr_output_handler, ledgr_output_sink_memory, ledgr_output_sink_duckdb,",
      "ledgr_fill_event_payload and ledgr_fill_leg_block for list staging (vector('list') allocations, list-entry",
      "writes, columns recovered from entries, lists built by iteration) beyond four allowed statements; typed",
      "accounting columns are atomic; twelve injected list builders are caught and two field-name loops pass."),
    depends_on = paste("ws4a_sources (R192); the publication path. Before the switch the old P4 published through",
      "handler$write_fill_events every pulse; after it the terminal transfer publishes: the envelope closure",
      "ledgr_fold_envelope_plain/loop_publish and ledgr_facts_emit (name map lines 21 and 66; LR-20)."),
    in_seed = "no", probe_status = "n/a (supplement)", handling = "b",
    target_or_authority = paste("LR-20 and D3-A R7/R9 (blocks are terminal transfer units; R161), as R158 extends",
      "D1 publication to the terminal transfer. The examined set keeps its five kept functions and gains",
      "ledgr_facts_emit and the loop_publish closure (taken from the envelope's body as ws4a_publication takes",
      "handler closures). ws4a_d9_allowed is re-derived on LDG-3290's terminal code by R158's rule: each kept",
      "exception stays per batch of at most 'bound' rows, never per fill, and any new one goes to the maintainer.",
      "The zero-hit oracle, the atomic-columns check and the fourteen injections stay. Cut 28 gate: the transfer",
      "is in R/ only after the switch."),
    justification = paste("Unchanged, D9 stays true and detecting on its five functions (all kept; the RC and LR-18",
      "edits only remove statements, and the allowances are setdiff-permissive). But the switch moves publication",
      "into the terminal transfer, which the block's claim names and its examined set does not reach: a per-fill",
      "list built there would pass. probes_round2/ws4a_rows_probe.txt: on the candidate (dev/lean_core) the scan",
      "finds 8 batch-level hits in the two transfer functions (the allow-list to re-derive) and catches the",
      "injected per-fill list."),
    question = paste("Maintainer: extend D9 to the terminal transfer as proposed (approving its 8 batch-level",
      "exceptions or asking for code changes), or keep D9 on its five functions and record that its claim no",
      "longer covers publication."),
    before_block = paste("examined <- c(\"ledgr_output_handler\", \"ledgr_output_sink_memory\",",
      "\"ledgr_output_sink_duckdb\", \"ledgr_fill_event_payload\", \"ledgr_fill_leg_block\")"),
    after_block = paste("examined <- c(<the same five>, \"ledgr_facts_emit\", \"ledgr_fold_envelope_plain/loop_publish\")",
      "(the closure extracted from the envelope body); ws4a_d9_allowed gains the approved batch-level exceptions"),
    replacement_detector = "D9's list-staging scan over the five functions and the terminal transfer",
    registered_witness = paste("'staged <- lapply(seq_along(rows), function(k) list(qty = qty[[k]], fee = fee[[k]]))'",
      "injected into ledgr_facts_emit is caught (shown on the candidate's lean_facts_emit); the existing",
      "injections unchanged"),
    demonstration = "CUT 28 GATE (witness shown on the candidate: probes_round2/ws4a_rows_probe.txt)"),
  row(row_id = "R232", file = "test-ws4a-carrier.R",
    test = "[WS4a D11] P4 and replay read positions from the lot-derived net; <constant> ws4a_d11_sources",
    claim = "WS4a D11",
    asserts = paste("Every positions write in the examined functions reads net_by_inst or is a named source in",
      "ws4a_d11_sources; every named source is still a write in its function (exact); three injected P4 writes",
      "are caught."),
    depends_on = paste("ledgr_carrier_settlement_install: plan 'change' since supplement review F4 (LR-18: its",
      "settlement-adapter shape check runs in debug only; call_placements.csv). Its three named sources",
      "'positions <- value$positions', 'positions <- as.numeric(positions)' and 'fold_state$positions <- positions'",
      "(R/fold-engine.R:230, :237, :249). The lean settle closure calls it in production (dev/lean_core/loop.R:543)."),
    in_seed = "no", probe_status = "n/a (supplement)", handling = "b",
    target_or_authority = paste("LR-18 and pulse plumbing Section 4 (settlement). Re-derive the three",
      "settlement_install entries on the switched function, by the rule R133 applies to the rejection source: an",
      "entry whose statement leaves with the debug-only check leaves the list with that reason; an entry that stays",
      "stays; a new positions write that does not read net_by_inst goes to the maintainer. The predicate, the",
      "exactness check, the net_by_inst check and R133's three P4 injections stay; one injection into the changed",
      "function is added. Complements R133, which calls these entries unchanged. Cut 28 gate: the debug placement",
      "exists only after LDG-3290 (switch_check.R checks the placement)."),
    justification = paste("R133 was written before F4 made settlement_install 'change'. The block fails if a named",
      "source is no longer a write, so the edit needs its stated reason. probes_round2/ws4a_rows_probe.txt: wrapping",
      "the shape check in a debug branch keeps all three sources and a clean predicate; dropping the as.numeric()",
      "coercion breaks the exactness check; the added witness is caught today."),
    question = "",
    before_block = paste("ws4a_d11_sources: ledgr_carrier_settlement_install = \"positions <- value$positions\",",
      "\"positions <- as.numeric(positions)\", \"fold_state$positions <- positions\""),
    after_block = paste("the same three entries, minus any statement LDG-3290 moves into the debug-only shape check",
      "(each removal named with LR-18); plus testthat::expect_gt(length(ws4a_d11_hits(list(",
      "ledgr_carrier_settlement_install = ws4a_inject(fns$ledgr_carrier_settlement_install,",
      "\"fold_state$positions <- planned\")))), 0L)"),
    replacement_detector = "D11's exact position-source census over p4_apply, replay, disposition posting and the switched settlement install",
    registered_witness = "'fold_state$positions <- planned' injected into ledgr_carrier_settlement_install is caught",
    demonstration = "DEMONSTRATED on today's R/ for the predicate and witness (probes_round2/ws4a_rows_probe.txt); the switched entries are a CUT 28 GATE"),
  row(row_id = "R233", file = "test-ws4a-carrier.R",
    test = "[WS4a D2] the pulse staging is typed, drained whole and never retained across pulses; <constant> ws4a_d2_examined",
    claim = "WS4a D2",
    asserts = paste("Static half: every examined function exists and has no list-append staging; four injections",
      "are caught. (The runtime half is R170's.)"),
    depends_on = paste("ws4a_d2_examined: the five deleted stages, ledgr_fold_envelope (replaced) and six deleted",
      "staging and diagnostic functions, beside three kept ones: ledgr_output_handler (RC edit),",
      "ledgr_output_sink_memory (unchanged) and ledgr_columnar_diagnostic_writer (change: holistic B H5)."),
    in_seed = "no", probe_status = "n/a (supplement)", handling = "b",
    target_or_authority = paste("R170 (D3-A amended R10, LR-20, LR-17) retargets the scan to loop.R/marks.R/facts.R.",
      "This row fixes the kept members: ledgr_output_handler, ledgr_output_sink_memory and",
      "ledgr_columnar_diagnostic_writer stay in the examined set and are scanned on their switched bodies (B H5's",
      "writer included); the deleted names leave; the lean functions join per R170. The predicate and the 'all",
      "examined exist' check stay; the four injections follow R170's retarget, and one injection",
      "into a kept member is added. Cut 28 gate."),
    justification = paste("A retarget to the lean files alone would drop three functions the switch keeps, which",
      "narrows the detector; B H5 edits the columnar writer, so its scan must run on the switched body.",
      "probes_round2/ws4a_rows_probe.txt: the predicate is clean on the three kept members today and the added",
      "injection is caught in the writer and in the handler."),
    question = "Maintainer: confirm R170's retarget keeps the three kept members (this row's reading).",
    before_block = "ws4a_d2_examined <- c(paste0(\"ledgr_fold_stage_\", ...), \"ledgr_fold_envelope\", ..., \"ledgr_columnar_diagnostic_writer\", \"ledgr_output_handler\", \"ledgr_output_sink_memory\")",
    after_block = paste("ws4a_d2_examined <- c(<R170's lean functions>, \"ledgr_columnar_diagnostic_writer\",",
      "\"ledgr_output_handler\", \"ledgr_output_sink_memory\"); plus",
      "testthat::expect_true(hit(\"ledgr_columnar_diagnostic_writer\", \"pending <- c(pending, list(rows))\"))"),
    replacement_detector = "D2's list-append scan over the lean staging code and the three kept members",
    registered_witness = "'pending <- c(pending, list(rows))' injected into ledgr_columnar_diagnostic_writer is caught",
    demonstration = "DEMONSTRATED on today's R/ for the kept members (probes_round2/ws4a_rows_probe.txt); the switched writer body is a CUT 28 GATE")
)
utils::write.csv(rows, file.path(nd, "new_rows_round2.csv"), row.names = FALSE)
cat("new rows:", paste(rows$row_id, collapse = " "), "\n")
