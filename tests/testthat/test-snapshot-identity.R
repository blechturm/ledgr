# contracts.md#contract-execution-identity
# contracts.md#contract-promotion-commit
# contracts.md#contract-snapshot-identity-and-verification
#
# Reference: literal values, recorded fixtures and independent arithmetic.
# Invariant: identity, ordering and persistence relations on the stated inputs.
# Negative: literal refusal witnesses and pin-recorded class/message pairs
# in fixtures/snapshot-validation/ and fixtures/snapshot-evidence/.
#
# Not tested here: bar admission (test-snapshot-bar-validation.R);
# fact construction (test-snapshot-point-in-time-facts.R);
# execution arithmetic (test-fold-accounting.R).


make_manual_csv_bars <- function() {
  data.frame(
    instrument_id = rep(c("AAA", "BBB"), each = 4L),
    ts_utc = rep(
      c(
        "2020-04-01T00:00:00Z",
        "2020-04-02T00:00:00Z",
        "2020-04-03T00:00:00Z",
        "2020-04-04T00:00:00Z"
      ),
      2L
    ),
    open = c(100, 101, 102, 103, 50, 49, 48, 47),
    high = c(101, 102, 103, 104, 51, 50, 49, 48),
    low = c(99, 100, 101, 102, 49, 48, 47, 46),
    close = c(100, 102, 101, 104, 50, 48, 49, 47),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

seal_manual_snapshot <- function(bars, meta = list(), snapshot_id = "manual_snapshot") {
  db_path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(db_path)
  on.exit(if (DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = meta)
  ledgr_test_fill_snapshot(con, snapshot_id, bars)
  hash <- ledgr_snapshot_seal(con, snapshot_id)
  info <- ledgr_snapshot_info(con, snapshot_id)

  list(db_path = db_path, snapshot_id = snapshot_id, hash = hash, info = info)
}

workstream9_sessions <- function(from = as.Date("2024-02-25"), days = 20L) {
  dates <- from + seq_len(days) - 1L
  open <- as.POSIXlt(dates)$wday %in% 1:5
  data.frame(
    session_date = dates,
    status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "09:30:00", NA_character_),
    session_close = ifelse(open, "16:00:00", NA_character_),
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"),
    source = "workstream9",
    stringsAsFactors = FALSE
  )
}

workstream9_scalar_local_times <- function(labels, timezone) {
  resolved <- lapply(
    labels,
    ledgr:::ledgr_local_time_resolve,
    timezone = timezone
  )
  counts <- lengths(resolved)
  values <- as.POSIXct(
    rep(NA_real_, length(labels)),
    origin = "1970-01-01",
    tz = "UTC"
  )
  unique_match <- counts == 1L
  values[unique_match] <- as.POSIXct(
    vapply(resolved[unique_match], `[[`, numeric(1), 1L),
    origin = "1970-01-01",
    tz = "UTC"
  )
  list(values = values, counts = counts)
}

pit_consistency_days <- function() as.Date("2021-01-04") + c(0:4, 7:11, 14:18)

pit_consistency_stored <- function(con, run_id) {
  list(
    equity = DBI::dbGetQuery(
      con,
      "SELECT ts_utc, cash, positions_value, equity FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
      params = list(run_id)
    ),
    completion = DBI::dbGetQuery(
      con,
      paste(
        "SELECT intended_terminal_status, achieved_start_utc, achieved_end_utc,",
        "last_fully_valued_ts_utc, last_executed_ts_utc, stop_reason FROM run_completion WHERE run_id = ?"
      ),
      params = list(run_id)
    ),
    ledger = DBI::dbGetQuery(
      con,
      paste(
        "SELECT * EXCLUDE (event_id, run_id)",
        "FROM ledger_events WHERE run_id = ? ORDER BY event_seq"
      ),
      params = list(run_id)
    ),
    diagnostics = DBI::dbGetQuery(
      con,
      paste(
        "SELECT diagnostic_seq, ts_utc, instrument_id, stage, outcome, reason_code, reasons,",
        "quantity, price, position_before, position_after, detail_json",
        "FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq"
      ),
      params = list(run_id)
    )
  )
}

verification_test_bars <- function(n = 12L) {
  data.frame(
    instrument_id = "AAA",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_len(n) - 1L),
    open = 100 + seq_len(n),
    high = 101 + seq_len(n),
    low = 99 + seq_len(n),
    close = 100 + seq_len(n),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

verification_count_hashes <- function(code) {
  count <- 0L
  original <- ledgr:::ledgr_snapshot_hash
  value <- testthat::with_mocked_bindings(
    ledgr_snapshot_hash = function(...) {
      count <<- count + 1L
      original(...)
    },
    force(code),
    .package = "ledgr"
  )
  list(value = value, count = count)
}

rule4_test_instruments <- function(ids) {
  data.frame(
    instrument_id = ids,
    symbol = ids,
    currency = rep("USD", length(ids)),
    asset_class = rep("equity", length(ids)),
    multiplier = rep(1, length(ids)),
    tick_size = rep(0.01, length(ids)),
    meta_json = rep("{}", length(ids)),
    stringsAsFactors = FALSE
  )
}

rule4_test_bars <- function(ids, times) {
  out <- expand.grid(
    instrument_id = ids,
    ts_utc = times,
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  out <- out[do.call(order, c(
    unname(as.list(out[c("instrument_id", "ts_utc")])),
    list(method = "radix")
  )), , drop = FALSE]
  rownames(out) <- NULL
  value <- seq_len(nrow(out))
  out$open <- 100 + value / 100
  out$high <- out$open + 1
  out$low <- out$open - 1
  out$close <- out$open + 0.25
  out$volume <- 1000 + value
  out
}

rule4_test_snapshot <- function(instruments, bars, callback,
                                fact_payload = NULL, threads = 1L) {
  path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, sprintf("SET threads = %d", as.integer(threads)))
  id <- ledgr_snapshot_create(con, "rule4-golden")
  DBI::dbAppendTable(
    con,
    "snapshot_instruments",
    cbind(snapshot_id = id, instruments, stringsAsFactors = FALSE)
  )
  DBI::dbAppendTable(
    con,
    "snapshot_bars",
    cbind(snapshot_id = id, bars, stringsAsFactors = FALSE)
  )
  if (is.null(fact_payload)) {
    root <- ledgr_snapshot_seal(con, id)
  } else {
    root <- testthat::with_mocked_bindings(
      ledgr_snapshot_availability_hash_payload = function(con, snapshot_id,
                                                          ...) {
        structure(fact_payload, ledgr_canonical_json = TRUE)
      },
      ledgr_snapshot_seal(con, id),
      .package = "ledgr"
    )
  }
  callback(con, id, root)
}

rule4_civil_snapshot_root <- function(timezone, venue_id, open, close) {
  date <- as.Date("2020-01-02")
  sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = date,
      status = "open",
      session_open = open,
      session_close = close
    ),
    venue_id = venue_id,
    timezone = timezone,
    knowledge = "assume_effective"
  )
  membership <- ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = "AAA",
      effective_from = date,
      knowledge_time = date,
      member = TRUE,
      source = "fixture"
    ),
    universe_id = "u"
  )
  facts <- ledgr_facts(sessions, membership)
  row <- ledgr:::ledgr_facts_family(facts, "membership")[[1L]]$rows
  testthat::expect_true(any(row$civil_time_json != "{}"))
  snapshot <- ledgr_snapshot_from_df(
    data.frame(
      instrument_id = "AAA",
      ts_utc = sessions$rows$session_close,
      open = 100,
      high = 101,
      low = 99,
      close = 100,
      volume = 1000
    ),
    facts = facts,
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
}

availability_test_sessions <- function(start = as.Date("2024-01-01"), days = 5L) {
  dates <- start + seq_len(days) - 1L
  weekday <- as.POSIXlt(dates)$wday %in% 1:5
  data.frame(
    session_date = dates,
    status = ifelse(weekday, "open", "closed"),
    session_open = ifelse(weekday, "09:30:00", NA_character_),
    session_close = ifelse(weekday, "16:00:00", NA_character_),
    knowledge_time = as.POSIXct("2023-12-01", tz = "UTC"),
    stringsAsFactors = FALSE
  )
}

availability_test_bars <- function(dates = as.Date("2024-01-02") + 0:2) {
  data.frame(
    instrument_id = "AAA",
    ts_utc = dates,
    open = c(10, 11, 12)[seq_along(dates)],
    high = c(11, 12, 13)[seq_along(dates)],
    low = c(9, 10, 11)[seq_along(dates)],
    close = c(10, 11, 12)[seq_along(dates)],
    volume = 100,
    stringsAsFactors = FALSE
  )
}

make_snapshot_with_data_seal <- function(con, snapshot_id) {
  ledgr_create_schema(con)
  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list())

  instruments <- data.frame(
    instrument_id = c("AAA", "BBB"),
    symbol = c("AAA", "BBB"),
    currency = "USD",
    asset_class = "EQUITY",
    multiplier = 1,
    tick_size = 0.01,
    stringsAsFactors = FALSE
  )

  bars <- data.frame(
    instrument_id = c("BBB", "AAA"),
    ts_utc = "2020-01-01T00:00:00Z",
    open = c(10, 1),
    high = c(11, 1.1),
    low = c(9, 0.9),
    close = c(10.5, 1.05),
    volume = c(100, 200),
    stringsAsFactors = FALSE
  )

  ledgr_test_fill_snapshot(con, snapshot_id, bars, instruments)

  invisible(TRUE)
}

equity_corporate_action_rows <- function() {
  data.frame(
    fact_id = c("fictional_cash_1", "fictional_spin_1"),
    subtype = c("ordinary_cash_dividend", "spin_off"),
    parent_instrument_id = c("PARENT", "PARENT"),
    entitlement_time = as.POSIXct(
      c("2020-01-02 16:00:00", "2020-01-03 16:00:00"),
      tz = "UTC"
    ),
    effective_time = as.POSIXct(
      c("2020-01-02 16:00:00", "2020-01-03 16:00:00"),
      tz = "UTC"
    ),
    knowledge_time = as.POSIXct(
      c("2020-01-01 12:00:00", "2020-01-02 12:00:00"),
      tz = "UTC"
    ),
    payment_time = as.POSIXct(c(NA, NA), origin = "1970-01-01", tz = "UTC"),
    complete = c(TRUE, FALSE),
    refusal_reason = c(NA, "recipient_quantity_unavailable"),
    provenance_tier = c("snapshot_bound", "upstream_vintage_bound"),
    upstream_build_id = c(NA, "fictional_build_1"),
    bar_vintage_id = c(NA, "fictional_bars_1"),
    gross_cash_per_parent_unit = c(1.25, NA),
    gross_cash_validated = c(TRUE, FALSE),
    recipient_instrument_id = c(NA, "CHILD"),
    recipient_identity_validated = c(FALSE, TRUE),
    recipient_quantity_per_parent_unit = c(NA, NA),
    recipient_quantity_validated = c(FALSE, FALSE),
    source = "fictional_adapter",
    stringsAsFactors = FALSE
  )
}

