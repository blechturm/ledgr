# contracts.md#contract-execution-identity
# contracts.md#contract-json-durable-bytes
# contracts.md#contract-strategy-outputs
#
# Reference: literal values, recorded fixtures and independent arithmetic.
# Invariant: identity, ordering and persistence relations on the stated inputs.
#
# Not tested here: snapshot content roots (test-snapshot-identity.R);
# fold accounting (test-fold-accounting.R).


ledgr_test_timing_model <- function() {
  timing <- ledgr_timing_next_open()
  list(
    timing_schema_version = timing$timing_schema_version,
    type_id = timing$type_id,
    version = timing$version,
    args = timing$args
  )
}

ledgr_test_cost_config <- function(cost_model = ledgr_cost_zero()) {
  ledgr_test_cost_identity(cost_model)
}

ledgr_test_current_config <- function(config) {
  config$identity_rule_version <- 6L
  config$history <- ledgr:::ledgr_history_policy_identity(ledgr_history_policy())
  config$risk_chain <- ledgr:::ledgr_config_risk_identity()
  config$corporate_actions <- ledgr:::ledgr_corporate_action_policy_identity(
    ledgr_corporate_actions_research()
  )
  config$strategy_state <- ledgr:::ledgr_strategy_state_identity(
    ledgr:::ledgr_strategy_state_normalize(list(), list())
  )
  config
}

ledgr_test_cost_identity <- function(cost_model = ledgr_cost_zero()) {
  list(
    cost_model_hash = ledgr:::ledgr_cost_model_hash(cost_model),
    cost_plan_json = ledgr:::ledgr_cost_plan_json(cost_model)
  )
}

testthat::test_that("Canonical JSON preserves literal bytes, key order and reader shapes", {
  ledgr_test_claim("LCL-1401", block = "LTB-1401",
    rule = "contract-json-durable-bytes", kind = "reference")
  fixtures <- list(
    scalar_int = list(value = 42L, expected = "42"),
    numeric_integer_lookalike = list(value = list(x = 1.0), expected = "{\"x\":1.0}"),
    numeric_irrational = list(value = list(x = pi), expected = "{\"x\":3.141592653589793}"),
    numeric_exponent = list(
      value = list(x = .Machine$double.xmax / 1e10),
      expected = "{\"x\":1.7976931348623157e298}"
    ),
    meta_fill = list(
      value = list(cash_delta = -100, position_delta = 1, realized_pnl = NULL),
      expected = "{\"cash_delta\":-100.0,\"position_delta\":1.0,\"realized_pnl\":null}"
    ),
    string_escape = list(
      value = list(x = "line1\n\"quote\""),
      expected = "{\"x\":\"line1\\n\\\"quote\\\"\"}"
    ),
    posixt = list(
      value = list(ts = as.POSIXct("2026-01-01 12:34:56", tz = "UTC")),
      expected = "{\"ts\":\"2026-01-01T12:34:56Z\"}"
    ),
    nested_sorted = list(
      value = list(z = 1, a = list(b = 2, a = 1)),
      expected = "{\"a\":{\"a\":1.0,\"b\":2.0},\"z\":1.0}"
    )
  )

  for (fixture in fixtures) {
    testthat::expect_identical(
      as.character(ledgr:::canonical_json(fixture$value)),
      fixture$expected
    )
  }

  nested_json <- "{\"cash_delta\":-100.0,\"position_delta\":1.0,\"fills\":[{\"qty\":1.0}],\"singleton\":[\"x\"]}"
  nested <- ledgr:::ledgr_json_read_nested(nested_json)
  testthat::expect_type(nested, "list")
  testthat::expect_type(nested$fills, "list")
  testthat::expect_s3_class(nested$singleton, "AsIs")

  config <- ledgr:::ledgr_json_read_config(nested_json)
  testthat::expect_type(config, "list")
  testthat::expect_type(config$fills, "list")
  testthat::expect_false(inherits(config$singleton, "AsIs"))
  testthat::expect_identical(config$singleton, "x")

  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg1 <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("B", "A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-10T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "buy_and_hold", params = list(z = 1, a = 2))
  )
  cfg1 <- ledgr_test_current_config(cfg1)

  cfg2 <- list(
    strategy = list(params = list(a = 2, z = 1), id = "buy_and_hold"),
    cost_model = cost_cfg,
    timing_model = ledgr_test_timing_model(),
    backtest = list(
      initial_cash = 1000,
      pulse = "EOD",
      end_ts_utc = "2020-01-10T00:00:00Z",
      start_ts_utc = "2020-01-01T00:00:00Z"
    ),
    universe = list(instrument_ids = c("B", "A")),
    engine = list(tz = "UTC", seed = 1L),
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    db_path = "db.duckdb"
  )
  cfg2 <- ledgr_test_current_config(cfg2)

  j1 <- ledgr:::canonical_json(cfg1)
  j2 <- ledgr:::canonical_json(cfg2)
  testthat::expect_identical(j1, j2)

  h1 <- ledgr:::config_hash(cfg1)
  h2 <- ledgr:::config_hash(cfg2)
  testthat::expect_identical(h1, h2)

  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg1 <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A", "B")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-02T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "x")
  )
  cfg1 <- ledgr_test_current_config(cfg1)

  cfg2 <- cfg1
  cfg2$universe$instrument_ids <- c("B", "A")

  testthat::expect_false(identical(ledgr:::canonical_json(cfg1), ledgr:::canonical_json(cfg2)))
  testthat::expect_false(identical(ledgr:::config_hash(cfg1), ledgr:::config_hash(cfg2)))
})

