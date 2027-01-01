# contracts.md#contract-native-sweep-inputs
# LDG-3398. Hand-built XDR envelopes, executed targets and raw DuckDB members.

grid_book <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
}

grid_exp <- function(s, features = list(), strategy = function(ctx, params) ctx$flat()) {
  ledgr::ledgr_experiment(s, strategy, features = features,
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
}

grid_walk <- function(exp, g, seed = NULL) {
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09",
    train_window = "3 days", test_window = "3 days")
  ledgr::ledgr_walk_forward(exp, g, folds, ledgr::ledgr_rule_argmax("annualized_return"), seed = seed)
}

grid_seed <- function(master, params, feature, fold = NULL, role = NULL) {
  hash <- function(x) {
    digest::digest(serialize(x, NULL, version = 2L)[-(1:14)],
      algo = "sha256", raw = TRUE, serialize = FALSE)
  }
  x <- list("ledgr.candidate_seed", 1L, if (is.null(fold)) "sweep" else "walk_forward",
    master, fold, role, hash(list("ledgr.parameter", 1L, "strategy", params)),
    hash(list("ledgr.parameter", 1L, "feature", feature)))
  as.integer(sum(as.numeric(hash(x)[1:4]) * 256^(3:0)) %% 2147483647 + 1)
}

# The pair hash behind a generated label, in hex.
pair_hex <- function(strategy = list(), feature = list()) {
  digest::digest(serialize(list("ledgr.candidate_label", 1L, strategy, feature), NULL, version = 2L)[-(1:14)],
    algo = "sha256", serialize = FALSE)
}

