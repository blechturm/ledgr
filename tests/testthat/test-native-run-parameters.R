# contracts.md#contract-native-run-parameters
# contracts.md#contract-native-parameter-identity
# contracts.md#contract-native-parameter-storage
# Witnesses are actual fills, delivered arguments and independent SQL.

native_run_snapshot <- function(last = 18) {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:last))),
                                db_path = tempfile(fileext = ".duckdb"))
}

native_run_exp <- function(s, strategy, features = list()) {
  ledgr::ledgr_experiment(s, strategy, features = features,
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
}

# PARAM-1 (LDG-3397). Text identity collapsed named order and vector/list shape.
test_that("a positional decision cannot reuse a run with different ordered or typed inputs", {
  s <- native_run_snapshot(14)
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- native_run_exp(s, function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- if (is.list(params$x)) 2 else params$x[[1L]]
    targets
  })
  con <- ledgr:::get_connection(s)
  evidence <- function() {
    lapply(c("runs", "ledger_events", "parameter_owners", "parameter_nodes"),
      function(tab) DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL")))
  }
  run <- function(x, id = NULL) {
    bt <- ledgr::ledgr_run(exp, params = list(x = x), run_id = id)
    on.exit(close(bt))
    expect_identical(bt$config$params, list(x = x))
    expect_identical(ledgr::ledgr_run_info(s, bt$run_id)$params, list(x = x))
    list(id = bt$run_id, qty = ledgr::ledgr_results(bt, "fills")$qty,
         equity = tail(ledgr::ledgr_results(bt, "equity")$equity, 1L))
  }
  repeat_without_dispatch <- function(x, id) {
    testthat::local_mocked_bindings(ledgr_call_strategy_fn = function(...) stop("dispatch"),
                                    .package = "ledgr")
    run(x, id)
  }
  for (case in list(
    list("order", c(front = 1, back = 2), c(back = 2, front = 1)),
    list("container", c(1, 2), list(1, 2)),
    list("value", 3, 4)
  )) {
    id <- case[[1L]]
    a <- case[[2L]]
    b <- case[[3L]]
    original <- run(a, id)
    expected <- if (id == "value") c(3, 4) else c(1, 2)
    expect_identical(original$qty, expected[[1L]])
    before <- evidence()
    expect_identical(repeat_without_dispatch(a, id), original)
    err <- expect_error(run(b, id), class = "ledgr_run_hash_mismatch")
    expect_identical(err$differences, paste0('params[["x"]] (', id, ')'))
    expect_identical(evidence(), before)
    first <- run(a)
    second <- run(b)
    expect_false(identical(first$id, second$id))
    expect_identical(c(first$qty, second$qty), expected)
    # First fill at 11, last mark at 14.
    expect_identical(c(first$equity, second$equity), 1000 + 3 * expected)
    expect_identical(repeat_without_dispatch(b, NULL), second)
  }
})

test_that("conflicts identify typed paths without disclosing supplied values", {
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- native_run_exp(s, function(ctx, params) ctx$flat())
  a <- list(z = -0, day = as.Date("1970-01-02"), weight = 1L, extra = list(k = 1, k = "private"))
  b <- list(z = 0, day = 1, weight = 1, extra = list(k = 1, k = "secret"))
  close(ledgr::ledgr_run(exp, a, list(n = c(window = 1)), run_id = "typed"))
  err <- expect_error(ledgr::ledgr_run(exp, b, list(n = 1), run_id = "typed"),
                      class = "ledgr_run_hash_mismatch")
  expect_identical(err$differences, c('params[["day"]] (class)', 'params[["extra"]][[2]] (value)',
    'params[["weight"]] (type)', 'params[["z"]] (zero sign)', 'feature_params[["n"]] (names)'))
  expect_false(grepl("private|secret", conditionMessage(err)))
  expect_identical(1 / ledgr::ledgr_run_info(s, "typed")$params$z, -Inf)
  expect_error(ledgr::ledgr_run(exp, params = NULL), class = "ledgr_invalid_parameter_value")
  expect_error(ledgr::ledgr_run(exp, feature_params = data.frame(x = 1)),
               class = "ledgr_invalid_parameter_value")
})

test_that("a decision sensitive to each accepted scalar distinction gets a fresh run", {
  s <- native_run_snapshot(14)
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- native_run_exp(s, function(ctx, params) {
    x <- params$x
    t <- ctx$flat()
    t[["AAA"]] <- if (is.integer(x) || inherits(x, "Date") ||
                        !is.null(names(x)) || 1 / x < 0) 2 else 1
    t
  })
  run <- function(value) {
    bt <- ledgr::ledgr_run(exp, list(x = value))
    on.exit(close(bt))
    list(id = bt$run_id, qty = ledgr::ledgr_results(bt, "fills")$qty)
  }
  for (pair in list(list(1, 1L), list(0, -0), list(1, as.Date("1970-01-02")), list(1, c(a = 1)))) {
    first <- run(pair[[1L]])
    second <- run(pair[[2L]])
    expect_false(identical(first$id, second$id))
    expect_identical(c(first$qty, second$qty), c(1, 2))
  }
})

test_that("the factory, both callbacks and reopened definitions use the same constructed inputs", {
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  factory <- function(params) {
    list(ledgr::ledgr_indicator("chosen", function(window, params) params[[1L]], 1L,
      params = list(z = 9, a = params[[1L]]),
      series_fn = function(bars, params) rep(params[[1L]], nrow(bars))))
  }
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- ctx$chosen[["AAA"]] + params[[1L]]
    targets
  }
  exp <- native_run_exp(s, strategy, factory)
  a <- list(z = 7L, a = 2)
  x <- ledgr::ledgr_run(exp, a)
  on.exit(close(x), add = TRUE)
  expect_identical(ledgr::ledgr_results(x, "fills")$qty, 4)
  y <- ledgr::ledgr_run(exp, rev(a))
  on.exit(close(y), add = TRUE)
  expect_identical(x$run_id, y$run_id)
  p <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-04", params = a)
  on.exit(close(p), add = TRUE)
  expect_identical(p$chosen[["AAA"]], 2)
  opened <- ledgr::ledgr_run_open(s, x$run_id)
  on.exit(close(opened), add = TRUE)
  info <- ledgr::ledgr_run_info(s, x$run_id)
  for (cfg in list(x$config, opened$config, info$config)) {
    expect_identical(cfg$params, rev(a))
    expect_identical(cfg$feature_params, list())
    def <- cfg$features$defs[[1L]]
    expect_identical(def$params, list(a = 2, z = 9))
    expect_identical(def$params_hash, ledgr:::ledgr_parameter_hash(def$params, "indicator"))
    expect_identical(cfg$strategy_params_hash, info$strategy_params_hash)
  }
  residual <- stored_record(ledgr:::get_connection(s), x$run_id)
  expect_false(any(c("params", "feature_params", "strategy_params") %in% names(residual)))
  expect_false("params" %in% names(residual$features$defs[[1L]]))
  expect_false("config_json" %in% names(info))
  expect_identical(ledgr::ledgr_run_strategy(s, x$run_id)$strategy_params, rev(a))
  change <- native_run_exp(s, strategy, function(params) factory(list(a = 3)))
  err <- expect_error(ledgr::ledgr_run(change, a, run_id = x$run_id), class = "ledgr_run_hash_mismatch")
  expect_identical(err$differences, 'indicator params #1[["a"]] (value)')
})

