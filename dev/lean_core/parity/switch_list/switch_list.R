# LDG-3285 (Cut 28): the switch's deletion and merge list and the name map.
# Joins the reachability classes (reachability.R) with seed v2 Section 4,
# deletion-readiness addendum 1, Cut 27 decision 10, the rules-ledger
# retirements and the holistic findings routed to Cut 28. Every rule below
# names its authority; a package function no rule names keeps its body
# ("unchanged"). Writes:
#   switch_list.csv   one row per R/ function: plan, target, owner file, authority
#   name_map.csv      one row per lean function: plan, package name, authority
#   unclassified.csv  rows a rule should have classified and did not (must be empty)
#   Rscript switch_list.R --reach=<reachability out dir> --tree=<repository> --out=<dir>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
reach_dir <- arg("reach"); tree <- arg("tree"); out <- arg("out")
dir.create(out, showWarnings = FALSE, recursive = TRUE)
r <- utils::read.csv(file.path(reach_dir, "reachability_v2.csv"), stringsAsFactors = FALSE)
l <- utils::read.csv(file.path(reach_dir, "lean_functions.csv"), stringsAsFactors = FALSE)
SEED <- "deletion-readiness seed v2 Section 4"
ADD <- "deletion-readiness addendum 1"

pkg <- data.frame(fn = r$fn, file = r$file, lines = r$lines, reach = r$status, plan = "", target = "", owner_after = r$file,
                  authority = "", stringsAsFactors = FALSE)
set_pkg <- function(fns, plan, authority, target = "", owner = NULL) {
  i <- match(fns, pkg$fn)
  if (anyNA(i)) stop("unknown package function: ", paste(fns[is.na(i)], collapse = ", "))
  if (any(nzchar(pkg$plan[i]))) stop("classified twice: ", paste(fns[nzchar(pkg$plan[i])], collapse = ", "))
  pkg$plan[i] <<- plan; pkg$authority[i] <<- authority; pkg$target[i] <<- target
  if (!is.null(owner)) pkg$owner_after[i] <<- owner
}

# 1. Kept inert although only the old fold reaches them (Cut 27 decision 10).
set_pkg(c("ledgr_run_compiled_spot_fifo_batch", "ledgr_carrier_compiled_pack", "ledgr_carrier_compiled_unpack",
          "ledgr_compiled_spot_fifo_suspect"), "keep_inert", "Cut 27 decision 10 (compiled FIFO inert until WS14)")
# 2. Kept although only the old fold reaches it today: LR-29 moves it beside lean P3.
set_pkg("ledgr_fold_plan_event_kinds", "move_keep", "LR-29 (debug-only kind check in lean P3)", owner = "lean P3's file")
# 3. Debug property checks on the lean code's own output (pulse plumbing R1; holistic B H2 class (a)).
set_pkg(c("ledgr_carrier_plan", "ledgr_validate_post_risk_quantities"), "keep_debug_check",
        "pulse plumbing R1; LR-16 (post-risk quantities debug-only)")
# 4. Seed v2's five merges: the package function receives the lean fast path as its first branch.
set_pkg(c("ledgr_validate_strategy_targets"), "merge_owner", paste(SEED, "4.1"), target = "lean_targets")
set_pkg(c("ledgr_unwrap_strategy_target"), "merged_into", paste(SEED, "4.1"), target = "ledgr_validate_strategy_targets")
set_pkg(c("ledgr_validate_sizing_evidence"), "merge_owner", paste(SEED, "4.2"), target = "lean_sizing_evidence")
set_pkg(c("ledgr_apply_risk_plan"), "merge_owner", paste(SEED, "4.3"), target = "lean_risk_steps lean_risk_apply lean_risk_targets")
set_pkg(c("ledgr_apply_risk_step", "ledgr_apply_risk_step_long_only", "ledgr_apply_risk_step_max_weight",
          "ledgr_risk_context_equity", "ledgr_risk_context_prices"), "merged_into", paste(SEED, "4.3"), target = "ledgr_apply_risk_plan")
