# LDG-3292 item 6, dispatch witness: loop_dispatch.R's cases (Cut 15
# decision 2, the state view's fast path), shared by the pin capture
# (i6_pin_extra.R) and the candidate check (i6_dispatch.R). Needs `ns`.
#
# Two workloads (declared state or none: every fold's view takes the fast
# side) compared by their fills; nine direct inputs on both sides of the
# predicate and at its boundaries; two inputs outside its upstream guarantee
# (the fold never passes them), on which the fast side differs from the
# pin's copy.
i6d_bars <- function() {
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * (0:11)
  rows <- lapply(c(A = 30, B = 45), function(px) px * (1 + 0.05 * sin(seq_along(dates))))
  do.call(rbind, lapply(names(rows), function(id) data.frame(instrument_id = id, ts_utc = dates, open = rows[[id]],
    high = rows[[id]] * 1.01, low = rows[[id]] * 0.99, close = rows[[id]], volume = 100, stringsAsFactors = FALSE)))
}
i6d_strategy <- function(declared) {
  s <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["A"]] <- if (substr(ctx$ts_utc, 9L, 10L) > "07") 1 else 0
    if (DECLARED) ledgr::ledgr_strategy_result(targets, n = 1L, flag = ctx$state$flag) else targets
  }
  body(s) <- do.call(substitute, list(body(s), list(DECLARED = declared)))
  environment(s) <- ns
  s
}
i6d_workloads <- list(declared_state = list(declared = TRUE, expect = c(TRUE, FALSE)),
                      no_declared_state = list(declared = FALSE, expect = c(TRUE, FALSE)))
i6d_run <- function(db, id, w) {
  snapshot <- ledgr::ledgr_snapshot_open(db, "dispatch", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot))
  exp <- ledgr::ledgr_experiment(snapshot, i6d_strategy(w$declared), opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), portfolio_state = if (w$declared) list(n = 0L) else list(),
    asset_state = if (w$declared) list(flag = FALSE) else list())
  bt <- ledgr::ledgr_run(exp, run_id = paste0("dispatch-", id))
  on.exit(close(bt), add = TRUE)
  as.data.frame(ledgr::ledgr_results(bt, "fills"))[, c("instrument_id", "ts_utc", "side", "qty", "price")]
}
i6d_direct <- list(
  named_atomic = list(above = c(A = TRUE, B = FALSE), n = 3L),
  named_empty = stats::setNames(list(), character()),
  named_with_list_field = list(a = list(1, 2), b = "x"),
  named_with_blank_name = stats::setNames(list(1, 2), c("a", "")),
  unnamed = list(1, 2),
  empty_unnamed = list(),
  extra_attribute = structure(list(a = 1), note = "x"),
  classed = structure(list(a = 1), class = "foo"),
  not_a_list = c(a = 1))
i6d_expect_fast <- c(named_atomic = TRUE, named_empty = TRUE, named_with_list_field = TRUE, named_with_blank_name = TRUE,
                     unnamed = FALSE, empty_unnamed = FALSE, extra_attribute = FALSE, classed = FALSE, not_a_list = FALSE)
`[.ldgr_review_atomic` <- function(x, ...) 99
i6d_outside <- list(pairlist = pairlist(a = 1), classed_field = list(a = structure(1, class = "ldgr_review_atomic")))
i6d_caught <- function(expr) tryCatch(expr, error = function(e) list(class(e), conditionMessage(e)))
