# contracts.md#contract-promotion-candidate-evidence
# Reference: primitive grid cells and one/two-share arithmetic on 10,10,12.

# LDG-3378. Independent canonical bytes for the five draw coordinates.
test_that("walk-forward draws follow coordinates while evidence binds execution choices", {
  args <- list(params_hash = strrep("a", 64), feature_params_hash = strrep("b", 64), strategy_hash = "s",
    feature_set_hash = "features", alias_map_hash = "aliases", metric_context_hash = "metric",
    cost_model_hash = "cost", risk_chain_hash = "risk", master_seed = 31L, fold_seq = 2L, window = "test")
  derive <- function(x) do.call(ledgr:::ledgr_walk_forward_candidate_identity, x)
  reference <- function(x) {
    raw_hash <- function(x) as.raw(strtoi(substring(x, seq(1, 63, 2), seq(2, 64, 2)), 16))
    wire <- serialize(list("ledgr.candidate_seed", 1L, "walk_forward", x$master_seed,
                           x$fold_seq, x$window, raw_hash(x$params_hash), raw_hash(x$feature_params_hash)),
                      NULL, version = 2L)
    hash <- digest::digest(wire[-(1:14)], algo = "sha256", serialize = FALSE, raw = TRUE)
    as.integer(sum(as.numeric(hash[1:4]) * 256^(3:0)) %% 2147483647 + 1)
  }
  base <- derive(args)
  expect_identical(base$execution_seed, reference(args))
  changes <- list(master_seed = 32L, fold_seq = 3L, window = "train", params_hash = strrep("c", 64),
    feature_params_hash = strrep("d", 64), strategy_hash = "s2", feature_set_hash = "other", alias_map_hash = "other",
    metric_context_hash = "other", cost_model_hash = "other", risk_chain_hash = "other",
    schedule_identity = list(rule = "other"),
    quantity_step = list(rule_version = 1L, instrument_ids = "AAA", digits = 1L))
  for (field in names(changes)) {
    x <- args
    x[[field]] <- changes[[field]]
    result <- derive(x)
    expect_identical(result$execution_seed, reference(x), label = field)
    expect_identical(identical(base$execution_seed, result$execution_seed),
      !field %in% c("master_seed", "fold_seq", "window", "params_hash", "feature_params_hash"), label = field)
    expect_false(identical(base$candidate_key, result$candidate_key), label = field)
  }
})

test_that("rectangular grids preserve row order and primitive strategy types", {
  frame <- data.frame(qty = c(2L, 1L), enabled = c(TRUE, FALSE), weight = c(0.5, 0.25),
    method = c("b", "a"), row.names = c("ignored-b", "ignored-a"))
  grid <- ledgr:::ledgr_executable_grid_normalize(frame)
  expect_identical(grid$params[[1]]$strategy_params,
    list(enabled = TRUE, method = "b", qty = 2L, weight = 0.5))
  expect_identical(grid$params[[2]]$strategy_params,
    list(enabled = FALSE, method = "a", qty = 1L, weight = 0.25))
  expect_identical(lapply(grid$params, `[[`, "feature_params"), list(list(), list()))
  rownames(frame) <- c("other", "names")
  expect_identical(ledgr:::ledgr_executable_grid_normalize(frame), grid)
  expect_identical(ledgr:::ledgr_executable_grid_normalize(data.frame(row.names = 1))$params[[1]]$strategy_params, list())
})

test_that("invalid grid cells, duplicates and classed columns refuse before evaluation", {
  bad <- list(data.frame(qty = integer()), data.frame(qty = c(1, 1)),
    data.frame(qty = c(1L, NA_integer_)), data.frame(qty = c(TRUE, NA)),
    data.frame(qty = c("x", NA_character_)), data.frame(qty = c(1, Inf)),
    data.frame(qty = NaN), data.frame(qty = factor("x")), data.frame(qty = as.Date("2020-01-01")),
    data.frame(qty = I(list(1))), data.frame(qty = 1i))
  for (frame in bad) expect_error(ledgr:::ledgr_executable_grid_normalize(frame), class = "ledgr_invalid_grid")
})

test_that("candidate extraction retains complete params, typed seeds and compact provenance", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(two = list(strategy = list(qty = 2L)), one = list(strategy = list(qty = 1L)))
  unseeded <- ledgr::ledgr_sweep(exp, grid)
  expect_identical(unseeded$execution_seed, c(NA_integer_, NA_integer_))
  candidate <- ledgr::ledgr_candidate(unseeded, "two")
  expect_identical(candidate$params, list(qty = 2L))
  for (surface in list(candidate$row, candidate$selection_view, candidate$sweep_meta)) {
    expect_null(attr(surface, "strategy_source", exact = TRUE))
    expect_null(attr(surface, "strategy_record", exact = TRUE))
  }
  bad <- unseeded
  attr(bad, "strategy_source") <- "function(ctx, params) ctx$flat()"
  expect_error(ledgr::ledgr_candidate(bad, 1L), class = "ledgr_strategy_hash_mismatch")
  detached <- as.data.frame(unseeded)
  detached$provenance[[1L]]$strategy_identity$components$kind <- strrep("0", 64)
  expect_error(suppressMessages(ledgr::ledgr_candidate(detached, 1L)), class = "ledgr_strategy_hash_mismatch")
  expect_identical(candidate$execution_seed, NA_integer_)
  expect_identical(candidate$feature_params, list())
  expect_identical(candidate$provenance$provenance_version, "ledgr_provenance_v5")
  expect_identical(candidate$provenance$evaluation_scope, "exploratory")
  expect_identical(unseeded$final_equity, c(1004, 1002))
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "unseeded")
  on.exit(close(run), add = TRUE)
  expect_null(run$config$engine$seed)
  seeded <- ledgr::ledgr_sweep(exp, grid, seed = 31L)
  expect_type(seeded$execution_seed, "integer")
  expect_false(anyNA(seeded$execution_seed))
  expect_identical(ledgr::ledgr_candidate(seeded, 2L)$params, list(qty = 1L))
  for (p in seeded$provenance) {
    expect_identical(p$master_seed, 31L)
    expect_identical(p$candidate_seed_contract, "ledgr_candidate_seed_v1")
    expect_identical(p$pulse_seed_contract, "ledgr_seed_v2")
    expect_match(p$snapshot_hash, "^[0-9a-f]{64}$")
    expect_match(p$strategy_hash, "^[0-9a-f]{64}$")
  }
  key <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(seeded, "two"))
  expect_identical(key$reproduction_key_version, "ledgr_candidate_reproduction_key_v5")
  expect_identical(key$candidate$params, list(qty = 2L))
  expect_identical(key$seed$execution_seed, seeded$execution_seed[[1]])
})

