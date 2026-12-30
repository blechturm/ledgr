#' Run walk-forward evaluation
#'
#' `ledgr_walk_forward()` orchestrates fold-local train sweeps, deterministic
#' scalar candidate selection, and selected-candidate test runs over the
#' existing `ledgr_sweep()` and `ledgr_run()` execution machinery.
#' The returned object carries a `degradation` table that compares the selected
#' train score to the selected test score before secondary result surfaces.
#'
#' @param exp A `ledgr_experiment`.
#' @param grid An ordinary rectangular data frame, a `ledgr_strategy_grid`, or
#'   a `ledgr_executable_grid`.
#' @param folds A `ledgr_fold_list`.
#' @param selection_rule A rule created by [ledgr_rule_argmax()] or
#'   [ledgr_rule_argmin()].
#' @param seed Optional master seed for deterministic per-row execution seeds.
#'   `NULL` (the default) runs every training and test row unseeded.
#'   Otherwise the fold sequence, train or test role and both effective
#'   parameter records determine each draw from the master seed.
#' @param opening_state_policy Either `"carry_test_state"` or
#'   `"flat_test_state"`. The default carries selected test-run terminal state
#'   into the next test run and requires contiguous test windows (see
#'   Details). Flat-test state is an explicit cold-start opt-in.
#' @param no_selection What a fold does when no training candidate has a
#'   finite, `DONE` selection metric. `"previous"` (the default) runs the test
#'   window with the strategy and feature settings last selected in training,
#'   or, before any training window has selected, runs no test window and
#'   leaves the carried opening unchanged. `"fail"` stops the session with
#'   `ledgr_walk_forward_no_selection`. Each fold records its `selection_source`
#'   (`"train"`, `"previous"` or `"none"`), and the policy is part of the
#'   session identity.
#' @param workers Whole-number worker count used by each fold's training
#'   sweep. The default `1` is sequential; `2` uses the supported staged
#'   local-worker path. Larger counts run but are not part of the measured
#'   history-worker support claim. Worker count is not research identity.
#' @param worker_packages Optional character vector of packages to attach on
#'   training workers. Strategy code must qualify external calls with `pkg::fn()`.
#' @param ... Reserved for later walk-forward options; any argument refuses
#'   with `ledgr_invalid_args`. A retired run control (`execution_mode`,
#'   `event_mode`, `db_live`, `checkpoint_every`, `telemetry_stride`) refuses
#'   by name with class `ledgr_retired_control`.
#' @return A `ledgr_walk_forward_results` list with `folds`, `scores`,
#'   `selected`, `degradation`, fold-aligned `test_runs` and
#'   `candidate_comparison`, every training candidate of every fold beside
#'   its selection and test (see [print.ledgr_candidate_comparison()]).
#'   `test_runs` is a plain list of length `nrow(folds)` with names identical
#'   to `as.character(folds$fold_seq)`. Each slot holds its fold's live
#'   backtest handle or `NULL` when the fold exposes no test. Reopened results
#'   hold run ID strings in exposed slots (see [ledgr_walk_forward_open()]).
#' @details
#' v1 walk-forward scores scalar train-window candidates, selects one candidate
#' per fold, and runs only that selected candidate on the matching test window.
#' It is not PBO, CSCV, CPCV, DSR, benchmark-relative diagnostics, OMS,
#' paper/live trading, or a selection-integrity correction. Walk-forward
#' evidence is only as survivorship-safe as the sealed snapshot and universe
#' semantics it evaluates.
#'
#' Exact training ties use the lowest candidate key in radix order. Version
#' 0.3.0 changes the key encoding. When training scores tie exactly, a different
#' winner can change held-out trades and the state carried into later folds.
#' A near tie still selects the better score.
#'
#' With the default `opening_state_policy = "carry_test_state"`, test windows
#' are path-dependent: each completed selected test run can seed the next test
#' opening state. Per-fold test metrics are therefore not independent. Carrying
#' needs test windows in time order that touch exactly: when a trading day lies
#' between two consecutive test windows, positions would cross it unvalued, and
#' when a test window starts before the previous one ends (overlap or reverse
#' order), it would open from that window's later state. The call refuses both
#' before running anything, with `ledgr_walk_forward_gapped_carry` or
#' `ledgr_walk_forward_overlapping_carry`. Use folds whose `step` equals
#' `test_window`, or `"flat_test_state"`, which accepts any layout.
#'
#' Rerunning with the same arguments reopens and rescores each selected
#' DONE or INCOMPLETE test. If status lookup or reopening fails, the
#' original error reaches the caller and the published session stays
#' intact. Even identical data under another snapshot ID cannot reopen
#' the original test (`ledgr_run_not_found`). A missing or unfinished
#' test starts at its first pulse with the same settings, window and seed.
#' A fresh execution failure records a failed fold with its training scores.
#' A failed fold may have a committed run after failed scoring or only an
#' intended run ID after failed invocation. Find the ID in
#' `folds$test_run_id` and use the verified run reader [ledgr_run_open()]
#' to establish whether the run is available.
#'
#' Numeric indices in the originally returned `test_runs` align with
#' `fold_seq`. An unknown character name also returns `NULL`, so check
#' membership in `names(wf$test_runs)` before a named lookup.
#' `length(wf$test_runs)` counts recorded folds. For available tests only,
#' use `Filter(Negate(is.null), wf$test_runs)`. For cleanup, close handles
#' you own with `if (inherits(run, "ledgr_backtest")) close(run)`.
#'
#' Fold boundaries on the snapshot's first or last date resolve to its first
#' or last session; a date outside the snapshot refuses. Anchored
#' fold definitions intentionally grow the train window over time, so compute
#' cost grows with later folds and larger candidate grids. `metric_diff_abs` is
#' `test_metric_value - train_metric_value`; whether a positive value indicates
#' improvement or degradation depends on the selection rule direction.
#'
#' Every training and test window warms features from earlier eligible history,
#' starting at the experiment's data start. Availability-aware windows also read
#' mark and entitlement history from the data start through the same causal
#' preparation. The scoring bounds govern decisions, fills, equity and metric
#' input. Under `"carry_test_state"` the test windows form one economic chain:
#' each window except the last executes its final decision at
#' the following session's open, and the next window opens from the resulting
#' cash, positions, FIFO lots, unsettled corporate-action entitlements and
#' frozen holdings. Strategy state does not cross a window. The chain equals one
#' run with the selected parameters switching at the same decision pulses.
#' The last window, `"flat_test_state"` windows and standalone runs keep the
#' terminal rule: a final decision is recorded but not executed.
#' `cold_start_distorted` describes distortion from opening positions.
#' @export
ledgr_walk_forward <- function(exp,
                               grid,
                               folds,
                               selection_rule,
                               seed = NULL,
                               opening_state_policy = c("carry_test_state", "flat_test_state"),
                               no_selection = c("previous", "fail"),
                               workers = 1L,
                               worker_packages = NULL,
                               ...) {
  ledgr_rng_force_args()
  no_selection_choice <- match.arg(no_selection)
  opening_state_policy_choice <- match.arg(opening_state_policy)
  ledgr_rng_preserve_caller(ledgr_walk_forward_impl(
    exp = exp,
    grid = grid,
    folds = folds,
    selection_rule = selection_rule,
    seed = seed,
    opening_state_policy = opening_state_policy_choice,
    no_selection = no_selection_choice,
    workers = workers,
    worker_packages = worker_packages,
    ...
  ))
}

