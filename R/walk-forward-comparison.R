# One row per recorded training evaluation, at the session's selection
# metric, projected from rows each result constructor already holds: the
# fold rows, the evaluation rows and the joined score rows. Train and test
# are joined within the fold by the fold's selected training key; a fold's
# test evaluation belongs only to that row. No query, no grid payload.
ledgr_walk_forward_candidate_comparison <- function(folds, evaluations, scores, selection_metric) {
  metric <- if (ledgr_walk_forward_is_missing_text(selection_metric)) NA_character_ else as.character(selection_metric)
  key <- .ledgr_wf_key
  window <- as.character(evaluations$window)
  n_eval <- length(window)
  # The criterion's value per evaluation by the full key. A missing metric
  # row is a missing score, never a missing evaluation.
  take <- if (is.na(metric) || !n_eval) integer() else which(scores$metric_name == metric)
  pos <- if (length(take)) {
    collapse::fmatch(evaluations[key], scores[take, key], overid = 2L)
  } else {
    rep(NA_integer_, n_eval)
  }
  value <- as.numeric(scores$metric_value[take][pos])
  # The scoring error each evaluation already records, as the producer wrote it.
  error <- !is.na(evaluations$error_class) | !is.na(evaluations$error_msg)
  state <- ledgr_walk_forward_score_state(window, as.character(evaluations$status),
                                          evaluations$complete_performance, value, !is.na(pos), metric, error)

  train <- which(window == "train")
  train <- train[order(evaluations$fold_seq[train], evaluations$candidate_key[train], method = "radix")]
  test <- which(window == "test")
  fold <- match(evaluations$fold_seq[train], folds$fold_seq)
  selected_key <- as.character(folds$selected_candidate_key[fold])
  selected <- !is.na(selected_key) & as.character(evaluations$candidate_key[train]) == selected_key
  source <- as.character(folds$selection_source[fold])
  # The fold a selection came from: itself for a training selection, the
  # latest earlier training selection for a previous one.
  ord <- order(folds$fold_seq, method = "radix")
  origin <- integer(length(ord))
  origin[ord] <- cummax(ifelse(as.character(folds$selection_source[ord]) %in% "train",
                               as.integer(folds$fold_seq[ord]), 0L))
  origin[origin == 0L] <- NA_integer_
  # A fold's test evaluation sits only beside its selected training row.
  at <- match(evaluations$fold_seq[train], evaluations$fold_seq[test])
  at[!selected] <- NA_integer_
  t <- test[at]
  train_state <- state[train]
  test_state <- state[t]
  test_state[is.na(at)] <- "no_test"
  # Typed even when no row qualifies.
  source_fold <- origin[fold]
  source_fold[!selected] <- NA_integer_
  selection_score <- value[train]
  selection_score[!(selected & source %in% "train")] <- NA_real_
  selection_state <- train_state
  selection_state[selected & source %in% "previous"] <- "previous"
  selection_state[!selected] <- "not_selected"
  test_run_id <- as.character(folds$test_run_id[fold])
  test_run_id[!selected] <- NA_character_
  na_time <- function(x) .POSIXct(as.numeric(x), tz = "UTC")
  flags <- .ledgr_completion_fields[16:20]
  typed <- ledgr_evaluation_completion()

  out <- list(
    session_id = as.character(evaluations$session_id[train]),
    fold_seq = as.integer(evaluations$fold_seq[train]),
    fold_id = as.character(evaluations$fold_id[train]),
    train_start_utc = na_time(folds$train_start_utc[fold]),
    train_end_utc = na_time(folds$train_end_utc[fold]),
    test_start_utc = na_time(folds$test_start_utc[fold]),
    test_end_utc = na_time(folds$test_end_utc[fold]),
    opening_state_policy = as.character(folds$opening_state_policy[fold]),
    selection_source = source,
    selection_metric = rep(metric, length(train)),
    fold_status = as.character(folds$status[fold]),
    candidate_label = as.character(evaluations$candidate_label[train]),
    params_hash = as.character(evaluations$params_hash[train]),
    feature_params_hash = as.character(evaluations$feature_params_hash[train]),
    selected = selected,
    source_fold_seq = source_fold,
    selection_score = selection_score,
    selection_state = selection_state,
    test_run_id = test_run_id
  )
  role <- function(prefix, rows, score_state) {
    cols <- list(candidate_key = as.character(evaluations$candidate_key[rows]),
                 status = as.character(evaluations$status[rows]))
    for (flag in flags) cols[[flag]] <- (evaluations[[flag]] %||% typed[[flag]][0L])[rows]
    cols$score <- value[rows]
    cols$score_state <- score_state
    stats::setNames(cols, paste0(prefix, "_", names(cols)))
  }
  out <- c(out, role("train", train, train_state), role("test", t, test_state))
  ledgr_new_candidate_comparison(tibble::as_tibble(out))
}

