# LDG-3285: writes refusal_dispositions.csv, one row per refusal or assertion
# site the switch touches (sites_needing_disposition.csv). Rules by the plan
# of the site's function first, then site-by-site decisions; every row
# names its boundary (external input, internal hand-off, economic rule),
# its disposition, its authority and its witness. refusal_census.R checks the
# result is complete.
#   Rscript write_dispositions.R --evidence=<ldg3285 dir>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
ev <- arg("evidence")
x <- utils::read.csv(file.path(ev, "census", "sites_needing_disposition.csv"), stringsAsFactors = FALSE)
d <- data.frame(site_id = x$site_id, disposition = "", boundary = "", authority = "", witness = "", stringsAsFactors = FALSE)
set <- function(ids, disposition, boundary, authority, witness = "existing tests of the function") {
  i <- match(ids, d$site_id)
  if (anyNA(i)) stop("unknown site: ", paste(ids[is.na(i)], collapse = ", "))
  d$disposition[i] <<- disposition; d$boundary[i] <<- boundary; d$authority[i] <<- authority; d$witness[i] <<- witness
}
by_plan <- function(p) x$site_id[x$plan == p]

# Functions that change elsewhere: their refusals stay unless named below.
set(by_plan("change"), "production_unchanged", "as before", "the function changes for its plan (switch_list.csv); this refusal is not touched")
set(c("R/backtest-config.R::ledgr_config#6", "R/backtest-config.R::ledgr_config#7", "R/backtest-config.R::ledgr_config#10",
      "R/backtest-config.R::ledgr_config#11", "R/experiment.R::ledgr_experiment#5", "R/experiment.R::ledgr_experiment#6",
      "R/run-prepare.R::ledgr_run_prepare_engine#1"), "retired", "external",
    "LR-12 (execution_mode retired); Cut 28 decision 7: the retired control key is refused instead (LDG-3289)",
    "the new retired-key refusal's witness (LDG-3289, inventory rows of LDG-3286)")
set(c("R/backtest-config.R::ledgr_config#8", "R/backtest-config.R::ledgr_config#12", "R/backtest-runner.R::ledgr_run_fold_impl#1"),
    "retired", "external", "LR-20 (checkpoint_every retired); Cut 28 decision 7: the retired control key is refused instead",
    "the new retired-key refusal's witness (LDG-3289)")
set("R/compiled-spot-fifo.R::ledgr_require_compiled_spot_fifo_dispatch#1", "retired", "internal",
    "LR-12 drops the buffered-mode precondition (inventory row R031)", "LTB-0517 keeps the DuckDB refusal (#2)")

# Deleted functions.
set("R/fold-carrier.R::ledgr_carrier_packet#1", "retired", "internal", "LR-13 (carrier group assertions); the P1 packet is deleted with the old fold")
set("R/fold-carrier.R::ledgr_plan_resolve#1", "debug_only", "internal",
    "seed v2 4.4 ('the output-shape assertion stays as a debug check on the merged resolve')", "cut18 cost cases (O4)")
set(c("R/fold-carrier.R::ledgr_fold_diagnostic_segment#1", "R/fold-carrier.R::ledgr_fold_staging_add_residual#1"), "retired", "internal",
    "LR-17 (diagnostic segment and staging assertions); their subject, the old staging, is deleted (LR-28)")
set("R/fold-carrier.R::ledgr_fold_staging_write#1", "retired", "internal", "LR-28 (staging capacity refusal retired)")
set("R/fold-carrier.R::ledgr_fold_equity_append#1", "retired", "internal",
    "LR-30 (approved by the maintainer 2026-11-28): one equity row per pulse against a capacity of one row per pulse, in both cores",
    "none needed: unreachable by construction (lean loop.R P1, the one n_eq increment)")
set(c("R/fold-engine.R::ledgr_fold_stage_decide#1", "R/fold-engine.R::ledgr_fold_stage_decide#2", "R/fold-engine.R::ledgr_fold_stage_decide#3"),
    "production_retained_elsewhere", "external", "the strategy return check at the callback boundary (pulse plumbing R1: external entry checked); lean P2 raises the same conditions",
    "existing strategy-result tests through ledgr_run and ledgr_sweep")
set("R/fold-engine.R::ledgr_fold_stage_apply#1", "production_retained_elsewhere", "economic", "LR-26 and R3: the lot and fill-delta refusals at P4, lean_lot_fill_checked and lean_fill_deltas_finite",
    "ovf_* gate workloads; [WS4a overflow refusal]")
