# Cut 46 (LDG-3339): the measured cases of the cut on one installed build.
# Each case is a small synthetic run; the result is one row per case in
# cases.csv in the output directory. Run once per build and debug mode, then
# compare the two CSVs.
#   Rscript dev/bench/v0_2_3_cut46_carried_opening/run_cases.R <library> <repo root> <debug 0|1> <output dir>
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 4L)
Sys.setenv(LEDGR_INTERNAL_DEBUG = a[[3L]])
suppressPackageStartupMessages(library(ledgr, lib.loc = a[[1L]]))
ns <- asNamespace("ledgr")
source(file.path(a[[2L]], "tests", "testthat", "helper-data.R"))
dir.create(a[[4L]], recursive = TRUE, showWarnings = FALSE)
num <- function(x) paste(trimws(formatC(x, digits = 17, format = "g")), collapse = ";")
rows <- list()
add <- function(case, outcome, detail = "") {
  rows[[length(rows) + 1L]] <<- data.frame(case = case, outcome = outcome, detail = detail)
  cat(case, ":", outcome, detail, "\n")
}
err <- function(e) paste0("refused [", class(e)[[1L]], "] ", conditionMessage(e))

# A store-backed run on daily sessions at 10; returns the outcome, the
# ledger's disposition and fill quantities and the live lots after the run.
run_case <- function(label, opening, strategy, families = list(), ids = "AAA") {
  db <- tempfile(paste0(label, "_"), tmpdir = a[[4L]], fileext = ".duckdb")
  prices <- stats::setNames(rep(list(rep(10, 10)), length(ids)), ids)
  snap <- availability_snapshot(prices, families = families, db_path = db)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  out <- tryCatch({
    run <- ledgr_run(ledgr_experiment(snap, strategy, opening = opening, cost_model = ledgr_cost_zero()))
    st <- ledgr_run_completion(run)$completion_status
    led <- ledgr_results(run, "ledger")
    close(run)
    d <- led[led$event_type == "DISPOSITION", , drop = FALSE]
    book <- ns$ledgr_lot_book_from_events(led, ids)
    live <- ns$ledgr_lot_book_live(book, seq_along(ids))
    list(outcome = st, detail = sprintf(
      "dispositions %d; disposition qty %s; qty identical to position_before %s; fills %s; live lots after %s",
      nrow(d), num(d$qty), identical(d$qty, d$position_before),
      num(led$qty[led$event_type == "FILL"]), if (length(live$qty)) num(live$qty) else "none"))
  }, error = function(e) list(outcome = err(e), detail = ""))
  runs <- store_rows(db, "SELECT COUNT(*) AS n FROM runs")$n
  add(label, out$outcome, paste0(out$detail, "; run rows ", runs))
}

hold <- function(ctx, params) ctx$hold()
targets_strategy <- function(targets, first = "2020-01-01") {
  force(targets)
  function(ctx, params) {
    z <- ctx$hold()
    k <- as.integer(as.Date(substr(ctx$ts_utc, 1, 10)) - as.Date(first)) + 1L
    if (k >= 1L && k <= length(targets)) z[["AAA"]] <- targets[[k]]
    z
  }
}
flat_from_day2 <- function(ctx, params) {
  z <- ctx$hold()
  if (as.Date(substr(ctx$ts_utc, 1, 10)) >= as.Date("2020-01-02")) z[["AAA"]] <- 0
  z
}
carried <- function(positions, lot_ids, lot_qty) {
  op <- ledgr_opening(cash = 1e6, positions = positions, cost_basis = positions * 0 + 10)
  op$carried <- list(lots = if (is.null(lot_ids)) NULL else
    list(instrument_id = lot_ids, qty = lot_qty, price = rep(10, length(lot_qty))))
  op
}
delist <- function(day) list(availability_terminal("AAA", day = day, label = "delisted"))
ticket <- c(.1, 1000.1, .1, .3, 10.1, 1000.1, .3)

# (1) The ticket's witness.
run_case("ticket_no_terminal", ledgr_opening(cash = 1e6), targets_strategy(ticket))
run_case("ticket_delisted_day9", ledgr_opening(cash = 1e6), targets_strategy(ticket), delist(9L))

# (2) One carried lot of 100.5; the position 0, 1 or 2 units in the last
# place above it (one unit at 100.5 is 64 * .Machine$double.eps).
for (k in 0:2) {
  p <- c(AAA = 100.5 + k * 64 * .Machine$double.eps)
  run_case(sprintf("one_lot_%dulp_delisted_day2", k), carried(p, "AAA", 100.5), hold, delist(2L))
  run_case(sprintf("one_lot_%dulp_sale_to_zero", k), carried(p, "AAA", 100.5), flat_from_day2)
}

