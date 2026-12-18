# Cut 44, decision (13): the costed run's fixture tables of one arm, checked
# link by link against the scenario's arithmetic. Every published quantity,
# price, fee, cash delta, position, cash and equity value must be the value
# this script computes from the arm's stored opens and closes and the
# scenario's constants. If every link holds bit for bit, a number of the arm
# can differ from another arm's only because a stored price differs or
# because the booked fill price is rounded or not; nothing else enters.
#
#   Rscript quantity_trace.R <arm dir> <8|none> [<out csv>]
#
# <arm dir> is a directory written by fixture_arm.R (it holds
# costed_run_bars.csv and the fixture folders). The second argument says
# whether the arm rounds the booked fill price to eight decimals (the
# baseline and import arms) or books it as it is (the fill and both arms and
# the candidate). Exits 1 on the first kind of link that fails, after
# printing every count.
#
# The scenario, as tests/testthat/helper-workloads.R costed_run() writes it:
# instruments A, B, C; 5000 opening cash; on every third pulse a rebalance
# to weights 0.3, 0.3, 0.2 of 0.9 of equity, floored to whole units,
# otherwise hold; a 25 percent weight cap; a cost chain of a 10 bps spread,
# a fixed fee of 1 and 5 bps of notional; fills at the next open.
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
#                         sqrt(.Machine$double.eps)        (R/fold-plan.R)
#   price                 open * (1 + 10 / 20000) for a buy, (1 - 10 / 20000)
#                         for a sell             (R/cost-model.R)
#   fee                   (0 + 1) + abs(quantity * price) * 5 / 10000, on the
#                         price before any rounding       (R/cost-model.R)
#   cash delta            -(quantity * booked + fee) for a buy,
#                         quantity * booked - fee for a sell
#                                 (R/ledger-writer.R, publication deltas)
#   cash                  the pulse's cash deltas added one after the other,
#                         in event order      (R/fold-loop.R, ledgr_cash_scan)
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3, a[[2L]] %in% c("8", "none"))
dir <- a[[1L]]
round8 <- identical(a[[2L]], "8")
read <- function(...) {
  utils::read.csv(file.path(dir, ...), colClasses = "character", na.strings = character(), check.names = FALSE)
}
num <- function(x) as.numeric(x)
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
pulses <- equity$ts_utc
stopifnot(!is.unsorted(pulses), !anyDuplicated(pulses))
price_at <- function(field, ts) {
  x <- bars[bars$ts_utc == ts, ]
  stats::setNames(num(x[[field]]), x$instrument_id)[ids]
}

checked <- c(equity_identity = 0L, positions_value = 0L, cash_path = 0L, position_before = 0L, sized_target = 0L,
  capped_target = 0L, fill_presence = 0L, fill_quantity = 0L, fill_price = 0L, fill_fee = 0L, cash_delta = 0L,
  position_delta = 0L, fills_table = 0L)
failed <- checked
first_failure <- character()
check <- function(link, ok, where) {
  checked[[link]] <<- checked[[link]] + length(ok)
  bad <- !ok | is.na(ok)
  failed[[link]] <<- failed[[link]] + sum(bad)
  if (any(bad) && !(link %in% names(first_failure))) first_failure[[link]] <<- where
}
same <- function(x, y) (is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & x == y)

pos <- stats::setNames(numeric(3L), ids)
cash <- 5000
led <- data.frame(ts = ledger$ts_utc, id = ledger$instrument_id, side = ledger$side, qty = num(ledger$qty),
  price = num(ledger$price), fee = num(ledger$fee), cash_delta = num(ledger$cash_delta),
  position_delta = num(ledger$position_delta), seq = num(ledger$event_seq), stringsAsFactors = FALSE)
led <- led[order(led$seq), ]
used <- logical(nrow(led))
for (i in seq_along(pulses)) {
  ts <- pulses[[i]]
  # The fills of the previous decision are booked before this pulse's mark.
  ev <- which(led$ts == ts)
  for (k in ev) {
    cash <- cash + led$cash_delta[[k]]
    pos[[led$id[[k]]]] <- pos[[led$id[[k]]]] + led$position_delta[[k]]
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
  if (anyNA(d$instrument_id)) {
    check("position_before", FALSE, ts)
    next
  }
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
  if (i == length(pulses)) {
    # The final pulse has no next open: nothing executes.
    check("fill_presence", !any(led$ts > ts), ts)
    next
  }
  nxt <- pulses[[i + 1L]]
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
# Every ledger event was explained by a decision.
check("fill_presence", all(used), "a ledger event no decision asked for")
# The fills table carries the same events.
f <- fills[order(num(fills$event_seq)), ]
f <- f[!duplicated(f$event_seq), ]
m <- match(num(f$event_seq), led$seq)
check("fills_table", !is.na(m) & same(num(f$qty), led$qty[m]) & same(num(f$price), led$price[m]) &
  same(num(f$fee), led$fee[m]) & f$side == led$side[m] & f$instrument_id == led$id[m], "fills table")

out <- data.frame(link = names(checked), checked = unname(checked), failed = unname(failed),
  first_failure = unname(ifelse(names(checked) %in% names(first_failure), first_failure[names(checked)], "")),
  stringsAsFactors = FALSE)
print(out, row.names = FALSE, right = FALSE)
if (length(a) == 3L) utils::write.csv(out, a[[3L]], row.names = FALSE)
ok <- sum(failed) == 0L
cat(sprintf("QUANTITY TRACE %s: %d ledger events, %d links checked, %d failed\n", if (ok) "OK" else "FAILED",
  nrow(led), sum(checked), sum(failed)))
quit(status = if (ok) 0L else 1L)