ledgr_walk_forward_impl <- function(exp,
                                    grid,
                                    folds,
                                    selection_rule,
                                    seed,
                                    opening_state_policy,
                                    no_selection,
                                    workers,
                                    worker_packages,
                                    ...) {
  workers <- ledgr_parallel_workers_normalize(workers)
  ledgr_refuse_retired_controls(...names(), "supplied to ledgr_walk_forward()")
  dots <- list(...)
  if (length(dots) > 0L) {
    rlang::abort("`...` is reserved for future walk-forward options.", class = "ledgr_invalid_args")
  }
  if (!inherits(exp, "ledgr_experiment")) {
    rlang::abort("`exp` must be a ledgr_experiment object.", class = "ledgr_invalid_args")
  }
  ledgr_strategy_check(exp)
  ledgr_refuse_retired_controls(names(exp$control), "in the experiment control")
  ledgr_quantity_step_policy(exp$quantity_step, "The experiment's `quantity_step`")
  grid <- ledgr_executable_grid_normalize(grid, arg = "grid")
  release <- ledgr_snapshot_hold(exp$snapshot)
  on.exit(release(), add = TRUE)
  folds <- ledgr_validate_fold_list(folds)
  selection_rule <- ledgr_validate_selection_rule(selection_rule)
  seed <- ledgr_seed_normalize(seed)
  opening_state_policy <- ledgr_walk_forward_opening_state_policy(opening_state_policy)
  ledgr_snapshot_ensure_handle(exp$snapshot, expected_root = exp$snapshot_hash)
  fold_windows <- lapply(folds, function(fold) {
    ledgr_walk_forward_fold_windows(
      exp, fold, opening_state_policy, validate_pulses = FALSE
    )
  })
  history_end <- max(as.POSIXct(vapply(fold_windows, function(windows) {
    max(
      as.numeric(windows$train$scoring_end_utc),
      as.numeric(windows$test$scoring_end_utc)
    )
  }, numeric(1)), origin = "1970-01-01", tz = "UTC"))
  history_start <- min(as.POSIXct(vapply(fold_windows, function(windows) {
    min(
      as.numeric(windows$train$scoring_start_utc),
      as.numeric(windows$test$scoring_start_utc)
    )
  }, numeric(1)), origin = "1970-01-01", tz = "UTC"))
  history_substrate <- ledgr_history_substrate_for_experiment(
    exp,
    end = history_end,
    coverage_start = history_start
  )
  for (windows in fold_windows) {
    ledgr_experiment_window_validate_pulses(
      exp, windows$train, history_substrate
    )
    ledgr_experiment_window_validate_pulses(
      exp, windows$test, history_substrate
    )
  }
  if (identical(opening_state_policy, "carry_test_state")) {
    ledgr_walk_forward_refuse_noncontiguous_carry(
      exp, fold_windows, history_substrate = history_substrate
    )
    fold_windows <- ledgr_walk_forward_continue_windows(fold_windows, history_substrate)
  }
  if (identical(opening_state_policy, "flat_test_state")) {
    rlang::warn(
      paste(
        "`opening_state_policy = \"flat_test_state\"` starts every test run",
        "from the experiment opening state. This can distort chained",
        "walk-forward evaluation when positions or cash would carry between",
        "test windows."
      ),
      class = "ledgr_walk_forward_cold_start_warning"
    )
  }

  ledgr_validate_feature_factory_grid(exp, grid)
  resolved <- ledgr_resolve_feature_candidates(exp, grid)
  session_identity <- ledgr_walk_forward_session_identity(exp, resolved$candidate_features, folds, selection_rule, seed, opening_state_policy, no_selection)
  session_id <- session_identity$session_id
  ledgr_walk_forward_check_prior(exp$snapshot, session_identity)
  fold_rows <- list()
  score_rows <- list()
  fold_results <- list()
  selected_tests <- list()
  test_fold_seq <- integer(length(folds))
  # Until the result reaches its caller, this frame owns the test handles.
  # A failed publication must release them without masking its cause.
  handed_off <- FALSE
  on.exit(if (!handed_off) {
    invisible(lapply(selected_tests, function(test_run) try(close(test_run), silent = TRUE)))
  }, add = TRUE, after = FALSE)
  carried_opening <- exp$opening
  terminal_status <- "DONE"
  terminal_error <- NULL
  completed_folds <- 0L
  interrupt_after_completed_folds <- getOption("ledgr.walk_forward_interrupt_after_completed_folds", NULL)
  # Parameters most recently selected from a training window, for no_selection = "previous".
  previous_pair <- NULL

  for (fold_idx in seq_along(folds)) {
    result <- tryCatch(
      ledgr_walk_forward_eval_fold(
        exp = exp,
        grid = grid,
        grid_resolved = resolved,
        fold = folds[[fold_idx]],
        windows = fold_windows[[fold_idx]],
        selection_rule = selection_rule,
        seed = seed,
        opening_state_policy = opening_state_policy,
        session_id = session_id,
        carried_opening = carried_opening,
        no_selection = no_selection,
        workers = workers,
        worker_packages = worker_packages,
        history_substrate = history_substrate,
        previous_pair = previous_pair
      ),
      interrupt = function(e) {
        terminal_status <<- if (completed_folds > 0L) "PARTIAL" else "INTERRUPTED"
        terminal_error <<- e
        NULL
      }
    )
    if (is.null(result)) {
      break
    }
    fold_rows[[length(fold_rows) + 1L]] <- result$fold_row
    if (!is.null(result$score_rows) && nrow(result$score_rows) > 0L) {
      score_rows[[length(score_rows) + 1L]] <- result$score_rows
    }
    if (!is.null(result$selected)) {
      fold_results[[length(fold_results) + 1L]] <- result$selected
    }
    if (!is.null(result$test_run)) {
      test_idx <- length(selected_tests) + 1L
      selected_tests[[test_idx]] <- result$test_run
      test_fold_seq[test_idx] <- result$fold_row$fold_seq
    }
    if (identical(result$selection_source, "train")) {
      previous_pair <- result$selected_pair
    }
    if (identical(result$status, "DONE")) {
      completed_folds <- completed_folds + 1L
      carried_opening <- result$carried_opening
      if (is.numeric(interrupt_after_completed_folds) &&
        length(interrupt_after_completed_folds) == 1L &&
        !is.na(interrupt_after_completed_folds) &&
        completed_folds >= as.integer(interrupt_after_completed_folds)) {
        terminal_status <- "PARTIAL"
        terminal_error <- structure(
          list(message = "simulated walk-forward interrupt", call = NULL),
          class = c("interrupt", "condition")
        )
        break
      }
    } else if (identical(result$status, "PARTIAL")) {
      terminal_status <- "PARTIAL"
      terminal_error <- NULL
      break
    } else {
      terminal_status <- "FAILED"
      terminal_error <- result$error
      break
    }
  }

  fold_table <- ledgr_walk_forward_bind_rows(fold_rows)
  parts <- ledgr_walk_forward_split_scores(ledgr_walk_forward_bind_rows(score_rows))
  score_table <- parts$metrics
  if (nrow(score_table) > 0L) {
    score_table <- score_table[order(
      score_table$fold_seq,
      score_table$window,
      score_table$candidate_key,
      score_table$metric_name,
      method = "radix"
    ), , drop = FALSE]
    rownames(score_table) <- NULL
  }
  session_row <- ledgr_walk_forward_session_row(
    identity = session_identity,
    master_seed = seed,
    opening_state_policy = opening_state_policy,
    cold_start_distorted = identical(opening_state_policy, "flat_test_state"),
    selection_metric = selection_rule$metric,
    status = terminal_status,
    no_selection = no_selection
  )
  ledgr_walk_forward_write_session(exp, session_row, fold_table, parts$evaluations, score_table,
                                   resolved$candidate_features)
  if (nrow(score_table)) score_table <- ledgr_walk_forward_join_scores(parts$evaluations, score_table)

  if (!is.null(terminal_error)) stop(terminal_error)

  out <- structure(
    list(
      session_id = session_id,
      status = terminal_status,
      selection_metric = selection_rule$metric %||% NA_character_,
      opening_state_policy = opening_state_policy,
      no_selection = no_selection,
      workers = workers,
      history_worker_support = if (!isTRUE(exp$availability$active)) {
        NA_character_
      } else if (workers <= 2L) {
        "measured"
      } else {
        "unmeasured"
      },
      cold_start_distorted = identical(opening_state_policy, "flat_test_state"),
      folds = fold_table,
      scores = score_table,
      degradation = ledgr_walk_forward_degradation_table(
        folds = fold_table,
        scores = score_table,
        evaluations = parts$evaluations,
        selection_metric = selection_rule$metric,
        cold_start_distorted = identical(opening_state_policy, "flat_test_state")
      ),
      selected = ledgr_walk_forward_bind_rows(fold_results),
      test_runs = ledgr_walk_forward_test_slots(
        fold_table, test_fold_seq[seq_along(selected_tests)], selected_tests
      ),
      candidate_comparison = ledgr_walk_forward_candidate_comparison(
        fold_table, parts$evaluations, score_table, selection_rule$metric
      )
    ),
    class = c("ledgr_walk_forward_results", "list")
  )
  # Every session, seeded or not, names the pulse-seed rule its windows ran
  # under; candidates copy it from here (decision (7), review F2).
  attr(out, "candidate_seed_contract") <- ledgr_candidate_seed_contract()
  attr(out, "pulse_seed_contract") <- ledgr_seed_contract_current()
  out <- ledgr_walk_forward_attach_locator(out, exp$snapshot, session_identity$snapshot_hash)
  handed_off <- TRUE
  out
}

