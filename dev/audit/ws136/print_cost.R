# Descriptive cost of print(bt) and summary(bt); one fresh process per call.
# Rscript print_cost.R <library> <quickstart|wide> <clock|parts> <label> [round]
a <- commandArgs(TRUE); .libPaths(c(a[[1L]], .libPaths()))
suppressMessages(library(ledgr, lib.loc = a[[1L]])); ns <- asNamespace("ledgr")
if (a[[2L]] == "quickstart") {
  data("ledgr_demo_bars", package = "ledgr")
  b <- as.data.frame(ledgr_demo_bars)
  b <- b[b$instrument_id %in% c("DEMO_01", "DEMO_02") & b$ts_utc >= ledgr_utc("2019-01-01") & b$ts_utc <= ledgr_utc("2019-06-30"), ]
  s <- ledgr_snapshot_from_df(b, db_path = tempfile(fileext = ".duckdb"), snapshot_id = "quickstart_demo")
  strategy <- function(ctx, params) {
    sma <- ctx$sma_20
    if (!ledgr_passed_warmup(sma)) return(ctx$flat())
    above <- ctx$close / sma - 1 > params$threshold
    targets <- ctx$flat(); targets[above] <- params$qty; targets
  }
  e <- ledgr_experiment(s, strategy, features = list(ledgr_ind_sma(20)), opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(e, params = list(qty = 5, threshold = 0), run_id = "quickstart_run", seed = 2026L)
} else {
  s <- ledgr_snapshot_from_df(ledgr_sim_bars(20L, 5000L, seed = 1L), db_path = tempfile(fileext = ".duckdb"))
  strategy <- function(ctx, params) { t <- ctx$flat(); i <- (as.integer(as.Date(ctx$ts_utc)) %% 20L) + 1L; t[i] <- 5; t }
  bt <- ledgr_run(ledgr_experiment(s, strategy, opening = ledgr_opening(cash = 1e5), cost_model = ledgr_cost_zero()), run_id = "probe")
}
now <- function() as.numeric(Sys.time())
show <- function(x) invisible(utils::capture.output(print(x)))
clock <- function(f) { t <- now(); f(); 1000 * (now() - t) }
if (a[[3L]] == "clock") {
  order <- if (as.integer(a[[5L]]) %% 2L) c("print", "summary") else c("summary", "print")
  for (what in order) {
    f <- if (what == "print") function() show(bt) else function() summary(bt)
    first <- clock(f); later <- median(vapply(1:9, function(i) clock(f), 0))
    cat(a[[4L]], a[[2L]], what, if (what == order[[1L]]) "first_in_process" else "second_kind", round(first), round(later), sep = ","); cat("\n")
  }
  v <- summary(bt); cat(a[[4L]], a[[2L]], "reprint_summary", "", round(clock(function() show(v))), round(median(vapply(1:9, function(i) clock(function() show(v)), 0))), sep = ","); cat("\n")
} else {
  # Self time per wrapped function: its own time minus wrapped callees.
  acc <- new.env(); stack <- list()
  wrap <- function(pkg, name, label) { force(label)
    n <- asNamespace(pkg); if (!exists(name, n, inherits = FALSE)) return(invisible())
    f <- get(name, n); g <- function(...) {
      stack[[length(stack) + 1L]] <<- 0; t <- now()
      on.exit({ d <- now() - t; k <- length(stack); self <- d - stack[[k]]; stack[[k]] <<- NULL
        if (k > 1L) stack[[k - 1L]] <<- stack[[k - 1L]] + d
        acc[[label]] <- c(if (is.null(acc[[label]])) c(0, 0) else acc[[label]]) + c(self, 1) })
      f(...)
    }
    unlockBinding(name, n); assign(name, g, n); lockBinding(name, n)
  }
  part <- c(ledgr_backtest_read_connection = "connection open", ledgr_backtest_ensure_snapshot = "snapshot proof", ledgr_backtest_diagnostic_validation_scope = "validation scope",
    ledgr_backtest_headline_metrics = "headline equity", ledgr_headline_closed_trade_count = "closed-trade replay", ledgr_run_metric_context_from_db = "metric context",
    ledgr_backtest_corporate_actions = "corporate actions", ledgr_backtest_valuation = "valuation", ledgr_run_sizing_summary = "sizing",
    ledgr_completion_details = "completion", ledgr_diagnostic_decode = "diagnostics decode", ledgr_run_schedule_evidence = "schedule",
    ledgr_compute_metrics_internal = "metrics", ledgr_backtest_equity = "equity read", compute_annualized_return = "annualized+sharpe", compute_sharpe_ratio = "annualized+sharpe")
  for (n in names(part)) wrap("ledgr", n, part[[n]])
  sql <- 0L; q <- DBI::dbGetQuery; d <- asNamespace("DBI")
  unlockBinding("dbGetQuery", d); assign("dbGetQuery", function(...) { sql <<- sql + 1L; q(...) }, d)
  for (what in c("print", "summary")) {
    f <- if (what == "print") function() show(bt) else function() summary(bt)
    f(); f(); acc <- new.env(); sql <- 0L; n <- 7L; total <- mean(vapply(seq_len(n), function(i) clock(f), 0))
    x <- t(vapply(ls(acc), function(k) acc[[k]], c(0, 0))); x[, 1L] <- 1000 * x[, 1L]; x <- x[order(-x[, 1L]), , drop = FALSE] / n
    for (k in rownames(x)) cat(a[[4L]], a[[2L]], what, k, sprintf("%.1f", x[k, 1L]), x[k, 2L], sep = ",", fill = TRUE)
    cat(a[[4L]], a[[2L]], what, "formatting and rest", sprintf("%.1f", total - sum(x[, 1L])), "", sep = ",", fill = TRUE)
    cat(a[[4L]], a[[2L]], what, "TOTAL", sprintf("%.1f", total), paste("queries", sql / n), sep = ",", fill = TRUE)
  }
}
close(bt); ledgr_snapshot_close(s)
