# Cut 18 (amendment lean_owned, items (b), A1 and A2) direct differential
# witnesses, retargeted at the switch (Cut 28, LDG-3288 obligation O4; run by
# LDG-3292): each case calls the merged package function that now owns the
# rule (name map dev/lean_core/parity/evidence/ldg3287/name_map.csv), on an
# installed switched build, and dumps its outcome for oracle_check.R to
# compare with the pin's record (pin-outcomes-7f65733f/cut18/cut18_pin.rds).
#
#   Rscript cut18_witness.R --lib=<installed switched library> --debug=0|1
#     --dump=<dir> --out=<csv> [--pin=<cut18_pin.rds>] [--dispositions=<csv>]
#
# One process per debug mode: --debug sets LEDGR_INTERNAL_DEBUG before ledgr
# loads, and the run refuses unless the loaded namespace's .ledgr_debug is
# that mode and ledgr loaded from --lib. --dump writes
# <dir>/cut18/cut18_lean_d<0|1>.rds, a list named "<replacement>|<case>" of
# each case's outcome (the value, or the normalized condition with its
# parents), the layout oracle_check.R reads.
#
# Each case is called in the fold's form (the arguments R/fold-loop.R and
# R/fold-plan.R pass: axis_ok, axis_attr, fields, compiled steps, id_perm);
# that outcome is dumped. The same case is also called in the package form
# (the pin call's arguments), and --pin compares both with the record here
# for the CSV; the oracle_check.R comparison of the dump is the gate.
#
# Population: cut18_witness_cases.csv lists the recorded cases; the cases
# that ldg3285/dispositions.csv retires or retargets (the six DBG cases of
# the deleted debug comparator, R1|steps_param_reference and
# R2|steps_foreign_resolver) are not produced. A listed surviving case the
# grid lacks, or a grid case the manifest lacks, fails (exit 1).
#
# The registered faults below were edits of the deleted dev/lean_core
# checks.R; they are kept as the fault registry (dispositions.csv names
# debug_payload_unchecked here) and are not run by this script: O6
# (LDG-3292) rehosts them on the installed candidate.

args <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
source(file.path(here, "loop_edits.R"))
lib <- normalizePath(opt("lib"), winslash = "/", mustWork = TRUE)
debug_arg <- opt("debug", "")
if (!debug_arg %in% c("0", "1")) stop("--debug=0|1 is required", call. = FALSE)
Sys.setenv(LEDGR_INTERNAL_DEBUG = debug_arg)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
debug <- get(".ledgr_debug", envir = ns)
if (!identical(debug, identical(debug_arg, "1"))) stop("observed debug mode differs from --debug", call. = FALSE)
cat(sprintf("candidate %s, observed .ledgr_debug = %s\n", origin, debug))
# O6 (LDG-3292): --pre=<file> is sourced here, after the candidate loads and
# before any case runs (o6_cut18_pre.R installs one registered fault).
if (nzchar(opt("pre", ""))) source(opt("pre"), local = FALSE)

# Registered faults of the deleted checks.R (O6 rehosts them; not run here).
cut18_witness_mutations <- list(
  state_broadcast_accepted = lean_edit("checks.R", "lean_state_value",
    "  plain <- if (identical(field$scope, \"asset\")) identical(attributes(value), axis_attr) else",
    "  plain <- if (identical(field$scope, \"asset\")) (identical(attributes(value), axis_attr) || length(value) == 1L) else"),
  state_nan_accepted = lean_edit("checks.R", "lean_state_value",
    "  if (plain && typed && !(is.double(value) && any(is.nan(value) | is.infinite(value)))) return(value)",
    "  if (plain && typed) return(value)"),
  state_reset_skipped = lean_edit("checks.R", "lean_state_apply", "    if (any(reset)) value[reset] <- defaults[[name]]", "    NULL"),
  risk_cap_order = lean_edit("checks.R", "lean_risk_apply", "    cap <- (s$max_weight * equity) / close[nz]",
    "    cap <- s$max_weight * (equity / close[nz])"),
  risk_steps_reversed = lean_edit("checks.R", "lean_risk_apply", "  for (s in steps) {", "  for (s in rev(steps)) {"),
  risk_price_refusal_skipped = lean_edit("checks.R", "lean_risk_apply",
    "    if (any(nz & !(is.finite(close) & close > 0))) return(NULL)", "    NULL"),
  afford_generators_last = lean_edit("plan.R", "lean_plan_affordability", "    c(o[generator[o]], o[!generator[o]])",
    "    c(o[!generator[o]], o[generator[o]])"),
  afford_axis_order = lean_edit("plan.R", "lean_plan_affordability", "    o <- match(id_perm, axis_pos, 0L)   # each ID-ordered axis position's candidate, or 0", "    o <- match(seq_along(id_perm), axis_pos, 0L)"),
  risk_short_check_skipped = lean_edit("checks.R", "lean_risk_targets",
    "  if (any(tq < 0 & tq < pos)) ledgr_availability_validate_short_exposure(stats::setNames(tq, ids), held)", "  NULL"))