set_pkg(c("ledgr_cost_model_resolve"), "merge_owner", paste(SEED, "4.4"), target = "lean_cost_resolve")
set_pkg(c("ledgr_plan_resolve"), "delete", paste(SEED, "4.4 (ledgr_plan_resolve and its dead branch)"))
set_pkg(c("ledgr_strategy_state_apply_values"), "merge_owner", paste(SEED, "4.5"), target = "lean_state_apply")
set_pkg(c("ledgr_strategy_state_field"), "merged_into", paste(SEED, "4.5"), target = "ledgr_strategy_state_apply_values")
set_pkg(c("ledgr_strategy_state_validate_value"), "merge_owner", paste(SEED, "4.5"), target = "lean_state_value")
# 5. Addendum 1's eight rules.
set_pkg("$.ledgr_pulse_context", "merge_owner", paste(ADD, "rule 1"), target = "lean_ctx_dollar")
set_pkg("ledgr_strategy_state_view", "merge_owner", paste(ADD, "rule 2"), target = "lean_strategy_view")
set_pkg("ledgr_pulse_context_current_targets", "merge_owner", paste(ADD, "rule 3"), target = "hold() in lean_ctx_helpers")
set_pkg("ledgr_pulse_context", "rebuild", paste(ADD, "rule 4 (rebuilt on the fold's context builder)"), target = "lean_context")
set_pkg(c("ledgr_update_pulse_context_helpers", "ledgr_filter_pulse_context_features"), "delete", paste(ADD, "rule 4"))
set_pkg("ledgr_availability_marked_gross", "replace_body", paste(ADD, "rule 5"), target = "lean_gross")
set_pkg("ledgr_plan_affordability", "replace_body", paste(ADD, "rule 6"), target = "lean_plan_affordability")
set_pkg("ledgr_carrier_execution_view", "merge_owner", paste(ADD, "rule 7"), target = "lean_plan_execution_view")
set_pkg(c("ledgr_lot_apply", "ledgr_lot_opening", "ledgr_lot_fill", "ledgr_lot_disposition", "ledgr_lot_apply_blocks"), "replace_body",
        paste(ADD, "rule 8; Cut 28 decision 6 (one lot kernel)"), target = "the fifo.R kernel")
set_pkg("ledgr_lot_input", "keep_debug_check", paste(ADD, "rule 8 (the debug branch of the merged input boundary)"))
set_pkg(intersect(c("ledgr_lot_dust_tolerance", "ledgr_lot_dust_tolerances", "ledgr_lot_dust_tolerance_for"), pkg$fn), "delete",
        paste(ADD, "rule 8 (the old kernel's dust helpers)"))
# 6. Lean preparation becomes the package's one preparation function (holistic A H1, B H7).
set_pkg("ledgr_history_substrate_for_experiment", "replace_body", "holistic B H7; A H1 (one preparation function, in the fingerprint census)",
        target = "lean_history_substrate_for_experiment")
set_pkg("ledgr_history_substrate_bar_matrices", "replace_body", "holistic B H7 (lean preparation's bar matrices)",
        target = "prepare.R's ledgr_history_substrate_bar_matrices")
set_pkg("ledgr_feature_engine_version", "change", "holistic A H1 (the promoted helpers enter the fingerprint census)")
# 7. The other holistic findings routed to Cut 28 (macro amendment 2026-11-28; Cut 28 decision 9).
set_pkg("ledgr_run_fold_impl", "change", "holistic A H4, B H7 (prepared substrate required); LR-12, LR-20, LR-27 (retired controls)")
set_pkg("ledgr_history_substrate_bar_packet", "delete", "holistic A H5 (the bar-packet arm)")
set_pkg("ledgr_history_substrate_fold_reader", "change", "holistic A H5 (mapped columns and the history-view service only)")
set_pkg(c("ledgr_execution_spec", "ledgr_validate_execution_spec"), "change",
        "holistic A H6, A H8 (unread fields, one compiled-plan check); LR-12, LR-20, LR-27")
