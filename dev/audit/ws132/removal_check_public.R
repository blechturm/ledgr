# One-off public removal controls, not suite tests. Earlier whole-trace
# validation is run first. Fault arms remove only its axis comparison where
# noted, leaving the public read's independent proof in place.
# Usage: through run_round1.ps1, removal_check_public.R [<DuckDB library>]
a <- commandArgs(TRUE)
if (length(a)) .libPaths(c(a[[1L]], .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = "E:/ledgr-tmp/ws132/round1-temp",
           TMP = "E:/ledgr-tmp/ws132/round1-temp", TEMP = "E:/ledgr-tmp/ws132/round1-temp")
suppressMessages(pkgload::load_all(".", quiet = TRUE, compile = FALSE))
suppressPackageStartupMessages(library(testthat))
source("tests/testthat/helper-data.R")
ns <- asNamespace("ledgr")
without <- function(name, old, new) {
  txt <- paste(as.character(attr(get(name, ns), "srcref")), collapse = "\n")
  stopifnot(grepl(old, txt, fixed = TRUE))
  eval(parse(text = sub(old, new, txt, fixed = TRUE)), ns)
}
no_validation_axis <- without("ledgr_diagnostic_validate_run",
  "ledgr_diagnostic_require_axis(axis_bad$unproved[[1L]], run_id)", "invisible(NULL)")
no_read_proof <- without("ledgr_diagnostic_decode",
  'if (with_holds) " UNION ALL BY NAME SELECT 0::INTEGER AS diagnostic_seq, ts_utc FROM unproved WHERE ts_utc IS NOT NULL" else ""',
  '""')
no_bar_proof <- without("ledgr_backtest_availability_bar_native",
  "ledgr_diagnostic_require_axis(times[[wrong[[1L]]]], bt$run_id)", "invisible(NULL)")
removed <- function(bindings, code) {
  do.call(with_mocked_bindings, c(list(quote(force(code))), bindings, list(.package = "ledgr")))
}
rows <- list()
note <- function(surface, check, isolation, code) {
  value <- tryCatch(force(code), error = identity)
  refused <- inherits(value, "ledgr_diagnostic_corrupt")
  outcome <- if (inherits(value, "error")) paste(class(value)[[1L]], conditionMessage(value)) else as.character(value)
  rows[[length(rows) + 1L]] <<- data.frame(duckdb = as.character(packageVersion("duckdb")),
    surface = surface, check = check, isolation = isolation, refused = refused, outcome = outcome)
  cat(surface, "|", check, "|", outcome, "\n")
  value
}
main <- function() {
  ids <- c("AAA", "BBB", "CCC", "bbb")
  snapshot <- availability_snapshot(setNames(rep(list(rep(10, 5)), 4), ids),
    families = list(availability_membership(list(c("BBB", "CCC")))), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    x <- ctx$hold(); x[["CCC"]] <- 2; x
  }, universe = ledgr::ledgr_universe_members("U"),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero()), run_id = "public-controls")
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  first <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC")
  invisible(ledgr::ledgr_results(bt, "diagnostics"))
  invisible(ledgr::ledgr_run_explain(bt, "CCC", first))
  # Statement witness for finding 5: use the statement producer on the same
  # stored request; public result above establishes the returned row.
  meta <- ledgr:::ledgr_diagnostic_run_axis(con, bt$run_id)
  ax <- ledgr:::ledgr_diagnostic_register(con, "control_axis_", meta$axis)
  on.exit(ax$release(), add = TRUE)
  statement <- ledgr:::ledgr_diagnostic_holds_cte(con, meta, ax$relation, "CCC", first)
  guard <- DBI::dbGetQuery(con, paste0("WITH ", statement,
    " SELECT (SELECT open FROM point) AS open, (SELECT count(*) FROM cells) AS cells,",
    " (SELECT count(*) FROM holds) AS holds"))
  stopifnot(identical(guard$open, FALSE), guard$cells == 0, guard$holds == 0)
  note("stored point hold guard", "present", "whole trace validated; statement operands",
    paste("point open", guard$open, "cells", guard$cells, "holds", guard$holds))
  unguarded <- gsub(" AND (SELECT open FROM point)", "", statement, fixed = TRUE)
  cells <- DBI::dbGetQuery(con, paste0("WITH ", unguarded, " SELECT count(*) AS n FROM cells"))$n
  stopifnot(cells > 0)
  note("stored point hold guard", "removed", "only hold guards removed from statement", paste("candidate cells", cells))
  axis_cte <- ledgr:::ledgr_diagnostic_axis_cte
  wrong_dictionary <- function(...) sub(
    "dict AS MATERIALIZED (SELECT e.ep, s.instrument_id, a.axis_pos, ",
    paste0("dict AS MATERIALIZED (SELECT e.ep, CASE WHEN s.instrument_id = 'BBB' THEN 'bbb' ",
      "ELSE s.instrument_id END COLLATE C AS instrument_id, a.axis_pos, "),
    axis_cte(...), fixed = TRUE)
  isolation <- "validated once; decoder-only dictionary fault; validator axis comparison removed in both arms; R facts intact"
  reads <- list(
    "stored point" = function() {
      x <- ledgr::ledgr_run_explain(bt, "CCC", first)
      stopifnot(identical(x$target_before_risk, 2), identical(x$quantity, 0))
      paste("RETURNED stored target", x$target_before_risk, "despite substituted member bbb")
    },
    "empty history" = function() paste("RETURNED", nrow(ledgr::ledgr_run_explain(bt, "ZZZ")), "rows despite substituted member bbb"))
  for (name in names(reads)) {
    kept <- note(name, "present", isolation,
      removed(list(ledgr_diagnostic_validate_run = no_validation_axis,
        ledgr_diagnostic_axis_cte = wrong_dictionary), reads[[name]]()))
    stopifnot(inherits(kept, "ledgr_diagnostic_corrupt"))
    gone <- note(name, "removed", isolation,
      removed(list(ledgr_diagnostic_validate_run = no_validation_axis, ledgr_diagnostic_decode = no_read_proof,
        ledgr_diagnostic_axis_cte = wrong_dictionary), reads[[name]]()))
    stopifnot(!inherits(gone, "error"))
  }
  provider <- ledgr:::ledgr_availability_provider
  faulty_provider <- function(...) {
    p <- provider(...); view <- p$decision_view
    p$decision_view <- function(...) { v <- view(...); v$member[["BBB"]] <- FALSE; v }
    p
  }
  for (check in c("present", "removed")) {
    bindings <- list(ledgr_availability_provider = faulty_provider)
    if (check == "removed") bindings$ledgr_availability_require_view <- function(...) invisible(TRUE)
    x <- note("declared R projection", check, "validated once; R-only provider fault; SQL intact", removed(bindings, {
      av <- ledgr::ledgr_results(bt, "availability")
      paste("RETURNED BBB member", av$member[av$instrument_id == "BBB"][[1L]])
    }))
    stopifnot(if (check == "present") inherits(x, "ledgr_diagnostic_corrupt") else identical(x, "RETURNED BBB member FALSE"))
  }
  bar <- availability_snapshot(list(AAA = rep(10, 3), CCC = rep(10, 3)), sessions = NULL)
  on.exit(ledgr::ledgr_snapshot_close(bar), add = TRUE)
  bar_bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(bar, function(ctx, params) ctx$hold(),
    universe = c("CCC", "AAA"), opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero()))
  on.exit(close(bar_bt), add = TRUE)
  invisible(ledgr::ledgr_results(bar_bt, "diagnostics"))
  bar_view <- ledgr:::ledgr_backtest_availability_bar_native
  for (check in c("present", "removed")) {
    target <- if (check == "present") bar_view else no_bar_proof
    x <- note("bar-native R projection", check, "validated once; R config copy reversed after decode; SQL intact",
      removed(list(ledgr_backtest_availability_bar_native = function(bt, ...) {
        bt$config$universe$instrument_ids <- rev(bt$config$universe$instrument_ids)
        target(bt, ...)
      }), {
        av <- ledgr::ledgr_results(bar_bt, "availability")
        paste("RETURNED first axis", paste(av$instrument_id[1:2], collapse = ","))
      }))
    stopifnot(if (check == "present") inherits(x, "ledgr_diagnostic_corrupt") else identical(x, "RETURNED first axis AAA,CCC"))
  }
  stopped <- availability_snapshot(list(AAA = c(10, 10, NA, 10), BBB = rep(10, 4)), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(stopped), add = TRUE)
  sb <- ledgr::ledgr_run(ledgr::ledgr_experiment(stopped, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero()))
  on.exit(close(sb), add = TRUE)
  sc <- disposable_connection(stopped$db_path)
  stopifnot(ledgr::ledgr_run_info(stopped, sb$run_id)$status == "INCOMPLETE")
  invisible(ledgr::ledgr_results(sb, "diagnostics"))
  DBI::dbExecute(sc, paste("UPDATE run_diagnostic_pulses SET member_digest =",
    "'9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2' WHERE ts_utc = ?"), params = list(first))
  persistent <- function() {
    tables <- DBI::dbGetQuery(sc, "SELECT table_name FROM duckdb_tables() WHERE NOT temporary ORDER BY table_name")$table_name
    setNames(lapply(tables, function(t) DBI::dbGetQuery(sc,
      paste("SELECT * FROM", DBI::dbQuoteIdentifier(sc, t), "ORDER BY ALL"))), tables)
  }
  before <- persistent()
  replay <- ledgr:::ledgr_replay_valued_prefix
  replayed <- FALSE
  for (check in c("present", "removed")) {
    bindings <- list(ledgr_replay_valued_prefix = function(...) { replayed <<- TRUE; replay(...) })
    if (check == "removed") bindings$ledgr_diagnostic_validate_run <- no_validation_axis
    x <- note("retained INCOMPLETE recovery", check, "validated before corruption; recovery transaction validates cold",
      removed(bindings, {
        state <- ledgr::ledgr_state_reconstruct(sb$run_id, sc)
        paste("RETURNED equity", paste(state$equity_curve$equity, collapse = ","))
      }))
    after <- persistent()
    changed <- names(before)[!vapply(names(before), function(t) identical(before[[t]], after[[t]]), logical(1))]
    note("retained INCOMPLETE persistent comparison", check, "every persistent table, exact rows and order",
      paste("tables", length(before), "changed", if (length(changed)) paste(changed, collapse = ",") else "none", "replay", replayed))
    stopifnot(if (check == "present") inherits(x, "ledgr_diagnostic_corrupt") && !replayed && !length(changed) else !inherits(x, "error") && replayed)
  }
}
main()
write.csv(do.call(rbind, rows), sprintf("dev/audit/ws132/removal_check_public_%s.csv", packageVersion("duckdb")), row.names = FALSE)