equity_corporate_action_bars <- function() {
  data.frame(
    instrument_id = rep(c("CHILD", "PARENT"), each = 2L),
    ts_utc = rep(
      as.POSIXct(c("2020-01-02 16:00:00", "2020-01-03 16:00:00"), tz = "UTC"),
      2L
    ),
    open = c(20, 21, 100, 101),
    high = c(21, 22, 101, 102),
    low = c(19, 20, 99, 100),
    close = c(20, 21, 100, 101),
    volume = 100,
    stringsAsFactors = FALSE
  )
}

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("corporate-action rows persist, seal, and move identity", {
  ledgr_test_claim("LCL-0026", block = "LTB-0028",
    rule = "contract-snapshot-identity-and-verification", kind = "reference")
  bars <- equity_corporate_action_bars()
  facts <- ledgr_facts(
    ledgr_facts_equity_corporate_actions(equity_corporate_action_rows())
  )
  first <- ledgr_snapshot_from_df(bars, facts = facts)
  withr::defer(ledgr_snapshot_close(first))
  first_hash <- ledgr_snapshot_info(first)$snapshot_hash[[1L]]
  stored <- ledgr:::ledgr_snapshot_availability_read(
    ledgr:::get_connection(first),
    first$snapshot_id
  )$snapshot_equity_corporate_actions
  testthat::expect_identical(nrow(stored), 2L)
  testthat::expect_identical(stored$refusal_reason[[2L]], "recipient_quantity_unavailable")
  con_first <- ledgr:::get_connection(first)
  DBI::dbExecute(
    con_first,
    paste(
      "UPDATE snapshot_equity_corporate_actions",
      "SET gross_cash_validated = FALSE",
      "WHERE snapshot_id = ? AND gross_cash_per_parent_unit IS NOT NULL"
    ),
    params = list(first$snapshot_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_snapshot_validate_availability_for_seal(
      con_first,
      first$snapshot_id
    ),
    class = "ledgr_fact_unvalidated_term"
  )
  DBI::dbExecute(
    con_first,
    paste(
      "UPDATE snapshot_equity_corporate_actions",
      "SET gross_cash_validated = TRUE",
      "WHERE snapshot_id = ? AND gross_cash_per_parent_unit IS NOT NULL"
    ),
    params = list(first$snapshot_id)
  )

  changed_rows <- equity_corporate_action_rows()
  changed_rows$gross_cash_per_parent_unit[[1L]] <- 1.5
  changed <- ledgr_snapshot_from_df(
    bars,
    facts = ledgr_facts(
      ledgr_facts_equity_corporate_actions(changed_rows)
    )
  )
  withr::defer(ledgr_snapshot_close(changed))
  testthat::expect_false(identical(
    first_hash,
    ledgr_snapshot_info(changed)$snapshot_hash[[1L]]
  ))

  copied_rows <- equity_corporate_action_rows()
  copied_rows$payment_time[[1L]] <- copied_rows$effective_time[[1L]]
  copied <- ledgr_snapshot_from_df(
    bars,
    facts = ledgr_facts(
      ledgr_facts_equity_corporate_actions(copied_rows)
    )
  )
  withr::defer(ledgr_snapshot_close(copied))
  testthat::expect_false(identical(
    first_hash,
    ledgr_snapshot_info(copied)$snapshot_hash[[1L]]
  ))

  no_facts_path <- tempfile(fileext = ".duckdb")
  no_facts <- ledgr_snapshot_from_df(bars, db_path = no_facts_path)
  no_facts_hash <- ledgr_snapshot_info(no_facts)$snapshot_hash[[1L]]
  ledgr_snapshot_close(no_facts)
  con <- ledgr_db_init(no_facts_path)
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE))
  DBI::dbDisconnect(con, shutdown = TRUE)
  con <- ledgr_db_init(no_facts_path)
  testthat::expect_true(
    "snapshot_equity_corporate_actions" %in% ledgr_test_store_tables(con)
  )
  testthat::expect_identical(
    ledgr:::ledgr_experiment_store_version(con),
    ledgr:::ledgr_experiment_store_schema_version
  )
  testthat::expect_identical(
    ledgr:::ledgr_snapshot_hash(con, no_facts$snapshot_id),
    no_facts_hash
  )
  testthat::expect_no_error(ledgr_create_schema(con))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("every persisted fact table remains corruption-bound", {
  ledgr_test_claim("LCL-1414", block = "LTB-0048",
    rule = "contract-snapshot-identity-and-verification", kind = "reference")
  mutations <- list(
    snapshot_fact_families = paste(
      "UPDATE snapshot_fact_families",
      "SET metadata_json = '{\"tampered\":true}'",
      "WHERE snapshot_id = ? AND family = 'membership'"
    ),
    snapshot_membership_sets = paste(
      "UPDATE snapshot_membership_sets SET complete = FALSE",
      "WHERE snapshot_id = ? AND complete = TRUE"
    ),
    snapshot_membership = paste(
      "UPDATE snapshot_membership SET member = FALSE",
      "WHERE snapshot_id = ? AND member = TRUE"
    ),
    snapshot_trading_status = paste(
      "UPDATE snapshot_trading_status SET status = 'halted'",
      "WHERE snapshot_id = ? AND status <> 'halted'"
    ),
    snapshot_lifetime = paste(
      "UPDATE snapshot_lifetime SET assertion = 'unknown'",
      "WHERE snapshot_id = ? AND assertion = 'known_inactive'"
    ),
    snapshot_equity_corporate_actions = paste(
      "UPDATE snapshot_equity_corporate_actions",
      "SET gross_cash_per_parent_unit = gross_cash_per_parent_unit + 0.5",
      "WHERE snapshot_id = ? AND gross_cash_per_parent_unit IS NOT NULL"
    ),
    snapshot_sessions = paste(
      "UPDATE snapshot_sessions SET status = 'closed'",
      "WHERE snapshot_id = ? AND status = 'open'"
    ),
    snapshot_observation_quarantine = paste(
      "UPDATE snapshot_observation_quarantine",
      "SET reason = reason || '_tampered' WHERE snapshot_id = ?"
    )
  )
  for (table in names(mutations)) {
    snapshot <- ws14_matrix_snapshot()
    con <- ledgr:::get_connection(snapshot)
    stored_hash <- ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
    changed <- DBI::dbExecute(
      con,
      mutations[[table]],
      params = list(snapshot$snapshot_id)
    )
    expect_true(changed > 0L, info = table)
    expect_identical(
      ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]],
      stored_hash,
      info = table
    )
    ledgr:::ledgr_snapshot_verified_reset()
    expect_error(
      ledgr_run(
        ws14_matrix_experiment(snapshot),
        run_id = paste0("tamper-", table)
      ),
      class = "LEDGR_SNAPSHOT_CORRUPTED",
      info = table
    )
    ledgr_snapshot_close(snapshot)
  }

  manifest <- ws10_read_oracle_manifest()
  snapshot_record <- manifest[
    manifest$record_type == "snapshot",
    ,
    drop = FALSE
  ]
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ws10_fact_snapshot(db_path)
  on.exit(try(ledgr_snapshot_close(snapshot), silent = TRUE), add = TRUE)
  snapshot_id <- snapshot$snapshot_id
  fresh_hash <- ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  fresh <- ledgr_facts_resolve(
    snapshot,
    "membership",
    "matrix",
    ws14_utc("2020-01-03 16:00:00"),
    c("AAA", "BBB", "CHILD")
  )
  testthat::expect_identical(fresh_hash, snapshot_record$identity_hash[[1L]])
  ledgr_snapshot_close(snapshot)

  reopened <- ledgr_snapshot_open(db_path, snapshot_id, verify = FALSE)
  on.exit(try(ledgr_snapshot_close(reopened), silent = TRUE), add = TRUE)
  reopened_hash <- ledgr_snapshot_info(reopened)$snapshot_hash[[1L]]
  reopened_result <- ledgr_facts_resolve(
    reopened,
    "membership",
    "matrix",
    ws14_utc("2020-01-03 16:00:00"),
    c("AAA", "BBB", "CHILD")
  )
  testthat::expect_identical(reopened_hash, fresh_hash)
  testthat::expect_identical(reopened_result$rows, fresh$rows)
  testthat::expect_identical(reopened_result$evidence, fresh$evidence)

  con <- ledgr:::get_connection(reopened)
  changed <- DBI::dbExecute(
    con,
    paste(
      "UPDATE snapshot_membership",
      "SET effective_from = effective_from + INTERVAL 1 SECOND",
      "WHERE snapshot_id = ? AND universe_id = 'matrix'",
      "AND instrument_id = 'AAA'"
    ),
    params = list(snapshot_id)
  )
  testthat::expect_true(changed > 0L)
  ledgr:::ledgr_snapshot_verified_reset()
  condition <- tryCatch(
    ledgr_facts_resolve(
      reopened,
      "membership",
      "matrix",
      ws14_utc("2020-01-03 16:00:00")
    ),
    error = identity
  )
  testthat::expect_s3_class(
    condition,
    "ledgr_facts_snapshot_hash_mismatch"
  )
  testthat::expect_identical(
    condition$message,
    "Snapshot hash mismatch; facts inspection refuses corrupted evidence."
  )
  ledgr_snapshot_close(reopened)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Promotion records every execution identity and warns on each mismatching field", {
  ledgr_test_claim("LCL-1420", block = "LTB-0235",
    rule = "contract-promotion-commit", kind = "reference",
    faults = c("context_lost_at_growth", "marks_from_close"))
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) {
    target <- ctx$hold()
    ids <- names(ctx$buyable)[ctx$buyable]
    if (length(ids)) target[ids] <- params$qty
    target
  }
  buy_twice <- function(ctx, params) {
    target <- ctx$hold()
    ids <- names(ctx$buyable)[ctx$buyable]
    if (length(ids)) target[ids] <- 2 * params$qty
    target
  }
  experiment <- function(strategy = buy, universe = ledgr_universe_members("u"), valuation = ledgr_valuation_stale(2),
                         policy = ledgr_corporate_actions_research(), cash = 1000, features = list()) {
    ledgr_experiment(snapshot, strategy,
      universe = universe, valuation_policy = valuation, cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = cash), corporate_action_policy = policy, features = features
    )
  }
  sweep <- ledgr_sweep(experiment(), ledgr_grid_named(q1 = list(strategy = list(qty = 1))))
  candidate <- ledgr_candidate(sweep, which = 1L)

  same <- testthat::expect_no_warning(ledgr_promote(experiment(), candidate, run_id = "promote_same"))
  on.exit(close(same), add = TRUE)
  check <- ledgr_promotion_context(same)$identity_check
  testthat::expect_identical(ledgr_promotion_context(same)$promotion_context_version, "ledgr_promotion_v3")
  testthat::expect_identical(check$mismatched, character())
  testthat::expect_identical(check$not_recorded, character())
  testthat::expect_identical(check$candidate, check$promoting)
  testthat::expect_setequal(names(check$promoting), c(
    "strategy_hash", "universe_hash", "valuation_policy_hash", "corporate_action_policy_hash", "opening_hash",
    "feature_set_hash"
  ))

  variants <- list(
    strategy_hash = experiment(strategy = buy_twice),
    feature_set_hash = experiment(features = ledgr_feature_map(signal = ledgr_ind_sma(2L)))
  )
  variants <- c(variants, list(
    universe_hash = experiment(universe = c("AAA", "BBB")),
    valuation_policy_hash = experiment(valuation = ledgr_valuation_stale(0, exhausted = "refuse")),
    corporate_action_policy_hash = experiment(policy = ledgr_corporate_actions_strict()),
    opening_hash = experiment(cash = 500)
  ))
  for (field in names(variants)) {
    run_id <- paste0("promote_", field)
    testthat::expect_warning(
      bt <- ledgr_promote(variants[[field]], candidate, run_id = run_id),
      class = "ledgr_promote_identity_mismatch"
    )
    check <- ledgr_promotion_context(bt)$identity_check
    testthat::expect_identical(check$mismatched, field, info = field)
    testthat::expect_false(identical(check$candidate[[field]], check$promoting[[field]]), info = field)
    close(bt)
  }

  # A non-current promotion record refuses instead of losing its identity check.
  con <- ledgr:::get_connection(snapshot)
  stored <- DBI::dbGetQuery(con, "SELECT source_sweep_json FROM run_promotion_context WHERE run_id = 'promote_same'")
  v1_sweep <- ledgr:::ledgr_json_read_nested(stored$source_sweep_json[[1]])
  v1_sweep$identity_check <- NULL
  DBI::dbExecute(
    con,
    "UPDATE run_promotion_context SET promotion_context_version = 'ledgr_promotion_v2', source_sweep_json = ? WHERE run_id = 'promote_same'",
    params = list(as.character(ledgr:::canonical_json(v1_sweep)))
  )
  testthat::expect_error(
    ledgr_promotion_context(same),
    "Stored promotion context version ledgr_promotion_v2 is not current; required ledgr_promotion_v3.",
    class = "ledgr_invalid_store",
    fixed = TRUE
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("run and session identity bind snapshot content under identity rule 6", {
  ledgr_test_claim("LCL-1421", block = "LTB-0236",
    rule = "contract-execution-identity", kind = "invariant",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  flat <- function(ctx, params) ctx$flat()
  bars <- data.frame(instrument_id = "Z", ts_utc = at(days[1:4]), open = 1, high = 1, low = 1, close = 1)
  run_hash <- function(snapshot, run_id) {
    exp <- ledgr_experiment(snapshot, flat, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
    bt <- ledgr_run(exp, run_id = run_id)
    on.exit(close(bt))
    testthat::expect_identical(bt$config$identity_rule_version, 6L)
    testthat::expect_identical(bt$config$data$snapshot_hash, ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]])
    ledgr_run_info(snapshot, run_id)$config_hash
  }
  # Identical content under two snapshot IDs (A_calendar_window C6).
  db <- tempfile(fileext = ".duckdb")
  one <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "snap_one")
  on.exit(ledgr_snapshot_close(one), add = TRUE)
  two <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "snap_two")
  on.exit(ledgr_snapshot_close(two), add = TRUE)
  testthat::expect_identical(run_hash(one, "id_one"), run_hash(two, "id_two"))
  # Different content under one reused snapshot ID.
  changed <- bars
  changed$close[[4]] <- 2
  changed$high[[4]] <- 2
  other <- ledgr_snapshot_from_df(changed, db_path = tempfile(fileext = ".duckdb"), snapshot_id = "snap_one")
  on.exit(ledgr_snapshot_close(other), add = TRUE)
  testthat::expect_false(identical(run_hash(one, "reuse_a"), run_hash(other, "reuse_b")))

  current <- ledgr_run_open(one, "id_one")
  testthat::expect_identical(nrow(ledgr_results(current, "equity")), 4L)
  close(current)

  # The recorded start is the clamped scoring start (S2_calendar_short K3, I_paths P10).
  early <- ledgr_experiment(one, flat, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, date = days[[1]] - 30))
  bt_early <- ledgr_run(early, run_id = "early_opening")
  on.exit(close(bt_early), add = TRUE)
  plain <- ledgr_run(ledgr_experiment(one, flat, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)),
    run_id = "plain_opening"
  )
  on.exit(close(plain), add = TRUE)
  testthat::expect_identical(bt_early$config$backtest$start_ts_utc, plain$config$backtest$start_ts_utc)
  testthat::expect_identical(bt_early$config$backtest$start_ts_utc, one$metadata$start_date)

  # A walk-forward session records rule 6 and reuses the same current identity.
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000)
  )
  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold(at(days[[2]]), at(days[[7]]), at(days[[8]]), at(days[[13]]), fold_seq = 1L)),
    constructor = list(type_id = "explicit")
  )
  wf_args <- list(exp, grid = ledgr_grid_named(a = list(strategy = list())), folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio"))
  wf <- do.call(ledgr_walk_forward, wf_args)
  wf_con <- ledgr:::get_connection(snapshot)
  session <- DBI::dbGetQuery(wf_con, "SELECT session_id, meta_json FROM walk_forward_sessions")
  testthat::expect_identical(nrow(session), 1L)
  testthat::expect_identical(as.integer(ledgr:::ledgr_json_read_nested(session$meta_json[[1]])$identity_rule_version), 6L)

  identity <- ledgr:::ledgr_walk_forward_session_identity(
    exp, wf_args$grid, folds, wf_args$selection_rule, NULL, "carry_test_state", "previous"
  )
  testthat::expect_identical(identity$session_id, session$session_id[[1]])
  do.call(ledgr_walk_forward, wf_args)
  sessions <- DBI::dbGetQuery(
    wf_con,
    "SELECT session_id, meta_json FROM walk_forward_sessions"
  )
  testthat::expect_identical(nrow(sessions), 1L)
  testthat::expect_identical(sessions$session_id[[1]], identity$session_id)
  testthat::expect_identical(
    ledgr_walk_forward_open(snapshot, identity$session_id)$session_id,
    identity$session_id
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("every content reader refuses a non-current hash rule", {
  ledgr_test_claim("LCL-0248", block = "LTB-0250",
    rule = "contract-snapshot-identity-and-verification", kind = "negative",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  expect_unsupported <- function(expr) {
    condition <- testthat::expect_error(
      force(expr),
      class = "ledgr_snapshot_hash_rule_unsupported"
    )
    id <- if (is.na(rule)) "marker_missing" else c(`1` = "marker_one", `3` = "marker_three", `99` = "marker_unknown")[[as.character(rule)]]
    ledgr_test_expect_refusal("snapshot-validation", id, stop(condition))
  }

  for (rule in list(NA_integer_, 1L, 3L, 99L)) {
    path <- tempfile(fileext = ".duckdb")
    snapshot <- ledgr_snapshot_from_df(
      ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:2),
      db_path = path
    )
    id <- snapshot$snapshot_id
    strategy <- function(ctx, params) ctx$flat()
    experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
      snapshot,
      strategy,
      cost_model = ledgr_cost_zero()
    )
    completed <- ledgr_run(
      experiment,
      run_id = paste0("rule4-completed-", ifelse(is.na(rule), "missing", rule))
    )
    initial_cash <- completed$config$backtest$initial_cash
    close(completed)

    incomplete_snapshot <- availability_runtime_fixture(
      days = 4L,
      bar_days = c(1L, 2L, 4L)
    )
    incomplete_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
      incomplete_snapshot,
      function(ctx, params) {
        target <- ctx$hold()
        target[["AAA"]] <- 1
        target
      },
      valuation_policy = ledgr_valuation_stale(0L, exhausted = "refuse"),
      cost_model = ledgr_cost_zero()
    )
    incomplete <- ledgr_run(
      incomplete_experiment,
      run_id = paste0("rule4-incomplete-", ifelse(is.na(rule), "missing", rule))
    )
    incomplete_run_id <- incomplete$run_id
    close(incomplete)

    con <- ledgr:::get_connection(snapshot)
    DBI::dbExecute(
      con,
      "UPDATE snapshots SET hash_rule_version = ? WHERE snapshot_id = ?",
      params = list(rule, id)
    )
    incomplete_con <- ledgr:::get_connection(incomplete_snapshot)
    DBI::dbExecute(
      incomplete_con,
      "UPDATE snapshots SET hash_rule_version = ? WHERE snapshot_id = ?",
      params = list(rule, incomplete_snapshot$snapshot_id)
    )
    ledgr:::ledgr_snapshot_verified_reset()

    expect_unsupported(ledgr_snapshot_open(path, id, verify = TRUE))
    expect_unsupported(ledgr_snapshot_validate(snapshot))
    expect_unsupported(ledgr_snapshot_seal(snapshot))
    expect_unsupported(
      ledgr_facts_history(snapshot, "membership", "current-only-guard")
    )
    expect_unsupported(
      ledgr_pulse_snapshot(
        snapshot,
        universe = "AAA",
        ts_utc = "2020-01-03T00:00:00Z"
      )
    )
    expect_unsupported(
      ledgr_indicator_dev(
        snapshot,
        instrument_id = "AAA",
        ts_utc = "2020-01-03T00:00:00Z",
        lookback = 2L
      )
    )
    expect_unsupported(
      ledgr_run_open(incomplete_snapshot, incomplete_run_id)
    )
    expect_unsupported(
      ledgr_run(
        experiment,
        params = list(rule = rule),
        run_id = paste0("current-only-guard-", ifelse(is.na(rule), "missing", rule))
      )
    )
    expect_unsupported(
      ledgr:::ledgr_rebuild_derived_state(
        con,
        paste0("rule4-completed-", ifelse(is.na(rule), "missing", rule)),
        initial_cash = initial_cash
      )
    )

    ledgr_snapshot_close(incomplete_snapshot)
    ledgr_snapshot_close(snapshot)
  }
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("production rule 4 matches the registered corpus", {
  ledgr_test_claim("LCL-0247", block = "LTB-0249",
    rule = "contract-snapshot-identity-and-verification", kind = "reference")
  roots <- c(
    dense = "d451fb533a8ac3f688624e6e28cb653efe16f416a5e66331fcd8f3d0d9dde488",
    boundary = "912a40fce4cf9612ea0174ae5a51e9e849004b9abca62452ab69166cfd41611c",
    unicode = "23a8f85b8b93e6eecb0f3814e8294c9c914cbbea4d1e86707c25d5070677153f",
    dst = "13604d26dfde93d715cdbbdcdb46e667d1cbd71748efaa1961367fdcb2ae185b",
    numeric = "2bdd5f74f6969e1b620119a02ceea9424c496978cff967eff2e1932b1e53d06e",
    facts = "def99ec0c09f0b733685c9f5ae714ff5317c99b23a8f7a69e39071d3b6c4a9e8",
    civil_sydney = "3f26b87b1d2759c27127b4cadfa0593344493447cb2573e6b037ad5d6fcc193b",
    civil_new_york = "47ec2b5d06895af6dd38f2cc12149e12733480afc77a8033c6695c582d7086c7",
    mutation = "ed03f6ea6d2c794df0bba6c902eaeaac52c95d6fbe8bc1797033156220954ed1"
  )
  times <- as.POSIXct("2020-01-01", tz = "UTC") + 0:2 * 86400
  instruments <- rule4_test_instruments(c("AAA", "BBB"))
  bars <- rule4_test_bars(c("AAA", "BBB"), times)

  baseline <- rule4_test_snapshot(
    instruments,
    bars,
    function(con, id, root) {
      testthat::expect_identical(root, roots[["dense"]])
      testthat::expect_identical(ledgr_snapshot_info(con, id)$hash_rule_version[[1L]], 4L)
      testthat::expect_identical(
        ledgr:::ledgr_snapshot_hash(con, id, chunk_size = 1L),
        roots[["dense"]]
      )
      root
    }
  )
  testthat::expect_identical(baseline, roots[["dense"]])

  insertion <- rule4_test_snapshot(
    instruments[c(2L, 1L), , drop = FALSE],
    bars[c(6L, 2L, 5L, 1L, 4L, 3L), , drop = FALSE],
    function(con, id, root) root,
    threads = 2L
  )
  testthat::expect_identical(insertion, roots[["dense"]])

  boundary <- rule4_test_snapshot(
    rule4_test_instruments("AAA"),
    rule4_test_bars(
      "AAA",
      as.POSIXct("2000-01-01", tz = "UTC") + 0:10000 * 60
    ),
    function(con, id, root) {
      testthat::expect_identical(root, roots[["boundary"]])
      testthat::expect_identical(
        ledgr:::ledgr_snapshot_hash(con, id, chunk_size = 4096L),
        roots[["boundary"]]
      )
      testthat::expect_identical(
        ledgr:::ledgr_snapshot_hash(con, id, chunk_size = 7777L),
        roots[["boundary"]]
      )
      root
    },
    threads = 2L
  )
  testthat::expect_identical(boundary, roots[["boundary"]])

  unicode_ids <- c("A", "B", "a", "b", "z", "\u00e9")
  unicode <- rule4_test_snapshot(
    rule4_test_instruments(unicode_ids)[c(6L, 2L, 5L, 1L, 4L, 3L), ],
    rule4_test_bars(
      unicode_ids,
      as.POSIXct("2020-01-01", tz = "UTC")
    )[c(3L, 6L, 1L, 5L, 2L, 4L), ],
    function(con, id, root) root,
    threads = 2L
  )
  testthat::expect_identical(unicode, roots[["unicode"]])

  dst_utc <- as.POSIXct("2020-11-01 05:30:00", tz = "UTC")
  dst_offset <- as.POSIXct(
    "2020-11-01 01:30:00 -0400",
    format = "%Y-%m-%d %H:%M:%S %z",
    tz = "UTC"
  )
  for (instant in list(dst_utc, dst_offset)) {
    dst <- rule4_test_snapshot(
      rule4_test_instruments("AAA"),
      rule4_test_bars("AAA", instant),
      function(con, id, root) root
    )
    testthat::expect_identical(dst, roots[["dst"]])
  }

  numeric_instruments <- rule4_test_instruments("AAA")
  numeric_instruments$multiplier <- NA_real_
  numeric_instruments$tick_size <- -1e-10
  numeric_bars <- rule4_test_bars(
    "AAA",
    as.POSIXct("2020-01-01", tz = "UTC")
  )
  numeric_bars$open <- 1.234567895
  numeric_bars$high <- 9e14 + 0.25
  numeric_bars$low <- 1.000000005
  numeric_bars$close <- 2.500000005
  numeric_bars$volume <- NA_real_
  numeric <- rule4_test_snapshot(
    numeric_instruments,
    numeric_bars,
    function(con, id, root) root
  )
  testthat::expect_identical(numeric, roots[["numeric"]])

  fact_payload <- paste0(
    readLines(
      testthat::test_path("fixtures", "rule4_all_fact_payload.json"),
      warn = FALSE,
      encoding = "UTF-8"
    ),
    collapse = ""
  )
  facts <- rule4_test_snapshot(
    rule4_test_instruments("AAA"),
    rule4_test_bars("AAA", times[[1L]]),
    function(con, id, root) root,
    fact_payload = fact_payload
  )
  testthat::expect_identical(facts, roots[["facts"]])

  testthat::expect_identical(
    rule4_civil_snapshot_root(
      "Australia/Sydney", "XASX", "10:00:00", "16:00:00"
    ),
    roots[["civil_sydney"]]
  )
  testthat::expect_identical(
    rule4_civil_snapshot_root(
      "America/New_York", "XNYS", "09:30:00", "16:00:00"
    ),
    roots[["civil_new_york"]]
  )

  fact_snapshot <- availability_runtime_fixture(days = 3L)
  on.exit(ledgr_snapshot_close(fact_snapshot), add = TRUE)
  fact_con <- ledgr:::get_connection(fact_snapshot)
  DBI::dbExecute(
    fact_con,
    paste(
      "UPDATE snapshot_sessions SET status = 'closed'",
      "WHERE snapshot_id = ? AND session_date = DATE '2020-01-02'"
    ),
    params = list(fact_snapshot$snapshot_id)
  )
  testthat::expect_error(
    ledgr_snapshot_validate(fact_snapshot),
    class = "ledgr_invalid_snapshot"
  )

  civil_sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = as.Date("2020-01-02"),
      status = "open",
      session_open = "09:30:00",
      session_close = "16:00:00"
    ),
    venue_id = "XNYS",
    timezone = "America/New_York",
    knowledge = "assume_effective"
  )
  civil_membership <- ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = "AAA",
      effective_from = as.Date("2020-01-02"),
      knowledge_time = as.Date("2020-01-02"),
      member = TRUE,
      source = "fixture"
    ),
    universe_id = "u"
  )
  civil_snapshot <- ledgr_snapshot_from_df(
    data.frame(
      instrument_id = "AAA",
      ts_utc = civil_sessions$rows$session_close,
      open = 100,
      high = 101,
      low = 99,
      close = 100,
      volume = 1000
    ),
    facts = ledgr_facts(civil_sessions, civil_membership),
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(civil_snapshot), add = TRUE)
  civil_con <- ledgr:::get_connection(civil_snapshot)
  DBI::dbExecute(
    civil_con,
    paste(
      "UPDATE snapshot_membership SET civil_time_json = '{}'",
      "WHERE snapshot_id = ?"
    ),
    params = list(civil_snapshot$snapshot_id)
  )
  testthat::expect_error(
    ledgr_snapshot_validate(civil_snapshot),
    class = "ledgr_invalid_snapshot"
  )

  original <- list(
    instrument_id = "AAA",
    ts_utc = "2020-01-02T21:00:00Z",
    open = 100,
    high = 102,
    low = 99,
    close = 101,
    volume = 1000
  )
  plain <- as.character(ledgr:::canonical_json(original))
  original$ignored_vendor_column <- "ignored"
  extra <- as.character(ledgr:::canonical_json(original))
  testthat::expect_identical(
    ledgr:::ledgr_snapshot_quarantine_parse_hashed_row(plain),
    ledgr:::ledgr_snapshot_quarantine_parse_hashed_row(extra)
  )

  mutated <- bars
  mutated$close[[1L]] <- mutated$close[[1L]] + 0.01
  mutation <- rule4_test_snapshot(
    instruments,
    mutated,
    function(con, id, root) root
  )
  testthat::expect_identical(mutation, roots[["mutation"]])
  testthat::expect_false(identical(mutation, baseline))

  guarded <- ledgr_snapshot_from_df(
    data.frame(
      instrument_id = "AAA",
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC"),
      open = 100,
      high = 102,
      low = 99,
      close = 101,
      volume = 1000
    )
  )
  on.exit(ledgr_snapshot_close(guarded), add = TRUE)
  DBI::dbExecute(
    ledgr:::get_connection(guarded),
    "UPDATE snapshot_bars SET close = close + 0.01 WHERE snapshot_id = ?",
    params = list(guarded$snapshot_id)
  )
  testthat::expect_error(
    ledgr_snapshot_validate(guarded),
    class = "ledgr_invalid_snapshot"
  )

  hostile <- instruments[c(2L, 1L), , drop = FALSE]
  testthat::expect_error(
    ledgr:::ledgr_snapshot_hash_block(
      hostile,
      1L,
      0L,
      c(
        instrument_id = "text", symbol = "text", currency = "text",
        asset_class = "text", multiplier = "number",
        tick_size = "number", meta_json = "text"
      ),
      "instrument_id"
    ),
    class = "ledgr_snapshot_hash_order_invalid"
  )

  local({
  expected <- c(
    `0` = "19f4624c6663378370b95c07017ad61fcc99daf402e180a2358456ed11a35578",
    `20000` = "a7c887d708005250818b3dd76a393d5ab22e3edff3cd4a349bddea281138ec59",
    `100000` = "517d1d3a8a6acea099be666c4ffb08c347279d734fbac0cbfee04163dc361ace"
  )
  bars <- ws14_scale_bars()
  instruments <- ws14_scale_instruments()
  actual <- vapply(names(expected), function(size) {
    path <- tempfile(fileext = ".duckdb")
    snapshot <- ledgr_snapshot_from_df(
      bars,
      instruments_df = instruments,
      db_path = path,
      facts = ws14_scale_facts(as.integer(size)), price_basis = "split_adjusted"
    )
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  }, character(1))
  expect_identical(unname(actual), unname(expected))

  snapshot <- ws14_matrix_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  expect_identical(
    ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]],
    "36e8e18f4fded10c42153a42be3ecbed8bc0478968bbfe30f5e9f276506dca5d"
  )
  })

  local({
  snapshot <- ws14_matrix_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  before <- ledgr:::ledgr_snapshot_hash(
    con,
    snapshot$snapshot_id
  )
  order_keys <- c(
    snapshot_fact_families = "family, scope_id",
    snapshot_membership_sets = "universe_id, set_id",
    snapshot_membership = "fact_id",
    snapshot_trading_status = "fact_id",
    snapshot_lifetime = "fact_id",
    snapshot_equity_corporate_actions = "fact_id",
    snapshot_sessions = "venue_id, session_date",
    snapshot_observation_quarantine = paste(
      "supplied_instrument_id, supplied_ts_utc, reason,",
      "original_row_json, provenance_json"
    )
  )
  for (index in seq_along(order_keys)) {
    table <- names(order_keys)[[index]]
    temporary <- paste0("ws14_reordered_", index)
    DBI::dbExecute(
      con,
      sprintf(
        paste(
          "CREATE TEMP TABLE %s AS SELECT * FROM %s",
          "WHERE snapshot_id = ? ORDER BY %s DESC"
        ),
        temporary,
        table,
        order_keys[[index]]
      ),
      params = list(snapshot$snapshot_id)
    )
    DBI::dbExecute(
      con,
      sprintf("DELETE FROM %s WHERE snapshot_id = ?", table),
      params = list(snapshot$snapshot_id)
    )
    DBI::dbExecute(
      con,
      sprintf("INSERT INTO %s SELECT * FROM %s", table, temporary)
    )
    DBI::dbExecute(con, sprintf("DROP TABLE %s", temporary))
  }
  expect_identical(
    ledgr:::ledgr_snapshot_hash(con, snapshot$snapshot_id),
    before
  )
  expect_silent(ledgr_snapshot_validate(snapshot))
  })

  local({
  bars <- make_manual_csv_bars()

  db_path_from_df <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path_from_df), add = TRUE)
  from_df <- ledgr_snapshot_from_df(bars, db_path = db_path_from_df, snapshot_id = "from_df_snapshot")
  on.exit(ledgr_snapshot_close(from_df), add = TRUE)
  con_from_df <- ledgr_db_init(from_df$db_path)
  on.exit(DBI::dbDisconnect(con_from_df, shutdown = TRUE), add = TRUE)
  from_df_info <- ledgr_snapshot_info(con_from_df, from_df$snapshot_id)

  low_level <- seal_manual_snapshot(bars, snapshot_id = "manual_snapshot")
  on.exit(unlink(low_level$db_path), add = TRUE)

  expect_equal(low_level$hash, from_df_info$snapshot_hash[[1]])
  })

  local({
  pinned <- "a96c7b707df813f4685f3a968425dfc12dbaa275517f19bc5339f6fefe731ac0"

  hash_of <- function(snap) {
    con <- ledgr_db_init(snap$db_path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    ledgr_snapshot_info(con, snap$snapshot_id)$snapshot_hash
  }

  # ISO-Z character input: the branch that now keeps the supplied strings.
  from_iso_z <- ledgr_snapshot_from_df(test_bars)
  on.exit(ledgr_snapshot_close(from_iso_z), add = TRUE)
  expect_identical(hash_of(from_iso_z), pinned)

  # Date-only character input: the branch that appends a constant suffix.
  date_only <- test_bars
  date_only$ts_utc <- substr(date_only$ts_utc, 1, 10)
  from_date_only <- ledgr_snapshot_from_df(date_only)
  on.exit(ledgr_snapshot_close(from_date_only), add = TRUE)
  expect_identical(hash_of(from_date_only), pinned)

  # The same bars through the file surface, which reads them back as
  # ISO-Z strings.
  csv_path <- tempfile(fileext = ".csv")
  on.exit(unlink(csv_path), add = TRUE)
  utils::write.csv(test_bars, csv_path, row.names = FALSE)
  from_csv <- ledgr_snapshot_from_csv(csv_path)
  on.exit(ledgr_snapshot_close(from_csv), add = TRUE)
  expect_identical(hash_of(from_csv), pinned)
  })

  local({
  input <- workstream9_sessions(as.Date("2024-03-09"), 3L)
  candidate <- ledgr_facts_sessions(
    input,
    "XNYS",
    timezone = "America/New_York"
  )
  reference <- testthat::with_mocked_bindings(
    ledgr_facts_sessions(
      input,
      "XNYS",
      timezone = "America/New_York"
    ),
    ledgr_local_times_resolve = workstream9_scalar_local_times,
    .package = "ledgr"
  )
  bars <- data.frame(
    instrument_id = "AAA",
    ts_utc = as.POSIXct("2024-03-11 20:00:00", tz = "UTC"),
    open = 10,
    high = 11,
    low = 9,
    close = 10,
    volume = 100,
    stringsAsFactors = FALSE
  )
  hashes <- vapply(list(candidate, reference), function(family) {
    path <- tempfile(fileext = ".duckdb")
    snapshot <- ledgr_snapshot_from_df(
      bars,
      instruments_df = data.frame(instrument_id = "AAA"),
      facts = ledgr_facts(family),
      db_path = path
    )
    on.exit({
      ledgr_snapshot_close(snapshot)
      unlink(path)
    }, add = TRUE)
    ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  }, character(1))
  testthat::expect_identical(hashes[[1L]], hashes[[2L]])
  })

  local({
  db_path <- tempfile(fileext = ".duckdb")
  bars <- availability_test_bars()
  sessions <- ledgr_facts_sessions(
    availability_test_sessions(),
    "XNYS",
    timezone = "America/New_York"
  )
  status_rows <- data.frame(
    instrument_id = c("AAA", "AAA"),
    effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
    status = c("active", "halted"),
    source = c("exchange", "vendor"),
    precedence = 1L
  )
  facts <- ledgr_facts(sessions, ledgr_facts_trading_status(status_rows))
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path, facts = facts)
  hash <- ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  id <- snapshot$snapshot_id
  testthat::expect_identical(
    ledgr:::ledgr_snapshot_hash_rule_version(ledgr:::get_connection(snapshot), id),
    4L
  )
  ledgr_snapshot_close(snapshot)

  reopened <- ledgr_snapshot_open(db_path, id, verify = TRUE)
  on.exit(ledgr_snapshot_close(reopened), add = TRUE)
  stored <- ledgr:::ledgr_snapshot_availability_read(ledgr:::get_connection(reopened), id)
  testthat::expect_equal(nrow(stored$snapshot_sessions), 5L)
  testthat::expect_equal(nrow(stored$snapshot_trading_status), 2L)
  testthat::expect_identical(ledgr_snapshot_info(reopened)$snapshot_hash[[1L]], hash)

  reversed <- ledgr_facts(
    ledgr_facts_trading_status(status_rows[2:1, , drop = FALSE]),
    ledgr_facts_sessions(availability_test_sessions(), "XNYS", timezone = "America/New_York")
  )
  same <- ledgr_snapshot_from_df(bars, facts = reversed)
  on.exit(ledgr_snapshot_close(same), add = TRUE)
  testthat::expect_identical(ledgr_snapshot_info(same)$snapshot_hash[[1L]], hash)

  future_membership <- ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = "AAA",
      effective_from = as.POSIXct("2030-01-01", tz = "UTC"),
      knowledge_time = as.POSIXct("2029-12-31", tz = "UTC"),
      member = TRUE
    ),
    universe_id = "future"
  )
  changed <- ledgr_snapshot_from_df(
    bars,
    facts = ledgr_facts(sessions, ledgr_facts_trading_status(status_rows), future_membership)
  )
  on.exit(ledgr_snapshot_close(changed), add = TRUE)
  testthat::expect_false(identical(ledgr_snapshot_info(changed)$snapshot_hash[[1L]], hash))
  })

  rule4_test_snapshot(instruments, bars, function(con, id, root) {
    DBI::dbExecute(con, "UPDATE snapshots SET snapshot_id = 'renamed', meta_json = '{\"changed\":true}' WHERE snapshot_id = ?", params = list(id))
    for (table in c("snapshot_instruments", "snapshot_bars")) {
      DBI::dbExecute(con, paste("UPDATE", table, "SET snapshot_id = 'renamed' WHERE snapshot_id = ?"), params = list(id))
    }
    testthat::expect_identical(ledgr:::ledgr_snapshot_hash(con, "renamed", chunk_size = 2L), root)
  })

  rule4_test_snapshot(instruments, bars, function(con, id, root) {
    DBI::dbExecute(con, "UPDATE snapshot_instruments SET multiplier = 2 WHERE snapshot_id = ? AND instrument_id = 'AAA'", params = list(id))
    testthat::expect_false(identical(ledgr:::ledgr_snapshot_hash(con, id), root))
  })

  local({
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  s1 <- ledgr_snapshot_create(con, snapshot_id = "snapshot_20250101_000000_p1", meta = list())
  s2 <- ledgr_snapshot_create(con, snapshot_id = "snapshot_20250101_000000_p2", meta = list())

  make_bars <- function(close_val) {
    data.frame(
      instrument_id = "AAA",
      ts_utc = "2020-01-01T00:00:00Z",
      open = 0.1,
      high = 0.1,
      low = 0.1,
      close = as.numeric(close_val),
      volume = 0.1,
      stringsAsFactors = FALSE
    )
  }

  ledgr_test_fill_snapshot(con, s1, make_bars("0.10000000000000001"))
  ledgr_test_fill_snapshot(con, s2, make_bars("0.10000000000000002"))

  b1 <- DBI::dbGetQuery(
    con,
    "SELECT close, volume FROM snapshot_bars WHERE snapshot_id = ?",
    params = list(s1)
  )
  b2 <- DBI::dbGetQuery(
    con,
    "SELECT close, volume FROM snapshot_bars WHERE snapshot_id = ?",
    params = list(s2)
  )
  testthat::expect_identical(sprintf("%.8f", b1$close[[1]]), sprintf("%.8f", b2$close[[1]]))
  testthat::expect_identical(sprintf("%.8f", b1$volume[[1]]), sprintf("%.8f", b2$volume[[1]]))

  h1 <- ledgr:::ledgr_snapshot_hash(con, s1, chunk_size = 1)
  h2 <- ledgr:::ledgr_snapshot_hash(con, s2, chunk_size = 1)
  testthat::expect_identical(h1, h2)

  DBI::dbExecute(
    con,
    "UPDATE snapshot_bars SET close = close + 0.00000002 WHERE snapshot_id = ?",
    params = list(s2)
  )
  h3 <- ledgr:::ledgr_snapshot_hash(con, s2, chunk_size = 1)
  testthat::expect_false(identical(h1, h3))
  })
})

