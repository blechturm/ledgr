# Investigation A probe: does the committed decision record name the
# instruments the strategy was given, when membership declarations tie?
#
# Usage: Rscript --vanilla dev/spikes/membership_axis/probe.R <ledgr library> <out dir> [fixture,...]
#
# <ledgr library> is an installed build with SOURCE_COMMIT.txt beside the
# package folder. Writes axis_<build>.csv: one row per observation, long.
# Every fixture seals its own disposable store in tempdir(). Serial, a few
# minutes, well under 1 GB. Each admitted fixture runs one short two-worker
# sweep per collation; that is the only worker use. Collations are the C
# locale and a language collation that is verified to rank the fixture's set
# IDs the other way; the probe stops if it cannot set one.
#
# What is compared, per fixture and collation:
#   seen     the instruments the strategy was called with, pulse by pulse
#   decoded  the instruments of the committed decision record, read live,
#            reopened, from a copied store, and under two caller settings
#   callback the trading strategy's calls in order: time, and per instrument
#            its close and its target, beside the retained decisions
# plus resolved members with their exact evidence IDs, traded instruments,
# sweep equity serial and on two workers, and a small walk-forward. Final
# equity alone proves nothing here.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L)
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
stopifnot(dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])
session_collation <- Sys.getlocale("LC_COLLATE")
# The order a collation gives the two set IDs the fixtures use; NA if it cannot be set.
ranks <- function(collation) {
  on.exit(Sys.setlocale("LC_COLLATE", session_collation), add = TRUE)
  set <- suppressWarnings(Sys.setlocale("LC_COLLATE", collation))
  if (is.na(set) || !nzchar(set)) return(NA_character_)
  paste(sort(c("set_a", "Set_B")), collapse = "<")
}
language <- Filter(function(x) !is.na(ranks(x)) && !identical(ranks(x), ranks("C")),
  unique(c(session_collation, "en_US.UTF-8", "English_United States.utf8")))
if (length(language) == 0L) stop("No collation that ranks the set IDs differently from C could be set.")
collations <- c("C", language[[1L]])

