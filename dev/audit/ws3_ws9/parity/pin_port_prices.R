# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_prices.R <capture-dir> <fresh-out>
# Arithmetic reconstruction of the two named recipes, without calling ledgr
# internals. The recorded rule rounds input opens/marks and booked prices;
# the exact rule rounds neither. Fees precede final booking-price rounding.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L, !dir.exists(a[[2L]]))
dir.create(a[[2L]], recursive = TRUE)
num <- function(d, names) {
  for (n in intersect(names, names(d))) d[[n]] <- as.numeric(d[[n]])
  d
}
stamp <- function(x) substr(as.character(x), 1L, 10L)
ulp <- function(x) ifelse(x == 0, 2^-1074, 2^(floor(log2(abs(x))) - 52))
replay <- function(bars, batch, rounded, chain, initial_cash, cap) {
  ids <- c("A", "B", "C"); dates <- sort(unique(stamp(bars$ts_utc)))
  cash <- initial_cash; held <- target <- stats::setNames(numeric(3L), ids)
  fills <- list(); eq <- list()
  for (k in seq_along(dates)) {
    b <- bars[stamp(bars$ts_utc) == dates[[k]], ]; b <- b[match(ids, b$instrument_id), ]
    change <- target - held
    at <- c(which(change < 0), which(change > 0))
    for (i in at) {
      qty <- abs(change[[i]])
      input <- if (rounded) round(b$open[[i]], 8L) else b$open[[i]]
      spread <- chain$steps[[1L]]$args$bps
      fixed <- chain$steps[[2L]]$args$amount
      notional <- chain$steps[[3L]]$args$bps
      transformed <- input * if (change[[i]] > 0) 1 + spread / 20000 else 1 - spread / 20000
      fee <- (0 + fixed) + abs(qty * transformed) * notional / 10000
      price <- if (rounded) round(transformed, 8L) else transformed
      delta <- if (change[[i]] > 0) -(qty * price + fee) else qty * price - fee
      cash <- cash + delta
      held[[i]] <- target[[i]]
      fills[[length(fills) + 1L]] <- data.frame(ts = dates[[k]], instrument_id = ids[[i]],
        side = if (change[[i]] > 0) "BUY" else "SELL", qty = qty, price = price,
        fee = fee, cash_delta = delta, cash_after = cash, input_open = b$open[[i]], transformed = transformed)
    }
    mark <- if (rounded) round(b$close, 8L) else b$close
    equity <- cash + sum(held * mark)
    eq[[k]] <- data.frame(ts = dates[[k]], cash = cash, equity = equity)
    active <- if (batch) k %in% seq(2L, 30L, 4L) else k %in% seq(3L, 30L, 3L)
    target <- if (active) floor(c(0.3, 0.3, 0.2) * 0.9 * equity / mark) else held
    target <- pmin(target, (cap * equity) / mark)
  }
  list(fills = do.call(rbind, fills), equity = do.call(rbind, eq))
}
rows <- list()
for (id in c("s2_sizing_batch", "s2_sizing_combo")) {
  d <- readRDS(file.path(a[[1L]], paste0(id, "_tables.rds")))
  bars <- d$bars[[1L]]
  bs <- intToUtf8(92L)
  config_text <- gsub(paste0(bs, bs), bs, d$oracle$run$runs$config_json[[1L]], fixed = TRUE)
  config <- jsonlite::fromJSON(config_text, simplifyVector = FALSE)
  chain <- jsonlite::fromJSON(config$cost_model$cost_plan_json, simplifyVector = FALSE)
  risk <- jsonlite::fromJSON(config$risk_chain$risk_plan_json, simplifyVector = FALSE)
  stopifnot(identical(vapply(chain$steps, `[[`, "", "type_id"), c("spread_bps", "fixed_fee", "notional_bps_fee")))
  initial_cash <- config$backtest$initial_cash
  cap <- risk$steps[[1L]]$args$max_weight$value
  stopifnot(initial_cash == 5000, cap == 0.25)
  sims <- list(rounded = replay(bars, id == "s2_sizing_batch", TRUE, chain, initial_cash, cap),
               exact = replay(bars, id == "s2_sizing_batch", FALSE, chain, initial_cash, cap))
  old <- num(d$oracle$run$ledger_events, c("qty", "price", "fee", "cash_delta"))
  now <- num(d$now$run$ledger_events, c("qty", "price", "fee", "cash_delta"))
  old <- old[old$event_type == "FILL", ]; now <- now[now$event_type == "FILL", ]
  key <- function(x) paste(stamp(if ("ts_utc" %in% names(x)) x$ts_utc else x$ts), x$instrument_id, x$side)
  keys <- union(key(old), key(now))
  for (ki in seq_along(keys)) {
    oi <- match(keys[[ki]], key(old)); ni <- match(keys[[ki]], key(now))
    ri <- match(keys[[ki]], key(sims$rounded$fills)); ei <- match(keys[[ki]], key(sims$exact$fills))
    for (col in c("price", "fee", "qty", "cash_delta")) {
      o <- old[[col]][oi]; n <- now[[col]][ni]
      r <- sims$rounded$fills[[col]][ri]; e <- sims$exact$fills[[col]][ei]
      # Point 1 asks which value each rule equals. Keep that literal:
      # no tolerance decides equality, including arithmetic-order remainders.
      allowance <- 0
      rows[[length(rows) + 1L]] <- data.frame(workload = id, key = keys[[ki]], column = col,
        recorded = o, current = n, rounded_rule = r, exact_rule = e,
        recorded_equals_rounded = isTRUE(o == r), recorded_equals_exact = isTRUE(o == e),
        current_equals_rounded = isTRUE(n == r), current_equals_exact = isTRUE(n == e),
        reconstruction_allowance = allowance, recorded_reproduced = isTRUE(abs(o - r) <= allowance),
        current_reproduced = isTRUE(abs(n - e) <= allowance), input_open = sims$exact$fills$input_open[ei],
        transformed = sims$exact$fills$transformed[ei])
    }
  }
}
result <- do.call(rbind, rows)
for (n in names(result)) if (is.numeric(result[[n]])) result[[n]] <- sprintf("%.17g", result[[n]])
write.csv(result, file.path(a[[2L]], "price_rule_rows.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat(length(rows), "price/fee/quantity/cash row pairs written\n")
