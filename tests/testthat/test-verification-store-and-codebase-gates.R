# contracts.md#contract-verification-store-and-codebase-gates
# Independent reference: literal typed marker membership for schema 134.
test_that("every version has exactly one binding of the declared type in both locales", {
  expected <- list(
    alias_map = 1L, availability_execution_timing_rule = 2L,
    availability_provider = "ledgr_availability_provider_v1",
    business_objective_schema = 1L, candidate_reproduction_key = "ledgr_candidate_reproduction_key_v5",
    candidate_seed_rule = 1L, canonical_json_rule = 1L, corporate_action_policy_schema = 2L,
    cost_schema = 1L, diagnostic_codec_rule = 3L, execution_spec = "ledgr_execution_spec_v1",
    experiment_store_schema = 134L, fact_schema = 1L, feature_history_rule = 1L,
    fold_list_schema = "v2", fold_schema = "v2", history_axis_rule = 1L,
    history_cutoff_rule = 1L, history_policy_schema = 1L, history_substrate = 1L,
    history_treatment_rule = 1L, identity_encoding_rule = 1L, identity_rule = 9L,
    metric_context = 1L, objective_criterion_schema = 1L, parameter_value_rule = 1L,
    promotion_context = "ledgr_promotion_v6", pulse_seed_rule = 2L, quantity_step_rule = 1L,
    risk_schema = 1L, saved_sweep_schema = 10L, schedule = 1L, selection_rule_schema = "v1",
    signal_mapping_rule = 1L, sizing_evidence_rule = 1L, snapshot_content_hash_rule = 5L,
    strategy_binding_rule = 1L, strategy_identity_rule = 2L, strategy_state_rule = 1L,
    sweep_filter_schema = 1L, sweep_provenance = "ledgr_provenance_v5", sweep_retention_schema = 2L,
    timing_schema = 1L, universe_rule_schema = 1L, valuation_policy_schema = 2L,
    walk_forward_candidate_schema = "v5", walk_forward_schema = "v4"
  )
  names(expected) <- paste0("ledgr_", names(expected), "_version")
  expect_identical(ledgr:::ledgr_store_format_bindings(), expected)
  names(expected)[names(expected) == "ledgr_experiment_store_schema_version"] <- "experiment_store_schema_version"
  original <- Sys.getlocale("LC_COLLATE")
  on.exit(suppressWarnings(Sys.setlocale("LC_COLLATE", original)), add = TRUE)
  orders <- character()
  for (locale in c("C", "en_US.UTF-8", "English_United States.utf8")) {
    active <- suppressWarnings(Sys.setlocale("LC_COLLATE", locale))
    if (is.na(active) || !nzchar(active)) next
    orders <- c(orders, paste(sort(c("a", "B")), collapse = ","))
    con <- disposable_connection()
    ledgr:::ledgr_create_schema(con)
    rows <- DBI::dbReadTable(con, "ledgr_schema_metadata")
    expect_identical(anyDuplicated(rows$key), 0L)
    expect_setequal(rows$key, names(expected))
    observed <- Map(function(i, s) if (is.na(i)) s else i, rows$value, rows$text_value)
    expect_identical(stats::setNames(observed, rows$key)[names(expected)], expected)
    expect_true(ledgr:::ledgr_store_assert_current(con))
  }
  expect_gte(length(unique(orders)), 2L)
})

test_that("a split run-store snapshot attachment refuses a damaged snapshot marker and detaches it", {
  snapshot_path <- tempfile(fileext = ".duckdb")
  source <- ledgr::ledgr_db_init(snapshot_path)
  DBI::dbExecute(source, "DELETE FROM ledgr_schema_metadata WHERE key = 'experiment_store_schema_version'")
  DBI::dbDisconnect(source, shutdown = TRUE)
  run_path <- tempfile(fileext = ".duckdb")
  con <- ledgr::ledgr_db_init(run_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  err <- expect_error(ledgr:::ledgr_bind_source(con, list(kind = "external", locator = snapshot_path)),
    class = "ledgr_store_rebuild_required")
  expect_identical(err$cause, "missing_marker")
  expect_equal(DBI::dbGetQuery(con,
    "SELECT COUNT(*) AS n FROM duckdb_databases() WHERE NOT internal AND database_name <> current_database()")$n, 0)
  expect_identical(nrow(DBI::dbReadTable(con, "runs")), 0L)
})

test_that("public persistent readers, runners and metadata writers all refuse a damaged store marker", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 3)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "guarded")
  on.exit(close(bt), add = TRUE)
  sid <- ledgr::ledgr_sweep_save(ledgr::ledgr_sweep(exp, data.frame(x = 1)), snapshot, sweep_id = "guarded")
  con <- disposable_connection(snapshot$db_path)
  held <- ledgr:::ledgr_store_hold(snapshot$db_path)
  on.exit(held(), add = TRUE)
  on.exit(DBI::dbExecute(con, "INSERT INTO ledgr_schema_metadata VALUES ('ledgr_schedule_version', 1, NULL, CURRENT_TIMESTAMP)"),
          add = TRUE, after = FALSE)
  DBI::dbExecute(con, "DELETE FROM ledgr_schema_metadata WHERE key = 'ledgr_schedule_version'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, sid), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run_list(snapshot), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run_info(snapshot, "guarded"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run_open(snapshot, "guarded"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_results(bt, "equity"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run_label(snapshot, "guarded", "changed"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_snapshot_open(snapshot$db_path), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run(exp, run_id = "guarded"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_snapshot_info(snapshot), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_valuation_summary(bt), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_corporate_action_summary(bt), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_state_reconstruct("guarded", con), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run_tag(snapshot, "guarded", "changed"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_run_archive(snapshot, "guarded"), class = "ledgr_store_rebuild_required")
  expect_error(ledgr::ledgr_sweep(exp, data.frame(x = 1)), class = "ledgr_store_rebuild_required")
  expect_identical(DBI::dbGetQuery(con, "SELECT label FROM runs")$label, NA_character_)
})

