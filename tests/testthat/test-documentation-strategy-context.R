# contracts.md#contract-documentation-strategy-context
# Independent reference: the authored public surface table, not a table
# generated from runtime observations; small executed portfolio examples.

test_that("the authored table matches both callback surfaces including held nonmembers and an empty axis", {
  lines <- readLines(file.path(documentation_root(), "man", "ledgr_strategy_context.Rd"), warn = FALSE)
  text <- lines[grepl("^(top|plane) \\|", lines)]
  surface <- as.data.frame(do.call(rbind, lapply(strsplit(text, "|", fixed = TRUE), trimws)), stringsAsFactors = FALSE)
  names(surface) <- c("scope", "member", "applies", "shape", "axis", "units", "missingness", "counterpart")
  expect_identical(anyDuplicated(surface$member), 0L)
  expect_true(all(nzchar(as.matrix(surface))))
  membership <- data.frame(effective_from = ledgr::ledgr_utc(c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z")),
    knowledge_time = ledgr::ledgr_utc(c("2020-01-01T15:00:00Z", "2020-01-02T15:00:00Z")))
  membership$members <- list("AAA", character())
  sessions <- availability_snapshot(list(AAA = rep(10, 4)), families = list(
    ledgr::ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(sessions), add = TRUE)
  native <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 4))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(native), add = TRUE)
  strategy <- function(ctx, params) {
    table <- params$surface
    table$member[table$member == "declared_feature"] <- "signal"
    public <- names(ctx)[!startsWith(names(ctx), ".")]
    # Base refusals survive the runner's error boundary with their detail;
    # a failed testthat expectation inside a callback loses its restart there.
    if (!setequal(public, table$member)) stop("The authored table and callback members differ.")
    for (i in seq_along(table$member)) {
      value <- ctx[[table$member[[i]]]]
      shape <- table$shape[[i]]
      valid <- switch(shape, "function" = is.function(value), list = is.list(value),
        nullable_scalar = is.null(value) || (is.numeric(value) && length(value) == 1L),
        character_scalar = is.character(value) && length(value) == 1L, character_vector = is.character(value),
        numeric_scalar = is.double(value) && length(value) == 1L, numeric_vector = is.double(value),
        double_vector = is.double(value), logical_vector = is.logical(value), FALSE)
      if (!valid) stop(paste("The documented shape differs for", table$member[[i]]))
      if (table$scope[[i]] == "plane") {
        if (length(value) != length(ctx$universe) || !identical(names(value), ctx$universe)) {
          stop(paste("The documented axis differs for", table$member[[i]]))
        }
      }
      if (table$missingness[[i]] == "never" && !is.function(value) && anyNA(value)) stop("Unexpected missing context value.")
    }
    if (params$declared) {
      day <- substr(ctx$ts_utc, 1L, 10L)
      if (day == "2020-01-02") {
        stopifnot(identical(ctx$members, character()), identical(ctx$universe, "AAA"), identical(ctx$position, c(AAA = 1)))
      }
      if (day >= "2020-01-03") stopifnot(identical(ctx$universe, character()))
      return(if (day == "2020-01-01") ctx$hold() else ctx$flat())
    }
    stopifnot(identical(ctx$universe, "AAA"))
    ctx$hold()
  }
  for (declared in c(FALSE, TRUE)) {
    exp <- ledgr::ledgr_experiment(if (declared) sessions else native, strategy,
      features = ledgr::ledgr_feature_map(signal = ledgr::ledgr_ind_sma(2)),
      universe = if (declared) ledgr::ledgr_universe_members("u") else "AAA",
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero())
    expect_no_error(bt <- ledgr::ledgr_run(exp, params = list(surface = as.list(surface), declared = declared),
      run_id = "surface", seed = 1L))
    on.exit(close(bt), add = TRUE)
    expect_identical(ledgr::ledgr_run_info(exp$snapshot, "surface")$status, "DONE")
    close(bt)
  }
})