testthat::test_that("complete verification is PID-bound and truthful", {
  ledgr_test_claim("LCL-0250", block = "LTB-0252",
    rule = "contract-snapshot-identity-and-verification", kind = "reference")
  path <- ledgr_test_fixture_copy("n1_verification")
  snapshot <- ledgr_snapshot_open(path, "n1-verification", verify = TRUE)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  id <- snapshot$snapshot_id
  root <- ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]

  testthat::expect_true(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])
  ledgr:::ledgr_snapshot_verified_reset()
  testthat::expect_false(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])
  cold <- ledgr_snapshot_open(path, id, verify = FALSE)
  on.exit(ledgr_snapshot_close(cold), add = TRUE)
  testthat::expect_false(ledgr_snapshot_info(cold)$verified_in_process[[1L]])
  testthat::expect_match(
    paste(capture.output(print(cold)), collapse = "\n"),
    "not verified in this process",
    fixed = TRUE
  )

  counted <- verification_count_hashes({
    ledgr:::ledgr_snapshot_ensure_handle(snapshot)
    reopened <- ledgr_snapshot_open(path, id, verify = FALSE)
    on.exit(ledgr_snapshot_close(reopened), add = TRUE)
    ledgr:::ledgr_snapshot_ensure_handle(reopened)
    testthat::expect_true(
      ledgr_snapshot_info(reopened)$verified_in_process[[1L]]
    )
    ledgr_snapshot_validate(reopened)
    eager <- ledgr_snapshot_open(path, id, verify = TRUE)
    on.exit(ledgr_snapshot_close(eager), add = TRUE)
  })
  testthat::expect_identical(counted$count, 3L)
  testthat::expect_match(
    paste(capture.output(print(snapshot)), collapse = "\n"),
    "verified in this process",
    fixed = TRUE
  )

  ledgr_snapshot_close(snapshot)
  second_path <- tempfile(fileext = ".duckdb")
  testthat::expect_true(file.copy(path, second_path))
  first <- ledgr_snapshot_open(path, id, verify = FALSE)
  second <- ledgr_snapshot_open(second_path, id, verify = FALSE)
  on.exit(ledgr_snapshot_close(first), add = TRUE)
  on.exit(ledgr_snapshot_close(second), add = TRUE)
  ledgr:::ledgr_snapshot_verified_reset()
  ledgr:::ledgr_snapshot_ensure_handle(first)
  testthat::expect_true(ledgr_snapshot_info(first)$verified_in_process[[1L]])
  testthat::expect_false(ledgr_snapshot_info(second)$verified_in_process[[1L]])
  ledgr:::ledgr_snapshot_ensure_handle(second)
  testthat::expect_true(ledgr_snapshot_info(second)$verified_in_process[[1L]])

  run_path <- tempfile(fileext = ".duckdb")
  run_con <- ledgr_db_init(run_path)
  on.exit(
    {
      if (!is.null(run_con) && DBI::dbIsValid(run_con)) {
        DBI::dbDisconnect(run_con, shutdown = TRUE)
      }
    },
    add = TRUE
  )
  ledgr:::ledgr_prepare_snapshot_source_tables(run_con, path, run_path)
  ledgr:::ledgr_snapshot_verified_reset()
  ledgr:::ledgr_snapshot_ensure_verified(
    run_con,
    id,
    snapshot_db_path = path
  )
  testthat::expect_true(ledgr:::ledgr_snapshot_verified_contains(
    ledgr:::ledgr_store_key(path), id, root, 4L
  ))
  testthat::expect_false(ledgr:::ledgr_snapshot_verified_contains(
    ledgr:::ledgr_store_key(second_path), id, root, 4L
  ))
  testthat::expect_false(identical(
    ledgr:::ledgr_snapshot_verified_key(
      ledgr:::ledgr_store_key(path), id, root, 4L
    ),
    ledgr:::ledgr_snapshot_verified_key(
      ledgr:::ledgr_store_key(path), paste0(id, "-other"), root, 4L
    )
  ))
  DBI::dbDisconnect(run_con, shutdown = TRUE)
  run_con <- NULL

  ledgr:::ledgr_snapshot_verified_reset()
  unresolved <- verification_count_hashes({
    testthat::with_mocked_bindings(
      ledgr_snapshot_connection_store_key = function(con) NULL,
      {
        ledgr:::ledgr_snapshot_ensure_verified(
          ledgr:::get_connection(first),
          id,
          connection_is_snapshot_store = TRUE
        )
        ledgr:::ledgr_snapshot_ensure_verified(
          ledgr:::get_connection(first),
          id,
          connection_is_snapshot_store = TRUE
        )
      },
      .package = "ledgr"
    )
  })
  testthat::expect_identical(unresolved$count, 2L)
  testthat::expect_false(ledgr_snapshot_info(first)$verified_in_process[[1L]])
  ledgr:::ledgr_snapshot_ensure_handle(first)

  state <- ledgr:::.ledgr_snapshot_verified
  state$pid <- -1L
  testthat::expect_false(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])

  memory_con <- ledgr_db_init(":memory:")
  on.exit(DBI::dbDisconnect(memory_con, shutdown = TRUE), add = TRUE)
  memory_id <- ledgr_snapshot_create(memory_con, "memory-verification")
  DBI::dbAppendTable(
    memory_con,
    "snapshot_instruments",
    data.frame(
      snapshot_id = memory_id,
      instrument_id = "AAA",
      symbol = "AAA",
      currency = "USD",
      asset_class = "equity",
      multiplier = 1,
      tick_size = 0.01,
      meta_json = "{}",
      stringsAsFactors = FALSE
    )
  )
  DBI::dbAppendTable(
    memory_con,
    "snapshot_bars",
    cbind(
      snapshot_id = memory_id,
      verification_test_bars(3L),
      stringsAsFactors = FALSE
    )
  )
  ledgr_snapshot_seal(memory_con, memory_id)
  testthat::expect_false(
    ledgr_snapshot_info(memory_con, memory_id)$verified_in_process[[1L]]
  )
  counted_memory <- verification_count_hashes({
    ledgr:::ledgr_snapshot_ensure_verified(
      memory_con,
      memory_id,
      connection_is_snapshot_store = TRUE
    )
    ledgr:::ledgr_snapshot_ensure_verified(
      memory_con,
      memory_id,
      connection_is_snapshot_store = TRUE
    )
  })
  testthat::expect_identical(counted_memory$count, 2L)

  empty_path <- tempfile(fileext = ".duckdb")
  empty_con <- ledgr_db_init(empty_path)
  on.exit(DBI::dbDisconnect(empty_con, shutdown = TRUE), add = TRUE)
  empty_id <- ledgr_snapshot_create(empty_con, "aborted-seal")
  testthat::expect_error(
    ledgr_snapshot_seal(empty_con, empty_id),
    class = "LEDGR_SNAPSHOT_EMPTY"
  )
  testthat::expect_false(
    ledgr_snapshot_info(empty_con, empty_id)$verified_in_process[[1L]]
  )

  failed_path <- tempfile(fileext = ".duckdb")
  failed_con <- ledgr_db_init(failed_path)
  on.exit(DBI::dbDisconnect(failed_con, shutdown = TRUE), add = TRUE)
  failed_id <- ledgr_snapshot_create(failed_con, "failed-commit")
  DBI::dbAppendTable(
    failed_con,
    "snapshot_instruments",
    data.frame(
      snapshot_id = failed_id,
      instrument_id = "AAA",
      symbol = "AAA",
      currency = "USD",
      asset_class = "equity",
      multiplier = 1,
      tick_size = 0.01,
      meta_json = "{}",
      stringsAsFactors = FALSE
    )
  )
  DBI::dbAppendTable(
    failed_con,
    "snapshot_bars",
    cbind(
      snapshot_id = failed_id,
      verification_test_bars(3L),
      stringsAsFactors = FALSE
    )
  )
  failed_hash <- ledgr:::ledgr_snapshot_hash(failed_con, failed_id)
  original_execute <- DBI::dbExecute
  testthat::expect_error(
    testthat::with_mocked_bindings(
      dbExecute = function(conn, statement, ...) {
        if (identical(statement, "COMMIT")) stop("injected commit failure")
        original_execute(conn, statement, ...)
      },
      ledgr_snapshot_seal(failed_con, failed_id),
      .package = "DBI"
    ),
    "injected commit failure",
    fixed = TRUE
  )
  testthat::expect_false(ledgr:::ledgr_snapshot_verified_contains(
    ledgr:::ledgr_store_key(failed_path), failed_id, failed_hash, 3L
  ))

  output <- capture.output(print(snapshot))
  testthat::expect_true(any(grepl("ledgr_snapshot", output)))
  summary_out <- capture.output(summary(snapshot))
  testthat::expect_true(any(grepl("Per-Instrument Summary", summary_out)))
})

