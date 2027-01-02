# contracts.md#contract-result-read-surfaces, with the durable-result-only and
# snapshot-dependent reopen classes of
# contracts.md#contract-snapshot-identity-and-verification
# Hand-sized runs, logical diagnostics and stored evidence, no source probes.

test_that("result wrappers expose all eight raw tables with UTC times and reject unknown tables", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  before <- bt$config
  tables <- c("equity", "returns", "fills", "trades", "ledger", "diagnostics", "availability", "reconciliation")
  original <- lapply(tables, function(what) tibble::as_tibble(bt, what = what))
  for (i in seq_along(tables)) {
    wrapped <- ledgr::ledgr_results(bt, tables[[i]])
    expect_s3_class(wrapped, "tbl_df")
    expect_identical(tibble::as_tibble(wrapped), original[[i]])
    if ("ts_utc" %in% names(wrapped)) {
      expect_s3_class(wrapped$ts_utc, "POSIXct")
      expect_identical(attr(wrapped$ts_utc, "tzone"), "UTC")
    }
  }
  expect_identical(nrow(original[[3L]]), 0L)
  expect_identical(nrow(original[[4L]]), 0L)
  expect_error(ledgr::ledgr_results(bt, "metrics"), "ledgr_compute_metrics", class = "ledgr_invalid_result_table")
  expect_error(ledgr::ledgr_results(bt, "positions"), "positions", class = "ledgr_invalid_result_table")
  invisible(capture.output(print(bt)))
  invisible(capture.output(summary(bt)))
  expect_identical(bt$config, before)
  expect_identical(lapply(tables, function(what) tibble::as_tibble(bt, what = what)), original)
  # Another process can write to the store after result inspection, before
  # close(bt); a connection left open would lock the file against it.
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    sprintf("con <- DBI::dbConnect(duckdb::duckdb(), dbdir = %s)", deparse(bt$db_path)),
    "DBI::dbExecute(con, 'CREATE TABLE later_writer(x INTEGER)')",
    "DBI::dbDisconnect(con, shutdown = TRUE)", "cat('WRITER_OK\\n')"), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  expect_true("WRITER_OK" %in% suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)),
    stdout = TRUE, stderr = TRUE)))
  close(bt)
  expect_identical(tibble::as_tibble(bt, what = "diagnostics"), original[[6L]])
})

test_that("equity, returns, fills, trades and availability lead with the run ID, live, reopened and empty", {
  # "held" buys one AAA; "flat" never trades, so its fills and trades are empty.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  held <- ledgr::ledgr_run(exp, params = list(qty = 1), run_id = "held")
  on.exit(close(held), add = TRUE)
  flat <- ledgr::ledgr_run(exp, params = list(qty = 0), run_id = "flat")
  on.exit(close(flat), add = TRUE)
  five <- c("equity", "returns", "fills", "trades", "availability")
  live <- list()
  for (bt in list(held, flat)) {
    for (what in five) {
      raw <- tibble::as_tibble(bt, what = what)
      expect_identical(tibble::as_tibble(ledgr::ledgr_results(bt, what)), raw, label = what)
      expect_identical(names(raw)[[1L]], "run_id", label = what)
      expect_identical(raw$run_id, rep(bt$run_id, nrow(raw)), label = what)
      live[[paste(bt$run_id, what)]] <- raw
    }
  }
  expect_identical(live[["flat fills"]]$run_id, character())
  expect_identical(live[["flat trades"]]$run_id, character())
  expect_identical(nrow(live[["held fills"]]), 1L)
  # The other three tables already carried the run and keep their columns.
  expect_identical(names(tibble::as_tibble(held, what = "diagnostics"))[[1L]], "run_id")
  expect_identical(names(tibble::as_tibble(held, what = "reconciliation"))[[1L]], "run_id")
  # Reopened handles read the same tables, and a bind keeps both runs.
  close(held)
  close(flat)
  for (id in c("held", "flat")) {
    reopened <- ledgr::ledgr_run_open(snapshot, id)
    for (what in five) {
      expect_identical(tibble::as_tibble(reopened, what = what), live[[paste(id, what)]], label = paste(id, what))
    }
    close(reopened)
  }
  bound <- rbind(live[["held equity"]], live[["flat equity"]])
  expect_identical(bound$run_id, rep(c("held", "flat"), each = 3L))
})

test_that("unchanged targets explain as no action and explanations survive reopen without callbacks", {
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      ctx$hold()
    }
    bt <- result_backtest(list(AAA = c(10, 11, 12)), strategy)
    n <- calls$n
    diag <- tibble::as_tibble(bt, what = "diagnostics")
    expect_true(nrow(diag) > 0L)
    expect_identical(diag$diagnostic_seq, seq_len(nrow(diag)))
    expect_identical(names(diag), c("run_id", "diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome",
      "reason_code", "reasons", "target", "quantity", "price", "mark_source", "mark_age", "decision_ts_utc",
      "execution_ts_utc", "event_seq", "target_before_risk", "target_after_risk", "position_before", "position_after",
      "feature_identity", "detail"))
    decisions <- diag[diag$stage == "decision", ]
    expect_identical(decisions$instrument_id, rep("AAA", 3))
    expect_identical(decisions$target, rep(0, 3))
    expect_identical(decisions$position_before, rep(0, 3))
    expect_type(diag$mark_age, "integer")
    expect_type(diag$price, "double")
    explained <- ledgr::ledgr_run_explain(bt, "AAA", "2020-01-01")
    expect_identical(explained$execution_outcome, "no_action")
    expect_identical(explained$execution_reason, "no_target_change")
    expect_false("no_target_change" %in% diag$reason_code)
    close(bt)
    snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
    on.exit(close(reopened), add = TRUE)
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    queries <- c("SELECT * FROM runs ORDER BY run_id", "SELECT * FROM ledger_events ORDER BY event_seq",
      "SELECT * FROM run_completion", "SELECT * FROM run_diagnostic_summary", "SELECT * FROM run_diagnostic_coverage",
      "SELECT * FROM equity_curve ORDER BY ts_utc", "SELECT * FROM run_diagnostics ORDER BY diagnostic_seq",
      "SELECT * FROM run_diagnostic_pulses ORDER BY ts_utc", "SELECT * FROM run_diagnostic_anchors ORDER BY event_seq")
    stored <- lapply(queries, function(sql) DBI::dbGetQuery(con, sql))
    expect_identical(ledgr::ledgr_run_explain(reopened, "AAA", "2020-01-01"), explained)
    invisible(ledgr::ledgr_run_compare(snapshot))
    invisible(capture.output(print(reopened)))
    invisible(capture.output(print(summary(reopened, what = "completion"))))
    invisible(capture.output(summary(reopened)))
    expect_identical(lapply(queries, function(sql) DBI::dbGetQuery(con, sql)), stored)
    expect_identical(calls$n, n)
    expect_error(ledgr::ledgr_run_explain(reopened, "AAA", "2019-01-01"),
      class = "ledgr_run_explanation_unavailable")
  }, strategy_called = function(event) {
    calls$n <- calls$n + 1L })
})

expect_explanation_print <- function(x) {
  before <- serialize(x, NULL)
  lines <- capture.output(shown <- withVisible(print(x)))
  expect_false(shown$visible)
  expect_s3_class(shown$value, "ledgr_run_explanation")
  expect_identical(serialize(shown$value, NULL), before)
  expect_identical(serialize(x, NULL), before)
  lines
}