cut18_witness_mutations$cost_fees_presummed <- list(
  lean_edit("checks.R", "lean_cost_resolve", "  fee <- numeric(length(price))",
    "  fee <- numeric(length(price)) + sum(vapply(Filter(function(s) s$kind == 2L, cost$steps), function(s) s$amount, 0))"),
  lean_edit("checks.R", "lean_cost_resolve", "      fee <- fee + s$amount", "      NULL"))
cut18_witness_mutations$cost_notional_reassociated <- lean_edit("checks.R", "lean_cost_resolve",
  "      fee <- fee + abs(as.numeric(qty) * price) * s$bps / 10000", "      fee <- fee + abs(as.numeric(qty) * price) * (s$bps / 10000)")
cut18_witness_mutations$cost_rounding_skipped <- lean_edit("checks.R", "lean_cost_resolve",
  "  list(price = round(price, digits = cost$digits), fee = fee)", "  list(price = price, fee = fee)")
cut18_witness_mutations$targets_helper_reorder_accepted <- lean_edit("checks.R", "lean_targets",
  "    if (is.numeric(u) && identical(names(u), ids) && all(is.finite(u))) return(u[ids])",
  "    if (is.numeric(u) && setequal(names(u), ids) && all(is.finite(u))) return(u)")
cut18_witness_mutations$targets_helper_attributes_kept <- lean_edit("checks.R", "lean_targets",
  "    if (is.numeric(u) && identical(names(u), ids) && all(is.finite(u))) return(u[ids])",
  "    if (is.numeric(u) && identical(names(u), ids) && all(is.finite(u))) return(u)")
cut18_witness_mutations$targets_axis_check_skipped <- lean_edit("checks.R", "lean_targets",
  "  if (ids_ok && length(ids) > 0L && identical(class(raw), c(\"ledgr_target\", \"numeric\"))) {",
  "  if (length(ids) > 0L && identical(class(raw), c(\"ledgr_target\", \"numeric\"))) {")
cut18_witness_mutations$sizing_stale_not_detected <- lean_edit("checks.R", "lean_sizing_evidence",
  "      return(if (stale) NULL else x)", "      return(x)")
cut18_witness_mutations$sizing_unavailable_on_plain_path <- lean_edit("checks.R", "lean_sizing_evidence",
  "    all(rc %in% .ledgr_sizing_reason_codes) && !any(rc == \"sizing_unavailable\")", "    all(rc %in% .ledgr_sizing_reason_codes)")
cut18_witness_mutations$targets_empty_helper_taken <- lean_edit("checks.R", "lean_targets",
  "  if (ids_ok && length(ids) > 0L && identical(class(raw), c(\"ledgr_target\", \"numeric\"))) {",
  "  if (ids_ok && identical(class(raw), c(\"ledgr_target\", \"numeric\"))) {")
cut18_witness_mutations$sizing_field_before_shape <- lean_edit("checks.R", "lean_sizing_evidence",
  "  id <- if (ok) x$instrument_id", "  id <- x$instrument_id")
cut18_witness_mutations$sizing_classed_column_taken <- lean_edit("checks.R", "lean_sizing_evidence",
  "    !is.object(x$instrument_id) && !is.object(x$requested_quantity) && !is.object(x$pre_floor_quantity) &&",
  "    TRUE &&")
cut18_witness_mutations$debug_payload_unchecked <- lean_edit("checks.R", "sig",
  "    list(class = class(e), message = conditionMessage(e), reason = e$reason, ids = e$instrument_ids,",
  "    list(class = class(e), message = conditionMessage(e), reason = e$reason, ids = NULL,")
cut18_witness_mutations$sizing_requested_unchecked <- lean_edit("checks.R", "lean_sizing_evidence",
  "    if (all(is.finite(x$rounded_quantity)) && all(is.finite(x$position_before)) && all(is.finite(x$requested_quantity)) &&",
  "    if (all(is.finite(x$rounded_quantity)) && all(is.finite(x$position_before)) &&")
if (nzchar(opt("mutation", ""))) stop("--mutation: the cut18 faults are rehosted by O6 (LDG-3292), not run here", call. = FALSE)

