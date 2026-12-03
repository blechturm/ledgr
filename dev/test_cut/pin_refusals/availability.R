# Module inputs whose domain refusals are not in the gate records.
target_view <- function() list(member = c(MEMBER = TRUE, FORMER = FALSE, HALTED = TRUE),
  target_restricted = c(MEMBER = FALSE, FORMER = FALSE, HALTED = TRUE))
target_current <- function() c(MEMBER = 0, FORMER = 10, HALTED = 4)
valuation_state <- function() {
  pulses <- as.POSIXct(paste(as.Date("2020-01-01") + 0:5, "16:00:00"), tz = "UTC")
  state <- ledgr:::ledgr_availability_valuation_state(list(close = rbind(
    AAA = c(NA, 100, NA, NA, 104, NA), BBB = rep(NA_real_, 6L),
    CCC = c(50, rep(NA_real_, 5L)), DDD = c(NA, NA, 30, NA, NA, 35))),
    c("AAA", "BBB", "CCC", "DDD"), pulses, 2L)
  state$advance(4L, "AAA")
  state
}
cases <- list(
  nonmember_increase = function() ledgr:::ledgr_availability_validate_strategy_targets(
    c(MEMBER = 2, FORMER = 11, HALTED = 0), target_current(), target_view()),
  restricted_target = function() ledgr:::ledgr_availability_validate_strategy_targets(
    c(MEMBER = 2, FORMER = 5, HALTED = 2), target_current(), target_view()),
  post_risk_increase = function() ledgr:::ledgr_availability_validate_post_risk(c(A = 3), c(A = 2)),
  short_increase = function() ledgr:::ledgr_availability_validate_short_exposure(c(A = -3), c(A = -2)),
  short_from_flat = function() ledgr:::ledgr_availability_validate_short_exposure(c(A = -1e-9), c(A = 0)),
  valuation_out_of_order = function() valuation_state()$advance(3L, "AAA"),
  valuation_duplicate_axis = function() valuation_state()$advance(4L, c("AAA", "AAA")),
  valuation_unknown_axis = function() valuation_state()$advance(4L, "UNKNOWN")
)
# Complete membership sets: each invalid persisted field refuses before bypass.
availability_v201_at <- function(day) as.POSIXct("2021-01-03", tz = "UTC") + day * 86400
availability_v201_na_time <- function(n = 1L) as.POSIXct(rep(NA_real_, n), origin = "1970-01-01", tz = "UTC")
availability_validator_set_fixture <- function() {
  header <- data.frame(
    universe_id = "U",
    set_id = "S1",
    effective_from = availability_v201_at(1L),
    knowledge_time = availability_v201_at(0L),
    complete = TRUE,
    provenance_json = '{"source":"vendor"}',
    stringsAsFactors = FALSE
  )
  rows <- data.frame(
    fact_id = c("set-a", "set-b"),
    instrument_id = c("AAA", "BBB"),
    universe_id = "U",
    set_id = "S1",
    effective_from = availability_v201_at(c(1L, 1L)),
    effective_to = availability_v201_na_time(2L),
    knowledge_time = availability_v201_at(c(0L, 0L)),
    member = TRUE,
    provenance_json = '{"source":"vendor"}',
    stringsAsFactors = FALSE
  )
  list(rows = rows, headers = header)
}

  mutations <- list(
    member = function(x) {
      x$rows$member[[1L]] <- FALSE
      x
    },
    missing_header = function(x) {
      x$headers <- x$headers[0, ]
      x
    },
    header_complete = function(x) {
      x$headers$complete[[1L]] <- NA
      x
    },
    duplicate_header = function(x) {
      x$headers <- rbind(x$headers, x$headers)
      x
    },
    scope = function(x) {
      x$rows$universe_id[[1L]] <- "OTHER"
      x
    },
    set_identity = function(x) {
      x$rows$set_id[[1L]] <- ""
      x
    },
    effective_from = function(x) {
      x$rows$effective_from[[1L]] <- availability_v201_at(2L)
      x
    },
    effective_to = function(x) {
      x$rows$effective_to[[1L]] <- availability_v201_at(3L)
      x
    },
    knowledge_time = function(x) {
      x$rows$knowledge_time[[1L]] <- availability_v201_at(2L)
      x
    },
    provenance = function(x) {
      x$rows$provenance_json[[1L]] <- '{"source":"other"}'
      x
    },
    duplicate = function(x) {
      x$rows$instrument_id[[2L]] <- x$rows$instrument_id[[1L]]
      x
    },
    combined = function(x) {
      x$rows$member[[1L]] <- FALSE
      x$rows$effective_to[[1L]] <- availability_v201_at(3L)
      x
    }
  )