test_that("an executed decision explains its fill, resulting position and completion, and history orders those rows", {
  # AAA prints 10, 11, -, 13 on declared sessions; the day-1 target of one
  # share fills at day 2's open of 11, and the missing day-3 mark stops the
  # run under a zero-session horizon.
  snapshot <- availability_snapshot(list(AAA = c(10, 11, NA_real_, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") target[["AAA"]] <- 1
    target
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "explained")
  on.exit(close(bt), add = TRUE)
  first <- ledgr::ledgr_run_explain(bt, "AAA", as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))
  expect_s3_class(first, "ledgr_run_explanation")
  expect_identical(first$execution_ts_utc, as.POSIXct("2020-01-02 09:30:00", tz = "UTC"))
  expect_identical(tibble::as_tibble(first)[c("held", "quantity", "target_before_risk", "target_after_risk", "execution_outcome",
    "execution_reason", "execution_reasons", "resulting_position", "mark_source", "mark_age", "completion_status",
    "complete_performance")], tibble::tibble(held = FALSE, quantity = 0, target_before_risk = 1, target_after_risk = 1,
    execution_outcome = "filled", execution_reason = "", execution_reasons = "", resulting_position = 1,
    mark_source = "current_close", mark_age = 0L, completion_status = "INCOMPLETE", complete_performance = FALSE))
  second <- ledgr::ledgr_run_explain(bt, "AAA", as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
  expect_identical(second$execution_ts_utc, as.POSIXct(NA, tz = "UTC"))
  expect_identical(tibble::as_tibble(second)[c("held", "quantity", "execution_outcome", "execution_reason", "resulting_position",
    "completion_status")], tibble::tibble(held = TRUE, quantity = 1, execution_outcome = "no_action",
    execution_reason = "no_target_change", resulting_position = 1, completion_status = "INCOMPLETE"))
  # The history form is the ordered scalar explanations; the stopped day has no decision.
  expect_identical(ledgr::ledgr_run_explain(bt, "AAA"), rbind(first, second))
  expect_identical(ledgr::ledgr_run_explain(bt, "ZZZ"), first[0L, ])
  displayed <- expect_explanation_print(first)
  expect_length(grep("Target position", displayed), 1L)
  expect_false(any(grepl("Strategy target|After risk checks|^  Reason|^  Mark", displayed)))
  expect_match(grep("^  Run", displayed, value = TRUE), "INCOMPLETE.*incomplete performance")

})

test_that("explanation histories keep attributed rows, exact reasons and a whole-result tally", {
  # Only the day-10 decision needs more cash than the book holds.
  bt <- result_backtest(list(AAA = rep(10, 12), BBB = rep(8, 12)), function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-10T00:00:00Z") target[["AAA"]] <- 200
    target
  })
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  refused <- ledgr::ledgr_run_explain(bt, "AAA", "2020-01-10")
  mixed <- rbind(why[9:10, ], ledgr::ledgr_run_explain(bt, "BBB")[9:10, ])
  expected <- c("no_target_change", "insufficient_cash", "no_target_change", "no_target_change")
  for (width in c(48L, 80L, 120L)) {
    withr::local_options(width = width)
    printed <- expect_explanation_print(why)
    expect_true(all(nchar(printed, type = "width") <= width))
    expect_match(printed[1L], "^AAA [|] 12 decisions")
    tally_lines <- seq.int(2L, which(endsWith(printed, "."))[1L])
    expect_match(paste(trimws(printed[tally_lines]), collapse = " "),
      "^Outcomes: 11 no_action, 1 no_fill \\(insufficient_cash\\)[.]$")
    expect_false(any(grepl("no_fill|insufficient_cash|2020-01-09|2020-01-10", printed[-tally_lines])))
    expect_length(grep("2020-01-0[1-8]", printed), 8L)
    expect_length(grep("^4 more decisions", printed), 1L)
    expect_length(grep("tibble::as_tibble(x)", printed, fixed = TRUE), 1L)
    expect_true(any(grepl("\\btarget\\b", printed) & grepl("\\bposition\\b", printed)))
    if (width == 48L) {
      expect_length(grep("^Reason +no_target_change$", printed), 1L)
      rows <- expect_explanation_print(mixed)
      expect_match(rows[1L], "^2 instruments [|] 4 decisions")
      expect_true(all(nchar(rows, type = "width") <= width))
      expect_identical(grep("^Row [1-4] ", rows, value = TRUE), paste("Row", 1:4, expected))
      expect_identical(sub("^ +[1-4] +", "", sub("([AB]{3}).*$", "\\1",
        grep("^ +[1-4] +[AB]{3} +", rows, value = TRUE))), c("AAA", "AAA", "BBB", "BBB"))
    }
    one <- expect_explanation_print(refused)
    expect_true(all(nchar(one, type = "width") <= width))
    expect_match(one[1L], "^AAA [|] no_fill$")
    expect_match(grep("^  Reason", one, value = TRUE), "insufficient_cash$")
    expect_match(grep("Decision", one, value = TRUE), "2020-01-10$")
    expect_match(grep("Attempt", one, value = TRUE), "2020-01-11$")
    expect_match(grep("Position before", one, value = TRUE), " +0$")
    expect_match(grep("Position after", one, value = TRUE), " +0$")
    expect_match(grep("Target position", one, value = TRUE), " +200$")
    expect_false(any(grepl("tibble::as_tibble", one, fixed = TRUE)))
    if (width == 48L) narrow <- one else expect_identical(one, narrow)
  }
  # Put all refusals after the preview and keep both plain and reason-bearing fills.
  history <- why[c(1:12, 10L), ]
  history$execution_outcome[c(1:3, 11:13)] <- c(rep("filled", 3L), "no_fill", "no_fill", "future_outcome")
  history$execution_reasons[c(1:3, 4L, 10:13)] <- c("", "", "stale_mark_reduction", "later|unfamiliar",
    "trading_halted|insufficient_cash", "insufficient_cash", "insufficient_cash", "future_reason|another_reason")
  printed <- withr::with_options(list(width = 80L), expect_explanation_print(history))
  tally_lines <- seq.int(2L, which(endsWith(printed, "."))[1L])
  expect_match(paste(trimws(printed[tally_lines]), collapse = " "), paste0(
    "^Outcomes: 6 no_action \\(1 later[|]unfamiliar\\), 3 filled \\(1 stale_mark_reduction\\), ",
    "3 no_fill \\(2 insufficient_cash, 1 trading_halted[|]insufficient_cash\\), ",
    "1 future_outcome \\(future_reason[|]another_reason\\)[.]$"))
  plain <- why
  plain$execution_outcome[1L] <- "filled"
  plain$execution_reasons[1L] <- ""
  printed <- withr::with_options(list(width = 80L), expect_explanation_print(plain))
  expect_match(grep("^Outcomes:", printed, value = TRUE),
    "^Outcomes: 10 no_action, 1 filled, 1 no_fill \\(insufficient_cash\\)[.]$")

  # Equal counts use byte order, including uppercase before lowercase.
  crowded <- rbind(why, why[rep(10L, 50L), ])
  crowded$execution_reasons[13:62] <- c("a_future_reason", "Z_future_reason", sprintf("future_reason_%02d", 48:1))
  printed <- withr::with_options(list(width = 80L), expect_explanation_print(crowded))
  tally_start <- grep("^Outcomes:", printed)
  expect_identical(tally_start, 2L)
  tally_end <- which(seq_along(printed) >= tally_start & endsWith(printed, "."))[1L]
  tally_text <- paste(trimws(printed[seq.int(tally_start, tally_end)]), collapse = " ")
  expect_match(tally_text, paste0("1 Z_future_reason, 1 a_future_reason, 1 future_reason_01, ",
    "1 future_reason_02,.*1 future_reason_48, 1 insufficient_cash"))

  empty <- expect_explanation_print(why[0L, ])
  expect_true("No decisions in this result." %in% empty)
  expect_length(grep("names(x)", empty, fixed = TRUE), 1L)
  # LDG-3465: the tally also accepts zero rows directly.
  expect_identical(ledgr:::ledgr_explanation_tally(why[0L, ], 80L), character())
})

# LDG-3465: a locale change must not reorder tied outcomes.
test_that("explanation tallies sort outcome ties by byte order", {
  x <- data.frame(execution_outcome = c("Z_future", "a_future"))
  original <- Sys.getlocale("LC_COLLATE")
  on.exit(Sys.setlocale("LC_COLLATE", original), add = TRUE)
  orders <- character()
  tallies <- character()
  for (locale in c("C", "en_US.UTF-8", "English_United States.utf8")) {
    active <- suppressWarnings(Sys.setlocale("LC_COLLATE", locale))
    if (is.na(active) || !nzchar(active)) next
    orders <- c(orders, paste(sort(x$execution_outcome), collapse = ","))
    tallies <- c(tallies, ledgr:::ledgr_explanation_tally(x, 80L))
  }
  expect_identical(list(unique(orders), unique(tallies)),
    list(c("Z_future,a_future", "a_future,Z_future"), "Outcomes: 1 Z_future, 1 a_future."))
})

# LDG-3465: numeric selections need a common right edge, even in the final column.
test_that("explanation selections retain the names, order and values of previewed columns and align numbers", {
  bt <- result_backtest(list(AAA = rep(10, 12)), function(ctx, params) ctx$hold())
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  expect_identical(names(why), c("run_id", "ts_utc", "instrument_id", "member", "held", "target_restricted",
    "target_restriction_reason", "target_restriction_reasons", "feature_identity", "feature_identity_source",
    "intent_reason", "quantity", "target_before_risk", "target_after_risk", "execution_ts_utc",
    "execution_outcome", "execution_reason", "execution_reasons", "resulting_position", "mark_source", "mark_age",
    "completion_status", "complete_performance"))
  withr::local_options(width = 120L)
  picked <- expect_explanation_print(why[c("ts_utc", "feature_identity")])
  expect_length(grep("\\bts_utc +feature_identity\\b", picked), 1L)
  hash <- why$feature_identity[[1L]]$feature_set_hash
  expect_true(is.character(hash))
  expect_length(grep(paste0("^  2020-01-0[1-8] +\\{feature_set_hash=\"", substr(hash, 1L, 6L)), picked), 8L)
  only <- expect_explanation_print(why["feature_identity"])
  expect_length(grep("^  \\{feature_set_hash=", only), 8L)
  four <- expect_explanation_print(why[c("member", "held", "feature_identity", "completion_status")])
  expect_length(grep("\\bmember +held +feature_identity +completion_status\\b", four), 1L)
  expect_length(grep("^  TRUE +FALSE +\\{feature_set_hash=.*\\} +DONE$", four), 8L)
  instrument <- expect_explanation_print(why["instrument_id"])
  expect_true(any(trimws(instrument) == "instrument_id"))
  expect_length(which(trimws(instrument) == "AAA"), 8L)
  long_id <- why["run_id"]
  long_id$run_id[] <- strrep("a", 160L)
  reordered <- why[1L, rev(names(why))]
  moment <- why[c("ts_utc", "execution_outcome", "execution_ts_utc")]
  moment$moment <- ifelse(is.na(moment$execution_ts_utc), "decision only", "attempt recorded")
  for (width in c(48L, 80L, 120L)) {
    withr::local_options(width = width)
    shown <- expect_explanation_print(long_id)
    expect_true(all(nchar(shown, type = "width") <= width))
    expect_length(grep("^  a+\\.\\.\\.a+$", shown), 8L)
    shown <- expect_explanation_print(reordered)
    headers <- grep("^  row ", shown, value = TRUE)
    ordered <- strsplit(trimws(sub("^  row +", "", headers)), " +")
    expect_identical(unlist(ordered, use.names = FALSE), names(reordered))
    expect_match(shown[1L], "^1 row$")
    expect_false(any(grepl("tibble::as_tibble", shown, fixed = TRUE)))
    added <- expect_explanation_print(moment)
    expect_match(added[1L], "^12 rows$")
    expect_true(all(nchar(added, type = "width") <= width))
    expect_length(grep("\\bmoment\\b", added), 1L)
    expect_length(grep("decision only", added, fixed = TRUE), 8L)
    expect_length(grep("^Outcomes:.*no_action", added), 1L)
    expect_length(grep("^4 more rows", added), 1L)
    expect_length(grep("tibble::as_tibble(x)", added, fixed = TRUE), 1L)
  }
  packed <- why[1:2, "ts_utc"]
  packed$pair <- cbind(left = c(1, 3), right = c(2, 4))
  picked <- expect_explanation_print(packed)
  expect_length(grep("{left=1, right=2}", picked, fixed = TRUE), 1L)
  expect_length(grep("{left=3, right=4}", picked, fixed = TRUE), 1L)
  quantities <- why[1:2, "ts_utc"]
  quantities$quantity <- c(30, 12345678.5)
  printed <- expect_explanation_print(quantities)
  rows <- grep("^ +2020-01-0[12] ", printed, value = TRUE)
  values <- regexpr("(30|12,345,678[.]5)$", rows)
  expect_identical(regmatches(rows, values), c("30", "12,345,678.5"))
  right_edges <- as.integer(values) + attr(values, "match.length") - 1L
  expect_identical(right_edges, rep(right_edges[1L], 2L))
})

test_that("explanation records show both risk targets, exact codes and seconds with missing evidence", {
  days <- as.Date("2020-01-01") + 0:2
  bars <- constant_bars(list(AAA = rep(10, 3)))
  bars$ts_utc <- bars$ts_utc + 21 * 3600
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(
    session_facts(days, open = "14:30:05", close = "21:00:00")), price_basis = "split_adjusted")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T21:00:00Z") c(AAA = 100) else
      if (ctx$ts_utc == "2020-01-03T21:00:00Z") ctx$flat() else ctx$hold()
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  risk_chain = ledgr::ledgr_risk_max_weight(0.3))
  bt <- ledgr::ledgr_run(exp, run_id = "cap")
  on.exit(close(bt), add = TRUE)
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  capped <- why[1L, ]
  expect_identical(c(capped$target_before_risk, capped$target_after_risk, capped$resulting_position), c(100, 30, 30))
  # LDG-3465: align both targets and the position in the history by their right edges.
  history <- why
  history$resulting_position[3L] <- 12345678.5
  printed <- withr::with_options(list(width = 120L), expect_explanation_print(history))
  rows <- grep("^ +2020-01-0[13] ", printed, value = TRUE)
  cells <- gregexpr("(?<!\\S)[0-9][0-9,.]*(?!\\S)", rows, perl = TRUE)
  expect_identical(regmatches(rows, cells), list(c("30", "30", "100"), c("0", "12,345,678.5", "0")))
  right_edges <- vapply(cells, function(cell) as.integer(cell) + attr(cell, "match.length") - 1L, integer(3L))
  expect_identical(right_edges[, 1L], right_edges[, 2L])
  report <- expect_explanation_print(capped)
  expect_match(report[1L], "^AAA [|] filled$")
  expect_match(grep("Strategy target", report, value = TRUE), " +100$")
  expect_match(grep("After risk checks", report, value = TRUE), " +30$")
  expect_match(grep("Position after", report, value = TRUE), " +30$")
  expect_match(grep("Decision", report, value = TRUE), "2020-01-01 21:00:00$")
  expect_match(grep("Attempt", report, value = TRUE), "2020-01-02 14:30:05$")
  idle <- expect_explanation_print(why[2L, ])
  expect_match(idle[1L], "[|] no_action$")
  expect_match(grep("Reason", idle, value = TRUE), "no_target_change$")
  expect_false(any(grepl("Attempt", idle)))
  final <- expect_explanation_print(why[3L, ])
  expect_match(final[1L], "[|] no_fill$")
  expect_match(grep("Reason", final, value = TRUE), "final_pulse_no_execution$")
  expect_match(grep("Attempt", final, value = TRUE), "none recorded$")
  expect_length(grep("Target position", final), 1L)

  unfamiliar <- capped
  id <- paste0(rep(c("wide-instrument-", "u"), 7), collapse = "")
  unfamiliar$instrument_id <- id
  unfamiliar$execution_outcome <- "future_outcome"
  unfamiliar$execution_reason <- "future_reason"
  unfamiliar$execution_reasons <- "future_reason|another_reason"
  unfamiliar$quantity <- 0.83333333
  unfamiliar$resulting_position <- 12345678.5
  unfamiliar$target_before_risk <- 1e-8
  unfamiliar$target_after_risk <- NA_real_
  for (width in c(48L, 80L, 120L)) {
    withr::local_options(width = width)
    printed <- expect_explanation_print(unfamiliar)
    end <- grep("[|] future_outcome$", printed)[1L]
    expect_identical(paste0(sub(" ?[|] future_outcome$", "", printed[seq_len(end)]), collapse = ""), id)
    expect_true(all(nchar(printed, type = "width") <= width))
    expect_match(grep("^  Reason", printed, value = TRUE), "future_reason$")
    expect_match(grep("All reasons", printed, value = TRUE), "future_reason[|]another_reason$")
    expect_match(grep("Position before", printed, value = TRUE), "0[.]83333333$")
    expect_match(grep("Position after", printed, value = TRUE), "12,345,678[.]5$")
    target <- sub("^ +Strategy target +", "", grep("Strategy target", printed, value = TRUE))
    expect_identical(as.numeric(target), 1e-8)
    expect_match(grep("After risk checks", printed, value = TRUE), "unavailable$")
  }
  unfamiliar$execution_reason <- NA_character_
  expect_match(grep("^  Reason", expect_explanation_print(unfamiliar), value = TRUE), "unavailable$")
})

