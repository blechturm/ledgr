# Usage: Rscript --vanilla pin_exact_replay.R <checkout> <prep6-capture> <prep8-complete> <fresh-out>
# Audit arithmetic only. Inputs to replay() are exclusively current-side tables
# and fixture bars. Pin values enter only the final literal comparisons.
# No ledgr namespace is loaded, patched or called. No tolerance or bound.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L, !dir.exists(a[[4L]]), startsWith(a[[4L]], "E:/ledgr-tmp/pin-port-all/"))
dir.create(a[[4L]], recursive = TRUE)
here <- file.path(a[[1L]], "dev/audit/ws3_ws9/parity")
inventory <- read.csv(file.path(a[[3L]], "bounds/kind_rows.csv"), colClasses = "character", na.strings = character())
classes <- read.csv(file.path(a[[3L]], "bounds/kinds.csv"))
inventory <- inventory[inventory$kind %in% classes$kind[classes$current == "attributed by bound"], ]
stopifnot(nrow(inventory) == 14645L, length(unique(inventory$kind)) == 36L)
audit_refuse <- function(message, class) stop(structure(list(message = message, call = NULL),
  class = c(class, "error", "condition")))
num <- function(x) {
  value <- suppressWarnings(as.numeric(x))
  if (any(is.na(value) & !is.na(x) & !as.character(x) %in% c("", "NA", "NaN")))
    audit_refuse("Invalid numeric input; not a missing value", "pin_audit_invalid_numeric")
  value
}
norm <- function(x) {
  if (inherits(x, "POSIXt")) return(format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  sub("[.]000000Z$", "Z", as.character(x))
}
same <- function(x, y) (is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & x == y)
checked_match <- function(x, table, label) {
  if (anyDuplicated(table)) stop("Duplicated lookup key: ", label)
  j <- match(x, table)
  if (anyNA(j)) stop("Unmatched lookup key: ", label)
  j
}
checked_index <- function(x, j, label) {
  if (length(j) != 1L || is.na(j) || j < 1L || j > length(x)) stop("Invalid indexed lookup: ", label)
  x[[j]]
}
rowkey <- function(d) {
  fields <- intersect(c("run_id", "candidate_id", "ts_utc", "instrument_id", "event_seq", "diagnostic_seq", "trade_seq", "seq", "metric"), names(d))
  if (!nrow(d)) return(character())
  parts <- lapply(fields, function(f) {
    v <- norm(d[[f]]); v[is.na(v)] <- "None"; paste0(f, "=", v)
  })
  do.call(paste, c(parts, sep = ";"))
}
numeric_frame <- function(d) {
  for (n in intersect(names(d), c("qty", "price", "fee", "cash_delta", "position_delta", "equity", "cash", "positions_value",
    "quantity", "target", "target_before_risk", "target_after_risk", "position_before", "position_after", "event_seq", "diagnostic_seq", "realized_pnl"))) d[[n]] <- num(d[[n]])
  for (n in intersect(names(d), c("ts_utc", "decision_ts_utc", "execution_ts_utc"))) d[[n]] <- norm(d[[n]])
  d
}
metrics <- function(e, f, rf = 0) {
  x <- e$equity; r <- if (length(x) > 1L) x[-1L] / head(x, -1L) - 1 else numeric()
  closed <- if (nrow(f)) f$realized_pnl[f$action == "CLOSE"] else numeric()
  total <- if (length(x) && is.finite(x[[1L]]) && x[[1L]] != 0) tail(x, 1L) / x[[1L]] - 1 else NA_real_
  excess <- r - ((1 + rf)^(1 / 252) - 1)
  c(final_equity = if (length(x)) tail(x, 1L) else NA_real_, total_return = total,
    annualized_return = if (length(x) > 1L) (1 + total)^(1 / ((length(x) - 1) / 252)) - 1 else NA_real_,
    volatility = if (length(r) > 1L && all(is.finite(r))) stats::sd(r) * sqrt(252) else NA_real_,
    sharpe_ratio = if (length(r) > 1L && all(is.finite(r)) && stats::sd(excess) > .Machine$double.eps)
      mean(excess) / stats::sd(excess) * sqrt(252) else NA_real_,
    max_drawdown = if (length(x)) min(x / cummax(x) - 1, na.rm = TRUE) else NA_real_,
    n_trades = length(closed), win_rate = if (length(closed)) mean(closed > 0) else NA_real_,
    avg_trade = if (length(closed)) mean(closed) else NA_real_,
    time_in_market = if (nrow(e)) mean(abs(e$positions_value) > 1e-6) else NA_real_)
}
replay <- function(now, bars, workload, rounded, run_key, is_sweep) {
  if (!is.data.frame(now$equity_curve) || !nrow(now$equity_curve) || !is.data.frame(now$ledger_events)) return(NULL)
  tabs <- lapply(now, function(d) if (is.data.frame(d)) numeric_frame(d) else d)
  events <- tabs$ledger_events; events <- events[order(events$event_seq), ]
  eq <- tabs$equity_curve; eq <- eq[order(eq$ts_utc), ]
  checked_match(events$event_seq, events$event_seq, "ledger event sequence")
  checked_match(eq$ts_utc, eq$ts_utc, "equity pulse")
  diag <- tabs$run_diagnostics
  ids <- sort(unique(c(as.character(bars$instrument_id), as.character(events$instrument_id))))
  ids <- ids[!is.na(ids) & nzchar(ids)]
  held <- target <- setNames(numeric(length(ids)), ids)
  lots <- setNames(rep(list(list()), length(ids)), ids)
  basis <- setNames(numeric(length(ids)), ids)
  # Opening constructor inputs from loop_workloads{,_slice2,_slice3,_slice5}.R,
  # output_freeze/fixtures.R and pin_inputs_fx_*; neither equity endpoint
  # supplies initial cash. Refuse an unrecognized recipe instead of inferring.
  cash <- if (workload %in% c("s2_cost_chain", "s2_cost_spread")) 1e7 else
    if (workload %in% c("s3_many_gaps", "s3_mixed_transition", "s3_multi_stop", "s3_offset_first_stale", "s3_offset_full", "s3_prescoring_gap")) 1e6 else
    if (startsWith(workload, "s3_") || workload %in% c("dense_cost", "dense_risk_features", "s5_workers_missing")) 1e4 else
    if (startsWith(workload, "s2_") || startsWith(workload, "witness_") || workload == "s5_workers_sizing") 5000 else
    if (workload %in% c("failures", "fe_bar_native", "fe_declared", "sell_buy_same_pulse")) 1000 else
    if (workload == "final_pulse_trades") 500 else if (workload == "tight_cash") 100 else stop("Opening cash input not supplied for ", workload)
  spread <- if (workload %in% c("s2_cost_chain", "s2_cost_spread", "s2_sizing_batch", "s2_sizing_combo", "s5_workers_sizing", "dense_risk_features")) 10 else if (workload == "dense_cost") 5 else 0
  fixed <- if (workload %in% c("s2_cost_chain", "s2_sizing_batch", "s2_sizing_combo", "s5_workers_sizing", "dense_cost")) 1 else if (workload == "s2_risk_chain") .5 else 0
  bps <- if (workload %in% c("s2_cost_chain", "s2_sizing_batch", "s2_sizing_combo", "s5_workers_sizing")) 5 else 0
  cap <- switch(workload, s2_sizing_batch = .25, s2_sizing_combo = .25, s2_sizing_risk = .25, s2_risk_chain = .3, s3_stale_reduction = .3, NULL)
  if (workload == "dense_risk_features") cap <- if (grepl("tight$", run_key)) .3 else .6
  dynamic <- !is.null(cap)
  rounding <- function(x) if (rounded) round(x, 8L) else x
  bars$ts_utc <- norm(bars$ts_utc)
  bar_groups <- split(bars, bars$instrument_id)
  bar_groups <- lapply(bar_groups, function(b) b[order(b$ts_utc), ])
  mark_at <- function(ts, instrument, field) {
    b <- bar_groups[[instrument]]
    if (is.null(b)) return(NA_real_)
    # Declared bars are close-stamped, while a fill carries the session open.
    # Match that session's bar, never the preceding day's open.
    at <- if (field == "open") which(substr(b$ts_utc, 1L, 10L) == substr(ts, 1L, 10L)) else which(b$ts_utc <= ts)
    if (!length(at)) return(NA_real_)
    rounding(num(b[[field]][tail(at, 1L)]))
  }
  realized <- comp <- total_basis <- 0
  expected_events <- events; expected_eq <- eq
  expected_fills <- if (is.data.frame(tabs$fills)) tabs$fills else data.frame()
  event_before <- event_after <- event_close <- event_pnl <- rep(NA_real_, nrow(events))
  snapshots <- list()
  for (ts in sort(unique(c(eq$ts_utc, events$ts_utc)))) {
    for (j in which(events$ts_utc == ts)) {
      ev <- events[j, ]; instrument <- as.character(ev$instrument_id)
      if (is.na(instrument) || !instrument %in% ids) { cash <- cash + ev$cash_delta; next }
      q <- ev$qty; fee <- ev$fee; price <- ev$price; delta <- ev$cash_delta
      event_before[[j]] <- held[[instrument]]
      fill <- ev$event_type == "FILL"
      opening <- !is.na(ev$source) && ev$source == "opening_position"
      if (fill) {
        if (dynamic) q <- abs(target[[instrument]] - held[[instrument]])
        input <- mark_at(ts, instrument, "open")
        transformed <- input * if (ev$side == "BUY") 1 + spread / 20000 else 1 - spread / 20000
        price <- rounding(transformed)
        fee <- (0 + fixed) + abs(q * transformed) * bps / 10000
        delta <- if (ev$side == "BUY") -(q * price + fee) else q * price - fee
      }
      # No disposition occurs in this inventory. Refuse rather than round a
      # copied output price without an independently supplied rule/input.
      if (ev$event_type == "DISPOSITION") stop("Disposition arithmetic is not established by this replay")
      cash <- cash + delta
      gross <- closed <- 0; remaining <- q
      if (fill || ev$event_type == "DISPOSITION") {
        queue <- lots[[instrument]]; old_basis <- basis[[instrument]]; basis_delta <- 0
        while (length(queue) && remaining > 0) {
          lot <- queue[[1L]]; take <- min(lot[[1L]], remaining)
          gross <- gross + (price - lot[[2L]]) * take
          basis_delta <- basis_delta - take * lot[[2L]]
          remaining <- remaining - take; left <- lot[[1L]] - take
          tol <- .Machine$double.eps * max(1, abs(q), abs(take), abs(left), abs(remaining))
          if (abs(remaining) <= tol) remaining <- 0
          # A BUY appends a long lot, it never consumes an existing long lot.
          if (ev$side == "BUY") { gross <- closed <- basis_delta <- 0; remaining <- q; break }
          closed <- closed + take
          held[[instrument]] <- (held[[instrument]] - lot[[1L]]) + if (left <= tol) 0 else left
          if (left <= tol) queue <- queue[-1L] else { queue[[1L]][[1L]] <- left; break }
        }
        if (remaining > 0 && ev$side == "BUY") {
          queue[[length(queue) + 1L]] <- c(remaining, price)
          basis_delta <- basis_delta + remaining * price
          held[[instrument]] <- held[[instrument]] + remaining
        }
        if (!length(queue)) held[[instrument]] <- 0
        if (!rounded) held[[instrument]] <- if (length(queue)) Reduce(`+`, lapply(queue, `[[`, 1L)) else 0
        lots[[instrument]] <- queue; basis[[instrument]] <- old_basis + basis_delta
        if (abs(basis[[instrument]]) <= .Machine$double.eps * max(1, abs(basis[[instrument]]), abs(held[[instrument]]), q, price)) basis[[instrument]] <- 0
        total_basis <- total_basis - old_basis + basis[[instrument]]
        y <- (gross - fee) - comp; next_realized <- realized + y
        comp <- (next_realized - realized) - y; realized <- next_realized
      } else if (opening) {
        lots[[instrument]][[length(lots[[instrument]]) + 1L]] <- c(q, price)
        held[[instrument]] <- held[[instrument]] + q
        basis[[instrument]] <- basis[[instrument]] + q * price; total_basis <- total_basis + q * price
      } else if (is.finite(ev$position_delta) && ev$position_delta != 0) {
        held[[instrument]] <- held[[instrument]] + ev$position_delta
      }
      expected_events$qty[[j]] <- q; expected_events$price[[j]] <- price; expected_events$fee[[j]] <- fee
      expected_events$cash_delta[[j]] <- delta
      expected_events$position_delta[[j]] <- if (fill) if (ev$side == "BUY") q else -q else ev$position_delta
      event_after[[j]] <- held[[instrument]]; event_close[[j]] <- closed
      # Fill/trade readers report gross FIFO realization; explicit fees are
      # separate columns. The book's cumulative realized value subtracts fees.
      event_pnl[[j]] <- gross
    }
    ei <- match(ts, eq$ts_utc)
    if (!is.na(ei)) {
      marks <- vapply(ids, function(instrument) mark_at(ts, instrument, "close"), 0.)
      values <- held * marks; values[held == 0] <- 0
      pv <- sum(values)
      expected_eq$cash[[ei]] <- cash; expected_eq$positions_value[[ei]] <- pv; expected_eq$equity[[ei]] <- cash + pv
      expected_eq$realized_pnl[ei] <- realized; expected_eq$unrealized_pnl[ei] <- pv - total_basis
      snapshots[[ts]] <- list(held = held, marks = marks, equity = cash + pv)
      dec <- if (is.data.frame(diag)) diag[diag$ts_utc == ts & diag$stage == "decision" & diag$instrument_id %in% ids, ] else data.frame()
      if (nrow(dec)) for (i in seq_len(nrow(dec))) {
        instrument <- dec$instrument_id[[i]]; raw <- dec$target_before_risk[[i]]
        # Current hold targets name current holdings. Translate that authored
        # hold to the replay book; numeric plan targets remain current inputs.
        if (same(raw, dec$position_before[[i]])) raw <- held[[instrument]]
        if (workload %in% c("s2_sizing_batch", "s2_sizing_combo", "s2_sizing_risk")) {
          k <- ei; active <- if (workload == "s2_sizing_batch") k %in% seq(2L, 30L, 4L) else k %in% seq(3L, 30L, 3L)
          raw <- if (active) floor(c(A = .3, B = .3, C = .2)[[instrument]] * .9 * (cash + pv) / marks[[instrument]]) else held[[instrument]]
        }
        target[[instrument]] <- if (is.null(cap)) raw else min(max(raw, 0), (cap * (cash + pv)) / marks[[instrument]])
      }
    }
  }
  if (nrow(expected_fills)) for (i in seq_len(nrow(expected_fills))) {
    j <- checked_match(expected_fills$event_seq[[i]], expected_events$event_seq, "fill event link")
    for (col in c("price", "fee", "qty")) expected_fills[[col]][[i]] <- expected_events[[col]][[j]]
    expected_fills$realized_pnl[[i]] <- if (expected_fills$action[[i]] == "CLOSE") event_pnl[[j]] else 0
  }
  expected_diag <- diag
  if (is.data.frame(diag)) for (i in seq_len(nrow(diag))) {
    instrument <- diag$instrument_id[[i]]; ts <- diag$decision_ts_utc[[i]]
    if (is.na(ts) || !nzchar(ts)) ts <- diag$ts_utc[[i]]
    snap <- snapshots[[ts]]
    if (is.null(snap) || is.na(instrument) || !instrument %in% ids) next
    for (col in c("quantity", "position_before", "position_after")) if (is.finite(diag[[col]][[i]])) expected_diag[[col]][[i]] <- snap$held[[instrument]]
    if (diag$stage[[i]] == "sizing" && is.finite(diag$quantity[[i]])) {
      expected_diag$quantity[[i]] <- diag$quantity[[i]]
      if (workload %in% c("s2_sizing_batch", "s2_sizing_combo", "s2_sizing_risk"))
        expected_diag$quantity[[i]] <- floor(c(A = .3, B = .3, C = .2)[[instrument]] * .9 * snap$equity / snap$marks[[instrument]])
    }
    if (is.finite(diag$price[[i]])) expected_diag$price[[i]] <- snap$marks[[instrument]]
    raw <- diag$target_before_risk[[i]]
    if (same(raw, diag$position_before[[i]])) raw <- snap$held[[instrument]]
    if (is.finite(raw) && is.finite(diag$target_after_risk[[i]])) expected_diag$target_after_risk[[i]] <- if (is.null(cap)) raw else min(max(raw, 0), (cap * snap$equity) / snap$marks[[instrument]])
    if (diag$stage[[i]] == "execution") {
      if (!is.na(diag$event_seq[[i]])) {
        j <- checked_match(diag$event_seq[[i]], expected_events$event_seq, "execution diagnostic event link")
        expected_diag$price[[i]] <- expected_events$price[[j]]; expected_diag$quantity[[i]] <- expected_events$qty[[j]]
        expected_diag$position_before[[i]] <- event_before[[j]]; expected_diag$position_after[[i]] <- event_after[[j]]
      }
    }
  }
  metric_values <- metrics(expected_eq, expected_fills, if (workload == "dense_risk_features") .04 else 0)
  frozen_ratio <- 0
  if (is.data.frame(diag)) for (ts in names(snapshots)) {
    frozen <- diag$instrument_id[diag$stage == "decision" & diag$ts_utc == ts & !is.na(diag$mark_source) & diag$mark_source == "frozen_close"]
    if (length(frozen)) {
      snap <- snapshots[[ts]]
      frozen_ratio <- max(frozen_ratio, sum(abs(snap$held[frozen] * snap$marks[frozen])) / snap$equity)
    }
  }
  metric_values <- c(metric_values, max_frozen_equity_weight = frozen_ratio)
  # Public metrics withhold annualized figures when completion says that the
  # achieved window is shorter than requested (contract result read surfaces).
  completion <- now$public_completion
  if (!is_sweep && length(completion) && any(vapply(completion, function(x)
      identical(x$completion$complete_performance, FALSE), logical(1))))
    metric_values[c("annualized_return", "volatility", "sharpe_ratio")] <- NA_real_
  list(equity_curve = expected_eq, ledger_events = expected_events, fills = expected_fills,
    trades = if (nrow(expected_fills)) expected_fills[expected_fills$action == "CLOSE", ] else expected_fills,
    run_diagnostics = expected_diag, metrics = metric_values)
}
# Prepare once per current run/candidate. No pin trace or pin quantity is
# passed to replay, including for the worker-named committed witnesses.
cache <- new.env(parent = emptyenv()); captures <- new.env(parent = emptyenv())
price_checks <- list(); direct_prices <- list()
labels <- read.csv(file.path(dirname(a[[2L]]), "analysis-delivery/candidate_label_alignment.csv"), colClasses = "character")
get_capture <- function(w) {
  if (!exists(w, captures, inherits = FALSE)) {
    d <- readRDS(file.path(a[[2L]], paste0(w, "_tables.rds")))
    assign(w, list(oracle = d$oracle, now = d$now, bars = d$bars, probes = d$probes), captures)
  }
  get(w, captures)
}
get_run <- function(w, path, rid, sweep) {
  key <- paste(w, path, rid, sep = "/")
  if (exists(key, cache, inherits = FALSE)) return(get(key, cache))
  d <- get_capture(w)
  if (sweep) {
    paths <- names(Filter(function(x) is.list(x) && is.data.frame(x$sweep), d$now))
    si <- checked_match(path, paths, "sweep path"); label <- labels[labels$workload == w & labels$path == path & labels$recorded == rid, ]
    stopifnot(nrow(label) <= 1L)
    cid <- if (nrow(label)) label$current[[1L]] else rid
    if (length(d$probes) < si || !cid %in% names(d$probes[[si]])) stop("Missing candidate probe")
    now <- d$probes[[si]][[cid]]
  } else {
    now <- lapply(d$now[[path]], function(t) if (is.data.frame(t) && "run_id" %in% names(t)) t[t$run_id == rid, , drop = FALSE] else t)
  }
  bars <- if (length(d$bars)) do.call(rbind, d$bars) else data.frame()
  z <- list(rounded = replay(now, bars, w, TRUE, rid, sweep), current = replay(now, bars, w, FALSE, rid, sweep))
  for (arm in c("rounded", "current")) if (!is.null(z[[arm]])) {
    z[[arm]]$keys <- lapply(z[[arm]], function(t) if (is.data.frame(t)) rowkey(t) else NULL)
  }
  # Cover prices even when equal baseline prices excluded them from the 36
  # differing kinds. Same arithmetic, fresh table endpoints, literal equality.
  if (!sweep) for (arm in c("rounded", "current")) {
    endpoint <- d[[if (arm == "rounded") "oracle" else "now"]][[path]]
    for (tabname in c("ledger_events", "fills", "trades")) {
      tab <- endpoint[[tabname]]; pred <- z[[arm]][[tabname]]
      if (!is.data.frame(tab) || !is.data.frame(pred)) next
      tab <- tab[tab$run_id == rid, , drop = FALSE]
      if (tabname == "ledger_events") tab <- tab[tab$event_type == "FILL", , drop = FALSE]
      link <- function(t) if (tabname == "ledger_events") as.character(t$event_seq) else paste(t$event_seq, t$action)
      other <- d[[if (arm == "rounded") "now" else "oracle"]][[path]][[tabname]]
      other <- other[other$run_id == rid, , drop = FALSE]
      if (tabname == "ledger_events") other <- other[other$event_type == "FILL", , drop = FALSE]
      paired <- checked_match(link(tab), link(other), "direct event price")
      direct <- is.finite(num(tab$price)) & is.finite(num(other$price[paired])) & num(tab$price) == num(other$price[paired])
      tab <- tab[!direct, , drop = FALSE]
      ix <- checked_match(link(tab), link(pred), "complete event price")
      if (nrow(tab)) price_checks[[length(price_checks) + 1L]] <<- data.frame(workload = w, path = path, run_id = rid,
        arm = arm, table = tabname, key = link(tab), field = "price", target = sprintf("%.17g", num(tab$price)),
        replayed = sprintf("%.17g", pred$price[ix]), exact = same(num(tab$price), pred$price[ix]))
    }
  }
  cat(key, if (is.null(z$error)) "replayed" else z$error, "\n")
  assign(key, z, cache); z
}
endpoint_value <- function(r, arm) {
  parts <- strsplit(r$key, ";", fixed = TRUE)[[1L]]
  kv <- setNames(sub("^[^=]*=", "", parts), sub("=.*$", "", parts))
  sweep <- r$table %in% c("sweep", "sweep_returns", "sweep_trades")
  rid <- if (sweep) kv[["candidate_id"]] else if (r$kind == "K53") sub(" [^ ]*$", "", r$key) else kv[["run_id"]]
  path <- if (r$kind == "K53") "run" else r$path
  d <- get_capture(r$workload)
  # Comparison targets come from the captured tables on this invocation,
  # never from replay output. The saved inventory is only a checked index.
    tabs <- d[[arm]][[path]]
    tabname <- sub(",.*$", "", r$table)
    tab <- tabs[[tabname]]
    if (!is.data.frame(tab) || !r$column %in% names(tab)) stop("Missing endpoint table/column")
    if (r$kind == "K53") {
      j <- checked_match(r$key, paste(tab$run_id, as.integer(tab$diagnostic_seq)), "reason endpoint")
    } else if (sweep) {
      cid <- rid
      if (arm == "now") {
        label <- labels[labels$workload == r$workload & labels$path == path & labels$recorded == rid, ]
        stopifnot(nrow(label) <= 1L)
        if (nrow(label)) cid <- label$current[[1L]]
      }
      tab <- tab[tab$candidate_id == cid, , drop = FALSE]
      tab$candidate_id <- rid
      j <- checked_match(r$key, rowkey(tab), "sweep endpoint")
    } else j <- checked_match(r$key, rowkey(tab), "run endpoint")
    checked_index(tab[[r$column]], j, "endpoint value")
}
check_rows <- function(inventory) {
results <- inventory
results$replayed <- results$current_replayed <- ""
results$exact <- FALSE; results$both_missing <- FALSE
results$standing <- "not established"; results$reason <- "No conditional replay for this row"
results$target_verified <- FALSE
results$direct_reason_equal <- FALSE; results$reason_rebuilt <- FALSE
for (i in seq_len(nrow(results))) {
  r <- results[i, ]; parts <- strsplit(r$key, ";", fixed = TRUE)[[1L]]
  kv <- setNames(sub("^[^=]*=", "", parts), sub("=.*$", "", parts))
  sweep <- r$table %in% c("sweep", "sweep_returns", "sweep_trades")
  rid <- if (sweep) kv[["candidate_id"]] else if (r$kind == "K53") sub(" [^ ]*$", "", r$key) else kv[["run_id"]]
  path <- if (r$kind == "K53") "run" else r$path
  t0 <- endpoint_value(r, "oracle"); t1 <- endpoint_value(r, "now")
  if (r$kind != "K53") { t0 <- num(t0); t1 <- num(t1) }
  saved0 <- if (r$kind == "K53") r$recorded else num(r$recorded)
  saved1 <- if (r$kind == "K53") r$current else num(r$current)
  if (!same(t0, saved0) || !same(t1, saved1)) stop("Stale inventory target: ", r$workload, "/", r$kind, "/", r$key, "/", r$column)
  results$target_verified[[i]] <- TRUE
  results$recorded[[i]] <- if (r$kind == "K53") t0 else sprintf("%.17g", t0)
  results$current[[i]] <- if (r$kind == "K53") t1 else sprintf("%.17g", t1)
  missing <- if (r$kind == "K53") (is.na(t0) || !nzchar(t0)) && (is.na(t1) || !nzchar(t1)) else is.na(t0) && is.na(t1)
  direct <- if (r$kind == "K53") !missing && !is.na(t0) && !is.na(t1) && t0 == t1 else is.finite(t0) && is.finite(t1) && t0 == t1
  if (missing || direct) {
    results$both_missing[[i]] <- missing
    results$exact[[i]] <- direct
    results$direct_reason_equal[[i]] <- direct && r$kind == "K53"
    results$standing[[i]] <- if (missing) "both missing" else if (r$kind == "K53") "direct reason equality" else "direct numeric equality"
    results$reason[[i]] <- if (missing) "Both endpoints missing; no exact credit" else "Fresh recorded/current endpoints compared directly; no replay used"
    next
  }
  z <- get_run(r$workload, path, rid, sweep)
  if (!is.null(z$error)) { results$reason[[i]] <- z$error; next }
  actual <- sub(",.*$", "", r$table)
  extract <- function(pred) {
    if (is.null(pred)) return(NULL)
    if (r$kind == "K53") {
      d <- get_capture(r$workload); current_diag <- d$now$run$run_diagnostics
      j <- checked_match(r$key, paste(current_diag$run_id, as.integer(current_diag$diagnostic_seq)), "reason replay")
      text <- as.character(current_diag$reasons[[j]])
      if (is.na(text) || !grepl(",", text, fixed = TRUE)) return(text)
      cutoff <- substr(norm(current_diag$ts_utc[[j]]), 1L, 10L); values <- numeric()
      bars <- d$bars[[1L]]
      rounded <- identical(pred, z$rounded)
      for (instrument in sort(unique(bars$instrument_id))) {
        b <- bars[bars$instrument_id == instrument, ]; b <- b[order(b$ts_utc), ]
        v <- if (rounded) round(b$close, 8L) else b$close
        if (r$workload == "s3_hist_offset_feature") v <- as.numeric(TTR::SMA(v, 2L))
        at <- tail(which(substr(norm(b$ts_utc), 1L, 10L) <= cutoff), 3L); values <- c(values, v[at])
      }
      return(paste(format(values, digits = 17L), collapse = ","))
    }
    if (actual == "metrics") return(unname(pred$metrics[[checked_match(kv[["metric"]], names(pred$metrics), "metric")]]))
    if (actual == "sweep") return(unname(pred$metrics[[checked_match(r$column, names(pred$metrics), "sweep metric")]]))
    if (actual == "sweep_returns") {
      e <- pred$equity_curve; j <- checked_match(kv[["ts_utc"]], norm(e$ts_utc), "return pulse")
      return(if (r$column == "equity") e$equity[j] else c(NA_real_, e$equity[-1L] / head(e$equity, -1L) - 1)[j])
    }
    if (actual == "sweep_trades") return(checked_index(pred$trades$realized_pnl, as.integer(kv[["seq"]]), "retained trade"))
    tab <- pred[[actual]]
    if (!is.data.frame(tab) || !r$column %in% names(tab)) return(NULL)
    key <- pred$keys[[actual]]
    # Current keyed diagnostic columns include the same event_seq NA token.
    j <- checked_match(r$key, key, "replayed row")
    tab[[r$column]][[j]]
  }
  p <- extract(z$rounded); c <- extract(z$current)
  if (length(p) != 1L || length(c) != 1L) next
  if (r$kind == "K53") {
    direct <- !is.na(t0) && !is.na(t1) && nzchar(t0) && nzchar(t1) && t0 == t1
    rebuilt <- !is.na(t1) && grepl(",", t1, fixed = TRUE)
    results$direct_reason_equal[[i]] <- direct; results$reason_rebuilt[[i]] <- rebuilt
    exact <- direct || (rebuilt && same(p, t0) && same(c, t1))
    missing <- (is.na(t0) || !nzchar(t0)) && (is.na(t1) || !nzchar(t1))
    results$replayed[[i]] <- if (is.na(p)) "" else p
    results$current_replayed[[i]] <- if (is.na(c)) "" else c
  } else {
    exact <- same(p, t0) && same(c, t1)
    missing <- is.na(t0) && is.na(t1)
    results$replayed[[i]] <- sprintf("%.17g", p); results$current_replayed[[i]] <- sprintf("%.17g", c)
  }
  results$both_missing[[i]] <- missing
  results$exact[[i]] <- isTRUE(exact) && !missing
  results$standing[[i]] <- if (missing) "both missing" else if (r$kind == "K53" && direct) "direct reason equality" else if (isTRUE(exact)) "exact conditional arithmetic" else "not established"
  results$reason[[i]] <- if (missing) "Both endpoints missing; no exact credit" else if (r$kind == "K53" && direct) "Recorded and current full reason text compared directly" else if (isTRUE(exact)) "Exact, given the current build's event sequence and stated quantity inputs" else "Literal replay differs; no bound credited"
}
results
}
results <- check_rows(inventory)
# This census must also visit runs whose entire inventory was discharged
# directly (for example failures/ok); it never calls replay for those runs.
for (w in unique(inventory$workload)) {
  d <- get_capture(w)
  for (path in union(names(d$oracle), names(d$now))) {
    if (is.data.frame(d$oracle[[path]]$sweep) || is.data.frame(d$now[[path]]$sweep)) next
    for (tabname in c("ledger_events", "fills", "trades")) {
      left <- d$oracle[[path]][[tabname]]; right <- d$now[[path]][[tabname]]
      # An absent table opposite a recorded empty table has no price rows.
      # It earns no table-equality credit; nonempty one-sided inputs refuse.
      populated <- function(t) is.data.frame(t) && nrow(t) > 0L
      if (is.data.frame(left) != is.data.frame(right) && (populated(left) || populated(right)))
        audit_refuse("One-sided price census table", "pin_audit_price_population")
      if (!is.data.frame(left) || !is.data.frame(right)) next
      if (tabname == "ledger_events") {
        left <- left[left$event_type == "FILL", ]; right <- right[right$event_type == "FILL", ]
      }
      link <- function(t) if (tabname == "ledger_events") as.character(t$event_seq) else paste(t$event_seq, t$action)
      lk <- paste(left$run_id, link(left)); rk <- paste(right$run_id, link(right))
      if (anyDuplicated(lk) || anyDuplicated(rk) || !setequal(lk, rk))
        audit_refuse("Duplicate or one-sided price census key", "pin_audit_price_population")
      j <- checked_match(lk, rk, "direct price census")
      direct <- is.finite(num(left$price)) & is.finite(num(right$price[j])) & num(left$price) == num(right$price[j])
      if (any(direct)) direct_prices[[length(direct_prices) + 1L]] <- data.frame(
        workload = w, path = path, run_id = left$run_id[direct], table = tabname, key = link(left)[direct], field = "price",
        recorded = sprintf("%.17g", num(left$price[direct])), current = sprintf("%.17g", num(right$price[j][direct])),
        standing = "direct numeric equality")
      for (rid in unique(left$run_id[!direct])) get_run(w, path, rid, FALSE)
    }
  }
}
write.csv(results, file.path(a[[4L]], "exact_rows.csv"), row.names = FALSE, na = "", fileEncoding = "UTF-8")
write.csv(do.call(rbind, price_checks), file.path(a[[4L]], "complete_event_prices.csv"), row.names = FALSE)
write.csv(results[results$standing == "direct numeric equality", ], file.path(a[[4L]], "directly_equal_replay_rows.csv"), row.names = FALSE)
write.csv(do.call(rbind, direct_prices), file.path(a[[4L]], "directly_equal_price_rows.csv"), row.names = FALSE)
groups <- split(seq_len(nrow(results)), paste(results$kind, results$workload, sep = "/"))
summary <- do.call(rbind, lapply(groups, function(ix) data.frame(kind = results$kind[ix[[1L]]], workload = results$workload[ix[[1L]]],
  rows = length(ix), exact = sum(results$exact[ix]), inside_fault_sensitive_bound = 0L,
  both_missing = sum(results$both_missing[ix]),
  direct_reason_equal = sum(results$direct_reason_equal[ix]),
  direct_numeric_equal = sum(results$standing[ix] == "direct numeric equality"),
  not_established = sum(results$standing[ix] == "not established"), smallest_defect_rejected = "not applicable; no bound used",
  standing = if (all(results$exact[ix] | results$both_missing[ix])) "established within stated conditional/direct scope" else "not established")))
write.csv(summary, file.path(a[[4L]], "pin_exact_replay.csv"), row.names = FALSE)
# The check is against independently reconstructed cash and positions on each
# arm, never an identity made from that arm's recorded equity components.
equity_checks <- list()
for (key in ls(cache)) {
  z <- get(key, cache)
  for (arm in c("rounded", "current")) if (!is.null(z[[arm]]$equity_curve)) {
    e <- z[[arm]]$equity_curve
    equity_checks[[length(equity_checks) + 1L]] <- data.frame(run = key, arm = arm, ts_utc = norm(e$ts_utc),
      reconstructed_cash = sprintf("%.17g", e$cash), reconstructed_positions = sprintf("%.17g", e$positions_value),
      reconstructed_equity = sprintf("%.17g", e$cash + e$positions_value))
  }
}
write.csv(do.call(rbind, equity_checks), file.path(a[[4L]], "equity_reconstruction.csv"), row.names = FALSE)
print(aggregate(cbind(rows, exact, not_established) ~ kind, summary, sum), row.names = FALSE)