test_that("a later invalid factory output or effective duplicate never starts a candidate", {
  s <- grid_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  con <- ledgr:::get_connection(s)
  owners <- function() DBI::dbGetQuery(con, "SELECT * FROM parameter_owners ORDER BY ALL")
  before <- owners()
  expect_identical(before$owner_kind, "snapshot")
  expect_identical(before$parent_id, s$snapshot_id)
  expect_identical(before$role, "metadata")
  calls <- 0L
  tick <- function(...) {
    calls <<- calls + 1L
    stop("unexpected candidate work")
  }
  testthat::local_mocked_bindings(ledgr_sweep_eval_candidate_task = tick,
    ledgr_history_compute_feature_series = tick, ledgr_call_strategy_fn = tick, .package = "ledgr")
  challenge <- function(exp, g, cls) {
    for (fn in list(ledgr::ledgr_precompute_features, ledgr::ledgr_sweep, grid_walk)) {
      err <- expect_error(fn(exp, g), class = cls)
      if (cls == "ledgr_duplicate_effective_candidate") expect_identical(err$rows, 1:2)
    }
  }
  for (bad in c("value", "capture")) {
    exp <- grid_exp(s, function(params) {
      if (!params$bad) return(list(ledgr::ledgr_ind_sma(1L)))
      x <- matrix(1)
      list(ledgr::ledgr_indicator("x", function(window) x[1L], 1L,
        params = if (bad == "value") list(k = 1, k = 2) else list()))
    })
    for (order in list(c(FALSE, TRUE), c(TRUE, FALSE))) {
      challenge(exp, data.frame(bad = order),
        if (bad == "value") "ledgr_invalid_parameter_value" else "ledgr_invalid_parameter_capture")
    }
  }
  exp <- grid_exp(s, ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  for (values in list(list(c(name = 2L), 2L), list(2L, c(name = 2L)))) {
    g <- ledgr::ledgr_grid_named(a = list(feature = list(n = values[[1L]]), strategy = NULL),
                                 b = list(feature = list(n = values[[2L]])))
    challenge(exp, g, "ledgr_duplicate_effective_candidate")
  }
  expect_identical(calls, 0L)
  expect_identical(owners(), before)
  for (table in c("runs", "sweeps", "walk_forward_sessions")) {
    expect_equal(DBI::dbGetQuery(con, paste("SELECT count(*) n FROM", table))$n, 0, tolerance = 0)
  }
})

test_that("seed coordinates ignore grid authoring and labels and include both records and fold role", {
  s <- grid_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- grid_exp(s, strategy = function(ctx, params) {
    c(AAA = withr::with_seed(ctx$pulse_seed, sample.int(4L, 1L)) + params$n)
  })
  frame <- data.frame(n = 1:2)
  named <- ledgr::ledgr_grid_add_baseline(ledgr::ledgr_grid_named(
    two = list(strategy = list(n = 2L), feature = NULL)), one = list(strategy = list(n = 1L)))
  expected <- vapply(1:2, function(i) grid_seed(7L, list(n = i), list()), 0L)
  keep <- ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed")
  a <- ledgr::ledgr_sweep(exp, frame, seed = 7L, retain = keep)
  expect_identical(a$execution_seed, expected)
  for (g in list(ledgr::ledgr_strategy_grid(n = 1:2), ledgr::ledgr_grid_cross(strategy = frame), named)) {
    pre <- ledgr::ledgr_precompute_features(exp, g)
    b <- ledgr::ledgr_sweep(exp, g, seed = 7L, precomputed_features = pre, retain = keep)
    order <- if (identical(g, named)) 2:1 else 1:2
    expect_identical(b$execution_seed[order], expected)
    expect_identical(b$final_equity[order], a$final_equity)
    expect_identical(b$n_trades[order], a$n_trades)
    for (j in 1:2) {
      curve <- function(sw, row) {
        z <- ledgr::ledgr_sweep_returns(sw)
        values <- z$equity[z$candidate_id == sw$candidate_id[row]]
        expect_length(values, 9L)
        values
      }
      expect_identical(curve(b, order[j]), curve(a, j))
    }
    pre$candidate_features$params[[1L]]$n <- 99L
    expect_error(ledgr::ledgr_sweep(exp, g, precomputed_features = pre),
                 class = "ledgr_precomputed_feature_mismatch")
  }
  for (field in c("candidate_seed_contract", "pulse_seed_contract")) {
    for (marker in list(NULL, "old")) {
      stale <- a[2:1, ]
      attr(stale, field) <- marker
      expect_error(ledgr::ledgr_candidate(stale, 1L), class = "ledgr_seed_rule_mismatch")
      altered <- ledgr::ledgr_candidate(a, 2L)
      altered$provenance[[field]] <- marker
      expect_error(ledgr::ledgr_candidate_reproduction_key(altered), class = "ledgr_seed_rule_mismatch")
    }
  }
  expect_error(ledgr:::ledgr_sweep_impl(exp, frame, seed = 7L, train_fold = 1L,
    execution_seed_resolver = function(...) expected), class = "ledgr_seed_rule_mismatch")
  mapped <- grid_exp(s, ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("k"))),
    function(ctx, params) c(AAA = params$n))
  grid <- ledgr::ledgr_grid_named(low = list(strategy = list(n = 1L), feature = list(k = 1L)),
                                   high = list(strategy = list(n = 2L), feature = list(k = 2L)))
  wf <- grid_walk(mapped, grid, 7L)
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  scores <- wf$scores
  for (i in 1:2) {
    train <- scores$window == "train" & scores$candidate_label == grid$labels[i]
    expect_identical(unique(scores$execution_seed[train]), grid_seed(7L, list(n = i), list(k = i), 1L, "train"))
  }
  test <- grid_seed(7L, list(n = 2L), list(k = 2L), 1L, "test")
  expect_identical(unique(scores$execution_seed[scores$window == "test"]), test)
  expect_identical(wf$test_runs[[1L]]$config$engine$seed, test)
  expect_identical(ledgr::ledgr_candidate(wf, 1L)$execution_seed, test)
  expect_identical(ledgr::ledgr_results(wf$test_runs[[1L]], "fills")$qty, 2)
  grid_spec <- function(i) list(strategy = list(n = i), feature = list(k = i))
  other <- ledgr::ledgr_grid_named(a = grid_spec(2L), b = grid_spec(1L))
  again <- grid_walk(mapped, other, 7L)
  on.exit(close_walk_test_runs(again$test_runs), add = TRUE)
  expect_identical(again$session_id, wf$session_id)
  expect_identical(again$test_runs[[1L]]$run_id, wf$test_runs[[1L]]$run_id)
  con <- ledgr:::get_connection(s)
  DBI::dbExecute(con, "UPDATE walk_forward_evaluations SET execution_seed=1")
  expect_error(ledgr::ledgr_candidate(again, 1L), class = "ledgr_seed_rule_mismatch")
  expect_error(ledgr::ledgr_walk_forward_open(s, again$session_id), class = "ledgr_seed_rule_mismatch")
})