test_that("missing and stale staged identities refuse before candidate evaluation", {
  ledgr:::ledgr_history_worker_clear()
  on.exit(ledgr:::ledgr_history_worker_clear(), add = TRUE)
  reached <- FALSE
  testthat::with_mocked_bindings({
    expect_error(ledgr:::ledgr_sweep_worker_eval_candidate_task(list(staged_invariant_identity = "absent")),
      class = "ledgr_staged_history_mismatch")
    expect_error(ledgr:::ledgr_history_worker_take("stale"), class = "ledgr_staged_history_mismatch")
  }, ledgr_sweep_eval_candidate_task = function(...) {
    reached <<- TRUE
    stop("candidate reached")
  }, .package = "ledgr")
  expect_false(reached)
})

test_that("staged history rejects changed snapshot, policy, axis, owner and version evidence", {
  axis <- ledgr::ledgr_utc(c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z", "2020-01-03T16:00:00Z"))
  planes <- list(open = matrix(c(10, 11, 12), 1), high = matrix(c(10, 11, 12), 1),
    low = matrix(c(10, 11, 12), 1), close = matrix(c(10, 11, 12), 1), volume = matrix(rep(1000, 3), 1),
    observed = matrix(rep(TRUE, 3), 1))
  bars <- structure(list(planes = planes, duplicate = FALSE, fetched = 3L), class = "ledgr_bars")
  availability <- list(families = data.frame(family = "sessions"), sessions = data.frame(
    venue_id = "V", session_date = as.Date(axis), status = "open", session_open = axis - 6 * 3600,
    session_close = axis, knowledge_time = axis - 86400))
  config <- list(universe = list(instrument_ids = "AAA"), availability = list(universe_rule = NULL,
    valuation_policy = unclass(ledgr::ledgr_valuation_stale(1))), history_policy = ledgr::ledgr_history_policy())
  substrate <- ledgr:::ledgr_history_substrate(bars = bars, instrument_ids = "AAA", axis = axis,
    availability_data = availability, availability_config = config, snapshot_hash = "staged-snapshot")
  substrate$feature_projection <- list(feature_engine_version = "test", feature_values = list())
  identity <- ledgr:::ledgr_history_stage_identity(substrate, "owner")
  admitted <- ledgr:::ledgr_strategy_admit(function(ctx, params) ctx$flat())
  invariant <- list(exp = list(strategy = admitted$fn, strategy_admission = admitted),
    strategy_hash = admitted$identity$digest, history_substrate = substrate, pulses_posix = axis, availability_config = config,
    snapshot_hash = "staged-snapshot", staged_owner_id = "owner", staged_invariant_identity = identity)
  ledgr:::ledgr_history_worker_clear()
  on.exit(ledgr:::ledgr_history_worker_clear(), add = TRUE)
  ledgr:::ledgr_history_worker_stage(invariant, identity)
  expect_identical(ledgr:::ledgr_history_worker_take(identity)$history_substrate$snapshot_hash, "staged-snapshot")
  expect_error(ledgr:::ledgr_history_worker_take(paste0(identity, "stale")), class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$history_substrate$snapshot_hash <- "edited"
  expect_error(ledgr:::ledgr_history_worker_stage(changed, identity), class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$history_substrate$policy_identity <- "edited"
  expect_error(ledgr:::ledgr_history_worker_stage(changed, identity), class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$history_substrate$axis[[1L]] <- axis[[1L]] + 1
  expect_error(ledgr:::ledgr_history_worker_stage(changed, identity), class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$staged_owner_id <- "other-owner"
  expect_error(ledgr:::ledgr_history_worker_stage(changed, identity), class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$history_substrate$substrate_version <- substrate$substrate_version + 1L
  expect_error(ledgr:::ledgr_history_worker_stage(changed, identity), class = "ledgr_staged_history_mismatch")
})