# 8. Retired controls (LR-12 execution and event mode with db_live and the live writer; LR-20
#    checkpoint_every; LR-27 telemetry_stride): the functions that carry them change; the live writer and
#    the stride validator go. Store successor and identity rule 6: their constants change.
set_pkg(c("ledgr_write_fill_events"), "delete", "pulse plumbing Section 7 ('Delete live dispatch/writer paths'); LR-12")
set_pkg(c("ledgr_run_prepare_telemetry_stride"), "delete", "LR-27")
ret <- utils::read.csv(file.path(out, "..", "retirement_functions.csv"), stringsAsFactors = FALSE)
ret_fns <- setdiff(ret$fn, pkg$fn[nzchar(pkg$plan)])
ret_fns <- setdiff(ret_fns, c(pkg$fn[pkg$reach == "old fold only"], "ledgr_fold_envelope"))   # the envelope takes the lean body whole (below)
set_pkg("ledgr_output_handler", "change", paste("LR-12, LR-20, LR-27 (pulse plumbing Section 7 code ownership; a function that carries a retired control)",
  "and LR-15 (pulse plumbing R4; Section 4, Publication and append): the generic accounting validator on write runs in debug only (supplement re-review 1, N3; call_placements.csv)"))
ret_fns <- setdiff(ret_fns, "ledgr_output_handler")
set_pkg(ret_fns, "change", "LR-12, LR-20, LR-27 (pulse plumbing Section 7 code ownership; a function that carries a retired control)")
set_pkg("ledgr_accounting_fills_from_replay", "change", "amendment fee split (the stored fills reader calls ledgr_fill_leg_fees())")
set_pkg(c("ledgr_fold_diagnostic_writer", "ledgr_columnar_diagnostic_writer"), "change", "holistic B H5 (the publish writer's chunk sized to its rows; release() drops its buffers); found by the LDG-3286 row reconciliation")
set_pkg(c("ledgr_fill_event_payload", "ledgr_fill_input_check", "ledgr_carrier_settlement_install"), "change", "LR-18 and pulse plumbing Section 4 (Publication and append; Lot input/book/applied, settlement): their checks on ledgr-owned values run in debug only; found by the supplement review F4 (placement_check.R)")
set_pkg(c("ledgr_fill_leg_block", "ledgr_carrier_provider_view"), "change", "LR-13 and pulse plumbing Section 4 (Legs; Packet/data/execution): their internal assertions on ledgr-owned values run in debug only; construction and conversion stay; found by the supplement re-review 2 (P1; call_placements.csv)")
# The old envelope binding and the old plan-group builder take the lean bodies (same rule, same name).
set_pkg("ledgr_fold_envelope", "replace_body", "Cut 28 decision 4 (the lean envelope under the package binding)", target = "lean_fold_envelope")
set_pkg("ledgr_plan_groups", "replace_body", "Cut 28 decision 3 (the lean plan-group builder under the package name)", target = "lean_plan_groups")
# 9. Everything else reached only through the old fold is deleted with it.
old <- pkg$fn[pkg$reach == "old fold only" & !nzchar(pkg$plan)]
set_pkg(old, "delete", "old fold only (reachability.R): deleted with the old fold")
dbg <- pkg$fn[pkg$reach == "after the switch, reached only from lean debug sites" & !nzchar(pkg$plan)]
pkg$plan[!nzchar(pkg$plan)] <- "unchanged"
unclassified <- pkg[pkg$fn %in% dbg, ]

