# Cut 29, LDG-3296: validates the shared checkers of
# tests/testthat/helper-shared-fixtures.R once with the O7 controls
# (dev/lean_core/parity/o7_invariants.R, o7_lookahead.R), and shows that the
# reference comparison fails on one changed unaccepted cell. Not a recurring
# fault exercise.
#   Rscript checker_validation.R --lib=<installed build> --repo=<worktree>  (from a neutral directory)
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
lib <- arg("lib"); repo <- arg("repo")
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
h <- new.env(parent = asNamespace("ledgr"))
sys.source(file.path(repo, "tests", "testthat", "helper-shared-fixtures.R"), envir = h)
say <- function(...) cat(sprintf(...), "\n")
report <- function(label, broken, expect_broken) {
  ok <- if (expect_broken) length(broken) > 0L else length(broken) == 0L
  say("%s %s: %s", if (ok) "OK  " else "FAIL", label, if (length(broken)) paste(broken, collapse = " | ") else "no rule broken")
  ok
}
run <- h$ledgr_test_reference("costed_run")
cash <- h$ledgr_test_references$costed_run$opening_cash
first_fill <- which(run$ledger$event_type == "FILL")[[1L]]
corrupt <- function(table, column, row, delta) { x <- run; x[[table]][[column]][[row]] <- x[[table]][[column]][[row]] + delta; x }
ok <- c(
  report("the costed run", h$ledgr_test_invariant_violations(run, cash), FALSE),
  # O7's three corruptions of the first fill (o7_invariants.R --control=cash_delta|fee|lot_qty)
  report("control cash_delta + 0.01", h$ledgr_test_invariant_violations(corrupt("ledger", "cash_delta", first_fill, 0.01), cash), TRUE),
  report("control fee + 0.01", h$ledgr_test_invariant_violations(corrupt("ledger", "fee", first_fill, 0.01), cash), TRUE),
  report("control lot leg qty + 1", h$ledgr_test_invariant_violations(corrupt("fills", "qty", 1L, 1), cash), TRUE)
)
# O7's peeking control (o7_lookahead.R, peek_of): buy when the close two bars
# ahead is above today's, read from the snapshot's own bars.
peeking <- h$ledgr_test_references$costed_run
peeking$experiment <- function(snapshot) {
  raw <- DBI::dbGetQuery(ledgr:::ledgr_snapshot_connection(snapshot)$con, "SELECT instrument_id, ts_utc, close FROM snapshot_bars")
  bars <- data.frame(instrument_id = raw$instrument_id, ts = format(raw$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), close = raw$close)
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
cutoff <- as.POSIXct("2021-01-20", tz = "UTC")
ok <- c(ok,
  report("lookahead, the costed run", h$ledgr_test_lookahead_violations("costed_run", cutoff), FALSE),
  report("lookahead control, a peeking strategy", h$ledgr_test_lookahead_violations("peeking", cutoff, def = peeking), TRUE))
# One changed unaccepted cell: the frozen fills with one fee changed in its last digit.
frozen <- utils::read.csv(file.path(repo, "tests", "testthat", "fixtures", "fold-accounting", "costed-run-fills.csv"),
                          colClasses = "character", na.strings = "NA")
fills <- run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ]
current <- h$ledgr_test_canonical(fills, names(frozen))
changed <- frozen
changed$fee[[5L]] <- sprintf("%.17g", as.numeric(frozen$fee[[5L]]) * (1 + .Machine$double.eps))
ok <- c(ok, report("reference comparison, unchanged", if (identical(current, frozen)) character() else "differs", FALSE),
        report(sprintf("reference comparison, fills row 5 fee %s -> %s", frozen$fee[[5L]], changed$fee[[5L]]),
               if (identical(current, changed)) character() else "the exact comparison fails", TRUE))
say("%d of %d checks as expected", sum(ok), length(ok))
if (!all(ok)) quit(status = 1L)