test_that("explanation record notes disclose a held restriction, all reasons and a frozen mark", {
  day <- as.POSIXct("2020-01-01", tz = "UTC")
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", source = "venue",
    status = c("active", "halted"), effective_from = day + c(0, 86400),
    effective_to = day + c(86400, NA_real_), knowledge_time = day + c(-86400, 86400)))
  snapshot <- availability_snapshot(list(AAA = c(10, 100, NA, 10), CLOCK = rep(1, 4)), families = list(status))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") target[["AAA"]] <- 4
    target
  }, opening = ledgr::ledgr_opening(50, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
  cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "freeze"))
  bt <- ledgr::ledgr_run(exp, run_id = "notes")
  on.exit(close(bt), add = TRUE)
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  first <- expect_explanation_print(why[1L, ])
  expect_identical(why$execution_reasons[1L], "trading_halted|insufficient_cash")
  expect_match(grep("All reasons", first, value = TRUE), "trading_halted[|]insufficient_cash$")
  wide <- withr::with_options(list(width = 120L), expect_explanation_print(why))
  expect_match(grep("^ +2020-01-01.*no_fill", wide, value = TRUE), " trading_halted[|]insufficient_cash$")
  narrow <- withr::with_options(list(width = 48L), expect_explanation_print(why))
  expect_match(grep("^Row 1 ", narrow, value = TRUE), "^Row 1 trading_halted[|]insufficient_cash$")
  shared <- withr::with_options(list(width = 48L), expect_explanation_print(why[c(1L, 1L), ]))
  expect_match(grep("^Reason ", shared, value = TRUE), "^Reason trading_halted[|]insufficient_cash$")
  # LDG-3465: neither continuation can overflow or lose part of the stored code.
  long_reason <- paste(c(why$execution_reasons[1L], sprintf("future_reason_%02d", 1:6)), collapse = "|")
  long_history <- why[1:2, ]
  long_history$execution_reasons[1L] <- long_reason
  long_histories <- list(Reason = long_history[c(1L, 1L), ], `Row 1` = long_history)
  for (width in c(48L, 80L, 120L)) {
    for (label in names(long_histories)) {
      printed <- withr::with_options(list(width = width), capture.output(print(long_histories[[label]])))
      expect_true(all(nchar(printed, type = "width") <= width), info = label)
      start <- match(label, printed, nomatch = length(printed))
      end <- grep("^(Row 2 |All rows and columns:)", printed)[1L]
      pieces <- printed[seq_along(printed) > start & seq_along(printed) < end]
      expect_identical(list(split = length(pieces) > 1L, code = paste0(pieces, collapse = "")),
        list(split = TRUE, code = long_reason), info = label)
    }
  }
  unknown <- why[1:2, ]
  unknown$execution_reasons <- c("future_reason|another_reason", NA_character_)
  wide <- withr::with_options(list(width = 120L), expect_explanation_print(unknown))
  expect_match(grep("^ +2020-01-01.*no_fill", wide, value = TRUE), " future_reason[|]another_reason$")
  expect_match(grep("^ +2020-01-02.*no_action", wide, value = TRUE), " NA$")
  halted <- expect_explanation_print(why[2L, ])
  expect_true(why$held[2L])
  expect_match(grep("Restricted", halted, value = TRUE), "trading_halted")
  frozen <- expect_explanation_print(why[3L, ])
  expect_match(grep("Mark", frozen, value = TRUE), "frozen_close.*age 1")
})