# LDG-3445. Losing status through projection or a join once authorized a stopped choice.
test_that("every supplied evaluation must carry coherent terminal evidence before extraction", {
  s <- availability_snapshot(list(A = 10:16, B = c(30, 30, 31, rep(NA_real_, 4))),
    families = list(availability_terminal("B", 4L, "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    if (params$x == 3L) stop("candidate fault")
    if (params$x == 2L) c(A = 0, B = 1) else c(A = 1, B = 0)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  sweep <- ledgr::ledgr_sweep(exp, data.frame(x = 1:3), seed = 8L)
  expect_identical(sweep$status, c("DONE", "INCOMPLETE", "FAILED"))
  view <- as.data.frame(sweep)
  choose <- function(x, which = 1L) suppressMessages(ledgr::ledgr_candidate(x, which, allow_failed = TRUE))
  invalid <- "ledgr_invalid_sweep_candidate_input"
  thin <- view[c("candidate_id", "params", "execution_seed", "provenance", "sharpe_ratio")]
  expect_error(choose(thin, 2L), class = invalid)
  # Valid failed and incomplete alternatives belong only in the ordinary view.
  review <- ledgr::ledgr_sweep_review(sweep, candidate_row, n = 1L)
  expect_identical(ledgr::ledgr_candidate(review, 1L)$status, "DONE")
  for (i in 2:3) {
    expect_error(ledgr::ledgr_candidate(review, sweep$candidate_id[i]),
                 class = "ledgr_sweep_candidate_not_found")
    mixed <- sweep[c(1L, i), ]
    expect_identical(ledgr::ledgr_candidate(mixed, 1L)$status, "DONE")
    stale <- review
    mixed$rank <- 1:2
    stale$ranked <- mixed
    stale$counts$done <- 2L
    stale$counts$attempted <- 4L
    expect_error(ledgr::ledgr_candidate(stale, 1L), class = invalid)
  }
  empty <- ledgr::ledgr_sweep_review(sweep[2:3, ], candidate_row)
  expect_error(ledgr::ledgr_candidate(empty, 1L), class = "ledgr_sweep_candidate_not_found")
  labels <- data.frame(candidate_id = view$candidate_id, note = "checked")
  view$note <- "original"
  joined <- merge(view, labels, by = "candidate_id", sort = FALSE)
  expect_identical(choose(joined, view$candidate_id[1])$status, "DONE")
  expect_identical(choose(joined, view$candidate_id[3])$status, "FAILED")
  labels$status <- "tracked"
  expect_error(choose(merge(view, labels, by = "candidate_id")), class = invalid)

  duplicate <- view
  names(duplicate)[names(duplicate) == "note"] <- "status"
  expect_error(choose(duplicate), class = invalid)
  short <- unclass(view)
  short$complete_performance <- TRUE
  class(short) <- "data.frame"
  expect_error(choose(short), class = invalid)
  for (field in c("status", "error_class", "error_msg", evaluation_fields)) {
    missing <- view
    missing[[field]] <- NULL
    expect_error(choose(missing), class = invalid, info = field)
  }
  for (bad in list(
    transform(view, status = factor(status)),
    transform(view, achieved_start_utc = as.double(achieved_start_utc)),
    transform(view, complete_performance = as.integer(complete_performance)),
    transform(view, status = c("DONE", "DONE", "FAILED")),
    transform(view, stop_reason = c(NA, "", NA)),
    transform(view, error_class = NA_character_),
    transform(view, error_msg = c("scoring fault", NA, "failed")),
    transform(view, requested_end_utc = requested_end_utc - 1),
    transform(view, last_executed_ts_utc = requested_start_utc - 1),
    transform(view, affected_exposure = c(1, 31, NA)),
    transform(view, affected_exposure_basis = NA_character_),
    transform(view, assumptions_available = c(TRUE, FALSE, NA)),
    transform(view, frozen_instrument_sessions = c(0L, 2L, NA_integer_)),
    transform(view, assumed_terminal_outcomes = c(0L, -1L, NA_integer_)))) {
    expect_error(choose(bad), class = invalid)
  }
  for (ids in list(list("A", "B", NA_character_), list(character(), character(), NA_character_),
                   list(character(), "B", character()), list(integer(), "B", NA_character_),
                   list(character(), c("B", "B"), NA_character_))) {
    damaged <- view
    damaged$affected_instrument_ids <- ids
    expect_error(choose(damaged), class = invalid)
  }
})

test_that("reviews require an explicit choice and check the ranking, issues and preview", {
  s <- availability_snapshot(list(A = 10:15))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = params$x),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sw <- ledgr::ledgr_sweep(exp, data.frame(x = 0:2))
  sw$warnings[[1L]] <- list("benchmark")
  sw$key <- c("a", NA_character_, "b")
  review <- ledgr::ledgr_sweep_review(sw, key, n = 2L)
  expect_identical(review$ranked$candidate_row, c(1L, 3L, 2L))
  expect_identical(review$issues$candidate_id, sw$candidate_id[1L])
  pick <- ledgr::ledgr_candidate
  args <- "ledgr_invalid_args"
  absent <- "ledgr_sweep_candidate_not_found"
  invalid <- "ledgr_invalid_sweep_candidate_input"
  singleton <- ledgr::ledgr_sweep_review(sw[1L, ], desc(sharpe_ratio))
  expect_error(pick(singleton), class = args)
  expect_identical(pick(singleton, 1L), pick(singleton$ranked))
  expect_error(pick(review, 1L, allow_failed = FALSE), class = args)
  expect_error(pick(review, 1L, other = TRUE), class = args)
  for (bad in list(NULL, "", NA_character_, NA_integer_, FALSE, 1.5, Inf, 1:2,
                   matrix(2), matrix(sw$candidate_id[1L]))) {
    expect_no_warning(expect_error(pick(review, bad), class = args))
  }
  for (bad in list(0, -1, 4L, 1e15, "missing")) {
    expect_no_warning(expect_error(pick(review, bad), class = absent))
  }
  withr::local_seed(975L)
  before <- .Random.seed
  expect_identical(pick(review, 3L), pick(review$ranked, 3L))
  expect_identical(.Random.seed, before)
  pick(review, {
    stats::runif(1)
    1L })
  after <- .Random.seed
  set.seed(975L)
  stats::runif(1)
  expect_identical(after, .Random.seed)

  repeated <- ledgr::ledgr_sweep_review(sw[c(1L, 1L, 2L), ], -candidate_row, n = 1L)
  expect_identical(repeated$ranked$candidate_row, c(2L, 1L, 1L))
  expect_identical(repeated$issues$candidate_row, c(1L, 1L))
  expect_identical(pick(repeated, 2L), pick(repeated$ranked, 2L))
  expect_error(pick(repeated, sw$candidate_id[1L]), class = absent)
  ties <- ledgr::ledgr_sweep_review(sw, rep(NA_real_, 3L))
  expect_identical(pick(ties, 2L), pick(ledgr::ledgr_sweep_review(sw, rep(1, 3L)), 2L))
  cash <- sw |> ledgr::ledgr_sweep_review(desc(sharpe_ratio), n = 1) |> ledgr::ledgr_candidate(3)
  expect_identical(cash$candidate_row, 1L)
  expect_true(is.na(cash$row$sharpe_ratio))

  # LDG-3447. A base join keeps I() on a valid warning list column.
  detached <- tibble::new_tibble(lapply(sw, identity), nrow = nrow(sw))
  warnings <- data.frame(candidate_id = detached$candidate_id, warnings = I(detached$warnings))
  detached$warnings <- NULL
  joined <- merge(as.data.frame(detached), warnings, by = "candidate_id", sort = FALSE)
  joined_review <- ledgr::ledgr_sweep_review(joined, -candidate_row, n = 1L)
  expect_s3_class(joined_review$ranked$warnings, "AsIs")
  expected <- suppressMessages(pick(joined_review$ranked, 3L))
  expect_identical(suppressMessages(pick(joined_review, 3L)), expected)
  expect_identical(suppressMessages(pick(joined_review, sw$candidate_id[1L])), expected)
  dim(joined_review$ranked$warnings) <- c(3L, 1L)
  expect_error(pick(joined_review, 3L), class = invalid)

  # Optional columns can be absent on a detached table. The preview
  # still renders empty feature settings and supplies no native inputs.
  detached$candidate_row <- detached$feature_params <- NULL
  unnumbered <- ledgr::ledgr_sweep_review(detached, key, n = 1L)
  expect_identical(suppressMessages(pick(unnumbered, 2L)),
                   suppressMessages(pick(unnumbered$ranked, 2L)))
  expect_null(suppressMessages(pick(unnumbered, 2L))$candidate_row)

  for (field in names(review$counts)) {
    stale <- review
    stale$counts[[field]] <- stale$counts[[field]] + 1L
    expect_error(pick(stale, 1L), class = invalid, info = field)
  }
  for (damage in c("component", "column", "n", "text", "rank", "status", "completion",
                   "order", "short", "missing", "key", "score", "flag", "seed", "issue")) {
    stale <- review
    switch(damage,
      component = names(stale)[2L] <- "ranked",
      column = names(stale$top)[2L] <- "status",
      n = stale$n <- 0L,
      text = stale$rank_by <- NA_character_,
      rank = stale$ranked$rank[3L] <- 2L,
      status = stale$ranked$error_msg[3L] <- "fault",
      completion = stale$ranked$complete_performance[3L] <- FALSE,
      order = stale$top <- stale$top[2:1, ],
      short = stale$top <- stale$top[1L, ],
      missing = stale$top$valuation_state <- NULL,
      key = stale$top$key[2L] <- "wrong",
      score = stale$top$sharpe_ratio[1L] <- 123,
      flag = stale$top$assumed_terminal_outcomes[1L] <- 1L,
      seed = stale$top$execution_seed <- rep(NA_real_, 2L),
      issue = stale$issues$candidate_id <- "wrong")
    expect_error(pick(stale, 1L), class = invalid, info = damage)
  }
})

test_that("crossed feature and strategy namespaces survive promotion and parameter columns lead printing", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (is.na(ctx$average[["AAA"]])) ctx$flat() else c(AAA = params$qty)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 2L),
    strategy = ledgr::ledgr_strategy_grid(qty = 3L))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "namespaces")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "namespaces")
  for (surface in list(sweep, reopened)) {
    candidate <- ledgr::ledgr_candidate(surface, 1L)
    expect_identical(candidate$params, list(qty = 3L))
    expect_identical(candidate$feature_params, list(n = 2L))
    expect_length(candidate$feature_fingerprints, 1L)
    # One column per strategy and feature parameter precedes candidate_id
    # when the width leaves room beside the candidate, status and metrics.
    lines <- withr::with_options(list(width = 120), capture.output(print(surface)))
    expect_match(lines[grep("candidate_id", lines)[[1L]]], "^ +qty +n +candidate_id ")
  }
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, 1L), run_id = "namespace-promoted")
  on.exit(close(run), add = TRUE)
  expect_identical(run$config$feature_params, list(n = 2L))
  expect_identical(run$config$params, list(qty = 3L))
  # SMA(2) is ready on day 2; three shares buy at 12 and mark at 14.
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1006)
})