# The lean functions: package names, merges, deletions.
lm <- data.frame(lean_fn = l$lean_fn, file = l$file, reached = l$reached, plan = "", new_name = "", authority = "", stringsAsFactors = FALSE)
set_lean <- function(fns, plan, new_name, authority) {
  i <- match(fns, lm$lean_fn)
  if (anyNA(i)) stop("unknown lean function: ", paste(fns[is.na(i)], collapse = ", "))
  if (any(nzchar(lm$plan[i]))) stop("lean classified twice: ", paste(fns[nzchar(lm$plan[i])], collapse = ", "))
  lm$plan[i] <<- plan; lm$new_name[i] <<- new_name; lm$authority[i] <<- authority
}
set_lean("lean_fold_envelope_plain", "move", "ledgr_fold_envelope_plain", "Cut 28 decision 3 (the plain envelope keeps the debug path, interface 19.12)")
set_lean("lean_fold_envelope", "replace", "ledgr_fold_envelope", "Cut 28 decision 4 (the envelope binding the package calls)")
set_lean("lean_targets", "merge", "ledgr_validate_strategy_targets", paste(SEED, "4.1"))
set_lean("lean_sizing_evidence", "merge", "ledgr_validate_sizing_evidence", paste(SEED, "4.2"))
set_lean("lean_risk_steps", "move", "ledgr_risk_compile_steps", paste(SEED, "4.3 (steps compiled once per run; a function of its own, so a cut18 case can call it, LDG-3285 dispositions Q4)"))
set_lean(c("lean_risk_apply", "lean_risk_targets"), "merge", "ledgr_apply_risk_plan", paste(SEED, "4.3"))
set_lean("lean_risk_pin", "delete", "", paste(SEED, "4.3 (the fallback to the pin goes with the merge)"))
set_lean("lean_cost_resolve", "merge", "ledgr_cost_model_resolve", paste(SEED, "4.4"))
set_lean("lean_cost_steps", "delete", "", paste(SEED, "4.4 (the resolver carries its compiled steps); never the public ledgr_cost_steps"))
set_lean("lean_state_apply", "merge", "ledgr_strategy_state_apply_values", paste(SEED, "4.5"))
set_lean("lean_state_value", "merge", "ledgr_strategy_state_validate_value", paste(SEED, "4.5"))
set_lean("lean_ctx_dollar", "merge", "$.ledgr_pulse_context", paste(ADD, "rule 1"))
set_lean("lean_strategy_view", "merge", "ledgr_strategy_state_view", paste(ADD, "rule 2"))
set_lean("lean_gross", "merge", "ledgr_availability_marked_gross", paste(ADD, "rule 5"))
set_lean("lean_plan_groups", "merge", "ledgr_plan_groups", "Cut 28 decision 3 (replaces the old fold's ledgr_plan_groups)")
set_lean("lean_plan_affordability", "merge", "ledgr_plan_affordability", paste(ADD, "rule 6"))
set_lean("lean_plan_execution_view", "merge", "ledgr_carrier_execution_view", paste(ADD, "rule 7"))
set_lean(c("lean_lot_apply", "lean_lot_opening", "lean_lot_fill", "lean_lot_disposition", "lean_lot_apply_blocks"), "merge", "",
         paste(ADD, "rule 8 (into the package name of the same operation)"))
lm$new_name[lm$lean_fn %in% c("lean_lot_apply", "lean_lot_opening", "lean_lot_fill", "lean_lot_disposition", "lean_lot_apply_blocks")] <-
  sub("^lean_", "ledgr_", lm$lean_fn[lm$lean_fn %in% c("lean_lot_apply", "lean_lot_opening", "lean_lot_fill", "lean_lot_disposition", "lean_lot_apply_blocks")])
set_lean("lean_lot_input", "merge", "ledgr_lot_input", paste(ADD, "rule 8 (the merged input boundary; the package's check stays as its debug branch)"))
set_lean("lean_fill_leg_fees", "delete", "", paste(ADD, "rule 8 (parity scripts only; ledgr_fill_leg_fees is the one split rule)"))
set_lean("lean_history_substrate_for_experiment", "merge", "ledgr_history_substrate_for_experiment", "holistic B H7, A H1")
set_lean("ledgr_history_substrate_bar_matrices", "merge", "ledgr_history_substrate_bar_matrices", "holistic B H7")
set_lean("ledgr_history_substrate", "delete", "", "an alias of the pinned package function (prepare.R lean_pinned), not lean code")
set_lean(c("lean_pinned", "lean_abort_attempt"), "delete", "", "harness only (the pin binding and the backstop seam; interface 19.14 obligation 5)")
set_lean(c("lean_debug_same", "lean_loop_debug_packet"), "delete", "",
         "holistic B H2 class (b): a comparison with a second package implementation; parity tooling may keep a copy (LDG-3285 dispositions)")