testthat::test_that("core indicator fingerprints remain stable", {
  ledgr_test_claim("LCL-1415", block = "LTB-1410",
    rule = "contract-execution-identity", kind = "reference")
  testthat::skip_if(
    requireNamespace("covr", quietly = TRUE) && covr::in_covr(),
    "Core fingerprint pins are normal-runtime invariants; covr instruments closures."
  )

  local_fn <- function(x) stats::median(x, na.rm = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }

  pins <- c(
    sma_20 = "722be865c97f7cc5d2aa85b95d7ceef74959da6c754d643cde2063ed5d0366a0",
    ema_20 = "74dfc14203e87304e4a819c47f4ae45cc743723b940e3f6022bd5dd33d655fe9",
    rsi_14 = "bc3a58bbd1657d24ebb73b2b8141e392a8989c0391677b0b0a9865773e72e092",
    return_5 = "d3feff6aeb660729888928583c4cf36150a66dba0053ab944783e064f090d9cb",
    adapter_r = "1db65a21158519f20fed668b45dcedf54cd076c94af7f3c8fb7789dadc675508",
    strategy_fn = "bf2bef3c9c4540717f9165a987e62d35033f4af3c706f22014e5ae78ff6393c8",
    feature_engine = "09e7379dc0edb47e0c77a427624d3d467a56653709000494a8ae8419d03ba40d"
  )

  observed <- c(
    sma_20 = ledgr:::ledgr_indicator_fingerprint(ledgr_ind_sma(20)),
    ema_20 = ledgr:::ledgr_indicator_fingerprint(ledgr_ind_ema(20)),
    rsi_14 = ledgr:::ledgr_indicator_fingerprint(ledgr_ind_rsi(14)),
    return_5 = ledgr:::ledgr_indicator_fingerprint(ledgr_ind_returns(5)),
    adapter_r = ledgr:::ledgr_indicator_fingerprint(
      ledgr_adapter_r(local_fn, id = "median_close", requires_bars = 3)
    ),
    strategy_fn = ledgr:::ledgr_function_fingerprint(
      strategy,
      include_captures = FALSE,
      label = "`strategy`",
      allow_rng = TRUE
    ),
    feature_engine = ledgr:::ledgr_feature_engine_version()
  )

  testthat::expect_identical(observed, pins)
  testthat::expect_identical(ledgr_feature_id(list(
    ledgr_ind_sma(20),
    ledgr_ind_ema(20),
    ledgr_ind_rsi(14),
    ledgr_ind_returns(5)
  )), c("sma_20", "ema_20", "rsi_14", "return_5"))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("TTR indicator fingerprints remain stable by TTR version", {
  ledgr_test_claim("LCL-1416", block = "LTB-1411",
    rule = "contract-execution-identity", kind = "reference")
  testthat::skip_if(
    requireNamespace("covr", quietly = TRUE) && covr::in_covr(),
    "TTR fingerprint pins are normal-runtime invariants; covr instruments closures."
  )

  testthat::skip_if_not_installed("TTR")
  testthat::skip_if_not(
    identical(as.character(utils::packageVersion("TTR")), "0.24.4"),
    "TTR fingerprint pins are version-conditional and recorded for TTR 0.24.4."
  )

  observed <- c(
    ttr_rsi_14 = ledgr:::ledgr_indicator_fingerprint(
      ledgr_ind_ttr("RSI", input = "close", n = 14)
    ),
    ttr_bbands_up_20 = ledgr:::ledgr_indicator_fingerprint(
      ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20)
    )
  )
  pins <- c(
    ttr_rsi_14 = "8670b3cd92078b67319bda000591f3d8bc0c176d229fcc6310aadc590501eae6",
    ttr_bbands_up_20 = "fb7649a1cb8d1c2668d0a98ff637e8797367f8299c8ea0136c26301222324aae"
  )

  testthat::expect_identical(observed, pins)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("identity JSON is locale-independent across processes", {
  ledgr_test_claim("LCL-0264", block = "LTB-0266",
    rule = "contract-json-durable-bytes", kind = "invariant")
  testthat::expect_identical(
    as.character(ledgr:::canonical_json(list(
      strategy_params = list(lookback = 60L, n = 20L)
    ))),
    '{"strategy_params":{"lookback":60,"n":20}}'
  )
  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(
    ".libPaths(c(Sys.getenv('R_LIBS_USER'), .libPaths()))",
    paste0(".libPaths(", paste(deparse(.libPaths()), collapse = ""), "); library(ledgr)"),
    "active <- suppressWarnings(Sys.setlocale('LC_COLLATE', commandArgs(TRUE)[[2L]]))",
    "if (is.na(active) || !nzchar(active)) { cat('LEDGR_LOCALE_UNAVAILABLE\\n'); quit(save = 'no') }",
    "keys <- c('a_key', 'B_key', '_key')",
    "params <- stats::setNames(list(1L, 2L, 3L), keys)",
    "config <- list(identity_rule_version = 6L, data = list(snapshot_id = 'local', snapshot_hash = 'hash'), risk_chain = list(risk_chain_hash = 'risk', risk_plan_json = '{}'), history = ledgr:::ledgr_history_policy_identity(ledgr_history_policy()), strategy = list(params = params))",
    "cat(paste0('LEDGR_ACTIVE=', active, '\\n'))",
    "cat(paste0('LEDGR_ORDER=', paste(order(keys), collapse = ','), '\\n'))",
    "cat(paste0('LEDGR_JSON=', unname(ledgr:::canonical_json(list(strategy_params = params))), '\\n'))",
    "cat(paste0('LEDGR_HASH=', ledgr:::config_hash(config), '\\n'))"
  ), script, useBytes = TRUE)
  run_locale <- function(locale) {
    output <- suppressWarnings(ledgr_test_system2(
      file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(script), shQuote(root), shQuote(locale)),
      stdout = TRUE,
      stderr = TRUE
    ))
    if (any(output == "LEDGR_LOCALE_UNAVAILABLE")) return(NULL)
    field <- function(prefix) {
      hit <- output[startsWith(output, prefix)]
      if (length(hit) != 1L) return(NA_character_)
      substring(hit, nchar(prefix) + 1L)
    }
    list(
      active = field("LEDGR_ACTIVE="),
      order = field("LEDGR_ORDER="),
      json = field("LEDGR_JSON="),
      hash = field("LEDGR_HASH=")
    )
  }
  c_result <- run_locale("C")
  testthat::expect_false(is.null(c_result))
  candidates <- c(
    "en_US.UTF-8", "English_United States.1252",
    "English_United States.utf8", "de_AT.UTF-8",
    "German_Germany.1252"
  )
  other <- NULL
  for (candidate in candidates) {
    result <- run_locale(candidate)
    if (!is.null(result) && !identical(result$order, c_result$order)) {
      other <- result
      break
    }
  }
  testthat::expect_false(is.null(other))
  testthat::expect_identical(other$json, c_result$json)
  testthat::expect_identical(other$hash, c_result$hash)
})

testthat::test_that("scalar helpers enter feature-engine identity", {
  ledgr_test_claim("LCL-0105", block = "LTB-0105",
    rule = "contract-execution-identity", kind = "reference")
  baseline <- ledgr:::ledgr_feature_engine_version()
  changed_window <- local({
    testthat::local_mocked_bindings(
      ledgr_history_feature_window = function(...) -1,
      .package = "ledgr"
    )
    ledgr:::ledgr_feature_engine_version()
  })
  changed_normalizer <- local({
    testthat::local_mocked_bindings(
      ledgr_normalize_feature_scalar_output = function(...) -2,
      .package = "ledgr"
    )
    ledgr:::ledgr_feature_engine_version()
  })

  testthat::expect_false(identical(changed_window, baseline))
  testthat::expect_false(identical(changed_normalizer, baseline))
})

testthat::test_that("top-n ties break in C-locale order under any collation", {
  ledgr_test_claim("LCL-0227", block = "LTB-0229",
    rule = "contract-strategy-outputs", kind = "reference")
  ids <- c("b2", "B1", "a3", "A4")
  signal <- ledgr_signal(stats::setNames(rep(1, 4), ids), origin = "tie")
  old <- Sys.getlocale("LC_COLLATE")
  on.exit(suppressWarnings(Sys.setlocale("LC_COLLATE", old)), add = TRUE)
  picked <- list()
  for (locale in c("C", "English_United States.1252", "en_US.UTF-8")) {
    if (!nzchar(suppressWarnings(Sys.setlocale("LC_COLLATE", locale)))) next
    selection <- ledgr_select_top(signal, 2)
    picked[[locale]] <- selection
  }
  testthat::expect_gte(length(picked), 2L)
  for (p in picked) testthat::expect_identical(sort(p, method = "radix"), c("A4", "B1"))
})
