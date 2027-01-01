#' Review sweep candidates without selecting one
#'
#' `ledgr_sweep_review()` packages the common sweep-inspection shape into a
#' small list of tables. It ranks completed candidates by an explicit expression,
#' returns the top rows, and separates failed or warning-bearing rows for review.
#' It does not select or promote a candidate.
#'
#' @param sweep A `ledgr_sweep_results` object, reopened sweep, or compatible
#'   candidate table retaining status, the full completion block and both
#'   error fields on every row. Keep thin displays alongside this table.
#' @param rank_by Ranking expression evaluated against completed candidate rows.
#'   Use `desc(metric)` or `-metric` for descending numeric rankings.
#' @param n Number of top completed candidates to keep in `top`. This limits
#'   display only. [ledgr_candidate()] accepts an explicit position or unique
#'   ID from the full ranking, including rows beyond this limit.
#' @return A `ledgr_sweep_review` list with `ranked`, `top`, `issues`,
#'   `counts`, `rank_by`, and `n`. For classed sweep input, `ranked` retains
#'   the source sweep lineage needed for explicit candidate extraction; `top`
#'   is always a lineage-free presentation table. `top` carries the valuation
#'   flags beside the ranking columns, so a completed candidate that froze a
#'   holding or used an assumed terminal outcome stays rankable but visible.
#'   `issues` shows each incomplete or failed candidate's `stop_reason` and
#'   `affected_instrument_ids`. `counts` lists attempted, done, incomplete,
#'   and failed candidates; it is disclosure only. The print projects the top
#'   candidates' parameters into columns, keeps rank, candidate ID, status,
#'   Sharpe ratio and total return on screen, then gives the next three
#'   slots to settings, varying first within the clipped preview rows.
#'   Settings keep their projected order within each group. Drawdown and
#'   trade count follow where the width allows. Returns and drawdowns appear
#'   as percentages. For the first ten issue rows it shows the status, the cause
#'   (the error class and message for a failure, the stop reason for a stop,
#'   else the first warning) shortened to the display width, and a short
#'   preview of the settings; it counts any further rows. The full rows stay
#'   in `issues`; for a sweep, `ledgr_candidate(sweep, id, allow_failed =
#'   TRUE)` gives a failed row's full settings for diagnosis. An incomplete
#'   row cannot be extracted.
#' @details A warning on a completed candidate can put it in both `ranked`
#' and `issues`. Choose it through the review. The choice preserves the full
#' ranked population and order for promotion. Rebuild the review after
#' changing the population. Selection never evaluates `rank_by` again.
#' Missing keys sort last. An explicit choice can have undefined Sharpe.
#' To seek an optimum, first screen the chosen numeric criterion for finite
#' values and handle an empty population.
#' @examples
#' \dontrun{
#' review <- ledgr_sweep_review(sw, desc(sharpe_ratio), n = 1)
#' if (nrow(review$ranked) >= 2L) {
#'   sw |> ledgr_sweep_review(desc(sharpe_ratio), n = 1) |> ledgr_candidate(2)
#'   ledgr_candidate(review, review$ranked$candidate_id[2])
#' }
#' }
#' @export
ledgr_sweep_review <- function(sweep, rank_by, n = 5L) {
  ledgr_rng_force_args(lazy = "rank_by")
  rank_missing <- missing(rank_by)
  rank_expr <- substitute(rank_by)
  rank_env <- parent.frame()
  ledgr_rng_preserve_caller(ledgr_sweep_review_impl(
    sweep = sweep,
    n = n,
    rank_expr = rank_expr,
    rank_env = rank_env,
    rank_missing = rank_missing
  ))
}

