source("dev/audit/m1/common.R")
read_bt <- function(bt) {
  parts <- lapply(c("equity","fills","diagnostics","ledger"), function(k)
    as.data.frame(ledgr_results(bt, k)))
  names(parts) <- c("equity","fills","diagnostics","ledger")
  parts$completion <- ledgr_run_completion(bt)
  parts$explain <- ledgr_run_explain(bt, "A")
  parts
}
probe <- function(declared, case) {
  s <- availability_snapshot(list(A = c(10,10)), sessions =
    if (declared) availability_sessions(2) else NULL)
  on.exit(ledgr_snapshot_close(s))
  strat <- switch(case, funded = function(ctx, params) c(A = 2),
                  short = function(ctx, params) c(A = -1), large = function(ctx, params) c(A = 101))
  bt <- tryCatch(ledgr_run(experiment(s, strat), run_id = case), error = identity)
  live <- if (!inherits(bt,"error")) {
    out <- read_bt(bt)
    close(bt)
    out
  }
  again <- tryCatch(ledgr_run_open(s, case), error = identity)
  info <- ledgr_run_info(s, case)
  cat(if (declared) "sessions" else "bars", case, info$status, class(bt)[1], class(again)[1], "\n")
  if (case == "short") {
    stopifnot(inherits(bt, "ledgr_short_exposure_unsupported"),
              info$status == "FAILED", inherits(again, "ledgr_run_not_complete"))
    cat(info$error_msg, "\n")
    # Inspect only this disposable store after the public reader refused.
    con <- ledgr:::get_connection(s)
    diag <- DBI::dbGetQuery(con, "SELECT ts_utc, stage, outcome, reason_code FROM run_diagnostics")
    print(diag)
    counts <- DBI::dbGetQuery(con, paste("SELECT (SELECT count(*) FROM ledger_events) AS events,",
      "(SELECT count(*) FROM run_completion) AS completions,",
      "(SELECT count(*) FROM equity_curve) AS valuations"))
    print(counts)
    stopifnot(all(unlist(counts) == 0), nrow(diag) == 1, diag$outcome == "error")
    return(invisible(NULL))
  }
  on.exit(close(again), add = TRUE, after = FALSE)
  x <- read_bt(again)
  d <- subset(x$diagnostics, stage == "execution")
  print(d[c("decision_ts_utc","execution_ts_utc","outcome","reason_code","position_after")])
  print(x$equity)
  print(x$fills)
  cat("insufficient_cash_count", x$completion$insufficient_cash_count, "\n")
  buy <- case == "funded"
  stopifnot(identical(live, x), info$status == "DONE", nrow(x$explain) == 2,
            x$completion$insufficient_cash_count == as.integer(!buy),
            nrow(x$fills) == as.integer(buy),
            all(x$equity$equity == 1000), x$equity$cash[2] == if (buy) 980 else 1000,
            d$position_after[1] == if (buy) 2 else 0,
            d$decision_ts_utc[1] == as.POSIXct("2020-01-01 16:00", tz = "UTC"),
            d$execution_ts_utc[1] == as.POSIXct(if (declared) "2020-01-02 09:30" else
              "2020-01-02 16:00", tz = "UTC"))
  if (buy) stopifnot(d$outcome[1] == "filled", x$fills$qty == 2, x$fills$price == 10)
  else stopifnot(d$outcome[1] == "no_fill", d$reason_code[1] == "insufficient_cash")
}
for (declared in c(FALSE,TRUE)) for (case in c("funded","short","large")) probe(declared, case)