test_that("a late scoring start reports a stale mark carried from before it on the first pulse", {
  # AAA prints 10 on day 1 and nothing on day 2, where the run's scoring starts.
  snapshot <- availability_snapshot(list(AAA = c(10, NA_real_, 12, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(date = as.Date("2020-01-02"), cash = 100, positions = c(AAA = 1),
      cost_basis = c(AAA = 10)))
  bt <- ledgr::ledgr_run(exp, run_id = "late-start")
  on.exit(close(bt), add = TRUE)
  # 100 cash plus one share at the day-1 close of 10, then the day-3 and day-4 closes.
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(110, 112, 113))
  available <- ledgr::ledgr_results(bt, "availability")
  aaa <- available[available$instrument_id == "AAA", ]
  expect_identical(aaa$mark_source, c("stale_close", "current_close", "current_close"))
  expect_identical(aaa$mark_age, c(1L, 0L, 0L))
  explained <- ledgr::ledgr_run_explain(bt, "AAA")
  expect_identical(explained$mark_source[[1L]], "stale_close")
  expect_identical(explained$mark_age[[1L]], 1L)
})

test_that("the print headline states an intraday period in full UTC instants and the closed-trade count", {
  bars <- constant_bars(list(AAA = c(10, 11, 12, 13)))
  bars$ts_utc <- as.POSIXct("2020-01-01 09:30:00", tz = "UTC") + 3600 * 0:3
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # Buy one share at 11 and sell it at 13: one closed trade.
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(AAA = if (ctx$ts_utc %in% c("2020-01-01T09:30:00Z", "2020-01-01T10:30:00Z")) 1 else 0)
  }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "intraday")
  on.exit(close(bt), add = TRUE)
  for (width in c(48L, 80L, 120L)) {
    expected <- if (width == 48L) c(
      "intraday | DONE",
      "2020-01-01 09:30:00 to 2020-01-01 12:30:00 UTC",
      "",
      "Initial Equity         $100.00",
      "Final Equity           $102.00",
      "",
      "Total Return              2.00%",
      "Annualized Return       427.73%",
      "Max Drawdown              0.00%",
      "Sharpe Ratio             18.33",
      "",
      "Closed Trades             1",
      "",
      "Data limitations",
      "  No economic events were supplied.",
      "  Price adjustments are unknown.",
      "",
      "  Check whether your price data captures all",
      "  relevant economic events before interpreting",
      "  returns.",
      "",
      "Use summary(bt) for metrics and evidence."
    ) else c(
      "intraday | DONE",
      "2020-01-01 09:30:00 to 2020-01-01 12:30:00 UTC",
      "",
      "Initial Equity         $100.00",
      "Final Equity           $102.00",
      "",
      "Total Return              2.00%",
      "Annualized Return       427.73%",
      "Max Drawdown              0.00%",
      "Sharpe Ratio             18.33",
      "",
      "Closed Trades             1",
      "",
      "Data limitations",
      "  No economic events were supplied.",
      "  Price adjustments are unknown.",
      "",
      if (width == 80L) c("  Check whether your price data captures all relevant economic events before",
        "  interpreting returns.") else
        "  Check whether your price data captures all relevant economic events before interpreting returns.",
      "",
      "Use summary(bt) for metrics and evidence."
    )
    expect_warning(lines <- withr::with_options(list(width = width), utils::capture.output(print(bt))),
      class = "ledgr_metric_context_cadence_mismatch")
    expect_identical(lines, expected)
    expect_identical(sub("^Closed Trades +", "", grep("^Closed Trades ", lines, value = TRUE)), "1")
    expect_warning(metrics <- ledgr::ledgr_compute_metrics(bt), class = "ledgr_metric_context_cadence_mismatch")
    expect_identical(trimws(sub("^Annualized Return +", "", grep("^Annualized Return ", lines, value = TRUE))),
      sprintf("%.2f%%", metrics$annualized_return * 100))
    expect_identical(trimws(sub("^Sharpe Ratio +", "", grep("^Sharpe Ratio ", lines, value = TRUE))),
      sprintf("%.2f", metrics$sharpe_ratio))
  }
})

# Routed by LDG-3305: durable completed-result reads need no snapshot content trust.
test_that("a DONE run reopens and reads durable results with an unsupported snapshot hash-rule marker", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  equity <- tibble::as_tibble(bt, what = "equity")
  fills <- ledgr::ledgr_run_fills(bt)
  close(bt)
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id, verify = FALSE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "UPDATE snapshots SET hash_rule_version = 99")
  ledgr:::ledgr_snapshot_verified_reset()
  # The same store refuses content verification, while the DONE read is allowed.
  expect_error(ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id, verify = TRUE),
    class = "ledgr_snapshot_hash_rule_unsupported")
  reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  expect_s3_class(reopened, "ledgr_backtest")
  expect_identical(tibble::as_tibble(reopened, what = "equity"), equity)
  expect_identical(ledgr::ledgr_run_fills(reopened), fills)
})

# Routed by LDG-3305 (the INCOMPLETE reader dropped from LTB-0250): unlike the
# DONE read above, reopening an INCOMPLETE run reads snapshot sessions to
# validate its completion, so an unsupported hash-rule marker refuses.
test_that("an INCOMPLETE run refuses to reopen over an unsupported snapshot hash-rule marker", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, NA_real_, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  close(ledgr::ledgr_run(exp, run_id = "incomplete"))
  expect_identical(ledgr::ledgr_run_info(snapshot, "incomplete")$status, "INCOMPLETE")
  # Under the current marker the same run reopens.
  close(ledgr::ledgr_run_open(snapshot, "incomplete"))
  DBI::dbExecute(ledgr:::get_connection(snapshot), "UPDATE snapshots SET hash_rule_version = 99")
  ledgr:::ledgr_snapshot_verified_reset()
  expect_identical(refusal_of(ledgr::ledgr_run_open(snapshot, "incomplete")),
    refusal_record("snapshot-validation", "marker_unknown"))
})

