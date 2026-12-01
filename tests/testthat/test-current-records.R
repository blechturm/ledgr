# Stored configuration identity and current-only readers.
# contracts.md#contract-execution-identity
# Reference: literal versioned payloads, configuration hashes and reader values.
# Negative: invalid records, absent telemetry and absent strategy provenance.
# Not tested here: fold admission (test-fold-entry.R) or publication
# (test-fold-publication.R).

history_foundation_snapshot <- function(history_policy = ledgr_history_policy()) {
    sessions <- history_foundation_sessions()
    membership <- ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = as.POSIXct("2020-01-02 14:30:00",
        tz = "UTC"), knowledge_time = as.POSIXct("2020-01-02 14:30:00", tz = "UTC"), member = TRUE, source = "fixture",
        stringsAsFactors = FALSE), universe_id = "research")
    facts <- ledgr_facts(sessions, membership)
    pulses <- sessions$rows$session_close
    bars <- data.frame(instrument_id = "AAA", ts_utc = pulses, open = 100 + seq_along(pulses), high = 101 + seq_along(pulses),
        low = 99 + seq_along(pulses), close = 100 + seq_along(pulses), volume = 1000, stringsAsFactors = FALSE)
    snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"), facts = facts,
        price_basis = "split_adjusted")
    strategy <- function(ctx, params) ctx$hold()
    experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, universe = ledgr_universe_members("research"),
        cost_model = ledgr_cost_zero(), history_policy = history_policy)
    list(snapshot = snapshot, experiment = experiment, sessions = sessions)
}

context_config <- function(exp) {
  ledgr:::ledgr_walk_forward_base_config(exp, ledgr:::ledgr_precompute_snapshot_meta(exp$snapshot))
}

history_foundation_sessions <- function(timezone = "America/New_York", venue_id = "XNYS") {
    dates <- as.Date("2020-01-02") + 0:5
    ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
        knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), stringsAsFactors = FALSE), venue_id = venue_id,
        timezone = timezone)
}

