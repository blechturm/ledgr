# The fold probe's own checks (LDG-3291; seam seed v3 Section 4.2; LDG-3286
# inventory rows R198 and R199). Every block runs in whichever debug mode the
# process loaded; the suite runs once with LEDGR_INTERNAL_DEBUG=1 and once
# with 0.

probe_ns <- asNamespace("ledgr")

probe_bars <- function() {
  data.frame(
    instrument_id = rep(c("AAA", "BBB"), each = 5),
    ts_utc = rep(as.POSIXct("2020-01-06 21:00:00", tz = "UTC") + 86400 * 0:4, 2),
    open = c(10:14, 20:24), high = c(10:14, 20:24), low = c(10:14, 20:24),
    close = c(10:14, 20:24), volume = 100
  )
}

# One AAA bought on the first pulse and two more on the third: two fills.
probe_buy <- function(ctx, params) {
  target <- ctx$flat()
  target[["AAA"]] <- if (as.integer(substr(ctx$ts_utc, 9, 10)) < 8L) 1 else 3
  target
}

probe_experiment <- function(strategy = probe_buy, env = parent.frame()) {
  snapshot <- ledgr_snapshot_from_df(probe_bars(), db_path = tempfile(fileext = ".duckdb"))
  withr::defer(ledgr_snapshot_close(snapshot), envir = env)
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
}

# The run's result tables, without the run-specific identifiers.
probe_run <- function(exp, run_id) {
  bt <- ledgr_run(exp, run_id = run_id)
  on.exit(close(bt), add = TRUE)
  ledger <- as.data.frame(ledgr_results(bt, "ledger"))
  ledger$event_id <- NULL
  ledger$run_id <- NULL
  list(fills = as.data.frame(ledgr_results(bt, "fills")), equity = as.data.frame(ledgr_results(bt, "equity")),
       ledger = ledger)
}

probe_next_col <- quote(next_col <- if (i < n_pulse) pulse_cols[[i + 1L]] else col + 1L)

testthat::test_that("[fold probe] a wrong specification refuses before any run", {
  err <- "ledgr_test_probe_error"
  # a renamed closure, an anchor that matches nothing, an anchor that matches twice, an unknown scope
  testthat::expect_error(ledgr_test_fold_probe(wrap = list(p4_applied = list())), "p4_applied", class = err)
  testthat::expect_error(ledgr_test_fold_probe(mark = list(list(where = "p3_plan", after = quote(next_col <- 0L)))),
                         "matches 0 time", class = err)
  testthat::expect_error(ledgr_test_fold_probe(mark = list(list(where = "loop_publish", after = quote(tick())))),
                         "matches 2 time", class = err)
  testthat::expect_error(ledgr_test_fold_probe(replace = list(list(where = "<nowhere>", old = quote(bound <- 65536L),
                                                                   new = quote(bound <- 1L)))), "<nowhere>", class = err)
  testthat::expect_error(ledgr_test_fold_probe(mark = list(list(where = "p3_plan", afterr = probe_next_col))),
                         "unknown field", class = err)
  testthat::expect_error(ledgr_test_fn_probe("ledgr_lot_simplest"), "ledgr_lot_simplest", class = err)
  testthat::expect_error(ledgr_test_fn_probe(c("ledgr_lot_simple", "ledgr_lot_general"),
                                             mark = list(list(after = quote(comp <- 0)))), "matches 0 time", class = err)
  # a declared multiplicity builds
  rec <- ledgr_test_fold_probe(mark = list(list(id = "tick", where = "loop_publish", after = quote(tick()), n = 2L)))
  testthat::expect_s3_class(rec, "ledgr_test_probe_record")
  # the check refuses an unentered seat, an unlisted site and an unknown one
  testthat::expect_error(ledgr_test_probe_check(rec, fired = "tick"), "never entered", class = err)
  testthat::expect_error(ledgr_test_probe_check(rec), "neither", class = err)
  testthat::expect_error(ledgr_test_probe_check(rec, fired = c("tick", "tock")), "Unknown", class = err)
})