test_that("generated labels are c and seven pair-hash digits and grow only where one grid repeats them", {
  label <- function(strategy = list(), feature = list(), digits = 7L) {
    paste0("c", substr(pair_hex(strategy, feature), 1L, digits))
  }
  one <- label(list(qty = 1L))
  two <- label(list(qty = 2L))
  # Every generated route names a pair the same way, whatever else the grid holds.
  frame <- data.frame(qty = 1:2)
  expect_identical(ledgr::ledgr_strategy_grid(qty = 1:2)$labels, c(one, two))
  expect_identical(ledgr::ledgr_grid_cross(strategy = frame)$labels, c(one, two))
  expect_identical(ledgr::ledgr_grid_cross(strategy = ledgr::ledgr_strategy_grid(qty = 2:1))$labels, c(two, one))
  expect_identical(ledgr::ledgr_grid_cross(strategy = data.frame(qty = c(9L, 2L)))$labels[[2L]], two)
  expect_identical(ledgr::ledgr_feature_grid(n = 3L)$labels, label(feature = list(n = 3L)))
  expect_identical(ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 3L))$labels,
                   label(feature = list(n = 3L)))
  crossed <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 3:4),
                                     strategy = ledgr::ledgr_strategy_grid(qty = 1L))
  expect_identical(crossed$labels, c(label(list(qty = 1L), list(n = 3L)), label(list(qty = 1L), list(n = 4L))))
  s <- grid_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  sweep <- ledgr::ledgr_sweep(grid_exp(s), frame)
  expect_identical(sweep$candidate_id, c(one, two))
  # Controlled shared prefixes, found offline: qty 75827 and 84552 share eight
  # digits, 28472 and 34294 seven. Only the colliding pairs grow, each to the
  # shortest prefix unique in its grid; alone, each keeps its base label.
  share8 <- c(pair_hex(list(qty = 75827L)), pair_hex(list(qty = 84552L)))
  share7 <- c(pair_hex(list(qty = 28472L)), pair_hex(list(qty = 34294L)))
  expect_identical(substr(share8[[1L]], 1L, 8L), substr(share8[[2L]], 1L, 8L))
  expect_false(identical(substr(share8[[1L]], 1L, 9L), substr(share8[[2L]], 1L, 9L)))
  expect_identical(substr(share7[[1L]], 1L, 7L), substr(share7[[2L]], 1L, 7L))
  expect_false(identical(substr(share7[[1L]], 1L, 8L), substr(share7[[2L]], 1L, 8L)))
  shared <- ledgr::ledgr_strategy_grid(qty = c(1L, 75827L, 84552L, 28472L, 34294L))
  expect_identical(shared$labels, c(one, paste0("c", substr(share8, 1L, 9L)), paste0("c", substr(share7, 1L, 8L))))
  expect_identical(ledgr::ledgr_grid_cross(strategy = shared)$labels, shared$labels)
  expect_identical(ledgr::ledgr_strategy_grid(qty = 84552L)$labels, label(list(qty = 84552L)))
  # A shared feature side makes different pairs, so crossing re-resolves them.
  expect_identical(ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 3L),
                                           strategy = ledgr::ledgr_strategy_grid(qty = c(75827L, 84552L)))$labels,
                   c(label(list(qty = 75827L), list(n = 3L)), label(list(qty = 84552L), list(n = 3L))))
  # An authored name equal to a generated label is kept; the generated one grows.
  generated <- ledgr::ledgr_grid_cross(strategy = ledgr::ledgr_strategy_grid(qty = 1:2))
  baseline <- list(generated, list(strategy = list(qty = 0L)))
  names(baseline) <- c("grid", one)
  added <- do.call(ledgr::ledgr_grid_add_baseline, baseline)
  expect_identical(added$labels, c(label(list(qty = 1L), digits = 8L), two, one))
  expect_identical(added$params[[3L]]$strategy_params, list(qty = 0L))
  # Mixed and author-named grids keep their names; duplicate names refuse.
  mixed <- ledgr::ledgr_grid_add_baseline(generated, flat = list(strategy = list(qty = 0L)))
  expect_identical(mixed$labels, c(one, two, "flat"))
  again <- ledgr::ledgr_grid_add_baseline(added, other = list(strategy = list(qty = 5L)))
  expect_identical(again$labels, c(added$labels, "other"))
  named <- ledgr::ledgr_grid_named(slow = list(strategy = list(qty = 1L)), fast = list(strategy = list(qty = 2L)))
  expect_identical(named$labels, c("slow", "fast"))
  expect_identical(ledgr::ledgr_grid_add_baseline(named, flat = list(strategy = list(qty = 0L)))$labels,
                   c("slow", "fast", "flat"))
  expect_error(ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1L)), a = list(strategy = list(qty = 2L))),
               class = "ledgr_duplicate_executable_grid_labels")
  expect_error(ledgr::ledgr_grid_add_baseline(mixed, flat = list(strategy = list(qty = 3L))),
               class = "ledgr_duplicate_executable_grid_labels")
  expect_error(ledgr::ledgr_feature_grid(n = c(3L, 3L)), class = "ledgr_duplicate_grid_labels")
})

