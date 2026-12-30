# Usage: Rscript --vanilla pin_owed_fact_joins.R <checkout> <prep6-capture> <old-facts> <new-facts> <fresh-out>
# Join constructor-regenerated IDs to the complete economic assertion and to
# each recorded/current ledger occurrence. Never credit a failed pin digest.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, !dir.exists(a[[5L]]), startsWith(a[[5L]], "E:/ledgr-tmp/pin-port-all/"))
dir.create(a[[5L]], recursive = TRUE); out <- a[[5L]]
for (expr in parse(file.path(a[[1L]], "dev/bench/v0_2_3_output_freeze/lib.R")))
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
      as.character(expr[[2L]]) %in% c("a0_fmt_atomic", "a0_str", "a0_flat")) eval(expr)
kinds <- read.csv(file.path(a[[1L]], "dev/audit/ws3_ws9/parity/pin_port_all_40343f75_kinds.csv"))
paths <- strsplit(kinds$which[[54L]], "; ", fixed = TRUE)[[1L]]
facts <- list(oracle = readRDS(file.path(a[[3L]], "regenerated_facts.rds")),
  now = readRDS(file.path(a[[4L]], "regenerated_facts.rds")))
gate <- read.csv(file.path(a[[3L]], "table_digests.csv"))
checks <- cross <- list()
terms <- c("universe_id", "instrument_id", "member", "effective_from", "effective_to", "knowledge_time",
  "status", "assertion", "terminal_event", "source", "precedence", "subtype", "parent_instrument_id",
  "entitlement_time", "effective_time", "payment_time", "complete", "refusal_reason", "provenance_tier",
  "upstream_build_id", "bar_vintage_id", "gross_cash_per_parent_unit", "gross_cash_validated",
  "recipient_instrument_id", "recipient_identity_validated", "recipient_quantity_per_parent_unit",
  "recipient_quantity_validated")
lookup <- function(families) {
  result <- list()
  for (f in families) if ("fact_id" %in% names(f$rows)) for (i in seq_len(nrow(f$rows))) {
    row <- f$rows[i, , drop = FALSE]
    cols <- intersect(terms, names(row))
    payload <- c(list(family = f$family, scope_id = f$scope_id), lapply(row[cols], function(x) x[1L]))
    result[[as.character(row$fact_id[[1L]])]] <- list(family = f$family, economic_fact = a0_flat(payload))
  }
  result
}
for (path in paths) {
  w <- sub("/.*", "", path); p <- substring(path, nchar(w) + 2L)
  d <- readRDS(file.path(a[[2L]], paste0(w, "_tables.rds")))
  pair <- list()
  for (arm in c("oracle", "now")) {
    available <- w %in% names(facts[[arm]])
    if (arm == "oracle" && available) stopifnot(all(gate$equal[gate$workload == w]))
    index <- if (available) lookup(facts[[arm]][[w]]) else list()
    ev <- d[[arm]][[p]]$ledger_events
    rows <- which(!is.na(ev$source_fact_id) & nzchar(ev$source_fact_id))
    pair[[arm]] <- character()
    for (i in rows) {
      id <- ev$source_fact_id[[i]]; hit <- index[[id]]
      checks[[length(checks) + 1L]] <- data.frame(workload = w, path = p, arm = arm,
        run_id = ev$run_id[[i]], event_seq = ev$event_seq[[i]], ts_utc = ev$ts_utc[[i]],
        instrument_id = ev$instrument_id[[i]], event_type = ev$event_type[[i]], source_fact_id = id,
        regenerated = !is.null(hit), family = if (is.null(hit)) NA_character_ else hit$family,
        economic_fact = if (is.null(hit)) NA_character_ else hit$economic_fact,
        limitation = if (!available) "Pin whole-outcome digest gate fails; no pin fact capture credited" else
          if (is.null(hit)) "No regenerated fact ID matches this ledger reference" else "")
      if (!is.null(hit)) pair[[arm]] <- c(pair[[arm]], hit$economic_fact)
    }
  }
  gated <- w %in% names(facts$oracle)
  cross[[w]] <- data.frame(workload = w, path = p, pin_digest_gate = gated,
    pin_references = sum(vapply(checks, function(r) r$workload == w && r$arm == "oracle", TRUE)),
    current_references = sum(vapply(checks, function(r) r$workload == w && r$arm == "now", TRUE)),
    economic_fact_multiset_equal = if (gated) identical(sort(pair$oracle), sort(pair$now)) else NA)
}
write.csv(do.call(rbind, checks), file.path(out, "fact_id_joins.csv"), row.names = FALSE)
write.csv(do.call(rbind, cross), file.path(out, "fact_path_checks.csv"), row.names = FALSE)
print(with(do.call(rbind, checks), table(arm, regenerated)))
