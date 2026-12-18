# Cut 44, decision (13): attribution of the fixture changes. Reads the four
# directories fixture_arm.R wrote (<root>/baseline, import, fill, both) and
# reports, per fixture, how many cells each arm changes, and on every table
# that carries fills (side, quantity, price, fee) the fill-round relation
# between the two pairs of arms with equal stored prices: baseline against
# fill, and import against both.
#
#   Rscript fixture_report.R <root> <out csv>
#
# Exits 1 when, among fills with equal side and quantity, a fee differs or an
# old price is not the eight-decimal round of the new one; when a quantity
# differs between two such arms outside the costed run; or when an arm
# stored something other than its input (or its eight-decimal round).
#
# This report counts and relates; it does not explain a changed quantity.
# The costed run's quantities follow cash through the weight cap, and their
# attribution is quantity_trace.R, which recomputes every published value
# of that run from the stored prices. The chronology printed here (cash
# differs before the first quantity does) is context, not an attribution.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
root <- a[[1L]]
arms <- c("baseline", "import", "fill", "both")
files <- utils::read.csv(file.path(root, "baseline", "summary.csv"), stringsAsFactors = FALSE)$fixture
read <- function(arm, f) {
  utils::read.csv(file.path(root, arm, f), colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
}
rows <- list()
status <- 0L
for (f in files) {
  t <- lapply(stats::setNames(arms, arms), read, f = f)
  cells <- function(x, y) sum(as.matrix(t[[x]]) != as.matrix(t[[y]]))
  row <- data.frame(fixture = f, cells = nrow(t$baseline) * ncol(t$baseline),
    import = cells("baseline", "import"), fill = cells("baseline", "fill"), both = cells("baseline", "both"),
    fills = NA_integer_, same_side_qty = NA_integer_, price_changed = NA_integer_, fee_differs = NA_integer_,
    not_the_round = NA_integer_, qty_differs = NA_integer_, stringsAsFactors = FALSE)
  if (all(c("side", "qty", "price", "fee") %in% names(t$baseline))) {
    tally <- c(fills = 0L, same = 0L, changed = 0L, fee = 0L, round = 0L, qty = 0L)
    for (pair in list(c("baseline", "fill"), c("import", "both"))) {
      old <- t[[pair[[1L]]]]
      new <- t[[pair[[2L]]]]
      same <- old$side == new$side & old$qty == new$qty
      po <- as.numeric(old$price)
      pn <- as.numeric(new$price)
      tally <- tally + c(nrow(old), sum(same), sum(same & old$price != new$price), sum(same & old$fee != new$fee),
        sum(same & round(pn, 8L) != po), sum(!same))
    }
    row[c("fills", "same_side_qty", "price_changed", "fee_differs", "not_the_round", "qty_differs")] <- as.list(unname(tally))
    if (tally[["fee"]] > 0L || tally[["round"]] > 0L) status <- 1L
    # A differing quantity is admitted only where quantity_trace.R explains it.
    if (tally[["qty"]] > 0L && !grepl("costed-run", f, fixed = TRUE)) status <- 1L
  }
  rows[[length(rows) + 1L]] <- row
}
out <- do.call(rbind, rows)
utils::write.csv(out, a[[2L]], row.names = FALSE)
print(out, row.names = FALSE)
# Chronology, as context. Where a later quantity differs between two arms
# with equal stored prices, booked cash should have differed first, because
# sizing reads equity. For each ledger and its equity curve: the instant of
# the first differing quantity and of the first differing cash. A quantity
# that differs with no earlier cash difference fails here; one that differs
# after cash did is not thereby explained (see quantity_trace.R).
ledgers <- list(c("fold-accounting/costed-run-ledger-events.csv", "fold-accounting/costed-run-equity-curve.csv"),
  c("fold-carrier/tight-cash-ledger-events.csv", "fold-carrier/tight-cash-equity-curve.csv"),
  c("strategy-outputs/sizing-ledger.csv", "strategy-outputs/sizing-equity.csv"))
trace_rows <- list()
for (l in ledgers) for (pair in list(c("baseline", "fill"), c("import", "both"))) {
  lo <- read(pair[[1L]], l[[1L]])
  ln <- read(pair[[2L]], l[[1L]])
  eo <- read(pair[[1L]], l[[2L]])
  en <- read(pair[[2L]], l[[2L]])
  q <- which(lo$qty != ln$qty | lo$side != ln$side)
  cash <- which(eo$cash != en$cash)
  first_qty <- if (length(q)) lo$ts_utc[[q[[1L]]]] else NA_character_
  first_cash <- if (length(cash)) eo$ts_utc[[cash[[1L]]]] else NA_character_
  explained <- is.na(first_qty) || (!is.na(first_cash) && first_cash < first_qty)
  if (!explained) status <- 1L
  trace_rows[[length(trace_rows) + 1L]] <- data.frame(ledger = l[[1L]], old = pair[[1L]], new = pair[[2L]],
    first_differing_quantity = first_qty, first_differing_cash = first_cash, cash_first = explained, stringsAsFactors = FALSE)
}
cash_trace <- do.call(rbind, trace_rows)
cat("\nchronology (context only): the first differing quantity and the first differing cash\n")
print(cash_trace, row.names = FALSE)
utils::write.csv(cash_trace, sub("[.]csv$", "_cash_trace.csv", a[[2L]]), row.names = FALSE)

bars <- do.call(rbind, lapply(arms, function(arm) {
  cbind(arm = arm, utils::read.csv(file.path(root, arm, "scenario_bars.csv"), stringsAsFactors = FALSE))
}))
cat("\nwhat each arm stored for the three scenarios, against their raw input doubles:\n")
print(bars, row.names = FALSE)
exact <- bars$arm %in% c("import", "both")
if (any(bars$equals_input[exact] != bars$stored_prices[exact]) ||
    any(bars$equals_round8[!exact] != bars$stored_prices[!exact])) status <- 1L
cat("FIXTURE REPORT", if (status == 0L) "OK" else "FAILED", "\n")
quit(status = status)
