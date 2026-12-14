# Cut 43 (LDG-3340, LDG-3210): the made-up scale shapes of the validation
# memory record. Recorded and reported against the 1,536 MiB figure, not gated.
#
#   Rscript shapes.R --lib=<library> --shape=<name> --work=<new dir> [--scale=<0..1>]
#   Rscript shapes.R --lib=<library> --shape=<name> --work=<that dir> --read
#
# The first call builds the snapshot, runs it and prints the stored rows by
# table and kind. The second, a fresh process, opens the stored run and asks
# for one decision, which validates the whole run; it prints the validation's
# seconds and the process peak at its entry and exit.
#   fills_1500k, fills_2000k: 100 instruments, each traded on every one of
#     15,000 or 20,000 pulses.
#   held_nonmembers_long: 200 instruments over 5,000 pulses; ten members at a
#     time, rotating every 25 pulses, bought and never sold, so about 190
#     held nonmembers are decided on every later pulse.
# --scale shortens the pulse axis (a smoke run, not a record).
opt <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
shape <- opt("shape")
work <- opt("work")
scale <- as.numeric(opt("scale", "1"))
store <- file.path(work, "shape.duckdb")
t0 <- as.POSIXct("1960-01-01 16:00:00", tz = "UTC")
bars <- function(ids, pulses) {
  b <- data.frame(instrument_id = rep(ids, each = pulses), ts_utc = rep(t0 + 86400 * (seq_len(pulses) - 1), length(ids)),
    stringsAsFactors = FALSE)
  b$open <- b$high <- b$low <- b$close <- 10
  b$volume <- 1e6
  b
}
build <- function() {
  if (shape %in% c("fills_1500k", "fills_2000k")) {
    pulses <- max(4L, as.integer(round(scale * if (shape == "fills_1500k") 15000 else 20000)))
    snapshot <- ledgr::ledgr_snapshot_from_df(bars(sprintf("I%03d", 1:100), pulses), db_path = store)
    return(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      x <- ctx$hold()
      x[] <- 1 + as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("1960-01-01")) %% 2
      x
    }, opening = ledgr::ledgr_opening(1e9), cost_model = ledgr::ledgr_cost_zero()))
  }
  if (identical(shape, "held_nonmembers_long")) {
    pulses <- max(60L, as.integer(round(scale * 5000)))
    ids <- sprintf("I%03d", 1:200)
    sets <- seq(1L, pulses, by = 25L)
    rows <- data.frame(effective_from = t0 - 16 * 3600 + 86400 * (sets - 1), knowledge_time = t0 - 16 * 3600 + 86400 * (sets - 2),
      set_id = sprintf("set-%04d", seq_along(sets)))
    rows$members <- lapply(seq_along(sets), function(i) ids[((i - 1L) * 10L + 0:9) %% 200L + 1L])
    sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(t0) + seq_len(pulses) - 1L, status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = t0 - 86400 * 30), "TEST", timezone = "UTC",
      knowledge = "evidenced")
    snapshot <- ledgr::ledgr_snapshot_from_df(bars(ids, pulses), instruments_df = data.frame(instrument_id = ids),
      facts = ledgr::ledgr_facts(sessions, ledgr::ledgr_facts_membership_snapshots(rows, "U", complete = TRUE)),
      price_basis = "split_adjusted", db_path = store)
    return(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      x <- ctx$hold()
      x[ctx$members] <- 1
      x
    }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(1e9), cost_model = ledgr::ledgr_cost_zero()))
  }
  stop("unknown shape")
}
peak <- function() unname(ps::ps_memory_info()[["peak_wset"]]) / 2^20
count <- function(sql) {
  con <- DBI::dbConnect(duckdb::duckdb(), store, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  tryCatch(DBI::dbGetQuery(con, sql), error = function(e) NULL)
}

if (!"--read" %in% commandArgs(TRUE)) {
  stopifnot(!file.exists(work))
  dir.create(work, recursive = TRUE)
  exp <- build()
  clock <- as.numeric(Sys.time())
  bt <- ledgr::ledgr_run(exp, run_id = "shape", seed = 1L)
  seconds <- as.numeric(Sys.time()) - clock
  close(bt)
  ledgr::ledgr_snapshot_close(exp$snapshot)
  cat(sprintf("SHAPE %s scale %s: run %.1f s, process peak %.0f MiB, store %.0f MiB\n", shape, format(scale), seconds, peak(),
    file.size(store) / 2^20))
  # Rows by table and kind; a table the build does not have is left out.
  queries <- c(
    "stored rows (run_diagnostics)" = "SELECT count(*) AS n FROM run_diagnostics",
    "compact pairs (run_diagnostic_implicit, with an execution)" = "SELECT count(*) AS n FROM run_diagnostic_implicit WHERE execution_seq IS NOT NULL",
    "compact holds (run_diagnostic_implicit, without one)" = "SELECT count(*) AS n FROM run_diagnostic_implicit WHERE execution_seq IS NULL",
    "pulse headers (run_diagnostic_pulses)" = "SELECT count(*) AS n FROM run_diagnostic_pulses",
    "anchors (run_diagnostic_anchors)" = "SELECT count(*) AS n FROM run_diagnostic_anchors",
    "omitted holds (run_diagnostic_pulses)" = "SELECT sum(holds) AS n FROM run_diagnostic_pulses",
    "logical rows (run_diagnostic_coverage)" = "SELECT sum(logical_count) AS n FROM run_diagnostic_coverage",
    "ledger events" = "SELECT count(*) AS n FROM ledger_events")
  for (name in names(queries)) {
    got <- count(queries[[name]])
    if (!is.null(got)) cat(sprintf("SHAPE   %-60s %s\n", name, format(got$n[[1L]], big.mark = ",")))
  }
} else {
  ns <- asNamespace("ledgr")
  name <- "ledgr_diagnostic_require_coverage"
  original <- get(name, envir = ns, inherits = FALSE)
  seen <- new.env()
  seen$seconds <- seen$enter <- seen$exit <- numeric()
  unlockBinding(name, ns)
  assign(name, function(...) {
    enter <- peak()
    clock <- as.numeric(Sys.time())
    on.exit({
      n <- length(seen$seconds) + 1L
      seen$seconds[[n]] <- as.numeric(Sys.time()) - clock
      seen$enter[[n]] <- enter
      seen$exit[[n]] <- peak()
    }, add = TRUE)
    original(...)
  }, envir = ns)
  lockBinding(name, ns)
  id <- count("SELECT snapshot_id FROM runs WHERE run_id = 'shape'")$snapshot_id[[1L]]
  ask <- count(paste("SELECT instrument_id, ts_utc FROM ledger_events WHERE run_id = 'shape' AND event_type = 'FILL'",
    "ORDER BY event_seq DESC LIMIT 1"))
  snapshot <- ledgr::ledgr_snapshot_open(store, id, verify = TRUE)
  bt <- ledgr::ledgr_run_open(snapshot, "shape")
  clock <- as.numeric(Sys.time())
  rows <- nrow(ledgr::ledgr_run_explain(bt, ask$instrument_id[[1L]]))
  seconds <- as.numeric(Sys.time()) - clock
  k <- which.max(seen$seconds)
  cat(sprintf("SHAPE %s read: validation %.2f s (%d calls), process peak %.0f MiB at its entry and %.0f MiB at its exit; one history %.2f s, %d rows\n",
    shape, seen$seconds[[k]], length(seen$seconds), seen$enter[[k]], seen$exit[[k]], seconds, rows))
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
}
