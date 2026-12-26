#' Declare a strategy decision schedule
#'
#' A strategy schedule is a declarative calendar rule. It is compiled once,
#' before execution, against the snapshot's authoritative open-session axis.
#' Supply the declaration as `schedule =` to [ledgr_experiment()]. The strategy
#' remains an ordinary `function(ctx, params)`; a schedule never wraps or calls
#' it.
#'
#' Fixed calendar rules select real boundaries on the complete parent session
#' axis. They do not manufacture a boundary at the start or end of a partial
#' run; in particular, the first parent-axis session is not automatically a
#' start boundary. Weekday and numbered month-day rules select the first open
#' session on or after their anchor, but only inside the same civil week or
#' month. Thus a closed Friday does not move a Friday decision into Monday, and
#' Saturday or Sunday rules decide only on venues that actually open then. A
#' numbered day before the first open session on the parent axis is unproved
#' and does not manufacture a decision; this is why `ledgr_schedule_month_day(1)`
#' can differ from `ledgr_schedule_month_start()`. Explicit civil dates snap
#' forward to the next open session; a date outside the declared parent axis is
#' refused, while a date inside that axis but outside the executable window is
#' simply not due. A parameter schedule resolves a named scalar character
#' strategy parameter to one of `"month_start"`, `"month_end"`,
#' `"week_start"`, `"quarter_start"`, or `"year_start"` before execution.
#'
#' Schedules currently require an availability-aware axis with exactly one
#' pulse per expected venue session. Dense and multi-pulse intraday runs refuse
#' the declaration. On a non-decision pulse ledgr skips decision-context
#' construction, callback invocation and execution planning, but still performs
#' observation, economic-event settlement, reconciliation, strategy-state
#' persistence and commit processing. This
#' `scheduled_skip` is distinct from an explicit `ctx$hold()` returned by an
#' invoked strategy.
#'
#' A schedule that resolves to no decision pulses refuses a flat run before
#' fold entry. A run with opening or carried positions may proceed and carry
#' them. The canonical declaration and hash are part of configuration and
#' orchestration identity, while the inner strategy's source identity remains
#' unchanged. The compiled decision mask is ephemeral and is not persisted.
#'
#' @return A declarative `ledgr_schedule` object.
#' @export
ledgr_schedule_month_start <- function() ledgr_schedule_rule("month_start")

#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_month_end <- function() ledgr_schedule_rule("month_end")

#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_week_start <- function() ledgr_schedule_rule("week_start")

#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_quarter_start <- function() ledgr_schedule_rule("quarter_start")

#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_year_start <- function() ledgr_schedule_rule("year_start")

#' @param dates Civil dates. Each date is snapped forward to the next open
#'   venue session; duplicates after snapping are removed.
#' @param day For `ledgr_schedule_weekday()`, one exact lowercase English
#'   weekday name from `"monday"` through `"sunday"`. For
#'   `ledgr_schedule_month_day()`, one whole number from 1 through 31.
#' @examples
#' wednesday <- ledgr_schedule_weekday("wednesday")
#' monthly <- ledgr_schedule_month_day(15)
#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_dates <- function(dates) {
  if (!inherits(dates, "Date") || inherits(dates, "POSIXt") ||
      length(dates) < 1L || anyNA(dates)) {
    ledgr_schedule_abort("`dates` must be a non-empty Date vector without missing values.")
  }
  ledgr_schedule_rule("dates", list(dates = sort(unique(format(dates, "%Y-%m-%d")))))
}

#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_weekday <- function(day) {
  if (!is.character(day) || length(day) != 1L || is.na(day) ||
      !day %in% ledgr_schedule_weekday_tokens) {
    ledgr_schedule_abort(
      paste0(
        "`day` must be exactly one of: ",
        paste(ledgr_schedule_weekday_tokens, collapse = ", "), "."
      )
    )
  }
  ledgr_schedule_rule("weekday", list(day = day))
}

#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_month_day <- function(day) {
  valid <- is.numeric(day) && length(day) == 1L && !is.na(day) &&
    is.finite(day) && day == floor(day) && day >= 1 && day <= 31
  if (!valid) {
    ledgr_schedule_abort("`day` must be one whole number from 1 through 31.")
  }
  ledgr_schedule_rule("month_day", list(day = as.integer(day)))
}