#' @export
print.ledgr_walk_forward_results <- function(x, ...) {
  # Lead: session, status, criterion, counts and warnings, then one row per
  # visible fold with its selected candidate, source and held-out outcome.
  width <- ledgr_display_width()
  say <- function(text) cat(ledgr_wrap_text(text, indent = "  ", width = width), sep = "\n")
  cat("ledgr walk-forward\n")
  cat("==================\n")
  say(paste0("Session: ", ledgr_clip_middle(x$session_id %||% "<unknown>", width - 9L)))
  say(paste0("Status: ", x$status %||% "<unknown>"))
  metric <- x$selection_metric
  metric <- if (length(metric) == 1L && !is.na(metric)) metric else NA_character_
  say(if (is.na(metric)) "Selection metric: none recorded" else
    sprintf("Selection metric: %s, chosen on each fold's training window", metric))
  say(paste0("Opening state: ", x$opening_state_policy %||% "<unknown>"))
  if (isTRUE(x$cold_start_distorted)) {
    say("Cold-start distorted: TRUE")
  }
  folds <- x$folds %||% tibble::tibble()
  say(paste0("Folds: ", nrow(folds)))
  if (nrow(folds) > 0L && "selection_source" %in% names(folds)) {
    source <- as.character(folds$selection_source)
    counts <- c(train = sum(source %in% "train"), previous = sum(source %in% "previous"), none = sum(source %in% "none"))
    say(sprintf(
      "Fold selections: %d from training, %d from a previous fold, %d without a candidate.",
      counts[["train"]], counts[["previous"]], counts[["none"]]
    ))
  }
  lines <- ledgr_walk_forward_selection_lines(x$scores)
  if (length(lines) > 0L) say(lines)
  if (nrow(folds) > 0L && "selection_source" %in% names(folds)) {
    if (counts[["none"]] > 0L) {
      say(sprintf("Health warning: %d fold(s) had no candidate yet and ran no test window.", counts[["none"]]))
    }
    if (counts[["none"]] == nrow(folds)) {
      say("Health warning: no fold selected a candidate; this session has no test evidence.")
    }
  }
  degradation <- x$degradation %||% tibble::tibble()
  if (nrow(degradation) > 0L) {
    if (any(ledgr_walk_forward_has_flag(degradation$warning_flags, "short_test_window"), na.rm = TRUE)) {
      say("Health warning: one or more test windows are shorter than 90 calendar days.")
    }
    if (any(ledgr_walk_forward_has_flag(degradation$warning_flags, "cold_start_distorted"), na.rm = TRUE)) {
      say("Health warning: flat test starts distort chained walk-forward evidence.")
    }
    ledgr_walk_forward_print_folds(degradation, folds, metric, width)
  }
  invisible(x)
}

# One line per fold, at most ten: fold, its status, selection source, the
# selected candidate and the selection metric on training and test.
ledgr_walk_forward_print_folds <- function(degradation, folds, metric, width) {
  n <- nrow(degradation)
  shown <- seq_len(min(10L, n))
  column <- function(name, default = NA) {
    value <- degradation[[name]]
    if (is.null(value)) rep(default, n) else value
  }
  status <- if (!is.null(folds$status) && nrow(folds) == n) as.character(folds$status) else rep(NA_character_, n)
  # Training and test values share one format so their decimals align;
  # returns and drawdowns print as percentages, as in the sweep print.
  values <- as.numeric(c(column("train_metric_value")[shown], column("test_metric_value")[shown]))
  if (!is.na(metric) && metric %in% .ledgr_percent_metrics) {
    formatted <- ledgr_format_metric(values, metric)
  } else {
    formatted <- format(values, digits = 3L, trim = TRUE)
    formatted[is.na(values)] <- "-"
  }
  text <- function(value) {
    out <- as.character(value)
    out[is.na(out) | !nzchar(out)] <- "-"
    out
  }
  cells <- list(
    fold = text(column("fold_seq"))[shown],
    status = text(status)[shown],
    source = text(column("selection_source"))[shown],
    train = formatted[seq_along(shown)],
    test = formatted[length(shown) + seq_along(shown)],
    selected = text(column("selected_candidate"))[shown]
  )
  widths <- vapply(names(cells), function(k) max(ledgr_text_width(c(k, cells[[k]]))), integer(1))
  room <- width - 2L - sum(widths[names(widths) != "selected"]) - (length(widths) - 1L)
  if (widths[["selected"]] > room) {
    widths[["selected"]] <- max(8L, room)
    cells$selected <- ledgr_clip_middle(cells$selected, widths[["selected"]])
  }
  right <- c("fold", "train", "test")
  row <- function(values) {
    parts <- vapply(names(cells), function(k) {
      if (k %in% right) ledgr_pad_left(values[[k]], widths[[k]]) else ledgr_pad_text(values[[k]], widths[[k]])
    }, character(length(values[[1L]])))
    if (is.null(dim(parts))) parts <- matrix(parts, nrow = 1L)
    sub(" +$", "", paste0("  ", apply(parts, 1L, paste, collapse = " ")))
  }
  cat("\n")
  cat(ledgr_wrap_text(sprintf("Folds (%s on training and test):", if (is.na(metric)) "metric" else metric),
                      width = width), sep = "\n")
  cat(row(as.list(stats::setNames(names(cells), names(cells)))), sep = "\n")
  cat(row(cells), sep = "\n")
  more <- n - length(shown)
  cat(ledgr_wrap_text(sprintf("%sAll folds and full labels: x$degradation; fold records: x$folds; every candidate per fold, including reused selections: x$candidate_comparison.",
                              if (more > 0L) sprintf("%d more folds. ", more) else ""),
                      width = width), sep = "\n")
}

# One count line per window over distinct fold-candidate evaluations. The
# long score table repeats each evaluation once per metric.
ledgr_walk_forward_selection_lines <- function(scores) {
  if (is.null(scores)) {
    return(character())
  }
  key <- c("fold_seq", "window", "candidate_key")
  if (!all(key %in% names(scores))) {
    return(character())
  }
  fields <- c("window", "status", "valuation_state", "assumed_terminal_outcomes")
  rows <- scores[!duplicated(as.data.frame(scores)[key]), fields, drop = FALSE]
  out <- character()
  for (window in intersect(c("train", "test"), unique(as.character(rows$window)))) {
    at <- as.character(rows$window) == window
    noun <- if (identical(window, "train")) "train evaluations" else "test runs"
    out <- c(out, ledgr_selection_table_lines(rows[at, , drop = FALSE], noun = noun))
  }
  out
}

