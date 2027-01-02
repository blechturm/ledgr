# contracts.md#contract-execution-identity
# Independent XDR body using base R. Explicit field order, typed missing
# and absent fields, mixed integer and double, and a UTF-8 character.
test_that("execution envelopes preserve typed bytes and the declared key order", {
  x <- list(z = intToUtf8(233L), a = list(1L, 1, NA_real_, NULL))
  body <- function(domain, value, version = 1L) {
    serialize(list(domain, version, value), NULL, xdr = TRUE, version = 2L)[-(1:14)]
  }
  sha <- function(bytes) digest::digest(bytes, algo = "sha256", serialize = FALSE)
  pinned <- paste0(
    "00000013000000030000001000000001000400090000000a6c656467722e636f73740000000d0000000100000001",
    "000002130000000200000013000000040000000d00000001000000010000000e000000013ff0000000000000",
    "0000000e000000017ff00000000007a2000000fe00000010000000010000800900000002c3a900000402",
    "0000000100040009000000056e616d6573000000100000000200040009000000016100040009000000017a000000fe")
  b <- body("ledgr.cost", rev(x))
  expect_identical(paste(as.character(b), collapse = ""), pinned)
  expect_identical(ledgr:::ledgr_record_hash("ledgr.cost", x), sha(b))
  expect_false(identical(ledgr:::ledgr_record_hash("ledgr.cost", list(a = rev(x$a), z = x$z)), sha(b)))
  expect_identical(ledgr:::ledgr_strategy_component(x), sha(body("ledgr.strategy_component", rev(x), 2L)))
  expect_identical(ledgr:::ledgr_strategy_digest(x), sha(body("ledgr.strategy", rev(x), 2L)))
  candidate <- list(alias_map_hash = "a", candidate_schema_version = "v5", cost_model_hash = "c",
    execution_seed = NA_integer_, feature_params_hash = "f", feature_set_hash = NULL,
    metric_context_hash = "m", params_hash = "p", risk_chain_hash = "r", sizing = NULL,
    strategy_hash = "s", strategy_schedule = NULL)
  expect_identical(ledgr:::ledgr_walk_forward_candidate_key("p", "f", "s", NA_character_, "a", "m", "c", "r"),
                   sha(body("ledgr.walk_candidate", candidate)))
  session <- list(cost_model_hash = "c", experiment_hash = "e", fold_list_hash = "f",
    ledgr_version = "recorded", master_seed = NULL, metric_context_hash = "m", no_selection = NULL,
    opening_state_policy = "carry_test_state", param_grid_hash = "g", risk_chain_hash = "r",
    selection_rule_hash = "a", snapshot_hash = "s", walk_forward_schema_version = "v4")
  id <- sha(body("ledgr.walk_session", session))
  expect_identical(ledgr:::ledgr_walk_forward_session_id("s", "e", "g", "f", "a", "m", "c", "r",
    ledgr_version = "recorded"), id)
  session$no_selection <- session$walk_forward_schema_version <- NULL
  session$master_seed <- NA_integer_
  row <- data.frame(session, session_id = id)
  verify <- function(x, key = id, policy = "fail") {
    ledgr:::ledgr_walk_forward_verify_header(x, key, list(no_selection = policy))
  }
  expect_true(verify(row))
  expect_error(verify(row, "elsewhere"), class = "ledgr_walk_forward_invalid_session")
  expect_error(verify(row, policy = "previous"), class = "ledgr_walk_forward_invalid_session")
  for (field in names(row)) {
    bad <- row
    bad[[field]] <- switch(field, master_seed = 42L, opening_state_policy = "flat_test_state", "different")
    expect_error(verify(bad), class = "ledgr_walk_forward_invalid_session", label = field)
  }
})