testthat::test_that("stored record readers are current-only", {
  ledgr_test_claim("LCL-0262", block = "LTB-0264", rule = "contract-execution-identity", kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  current <- list(identity_rule_version = 6L, data = list(snapshot_id = "local-id", snapshot_hash = "content-hash"),
      risk_chain = ledgr:::ledgr_config_risk_identity(), history = ledgr:::ledgr_history_policy_identity(ledgr_history_policy()))
  payload <- ledgr:::config_hash_payload(current)
  testthat::expect_null(payload$data$snapshot_id)
  testthat::expect_identical(payload$data$snapshot_hash, "content-hash")
  missing_rule <- current
  missing_rule$identity_rule_version <- NULL
  testthat::expect_error(ledgr:::config_hash_payload(missing_rule), class = "ledgr_invalid_config")
  missing_hash <- current
  missing_hash$data$snapshot_hash <- NULL
  testthat::expect_error(ledgr:::config_hash_payload(missing_hash), class = "ledgr_invalid_config")
  for (wrong_type in list(2, "2")) {
      wrong_rule <- current
      wrong_rule$identity_rule_version <- wrong_type
      testthat::expect_error(ledgr:::config_hash_payload(wrong_rule), class = "ledgr_invalid_config")
  }
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:2), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  config <- ledgr:::ledgr_config(snapshot = snapshot, universe = "AAA", strategy = function(ctx, params) ctx$flat(),
      backtest = ledgr:::ledgr_backtest_config(start = snapshot$metadata$start_date, end = snapshot$metadata$end_date,
          initial_cash = 1000), cost_model_hash = ledgr:::ledgr_cost_model_hash(ledgr_cost_zero()), cost_plan_json = ledgr:::ledgr_cost_plan_json(ledgr_cost_zero()),
      db_path = db_path)
  round_trip <- ledgr:::ledgr_json_read_config(ledgr:::canonical_json(config))
  invalid_configs <- list(missing_identity_rule = function(x) {
      x$identity_rule_version <- NULL
      x
  }, old_identity_rule = function(x) {
      x$identity_rule_version <- 1L
      x
  }, prior_identity_rule = function(x) {
      x$identity_rule_version <- 2L
      x
  }, preceding_identity_rule = function(x) {
      x$identity_rule_version <- 3L
      x
  }, former_identity_rule = function(x) {
      x$identity_rule_version <- 4L
      x
  }, retired_identity_rule = function(x) {
      x$identity_rule_version <- 5L
      x
  }, double_identity_rule = function(x) {
      x$identity_rule_version <- 2
      x
  }, character_identity_rule = function(x) {
      x$identity_rule_version <- "2"
      x
  }, missing_snapshot_hash = function(x) {
      x$data$snapshot_hash <- NULL
      x
  }, missing_risk = function(x) {
      x$risk_chain <- NULL
      x
  }, missing_corporate_actions = function(x) {
      x$corporate_actions <- NULL
      x
  }, missing_history = function(x) {
      x$history <- NULL
      x
  })
  for (mutate in invalid_configs) {
      testthat::expect_error(ledgr:::validate_ledgr_config(mutate(config)), class = "ledgr_invalid_config")
  }
  old_policy <- config
  old_policy$corporate_actions$policy_schema_version <- 1L
  testthat::expect_error(ledgr:::validate_ledgr_config(old_policy), class = "ledgr_policy_schema_mismatch")
  bad_valuation <- config
  bad_valuation$availability <- list(active = TRUE, declared_families = "sessions", valuation_policy = unclass(ledgr_valuation_stale()),
      provider_version = ledgr:::ledgr_availability_provider_version(), execution_timing_version = 2L, universe_rule = NULL)
  bad_valuation$availability$valuation_policy$exhausted <- "bogus"
  testthat::expect_error(ledgr:::validate_ledgr_config(bad_valuation), "`valuation_policy` must be created by `ledgr_valuation_stale()`.",
      class = "ledgr_invalid_valuation_policy", fixed = TRUE)
  con <- ledgr:::get_connection(snapshot)
  history_substrate <- ledgr_test_config_substrate(config)
  for (case_name in "old_identity_rule") {
      run_id <- "current-only-open"
      ledgr:::ledgr_run_fold(config, run_id = run_id, control = list(max_pulses = 1L), history_substrate = history_substrate)
      stored <- DBI::dbGetQuery(con, "SELECT config_json FROM runs WHERE run_id = ?", params = list(run_id))$config_json[[1L]]
      record <- invalid_configs[[case_name]](ledgr:::ledgr_json_read_config(stored))
      DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = ?", params = list(as.character(ledgr:::canonical_json(record)),
          run_id))
      testthat::expect_error(ledgr:::ledgr_run_config(config, run_id = run_id, history_substrate = history_substrate),
          class = "ledgr_invalid_config", info = case_name)
      DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = ?", params = list(stored, run_id))
  }
  ledgr_run_config(config, run_id = "current-only-open", history_substrate = history_substrate)
  current_info <- ledgr_run_info(snapshot, "current-only-open")
  testthat::expect_identical(current_info$telemetry_missing, FALSE)
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = 'current-only-open'")
  missing_info <- ledgr_run_info(snapshot, "current-only-open")
  testthat::expect_identical(missing_info$telemetry_missing, TRUE)
  testthat::expect_identical(missing_info$elapsed_sec, NA_real_)
  original_json <- DBI::dbGetQuery(con, "SELECT config_json FROM runs WHERE run_id = 'current-only-open'")$config_json[[1L]]
  for (case_name in c("missing_risk", "missing_corporate_actions")) {
      record <- invalid_configs[[case_name]](ledgr:::ledgr_json_read_config(original_json))
      DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = 'current-only-open'", params = list(as.character(ledgr:::canonical_json(record))))
      testthat::expect_error(ledgr_run_open(snapshot, "current-only-open"), class = "ledgr_invalid_run")
  }
  DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = 'current-only-open'", params = list(original_json))
  DBI::dbExecute(con, "DELETE FROM run_provenance WHERE run_id = 'current-only-open'")
  testthat::expect_error(ledgr_run_strategy(snapshot, "current-only-open"), "has no strategy provenance record",
      class = "ledgr_strategy_provenance_missing", fixed = TRUE)
  local({
    legacy_retention <- ledgr:::canonical_json(list(retention_schema_version = 1L, returns = "completed", trades = "none"))
    testthat::expect_error(ledgr:::ledgr_sweep_retention_from_json(legacy_retention), class = "ledgr_sweep_schema_incompatible")
  })
})