test_that("sweep and review prints project parameters into columns while rows keep their values", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (is.na(ctx$average[["AAA"]]) || is.null(params$qty)) ctx$flat() else c(AAA = params$qty)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  # `n` names a strategy and a feature parameter, `status` is a result column,
  # `qty` is absent from one candidate and `weights` is not a scalar.
  grid <- ledgr::ledgr_grid_named(
    a = list(strategy = list(n = 1L, status = "fast", qty = 1), feature = list(n = 2L)),
    b = list(strategy = list(n = 2L, status = "slow"), feature = list(n = 3L)),
    c = list(strategy = list(n = 3L, status = "slow", qty = 2, weights = c(0.5, 0.5)), feature = list(n = 2L)))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  # Records keep their names in sorted order.
  columns <- ledgr:::ledgr_param_columns(sweep$params, sweep$feature_params, reserved = names(sweep))
  expect_identical(columns, list(strategy_n = 1:3, qty = c(1, NA, 2), strategy_status = c("fast", "slow", "slow"),
    weights = c(NA, NA, "<numeric[2]>"), feature_n = c(2L, 3L, 2L)))
  withr::local_options(width = 200)
  lines <- capture.output(print(sweep))
  header <- grep("candidate_id", lines)[[1L]]
  expect_match(lines[[header]], "^ +strategy_n +qty strategy_status weights +feature_n candidate_id status ")
  expect_match(lines[[header + 2L]], "^1 +1 +1 fast +<NA> +2 a ")
  expect_match(lines[[header + 4L]], "^3 +3 +2 slow +<numeric\\[2\\]> +2 c ")
  # The rows and the review tables keep their columns and values.
  expect_false(any(c("strategy_n", "qty", "feature_n") %in% names(sweep)))
  review <- ledgr::ledgr_sweep_review(sweep, rank_by = candidate_row, n = 2)
  expect_identical(review$top$strategy_params, c("n=1, qty=1, status=\"fast\"", "n=2, status=\"slow\""))
  expect_identical(review$top$feature_params, c("n=2", "n=3"))
  shown <- capture.output(print(review))
  header <- grep("candidate_id", shown)[[1L]]
  expect_match(shown[[header]], "^ +rank +strategy_n +qty strategy_status +feature_n candidate_id ")
  # Returns print as percentages, as in the sweep print.
  for (k in 1:2) {
    expect_match(shown[[header + 1L + k]], sprintf("%+.1f%%", 100 * review$top$total_return[[k]]), fixed = TRUE)
  }
  # At 80 columns the candidate, status and lead metrics stay, the first
  # three settings follow as columns, then the other metrics where the width
  # allows; the tibble print names the rest.
  wide <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(
    x = list(strategy = list(fast = 1L, slow = 2L, qty = 1), feature = list(n = 2L)),
    y = list(strategy = list(fast = 2L, slow = 3L, qty = 2), feature = list(n = 3L))))
  options(width = 80)
  printed <- capture.output(print(wide))
  expect_match(printed[[grep("candidate_id", printed)[[1L]]]],
    "^ +fast +qty +slow +candidate_id +status +sharpe_ratio +total_return")
  expect_true(any(grepl("more variables", printed, fixed = TRUE)))
  for (key in c("n", "n_trades")) expect_true(any(grepl(paste0("\\b", key, "\\b"), printed)), label = key)
  expect_true(all(nchar(printed[1:10], type = "width") <= 80L))
})