ids <- c("AAA", "BBB", "CCC", "DDD")
pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character())
days <- sort(unique(pit$bars$ts_utc))
t0 <- as.POSIXct("2023-12-01", tz = "UTC")
later <- as.POSIXct("2023-12-15", tz = "UTC")
sets <- function(members, set_id, source, effective = t0, knowledge = t0) {
  data.frame(instrument_id = members, effective_from = effective, knowledge_time = knowledge,
    source = source, set_id = set_id, stringsAsFactors = FALSE)
}
# Each fixture: the membership input and, per input row, whether its set is complete.
fixtures <- list(
  equal_width_conflict = list(rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two")), complete = TRUE),
  unequal_width_conflict = list(rows = rbind(sets("AAA", "set_a", "one"), sets(c("BBB", "CCC", "DDD"), "Set_B", "two")),
    complete = TRUE),
  equivalent_sets = list(rows = rbind(sets(c("AAA", "BBB"), "set_a", "one"), sets(c("AAA", "BBB"), "Set_B", "two")),
    complete = TRUE),
  renamed_ids = list(rows = rbind(sets("AAA", "Set_B", "one"), sets("BBB", "set_a", "two")), complete = TRUE),
  generated_ids = list(rows = rbind(sets("AAA", "x", "one"), sets("BBB", "y", "two"))[-5L], complete = TRUE),
  reordered_rows = list(rows = rbind(sets("BBB", "Set_B", "two"), sets("AAA", "set_a", "one")), complete = TRUE),
  complete_and_partial = list(rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two")), complete = c(TRUE, FALSE)),
  two_partials = list(rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two")), complete = FALSE),
  no_tie_control = list(rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two", knowledge = later)), complete = TRUE)
)
if (length(a) >= 3L) fixtures <- fixtures[strsplit(a[[3L]], ",", fixed = TRUE)[[1L]]]

flat <- function(ctx, params) {
  target <- ctx$flat()
  cat("AXIS", names(target), "\n")
  target
}
trade <- function(ctx, params) {
  target <- ctx$flat()
  target[ctx$buyable] <- 1
  target
}
# The same strategy, recording each call in the order given. The time and
# the instruments are text and are printed. The closes and the targets are
# numbers and stay numbers: they are appended as binary doubles to the file
# named in `params`, never written as text and read back. (Strategy preflight
# refuses a strategy that reaches outside through options or captured
# objects, so a file named in `params` is the channel.)
trade_logged <- function(ctx, params) {
  target <- ctx$flat()
  target[ctx$buyable] <- 1
  cat("CALL", ctx$ts_utc, names(target), "\n")
  values <- file(params$values, "ab")
  writeBin(c(as.numeric(ctx$close), as.numeric(target)), values)
  close(values)
  target
}
out <- list()
note <- function(fixture, collation, path, value) {
  out[[length(out) + 1L]] <<- data.frame(fixture = fixture, collation = collation, path = path,
    value = paste(value, collapse = " "), stringsAsFactors = FALSE)
}
attempt <- function(expr) tryCatch(expr, error = function(e) paste("REFUSED:", class(e)[[1L]]))
decoded <- function(bt) {
  d <- as.data.frame(ledgr_results(bt, "diagnostics"))
  d <- d[d$stage == "decision", ]
  d <- d[order(d$diagnostic_seq), ]
  vapply(split(d$instrument_id, as.numeric(d$ts_utc)), paste, "", collapse = "+")
}
same <- function(x) if (length(unique(x)) == 1L) paste0(length(x), " pulses: ", x[[1L]]) else paste(x, collapse = " | ")

observe <- function(name, collation) {
  Sys.setlocale("LC_COLLATE", collation)
  on.exit(Sys.setlocale("LC_COLLATE", session_collation), add = TRUE)
  fixture <- fixtures[[name]]
  say <- function(path, value) note(name, collation, path, value)
  say("collation ranks the set IDs", paste(sort(c("set_a", "Set_B")), collapse = "<"))
  declared <- NULL
  facts <- attempt({
    declared <- ledgr_facts_membership_snapshots(fixture$rows, universe_id = "U", complete = fixture$complete)
    ledgr_facts(ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"), declared)
  })
  if (is.character(facts)) return(say("facts constructed", facts))
  say("resolved members, first bar", attempt({
    rows <- ledgr_facts_resolve(facts, "membership", "U", at = days[[1L]])$rows
    sort(as.character(rows$instrument_id[rows$member %in% TRUE]), method = "radix")
  }))
  say("supporting evidence, first bar", attempt({
    rows <- ledgr_facts_resolve(facts, "membership", "U", at = days[[1L]])$rows
    paste(rows$instrument_id, rows$evidence_ids)
  }))
  # The same text built from the declared rows. In these fixtures the sets
  # known latest before the first bar decide: each member cites its fact IDs
  # in those sets, then the sets, each in byte order.
  say("supporting evidence, expected from the declared rows", attempt({
    known <- declared$headers$knowledge_time
    held <- declared$rows[declared$rows$set_id %in% declared$headers$set_id[known == max(known[known <= days[[1L]]])], ]
    vapply(split(held, held$instrument_id), function(r) paste(r$instrument_id[[1L]], paste(c(
      paste0("fact:", sort(r$fact_id, method = "radix")), paste0("set:", sort(r$set_id, method = "radix"))), collapse = "|")), "")
  }))
  path <- tempfile(fileext = ".duckdb")
  snapshot <- attempt(ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path,
    snapshot_id = "axis", facts = facts))
  if (is.character(snapshot)) return(say("snapshot sealed", snapshot))
  say("snapshot hash", substr(ledgr_snapshot_info(snapshot)$snapshot_hash, 1L, 12L))
  experiment <- function(strategy, universe = ledgr_universe_members("U")) {
    ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1e6), cost_model = ledgr_cost_zero(), universe = universe)
  }

  # Committed run, flat strategy: every decision is an omitted clean hold.
  seen <- NULL
  live <- attempt({
    lines <- utils::capture.output(bt <- ledgr_run(experiment(flat), run_id = "flat"))
    seen <- gsub(" ", "+", trimws(sub("^AXIS ", "", grep("^AXIS ", lines, value = TRUE))))
    record <- decoded(bt)
    close(bt)
    record
  })
  say("flat run: strategy was given", if (is.null(seen)) "no call" else same(seen))
  say("flat run: record says, live", if (is.character(live) && startsWith(live[[1L]], "REFUSED")) live else same(live))
  if (!is.null(seen) && !startsWith(live[[1L]], "REFUSED")) {
    say("flat run: record matches the strategy", identical(unname(seen), unname(live)))
    say("flat run: record says, reopened", attempt({
      bt <- ledgr_run_open(snapshot, "flat"); on.exit(close(bt), add = TRUE); same(decoded(bt))
    }))
    for (setting in c("default_collation='nocase'", "default_order='DESC'")) {
      say(paste0("flat run: record says, reopened, caller SET ", setting), attempt({
        con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
        DBI::dbExecute(con, paste("SET", setting))
        bt <- ledgr_run_open(snapshot, "flat")
        value <- attempt(same(decoded(bt)))
        close(bt)
        DBI::dbExecute(con, paste("RESET", sub("=.*", "", setting)))
        DBI::dbDisconnect(con)
        value
      }))
    }
  }

  # Committed run that trades: stored fills name instruments, and the retained
  # decisions are compared with the strategy's calls row by row: time,
  # instrument, numeric price and numeric target, the calls in the order they
  # were made and the decisions in diagnostic-sequence order. Nothing is
  # sorted or grouped on either side.
  calls <- retained <- NULL
  say("trading run: instruments filled", attempt({
    values <- tempfile(fileext = ".bin")
    lines <- utils::capture.output(bt <- ledgr_run(experiment(trade_logged), params = list(values = values), run_id = "trade"))
    call <- strsplit(trimws(sub("^CALL ", "", grep("^CALL ", lines, value = TRUE))), " ", fixed = TRUE)
    width <- lengths(call) - 1L
    # Each call wrote its closes, then its targets: two blocks of `width` doubles.
    number <- readBin(values, "double", n = 2L * sum(width))
    stopifnot(length(number) == 2L * sum(width), file.size(values) == 16 * sum(width))
    start <- 2L * (cumsum(width) - width)
    calls <- data.frame(time = rep(vapply(call, `[[`, "", 1L), width),
      instrument = unlist(lapply(call, `[`, -1L), use.names = FALSE),
      price = number[sequence(width, start + 1L)], target = number[sequence(width, start + width + 1L)],
      stringsAsFactors = FALSE)
    fills <- as.data.frame(ledgr_results(bt, "fills"))
    record <- same(decoded(bt))
    d <- as.data.frame(ledgr_results(bt, "diagnostics"))
    d <- d[d$stage == "decision", ]
    d <- d[order(d$diagnostic_seq), ]
    retained <- data.frame(time = format(d$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), instrument = as.character(d$instrument_id),
      price = as.numeric(d$price), target = as.numeric(d$target), stringsAsFactors = FALSE)
    close(bt)
    c(paste(sort(unique(fills$instrument_id), method = "radix"), collapse = "+"), "; record:", record)
  }))
  if (!is.null(calls) && !is.null(retained)) {
    # Text for the record only; the comparison below is on the values.
    rows <- function(x) paste(sprintf("%s %s %.17g %.17g", x$time, x$instrument, x$price, x$target), collapse = " | ")
    say("trading run: strategy calls in order (time instrument close target)", rows(calls))
    say("trading run: retained decisions in sequence (time instrument price target)", rows(retained))
    say("trading run: rows compared", c(nrow(calls), "calls,", nrow(retained), "decisions"))
    for (column in names(calls)) {
      say(paste0("trading run: retained ", column, " equals the calls, row by row"), identical(calls[[column]], retained[[column]]))
    }
  }
  say("fixed universe control: instruments filled", attempt({
    bt <- ledgr_run(experiment(trade, universe = NULL), run_id = "fixed")
    fills <- as.data.frame(ledgr_results(bt, "fills"))
    close(bt)
    paste(sort(unique(fills$instrument_id), method = "radix"), collapse = "+")
  }))
  equity <- function(workers) attempt({
    sweep <- as.data.frame(ledgr_sweep(experiment(trade), ledgr_strategy_grid(unused = 1L), seed = 1L, workers = workers))
    paste(sweep$status, format(sweep$final_equity, digits = 12))
  })
  say("sweep, serial: status and final equity", equity(1L))
  # Every fixture that reaches this point is admitted; each runs both paths.
  say("sweep, two workers: status and final equity", equity(2L))
  say("walk-forward: test fills by fold", attempt({
    folds <- ledgr_folds_rolling("2024-01-02", "2024-01-19T23:59:59Z", train_window = "7 days", test_window = "7 days")
    wf <- ledgr_walk_forward(experiment(trade), ledgr_strategy_grid(unused = 1:2), folds, ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
    # Fold-aligned and tolerant: a fold may have no test run (accepted WS11b
    # change, Cut 68), and only live handles are closed.
    value <- vapply(wf$test_runs, function(run) {
      if (!inherits(run, "ledgr_backtest")) return("no test run")
      on.exit(close(run), add = TRUE)
      fills <- as.data.frame(ledgr_results(run, "fills"))
      paste(sort(unique(fills$instrument_id), method = "radix"), collapse = "+")
    }, "")
    c(wf$status %||% "", value)
  }))

  # A copied store, opened fresh.
  ledgr_snapshot_close(snapshot)
  if (!is.null(seen) && !startsWith(live[[1L]], "REFUSED")) say("flat run: record says, copied store", attempt({
    copy <- tempfile(fileext = ".duckdb")
    stopifnot(file.copy(path, copy))
    other <- ledgr_snapshot_open(copy, verify = TRUE)
    bt <- ledgr_run_open(other, "flat")
    value <- same(decoded(bt))
    close(bt); ledgr_snapshot_close(other)
    value
  }))
  invisible(NULL)
}
`%||%` <- function(x, y) if (is.null(x)) y else x

for (name in names(fixtures)) for (collation in collations) {
  attempt(observe(name, collation))
  cat(name, collation, "\n")
}
result <- do.call(rbind, out)
result$build <- substr(build, 1L, 8L)
result$ledgr <- as.character(utils::packageVersion("ledgr")); result$duckdb <- as.character(utils::packageVersion("duckdb"))
utils::write.csv(result, file.path(out_dir, sprintf("axis_%s.csv", substr(build, 1L, 8L))), row.names = FALSE, fileEncoding = "UTF-8")