ledgr_sweep_review_impl <- function(sweep, n, rank_expr, rank_env, rank_missing) {
  if (isTRUE(rank_missing)) {
    rlang::abort(
      "`rank_by` must be supplied so the ranking rule stays visible.",
      class = "ledgr_invalid_args"
    )
  }
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || !is.finite(n) || n < 1L || n != as.integer(n)) {
    rlang::abort("`n` must be a whole number >= 1.", class = "ledgr_invalid_args")
  }
  n <- as.integer(n)

  invalid <- function() {
    rlang::abort(
      "Keep candidate_id, status, complete terminal evidence and both error fields for each reviewed row.",
      class = "ledgr_invalid_sweep_review_input"
    )
  }
  if (!"candidate_id" %in% names(sweep)) invalid()
  admitted <- ledgr_evaluation_eligible(sweep, invalid)
  view <- tibble::as_tibble(sweep)
  completed <- view[admitted, , drop = FALSE]
  ranked <- ledgr_sweep_review_rank(completed, rank_expr, rank_env)
  if (inherits(sweep, "ledgr_sweep_results")) {
    ranked <- ledgr_sweep_results_restore(ranked, sweep)
  }
  top_cols <- unique(c(ledgr_sweep_review_top_cols(), all.vars(rank_expr)))
  top_data <- lapply(names(ranked), function(name) ranked[[name]])
  names(top_data) <- names(ranked)
  top_view <- tibble::as_tibble(top_data)
  top <- top_view[seq_len(min(n, nrow(top_view))), intersect(top_cols, names(top_view)), drop = FALSE]
  top <- ledgr_sweep_review_parameter_view(top)
  issue_mask <- ledgr_sweep_review_issue_mask(view)
  issues <- ledgr_sweep_review_issue_rows(view, issue_mask)
  counts <- ledgr_selection_counts(
    view$status,
    valuation_state = view[["valuation_state"]],
    assumed = view[["assumed_terminal_outcomes"]]
  )

  out <- list(
    ranked = ranked,
    top = top,
    issues = issues,
    counts = counts,
    rank_by = paste(deparse(rank_expr), collapse = " "),
    n = n
  )
  out <- structure(out, class = c("ledgr_sweep_review", "list"))
  # The print previews the typed settings of the first ten issue rows; the
  # returned `issues` keep their settings text.
  attr(out, "ledgr_issue_settings") <- ledgr_sweep_review_issue_settings(view, issue_mask)
  out
}

ledgr_sweep_review_issue_settings <- function(view, mask) {
  params <- view[["params"]]
  if (!is.list(params)) return(NULL)
  at <- utils::head(which(mask), 10L)
  feature <- view[["feature_params"]]
  list(strategy = params[at], feature = if (is.list(feature)) feature[at] else rep(list(list()), length(at)))
}