#' @param name Name of a scalar character strategy parameter resolving to one
#'   of the fixed schedule names.
#' @rdname ledgr_schedule_month_start
#' @export
ledgr_schedule_from_param <- function(name) {
  if (!is.character(name) || length(name) != 1L || is.na(name) || !nzchar(name)) {
    ledgr_schedule_abort("`name` must be a non-empty character scalar.")
  }
  ledgr_schedule_rule("param", list(name = name))
}

#' Ask whether a mixed-cadence decision is due
#'
#' `ledgr_schedule_due()` is a pure query over the run's authoritative parent
#' session axis. It does not skip the callback: use it inside an every-pulse
#' strategy when stops or state updates must still run between allocation
#' decisions.
#'
#' For explicit dates inside the strategy, pass a `Date` vector in `params`
#' and build `ledgr_schedule_dates(params$dates)` in the callback. To schedule
#' the entire strategy, pass the rule to the experiment's `schedule` argument.
#'
#' @param ctx The current ledgr strategy context.
#' @param schedule A declaration from a `ledgr_schedule_*()` helper.
#' @return One non-missing logical value.
#' @examples
#' rebalance_monthly <- function(ctx, params) {
#'   if (!ledgr_schedule_due(ctx, ledgr_schedule_month_start())) {
#'     return(ctx$hold("not_a_decision_date"))
#'   }
#'   ctx$flat("monthly_decision")
#' }
#' @export
ledgr_schedule_due <- function(ctx, schedule) {
  if (!inherits(ctx, "ledgr_pulse_context")) {
    ledgr_schedule_abort("`ctx` must be a ledgr strategy context.")
  }
  query <- ctx$.schedule_query
  if (!is.function(query)) {
    ledgr_schedule_abort(
      "This context has no declared parent-session axis for schedule queries.",
      "ledgr_schedule_sessions_required"
    )
  }
  due <- query(ledgr_schedule_validate(schedule))
  if (!is.logical(due) || length(due) != 1L || is.na(due)) {
    ledgr_schedule_abort("The schedule query returned an invalid verdict.", "ledgr_schedule_axis_invalid")
  }
  due
}

ledgr_strategy_schedule_query <- function(sessions, pulses_posix, strategy_params) {
  declarations <- list()
  due_vectors <- list()
  hashes <- character()
  force(sessions)
  force(pulses_posix)
  force(strategy_params)
  function(schedule, pulse_idx) {
    # The public due helper validates once before entering this private query.
    # Match the small run-local declaration set before paying for a hash.
    hit <- which(vapply(declarations, identical, logical(1), y = schedule))
    if (length(hit) == 0L) {
      key <- ledgr_strategy_schedule_hash_validated(schedule)
      hash_hit <- match(key, hashes)
      if (!is.na(hash_hit)) {
        hit <- hash_hit
      } else {
        compiled <- ledgr_compile_strategy_schedule(
          schedule,
          strategy_params = strategy_params,
          sessions = sessions,
          pulses_posix = pulses_posix
        )
        declarations[[length(declarations) + 1L]] <<- schedule
        due_vectors[[length(due_vectors) + 1L]] <<- compiled$decision_due
        hashes[[length(hashes) + 1L]] <<- key
        hit <- length(declarations)
      }
    }
    due_vectors[[hit]][[pulse_idx]]
  }
}

ledgr_strategy_schedule_sessions <- function(history_substrate) {
  if (identical(history_substrate$clock_kind, "declared_sessions")) {
    history_substrate$sessions
  } else {
    NULL
  }
}

ledgr_schedule_version <- 1L

ledgr_schedule_fixed_types <- c(
  "month_start", "month_end", "week_start", "quarter_start", "year_start"
)

ledgr_schedule_weekday_tokens <- c(
  "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"
)

ledgr_schedule_argument_types <- c("weekday", "month_day")

ledgr_schedule_abort <- function(message, child = NULL, parent = NULL) {
  classes <- c(child, "ledgr_invalid_strategy_schedule")
  rlang::abort(
    message,
    class = classes[!is.na(classes) & nzchar(classes)],
    parent = parent
  )
}