test_that("copied runs retain ordered input fields, values and independent bindings", {
  original <- tempfile(fileext = ".duckdb")
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    snapshot_id = "book", db_path = original)
  # A TTR-free second indicator declaring three ordered fields, so the case
  # runs without Suggests. The TTR adapter's own hlc declaration is witnessed
  # in test-context-ttr-adapter.R.
  typical <- ledgr::ledgr_indicator("typical_price", function(window) (window$high + window$low + window$close) / 3,
    requires_bars = 1, history_class = "bounded", required_fields = c("high", "low", "close"))
  ex <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$q),
    features = list(ledgr::ledgr_ind_sma(2), typical),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_fixed_fee(0.125),
    metric_context = ledgr::ledgr_metric_crypto())
  bt <- ledgr::ledgr_run(ex, params = list(q = 1L), run_id = "typed")
  cfg <- bt$config
  expect_false("db_path" %in% names(cfg))
  expect_false("snapshot_db_path" %in% names(cfg$data))
  expect_identical(ledgr::ledgr_run_info(snapshot, "typed")$config, cfg)
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
  expect_true(file.copy(original, path))
  expect_true(file.rename(original, paste0(original, ".away")))
  checksum <- function() digest::digest(file = path, algo = "sha256")
  before <- checksum()
  local({
    s <- ledgr::ledgr_snapshot_open(path, "book")
    on.exit(ledgr::ledgr_snapshot_close(s))
    reopened <- ledgr::ledgr_run_open(s, "typed")
    expect_identical(reopened$config, cfg)
    close(reopened)
    expect_identical(ledgr::ledgr_run_info(s, "typed")$config, cfg)
    testthat::local_mocked_bindings(ledgr_parameter_read = function(...) stop("payload opened"),
                                     .package = "ledgr")
    expect_identical(ledgr::ledgr_run_list(s)$run_id, "typed")
  })
  expect_identical(checksum(), before)
  s <- ledgr::ledgr_snapshot_open(path, "book")
  on.exit(ledgr::ledgr_snapshot_close(s))
  con <- ledgr:::get_connection(s)
  # LDG-3405. Losing all three bindings must not silently change calendars.
  copied <- ledgr::ledgr_run_open(s, "typed")
  expect_identical(ledgr::ledgr_metric_context(copied)$calendar$bars_per_year, 365)
  keys <- DBI::dbGetQuery(con, "SELECT context_binding, metric_context_hash, metric_context_version FROM runs")
  DBI::dbExecute(con, "UPDATE runs SET context_binding = NULL, metric_context_hash = NULL, metric_context_version = NULL")
  expect_error(ledgr::ledgr_metric_context(copied), class = "ledgr_invalid_metric_context")
  expect_error(ledgr::ledgr_compute_metrics(copied), class = "ledgr_invalid_metric_context")
  expect_no_error(ledgr::ledgr_compute_metrics(copied, metric_context = ledgr::ledgr_metric_crypto()))
  close(copied)
  DBI::dbExecute(con, "UPDATE runs SET context_binding = ?, metric_context_hash = ?, metric_context_version = ?",
                 params = unname(as.list(keys)))
  fields <- DBI::dbGetQuery(con, "SELECT required_fields FROM run_features ORDER BY feature_id")
  expect_identical(fields$required_fields, list("close", c("high", "low", "close")))
  for (bad in c("[]", "['high','close']", "['high','low','close','close']", "['other']", "[NULL]",
                "['low','high','close']")) {
    DBI::dbExecute(con, paste("UPDATE run_features SET required_fields =", bad, "WHERE feature_id <> 'sma_2'"))
    expect_error(ledgr::ledgr_run_open(s, "typed"), class = "ledgr_invalid_run")
    expect_error(ledgr::ledgr_run_info(s, "typed"), class = "ledgr_invalid_run")
  }
  DBI::dbExecute(con, "UPDATE run_features SET required_fields = ['high','low','close'] WHERE feature_id <> 'sma_2'")
  DBI::dbExecute(con, "UPDATE parameter_nodes SET size = 0 WHERE owner_kind = 'run_record' AND role = 'config' AND node = 1")
  expect_error(ledgr::ledgr_run_open(s, "typed"), class = "ledgr_invalid_run")
  expect_identical(ledgr::ledgr_run_list(s)$run_id, "typed")
})