# The ranking supplies all selection evidence. Check the two projections
# against it without evaluating rank_by or materializing another ranking.
ledgr_check_review_selection <- function(review, eligible) {
  invalid <- function() {
    rlang::abort(
      "Rebuild the sweep review from the intended population before choosing a candidate.",
      class = c("ledgr_invalid_sweep_candidate_input", "ledgr_invalid_args")
    )
  }
  if (!all(eligible)) invalid()
  ranked <- review$ranked
  top <- review$top
  issues <- review$issues
  n <- review$n
  key <- review$rank_by
  if (!is.vector(n, "integer") || length(n) != 1L || is.na(n) || n < 1L ||
      !is.vector(key, "character") || length(key) != 1L || is.na(key) || !nzchar(trimws(key)) ||
      !identical(ranked[["rank"]], seq_len(nrow(ranked)))) invalid()

  # Settings are transformed text, never an alternative to native inputs.
  settings <- c("strategy_params", "feature_params")
  for (table in list(top, issues)) {
    if (!is.data.frame(table) || anyDuplicated(names(table)) ||
        !all(names(table) %in% c(names(ranked), settings)) || "params" %in% names(table)) invalid()
    for (field in settings) {
      text <- table[[field]]
      if (!is.vector(text, "character") || length(text) != nrow(table) || anyNA(text)) invalid()
    }
  }
  required <- function(fields) setdiff(intersect(fields, names(ranked)), c("params", settings))
  shown <- min(n, nrow(ranked))
  if (nrow(top) != shown || !all(required(ledgr_sweep_review_top_cols()) %in% names(top)) ||
      !all(required(ledgr_sweep_review_issue_cols()) %in% names(issues))) invalid()
  # Slice only preview columns. Additional ranking variables can include
  # matrix columns and other native classes supported by tibble.
  native <- setdiff(names(top), settings)
  columns <- lapply(native, function(field) {
    column <- ranked[[field]]
    if (NROW(column) != nrow(ranked)) invalid()
    column
  })
  names(columns) <- native
  preview <- tibble::new_tibble(columns, nrow = nrow(ranked))[seq_len(shown), ]
  for (field in native) {
    if (!identical(top[[field]], preview[[field]], num.eq = FALSE)) invalid()
  }

  # Issues retain input order. Match warned DONE rows as a multiset,
  # including every occurrence of a repeated row after a join.
  for (field in required(ledgr_sweep_review_issue_cols())) {
    x <- issues[[field]]
    if (length(x) != nrow(issues) || !is.null(dim(x)) ||
        typeof(x) != typeof(ranked[[field]]) || !identical(class(x), class(ranked[[field]]))) invalid()
  }
  status <- issues$status
  if (any(!status %in% c("DONE", "INCOMPLETE", "FAILED")) ||
      anyNA(issues$candidate_id) || any(!nzchar(issues$candidate_id))) invalid()
  done <- status == "DONE"
  warnings <- ranked[["warnings"]]
  if (!is.null(warnings) && (typeof(warnings) != "list" || !is.null(dim(warnings)) ||
                            length(warnings) != nrow(ranked))) invalid()
  warned <- lengths(warnings) > 0L
  if (sum(done) != sum(warned)) invalid()
  if (any(done)) {
    if (any(!lengths(issues[["warnings"]])[done])) invalid()
    keys <- function(x, mask) {
      id <- x$candidate_id[mask]
      row <- x[["candidate_row"]][mask]
      at <- if (is.null(row)) order(id, method = "radix") else order(id, row, method = "radix")
      list(unname(id[at]), unname(row[at]))
    }
    if (!identical(keys(issues, done), keys(ranked, warned))) invalid()
  }
  counts <- ledgr_selection_counts(ranked$status, ranked$valuation_state, ranked$assumed_terminal_outcomes)
  counts$incomplete <- sum(status == "INCOMPLETE")
  counts$failed <- sum(status == "FAILED")
  counts$attempted <- counts$done + counts$incomplete + counts$failed
  if (!identical(review$counts, counts)) invalid()
}

#' @export
print.ledgr_sweep_review <- function(x, ...) {
  if (!inherits(x, "ledgr_sweep_review")) {
    rlang::abort("`x` must be a ledgr_sweep_review object.", class = "ledgr_invalid_args")
  }
  cat("# ledgr sweep review\n", sep = "")
  cat("# i rank_by: ", x$rank_by, "\n", sep = "")
  cat("# i top rows: ", nrow(x$top), "\n", sep = "")
  if (!is.null(x$counts)) {
    cat(paste0("# i ", ledgr_selection_count_lines(x$counts)), sep = "\n")
  }
  cat("\n")
  cat("Top candidates:\n")
  top <- ledgr_sweep_review_top_display(x)
  ledgr_print_view(top, keep = c("rank", .ledgr_sweep_print_keep), ...,
                   settings = attr(top, "ledgr_setting_columns", exact = TRUE))
  cat("\n")
  ledgr_sweep_review_print_issues(x$issues, attr(x, "ledgr_issue_settings", exact = TRUE),
                                  classed = inherits(x$ranked, "ledgr_sweep_results"))
  invisible(x)
}