test_that("review prints project the top rows by position and keep any admitted parameter name", {
  # A compatible table may repeat candidate IDs; each top row shows its own
  # settings beside its own return. `...` is an admitted parameter name.
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s))
  ex <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  row <- ledgr::ledgr_sweep(ex, data.frame(qty = 1))
  proof <- tibble::as_tibble(row)[c(evaluation_fields, "error_class", "error_msg")]
  plain <- tibble::tibble(candidate_id = c("repeat", "repeat"), status = "DONE", total_return = c(0.1, 0.2),
    !!!proof,
    params = list(list(qty = 1), list(qty = 2)), feature_params = list(list(), list()))
  review <- ledgr::ledgr_sweep_review(plain, rank_by = -total_return, n = 2)
  expect_identical(review$top$strategy_params, c("qty=2", "qty=1"))
  withr::local_options(width = 80)
  shown <- capture.output(print(review))
  header <- grep("candidate_id", shown)[[1L]]
  expect_match(shown[[header]], "^ +rank +qty candidate_id status total_return")
  expect_match(shown[[header + 2L]], "^1 +1 +2 repeat +DONE +\\+20\\.0%")
  expect_match(shown[[header + 3L]], "^2 +2 +1 repeat +DONE +\\+10\\.0%")
  dots <- tibble::tibble(candidate_id = "a", status = "DONE", total_return = 0.1,
    !!!proof,
    params = list(list(`...` = 1, `..1` = 2)), feature_params = list(list()))
  shown <- capture.output(print(ledgr::ledgr_sweep_review(dots, rank_by = total_return)))
  expect_match(shown[[grep("candidate_id", shown)[[1L]]]], "strategy_\\.\\.\\. +strategy_\\.\\.1 +candidate_id")
  # Keys grouped once: sparse distinct keys each get a column with missing cells.
  expect_identical(ledgr:::ledgr_param_columns(list(list(a = 1), list(b = 2L), list(c = "x"))),
    list(a = c(1, NA, NA), b = c(NA, 2L, NA), c = c(NA, NA, "x")))
  # An unnamed setting keeps its value under its role-prefixed column.
  unnamed <- tibble::tibble(candidate_id = c("u", "v"), status = "DONE", total_return = c(0.2, 0.1),
    !!!proof,
    params = list(list(7), list(qty = 3)), feature_params = list(list(), list()))
  shown <- capture.output(print(ledgr::ledgr_sweep_review(unnamed, rank_by = -total_return, n = 2)))
  header <- grep("candidate_id", shown)[[1L]]
  expect_match(shown[[header]], "^ +rank +strategy_ +qty candidate_id")
  expect_match(shown[[header + 2L]], "^1 +1 +7 +NA u ")
})