ledgr_schedule_rule <- function(type_id, args = list()) {
  structure(
    list(type_id = type_id, version = ledgr_schedule_version, args = args),
    class = c("ledgr_strategy_schedule_rule", "list")
  )
}

ledgr_schedule_validate <- function(schedule) {
  if (!is.list(schedule) || is.data.frame(schedule)) {
    ledgr_schedule_abort("`schedule` must be made by a `ledgr_schedule_*()` helper.")
  }
  schedule_names <- names(schedule)
  required_names <- c("type_id", "version", "args")
  if (length(schedule_names) != length(required_names) ||
      anyDuplicated(schedule_names) || !setequal(schedule_names, required_names)) {
    ledgr_schedule_abort("`schedule` must contain exactly `type_id`, `version` and `args`.")
  }
  type_id <- schedule$type_id
  version <- schedule$version
  args <- schedule$args
  if (!is.character(type_id) || length(type_id) != 1L || is.na(type_id) ||
      !type_id %in% c(
        ledgr_schedule_fixed_types, ledgr_schedule_argument_types, "dates", "param"
      ) ||
      !is.numeric(version) || length(version) != 1L || is.na(version) ||
      !is.finite(version) || version != floor(version) ||
      as.integer(version) != ledgr_schedule_version || !is.list(args)) {
    ledgr_schedule_abort("`schedule` is not a supported schedule declaration.")
  }
  if (type_id %in% ledgr_schedule_fixed_types && length(args) != 0L) {
    ledgr_schedule_abort("A fixed schedule declaration must not contain arguments.")
  }
  if (identical(type_id, "dates")) {
    dates_are_text <- identical(names(args), "dates") &&
      is.character(args$dates) && length(args$dates) >= 1L &&
      !anyNA(args$dates) && all(nzchar(args$dates))
    parsed_dates <- if (dates_are_text) {
      suppressWarnings(as.Date(args$dates, format = "%Y-%m-%d"))
    } else {
      as.Date(character())
    }
    dates_are_canonical <- dates_are_text &&
      all(grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", args$dates)) &&
      !anyNA(parsed_dates) &&
      identical(format(parsed_dates, "%Y-%m-%d"), args$dates)
    if (!dates_are_canonical) {
      ledgr_schedule_abort("A dates schedule must contain canonical civil dates.")
    }
    args$dates <- sort(unique(format(parsed_dates, "%Y-%m-%d")))
  }
  if (identical(type_id, "weekday")) {
    valid_weekday <- identical(names(args), "day") &&
      is.character(args$day) && length(args$day) == 1L &&
      !is.na(args$day) && args$day %in% ledgr_schedule_weekday_tokens
    if (!valid_weekday) {
      ledgr_schedule_abort(
        paste0(
          "`day` must be exactly one of: ",
          paste(ledgr_schedule_weekday_tokens, collapse = ", "), "."
        )
      )
    }
    args$day <- as.character(args$day)
  }
  if (identical(type_id, "month_day")) {
    valid_month_day <- identical(names(args), "day") &&
      is.numeric(args$day) && length(args$day) == 1L &&
      !is.na(args$day) && is.finite(args$day) &&
      args$day == floor(args$day) && args$day >= 1 && args$day <= 31
    if (!valid_month_day) {
      ledgr_schedule_abort("`day` must be one whole number from 1 through 31.")
    }
    args$day <- as.integer(args$day)
  }
  if (identical(type_id, "param") &&
      (!identical(names(args), "name") || !is.character(args$name) ||
       length(args$name) != 1L || is.na(args$name) || !nzchar(args$name))) {
    ledgr_schedule_abort("A parameter schedule must name one strategy parameter.")
  }
  ledgr_schedule_rule(type_id, args)
}

ledgr_strategy_schedule_declaration <- function(strategy) {
  declaration <- attr(strategy, "ledgr_schedule", exact = TRUE)
  if (is.null(declaration)) NULL else unclass(ledgr_schedule_validate(declaration))
}

ledgr_strategy_schedule_hash <- function(declaration) {
  if (is.null(declaration)) return(NULL)
  declaration <- unclass(ledgr_schedule_validate(declaration))
  ledgr_strategy_schedule_hash_validated(declaration)
}

ledgr_strategy_schedule_hash_validated <- function(declaration) {
  digest::digest(canonical_json(unclass(declaration)), algo = "sha256")
}

ledgr_strategy_schedule_json <- function(declaration) {
  if (is.null(declaration)) return(NULL)
  as.character(canonical_json(unclass(ledgr_schedule_validate(declaration))))
}

ledgr_strategy_schedule_identity <- function(declaration, strategy_params = list()) {
  if (is.null(declaration)) return(NULL)
  declaration <- unclass(ledgr_schedule_validate(declaration))
  resolved_type <- ledgr_schedule_resolve_type(declaration, strategy_params)
  resolved <- if (identical(resolved_type, declaration$type_id)) {
    declaration
  } else {
    unclass(ledgr_schedule_rule(resolved_type, list()))
  }
  list(
    strategy_schedule = declaration,
    schedule_hash = ledgr_strategy_schedule_hash(declaration),
    resolved_schedule = resolved,
    resolved_schedule_hash = ledgr_strategy_schedule_hash(resolved)
  )
}

ledgr_strategy_schedule_authored_identity <- function(declaration) {
  if (is.null(declaration)) return(NULL)
  declaration <- unclass(ledgr_schedule_validate(declaration))
  list(
    strategy_schedule = declaration,
    schedule_hash = ledgr_strategy_schedule_hash(declaration)
  )
}

ledgr_strategy_schedule_identity_or_authored <- function(declaration,
                                                          strategy_params = list()) {
  tryCatch(
    ledgr_strategy_schedule_identity(declaration, strategy_params),
    ledgr_schedule_param_unresolved = function(e) {
      ledgr_strategy_schedule_authored_identity(declaration)
    }
  )
}

ledgr_strategy_schedule_identity_assert <- function(record,
                                                     declaration,
                                                     strategy_params = list(),
                                                     context = "Stored candidate",
                                                     allow_unresolved = FALSE) {
  resolution_error <- NULL
  expected <- tryCatch(
    ledgr_strategy_schedule_identity(declaration, strategy_params),
    ledgr_schedule_param_unresolved = function(e) {
      resolution_error <<- e
      ledgr_strategy_schedule_authored_identity(declaration)
    }
  )
  if (!is.null(resolution_error) && !isTRUE(allow_unresolved)) {
    stop(resolution_error)
  }
  fields <- c(
    "strategy_schedule", "schedule_hash",
    "resolved_schedule", "resolved_schedule_hash"
  )
  present <- fields[vapply(fields, function(field) !is.null(record[[field]]), logical(1))]
  if (is.null(expected)) {
    if (length(present) > 0L) {
      ledgr_schedule_abort(
        sprintf("%s records a strategy schedule for an unscheduled strategy.", context),
        "ledgr_schedule_identity_mismatch"
      )
    }
    return(invisible(TRUE))
  }
  expected_fields <- names(expected)
  if (!identical(present, expected_fields)) {
    ledgr_schedule_abort(
      sprintf("%s strategy schedule identity is incomplete.", context),
      "ledgr_schedule_identity_mismatch"
    )
  }
  actual <- record[expected_fields]
  actual$strategy_schedule <- unclass(ledgr_schedule_validate(actual$strategy_schedule))
  if (!is.null(actual$resolved_schedule)) {
    actual$resolved_schedule <- unclass(ledgr_schedule_validate(actual$resolved_schedule))
  }
  if (!identical(actual, expected)) {
    ledgr_schedule_abort(
      sprintf("%s strategy schedule identity does not match its parameters.", context),
      "ledgr_schedule_identity_mismatch"
    )
  }
  invisible(TRUE)
}

ledgr_strategy_schedule_label <- function(declaration) {
  if (is.null(declaration)) return("every pulse")
  declaration <- ledgr_schedule_validate(declaration)
  labels <- c(
    month_start = "month start",
    month_end = "month end",
    week_start = "week start",
    quarter_start = "quarter start",
    year_start = "year start"
  )
  if (declaration$type_id %in% names(labels)) {
    return(unname(labels[[declaration$type_id]]))
  }
  if (identical(declaration$type_id, "dates")) {
    return(sprintf("explicit dates (%d)", length(declaration$args$dates)))
  }
  if (identical(declaration$type_id, "weekday")) {
    return(unname(declaration$args$day))
  }
  if (identical(declaration$type_id, "month_day")) {
    return(sprintf("month day %d", declaration$args$day))
  }
  sprintf("strategy parameter `%s`", declaration$args$name)
}

ledgr_strategy_schedule_from_json <- function(json, hash = NULL) {
  json_missing <- is.null(json) || length(json) != 1L || is.na(json) || !nzchar(json)
  hash_missing <- is.null(hash) || length(hash) != 1L || is.na(hash) || !nzchar(hash)
  if (json_missing && hash_missing) {
    return(NULL)
  }
  if (json_missing || hash_missing || !is.character(json) || !is.character(hash)) {
    ledgr_schedule_abort(
      "Stored strategy schedule JSON and hash must either both be present or both be absent.",
      "ledgr_schedule_identity_mismatch"
    )
  }
  declaration <- tryCatch(
    ledgr_json_read_config(json),
    error = function(e) {
      ledgr_schedule_abort(
        "Stored strategy schedule JSON could not be parsed.",
        "ledgr_schedule_identity_mismatch",
        parent = e
      )
    }
  )
  declaration <- tryCatch(
    unclass(ledgr_schedule_validate(declaration)),
    error = function(e) {
      ledgr_schedule_abort(
        "Stored strategy schedule declaration is invalid.",
        "ledgr_schedule_identity_mismatch",
        parent = e
      )
    }
  )
  computed <- ledgr_strategy_schedule_hash(declaration)
  if (!identical(computed, hash)) {
    ledgr_schedule_abort(
      "Stored strategy schedule does not match its recorded hash.",
      "ledgr_schedule_identity_mismatch"
    )
  }
  declaration
}

ledgr_strategy_schedule_from_record <- function(json, hash, config_json) {
  schedule <- ledgr_strategy_schedule_from_json(json, hash)
  stored_config <- tryCatch(
    if (is.list(config_json)) config_json else if (ledgr_binding_text(config_json)) ledgr_json_read_config(config_json) else NULL,
    error = function(e) {
      ledgr_schedule_abort(
        "Stored run configuration could not be parsed while verifying its strategy schedule.",
        "ledgr_schedule_identity_mismatch",
        parent = e
      )
    }
  )
  if (!is.list(stored_config)) {
    ledgr_schedule_abort("Stored run configuration is not an object.", "ledgr_schedule_identity_mismatch")
  }
  config_schedule <- stored_config$strategy_schedule %||% NULL
  if (!is.null(config_schedule)) {
    config_schedule <- tryCatch(
      unclass(ledgr_schedule_validate(config_schedule)),
      error = function(e) {
        ledgr_schedule_abort(
          "Stored run configuration contains an invalid strategy schedule.",
          "ledgr_schedule_identity_mismatch",
          parent = e
        )
      }
    )
  }
  if (!identical(
    ledgr_strategy_schedule_hash(config_schedule),
    ledgr_strategy_schedule_hash(schedule)
  )) {
    ledgr_schedule_abort(
      "Stored strategy schedule disagrees with the run configuration.",
      "ledgr_schedule_identity_mismatch"
    )
  }
  schedule
}

ledgr_strategy_schedule_counts <- function(decision_pulse_count, scheduled_skip_count) {
  values <- list(
    decision_pulse_count = decision_pulse_count,
    scheduled_skip_count = scheduled_skip_count
  )
  valid <- vapply(values, function(value) {
    is.numeric(value) && length(value) == 1L && !is.na(value) &&
      is.finite(value) && value >= 0 && value == floor(value)
  }, logical(1))
  if (!all(valid)) {
    ledgr_schedule_abort(
      "Stored strategy schedule counts are missing or invalid.",
      "ledgr_schedule_identity_mismatch"
    )
  }
  lapply(values, as.integer)
}

ledgr_strategy_schedule_inner <- function(strategy) {
  if (!is.function(strategy)) return(strategy)
  if (is.null(attr(strategy, "ledgr_schedule", exact = TRUE)) &&
      !inherits(strategy, "ledgr_scheduled_strategy")) {
    return(strategy)
  }
  attr(strategy, "ledgr_schedule") <- NULL
  remaining_class <- setdiff(class(strategy), "ledgr_scheduled_strategy")
  if (identical(remaining_class, "function")) {
    attr(strategy, "class") <- NULL
  } else {
    class(strategy) <- remaining_class
  }
  strategy
}

ledgr_schedule_period_key <- function(dates, type_id) {
  if (type_id %in% c("week_start", "weekday")) {
    return((as.integer(dates) - 4L) %/% 7L)
  }
  if (type_id %in% c("month_start", "month_end", "month_day")) {
    return(format(dates, "%Y-%m"))
  }
  if (identical(type_id, "quarter_start")) {
    month <- as.integer(format(dates, "%m"))
    return(paste0(format(dates, "%Y"), "-Q", ((month - 1L) %/% 3L) + 1L))
  }
  if (identical(type_id, "year_start")) return(format(dates, "%Y"))
  ledgr_schedule_abort("The resolved schedule type is unsupported.")
}

ledgr_schedule_resolve_type <- function(declaration, strategy_params) {
  if (!identical(declaration$type_id, "param")) return(declaration$type_id)
  if (!is.list(strategy_params) || is.data.frame(strategy_params)) {
    ledgr_schedule_abort(
      "A parameterized schedule requires resolved strategy parameters.",
      "ledgr_schedule_param_unresolved"
    )
  }
  value <- unname(strategy_params[[declaration$args$name]])
  if (!is.character(value) || length(value) != 1L || is.na(value) ||
      !value %in% ledgr_schedule_fixed_types) {
    ledgr_schedule_abort(
      sprintf("Strategy parameter `%s` must resolve to one supported fixed schedule.", declaration$args$name),
      "ledgr_schedule_param_unresolved"
    )
  }
  value
}

ledgr_compile_strategy_schedule <- function(declaration,
                                            strategy_params,
                                            sessions,
                                            pulses_posix) {
  if (is.null(declaration)) {
    return(list(
      decision_due = NULL,
      decision_pulse_count = length(pulses_posix),
      scheduled_skip_count = 0L
    ))
  }
  declaration <- ledgr_schedule_validate(declaration)
  if (is.null(sessions)) {
    ledgr_schedule_abort(
      "A strategy schedule requires a declared venue-session axis.",
      "ledgr_schedule_sessions_required"
    )
  }
  required <- c("session_date", "status", "session_close")
  if (!is.data.frame(sessions) || !all(required %in% names(sessions))) {
    ledgr_schedule_abort("The venue-session axis is malformed.", "ledgr_schedule_axis_invalid")
  }
  if (!inherits(sessions$session_date, "Date") || inherits(sessions$session_date, "POSIXt") ||
      !is.character(sessions$status) || !inherits(sessions$session_close, "POSIXt") ||
      anyNA(sessions$session_date) || anyNA(sessions$status)) {
    ledgr_schedule_abort("The venue-session axis is malformed.", "ledgr_schedule_axis_invalid")
  }
  if (anyDuplicated(sessions$session_date)) {
    ledgr_schedule_abort("The venue-session axis contains duplicate session dates.", "ledgr_schedule_axis_invalid")
  }
  open <- sessions[sessions$status == "open", required, drop = FALSE]
  open$session_date <- as.Date(open$session_date)
  open$session_close <- as.POSIXct(open$session_close, tz = "UTC")
  if (nrow(open) < 1L || anyNA(open) || anyDuplicated(open$session_date) ||
      anyDuplicated(as.numeric(open$session_close))) {
    ledgr_schedule_abort("The open-session axis must be unique and complete.", "ledgr_schedule_axis_invalid")
  }
  open <- open[order(open$session_close, method = "radix"), , drop = FALSE]
  if (is.unsorted(open$session_date, strictly = TRUE)) {
    ledgr_schedule_abort("Session dates and closes must have the same strict order.", "ledgr_schedule_axis_invalid")
  }
  if (!inherits(pulses_posix, "POSIXt")) {
    ledgr_schedule_abort("Executable pulses must be timestamps.", "ledgr_schedule_axis_invalid")
  }
  pulses <- as.POSIXct(pulses_posix, tz = "UTC")
  if (anyDuplicated(as.numeric(pulses))) {
    ledgr_schedule_abort("Schedules currently support one pulse per session.", "ledgr_schedule_intraday_unsupported")
  }
  if (anyNA(pulses) || is.unsorted(pulses, strictly = TRUE)) {
    ledgr_schedule_abort("Executable pulses must be unique and increasing.", "ledgr_schedule_axis_invalid")
  }
  pulse_num <- as.numeric(pulses)
  close_num <- as.numeric(open$session_close)
  pulse_index <- match(pulse_num, close_num)
  # Classify multiple distinct timestamps that fall before the same session
  # close as intraday before enforcing today's exact-close pulse contract.
  pulse_session <- findInterval(pulse_num, close_num)
  pulse_session[is.na(pulse_index)] <- pulse_session[is.na(pulse_index)] + 1L
  pulse_session_valid <- pulse_session >= 1L & pulse_session <= length(close_num)
  if (anyDuplicated(pulse_session[pulse_session_valid])) {
    ledgr_schedule_abort("Schedules currently support one pulse per session.", "ledgr_schedule_intraday_unsupported")
  }
  if (anyNA(pulse_index)) {
    ledgr_schedule_abort("Every executable pulse must match one open session close.", "ledgr_schedule_axis_invalid")
  }

  type_id <- ledgr_schedule_resolve_type(declaration, strategy_params)
  due_parent <- rep(FALSE, nrow(open))
  if (identical(type_id, "dates")) {
    requested <- as.Date(declaration$args$dates)
    if (any(requested < min(open$session_date)) || any(requested > max(open$session_date))) {
      ledgr_schedule_abort(
        "Every scheduled date must fall within the closed parent session range.",
        "ledgr_schedule_date_out_of_range"
      )
    }
    requested_num <- as.numeric(requested)
    open_num <- as.numeric(open$session_date)
    snapped <- findInterval(requested_num, open_num)
    exact <- snapped > 0L & open_num[pmax.int(snapped, 1L)] == requested_num
    snapped[!exact] <- snapped[!exact] + 1L
    due_parent[unique(snapped)] <- TRUE
  } else if (type_id %in% c("weekday", "month_day")) {
    period <- ledgr_schedule_period_key(open$session_date, type_id)
    open_num <- as.numeric(open$session_date)
    anchor_num <- if (identical(type_id, "weekday")) {
      period * 7L + 4L + match(
        declaration$args$day,
        ledgr_schedule_weekday_tokens
      ) - 1L
    } else {
      as.numeric(suppressWarnings(as.Date(
        paste0(period, "-", sprintf("%02d", declaration$args$day)),
        format = "%Y-%m-%d"
      )))
    }
    eligible <- !is.na(anchor_num) & open_num >= anchor_num
    prior_eligible_same_period <- rep(FALSE, length(eligible))
    if (length(eligible) > 1L) {
      current <- seq.int(2L, length(eligible))
      previous <- current - 1L
      prior_eligible_same_period[current] <- eligible[previous] &
        period[previous] == period[current]
    }
    due_parent <- eligible & !prior_eligible_same_period
    if (!is.na(anchor_num[[1L]]) && anchor_num[[1L]] < open_num[[1L]]) {
      due_parent[period == period[[1L]]] <- FALSE
    }
  } else {
    period <- ledgr_schedule_period_key(open$session_date, type_id)
    if (length(period) > 1L) {
      if (type_id %in% c(
        "month_start", "week_start", "quarter_start", "year_start"
      )) {
        due_parent[-1L] <- period[-1L] != period[-length(period)]
      } else if (identical(type_id, "month_end")) {
        due_parent[-length(period)] <- period[-length(period)] != period[-1L]
      } else {
        ledgr_schedule_abort("The resolved schedule type is unsupported.")
      }
    }
  }
  decision_due <- unname(due_parent[pulse_index])
  list(
    decision_due = decision_due,
    decision_pulse_count = as.integer(sum(decision_due)),
    scheduled_skip_count = as.integer(length(decision_due) - sum(decision_due)),
    resolved_schedule = unclass(ledgr_schedule_rule(
      type_id,
      if (type_id %in% c("dates", ledgr_schedule_argument_types)) {
        declaration$args
      } else {
        list()
      }
    ))
  )
}