# Score states come from the recorded rows: status, completion evidence,
# recorded scoring error and the value. Under incomplete performance the
# producers withhold annualized return in training and annualized return,
# volatility and Sharpe ratio in a test window; an absent value whose
# evaluation recorded a scoring error failed, whatever its status, and is
# never withheld. An absent value they cannot attribute stays unknown.
ledgr_walk_forward_score_state <- function(window, status, complete, value, has_row, metric, error) {
  out <- rep("unknown", length(status))
  out[!has_row] <- "missing_score"
  absent <- is.na(value)
  done <- has_row & status %in% "DONE"
  incomplete <- has_row & status %in% "INCOMPLETE"
  withheld <- metric %in% "annualized_return" |
    (window == "test" & metric %in% c("volatility", "sharpe_ratio"))
  out[done & !absent] <- "observed"
  out[done & absent & complete %in% TRUE] <- "undefined"
  out[incomplete & !absent] <- "incomplete"
  out[incomplete & absent & withheld] <- "withheld"
  out[has_row & absent & error] <- "failed"
  out[status %in% "FAILED"] <- "failed"
  if (is.na(metric)) out[] <- "missing_criterion"
  out
}

ledgr_new_candidate_comparison <- function(x) {
  class(x) <- c("ledgr_candidate_comparison", setdiff(class(x), "ledgr_candidate_comparison"))
  x
}