test_that("contracted teaching articles keep their examples enabled and errors visible", {
  for (article in c("causal-history", "strategy-development", "minimum-variance", "strategy-authoring-tools")) {
    lines <- readLines(file.path(documentation_root(), "vignettes", paste0(article, ".qmd")), warn = FALSE)
    expect_false(any(grepl("^\\s*#\\|\\s*(eval:\\s*false|error:\\s*true)\\s*$", lines)), info = article)
  }
})

test_that("strategy-development labelled examples produce hand targets through warmup and returns", {
  lines <- readLines(file.path(documentation_root(), "vignettes", "strategy-development.qmd"), warn = FALSE)
  env <- new.env(parent = as.environment("package:ledgr"))
  for (label in c("hold-example", "flat-strategy", "return-strategy", "return-strategy-helpers")) {
    start <- which(lines == paste0("#| label: ", label))
    expect_length(start, 1L)
    end <- which(seq_along(lines) > start & lines == "```")[[1L]]
    eval(parse(text = lines[(start + 1L):(end - 1L)]), env)
  }
  members <- data.frame(effective_from = ledgr::ledgr_utc("2019-12-31T16:00:00Z"),
    knowledge_time = ledgr::ledgr_utc("2019-12-31T15:00:00Z"))
  members$members <- list("AAA")
  snapshot <- availability_snapshot(list(AAA = c(rep(10, 5), 20), BBB = c(rep(20, 5), 10)),
    families = list(ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, env$positive_return,
    universe = ledgr::ledgr_universe_members("u"),
    features = list(ledgr::ledgr_ind_returns(5L)),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(BBB = 2), cost_basis = c(BBB = 20)),
    cost_model = ledgr::ledgr_cost_zero())
  early <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-01T16:00:00Z")
  late <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-06T16:00:00Z")
  on.exit(close(early), add = TRUE)
  on.exit(close(late), add = TRUE)
  expect_identical(early$members, "AAA")
  # The article's hold-and-edit predicate retains the two-share nonmember.
  expect_equal(c(env$hold_unless_down(early, list())), c(AAA = 0, BBB = 2), tolerance = 0)
  expect_equal(c(env$flat_strategy(late, list())), c(AAA = 0, BBB = 0), tolerance = 0)
  for (strategy in c("positive_return", "positive_return_helpers")) {
    expect_equal(c(env[[strategy]](early, list(min_return = 0, qty = 10))), c(AAA = 0, BBB = 0), tolerance = 0)
    expect_equal(c(env[[strategy]](late, list(min_return = 0, qty = 10))), c(AAA = 10, BBB = 0), tolerance = 0)
  }
})