test_that("driver failures retain their diagnosis and damaged strings retain their cause", {
  con <- disposable_connection()
  query <- function(sql) ledgr:::ledgr_parameter_query(con, "run", sql, list(1L))
  damaged <- expect_error(query("SELECT chr(0) AS x WHERE ? = 1"),
                          class = "ledgr_parameter_evidence_invalid")
  expect_s3_class(damaged$parent, "duckdb_error")
  expect_match(conditionMessage(damaged$parent), "null byte")
  expect_error(query("SELECT * FROM nonexistent WHERE ? = 1"), class = "duckdb_error")
  DBI::dbExecute(con, "SET memory_limit='1MB'")
  expect_error(query("SELECT * FROM range(100000) WHERE ? = 1 ORDER BY range DESC"),
               "Out of Memory", class = "duckdb_error")
})

test_that("a copied linked test restores both actual records and requires every owner", {
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- native_run_exp(s, function(ctx, params) {
    t <- ctx$flat()
    if (is.finite(ctx$sma_2[["AAA"]])) t[["AAA"]] <- params$qty
    t
  }, ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-03",
    "2020-01-04", "2020-01-06", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list(qty = 3L), feature = list(n = 2L)))
  wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
  bt <- wf$test_runs[[1L]]
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 3)
  expect_identical(bt$config$features$defs[[1L]]$id, "sma_2")
  close(bt)
  ledgr::ledgr_snapshot_close(s)
  path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(s$db_path, path))
  copy <- ledgr::ledgr_snapshot_open(path, s$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  testthat::local_mocked_bindings(ledgr_call_strategy_fn = function(...) stop("dispatch"),
                                  .package = "ledgr")
  opened <- ledgr::ledgr_walk_forward_open(copy, wf$session_id)
  extract <- function() ledgr::ledgr_candidate(opened, 1L, snapshot = copy)
  candidate <- extract()
  expect_identical(candidate$params, list(qty = 3L))
  expect_identical(candidate$feature_params, list(n = 2L))
  con <- ledgr:::get_connection(copy)
  DBI::dbExecute(con, "CREATE TEMP TABLE saved AS SELECT * FROM parameter_owners")
  for (role in c("strategy", "feature", "indicator")) {
    expect_equal(DBI::dbExecute(con, "DELETE FROM parameter_owners WHERE role = ? AND parent_id = ?",
      params = list(role, bt$run_id)), 1, tolerance = 0)
    expect_error(extract(), class = "ledgr_parameter_evidence_invalid")
    expect_error(ledgr::ledgr_run_open(copy, bt$run_id), class = "ledgr_parameter_evidence_invalid")
    DBI::dbExecute(con, "INSERT INTO parameter_owners SELECT * FROM saved WHERE role = ? AND parent_id = ?",
                   params = list(role, bt$run_id))
  }
})

