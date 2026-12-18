# Cut 44, decision (13): the costed run's fixture tables of one arm, checked
# against the scenario row by row and link by link. Every row of the four
# published tables must be a row the scenario produces, and every published
# quantity, price, fee, realized P&L, cash delta, position, cash and equity
# value must be the value this script computes from the arm's stored opens
# and closes and the scenario's constants. If every check holds bit for
# bit, a number of the arm can differ from another arm's only because a
# stored price differs or because the booked fill price is rounded or not;
# nothing else enters.
#
#   Rscript quantity_trace.R <arm dir> <8|none> [<out csv>]
#
# <arm dir> is a directory written by fixture_arm.R (it holds
# costed_run_bars.csv and the fixture folders). The second argument says
# whether the arm rounds the booked fill price to eight decimals (the
# baseline and import arms) or books it as it is (the fill and both arms and
# the candidate). Prints every count and exits 1 when any check fails.
#
# The scenario, as tests/testthat/helper-workloads.R costed_run() writes it:
# instruments A, B, C on 30 daily pulses from 2021-01-04; 5000 opening cash;
# on every third pulse a rebalance to weights 0.3, 0.3, 0.2 of 0.9 of
# equity, floored to whole units, otherwise hold; a 25 percent weight cap;
# a cost chain of a 10 bps spread, a fixed fee of 1 and 5 bps of notional;
# fills at the next open; long only.
#
# The tables (what must be there, and nothing else):
#   equity curve    one row per pulse, in clock order
#   risk decisions  one row per pulse and instrument, stage "decision",
#                   diagnostic sequence strictly increasing
#   ledger events   event sequence 1, 2, ... without a gap, every event a
#                   FILL at a pulse of the clock, every event asked for by a
#                   decision and every asked-for fill present
#   fills           per ledger event its legs and no other row: a buy has one
#                   OPEN leg, a sale one CLOSE leg (and an OPEN leg only for
#                   a quantity beyond the lots, which long-only never has),
#                   each with its event's time, instrument, side and price
#
# The arithmetic, in the product's own operation order (the functions are
# named so the reader can set the two side by side):
#   equity at a decision  cash + positions_value          (R/fold-loop.R, P2)
#   positions_value       sum(position * close), held ones (R/fold-loop.R, P1)
#   sized target          floor(((w * 0.9) * equity) * 1 / close)
#                                                 (R/strategy-helpers.R)
#   capped target         sign * pmin(abs(target), (0.25 * equity) / close)
#                                   (R/risk-model.R, ledgr_apply_risk_plan)
#   fill                  quantity abs(capped - position), when it exceeds
#                         sqrt(.Machine$double.eps)        (R/fold-loop.R)
#   price                 open * (1 + 10 / 20000) for a buy, (1 - 10 / 20000)
#                         for a sell             (R/cost-model.R)
#   fee                   (0 + 1) + abs(quantity * price) * 5 / 10000, on the
#                         price before any rounding       (R/cost-model.R)
#   cash delta            -(quantity * booked + fee) for a buy,
#                         quantity * booked - fee for a sell
#                                 (R/ledger-writer.R, publication deltas)
#   cash                  the pulse's cash deltas added one after the other,
#                         in event order      (R/fold-loop.R, ledgr_cash_scan)
#   lots                  a buy appends a lot of its quantity at its booked
#                         price; a sale consumes lots first in, first out
#                                 (R/lot-accounting.R, ledgr_lot_general)
#   realized P&L          per consumed lot ((booked - lot price) * 1) * take,
#                         added lot after lot; a remainder or lot within
#                         .Machine$double.eps * max(1, quantity, lot) of zero
#                         is zero            (R/lot-accounting.R)
#   leg fee               fee * close / (close + open) on the closing leg,
#                         the rest on the opening leg
#                                 (R/lot-accounting.R, ledgr_fill_leg_fees)
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3, a[[2L]] %in% c("8", "none"))
dir <- a[[1L]]
round8 <- identical(a[[2L]], "8")
read <- function(...) {
  utils::read.csv(file.path(dir, ...), colClasses = "character", na.strings = character(), check.names = FALSE)
}
num <- function(x) suppressWarnings(as.numeric(x))
bars <- read("costed_run_bars.csv")
ledger <- read("fold-accounting", "costed-run-ledger-events.csv")
fills <- read("fold-accounting", "costed-run-fills.csv")
equity <- read("fold-accounting", "costed-run-equity-curve.csv")
decisions <- read("risk", "risk-decisions.csv")