# The first ten issue rows, each as a line with candidate, status and the
# applicable cause, shortened to the display width, then a line with its
# settings; a count names the rest. The settings preview renders the typed
# records the review kept for these rows, else the returned settings text.
# The full rows stay in `$issues`.
ledgr_sweep_review_print_issues <- function(issues, typed = NULL, classed = FALSE) {
  width <- ledgr_display_width()
  n <- if (is.data.frame(issues)) nrow(issues) else 0L
  if (n == 0L) {
    cat("Issue rows: none.\n")
    return(invisible(NULL))
  }
  cat(sprintf("Issue rows: %d (status, cause and settings):\n", n))
  shown <- seq_len(min(10L, n))
  field <- function(name) {
    value <- issues[[name]]
    if (is.null(value)) rep(NA_character_, n) else as.character(value)
  }
  ids <- ledgr_clip_middle(field("candidate_id")[shown], 20L)
  ids[is.na(ids)] <- "-"
  status <- field("status")[shown]
  status[is.na(status)] <- "NA"
  cause <- ledgr_sweep_review_issue_cause(issues[shown, , drop = FALSE])
  head <- paste0("  ", ledgr_pad_text(ids, max(ledgr_text_width(ids))), "  ",
                 ledgr_pad_text(status, max(ledgr_text_width(status))), "  ")
  room <- pmax(16L, width - ledgr_text_width(head))
  lead <- ledgr_sweep_review_cause_text(cause, room)
  prefix <- "    settings: "
  has_typed <- is.list(typed) && length(typed$strategy) == length(shown)
  if (has_typed) {
    settings <- ledgr_sweep_review_issue_settings_text(typed$strategy, typed$feature,
                                                       width - ledgr_text_width(prefix))
  } else {
    strategy <- field("strategy_params")[shown]
    feature <- field("feature_params")[shown]
    settings <- ifelse(is.na(strategy), "-", strategy)
    with_features <- !is.na(feature) & feature != "{}"
    settings[with_features] <- paste0(settings[with_features], "; features ", feature[with_features])
  }
  settings <- ledgr_clip_text(paste0(prefix, settings), width)
  cat(as.vector(rbind(paste0(head, lead), settings)), sep = "\n")
  if (n > length(shown)) cat(sprintf("  ... %d more issue rows\n", n - length(shown)))
  route <- if (has_typed && isTRUE(classed)) {
    "Full settings: ledgr_candidate(sweep, \"<candidate_id>\", allow_failed = TRUE). Error messages and all warnings: review$issues."
  } else if (has_typed) {
    "Full settings: the params and feature_params columns of the reviewed table. Error messages and all warnings: review$issues."
  } else {
    "Full records, with settings, error_msg and all warnings: review$issues."
  }
  cat(ledgr_wrap_text(route, width = width), sep = "\n")
  invisible(NULL)
}

# One bounded settings preview per issue row from the typed records: the
# strategy settings, then the feature settings when there are any, each on
# the compact renderer. Feature settings take at most a third of the room
# when both do not fit.
ledgr_sweep_review_issue_settings_text <- function(strategy, feature, room) {
  sep <- "; features "
  vapply(seq_along(strategy), function(i) {
    f <- feature[[i]]
    if (!is.list(f) || !length(f)) return(ledgr_settings_text(strategy[[i]], room))
    both <- paste0(ledgr_settings_text(strategy[[i]], room), sep, ledgr_settings_text(f, room))
    if (ledgr_text_width(both) <= room) return(both)
    f_text <- ledgr_settings_text(f, room)
    f_room <- max(12L, min(ledgr_text_width(f_text), (room - ledgr_text_width(sep)) %/% 3L))
    s_room <- max(12L, room - ledgr_text_width(sep) - f_room)
    paste0(ledgr_settings_text(strategy[[i]], s_room), sep, ledgr_settings_text(f, f_room))
  }, character(1))
}