test_that("sweep and review prints keep wide-character IDs and settings within 80 display columns", {
  # The candidate ID and a setting value are 45 wide characters (90 columns).
  wide <- strrep("\u754c", 45L)
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, do.call(ledgr::ledgr_grid_named,
    stats::setNames(list(list(strategy = list(label = wide, qty = 1))), wide)))
  proof <- tibble::as_tibble(sweep)[c(evaluation_fields, "error_class", "error_msg")]
  plain <- tibble::tibble(candidate_id = wide, status = "DONE", total_return = 0.1,
    !!!proof,
    params = list(stats::setNames(list(wide, 1, 2L), c("label", "qty", strrep("\u754c", 20L)))),
    feature_params = list(list(fast_n = 10L)))
  withr::local_options(width = 80)
  prints <- list(sweep = capture.output(print(sweep)),
    review = capture.output(print(ledgr::ledgr_sweep_review(sweep, rank_by = -sharpe_ratio))),
    plain = capture.output(print(ledgr::ledgr_sweep_review(plain, rank_by = total_return))))
  for (name in names(prints)) {
    shown <- prints[[name]]
    expect_true(all(nchar(shown, type = "width") <= 80L), label = name)
    # The row shows a shortened ID beside its status.
    expect_true(any(grepl("^1 .*\u754c\\.\\.\\.\u754c.* DONE ", shown)), label = name)
  }
  # The shortened ID leaves room for the lead metrics; the others are named.
  expect_true(any(grepl("candidate_id +status +sharpe_ratio +total_return", prints$sweep)))
  for (key in c("max_drawdown", "n_trades")) expect_true(any(grepl(paste0("\\b", key, "\\b"), prints$sweep)), label = key)
  # A shortened setting shows in its column where the width allows.
  short_id <- tibble::tibble(candidate_id = "a", status = "DONE", total_return = 0.1,
    !!!proof,
    params = list(list(label = wide)), feature_params = list(list()))
  shown <- capture.output(print(ledgr::ledgr_sweep_review(short_id, rank_by = total_return)))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_true(any(grepl("^1 +1 \u754c+\\.\\.\\.\u754c+ +a +DONE ", shown)))
  # So does a setting whose 20-character wide name is shortened.
  wide_name <- tibble::tibble(candidate_id = "a", status = "DONE", total_return = 0.1,
    !!!proof,
    params = list(stats::setNames(list(7), strrep("\u754c", 20L))), feature_params = list(list()))
  shown <- capture.output(print(ledgr::ledgr_sweep_review(wide_name, rank_by = total_return)))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_true(any(grepl("^ +rank \u754c+\\.\\.\\.\u754c+ +candidate_id", shown)))
  expect_true(any(grepl("^1 +1 +7 a +DONE ", shown)))
  factored <- plain
  factored$candidate_id <- factor(factored$candidate_id)
  reviewed <- ledgr::ledgr_sweep_review(factored, rank_by = total_return)
  shown <- capture.output(print(reviewed))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_true(any(grepl("^1 .*\u754c\\.\\.\\.\u754c.* DONE ", shown)))
  expect_identical(reviewed$ranked$candidate_id, factored$candidate_id)
  # Values keep the full text.
  expect_identical(sweep$candidate_id, wide)
  expect_identical(sweep$params[[1L]]$label, wide)
})

test_that("a reopened sweep with a long saved ID prints a bounded title and names the full ID", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1))))
  id <- paste0(strrep("S", 100L), "1234")
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = id)
  withr::local_options(width = 80)
  shown <- capture.output(print(ledgr::ledgr_sweep_open(snapshot, id)))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_match(shown[[1L]], "^# ledgr sweep -- SSSS+\\.\\.\\.S+1234$")
  expect_true("# i Full sweep ID: attr(x, \"sweep_id\")." %in% shown)
})

test_that("grid, promotion and candidate prints render settings with one compact renderer", {
  # The 13 records of dev/audit/ws11a/round3/evidence/settings_renderers.csv
  # and their text within 30 columns, counted by hand.
  records <- list(list(), list(qty = 10), list(fast_n = 5L, qty = 10),
    list(fast_n = 5L, slow_n = 20L, qty = 10), list(a = 1, b = 2, c = 3, d = 4, e = 5, f = 6),
    list(side = "long", universe = "large caps"), list(rebalance = TRUE, cap = NA_real_),
    list(lookback_window_for_trend_estimation = 20L),
    list(label = "a fairly long descriptive string value for a parameter"),
    list(weights = c(0.5, 0.3, 0.2)), list(risk = list(max_weight = 0.2, floor = 0)),
    list(start = as.Date("2020-01-01")), list(x = NULL))
  expected <- c("{}", "{qty=10}", "{fast_n=5, qty=10}", "{fast_n=5, slow_n=20, qty=10}",
    "{a=1, b=2, c=3, d=4, e=5, f=6}", "{side=\"long\", ...}", "{rebalance=TRUE, cap=NA}",
    "{lookback_window_for_trend...}", "{label=\"a fairly long des...\"}", "{weights=<numeric[3]>}",
    "{risk=<list[2]>}", "{start=2020-01-01}", "{x=NULL}")
  withr::local_options(width = 80)
  for (k in seq_along(records)) {
    grid <- tibble::new_tibble(list(session_id = "s", candidate_label = "a",
      params_hash = strrep("0", 64L), feature_params_hash = strrep("1", 64L),
      params = list(records[[k]]), feature_params = list(list())), nrow = 1L, class = "ledgr_walk_forward_grid")
    expect_identical(capture.output(print(grid))[[3L]], paste0("  a  ", expected[[k]], "  {}"), label = k)
    context <- structure(list(run_id = "r", source = "ledgr_promote",
      promoted_at_utc = as.POSIXct("2020-01-01", tz = "UTC"), note = NULL, selected_position = 1L,
      selected_candidate = list(candidate_id = "a", params = records[[k]], feature_params = list(),
                                provenance = list(evaluation_scope = "exploratory")),
      source_sweep = list(sweep_id = "s", evaluation_scope = "exploratory"), candidate_summary = list(list()),
      identity_check = list(candidate = list(), mismatched = character(), not_recorded = character(),
                            strategy_differences = character())), class = c("ledgr_promotion_context", "list"))
    expect_true(paste("Strategy:  ", expected[[k]]) %in% capture.output(print(context)), label = k)
  }
  # A string shortened next to an escaped quote drops the partial escape and
  # keeps both delimiters.
  escaped <- tibble::new_tibble(list(session_id = "s", candidate_label = "a",
    params_hash = strrep("0", 64L), feature_params_hash = strrep("1", 64L),
    params = list(list(label = paste0(strrep("a", 16L), "\"", strrep("z", 50L)))), feature_params = list(list())),
    nrow = 1L, class = "ledgr_walk_forward_grid")
  expect_identical(capture.output(print(escaped))[[3L]], "  a  {label=\"aaaaaaaaaaaaaaaa...\"}  {}")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(dated = list(strategy = list(
    qty = 1, side = "long", start = as.Date("2020-01-01")))))
  expect_true("Strategy params:  {qty=1, side=\"long\", ...}" %in% capture.output(print(ledgr::ledgr_candidate(sweep, 1L))))
})