set("R/fold-engine.R::ledgr_fold_stage_commit#1", "production_retained_elsewhere", "economic", "LR-14 (contract): the affordability reconciliation stop in lean P5",
    "the reconciliation stop on every gate run; helper-stage-l-optimization-oracles")
set(c("R/fold-phase-contract.R::ledgr_fold_state_validate#1", "R/fold-phase-contract.R::ledgr_fold_stop_result#1"), "retired", "internal",
    "LR-17 (internally assembled state and stop assertions); the locked fold state and the old stop result are deleted")
set("R/history-substrate.R::ledgr_history_substrate_bar_packet#1", "production_retained_elsewhere", "external",
    "holistic A H5: the bar-packet arm goes; dynamic-history request validation stays at its entry and the fold reader refuses pulses outside the axis (ledgr_history_substrate_fold_reader#1)",
    "test-history-frame.R, test-history-integration.R (ledgr_history_outside_axis)")
set(by_plan("delete")[grepl("ledgr_write_fill_events#", by_plan("delete"))], "retired", "external",
    "pulse plumbing Section 7 ('Delete live dispatch/writer paths'); LR-12; LR-18 forbids deleting ledgr_invalid_fill_intent by class name, so other producers of that class keep their witnesses",
    "the writer's tests are remapped to the durable path (inventory rows R023, R049, R059-R062)")
set("R/run-prepare.R::ledgr_run_prepare_telemetry_stride#1", "retired", "external", "LR-27 (telemetry_stride retired); the retired key is refused instead",
    "the retired-key refusal's witness (LDG-3289)")

# Kept as debug checks.
set("R/lot-accounting.R::ledgr_lot_input#1", "debug_only", "internal",
    "addendum 1 rule 8: the package's input check is the debug branch of the merged input boundary; lean_invalid_input keeps the production refusal",
    "FIFO input-refusal corpus (O3)")
set(c("R/risk-model.R::ledgr_validate_post_risk_quantities#1", "R/risk-model.R::ledgr_validate_post_risk_quantities#2"), "debug_only", "internal",
    "LR-16 (post-risk quantity rechecks debug-only)", "test-availability-economics.R direct refusal check (seed v2 N7)")

# Merges: the owner keeps its refusals; the fast path is in front.
set(by_plan("merge_owner"), "production_moved_verbatim", "external",
    "seed v2 rule 3 / addendum 1: the owner keeps its refusal code; the fast path is its first branch", "cut18 witness cases (O4) or the verbatim diff (O5)")
set("R/fold-carrier.R::ledgr_carrier_execution_view#1", "debug_only", "internal",
    "addendum 1 rule 7 and the interface P3 placement ('key and group checks debug-only')", "R146's direct test, run with suite debug on")
set("R/fold-carrier.R::ledgr_carrier_execution_view#2", "production_moved_verbatim", "internal",
    "addendum 1 rule 7 and the interface P3 placement ('dictionary refusal kept')", "R146's direct test")
set(c("R/cost-model.R::ledgr_cost_model_resolve#1", "R/cost-model.R::ledgr_cost_model_resolve#2"), "production_moved_verbatim", "external",
    "seed v2 4.4: both refusals stay at the merged resolve's entry, verbatim, proposal before context", "the verbatim diff (O5): no witness exercises them")
set(c("R/risk-model.R::ledgr_apply_risk_step_max_weight#1", "R/risk-model.R::ledgr_risk_context_equity#1", "R/risk-model.R::ledgr_risk_context_prices#1"),
    "production_moved_verbatim", "external", "seed v2 4.3: the three ledgr_invalid_risk_context refusals raised in place, verbatim, in the pin's order",
    "cut18 R1 cases (O4); the close-shape refusal by the verbatim diff (O5)")
set("R/risk-model.R::ledgr_apply_risk_step#1", "retired", "internal", "seed v2 4.3 Delete: the dead unsupported-step branch (compilation refuses an unknown step first)")
set("R/strategy-contracts.R::ledgr_unwrap_strategy_target#1", "production_moved_verbatim", "external",
    "seed v2 4.1: the intermediate-signal refusal moves into the target validator", "cut18 R3 cases (O4)")
