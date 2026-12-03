# Cut 29, LDG-3296: validates the shared checkers of
# tests/testthat/helper-shared-fixtures.R once with the O7 controls
# (dev/lean_core/parity/o7_invariants.R, o7_lookahead.R) and the review's two
# masked cases, shows that each invariant rule is needed for its control,
# that the reference comparison fails on one changed unaccepted cell, and
# that the extractor writes nothing when a later source fails its digest.
# Not a recurring fault exercise.
#   Rscript checker_validation.R --lib=<installed build> --repo=<worktree> --pin=<pin records>  (from a neutral directory)
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
lib <- arg("lib"); repo <- arg("repo")
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
h <- new.env(parent = asNamespace("ledgr"))
sys.source(file.path(repo, "tests", "testthat", "helper-shared-fixtures.R"), envir = h)
say <- function(...) cat(sprintf(...), "\n")
# A control passes when exactly the expected rule IDs are reported.
report <- function(label, broken, expected = character()) {
  ok <- setequal(names(broken), expected)
  say("%s %s: expected {%s}, reported {%s}", if (ok) "OK  " else "FAIL", label, paste(expected, collapse = ", "),
      paste(names(broken), collapse = ", "))
  ok
}
run <- h$ledgr_test_reference("costed_run")
cash <- h$ledgr_test_references$costed_run$opening_cash
ev_fill <- which(run$ledger$event_type == "FILL")
corrupt <- function(table, column, rows, deltas) {
  x <- run
  x[[table]][[column]][rows] <- x[[table]][[column]][rows] + deltas
  x
}
a_events <- which(run$ledger$instrument_id == "A")[1:2]
# Inserts after event `after` a CASHFLOW on its instrument and time, no cash, position + 1, no legs.
legless <- function(x, after) {
  ev <- x$ledger[order(x$ledger$event_seq), ]
  ev$event_seq <- ev$event_seq * 2L
  x$fills$event_seq <- x$fills$event_seq * 2L
  row <- ev[after, ]
  row$event_seq <- row$event_seq + 1L
  row$event_type <- "CASHFLOW"; row$side <- NA; row$qty <- NA; row$price <- NA; row$fee <- 0
  row$cash_delta <- 0; row$position_delta <- 1
  x$ledger <- rbind(ev, row)
  x
}
t <- as.POSIXct(c("2021-01-04", "2021-01-05"), tz = "UTC")
reversal <- list(
  ledger = data.frame(event_seq = 1:2, ts_utc = t, event_type = "FILL", instrument_id = "A", side = c("BUY", "SELL"),
                      qty = c(5, 8), price = c(10, 11), fee = 0, cash_delta = c(-50, 88), position_delta = c(5, -8)),
  fills = data.frame(event_seq = c(1L, 2L, 2L), instrument_id = "A", side = c("BUY", "SELL", "SELL"), qty = c(5, 5, 3),
                     fee = 0, action = c("OPEN", "CLOSE", "OPEN")),
  equity = data.frame(ts_utc = t, cash = c(-50, 38) + cash)
)
# WS52: an opening position of 10 A (no fill legs), a sale of 4 that closes
# from it, and a disposition of the other 6 (no fill legs): lots move without
# fills on the opening and the disposition.
t3 <- as.POSIXct(c("2021-01-04", "2021-01-05", "2021-01-06"), tz = "UTC")
opened <- list(
  ledger = data.frame(event_seq = 1:3, ts_utc = t3, event_type = c("CASHFLOW", "FILL", "DISPOSITION"), instrument_id = "A",
                      side = c(NA, "SELL", NA), qty = c(10, 4, 6), price = c(28, 30, 31), fee = 0,
                      cash_delta = c(0, 120, 186), position_delta = c(10, -4, -6),
                      source = c("opening_position", NA, "corporate_action"), stringsAsFactors = FALSE),
  fills = data.frame(event_seq = 2L, instrument_id = "A", side = "SELL", qty = 4, fee = 0, action = "CLOSE"),
  equity = data.frame(ts_utc = t3, cash = cash + c(0, 120, 306))
)
controls <- list(
  list("the costed run", run, character()),
  # O7's three corruptions of the first fill (o7_invariants.R --control=cash_delta|fee|lot_qty)
  list("control cash_delta + 0.01", corrupt("ledger", "cash_delta", ev_fill[[1L]], 0.01), c("fee_cash", "cash")),
  list("control fee + 0.01", corrupt("ledger", "fee", ev_fill[[1L]], 0.01), c("fee_cash", "fee_legs")),
  list("control lot leg qty + 1", corrupt("fills", "qty", 1L, 1), c("fee_legs", "lots_position")),
  # The review's cancelling case: A's first position delta + 1, its next - 1.
  list("control cancelling position deltas", corrupt("ledger", "position_delta", a_events, c(1, -1)), "lots_position"),
  # A close from a flat book: the first leg, which opens, relabelled CLOSE.
  list("control first opening leg relabelled CLOSE", within(run, fills$action[[which(fills$event_seq == min(fills$event_seq))[[1L]]]] <- "CLOSE"),
       "lots_close"),
  # Re-review 1: a legless event that moves a position (a CASHFLOW, +1, after the first fill).
  list("control legless position change", legless(run, 1L), "lots_position"),
  # A reversal, closing before it opens (buy 5, then sell 8: close 5, open 3), clean and with a legless +1 between.
  list("a clean close-before-open reversal", reversal, character()),
  list("control the reversal with a legless +1 between", legless(reversal, 1L), "lots_position"),
  list("an opening position, a close from it and a disposition", opened, character()),
  list("control the opening relabelled as corporate cash", within(opened, ledger$source[[1L]] <- "corporate_action_cash"),
       c("lots_close", "lots_position"))
)
ok <- vapply(controls, function(k) report(k[[1L]], h$ledgr_test_invariant_violations(k[[2L]], cash), k[[3L]]), logical(1))
# Each rule is needed: without it, every control that expects it fails.
for (id in names(h$ledgr_test_invariant_rules)) {
  without <- h$ledgr_test_invariant_rules[setdiff(names(h$ledgr_test_invariant_rules), id)]
  fails <- vapply(Filter(function(k) id %in% k[[3L]], controls), function(k) {
    !setequal(names(h$ledgr_test_invariant_violations(k[[2L]], cash, rules = without)), k[[3L]])
  }, logical(1))
  ok <- c(ok, length(fails) > 0L && all(fails))
  say("%s without rule %s, its %d control(s) fail validation", if (tail(ok, 1L)) "OK  " else "FAIL", id, length(fails))
}

