# Shared fixtures and read counters for the WS11a round 3 probes.
# Public API builds every fixture. Counters wrap internal entry points only to
# observe reads; they never change a result. Each hook proves it can fire.
suppressPackageStartupMessages(library(ledgr))
options(crayon.enabled = FALSE, cli.num_colors = 1, pillar.sigfig = 3, width = 80)
Sys.setenv(TZ = "UTC")

counter_names <- c(
  open = "ledgr_open_duckdb_with_retry",      # new DuckDB connection
  read = "ledgr_backtest_read_connection",    # backtest read entry
  bind = "ledgr_bind_source",                 # snapshot source bound
  proof = "ledgr_prove_source",               # snapshot proof
  rehash = "ledgr_snapshot_hash",             # full content rehash
  decode = "ledgr_diagnostic_decode",         # diagnostic decoder entry
  validate = "ledgr_diagnostic_validate_run", # full trace validation
  strategy = "ledgr_call_strategy_fn"         # strategy code (must stay 0 on reads)
)
counts <- new.env(parent = emptyenv())
counts$rows <- 0
install_counters <- function() {
  ns <- asNamespace("ledgr")
  for (key in names(counter_names)) {
    name <- counter_names[[key]]
    counts[[key]] <- 0L
    f <- get(name, ns)
    body(f) <- substitute({
      assign(KEY, COUNTS[[KEY]] + 1L, envir = COUNTS)
      if (isTRUE(COUNTS$probe)) return(invisible(NULL))
      ORIGINAL
    }, list(COUNTS = counts, KEY = key, ORIGINAL = body(f)))
    assignInNamespace(name, f, ns = "ledgr")
    counts$probe <- TRUE
    get(name, ns)()
    counts$probe <- NULL
    stopifnot(counts[[key]] == 1L)
    counts[[key]] <- 0L
  }
  # Rows the decoder returned, for decoded-versus-used comparisons.
  dec <- get("ledgr_diagnostic_decode", ns)
  wrapped <- dec
  body(wrapped) <- substitute({
    out <- (function() ORIGINAL)()
    if (is.data.frame(out)) assign("rows", COUNTS$rows + nrow(out), envir = COUNTS)
    out
  }, list(COUNTS = counts, ORIGINAL = body(dec)))
  assignInNamespace("ledgr_diagnostic_decode", wrapped, ns = "ledgr")
  invisible(TRUE)
}
reset_counts <- function() {
  for (key in names(counter_names)) counts[[key]] <- 0L
  counts$rows <- 0
}
snapshot_counts <- function() {
  c(unlist(mget(names(counter_names), envir = counts)), rows = counts$rows)
}

# Evaluate an expression once, recording counters, time, printed lines,
# visibility and the retained size of the value.
measure <- function(label, expr, env = parent.frame(), fixture = "") {
  code <- substitute(expr)
  reset_counts()
  gc(FALSE)
  t0 <- proc.time()[["elapsed"]]
  printed <- capture.output(res <- tryCatch(withVisible(eval(code, env)),
                                            error = function(e) list(value = e, visible = NA)))
  elapsed <- proc.time()[["elapsed"]] - t0
  value <- res$value
  data.frame(
    fixture = fixture, call = label,
    t(snapshot_counts()),
    elapsed_s = round(elapsed, 4),
    printed_lines = length(printed),
    visible = res$visible,
    class = if (inherits(value, "error")) paste("ERROR", class(value)[1]) else class(value)[1],
    bytes = if (inherits(value, "error")) NA_real_ else as.numeric(utils::object.size(value)),
    stringsAsFactors = FALSE, check.names = FALSE
  )
}

bars_df <- function(days, prices, id = "AAA", open = prices) data.frame(
  ts_utc = as.POSIXct(days, tz = "UTC"), instrument_id = id,
  open = open, high = pmax(open, prices), low = pmin(open, prices), close = prices,
  volume = 1000)

# Three bars and three outcomes (Round 1 fixture): target 0, 1 or 2 shares.
three_bar_runs <- function(db_path) {
  first <- as.Date("2025-01-06")
  small <- bars_df(first + 0:2, c(45, 60, 60))
  s <- ledgr_snapshot_from_df(small, db_path = db_path, snapshot_id = "three",
                              price_basis = "split_adjusted")
  hold <- function(ctx, params) {
    if (ctx$ts_utc == ledgr_utc("2025-01-06 00:00:00")) {
      target <- ctx$flat()
      target[] <- params$qty
      return(target)
    }
    ctx$hold()
  }
  ex <- ledgr_experiment(s, hold, opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
  for (qty in 0:2) close(ledgr_run(ex, params = list(qty = qty),
                                   run_id = c("flat", "held", "refused")[qty + 1L]))
  list(snapshot = s, experiment = ex)
}

# A valuation stop leaves an incomplete run (Round 1 fixture).
incomplete_run <- function(db_path) {
  first <- as.Date("2025-01-06")
  dates <- first + 0:9
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO",
    knowledge = "assume_effective")
  sparse <- bars_df(dates[-4], c(10, 12, 14, 20, 18, 16, 11, 9, 8))
  sparse$ts_utc <- sparse$ts_utc + 16 * 3600
  s <- ledgr_snapshot_from_df(sparse, facts = ledgr_facts(sessions), db_path = db_path,
                              snapshot_id = "stopped", price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(), universe = "AAA",
      opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
      cost_model = ledgr_cost_zero())
  close(ledgr_run(ex, run_id = "interrupted"))
  list(snapshot = s, experiment = ex)
}

# The R2 Quickstart: the README strategy on all of ledgr_demo_bars.
above_trend <- function(ctx, params) {
  trend <- ctx$sma_20
  if (!ledgr_passed_warmup(trend)) return(ctx$flat())
  above <- ctx$close > trend * (1 + params$buffer)
  targets <- ctx$flat()
  targets[above] <- params$qty
  targets
}
quickstart_run <- function(db_path, cash = 10000) {
  s <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = db_path, snapshot_id = "demo")
  ex <- ledgr_experiment(s, above_trend, features = list(ledgr_ind_sma(20)),
                         opening = ledgr_opening(cash = cash), cost_model = ledgr_cost_zero())
  close(ledgr_run(ex, params = list(qty = 10, buffer = 0), run_id = "quickstart"))
  list(snapshot = s, experiment = ex)
}