test_that("seeded stochastic promotion uses the selected candidate's actual execution seed", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = stats::runif(1, 1, 5)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1), seed = 25L)
  candidate <- ledgr::ledgr_candidate(sweep, 1L)
  # Independent R draws from the recorded execution seed, with caller RNG
  # restored by with_seed. The fold has one decision on each of three pulses.
  draws <- withr::with_seed(candidate$execution_seed, stats::runif(3, 1, 5))
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "stochastic")
  on.exit(close(run), add = TRUE)
  diagnostics <- ledgr::ledgr_results(run, "diagnostics")
  expect_identical(diagnostics$target_after_risk[diagnostics$stage == "decision"], draws)
  expect_identical(run$config$engine$seed, candidate$execution_seed)
})

# Routed by LDG-3307 (LTB-0946, contracts.md#contract-strategy-reproducibility):
# a walk-forward candidate copies its results' pulse-seed marker, and
# promotion refuses an old, missing or changed marker before any run.
test_that("walk-forward candidates copy the pulse-seed marker and promotion refuses old, missing or changed markers", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
  markers <- list(candidate_seed_contract = "ledgr_candidate_seed_v1", pulse_seed_contract = "ledgr_seed_v2")
  for (seed in list(7L, NULL)) {
    label <- if (is.null(seed)) "unseeded" else "seeded"
    wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_strategy_grid(qty = c(1, 2)), folds,
      ledgr::ledgr_rule_argmax("annualized_return"), seed = seed)
    close_walk_test_runs(wf$test_runs)
    expect_identical(attr(wf, "pulse_seed_contract"), "ledgr_seed_v2")
    current <- ledgr::ledgr_candidate(wf, 1L)
    expect_identical(current$provenance[names(markers)], markers, label = label)
    expect_identical(current$sweep_meta$pulse_seed_contract, "ledgr_seed_v2")
    expect_identical(is.na(current$execution_seed), is.null(seed))
    expect_identical(ledgr::ledgr_candidate_reproduction_key(current)$seed[names(markers)], markers)
    old_wf <- wf
    attr(old_wf, "pulse_seed_contract") <- "ledgr_seed_v1"
    expect_error(ledgr::ledgr_candidate(old_wf, 1L), class = "ledgr_seed_rule_mismatch")
    missing_wf <- wf
    attr(missing_wf, "pulse_seed_contract") <- NULL
    expect_error(ledgr::ledgr_candidate(missing_wf, 1L), class = "ledgr_seed_rule_mismatch")
    # LDG-3378. A damaged results object now fails before extraction.
    # Independently damage an already extracted candidate for promotion.
    old <- missing <- current
    old$provenance$pulse_seed_contract <- "ledgr_seed_v1"
    missing$provenance$pulse_seed_contract <- NULL
    changed <- current
    changed$provenance$candidate_seed_contract <- "ledgr_walk_forward_seed_v1"
    before <- ledgr::ledgr_run_list(snapshot)$run_id
    for (refused in list(old, missing, changed)) {
      e <- expect_error(ledgr::ledgr_promote(exp, refused, run_id = paste0("refused-", label)),
        class = "ledgr_seed_rule_mismatch")
      expect_s3_class(e, "ledgr_invalid_args")
    }
    expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, before)
    promoted <- ledgr::ledgr_promote(exp, current, run_id = paste0("promoted-", label))
    on.exit(close(promoted), add = TRUE)
    expect_identical(ledgr::ledgr_promotion_context(promoted)$source_sweep[names(markers)], markers)
    # qty 2 wins on the rising closes; two shares bought at 11 mark at 18.
    expect_identical(tail(ledgr::ledgr_results(promoted, "equity")$equity, 1), 1014)
    close(promoted)
    reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
    expect_identical(attr(reopened, "pulse_seed_contract"), "ledgr_seed_v2")
    expect_identical(ledgr::ledgr_candidate(reopened, 1L)$provenance[names(markers)], markers)
    # LDG-3378. The stored parent must independently agree with its runs.
    con <- ledgr:::get_connection(snapshot)
    original <- DBI::dbGetQuery(con, "SELECT * FROM walk_forward_sessions WHERE session_id = ?",
      params = list(wf$session_id))
    for (change in list(c("pulse_seed_contract", "ledgr_seed_v1"),
                        c("candidate_seed_contract", ""),
                        c("candidate_seed_contract", "ledgr_walk_forward_seed_v1"),
                        c("strategy_hash", strrep("0", 64)))) {
      set <- function(value) {
        DBI::dbExecute(con,
          paste("UPDATE walk_forward_sessions SET", change[1L], "= ? WHERE session_id = ?"),
          params = list(value, wf$session_id))
      }
      set(change[2L])
      expect_error(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id),
        class = "ledgr_walk_forward_invalid_session")
      expect_error(ledgr::ledgr_candidate(reopened, 1L), class = "ledgr_walk_forward_invalid_session")
      expect_error(ledgr::ledgr_walk_forward_grid(snapshot, wf$session_id),
        class = "ledgr_walk_forward_invalid_session")
      set(original[[change[1L]]])
    }
    original$candidate_seed_contract <- NULL
    expect_error(ledgr:::ledgr_walk_forward_session_meta(original), class = "ledgr_walk_forward_invalid_session")
  }
})