test_that("feature preparation reads the concrete definitions recorded by each run route", {
  bar_snapshot <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(bar_snapshot), add = TRUE)
  session_snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)), venue_id = "V",
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(session_snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = params$qty)
  features <- ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n")))
  exp <- native_run_exp(bar_snapshot, strategy, features)
  session_exp <- native_run_exp(session_snapshot, strategy, features)
  close(ledgr::ledgr_run(exp, params = list(qty = 1), feature_params = list(n = 2L), run_id = "bar"))
  close(ledgr::ledgr_run(session_exp, params = list(qty = 1), feature_params = list(n = 3L), run_id = "session"))

  grid <- ledgr::ledgr_grid_named(four = list(strategy = list(qty = 1), feature = list(n = 4L)))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  close(ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, 1L), run_id = "promotion"))
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09",
    train_window = "4 days", test_window = "4 days")
  wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
  bt <- wf$test_runs[[1L]]
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  for (case in list(list(bar_snapshot, "bar", 2L), list(session_snapshot, "session", 3L),
                    list(bar_snapshot, "promotion", 4L), list(bar_snapshot, bt$run_id, 4L))) {
    out <- ledgr::ledgr_run_preparation(case[[1L]], case[[2L]])
    n <- case[[3L]]
    expect_identical(out$feature_id, paste0("sma_", n))
    expect_identical(out$params, list(list(n = n)))
    expect_identical(out$requires_bars, n)
    expect_identical(out$stable_after, n)
    expect_identical(out$required_fields, list("close"))
    expect_identical(out$kind, "native")
    info <- ledgr::ledgr_run_info(case[[1L]], case[[2L]])
    def <- info$config$features$defs[[1L]]
    expect_identical(out$fingerprint, def$fingerprint)
    expect_identical(out$params_hash, def$params_hash)
  }

  con <- disposable_connection(bar_snapshot$db_path)
  DBI::dbExecute(con, "
    UPDATE parameter_owners SET binding = repeat('0', 64)
    WHERE parent_id = 'bar' AND owner_kind = 'run_indicator'")
  expect_error(ledgr::ledgr_run_preparation(bar_snapshot, "bar"),
    class = "ledgr_parameter_evidence_invalid")
  DBI::dbExecute(con, "DELETE FROM parameter_owners WHERE parent_id = 'bar' AND owner_kind = 'run_indicator'")
  expect_error(ledgr::ledgr_run_preparation(bar_snapshot, "bar"),
    class = "ledgr_parameter_evidence_invalid")
})