norm_cond <- function(e) {
  if (!inherits(e, "condition")) return(NULL)
  fields <- unclass(e); fields$trace <- NULL; fields$parent <- NULL
  # the called function, as an error message shows it (`Error in f()`); the
  # caller's argument expressions are internal variable names
  # (a witness's own `ns$f` or `ledgr:::f` access path is dropped)
  fields$call <- if (is.null(conditionCall(e))) NULL else sub(".*[$:]", "", paste(deparse(conditionCall(e)[[1L]]), collapse = " "))
  list(class = class(e), fields = fields[order(names(fields))], parent = norm_cond(e$parent))
}
outcome <- function(f) tryCatch(list(value = f()), error = function(e) list(error = norm_cond(e)))
cases <- list()
# fold: the call in the fold's form (dumped); pkg: the call in the package
# form (the pin call's arguments), compared here only.
case <- function(replacement, id, fold_call, pkg_call) cases[[length(cases) + 1L]] <<- list(replacement = replacement, id = id, fold = fold_call, pkg = pkg_call)

## R5: state field values and state patches ---------------------------------
# ledgr_strategy_state_validate_value() and ledgr_strategy_state_apply_values()
# (R/strategy-state.R), with the fast-path arguments of R/fold-loop.R:261-265, 690-692.
ids <- c("CCC", "AAA", "BBB"); ids_attr <- list(names = ids)
decl <- ns$ledgr_strategy_state_normalize(asset_state = list(above = FALSE, w = 0.5, tag = "x"),
                                          portfolio_state = list(k = 0L, x = 1.5, on = TRUE))
fields <- decl$fields; names(fields) <- vapply(fields, function(f) f$name, "")
defaults <- ns$ledgr_strategy_state_default_scalars(decl)
state0 <- ns$ledgr_strategy_state_defaults(decl, ids, default_scalars = defaults)
nmd <- function(v, n = ids) stats::setNames(v, n)
values <- list(
  asset_logical_named = list("above", nmd(c(TRUE, FALSE, TRUE))),
  asset_logical_na = list("above", nmd(c(NA, FALSE, TRUE))),
  asset_double_named = list("w", nmd(c(0.1, 0.2, 0.3))),
  asset_double_na = list("w", nmd(c(NA, 0.2, 0.3))),
  asset_double_nan = list("w", nmd(c(NaN, 0.2, 0.3))),
  asset_double_inf = list("w", nmd(c(Inf, 0.2, 0.3))),
  asset_character = list("tag", nmd(c("a", "b", "c"))),
  asset_broadcast_scalar = list("above", TRUE),
  asset_reordered_names = list("above", nmd(c(TRUE, FALSE, TRUE), rev(ids))),
  asset_unnamed_full = list("above", c(TRUE, FALSE, TRUE)),
  asset_partial_names = list("above", nmd(c(TRUE, FALSE), ids[1:2])),
  asset_wrong_type = list("above", nmd(c(1, 0, 1))),
  asset_classed = list("above", structure(nmd(c(TRUE, FALSE, TRUE)), class = "myclass")),
  asset_extra_attribute = list("above", structure(nmd(c(TRUE, FALSE, TRUE)), note = 1)),
  asset_integer_for_double = list("w", nmd(1:3)),
  portfolio_integer = list("k", 3L),
  portfolio_integer_na = list("k", NA_integer_),
  portfolio_double = list("x", 2.5),
  portfolio_double_nan = list("x", NaN),
  portfolio_logical = list("on", FALSE),
  portfolio_named_scalar = list("k", c(a = 3L)),
  portfolio_length_two = list("k", c(1L, 2L)),
  portfolio_double_for_integer = list("k", 3),
  portfolio_attribute = list("k", structure(3L, note = 1)))
for (nm in names(values)) local({
  f <- fields[[values[[nm]][[1L]]]]; v <- values[[nm]][[2L]]
  case("R5", paste0("value_", nm), function() ns$ledgr_strategy_state_validate_value(v, f, ids, axis_attr = ids_attr),
       function() ns$ledgr_strategy_state_validate_value(v, f, ids))
})
one_axis <- "AAA"
case("R5", "value_axis_one_named",
     function() ns$ledgr_strategy_state_validate_value(c(AAA = TRUE), fields$above, one_axis, axis_attr = list(names = one_axis)),
     function() ns$ledgr_strategy_state_validate_value(c(AAA = TRUE), fields$above, one_axis))
case("R5", "value_axis_empty",
     function() ns$ledgr_strategy_state_validate_value(stats::setNames(logical(), character()), fields$above, character(),
                                                        axis_attr = list(names = character())),
     function() ns$ledgr_strategy_state_validate_value(stats::setNames(logical(), character()), fields$above, character()))