test_that("generated labels reach every stored label field and their bindings verify on reopen", {
  s <- grid_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- grid_exp(s, ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
    function(ctx, params) c(AAA = if (ctx$ts_utc < "2020-01-05") params$qty else 0))
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 2:3), strategy = data.frame(qty = 1:2))
  labels <- paste0("c", substr(c(pair_hex(list(qty = 1L), list(n = 2L)), pair_hex(list(qty = 2L), list(n = 2L)),
    pair_hex(list(qty = 1L), list(n = 3L)), pair_hex(list(qty = 2L), list(n = 3L))), 1L, 7L))
  sw <- ledgr::ledgr_sweep(exp, grid, seed = 5L,
    retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
  expect_identical(sw$candidate_id, labels)
  expect_identical(unique(ledgr::ledgr_sweep_returns(sw)$candidate_id), labels)
  expect_identical(ledgr::ledgr_sweep_trades(sw)$candidate_id, labels)
  # A saved subset keeps the whole map and its own order; both digests bind labels.
  ledgr::ledgr_sweep_save(sw[c(4L, 2L), ], s, sweep_id = "subset")
  con <- ledgr:::get_connection(s)
  column <- function(sql, id) DBI::dbGetQuery(con, sql, params = list(id))[[1L]]
  expect_identical(column("SELECT label FROM sweep_parameter_map WHERE sweep_id=? ORDER BY map_position",
                          "subset"), labels)
  expect_identical(column("SELECT candidate_id FROM sweep_candidates WHERE sweep_id=? ORDER BY saved_position",
                          "subset"), labels[c(4L, 2L)])
  reopened <- ledgr::ledgr_sweep_open(s, "subset")
  expect_identical(reopened$candidate_id, labels[c(2L, 4L)])
  # Change the label of an unsaved map row, then a saved row's label in both tables.
  tamper <- list(
    "UPDATE sweep_parameter_map SET label=label || 'x' WHERE sweep_id='subset' AND map_position=1",
    c("UPDATE sweep_parameter_map SET label=label || 'x' WHERE sweep_id='subset' AND map_position=4",
      "UPDATE sweep_candidates SET candidate_id=candidate_id || 'x' WHERE sweep_id='subset' AND saved_position=1"))
  for (sql in tamper) {
    for (statement in sql) DBI::dbExecute(con, statement)
    expect_error(ledgr::ledgr_sweep_open(s, "subset"), class = "ledgr_sweep_schema_incompatible")
    for (statement in sql) DBI::dbExecute(con, sub("=(\\w+) \\|\\| 'x'", "=rtrim(\\1, 'x')", statement))
  }
  expect_identical(ledgr::ledgr_sweep_open(s, "subset")$candidate_id, labels[c(2L, 4L)])
  # The promotion context records the label, live and reopened.
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, labels[[4L]]), run_id = "promoted")
  close(run)
  run <- ledgr::ledgr_run_open(s, "promoted")
  on.exit(close(run), add = TRUE)
  expect_identical(ledgr::ledgr_promotion_context(run)$selected_candidate$candidate_id, labels[[4L]])
  # Walk-forward members, training rows and selections carry the labels; the
  # test row keeps its test run ID and the grid binding protects the labels.
  wf <- grid_walk(exp, grid, 7L)
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  id <- wf$session_id
  expect_identical(column("SELECT candidate_label FROM walk_forward_grid WHERE session_id=? ORDER BY member", id),
                   labels)
  expect_setequal(column("SELECT candidate_label FROM walk_forward_evaluations WHERE session_id=? AND \"window\"='train'",
                         id), labels)
  expect_identical(column("SELECT candidate_label FROM walk_forward_evaluations WHERE session_id=? AND \"window\"='test'",
                          id), wf$folds$test_run_id)
  # Training on days 1-3 buys on day 2: two shares beat one, whatever the window.
  expect_true(wf$selected$candidate_id %in% labels[c(2L, 4L)])
  expect_identical(ledgr::ledgr_walk_forward_open(s, id)$selected$candidate_id, wf$selected$candidate_id)
  expect_identical(ledgr::ledgr_walk_forward_grid(s, id)$candidate_label, labels)
  DBI::dbExecute(con, "UPDATE walk_forward_grid SET candidate_label=candidate_label || 'x' WHERE member=1")
  expect_error(ledgr::ledgr_walk_forward_grid(s, id), class = "ledgr_walk_forward_invalid_session")
})