test_that("only registered feature scalar consumption changes a stored record on either clock", {
  for (declared in c(FALSE, TRUE)) {
    s <- if (declared) availability_snapshot(list(AAA = as.numeric(10:24)), venue_id = "V",
      knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")) else native_run_snapshot()
    on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE, after = FALSE)
    exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
      targets <- ctx$flat()
      if (identical(names(params$cap), "limit") && identical(names(params$when), "label") &&
          is.finite(ctx$sma_2[["AAA"]])) targets[["AAA"]] <- 100
      targets
    }, features = ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
    risk_chain = ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")),
    schedule = if (declared) ledgr::ledgr_schedule_from_param("when") else NULL,
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    args <- list(cap = c(limit = 0.1), when = c(label = "week_start"))
    inputs <- list(n = c(window = 2L), unused = c(label = 3L))
    bt <- ledgr::ledgr_run(exp, args, inputs)
    expect_identical(bt$config$params, args)
    plain <- list(n = 2L, unused = c(label = 3L))
    expect_identical(bt$config$feature_params, plain)
    expect_identical(ledgr::ledgr_run_info(s, bt$run_id)$config$feature_params, plain)
    expect_true(ledgr::ledgr_results(bt, "fills")$qty[[1L]] < 100)
    testthat::with_mocked_bindings({
      repeat_bt <- ledgr::ledgr_run(exp, rev(args), rev(plain))
      expect_identical(bt$run_id, repeat_bt$run_id)
      expect_identical(bt$config$feature_params_hash, repeat_bt$config$feature_params_hash)
      close(repeat_bt)
    }, ledgr_call_strategy_fn = function(...) stop("unexpected dispatch"), .package = "ledgr")
    close(bt)
    ledgr::ledgr_snapshot_close(s)
  }
})