# A failure shows both its class and its message within `room`: the class
# takes at most half when both do not fit.
ledgr_sweep_review_cause_text <- function(cause, room) {
  out <- character(length(cause$kind))
  for (i in seq_along(out)) {
    r <- room[[if (length(room) == 1L) 1L else i]]
    if (identical(cause$kind[[i]], "failed")) {
      cls <- cause$class[[i]]
      msg <- cause$message[[i]]
      # The decision time of a strategy error follows only when it fits.
      if (!is.na(cause$when[[i]])) {
        timed <- paste0(msg, " (at ", cause$when[[i]], ")")
        if (ledgr_text_width(cls) + 2L + ledgr_text_width(timed) <= r) msg <- timed
      }
      if (ledgr_text_width(cls) + 2L + ledgr_text_width(msg) > r) {
        cls <- ledgr_clip_middle(cls, min(ledgr_text_width(cls), max(10L, r %/% 2L)))
        msg <- ledgr_clip_text(msg, r - ledgr_text_width(cls) - 2L)
      }
      out[[i]] <- paste0(cls, ": ", msg)
    } else {
      out[[i]] <- ledgr_clip_text(cause$text[[i]], r)
    }
  }
  out
}

# The cause that applies to each issue row: the error fields for a failure,
# the stop reason for a stop, else the first warning. A strategy error shows
# the strategy's own message, then its decision time when there is room.
ledgr_sweep_review_issue_cause <- function(issues) {
  n <- nrow(issues)
  text <- function(name) {
    value <- issues[[name]]
    out <- if (is.null(value)) rep(NA_character_, n) else as.character(value)
    out[!is.na(out) & !nzchar(out)] <- NA_character_
    out
  }
  error_class <- text("error_class")
  raw_msg <- text("error_msg")
  # A strategy error wraps the strategy's own message after its context;
  # show the first line of that message, and the decision time apart.
  wrapped <- !is.na(raw_msg) & grepl("(?s)^Strategy error at ts_utc=\\S+ .*Original error: ", raw_msg, perl = TRUE)
  when <- rep(NA_character_, n)
  when[wrapped] <- sub("(?s)^Strategy error at ts_utc=(\\S+) .*$", "\\1", raw_msg[wrapped], perl = TRUE)
  raw_msg[wrapped] <- sub("(?s)\r?\n.*$", "", sub("(?s)^.*?Original error: ", "", raw_msg[wrapped], perl = TRUE),
                          perl = TRUE)
  error_msg <- gsub("[\r\n]+", " ", raw_msg)
  stop_reason <- text("stop_reason")
  warnings <- issues[["warnings"]]
  first_warning <- rep(NA_character_, n)
  extra <- integer(n)
  if (is.list(warnings)) {
    has <- lengths(warnings) > 0L
    first_warning[has] <- vapply(warnings[has], function(w) {
      record <- ledgr_warning_record(w[[1L]])
      message <- record$message %||% NA_character_
      if (length(message) != 1L) NA_character_ else gsub("[\r\n]+", " ", as.character(message))
    }, character(1))
    extra[has] <- lengths(warnings[has]) - 1L
  }
  failed <- !is.na(error_class) | !is.na(error_msg) | text("status") %in% "FAILED"
  stopped <- !failed & !is.na(stop_reason)
  warned <- !failed & !stopped & !is.na(first_warning)
  kind <- ifelse(failed, "failed", ifelse(stopped, "stopped", ifelse(warned, "warned", "other")))
  cause <- rep("-", n)
  cause[stopped] <- paste0("stop: ", stop_reason[stopped])
  cause[warned] <- paste0("warning: ", first_warning[warned],
                          ifelse(extra[warned] > 0L, sprintf(" (+%d more)", extra[warned]), ""))
  list(kind = kind, text = cause, when = when,
       class = ifelse(is.na(error_class), "error", error_class),
       message = ifelse(is.na(error_msg), "no message recorded", error_msg))
}

