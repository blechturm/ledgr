args <- commandArgs(TRUE)
lib <- normalizePath(args[1])
tmp <- normalizePath(args[2])
out <- normalizePath(args[3])
gut <- "gut" %in% args[-(1:3)]
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
cat(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[1],
    R.version.string, R.version$platform, "\n")
print(vapply(c("ledgr", "duckdb", "DBI"), function(x) as.character(packageVersion(x)), ""))
save_rows <- function(x, file) write.csv(x, file.path(out, file), row.names = FALSE)

main <- function() {
  path <- tempfile(tmpdir = tmp, fileext = ".duckdb")
  on.exit(unlink(c(path, paste0(path, ".wal"))))
  ids <- c("AAA", "BBB")
  pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-12",
                              seed = 7L, cases = character())
  sessions <- ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE",
                                   knowledge = "evidenced", timezone = "UTC")
  snap <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments,
    db_path = path, snapshot_id = "plain", facts = ledgr_facts(sessions))
  fixed <- function(ctx, params) {
    x <- ctx$flat()
    x[1L] <- 1
    x
  }
  run <- function(cash, id) ledgr_run(ledgr_experiment(snap, fixed,
    opening = ledgr_opening(cash = cash), cost_model = ledgr_cost_zero()), run_id = id)
  book <- run(1e6, "Alpha")
  other <- run(2e6, "alpha")
  control <- ledgr_results(book, "equity")
  lower <- ledgr_results(other, "equity")
  matches <- function(x, y) sum(x$equity == y$equity[match(x$ts_utc, y$ts_utc)])
  stopifnot(matches(control, lower) == 0L)
  close(other)
  ledgr_snapshot_close(snap)

  peer <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  on.exit(DBI::dbDisconnect(peer, shutdown = TRUE), add = TRUE, after = FALSE)
  compression <- function() DBI::dbGetQuery(peer,
    "SELECT current_setting('disabled_compression_methods') AS methods")$methods
  before <- compression()
  invisible(ledgr_snapshot_list(path))
  save_rows(data.frame(before, after = compression()), "join.csv")
  reader <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  release <- ledgr:::ledgr_store_register(path, reader)
  ns <- asNamespace("ledgr")
  tx <- function(con) DBI::dbGetQuery(con, "SELECT current_transaction_id() AS id")$id
  DBI::dbBegin(reader)
  start <- tx(reader)
  # Simulate another client's SET between admission and the dependent SELECT.
  # The installed reader executes its usual SQL. The tracer schedules the peer.
  arm <- FALSE
  interleave <- function(con) {
    stopifnot(identical(con@conn_ref, reader@conn_ref), identical(tx(con), start))
    if (arm) DBI::dbExecute(peer, "SET default_collation='nocase'")
  }
  trace("ledgr_backtest_equity", tracer = bquote((.(interleave))(con)), print = FALSE, where = ns)
  observe <- function(phase) {
    ans <- ledgr_results(book, "equity")
    ref <- DBI::dbGetQuery(reader, paste("SELECT equity FROM equity_curve WHERE",
      if (gut) "run_id='Alpha'" else "encode(run_id)=encode('Alpha')", "ORDER BY ts_utc ASC"))
    data.frame(phase, same_tx = identical(tx(reader), start),
      rows = nrow(ans), labels = paste(unique(ans$run_id), collapse = "/"),
      upper_matches = matches(ans, control), lower_matches = matches(ans, lower),
      reference_rows = nrow(ref), reference_exact = identical(ref$equity, control$equity))
  }
  a <- observe("control")
  arm <- TRUE
  b <- observe("interleaved")
  arm <- FALSE
  preexisting <- tryCatch({ ledgr_results(book, "equity"); "returned" },
                          error = function(e) class(e)[1])
  DBI::dbExecute(peer, "RESET default_collation")
  save_rows(rbind(a, b, observe("reset")), "transaction.csv")
  untrace("ledgr_backtest_equity", where = ns)
  DBI::dbRollback(reader)
  release()
  DBI::dbDisconnect(reader, shutdown = FALSE)
  close(book)

  # Same equal-width tie as the Stage 3 response, one handle and a cold control.
  stopifnot(nzchar(Sys.setlocale("LC_COLLATE", "C")))
  when <- as.POSIXct("2023-12-01", tz = "UTC")
  members <- data.frame(instrument_id = ids, effective_from = when, knowledge_time = when,
                        source = c("one", "two"), set_id = c("set_a", "Set_B"))
  facts <- ledgr_facts(sessions, ledgr_facts_membership_snapshots(
    members, universe_id = "U", complete = TRUE))
  tied <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments,
    db_path = path, snapshot_id = "tie", facts = facts)
  flat <- function(ctx, params) {
    x <- ctx$flat()
    cat("AXIS", names(x), "\n")
    x
  }
  exp <- ledgr_experiment(tied, flat, opening = ledgr_opening(cash = 1e6),
                          cost_model = ledgr_cost_zero(), universe = ledgr_universe_members("U"))
  lines <- capture.output(bt <- ledgr_run(exp, run_id = "tied"))
  axis <- trimws(sub("^AXIS ", "", grep("^AXIS ", lines, value = TRUE)))
  ledgr_snapshot_close(tied)
  counts <- c(validation = 0L, envelope = 0L, hash = 0L)
  hit <- function(i) counts[i] <<- counts[i] + 1L
  fns <- c("ledgr_diagnostic_validate_run", "ledgr_snapshot_verification_envelope",
           "ledgr_snapshot_hash")
  for (i in seq_along(fns))
    trace(fns[i], tracer = bquote((.(hit))(.(i))), print = FALSE, where = ns)
  read <- function(phase, sql, handle = bt) {
    DBI::dbExecute(peer, sql)
    old <- counts
    d <- ledgr_results(handle, "diagnostics")
    decoded <- d$instrument_id[d$stage == "decision"]
    stopifnot(length(axis) > 0L, length(axis) == length(decoded))
    data.frame(phase, calls = length(axis), axis = paste(unique(axis), collapse = "/"),
               decoded = paste(unique(decoded), collapse = "/"), wrong = sum(decoded != axis),
               as.list(counts - old))
  }
  one <- read("initial", "RESET default_collation")
  two <- read("repeat", "RESET default_collation")
  three <- read("nocase", "SET default_collation='nocase'")
  fresh <- ledgr_run_open(tied, "tied")
  cold <- read("fresh_nocase", "SET default_collation='nocase'", fresh)
  close(fresh)
  four <- read("reset", "RESET default_collation")
  save_rows(rbind(one, two, three, cold, four), "diagnostics.csv")
  old <- counts
  verified <- ledgr_snapshot_open(path, "tie", verify = TRUE)
  save_rows(data.frame(preexisting, as.list(counts - old)), "controls.csv")
  ledgr_snapshot_close(verified)
  for (fn in fns) untrace(fn, where = ns)
  close(bt)
}
main()