# Routed by LDG-3305 (LTB-0564): a run written to its own store over a
# separate snapshot store. The archived once-per-handle call counters are
# rejected as statement probes; the reads and the refusals are kept.
test_that("a run in its own store reads over a separate snapshot store and refuses later damage to either store", {
  snapshot_path <- tempfile(fileext = ".duckdb")
  run_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = snapshot_path,
    snapshot_id = "split")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  same_store <- ledgr::ledgr_run(exp, run_id = "same-store")
  on.exit(close(same_store), add = TRUE)
  config <- same_store$config
  close(same_store)
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  # The snapshot store is released so that the run store can attach it.
  ledgr::ledgr_snapshot_close(snapshot)
  config$db_path <- run_path
  expect_false("snapshot_db_path" %in% names(config$data))
  expect_identical(same_store$db_path, snapshot_path)
  config$data$snapshot_db_path <- snapshot_path
  ledgr:::ledgr_run_config(config, run_id = "split-run", history_substrate = substrate,
    snapshot_source = snapshot_path)
  bt <- ledgr:::new_ledgr_backtest("split-run", run_path, config)
  on.exit(close(bt), add = TRUE)
  # Day 1's target of one share fills at day 2's open of 11 and marks at 12.
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(1000, 1000, 1001))
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(c(fills$qty, fills$price), c(1, 11))
  diagnostics <- ledgr::ledgr_results(bt, "diagnostics")
  expect_identical(diagnostics$price[diagnostics$stage == "decision"], c(10, 11, 12))
  expect_identical(store_rows(run_path, "SELECT COUNT(*) AS n FROM snapshots")$n, 0)
  expect_identical(store_rows(snapshot_path, "SELECT run_id FROM runs")$run_id, "same-store")
  damage <- function(path, sql) {
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    DBI::dbExecute(con, sql)
  }
  # A warmed reader must follow the actual binding, even with an unchanged run ID.
  other <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(17, 18, 19))),
    db_path = tempfile(fileext = ".duckdb"), snapshot_id = "split")
  ledgr::ledgr_snapshot_close(other)
  redirect <- function(path) {
    con <- disposable_connection(run_path)
    DBI::dbExecute(con, "UPDATE runs SET snapshot_locator = ?",
      params = list(normalizePath(path, winslash = "/")))
  }
  redirect(other$db_path)
  expect_error(ledgr::ledgr_results(bt, "diagnostics"), class = "ledgr_run_snapshot_mismatch")
  expect_identical(ledgr::ledgr_results(bt, "fills"), fills)
  redirect(snapshot_path)
  expect_identical(ledgr::ledgr_results(bt, "diagnostics"), diagnostics)
  # LDG-3370: exercise a genuinely absent source after warming both proofs.
  local_tables <- c("equity", "returns", "ledger", "fills", "trades", "availability")
  local_results <- lapply(local_tables, function(key) ledgr::ledgr_results(bt, key))
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_null(attr(metrics, "withheld"))
  moved <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(snapshot_path, moved))
  expect_identical(lapply(local_tables, function(key) ledgr::ledgr_results(bt, key)), local_results)
  expect_identical(ledgr::ledgr_compute_metrics(bt), metrics)
  expect_error(ledgr::ledgr_results(bt, "diagnostics"), class = "ledgr_snapshot_source_unavailable")
  expect_error(summary(bt, what = "completion"), class = "ledgr_snapshot_source_unavailable")
  expect_error(ledgr::ledgr_run_explain(bt, "AAA"), class = "ledgr_snapshot_source_unavailable")
  expect_error(summary(bt), class = "ledgr_snapshot_source_unavailable")
  expect_error(print(bt), class = "ledgr_snapshot_source_unavailable")
  expect_error(summary(bt, what = "actions"), class = "ledgr_snapshot_source_unavailable")
  local({
    runs <- disposable_connection(run_path)
    row <- ledgr:::ledgr_run_store_fetch(runs, snapshot_id = "split")
    expect_identical(row$snapshot_source, "external")
    expect_identical(row$snapshot_evidence_invalid, NA)
    expect_false("snapshot_locator" %in% names(row))
    expect_identical(ledgr:::ledgr_run_completion_info(runs, "split-run")$affected_instrument_ids, character())
    expect_identical(ledgr:::ledgr_run_assumption_flags_many(runs, "split-run")$valuation_state, "current")
  })
  expect_true(file.rename(moved, snapshot_path))
  expect_identical(ledgr::ledgr_results(bt, "diagnostics"), diagnostics)
  first_close <- "UPDATE snapshot_bars SET close = close %s 1 WHERE ts_utc = (SELECT MIN(ts_utc) FROM snapshot_bars)"
  damage(snapshot_path, sprintf(first_close, "+"))
  expect_error(ledgr::ledgr_results(bt, "diagnostics"), class = "ledgr_diagnostic_corrupt")
  expect_error(summary(bt, what = "completion"), class = "ledgr_diagnostic_corrupt")
  expect_identical(ledgr::ledgr_results(bt, "fills"), fills)
  damage(snapshot_path, sprintf(first_close, "-"))
  expect_identical(ledgr::ledgr_results(bt, "diagnostics"), diagnostics)
  damage(run_path, paste("UPDATE run_diagnostic_implicit SET decision_price = decision_price + 1",
    "WHERE decision_seq = (SELECT MIN(decision_seq) FROM run_diagnostic_implicit)"))
  expect_error(ledgr::ledgr_results(bt, "diagnostics"), class = "ledgr_diagnostic_corrupt")
})

# Routed by LDG-3309 (archived persistence-durability.R warmup-summary cases):
# warmup diagnostics are matched per instrument and inspection writes nothing.
test_that("summary reports each instrument's unreachable warmup and changes no result, metric or stored row", {
  # AAA prints on the last 10 of 25 declared sessions, BBB on all 25. SMA(20)
  # needs 20 bars: AAA never reaches it, BBB does; both reach SMA(5).
  snapshot <- availability_snapshot(list(AAA = c(rep(NA_real_, 15), 100 + 1:10), BBB = 200 + 1:25),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = list(ledgr::ledgr_ind_sma(20), ledgr::ledgr_ind_sma(5)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "warmup")
  on.exit(close(bt), add = TRUE)
  warmup <- ledgr:::ledgr_backtest_warmup_diagnostics(bt)
  expect_identical(as.data.frame(warmup)[c("feature_id", "instrument_id", "required_bars", "available_bars")],
    data.frame(feature_id = "sma_20", instrument_id = "AAA", required_bars = 20L, available_bars = 10L))
  con <- ledgr:::get_connection(snapshot)
  queries <- c("SELECT * FROM runs ORDER BY run_id", "SELECT * FROM ledger_events ORDER BY event_seq",
    "SELECT * FROM equity_curve ORDER BY ts_utc", "SELECT * FROM run_diagnostics ORDER BY diagnostic_seq",
    "SELECT * FROM run_diagnostic_pulses ORDER BY ts_utc", "SELECT * FROM run_diagnostic_anchors ORDER BY event_seq")
  stored <- lapply(queries, function(sql) DBI::dbGetQuery(con, sql))
  config <- bt$config
  metrics <- ledgr::ledgr_compute_metrics(bt)
  tables <- lapply(c("fills", "trades", "equity"), function(what) ledgr::ledgr_results(bt, what))
  out <- capture.output(summary(bt))
  line <- grep("sma_20.*AAA", out, value = TRUE)
  expect_length(line, 1L)
  expect_identical(as.integer(sub(".*required bars[[:space:]]+([0-9]+).*", "\\1", line)), 20L)
  expect_identical(as.integer(sub(".*available bars[[:space:]]+([0-9]+).*", "\\1", line)), 10L)
  expect_length(grep("BBB|sma_5", out), 0L)
  testthat::with_mocked_bindings({
    expect_error(capture.output(summary(bt)), class = "ledgr_snapshot_source_unavailable")
  }, ledgr_backtest_bar_counts = function(...) {
    rlang::abort("Warmup source unavailable", class = "ledgr_snapshot_source_unavailable")
  }, .package = "ledgr")
  expect_identical(lapply(queries, function(sql) DBI::dbGetQuery(con, sql)), stored)
  expect_identical(bt$config, config)
  expect_identical(ledgr::ledgr_compute_metrics(bt), metrics)
  expect_identical(lapply(c("fills", "trades", "equity"), function(what) ledgr::ledgr_results(bt, what)), tables)
})

test_that("selected display columns preserve order and summary leaves stored evidence untouched", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  cmp <- ledgr::ledgr_run_compare(snapshot)
  selected <- cmp[c("n_trades", "run_id", "total_return")]
  raw <- tibble::as_tibble(selected)
  output <- capture.output(print(selected, width = Inf))
  expect_match(paste(output, collapse = "\n"), "n_trades\\s+run_id\\s+total_return")
  expect_identical(tibble::as_tibble(selected), raw)
  expect_type(selected$total_return, "double")
  info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
  elapsed <- info$elapsed_sec
  invisible(capture.output(print(info)))
  expect_identical(info$elapsed_sec, elapsed)
  info$elapsed_sec <- 0.430000000000001
  shown <- capture.output(print(info))
  expect_true(any(grepl("0.430", shown, fixed = TRUE)))
  expect_false(any(grepl("0.430000000000001", shown, fixed = TRUE)))
  before <- ledgr::ledgr_results(bt, "equity")
  output <- capture.output(summary(bt))
  expect_true(any(grepl("[Mm]etrics|[Rr]eturn", output)))
  # Semantic ordering, without fixing whitespace or whole print transcripts.
  metrics <- grep("Metrics|Total Return", output)
  evidence <- grep("^Further details:", output)
  expect_true(length(metrics) > 0L && length(evidence) > 0L)
  expect_lt(max(metrics), min(evidence))
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
})

