# contracts.md#contract-availability-activation-and-calendar
# contracts.md#contract-availability-disclosure
# contracts.md#contract-availability-fact-inspection
# contracts.md#contract-availability-units-and-universe
# contracts.md#contract-availability-valuation
# contracts.md#contract-snapshot-point-in-time-facts
#
# Reference: literal values, recorded fixtures and independent arithmetic.
# Negative: literal refusal witnesses and pin-recorded class/message pairs
# in fixtures/snapshot-validation/ and fixtures/snapshot-evidence/.
#
# Not tested here: stored content verification (test-snapshot-identity.R);
# off-session evidence (test-snapshot-off-session-bars.R);
# fold postings (test-fold-corporate-actions.R).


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

pit_consistency_ca <- function(subtype, parent, entitlement, effective) {
  ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = paste0(parent, "-", subtype), subtype = subtype, parent_instrument_id = parent,
    entitlement_time = entitlement, effective_time = effective, knowledge_time = entitlement - 86400 * 3,
    payment_time = effective, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE,
    recipient_instrument_id = NA_character_, recipient_identity_validated = FALSE,
    recipient_quantity_per_parent_unit = NA_real_, recipient_quantity_validated = FALSE,
    source = "t", stringsAsFactors = FALSE
  ))
}

ws45_sessions <- function(dates = as.Date("2021-01-04") + 0:4) {
  ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = "09:30:00",
      session_close = "16:00:00",
      knowledge_time = as.POSIXct("2020-12-31", tz = "UTC"),
      stringsAsFactors = FALSE
    ),
    venue_id = "XNYS",
    timezone = "America/New_York"
  )
}

ws45_utc <- function(x) as.POSIXct(x, tz = "UTC")

ws45_action <- function(...) {
  base <- data.frame(
    fact_id = "ca-1",
    subtype = "ordinary_cash_dividend",
    parent_instrument_id = "AAA",
    complete = TRUE,
    provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 1,
    gross_cash_validated = TRUE,
    source = "ws45",
    stringsAsFactors = FALSE
  )
  extra <- list(...)
  for (name in names(extra)) base[[name]] <- extra[[name]]
  base
}

ws45_action_row <- function(bundle) {
  ledgr:::ledgr_facts_family(bundle, "equity_corporate_actions")[[1L]]$rows
}

ws45_ancestry_oracle <- function(rows) {
  parent <- match(rows$supersedes_fact_id, rows$fact_id)
  n <- nrow(rows)
  out <- matrix(FALSE, n, n)
  for (d in seq_len(n)) {
    a <- parent[[d]]
    steps <- 0L
    while (!is.na(a) && steps <= n) {
      out[a, d] <- TRUE
      a <- parent[[a]]
      steps <- steps + 1L
    }
  }
  out
}

ws45_random_forest <- function(acyclic = TRUE) {
  at <- function(day) ws45_utc("2020-01-01") + day * 86400
  n <- sample.int(12L, 1L)
  ids <- sprintf("f%02d", seq_len(n))
  parent <- rep(NA_character_, n)
  for (i in seq_len(n)) {
    if (i > 1L && stats::runif(1) < 0.55) parent[[i]] <- ids[[sample.int(i - 1L, 1L)]]
  }
  if (!acyclic) {
    # A closed chain f01 <- f02 <- ... <- f0k <- f01 among the rows.
    k <- max(2L, sample.int(n, 1L))
    if (n < k) {
      n <- k
      ids <- sprintf("f%02d", seq_len(n))
      parent <- c(parent, rep(NA_character_, k - length(parent)))
    }
    parent[seq_len(k)] <- ids[c(k, seq_len(k - 1L))]
  }
  from <- sample(0:9, n, replace = TRUE)
  to <- at(from + sample(1:5, n, replace = TRUE))
  to[stats::runif(n) < 0.2] <- ws45_utc(NA)
  rows <- data.frame(
    fact_id = ids,
    instrument_id = sample(c("AAA", "BBB"), n, replace = TRUE, prob = c(0.8, 0.2)),
    source = sample(c("venue", "vendor"), n, replace = TRUE, prob = c(0.85, 0.15)),
    precedence = sample(1:2, n, replace = TRUE, prob = c(0.85, 0.15)),
    status = sample(c("active", "halted", "quotation_only"), n, replace = TRUE),
    effective_from = at(from),
    effective_to = to,
    knowledge_time = at(from),
    supersedes_fact_id = parent,
    stringsAsFactors = FALSE
  )
  rows[sample.int(n), , drop = FALSE]
}

ws45_unentitled_fixture <- function(subtype, effective, known = NA_integer_) {
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) ws45_utc(paste(d, "21:00:00"))
  k <- seq_along(days)
  bars <- rbind(
    data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k),
    data.frame(instrument_id = "BBB", ts_utc = utc(days), close = 20 + k)
  )
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(
    session_date = calendar, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)
  )
  membership <- data.frame(
    effective_from = utc(days[[1]] - 1), knowledge_time = utc(days[[1]] - 1), source = "t"
  )
  membership$members <- I(list(c("AAA", "BBB")))
  action <- data.frame(
    fact_id = "ca-unentitled", subtype = subtype, parent_instrument_id = "BBB",
    effective_time = utc(days[[effective]]),
    knowledge_time = if (is.na(known)) ws45_utc(NA) else utc(days[[known]]) - 6.5 * 3600,
    complete = TRUE, provenance_tier = "snapshot_bound",
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
    source = "ws45", stringsAsFactors = FALSE
  )
  snapshot <- ledgr_snapshot_from_df(
    bars, data.frame(instrument_id = c("AAA", "BBB")),
    db_path = tempfile(fileext = ".duckdb"),
    facts = ledgr_facts(
      ledgr_facts_equity_corporate_actions(action),
      ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
      ledgr_facts_membership_snapshots(
        membership,
        universe_id = "u", complete = TRUE, knowledge = "assume_effective"
      )
    ),
    price_basis = "split_adjusted"
  )
  exp <- ledgr_experiment(
    snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 1), cost_basis = c(AAA = 10, BBB = 21)),
    corporate_action_policy = ledgr_corporate_actions_research()
  )
  folds <- ledgr:::ledgr_fold_list(
    list(
      ledgr_fold(days[[1L]], days[[2L]], days[[3L]], days[[5L]], fold_seq = 1L),
      ledgr_fold(days[[1L]], days[[5L]], days[[6L]], days[[8L]], fold_seq = 2L)
    ),
    constructor = list(type_id = "explicit")
  )
  list(snapshot = snapshot, exp = exp, days = days, folds = folds)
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

availability_test_facts <- function() {
  ledgr_facts(
    ledgr_facts_sessions(
      availability_test_sessions(),
      venue_id = "XNYS",
      timezone = "America/New_York"
    )
  )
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

pit_families <- function(inputs) {
  out <- list(
    do.call(
      ledgr_facts_sessions,
      c(list(df = inputs$sessions), pit_constructor_args(inputs, "sessions"))
    ),
    do.call(
      ledgr_facts_membership_snapshots,
      c(
        list(df = inputs$membership),
        pit_constructor_args(inputs, "membership")
      )
    ),
    do.call(
      ledgr_facts_lifetime,
      c(list(df = inputs$lifetime), pit_constructor_args(inputs, "lifetime"))
    ),
    do.call(
      ledgr_facts_trading_status,
      c(
        list(df = inputs$trading_status),
        pit_constructor_args(inputs, "trading_status")
      )
    )
  )
  if (isTRUE(inputs$recipe$constructors$corporate_actions$enabled)) {
    out[[length(out) + 1L]] <- ledgr_facts_equity_corporate_actions(
      inputs$corporate_actions
    )
  }
  out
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

pit_constructor_args <- function(inputs, family) {
  args <- inputs$recipe$constructors[[family]]
  args[names(args) != "enabled"]
}

testthat::test_that("corporate-action facts validate each sealed field", {
  ledgr_test_claim("LCL-1410", block = "LTB-0027",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  rows <- equity_corporate_action_rows()
  family <- ledgr_facts_equity_corporate_actions(rows)

  testthat::expect_s3_class(family, "ledgr_facts_equity_corporate_actions")
  testthat::expect_identical(family$family, "equity_corporate_actions")
  testthat::expect_identical(family$scope_id, "equity")
  testthat::expect_true(is.na(family$rows$payment_time[[1L]]))
  testthat::expect_identical(
    family$rows$recipient_instrument_id[[2L]],
    "CHILD"
  )
  testthat::expect_true(is.na(
    family$rows$recipient_quantity_per_parent_unit[[2L]]
  ))

  unvalidated <- rows
  unvalidated$gross_cash_validated[[1L]] <- FALSE
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(unvalidated),
    class = "ledgr_fact_unvalidated_term"
  )
  unvalidated <- rows
  unvalidated$recipient_identity_validated[[2L]] <- FALSE
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(unvalidated),
    class = "ledgr_fact_unvalidated_term"
  )
  unvalidated <- rows
  unvalidated$recipient_quantity_per_parent_unit[[2L]] <- 0.5
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(unvalidated),
    class = "ledgr_fact_unvalidated_term"
  )

  invalid_state <- rows
  invalid_state$refusal_reason[[2L]] <- NA
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_state),
    class = "ledgr_fact_invalid_completeness"
  )
  invalid_state <- rows
  invalid_state$refusal_reason[[1L]] <- "not_actually_complete"
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_state),
    class = "ledgr_fact_invalid_completeness"
  )

  invalid_tier <- rows
  invalid_tier$upstream_build_id[[1L]] <- "unexpected_build"
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_tier),
    class = "ledgr_fact_invalid_provenance_tier"
  )
  invalid_tier <- rows
  invalid_tier$bar_vintage_id[[2L]] <- NA
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_tier),
    class = "ledgr_fact_invalid_provenance_tier"
  )
  invalid_tier <- rows
  invalid_tier$upstream_build_id[[2L]] <- NA
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_tier),
    class = "ledgr_fact_invalid_provenance_tier"
  )
  invalid_tier <- rows
  invalid_tier$upstream_build_id[[2L]] <- NA
  invalid_tier$bar_vintage_id[[2L]] <- NA
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_tier),
    class = "ledgr_fact_invalid_provenance_tier"
  )

  invalid_clock <- rows
  invalid_clock$payment_time[[1L]] <- as.POSIXct(
    "2020-01-01 16:00:00",
    tz = "UTC"
  )
  testthat::expect_error(
    ledgr_facts_equity_corporate_actions(invalid_clock),
    class = "ledgr_fact_invalid_clock_order"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("experiment construction enforces the declared price basis", {
  ledgr_test_claim("LCL-0025", block = "LTB-0031",
    rule = "contract-availability-units-and-universe", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- equity_corporate_action_bars()
  facts <- ledgr_facts(
    ledgr_facts_equity_corporate_actions(equity_corporate_action_rows())
  )
  snapshots <- list(
    undeclared = ledgr_snapshot_from_df(bars),
    split = ledgr_snapshot_from_df(bars, price_basis = "split_adjusted"),
    distribution_without_facts = ledgr_snapshot_from_df(
      bars,
      price_basis = "distribution_adjusted"
    ),
    distribution_with_facts = ledgr_snapshot_from_df(
      bars,
      facts = facts,
      price_basis = "distribution_adjusted"
    )
  )
  withr::defer(lapply(snapshots, ledgr_snapshot_close))

  strategy <- function(ctx, params) ctx$flat()
  make_experiment <- function(snapshot) {
    ledgr_experiment(opening = ledgr_opening(cash = 100000),
      snapshot = snapshot,
      strategy = strategy,
      cost_model = ledgr_cost_zero()
    )
  }

  undeclared <- make_experiment(snapshots$undeclared)
  split <- make_experiment(snapshots$split)
  testthat::expect_null(undeclared$data_identity$price_basis)
  testthat::expect_identical(split$data_identity$price_basis, "split_adjusted")
  testthat::expect_null(snapshots$undeclared$metadata$price_basis)
  testthat::expect_identical(
    snapshots$split$metadata$price_basis,
    "split_adjusted"
  )
  make_config <- function(experiment) {
    ledgr:::ledgr_config(
      snapshot = experiment$snapshot,
      universe = experiment$universe,
      strategy = experiment$strategy,
      backtest = ledgr:::ledgr_backtest_config(
        start = experiment$snapshot$metadata$start_date,
        end = experiment$snapshot$metadata$end_date,
        initial_cash = experiment$opening$cash
      ),
      cost_model_hash = experiment$cost_model_hash,
      cost_plan_json = experiment$cost_plan_json
    )
  }
  undeclared_config <- make_config(undeclared)
  split_config <- make_config(split)
  testthat::expect_null(undeclared_config$data$price_basis)
  testthat::expect_identical(
    split_config$data$price_basis,
    "split_adjusted"
  )
  testthat::expect_false(identical(
    ledgr:::config_hash(undeclared_config),
    ledgr:::config_hash(split_config)
  ))

  for (name in c("distribution_without_facts", "distribution_with_facts")) {
    testthat::expect_error(
      make_experiment(snapshots[[name]]),
      class = "ledgr_distribution_adjusted_bars_unsupported",
      info = paste("distribution-adjusted execution must refuse", name)
    )
  }

  testthat::expect_error(
    ledgr_snapshot_from_df(bars, price_basis = "total_return"),
    class = "ledgr_invalid_price_basis"
  )

  local({
  hold <- function(ctx, params) ctx$hold()
  experiment <- function(snapshot) {
    ledgr_experiment(snapshot, hold,
      universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(2),
      cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
    )
  }
  undeclared <- scale_test_events_snapshot(price_basis = NULL)
  on.exit(ledgr_snapshot_close(undeclared), add = TRUE)
  exp <- experiment(undeclared)
  # Identity keeps the basis undeclared; disclosure shows the assumed model.
  testthat::expect_null(exp$data_identity$price_basis)
  plan <- ledgr_experiment_plan(exp)
  testthat::expect_identical(plan$price_basis, "split_adjusted")
  testthat::expect_true(plan$price_basis_default)
  assumed <- "split_adjusted (assumed default; the snapshot declares none)"
  testthat::expect_true(paste0("Price basis:  ", assumed) %in% utils::capture.output(print(plan)))
  testthat::expect_true(paste0("Price basis: ", assumed) %in% utils::capture.output(print(exp)))
  bt <- ledgr_run(exp, run_id = "assumed_basis")
  on.exit(close(bt), add = TRUE)
  testthat::expect_null(bt$config$data$price_basis)
  summary_ca <- ledgr_corporate_action_summary(bt)
  testthat::expect_identical(summary_ca$price_basis, "split_adjusted")
  testthat::expect_true(summary_ca$price_basis_default)
  testthat::expect_true(paste0("Price basis: ", assumed) %in% utils::capture.output(print(bt)))

  declared <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(declared), add = TRUE)
  exp_declared <- experiment(declared)
  testthat::expect_identical(exp_declared$data_identity$price_basis, "split_adjusted")
  plan_declared <- ledgr_experiment_plan(exp_declared)
  testthat::expect_false(plan_declared$price_basis_default)
  testthat::expect_true("Price basis:  split_adjusted (declared)" %in% utils::capture.output(print(plan_declared)))
  bt_declared <- ledgr_run(exp_declared, run_id = "declared_basis_label")
  on.exit(close(bt_declared), add = TRUE)
  testthat::expect_identical(bt_declared$config$data$price_basis, "split_adjusted")
  testthat::expect_false(ledgr_corporate_action_summary(bt_declared)$price_basis_default)
  printed <- utils::capture.output(print(bt_declared))
  testthat::expect_true("Price basis: split_adjusted (declared)" %in% printed)
  testthat::expect_false(any(grepl("assumed default", printed, fixed = TRUE)))
  })

  local({
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  hold <- function(ctx, params) ctx$hold()
  experiment <- function(snapshot, ...) {
    ledgr_experiment(snapshot, hold, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000), ...)
  }
  dense <- ledgr_snapshot_from_df(
    data.frame(instrument_id = "AAA", ts_utc = at(days[1:3]), open = 10, high = 10, low = 10, close = 10, volume = 1),
    db_path = tempfile(fileext = ".duckdb")
  )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_exp <- experiment(dense, universe = "AAA")
  testthat::expect_identical(ledgr_experiment_plan(dense_exp)$price_basis, "undeclared")
  close(ledgr_run(dense_exp, run_id = "dense_undeclared"))
  testthat::expect_identical(ledgr_run_info(dense, "dense_undeclared")$status, "DONE")
  })
})

