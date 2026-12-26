# Run once per matching installation against the unmeasured H1 run, base first.
# Keep the intermediate results beside the private input.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
root <- args[1]
arm <- args[2]
stopifnot(arm %in% c("base", "candidate"))
map <- readRDS(file.path(root, "action-map.rds"))[[arm]]
st <- jsonlite::read_json(file.path(root, arm, "w1/build-state.json"), simplifyVector = TRUE)
s <- ledgr_snapshot_open(file.path(root, "unmeasured", arm, "store.duckdb"), st$snapshot_id, verify = TRUE)
con <- ledgr:::get_connection(s)
bt <- ledgr_run_open(s, "h1-run")
curve <- ledgr_results(bt, "equity")
replay <- ledgr_state_reconstruct("h1-run", con)$equity_curve
same <- function(x, y) identical(x, y, num.eq = FALSE)
stopifnot(same(curve$cash, replay$cash), same(curve$equity, replay$equity))
lf <- dbGetQuery(con, paste("SELECT fact_id, instrument_id, effective_from, effective_to,",
                            "knowledge_time, assertion, terminal_event FROM snapshot_lifetime"))
lt <- do.call(paste, c(lf[-1], sep = "|"))
stopifnot(!anyDuplicated(lt))
events <- dbGetQuery(con, "SELECT * FROM ledger_events ORDER BY event_seq")
ref <- as.character(match(events$source_fact_id, map))
terminal <- which(events$source == "lifetime_terminal_disposition")
ref[terminal] <- lt[match(events$source_fact_id[terminal], lf$fact_id)]
stopifnot(identical(is.na(ref), is.na(events$source_fact_id)), !anyDuplicated(events$event_id),
          all(events$run_id == "h1-run"), all(events$event_seq == seq_len(nrow(events))))
credits <- which(events$source == "corporate_action_cash")
act <- dbGetQuery(con, "SELECT fact_id, entitlement_time FROM snapshot_equity_corporate_actions")
time <- act$entitlement_time[match(events$source_fact_id[credits], act$fact_id)]
ord <- order(events$ts_utc[credits], time,
             if (arm == "base") events$source_fact_id[credits] else events$instrument_id[credits],
             method = "radix")
stopifnot(!anyNA(time), identical(ord, seq_along(credits)))
events$event_id <- NULL
events$source_fact_id <- ref
cash <- Reduce(function(v, delta) v + delta, events$cash_delta, init = 1e6, accumulate = TRUE)
index <- findInterval(as.numeric(curve$ts_utc), as.numeric(events$ts_utc))
stopifnot(same(cash[1L + index], curve$cash))
tables <- c("run_completion", "run_diagnostic_anchors", "run_diagnostic_coverage",
            "run_diagnostic_implicit", "run_diagnostic_pulses", "run_diagnostic_summary", "run_diagnostics")
evidence <- lapply(tables, function(tab) dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL")))
close(bt)
ledgr_snapshot_close(s)
file <- file.path(root, "unmeasured", "economic-baseline.rds")
if (arm == "base") {
  saveRDS(list(events = events, evidence = evidence, equity = curve, cash = cash, credits = credits), file)
} else {
  b <- readRDS(file)
  eq <- b$equity
  stopifnot(same(evidence, b$evidence), identical(credits, b$credits))
  old <- b$events
  perm <- seq_len(nrow(old))
  perm[credits] <- credits[match(ref[credits], old$source_fact_id[credits])]
  changed <- which(perm != seq_along(perm))
  stopifnot(!anyDuplicated(ref[credits]), !anyNA(perm), length(changed) > 0L,
            all(events$ts_utc == old$ts_utc), all(events$event_seq == old$event_seq))
  for (field in setdiff(names(events), "event_seq")) {
    if (!same(events[[field]], old[[field]][perm])) stop(field)
  }
  stopifnot(same(curve, eq))
  cat(nrow(events), "events,", length(credits), "credits,", length(terminal), "terminal,",
      length(changed), "reordered at", length(unique(events$ts_utc[changed])),
      "clocks. First sequence", min(changed), "intermediate cash differences",
      sum(cash != b$cash), "exact curve and diagnostic evidence\n")
}