testthat::test_that("[fold probe] a no-action probe gives the unmocked seat's results and condition", {
  exp <- probe_experiment()
  failing <- probe_experiment(function(ctx, params) {
    if (as.integer(substr(ctx$ts_utc, 9, 10)) == 8L) stop("strategy exploded")
    ctx$flat()
  })
  reference <- probe_run(exp, "reference")
  refused <- tryCatch(ledgr_run(failing, run_id = "refused"), error = function(e) e)
  closures <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance", "grow", "run_loop",
                "loop_expand", "loop_publish", "settle", "pulse_context")
  rec <- ledgr_test_fold_probe(wrap = stats::setNames(rep(list(list()), length(closures)), closures),
                               result = c("next_event_seq", "equity_facts"))
  testthat::expect_identical(probe_run(exp, "probed"), reference)
  ledgr_test_probe_check(rec, fired = setdiff(closures, c("grow", "settle")), silent = c("grow", "settle"),
    counts = c(run_loop = 1L, p1_value = 5L, p2_decide = 5L, p3_plan = 5L, p4_apply = 5L, p5_commit = 5L,
               e_advance = 5L, pulse_context = 5L, loop_publish = 1L))
  # Each invocation returned exactly once: every wrapper ran its original closure.
  testthat::expect_true(all(ledgr_test_probe_invocations(rec)$outcome == "exit"))
  testthat::expect_identical(rec$results[[1L]]$next_event_seq, 3L)
  testthat::expect_identical(rec$results[[1L]]$equity_facts$cash, reference$equity$cash)
  # The same condition class and message, and the seat's state unwound.
  got <- tryCatch(ledgr_run(failing, run_id = "refused-probed"), error = function(e) e)
  testthat::expect_identical(class(got), class(refused))
  testthat::expect_identical(gsub("refused-probed", "refused", conditionMessage(got), fixed = TRUE),
                             conditionMessage(refused))
  testthat::expect_identical(rec$entries, 2L)
  testthat::expect_length(rec$slot$stack, 0L)
})

testthat::test_that("[fold probe] a wrap, a mark and a replace each fire on a trading run", {
  exp <- probe_experiment()
  reference <- probe_run(exp, "reference")
  rec <- ledgr_test_fold_probe(
    wrap = list(p4_apply = list(observe = c("cash", "nf"), callbacks = list(fcap = function(frame) frame$fcap))),
    replace = list(list(id = "fcap", where = "<envelope>", old = quote(fcap <- 1024L), new = quote(fcap <- 1L))),
    mark = list(list(id = "next_col", where = "p3_plan", after = probe_next_col, observe = "next_col"))
  )
  testthat::expect_identical(probe_run(exp, "fired"), reference)
  ledgr_test_probe_check(rec, fired = c("p4_apply", "fcap", "next_col"),
                         counts = c(p4_apply = 5L, fcap = 1L, next_col = 2L))
  exits <- ledgr_test_probe_events(rec, "p4_apply", "exit")
  testthat::expect_identical(vapply(exits, function(ev) ev$observed$nf, integer(1)), c(1L, 1L, 2L, 2L, 2L))
  testthat::expect_identical(vapply(exits, function(ev) ev$observed$cash, numeric(1)), c(989, 989, 963, 963, 963))
  # The lowered fill capacity (1) doubled at the second fill.
  testthat::expect_identical(vapply(exits, function(ev) ev$callbacks$fcap, integer(1)), c(1L, 1L, 2L, 2L, 2L))
  marks <- ledgr_test_probe_events(rec, "next_col", "mark")
  testthat::expect_identical(vapply(marks, function(ev) ev$i, integer(1)), c(1L, 3L))
  testthat::expect_identical(vapply(marks, function(ev) ev$invocation, integer(1)), c(1L, 3L))
  testthat::expect_identical(vapply(marks, function(ev) as.integer(ev$observed$next_col), integer(1)), c(2L, 4L))
})

testthat::test_that("[fold probe] observations are frozen; a live environment refuses", {
  exp <- probe_experiment()
  err <- "ledgr_test_probe_error"
  live_observed <- function() {
    ledgr_test_fold_probe(wrap = list(p1_value = list(observe = "live")))
    ledgr_run(exp, run_id = "live")
  }
  testthat::expect_error(live_observed(), "`live`.*not a frozen value", class = err)
  live_returned <- function() {
    ledgr_test_fold_probe(wrap = list(p1_value = list(callbacks = list(live = function(frame) frame$live))))
    ledgr_run(exp, run_id = "live-callback")
  }
  testthat::expect_error(live_returned(), "callback `live`", class = err)
  rec <- ledgr_test_fold_probe(wrap = list(p1_value = list(observe = list(live = ledgr_test_probe_env_snapshot))))
  probe_run(exp, "snapshot")
  ledgr_test_probe_check(rec, fired = "p1_value", counts = c(p1_value = 5L))
  events <- ledgr_test_probe_events(rec, "p1_value")
  testthat::expect_s3_class(events[[1L]]$observed$live, "ledgr_test_env_snapshot")
  # The envelope's `live` changed after each capture; the earlier snapshots did not.
  stages <- vapply(events, function(ev) ev$observed$live$cur_stage, character(1))
  testthat::expect_identical(stages[1:2], c("fold", "valuation"))
  testthat::expect_true(is.na(events[[1L]]$observed$live$cur_ts))
  # A nested source mutated after capture leaves the snapshot unchanged.
  source <- new.env()
  source$inner <- new.env()
  source$inner$x <- c(a = 1)
  source$v <- list(1, 2)
  snap <- ledgr_test_probe_env_snapshot(source)
  source$inner$x[["a"]] <- 2
  source$v[[1L]] <- 9
  testthat::expect_identical(snap$inner$x, c(a = 1))
  testthat::expect_identical(snap$v, list(1, 2))
  testthat::expect_error(ledgr_test_probe_env_snapshot(list(f = function() 1)), "not a frozen value", class = err)
})

