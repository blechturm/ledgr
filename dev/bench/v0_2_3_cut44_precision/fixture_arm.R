# Cut 44, decision (13): the suite's frozen economic tables as one arm
# produces them.
#
#   Rscript fixture_arm.R <source tree> <library> <out dir>
#
# For every fixture file named below it runs the scenario the test runs (the
# tree's tests/testthat/helper-workloads.R, which computes no expected value)
# against the installed arm, takes the columns and rows the test compares,
# writes each cell in the fixture's canonical text (doubles with 17
# significant digits, times as ISO 8601 UTC, missing values as an unquoted
# NA) and writes the table to <out dir>/<fixture folder>/<file> in the
# existing file's quoting and line endings.
#
# On the baseline arm the result must equal the existing fixture byte for
# byte; the script stops when it does not. That is the proof that the
# scenario, the projection and the text form are the fixture's own, so that
# the same script on another arm yields that arm's table and nothing else.
# It also writes <out dir>/summary.csv: per fixture the number of cells and
# of cells that differ from the existing fixture.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L)
tree <- normalizePath(a[[1L]], winslash = "/")
out <- a[[3L]]
stopifnot(!file.exists(out))
.libPaths(c(a[[2L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[2L]], winslash = "/"))))
arm_file <- file.path(a[[2L]], "arm.txt")
arm <- if (file.exists(arm_file)) readLines(arm_file)[[1L]] else "candidate"
source(file.path(tree, "tests/testthat/helper-data.R"), local = TRUE)
source(file.path(tree, "tests/testthat/helper-workloads.R"), local = TRUE)
fixtures <- file.path(tree, "tests/testthat/fixtures")