for (name in names(mutations)) cases[[paste0("set_", name)]] <- local({
  mutation <- mutations[[name]]
  function() {
    changed <- mutation(availability_validator_set_fixture())
    ledgr:::ledgr_snapshot_membership_sweep_rows(changed$rows, changed$headers)
  }
})
cases$set_scope_boundary <- function() {
  fixture <- availability_validator_set_fixture()
  fixture$headers$universe_id <- "U\rS"; fixture$headers$set_id <- "T"
  fixture$rows <- fixture$rows[1L, , drop = FALSE]
  fixture$rows$universe_id <- "U"; fixture$rows$set_id <- "S\rT"
  ledgr:::ledgr_snapshot_membership_sweep_rows(fixture$rows, fixture$headers)
}

# Terminal evidence inputs: invalid bounds, damaged prefixes and set sealing.
availability_runtime_fixture <- function(days = 5L,
                                         bar_days = seq_len(days),
                                         membership = NULL,
                                         status = NULL,
                                         lifetime = NULL,
                                         session_open = "09:30:00",
                                         session_close = "16:00:00") {
  dates <- as.Date("2020-01-01") + seq_len(days) - 1L
  session_family <- ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = session_open,
      session_close = session_close,
      knowledge_time = as.POSIXct(dates, tz = "UTC") - 1,
      stringsAsFactors = FALSE
    ),
    venue_id = "XNYS"
  )
  families <- list(session_family)
  if (!is.null(membership)) families <- c(families, list(membership))
  if (!is.null(status)) families <- c(families, list(status))
  if (!is.null(lifetime)) families <- c(families, list(lifetime))
  facts <- do.call(ledgr_facts, families)
  ts <- as.POSIXct(paste(dates[bar_days], session_close), tz = "UTC")
  bars <- data.frame(
    ts_utc = ts,
    instrument_id = "AAA",
    open = 100 + bar_days,
    high = 101 + bar_days,
    low = 99 + bar_days,
    close = 100 + bar_days,
    volume = 1000,
    stringsAsFactors = FALSE
  )
  ledgr_snapshot_from_df(
    bars,
    instruments_df = data.frame(instrument_id = "AAA"),
    facts = facts, price_basis = "split_adjusted"
  )
}
availability_incomplete_experiment <- function(path, calls) {
  snapshot <- availability_runtime_fixture(days = 4L, bar_days = c(1L, 2L, 4L))
  source <- snapshot$db_path
  ledgr_snapshot_close(snapshot)
  file.copy(source, path, overwrite = TRUE)
  copied <- ledgr_snapshot_open(path, snapshot$snapshot_id)
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    target <- ctx$hold()
    target[["AAA"]] <- 1
    target
  }
  list(
    snapshot = copied,
    experiment = ledgr_experiment(opening = ledgr_opening(cash = 100000),
      copied,
      strategy,
      valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
      cost_model = ledgr_cost_zero()
    )
  )
}