test_that("authoring article examples allocate, reserve a leaver, hold missing inputs and enter then exit", {
  lines <- readLines(file.path(documentation_root(), "vignettes", "strategy-authoring-tools.qmd"), warn = FALSE)
  env <- new.env(parent = as.environment("package:ledgr"))
  for (label in c("top-momentum", "trend-momentum", "weekly-trend-momentum", "pattern-leavers", "pattern-position-facts-state")) {
    start <- which(lines == paste0("#| label: ", label))
    expect_length(start, 1L)
    end <- which(seq_along(lines) > start & lines == "```")[[1L]]
    # The first expression is the visible strategy definition; subsequent expressions
    # run it on the article's larger demo data, which this hand example replaces.
    eval(parse(text = lines[(start + 1L):(end - 1L)])[[1L]], env)
  }
  members <- data.frame(effective_from = ledgr::ledgr_utc("2019-12-31T16:00:00Z"),
    knowledge_time = ledgr::ledgr_utc("2019-12-31T15:00:00Z"))
  members$members <- list(c("AAA", "BBB"))
  snapshot <- availability_snapshot(list(AAA = rep(10, 10), BBB = rep(20, 10), OLD = rep(5, 10)),
    families = list(ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, env$weekly_trend_momentum,
    universe = ledgr::ledgr_universe_members("u"),
    features = list(ledgr::ledgr_ind_returns(5L), ledgr::ledgr_ind_sma(10L)),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(OLD = 4), cost_basis = c(OLD = 5)),
    portfolio_state = list(decisions_seen = 0L), cost_model = ledgr::ledgr_cost_zero())
  early <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-01T16:00:00Z")
  late <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-10T16:00:00Z")
  on.exit(close(early), add = TRUE)
  on.exit(close(late), add = TRUE)
  # Equity 120, of which OLD reserves 20: equal members split the remaining 100.
  expect_equal(c(env$rotation_with_leavers(late, list(n = 2L, keep_leavers = TRUE))),
    c(AAA = 5, BBB = 2, OLD = 4), tolerance = 0)
  # The predicate cannot silently dispose of a held nonmember: the article
  # requires a deliberate leaver policy, demonstrated by rotation_with_leavers.
  expect_error(env$trend_momentum(late, list(invested = 1)), "Held index leavers need an explicit decision",
    fixed = TRUE, class = "ledgr_invalid_strategy_result")
  expect_equal(c(env$rotation_with_leavers(late, list(n = 0L, keep_leavers = TRUE))),
    c(AAA = 0, BBB = 0, OLD = 4), tolerance = 0)
  held <- env$weekly_trend_momentum(early, list(invested = 1))
  expect_equal(c(held$targets), c(AAA = 0, BBB = 0, OLD = 4), tolerance = 0)
  members_only <- ledgr::ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"),
    ts_utc = "2020-01-10T16:00:00Z", cash = 100,
    features = list(ledgr::ledgr_ind_returns(5L), ledgr::ledgr_ind_sma(10L)))
  on.exit(close(members_only), add = TRUE)
  expect_equal(c(env$top_momentum(members_only, list(n = 2L, invested = 1))), c(AAA = 5, BBB = 2), tolerance = 0)
  expect_equal(c(env$trend_momentum(members_only, list(invested = 1))), c(AAA = 0, BBB = 0), tolerance = 0)
  # The article's stateful stop enters two shares, then exits below its peak of 10.
  stop_snapshot <- availability_snapshot(list(AAA = c(10, 8, 8)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(stop_snapshot), add = TRUE)
  stop_exp <- ledgr::ledgr_experiment(stop_snapshot, env$trailing_stop, asset_state = list(peak = NA_real_),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(stop_exp, params = list(stop = 0.05, wait = 5L), run_id = "article-stateful")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$side, c("BUY", "SELL"))
  expect_identical(fills$qty, c(2, 2))
  expect_identical(fills$price, c(8, 8))
})

# Cut 17 LDG-3083: execute the article's own solver, with a symmetric
# two-asset covariance whose constrained minimum is one half in each asset.
test_that("the minimum-variance article holds warmup and solves a symmetric admitted history", {
  skip_if_not_installed("quadprog")
  lines <- readLines(file.path(documentation_root(), "vignettes", "minimum-variance.qmd"), warn = FALSE)
  start <- which(lines == "#| label: strategy")
  end <- which(seq_along(lines) > start & lines == "```")[[1L]]
  env <- new.env(parent = as.environment("package:ledgr"))
  eval(parse(text = lines[(start + 1L):(end - 1L)]), env)
  # Return vectors (1, -1/2, 1, -1/2) and (-1/2, 1, -1/2, 1)
  # have equal positive variance; terminal prices are 20 and 10.
  snapshot <- availability_snapshot(list(AAA = c(10, 20, 10, 20, 10, 20), BBB = c(20, 10, 20, 10, 20, 10),
    MISS = c(10, NA, NA, NA, NA, 10)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, env$min_variance, features = list(ledgr::ledgr_ind_returns(1L)),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  params <- list(lookback = 4L, min_instruments = 2L, covariance_shrinkage = 0.5, equity_fraction = 0.8)
  early <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-01T16:00:00Z")
  on.exit(close(early), add = TRUE)
  expect_identical(env$min_variance(early, params)$intent_reason, "insufficient_sample")
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-06T16:00:00Z")
  on.exit(close(ctx), add = TRUE)
  result <- env$min_variance(ctx, params)
  expect_identical(result$intent_reason, "rebalanced")
  # Solver floating arithmetic can fall one ulp below an integer before floor;
  # take a cash fraction giving noninteger 20.25 and 40.5 shares instead.
  params$equity_fraction <- 0.81
  result <- env$min_variance(ctx, params)
  expect_equal(c(result$targets), c(AAA = 20, BBB = 40, MISS = 0), tolerance = 0)
  bt <- ledgr::ledgr_run(exp, params = params, run_id = "article-estimate")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$status, "DONE")
  membership <- data.frame(effective_from = ledgr::ledgr_utc(c("2019-12-31T16:00:00Z", "2020-01-06T16:00:00Z")),
    knowledge_time = ledgr::ledgr_utc(c("2019-12-31T15:00:00Z", "2020-01-06T15:00:00Z")))
  membership$members <- list(c("AAA", "BBB"), "AAA")
  changing <- availability_snapshot(list(AAA = c(10, 20, 10, 20, 10, 20), BBB = c(20, 10, 20, 10, 20, 10)),
    families = list(ledgr::ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(changing), add = TRUE)
  leaver_exp <- ledgr::ledgr_experiment(changing, env$min_variance, universe = ledgr::ledgr_universe_members("u"),
    features = list(ledgr::ledgr_ind_returns(1L)), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 1), cost_basis = c(BBB = 10)))
  leaver <- ledgr::ledgr_pulse_snapshot(leaver_exp, ts_utc = "2020-01-06T16:00:00Z")
  on.exit(close(leaver), add = TRUE)
  params$min_instruments <- 1L
  # One admitted asset receives the budget; the held leaver is explicitly sold.
  expect_equal(c(env$min_variance(leaver, params)$targets), c(AAA = 40, BBB = 0), tolerance = 0)
})

