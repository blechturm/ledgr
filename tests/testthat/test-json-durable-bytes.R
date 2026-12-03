# Canonical JSON: the durable byte format and the identity built on it.
# contracts.md#contract-json-durable-bytes
#
# Independent reference: literal bytes written from the contract's format
# rules (sorted keys, whole doubles with a decimal suffix, shortest
# round-trippable doubles, UTC instants, null for missing values).

test_that("canonical JSON writes the contracted literal bytes", {
  cases <- list(
    list(42L, "42"),
    list(list(x = 1.0), "{\"x\":1.0}"),
    list(list(x = pi), "{\"x\":3.141592653589793}"),
    list(list(x = .Machine$double.xmax / 1e10), "{\"x\":1.7976931348623157e298}"),
    list(list(cash_delta = -100, position_delta = 1, realized_pnl = NULL),
         "{\"cash_delta\":-100.0,\"position_delta\":1.0,\"realized_pnl\":null}"),
    list(list(x = "line1\n\"quote\""), "{\"x\":\"line1\\n\\\"quote\\\"\"}"),
    list(list(ts = as.POSIXct("2026-01-01 12:34:56", tz = "UTC")), "{\"ts\":\"2026-01-01T12:34:56Z\"}"),
    list(list(z = 1, a = list(b = 2, a = 1)), "{\"a\":{\"a\":1.0,\"b\":2.0},\"z\":1.0}"),
    list(list(x = list()), "{\"x\":[]}")
  )
  for (case in cases) {
    expect_identical(as.character(ledgr:::canonical_json(case[[1L]])), case[[2L]])
  }
  # A missing, infinite or undefined number has no identity; it refuses
  # instead of silently writing null.
  for (x in c(NA_real_, Inf, -Inf, NaN)) {
    expect_error(ledgr:::canonical_json(list(x = x)), class = "ledgr_config_non_finite")
  }
})

test_that("keys sort by radix order whatever the collation locale", {
  # Radix order is byte order: "B_key" < "_key" < "a_key". A locale such as
  # en_US orders "_key" first and puts "a_key" before "B_key".
  params <- list(a_key = 1L, B_key = 2L, `_key` = 3L)
  expected <- "{\"strategy_params\":{\"B_key\":2,\"_key\":3,\"a_key\":1}}"
  old <- Sys.getlocale("LC_COLLATE")
  on.exit(Sys.setlocale("LC_COLLATE", old), add = TRUE)
  results <- list()
  for (locale in c("C", "en_US.UTF-8", "en-US", "English_United States.utf8")) {
    if (!nzchar(suppressWarnings(Sys.setlocale("LC_COLLATE", locale)))) next
    results[[locale]] <- list(order = sort(names(params)),
                              json = as.character(ledgr:::canonical_json(list(strategy_params = params))))
  }
  expect_true("C" %in% names(results))
  # At least one locale on this machine sorts differently from C, so the check
  # is real; CI provisions such a locale on Linux and Windows.
  other <- Filter(function(r) !identical(r$order, results$C$order), results)
  expect_gte(length(other), 1L)
  for (r in results) expect_identical(r$json, expected)
})

test_that("a config's JSON and hash do not depend on the order its fields were written in", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12), BBB = c(20, 21, 22))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
                                 opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, params = list(z = 1, a = 2), run_id = "order")
  cfg <- unclass(bt$config)
  close(bt)

  # The same config with its top-level fields and its strategy parameters
  # written in reverse order.
  shuffled <- cfg[rev(names(cfg))]
  shuffled$strategy_params <- rev(cfg$strategy_params)
  expect_identical(names(shuffled$strategy_params), rev(names(cfg$strategy_params)))
  expect_identical(ledgr:::canonical_json(shuffled), ledgr:::canonical_json(cfg))
  expect_identical(ledgr:::config_hash(shuffled), ledgr:::config_hash(cfg))

  # Instrument order is content, not field order: reversing it changes both.
  reordered <- cfg
  reordered$universe$instrument_ids <- rev(cfg$universe$instrument_ids)
  expect_false(identical(ledgr:::canonical_json(reordered), ledgr:::canonical_json(cfg)))
  expect_false(identical(ledgr:::config_hash(reordered), ledgr:::config_hash(cfg)))
})

test_that("the nested reader keeps singleton arrays as arrays and the config reader unboxes them", {
  text <- "{\"cash_delta\":-100.0,\"fills\":[{\"qty\":1.0}],\"singleton\":[\"x\"]}"
  nested <- ledgr:::ledgr_json_read_nested(text)
  expect_type(nested$fills, "list")
  expect_s3_class(nested$singleton, "AsIs")
  config <- ledgr:::ledgr_json_read_config(text)
  expect_type(config$fills, "list")
  expect_identical(config$singleton, "x")
  expect_identical(config$cash_delta, -100)
})