cases$seal_set_invalid <- function() {

  dates <- as.Date("2024-01-02") + 0:1
  ids <- c("AAA", "BBB")
  bars <- expand.grid(
    instrument_id = ids,
    ts_utc = dates,
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  bars$open <- bars$high <- bars$low <- bars$close <- 100
  bars$volume <- 1000
  membership <- ledgr_facts_membership_snapshots(
    data.frame(
      instrument_id = ids,
      effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
      knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
      source = "vendor"
    ),
    universe_id = "U",
    complete = TRUE
  )
  session_dates <- as.Date("2024-01-01") + 0:3
  weekday <- as.POSIXlt(session_dates)$wday %in% 1:5
  sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = session_dates,
      status = ifelse(weekday, "open", "closed"),
      session_open = ifelse(weekday, "09:30:00", NA_character_),
      session_close = ifelse(weekday, "16:00:00", NA_character_),
      knowledge_time = as.POSIXct("2023-12-01", tz = "UTC")
    ),
    "XNYS",
    timezone = "America/New_York"
  )
  snapshot <- ledgr_snapshot_from_df(
    bars,
    instruments_df = data.frame(instrument_id = ids),
    facts = ledgr_facts(sessions, membership)
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  id <- snapshot$snapshot_id
  invisible(NULL)
  DBI::dbExecute(
    con,
    paste(
      "UPDATE snapshot_membership SET member = FALSE",
      "WHERE snapshot_id = ? AND instrument_id = 'AAA'"
    ),
    params = list(id)
  )
  ledgr:::ledgr_snapshot_validate_availability_for_seal(con, id)
}
cases$terminal_malformed <- function() {

  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(path), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  bt <- ledgr_run(fixture$experiment, run_id = "terminal-tamper")
  close(bt)

  opened <- ledgr:::ledgr_run_store_open(path)
  DBI::dbExecute(
    opened$con,
    "UPDATE run_completion SET achieved_end_utc = intended_end_utc WHERE run_id = ?",
    params = list("terminal-tamper")
  )
  ledgr:::ledgr_run_store_close(opened)
  ledgr_run_open(fixture$snapshot, "terminal-tamper")
}
cases$terminal_prefix <- function() {

  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(path), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  bt <- ledgr_run(fixture$experiment, run_id = "terminal-prefix-tamper")
  close(bt)
  calls_after_run <- calls$n

  opened <- ledgr:::ledgr_run_store_open(path)
  DBI::dbExecute(
    opened$con,
    paste(
      "DELETE FROM equity_curve WHERE run_id = ? AND ts_utc =",
      "(SELECT MIN(ts_utc) FROM equity_curve WHERE run_id = ?)"
    ),
    params = list("terminal-prefix-tamper", "terminal-prefix-tamper")
  )
  ledgr:::ledgr_run_store_close(opened)

  ledgr_run(fixture$experiment, run_id = "terminal-prefix-tamper")
}
cases$bounds_complete <- function() {

  pulses <- as.POSIXct(
    c("2020-01-01 16:00:00", "2020-01-02 16:00:00", "2020-01-03 16:00:00"),
    tz = "UTC"
  )
  calendar <- list(pulses_posix = pulses)
  completion <- data.frame(
    run_id = "terminal-bounds",
    intended_start_utc = pulses[[1L]],
    intended_end_utc = pulses[[3L]],
    achieved_start_utc = pulses[[1L]],
    achieved_end_utc = pulses[[2L]],
    intended_terminal_status = "INCOMPLETE",
    stop_reason = "valuation_horizon_exhausted",
    last_fully_valued_ts_utc = pulses[[2L]],
    last_executed_ts_utc = pulses[[1L]],
    complete_performance = FALSE,
    stringsAsFactors = FALSE
  )
  invisible(NULL)

  complete <- completion
  complete$complete_performance <- TRUE
  ledgr:::ledgr_run_completion_validate(complete, "terminal-bounds", calendar)
}
cases$bounds_calendar <- function() {

  pulses <- as.POSIXct(
    c("2020-01-01 16:00:00", "2020-01-02 16:00:00", "2020-01-03 16:00:00"),
    tz = "UTC"
  )
  calendar <- list(pulses_posix = pulses)
  completion <- data.frame(
    run_id = "terminal-bounds",
    intended_start_utc = pulses[[1L]],
    intended_end_utc = pulses[[3L]],
    achieved_start_utc = pulses[[1L]],
    achieved_end_utc = pulses[[2L]],
    intended_terminal_status = "INCOMPLETE",
    stop_reason = "valuation_horizon_exhausted",
    last_fully_valued_ts_utc = pulses[[2L]],
    last_executed_ts_utc = pulses[[1L]],
    complete_performance = FALSE,
    stringsAsFactors = FALSE
  )
  invisible(NULL)

  complete <- completion
  complete$complete_performance <- TRUE
  invisible(NULL)

  off_calendar <- completion
  off_calendar$intended_end_utc <- pulses[[3L]] + 3600
  ledgr:::ledgr_run_completion_validate(off_calendar, "terminal-bounds", calendar)
}
cases$bounds_reason <- function() {

  pulses <- as.POSIXct(
    c("2020-01-01 16:00:00", "2020-01-02 16:00:00", "2020-01-03 16:00:00"),
    tz = "UTC"
  )
  calendar <- list(pulses_posix = pulses)
  completion <- data.frame(
    run_id = "terminal-bounds",
    intended_start_utc = pulses[[1L]],
    intended_end_utc = pulses[[3L]],
    achieved_start_utc = pulses[[1L]],
    achieved_end_utc = pulses[[2L]],
    intended_terminal_status = "INCOMPLETE",
    stop_reason = "valuation_horizon_exhausted",
    last_fully_valued_ts_utc = pulses[[2L]],
    last_executed_ts_utc = pulses[[1L]],
    complete_performance = FALSE,
    stringsAsFactors = FALSE
  )
  invisible(NULL)

  complete <- completion
  complete$complete_performance <- TRUE
  invisible(NULL)

  off_calendar <- completion
  off_calendar$intended_end_utc <- pulses[[3L]] + 3600
  invisible(NULL)

  missing_reason <- completion
  missing_reason$stop_reason <- NA_character_
  ledgr:::ledgr_run_completion_validate(missing_reason, "terminal-bounds", calendar)
}