ledgr_walk_forward_session_identity <- function(exp,
                                                grid,
                                                folds,
                                                selection_rule,
                                                seed,
                                                opening_state_policy,
                                                no_selection = "fail") {
  meta <- ledgr_precompute_snapshot_meta(exp$snapshot)
  metric_context <- ledgr_metric_context_resolve(exp$metric_context)
  metric_context_hash <- ledgr_metric_context_hash(metric_context)
  cost_model_hash <- exp$cost_model_hash %||% ledgr_cost_model_hash(exp$cost_model)
  risk_chain <- exp$risk_chain %||% ledgr_risk_none()
  risk_chain_hash <- exp$risk_chain_hash %||% ledgr_risk_chain_hash(risk_chain)
  # The experiment hash binds sealed content and causal history.
  experiment_hash <- ledgr_walk_forward_experiment_hash(ledgr_walk_forward_base_config(exp, meta))
  param_grid_hash <- ledgr_walk_forward_param_grid_hash(grid)
  fold_list_hash <- ledgr_fold_list_hash(folds)
  selection_rule_hash <- selection_rule$selection_rule_hash
  session_id <- ledgr_walk_forward_session_id(
    snapshot_hash = meta$snapshot_hash,
    experiment_hash = experiment_hash,
    param_grid_hash = param_grid_hash,
    fold_list_hash = fold_list_hash,
    selection_rule_hash = selection_rule_hash,
    metric_context_hash = metric_context_hash,
    cost_model_hash = cost_model_hash,
    risk_chain_hash = risk_chain_hash,
    master_seed = seed,
    opening_state_policy = opening_state_policy,
    no_selection = no_selection
  )
  list(
    session_id = session_id,
    strategy_hash = exp$strategy_admission$identity$digest,
    snapshot_hash = meta$snapshot_hash,
    experiment_hash = experiment_hash,
    param_grid_hash = param_grid_hash,
    fold_list_hash = fold_list_hash,
    selection_rule_hash = selection_rule_hash,
    metric_context_hash = metric_context_hash,
    cost_model_hash = cost_model_hash,
    risk_chain_hash = risk_chain_hash
  )
}

ledgr_walk_forward_base_config <- function(exp, meta) {
  ledgr_config(
    snapshot = exp$snapshot,
    universe = exp$universe,
    strategy = exp$strategy,
    admission = exp$strategy_admission,
    strategy_params = list(),
    feature_params = list(),
    backtest = ledgr_backtest_config(
      start = meta$start,
      end = meta$end,
      initial_cash = exp$opening$cash
    ),
    snapshot_hash = meta$snapshot_hash,
    features = list(),
    timing_model = exp$timing_model,
    cost_model_hash = exp$cost_model_hash,
    cost_plan = exp$cost_plan,
    risk_chain_hash = exp$risk_chain_hash,
    risk_plan = exp$risk_plan,
    db_path = exp$snapshot$db_path,
    run_id = NULL,
    opening = exp$opening,
    seed = NULL,
    compiled_accounting_model = NULL,
    availability = exp$availability,
    universe_rule = exp$universe_rule,
    valuation_policy = exp$valuation_policy,
    corporate_action_policy = exp$corporate_action_policy,
    history_policy = exp$history_policy,
    strategy_state = exp$strategy_state,
    price_basis = exp$data_identity$price_basis,
    quantity_step = exp$quantity_step
  )
}

ledgr_walk_forward_candidate_identities <- function(param_grid,
                                                    resolved,
                                                    strategy_hash,
                                                    metric_context_hash,
                                                    cost_model_hash,
                                                    risk_chain_hash,
                                                    master_seed,
                                                    fold_seq,
                                                    window,
                                                    strategy_schedule = NULL,
                                                    quantity_step = NULL) {
  n <- length(param_grid$params)
  rows <- vector("list", n)
  for (i in seq_len(n)) {
    feature_row <- resolved$candidate_features[i, , drop = FALSE]
    if (is.na(feature_row$feature_set_hash[[1L]]) && !identical(feature_row$status[[1L]], "failed")) {
      rlang::abort("Missing resolved feature identity.", class = "ledgr_internal_error")
    }
    alias_map_hash <- ledgr_walk_forward_alias_map_hash_value(feature_row$alias_map_hash[[1]])
    params <- feature_row$params[[1L]]
    params_hash <- feature_row$params_hash[[1L]]
    feature_params_hash <- feature_row$feature_params_hash[[1L]]
    schedule_identity <- ledgr_strategy_schedule_identity_or_authored(
      strategy_schedule,
      params
    )
    identity <- ledgr_walk_forward_candidate_identity(
      params_hash = params_hash,
      feature_params_hash = feature_params_hash,
      strategy_hash = strategy_hash,
      feature_set_hash = as.character(feature_row$feature_set_hash[[1]]),
      alias_map_hash = alias_map_hash,
      metric_context_hash = metric_context_hash,
      cost_model_hash = cost_model_hash,
      risk_chain_hash = risk_chain_hash,
      master_seed = master_seed,
      fold_seq = fold_seq,
      window = window,
      schedule_identity = schedule_identity,
      quantity_step = quantity_step
    )
    rows[[i]] <- data.frame(
      candidate_row = feature_row$candidate_row,
      candidate_key = identity$candidate_key,
      unseeded_candidate_key = identity$unseeded_candidate_key,
      params_hash = params_hash,
      feature_params_hash = feature_params_hash,
      feature_set_hash = as.character(feature_row$feature_set_hash[[1]]),
      alias_map_hash = alias_map_hash,
      metric_context_hash = metric_context_hash,
      cost_model_hash = cost_model_hash,
      risk_chain_hash = risk_chain_hash,
      strategy_hash = strategy_hash,
      execution_seed = as.integer(identity$execution_seed),
      strategy_schedule = I(list(schedule_identity$strategy_schedule)),
      schedule_hash = schedule_identity$schedule_hash %||% NA_character_,
      resolved_schedule = I(list(schedule_identity$resolved_schedule)),
      resolved_schedule_hash = schedule_identity$resolved_schedule_hash %||% NA_character_,
      stringsAsFactors = FALSE
    )
  }
  tibble::as_tibble(do.call(rbind, rows))
}

ledgr_walk_forward_alias_map_hash_value <- function(x) {
  if (is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)) {
    return(x)
  }
  # v0.1.9.4 keeps no-alias normalization local so Batch 3 identity helpers
  # remain strict. Move this into R/walk-forward-identity.R when extraction
  # helpers also need to construct walk-forward candidate identity.
  ledgr_record_hash("ledgr.alias_map", NULL)
}

ledgr_walk_forward_test_identity <- function(train_identity, master_seed, fold_seq, quantity_step = NULL) {
  schedule_identity <- NULL
  if (!is.na(train_identity$schedule_hash[[1]])) {
    schedule_identity <- list(
      strategy_schedule = train_identity$strategy_schedule[[1]],
      schedule_hash = train_identity$schedule_hash[[1]],
      resolved_schedule = train_identity$resolved_schedule[[1]],
      resolved_schedule_hash = train_identity$resolved_schedule_hash[[1]]
    )
  }
  identity <- ledgr_walk_forward_candidate_identity(
    params_hash = train_identity$params_hash[[1]],
    feature_params_hash = train_identity$feature_params_hash[[1]],
    strategy_hash = train_identity$strategy_hash[[1]],
    feature_set_hash = train_identity$feature_set_hash[[1]],
    alias_map_hash = train_identity$alias_map_hash[[1]],
    metric_context_hash = train_identity$metric_context_hash[[1]],
    cost_model_hash = train_identity$cost_model_hash[[1]],
    risk_chain_hash = train_identity$risk_chain_hash[[1]],
    master_seed = master_seed,
    fold_seq = fold_seq,
    window = "test",
    schedule_identity = schedule_identity,
    quantity_step = quantity_step
  )
  out <- train_identity
  out$candidate_key <- identity$candidate_key
  out$unseeded_candidate_key <- identity$unseeded_candidate_key
  out$execution_seed <- as.integer(identity$execution_seed)
  out
}

ledgr_walk_forward_score_wide <- function(sweep, identities) {
  out <- tibble::as_tibble(sweep)
  out$candidate_key <- identities$candidate_key
  out
}

