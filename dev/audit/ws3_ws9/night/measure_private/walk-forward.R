# Part 28. Rscript walk-forward.R run LIB INPUT CANDIDATES SCRATCH OUTPUT
# INPUT is a sealed descriptor path; synthetic prepares that same descriptor.
# Private inputs supply the qualified experiment via an RDS reusable-function
# factory: input$experiment names an RDS (snapshot, universe) factory.
# check LIB OUTPUT UNUSED SCRATCH REPORT keeps one damaged output per check.
source("dev/audit/ws3_ws9/night/measure_private/reconstruction-peak.R")
p28_wf_prepare <- function(input, n) {
  stopifnot(input == "synthetic")
  x <- c(10:13, rep(14, 4), 15, 14.75, 16, 17)
  bars <- data.frame(instrument_id = "A001", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") +
    16 * 3600 + 86400 * (seq_along(x) - 1L), open = x, high = x, low = x, close = x, volume = 100)
  data <- list(bars = bars, grid = data.frame(qty = seq_len(n)), seed = 42L,
    folds = ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
      train_window = "4 days", test_window = "4 days"))
  out <- getOption("measure.scratch"); path <- file.path(out, "synthetic.duckdb")
  s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "study", price_basis = "split_adjusted")
  root <- ledgr_snapshot_info(s)$snapshot_hash[[1L]]; ledgr_snapshot_close(s)
  factory <- function(snapshot, universe) p28_wf_factory(snapshot)
  paths <- file.path(out, c("experiment.rds", "grid.csv", "folds.rds", "gap.rds", "synthetic.rds"))
  saveRDS(factory, paths[1]); write.csv(data$grid, paths[2], row.names = FALSE); saveRDS(data$folds, paths[3])
  saveRDS(ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z", train_window = "4 days", test_window = "2 days", step = "3 days"), paths[4])
  saveRDS(list(db_path = path, snapshot_id = "study", root = root, universe = "A001", axis = sort(unique(as.double(bars$ts_utc))),
    input_digest = ws3_input_digest(bars), experiment = paths[1], grid = paths[2], folds = paths[3], gap_folds = paths[4], seed = 42L, outside = FALSE), paths[5]); paths[5]
}
p28_wf_rule <- function(rule) {
  rule <- rule %||% list(metric = "annualized_return", direction = "max")
  eligible <- c("annualized_return", "volatility", "sharpe_ratio", "win_rate", "avg_trade")
  if (!is.list(rule) || !identical(sort(names(rule)), c("direction", "metric")) ||
      !identical(rule$direction, "max") || !is.character(rule$metric) || length(rule$metric) != 1L || is.na(rule$metric) || !rule$metric %in% eligible) stop("reference_argmax_required")
  if (!rule$metric %in% c("annualized_return", "sharpe_ratio")) stop("reference_metric_unverified")
  rule
}
p28_wf_input <- function(input, n) {
  m <- measure_input(input)
  for (field in c("folds", "gap_folds")) if (is.null(m[[field]])) stop("descriptor_field: ", field)
  m$grid <- read.csv(m$grid); m$folds <- measure_read_rds(m$folds); m$gap_folds <- measure_read_rds(m$gap_folds)
  m$seed <- m$seed %||% 42L
  m$rule <- p28_wf_rule(m$rule)
  m
}
p28_wf_ex <- function(s, input) {
  p28_experiment(input, s)
}
p28_wf_factory <- function(s) {
  ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat(); t[] <- params$qty; t
  }, opening = ledgr_opening(1e7), cost_model = ledgr_cost_zero())
}
p28_wf_check <- function(x) {
  p28_equal(x$selection_reference, measure_selection_reference(), "selection reference disclosure")
  p28_equal(x$folds$fold_seq, x$expected_folds, "expected folds")
  stopifnot(length(x$expected_folds) > 0L, length(x$tests) == length(x$expected_folds),
    length(x$trade_reference) == length(x$expected_folds), identical(x$rule, p28_wf_rule(x$rule)))
  previous <- NULL
  for (i in x$expected_folds) {
    r <- x$scores[x$scores$fold_seq == i & x$scores$window == "train" & x$scores$metric_name == x$rule$metric, ]
    eligible <- r[r$status == "DONE" & is.finite(r$metric_value), ]
    winner <- if (nrow(eligible)) sort(eligible$candidate_key[eligible$metric_value == max(eligible$metric_value)], method = "radix")[[1L]] else
      unique(r$candidate_key[r$params_hash == previous$params_hash & r$feature_params_hash == previous$feature_params_hash])
    stopifnot(length(winner) == 1L)
    p28_equal(x$folds$selected_candidate_key[[i]], winner, "declared argmax winner")
    previous <- r[match(winner, r$candidate_key), c("params_hash", "feature_params_hash"), drop = FALSE]
    p28_equal(p28_trade_frame(x$tests[[i]]$fills), x$trade_reference[[i]], "independent ordered held-out fills")
    p28_equal(p28_trade_frame(x$tests[[i]]$trades),
      p28_trade_frame(x$trade_reference[[i]][x$trade_reference[[i]]$side == "SELL", , drop = FALSE]), "independent ordered held-out trades")
  }
  stopifnot(identical(x$build, p28_commit()), nzchar(x$input_digest),
    all(is.finite(x$seconds)), all(x$seconds >= 0), x$n == nrow(x$grid),
    identical(x$folds$fold_seq, seq_len(nrow(x$folds))),
    all(x$folds$status == "DONE"), all(!is.na(x$scores$execution_seed)))
  p28_equal(x$folds, x$reopened_folds, "fold sequence, links and selections")
  p28_equal(x$scores, x$reopened_scores, "all score rows, seeds and economics")
  p28_equal(x$grid, x$reopened_grid, "complete reviewed population")
  p28_equal(x$candidate, x$reopened_candidate, "extraction by handle after reopening")
  p28_equal(x$promotion, x$repeat_promotion, "same-view promotion reuse")
  p28_equal(x$promotion, x$reopened_promotion, "persisted promotion context")
  p28_equal(x$promoted, x$repeat_promoted, "same-view economic reuse")
  p28_equal(x$tests, x$reopened_tests, "held-out economics after reopening")
  for (i in seq_along(x$tests)) {
    test <- x$tests[[i]]; rows <- x$scores[x$scores$fold_seq == i & x$scores$window == "test", ]
    stopifnot(identical(test$run_id, x$folds$test_run_id[[i]]),
      all(rows$execution_seed == test$seed), !anyDuplicated(rows$metric_name))
    for (k in rows$metric_name) {
      expected <- switch(k, final_equity = tail(test$equity$equity, 1L),
        n_trades = sum(test$fills$action == "CLOSE"), test$metrics[[k]])
      p28_equal(rows$metric_value[rows$metric_name == k], as.double(expected), paste("held-out metric", k))
    }
    if (i > 1L) stopifnot(min(as.double(test$equity$ts_utc)) > max(as.double(x$tests[[i-1L]]$equity$ts_utc)))
  }
  stopifnot(identical(x$gap_class, "ledgr_walk_forward_gapped_carry"))
}
p28_wf_economics <- function(bt, universe) {
  p28_run_universe(bt$config, universe)
  list(run_id = bt$run_id, seed = bt$config$engine$seed, metrics = ledgr_compute_metrics(bt),
    fills = ledgr_results(bt, "fills"), trades = ledgr_results(bt, "trades"), equity = ledgr_results(bt, "equity"), ledger = ledgr_results(bt, "ledger"))
}
p28_trade_columns <- c("ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl")
p28_trade_frame <- function(x) as.data.frame(lapply(x[p28_trade_columns], identity), row.names = NULL)
p28_reference_long <- function(d) {
  if (any(d$position_after[is.finite(d$position_after)] < 0)) stop("reference_long_only_required")
}
p28_trade_reference <- function(bt) {
  # Primitive durable ledger, independently of the fill/trade reconstruction reader.
  d <- ledgr_results(bt, "diagnostics"); p28_reference_long(d); stopifnot(all(d$position_after[is.finite(d$position_after)] >= 0))
  e <- as.data.frame(ledgr_results(bt, "ledger")); fills <- e[e$event_type == "FILL", ]
  if (any(fills$fee != 0)) stop("reference_zero_fees_required")
  e <- tryCatch(p28_fill_reference(fills, bt$config$opening)$fills, error = function(e) stop("reference_complete_lots_required"))
  p28_trade_frame(e)
}
p28_wf_run <- function(input, n, scratch) {
  data <- p28_wf_input(input, n)
  path <- file.path(scratch, "study.duckdb")
  if (file.exists(path)) stop("A fresh study store is required")
  # Exact untimed fold replay on a separate copy preserves seeds and carried openings.
  study <- function(ex) tryCatch({
    w <- ledgr_walk_forward(ex, data$grid, data$folds, ledgr_rule_argmax(data$rule$metric), seed = data$seed)
    if (any(grepl("short_exposure_unsupported", w$scores$error_class))) stop("reference_long_only_required")
    w
  }, ledgr_short_exposure_unsupported = function(e) stop("reference_long_only_required"))
  qualify <- function() {
    s <- measure_copy(data, file.path(scratch, "qualification.duckdb")); on.exit(ledgr_snapshot_close(s))
    ex <- p28_wf_ex(s, data); p28_payload(ex, data, data$grid)
    measure_universe(ex, data)
    fees <- Filter(function(step) identical(step$stage, "fee_adder"), ex$cost_plan$steps)
    if (any(vapply(fees, function(step) any(unlist(step$args) != 0), TRUE))) stop("reference_zero_fees_required")
    if (any(ex$opening$positions < 0)) stop("reference_long_only_required")
    w <- study(ex)
    on.exit(lapply(w$test_runs, function(bt) if (inherits(bt, "ledgr_backtest")) close(bt)), add = TRUE, after = FALSE)
    if (any(!vapply(w$test_runs, inherits, TRUE, "ledgr_backtest"))) stop("reference_test_handle_unavailable")
    invisible(lapply(w$test_runs, p28_trade_reference))
  }
  qualify()
  setup <- p28_clock(function() measure_copy(data, path))
  s <- setup$value; on.exit(ledgr_snapshot_close(s), add = TRUE)
  ex <- p28_wf_ex(s, data)
  rolling <- p28_clock(function() study(ex))
  w <- rolling$value
  on.exit(lapply(w$test_runs, function(bt) if (inherits(bt, "ledgr_backtest")) close(bt)), add = TRUE)
  if (any(!vapply(w$test_runs, inherits, TRUE, "ledgr_backtest"))) stop("reference_test_handle_unavailable")
  trade_reference <- lapply(w$test_runs, p28_trade_reference)
  tests <- lapply(w$test_runs, p28_wf_economics, universe = data$universe)
  view <- ledgr_walk_forward_open(s, w$session_id)
  grid <- ledgr_walk_forward_grid(s, w$session_id)
  extract <- p28_clock(function() ledgr_candidate(view, fold_seq = 1L))
  candidate <- extract$value
  promotion <- p28_clock(function() ledgr_promote(ex, candidate, run_id = "promoted", note = "prep28"))
  bt <- promotion$value; on.exit(close(bt), add = TRUE)
  context <- ledgr_promotion_context(bt); economics <- p28_wf_economics(bt, data$universe)
  close_first <- p28_clock(function() close(bt))
  # Reuse the identical candidate, including its whole reviewed selection_view.
  again <- p28_clock(function() ledgr_promote(ex, candidate, run_id = "promoted", note = "prep28"))
  bt2 <- again$value; on.exit(close(bt2), add = TRUE)
  repeat_context <- ledgr_promotion_context(bt2); repeat_economics <- p28_wf_economics(bt2, data$universe)
  close(bt2)
  ledgr_snapshot_close(s)
  s <- ledgr_snapshot_open(path, data$snapshot_id, verify = TRUE)
  restored <- ledgr_walk_forward_open(s, w$session_id)
  read_tests <- lapply(restored$test_runs, function(id) {
    b <- ledgr_run_open(s, id); on.exit(close(b)); p28_wf_economics(b, data$universe)
  })
  b <- ledgr_run_open(s, "promoted"); reopened_context <- ledgr_promotion_context(b); close(b)
  # Public carry policy rejects gaps; no fault injection in package code.
  gap_class <- NA_character_
  gap_class <- tryCatch({ ledgr_walk_forward(p28_wf_ex(s, data), data$grid, data$gap_folds,
    ledgr_rule_argmax(data$rule$metric), seed = data$seed); "accepted" }, error = function(e) class(e)[[1L]])
  x <- list(build = p28_commit(), input_digest = data$input_digest, selection_reference = measure_selection_reference(),
    expected_folds = seq_along(data$folds), rule = data$rule, trade_reference = trade_reference,
    n = n, grid = grid, reopened_grid = ledgr_walk_forward_grid(s, w$session_id),
    folds = w$folds, reopened_folds = restored$folds, scores = w$scores, reopened_scores = restored$scores,
    candidate = candidate, reopened_candidate = ledgr_candidate(restored, fold_seq = 1L),
    tests = tests, reopened_tests = read_tests, promotion = context, repeat_promotion = repeat_context,
    reopened_promotion = reopened_context, promoted = economics, repeat_promoted = repeat_economics,
    gap_class = gap_class, seconds = c(setup = setup$seconds, rolling = rolling$seconds, extraction = extract$seconds,
      promotion = promotion$seconds, repeat_promotion = again$seconds, close_first = close_first$seconds))
  closing <- p28_clock(function() {
    lapply(w$test_runs, function(b) if (inherits(b, "ledgr_backtest")) close(b))
    ledgr_snapshot_close(s)
  })
  x$seconds <- c(x$seconds, close_tests_snapshot = closing$seconds)
  x
}
p28_wf_main <- function(a) {
  stopifnot(length(a) == 6L); p28_start(a[[2L]], a[[5L]])
  if (a[[1L]] == "check") {
    x <- measure_read_rds(a[[3L]], verify_digest = TRUE)
    measure_binding(x$input_files$input, x$input_files$grid, x$input_files); p28_wf_check(x)
    fields <- c("build", "input_digest", "seconds", "n", "reopened_folds", "reopened_scores", "reopened_grid",
      "reopened_candidate", "repeat_promotion", "reopened_promotion", "repeat_promoted", "reopened_tests", "gap_class")
    report <- p28_faults(x, p28_wf_check, fields, file.path(a[[5L]], "planted"))
    write.csv(report, a[[6L]], row.names = FALSE); return(invisible(NULL))
  }
  stopifnot(a[[1L]] == "run", !file.exists(a[[6L]]))
  binding <- measure_binding(a[[3L]])
  x <- p28_wf_run(a[[3L]], as.integer(a[[4L]]), a[[5L]])
  p28_wf_check(x)
  p28_csv(data.frame(clock = names(x$seconds), seconds = unname(x$seconds)), paste0(a[[6L]], ".csv"))
  # Independent full public answers for later untimed session-reader counts.
  s <- ledgr_snapshot_open(file.path(a[[5L]], "study.duckdb"), measure_read_rds(a[[3L]])$snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(s), add = TRUE)
  b <- ledgr_run_open(s, x$folds$test_run_id[[1L]]); on.exit(close(b), add = TRUE)
  data <- p28_wf_input(a[[3L]], as.integer(a[[4L]]))
  m <- p28_oracle(s, b, NULL, "heldout", x$input_digest, identity = data)
  m$session_id <- x$folds$session_id[[1L]]
  m$reference$session <- ledgr_walk_forward_open(s, m$session_id)
  m$reference$folds <- ledgr_walk_forward_folds(s, m$session_id)
  m$reference$scores <- ledgr_walk_forward_scores(s, m$session_id)
  m$reference$grid <- ledgr_walk_forward_grid(s, m$session_id)
  promoted <- ledgr_run_open(s, "promoted"); on.exit(close(promoted), add = TRUE)
  m$reference$promotion <- ledgr_promotion_context(promoted)
  m$reference$promotion_id <- m$reference$promotion
  m$promotion_run_id <- "promoted"
  count_experiment <- data$experiment
  m$experiment <- data$experiment; m$grid <- measure_read_rds(a[[3L]])$grid; m$outside <- data$outside
  keys <- c("overview", "metrics", "tables", "history", "reference")
  m$answers <- paste0(a[[6L]], ".answers.rds"); saveRDS(m[keys], m$answers)
  m[keys] <- NULL; p28_manifest_check(m); saveRDS(m, paste0(a[[6L]], ".input.rds"))
  m$experiment <- count_experiment; saveRDS(m, paste0(a[[6L]], ".counts.rds"))
  stopifnot(identical(names(measure_read_rds(m$answers)), keys), is.character(measure_read_rds(paste0(a[[6L]], ".counts.rds"))$experiment)); p28_manifest_check(measure_read_rds(paste0(a[[6L]], ".input.rds")))
  x$input_files <- measure_binding(a[[3L]], expected = binding)
  measure_publish(x, a[[6L]]) # Only after all output and manifest checks succeed.
}
if (sys.nframe() == 0L) measure_launch(function() p28_entry(p28_wf_main, commandArgs(TRUE), "dev/audit/ws3_ws9/night/measure_private/walk-forward.R"), commandArgs(TRUE), "dev/audit/ws3_ws9/night/measure_private/walk-forward.R", if (commandArgs(TRUE)[1] %in% c("schedule", "schedule-check")) 7L else 6L)
