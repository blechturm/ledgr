# Read-only audit of current representations. All producer calls use fresh
# synthetic stores in R's session directory. Run in a new Rscript process.
# Historical (Cut 58): calls the focused readers Cut 58 retired; run it on a
# build at or before d22beb29.
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
suppressPackageStartupMessages(library(ledgr))
set.seed(12L)
parse_record <- function(x) ledgr:::ledgr_json_read_nested(x)
Sys.setenv(TZ = "UTC")
options(width = 140, ledgr.print_ts_utc = "auto")
cat(R.version.string, "\n")
for (pkg in c("ledgr", "duckdb", "yyjsonr")) cat(pkg, as.character(packageVersion(pkg)), "\n")
probes <- c("ledgr_fold_reconciliation_detail", "ledgr_json_write_canonical_v2",
            "canonical_json", ".ledgr_json_cache_key", "ledgr_json_read_config",
            "ledgr_json_read_nested", "ledgr_completion_json")
counts <- new.env(parent = emptyenv())
hit <- function(name) counts[[name]] <- counts[[name]] + 1L
for (name in probes) {
  counts[[name]] <- 0L
  suppressMessages(trace(name, where = asNamespace("ledgr"), print = FALSE,
    tracer = bquote(get("hit", envir = .GlobalEnv)(.(name)))))
}
observe <- function(label, expr) {
  for (name in probes) counts[[name]] <- 0L
  x <- force(expr)
  cat(sprintf("%-23s", label), vapply(probes, function(n) counts[[n]], 0L), "\n")
  invisible(x)
}
fields <- function(label, x) {
  keys <- grep("_json$", names(x), value = TRUE)
  cat(label, if (length(keys)) paste(keys, collapse = ", ") else "-", "\n")
}
catalogue <- function(path) {
  db <- DBI::dbConnect(duckdb::duckdb(), dbdir = path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(db, shutdown = TRUE))
  cols <- DBI::dbGetQuery(db, paste(
    "SELECT table_name, column_name, data_type FROM information_schema.columns",
    "WHERE table_schema = 'main' AND ends_with(column_name, '_json')",
    "ORDER BY table_name, ordinal_position"))
  cat("Fields", nrow(cols), "tables", length(unique(cols$table_name)), "types", unique(cols$data_type), "\n")
  cat("field | rows | non-null | distinct | characters\n")
  for (i in seq_len(nrow(cols))) {
    table <- cols$table_name[i]
    column <- cols$column_name[i]
    sql <- sprintf("SELECT count(*), count(%1$s), count(distinct %1$s), coalesce(sum(length(%1$s)),0) FROM %2$s",
                   DBI::dbQuoteIdentifier(db, column), DBI::dbQuoteIdentifier(db, table))
    cat(paste0(table, ".", column), as.numeric(DBI::dbGetQuery(db, sql)[1, ]), "\n")
  }
  candidates <- DBI::dbGetQuery(db, "SELECT * FROM sweep_candidates ORDER BY candidate_row")
  grid <- parse_record(DBI::dbGetQuery(db, "SELECT grid_json FROM sweeps")$grid_json[[1L]])
  stopifnot(length(grid) == nrow(candidates))
  same <- function(a, b) {
    if (is.null(a)) return(length(b) == 1L && is.na(b))
    if (is.numeric(a)) return(identical(as.numeric(a), as.numeric(b)))
    identical(a, b)
  }
  for (i in seq_along(grid)) {
    row <- candidates[i, ]
    metrics <- parse_record(row$metrics_json)
    stopifnot(length(metrics) == 9L, length(grid[[i]]) == 5L)
    for (name in names(metrics)) stopifnot(name %in% names(row), same(metrics[[name]], row[[name]]))
    for (name in names(grid[[i]])) {
      expected <- if (name %in% c("params", "feature_params")) parse_record(row[[paste0(name, "_json")]]) else row[[name]]
      stopifnot(same(grid[[i]][[name]], expected))
    }
  }
  cat("Matched grid fields", length(grid)*5L, "metric values", nrow(candidates)*9L, "\n")
  print(DBI::dbGetQuery(db, paste(
    "SELECT stage, count(*) AS stored, count(distinct detail_json) AS details,",
    "sum(length(detail_json)) AS chars FROM run_diagnostics",
    "WHERE run_id = 'single' GROUP BY stage ORDER BY stage")), row.names = FALSE)
}
make_facts <- function(days) {
  at <- as.POSIXct(days, tz = "UTC") + 16 * 3600
  prior <- at[1] - 86400
  sessions <- ledgr_facts_sessions(data.frame(session_date = days, status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = prior), "X")
  members <- data.frame(instrument_id = "A", effective_from = prior, knowledge_time = prior, source = "audit")
  dividend <- data.frame(fact_id = "div", subtype = "ordinary_cash_dividend", parent_instrument_id = "A",
    entitlement_time = at[3], effective_time = at[3], knowledge_time = prior, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.1, gross_cash_validated = TRUE, source = "audit")
  ledgr_facts(sessions, ledgr_facts_membership_snapshots(members, "U"),
    ledgr_facts_lifetime(transform(members, assertion = "known_active")),
    ledgr_facts_trading_status(transform(members, status = "active")),
    ledgr_facts_equity_corporate_actions(dividend))
}
study <- function(n, declared, full = FALSE) {
  days <- as.Date("2025-01-01") + seq_len(n) - 1L
  px <- rep(c(10,11,12,10), length.out = n)
  bars <- data.frame(instrument_id = "A", ts_utc = as.POSIXct(days, tz = "UTC") + 16*3600,
                     open = px, high = px, low = px, close = px, volume = 100)
  path <- tempfile(fileext = ".duckdb")
  cat("\nClock", if (declared) "sessions" else "bars", "pulses", n, "\n")
  facts <- if (declared) observe("facts", make_facts(days))
  if (full) bars <- rbind(bars, transform(bars[1, ], ts_utc = ts_utc - 3600, close = -1))
  inst <- data.frame(instrument_id = "A", metadata = I(list(list(exchange = "X"))))
  s <- observe("create+seal", ledgr_snapshot_from_df(bars, inst, db_path = path, snapshot_id = "audit",
    facts = facts, invalid_observations = if (full) "quarantine" else "error", price_basis = "split_adjusted"))
  rule <- function(ctx, params) {
    target <- ctx$flat()
    target[] <- params$qty
    target
  }
  ex <- ledgr_experiment(s, rule, opening = ledgr_opening(1000), cost_model = ledgr_cost_notional_bps_fee(5))
  bt <- observe("run", ledgr_run(ex, params = list(qty = 1), run_id = "single"))
  d <- observe("diagnostics", ledgr_results(bt, "diagnostics"))
  e <- observe("point explanation", ledgr_run_explain(bt, "A", bars$ts_utc[1]))
  all_e <- observe("all explanations", ledgr_run_explain(bt, "A"))
  cat("Reconciliations", sum(d$stage == "reconciliation"), "explanation rows", nrow(all_e),
      "distinct feature identities", length(unique(all_e$feature_identity_json)), "\n")
  if (!full) {
    close(bt)
    if (!declared && n == 12L) {
      flat <- observe("flat run", ledgr_run(ex, params = list(qty = 0), run_id = "flat"))
      cat("Flat fills", nrow(ledgr_results(flat, "fills")), "\n")
      close(flat)
    }
    ledgr_snapshot_close(s)
    return(invisible(NULL))
  }
  fields("experiment", ex)
  fields("config", bt$config)
  fields("config cost", bt$config$cost_model)
  fields("config risk", bt$config$risk_chain)
  for (what in c("ledger", "returns", "equity", "fills", "trades", "availability", "diagnostics"))
    fields(what, ledgr_results(bt, what))
  fields("explanation", e)
  fields("completion", ledgr_run_completion(bt))
  fields("actions", ledgr_corporate_action_summary(bt))
  fields("valuation", ledgr_valuation_summary(bt))
  close(bt)
  fields("snapshot list", ledgr_snapshot_list(path))
  fields("snapshot info", ledgr_snapshot_info(s))
  fields("quarantine", ledgr_snapshot_quarantine(s))
  for (family in c("sessions", "membership")) {
    scope <- if (family == "sessions") "X" else "U"
    h <- observe(paste(family, "history"), ledgr_facts_history(s, family, scope))
    fields(paste(family, "rows"), h$rows)
    fields(paste(family, "evidence"), h$evidence)
  }
  grid <- data.frame(qty = 1:3)
  sw <- observe("sweep 3", ledgr_sweep(ex, grid, seed = 12L))
  fields("live sweep", sw)
  fields("live provenance", sw$provenance[[1]])
  id <- observe("save sweep", ledgr_sweep_save(sw, s, sweep_id = "three"))
  saved <- observe("reopen sweep", ledgr_sweep_open(s, id))
  fields("saved sweep", saved)
  fields("sweep attributes", attributes(saved))
  fields("sweep info", ledgr_sweep_info(saved))
  fields("saved provenance", saved$provenance[[1]])
  pick <- ledgr_candidate(saved, which = 1)
  chosen <- observe("promotion", ledgr_promote(ex, pick, run_id = "chosen", note = "Smallest quantity"))
  p <- observe("read promotion", ledgr_promotion_context(chosen))
  fields("selected", p$selected_candidate)
  fields("source", p$source_sweep)
  fields("selection view row", p$candidate_summary[[1]])
  origin <- parse_record(p$selected_candidate$provenance_json)
  fields("inside selected provenance", origin)
  cat("Selected parameters after decoding", names(parse_record(p$selected_candidate$params_json)), "\n")
  close(chosen)
  sch <- ledgr_experiment(s, rule, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
                          schedule = ledgr_schedule_dates(days[1]))
  close(ledgr_run(sch, params = list(qty = 1), run_id = "scheduled"))
  folds <- ledgr_folds_anchored("2025-01-01", "2025-01-13", "4 days", "4 days")
  wf <- observe("walk forward", ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("annualized_return"),
                                                     seed = 12L, opening_state_policy = "flat_test_state"))
  for (test in wf$test_runs) close(test)
  scores <- observe("reopen scores", ledgr_walk_forward_scores(s, wf$session_id))
  fields("scores", scores)
  cat("Score rows", nrow(scores), "distinct completion", length(unique(scores$completion_json)), "\n")
  fields("run list", observe("inventory", ledgr_run_list(s)))
  info <- observe("info", ledgr_run_info(s, "chosen"))
  fields("run info", info)
  cfg <- parse_record(info$config_json)
  fields("inside run config cost", cfg$cost_model)
  cat("Cost plan after decoding", names(parse_record(cfg$cost_model$cost_plan_json)), "\n")
  fields("comparison", ledgr_run_compare(s, run_ids = c("single","chosen")))
  ledgr_snapshot_close(s)
  catalogue(path)
}
cat("Traced entry counts in order", probes, "\n")
study(6L, FALSE)
study(12L, FALSE)
study(6L, TRUE)
study(12L, TRUE, TRUE)