set_lean(c("lean_ctx_helpers"), "move", "ledgr_pulse_context_helpers", paste(ADD, "rule 3 (hold() merges into ledgr_pulse_context_current_targets; flat() is the package's)"))
set_lean(c("lean_hooks_inert"), "decided_by_seam_design", "", "LDG-3284 (the test-seam seed decides what replaces the hooks)")
set_lean(c("lean_loop_coverage", "lean_not_covered"), "refusal_census", "",
         "LDG-3285 refusal census: the coverage refusals become product refusals with their classes, or are shown unreachable")
lm$plan[!nzchar(lm$plan)] <- "move"
lm$new_name[lm$plan == "move" & !nzchar(lm$new_name)] <- sub("^lean_", "ledgr_", lm$lean_fn[lm$plan == "move" & !nzchar(lm$new_name)])
lm$authority[lm$plan == "move" & !nzchar(lm$authority)] <- "Cut 28 decision 3 (package prefix)"
# The envelope's stage closures (local functions of lean_fold_envelope_plain,
# not package functions): they keep their place and drop the lean_ prefix.
# The test-seam design addresses them by these names (LDG-3284).
env_src <- parse(file.path(tree, "dev", "lean_core", "loop.R"), keep.source = FALSE)
plain <- Filter(function(e) is.call(e) && identical(e[[2L]], as.name("lean_fold_envelope_plain")), as.list(env_src))[[1L]][[3L]]
closures <- unlist(lapply(as.list(plain[[3L]])[-1L], function(s) {
  if (is.call(s) && as.character(s[[1L]])[1L] %in% c("<-", "=") && is.call(s[[3L]]) && identical(s[[3L]][[1L]], as.name("function")))
    as.character(s[[2L]]) else NULL
}))
cl <- data.frame(lean_fn = paste0("lean_fold_envelope_plain/", closures), file = "loop.R", reached = "closure", plan = "closure",
                 new_name = paste0("ledgr_fold_envelope_plain/", sub("^lean_", "", closures)),
                 authority = "Cut 28 decision 3: a stage closure keeps its place and drops the lean_ prefix", stringsAsFactors = FALSE)
# The context builder leaves the envelope (maintainer decision 2026-11-28, on
# LDG-3286 rows R035/R107): an internal package function that the envelope and
# the rebuilt ledgr_pulse_context() both call, with an optional feature projection.
ctx <- cl$lean_fn == "lean_fold_envelope_plain/lean_context"
stopifnot(sum(ctx) == 1L)
cl$plan[ctx] <- "move"; cl$new_name[ctx] <- "ledgr_pulse_context_build"
cl$authority[ctx] <- "maintainer decision 2026-11-28 (LDG-3286 R035/R107, option a): the context builder becomes an internal package function; addendum 1 rule 4 builds ledgr_pulse_context() on it"
gone <- cl$lean_fn %in% paste0("lean_fold_envelope_plain/", c("lean_loop_pin_ctx", "lean_loop_debug_ctx"))
cl$plan[gone] <- "delete"; cl$new_name[gone] <- ""
cl$authority[gone] <- "holistic B H2 class (b): the package-context comparison, deleted with the package builder (addendum 1 rule 4)"
lm <- rbind(lm, cl)
# A moved name must not take an existing package function's name.
clash <- lm[lm$plan == "move" & lm$new_name %in% pkg$fn, ]
if (nrow(clash)) unclassified <- rbind(unclassified, pkg[pkg$fn %in% clash$new_name, ])
utils::write.csv(pkg[order(pkg$plan, pkg$file, pkg$fn), ], file.path(out, "switch_list.csv"), row.names = FALSE)
utils::write.csv(lm[order(lm$file, lm$lean_fn), ], file.path(out, "name_map.csv"), row.names = FALSE)
utils::write.csv(unclassified, file.path(out, "unclassified.csv"), row.names = FALSE)
cat("package functions by plan:\n"); print(table(pkg$plan))
cat("code lines by plan:\n"); print(tapply(pkg$lines, pkg$plan, sum, na.rm = TRUE))
cat("lean functions by plan:\n"); print(table(lm$plan))
cat("unclassified:", nrow(unclassified), "\n")
if (nrow(unclassified)) { print(unclassified[, c("fn", "reach")]); quit(status = 1L) }