test_that("invalid indicator data refuses at the factory output before calculation or publication", {
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  con <- ledgr:::get_connection(s)
  tables <- function() {
    lapply(c("runs", "ledger_events", "parameter_owners", "parameter_nodes"),
      function(tab) DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL")))
  }
  before <- tables()
  expect_identical(vapply(before, nrow, 0L), c(0L, 0L, 1L, 1L))
  expect_identical(before[[3L]]$owner_kind, "snapshot")
  expect_identical(before[[3L]]$parent_id, s$snapshot_id)
  expect_identical(before[[3L]]$role, "metadata")
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  for (mode in c("params", "window", "series")) {
    factory <- function(params) {
      data <- matrix(1)
      fail <- function(window) stop("calculation")
      list(ledgr::ledgr_indicator("x", if (mode == "window") function(window) data[1] else fail, 1L,
        params = if (mode == "params") list(a = 1, a = 2) else list(),
        series_fn = if (mode == "series") function(bars, params) rep(data[1], nrow(bars))))
    }
    exp <- native_run_exp(s, function(ctx, params) stop("dispatch"), factory)
    cls <- if (mode == "params") "ledgr_invalid_parameter_value" else "ledgr_invalid_parameter_capture"
    err <- expect_error(ledgr::ledgr_run(exp), class = cls)
    expect_identical(err$path, if (mode == "params") "indicator params" else "capture data")
    expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02"), class = cls)
    expect_error(ledgr::ledgr_precompute_features(exp, grid), class = cls)
    expect_error(ledgr::ledgr_sweep(exp, grid, stop_on_error = FALSE), class = cls)
  }
  expect_identical(tables(), before)
})

test_that("precompute keys separate inner order, type and both callback captures before dispatch", {
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  make <- function(w, v) {
    force(w)
    force(v)
    ind <- ledgr::ledgr_indicator("scaled", function(window) w[[1L]], 1L,
      series_fn = function(bars, params) rep(v[[1L]], nrow(bars)))
    native_run_exp(s, function(ctx, params) ctx$flat(), list(ind))
  }
  grid <- function(x) ledgr::ledgr_grid_named(one = list(strategy = list(x = x)))
  a <- c(b = 2, a = 1)
  exp <- make(a, a)
  pre <- ledgr::ledgr_precompute_features(exp, grid(a))
  expect_true(all(unlist(pre$payload[[1L]]$values) == 2))
  testthat::local_mocked_bindings(ledgr_call_strategy_fn = function(...) stop("dispatch"),
                                  .package = "ledgr")
  reject <- function(e, g) {
    expect_error(ledgr::ledgr_sweep(e, g, precomputed_features = pre),
                 class = "ledgr_precomputed_feature_mismatch")
  }
  for (other in list(rev(a), c(b = 2L, a = 1L), list(b = 2, a = 1))) {
    reject(exp, grid(other))
    reject(make(other, a), grid(a))
    reject(make(a, other), grid(a))
  }
  literal <- function(x) ledgr:::ledgr_alias_param_identity_args(list(arg = x))
  expect_false(identical(literal(a), literal(rev(a))))
  expect_false(identical(literal(1L), literal(1)))
})

test_that("parameterized output IDs use the typed constructor envelope", {
  skip_if_not_installed("TTR")
  bundle <- ledgr::ledgr_ind_ttr_outputs("BBands", input = "close",
    outputs = c("dn", "up"), n = ledgr::ledgr_param("n"))
  suffix <- function(n) {
    args <- ledgr:::ledgr_resolve_param_args(bundle$args, list(n = n))
    bytes <- serialize(list("ledgr.bundle", 1L, bundle$constructor, args), NULL, version = 2L)
    key <- digest::digest(bytes[-(1:14)], algo = "sha256", serialize = FALSE)
    outputs <- ledgr:::ledgr_resolve_parameterized_bundle_outputs(bundle, list(n = n))
    expect_length(outputs, 2L)
    ids <- vapply(outputs, function(x) x$id, "")
    expect_true(all(endsWith(ids, paste0("_p", substr(key, 1L, 8L)))))
    ids
  }
  expect_false(identical(suffix(4), suffix(4L)))
})

test_that("a nonterminal restart keeps its admission and starts again on pulse one", {
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- native_run_exp(s, function(ctx, params) c(AAA = params$lots[[1L]]),
    list(ledgr::ledgr_ind_sma(2)))
  args <- list(lots = list(2L, 3.5), user_json = c(a = 1, b = 2))
  run <- function() ledgr::ledgr_run(exp, args, list(unused = as.Date("2001-01-01")), run_id = "restart")
  call <- ledgr:::ledgr_call_strategy_fn
  pulses <- character()
  testthat::local_mocked_bindings(ledgr_call_strategy_fn = function(fn, ctx, params, ...) {
    pulses <<- c(pulses, as.character(ctx$ts_utc))
    if (length(pulses) == 2L) stop("interrupted fold")
    call(fn, ctx, params, ...)
  }, .package = "ledgr")
  expect_error(run(), "interrupted fold")
  con <- ledgr:::get_connection(s)
  owners <- function() {
    lapply(c("parameter_owners", "parameter_nodes"),
      function(tab) DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL")))
  }
  before <- owners()
  metadata <- before[[1L]]$owner_kind == "snapshot"
  expect_identical(before[[1L]]$role[metadata], "metadata")
  expect_identical(before[[1L]]$parent_id[metadata], s$snapshot_id)
  expect_identical(sum(!metadata & before[[1L]]$owner_kind != "run_record"), 3L)
  expect_setequal(before[[1L]]$role[before[[1L]]$owner_kind == "run_record"],
                  c("config", "context", "identity", "versions"))
  expect_identical(ledgr::ledgr_run_info(s, "restart")$params, args)
  bt <- run()
  on.exit(close(bt), add = TRUE)
  expect_length(pulses, 11L)
  expect_false(anyNA(pulses))
  expect_false(identical(pulses[[1L]], pulses[[2L]]))
  expect_identical(pulses[1:2], pulses[3:4])
  expect_identical(owners(), before)
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 2)
  DBI::dbExecute(con, "DELETE FROM parameter_owners WHERE role = 'feature'")
  expect_identical(ledgr::ledgr_run_list(s)$run_id, "restart")
  expect_identical(ledgr::ledgr_run_strategy(s, "restart")$strategy_params, args)
  expect_error(ledgr::ledgr_run_info(s, "restart"), class = "ledgr_parameter_evidence_invalid")
  expect_error(run(), class = "ledgr_parameter_evidence_invalid")
  expect_identical(ledgr::ledgr_run_list(s)$status, "DONE")
})

test_that("window and series calls read the same sorted record with ordered nested settings", {
  params <- list(z = 99L, a = c(right = 8, left = 2))
  f <- ledgr::ledgr_indicator("weight", function(window, params) params[[1L]][[1L]], 1L,
    params = params, series_fn = function(bars, params) rep(params[[1L]][[1L]], nrow(bars)))
  expect_identical(f$params, rev(params))
  bars <- data.frame(close = c(1, 2, 3))
  expect_identical(ledgr:::ledgr_call_feature_fn(f$fn, bars, f$params), 8)
  expect_identical(ledgr:::ledgr_call_feature_series_fn(f$series_fn, bars, f$params), rep(8, 3))
  s <- native_run_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  strategy <- function(ctx, params) c(AAA = ctx$weight[["AAA"]])
  run <- function(f) {
    bt <- ledgr::ledgr_run(native_run_exp(s, strategy, list(f)))
    on.exit(close(bt))
    list(qty = ledgr::ledgr_results(bt, "fills")$qty, id = bt$run_id)
  }
  first <- run(f)
  expect_identical(first$qty, 8)
  second <- run(ledgr::ledgr_indicator("weight", f$fn, 1L, params = list(a = rev(params$a), z = 99L),
                                       series_fn = f$series_fn))
  expect_false(identical(first$id, second$id))
  expect_identical(second$qty, 2)
})