testthat::test_that("failure removes every stale proof for a snapshot", {
  ledgr_test_claim("LCL-0251", block = "LTB-0253",
    rule = "contract-snapshot-identity-and-verification", kind = "negative")
  path <- ledgr_test_fixture_copy("n1_verification")
  snapshot <- ledgr_snapshot_open(path, "n1-verification", verify = TRUE)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  id <- snapshot$snapshot_id
  root <- ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  testthat::expect_true(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])

  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = ?",
    params = list(strrep("0", 64L), id)
  )
  DBI::dbExecute(
    con,
    "UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = ?",
    params = list(id)
  )
  condition <- testthat::expect_error(
    ledgr:::ledgr_snapshot_ensure_handle(snapshot),
    class = "LEDGR_SNAPSHOT_CORRUPTED"
  )
  ledgr_test_expect_refusal("snapshot-evidence", "ensure_changed_root", stop(condition))
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = ?",
    params = list(root, id)
  )
  condition <- testthat::expect_error(
    ledgr:::ledgr_snapshot_ensure_handle(snapshot),
    class = "LEDGR_SNAPSHOT_CORRUPTED"
  )
  ledgr_test_expect_refusal("snapshot-evidence", "ensure_changed_close", stop(condition))
  DBI::dbExecute(
    con,
    "UPDATE snapshot_bars SET close = close - 1 WHERE snapshot_id = ?",
    params = list(id)
  )
  ledgr_snapshot_validate(snapshot)

  DBI::dbExecute(
    con,
    "UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = ?",
    params = list(id)
  )
  condition <- testthat::expect_error(
    ledgr_snapshot_validate(snapshot),
    class = "ledgr_invalid_snapshot"
  )
  ledgr_test_expect_refusal("snapshot-evidence", "validate_changed_close", stop(condition))
  testthat::expect_false(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])
  testthat::expect_match(
    paste(capture.output(print(snapshot)), collapse = "\n"),
    "not verified in this process",
    fixed = TRUE
  )
  condition <- testthat::expect_error(
    ledgr:::ledgr_snapshot_ensure_handle(snapshot),
    class = "LEDGR_SNAPSHOT_CORRUPTED"
  )
  ledgr_test_expect_refusal("snapshot-evidence", "ensure_changed_close", stop(condition))

  DBI::dbExecute(
    con,
    "UPDATE snapshot_bars SET close = close - 1 WHERE snapshot_id = ?",
    params = list(id)
  )
  ledgr_snapshot_validate(snapshot)
  testthat::expect_true(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET status = 'FAILED' WHERE snapshot_id = ?",
    params = list(id)
  )
  condition <- testthat::expect_error(
    ledgr:::ledgr_snapshot_ensure_handle(snapshot),
    class = "LEDGR_SNAPSHOT_NOT_SEALED"
  )
  ledgr_test_expect_refusal("snapshot-evidence", "ensure_failed_status", stop(condition))
  testthat::expect_false(ledgr_snapshot_info(snapshot)$verified_in_process[[1L]])
  testthat::expect_match(
    paste(capture.output(print(snapshot)), collapse = "\n"),
    "not verified in this process",
    fixed = TRUE
  )

  DBI::dbExecute(con, "UPDATE snapshots SET status = 'SEALED' WHERE snapshot_id = ?", params = list(id))
  DBI::dbExecute(con, "UPDATE snapshot_bars SET ts_utc = ts_utc + INTERVAL 1 SECOND WHERE snapshot_id = ?", params = list(id))
  ledgr:::ledgr_snapshot_verified_reset()
  condition <- testthat::expect_error(ledgr_snapshot_open(path, id, verify = TRUE), class = "ledgr_invalid_snapshot")
  ledgr_test_expect_refusal("snapshot-evidence", "open_changed_time", stop(condition))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("serialized research objects start cold in a fresh worker", {
  ledgr_test_claim("LCL-0254", block = "LTB-0256",
    rule = "contract-snapshot-identity-and-verification", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  testthat::skip_on_covr()
  snapshot <- ledgr_snapshot_from_df(
    verification_test_bars(3L),
    db_path = tempfile(fileext = ".duckdb")
  )
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) ctx$flat(),
    cost_model = ledgr_cost_zero()
  )
  result <- ledgr_run(experiment, run_id = "serialized-verification")
  close(result)
  ledgr_snapshot_close(snapshot)
  object_path <- tempfile(fileext = ".rds")
  saveRDS(
    list(snapshot = snapshot, experiment = experiment, result = result),
    object_path
  )
  script <- tempfile(fileext = ".R")
  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  writeLines(c(
    ".libPaths(c(Sys.getenv('R_LIBS_USER'), .libPaths()))",
    paste0(".libPaths(", paste(deparse(.libPaths()), collapse = ""), "); library(ledgr)"),
    "objects <- readRDS(commandArgs(TRUE)[[2L]])",
    "cat(ledgr_snapshot_info(objects$snapshot)$verified_in_process[[1L]], '\\n')",
    "cat(ledgr_snapshot_info(objects$experiment$snapshot)$verified_in_process[[1L]], '\\n')",
    "ledgr:::ledgr_backtest_ensure_snapshot(objects$result)",
    "cat(ledgr_snapshot_info(objects$snapshot)$verified_in_process[[1L]], '\\n')",
    "close(objects$result)",
    "ledgr_snapshot_close(objects$snapshot)"
  ), script, useBytes = TRUE)
  output <- ledgr_test_system2(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(script), shQuote(root), shQuote(object_path)),
    stdout = TRUE,
    stderr = TRUE
  )
  testthat::expect_null(attr(output, "status"))
  truth <- trimws(output[output %in% c("FALSE ", "TRUE ", "FALSE", "TRUE")])
  testthat::expect_identical(truth, c("FALSE", "FALSE", "TRUE"))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("outer execution and reader calls verify once", {
  ledgr_test_claim("LCL-0252", block = "LTB-0254",
    rule = "contract-snapshot-identity-and-verification", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  facts <- ledgr_facts(ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = "AAA",
      effective_from = as.POSIXct("2020-01-01", tz = "UTC"),
      knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"),
      member = TRUE,
      source = "test",
      stringsAsFactors = FALSE
    ),
    universe_id = "research"
  ))
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("n1_verification"), "n1-verification", verify = TRUE)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$flat()
    target["AAA"] <- if (is.null(params$qty)) 0 else params$qty
    target
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    universe = "AAA",
    cost_model = ledgr_cost_zero()
  )

  ledgr:::ledgr_snapshot_verified_reset()
  run_count <- verification_count_hashes({
    bt <- ledgr_run(exp, run_id = "verification-run")
    on.exit(close(bt), add = TRUE)
  })
  testthat::expect_identical(run_count$count, 1L)

  ledgr:::ledgr_snapshot_verified_reset()
  sweep_count <- verification_count_hashes({
    sweep <- ledgr_sweep(
      exp,
      ledgr_grid_named(
        a = list(strategy = list(qty = 0)),
        b = list(strategy = list(qty = 1)),
        c = list(strategy = list(qty = 2))
      )
    )
    testthat::expect_equal(nrow(sweep), 3L)
  })
  testthat::expect_identical(sweep_count$count, 1L)

  fact_snapshot <- ledgr_snapshot_from_df(
    verification_test_bars(),
    facts = facts,
    db_path = tempfile(fileext = ".duckdb")
  )
  on.exit(ledgr_snapshot_close(fact_snapshot), add = TRUE)
  ledgr:::ledgr_snapshot_verified_reset()
  facts_count <- verification_count_hashes({
    history <- ledgr_facts_history(
      fact_snapshot,
      "membership",
      "research"
    )
    testthat::expect_identical(history$rows$instrument_id, "AAA")
  })
  testthat::expect_identical(facts_count$count, 1L)

  incomplete_snapshot <- availability_runtime_fixture(
    days = 4L,
    bar_days = c(1L, 2L, 4L)
  )
  on.exit(ledgr_snapshot_close(incomplete_snapshot), add = TRUE)
  incomplete_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    incomplete_snapshot,
    function(ctx, params) {
      target <- ctx$hold()
      target[["AAA"]] <- 1
      target
    },
    valuation_policy = ledgr_valuation_stale(0L, exhausted = "refuse"),
    cost_model = ledgr_cost_zero()
  )
  incomplete <- ledgr_run(incomplete_exp, run_id = "verification-incomplete")
  close(incomplete)
  testthat::expect_identical(
    ledgr_run_info(incomplete_snapshot, "verification-incomplete")$status,
    "INCOMPLETE"
  )
  ledgr:::ledgr_snapshot_verified_reset()
  incomplete_count <- verification_count_hashes({
    reopened <- ledgr_run_open(
      incomplete_snapshot,
      "verification-incomplete"
    )
    close(reopened)
  })
  testthat::expect_identical(incomplete_count$count, 1L)

  ledgr:::ledgr_snapshot_verified_reset()
  reconstruction_count <- verification_count_hashes({
    con <- ledgr_db_init(snapshot$db_path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    ledgr:::ledgr_rebuild_derived_state(
      con,
      "verification-run",
      initial_cash = 100000
    )
  })
  testthat::expect_identical(reconstruction_count$count, 1L)

  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold(
      "2020-01-01", "2020-01-04",
      "2020-01-05", "2020-01-07",
      fold_seq = 1L
    )),
    constructor = list(type_id = "explicit")
  )
  ledgr:::ledgr_snapshot_verified_reset()
  walk_count <- verification_count_hashes({
    wf <- suppressWarnings(ledgr_walk_forward(
      exp,
      grid = ledgr_grid_named(a = list(strategy = list(qty = 0)), b = list(strategy = list(qty = 1))),
      folds = folds,
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      opening_state_policy = "flat_test_state",
      seed = 1L
    ))
    on.exit(lapply(wf$test_runs, close), add = TRUE)
  })
  testthat::expect_identical(walk_count$count, 1L)

  split_snapshot_path <- tempfile(fileext = ".duckdb")
  split_run_path <- tempfile(fileext = ".duckdb")
  split_snapshot <- ledgr_snapshot_from_df(
    verification_test_bars(3L),
    db_path = split_snapshot_path
  )
  on.exit(ledgr_snapshot_close(split_snapshot), add = TRUE)
  split_root <- ledgr_snapshot_info(split_snapshot)$snapshot_hash[[1L]]
  ledgr:::ledgr_snapshot_verified_reset()
  split_result <- ledgr_test_run(
    snapshot = split_snapshot,
    strategy = function(ctx, params) ctx$flat(),
    universe = "AAA",
    start = "2020-01-01",
    end = "2020-01-03",
    initial_cash = 1000,
    db_path = split_run_path,
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(split_result), add = TRUE)
  snapshot_key <- ledgr:::ledgr_store_key(split_snapshot_path)
  run_key <- ledgr:::ledgr_store_key(split_run_path)
  testthat::expect_true(ledgr:::ledgr_snapshot_verified_contains(
    snapshot_key, split_snapshot$snapshot_id, split_root, 4L
  ))
  testthat::expect_false(ledgr:::ledgr_snapshot_verified_contains(
    run_key, split_snapshot$snapshot_id, split_root, 4L
  ))

  testthat::expect_output(print(split_result), "ledgr Backtest", fixed = TRUE)
  testthat::expect_no_error(summary(split_result))

  ledgr:::ledgr_snapshot_verified_reset()
  ledgr:::ledgr_backtest_ensure_snapshot(split_result)
  testthat::expect_true(ledgr:::ledgr_snapshot_verified_contains(
    snapshot_key, split_snapshot$snapshot_id, split_root, 4L
  ))
  testthat::expect_false(ledgr:::ledgr_snapshot_verified_contains(
    run_key, split_snapshot$snapshot_id, split_root, 4L
  ))

  local({
  bars <- expand.grid(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    instrument_id = c("AAA", "BBB"),
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  bars <- bars[order(bars$ts_utc, bars$instrument_id), , drop = FALSE]
  bars$open <- bars$high <- bars$low <- bars$close <- 10
  bars$volume <- 1000
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "diagnostic-validation-reuse")
  on.exit(close(bt), add = TRUE)

  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  original <- ledgr:::ledgr_diagnostic_decision_order_bad
  testthat::local_mocked_bindings(
    ledgr_diagnostic_decision_order_bad = function(...) {
      calls$n <- calls$n + 1L
      original(...)
    },
    .package = "ledgr"
  )
  first_ts <- bars$ts_utc[[1L]]
  opened_before <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened_before$close(), add = TRUE)
  memory_limit_before <- DBI::dbGetQuery(
    opened_before$con,
    "SELECT current_setting('memory_limit') AS value"
  )$value[[1L]]
  testthat::expect_no_error(ledgr_run_explain(bt, "AAA", first_ts))
  testthat::expect_identical(calls$n, 1L)
  testthat::expect_no_error(ledgr_run_explain(bt, "AAA"))
  testthat::expect_no_error(capture.output(print(bt)))
  testthat::expect_no_error(capture.output(summary(bt)))
  testthat::expect_no_error(ledgr_compute_metrics(bt))
  result_tables <- c(
    "equity", "returns", "fills", "trades", "ledger", "diagnostics",
    "availability"
  )
  for (what in result_tables) {
    testthat::expect_no_error(ledgr_results(bt, what))
    testthat::expect_no_error(tibble::as_tibble(bt, what = what))
  }
  testthat::expect_no_error(ledgr_run_completion(bt))
  testthat::expect_no_error(ledgr_valuation_summary(bt))
  testthat::expect_no_error(ledgr_corporate_action_summary(bt))
  testthat::expect_identical(calls$n, 1L)
  testthat::expect_identical(
    DBI::dbGetQuery(
      opened_before$con,
      "SELECT current_setting('memory_limit') AS value"
    )$value[[1L]],
    memory_limit_before
  )

  # Changing the persisted state token invalidates the handle cache. Coverage
  # remains the authority, so the first following public read refuses.
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_coverage SET logical_count = logical_count + 1",
      "WHERE run_id = ?"
    ),
    params = list(bt$run_id)
  )
  testthat::expect_error(
    ledgr_results(bt, "diagnostics"),
    "coverage is corrupt",
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_coverage SET logical_count = logical_count - 1",
      "WHERE run_id = ?"
    ),
    params = list(bt$run_id)
  )

  # The run/snapshot store stamp changes on a direct compact-row write, so the
  # already-opened handle cannot hide corruption behind its prior proof.
  row <- DBI::dbGetQuery(
    opened$con,
    paste(
      "SELECT decision_seq, target FROM run_diagnostic_implicit",
      "WHERE run_id = ? ORDER BY decision_seq LIMIT 1"
    ),
    params = list(bt$run_id)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr_results(bt, "diagnostics"),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  reopened <- ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  testthat::expect_no_error(ledgr_results(reopened, "diagnostics"))
  testthat::expect_identical(calls$n, 2L)
  testthat::expect_no_error(ledgr_results(reopened, "diagnostics"))
  testthat::expect_identical(calls$n, 2L)
  close(reopened)

  direct_before <- calls$n
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  testthat::expect_identical(calls$n, direct_before + 2L)

  release_tx <- ledgr:::ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_tx(), add = TRUE)
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  DBI::dbBegin(opened$con)
  testthat::expect_true(
    ledgr:::ledgr_diagnostic_explicit_transaction(opened$con)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbRollback(opened$con)
  release_tx()

  # A validation that succeeds only because an explicit transaction repairs
  # durable corruption must not publish a proof for the persisted state.  The
  # rollback exposes the corruption again and the next read must validate and
  # refuse it rather than reuse the transaction-local result.
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")
  release_publish <- ledgr:::ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_publish(), add = TRUE)
  DBI::dbBegin(opened$con)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  DBI::dbRollback(opened$con)
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  release_publish()
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")

  # A checkpoint can remove the WAL, so the durable main-file stamp itself
  # must invalidate the proof. A fresh handle then refuses the first read.
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")
  corrupted <- ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(corrupted), add = TRUE)
  testthat::expect_error(
    ledgr_results(corrupted, "diagnostics"),
    class = "ledgr_diagnostic_corrupt"
  )
  close(corrupted)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")
  })

  local({
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(
    ledgr_experiment(
      snapshot,
      function(ctx, params) ctx$hold(),
      universe = ledgr_universe_members("u"),
      valuation_policy = ledgr_valuation_stale(),
      opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "diagnostic-validation-availability"
  )
  on.exit(close(bt), add = TRUE)

  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  original <- ledgr:::ledgr_diagnostic_decision_order_bad
  testthat::local_mocked_bindings(
    ledgr_diagnostic_decision_order_bad = function(...) {
      calls$n <- calls$n + 1L
      original(...)
    },
    .package = "ledgr"
  )

  testthat::expect_no_error(ledgr_valuation_summary(bt))
  testthat::expect_identical(calls$n, 1L)
  for (i in seq_len(2L)) {
    testthat::expect_no_error(ledgr_run_completion(bt))
    testthat::expect_no_error(ledgr_corporate_action_summary(bt))
    testthat::expect_no_error(capture.output(print(bt)))
    testthat::expect_no_error(capture.output(summary(bt)))
    testthat::expect_no_error(ledgr_compute_metrics(bt))
    for (what in c(
      "equity", "returns", "fills", "trades", "ledger", "diagnostics",
      "availability"
    )) {
      testthat::expect_no_error(ledgr_results(bt, what))
      testthat::expect_no_error(tibble::as_tibble(bt, what = what))
    }
  }
  testthat::expect_identical(calls$n, 1L)

  # Each exported reader owns the validation scope explicitly.  This is
  # separate from the one-call assertion above: a nested reader may otherwise
  # make a missing outer scope look correct by warming the same handle proof.
  scope_calls <- new.env(parent = emptyenv())
  scope_calls$n <- 0L
  original_scope <- ledgr:::ledgr_backtest_diagnostic_validation_scope
  testthat::with_mocked_bindings(
    {
      testthat::expect_no_error(ledgr_valuation_summary(bt))
      testthat::expect_no_error(ledgr_run_completion(bt))
      testthat::expect_no_error(ledgr_corporate_action_summary(bt))
      for (what in c(
        "equity", "returns", "fills", "trades", "ledger", "diagnostics",
        "availability"
      )) {
        testthat::expect_no_error(ledgr_results(bt, what))
        testthat::expect_no_error(tibble::as_tibble(bt, what = what))
      }
    },
    ledgr_backtest_diagnostic_validation_scope = function(bt) {
      scope_calls$n <- scope_calls$n + 1L
      original_scope(bt)
    },
    .package = "ledgr"
  )
  # Three standalone readers, plus an outer and inner scope for each
  # ledgr_results() call, plus one direct as_tibble() scope for each table.
  testthat::expect_identical(scope_calls$n, 24L)
  })
})