testthat::test_that("[fold probe] a wrapper forces and keeps the original closure", {
  spec <- ledgr_test_probe_spec(wrap = list(f = list()))
  rec <- ledgr_test_probe_record_new(spec)
  hooks <- ledgr_test_probe_hooks(function() rec)
  frame <- new.env()
  evalq(f <- function(i) i * 2, frame)
  wrap <- as.call(list(as.name("<-"), as.name("f"),
                       as.call(list(hooks$wrap, "f", as.name("f"), quote(environment())))))
  eval(wrap, frame)
  # An unforced capture would resolve `f` to the wrapper and recurse.
  testthat::expect_identical(frame$f(3), 6)
  testthat::expect_identical(vapply(rec$events, function(ev) ev$phase, character(1)), c("enter", "exit"))
  testthat::expect_identical(rec$events[[1L]]$i, 3L)
  testthat::expect_error(eval(wrap, frame), "not the original closure", class = "ledgr_test_probe_error")
  other <- new.env()
  evalq(g <- function(i) i, other)
  testthat::expect_error(hooks$wrap("f", other$g, frame), "environment", class = "ledgr_test_probe_error")
})

testthat::test_that("[fold probe] an error is recorded, propagates unchanged and the seat is restored", {
  exp <- probe_experiment()
  reference <- probe_run(exp, "reference")
  original <- get("ledgr_fold_envelope", envir = probe_ns)
  actionable <- quote(actionable <- which(abs(tq - pos) > act_tol))
  faulted <- function() {
    rec <- ledgr_test_fold_probe(
      wrap = list(p3_plan = list(observe = "processed"), run_loop = list()),
      replace = list(list(id = "fault", where = "p3_plan", old = actionable, new = list(
        quote(if (i == 3L) rlang::abort("injected fault", class = "ledgr_test_probe_fault")), actionable)))
    )
    testthat::expect_error(ledgr_run(exp, run_id = "faulted"), "injected fault", class = "ledgr_test_probe_fault")
    rec
  }
  rec <- faulted()
  testthat::expect_identical(get("ledgr_fold_envelope", envir = probe_ns), original)
  testthat::expect_length(rec$slot$stack, 0L)
  ledgr_test_probe_check(rec, fired = c("p3_plan", "run_loop", "fault"),
                         counts = c(p3_plan = 3L, run_loop = 1L, fault = 3L))
  errors <- ledgr_test_probe_events(rec, phase = "error")
  testthat::expect_identical(vapply(errors, function(ev) ev$site, character(1)), c("p3_plan", "run_loop"))
  testthat::expect_true(all(vapply(errors, function(ev) "ledgr_test_probe_fault" %in% ev$error$class, logical(1))))
  testthat::expect_identical(errors[[1L]]$i, 3L)
  testthat::expect_identical(errors[[1L]]$observed$processed, 2L)
  inv <- ledgr_test_probe_invocations(rec)
  testthat::expect_identical(inv$outcome[inv$scope == "p3_plan"], c("exit", "exit", "error"))
  testthat::expect_identical(probe_run(exp, "after"), reference)
})

testthat::test_that("[fold probe] the cache follows the source; a probe built before a mutation refuses", {
  exp <- probe_experiment()
  ledgr_test_probe_state$cache <- list()
  spec_wrap <- list(e_advance = list(observe = "processed"))
  build <- function() ledgr_test_fold_probe(wrap = spec_wrap)$cache
  testthat::expect_identical(build(), "miss")
  testthat::expect_identical(build(), "hit")
  capacity <- list(list(where = "<envelope>", old = quote(capacity <- as.integer(max_events)), new = quote(capacity <- 0L)))
  mutated <- function() {
    ledgr_test_mutate("ledgr_fold_envelope_plain", replace = capacity)
    # The unmocked seat runs the mutation in both debug settings.
    testthat::expect_error(ledgr_run(exp, run_id = "mutated-seat"), class = "ledgr_event_buffer_capacity_exceeded")
    rec <- ledgr_test_fold_probe(wrap = spec_wrap)
    testthat::expect_identical(rec$cache, "invalidated")
    testthat::expect_error(ledgr_run(exp, run_id = "mutated"), class = "ledgr_event_buffer_capacity_exceeded")
    rec
  }
  rec <- mutated()
  ledgr_test_probe_check(rec, silent = "e_advance")
  stale <- function() {
    ledgr_test_fold_probe(wrap = spec_wrap)
    ledgr_test_mutate("ledgr_fold_envelope_plain", replace = capacity)
    ledgr_run(exp, run_id = "stale")
  }
  testthat::expect_error(stale(), "Stale fold probe", class = "ledgr_test_probe_error")
})