# the fold's run-constant name check (R/fold-loop.R:263-265)
names_ok_of <- function(st) {
  sn <- names(st)
  length(sn) > 0L && !anyNA(sn) && all(nzchar(sn)) && !anyDuplicated(sn) && all(sn %in% names(fields))
}
st_names <- names(state0); names_ok <- names_ok_of(state0)
by_name <- function(...) { p <- list(...); p[st_names] }
full <- by_name(above = nmd(c(TRUE, TRUE, FALSE)), w = nmd(c(0.4, 0.5, 0.6)), tag = nmd(c("p", "q", "r")), k = 4L, x = 0.25, on = FALSE)
patches <- list(
  full_in_order = full,
  full_with_reset = by_name(above = nmd(c(NA, TRUE, FALSE)), w = nmd(c(0.4, NA, 0.6)), tag = nmd(c("p", NA, "r")), k = NA_integer_,
                            x = NA_real_, on = NA),
  subset = list(k = 7L),
  reordered = rev(full),
  broadcast = list(above = TRUE, w = 0.9),
  unknown_field = list(k = 1L, zzz = 2),
  duplicated_names = stats::setNames(list(1L, 2L), c("k", "k")),
  empty = list(),
  unnamed = list(1L),
  na_name = stats::setNames(list(1L), NA_character_),
  empty_name = stats::setNames(list(1L), ""),
  data_frame = data.frame(k = 1L),
  not_a_list = 5L,
  bad_value_type = list(k = "a"),
  bad_value_late = local({ p <- full; p$x <- "bad"; p }))
fold_patch <- function(state, u) ns$ledgr_strategy_state_apply_values(state, u, decl, ids, patch = TRUE, default_scalars = defaults,
  fields = fields, axis_attr = ids_attr, state_names = st_names, names_ok = names_ok)
for (nm in names(patches)) local({
  u <- patches[[nm]]
  case("R5", paste0("patch_", nm), function() fold_patch(state0, u),
       function() ns$ledgr_strategy_state_apply_values(state0, u, decl, ids, patch = TRUE, default_scalars = defaults))
})
renamed <- state0[rev(names(state0))]
case("R5", "patch_state_renamed", function() fold_patch(renamed, patches$full_in_order),
     function() ns$ledgr_strategy_state_apply_values(renamed, patches$full_in_order, decl, ids, patch = TRUE, default_scalars = defaults))

## R1: the risk plan and its post-risk and short checks ----------------------
# The fold's risk sequence (R/fold-loop.R:464-468): the plan's steps compiled
# once (ledgr_risk_compile_steps), the one risk application
# (ledgr_apply_risk_plan), the admissibility and short-exposure refusals, and
# in debug the post-risk quantity check; the value is the post-risk column.
plan_of <- function(...) ns$ledgr_risk_plan_compile(ledgr::ledgr_risk_chain(...), params = list())
risk_fold <- function(plan, sq, targets, held_n, equity, close, rid) {
  steps <- ns$ledgr_risk_compile_steps(plan)
  tq <- ns$ledgr_apply_risk_plan(sq, steps, equity, close, rid)
  ns$ledgr_availability_validate_post_risk(stats::setNames(tq, rid), targets)
  ns$ledgr_availability_validate_short_exposure(stats::setNames(tq, rid), held_n)
  if (debug) ns$ledgr_validate_post_risk_quantities(stats::setNames(tq, rid), length(rid))
  tq
}
risk_case <- function(id, plan, sq, held, equity, close, rid = ids) {
  targets <- stats::setNames(sq, rid); held_n <- stats::setNames(held, rid)
  f <- function() risk_fold(plan, sq, targets, held_n, equity, close, rid)
  case("R1", id, f, f)
}
mw <- function(w) ledgr::ledgr_risk_max_weight(w)
lo <- ledgr::ledgr_risk_long_only()
cl3 <- c(37.13, 101.7, 9.83)
risk_case("max_weight_binding", plan_of(mw(0.05)), c(5000, 3000, 80000), c(0, 0, 0), 1e6, cl3)
risk_case("max_weight_nonbinding", plan_of(mw(0.5)), c(50, 30, 800), c(0, 0, 0), 1e6, cl3)
risk_case("max_weight_bits", plan_of(mw(0.0731)), c(12345.678, 9876.54321, 31415.9265), c(0, 0, 0), 1234567.891, c(17.31, 3.0007, 0.3333))
risk_case("max_weight_negative_reducing_short", plan_of(mw(0.05)), c(-100, 3000, 0), c(-500, 0, 0), 1e6, cl3)
risk_case("max_weight_tiny_targets", plan_of(mw(0.05)), c(1e-9, -1e-9, 1e5), c(0, 0, 0), 1e6, cl3)
risk_case("max_weight_all_zero", plan_of(mw(0.05)), c(0, 0, 0), c(10, 0, 0), 1e6, cl3)
risk_case("max_weight_equity_zero", plan_of(mw(0.05)), c(5000, 0, 3), c(0, 0, 0), 0, cl3)
risk_case("max_weight_equity_negative", plan_of(mw(0.05)), c(5000, 0, 3), c(0, 0, 0), -10, cl3)
risk_case("max_weight_equity_na", plan_of(mw(0.05)), c(5000, 0, 3), c(0, 0, 0), NA_real_, cl3)
risk_case("max_weight_price_zero_on_target", plan_of(mw(0.05)), c(5000, 10, 3), c(0, 0, 0), 1e6, c(37.13, 0, 9.83))
risk_case("max_weight_price_na_on_zero_target", plan_of(mw(0.05)), c(5000, 0, 3), c(0, 0, 0), 1e6, c(37.13, NA, 9.83))
risk_case("long_only_clips", plan_of(lo), c(-5, 10, -1), c(0, 0, 0), 1e6, cl3)
risk_case("long_only_then_max_weight", plan_of(lo, mw(0.05)), c(-5000, 3000, 80000), c(0, 0, 0), 1e6, cl3)
risk_case("max_weight_then_long_only", plan_of(mw(0.05), lo), c(-5000, 3000, 80000), c(0, 0, 0), 1e6, cl3)
risk_case("order_long_only_first_bad_price", plan_of(lo, mw(0.05)), c(-50, 3000, 80000), c(0, 0, 0), 1e6, c(0, 101.7, 9.83))
risk_case("order_max_weight_first_bad_price", plan_of(mw(0.05), lo), c(-50, 3000, 80000), c(0, 0, 0), 1e6, c(0, 101.7, 9.83))
risk_case("short_refused_after_risk", plan_of(mw(0.5)), c(-10, 30, 800), c(0, 0, 0), 1e6, cl3)
risk_case("short_refused_two_ids", plan_of(mw(0.5)), c(-10, -20, 800), c(0, -5, 0), 1e6, cl3)
risk_case("reordered_axis", plan_of(mw(0.05)), c(5000, 3000, 80000), c(0, 0, 0), 1e6, cl3, rid = c("ZZZ", "AAA", "MMM"))
risk_case("one_instrument", plan_of(mw(0.05)), 80000, 0, 1e6, 9.83, rid = "AAA")
# The recorded value is lean_risk_steps' decline (NULL) of a step type setup
# never admits; the merged compiler has no decline.
case("R1", "steps_unsupported_type", function() ns$ledgr_risk_compile_steps(list(steps = list(list(type_id = "other")))),
     function() ns$ledgr_risk_compile_steps(list(steps = list(list(type_id = "other")))))