testthat::test_that("snapshot hash timestamp encoding fails closed on invalid input", {
  ledgr_test_claim("LCL-1433", block = "LTB-1423",
    rule = "contract-snapshot-identity-and-verification", kind = "reference")
  encoded <- ledgr:::ledgr_snapshot_hash_encode_time(
    as.POSIXct("2020-01-01", tz = "UTC")
  )
  testthat::expect_type(encoded, "raw")
  testthat::expect_identical(length(encoded), 9L)
  testthat::expect_error(
    ledgr:::ledgr_snapshot_hash_encode_time("2020-01-01T00:00:00Z"),
    class = "ledgr_snapshot_hash_invalid_timestamp"
  )

  axis <- as.POSIXct(
    c("2020-01-01 00:00:00", "2020-01-02 00:00:00"),
    tz = "UTC"
  )
  testthat::expect_identical(
    ledgr:::ledgr_snapshot_hash_encode_time(axis),
    c(
      as.raw(c(1L, 1L)),
      unlist(lapply(as.integer(axis), function(value) {
        c(writeBin(value, raw(), size = 4L, endian = "little"), raw(4L))
      }), use.names = FALSE)
    )
  )
})

testthat::test_that("successful seal flips status and stores hash + sealed_at_utc", {
  ledgr_test_claim("LCL-1437", block = "LTB-1427",
    rule = "contract-snapshot-identity-and-verification", kind = "invariant")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  snapshot_id <- "snapshot_20250101_000000_abcd"
  make_snapshot_with_data_seal(con, snapshot_id)

  expected_hash <- ledgr:::ledgr_snapshot_hash(con, snapshot_id, chunk_size = 1)
  got_hash <- ledgr_snapshot_seal(con, snapshot_id)

  testthat::expect_equal(got_hash, expected_hash)

  row <- DBI::dbGetQuery(
    con,
    "SELECT status, sealed_at_utc, snapshot_hash, error_msg FROM snapshots WHERE snapshot_id = ?",
    params = list(snapshot_id)
  )
  testthat::expect_equal(row$status[[1]], "SEALED")
  testthat::expect_false(is.na(row$sealed_at_utc[[1]]))
  testthat::expect_equal(row$snapshot_hash[[1]], expected_hash)
  testthat::expect_true(is.na(row$error_msg[[1]]))

  testthat::expect_equal(ledgr_snapshot_seal(con, snapshot_id), got_hash)
  testthat::expect_equal(DBI::dbGetQuery(con,
    "SELECT snapshot_hash FROM snapshots WHERE snapshot_id = ?", params = list(snapshot_id))$snapshot_hash[[1L]], got_hash)
})