test_that("a reopened feature sweep keeps each candidate's feature rows, economics, retained series and provenance", {
  # AAA closes and opens at 10, 10, 12, 14, 15. Each candidate holds qty from
  # the pulse its SMA is ready until day 3 and is flat from day 4.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14, 15))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (is.na(ctx$average[["AAA"]]) || ctx$ts_utc >= "2020-01-04") ctx$flat() else c(AAA = params$qty)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  # a and c request the same SMA(3); b requests SMA(2).
  grid <- ledgr::ledgr_grid_named(
    a = list(feature = list(n = 3L), strategy = list(qty = 3L)),
    b = list(feature = list(n = 2L), strategy = list(qty = 3L)),
    c = list(feature = list(n = 3L), strategy = list(qty = 1L)))
  retain <- ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed")
  sweep <- ledgr::ledgr_sweep(exp, grid, retain = retain)
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "features")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "features")
  fields <- c("provenance_version", "snapshot_hash", "strategy_hash", "feature_set_hash", "master_seed",
    "candidate_seed_contract", "pulse_seed_contract", "evaluation_scope", "cost_model_hash", "risk_chain_hash")
  for (surface in list(sweep, reopened)) {
    expect_identical(surface$candidate_id, c("a", "b", "c"))
    # a buys 3 at 14 (day 4) and sells at 15; b buys 3 at 12 (day 3) and
    # sells at 15; c buys 1 at 14 and sells at 15.
    expect_identical(surface$final_equity, c(1003, 1009, 1001))
    expect_identical(surface$n_trades, c(1L, 1L, 1L))
    expect_identical(surface$avg_trade, c(3, 9, 1))
    expect_identical(surface$win_rate, c(1, 1, 1))
    prints <- surface$feature_fingerprints
    expect_type(prints, "list")
    expect_identical(lengths(prints), c(1L, 1L, 1L))
    expect_type(prints[[1]], "character")
    expect_identical(prints[[1]], prints[[3]])
    expect_false(identical(prints[[1]], prints[[2]]))
    rows <- attr(surface, "candidate_features")
    expect_identical(rows$candidate_label, c("a", "b", "c"))
    # The duplicate SMA(3) request keeps one row per requesting candidate.
    expect_identical(unlist(rows$feature_ids), c("sma_3", "sma_2", "sma_3"))
    expect_equal(unlist(rows$feature_params), c(n = 3, n = 2, n = 3), tolerance = 0)
    expect_equal(unlist(rows$params), c(qty = 3, qty = 3, qty = 1), tolerance = 0)
    returns <- ledgr::ledgr_sweep_returns(surface)
    expect_identical(returns$equity[returns$candidate_id == "b"], c(1000, 1000, 1000, 1006, 1009))
    trades <- ledgr::ledgr_sweep_trades(surface)
    expect_identical(trades$candidate_id, c("a", "b", "c"))
    expect_identical(trades$realized_pnl, c(3, 9, 1))
  }
  stable <- c("candidate_row", "status", evaluation_fields, "total_return", "annualized_return", "volatility",
    "sharpe_ratio", "max_drawdown", "time_in_market", "execution_seed", "params", "feature_params",
    "feature_fingerprints", "risk_chain_hash")
  for (column in stable) expect_identical(reopened[[column]], sweep[[column]], label = column)
  expect_identical(lapply(reopened$provenance, `[`, fields), lapply(sweep$provenance, `[`, fields))
  without_id <- function(x) as.data.frame(x)[setdiff(names(x), "sweep_id")]
  expect_identical(without_id(ledgr::ledgr_sweep_returns(reopened)), without_id(ledgr::ledgr_sweep_returns(sweep)))
  expect_identical(without_id(ledgr::ledgr_sweep_trades(reopened)), without_id(ledgr::ledgr_sweep_trades(sweep)))
  if (requireNamespace("mirai", quietly = TRUE)) {
    parallel <- ledgr::ledgr_sweep(exp, grid, retain = retain, workers = 2L)
    expect_identical(without_id(ledgr::ledgr_sweep_returns(parallel)), without_id(ledgr::ledgr_sweep_returns(sweep)))
    expect_identical(without_id(ledgr::ledgr_sweep_trades(parallel)), without_id(ledgr::ledgr_sweep_trades(sweep)))
  }
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, "b"), run_id = "features-b")
  on.exit(close(run), add = TRUE)
  again <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, "b"), run_id = "features-b")
  on.exit(close(again), add = TRUE)
  expect_identical(ledgr::ledgr_results(again, "ledger"), ledgr::ledgr_results(run, "ledger"))
  expect_identical(run$config$features$feature_set_hash, sweep$provenance[[2]]$feature_set_hash)
  expect_identical(ledgr::ledgr_results(run, "equity")$equity, c(1000, 1000, 1000, 1006, 1009))
})

test_that("a data-frame grid and the equivalent strategy grid give the same candidates through reopen and promotion", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  frame <- ledgr::ledgr_sweep(exp, data.frame(qty = c(2L, 1L)), seed = 4L)
  constructed <- ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(qty = c(2L, 1L)), seed = 4L)
  for (column in c("candidate_id", "params", "execution_seed", "provenance", "final_equity")) {
    expect_identical(frame[[column]], constructed[[column]], label = column)
  }
  keys <- lapply(list(frame, constructed), function(s) {
    key <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(s, 1L))
    key[setdiff(names(key), "source_sweep")]
  })
  expect_identical(keys[[1]], keys[[2]])
  ledgr::ledgr_sweep_save(frame, snapshot, sweep_id = "frame")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "frame")
  # An experiment without features keeps one empty feature row per candidate.
  for (surface in list(frame, reopened)) {
    expect_identical(lengths(surface$feature_fingerprints), c(0L, 0L))
    rows <- attr(surface, "candidate_features")
    expect_identical(rows$candidate_label, frame$candidate_id)
    expect_identical(lengths(rows$feature_ids), c(0L, 0L))
  }
  expect_identical(reopened$candidate_id, frame$candidate_id)
  expect_identical(reopened$params, list(list(qty = 2L), list(qty = 1L)))
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, 1L), run_id = "frame-promoted")
  on.exit(close(run), add = TRUE)
  expect_identical(run$config$params, list(qty = 2L))
  # Two shares bought at 10 on day 2 mark at 14.
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1008)
})