ledgr_sweep_review_rank <- function(completed, rank_expr, caller_env) {
  if (nrow(completed) < 1L) {
    completed$rank <- integer()
    return(completed)
  }

  eval_env <- list2env(as.list(completed), parent = caller_env)
  if (!exists("desc", envir = eval_env, inherits = TRUE)) {
    assign("desc", function(x) -xtfrm(x), envir = eval_env)
  }
  rank_key <- tryCatch(
    eval(rank_expr, envir = eval_env),
    error = function(e) {
      rlang::abort(
        "`rank_by` could not be evaluated against completed sweep candidates.",
        class = "ledgr_invalid_sweep_review_rank",
        parent = e
      )
    }
  )
  if (is.null(rank_key) || is.list(rank_key) || length(rank_key) != nrow(completed)) {
    rlang::abort(
      "`rank_by` must evaluate to one atomic value per completed candidate.",
      class = "ledgr_invalid_sweep_review_rank"
    )
  }

  ord <- order(rank_key, na.last = TRUE)
  ranked <- completed[ord, , drop = FALSE]
  ranked$rank <- seq_len(nrow(ranked))
  ranked[, c("rank", setdiff(names(ranked), "rank")), drop = FALSE]
}

ledgr_sweep_review_issue_mask <- function(view) {
  status <- as.character(view$status)
  failed <- is.na(status) | status != "DONE"
  warned <- rep(FALSE, nrow(view))
  if ("warnings" %in% names(view)) {
    warned <- vapply(view$warnings, function(x) length(x) > 0L, logical(1))
  }
  failed | warned
}

ledgr_sweep_review_issue_rows <- function(view, mask) {
  issues <- view[mask, , drop = FALSE]
  issues <- issues[, intersect(ledgr_sweep_review_issue_cols(), names(issues)), drop = FALSE]
  ledgr_sweep_review_parameter_view(issues)
}

ledgr_sweep_review_parameter_view <- function(x) {
  if (!"params" %in% names(x)) {
    return(x)
  }
  strategy <- vapply(x$params, ledgr_sweep_review_settings_value, character(1))
  feature <- if ("feature_params" %in% names(x)) {
    vapply(x$feature_params, ledgr_sweep_review_settings_value, character(1))
  } else {
    rep("{}", nrow(x))
  }
  x$params <- NULL
  x$feature_params <- NULL
  x$strategy_params <- strategy
  x$feature_params <- feature
  front <- c("rank", "strategy_params", "feature_params", "candidate_id")
  x[, c(intersect(front, names(x)), setdiff(names(x), front)), drop = FALSE]
}

# The text of the returned `strategy_params` and `feature_params` columns of
# review `top` and `issues`. These are values, kept unchanged by the cut 58
# display work (LDG-3435); prints use ledgr_param_columns() and
# ledgr_settings_text() instead.
ledgr_sweep_review_settings_value <- function(params, max_bytes = 56L) {
  if (!is.list(params) || is.data.frame(params)) {
    return("<invalid; use ledgr_candidate()>")
  }
  if (length(params) == 0L) {
    return("{}")
  }
  # Only inspect a few fields. Never render a vector or recurse into a list.
  preview <- function(key) {
    value <- params[[key]]
    if (is.null(value)) return("NULL")
    if (is.list(value) || length(value) != 1L || is.object(value)) {
      return(sprintf("<%s[%d]>", class(value)[1L], length(value)))
    }
    if (is.character(value)) return(encodeString(substr(value, 1L, max_bytes + 1L), quote = '"'))
    as.character(value)
  }
  if (length(params) > 5L) return("<truncated; use ledgr_candidate()>")
  keys <- names(params)
  text <- paste(paste0(substr(keys, 1L, max_bytes + 1L), "=", vapply(keys, preview, "")), collapse = ", ")
  if (nchar(text, type = "bytes") <= max_bytes) {
    return(text)
  }
  "<truncated; use ledgr_candidate()>"
}