ids <- c("A", "B", "C")
weights <- c(A = 0.3, B = 0.3, C = 0.2)
invest <- 0.9
cap_weight <- 0.25
tol <- sqrt(.Machine$double.eps)
clock <- format(as.POSIXct("2021-01-04", tz = "UTC") + 86400 * 0:29, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

links <- c("clock", "bar_rows", "decision_rows", "ledger_rows", "fill_rows", "equity_identity", "positions_value",
  "cash_path", "position_before", "sized_target", "capped_target", "fill_presence", "fill_quantity", "fill_price",
  "fill_fee", "cash_delta", "position_delta", "leg_quantity", "leg_fee", "realized_pnl")
checked <- stats::setNames(integer(length(links)), links)
failed <- checked
first_failure <- character()
check <- function(link, ok, where) {
  checked[[link]] <<- checked[[link]] + length(ok)
  bad <- !ok | is.na(ok)
  failed[[link]] <<- failed[[link]] + sum(bad)
  if (any(bad) && !(link %in% names(first_failure))) first_failure[[link]] <<- where
}
same <- function(x, y) (is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & x == y)
finish <- function() {
  out <- data.frame(link = names(checked), checked = unname(checked), failed = unname(failed),
    first_failure = unname(ifelse(names(checked) %in% names(first_failure), first_failure[names(checked)], "")),
    stringsAsFactors = FALSE)
  print(out, row.names = FALSE, right = FALSE)
  if (length(a) == 3L) utils::write.csv(out, a[[3L]], row.names = FALSE)
  ok <- sum(failed) == 0L
  cat(sprintf("QUANTITY TRACE %s: %d ledger events, %d fill rows, %d checks, %d failed\n", if (ok) "OK" else "FAILED",
    nrow(ledger), nrow(fills), sum(checked), sum(failed)))
  quit(status = if (ok) 0L else 1L)
}

# ---- The tables' rows and keys ----------------------------------------------
check("clock", identical(equity$ts_utc, clock), "the equity curve is not one row per pulse in clock order")
bar_key <- paste(bars$instrument_id, bars$ts_utc)
check("bar_rows", nrow(bars) == 90L && !anyDuplicated(bar_key) &&
  setequal(bar_key, paste(rep(ids, each = 30L), rep(clock, 3L))), "stored bars are not one per instrument and pulse")
decision_key <- paste(decisions$ts_utc, decisions$instrument_id)
check("decision_rows", nrow(decisions) == 90L, "risk decisions: not 90 rows")
check("decision_rows", !anyDuplicated(decision_key), "risk decisions: a pulse and instrument twice")
check("decision_rows", setequal(decision_key, paste(rep(clock, each = 3L), rep(ids, 30L))),
  "risk decisions: not one row per pulse and instrument")
check("decision_rows", all(decisions$stage == "decision"), "risk decisions: a stage other than decision")
dseq <- num(decisions$diagnostic_seq)
check("decision_rows", !anyNA(dseq) && all(diff(dseq) > 0) && !is.unsorted(decisions$ts_utc),
  "risk decisions: the diagnostic sequence does not rise with the pulses")
n_led <- nrow(ledger)
check("ledger_rows", identical(num(ledger$event_seq), as.numeric(seq_len(n_led))),
  "ledger: the event sequence is not 1, 2, ... in order")
check("ledger_rows", all(ledger$event_type == "FILL"), "ledger: an event that is not a FILL")
check("ledger_rows", all(ledger$ts_utc %in% clock) && !is.unsorted(ledger$ts_utc), "ledger: an event off the clock or out of order")
check("ledger_rows", all(ledger$instrument_id %in% ids) && all(ledger$side %in% c("BUY", "SELL")),
  "ledger: an unknown instrument or side")
if (sum(failed) > 0L) finish()

price_at <- function(field, ts) {
  x <- bars[bars$ts_utc == ts, ]
  stats::setNames(num(x[[field]]), x$instrument_id)[ids]
}
led <- data.frame(ts = ledger$ts_utc, id = ledger$instrument_id, side = ledger$side, qty = num(ledger$qty),
  price = num(ledger$price), fee = num(ledger$fee), cash_delta = num(ledger$cash_delta),
  position_delta = num(ledger$position_delta), seq = num(ledger$event_seq), stringsAsFactors = FALSE)
used <- logical(n_led)

# ---- The run, pulse by pulse -------------------------------------------------
pos <- stats::setNames(numeric(3L), ids)
cash <- 5000
lots <- stats::setNames(replicate(3L, list(qty = numeric(), price = numeric()), simplify = FALSE), ids)
legs <- list()
add_leg <- function(k, action, qty, fee, realized) {
  legs[[length(legs) + 1L]] <<- data.frame(seq = led$seq[[k]], action = action, ts = led$ts[[k]], id = led$id[[k]],
    side = led$side[[k]], qty = qty, price = led$price[[k]], fee = fee, realized = realized, stringsAsFactors = FALSE)
}
for (i in seq_along(clock)) {
  ts <- clock[[i]]
  # The fills of the previous decision are booked before this pulse's mark.
  for (k in which(led$ts == ts)) {
    cash <- cash + led$cash_delta[[k]]
    pos[[led$id[[k]]]] <- pos[[led$id[[k]]]] + led$position_delta[[k]]
    # The lot book: a buy opens a lot, a sale consumes lots first in, first out.
    book <- lots[[led$id[[k]]]]
    q <- led$qty[[k]]
    p <- led$price[[k]]
    close_qty <- 0
    realized <- 0
    remaining <- q
    if (identical(led$side[[k]], "SELL")) {
      while (remaining > 0 && length(book$qty) > 0L) {
        current <- book$qty[[1L]]
        take <- min(current, remaining)
        realized <- realized + ((p - book$price[[1L]]) * 1) * take
        current <- current - take
        left <- remaining - take
        close_qty <- close_qty + take
        lot_tol <- .Machine$double.eps * max(1, abs(q), abs(current))
        if (abs(left) <= lot_tol) left <- 0
        remaining <- left
        if (current <= lot_tol) {
          book$qty <- book$qty[-1L]
          book$price <- book$price[-1L]
        } else {
          book$qty[[1L]] <- current
        }
      }
    }
    open_qty <- remaining
    if (open_qty > 0) {
      book$qty <- c(book$qty, open_qty)
      book$price <- c(book$price, p)
    }
    lots[[led$id[[k]]]] <- book
    total <- close_qty + open_qty
    close_fee <- if (close_qty > 0) led$fee[[k]] * close_qty / total else 0
    open_fee <- if (open_qty > 0) led$fee[[k]] - close_fee else 0
    if (close_qty > 0) add_leg(k, "CLOSE", close_qty, close_fee, realized)
    if (open_qty > 0) add_leg(k, "OPEN", open_qty, open_fee, 0)
    # Long only: a sale never exceeds the lots and a buy never closes.
    check("leg_quantity", if (identical(led$side[[k]], "SELL")) open_qty == 0 && close_qty > 0 else close_qty == 0 && open_qty > 0,
      paste(ts, led$id[[k]]))
  }
  close <- price_at("close", ts)
  held <- pos != 0
  pv <- if (any(held)) sum(pos[held] * close[held]) else 0
  row <- equity[i, ]
  check("cash_path", same(num(row$cash), cash), ts)
  check("positions_value", same(num(row$positions_value), pv), ts)
  check("equity_identity", same(num(row$equity), num(row$cash) + num(row$positions_value)), ts)
  eq <- cash + pv

  d <- decisions[decisions$ts_utc == ts, ]
  d <- d[match(ids, d$instrument_id), ]
  check("position_before", same(num(d$position_before), unname(pos)), ts)
  sized <- if (i %% 3L == 0L) floor(((weights[ids] * invest) * eq) * 1 / close) else pos
  check("sized_target", same(num(d$target_before_risk), unname(sized)), ts)
  capped <- unname(sized)
  nonzero <- abs(capped) > tol
  if (any(nonzero) && eq != 0) {
    capped[nonzero] <- sign(capped[nonzero]) * pmin(abs(capped[nonzero]), (cap_weight * eq) / close[nonzero])
  } else {
    capped[nonzero] <- 0
  }
  check("capped_target", same(num(d$target_after_risk), capped), ts)

  delta <- capped - unname(pos)
  wanted <- abs(delta) > tol
  if (i == length(clock)) {
    # The final pulse has no next open: nothing executes.
    check("fill_presence", !any(led$ts > ts), ts)
    next
  }
  nxt <- clock[[i + 1L]]
  open <- price_at("open", nxt)
  for (j in seq_along(ids)) {
    k <- which(led$ts == nxt & led$id == ids[[j]])
    if (!wanted[[j]]) {
      check("fill_presence", length(k) == 0L, paste(ts, ids[[j]]))
      next
    }
    check("fill_presence", length(k) == 1L, paste(ts, ids[[j]]))
    if (length(k) != 1L) next
    used[[k]] <- TRUE
    buy <- delta[[j]] > 0
    qty <- abs(delta[[j]])
    where <- paste(nxt, ids[[j]])
    check("fill_quantity", same(led$qty[[k]], qty) && identical(led$side[[k]], if (buy) "BUY" else "SELL"), where)
    unrounded <- open[[j]] * (if (buy) 1 + 10 / 20000 else 1 - 10 / 20000)
    booked <- if (round8) round(unrounded, 8L) else unrounded
    check("fill_price", same(led$price[[k]], booked), where)
    fee <- 0
    fee <- fee + 1
    fee <- fee + abs(qty * unrounded) * 5 / 10000
    check("fill_fee", same(led$fee[[k]], fee), where)
    cd <- if (buy) -(qty * booked + fee) else +(qty * booked - fee)
    check("cash_delta", same(led$cash_delta[[k]], cd), where)
    check("position_delta", same(led$position_delta[[k]], if (buy) qty else -qty), where)
  }
}
# Every ledger event was asked for by a decision.
check("fill_presence", all(used), "a ledger event no decision asked for")

# ---- The fills table: exactly the legs of the ledger events ------------------
want <- do.call(rbind, legs)
want_key <- paste(want$seq, want$action)
have_key <- paste(num(fills$event_seq), fills$action)
check("fill_rows", nrow(fills) == nrow(want), sprintf("fills: %d rows, the ledger's events have %d legs", nrow(fills), nrow(want)))
check("fill_rows", !anyDuplicated(have_key), "fills: an event and action twice")
check("fill_rows", setequal(have_key, want_key), "fills: a leg missing or a row that is no leg of a ledger event")
m <- match(want_key, have_key)
present <- !is.na(m)
f <- fills[m[present], ]
w <- want[present, ]
check("fill_rows", f$ts_utc == w$ts & f$instrument_id == w$id & f$side == w$side, "fills: a time, instrument or side that is not its event's")
check("fill_price", same(num(f$price), w$price), "fills table")
check("leg_quantity", same(num(f$qty), w$qty), "fills table")
check("leg_fee", same(num(f$fee), w$fee), "fills table")
check("realized_pnl", same(num(f$realized_pnl), w$realized), "fills table")
finish()