test_that("in sweeps and walk-forward training ctx$run_id is the candidate label and a promoted run sees its run ID", {
  # AAA opens and closes at 10 to 18. The strategy holds as many shares as the
  # last hex digit of the ID it sees and ignores its settings, so the label
  # alone decides targets, economics and the training winner.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  digit <- function(id) strtoi(substring(id, nchar(id)), 16L)
  # Generated labels: "c" and seven digits of the pair hash.
  labels <- vapply(c(2L, 1L, 6L), function(k) {
    body <- serialize(list("ledgr.candidate_label", 1L, list(k = k), list()), NULL, version = 2L)[-(1:14)]
    paste0("c", substr(digest::digest(body, algo = "sha256", serialize = FALSE), 1L, 7L))
  }, "")
  expect_identical(digit(labels), c(0L, 2L, 1L))
  seen <- new.env()
  ids <- function() {
    out <- unique(seen$ids)
    seen$ids <- NULL
    out
  }
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(id = ctx$run_id), class = c("run_id_seen", "condition")))
      c(AAA = strtoi(substring(ctx$run_id, nchar(ctx$run_id)), 16L))
    }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    grid <- data.frame(k = c(2L, 1L, 6L))
    sweep <- ledgr::ledgr_sweep(exp, grid)
    expect_identical(ids(), labels)
    expect_identical(sweep$candidate_id, labels)
    # Each candidate buys its digit's shares at 11 on day 2 and marks at 18.
    expect_identical(sweep$final_equity, 1000 + 7 * digit(labels))
    run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, 2L), run_id = "promoted")
    on.exit(close(run), add = TRUE)
    expect_identical(ids(), "promoted")
    # "d" is 13 shares, unlike the swept row's 2.
    expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1000 + 7 * 13)
    folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
    wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
    on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
    test_id <- wf$folds$test_run_id
    expect_identical(ids(), c(labels, test_id))
    # Training on rising prices selects the most shares: the second row's label.
    expect_identical(wf$selected$candidate_id, labels[[2L]])
    expect_identical(wf$test_runs[[1L]]$config$params, list(k = 1L))
    # The test run sees its own run ID: its digit's shares bought at 14 on day 5.
    fills <- ledgr::ledgr_results(wf$test_runs[[1L]], "fills")
    expect_equal(sum(fills$qty), digit(test_id), tolerance = 0)
  }, run_id_seen = function(e) seen$ids <- c(seen$ids, e$id))
})

# A walk-forward candidate carries its own cost and risk into promotion, and
# its locator attributes are verified at resolution (contracts.md#contract-execution-identity).
test_that("walk-forward candidates carry version-5 provenance with their cost and risk, and refuse a changed locator", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_fixed_fee(1),
    risk_chain = ledgr::ledgr_risk_max_weight(0.5))
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-06",
    fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  candidate <- ledgr::ledgr_candidate(wf, 1L)
  expect_identical(candidate$provenance$provenance_version, "ledgr_walk_forward_candidate_v5")
  expect_identical(candidate$provenance[c("cost_model_hash", "risk_chain_hash")],
    list(cost_model_hash = exp$cost_model_hash, risk_chain_hash = exp$risk_chain_hash))
  swept <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)), 1L)
  for (base in list(swept, candidate)) {
    for (version in list("ledgr_provenance_v1", "ledgr_provenance_v2", "ledgr_walk_forward_candidate_v1",
                         "ledgr_walk_forward_candidate_v2", "ledgr_walk_forward_candidate_v3", "ledgr_walk_forward_candidate_v4", "ledgr_provenance_v3", NULL)) {
      old <- base
      old$provenance$provenance_version <- version
      e <- expect_error(ledgr::ledgr_candidate_reproduction_key(old), class = "ledgr_sweep_schema_incompatible")
      expect_s3_class(e, "ledgr_invalid_args")
    }
  }
  plain <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  run <- ledgr::ledgr_promote(plain, candidate, run_id = "walk-forward-promoted")
  on.exit(close(run), add = TRUE)
  expect_identical(run$config$cost_model$cost_model_hash, exp$cost_model_hash)
  expect_identical(run$config$risk_chain$risk_chain_hash, exp$risk_chain_hash)
  # One share bought at 11 on day 2 with a fee of 1, marked at 11 to 18.
  expect_identical(ledgr::ledgr_results(run, "fills")$fee, 1)
  expect_identical(ledgr::ledgr_results(run, "equity")$equity, c(1000, 999:1006))
  tampered <- wf
  attr(tampered, "snapshot_hash") <- strrep("0", 64)
  expect_error(ledgr::ledgr_candidate(tampered, 1L), class = "ledgr_walk_forward_snapshot_hash_mismatch")
  moved <- wf
  attr(moved, "db_path") <- tempfile(fileext = ".duckdb")
  expect_error(ledgr::ledgr_candidate(moved, 1L), class = "LEDGR_SNAPSHOT_DB_NOT_FOUND")
})

# LCL-0474 (LDG-3310 gap re-reviews): the stored feature-row grouping returns one
# group per requested candidate row, in request order, repeats included, and
# an empty list for no request.
test_that("stored candidate feature rows group per request, keep repeated requests and return nothing for none", {
  features <- data.frame(candidate_row = c(2L, 1L, 2L), feature_id = c("b1", "a1", "b2"))
  groups <- ledgr:::ledgr_sweep_storage_candidate_feature_rows(features, c(1L, 2L, 1L))
  expect_identical(lapply(groups, `[[`, "feature_id"), list("a1", c("b1", "b2"), "a1"))
  empty <- ledgr:::ledgr_sweep_storage_candidate_feature_rows(
    data.frame(candidate_row = integer(), feature_id = character()), integer())
  expect_identical(empty, list())
})

# LDG-3453: leading constants could hide the quantity driving different returns.
test_that("sweep and review previews give varying economic settings the first slots", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$z_qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, data.frame(a_constant = TRUE, b_constant = "a",
    c_constant = 3L, z_mode = c("fast", "slow", "fast"), z_qty = c(1L, 2L, 3L)))
  expect_identical(sweep$status, rep("DONE", 3L))
  expect_length(unique(sweep$total_return), 3L)
  review <- ledgr::ledgr_sweep_review(sweep, rank_by = -total_return, n = 3L)
  expect_identical(review$top$candidate_id, rev(sweep$candidate_id))
  for (width in c(80L, 120L)) {
    for (x in list(sweep, review)) {
      shown <- withr::with_options(list(width = width), capture.output(returned <- print(x, width = width)))
      header <- grep("^# A tibble:", shown)[[1L]] + 1L
      expect_match(shown[[header]], "^ *(rank +)?z_mode +z_qty +")
      expect_match(shown[[header]], "candidate_id +status +(sharpe_ratio +total_return|total_return +sharpe_ratio)")
      expect_true(all(nchar(shown[header + 0:4], type = "width") <= width))
      if (inherits(x, "ledgr_sweep_review")) {
        expect_identical(returned, x)
        expect_identical(ledgr::ledgr_candidate(returned, 2L), ledgr::ledgr_candidate(review$ranked, 2L))
      } else {
        expect_identical(returned$params, x$params)
        expect_identical(returned$candidate_id, x$candidate_id)
        expect_identical(returned$total_return, x$total_return)
        expect_false("z_qty" %in% names(x))
      }
      expect_identical(shown, withr::with_options(list(width = width), capture.output(print(x, width = width))))
    }
  }
})