#' Walk-forward candidate comparison
#'
#' `wf$candidate_comparison` on a live or reopened walk-forward result has one
#' row per recorded training candidate per fold, at the session's selection
#' metric. It is built when the result is built, from the fold, evaluation and
#' score rows the result already holds; it reads nothing more and loads no
#' grid settings. Use the session ID and both fingerprints with
#' [ledgr_walk_forward_grid()] to look up a row's settings.
#'
#' Columns, in order: `session_id`, `fold_seq`, `fold_id`, the fold's
#' `train_start_utc`, `train_end_utc`, `test_start_utc` and `test_end_utc`,
#' `opening_state_policy`, `selection_source` (`train`, `previous`, `none`, or
#' `NA` for a fold that failed before selecting), `selection_metric` (the
#' recorded criterion, `NA` when none is recorded), `fold_status`, then
#' `candidate_label`, `params_hash`, `feature_params_hash`, `selected`,
#' `source_fold_seq`, `selection_score`, `selection_state` and `test_run_id`,
#' followed by a `train_` and a `test_` group, each with `candidate_key`,
#' `status`, the five valuation flags (`valuation_state`,
#' `frozen_instrument_sessions`, `max_frozen_equity_weight`,
#' `frozen_at_end_value`, `assumed_terminal_outcomes`), `score` and
#' `score_state`. Parameter payloads are not included.
#'
#' Train and test are joined within the fold by the fold's selected training
#' key, never by label, grid position or a key from another window. Only the
#' selected row carries test values; `test_run_id` locates the linked run.
#' `source_fold_seq` names the fold whose training produced the selection: the
#' fold itself, or for a previous selection the latest earlier training
#' selection. A previous selection has a missing `selection_score` and
#' `selection_state` `"previous"`, even when the fold's own train score exists.
#' Alternatives have `selection_state` `"not_selected"`.
#'
#' Score states: `observed` (any recorded value, including zero), `undefined`
#' (a complete evaluation with no defined value), `incomplete` (a value over
#' the achieved prefix of an incomplete evaluation), `withheld` (withheld for
#' incomplete performance: annualized return in training; annualized return,
#' volatility and Sharpe ratio in a test window), `failed` (a failed
#' evaluation, or a missing value whose evaluation recorded a scoring error,
#' whatever its status; never `withheld`), `missing_score` (an
#' evaluation without a row at the criterion), `no_test` (no test evaluation is
#' recorded for the row), `missing_criterion` (the session records no
#' criterion) and `unknown` (the recorded evidence cannot separate the
#' alternatives). A selected row whose test invocation failed before scoring
#' has `no_test` with `fold_status` `"FAILED"`.
#'
#' Exact training ties select the lowest candidate key in radix order. Each
#' score covers its own window from that window's opening equity; window
#' returns are never compounded across folds.
#'
#' The print states the criterion, opening policy, tie rule and return base,
#' and the earliest and latest train and test bounds of the rows it receives:
#' as dates when every start is midnight UTC and every end midnight or
#' 23:59:59 UTC, otherwise as UTC instants. Its counts cover every row it
#' receives, before display truncation. When a done training or test
#' evaluation among those rows froze a holding or used an assumed terminal
#' outcome, the print states those counts per role above the table, in the
#' wording of the walk-forward print.
#'
#' @param x A `ledgr_candidate_comparison` table.
#' @param ... Passed to the tibble print method.
#' @return `x`, invisibly.
#' @export
print.ledgr_candidate_comparison <- function(x, ...) {
  rows <- tibble::as_tibble(x)
  n <- nrow(rows)
  folds <- sort(unique(rows$fold_seq))
  criterion <- unique(rows$selection_metric)
  criterion <- if (!n) "none in view" else if (all(is.na(criterion))) "none recorded" else paste(criterion, collapse = ", ")
  opening <- unique(rows$opening_state_policy)
  tally <- function(v) {
    v <- v[!is.na(v)]
    if (!length(v)) return("none")
    counts <- table(factor(v, levels = sort(unique(v), method = "radix")))
    paste(sprintf("%d %s", as.integer(counts), names(counts)), collapse = ", ")
  }
  # Dates only when every start is a midnight and every end a midnight or an
  # inclusive end of day, as the fold-list print does; otherwise the instant.
  aligned <- all(grepl("T00:00:00Z$", ledgr_walk_forward_iso(c(rows$train_start_utc, rows$test_start_utc)))) &&
    all(grepl("T(00:00:00|23:59:59)Z$", ledgr_walk_forward_iso(c(rows$train_end_utc, rows$test_end_utc))))
  bound <- function(v, f) {
    if (!any(!is.na(v))) return("-")
    iso <- ledgr_walk_forward_iso(f(v, na.rm = TRUE))
    if (aligned) substr(iso, 1L, 10L) else iso
  }
  cat("# ledgr candidate comparison\n")
  cat(sprintf("# %d row(s) in %d fold(s); %d selected (by source: %s).\n", n, length(folds), sum(rows$selected),
              tally(rows$selection_source[rows$selected])))
  cat(sprintf("# Criterion: %s. Opening: %s.\n", criterion, if (length(opening)) paste(opening, collapse = ", ") else "-"))
  cat(sprintf("# Train bounds: %s..%s.\n", bound(rows$train_start_utc, min), bound(rows$train_end_utc, max)))
  cat(sprintf("# Test bounds: %s..%s.\n", bound(rows$test_start_utc, min), bound(rows$test_end_utc, max)))
  cat(sprintf("# Train scores: %s.\n", tally(rows$train_score_state)))
  cat(sprintf("# Test scores: %s.\n", tally(rows$test_score_state)))
  # Valuation warnings over every row received, from the flags each row
  # carries, in the walk-forward print's wording.
  warn <- function(prefix, noun) {
    pick <- function(name) rows[[paste0(prefix, name)]]
    if (is.null(pick("status"))) return(character())
    counts <- ledgr_selection_counts(pick("status"), pick("valuation_state"), pick("assumed_terminal_outcomes"))
    ledgr_selection_count_lines(counts, noun = noun, columns = prefix)[-1L]
  }
  warnings <- c(warn("train_", "train evaluations"), warn("test_", "test runs"))
  if (length(warnings)) cat(ledgr_wrap_text(warnings, prefix = "# ", indent = "#   "), sep = "\n")
  cat("# Exact training ties select the lowest candidate key.\n")
  cat("# Scores use each window's own opening equity; returns are not compounded.\n")
  core <- c("fold_seq", "candidate_label", "selected", "train_score", "train_score_state",
            "test_score", "test_score_state")
  print(rows[intersect(core, names(rows))], ...)
  invisible(x)
}