cases$fold_short_before_fill <- function() {
  dates <- as.Date("2020-01-01") + 0:2
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
  grid <- expand.grid(instrument_id = c("AAA", "BBB"), day = 1:3,
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  bars <- data.frame(instrument_id = grid$instrument_id,
    ts_utc = as.POSIXct(paste(dates[grid$day], "16:00:00"), tz = "UTC"),
    open = 100, high = 101, low = 99, close = 100, volume = 1000)
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr_facts(sessions), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(snapshot, function(ctx, params) c(AAA = -1, BBB = 5),
    opening = ledgr_opening(cash = 100000), valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero())
  ledgr_run(experiment, run_id = "active-short-rejected")
}

missing_state_row <- function() data.frame(fact_id = "missing-state", instrument_id = "AAA",
  effective_from = availability_v201_at(1L), effective_to = availability_v201_na_time())
cases$missing_membership_state <- function() {
  rows <- missing_state_row(); rows$universe_id <- "U"; rows$member <- NA
  ledgr:::ledgr_fact_validate_membership_conflicts(rows)
}
cases$missing_lifetime_state <- function() {
  rows <- missing_state_row(); rows$assertion <- NA_character_
  ledgr:::ledgr_fact_validate_lifetime_conflicts(rows)
}
cases$missing_trading_state <- function() {
  rows <- missing_state_row(); rows$source <- "venue"; rows$precedence <- 0L
  rows$status <- NA_character_; rows$supersedes_fact_id <- "prior-fact"
  ledgr:::ledgr_fact_validate_source_conflicts(rows)
}
cases$mixed_membership_conflict <- function() {
  fixture <- availability_validator_set_fixture()
  interval <- fixture$rows[1L, , drop = FALSE]
  interval$fact_id <- "interval-a"; interval$set_id <- NA_character_; interval$member <- FALSE
  interval$effective_from <- availability_v201_at(2L)
  swept <- ledgr:::ledgr_snapshot_membership_sweep_rows(rbind(fixture$rows, interval), fixture$headers)
  ledgr:::ledgr_fact_validate_membership_conflicts(swept)
}