# R1|steps_param_reference: retargeted (dispositions.csv, CW-9); not produced.

## W4: the affordability scan's priority without a sort ----------------------
# ledgr_plan_affordability() as R/fold-plan.R:177-178 calls it, with the run's
# ID permutation (ledgr_plan_id_perm); package form: order() of the axis.
afford_case <- function(id, axis, cand_pos, cash_delta, blocked, generator, cash) {
  case("W4", id, function() ns$ledgr_plan_affordability(cash_delta, blocked, generator, axis[cand_pos], cash,
                                                          ns$ledgr_plan_id_perm(axis), cand_pos),
       function() ns$ledgr_plan_affordability(cash_delta, blocked, generator, axis[cand_pos], cash,
                                               order(enc2utf8(axis), method = "radix"), cand_pos))
}
ax <- c("ZETA", "alpha", "Beta", "B10", "B9", "caf\u00e9", "CAFE", "a")
afford_case("mixed_generators", ax, c(1L, 3L, 5L, 6L), c(500, -300, 200, -900), c(FALSE, FALSE, FALSE, FALSE), c(TRUE, FALSE, TRUE, FALSE), 400)
afford_case("insufficient_cash", ax, c(2L, 4L, 7L), c(-300, -200, -150), c(FALSE, FALSE, FALSE), c(FALSE, FALSE, FALSE), 400)
afford_case("blocked_generator", ax, c(8L, 2L, 6L), c(300, -500, -100), c(TRUE, FALSE, FALSE), c(TRUE, FALSE, FALSE), 200)
afford_case("all_generators", ax, c(6L, 1L, 4L), c(10, 20, 30), c(FALSE, FALSE, FALSE), c(TRUE, TRUE, TRUE), 0)
afford_case("no_generators", ax, 8:1, c(-10, -20, -30, -40, -50, -60, -70, -80), rep(FALSE, 8), rep(FALSE, 8), 250)
afford_case("tolerance_edge", ax, c(3L, 5L), c(-100, -1e-9), c(FALSE, FALSE), c(FALSE, FALSE), 100)
afford_case("one_candidate", ax, 7L, -50, FALSE, FALSE, 10)
afford_case("no_candidate", ax, integer(), numeric(), logical(), logical(), 10)
afford_case("missing_generator_flag", ax, c(1L, 2L, 3L), c(10, NA, -5), c(FALSE, FALSE, FALSE), c(TRUE, NA, FALSE), 100)
afford_case("large_axis_few_candidates", sprintf("I%04d", 1200:1), c(17L, 900L, 3L), c(-5, 7, -2), c(FALSE, FALSE, FALSE),
            c(FALSE, TRUE, FALSE), 6)