read_bytes <- function(path) readBin(path, "raw", file.info(path)$size)
frozen_text <- function(path) {
  utils::read.csv(path, colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
}
# Which fields of one CSV line are quoted.
quoted_fields <- function(line) {
  chars <- strsplit(line, "", fixed = TRUE)[[1L]]
  flags <- logical()
  inside <- FALSE
  start <- TRUE
  quoted <- FALSE
  for (ch in chars) {
    if (start) {
      quoted <- identical(ch, "\"")
      start <- FALSE
      if (quoted) {
        inside <- TRUE
        next
      }
    }
    if (identical(ch, "\"")) {
      inside <- !inside
    } else if (identical(ch, ",") && !inside) {
      flags <- c(flags, quoted)
      start <- TRUE
    }
  }
  c(flags, if (start) FALSE else quoted)
}
cell_text <- function(x) {
  if (inherits(x, "POSIXct")) return(ifelse(is.na(x), "NA", format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")))
  if (is.numeric(x)) return(ifelse(is.na(x), "NA", sprintf("%.17g", x)))
  x <- as.character(x)
  ifelse(is.na(x), "NA", x)
}

# The scenarios build their own bars. A tracer on the importer keeps each
# scenario's raw input doubles and store path, so that what the arm stored
# can be set against what it was given (<out dir>/scenario_bars.csv).
captured <- new.env()
captured$x <- list()
trace("ledgr_snapshot_from_df", where = asNamespace("ledgr"), print = FALSE, tracer = bquote({
  keep <- .(captured)
  keep$x[[length(keep$x) + 1L]] <- list(bars = bars_df, path = db_path)
}))
costed <- costed_run()
tight <- tight_cash_run()
notice <- sizing_notice_run()
untrace("ledgr_snapshot_from_df", where = asNamespace("ledgr"))
stopifnot(length(captured$x) == 3L)
double_bits <- function(x) {
  m <- matrix(sprintf("%02x", as.integer(writeBin(as.numeric(x), raw(), size = 8L, endian = "big"))), nrow = 8L)
  do.call(paste0, lapply(1:8, function(i) m[i, ]))
}
scenario_bars <- do.call(rbind, Map(function(scenario, cap) {
  con <- ledgr_db_init(cap$path)
  stored <- DBI::dbGetQuery(con, "SELECT instrument_id, ts_utc, open, high, low, close FROM snapshot_bars")
  DBI::dbDisconnect(con, shutdown = TRUE)
  given <- as.data.frame(cap$bars)
  at <- match(paste(stored$instrument_id, as.numeric(stored$ts_utc)), paste(given$instrument_id, as.numeric(given$ts_utc)))
  stopifnot(!anyNA(at))
  s <- unlist(stored[c("open", "high", "low", "close")], use.names = FALSE)
  g <- unlist(given[at, c("open", "high", "low", "close")], use.names = FALSE)
  data.frame(scenario = scenario, stored_prices = length(s), equals_input = sum(double_bits(s) == double_bits(g)),
    equals_round8 = sum(double_bits(s) == double_bits(round(g, 8L))),
    round_changes_value = sum(double_bits(round(g, 8L)) != double_bits(g)), stringsAsFactors = FALSE)
}, c("costed_run", "tight_cash_run", "sizing_notice_run"), captured$x))
by <- function(x, ...) x[order(..., method = "radix"), , drop = FALSE]
specs <- list(
  list("fold-accounting", "costed-run-fills.csv", function(f) by(costed$fills, costed$fills$event_seq, costed$fills$action)),
  list("fold-accounting", "costed-run-ledger-events.csv", function(f) by(costed$ledger, costed$ledger$event_seq)),
  list("fold-accounting", "costed-run-equity-curve.csv", function(f) by(costed$equity, costed$equity$ts_utc)),
  list("fold-accounting", "cost-resolution.csv", function(f) {
    g <- data.frame(case = f$case, model = f$model, row = as.integer(f$row), side = as.integer(f$side),
      qty = as.numeric(f$qty), open = as.numeric(f$open), price = NA_real_, fee = NA_real_, stringsAsFactors = FALSE)
    for (case in unique(g$case)) {
      r <- g$case == case
      resolve <- ledgr:::ledgr_cost_resolver_from_model(eval(str2lang(g$model[r][[1L]])))
      res <- resolve(g$side[r], g$qty[r], g$open[r])
      g$price[r] <- res$price
      g$fee[r] <- res$fee
    }
    g
  }),
  list("fold-carrier", "tight-cash-ledger-events.csv", function(f) by(tight$ledger, tight$ledger$event_seq)),
  list("fold-carrier", "tight-cash-equity-curve.csv", function(f) by(tight$equity, tight$equity$ts_utc)),
  list("fold-carrier", "tight-cash-diagnostics.csv", function(f) by(tight$diagnostics, tight$diagnostics$diagnostic_seq)),
  list("strategy-outputs", "sizing-diagnostics.csv", function(f) {
    d <- by(notice$diagnostics, notice$diagnostics$diagnostic_seq)
    d[d$ts_utc <= max(as.POSIXct(f$ts_utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")), , drop = FALSE]
  }),
  list("strategy-outputs", "sizing-fills.csv", function(f) by(notice$fills, notice$fills$event_seq, notice$fills$action)),
  list("strategy-outputs", "sizing-ledger.csv", function(f) by(notice$ledger, notice$ledger$event_seq)),
  list("strategy-outputs", "sizing-equity.csv", function(f) by(notice$equity, notice$equity$ts_utc)),
  list("risk", "risk-decisions.csv", function(f) costed$diagnostics[costed$diagnostics$stage == "decision", , drop = FALSE]))

summary <- list()
for (spec in specs) {
  rel <- file.path(spec[[1L]], spec[[2L]])
  path <- file.path(fixtures, rel)
  bytes <- read_bytes(path)
  crlf <- any(bytes == as.raw(13L))
  lines <- strsplit(gsub("\r", "", rawToChar(bytes), fixed = TRUE), "\n", fixed = TRUE)[[1L]]
  frozen <- frozen_text(path)
  got <- as.data.frame(spec[[3L]](frozen))
  missing <- setdiff(names(frozen), names(got))
  if (length(missing)) stop(rel, ": the run has no column ", paste(missing, collapse = ", "))
  got <- got[, names(frozen), drop = FALSE]
  if (nrow(got) != nrow(frozen)) stop(sprintf("%s: %d rows, the fixture has %d", rel, nrow(got), nrow(frozen)))
  text <- as.data.frame(lapply(got, cell_text), stringsAsFactors = FALSE, check.names = FALSE)
  is_na <- as.data.frame(lapply(got, is.na), check.names = FALSE)
  # The existing file's quoting: a column is quoted when any of its cells is.
  q <- do.call(rbind, lapply(lines[-1L], quoted_fields))
  if (ncol(q) != ncol(frozen)) stop(rel, ": could not read the quoting of the existing file")
  column_quoted <- apply(q, 2L, any)
  render <- function(tab, na) {
    body <- vapply(seq_len(nrow(tab)), function(i) {
      cells <- vapply(seq_along(tab), function(j) {
        v <- tab[[j]][[i]]
        if (column_quoted[[j]] && !na[[j]][[i]]) paste0("\"", gsub("\"", "\"\"", v, fixed = TRUE), "\"") else v
      }, character(1))
      paste(cells, collapse = ",")
    }, character(1))
    paste0(paste(c(lines[[1L]], body), collapse = if (crlf) "\r\n" else "\n"), if (crlf) "\r\n" else "\n")
  }
  differ <- sum(as.matrix(text) != as.matrix(frozen))
  if (identical(arm, "baseline")) {
    if (differ > 0L) stop(sprintf("%s: the baseline arm differs from the fixture in %d cells", rel, differ))
    if (!identical(charToRaw(enc2utf8(render(text, is_na))), bytes)) {
      stop(rel, ": the baseline arm's cells are equal but the written file is not the fixture byte for byte")
    }
  }
  target <- file.path(out, rel)
  dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
  writeBin(charToRaw(enc2utf8(render(text, is_na))), target)
  summary[[length(summary) + 1L]] <- data.frame(fixture = rel, rows = nrow(frozen), cells = nrow(frozen) * ncol(frozen),
    differ_from_fixture = differ, stringsAsFactors = FALSE)
}
summary <- do.call(rbind, summary)
utils::write.csv(summary, file.path(out, "summary.csv"), row.names = FALSE)
utils::write.csv(scenario_bars, file.path(out, "scenario_bars.csv"), row.names = FALSE)
# The costed run's stored opens and closes, for quantity_trace.R.
con <- ledgr_db_init(captured$x[[1L]]$path)
costed_bars <- DBI::dbGetQuery(con, "SELECT instrument_id, ts_utc, open, close FROM snapshot_bars ORDER BY instrument_id, ts_utc")
DBI::dbDisconnect(con, shutdown = TRUE)
costed_bars$ts_utc <- format(costed_bars$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
costed_bars$open <- sprintf("%.17g", costed_bars$open)
costed_bars$close <- sprintf("%.17g", costed_bars$close)
utils::write.csv(costed_bars, file.path(out, "costed_run_bars.csv"), row.names = FALSE)
print(summary, row.names = FALSE)
print(scenario_bars, row.names = FALSE)
cat("FIXTURES arm", arm, "written to", basename(out), "\n")