test_that("summary returns a visible value whose focused reads are its components, live and reopened", {
  # AAA has no mark on day 3 under a zero-session horizon, so the run stops
  # INCOMPLETE; BBB's six shares never fit the cash.
  snapshot <- availability_snapshot(list(AAA = c(10, 10, NA, 10), BBB = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 2, BBB = 6),
    opening = ledgr::ledgr_opening(50, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "summary-value")
  on.exit(close(bt), add = TRUE)
  context <- ledgr::ledgr_metric_context(risk_free_rate = 0.04)
  fields <- c("run_id", "metrics", "capital", "withheld", "withheld_reason", "completion", "valuation", "actions", "sizing",
    "schedule", "warmup", "execution_timing", "quantity_step", "off_session_bars")
  for (reopen in c(FALSE, TRUE)) {
    if (reopen) {
      close(bt)
      bt <- ledgr::ledgr_run_open(snapshot, "summary-value")
    }
    expect_identical(capture.output(s <- summary(bt)), character())
    expect_true(withVisible(summary(bt))$visible)
    expect_s3_class(s, "ledgr_backtest_summary")
    expect_identical(names(s), fields)
    expect_identical(s$run_id, "summary-value")
    for (what in c("completion", "valuation", "actions", "sizing")) {
      expect_identical(summary(bt, what = what), s[[what]], label = what)
    }
    # A selector forwarded from a named choices vector reads the same value.
    choices <- c(all = "overview", completion = "completion")
    expect_identical(summary(bt, what = choices["all"]), s)
    expect_identical(summary(bt, what = choices["completion"]), s$completion)
    expect_s3_class(s$sizing, "ledgr_sizing_summary")
    expect_identical(s$completion$completion_status, "INCOMPLETE")
    expect_identical(s$valuation$valuation_stop_reason, "valuation_horizon_exhausted")
    # The metrics are the metric producer's value; the withheld fields repeat
    # its attributes, which subsetting drops.
    expect_identical(s$metrics, ledgr::ledgr_compute_metrics(bt))
    expect_identical(s$withheld, c("annualized_return", "volatility", "sharpe_ratio"))
    expect_identical(s$withheld_reason, "achieved window is shorter than requested")
    expect_null(attributes(s$metrics[1L])$withheld)
    expect_identical(summary(bt, metric_context = context)$metrics,
      ledgr::ledgr_compute_metrics(bt, metric_context = context))
    expect_identical(summary(bt, risk_free_rate = 0.03)$metrics, ledgr::ledgr_compute_metrics(bt, risk_free_rate = 0.03))
    expect_identical(s$execution_timing[c("execution_clock", "execution_timing_convention", "execution_timing_version")],
      list(execution_clock = "declared_sessions", execution_timing_convention = "availability_open_v2",
        execution_timing_version = 2L))
    expect_null(s$schedule)
    expect_null(s$quantity_step)
    expect_identical(s$off_session_bars, 0L)
    show <- function(width) {
      withr::with_options(list(width = width), list(
        capture.output(print(bt)), capture.output(print(s)), capture.output(print(s$completion))))
    }
    displays <- lapply(c(48L, 80L, 120L), show)
    if (reopen) expect_identical(displays, live_displays) else live_displays <- displays
    capture.output(printed <- withVisible(print(s)))
    expect_false(printed$visible)
    expect_identical(printed$value, s)
  }
  # Nothing withheld: the fields hold typed defaults.
  done <- summary(result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1)))
  expect_identical(done$withheld, character())
  expect_identical(done$withheld_reason, NA_character_)
  expect_identical(done$valuation$valuation_state, "not_applicable")
})

test_that("summary refuses an unknown selector, unused arguments and focused metric overrides before reading", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  focused <- c("completion", "valuation", "actions", "sizing")
  # The forwarded defaults pass on every focused read, by name and by position.
  for (what in focused) {
    expect_identical(summary(bt, "standard", NULL, NULL, what = what), summary(bt, what = what), label = what)
    expect_identical(summary(bt, metrics = "standard", metric_context = NULL, risk_free_rate = NULL, what = what),
      summary(bt, what = what), label = what)
  }
  close(bt)
  moved <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(bt$db_path, moved))
  # With the store gone a read refuses; every refusal below fires first.
  expect_error(summary(bt, what = "completion"), class = "ledgr_store_rebuild_required")
  for (what in list("bogus", "Completion", "comp", NA_character_, "", character(), c("completion", "valuation"), NULL, 1L)) {
    err <- expect_error(summary(bt, what = what), class = "ledgr_invalid_summary_what")
    expect_s3_class(err, "ledgr_invalid_args")
  }
  expect_match(conditionMessage(err), '"overview", "completion", "valuation", "actions", "sizing"', fixed = TRUE)
  # `what` follows the dots: an abbreviated name or a fifth positional value is unused.
  expect_error(summary(bt, wh = "completion"), "`wh`", class = "ledgr_invalid_args")
  expect_error(summary(bt, "standard", NULL, NULL, "completion"), class = "ledgr_invalid_args")
  for (what in c("overview", focused)) {
    expect_error(summary(bt, metrics = "bogus", what = what), "standard", class = "ledgr_invalid_args")
    expect_error(summary(bt, "bogus", what = what), "standard", class = "ledgr_invalid_args")
  }
  for (what in focused) {
    expect_error(summary(bt, metric_context = ledgr::ledgr_metric_context(), what = what), class = "ledgr_invalid_args")
    expect_error(summary(bt, risk_free_rate = 0.02, what = what), class = "ledgr_invalid_args")
  }
  expect_true(file.rename(moved, bt$db_path))
})

test_that("a saved summary prints offline and unchanged after its store is renamed", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  s <- summary(bt)
  widths <- c(48L, 80L, 120L)
  display_at <- function(object, width) withr::with_options(list(width = width), capture.output(print(object)))
  before <- lapply(widths, function(width) display_at(s, width))
  saved <- tempfile(fileext = ".rds")
  saveRDS(s, saved)
  completion <- summary(bt, what = "completion")
  completion_before <- lapply(widths, function(width) display_at(completion, width))
  saved_completion <- tempfile(fileext = ".rds")
  saveRDS(completion, saved_completion)
  close(bt)
  moved <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(bt$db_path, moved))
  expect_error(summary(bt), class = "ledgr_store_rebuild_required")
  withr::local_options(width = 80L)
  expect_identical(capture.output(print(s)), before[[2L]])
  expect_identical(capture.output(print(readRDS(saved))), before[[2L]])
  calls <- 0L
  with_mocked_bindings({
    for (case in list(list(s, before), list(readRDS(saved), before),
                      list(completion, completion_before), list(readRDS(saved_completion), completion_before))) {
      for (i in seq_along(widths)) {
        withr::with_options(list(width = widths[[i]]), {
          shown <- capture.output(printed <- withVisible(print(case[[1L]])))
          expect_identical(shown, case[[2L]][[i]])
          expect_identical(printed, list(value = case[[1L]], visible = FALSE))
        })
      }
    }
    expect_identical(calls, 0L)
    expect_error(summary(bt), class = "forbidden_read")
    expect_identical(calls, 1L)
  }, ledgr_backtest_read_connection = function(...) {
    calls <<- calls + 1L
    rlang::abort("printing must not open the store", class = "forbidden_read")
  }, .package = "ledgr")
  expect_false(file.exists(bt$db_path))
  expect_true(file.rename(moved, bt$db_path))
})