## R2: the cost steps -------------------------------------------------------------
# The run's resolver (ledgr_cost_resolver_from_model: the steps compiled
# once) called on the batch as R/fold-plan.R:142-143 calls it, which is
# ledgr_cost_model_resolve() on the compiled steps; package form: the merged
# resolve called directly with the resolver's compiled steps.
cost_case <- function(id, model, side, qty, open) {
  res <- ns$ledgr_cost_resolver_from_model(model)
  e <- environment(res)
  case("R2", id, function() if (length(qty) == 0L) list(price = numeric(), fee = numeric()) else res(side, qty, open),
       function() ns$ledgr_cost_model_resolve(side, qty, open, steps = e$steps, price_round_digits = e$price_round_digits))
}
sd <- c(1L, -1L, 1L, -1L); qt <- c(120, 35.5, 7, 1e4); op <- c(37.13, 101.7, 9.83, 0.012345)
chain <- ledgr::ledgr_cost_chain
cost_case("zero", ledgr::ledgr_cost_zero(), sd, qt, op)
cost_case("spread", ledgr::ledgr_cost_spread_bps(10), sd, qt, op)
cost_case("fixed", ledgr::ledgr_cost_fixed_fee(1), sd, qt, op)
cost_case("notional", ledgr::ledgr_cost_notional_bps_fee(5), sd, qt, op)
cost_case("chain_slice2", chain(ledgr::ledgr_cost_spread_bps(10), ledgr::ledgr_cost_fixed_fee(1), ledgr::ledgr_cost_notional_bps_fee(5)), sd, qt, op)
cost_case("notional_before_fixed", chain(ledgr::ledgr_cost_spread_bps(10), ledgr::ledgr_cost_notional_bps_fee(5), ledgr::ledgr_cost_fixed_fee(1)), sd, qt, op)
cost_case("repeated_spread", chain(ledgr::ledgr_cost_spread_bps(7), ledgr::ledgr_cost_spread_bps(13)), sd, qt, op)
cost_case("repeated_fixed_order_sensitive", chain(ledgr::ledgr_cost_fixed_fee(1), ledgr::ledgr_cost_fixed_fee(2^-53),
                                                  ledgr::ledgr_cost_fixed_fee(2^-53)), sd, qt, op)
cost_case("empty_batch", chain(ledgr::ledgr_cost_spread_bps(10), ledgr::ledgr_cost_fixed_fee(1)), integer(), numeric(), numeric())
cost_case("rounding_boundary", ledgr::ledgr_cost_spread_bps(3), c(1L, -1L), c(1, 1), c(12.345678905, 98.765432105))
cost_case("overflow_quantity", ledgr::ledgr_cost_notional_bps_fee(5), 1L, 1e308, 1e10)
cost_case("negative_price_spread", ledgr::ledgr_cost_spread_bps(30000), sd, qt, op)
# R2|steps_foreign_resolver: retargeted (dispositions.csv, CW-13); not produced.

## R3: the strategy's targets ---------------------------------------------------
# ledgr_validate_strategy_targets() with R/fold-loop.R:415's fast-path
# arguments (axis_ok, axis_attr); package form: (raw, ids, allow_empty = TRUE).
tgt_case <- function(id, raw, axis = ids) {
  case("R3", id, function() ns$ledgr_validate_strategy_targets(raw, axis, allow_empty = TRUE, axis_ok = ns$ledgr_targets_axis_ok(axis),
                                                                axis_attr = list(names = axis)),
       function() ns$ledgr_validate_strategy_targets(raw, axis, allow_empty = TRUE))
}
hctx <- list(universe = ids, close = nmd(c(37.13, 101.7, 9.83)), equity = 1e6, position = nmd(c(10, 0, 0)),
             holding_value = nmd(c(371.3, 0, 0)), buyable = nmd(c(TRUE, TRUE, TRUE)), member = nmd(c(TRUE, TRUE, TRUE)))
