# Exercise split bar-only reopening on a private intraday window with continuation.
source("dev/audit/m1/common.R")
check <- function() {
  bars <- constant_bars(list(A = rep(50.01, 4), B = rep(150.01, 4)))
  at <- as.POSIXct("2020-01-02 10:00:00", tz = "UTC") + c(0, 900, 2700, 4500)
  bars$ts_utc <- rep(at, 2)
  s <- ledgr_snapshot_from_df(bars, snapshot_id = "bars")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-02T10:00:00Z") ctx$hold() else c(A = 0, B = 1000000)
  }, opening = ledgr_opening(99999949.99, positions = c(A = 1000001), cost_basis = c(A = 50.01)),
     cost_model = ledgr_cost_zero())
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(ex)
  w <- ledgr:::ledgr_experiment_window(ex, at[1], at[3])
  w$final_execution_ts_utc <- ledgr:::ledgr_normalize_ts_utc(at[4])
  b <- ledgr:::ledgr_run_window(ex, window = w, run_id = "rotate", history_substrate = substrate)
  cfg <- b$config
  facts <- function(b) list(summary(b,what = "completion"), ledgr_results(b,"equity"),
    ledgr_results(b,"diagnostics"), ledgr_results(b,"ledger"))
  expected <- facts(b)
  stopifnot(expected[[1]]$stop_reason == "affordability_reconciliation_failed",
    identical(expected[[2]]$ts_utc, at[1:2]))
  close(b)
  ledgr_snapshot_close(s)
  path <- s$db_path
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path,copy))
  copied <- ledgr_snapshot_open(copy, verify = TRUE)
  on.exit(ledgr_snapshot_close(copied), add = TRUE)
  opened <- ledgr_run_open(copied, "rotate")
  stopifnot(identical(facts(opened), expected))
  close(opened)
  state <- ledgr_state_reconstruct("rotate",ledgr:::get_connection(copied))
  stopifnot(identical(state$positions$qty,c(1000001,0)),
    identical(state$equity_curve$cash, expected[[2]]$cash))
  ledgr_snapshot_close(copied)
  cfg$data$snapshot_db_path <- path
  cfg$db_path <- tempfile(fileext = ".duckdb")
  execute <- function() ledgr:::ledgr_run_config(cfg,run_id="rotate",
    history_substrate=substrate,snapshot_source=path)
  execute()
  state <- function() lapply(c("runs","run_completion","ledger_events","equity_curve","run_diagnostics"),
    function(t) store_rows(cfg$db_path,paste("SELECT * FROM",t,"ORDER BY ALL")))
  before <- state()
  handle <- ledgr:::new_ledgr_snapshot(cfg$db_path, "bars")
  inspect <- function() {
    opened <- ledgr_run_open(handle, "rotate")
    on.exit(close(opened))
    stopifnot(identical(facts(opened),expected))
  }
  no_work <- function(...) stop("unexpected execution or repair")
  testthat::with_mocked_bindings({
    execute()
    inspect()
    stopifnot(identical(state(),before))
    other <- tempfile(fileext = ".duckdb")
    stopifnot(file.rename(path, other))
    err <- tryCatch(inspect(),error=identity)
    stopifnot(inherits(err,"ledgr_snapshot_source_unavailable"),identical(state(),before))
    stopifnot(file.rename(other,path))
    inspect()
  },ledgr_fold_envelope=no_work,ledgr_run_equity_prefix_commit=no_work,.package="ledgr")
  stopifnot(identical(state(),before))
  cat("split intraday P3 with continuation: repeat, open, missing and restored passed\n")
}
check()
risk <- function() {
  s <- availability_snapshot(list(A = rep(NA_real_, 4), CLOCK = rep(1, 4)))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["A"]] <- 2
    target
  }, opening=ledgr_opening(100), risk_chain=ledgr_risk_max_weight(0.5),cost_model=ledgr_cost_zero())
  read <- function(b) {
    on.exit(close(b))
    list(summary(b,what="completion"),ledgr_results(b,"equity"),
         ledgr_results(b,"ledger"),ledgr_results(b,"diagnostics"))
  }
  live <- read(ledgr_run(ex,run_id="risk"))
  stopifnot(live[[1]]$stop_reason=="risk_mark_unavailable",
    identical(live,read(ledgr_run(ex,run_id="risk"))),
    identical(live,read(ledgr_run_open(s,"risk"))))
  ledgr_snapshot_close(s)
  copy <- tempfile(fileext=".duckdb")
  stopifnot(file.copy(s$db_path,copy))
  other <- ledgr_snapshot_open(copy,verify=TRUE)
  on.exit(ledgr_snapshot_close(other),add=TRUE)
  stopifnot(identical(live,read(ledgr_run_open(other,"risk"))))
  state <- ledgr_state_reconstruct("risk",ledgr:::get_connection(other))
  stopifnot(identical(state$positions$qty,c(0,0)),identical(state$equity_curve$cash,c(100,100)))
  cat("declared P2: live, repeat, open, copy and reconstruction passed\n")
}
risk()
