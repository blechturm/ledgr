# Usage: Rscript --vanilla pin_replay_injections.R <checkout> <capture> <prep8> <fresh-out>
# Capture-level defects, never product mutations. Reuse the actual replay and
# direct-event scripts. Each run reads its targets anew; a separate invocation
# keeps the inventory stale to witness the required refusal.
task <- commandArgs(TRUE)
stopifnot(length(task) == 4L, !dir.exists(task[[4L]]), startsWith(task[[4L]], "E:/ledgr-tmp/pin-port-all/"))
dir.create(task[[4L]], recursive = TRUE)
support <- file.path(task[[1L]], "dev/audit/ws3_ws9/parity")
a <- c(task[1:3], file.path(task[[4L]], "setup"))
for (expr in parse(file.path(support, "pin_exact_replay.R"))) {
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("a"))) next
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("results"))) break
  eval(expr, globalenv())
}
safe_text <- identity
for (expr in parse(file.path(support, "pin_port_capture.R")))
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("capture_json"))) eval(expr)
report <- list(); details <- list()
for (w in c("s2_sizing_combo", "s2_sizing_risk", "s2_sizing_batch", "s2_cost_chain")) {
  original <- readRDS(file.path(task[[2L]], paste0(w, "_tables.rds")))
  for (arm in c("oracle", "now")) for (defect in c("fill +1", "fee delayed one event", "next-bar mark", "FIFO lot swap", "previous-bar fill price", "cash +0.01")) {
    d <- original; tabs <- d[[arm]]$run; ev <- numeric_frame(tabs$ledger_events)
    eq <- numeric_frame(tabs$equity_curve); bars <- numeric_frame(d$bars[[1L]])
    reason <- ""; where <- ""; affected_event <- NA_integer_
    change <- function(tab, col, ix, delta = NULL, value = NULL) {
      t <- tabs[[tab]]
      if (!is.data.frame(t) || !length(ix)) return(invisible(NULL))
      if (!is.null(value)) t[[col]][ix] <- value else t[[col]][ix] <- num(t[[col]][ix]) + delta
      tabs[[tab]] <<- t
    }
    linked <- function(col, seq, delta = NULL, value = NULL) {
      for (t in c("ledger_events", "fills", "trades")) {
        z <- tabs[[t]]
        if (is.data.frame(z) && col %in% names(z)) change(t, col, which(num(z$event_seq) == seq), delta, value)
      }
    }
    fills <- which(ev$event_type == "FILL")
    if (defect == "fill +1") {
      j <- fills[[1L]]; affected_event <- ev$event_seq[[j]]
      linked("qty", affected_event, delta = 1)
      where <- paste0("event_seq=", affected_event, "; ledger/fill/trade qty")
    } else if (defect == "fee delayed one event") {
      charged <- fills[ev$fee[fills] > 0]
      if (length(charged) < 2L) reason <- "No fee"
      else {
        j <- charged[[1L]]; k <- charged[[2L]]; fee <- ev$fee[[j]]
        linked("fee", ev$event_seq[[j]], delta = -fee); linked("fee", ev$event_seq[[k]], delta = fee)
        change("ledger_events", "cash_delta", j, delta = fee); change("ledger_events", "cash_delta", k, delta = -fee)
        between <- which(eq$ts_utc >= ev$ts_utc[[j]] & eq$ts_utc < ev$ts_utc[[k]])
        for (c in c("cash", "equity")) change("equity_curve", c, between, delta = fee)
        where <- paste0("event_seq=", ev$event_seq[[j]], "->", ev$event_seq[[k]], "; fees/cash/intervening equity")
      }
    } else if (defect == "next-bar mark") {
      found <- FALSE
      for (j in seq_len(nrow(eq))) {
        past <- ev[ev$ts_utc <= eq$ts_utc[[j]], ]
        held <- tapply(past$position_delta, past$instrument_id, sum)
        for (id in names(held)[!is.na(held) & held != 0]) {
          b <- bars[bars$instrument_id == id, ]; b <- b[order(b$ts_utc), ]
          bi <- which(b$ts_utc <= eq$ts_utc[[j]])
          if (!length(bi) || tail(bi, 1L) >= nrow(b)) next
          k <- tail(bi, 1L); p <- b$close[c(k, k + 1L)]
          if (arm == "oracle") p <- round(p, 8L)
          delta <- held[[id]] * (p[[2L]] - p[[1L]])
          if (!is.finite(delta) || delta == 0) next
          for (c in c("positions_value", "equity")) change("equity_curve", c, j, delta = delta)
          where <- paste0("ts_utc=", eq$ts_utc[[j]], ";instrument_id=", id, "; equity/positions next close")
          found <- TRUE; break
        }
        if (found) break
      }
      if (!found) reason <- "No eligible next-bar mark"
    } else if (defect == "FIFO lot swap") {
      # One isolated two-lot counterfactual, not another accounting engine:
      # find an extant first lot and a later buy, both larger than this close.
      found <- FALSE
      for (j in fills[ev$side[fills] == "SELL"]) {
        prior <- ev[ev$instrument_id == ev$instrument_id[[j]] & ev$event_seq < ev$event_seq[[j]], ]
        buys <- prior[prior$event_type == "FILL" & prior$side == "BUY", ]
        sold <- sum(prior$qty[prior$event_type == "FILL" & prior$side == "SELL"])
        if (nrow(buys) < 2L || buys$qty[[1L]] - sold < ev$qty[[j]] || tail(buys$qty, 1L) < ev$qty[[j]]) next
        delta <- ev$qty[[j]] * (buys$price[[1L]] - tail(buys$price, 1L))
        if (!is.finite(delta) || delta == 0) next
        for (t in c("fills", "trades")) {
          z <- tabs[[t]]; ix <- which(num(z$event_seq) == ev$event_seq[[j]] & z$action == "CLOSE")
          change(t, "realized_pnl", ix, delta = delta)
        }
        where <- paste0("event_seq=", ev$event_seq[[j]], "; swapped first/latest lot; closed fill/trade P&L")
        found <- TRUE; break
      }
      if (!found) reason <- "No eligible two-lot close"
    } else if (defect == "previous-bar fill price") {
      seq <- if (w == "s2_cost_chain") 7L else 4L
      j <- checked_match(seq, ev$event_seq, "injected previous-price event")
      b <- bars[bars$instrument_id == ev$instrument_id[[j]], ]; b <- b[order(b$ts_utc), ]
      day <- substr(ev$ts_utc[[j]], 1L, 10L); k <- which(substr(b$ts_utc, 1L, 10L) == day)
      stopifnot(length(k) == 1L, k > 1L)
      p <- b$open[[k - 1L]]; if (arm == "oracle") p <- round(p, 8L)
      if (w != "s2_sizing_risk") p <- p * if (ev$side[[j]] == "BUY") 1 + 10 / 20000 else 1 - 10 / 20000
      if (arm == "oracle") p <- round(p, 8L)
      linked("price", seq, value = p)
      where <- paste0("event_seq=", seq, "; ledger/fill/trade previous-session open")
    } else {
      change("equity_curve", "cash", nrow(eq), delta = .01)
      where <- paste0("ts_utc=", tail(eq$ts_utc, 1L), ";cash")
    }
    if (nzchar(reason)) {
      report[[length(report) + 1L]] <- data.frame(workload=w, arm=arm, defect=defect, where="none", stale_inventory="not applicable", replay_flags=0L, price_flags=0L, direct_flags=0L, standing=reason)
      next
    }
    d[[arm]]$run <- tabs
    captures <- new.env(parent = emptyenv()); assign(w, d, captures)
    cache <- new.env(parent = emptyenv()); price_checks <- list()
    selected <- inventory[inventory$workload == w, ]
    stale <- tryCatch({ check_rows(selected); "no selected inventory cell changed" }, error=function(e) conditionMessage(e))
    cache <- new.env(parent = emptyenv()); price_checks <- list()
    # Refresh the injected inventory explicitly, then retain the same mandatory
    # stale-target gate as the normal run. There is no gate-bypass option.
    refreshed <- selected
    for (i in seq_len(nrow(refreshed))) for (side in c("oracle", "now")) {
      v <- endpoint_value(refreshed[i, ], side)
      col <- if (side == "oracle") "recorded" else "current"
      refreshed[[col]][[i]] <- if (refreshed$kind[[i]] == "K53") v else sprintf("%.17g", num(v))
    }
    result <- check_rows(refreshed)
    bad <- result[result$standing == "not established", ]; pc <- do.call(rbind, price_checks)
    pb <- pc[!pc$exact, ]
    folder <- file.path(task[[4L]], paste(w, arm, gsub("[^A-Za-z0-9]", "_", defect), sep="_"))
    dir.create(folder); dir.create(file.path(folder,"capture"))
    write.csv(refreshed,file.path(folder,"refreshed_inventory.csv"),row.names=FALSE)
    jsonlite::write_json(capture_json(d), file.path(folder,"capture",paste0(w,"_tables.json")),dataframe="rows",auto_unbox=TRUE,na="null",null="null",digits=NA)
    code <- system2("python", c("-B", file.path(support,"pin_port_attention.py"), "--direct", task[[1L]], file.path(folder,"capture"),
      "E:/ledgr-tmp/pin-port-all/prep7-final", file.path(task[[3L]],"capture"), file.path(folder,"direct")), stdout=file.path(folder,"direct.log"),stderr=file.path(folder,"direct.log"))
    stopifnot(code == 0L)
    direct <- read.csv(file.path(folder,"direct/event_rows.csv"))
    baseline_diff <- if (defect == "fill +1") {
      base <- original[[arm]]$run$ledger_events; other <- original[[if (arm=="oracle") "now" else "oracle"]]$run$ledger_events
      ix <- checked_match(affected_event, num(base$event_seq), "baseline injected event")
      iy <- checked_match(affected_event, num(other$event_seq), "other injected event")
      # A pre-existing difference earns no new substitution flag. Require
      # literal baseline equality at this event before crediting the defect.
      same(num(base$qty[[ix]]), num(other$qty[[iy]])) &&
        any(direct$kind=="ledger fill" & direct$field=="qty" & direct$key==paste0("('",affected_event,"',)") & direct$standing=="different")
    } else FALSE
    count_direct <- if (isTRUE(baseline_diff)) 1L else 0L
    write.csv(bad,file.path(folder,"replay_flags.csv"),row.names=FALSE)
    write.csv(pb,file.path(folder,"price_flags.csv"),row.names=FALSE)
    report[[length(report) + 1L]] <- data.frame(workload=w,arm=arm,defect=defect,where=where,stale_inventory=stale,
      replay_flags=nrow(bad),price_flags=nrow(pb),direct_flags=count_direct,
      standing=if (nrow(bad)+nrow(pb)+count_direct) "flagged" else "passed")
    write.csv(do.call(rbind,report),file.path(task[[4L]],"injections.csv"),row.names=FALSE)
  }
}
# Absent indices and duplicate keys must refuse even when a target is missing.
guards <- list()
for (name in c("duplicate key", "unmatched key", "NA index", "out-of-range index")) {
  err <- tryCatch({ switch(name,
    "duplicate key"=checked_match("a",c("a","a"),name),
    "unmatched key"=checked_match("x","a",name),
    "NA index"=checked_index(NA_real_,NA_integer_,name),
    "out-of-range index"=checked_index(NA_real_,2L,name)); NULL }, error=identity)
  guards[[name]] <- data.frame(injection=name,refused=inherits(err,"error"),reason=if(is.null(err)) "" else conditionMessage(err))
}
write.csv(do.call(rbind,guards),file.path(task[[4L]],"lookup_injections.csv"),row.names=FALSE)
print(do.call(rbind,report)[c("workload","arm","defect","replay_flags","price_flags","direct_flags","standing")],row.names=FALSE)