test_that("each focused read keeps its own refusal while an intact read succeeds and the overview refuses", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, run_id = "damaged"))
  ledgr::ledgr_snapshot_close(snapshot)
  intact <- local({
    s <- ledgr::ledgr_snapshot_open(snapshot$db_path, snapshot$snapshot_id)
    on.exit(ledgr::ledgr_snapshot_close(s))
    bt <- ledgr::ledgr_run_open(s, "damaged")
    on.exit(close(bt), add = TRUE)
    summary(bt)
  })
  # Each change damages one producer's evidence on a copy: the stored sizing
  # summary, a fill the metrics read, and a trace row the completion read
  # validates. The metric producer owns a metric-input fault.
  cases <- list(
    sizing = list(sql = "UPDATE run_diagnostic_summary SET summary_hash = 'damaged'",
      class = "ledgr_diagnostic_corrupt", intact = "actions"),
    metrics = list(sql = "UPDATE ledger_events SET qty = -qty WHERE event_type = 'FILL'",
      class = "ledgr_invalid_accounting_event", intact = "sizing"),
    completion = list(sql = paste("UPDATE run_diagnostics SET ts_utc = ts_utc + INTERVAL 1 SECOND",
      "WHERE diagnostic_seq = (SELECT MAX(diagnostic_seq) FROM run_diagnostics)"),
      class = "ledgr_diagnostic_corrupt", intact = "sizing"))
  for (name in names(cases)) local({
    case <- cases[[name]]
    copy <- tempfile(fileext = ".duckdb")
    expect_true(file.copy(snapshot$db_path, copy))
    con <- disposable_connection(copy)
    expect_gte(DBI::dbExecute(con, case$sql), 1)
    DBI::dbDisconnect(con, shutdown = TRUE)
    ledgr:::ledgr_snapshot_verified_reset()
    s <- ledgr::ledgr_snapshot_open(copy, snapshot$snapshot_id, verify = FALSE)
    on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
    bt <- ledgr::ledgr_run_open(s, "damaged")
    on.exit(close(bt), add = TRUE)
    if (identical(name, "metrics")) {
      expect_error(ledgr::ledgr_compute_metrics(bt), class = case$class, info = name)
    } else {
      expect_error(summary(bt, what = name), class = case$class, info = name)
    }
    expect_identical(summary(bt, what = case$intact), intact[[case$intact]], info = name)
    expect_error(summary(bt), class = case$class, info = name)
  })
})

test_that("plotting produces a plot without altering run evidence", {
  skip_if_not_installed("ggplot2")
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  before <- ledgr::ledgr_results(bt, "equity")
  grDevices::pdf(tempfile(fileext = ".pdf"))
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_s3_class(plot(bt), "grob")
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
})

test_that("diagnostic query failures retain caller memory settings and classify real backend exhaustion", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "SET memory_limit = '1MB'")
  before <- DBI::dbGetQuery(con, "SELECT current_setting('memory_limit') AS value")$value
  expect_identical(ledgr:::ledgr_diagnostic_query(DBI::dbGetQuery(con, "SELECT 1 AS n"))$n, 1L)
  expect_error(ledgr:::ledgr_diagnostic_query(stop("ordinary query failure")), "ordinary query failure")
  # A list of a million integers exceeds this connection's limit. The real
  # dependency refusal reaches the existing diagnostic query boundary.
  expect_error(ledgr:::ledgr_diagnostic_query(DBI::dbGetQuery(con,
    "SELECT list(i) FROM range(1000000) AS x(i)")), "exhausted DuckDB's available memory",
    class = "ledgr_diagnostic_resource_exhausted")
  expect_identical(DBI::dbGetQuery(con, "SELECT current_setting('memory_limit') AS value")$value, before)
})

# LDG-3370: a local same-ID calendar must never fill in for a missing binding.
test_that("session alignment needs its own source only when there are fills", {
  source <- availability_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(source), add = TRUE)
  local <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(42, 4))),
    instruments_df = data.frame(instrument_id = "AAA", currency = "EUR"),
    snapshot_id = source$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(local), add = TRUE)
  ledgr::ledgr_snapshot_close(local)
  for (id in c("traded", "empty")) {
    exp <- ledgr::ledgr_experiment(source, function(ctx, params) c(AAA = params$qty),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    original <- ledgr::ledgr_run(exp, params = list(qty = as.numeric(id == "traded")), run_id = id)
    cfg <- original$config
    close(original)
    substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
    ledgr::ledgr_snapshot_close(source)
    cfg$db_path <- local$db_path
    ledgr:::ledgr_run_config(cfg, run_id = id, history_substrate = substrate, snapshot_source = source$db_path)
  }
  bt <- ledgr::ledgr_run_open(local, "traded")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_run_fills(bt)
  expect_identical(fills$ts_utc, as.POSIXct("2020-01-02 09:30:00", tz = "UTC"))
  expect_identical(fills$recording_pulse_ts_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
  expect_identical(ledgr::ledgr_run_explain(bt, "AAA")$target_after_risk, rep(1, 4L))
  # LDG-3370 F1: the source is USD. The local same-ID instrument is EUR.
  expect_identical(summary(bt, what = "sizing")$currency, "USD")
  expect_identical(ledgr:::ledgr_run_sizing_summary(bt)$currency, "USD")
  unbound <- ledgr:::ledgr_backtest_read_connection(bt)
  expect_error(ledgr:::ledgr_source_database(unbound$con), class = "ledgr_run_snapshot_mismatch")
  unbound$close()
  expect_true(file.rename(source$db_path, tempfile(fileext = ".duckdb")))
  listed <- ledgr::ledgr_run_list(local)
  expect_identical(listed$snapshot_evidence_invalid, rep(NA, 2L))
  expect_identical(listed$snapshot_hash, rep(exp$snapshot_hash, 2L))
  expect_output(print(listed), "External snapshot unchecked")
  info <- ledgr::ledgr_run_info(local, "traded")
  expect_false("snapshot_locator" %in% names(info))
  expect_identical(info$snapshot_evidence_invalid, NA)
  expect_identical(info$snapshot_source, "external")
  expect_output(print(info), "Snapshot evidence.*unchecked")
  expect_identical(nrow(ledgr::ledgr_run_preparation(local, "traded")), 0L)
  expect_identical(ledgr::ledgr_run_compare(local, c("empty", "traded"))$final_equity, c(1000, 1002))
  empty <- ledgr::ledgr_run_open(local, "empty")
  on.exit(close(empty), add = TRUE)
  for (key in c("fills", "trades")) {
    expect_identical(nrow(ledgr::ledgr_results(empty, key)), 0L)
    expect_error(ledgr::ledgr_results(bt, key), class = "ledgr_snapshot_source_unavailable")
  }
  expect_error(ledgr::ledgr_run_fills(bt), class = "ledgr_snapshot_source_unavailable")
  expect_error(ledgr:::ledgr_run_sizing_summary(bt), class = "ledgr_snapshot_source_unavailable")
  expect_error(ledgr::ledgr_results(bt, "availability"), class = "ledgr_snapshot_source_unavailable")
  expect_error(summary(bt, what = "valuation"), class = "ledgr_snapshot_source_unavailable")
  expect_error(ledgr::ledgr_run_explain(bt, "AAA"), class = "ledgr_snapshot_source_unavailable")
  expect_error(summary(bt, what = "completion"), class = "ledgr_snapshot_source_unavailable")
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(1000, 1000, 1001, 1002))
  expect_identical(ledgr::ledgr_compute_metrics(bt)$total_return, 1002 / 1000 - 1)
  con <- disposable_connection(local$db_path)
  DBI::dbExecute(con, "DELETE FROM run_completion WHERE run_id = 'traded'")
  DBI::dbExecute(con, "DELETE FROM run_diagnostic_coverage WHERE run_id = 'traded'")
  expect_false(summary(bt, what = "completion")$completion_evidence_available)
  expect_null(attr(ledgr::ledgr_compute_metrics(bt), "withheld"))
  expect_error(ledgr::ledgr_run_info(local, "traded"), class = "ledgr_diagnostic_corrupt")
})