ledgr_walk_forward_eval_fold <- function(exp,
                                         grid,
                                         fold,
                                         windows,
                                         selection_rule,
                                         seed,
                                         opening_state_policy,
                                         session_id,
                                         carried_opening,
                                         no_selection = "fail",
                                         workers = 1L,
                                         worker_packages = NULL,
                                         history_substrate = NULL,
                                         grid_resolved,
                                         previous_pair = NULL) {
  fold <- ledgr_validate_fold(fold)
  train_window <- windows$train
  base_test_window <- windows$test
  train_identities <- NULL
  train_sweep <- tryCatch(
    ledgr_sweep_window(
      exp,
      grid,
      window = train_window,
      seed = seed,
      workers = workers,
      worker_packages = worker_packages,
      history_substrate = history_substrate,
      grid_resolved = grid_resolved,
      train_fold = fold$fold_seq,
      execution_seed_resolver = function(param_grid,
                                         resolved,
                                         strategy_hash,
                                         metric_context_hash,
                                         cost_model_hash,
                                         risk_chain_hash) {
        train_identities <<- ledgr_walk_forward_candidate_identities(
          param_grid = param_grid,
          resolved = resolved,
          strategy_hash = strategy_hash,
          metric_context_hash = metric_context_hash,
          cost_model_hash = cost_model_hash,
          risk_chain_hash = risk_chain_hash,
          master_seed = seed,
          fold_seq = fold$fold_seq,
          window = "train",
          strategy_schedule = ledgr_strategy_schedule_declaration(exp$strategy),
          quantity_step = exp$quantity_step
        )
        train_identities$execution_seed
      }
    ),
    error = ledgr_grid_error
  )
  if (inherits(train_sweep, "condition")) {
    return(ledgr_walk_forward_failed_fold_result(
      session_id = session_id,
      fold = fold,
      train_window = train_window,
      test_window = base_test_window,
      opening_state_policy = opening_state_policy,
      error = train_sweep,
      score_rows = NULL
    ))
  }

  train_identities <- ledgr_walk_forward_match_train(train_sweep, train_identities)
  train_scores <- ledgr_walk_forward_score_wide(train_sweep, train_identities)
  train_score_rows <- ledgr_walk_forward_score_rows(
    session_id = session_id,
    fold = fold,
    window = "train",
    scores = train_sweep,
    identities = train_identities
  )
  selected <- tryCatch(
    ledgr_selection_rule_select(selection_rule, train_scores),
    error = function(e) e
  )
  selection_source <- "train"
  if (inherits(selected, "condition")) {
    fallback <- identical(no_selection, "previous") && inherits(selected, "ledgr_walk_forward_no_selection")
    previous_idx <- if (fallback && !is.null(previous_pair)) {
      ledgr_walk_forward_previous_index(train_identities, previous_pair)
    } else {
      integer()
    }
    if (fallback && is.null(previous_pair)) {
      # Nothing has been selected or carried yet: run no test window.
      return(ledgr_walk_forward_none_fold_result(
        session_id = session_id,
        fold = fold,
        train_window = train_window,
        test_window = base_test_window,
        opening_state_policy = opening_state_policy,
        score_rows = train_score_rows,
        carried_opening = carried_opening
      ))
    }
    if (!fallback || length(previous_idx) < 1L) {
      return(ledgr_walk_forward_failed_fold_result(
        session_id = session_id,
        fold = fold,
        train_window = train_window,
        test_window = base_test_window,
        opening_state_policy = opening_state_policy,
        error = selected,
        score_rows = train_score_rows
      ))
    }
    # Reuse the parameters most recently selected from a training window. The
    # fold names this fold's train candidate for them; its metric is not a
    # selection score, so it is reported as NA.
    selected <- ledgr_walk_forward_previous_selection(
      train_scores,
      train_identities$candidate_key[[previous_idx]],
      selection_rule$metric
    )
    selection_source <- "previous"
  }

  selected_idx <- which(train_scores$candidate_key == selected$candidate_key[[1]])[[1]]
  selected_train_identity <- train_identities[selected_idx, , drop = FALSE]
  selected_row <- train_sweep[selected_idx, , drop = FALSE]
  test_exp <- if (identical(opening_state_policy, "carry_test_state")) {
    ledgr_walk_forward_experiment_with_opening(exp, carried_opening)
  } else {
    exp
  }
  test_window <- base_test_window
  test_identity <- ledgr_walk_forward_test_identity(
    train_identity = selected_train_identity,
    master_seed = seed,
    fold_seq = fold$fold_seq,
    quantity_step = exp$quantity_step
  )
  test_run_id <- ledgr_walk_forward_test_run_id(session_id, fold$fold_seq, test_identity$candidate_key)
  test_run <- ledgr_walk_forward_run_or_open(
    test_exp,
    params = selected_row$params[[1]],
    feature_params = selected_row$feature_params[[1]],
    window = test_window,
    run_id = test_run_id,
    seed = test_identity$execution_seed,
    history_substrate = history_substrate
  )
  if (inherits(test_run, "condition")) {
    return(ledgr_walk_forward_failed_fold_result(
      session_id = session_id,
      fold = fold,
      train_window = train_window,
      test_window = test_window,
      opening_state_policy = opening_state_policy,
      selected_candidate_key = selected_train_identity$candidate_key[[1]],
      selection_source = selection_source,
      test_run_id = test_run_id,
      error = test_run,
      score_rows = train_score_rows
    ))
  }

  selected_at <- ledgr_normalize_ts_utc(Sys.time())
  test_scores <- ledgr_walk_forward_test_score_wide(test_run)
  test_score_rows <- ledgr_walk_forward_score_rows(
    session_id = session_id,
    fold = fold,
    window = "test",
    scores = test_scores,
    identities = test_identity
  )
  if (identical(as.character(test_scores$status[[1]]), "INCOMPLETE")) {
    return(list(
      status = "PARTIAL",
      error = NULL,
      fold_row = ledgr_walk_forward_fold_row(
        session_id = session_id,
        fold = fold,
        train_window = train_window,
        test_window = test_window,
        opening_state_policy = opening_state_policy,
        selected_candidate_key = selected_train_identity$candidate_key[[1]],
        selection_source = selection_source,
        selected_at_utc = selected_at,
        test_run_id = test_run_id,
        status = "PARTIAL"
      ),
      score_rows = rbind(train_score_rows, test_score_rows),
      selected = tibble::as_tibble(cbind(
        fold_seq = fold$fold_seq,
        selected[, c("candidate_key", "candidate_id", selection_rule$metric), drop = FALSE],
        test_run_id = test_run_id,
        selection_source = selection_source
      )),
      test_run = test_run,
      carried_opening = NULL,
      selection_source = selection_source,
      selected_pair = selected_train_identity[c("params_hash", "feature_params_hash")]
    ))
  }
  if (identical(as.character(test_scores$status[[1]]), "FAILED")) {
    # The committed run remains linked, but no handle escapes this fold.
    close(test_run)
    err <- rlang::catch_cnd(
      rlang::abort(
        as.character(test_scores$error_msg[[1]]),
        class = as.character(test_scores$error_class[[1]])
      )
    )
    return(ledgr_walk_forward_failed_fold_result(
      session_id = session_id,
      fold = fold,
      train_window = train_window,
      test_window = test_window,
      opening_state_policy = opening_state_policy,
      selected_candidate_key = selected_train_identity$candidate_key[[1]],
      selection_source = selection_source,
      selected_at_utc = selected_at,
      test_run_id = test_run_id,
      error = err,
      score_rows = rbind(train_score_rows, test_score_rows)
    ))
  }

  next_opening <- carried_opening
  if (identical(opening_state_policy, "carry_test_state")) {
    next_opening <- ledgr_walk_forward_carried_opening(
      test_exp, test_run$run_id, test_window, history_substrate
    )
  }
  list(
    status = "DONE",
    error = NULL,
    fold_row = ledgr_walk_forward_fold_row(
      session_id = session_id,
      fold = fold,
      train_window = train_window,
      test_window = test_window,
      opening_state_policy = opening_state_policy,
      selected_candidate_key = selected_train_identity$candidate_key[[1]],
      selection_source = selection_source,
      selected_at_utc = selected_at,
      test_run_id = test_run_id,
      status = "DONE"
    ),
    score_rows = rbind(train_score_rows, test_score_rows),
    selected = tibble::as_tibble(cbind(
      fold_seq = fold$fold_seq,
      selected[, c("candidate_key", "candidate_id", selection_rule$metric), drop = FALSE],
      test_run_id = test_run_id,
      selection_source = selection_source
    )),
    test_run = test_run,
    carried_opening = next_opening,
    selection_source = selection_source,
    selected_pair = selected_train_identity[c("params_hash", "feature_params_hash")]
  )
}