# (3) Three lots .1, .2, .3: their FIFO-order net is (.1 + .2) + .3 =
# 0.6000000000000001, while sum() gives 0.6.
run_case("three_lots_position_0.6000000000000001", carried(c(AAA = 0.6000000000000001), rep("AAA", 3), c(.1, .2, .3)),
         hold, delist(2L))
run_case("three_lots_position_0.6", carried(c(AAA = 0.6), rep("AAA", 3), c(.1, .2, .3)), hold, delist(2L))

# (4) Names and zeros.
run_case("lot_without_position", carried(c(AAA = 0.5), c("AAA", "BBB"), c(.5, .25)), hold, ids = c("AAA", "BBB"))
run_case("position_without_lot", carried(c(AAA = 0.5, BBB = 0.25), "AAA", .5), hold, ids = c("AAA", "BBB"))
run_case("explicit_zero_position", carried(c(AAA = 0.5, BBB = 0), "AAA", .5), hold, ids = c("AAA", "BBB"))
run_case("null_lots", carried(c(AAA = 0.5), NULL, NULL), hold, delist(2L))

# (5) Walk-forward's hand-over: the replayed positions against the net of
# the book built from the handed lots, for three drifted histories.
histories <- list(ticket = ticket, mixed = c(1.7, 1000.3, 3.1, 0.7, 77.9, 0.2, 13.3),
                  many = c(0.1, 0.4, 1000.7, 0.3, 2000.1, 5.5, 0.9))
for (nm in names(histories)) {
  db <- tempfile(paste0("handover_", nm, "_"), tmpdir = a[[4L]], fileext = ".duckdb")
  snap <- availability_snapshot(list(AAA = rep(10, 10)), db_path = db)
  run <- ledgr_run(ledgr_experiment(snap, targets_strategy(histories[[nm]]), opening = ledgr_opening(cash = 1e6),
                                    cost_model = ledgr_cost_zero()))
  led <- ledgr_results(run, "ledger")
  close(run)
  ledgr_snapshot_close(snap)
  replay <- ns$ledgr_replay_accounting_events(ns$ledgr_prepare_accounting_events(led, "AAA"), initial_cash = 1e6)
  live <- ns$ledgr_lot_book_live(replay$lot_state, 1L)
  handed <- replay$positions[["AAA"]]
  book <- ns$ledgr_lot_book_from_opening("AAA", lots = list(instrument_id = rep("AAA", length(live$qty)),
                                                            qty = live$qty, price = live$price))
  add(paste0("handover_", nm), if (identical(handed, book$net_by_inst[[1L]])) "exact" else "differs",
      sprintf("handed %s; next opening net %s; lots %d", num(handed), num(book$net_by_inst[[1L]]), length(live$qty)))
}

# (6) A two-window carry session: window 1 trades the ticket's sequence on
# days 4 to 10, window 2 holds and meets a delisting on day 12.
session <- tryCatch({
  db <- tempfile("session_", tmpdir = a[[4L]], fileext = ".duckdb")
  snap <- availability_snapshot(list(AAA = rep(10, 14)), families = delist(12L), db_path = db)
  exp <- ledgr_experiment(snap, targets_strategy(ticket, "2020-01-04"), opening = ledgr_opening(1e6),
                          cost_model = ledgr_cost_zero())
  folds <- ns$ledgr_fold_list(list(
    ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-10T16:00:00Z", fold_seq = 1L),
    ledgr_fold("2020-01-04", "2020-01-10T16:00:00Z", "2020-01-11", "2020-01-14T23:59:59Z", fold_seq = 2L)),
    constructor = list(type_id = "explicit"))
  wf <- ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr_rule_argmax("annualized_return"))
  second <- wf$test_runs[[2L]]
  d <- ledgr_results(second, "ledger")
  d <- d[d$event_type == "DISPOSITION", , drop = FALSE]
  res <- sprintf("second window %s; dispositions %d; qty identical to position_before %s; second-window fills %d",
                 ledgr_run_completion(second)$completion_status, nrow(d), identical(d$qty, d$position_before),
                 nrow(ledgr_results(second, "fills")))
  lapply(wf$test_runs, close)
  ledgr_snapshot_close(snap)
  list(outcome = "completed", detail = res)
}, error = function(e) list(outcome = err(e), detail = ""))
add("walk_forward_session_delisted_in_window2", session$outcome, session$detail)

utils::write.csv(do.call(rbind, rows), file.path(a[[4L]], "cases.csv"), row.names = FALSE)
cat("ledgr", format(utils::packageVersion("ledgr", lib.loc = a[[1L]])), "debug", a[[3L]], "cases", length(rows), "\n")