# The review print projects the top candidates' parameters into columns from
# the full records in `ranked`, row for row (candidate IDs may repeat in a
# compatible table). Without them, the returned settings text prints as it is.
ledgr_sweep_review_top_display <- function(x) {
  top <- x$top
  ranked <- x$ranked
  if (!is.data.frame(top)) return(top)
  rest <- as.list(top)
  settings <- character()
  # Returns and drawdowns print as percentages, as in the sweep print.
  for (name in intersect(.ledgr_percent_metrics, names(rest))) {
    if (is.numeric(rest[[name]])) {
      rest[[name]] <- ledgr_format_percent(rest[[name]], signed = name %in% .ledgr_signed_metrics)
    }
  }
  # `top` is the first rows of `ranked`; project those rows by position.
  if (nrow(top) && is.data.frame(ranked) && "params" %in% names(ranked) && nrow(top) <= nrow(ranked)) {
    at <- seq_len(nrow(top))
    feature <- if ("feature_params" %in% names(ranked)) ranked$feature_params[at]
    columns <- ledgr_param_columns(ranked$params[at], feature, reserved = union(names(top), names(ranked)))
    rest <- rest[setdiff(names(rest), c("strategy_params", "feature_params"))]
    front <- intersect("rank", names(rest))
    rest <- c(rest[front], columns, rest[setdiff(names(rest), front)])
    settings <- names(columns)
  }
  out <- tibble::new_tibble(rest, nrow = nrow(top))
  attr(out, "ledgr_setting_columns") <- settings
  out
}

ledgr_sweep_review_top_cols <- function() {
  c(
    "rank", "params", "feature_params", "candidate_id", "candidate_row", "status", "final_equity",
    "total_return", "sharpe_ratio", "max_drawdown", "n_trades",
    .ledgr_completion_fields, "execution_seed", "params", "feature_params"
  )
}

ledgr_sweep_review_issue_cols <- function() {
  c(
    "params", "feature_params", "candidate_id", "candidate_row", "status",
    .ledgr_completion_fields, "error_class", "error_msg", "warnings"
  )
}

#' Create a disposable ledgr store path
#'
#' `ledgr_temp_store()` returns a path for a temporary `.duckdb` store and clears
#' any stale file already at that exact path. It does not initialize, open, seal,
#' or manage a ledgr store.
#'
#' @param path Optional `.duckdb` path to clear and return. When `NULL`, a fresh
#'   temporary path is generated.
#' @param pattern Prefix used when `path = NULL`.
#' @param tmpdir Temporary directory used when `path = NULL`.
#' @return A character scalar path ending in `.duckdb`.
#' @examples
#' db_path <- ledgr_temp_store()
#' file.exists(db_path)
#' @export
ledgr_temp_store <- function(path = NULL, pattern = "ledgr_store_", tmpdir = tempdir()) {
  if (is.null(path)) {
    path <- tempfile(pattern = pattern, tmpdir = tmpdir, fileext = ".duckdb")
  }
  if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path)) {
    rlang::abort("`path` must be a non-empty character scalar or NULL.", class = "ledgr_invalid_args")
  }
  if (!grepl("[.]duckdb$", path)) {
    rlang::abort("`path` must end in `.duckdb`.", class = "ledgr_invalid_args")
  }
  if (dir.exists(path)) {
    rlang::abort("`path` points to a directory, not a disposable `.duckdb` file.", class = "ledgr_invalid_args")
  }

  stale <- c(path, paste0(path, c(".wal", ".tmp")))
  stale <- stale[file.exists(stale) & !dir.exists(stale)]
  if (length(stale) > 0L) {
    ok <- unlink(stale, force = TRUE) == 0L
    if (!all(ok)) {
      rlang::abort("Failed to remove stale temporary store file(s).", class = "ledgr_temp_store_unlink_failed")
    }
  }
  path
}