ledgr_walk_forward_previous_index <- function(identities, pair) {
  hit <- which(identities$params_hash == pair$params_hash &
                 identities$feature_params_hash == pair$feature_params_hash)
  if (length(hit) > 1L) {
    rlang::abort("The previous selection matches multiple admitted candidates.", class = "ledgr_internal_error")
  }
  hit
}

# The selected row for a previous-sourced fold: this fold's train row for the
# reused parameters, with the selection metric blanked because it was not
# used to select (it may even be a finite value on an INCOMPLETE row).
ledgr_walk_forward_previous_selection <- function(train_scores, candidate_key, metric) {
  selected <- train_scores[train_scores$candidate_key == candidate_key, , drop = FALSE]
  selected[[metric]] <- NA_real_
  selected
}

ledgr_walk_forward_failed_fold_result <- function(session_id,
                                                  fold,
                                                  train_window,
                                                  test_window,
                                                  opening_state_policy,
                                                  error,
                                                  score_rows = NULL,
                                                  selected_candidate_key = NA_character_,
                                                  selected_at_utc = ledgr_walk_forward_na_time(),
                                                  test_run_id = NA_character_,
                                                  selection_source = NA_character_) {
  list(
    status = "FAILED",
    error = error,
    fold_row = ledgr_walk_forward_fold_row(
      session_id = session_id,
      fold = fold,
      train_window = train_window,
      test_window = test_window,
      opening_state_policy = opening_state_policy,
      selected_candidate_key = selected_candidate_key,
      selected_at_utc = selected_at_utc,
      test_run_id = test_run_id,
      status = "FAILED",
      selection_source = selection_source
    ),
    score_rows = score_rows,
    selected = NULL,
    test_run = NULL,
    carried_opening = NULL,
    selection_source = selection_source
  )
}

# A fold with no selection before any training window has selected runs no
# test window and carries the opening it received. It is DONE with source none.
ledgr_walk_forward_none_fold_result <- function(session_id,
                                                fold,
                                                train_window,
                                                test_window,
                                                opening_state_policy,
                                                score_rows,
                                                carried_opening) {
  list(
    status = "DONE",
    error = NULL,
    fold_row = ledgr_walk_forward_fold_row(
      session_id = session_id,
      fold = fold,
      train_window = train_window,
      test_window = test_window,
      opening_state_policy = opening_state_policy,
      selected_candidate_key = NA_character_,
      selected_at_utc = ledgr_walk_forward_na_time(),
      test_run_id = NA_character_,
      status = "DONE",
      selection_source = "none"
    ),
    score_rows = score_rows,
    selected = NULL,
    test_run = NULL,
    carried_opening = carried_opening,
    selection_source = "none"
  )
}

ledgr_walk_forward_na_time <- function() {
  as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
}

ledgr_walk_forward_test_score_wide <- function(test_run) {
  terminal <- ledgr_backtest_terminal_evidence(test_run)
  metric_result <- tryCatch(
    list(metrics = ledgr_compute_metrics(test_run), equity = ledgr_results(test_run, "equity")),
    error = function(e) e
  )
  if (inherits(metric_result, "condition")) {
    status <- if (identical(terminal$status, "INCOMPLETE")) "INCOMPLETE" else "FAILED"
    return(tibble::tibble(
      candidate_id = test_run$run_id,
      status = status,
      final_equity = NA_real_,
      total_return = NA_real_,
      annualized_return = NA_real_,
      volatility = NA_real_,
      sharpe_ratio = NA_real_,
      max_drawdown = NA_real_,
      n_trades = NA_integer_,
      win_rate = NA_real_,
      avg_trade = NA_real_,
      time_in_market = NA_real_,
      error_class = ledgr_condition_class(metric_result),
      error_msg = conditionMessage(metric_result),
      !!!terminal$evaluation
    ))
  }
  metrics <- metric_result$metrics
  equity <- metric_result$equity
  final_equity <- if (nrow(equity) > 0L) as.numeric(equity$equity[[nrow(equity)]]) else NA_real_
  if (!is.finite(final_equity)) {
    status <- if (identical(terminal$status, "INCOMPLETE")) "INCOMPLETE" else "FAILED"
    return(tibble::tibble(
      candidate_id = test_run$run_id,
      status = status,
      final_equity = final_equity,
      total_return = NA_real_,
      annualized_return = NA_real_,
      volatility = NA_real_,
      sharpe_ratio = NA_real_,
      max_drawdown = NA_real_,
      n_trades = NA_integer_,
      win_rate = NA_real_,
      avg_trade = NA_real_,
      time_in_market = NA_real_,
      error_class = "ledgr_walk_forward_test_run_failed",
      error_msg = "Selected test run produced no usable final equity row.",
      !!!terminal$evaluation
    ))
  }
  tibble::tibble(
    candidate_id = test_run$run_id,
    status = terminal$status,
    final_equity = final_equity,
    total_return = as.numeric(metrics$total_return %||% NA_real_),
    annualized_return = as.numeric(metrics$annualized_return %||% NA_real_),
    volatility = as.numeric(metrics$volatility %||% NA_real_),
    sharpe_ratio = as.numeric(metrics$sharpe_ratio %||% NA_real_),
    max_drawdown = as.numeric(metrics$max_drawdown %||% NA_real_),
    n_trades = as.integer(metrics$n_trades %||% NA_integer_),
    win_rate = as.numeric(metrics$win_rate %||% NA_real_),
    avg_trade = as.numeric(metrics$avg_trade %||% NA_real_),
    time_in_market = as.numeric(metrics$time_in_market %||% NA_real_),
    error_class = NA_character_,
    error_msg = NA_character_,
    !!!terminal$evaluation
  )
}

# Capture the wide evaluation once, before expanding the nine metrics.
.ledgr_wf_key <- c("session_id", "fold_seq", "window", "candidate_key")
.ledgr_wf_metrics <- c(
  "final_equity", "total_return", "annualized_return", "volatility",
  "sharpe_ratio", "max_drawdown", "win_rate", "avg_trade", "time_in_market"
)

ledgr_walk_forward_score_rows <- function(session_id, fold, window, scores, identities) {
  scores <- tibble::as_tibble(scores)
  if (nrow(scores) != nrow(identities)) ledgr_walk_forward_invalid_evidence()
  tibble::tibble(
    session_id = session_id,
    fold_id = fold$fold_id,
    fold_seq = as.integer(fold$fold_seq),
    candidate_key = identities$candidate_key,
    candidate_label = as.character(scores$candidate_id),
    params_hash = identities$params_hash,
    feature_params_hash = identities$feature_params_hash,
    feature_set_hash = identities$feature_set_hash,
    alias_map_hash = identities$alias_map_hash,
    metric_context_hash = identities$metric_context_hash,
    cost_model_hash = identities$cost_model_hash,
    risk_chain_hash = identities$risk_chain_hash,
    window = window,
    n_trades = as.integer(scores$n_trades),
    status = as.character(scores$status),
    !!!scores[.ledgr_completion_fields],
    error_class = as.character(scores$error_class),
    error_msg = as.character(scores$error_msg),
    execution_seed = as.integer(identities$execution_seed),
    !!!scores[.ledgr_wf_metrics]
  )
}

ledgr_walk_forward_match_train <- function(scores, identities) {
  at <- match(scores$candidate_row, identities$candidate_row)
  if (length(at) != nrow(identities) || anyNA(at) || anyDuplicated(at)) {
    ledgr_walk_forward_invalid_evidence()
  }
  identities[at, , drop = FALSE]
}

ledgr_walk_forward_split_scores <- function(wide) {
  if (!nrow(wide)) return(list(evaluations = wide, metrics = wide))
  fields <- .ledgr_wf_metrics
  if (anyDuplicated(names(wide)) || !all(fields %in% names(wide))) ledgr_walk_forward_invalid_evidence()
  ledgr_check_evaluation_completion(wide, ledgr_walk_forward_invalid_evidence)
  evaluations <- wide[setdiff(colnames(wide), fields)]
  idx <- rep(seq_len(nrow(wide)), each = length(fields))
  metrics <- wide[idx, .ledgr_wf_key]
  metrics$metric_name <- rep.int(fields, nrow(wide))
  metrics$metric_value <- as.numeric(t(as.matrix(wide[fields])))
  list(evaluations = evaluations, metrics = metrics)
}