testthat::test_that("hashing error during seal marks snapshot FAILED with no partial seal", {
  ledgr_test_claim("LCL-1438", block = "LTB-1428",
    rule = "contract-snapshot-identity-and-verification", kind = "reference")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  snapshot_id <- "snapshot_20250101_000000_abcd"
  make_snapshot_with_data_seal(con, snapshot_id)

  ns <- asNamespace("ledgr")
  original <- get("ledgr_snapshot_hash", envir = ns, inherits = FALSE)
  unlockBinding("ledgr_snapshot_hash", ns)
  assign(
    "ledgr_snapshot_hash",
    function(...) rlang::abort("forced hash failure", class = "ledgr_test_forced_error"),
    envir = ns
  )
  lockBinding("ledgr_snapshot_hash", ns)
  on.exit(
    {
      unlockBinding("ledgr_snapshot_hash", ns)
      assign("ledgr_snapshot_hash", original, envir = ns)
      lockBinding("ledgr_snapshot_hash", ns)
    },
    add = TRUE
  )

  testthat::expect_error(ledgr_snapshot_seal(con, snapshot_id), class = "LEDGR_SNAPSHOT_SEAL_FAILED")

  row <- DBI::dbGetQuery(
    con,
    "SELECT status, sealed_at_utc, snapshot_hash, error_msg FROM snapshots WHERE snapshot_id = ?",
    params = list(snapshot_id)
  )
  testthat::expect_equal(row$status[[1]], "FAILED")
  testthat::expect_true(is.na(row$sealed_at_utc[[1]]))
  testthat::expect_true(is.na(row$snapshot_hash[[1]]))
  testthat::expect_true(is.character(row$error_msg[[1]]) && nzchar(row$error_msg[[1]]))
})