set(c("R/fold-engine.R::ledgr_fold_plan_event_kinds#1", "R/fold-engine.R::ledgr_fold_plan_event_kinds#2"), "debug_only", "internal",
    "LR-29 (approved): the kind checks run in lean P3 in debug only", "R028's structural witness and direct table")
# Replaced bodies: the lean body keeps the refusal, or the refusal moves to the entry check.
set(c("R/fold-engine.R::ledgr_fold_envelope#1", "R/fold-engine.R::ledgr_fold_envelope#2"), "production_retained_elsewhere", "internal",
    "ledgr_validate_execution_spec() checks the substrate, the provider and the projection at E (R/execution-spec.R)", "test-execution-spec.R spec refusals")
set("R/fold-engine.R::ledgr_fold_envelope#3", "production_retained_elsewhere", "internal", "the lean envelope raises the same refusal at E (loop.R)", "existing tests")
set("R/history-substrate.R::ledgr_history_substrate_for_experiment#1", "production_retained_elsewhere", "external",
    "lean preparation raises the same refusal (prepare.R lean_history_substrate_for_experiment)", "existing tests")
set("R/history-substrate.R::ledgr_history_substrate_bar_matrices#1", "production_retained_elsewhere", "external",
    "lean preparation raises the same refusal (prepare.R ledgr_history_substrate_bar_matrices)", "existing tests")
set(by_plan("replace_body")[grepl("ledgr_lot_apply#", by_plan("replace_body"))], "production_retained_elsewhere", "economic",
    "addendum 1 rule 8: the fifo.R kernel raises the same lot refusals (lean_lot_general, lean_invalid_input, lean_state_invariant)",
    "FIFO input-refusal and mutation corpus (O3)")

# The lean modules.
lean_ids <- x$site_id[grepl("^lean:", x$plan)]
set(lean_ids, "production_moved_verbatim", "as before", "Cut 28 decision 3: the lean code moves into R/ with its refusals unchanged", "the gate and the recorded oracle (O1)")
set(c("dev/lean_core/loop.R::lean_loop_debug_packet#1", "dev/lean_core/checks.R::lean_debug_same#1", "dev/lean_core/checks.R::lean_debug_same#2",
      "dev/lean_core/loop.R::lean_fold_envelope_plain#2", "dev/lean_core/loop.R::lean_strategy_view#1", "dev/lean_core/loop.R::lean_fold_envelope_plain#3",
      "dev/lean_core/loop.R::lean_fold_envelope_plain#8", "dev/lean_core/loop.R::lean_fold_envelope_plain#11", "dev/lean_core/plan.R::lean_plan_pulse#1",
      "dev/lean_core/plan.R::lean_plan_pulse#2"), "retired", "internal",
    "holistic B H2 class (b): a comparison with a second implementation, deleted with it (classify_debug_sites.csv)",
    "the recorded oracle replaces the in-loop comparison (deletion-readiness Q1)")
set("dev/lean_core/fifo.R::lean_lot_apply#1", "debug_only", "internal", "class (a): the simple path against the general path of the same lean kernel (classify_debug_sites.csv)", "FIFO corpus (O3)")
set(c("dev/lean_core/loop.R::lean_fold_envelope_plain#7", "dev/lean_core/plan.R::lean_plan_execution_view#1", "dev/lean_core/facts.R::lean_facts_debug_settled#1",
      "dev/lean_core/prepare.R::lean_hydrate#1", "dev/lean_core/prepare.R::lean_hydrate#2", "dev/lean_core/prepare.R::ledgr_history_substrate_bar_matrices#1"),
    "debug_only", "internal", "class (a): a property check on the lean code's own output (classify_debug_sites.csv; pulse plumbing R1)", "the suite and the parity runs with debug on")
set(c("dev/lean_core/loop.R::lean_fold_envelope_plain#4", "dev/lean_core/loop.R::lean_fold_envelope_plain#5", "dev/lean_core/loop.R::lean_fold_envelope_plain#6"),
    "production_moved_verbatim", "external", "the strategy return check at the callback boundary (pulse plumbing R1)", "existing strategy-result tests")
set(c("dev/lean_core/loop.R::lean_fold_envelope_plain#9", "dev/lean_core/loop.R::lean_fold_envelope_plain#10"), "production_moved_verbatim", "economic",
    "LR-14 and pulse plumbing Section 5 (the P5 event capacity and reconciliation stops)", "test-ledger-writer.R; helper-stage-l-optimization-oracles")