# Match complete sessions or projections by key, independently of row order.
ledgr_walk_forward_join_scores <- function(evaluations, metrics) {
  key <- .ledgr_wf_key
  if ((nrow(evaluations) && collapse::any_duplicated(evaluations[key])) ||
      (nrow(metrics) && collapse::any_duplicated(metrics[c(key, "metric_name")])) ||
      any(!metrics$metric_name %in% .ledgr_wf_metrics)) ledgr_walk_forward_invalid_evidence()
  # Even when a prefix happens to be unique, verify every remaining key.
  if (nrow(metrics) && !nrow(evaluations)) ledgr_walk_forward_invalid_evidence()
  idx <- if (nrow(metrics)) collapse::fmatch(metrics[key], evaluations[key], overid = 2L) else integer()
  if (anyNA(idx)) ledgr_walk_forward_invalid_evidence()
  # A projection may contain only some metrics. Check the supplied
  # values against their own evaluation using the existing full-key map.
  if (nrow(metrics) && any(evaluations$complete_performance %in% FALSE)) {
    value <- metrics[["metric_value"]]
    if (!is.vector(value, "double") || length(value) != nrow(metrics)) ledgr_walk_forward_invalid_evidence()
    rate <- metrics$metric_name %in% .ledgr_horizon_rates
    if (any(evaluations$complete_performance[idx[rate]] %in% FALSE & ledgr_rate_present(value[rate]))) {
      ledgr_walk_forward_invalid_evidence()
    }
  }
  before <- seq_len(match("window", names(evaluations)))
  tibble::as_tibble(c(as.list(evaluations[idx, before]), as.list(metrics[c("metric_name", "metric_value")]),
                      as.list(evaluations[idx, -before])))
}

ledgr_walk_forward_fold_row <- function(session_id,
                                        fold,
                                        train_window,
                                        test_window,
                                        opening_state_policy,
                                        selected_candidate_key,
                                        selected_at_utc,
                                        test_run_id,
                                        status,
                                        selection_source = NA_character_) {
  data.frame(
    session_id = session_id,
    fold_id = fold$fold_id,
    fold_seq = as.integer(fold$fold_seq),
    scheme = fold$scheme,
    train_start_utc = train_window$scoring_start_utc,
    train_end_utc = train_window$scoring_end_utc,
    test_start_utc = test_window$scoring_start_utc,
    test_end_utc = test_window$scoring_end_utc,
    train_scoring_start_utc = train_window$scoring_start_utc,
    test_scoring_start_utc = test_window$scoring_start_utc,
    opening_state_policy = opening_state_policy,
    selected_candidate_key = selected_candidate_key,
    selected_at_utc = as.POSIXct(selected_at_utc, tz = "UTC"),
    test_run_id = test_run_id,
    status = status,
    selection_source = as.character(selection_source),
    stringsAsFactors = FALSE
  )
}

ledgr_walk_forward_session_row <- function(identity,
                                           master_seed,
                                           opening_state_policy,
                                           cold_start_distorted,
                                           selection_metric = NULL,
                                           status = "DONE",
                                           no_selection = "fail") {
  data.frame(
    session_id = identity$session_id,
    snapshot_hash = identity$snapshot_hash,
    experiment_hash = identity$experiment_hash,
    param_grid_hash = identity$param_grid_hash,
    fold_list_hash = identity$fold_list_hash,
    selection_rule_hash = identity$selection_rule_hash,
    metric_context_hash = identity$metric_context_hash,
    cost_model_hash = identity$cost_model_hash,
    risk_chain_hash = identity$risk_chain_hash,
    master_seed = as.integer(master_seed %||% NA_integer_),
    opening_state_policy = opening_state_policy,
    created_at_utc = as.POSIXct(
      ledgr_normalize_ts_utc(Sys.time()),
      tz = "UTC",
      format = "%Y-%m-%dT%H:%M:%SZ"
    ),
    ledgr_version = as.character(utils::packageVersion("ledgr")),
    status = status,
    cold_start_distorted = isTRUE(cold_start_distorted),
    selection_metric = selection_metric %||% NA_character_,
    no_selection = no_selection,
    walk_forward_schema_version = ledgr_walk_forward_schema_version,
    candidate_schema_version = ledgr_walk_forward_candidate_schema_version,
    strategy_hash = identity$strategy_hash,
    candidate_seed_contract = ledgr_candidate_seed_contract(),
    pulse_seed_contract = ledgr_seed_contract_current(),
    identity_rule_version = ledgr_identity_rule_version,
    stringsAsFactors = FALSE
  )
}

ledgr_walk_forward_bind_rows <- function(rows) {
  rows <- rows[!vapply(rows, is.null, logical(1))]
  if (length(rows) < 1L) {
    return(tibble::tibble())
  }
  tibble::as_tibble(do.call(rbind, rows))
}