testthat::test_that("Fact preparation preserves the frozen family bytes, identities and bundle hashes", {
  ledgr_test_claim("LCL-1411", block = "LTB-0042",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  matrix <- ws14_fact_matrix()
  expected_hashes <- c(
    membership =
      "89b0466aa60184e5feae775b3752438521f7db098ffd8bb219322bd5f804d635",
    trading_status =
      "0e8e2289cb9a7c46a03fbde663fea733b693bed4a231f2b5a0da6d408b6ba807",
    lifetime =
      "80c9e88012b2e33da6e8d90a1fa822d90b9f9be634c93ecc60155ac679cd1f57",
    equity_corporate_actions =
      "4e71cd7200024a15cd8b16d634579ea6a86b24ad34765e2c9912c39cbc2661ce",
    sessions =
      "8291dc7b34d38098cb8b812245b83148080d4a4a6d51af3e940f6f63c6c09b90"
  )
  actual_hashes <- vapply(
    matrix$families,
    `[[`,
    character(1),
    "fact_hash"
  )
  expect_identical(actual_hashes, expected_hashes)
  expect_identical(
    matrix$facts$bundle_hash,
    "6e72cbbb01e0dbcf44c1d48c92650781bf5bfdc063dca86bb6024777e51147b4"
  )
  expect_identical(
    matrix$families$membership$rows$fact_id,
    c(
      "fact_34276deeffd7053b87c31fb57cd253c0",
      "fact_14aa5dcbeb1d5a7638a430d256f530de",
      "fact_be9d663ab150fcce72cfe3f21874c357",
      "fact_cebba8309beaef431572d9568328ce83"
    )
  )

  manifest <- ws10_read_oracle_manifest()
  shapes <- ws10_fact_shapes()
  bundle <- ws10_fact_bundle()

  testthat::expect_identical(nrow(manifest), 20L)
  testthat::expect_setequal(
    unique(manifest$shape[manifest$record_type == "family"]),
    names(shapes)
  )
  for (shape in names(shapes)) {
    family <- shapes[[shape]]
    actual <- list(
      rows = ledgr:::ledgr_fact_frame_payload_json(family$rows),
      headers = ledgr:::ledgr_fact_frame_payload_json(family$headers),
      family = ledgr:::ledgr_fact_family_payload_json(
        family$family,
        family$scope_id,
        family$rows,
        family$headers,
        family$metadata
      )
    )
    for (kind in names(actual)) {
      record <- manifest[
        manifest$artifact_id == paste(shape, kind, sep = ":"),
        ,
        drop = FALSE
      ]
      expected <- ws10_read_oracle_bytes(record$file[[1L]])
      testthat::expect_identical(actual[[kind]], expected, info = record$artifact_id)
      testthat::expect_identical(
        length(charToRaw(enc2utf8(actual[[kind]]))),
        record$byte_length[[1L]],
        info = record$artifact_id
      )
      testthat::expect_identical(
        digest::digest(
          charToRaw(enc2utf8(actual[[kind]])),
          algo = "sha256",
          serialize = FALSE
        ),
        record$sha256[[1L]],
        info = record$artifact_id
      )
      if (identical(kind, "family")) {
        testthat::expect_identical(
          family$fact_hash,
          record$identity_hash[[1L]],
          info = record$artifact_id
        )
      }
    }
  }

  bundle_record <- manifest[manifest$record_type == "bundle", , drop = FALSE]
  bundle_payload <- as.character(ledgr:::canonical_json(list(
    schema = "ledgr_facts_v1",
    family_hashes = vapply(
      bundle$families,
      `[[`,
      character(1),
      "fact_hash"
    )
  )))
  testthat::expect_identical(
    bundle_payload,
    ws10_read_oracle_bytes(bundle_record$file[[1L]])
  )
  testthat::expect_identical(
    bundle$bundle_hash,
    bundle_record$identity_hash[[1L]]
  )
  testthat::expect_true(all(nzchar(manifest$public_boundary)))
  testthat::expect_true(all(nzchar(manifest$oracle_independence)))

  interval_family <- shapes$membership_intervals
  testthat::expect_identical(nrow(interval_family$headers), 0L)
  testthat::expect_true(anyNA(interval_family$rows$effective_to))
  testthat::expect_identical(
    length(unique(interval_family$rows$effective_from)),
    1L
  )
  testthat::expect_true(anyNA(shapes$lifetime$rows$effective_to))
  testthat::expect_true(anyNA(
    shapes$equity_corporate_actions$rows$payment_time
  ))
})

testthat::test_that("fact deduplication retains exact outcomes", {
  ledgr_test_claim("LCL-1412", block = "LTB-0043",
    rule = "contract-snapshot-point-in-time-facts", kind = "negative")
  matrix <- ws14_fact_matrix()
  identity_families <- matrix$families[c(
    "membership",
    "trading_status",
    "lifetime",
    "equity_corporate_actions"
  )]
  for (family in identity_families) {
    rows <- family$rows
    compatible <- rbind(rows, rows[1L, , drop = FALSE])
    expect_identical(
      ledgr:::ledgr_fact_deduplicate(compatible, family$family),
      rows
    )

    conflicting <- rbind(rows, rows[1L, , drop = FALSE])
    conflicting$source[[nrow(conflicting)]] <- "conflicting_source"
    condition <- tryCatch(
      ledgr:::ledgr_fact_deduplicate(conflicting, family$family),
      error = identity
    )
    expect_s3_class(condition, "ledgr_fact_identity_conflict")
    expect_identical(
      condition$message,
      paste0(
        family$family,
        " contains incompatible payloads for the same canonical fact identity."
      )
    )
    expect_identical(condition$fact_ids, rows$fact_id[[1L]])
  }
})

testthat::test_that("constructors retain validation precedence", {
  ledgr_test_claim("LCL-1413", block = "LTB-0044",
    rule = "contract-snapshot-point-in-time-facts", kind = "negative")
  stamp <- ws14_utc("2020-01-02 16:00:00")
  invalid_interval <- function() {
    data.frame(
      fact_id = c("shared", "shared"),
      instrument_id = "AAA",
      effective_from = stamp,
      effective_to = stamp,
      member = c(TRUE, FALSE),
      status = c("active", "halted"),
      assertion = c("known_active", "known_inactive"),
      source = "matrix",
      stringsAsFactors = FALSE
    )
  }
  cases <- list(
    membership = list(
      call = function() {
        ledgr_facts_membership_intervals(
          invalid_interval(),
          universe_id = "matrix"
        )
      },
      class = "ledgr_fact_invalid_interval",
      message = paste0(
        "membership intervals effective intervals must be half-open with ",
        "`effective_to > effective_from`."
      )
    ),
    trading_status = list(
      call = function() ledgr_facts_trading_status(invalid_interval()),
      class = "ledgr_fact_invalid_interval",
      message = paste0(
        "trading status effective intervals must be half-open with ",
        "`effective_to > effective_from`."
      )
    ),
    lifetime = list(
      call = function() ledgr_facts_lifetime(invalid_interval()),
      class = "ledgr_fact_invalid_interval",
      message = paste0(
        "lifetime effective intervals must be half-open with ",
        "`effective_to > effective_from`."
      )
    ),
    equity_corporate_actions = list(
      call = function() {
        ledgr_facts_equity_corporate_actions(data.frame(
          fact_id = c("shared", "shared"),
          subtype = "ordinary_cash_dividend",
          parent_instrument_id = "AAA",
          entitlement_time = stamp,
          effective_time = stamp,
          knowledge_time = stamp,
          complete = TRUE,
          provenance_tier = "snapshot_bound",
          gross_cash_per_parent_unit = c(1, 2),
          gross_cash_validated = FALSE,
          recipient_identity_validated = FALSE,
          recipient_quantity_validated = FALSE,
          stringsAsFactors = FALSE
        ))
      },
      class = "ledgr_fact_identity_conflict",
      message = paste0(
        "Equity corporate-action `fact_id` values must be non-empty and ",
        "unique."
      )
    ),
    sessions = list(
      call = function() {
        ledgr_facts_sessions(
          data.frame(
            session_date = as.Date(c("2020-01-01", "2020-01-01")),
            status = c("invalid", "closed"),
            session_open = c("09:30:00", NA_character_),
            session_close = c("16:00:00", NA_character_),
            stringsAsFactors = FALSE
          ),
          venue_id = "MATRIX"
        )
      },
      class = "ledgr_session_invalid",
      message = "Session calendar contains duplicate `session_date` values."
    )
  )
  for (case in cases) {
    condition <- tryCatch(case$call(), error = identity)
    expect_s3_class(condition, case$class)
    expect_identical(condition$message, case$message)
  }
})

testthat::test_that("constructed fact corruption fails at the exact boundary", {
  ledgr_test_claim("LCL-0150", block = "LTB-0150",
    rule = "contract-snapshot-point-in-time-facts", kind = "negative")
  base <- ws10_fact_bundle()
  family_index <- function(family_name, scope_id = NULL) {
    matches <- vapply(base$families, function(family) {
      identical(family$family, family_name) &&
        (is.null(scope_id) || identical(family$scope_id, scope_id))
    }, logical(1))
    which(matches)[[1L]]
  }
  expect_corruption <- function(family_name, field, value, scope_id = NULL) {
    mutated <- base
    index <- family_index(family_name, scope_id)
    mutated$families[[index]]$rows[[field]][[1L]] <- value
    condition <- tryCatch(ledgr:::ledgr_facts_assert(mutated), error = identity)
    testthat::expect_s3_class(condition, "ledgr_invalid_facts")
    testthat::expect_identical(
      condition$message,
      "`facts` must be an untampered ledgr_facts object."
    )
  }

  membership <- base$families[[family_index("membership", "matrix")]]
  status <- base$families[[family_index("trading_status")]]
  lifetime <- base$families[[family_index("lifetime")]]
  actions <- base$families[[family_index("equity_corporate_actions")]]
  sessions <- base$families[[family_index("sessions")]]
  expect_corruption(
    "membership",
    "effective_from",
    membership$rows$effective_from[[1L]] + 1,
    "matrix"
  )
  expect_corruption("membership", "member", FALSE, "matrix")
  expect_corruption(
    "trading_status",
    "effective_from",
    status$rows$effective_from[[1L]] + 1
  )
  expect_corruption(
    "lifetime",
    "knowledge_time",
    lifetime$rows$knowledge_time[[1L]] + 1
  )
  expect_corruption(
    "equity_corporate_actions",
    "entitlement_time",
    actions$rows$entitlement_time[[1L]] + 1
  )
  expect_corruption(
    "sessions",
    "knowledge_time",
    sessions$rows$knowledge_time[[1L]] + 1
  )

  fractional <- ws14_utc("2020-01-01 16:00:00") + 0.5
  condition <- tryCatch(
    ledgr_facts_membership_intervals(
      data.frame(
        instrument_id = "AAA",
        effective_from = fractional,
        member = TRUE,
        stringsAsFactors = FALSE
      ),
      universe_id = "fractional",
      knowledge = "assume_effective"
    ),
    error = identity
  )
  testthat::expect_s3_class(condition, "LEDGR_SUBSECOND_TIMESTAMP")
  testthat::expect_s3_class(condition, "ledgr_fact_invalid_time")
  testthat::expect_match(
    condition$message,
    "whole-second UTC timestamps",
    fixed = TRUE
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Correction lineage matches the ancestry oracle and is constructed once per corrected family", {
  ledgr_test_claim("LCL-0341", block = "LTB-0351",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  withr::local_seed(20261021)
  for (i in seq_len(300L)) {
    rows <- ws45_random_forest()
    lineage <- ledgr:::ledgr_status_lineage(rows)
    n <- nrow(rows)
    pairs <- expand.grid(a = seq_len(n), d = seq_len(n))
    observed <- matrix(
      ledgr:::ledgr_status_is_ancestor(lineage, pairs$a, pairs$d),
      n,
      n
    )
    testthat::expect_identical(observed, ws45_ancestry_oracle(rows), info = i)
    testthat::expect_setequal(lineage$entry, seq_len(n))
  }
  for (i in seq_len(20L)) {
    testthat::expect_error(
      ledgr:::ledgr_status_lineage(ws45_random_forest(acyclic = FALSE)),
      class = "ledgr_fact_invalid_supersession"
    )
  }

  plain <- data.frame(
    fact_id = c("a", "b", "c"),
    supersedes_fact_id = NA_character_,
    stringsAsFactors = FALSE
  )
  trivial <- ledgr:::ledgr_status_lineage(plain)
  testthat::expect_identical(trivial$entry, 1:3)
  testthat::expect_identical(trivial$exit, 1:3)

  at <- function(day) ws45_utc("2021-01-01") + day * 86400
  status <- data.frame(
    instrument_id = "AAA",
    effective_from = at(c(1, 1, 1, 5)),
    effective_to = at(c(4, 4, 4, 8)),
    knowledge_time = at(c(1, 2, 3, 5)),
    status = c("halted", "active", "quotation_only", "active"),
    source = "venue",
    fact_id = c("a", "b", "c", "d"),
    supersedes_fact_id = c(NA, "a", "b", NA),
    stringsAsFactors = FALSE
  )
  calls <- 0L
  lineage_fn <- ledgr:::ledgr_status_lineage
  testthat::local_mocked_bindings(
    ledgr_status_lineage = function(rows) {
      calls <<- calls + 1L
      lineage_fn(rows)
    },
    .package = "ledgr"
  )
  ledgr_facts_trading_status(status)
  testthat::expect_identical(calls, 1L)
  calls <- 0L
  ledgr_facts_trading_status(status[c(1L, 4L), setdiff(names(status), "supersedes_fact_id")])
  testthat::expect_identical(calls, 0L)
  calls <- 0L
  dated <- status
  dated$knowledge_time <- as.Date("2021-01-04") + c(0L, 1L, 2L, 3L)
  family <- ledgr_facts_trading_status(dated)
  testthat::expect_identical(calls, 0L)
  ledgr_facts(ws45_sessions(), family)
  testthat::expect_identical(calls, 1L)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("tied-source conflicts with corrections equal a pairwise ancestry oracle", {
  ledgr_test_claim("LCL-0342", block = "LTB-0352",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  withr::local_seed(20261022)
  oracle <- function(rows) {
    related <- ws45_ancestry_oracle(rows)
    related <- related | t(related)
    starts <- as.numeric(rows$effective_from)
    ends <- as.numeric(rows$effective_to)
    ends[is.na(ends)] <- Inf
    n <- nrow(rows)
    for (i in seq_len(n)) {
      for (j in seq_len(n)) {
        if (i < j && !related[i, j] &&
          rows$instrument_id[[i]] == rows$instrument_id[[j]] &&
          rows$source[[i]] == rows$source[[j]] &&
          rows$precedence[[i]] == rows$precedence[[j]] &&
          rows$status[[i]] != rows$status[[j]] &&
          starts[[i]] < ends[[j]] && starts[[j]] < ends[[i]]) {
          return("conflict")
        }
      }
    }
    "ok"
  }
  outcomes <- character()
  for (i in seq_len(400L)) {
    rows <- ws45_random_forest()
    observed <- tryCatch(
      {
        ledgr:::ledgr_fact_validate_source_conflicts(rows)
        "ok"
      },
      ledgr_fact_structural_conflict = function(e) "conflict"
    )
    testthat::expect_identical(observed, oracle(rows), info = i)
    outcomes <- c(outcomes, observed)
  }
  testthat::expect_true(all(c("ok", "conflict") %in% outcomes))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("an edited family is refused whatever else the bundle holds", {
  ledgr_test_claim("LCL-0344", block = "LTB-0354",
    rule = "contract-snapshot-point-in-time-facts", kind = "negative")
  at <- function(day) ws45_utc("2021-01-01") + day * 86400
  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = "AAA", effective_from = at(3), effective_to = at(6),
    knowledge_time = at(3), status = "halted", source = "venue",
    stringsAsFactors = FALSE
  ))
  edited <- status
  edited$rows$status <- "active"
  civil <- ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = "AAA", effective_from = as.Date("2021-01-04"),
      knowledge_time = as.Date("2021-01-04"), member = TRUE, source = "ws45"
    ),
    universe_id = "u"
  )
  refusal <- function(bundle) {
    tryCatch(
      {
        ledgr:::ledgr_facts_assert(bundle)
        "accepted"
      },
      ledgr_invalid_facts = function(e) conditionMessage(e)
    )
  }
  without_civil <- refusal(ledgr_facts(edited))
  with_civil <- refusal(ledgr_facts(ws45_sessions(), civil, edited))
  testthat::expect_identical(
    without_civil,
    "`facts` must be an untampered ledgr_facts object."
  )
  testthat::expect_identical(with_civil, without_civil)
  testthat::expect_identical(
    refusal(ledgr_facts(ws45_sessions(), civil, status)),
    "accepted"
  )

  edited_civil <- civil
  edited_civil$rows$member <- FALSE
  testthat::expect_error(
    ledgr_facts(ws45_sessions(), edited_civil),
    class = "ledgr_invalid_facts"
  )

  shifted <- ws45_sessions()
  shifted$rows$session_open <- shifted$rows$session_open - 3600
  testthat::expect_error(
    ledgr_facts(shifted, civil),
    class = "ledgr_invalid_facts"
  )

  facts <- availability_test_facts()
  facts$families[[1L]]$rows$status[[1L]] <- "closed"
  testthat::expect_error(
    ledgr_facts_validate(facts, availability_test_bars()),
    class = "ledgr_invalid_facts"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("mixed Date and POSIXct clocks are validated on resolved instants", {
  ledgr_test_claim("LCL-0345", block = "LTB-0355",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  sessions <- ws45_sessions()
  # Entitlement 2021-01-05 is that session's close, 21:00 UTC, so an
  # effective instant of 15:00 UTC the same day precedes it: refused. The
  # UTC-midnight stand-in (00:00) used to accept it.
  late_entitlement <- ledgr_facts_equity_corporate_actions(ws45_action(
    entitlement_time = as.Date("2021-01-05"),
    effective_time = ws45_utc("2021-01-05 15:00:00")
  ))
  testthat::expect_error(
    ledgr_facts(sessions, late_entitlement),
    class = "ledgr_fact_invalid_clock_order"
  )
  # Effective 2021-01-05 is 21:00 UTC, after an entitlement at 15:00 UTC the
  # same day: accepted. The stand-in (00:00) used to refuse it.
  early_entitlement <- ledgr_facts_equity_corporate_actions(ws45_action(
    entitlement_time = ws45_utc("2021-01-05 15:00:00"),
    effective_time = as.Date("2021-01-05")
  ))
  row <- ws45_action_row(ledgr_facts(sessions, early_entitlement))
  testthat::expect_identical(
    as.numeric(row$entitlement_time),
    as.numeric(ws45_utc("2021-01-05 15:00:00"))
  )
  testthat::expect_identical(
    as.numeric(row$effective_time),
    as.numeric(ws45_utc("2021-01-05 21:00:00"))
  )

  interval <- function(from) {
    ledgr_facts_membership_intervals(
      data.frame(
        instrument_id = "AAA", effective_from = ws45_utc(from),
        effective_to = as.Date("2021-01-05"),
        knowledge_time = ws45_utc(from), member = TRUE, source = "ws45"
      ),
      universe_id = "u"
    )
  }
  accepted <- ledgr:::ledgr_facts_family(
    ledgr_facts(sessions, interval("2021-01-05 10:00:00")),
    "membership"
  )[[1L]]$rows
  testthat::expect_identical(
    as.numeric(accepted$effective_to),
    as.numeric(ws45_utc("2021-01-05 14:30:00"))
  )
  testthat::expect_error(
    ledgr_facts(sessions, interval("2021-01-05 15:00:00")),
    class = "ledgr_fact_invalid_interval"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("An effective event without entitlement refuses before it can post", {
  ledgr_test_claim("LCL-0347", block = "LTB-0357",
    rule = "contract-snapshot-point-in-time-facts", kind = "negative",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "post_omitted", "targets_wrong_refusal"))
  refusal <- function(expr) {
    tryCatch(
      {
        force(expr)
        NULL
      },
      ledgr_corporate_action_entitlement_missing = function(e) e
    )
  }
  disposition_events <- function(fixture, run_id) {
    DBI::dbGetQuery(
      ledgr:::get_connection(fixture$snapshot),
      "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ? AND event_type = 'DISPOSITION'",
      params = list(run_id)
    )$n
  }
  check_late <- function(subtype) {
  # Effective at session 4 (first test window), known at session 7 (second).
  late <- ws45_unentitled_fixture(subtype, effective = 4L, known = 7L)
  on.exit(ledgr_snapshot_close(late$snapshot), add = TRUE)
  one <- refusal(ledgr:::ledgr_run_window(
    late$exp,
    params = list(),
    window = ledgr:::ledgr_experiment_window(late$exp, late$days[[3L]], late$days[[8L]]),
    run_id = "ws45-unentitled-single"
  ))
  testthat::expect_s3_class(one, "ledgr_invalid_corporate_action_event")
  refusal_id <- if (identical(subtype, "ordinary_cash_dividend")) "late_dividend" else "late_acquisition"
  ledgr_test_expect_refusal("snapshot-evidence", refusal_id, stop(one))
  testthat::expect_identical(one$subtype, subtype)
  testthat::expect_identical(one$parent_instrument_id, "BBB")
  testthat::expect_identical(
    as.numeric(one$effective_time),
    as.numeric(ws45_utc("2021-01-07 21:00:00"))
  )
  testthat::expect_identical(
    as.numeric(one$knowledge_time),
    as.numeric(ws45_utc("2021-01-12 14:30:00"))
  )
  testthat::expect_identical(disposition_events(late, "ws45-unentitled-single"), 0)
  # The first test window alone reaches the effective clock but not the
  # knowledge clock, so it completes; the carried chain refuses in the
  # second window, as the single run does.
  first <- ledgr:::ledgr_run_window(
    late$exp,
    params = list(),
    window = ledgr:::ledgr_experiment_window(late$exp, late$days[[3L]], late$days[[5L]]),
    run_id = "ws45-unentitled-first"
  )
  on.exit(close(first), add = TRUE)
  chain <- refusal(suppressWarnings(ledgr_walk_forward(
    late$exp, ledgr_grid_named(candidate_1 = list(strategy = list())), late$folds,
    selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L
  )))
  testthat::expect_s3_class(chain, "ledgr_corporate_action_entitlement_missing")
  ledgr_test_expect_refusal("snapshot-evidence", refusal_id, stop(chain))
  testthat::expect_identical(chain$fact_id, one$fact_id)

  }
  for (subtype in c("cash_acquisition", "ordinary_cash_dividend")) check_late(subtype)

  # Effective (and known) inside the second window: a spin-off refuses there.
  inside <- ws45_unentitled_fixture("spin_off", effective = 7L)
  on.exit(ledgr_snapshot_close(inside$snapshot), add = TRUE)
  inside_one <- refusal(ledgr_run(inside$exp, run_id = "ws45-unentitled-spin-off"))
  testthat::expect_identical(inside_one$subtype, "spin_off")
  testthat::expect_identical(
    as.numeric(inside_one$knowledge_time),
    as.numeric(ws45_utc("2021-01-12 21:00:00"))
  )
  inside_chain <- refusal(suppressWarnings(ledgr_walk_forward(
    inside$exp, ledgr_grid_named(candidate_1 = list(strategy = list())), inside$folds,
    selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L
  )))
  testthat::expect_identical(inside_chain$fact_id, inside_one$fact_id)
  ledgr_test_expect_refusal("snapshot-evidence", "inside_spin_off", stop(inside_one))
  ledgr_test_expect_refusal("snapshot-evidence", "inside_spin_off", stop(inside_chain))

  # Dense execution follows the same rule.
  bars <- data.frame(
    instrument_id = "AAA",
    ts_utc = ws45_utc("2021-01-04 21:00:00") + 86400 * 0:3,
    open = 10, high = 10, low = 10, close = 10, volume = 100
  )
  dense <- ledgr_snapshot_from_df(
    bars,
    facts = ledgr_facts(ledgr_facts_equity_corporate_actions(data.frame(
      subtype = "stock_acquisition", parent_instrument_id = "AAA",
      effective_time = bars$ts_utc[[3L]], complete = TRUE,
      provenance_tier = "snapshot_bound", source = "ws45",
      stringsAsFactors = FALSE
    ))),
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_refusal <- refusal(ledgr_run(
    ledgr_experiment(
      dense, function(ctx, params) ctx$hold(),
      opening = ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "ws45-unentitled-dense"
  ))
  testthat::expect_identical(dense_refusal$subtype, "stock_acquisition")
  ledgr_test_expect_refusal("snapshot-evidence", "late_acquisition", stop(dense_refusal))

  dense <- ledgr_snapshot_from_df(
    bars,
    facts = ledgr_facts(ledgr_facts_equity_corporate_actions(data.frame(
      subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
      effective_time = bars$ts_utc[[3L]], complete = TRUE,
      provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1,
      gross_cash_validated = TRUE, source = "ws45", stringsAsFactors = FALSE
    ))),
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_refusal <- refusal(ledgr_run(
    ledgr_experiment(
      dense, function(ctx, params) ctx$hold(),
      opening = ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "ws45-unentitled-dividend-dense"
  ))
  testthat::expect_identical(dense_refusal$subtype, "ordinary_cash_dividend")
  ledgr_test_expect_refusal("snapshot-evidence", "late_acquisition", stop(dense_refusal))
  testthat::expect_identical(
    as.numeric(dense_refusal$effective_time),
    as.numeric(bars$ts_utc[[3L]])
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Assumed effective knowledge fills only missing knowledge times", {
  ledgr_test_claim("LCL-0348", block = "LTB-0358",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  sessions <- ws45_sessions()
  # Effective 2021-01-05 resolves to 14:30 UTC. Row 1 supplies a POSIXct
  # knowledge time of 2021-01-06 18:00 UTC (later than the open); row 2
  # supplies none, so it is known at the effective session's open.
  supplied <- ws45_utc(c("2021-01-06 18:00:00", NA))
  resolved <- function(family, kind = "membership") {
    ledgr:::ledgr_facts_family(ledgr_facts(sessions, family), kind)[[1L]]
  }
  expected <- as.numeric(ws45_utc(c("2021-01-06 18:00:00", "2021-01-05 14:30:00")))
  intervals <- resolved(ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = c("AAA", "BBB"), effective_from = as.Date("2021-01-05"),
      knowledge_time = supplied, member = TRUE, source = "ws45"
    ),
    universe_id = "u", knowledge = "assume_effective"
  ))
  rows <- intervals$rows[order(intervals$rows$instrument_id), ]
  testthat::expect_identical(as.numeric(rows$knowledge_time), expected)
  testthat::expect_null(ledgr:::ledgr_json_read_nested(rows$civil_time_json[[1L]])$knowledge_time)
  testthat::expect_identical(
    ledgr:::ledgr_json_read_nested(rows$civil_time_json[[2L]])$knowledge_time$civil_date,
    "2021-01-05"
  )
  status <- resolved(ledgr_facts_trading_status(
    data.frame(
      instrument_id = c("AAA", "BBB"), effective_from = as.Date("2021-01-05"),
      knowledge_time = supplied, status = "halted", source = "ws45"
    ),
    knowledge = "assume_effective"
  ), "trading_status")
  rows <- status$rows[order(status$rows$instrument_id), ]
  testthat::expect_identical(as.numeric(rows$knowledge_time), expected)
  lifetime <- resolved(ledgr_facts_lifetime(
    data.frame(
      instrument_id = c("AAA", "BBB"), effective_from = as.Date("2021-01-05"),
      knowledge_time = supplied, assertion = "known_active", source = "ws45"
    ),
    knowledge = "assume_effective"
  ), "lifetime")
  rows <- lifetime$rows[order(lifetime$rows$instrument_id), ]
  testthat::expect_identical(as.numeric(rows$knowledge_time), expected)
  snapshots <- resolved(ledgr_facts_membership_snapshots(
    data.frame(
      effective_from = as.Date("2021-01-05"), knowledge_time = supplied,
      instrument_id = c("AAA", "BBB"), set_id = c("s1", "s2"), source = "ws45"
    ),
    universe_id = "u", knowledge = "assume_effective"
  ))
  headers <- snapshots$headers[order(snapshots$headers$set_id), ]
  testthat::expect_identical(as.numeric(headers$knowledge_time), expected)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Snapshot headers follow resolved knowledge times", {
  ledgr_test_claim("LCL-0350", block = "LTB-0360",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  input <- data.frame(
    effective_from = ws45_utc("2021-01-05 10:00:00"),
    instrument_id = c("AAA", "CCC", "AAA", "BBB"),
    set_id = c("set_a", "set_a", "set_z", "set_z"),
    source = "ws45",
    stringsAsFactors = FALSE
  )
  input$knowledge_time <- as.Date(c("2021-01-05", "2021-01-05", NA, NA))
  family <- ledgr:::ledgr_facts_family(
    ledgr_facts(
      ws45_sessions(),
      ledgr_facts_membership_snapshots(input, "u", knowledge = "assume_effective")
    ),
    "membership"
  )[[1L]]
  testthat::expect_identical(family$headers$set_id, c("set_z", "set_a"))
  testthat::expect_identical(
    as.numeric(family$headers$knowledge_time),
    as.numeric(ws45_utc(c("2021-01-05 10:00:00", "2021-01-05 14:30:00")))
  )
})

testthat::test_that("session instants must fall on their date and stay distinct", {
  ledgr_test_claim("LCL-0221", block = "LTB-0223",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  days <- as.Date(c("2021-03-01", "2021-03-02", "2021-03-03", "2021-03-04", "2021-03-05"))
  at <- function(d, hms) as.POSIXct(paste(d, hms), tz = "America/New_York")
  calendar <- function(open, close) {
    data.frame(session_date = days, status = "open", session_open = open, session_close = close)
  }
  build <- function(sessions) {
    ledgr_facts_sessions(sessions, venue_id = "XNYS", timezone = "America/New_York", knowledge = "assume_effective")
  }
  open <- do.call(c, lapply(days, at, hms = "09:30:00"))
  close <- do.call(c, lapply(days, at, hms = "16:00:00"))
  testthat::expect_s3_class(build(calendar(open, close)), "ledgr_facts_sessions")

  # One session's instants on the next date, distinct from every other session.
  shifted_open <- open
  shifted_close <- close
  shifted_open[[2]] <- at(days[[3]], "07:00:00")
  shifted_close[[2]] <- at(days[[3]], "08:00:00")
  testthat::expect_error(build(calendar(shifted_open, shifted_close)), class = "ledgr_session_instant_off_date")
  # A vendor off-by-one: the 2021-03-02 row repeats the 2021-03-03 instants.
  dup_open <- open
  dup_close <- close
  dup_open[[2]] <- open[[3]]
  dup_close[[2]] <- close[[3]]
  testthat::expect_error(build(calendar(dup_open, dup_close)), class = "ledgr_session_instant_duplicate")
  # A close past local midnight is off its date even when the open is not.
  late_close <- close
  late_close[[4]] <- at(days[[5]], "00:30:00")
  testthat::expect_error(build(calendar(open, late_close)), class = "ledgr_session_instant_off_date")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Every entry point enforces calendar coverage and resolves New York opening dates", {
  ledgr_test_claim("LCL-1417", block = "LTB-0224",
    rule = "contract-availability-activation-and-calendar", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  hold <- function(ctx, params) ctx$hold()
  experiment <- function(snapshot) {
    ledgr_experiment(
      snapshot, hold,
      universe = ledgr_universe_members("u"),
      valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
    )
  }
  short_end <- scale_test_events_snapshot(sessions_to = days[[10]])
  on.exit(ledgr_snapshot_close(short_end), add = TRUE)
  exp <- experiment(short_end)
  testthat::expect_error(ledgr_run(exp, run_id = "short_calendar"), class = "ledgr_sessions_incomplete")
  testthat::expect_error(ledgr_sweep(exp, ledgr_grid_named(a = list(strategy = list()))), class = "ledgr_sessions_incomplete")
  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold(at(days[[2]]), at(days[[7]]), at(days[[8]]), at(days[[13]]), fold_seq = 1L)),
    constructor = list(type_id = "explicit")
  )
  testthat::expect_error(
    ledgr_walk_forward(exp, grid = ledgr_grid_named(a = list(strategy = list())), folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio")),
    class = "ledgr_sessions_incomplete"
  )
  window <- ledgr_experiment_window(exp, at(days[[1]]), at(days[[10]]))
  close(ledgr_run_window(exp, window = window, run_id = "covered_window"))
  testthat::expect_identical(ledgr_run_info(short_end, "covered_window")$status, "DONE")

  # The calendar starts after the first bar (K2): the run refuses.
  late_start <- scale_test_events_snapshot(sessions_from = days[[4]])
  on.exit(ledgr_snapshot_close(late_start), add = TRUE)
  testthat::expect_error(ledgr_run(experiment(late_start), run_id = "short_calendar"), class = "ledgr_sessions_incomplete")

  ny_days <- as.Date("2021-03-01") + 0:4
  ny_close <- as.POSIXct(paste(ny_days, "16:00:00"), tz = "America/New_York")
  attr(ny_close, "tzone") <- "UTC"
  late <- ledgr_snapshot_from_df(
    data.frame(instrument_id = "AAA", ts_utc = ny_close, open = 10, high = 10, low = 10, close = 10, volume = 1),
    db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted",
    facts = ledgr_facts(ledgr_facts_sessions(
      data.frame(session_date = ny_days[-1], status = "open", session_open = "09:30:00", session_close = "16:00:00"),
      venue_id = "XNYS", timezone = "America/New_York", knowledge = "assume_effective"
    ))
  )
  on.exit(ledgr_snapshot_close(late), add = TRUE)
  late_exp <- ledgr_experiment(late, hold,
    universe = "AAA", valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
  )
  testthat::expect_error(ledgr_run(late_exp, run_id = "late_calendar_full"), class = "ledgr_sessions_incomplete")
  testthat::expect_error(ledgr_experiment_window(late_exp, ny_close[[1]], ny_close[[3]]),
    class = "ledgr_sessions_incomplete"
  )

  snapshot <- late_start
  exp <- experiment(snapshot)
  testthat::expect_error(ledgr_sweep(exp, ledgr_grid_named(a = list(strategy = list()))), class = "ledgr_sessions_incomplete")
  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold(at(days[[2]]), at(days[[7]]), at(days[[8]]), at(days[[10]]), fold_seq = 1L)),
    constructor = list(type_id = "explicit")
  )
  testthat::expect_error(
    ledgr_walk_forward(exp, grid = ledgr_grid_named(a = list(strategy = list())), folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio")),
    class = "ledgr_sessions_incomplete"
  )
  window <- ledgr_experiment_window(exp, at(days[[4]]), at(days[[15]]))
  close(ledgr_run_window(exp, window = window, run_id = "covered_window"))
  testthat::expect_identical(ledgr_run_info(snapshot, "covered_window")$status, "DONE")

  # A New York calendar whose civil days start at 05:00Z: an opening dated on
  # the first session resolves to that session, and the run and sweep agree.
  ny_days <- as.Date("2021-03-01") + 0:4
  ny_close <- as.POSIXct(paste(ny_days, "16:00:00"), tz = "America/New_York")
  attr(ny_close, "tzone") <- "UTC"
  ny <- ledgr_snapshot_from_df(
    data.frame(instrument_id = "AAA", ts_utc = ny_close, open = 10, high = 10, low = 10, close = 10, volume = 1),
    db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted",
    facts = ledgr_facts(ledgr_facts_sessions(
      data.frame(session_date = ny_days, status = "open", session_open = "09:30:00", session_close = "16:00:00"),
      venue_id = "XNYS", timezone = "America/New_York", knowledge = "assume_effective"
    ))
  )
  on.exit(ledgr_snapshot_close(ny), add = TRUE)
  exp <- ledgr_experiment(ny, hold,
    universe = "AAA", valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, date = ny_days[[1]])
  )
  close(ledgr_run(exp, run_id = "ny_opening_first"))
  testthat::expect_identical(ledgr_run_info(ny, "ny_opening_first")$status, "DONE")
  testthat::expect_identical(ledgr_sweep(exp, ledgr_grid_named(a = list(strategy = list())))$status[[1]], "DONE")
  testthat::expect_error(
    ledgr_experiment(ny, hold,
      universe = "AAA", valuation_policy = ledgr_valuation_stale(1),
      cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 1000, date = ny_days[[1]] - 10)
    ),
    class = "ledgr_session_boundary_unresolved"
  )
  before <- ledgr_experiment(ny, hold,
    universe = "AAA", valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(
      cash = 1000,
      date = as.POSIXct(ny_days[[1]] - 10, tz = "UTC")
    )
  )
  close(ledgr_run(before, run_id = "ny_opening_before_exact"))
  testthat::expect_identical(
    ledgr_run_info(ny, "ny_opening_before_exact")$status,
    "DONE"
  )

  late_exp <- function(...) {
    ledgr_experiment(late, hold,
      universe = "AAA", valuation_policy = ledgr_valuation_stale(1),
      cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, ...)
    )
  }
  close(ledgr_run(late_exp(date = ny_days[[2]]), run_id = "late_calendar_opening"))
  testthat::expect_identical(ledgr_run_info(late, "late_calendar_opening")$status, "DONE")
  testthat::expect_identical(ledgr_sweep(late_exp(date = ny_days[[2]]), ledgr_grid_named(a = list(strategy = list())))$status[[1]], "DONE")
  window <- ledgr_experiment_window(late_exp(), as.POSIXct(paste(ny_days[[2]], "00:00:00"), tz = "UTC"), ny_close[[5]])
  close(ledgr_run_window(late_exp(), window = window, run_id = "late_calendar_window"))
  testthat::expect_identical(ledgr_run_info(late, "late_calendar_window")$status, "DONE")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("results name the universe kind and the assumption-backed fact families", {
  ledgr_test_claim("LCL-1419", block = "LTB-0234",
    rule = "contract-availability-disclosure", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "marks_from_close", "targets_wrong_refusal"))
  hold <- function(ctx, params) ctx$hold()
  run <- function(snapshot, universe, run_id) {
    exp <- ledgr_experiment(snapshot, hold,
      universe = universe, valuation_policy = ledgr_valuation_stale(2),
      cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
    )
    ledgr_run(exp, run_id = run_id)
  }
  assumed <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(assumed), add = TRUE)

  # Membership rule over assume_effective sessions and membership (I_paths P6).
  rule <- run(assumed, ledgr_universe_members("u"), "kind_membership")
  on.exit(close(rule), add = TRUE)
  valuation <- ledgr_valuation_summary(rule)
  testthat::expect_identical(valuation$universe_kind, "membership")
  testthat::expect_identical(valuation$universe_id, "u")
  testthat::expect_identical(valuation$assumption_backed_families, c("membership", "sessions"))
  testthat::expect_identical(valuation$assumption_reasons, c("knowledge_assume_effective", "knowledge_assume_effective"))
  testthat::expect_true(paste(
    "Point in time: membership rule 'u'; valuation stale-mark horizon 2 sessions (declared);",
    "assumption-backed facts: membership (knowledge assumed effective); sessions (knowledge assumed effective)"
  ) %in% utils::capture.output(print(rule)))
  summary_lines <- utils::capture.output(summary(rule))
  testthat::expect_true("  Universe:                    membership rule 'u'" %in% summary_lines)
  testthat::expect_true(paste0(
    "  Assumption-backed facts:     membership (knowledge assumed effective); sessions (knowledge assumed effective)"
  ) %in% summary_lines)

  # A fixed basket on the same snapshot does not apply membership (I_paths P8).
  basket <- run(assumed, c("AAA", "BBB"), "kind_basket")
  on.exit(close(basket), add = TRUE)
  valuation_basket <- ledgr_valuation_summary(basket)
  testthat::expect_identical(valuation_basket$universe_kind, "fixed")
  testthat::expect_true(is.na(valuation_basket$universe_id))
  testthat::expect_true(valuation_basket$membership_declared)
  testthat::expect_identical(valuation_basket$assumption_backed_families, "sessions")
  testthat::expect_true(paste(
    "Point in time: fixed basket (the snapshot's membership facts are not applied); valuation stale-mark horizon 2 sessions (declared);",
    "assumption-backed facts: sessions (knowledge assumed effective)"
  ) %in% utils::capture.output(print(basket)))
  testthat::expect_true(
    "  Universe:                    fixed basket (the snapshot's membership facts are not applied)" %in%
      utils::capture.output(summary(basket))
  )

  # Evidenced facts carry no assumption label on any surface.
  evidenced <- scale_test_events_snapshot(knowledge = "evidenced")
  on.exit(ledgr_snapshot_close(evidenced), add = TRUE)
  clean <- run(evidenced, ledgr_universe_members("u"), "kind_evidenced")
  on.exit(close(clean), add = TRUE)
  testthat::expect_identical(ledgr_valuation_summary(clean)$assumption_backed_families, character())
  testthat::expect_true("Point in time: membership rule 'u'; valuation stale-mark horizon 2 sessions (declared)" %in% utils::capture.output(print(clean)))
  testthat::expect_false(any(grepl("Assumption-backed", utils::capture.output(summary(clean)), fixed = TRUE)))

  second <- data.frame(
    effective_from = as.POSIXct("2021-01-03 21:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2021-01-03 21:00:00", tz = "UTC"), source = "t"
  )
  second$members <- I(list(c("AAA", "BBB")))
  mixed <- scale_test_events_snapshot(knowledge = "evidenced", extra_facts = ledgr_facts_membership_snapshots(
    second,
    universe_id = "v", complete = TRUE, knowledge = "assume_effective"
  ))
  on.exit(ledgr_snapshot_close(mixed), add = TRUE)
  evidenced_rule <- run(mixed, ledgr_universe_members("u"), "kind_mixed_u")
  on.exit(close(evidenced_rule), add = TRUE)
  testthat::expect_identical(ledgr_valuation_summary(evidenced_rule)$assumption_backed_families, character())
  assumed_rule <- run(mixed, ledgr_universe_members("v"), "kind_mixed_v")
  on.exit(close(assumed_rule), add = TRUE)
  testthat::expect_identical(ledgr_valuation_summary(assumed_rule)$assumption_backed_families, "membership")
})

testthat::test_that("PIT inputs are calendar-first and case-locatable", {
  ledgr_test_claim("LCL-0076", block = "LTB-0076",
    rule = "contract-availability-fact-inspection", kind = "reference")
  args <- list(
    instrument_ids = paste0("PIT", 1:4),
    from = "2020-01-01",
    to = "2020-01-31",
    seed = 17L,
    venue_id = "PIT_VENUE",
    universe_id = "PIT_UNIVERSE",
    timezone = "UTC",
    session_open = "09:30:00",
    session_close = "16:00:00"
  )
  inputs <- do.call(ledgr_sim_pit_inputs, args)
  repeated <- do.call(ledgr_sim_pit_inputs, args)
  changed_seed <- do.call(
    ledgr_sim_pit_inputs,
    utils::modifyList(args, list(seed = 18L))
  )

  testthat::expect_identical(inputs, repeated)
  testthat::expect_identical(class(inputs), "list")
  testthat::expect_identical(names(attributes(inputs)), "names")
  testthat::expect_identical(
    names(inputs),
    c(
      "bars", "instruments", "sessions", "membership", "lifetime",
      "trading_status", "corporate_actions", "recipe", "cases"
    )
  )
  frames <- c(
    "bars", "instruments", "sessions", "membership", "lifetime",
    "trading_status", "corporate_actions", "cases"
  )
  testthat::expect_true(all(vapply(inputs[frames], is.data.frame, logical(1))))
  testthat::expect_identical(names(inputs$bars), names(changed_seed$bars))
  testthat::expect_identical(
    inputs$bars[c("ts_utc", "instrument_id")],
    changed_seed$bars[c("ts_utc", "instrument_id")]
  )
  testthat::expect_false(identical(inputs$bars$close, changed_seed$bars$close))
  testthat::expect_identical(
    inputs[names(inputs) != "bars"],
    changed_seed[names(changed_seed) != "bars"]
  )

  families <- pit_families(inputs)
  facts <- do.call(ledgr_facts, families)
  testthat::expect_s3_class(facts, "ledgr_facts")
  testthat::expect_identical(length(facts$families), 5L)

  closure_row <- inputs$cases$type == "venue_closure"
  missing_row <- inputs$cases$type == "missing_observation"
  closure_date <- inputs$cases$date[closure_row][[1L]]
  missing_date <- inputs$cases$date[missing_row][[1L]]
  missing_id <- inputs$cases$instrument_id[missing_row][[1L]]
  bar_dates <- as.Date(inputs$bars$ts_utc, tz = "UTC")
  testthat::expect_false(closure_date %in% bar_dates)
  testthat::expect_identical(
    inputs$sessions$status[inputs$sessions$session_date == closure_date],
    "closed"
  )
  testthat::expect_identical(
    inputs$sessions$status[inputs$sessions$session_date == missing_date],
    "open"
  )
  testthat::expect_false(any(
    inputs$bars$instrument_id == missing_id & bar_dates == missing_date
  ))
  testthat::expect_true(all(
    setdiff(args$instrument_ids, missing_id) %in%
      inputs$bars$instrument_id[bar_dates == missing_date]
  ))

  normalized_sessions <- families[[1L]]$rows
  expected_close <- normalized_sessions$session_close[
    match(bar_dates, normalized_sessions$session_date)
  ]
  testthat::expect_identical(inputs$bars$ts_utc, expected_close)
  testthat::expect_true(any(
    inputs$trading_status$knowledge_time >
      inputs$trading_status$effective_from,
    na.rm = TRUE
  ))

  delisting <- inputs$lifetime[
    inputs$lifetime$instrument_id == args$instrument_ids[[1L]] &
      inputs$lifetime$assertion == "known_inactive", , drop = FALSE
  ]
  delisting_at <- delisting$effective_from[[1L]]
  delisted_bars <- inputs$bars$ts_utc[
    inputs$bars$instrument_id == args$instrument_ids[[1L]]
  ]
  testthat::expect_true(delisting_at %in% delisted_bars)
  testthat::expect_false(any(delisted_bars > delisting_at))
  delisted_status <- inputs$trading_status[
    inputs$trading_status$instrument_id == args$instrument_ids[[1L]],
    , drop = FALSE
  ]
  testthat::expect_identical(delisted_status$effective_to, delisting_at)

  halted <- inputs$trading_status[
    inputs$trading_status$status == "halted", , drop = FALSE
  ]
  halt_id <- halted$instrument_id[[1L]]
  halt_bars <- inputs$bars$ts_utc[inputs$bars$instrument_id == halt_id]
  testthat::expect_gt(halted$knowledge_time[[1L]], halted$effective_from[[1L]])
  testthat::expect_identical(halted$precedence[[1L]], 1L)
  testthat::expect_true(halted$effective_from[[1L]] %in% halt_bars)
  testthat::expect_false(any(
    halt_bars > halted$effective_from[[1L]] &
      halt_bars < halted$effective_to[[1L]]
  ))
  testthat::expect_true(halted$effective_to[[1L]] %in% halt_bars)

  all_cases <- inputs$cases$type
  for (disabled_case in all_cases) {
    disabled <- do.call(
      ledgr_sim_pit_inputs,
      c(args, list(cases = setdiff(all_cases, disabled_case)))
    )
    testthat::expect_false(disabled_case %in% disabled$cases$type)
    testthat::expect_s3_class(
      do.call(ledgr_facts, pit_families(disabled)),
      "ledgr_facts"
    )
  }
  no_cases <- do.call(
    ledgr_sim_pit_inputs,
    c(args, list(cases = character()))
  )
  testthat::expect_identical(nrow(no_cases$cases), 0L)
  testthat::expect_identical(nrow(no_cases$corporate_actions), 0L)
  testthat::expect_false(no_cases$recipe$constructors$corporate_actions$enabled)
  testthat::expect_s3_class(
    do.call(ledgr_facts, pit_families(no_cases)),
    "ledgr_facts"
  )

  testthat::expect_error(
    ledgr_sim_pit_inputs("ONE", "2020-01-01", "2020-01-31"),
    class = "ledgr_sim_pit_insufficient_shape"
  )
  testthat::expect_error(
    ledgr_sim_pit_inputs(paste0("X", 1:4), "2020-01-01", "2020-01-07"),
    class = "ledgr_sim_pit_insufficient_shape"
  )
  testthat::expect_error(
    ledgr_sim_pit_inputs(
      paste0("X", 1:4), "2020-01-01", "2020-01-31",
      cases = "invented"
    ),
    class = "ledgr_sim_pit_invalid"
  )
  testthat::expect_error(
    ledgr_sim_pit_inputs(
      paste0("X", 1:4), "2020-01-01", "2020-01-31",
      knowledge = c(sessions = "evidenced")
    ),
    class = "ledgr_sim_pit_invalid"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("PIT inputs seal, reopen, and run publicly", {
  ledgr_test_claim("LCL-0077", block = "LTB-0077",
    rule = "contract-availability-fact-inspection", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  inputs <- ledgr_sim_pit_inputs(
    instrument_ids = paste0("FLOW", 1:4),
    from = "2020-01-01",
    to = "2020-01-31",
    seed = 23L,
    venue_id = "FLOW_VENUE",
    universe_id = "FLOW_UNIVERSE"
  )
  families <- pit_families(inputs)
  facts <- do.call(ledgr_facts, families)
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(
    inputs$bars,
    instruments_df = inputs$instruments,
    facts = facts,
    db_path = db_path,
    price_basis = inputs$recipe$price_basis
  )
  snapshot_id <- snapshot$snapshot_id
  testthat::expect_true(ledgr_experiment_plan(ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) ctx$flat(),
    universe = ledgr_universe_members(inputs$recipe$scopes$universe_id),
    valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero()
  ))$availability_active)
  ledgr_snapshot_close(snapshot)

  reopened <- ledgr_snapshot_open(db_path, snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(reopened), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    reopened,
    function(ctx, params) ctx$flat(),
    universe = ledgr_universe_members(inputs$recipe$scopes$universe_id),
    valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero()
  )
  run <- ledgr_run(experiment, run_id = "pit-input-workflow")
  on.exit(close(run), add = TRUE)
  completion <- ledgr_run_completion(run)
  testthat::expect_identical(completion$completion_status, "DONE")
  testthat::expect_true(completion$complete_performance)

  session_rows <- families[[1L]]$rows
  halted <- inputs$trading_status[
    inputs$trading_status$status == "halted", , drop = FALSE
  ]
  before_known <- ledgr_run_explain(
    run, halted$instrument_id[[1L]], halted$effective_from[[1L]]
  )
  when_known <- ledgr_run_explain(
    run, halted$instrument_id[[1L]], halted$knowledge_time[[1L]]
  )
  after_halt <- ledgr_run_explain(
    run, halted$instrument_id[[1L]], halted$effective_to[[1L]]
  )
  testthat::expect_false(before_known$target_restricted[[1L]])
  testthat::expect_true(when_known$target_restricted[[1L]])
  testthat::expect_identical(
    when_known$target_restriction_reason[[1L]],
    "trading_halted"
  )
  testthat::expect_false(after_halt$target_restricted[[1L]])

  delisting_at <- inputs$lifetime$effective_from[
    inputs$lifetime$assertion == "known_inactive"
  ][[1L]]
  after_delisting <- session_rows$session_close[
    session_rows$status == "open" &
      session_rows$session_close > delisting_at
  ]
  first_stale <- ledgr_run_explain(
    run, inputs$instruments$instrument_id[[1L]], after_delisting[[1L]]
  )
  first_expired <- ledgr_run_explain(
    run, inputs$instruments$instrument_id[[1L]], after_delisting[[3L]]
  )
  testthat::expect_true(first_stale$target_restricted[[1L]])
  testthat::expect_identical(first_stale$mark_source[[1L]], "stale_close")
  testthat::expect_identical(first_stale$mark_age[[1L]], 1L)
  testthat::expect_identical(first_expired$mark_source[[1L]], "expired_close")
  testthat::expect_identical(first_expired$mark_age[[1L]], 3L)

  gap_date <- inputs$cases$date[
    inputs$cases$type == "missing_observation"
  ][[1L]]
  gap_close <- session_rows$session_close[
    session_rows$session_date == gap_date
  ][[1L]]
  gap_inputs <- inputs
  gap_inputs$bars <- gap_inputs$bars[
    as.Date(gap_inputs$bars$ts_utc, tz = "UTC") != gap_date,
    , drop = FALSE
  ]
  gap_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(gap_path), add = TRUE)
  gap_snapshot <- ledgr_snapshot_from_df(
    gap_inputs$bars,
    instruments_df = gap_inputs$instruments,
    facts = facts,
    db_path = gap_path,
    price_basis = gap_inputs$recipe$price_basis
  )
  gap_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    gap_snapshot,
    function(ctx, params) ctx$flat(),
    universe = ledgr_universe_members(
      gap_inputs$recipe$scopes$universe_id
    ),
    valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero()
  )
  gap_run <- ledgr_run(gap_experiment, run_id = "pit-empty-session")
  on.exit(close(gap_run), add = TRUE)
  gap_equity <- tibble::as_tibble(gap_run, what = "equity")
  testthat::expect_true(gap_close %in% gap_equity$ts_utc)
  gap_explain <- ledgr_run_explain(
    gap_run, inputs$instruments$instrument_id[[3L]], gap_close
  )
  testthat::expect_identical(gap_explain$mark_source[[1L]], "stale_close")
  testthat::expect_identical(gap_explain$mark_age[[1L]], 1L)
  testthat::expect_identical(
    ledgr_run_completion(gap_run)$completion_status,
    "DONE"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("committed PIT inputs regenerate and compose", {
  ledgr_test_claim("LCL-0078", block = "LTB-0078",
    rule = "contract-availability-fact-inspection", kind = "reference",
    faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "post_omitted", "targets_wrong_refusal"))
  script_path <- normalizePath(
    testthat::test_path("..", "..", "data-raw", "make_demo_pit_inputs.R"),
    winslash = "/",
    mustWork = TRUE
  )
  package_root <- normalizePath(
    testthat::test_path("..", ".."),
    winslash = "/",
    mustWork = TRUE
  )
  regenerated_path <- tempfile(fileext = ".rda")
  on.exit(unlink(regenerated_path), add = TRUE)
  script_env <- new.env(parent = globalenv())
  sys.source(script_path, envir = script_env)
  testthat::expect_true(is.function(script_env$make_ledgr_demo_pit_inputs))
  generated <- script_env$make_ledgr_demo_pit_inputs(
    output_path = regenerated_path,
    package_root = package_root,
    load_package = FALSE
  )
  testthat::expect_identical(environment(ledgr_sim_pit_inputs), asNamespace("ledgr"))
  testthat::expect_identical(generated, ledgr_demo_pit_inputs)

  committed_path <- normalizePath(
    testthat::test_path("..", "..", "data", "ledgr_demo_pit_inputs.rda"),
    winslash = "/",
    mustWork = TRUE
  )
  testthat::expect_identical(
    unname(tools::md5sum(regenerated_path)),
    unname(tools::md5sum(committed_path))
  )

  data_help_path <- normalizePath(
    testthat::test_path("..", "..", "man", "ledgr_demo_pit_inputs.Rd"),
    winslash = "/",
    mustWork = TRUE
  )
  data_help <- paste(readLines(data_help_path, warn = FALSE), collapse = "\n")
  for (label in c(
    "DEMO_01", "DEMO_05", "DEMO_VENUE", "demo_members"
  )) {
    testthat::expect_match(data_help, label, fixed = TRUE)
  }
  for (constructor in c(
    "ledgr_facts_sessions", "ledgr_facts_membership_snapshots",
    "ledgr_facts_lifetime", "ledgr_facts_trading_status",
    "ledgr_facts_equity_corporate_actions"
  )) {
    testthat::expect_match(
      data_help,
      paste0("\\link[=", constructor, "]"),
      fixed = TRUE
    )
  }

  closure <- ledgr_demo_pit_inputs$cases$date[
    ledgr_demo_pit_inputs$cases$type == "venue_closure"
  ][[1L]]
  gap <- ledgr_demo_pit_inputs$cases[
    ledgr_demo_pit_inputs$cases$type == "missing_observation", , drop = FALSE
  ]
  bar_dates <- as.Date(ledgr_demo_pit_inputs$bars$ts_utc,
    tz = "America/New_York"
  )
  testthat::expect_false(closure %in% bar_dates)
  testthat::expect_identical(
    ledgr_demo_pit_inputs$sessions$status[
      ledgr_demo_pit_inputs$sessions$session_date == gap$date[[1L]]
    ],
    "open"
  )
  testthat::expect_false(any(
    ledgr_demo_pit_inputs$bars$instrument_id == gap$instrument_id[[1L]] &
      bar_dates == gap$date[[1L]]
  ))

  facts <- do.call(ledgr_facts, pit_families(ledgr_demo_pit_inputs))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(
    ledgr_demo_pit_inputs$bars,
    instruments_df = ledgr_demo_pit_inputs$instruments,
    facts = facts,
    db_path = db_path,
    price_basis = ledgr_demo_pit_inputs$recipe$price_basis
  )
  snapshot_id <- snapshot$snapshot_id
  ledgr_snapshot_close(snapshot)
  reopened <- ledgr_snapshot_open(db_path, snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(reopened), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    reopened,
    function(ctx, params) ctx$flat(),
    universe = ledgr_universe_members(
      ledgr_demo_pit_inputs$recipe$scopes$universe_id
    ),
    valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero()
  )
  testthat::expect_true(ledgr_experiment_plan(experiment)$availability_active)
  run <- ledgr_run(experiment, run_id = "committed-pit-input-workflow")
  on.exit(close(run), add = TRUE)
  testthat::expect_identical(
    ledgr_run_completion(run)$completion_status,
    "DONE"
  )

  cash_row <- ledgr_demo_pit_inputs$corporate_actions[
    ledgr_demo_pit_inputs$corporate_actions$parent_instrument_id ==
      "DEMO_03", , drop = FALSE
  ]
  testthat::expect_identical(
    cash_row$subtype,
    "ordinary_cash_dividend"
  )
  hold_strategy <- function(ctx, params) ctx$hold()
  held_opening <- ledgr_opening(
    cash = 1000,
    positions = c(DEMO_03 = 2),
    cost_basis = c(DEMO_03 = 100)
  )
  research_experiment <- ledgr_experiment(
    reopened,
    hold_strategy,
    universe = ledgr_universe_members(
      ledgr_demo_pit_inputs$recipe$scopes$universe_id
    ),
    opening = held_opening,
    valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero()
  )
  research_run <- ledgr_run(
    research_experiment,
    run_id = "committed-pit-cash-research"
  )
  on.exit(close(research_run), add = TRUE)
  testthat::expect_identical(
    ledgr:::ledgr_corporate_action_summary(research_run)$gross_cash_posted,
    1.5
  )

  strict_experiment <- ledgr_experiment(
    reopened,
    hold_strategy,
    universe = ledgr_universe_members(
      ledgr_demo_pit_inputs$recipe$scopes$universe_id
    ),
    opening = held_opening,
    valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero(),
    corporate_action_policy = ledgr_corporate_actions_strict()
  )
  strict_run <- ledgr_run(strict_experiment, run_id = "committed-pit-cash-strict")
  on.exit(close(strict_run), add = TRUE)
  strict_completion <- ledgr_run_completion(strict_run)
  testthat::expect_identical(strict_completion$completion_status, "INCOMPLETE")
  testthat::expect_identical(strict_completion$stop_reason, "corporate_action_cash_refused")
})

testthat::test_that("corporate-action facts do not activate availability", {
  ledgr_test_claim("LCL-1441", block = "LTB-0029",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference")
  snapshot <- ledgr_snapshot_from_df(
    equity_corporate_action_bars(),
    facts = ledgr_facts(
      ledgr_facts_equity_corporate_actions(equity_corporate_action_rows())
    )
  )
  withr::defer(ledgr_snapshot_close(snapshot))

  activation <- ledgr:::ledgr_availability_activation(snapshot)
  testthat::expect_false(activation$active)
  testthat::expect_identical(activation$declared_families, character())
  testthat::expect_true(
    "equity_corporate_actions" %in% activation$headers$family
  )
  validated <- ledgr:::ledgr_availability_validate_experiment(
    snapshot,
    universe = NULL,
    valuation_policy = NULL
  )
  testthat::expect_false(validated$active)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("one known-when-effective rule follows decisions 11 and 27", {
  ledgr_test_claim("LCL-0346", block = "LTB-0356",
    rule = "contract-snapshot-point-in-time-facts", kind = "reference",
    faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "context_lost_at_growth", "drop_hold", "fault_before_append", "post_omitted", "targets_wrong_refusal"))
  sessions <- ws45_sessions()
  resolve <- function(...) {
    ws45_action_row(ledgr_facts(
      sessions,
      ledgr_facts_equity_corporate_actions(ws45_action(...))
    ))
  }
  # A Date event without knowledge is known at its session's open (14:30
  # UTC) and stays effective at its close (21:00 UTC).
  dated <- resolve(
    entitlement_time = as.Date("2021-01-05"),
    effective_time = as.Date("2021-01-06")
  )
  testthat::expect_identical(
    as.numeric(dated$knowledge_time),
    as.numeric(ws45_utc("2021-01-06 14:30:00"))
  )
  testthat::expect_identical(
    as.numeric(dated$effective_time),
    as.numeric(ws45_utc("2021-01-06 21:00:00"))
  )
  testthat::expect_identical(
    ledgr:::ledgr_json_read_nested(dated$civil_time_json)$knowledge_time$civil_date,
    "2021-01-06"
  )
  entitled <- resolve(entitlement_time = as.Date("2021-01-05"))
  testthat::expect_identical(
    as.numeric(entitled$knowledge_time),
    as.numeric(ws45_utc("2021-01-05 14:30:00"))
  )
  # A supplied knowledge time is kept, whatever the event clock's type.
  supplied <- resolve(
    effective_time = as.Date("2021-01-06"),
    knowledge_time = ws45_utc("2021-01-07 12:00:00")
  )
  testthat::expect_identical(
    as.numeric(supplied$knowledge_time),
    as.numeric(ws45_utc("2021-01-07 12:00:00"))
  )
  testthat::expect_null(
    ledgr:::ledgr_json_read_nested(supplied$civil_time_json)$knowledge_time
  )
  # A POSIXct effective clock is the event: known at that instant, not at the
  # Date entitlement's session open.
  exact <- resolve(
    entitlement_time = as.Date("2021-01-05"),
    effective_time = ws45_utc("2021-01-06 21:00:00")
  )
  testthat::expect_identical(
    as.numeric(exact$knowledge_time),
    as.numeric(ws45_utc("2021-01-06 21:00:00"))
  )

  # Timing: known within the effective session, not at the previous close.
  pulses <- ws45_utc(paste(as.Date("2021-01-04") + 0:4, "21:00:00"))
  testthat::expect_identical(
    ledgr:::ledgr_corporate_action_knowledge_index(dated$knowledge_time, pulses),
    3L
  )
  testthat::expect_true(dated$knowledge_time > pulses[[2L]])

  # The sealed row keeps those instants, and a run posts the dividend on its
  # entitlement session without a late arrival.
  bars <- data.frame(
    instrument_id = "AAA", ts_utc = pulses,
    open = 10, high = 10, low = 10, close = 10, volume = 100
  )
  membership <- data.frame(
    effective_from = ws45_utc("2021-01-03"), knowledge_time = ws45_utc("2021-01-03"),
    source = "ws45"
  )
  membership$members <- I(list("AAA"))
  snapshot <- ledgr_snapshot_from_df(
    bars,
    data.frame(instrument_id = "AAA"),
    db_path = tempfile(fileext = ".duckdb"),
    facts = ledgr_facts(
      sessions,
      ledgr_facts_equity_corporate_actions(ws45_action(
        entitlement_time = as.Date("2021-01-06"),
        effective_time = as.Date("2021-01-06")
      )),
      ledgr_facts_membership_snapshots(membership, universe_id = "u")
    ),
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  stored <- ledgr:::ledgr_corporate_action_rows(
    ledgr:::get_connection(snapshot),
    snapshot$snapshot_id
  )
  testthat::expect_identical(
    as.numeric(stored$knowledge_time),
    as.numeric(ws45_utc("2021-01-06 14:30:00"))
  )
  run <- ledgr_run(
    ledgr_experiment(
      snapshot, function(ctx, params) ctx$hold(),
      universe = ledgr_universe_members("u"),
      opening = ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "ws45-dated-dividend"
  )
  on.exit(close(run), add = TRUE)
  ledger <- as.data.frame(ledgr_results(run, "ledger"))
  cash <- ledger[ledger$source == "corporate_action_cash", , drop = FALSE]
  testthat::expect_identical(nrow(cash), 1L)
  testthat::expect_identical(
    as.numeric(cash$ts_utc),
    as.numeric(ws45_utc("2021-01-06 21:00:00"))
  )
  testthat::expect_identical(cash$late_arrival, FALSE)
  testthat::expect_identical(cash$cash_delta, 2)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a held corporate action ledgr does not model is reported or refused", {
  ledgr_test_claim("LCL-1443", block = "LTB-0227",
    rule = "contract-availability-valuation", kind = "reference",
    faults = c("batch_fault", "captured_row_duplicated", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "disposition_skipped", "drop_hold", "fault_before_append", "fill_price_ulp", "lifetime_after_blocked_scheduled", "targets_wrong_refusal"))
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  buy_day <- as.character(days[[1]])
  buy_aaa <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["AAA"]] <- 1
    target
  }
  run_summary <- function(snapshot, run_id, policy, ...) {
    exp <- ledgr_experiment(snapshot, buy_aaa,
      cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
      corporate_action_policy = policy, ...
    )
    bt <- ledgr_run(exp, run_id = run_id)
    on.exit(close(bt))
    ledgr_corporate_action_summary(bt)
  }
  pit <- list(universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(2))

  # An unknown subtype on the held AAA: research reports it, strict refuses.
  unknown <- scale_test_events_snapshot(corporate_actions = pit_consistency_ca("cash_dividend", "AAA", at(days[[5]]), at(days[[6]])))
  on.exit(ledgr_snapshot_close(unknown), add = TRUE)
  research <- do.call(run_summary, c(list(unknown, "unknown_research", ledgr_corporate_actions_research()), pit))
  testthat::expect_identical(research$corporate_action_fidelity, "unsupported")
  testthat::expect_identical(research$unsupported_facts, 1L)
  testthat::expect_identical(research$gross_cash_posted, 0)
  do.call(run_summary, c(list(unknown, "unknown_strict", ledgr_corporate_actions_strict()), pit))
  testthat::expect_identical(
    DBI::dbGetQuery(ledgr:::get_connection(unknown), "SELECT stop_reason FROM run_completion WHERE run_id = 'unknown_strict'")$stop_reason,
    "corporate_action_quantity_refused"
  )
  # Not held: nothing is reported.
  unheld <- scale_test_events_snapshot(corporate_actions = pit_consistency_ca("cash_dividend", "BBB", at(days[[5]]), at(days[[7]])))
  on.exit(ledgr_snapshot_close(unheld), add = TRUE)
  quiet <- do.call(run_summary, c(list(unheld, "unknown_unheld", ledgr_corporate_actions_research()), pit))
  testthat::expect_identical(quiet$corporate_action_fidelity, "none")
  testthat::expect_identical(quiet$unsupported_facts, 0L)

  # A held cash acquisition on a bar-native clock follows the same typed
  # completion path as a declared-session run.
  dense_bars <- data.frame(
    instrument_id = rep(c("AAA", "CCC"), each = 5), ts_utc = rep(at(days[1:5]), 2),
    open = 10, high = 10, low = 10, close = 10, volume = 1
  )
  dense <- ledgr_snapshot_from_df(
    dense_bars,
    db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted",
    facts = ledgr_facts(pit_consistency_ca("cash_acquisition", "AAA", at(days[[3]]), at(days[[4]])))
  )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_research <- run_summary(dense, "dense_research", ledgr_corporate_actions_research(), universe = c("AAA", "CCC"))
  testthat::expect_identical(dense_research$corporate_action_fidelity, "unsupported")
  testthat::expect_identical(dense_research$unsupported_facts, 1L)
  dense_strict <- run_summary(
    dense,
    "dense_strict",
    ledgr_corporate_actions_strict(),
    universe = c("AAA", "CCC")
  )
  testthat::expect_identical(dense_strict$corporate_action_fidelity, "unsupported")
  dense_info <- ledgr_run_info(dense, "dense_strict")
  testthat::expect_identical(dense_info$completion_status, "INCOMPLETE")
  testthat::expect_identical(dense_info$stop_reason, "terminal_settlement_unsupported")
  dense_sweep <- ledgr_sweep(
    ledgr_experiment(dense, buy_aaa,
      universe = c("AAA", "CCC"), cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 1000), corporate_action_policy = ledgr_corporate_actions_strict()
    ),
    ledgr_grid_named(a = list(strategy = list()))
  )
  testthat::expect_identical(dense_sweep$status[[1L]], "INCOMPLETE")
  testthat::expect_true(is.na(dense_sweep$error_class[[1L]]))
  testthat::expect_identical(dense_sweep$stop_reason[[1L]], "terminal_settlement_unsupported")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a declared corporate-action refusal stops the run typed", {
  ledgr_test_claim("LCL-1444", block = "LTB-0228",
    rule = "contract-availability-valuation", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "post_omitted", "targets_wrong_refusal"))
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  dividend <- pit_consistency_ca("ordinary_cash_dividend", "AAA", at(days[[5]]), at(days[[5]]))
  snapshot <- scale_test_events_snapshot(corporate_actions = dividend)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  buy_day <- as.character(days[[1]])
  buy_aaa <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["AAA"]] <- 1
    target
  }
  exp <- ledgr_experiment(
    snapshot, buy_aaa,
    universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
    corporate_action_policy = ledgr_corporate_actions_strict()
  )
  bt <- ledgr_run(exp, run_id = "strict_cash")
  close(bt)
  stored <- pit_consistency_stored(con, "strict_cash")
  # The held dividend is refused at its entitlement pulse (the fifth): the
  # prefix through the fourth stays, with the fill and no cash posting.
  testthat::expect_identical(ledgr_run_info(snapshot, "strict_cash")$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "corporate_action_cash_refused")
  testthat::expect_identical(nrow(stored$equity), 4L)
  testthat::expect_equal(as.POSIXct(stored$completion$achieved_end_utc, tz = "UTC"), at(days[[4]]), ignore_attr = TRUE)
  testthat::expect_identical(stored$ledger$event_type, "FILL")
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stop_row$reason_code, "corporate_action_cash_refused")
  testthat::expect_identical(stop_row$instrument_id, "AAA")
  reopened <- ledgr_run_open(snapshot, "strict_cash")
  testthat::expect_identical(ledgr_run_completion(reopened)$stop_reason, "corporate_action_cash_refused")
  testthat::expect_identical(ledgr_corporate_action_summary(reopened)$corporate_action_fidelity, "unsupported")
  close(reopened)
  # Rerunning returns the same stored run.
  close(ledgr_run(exp, run_id = "strict_cash"))
  testthat::expect_identical(pit_consistency_stored(con, "strict_cash"), stored)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("availability-aware experiments default to a disclosed 5-session horizon", {
  ledgr_test_claim("LCL-1446", block = "LTB-0233",
    rule = "contract-availability-disclosure", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  hold <- function(ctx, params) ctx$hold()
  testthat::expect_identical(ledgr_valuation_stale(), ledgr_valuation_stale(5, exhausted = "freeze"))
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- function(...) {
    ledgr_experiment(snapshot, hold,
      universe = ledgr_universe_members("u"), cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 1000), ...
    )
  }
  omitted <- experiment()
  testthat::expect_identical(omitted$valuation_policy, ledgr_valuation_stale())
  assumptions <- ledgr_experiment_plan(omitted)$assumptions
  testthat::expect_identical(assumptions$value[assumptions$setting == "valuation.max_sessions"], "5")
  testthat::expect_true(assumptions$default[assumptions$setting == "valuation.max_sessions"])
  testthat::expect_true(any(grepl("valuation.max_sessions +5 \\(default\\)$", utils::capture.output(print(ledgr_experiment_plan(omitted))))))

  bt_omitted <- ledgr_run(omitted, run_id = "horizon_omitted")
  on.exit(close(bt_omitted), add = TRUE)
  bt_five <- ledgr_run(experiment(valuation_policy = ledgr_valuation_stale(5)), run_id = "horizon_five")
  on.exit(close(bt_five), add = TRUE)
  # The defaulted policy is the same record and identity as declaring it.
  testthat::expect_identical(ledgr:::config_hash(bt_omitted$config), ledgr:::config_hash(bt_five$config))
  valuation <- ledgr_valuation_summary(bt_omitted)
  testthat::expect_identical(valuation$max_sessions, 5L)
  testthat::expect_true(valuation$max_sessions_default)
  testthat::expect_true(any(grepl("^  Stale-mark horizon: +5 sessions \\(default\\)$", utils::capture.output(summary(bt_omitted)))))
  testthat::expect_true(any(grepl("valuation stale-mark horizon 5 sessions (default)", utils::capture.output(print(bt_omitted)), fixed = TRUE)))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a declared horizon carries no default marker and the default never activates availability", {
  ledgr_test_claim("LCL-0244", block = "LTB-0246",
    rule = "contract-availability-disclosure", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  hold <- function(ctx, params) ctx$hold()
  testthat::expect_identical(ledgr_valuation_stale(), ledgr_valuation_stale(5, exhausted = "freeze"))
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- function(...) {
    ledgr_experiment(snapshot, hold,
      universe = ledgr_universe_members("u"), cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 1000), ...
    )
  }

  # A declared horizon other than the default carries no marker.
  bt_two <- ledgr_run(experiment(valuation_policy = ledgr_valuation_stale(2)), run_id = "horizon_two")
  on.exit(close(bt_two), add = TRUE)
  testthat::expect_false(ledgr_valuation_summary(bt_two)$max_sessions_default)
  testthat::expect_true(any(grepl("^  Stale-mark horizon: +2 sessions \\(declared\\)$", utils::capture.output(summary(bt_two)))))
  testthat::expect_true(any(grepl("valuation stale-mark horizon 2 sessions (declared);", utils::capture.output(print(bt_two)), fixed = TRUE)))

  # The default never activates availability: a snapshot without availability
  # facts stays dense and its config carries no valuation policy.
  days <- pit_consistency_days()
  dense <- ledgr_snapshot_from_df(
    data.frame(
      instrument_id = "AAA", ts_utc = as.POSIXct(paste(days, "21:00:00"), tz = "UTC"),
      open = 10, high = 10, low = 10, close = 10, volume = 1
    ),
    db_path = tempfile(fileext = ".duckdb")
  )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_exp <- ledgr_experiment(dense, hold, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  testthat::expect_null(dense_exp$availability)
  testthat::expect_null(dense_exp$valuation_policy)
  bt_dense <- ledgr_run(dense_exp, run_id = "dense_no_default")
  on.exit(close(bt_dense), add = TRUE)
  testthat::expect_null(bt_dense$config$availability)
  testthat::expect_identical(ledgr_valuation_summary(bt_dense)$valuation_state, "not_applicable")
})