helper <- ledgr::ledgr_target_rebalance(hctx, weights = nmd(c(0.2, 0.3, 0.1)), invest_fraction = 0.9)
retag <- function(x, f) { y <- x; f(y) }
tgt_case("plain_in_order", nmd(c(1, 2, 3)))
tgt_case("plain_integer_in_order", nmd(1:3))
tgt_case("plain_reordered", nmd(c(1, 2, 3))[c(2, 3, 1)])
tgt_case("plain_unnamed", c(1, 2, 3))
tgt_case("plain_nan", nmd(c(1, NaN, 3)))
tgt_case("plain_extra_attribute", structure(nmd(c(1, 2, 3)), note = 1))
tgt_case("helper_in_order", helper)
tgt_case("helper_reordered", retag(helper, function(y) { u <- unclass(y)[c(2, 3, 1)]; attributes(u) <- c(attributes(unclass(y))[setdiff(names(attributes(unclass(y))), "names")], list(names = ids[c(2, 3, 1)])); class(u) <- class(y); u }))
tgt_case("helper_nan", retag(helper, function(y) { y[[2L]] <- NaN; y }))
tgt_case("helper_extra_class", retag(helper, function(y) { class(y) <- c("mine", class(y)); y }))
tgt_case("helper_missing_instrument", retag(helper, function(y) y[1:2]))
tgt_case("helper_integer_payload", retag(helper, function(y) { u <- unclass(y); storage.mode(u) <- "integer"; class(u) <- c("ledgr_target", "integer"); u }))
tgt_case("signal_intermediate", structure(nmd(c(1, 0, 1)), class = c("ledgr_signal", "numeric")))
tgt_case("extra_instrument", c(nmd(c(1, 2, 3)), ZZZ = 4))
tgt_case("duplicate_names", stats::setNames(c(1, 2, 3), c("CCC", "AAA", "AAA")))
tgt_case("character_targets", nmd(c("1", "2", "3")))
tgt_case("list_targets", as.list(nmd(c(1, 2, 3))))
tgt_case("empty_axis_empty_targets", stats::setNames(numeric(), character()), axis = character())
tgt_case("axis_invalid_duplicates", stats::setNames(c(1, 2), c("A", "A")), axis = c("A", "A"))
tgt_case("helper_empty_axis", ledgr::ledgr_target(numeric(), universe = character(), origin = "review"), axis = character())
tgt_case("helper_axis_invalid", stats::setNames(structure(c(1, 2), class = c("ledgr_target", "numeric")), c("A", "A")), axis = c("A", "A"))

## R4: the sizing evidence --------------------------------------------------------
# ledgr_validate_sizing_evidence() as R/fold-loop.R:422 calls it (the same
# arguments as the package form).
ev0 <- attr(helper, "sizing_evidence")
tg0 <- ns$ledgr_validate_strategy_targets(helper, ids, allow_empty = TRUE)
pos0 <- as.numeric(hctx$position); mk0 <- as.numeric(hctx$close)
ev_case <- function(id, x, targets = tg0, position = pos0, mark = mk0) {
  f <- function() ns$ledgr_validate_sizing_evidence(x, targets = targets, context_ids = ids, position = position, mark = mark)
  case("R4", id, f, f)
}
ev_mod <- function(f) { y <- ev0; f(y) }
ev_case("valid", ev0)
ev_case("null", NULL)
ev_case("stale_rounded", ev0, targets = local({ t <- tg0; t[[1L]] <- t[[1L]] + 1; t }))
ev_case("stale_position", ev0, position = pos0 + c(1, 0, 0))
ev_case("stale_price", ev0, mark = mk0 * 1.01)
ev_case("stale_unevidenced", ev_mod(function(y) { for (f in names(y)) y[[f]] <- y[[f]][1:2]; y }))
ev_case("zero_rows", ev_mod(function(y) { for (f in names(y)) y[[f]] <- y[[f]][0]; y }), targets = stats::setNames(pos0, ids))
ev_case("wrong_class", ev_mod(function(y) { class(y) <- "list"; y }))
ev_case("fields_reordered", ev_mod(function(y) y[rev(names(y))]))
ev_case("length_mismatch", ev_mod(function(y) { y$price <- y$price[1:2]; y }))
ev_case("id_na", ev_mod(function(y) { y$instrument_id[[2L]] <- NA_character_; y }))
ev_case("id_empty", ev_mod(function(y) { y$instrument_id[[2L]] <- ""; y }))
ev_case("id_duplicated", ev_mod(function(y) { y$instrument_id[[2L]] <- y$instrument_id[[1L]]; y }))
ev_case("id_outside_axis", ev_mod(function(y) { y$instrument_id[[2L]] <- "ZZZ"; y }))
ev_case("field_not_numeric", ev_mod(function(y) { y$price <- as.character(y$price); y }))
ev_case("reason_na", ev_mod(function(y) { y$reason_code[[1L]] <- NA_character_; y }))
ev_case("reason_unknown", ev_mod(function(y) { y$reason_code[[1L]] <- "made_up"; y }))
ev_case("requested_nan", ev_mod(function(y) { y$requested_quantity[[1L]] <- NaN; y }))
ev_case("rounded_infinite", ev_mod(function(y) { y$rounded_quantity[[1L]] <- Inf; y }))
ev_case("priced_row_without_price", ev_mod(function(y) { y$price[[1L]] <- 0; y }))
ev_case("unavailable_row_valid", ev_mod(function(y) { y$reason_code[[3L]] <- "sizing_unavailable"; y$requested_quantity[[3L]] <- NA;
  y$pre_floor_quantity[[3L]] <- NA; y$price[[3L]] <- NA; y }))