test_that("cold dependent readers prove volume and session closes before using snapshot rows", {
  s <- availability_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    features = list(ledgr::ledgr_ind_sma(2)), opening = ledgr::ledgr_opening(1000),
    cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, run_id = "cold"))
  ledgr::ledgr_snapshot_close(s)
  con <- disposable_connection(s$db_path)
  for (sql in c("UPDATE snapshot_bars SET volume = volume + 1",
    "UPDATE snapshot_sessions SET session_close = session_close + INTERVAL '1 hour'")) {
    DBI::dbExecute(con, sql)
    ledgr:::ledgr_snapshot_verified_reset()
    snap <- ledgr::ledgr_snapshot_open(s$db_path, s$snapshot_id, verify = FALSE)
    on.exit(ledgr::ledgr_snapshot_close(snap), add = TRUE)
    bt <- ledgr::ledgr_run_open(snap, "cold")
    on.exit(close(bt), add = TRUE)
    expect_false(ledgr::ledgr_run_info(snap, "cold")$snapshot_evidence_invalid)
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(1000, 1000, 1001, 1002))
    expect_null(attr(ledgr::ledgr_compute_metrics(bt), "withheld"))
    for (key in c("fills", "trades", "availability", "diagnostics")) {
      expect_error(ledgr::ledgr_results(bt, key), class = "LEDGR_SNAPSHOT_CORRUPTED")
    }
    expect_error(ledgr::ledgr_run_explain(bt, "AAA"), class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(summary(bt, what = "completion"), class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(summary(bt, what = "valuation"), class = "LEDGR_SNAPSHOT_CORRUPTED")
    # The supplied-connection hand-off is internal; the public read refuses alike.
    expect_error(ledgr:::ledgr_backtest_corporate_actions(bt, con), class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(summary(bt, what = "actions"), class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(ledgr:::ledgr_backtest_warmup_diagnostics(bt), class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(print(bt), class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(summary(bt), class = "LEDGR_SNAPSHOT_CORRUPTED")
    close(bt)
    ledgr::ledgr_snapshot_close(snap)
    DBI::dbExecute(con, sub("+", "-", sql, fixed = TRUE))
  }
})

# LDG-3372: the old path used to be consulted even after a verified reopen.
test_that("a renamed closed file explains its original fill after the old location disappears", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  expect_identical(why$execution_outcome[[1L]], "filled")
  cash <- ledgr::ledgr_results(bt, "reconciliation")
  trace <- ledgr::ledgr_results(bt, "diagnostics")
  expect_identical(why$execution_ts_utc[[1L]], ledgr::ledgr_results(bt, "fills")$ts_utc[[1L]])
  expect_identical(why$feature_identity_source, rep("configured", nrow(why)))
  expect_identical(why$feature_identity[[1L]]$feature_fingerprints, character())
  expect_identical(trace$feature_identity, vector("list", nrow(trace)))
  expect_identical(cash$diagnostic_seq, trace$diagnostic_seq[trace$stage == "reconciliation"])
  expect_identical(cash$cash_before, c(1000, 989, 989))
  expect_identical(cash$recorded_final_cash, rep(989, 3))
  expect_identical(cash$actual_gross_exposure, c(10, 11, 12))
  expect_identical(cash$exposure_basis, rep("decision_mark_gross", 3L))
  views <- list(why[1L, ], why, why[c("ts_utc", "execution_outcome")])
  live <- lapply(views, expect_explanation_print)
  reads <- 0L
  testthat::with_mocked_bindings({
    expect_identical(lapply(views, expect_explanation_print), live)
    expect_identical(reads, 0L)
    expect_error(summary(bt), class = "forbidden_read")
    expect_identical(reads, 1L)
  }, ledgr_backtest_read_connection = function(...) {
    reads <<- reads + 1L
    stop(errorCondition("A saved value tried to open a store", class = "forbidden_read"))
  }, .package = "ledgr")
  close(bt)
  expect_identical(lapply(views, expect_explanation_print), live)
  copy <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(bt$db_path, copy))
  offline <- lapply(views, expect_explanation_print)
  expect_identical(offline, live)
  expect_true(length(offline[[2L]]) < 20L)
  expect_match(offline[[2L]][1L], "^AAA [|] 3 decisions")
  saved <- tempfile(fileext = ".rds")
  saveRDS(views, saved)
  expect_identical(lapply(readRDS(saved), expect_explanation_print), live)
  s <- ledgr::ledgr_snapshot_open(copy, bt$config$data$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  moved <- ledgr::ledgr_run_open(s, bt$run_id)
  on.exit(close(moved), add = TRUE)
  expect_identical(ledgr::ledgr_run_explain(moved, "AAA"), why)
  expect_identical(ledgr::ledgr_run_explain(moved, "AAA", why$ts_utc[1]), why[1, ])
  expect_identical(ledgr::ledgr_results(moved, "diagnostics"), trace)
  expect_identical(ledgr::ledgr_results(moved, "reconciliation"), cash)
  expect_identical(ledgr::ledgr_results(moved, "equity")$equity, c(1000, 1000, 1001))
  expect_false(file.exists(bt$db_path))
})

test_that("a filtered explanation counts execution attempts before selecting an answer", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  on.exit(close(bt), add = TRUE)
  original <- ledgr:::ledgr_backtest_diagnostics_filtered
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_run_explain(bt, "AAA"), class = "ledgr_run_explanation_unavailable")
    expect_error(ledgr::ledgr_run_explain(bt, "AAA", why$ts_utc[1L]),
                 class = "ledgr_run_explanation_unavailable")
    expect_identical(ledgr::ledgr_run_explain(bt, "AAA", why$ts_utc[2L]), why[2L, ])
  }, ledgr_backtest_diagnostics_filtered = function(...) {
    d <- original(...)
    rbind(d, d[d$stage == "execution", ])
  }, .package = "ledgr")
})

test_that("cash has its own projection and the whole run must validate first", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  on.exit(close(bt), add = TRUE)
  testthat::with_mocked_bindings({
    cash <- ledgr::ledgr_results(bt, "reconciliation")
  }, ledgr_diagnostic_decode = function(...) stop("expanded trace"), .package = "ledgr")
  expect_s3_class(cash, "ledgr_result_reconciliation")
  expect_identical(names(cash), c("run_id", "diagnostic_seq", "ts_utc", "cash_before", "virtual_final_cash",
    "recorded_final_cash", "intended_gross_exposure", "post_risk_gross_exposure", "actual_gross_exposure",
    "exposure_basis"))
  expect_identical(cash$diagnostic_seq, c(3L, 5L, 7L))
  expect_identical(cash$actual_gross_exposure, numeric(3))
  expect_identical(cash$recorded_final_cash, rep(1000, 3L))
  con <- disposable_connection(bt$db_path)
  for (change in c("cash_before = NULL", "cash_before = 999", "actual_gross_exposure = 'NaN'::DOUBLE",
                   "exposure_basis = 'wrong'", "stage = 'sizing'", "run_id = 'foreign'", "diagnostic_seq = 8")) {
    DBI::dbBegin(con)
    expect_equal(DBI::dbExecute(con, paste("UPDATE run_diagnostics SET", change, "WHERE diagnostic_seq = 7")), 1)
    for (read in list(
      function() ledgr:::ledgr_diagnostic_decode(con, bt$run_id, instrument_id = "AAA", explain_ts_utc = cash$ts_utc[1L]),
      function() ledgr:::ledgr_diagnostic_require_coverage(con, bt$run_id, reconciliation = TRUE))) {
      expect_error(read(), class = "ledgr_diagnostic_corrupt", info = change)
    }
    DBI::dbRollback(con)
  }
  DBI::dbExecute(con, "UPDATE run_diagnostics SET cash_before = 0 WHERE diagnostic_seq = 1")
  expect_error(ledgr::ledgr_results(bt, "reconciliation"), class = "ledgr_diagnostic_corrupt")
  expect_error(ledgr::ledgr_run_explain(bt, "AAA", cash$ts_utc[3L]), class = "ledgr_diagnostic_corrupt")
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(1000, 3))
})

test_that("reconciliation joins its marker by run and sequence and the cash at a decision by decision time", {
  # The day-10 decision for 200 AAA at 10 meets 1000 cash and is refused.
  bt <- result_backtest(list(AAA = rep(10, 12)), function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-10T00:00:00Z") target[["AAA"]] <- 200
    target
  })
  cash <- tibble::as_tibble(ledgr::ledgr_results(bt, "reconciliation"))
  diag <- tibble::as_tibble(ledgr::ledgr_results(bt, "diagnostics"))
  marker <- merge(cash, diag, by = c("run_id", "diagnostic_seq"))
  expect_identical(nrow(marker), nrow(cash))
  expect_false(any(marker$stage %in% c("decision", "execution")))
  refusal <- diag[diag$stage == "execution" & diag$reason_code %in% "insufficient_cash", ]
  expect_identical(nrow(refusal), 1L)
  at <- cash[cash$ts_utc == refusal$decision_ts_utc, ]
  expect_identical(at$ts_utc, ledgr::ledgr_run_explain(bt, "AAA", "2020-01-10")$ts_utc)
  expect_identical(at$cash_before, 1000)
  expect_identical(at$intended_gross_exposure, 2000)
})

test_that("a copied reconciliation binds the text of the run ID across encoding marks", {
  s <- availability_snapshot(list(AAA = c(10, 11, 12)))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  id <- intToUtf8(c(112, 114, 252, 102))
  bt <- ledgr::ledgr_run(exp, run_id = iconv(id, to = "latin1"))
  cash <- ledgr::ledgr_results(bt, "reconciliation")
  close(bt)
  ledgr::ledgr_snapshot_close(s)
  copy <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(bt$db_path, copy))
  snap <- ledgr::ledgr_snapshot_open(copy, bt$config$data$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snap), add = TRUE)
  for (key in list(id, iconv(id, to = "latin1"))) {
    reopened <- ledgr::ledgr_run_open(snap, key)
    expect_identical(ledgr::ledgr_results(reopened, "reconciliation"), cash)
    close(reopened)
  }
})