test_that("causal-history visible reads and its single-read estimator execute on a small sealed snapshot", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 10, 11, 12, 12), BBB = c(20, 20, 21, 21, 20, 20),
    CCC = c(30, 30, 30, 33, 33, 33)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  lines <- readLines(file.path(documentation_root(), "vignettes", "causal-history.qmd"), warn = FALSE)
  start <- which(lines == "#| label: portfolio")
  end <- which(seq_along(lines) > start & lines == "```")[[1L]]
  env <- new.env(parent = as.environment("package:ledgr"))
  # Evaluate the visible strategy definition, stopping before its example's
  # experiment declaration (whose universe is the larger teaching data).
  code <- lines[(start + 1L):(end - 1L)]
  code <- code[seq_len(which(code == "estimating <- ledgr_experiment(") - 1L)]
  eval(parse(text = code), env)
  exp <- ledgr::ledgr_experiment(snapshot, env$estimate, features = list(ledgr::ledgr_ind_returns(1L)),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-06T16:00:00Z")
  on.exit(close(ctx), add = TRUE)
  frame <- ctx |> ledgr::ledgr_history_frame(bar = "close", lookback = Inf)
  expect_identical(names(frame), c("ts_utc", "AAA", "BBB", "CCC"))
  expect_identical(frame$AAA, c(10, 11, 10, 11, 12, 12))
  returns <- ctx |> ledgr::ledgr_history_matrix(feature = "return_1", lookback = 3L)
  return_frame <- ctx |> ledgr::ledgr_history_frame(feature = "return_1", lookback = 3L)
  expect_identical(as.matrix(returns), as.matrix(ledgr::ledgr_history_matrix(return_frame)))
  expect_identical(colnames(returns), c("AAA", "BBB", "CCC"))
  expect_identical(ledgr::ledgr_history_info(returns)$included_ids, c("AAA", "BBB", "CCC"))
  expect_true(ledgr::ledgr_passed_warmup(returns))
  # The last return is zero for all three: hand-computable tail, not a second estimator.
  expect_equal(unname(tail(as.matrix(returns), 1)), matrix(c(0, 0, 0), nrow = 1), tolerance = 0)
  target <- env$estimate(ctx, list(lookback = 3L, keep = TRUE))
  expect_identical(names(target), c("AAA", "BBB", "CCC"))
  expect_true(all(is.finite(target) & target >= 0))
  bt <- ledgr::ledgr_run(exp, params = list(lookback = 3L, keep = TRUE), run_id = "history-estimate")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$status, "DONE")
})