# ledgr-test-profile: review
testthat::test_that("history policy is canonical identity input", {
  ledgr_test_claim("LCL-0285", block = "LTB-0287", rule = "contract-execution-identity", kind = "reference")
  testthat::expect_error(ledgr:::ledgr_history_policy_identity(NULL), class = "ledgr_invalid_history_policy")
  testthat::expect_null(ledgr_history_policy(price_carry = NULL)$price_carry)
  testthat::expect_null(ledgr_history_policy()$output_carry)
  testthat::expect_error(ledgr_history_policy(output_carry = 0), class = "ledgr_invalid_history_policy")
  testthat::expect_error(ledgr_history_policy(segment_limit = 1e+10), class = "ledgr_invalid_history_policy")
  fixture <- history_foundation_snapshot()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  default <- list(config = context_config(fixture$experiment))

  disabled_exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), fixture$snapshot, fixture$experiment$strategy,
      universe = ledgr_universe_members("research"), cost_model = ledgr_cost_zero(), history_policy = ledgr_history_policy(price_carry = NULL))
  disabled <- list(config = context_config(disabled_exp))

  testthat::expect_identical(default$config$identity_rule_version, 6L)
  testthat::expect_false(identical(config_hash(default$config), config_hash(disabled$config)))
  repeated <- list(config = context_config(fixture$experiment))

  testthat::expect_identical(config_hash(default$config), config_hash(repeated$config))
  omitted_exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), fixture$snapshot, fixture$experiment$strategy,
      universe = ledgr_universe_members("research"), cost_model = ledgr_cost_zero())
  omitted <- list(config = context_config(omitted_exp))

  testthat::expect_identical(config_hash(default$config), config_hash(omitted$config))
  for (field in c("axis_rule_version", "cutoff_rule_version", "treatment_rule_version")) {
      changed <- default$config
      changed$history[[field]] <- changed$history[[field]] + 1L
      testthat::expect_false(identical(config_hash(default$config), config_hash(changed)), info = field)
      testthat::expect_error(ledgr:::validate_ledgr_config(changed), class = "ledgr_history_identity_mismatch", info = field)
  }
  assumed <- default$config
  declared <- default$config
  assumed$data$price_basis <- NULL
  declared$data$price_basis <- "split_adjusted"
  testthat::expect_false(identical(config_hash(assumed), config_hash(declared)))
  output <- ledgr_history_policy(output_carry = 2L)
  testthat::expect_identical(output$price_carry, 5L)
  testthat::expect_identical(output$output_carry, 2L)
  strict <- ledgr_history_policy(price_carry = NULL, output_carry = NULL)
  testthat::expect_false(identical(ledgr:::ledgr_history_policy_identity(strict), ledgr:::ledgr_history_policy_identity(output)))
  testthat::expect_false("workers" %in% names(default$config))
  testthat::expect_false("resources" %in% names(default$config))
  for (policy in list(ledgr_history_policy(output_carry = 2L), ledgr_history_policy(segment_limit = 100L))) {
      changed <- default$config
      changed$history <- ledgr:::ledgr_history_policy_identity(policy)
      testthat::expect_false(identical(config_hash(default$config), config_hash(changed)))
  }
})

testthat::test_that("plain, uncarried and carried configuration hashes bind exact provenance", {
  ledgr_test_claim("LCL-1107", block = "LTB-1106", rule = "contract-execution-identity", kind = "reference")
  dates <- as.Date("2020-01-01") + 0:2
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", dates))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
  first <- list(config = context_config(exp))
  second <- list(config = context_config(exp))
  plain <- first$config
  testthat::expect_identical(config_hash(plain), config_hash(second$config))
  uncarried_null <- plain
  uncarried_null$opening$carried <- ledgr:::ledgr_opening_carried_normalize(NULL)
  uncarried_explicit <- plain
  uncarried_explicit$opening$carried <- ledgr:::ledgr_opening_carried_normalize(list(lots = NULL, pending = NULL,
      frozen = character(), position_facts = NULL))
  testthat::expect_identical(config_hash(uncarried_null), config_hash(uncarried_explicit))
  carried <- uncarried_null
  carried$opening$carried$position_facts <- list(instrument_id = "AAA", entry_at = "2020-01-01T00:00:00Z", exit_at = "")
  changed <- carried
  changed$opening$carried$position_facts$entry_at <- "2020-01-02T00:00:00Z"
  testthat::expect_false(identical(config_hash(uncarried_null), config_hash(carried)))
  testthat::expect_false(identical(config_hash(carried), config_hash(changed)))
})