test_that("a portable sweep keeps unresolved, empty, omitted and shared definitions distinct", {
  s <- grid_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- grid_exp(s, ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  make <- function(w) {
    ledgr::ledgr_sweep(exp,
      ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = w)), seed = 12L)
  }
  wf <- grid_walk(exp, ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 0:2)), 7L)
  close_walk_test_runs(wf$test_runs)
  scores <- ledgr::ledgr_walk_forward_scores(s, wf$session_id)
  bad <- scores$status == "FAILED"
  expect_true(any(bad))
  expect_identical(is.na(scores$feature_set_hash), bad)
  expect_true(all(scores$window[bad] == "train"))
  x <- make(0:2)
  expect_identical(x$status, c("FAILED", "DONE", "DONE"))
  expect_identical(x$error_class[[1L]], "ledgr_invalid_args")
  expect_true(nzchar(x$error_msg[[1L]]))
  expect_identical(x$provenance[[1L]]$feature_set_hash, NA_character_)
  expect_identical(ledgr::ledgr_candidate(x, 1L, allow_failed = TRUE)$feature_params, list(n = 0L))
  tail <- make(c(1L, 2L, 0L))[1:2, ]
  expect_identical(attr(tail, "candidate_features")$status, c("ok", "ok", "failed"))
  distinct <- make(1:3)
  # Aliases may differ across candidates. Within one candidate duplicate
  # concrete IDs still refuse (test-strategy-feature-maps).
  shared <- ledgr::ledgr_sweep(grid_exp(s, function(params) {
    if (params$i == 1L) ledgr::ledgr_feature_map(a = ledgr::ledgr_ind_sma(2L)) else
      ledgr::ledgr_feature_map(b = ledgr::ledgr_ind_sma(2L))
  }), data.frame(i = 1:3), seed = 1L)
  expect_length(attr(shared, "sweep_definitions"), 1L)
  expect_identical(attr(shared, "candidate_features")$definition_links, rep(list(1L), 3L))
  shared$warnings[[2L]] <- list(
    structure(simpleWarning("one"), class = c("first", "warning", "condition")), simpleWarning("two"))
  shared$avg_trade[1:2] <- c(Inf, -Inf)
  shared$win_rate[1:2] <- c(NA_real_, NaN)
  aliases <- ledgr::ledgr_sweep(grid_exp(s, ledgr::ledgr_feature_map(
    z = ledgr::ledgr_ind_sma(3L), a = ledgr::ledgr_ind_sma(2L))), data.frame(i = 1L), seed = 1L)
  expect_identical(names(aliases$provenance[[1L]]$alias_map), c("z", "a"))
  empty <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 0L)),
    seed = 12L, retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
  expect_identical(empty$status, "FAILED")
  ledgr::ledgr_sweep_save(empty, s, sweep_id = "empty")
  saved <- list(aliases = aliases, failed = x, tail = tail, shared = shared[2:1, ],
                reversed = distinct[3:1, ], subset = distinct[3:2, ])
  for (id in names(saved)) ledgr::ledgr_sweep_save(saved[[id]], s, sweep_id = id)
  expect_error(ledgr::ledgr_sweep_save(x, s, sweep_id = "failed"), class = "ledgr_sweep_id_exists")
  for (damage in c("missing", "swap", "ambiguous", "value", "hash", "status")) {
    bad <- distinct
    map <- attr(bad, "candidate_features")
    if (damage == "missing") map <- map[-2, ]
    if (damage == "swap") map$definition_links <- rev(map$definition_links)
    if (damage == "ambiguous") map$candidate_row[2] <- 1L
    if (damage == "value") bad$feature_params[[2]] <- list(n = 99L)
    if (damage == "hash") map$feature_set_hash[2] <- NA_character_
    if (damage == "status") map$status[2] <- "failed"
    attr(bad, "candidate_features") <- map
    expect_error(ledgr::ledgr_sweep_save(bad, s, sweep_id = "bad"),
                 class = "ledgr_sweep_storage_identity_mismatch")
  }
  expect_false("bad" %in% ledgr::ledgr_sweep_list(s)$sweep_id)
  ledgr::ledgr_snapshot_close(s)
  copy_book <- function() {
    path <- tempfile(fileext = ".duckdb")
    expect_true(file.copy(s$db_path, path))
    ledgr::ledgr_snapshot_open(path, verify = TRUE)
  }
  copy <- copy_book()
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  con <- ledgr:::get_connection(copy)
  expect_false("grid_json" %in% DBI::dbListFields(con, "sweeps"))
  expect_false(any(c("params_json", "feature_params_json") %in% DBI::dbListFields(con, "sweep_candidates")))
  retained <- ledgr::ledgr_sweep_open(copy, "empty")
  expect_identical(nrow(ledgr::ledgr_sweep_returns(retained)), 0L)
  expect_identical(ledgr::ledgr_sweep_returns(retained), ledgr::ledgr_sweep_returns(empty))
  # LDG-3451: even an empty trade pool must disclose the failed owner.
  saved_warning <- expect_warning(saved_trades <- ledgr::ledgr_sweep_trades(retained),
    class = "ledgr_sweep_trades_excluded")
  expect_identical(saved_warning$excluded_candidate_ids, empty$candidate_id)
  expect_identical(nrow(saved_trades), 0L)
  live_warning <- expect_warning(live_trades <- ledgr::ledgr_sweep_trades(empty),
    class = "ledgr_sweep_trades_excluded")
  expect_identical(live_warning$excluded_candidate_ids, empty$candidate_id)
  expect_identical(saved_trades, live_trades)
  for (id in names(saved)) {
    v <- saved[[id]]
    y <- ledgr::ledgr_sweep_open(copy, id)
    expect_identical(attr(y, "candidate_features"), attr(v, "candidate_features"))
    expect_identical(attr(y, "sweep_definitions"), attr(v, "sweep_definitions"))
    expect_identical(y$candidate_row, sort(v$candidate_row))
    for (field in c("cost_plan", "risk_plan", "metric_context", "strategy_identity", "strategy_record",
                    "reproducibility_level", "execution_assumptions", "sweep_retention")) {
      expect_identical(attr(y, field), attr(v, field), label = field)
    }
    expect_null(attr(y, "sweep_returns"))
    expect_null(attr(y, "sweep_trades"))
    if (id == "aliases") expect_identical(names(y$provenance[[1L]]$alias_map), c("z", "a"))
    if (id == "shared") {
      expect_identical(y$warnings[[2]], list(list(class = c("first", "warning", "condition"), message = "one"),
        list(class = c("simpleWarning", "warning", "condition"), message = "two")))
      expect_identical(y$warnings[[1]], list())
      expect_identical(y$avg_trade, c(Inf, -Inf))
      expect_identical(y$win_rate, c(NA_real_, NaN))
      ledgr::ledgr_sweep_save(y, copy, "resaved")
      expect_identical(ledgr::ledgr_sweep_open(copy, "resaved")$warnings, y$warnings)
    }
    original <- DBI::dbGetQuery(con, paste("SELECT candidate_row FROM sweep_candidates",
      "WHERE sweep_id=? ORDER BY saved_position"), params = list(id))$candidate_row
    expect_identical(original, v$candidate_row)
    order <- match(original, y$candidate_row)
    for (field in c("candidate_id", "candidate_row", "params", "feature_params", "execution_seed",
                    "status", "error_class", "error_msg", "feature_fingerprints")) {
      expect_identical(y[[field]][order], v[[field]], label = paste(id, field))
    }
    expect_identical(y$provenance[order], v$provenance)
    for (i in seq_along(order)) {
      keys <- c("feature_set_hash", "params_hash", "feature_params_hash",
                "candidate_seed_contract", "pulse_seed_contract")
      expect_identical(y$provenance[[order[i]]][keys], v$provenance[[i]][keys])
    }
  }
  for (id in c("shared", "tail")) {
    remove_last <- c(
      "DELETE FROM parameter_nodes WHERE owner_kind='sweep' AND member=3 AND parent_id=?",
      "DELETE FROM parameter_owners WHERE owner_kind='sweep' AND member=3 AND parent_id=?",
      "DELETE FROM sweep_parameter_map WHERE map_position=3 AND sweep_id=?")
    for (sql in list(remove_last, "DELETE FROM sweep_candidates WHERE saved_position=2 AND sweep_id=?",
      "UPDATE sweep_candidates SET map_position=3-map_position WHERE sweep_id=?",
      "UPDATE sweep_candidates SET saved_position=3-saved_position WHERE sweep_id=?",
      "UPDATE sweep_candidates SET feature_set_hash=NULL WHERE sweep_id=?",
      "UPDATE sweep_candidates SET risk_chain_hash='changed' WHERE sweep_id=?",
      "UPDATE sweep_parameter_map SET identities=['wrong'] WHERE map_position=1 AND sweep_id=?",
      "DELETE FROM parameter_owners WHERE owner_kind='sweep_record' AND role='parent' AND parent_id=?",
      "DELETE FROM parameter_owners WHERE owner_kind='sweep_indicator' AND parent_id=?",
      "UPDATE sweep_parameter_map SET definition_links=[] WHERE map_position=1 AND sweep_id=?")) {
      damaged <- copy_book()
      db <- ledgr:::get_connection(damaged)
      for (statement in sql) expect_gt(DBI::dbExecute(db, statement, params = list(id)), 0)
      expect_error(ledgr::ledgr_sweep_open(damaged, id), class = "ledgr_sweep_schema_incompatible")
      ledgr::ledgr_snapshot_close(damaged)
    }
  }
  DBI::dbExecute(con, "UPDATE sweeps SET candidate_seed_contract='stale' WHERE sweep_id='reversed'")
  expect_error(ledgr::ledgr_sweep_open(copy, "reversed"), class = "ledgr_seed_rule_mismatch")
  DBI::dbExecute(con, "UPDATE sweep_candidates SET pulse_seed_contract='absent' WHERE sweep_id='shared'")
  expect_error(ledgr::ledgr_sweep_open(copy, "shared"), class = "ledgr_seed_rule_mismatch")
  expect_identical(ledgr::ledgr_sweep_open(copy, "failed")$status, x$status)
  DBI::dbExecute(con, "UPDATE sweep_parameter_map SET definition_links=[4-map_position] WHERE sweep_id='subset'")
  expect_error(ledgr::ledgr_sweep_open(copy, "subset"), class = "ledgr_parameter_evidence_invalid")
})

