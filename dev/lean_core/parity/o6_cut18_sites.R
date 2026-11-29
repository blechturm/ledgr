# O6 (LDG-3292): the sites of cut18_witness.R's registered faults on the
# merged package owners (deletion-readiness seed v2 Section 4; the name map
# evidence/ldg3287/name_map.csv). The faults were text edits of the deleted
# dev/lean_core/checks.R and plan.R; each is re-anchored by hand on the line
# of the merged owner that does the same work, keeping what the fault
# changes, with a reach marker. Written in o6_translate.R's sites format to
# evidence/ldg3292/o6/sites_cut18.csv, for o6_mutate.R. debug_payload_unchecked
# is not listed: it retires harness-only (ldg3285 dispositions; its subject,
# lean_debug_same, is deleted).
#
#   Rscript o6_cut18_sites.R --repo=<worktree> --commit=<sha> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
repo <- arg("repo"); commit <- arg("commit")
mk <- "base::assign(\".o6_reached\", TRUE, envir = .GlobalEnv)"
s <- function(mutation, file, fn, at, lines, where, old) data.frame(mutation = mutation, expect = "differ", edit = 1L,
  old_file = old[[1L]], old_fn = old[[2L]], file = file, fn = fn, where = where, at = at, lines = paste(c(mk, lines), collapse = "\n"),
  status = "reanchored", note = "", error = "", tables = "", stringsAsFactors = FALSE)
st <- "R/strategy-state.R"; rk <- "R/risk-model.R"; pl <- "R/fold-plan.R"; ae <- "R/availability-economics.R"
cm <- "R/cost-model.R"; sc <- "R/strategy-contracts.R"; se <- "R/sizing-evidence.R"
v <- "ledgr_strategy_state_validate_value"; a <- "ledgr_strategy_state_apply_values"
rows <- list(
  s("state_broadcast_accepted", st, v,
    "  plain <- if (identical(field$scope, \"asset\")) identical(attributes(value), axis_attr %||% list(names = axis)) else",
    "  plain <- if (identical(field$scope, \"asset\")) (identical(attributes(value), axis_attr %||% list(names = axis)) || length(value) == 1L) else",
    "replace", c("checks.R", "lean_state_value")),
  s("state_nan_accepted", st, v, "  if (plain && typed && !(is.double(value) && any(is.nan(value) | is.infinite(value)))) return(value)",
    "  if (plain && typed) return(value)", "replace", c("checks.R", "lean_state_value")),
  s("state_reset_skipped", st, a, "        if (any(reset)) value[reset] <- default_scalars[[name]]", "        NULL", "replace",
    c("checks.R", "lean_state_apply")),
  s("risk_cap_order", rk, "ledgr_apply_risk_plan", "    cap <- (s$max_weight * equity) / close[nonzero]",
    "    cap <- s$max_weight * (equity / close[nonzero])", "replace", c("checks.R", "lean_risk_apply")),
  s("risk_steps_reversed", rk, "ledgr_apply_risk_plan", "  for (s in steps) {", "  for (s in rev(steps)) {", "replace",
    c("checks.R", "lean_risk_apply")),
  s("risk_price_refusal_skipped", rk, "ledgr_apply_risk_plan", "    if (any(invalid_price)) {", "    if (FALSE) {", "replace",
    c("checks.R", "lean_risk_apply")),
  s("afford_generators_last", pl, "ledgr_plan_affordability", "    c(o[generator[o]], o[!generator[o]])",
    "    c(o[!generator[o]], o[generator[o]])", "replace", c("plan.R", "lean_plan_affordability")),
  s("afford_axis_order", pl, "ledgr_plan_affordability", "    o <- match(id_perm, axis_pos, 0L)   # each ID-ordered axis position's candidate, or 0",
    "    o <- match(seq_along(id_perm), axis_pos, 0L)", "replace", c("plan.R", "lean_plan_affordability")),
  s("risk_short_check_skipped", ae, "ledgr_availability_validate_short_exposure", "  if (any(bad)) {", "  if (FALSE) {", "replace",
    c("checks.R", "lean_risk_targets")),
  s("cost_notional_reassociated", cm, "ledgr_cost_model_resolve", "      fee <- fee + abs(as.numeric(qty) * price) * step$bps / 10000",
    "      fee <- fee + abs(as.numeric(qty) * price) * (step$bps / 10000)", "replace", c("checks.R", "lean_cost_resolve")),
  s("cost_rounding_skipped", cm, "ledgr_cost_model_resolve", "  price <- round(price, digits = as.integer(price_round_digits))",
    "  price <- price", "replace", c("checks.R", "lean_cost_resolve")),
  s("targets_helper_reorder_accepted", sc, "ledgr_validate_strategy_targets",
    "      if (is.numeric(u) && identical(names(u), universe) && all(is.finite(u))) return(u[universe])",
    "      if (is.numeric(u) && setequal(names(u), universe) && all(is.finite(u))) return(u)", "replace", c("checks.R", "lean_targets")),
  s("targets_helper_attributes_kept", sc, "ledgr_validate_strategy_targets",
    "      if (is.numeric(u) && identical(names(u), universe) && all(is.finite(u))) return(u[universe])",
    "      if (is.numeric(u) && identical(names(u), universe) && all(is.finite(u))) return(u)", "replace", c("checks.R", "lean_targets")),
  s("targets_axis_check_skipped", sc, "ledgr_validate_strategy_targets", "  if (isTRUE(axis_ok) && isTRUE(allow_empty)) {",
    "  if (isTRUE(allow_empty)) {", "replace", c("checks.R", "lean_targets")),
  s("targets_empty_helper_taken", sc, "ledgr_validate_strategy_targets",
    "    if (length(universe) > 0L && identical(class(targets), c(\"ledgr_target\", \"numeric\"))) {",
    "    if (identical(class(targets), c(\"ledgr_target\", \"numeric\"))) {", "replace", c("checks.R", "lean_targets")),
  s("sizing_stale_not_detected", se, "ledgr_validate_sizing_evidence", "      return(if (stale) NULL else x)", "      return(x)", "replace",
    c("checks.R", "lean_sizing_evidence")),
  s("sizing_unavailable_on_plain_path", se, "ledgr_validate_sizing_evidence",
    "    all(rc %in% .ledgr_sizing_reason_codes) && !any(rc == \"sizing_unavailable\")", "    all(rc %in% .ledgr_sizing_reason_codes)",
    "replace", c("checks.R", "lean_sizing_evidence")),
  s("sizing_field_before_shape", se, "ledgr_validate_sizing_evidence", "  id <- if (ok) x$instrument_id", "  id <- x$instrument_id", "replace",
    c("checks.R", "lean_sizing_evidence")),
  s("sizing_classed_column_taken", se, "ledgr_validate_sizing_evidence",
    "    !is.object(x$instrument_id) && !is.object(x$requested_quantity) && !is.object(x$pre_floor_quantity) &&", "    TRUE &&",
    "replace", c("checks.R", "lean_sizing_evidence")),
  s("sizing_requested_unchecked", se, "ledgr_validate_sizing_evidence",
    "    if (all(is.finite(x$rounded_quantity)) && all(is.finite(x$position_before)) && all(is.finite(x$requested_quantity)) &&",
    "    if (all(is.finite(x$rounded_quantity)) && all(is.finite(x$position_before)) &&", "replace", c("checks.R", "lean_sizing_evidence")))
