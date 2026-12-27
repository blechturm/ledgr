# Rscript --vanilla measure.R WORKSPACE OUTPUT operation
# Historical (Cut 58): calls the focused readers Cut 58 retired; run it on a
# build at or before d22beb29.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "core.R"))
args <- commandArgs(TRUE)
where <- args[1L]
op <- args[3L]
allow_session()
file <- if (op %in% c("baseline", "open", "folds", "scores", "both", "grid", "comparison", "metrics")) "published" else
  if (length(args) == 4L) paste0(args[4L], "-extended") else "trace-extended"
if (op == "baseline") file <- "two"
db <- tempfile(fileext = ".duckdb")
stopifnot(file.copy(file.path(where, paste0(file, ".duckdb")), db))
clock <- function() as.numeric(Sys.time())
heap <- function(g) sum(g[, 1L] * c(56, 8))
mem <- function() ps::ps_memory_info()[c("peak_wset", "peak_pagefile")]
start <- clock()
s <- ledgr_snapshot_open(db, verify = TRUE)
con <- ledgr:::get_connection(s)
if (file %in% c("published", "two")) {
  h <- dbReadTable(con, "walk_forward_sessions")
  id <- h$session_id
  if (op == "comparison") wf <- ledgr_walk_forward_open(s, id)
} else {
  bt <- ledgr_run_open(s, "case")

}
setup <- clock() - start
point <- as.POSIXct("2020-01-04 16:00:00", tz = "UTC")
run <- function() switch(op,
  full = ledgr_results(bt, "diagnostics"),
  wide = project(ledgr_results(bt, "diagnostics"), dbReadTable(con, "proto_cash"), TRUE),
  split = project(ledgr_results(bt, "diagnostics"), NULL, FALSE),
  cash = dbReadTable(con, "proto_cash"),
  separate = {
    # Mimic the diagnostics connection and proof, restricted to this one run.
    access <- ledgr:::ledgr_backtest_read_connection(bt)
    on.exit(access$close())
    conn <- ledgr:::ledgr_backtest_ensure_snapshot(access$con)
    tibble::as_tibble(dbGetQuery(conn, "SELECT c.run_id,c.diagnostic_seq,d.ts_utc,
      c.* EXCLUDE(run_id,diagnostic_seq) FROM proto_cash c JOIN run_diagnostics d
      USING(run_id,diagnostic_seq) WHERE c.run_id=? AND d.stage='reconciliation' ORDER BY c.diagnostic_seq",
      params = list(bt$run_id)))
  },
  nested = nested(ledgr_results(bt, "diagnostics"), dbReadTable(con, "proto_cash")),
  point = ledgr_run_explain(bt, "A001", point),
  no_action = ledgr_run_explain(bt, "A002", point),
  history = ledgr_run_explain(bt, "A001"),
  completion = ledgr_run_completion(bt), actions = ledgr_corporate_action_summary(bt),
  valuation = ledgr_valuation_summary(bt), sizing = ledgr:::ledgr_run_sizing_summary(bt),
  overview = capture.output(summary(bt)),
  baseline = , open = ledgr_walk_forward_open(s, id),
  both = list(scores = ledgr_walk_forward_scores(s, id), folds = ledgr_walk_forward_folds(s, id)),
  scores = ledgr_walk_forward_scores(s, id),
  folds = ledgr_walk_forward_folds(s, id),
  comparison = compare(wf, ledgr:::ledgr_json_read_nested(h$meta_json)$selection_metric),
  grid = {ledgr:::ledgr_walk_forward_verify_snapshot_hash(s, h$snapshot_hash); read_grid(con, id)},
  metrics = dbGetQuery(con, "SELECT * FROM walk_forward_scores WHERE session_id=? AND metric_name='sharpe_ratio'", params = list(id)))
# Keep validation in public readers. Time uninstrumented calls first.
pre <- mem()
obs <- lapply(1:4, function(i) {
  before <- heap(gc(reset = TRUE))
  start <- clock()
  result <- run()
  elapsed <- clock() - start
  peak <- mem()
  after <- gc()
  data.frame(op, i, setup, elapsed, bytes = as.numeric(object.size(result)),
    heap_delta = heap(after) - before, heap_high_sum = sum(after[, 5L] * c(56, 8)) - before,
    base_ws = unname(pre[1]), peak_ws = unname(peak[1]), peak_private = unname(peak[2]),
    output_rows = if (is.data.frame(result)) nrow(result) else NA_integer_)
})
# Preserve calling frames and promises. Count an additional call after timing.
counters <- new.env(parent = emptyenv())
ins <- function(name, label, rows = NULL) {
  counters[[label]] <- 0L
  f <- get(name, asNamespace("ledgr"))
  shim <- substitute({
    assign(LABEL, COUNT[[LABEL]] + 1L, envir = COUNT)
    answer55 <- BODY
    EXTRA
    answer55
  }, list(COUNT = counters, LABEL = label, BODY = body(f), EXTRA = rows))
  body(f) <- shim
  assignInNamespace(name, f, ns = "ledgr")
}
counters$decoded <- counters$score_rows <- counters$records <- 0L
ins("ledgr_store_open", "store")
ins("ledgr_run_store_open", "run_store")
ins("ledgr_walk_forward_verify_snapshot_hash", "session_check")
ins("ledgr_diagnostic_validate_run", "validation")
ins("ledgr_backtest_read_connection", "handle")
ins("ledgr_snapshot_ensure_verified", "verify")
ins("ledgr_snapshot_hash", "hash")
ins("ledgr_backtest_terminal_evidence", "terminal")
ins("ledgr_diagnostic_decode", "decode",
    substitute(assign("decoded", E$decoded + nrow(answer55), envir = E), list(E = counters)))
ins("ledgr_add_completion_columns", "completion_projection",
    substitute(assign("score_rows", E$score_rows + nrow(answer55), envir = E), list(E = counters)))
ins("ledgr_parameter_read", "owners",
    substitute(assign("records", E$records + length(answer55), envir = E), list(E = counters)))
invisible(run())
out <- cbind(do.call(rbind, obs), as.data.frame(as.list(counters)))
write.csv(out, file.path(args[2L], paste0(op, ".csv")), row.names = FALSE)
print(out[1L, ])
if (!file %in% c("published", "two")) close(bt)
ledgr_snapshot_close(s)