test_that("factory inputs survive subsetting and a moved save without callbacks or a grid copy", {
  s <- grid_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  make <- function(params) {
    ledgr::ledgr_feature_map(signal = ledgr::ledgr_indicator(
      params$id, function(window, params) params$k, 1L,
      params = list(k = params$k, extra = params$extra),
      series_fn = function(bars, params) rep(params$k, nrow(bars))))
  }
  exp <- grid_exp(s, function(params) make(params), function(ctx, params) {
    if (params$k == 2L) stop("after resolution")
    c(AAA = ctx$signal[["AAA"]])
  })
  extra <- list(c(0, -0), numeric(), list(), NULL, NA_integer_, 1 + .Machine$double.eps,
                as.Date("2001-01-01"), factor("b", levels = c("b", "a")))
  spec <- function(k, id) list(strategy = list(k = k, extra = extra, id = id))
  collision <- ledgr::ledgr_grid_named(a = spec(1L, "chosen"), c = spec(3L, "chosen"))
  for (fn in list(ledgr::ledgr_sweep, ledgr::ledgr_precompute_features)) {
    expect_error(fn(exp, collision), class = "ledgr_invalid_runtime_projection")
  }
  other <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(c = spec(3L, "chosen")))
  expect_identical(other$final_equity, 1021)
  ids <- c("chosen", "other_two", "other_three")
  grid <- ledgr::ledgr_grid_named(a = spec(1L, ids[1]), b = spec(2L, ids[2]), c = spec(3L, ids[3]))
  pre <- ledgr::ledgr_precompute_features(exp, grid)
  sw <- ledgr::ledgr_sweep(exp, grid, precomputed_features = pre)
  expect_identical(sw$status, c("DONE", "FAILED", "DONE"))
  expect_false(is.na(sw$provenance[[2]]$feature_set_hash))
  expect_identical(sw$final_equity[c(1, 3)], c(1007, 1021))
  expect_identical(attr(sw, "sweep_definitions"), pre$definitions)
  fresh <- ledgr::ledgr_sweep(exp, grid)
  expect_identical(fresh$final_equity, sw$final_equity)
  expect_identical(attr(fresh, "sweep_definitions"), pre$definitions)
  rm(make, pre, exp, grid, collision, spec)
  view <- sw[2:1, ]
  ledgr::ledgr_sweep_save(view, s, sweep_id = "factory")
  ledgr::ledgr_sweep_save(other, s, sweep_id = "separate")
  ledgr::ledgr_snapshot_close(s)
  path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(s$db_path, path))
  copy <- ledgr::ledgr_snapshot_open(path, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  db <- ledgr:::get_connection(copy)
  defs <- DBI::dbGetQuery(db, "SELECT parent_id, member FROM parameter_owners
    WHERE owner_kind='sweep_indicator' ORDER BY parent_id, member")
  expect_identical(defs$parent_id, c(rep("factory", 3), "separate"))
  expect_identical(defs$member, c(1:3, 1L))
  opened <- ledgr::ledgr_sweep_open(copy, "factory")
  expect_identical(opened$execution_seed, rep(NA_integer_, 2))
  expect_identical(opened$params, sw$params[1:2])
  definitions <- attr(opened, "sweep_definitions")
  expect_identical(vapply(definitions, `[[`, "", "id"), ids)
  separate <- ledgr::ledgr_sweep_open(copy, "separate")
  reused <- attr(separate, "sweep_definitions")[[1L]]
  expect_identical(reused$id, definitions[[1L]]$id)
  expect_false(identical(reused$fingerprint, definitions[[1L]]$fingerprint))
  expect_true(identical(reused$params, list(extra = extra, k = 3L), num.eq = FALSE))
  for (i in 1:3) {
    expect_true(identical(definitions[[i]]$params, list(extra = extra, k = i), num.eq = FALSE))
  }
  testthat::local_mocked_bindings(ledgr_parameter_write = function(...) stop("publication trap"),
                                  .package = "ledgr")
  expect_error(ledgr::ledgr_sweep_save(opened, copy, sweep_id = "rollback"), "publication trap")
  for (table in c("sweeps", "sweep_candidates", "sweep_parameter_map")) {
    expect_equal(DBI::dbGetQuery(db, paste("SELECT count(*) n FROM", table, "WHERE sweep_id='rollback'"))$n, 0)
  }
})