set(c("dev/lean_core/fifo.R::lean_invalid_input#1", "dev/lean_core/fifo.R::lean_state_invariant#1", "dev/lean_core/fifo.R::lean_lot_fill_checked#1",
      "dev/lean_core/fifo.R::lean_fill_deltas_finite#1", "dev/lean_core/fifo.R::lean_lot_general#1", "dev/lean_core/fifo.R::lean_lot_general#2"),
    "production_moved_verbatim", "economic", "R3 and LR-26: the kernel's economic, transition and overflow refusals", "FIFO corpus (O3); ovf_* gate workloads")
set(c("dev/lean_core/facts.R::lean_facts_dispose#1", "dev/lean_core/facts.R::lean_facts_dispose#2", "dev/lean_core/facts.R::lean_facts_dispose#3"),
    "not_a_refusal", "none", "a call of the local stop-result constructor `stop` (facts.R), not base::stop()", "")
set("dev/lean_core/loop.R::lean_not_covered#1", "retired", "internal",
    "the coverage refusal of the harness: its db_live and checkpoint_every cases retire with those controls (LR-12, LR-20) and are refused at config; its outside-axis case is the pin's refusal in ledgr_history_substrate_fold_reader() at E, which lean already calls (loop.R); its entry case is the harness hook",
    "test-history-frame.R, test-history-integration.R (ledgr_history_outside_axis)")
set(c("dev/lean_core/plan.R::lean_plan_execution_view#2", "dev/lean_core/prepare.R::lean_history_substrate_for_experiment#1",
      "dev/lean_core/prepare.R::ledgr_history_substrate_bar_matrices#2", "dev/lean_core/prepare.R::lean_bar_axis#1"), "production_moved_verbatim", "external",
    "the merged or moved owner keeps the refusal (addendum 1 rule 7; holistic B H7)", "existing tests; the recorded oracle")
set("dev/lean_core/plan.R::lean_stage_plan#1", "retired", "internal", "in the old P3 seat, deleted with it; class (b) (classify_debug_sites.csv)")
set("dev/lean_core/loop.R::lean_fold_envelope_plain#1", "production_moved_verbatim", "internal", "the lean envelope's E refusal moves with it", "existing tests")
# The diagnostic writers change for holistic B H5 (found by the LDG-3286 row reconciliation).
set("R/availability-diagnostic-writer.R::ledgr_columnar_diagnostic_writer#1", "production_unchanged", "internal",
    "the constructor's own argument check, once per fold; B H5 does not touch it")
set(c("R/availability-diagnostic-writer.R::ledgr_columnar_diagnostic_writer#2", "R/availability-diagnostic-writer.R::ledgr_columnar_diagnostic_writer#3"),
    "debug_only", "internal", "LR-17 (writer-block assertions debug-only); the package writer still raises them in production, and LDG-3290's B H5 change makes them debug-only",
    "existing writer tests, run with suite debug on")
# LR-18 and pulse plumbing Section 4 placements inside package functions the
# fold calls in production (supplement review F4; placement_check.R).
set("R/backtest-runner.R::ledgr_fill_event_payload#1", "debug_only", "internal",
    "pulse plumbing Section 4, Publication and append ('Generated IDs/status/next ... debug-only'); the fold passes its own event sequence",
    "the recorded oracle (O1) and the suite with debug on")
set("R/ledger-writer.R::ledgr_fill_input_check#1", "debug_only", "internal",
    "LR-18 (duplicate fill-payload input checks on ledgr-owned values debug-only); after the live writer goes, the payload builder is its only caller and calls it in debug",
    "R081's debug witness")
set("R/fold-engine.R::ledgr_carrier_settlement_install#1", "debug_only", "internal",
    "LR-18 (settlement-adapter shape checks on ledgr-owned values debug-only); after the old fold goes, the lean fold is its only caller",
    "the suite with debug on")
set("R/fold-carrier.R::ledgr_carrier_provider_view#1", "debug_only", "internal",
    "LR-13 and pulse plumbing Section 4, Packet/data/execution (internal key assertions debug-only); the lean marks stage calls this adapter in production (marks.R:99); the plane conversion stays (supplement re-review 2, P1)",
    "the suite with debug on")
utils::write.csv(d, file.path(ev, "census", "refusal_dispositions.csv"), row.names = FALSE)
cat("dispositions written:", nrow(d), "; empty:", sum(!nzchar(d$disposition)), "\n")
