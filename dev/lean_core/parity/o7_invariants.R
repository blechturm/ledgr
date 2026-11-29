# O7 (LDG-3292, its third acceptance item): accounting invariants over the
# candidate outputs of the recorded gate workloads (oracle_candidate.R's
# gate/<workload>_lean.rds). Loads no ledgr. For every run (runs,
# ledger_events, fills, equity_curve) and every retained sweep candidate
# (memory_events, memory_fills, memory_equity), per run_id:
#   cash      the equity row's cash equals the opening cash plus every
#             event's cash_delta up to that row's time (runs: opening cash
#             from config_json opening.cash; sweep candidates, whose opening
#             is not in the table: each row's change from the previous row
#             equals the cash_delta of the events between them);
#   lots      per instrument, the running open-lot quantity (opening and
#             corporate-action position rows, then each fill leg: OPEN adds
#             its signed quantity, CLOSE removes it from the lots of the other
#             sign) never closes more than is open, and after each event
#             equals the running ledger position (cumulative position_delta);
#   fees      a FILL event's cash_delta equals -sign(side) * qty * price - fee,
#             and its fill legs' quantities and fees add up to the event's.
# Tolerance: 1e-9 relative (stored values are printed at 17 digits).
#
#   Rscript o7_invariants.R --candidate=<dir with gate/> --out=<csv> [--control=<name>]
#     [--only=<workload,...>]
#
# --control corrupts, in memory, the first run or candidate with a FILL
# event (cash_delta, lot_qty, fee); the check must then fail on it (a
# control that finds nothing to corrupt stops). --only restricts the
# workloads read.
argv <- commandArgs(TRUE)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
cand <- arg("candidate"); control <- arg("control", ""); only <- arg("only", ""); applied <- FALSE
num <- function(x) as.numeric(x)
near <- function(a, b) abs(a - b) <= 1e-9 * pmax(1, abs(a), abs(b))
sgn <- function(side) ifelse(side == "BUY", 1, ifelse(side == "SELL", -1, 0))
check_run <- function(ev, fl, eq, cash0, rid) {
  p <- character()
  ev <- ev[order(num(ev$event_seq)), , drop = FALSE]
  # cash
  cd <- num(ev$cash_delta); cd[is.na(cd)] <- 0
  et <- ev$ts_utc; qt <- eq$ts_utc; qc <- num(eq$cash)
  cum <- vapply(qt, function(t) sum(cd[et <= t]), 0)
  if (!is.null(cash0)) {
    bad <- !near(qc, cash0 + cum)
    if (any(bad)) p <- c(p, sprintf("cash: %d equity rows differ from opening cash plus cash_delta (first %s)", sum(bad), qt[bad][[1L]]))
  } else if (length(qc) > 1L) {
    bad <- !near(diff(qc), diff(cum))
    if (any(bad)) p <- c(p, sprintf("cash: %d equity steps differ from their events' cash_delta", sum(bad)))
  }
  # fees and legs
  fills <- ev[ev$event_type == "FILL", , drop = FALSE]
  if (nrow(fills)) {
    expect <- -sgn(fills$side) * num(fills$qty) * num(fills$price) - num(fills$fee)
    bad <- !near(num(fills$cash_delta), expect)
    if (any(bad)) p <- c(p, sprintf("fees: %d FILL events whose cash_delta is not -side*qty*price - fee", sum(bad)))
    if (!is.null(fl) && nrow(fl)) {
      lq <- tapply(num(fl$qty), fl$event_seq, sum); lf <- tapply(num(fl$fee), fl$event_seq, sum)
      k <- as.character(fills$event_seq)
      miss <- setdiff(k, names(lq))
      if (length(miss)) p <- c(p, sprintf("fees: %d FILL events without fill legs", length(miss)))
      k <- intersect(k, names(lq))
      i <- match(k, as.character(fills$event_seq))
      if (any(!near(lq[k], num(fills$qty[i])))) p <- c(p, "fees: fill legs' quantities do not add up to their event's")
      if (any(!near(lf[k], num(fills$fee[i])))) p <- c(p, "fees: fill legs' fees do not add up to their event's fee")
    }
  }
  # lots
  if (!is.null(fl)) {
    legs <- fl[order(num(fl$event_seq), fl$action != "CLOSE"), , drop = FALSE]   # a split fill closes before it opens
    for (inst in unique(ev$instrument_id[!is.na(ev$instrument_id)])) {
      e <- ev[ev$instrument_id %in% inst, , drop = FALSE]
      lots <- 0; pos <- 0
      for (r in seq_len(nrow(e))) {
        pd <- num(e$position_delta[[r]]); if (is.na(pd)) pd <- 0
        pos <- pos + pd
        if (e$event_type[[r]] == "FILL") {
          lg <- legs[legs$event_seq == e$event_seq[[r]], , drop = FALSE]
          for (j in seq_len(nrow(lg))) {
            q <- sgn(lg$side[[j]]) * num(lg$qty[[j]])
            if (lg$action[[j]] == "CLOSE") {
              if (sign(q) == sign(lots) || abs(q) > abs(lots) * (1 + 1e-9) + 1e-9) {
                p <- c(p, sprintf("lots: %s closes %g against open lots %g at event %s", inst, q, lots, e$event_seq[[r]])); break
              }
            }
            lots <- lots + q
          }
        } else lots <- lots + pd
        if (!near(lots, pos)) { p <- c(p, sprintf("lots: %s open lots %g differ from the ledger position %g after event %s", inst, lots, pos, e$event_seq[[r]])); break }
      }
    }
  }
  unique(p)
}
rows <- list()
files <- list.files(file.path(cand, "gate"), pattern = "_lean[.]rds$")
if (nzchar(only)) files <- intersect(files, paste0(strsplit(only, ",")[[1L]], "_lean.rds"))
for (f in files) {
  id <- sub("_lean[.]rds$", "", f)
  b <- readRDS(file.path(cand, "gate", f))
  for (path in names(b)) {
    t <- b[[path]]
    sets <- list()
    if (!is.null(t$ledger_events) && !is.null(t$equity_curve) && !is.null(t$runs)) {
      for (rid in unique(t$runs$run_id)) {
        cj <- t$runs$config_json[t$runs$run_id == rid][[1L]]
        c0 <- suppressWarnings(as.numeric(sub("^.*\"opening\":\\{\"cash\":([-0-9.eE+]+).*$", "\\1", cj)))
        sets[[length(sets) + 1L]] <- list(kind = "run", rid = rid, ev = t$ledger_events[t$ledger_events$run_id == rid, , drop = FALSE],
          fl = if (is.null(t$fills)) NULL else t$fills[t$fills$run_id == rid, , drop = FALSE],
          eq = t$equity_curve[t$equity_curve$run_id == rid, , drop = FALSE], cash0 = if (is.na(c0)) NULL else c0)
      }
    }
    if (!is.null(t$memory_events) && !is.null(t$memory_equity) && "run_id" %in% names(t$memory_events)) {
      for (rid in unique(t$memory_equity$run_id)) sets[[length(sets) + 1L]] <- list(kind = "sweep", rid = rid,
        ev = t$memory_events[t$memory_events$run_id == rid, , drop = FALSE],
        fl = if (is.null(t$memory_fills)) NULL else t$memory_fills[t$memory_fills$run_id == rid, , drop = FALSE],
        eq = t$memory_equity[t$memory_equity$run_id == rid, , drop = FALSE], cash0 = NULL)
    }
    for (s in sets) {
      if (nzchar(control) && !applied && nrow(s$ev[s$ev$event_type == "FILL", , drop = FALSE]) > 0L) {
        applied <- TRUE
        k <- which(s$ev$event_type == "FILL")[[1L]]
        if (control == "cash_delta") s$ev$cash_delta[[k]] <- as.character(num(s$ev$cash_delta[[k]]) + 0.01)
        if (control == "fee") s$ev$fee[[k]] <- as.character(num(s$ev$fee[[k]]) + 0.01)
        if (control == "lot_qty") { j <- which(s$fl$event_seq == s$ev$event_seq[[k]])[[1L]]; s$fl$qty[[j]] <- as.character(num(s$fl$qty[[j]]) + 1) }
        control_target <- paste(id, path, s$rid)
      }
      p <- check_run(s$ev, s$fl, s$eq, s$cash0, s$rid)
      rows[[length(rows) + 1L]] <- data.frame(workload = id, path = path, kind = s$kind, run_id = s$rid, events = nrow(s$ev),
        fills = NROW(s$fl), equity_rows = nrow(s$eq), opening_cash = !is.null(s$cash0),
        verdict = if (length(p)) "FAIL" else "OK", problems = paste(p, collapse = "; "), stringsAsFactors = FALSE)
    }
  }
}
if (nzchar(control) && !applied) stop("control ", control, ": no FILL event to corrupt", call. = FALSE)
res <- do.call(rbind, rows)
utils::write.csv(res, arg("out"), row.names = FALSE)
cat(sprintf("%d runs and candidates over %d workloads: %d OK, %d FAIL\n", nrow(res), length(files), sum(res$verdict == "OK"), sum(res$verdict == "FAIL")))
if (any(res$verdict == "FAIL")) print(utils::head(res[res$verdict == "FAIL", c("workload", "path", "run_id", "problems")], 15), row.names = FALSE)
quit(save = "no", status = if (any(res$verdict == "FAIL")) 1L else 0L)