ledgr_walk_forward_write_session <- function(exp, session_row, fold_rows, evaluations, score_rows, grid) {
  opened <- ledgr_run_store_open(exp$snapshot$db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  session_id <- session_row$session_id[[1]]
  ledgr_store_transaction(opened$con, function() {
    session_row <- ledgr_walk_forward_publish_grid(opened$con, session_row, grid)
    DBI::dbExecute(opened$con, ledgr_sql(opened$con, "DELETE FROM {run}walk_forward_scores WHERE session_id = ?"), params = list(session_id))
    DBI::dbExecute(opened$con, ledgr_sql(opened$con, "DELETE FROM {run}walk_forward_evaluations WHERE session_id = ?"), params = list(session_id))
    DBI::dbExecute(opened$con, ledgr_sql(opened$con, "DELETE FROM {run}walk_forward_folds WHERE session_id = ?"), params = list(session_id))
    DBI::dbExecute(opened$con, ledgr_sql(opened$con, "DELETE FROM {run}walk_forward_sessions WHERE session_id = ?"), params = list(session_id))
    ledgr_store_append(opened$con, "walk_forward_sessions", session_row)
    if (nrow(fold_rows) > 0L) {
      ledgr_store_append(opened$con, "walk_forward_folds", as.data.frame(fold_rows))
    }
    if (nrow(evaluations) > 0L) {
      ledgr_store_append(opened$con, "walk_forward_evaluations", as.data.frame(evaluations))
    }
    if (nrow(score_rows) > 0L) {
      ledgr_store_append(opened$con, "walk_forward_scores", as.data.frame(score_rows))
    }
  })
  invisible(TRUE)
}

ledgr_walk_forward_test_run_id <- function(session_id, fold_seq, candidate_key) {
  paste0("wf_", substr(session_id, 1L, 12L), "_fold_", as.integer(fold_seq), "_", substr(candidate_key, 1L, 12L))
}

ledgr_walk_forward_experiment_with_opening <- function(exp, opening) {
  out <- exp
  out$opening <- opening
  out
}

ledgr_walk_forward_run_or_open <- function(exp,
                                           params,
                                           feature_params,
                                           window,
                                           run_id,
                                           seed,
                                           history_substrate = NULL) {
  # Admission failures must reach the caller before a session can be written.
  # A finished test run (DONE or INCOMPLETE) is reused as recorded. Any other
  # existing row, such as an interrupted run left FAILED, restarts through the
  # ordinary run path with the same window, parameters and seed; that path
  # refuses a run whose configuration no longer matches.
  if (ledgr_walk_forward_run_status(exp, run_id) %in% c("DONE", "INCOMPLETE")) {
    return(ledgr_run_open(exp$snapshot, run_id))
  }
  # An unseeded session derives an NA test seed; the window runs unseeded
  # (decision (6)). The scores keep `execution_seed` NA.
  if (length(seed) != 1L || is.na(seed)) {
    seed <- NULL
  }
  tryCatch(
    ledgr_run_window(
      exp,
      params = params,
      feature_params = feature_params,
      window = window,
      run_id = run_id,
      seed = seed,
      history_substrate = history_substrate
    ),
    error = ledgr_grid_error
  )
}

ledgr_walk_forward_run_status <- function(exp, run_id) {
  opened <- ledgr_run_store_open(exp$snapshot$db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  row <- DBI::dbGetQuery(
    opened$con,
    ledgr_sql(opened$con, "SELECT status FROM {run}runs WHERE run_id = ? LIMIT 1"),
    params = list(run_id)
  )
  if (nrow(row) == 1L) as.character(row$status[[1L]]) else NA_character_
}

# carry_test_state is one economic chain (v12 Section 8, LDG-3064). Every test
# window except the last executes its final decision at the following
# session's open; the last keeps the terminal rule. Windows are already
# contiguous here, so that open is the next window's first session open.
ledgr_walk_forward_continue_windows <- function(fold_windows, history_substrate) {
  if (is.null(history_substrate) || length(fold_windows) < 2L) {
    return(fold_windows)
  }
  sessions <- history_substrate$sessions
  open <- sessions[sessions$status == "open" & !is.na(sessions$session_close), , drop = FALSE]
  closes <- as.numeric(as.POSIXct(open$session_close, tz = "UTC"))
  ends <- vapply(
    fold_windows[-length(fold_windows)],
    function(windows) as.numeric(as.POSIXct(windows$test$scoring_end_utc, tz = "UTC")),
    numeric(1)
  )
  next_session <- findInterval(ends, sort(closes)) + 1L
  ordered <- open[order(closes), , drop = FALSE]
  for (k in seq_along(ends)) {
    if (next_session[[k]] > nrow(ordered)) next
    fold_windows[[k]]$test$final_execution_ts_utc <- ledgr_normalize_ts_utc(
      as.POSIXct(ordered$session_open[[next_session[[k]]]], tz = "UTC")
    )
  }
  fold_windows
}

# The economic state a continued test run hands to the next window: cash and
# positions after every event, including its boundary fill; FIFO lots;
# corporate-action entitlements bound in the chain but not yet settled; and
# holdings frozen at its last pulse. Strategy state does not cross.
ledgr_walk_forward_carried_opening <- function(exp, run_id, window, history_substrate) {
  opened <- ledgr_run_store_open(exp$snapshot$db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  events <- DBI::dbGetQuery(
    opened$con,
    paste(
      ledgr_sql(opened$con, "SELECT * FROM {run}ledger_events WHERE run_id = ?"),
      "ORDER BY event_seq"
    ),
    params = list(run_id)
  )
  universe <- as.character(exp$universe)
  replay <- ledgr_replay_accounting_events(
    ledgr_prepare_accounting_events(events, universe),
    initial_cash = as.numeric(exp$opening$cash)
  )
  initial_facts <- ledgr_position_facts_from_carried(
    exp$opening$carried,
    replay$prepared$instrument_ids,
    history_substrate$axis
  )
  carried_facts <- ledgr_position_facts_carried(
    ledgr_position_facts_from_replay(
      replay,
      history_substrate$axis,
      initial_state = initial_facts
    ),
    replay$prepared$instrument_ids,
    history_substrate$axis
  )
  positions <- replay$positions
  held <- positions[is.finite(positions) & abs(positions) > 1e-12]
  if (any(held < 0)) {
    rlang::abort(
      "Carry-test-state opening cannot represent short terminal positions in v1.",
      class = "ledgr_walk_forward_invalid_opening_state"
    )
  }
  calendar <- ledgr_availability_calendar(
    list(sessions = history_substrate$sessions),
    window$scoring_start_utc,
    window$scoring_end_utc
  )
  pending <- ledgr_walk_forward_pending_entitlements(
    exp, events, calendar$pulses_posix, history_substrate
  )
  frozen <- ledgr_walk_forward_frozen_at_end(exp, replay, calendar$pulses_posix, history_substrate)
  if (length(held) == 0L) {
    opening <- ledgr_opening(cash = replay$cash)
    opening$carried <- list(
      lots = NULL, pending = pending, frozen = frozen,
      position_facts = carried_facts
    )
    return(opening)
  }
  # Result boundary: the replayed book's live lots of each held ID, in
  # universe order and FIFO order within an ID, gathered by book position.
  book <- replay$lot_state
  axis <- replay$prepared$instrument_ids
  ids <- universe[universe %in% names(held)]
  live <- ledgr_lot_book_live(book, match(ids, axis))
  lots <- list(
    instrument_id = axis[live$pos],
    qty = as.numeric(live$qty),
    price = as.numeric(live$price)
  )
  held <- held[ids]
  basis <- as.numeric(book$cost_basis_by_inst[match(ids, axis)]) / as.numeric(held)
  opening <- ledgr_opening(
    cash = replay$cash,
    positions = held,
    cost_basis = stats::setNames(basis, ids)
  )
  opening$carried <- list(
    lots = lots, pending = pending, frozen = frozen,
    position_facts = carried_facts
  )
  opening
}

# The corporate-action rows the deciding window bound but did not settle
# (LDG-3064). The window's own settlement plan is rebuilt from its ledger over
# the window's pulses plus the next window's first pulse, with the window's
# own carried rows. Its
# carry_out() then names every cash entitlement, disposition and quantity
# effect that one run would settle after this window, with the bound
# quantity. No settlement timing is decided here.
ledgr_walk_forward_pending_entitlements <- function(exp, events, pulses, history_substrate) {
  release <- ledgr_snapshot_hold(exp$snapshot)
  on.exit(release(), add = TRUE)
  rows <- ledgr_corporate_action_rows(get_connection(exp$snapshot), exp$snapshot$snapshot_id)
  if (is.null(rows) || nrow(rows) == 0L) {
    return(NULL)
  }
  pulses <- as.POSIXct(pulses, tz = "UTC")
  axis <- history_substrate$axis
  last <- match(as.numeric(pulses[[length(pulses)]]), as.numeric(axis))
  extended <- if (!is.na(last) && last < length(axis)) c(pulses, axis[[last + 1L]]) else pulses
  carried <- exp$opening$carried$pending
  plan <- ledgr_corporate_action_plan(
    rows = rows,
    policy_identity = ledgr_corporate_action_policy_identity(exp$corporate_action_policy),
    pulses_posix = extended,
    instrument_ids = as.character(exp$universe),
    existing_events = events,
    start_idx = length(extended),
    dispositions_active = TRUE,
    carried = if (is.null(carried)) NULL else as.data.frame(carried, stringsAsFactors = FALSE)
  )
  if (is.null(plan)) {
    return(NULL)
  }
  pending <- plan$carry_out(length(pulses))
  if (is.null(pending)) {
    return(NULL)
  }
  list(
    fact_id = pending$fact_id,
    quantity = pending$quantity,
    posting_ts_utc = pending$posting_ts_utc
  )
}

ledgr_walk_forward_frozen_at_end <- function(exp, replay, pulses, history_substrate) {
  exhausted <- ledgr_availability_exhausted_choice(exp$valuation_policy)
  if (!identical(exhausted, "freeze")) {
    return(character())
  }
  snapshot_hash <- history_substrate$snapshot_hash
  provider <- ledgr_availability_provider_from_substrate(
    history_substrate,
    ledgr_sweep_availability_config(exp),
    snapshot_hash
  )
  pulses <- as.POSIXct(pulses, tz = "UTC")
  last_pulse <- length(pulses)
  ids <- as.character(exp$universe)
  # Carry lots include a possible later boundary fill; frozen marks use
  # holdings at the last decision, from the already validated replay.
  positions <- stats::setNames(ledgr_accounting_positions_at_pairs(
    replay, ids, rep(pulses[[last_pulse]], length(ids))
  ), ids)
  ledgr_availability_frozen_at(
    positions, provider, history_substrate$bars, ids, pulses, last_pulse,
    source_pulses_posix = history_substrate$axis,
    pulse_columns = unname(history_substrate$pulse_index[ledgr_projection_pulse_names(pulses)])
  )
}