ev_case("unavailable_row_with_price", ev_mod(function(y) { y$reason_code[[3L]] <- "sizing_unavailable"; y$requested_quantity[[3L]] <- NA;
  y$pre_floor_quantity[[3L]] <- NA; y }))
ev_case("unavailable_row_with_quantities", ev_mod(function(y) { y$reason_code[[3L]] <- "sizing_unavailable"; y$price[[3L]] <- NA; y }))

ev_case("atomic_numeric", 1)
ev_case("atomic_character", "bad")
ev_case("atomic_logical", TRUE)
ev_case("zero_length_numeric", numeric())
ev_case("empty_list_classed", structure(list(), class = "ledgr_sizing_evidence"))
ev_case("container_extra_class", ev_mod(function(y) { class(y) <- c("mine", "ledgr_sizing_evidence"); y }))
# a column whose `[` method changes what the pin's subset sees (accepted only by a lean path that skips the subset)
`[.review_quantity` <- function(x, i) NA_real_
ev_one <- structure(list(instrument_id = "AAA", requested_quantity = structure(0, class = "review_quantity"),
  pre_floor_quantity = 0, rounded_quantity = 0, price = NA_real_, position_before = 0, reason_code = "sizing_zero_target"),
  class = "ledgr_sizing_evidence")
ev_case("column_subset_dispatch", ev_one, targets = c(0, 0, 0), position = c(0, 0, 0))
ev_case("column_classed_plain", ev_mod(function(y) { y$price <- structure(y$price, class = "plain_units"); y }))

## DBG: retired with the deleted debug comparator (dispositions.csv); not produced.

## run ---------------------------------------------------------------------------
manifest <- utils::read.csv(file.path(here, "cut18_witness_cases.csv"), stringsAsFactors = FALSE)
disp_file <- opt("dispositions", file.path(here, "evidence", "ldg3285", "dispositions.csv"))
disp <- utils::read.csv(disp_file, stringsAsFactors = FALSE, colClasses = "character")
gone <- disp$id[disp$kind == "case" & disp$disposition %in% c("retarget", "retire_harness_only")]
listed <- setdiff(paste(manifest$replacement, manifest$case, sep = "|"), gone)
# a grid case the dispositions retire or retarget is not produced (amendment_ws49b (3):
# R1|steps_unsupported_type stays in the grid as the record's subject)
cases <- Filter(function(k) !paste(k$replacement, k$id, sep = "|") %in% gone, cases)
ids_grid <- vapply(cases, function(k) paste(k$replacement, k$id, sep = "|"), "")
pin <- if (nzchar(opt("pin", ""))) readRDS(opt("pin")) else NULL
dumped <- list()
rows <- list()
for (k in cases) {
  key <- paste(k$replacement, k$id, sep = "|")
  a <- outcome(k$fold); b <- outcome(k$pkg)
  dumped[[key]] <- a
  rows[[length(rows) + 1L]] <- data.frame(replacement = k$replacement, case = k$id, debug = as.integer(debug),
    outcome = if (is.null(a$error)) "value" else paste0("refusal: ", a$error$class[[1L]]),
    fold_identical_pin = if (is.null(pin)) NA else identical(a, pin[[key]]),
    package_form_identical_pin = if (is.null(pin)) NA else identical(b, pin[[key]]),
    stringsAsFactors = FALSE)
}
dump_dir <- file.path(opt("dump"), "cut18")
dir.create(dump_dir, recursive = TRUE, showWarnings = FALSE)
saveRDS(dumped, file.path(dump_dir, sprintf("cut18_lean_d%d.rds", as.integer(debug))))
res <- do.call(rbind, rows)
utils::write.csv(res, opt("out"), row.names = FALSE)
missing <- setdiff(listed, ids_grid)
extra <- setdiff(ids_grid, listed)
dup <- unique(ids_grid[duplicated(ids_grid)])
cat(sprintf("%d cases (debug %d); %d retired or retargeted not produced; manifest missing %d, unlisted %d, duplicated %d\n",
            length(cases), as.integer(debug), length(gone), length(missing), length(extra), length(dup)))
if (!is.null(pin)) {
  cat(sprintf("against the record: fold form %d differ, package form %d differ\n",
              sum(!res$fold_identical_pin), sum(!res$package_form_identical_pin)))
  bad <- res[!res$fold_identical_pin | !res$package_form_identical_pin, ]
  if (nrow(bad)) print(bad, row.names = FALSE)
}
if (length(missing)) cat("missing:", missing, "\n")
if (length(extra)) cat("unlisted:", extra, "\n")
if (exists("o6_reached", mode = "function")) cat("O6 REACHED:", o6_reached(), "\n")
quit(status = if (!length(missing) && !length(extra) && !length(dup)) 0L else 1L)