# O7's peeking control (o7_lookahead.R, peek_of): buy when the close two bars
# ahead is above today's, read from the snapshot's own bars.
own_bars <- function(snapshot) {
  raw <- DBI::dbGetQuery(ledgr:::ledgr_snapshot_connection(snapshot)$con, "SELECT instrument_id, ts_utc, close FROM snapshot_bars")
  data.frame(instrument_id = raw$instrument_id, ts = format(raw$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), close = raw$close)
}
peeking <- h$ledgr_test_references$costed_run
peeking$experiment <- function(snapshot) {
  bars <- own_bars(snapshot)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    for (id in names(targets)) {
      own <- bars[bars$instrument_id == id, ]
      future <- own$close[own$ts > ctx$ts_utc]
      now <- own$close[own$ts == ctx$ts_utc]
      if (length(future) > 1L && length(now)) targets[[id]] <- if (future[[2L]] > now) 10 else 0
    }
    targets
  }
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
}
# The review's masked case: A's target is 1000 or 2000 by whether the
# snapshot's lowest close ever falls below 8 (future information); a 25
# percent cap makes both fill the same, so only the decision shows the peek.
masked <- h$ledgr_test_references$costed_run
masked$experiment <- function(snapshot) {
  low <- min(own_bars(snapshot)$close) < 8
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["A"]] <- if (low) 1000 else 2000
    targets
  }
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero(),
                   risk_chain = ledgr_risk_max_weight(0.25))
}
cutoff <- as.POSIXct("2021-01-20", tz = "UTC")
ok <- c(ok,
  report("lookahead, the costed run", h$ledgr_test_lookahead_violations("costed_run", cutoff), character()),
  report("lookahead control, a peeking strategy", h$ledgr_test_lookahead_violations("peeking", cutoff, def = peeking),
         c("lookahead_decisions", "lookahead_fills", "lookahead_ledger", "lookahead_equity")),
  report("lookahead control, a peek masked by the weight cap", h$ledgr_test_lookahead_violations("masked", cutoff, def = masked),
         "lookahead_decisions"))

# One changed unaccepted cell: the frozen fills with one fee changed by one ulp.
frozen <- utils::read.csv(file.path(repo, "tests", "testthat", "fixtures", "fold-accounting", "costed-run-fills.csv"),
                          colClasses = "character", na.strings = "NA")
fills <- run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ]
current <- h$ledgr_test_canonical(fills, names(frozen))
changed <- frozen
changed$fee[[5L]] <- sprintf("%.17g", as.numeric(frozen$fee[[5L]]) * (1 + .Machine$double.eps))
ok <- c(ok, report("reference comparison, unchanged", if (identical(current, frozen)) character() else c(differs = ""), character()),
        report(sprintf("reference comparison, fills row 5 fee %s -> %s", frozen$fee[[5L]], changed$fee[[5L]]),
               if (identical(current, changed)) character() else c(differs = ""), "differs"))

# The extractor writes nothing when its last source (the lot streams) fails its digest.
out <- tempfile("extract-out"); dir.create(file.path(out, "fold-accounting"), recursive = TRUE)
fixtures <- file.path(repo, "tests", "testthat", "fixtures", "fold-accounting")
invisible(file.copy(list.files(fixtures, "[.]csv$", full.names = TRUE), file.path(out, "fold-accounting")))
before <- tools::md5sum(list.files(out, full.names = TRUE, recursive = TRUE))
bad <- tempfile("fifo-bad"); dir.create(bad); saveRDS(list(streams = list()), file.path(bad, "fifo_pin_live.rds"))
status <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
  c("--vanilla", file.path(repo, "tools", "extract-pin-reference.R"), paste0("--pin=", arg("pin")), paste0("--fifo=", bad),
    paste0("--out=", out)), stdout = TRUE, stderr = TRUE))
unchanged <- identical(tools::md5sum(list.files(out, full.names = TRUE, recursive = TRUE)), before)
ok <- c(ok, !is.null(attr(status, "status")) && unchanged)
say("%s extractor with a bad lot-stream record: refused (%s); output directory unchanged: %s",
    if (tail(ok, 1L)) "OK  " else "FAIL", paste(grep("digest", status, value = TRUE), collapse = " "), unchanged)
say("%d of %d checks as expected", sum(ok), length(ok))
if (!all(ok)) quit(status = 1L)