testthat::test_that("[fold probe] the top-level-function probe records invocations, kinds and marks", {
  start <- probe_ns$ledgr_lot_book(2L)
  start$realized_pnl <- 5
  start$realized_comp <- 1e-13
  step <- list(id = "step", after = quote(comp <- (t - realized) - y))
  kernels <- c("ledgr_lot_simple", "ledgr_lot_general")
  fill <- function() {
    rec <- ledgr_test_fn_probe(kernels, mark = list(step))
    probe_ns$ledgr_lot_fill(start, 1L, 1L, 1, 10)
    testthat::expect_error(ledgr_test_fn_probe(kernels), "already probed", class = "ledgr_test_probe_error")
    rec
  }
  rec <- fill()
  inv <- ledgr_test_probe_invocations(rec)
  testthat::expect_identical(inv$scope, kernels)
  testthat::expect_identical(inv$kind, c("NULL", "result"))
  testthat::expect_identical(inv$marks, c(0L, 1L))
  ledgr_test_probe_check(rec, fired = "step", counts = c(step = 1L))
  # A replace in one function's scope: the opening guard removed (R132's M6).
  guarded <- quote(if (consuming[[k]]) {
    y <- realized_delta[[k]] - comp
    t <- realized + y
    comp <- (t - realized) - y
    realized <- t
  })
  m6 <- function() {
    rec <- ledgr_test_fn_probe(kernels, mark = list(step), replace = list(list(
      id = "m6", where = "ledgr_lot_general", old = guarded, new = as.list(guarded[[3L]])[-1L])))
    opened <- probe_ns$ledgr_lot_opening(start, c(1L, 2L), c(3, -1.5), c(10, -2))
    list(rec = rec, opened = opened)
  }
  got <- m6()
  ledgr_test_probe_check(got$rec, fired = c("m6", "step"), counts = c(m6 = 2L, step = 2L))
  inv <- ledgr_test_probe_invocations(got$rec)
  testthat::expect_identical(inv$marks[inv$scope == "ledgr_lot_general"], 2L)
  testthat::expect_false(identical(got$opened$book$realized_comp, start$realized_comp))
})

testthat::test_that("[R199] the fold reaches ledgr_carrier_plan with debug on only; the guard's debug branch is the one that runs", {
  debug <- get(".ledgr_debug", envir = probe_ns)
  exp <- probe_experiment()
  reference <- probe_run(exp, "reference")
  # CW-11's control: a stop in the guard's debug branch fails the fold with
  # debug on and leaves the outputs unchanged with debug off.
  control <- function() {
    ledgr_test_mutate("ledgr_plan_result", replace = list(list(
      old = quote(if (.ledgr_debug) ledgr_carrier_plan(x, context_pos, actionable_k, n_ids) else x),
      new = quote(if (.ledgr_debug) { # nolint: brace_linter. A mutation pattern: its layout is the fixture.
        stop("control: never reached with debug off")
        ledgr_carrier_plan(x, context_pos, actionable_k, n_ids)
      } else x))))
    if (debug) {
      testthat::expect_error(ledgr_run(exp, run_id = "control"), "control: never reached with debug off", fixed = TRUE)
    } else {
      testthat::expect_identical(probe_run(exp, "control"), reference)
    }
  }
  control()
  # The pass-through counter: one call per planned pulse with debug on, none off.
  calls <- 0L
  carrier_plan <- get("ledgr_carrier_plan", envir = probe_ns)
  testthat::local_mocked_bindings(ledgr_carrier_plan = function(...) {
    calls <<- calls + 1L
    carrier_plan(...)
  }, .package = "ledgr")
  rec <- ledgr_test_fold_probe(mark = list(list(id = "planned", where = "p3_plan", after = probe_next_col)))
  testthat::expect_identical(probe_run(exp, "counted"), reference)
  ledgr_test_probe_check(rec, fired = "planned", counts = c(planned = 2L))
  testthat::expect_identical(calls, if (debug) 2L else 0L)
})