# cost_fees_presummed: two edits (the fixed fees summed up front, the step's own addition removed)
cf <- rbind(
  s("cost_fees_presummed", cm, "ledgr_cost_model_resolve", "  fee <- numeric(length(price))",
    "  fee <- numeric(length(price)) + sum(vapply(Filter(function(s) s$kind == 2L, steps), function(s) s$amount, 0))", "replace",
    c("checks.R", "lean_cost_resolve")),
  s("cost_fees_presummed", cm, "ledgr_cost_model_resolve", "      fee <- fee + step$amount", "      NULL", "replace",
    c("checks.R", "lean_cost_resolve")))
cf$edit <- 1:2
cf$lines[[2L]] <- "      NULL"   # the marker is in the first edit
out <- rbind(do.call(rbind, rows), cf)
# every anchor must be one line of its function's own body at the commit
edit_env <- new.env()
sys.source(file.path(repo, "dev/lean_core/parity/loop_edits.R"), envir = edit_env)
for (k in seq_len(nrow(out))) {
  x <- system2("git", c("-C", repo, "show", paste0(commit, ":", out$file[[k]])), stdout = TRUE)
  r <- edit_env$lean_fn_range(x, out$fn[[k]])
  hits <- sum(x[r[[1L]]:r[[2L]]] == out$at[[k]])
  if (hits != 1L) { out$status[[k]] <- "anchor_missing"; out$note[[k]] <- sprintf("anchor matches %d times", hits) }
}
utils::write.csv(out, arg("out"), row.names = FALSE)
print(table(out$status))
