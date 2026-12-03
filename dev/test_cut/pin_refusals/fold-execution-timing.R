# Refusal cases of tests/testthat/test-fold-execution-timing.R, recorded on
# the pin by capture.R: a declared-session run's configuration with its
# execution timing version removed or set to 1, checked by the timing check.

# The configuration of the tested declared-session run (LTB-0619; the pin's
# s4_opening_sessions: A, B and C on ten 16:00 UTC bars from 2020-01-01 with
# ten declared open sessions, 6 A at 29 and 10,000 cash, A to 3 on day 4 and
# 9 B on day 7), built once.
sessions_config <- local({
  config <- NULL
  function() {
    if (is.null(config)) {
      days <- as.Date("2020-01-01") + 0:9
      at <- as.POSIXct(paste(days, "16:00:00"), tz = "UTC")
      closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
      bars <- do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
        open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
        stringsAsFactors = FALSE)))
      sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = "open", session_open = "09:30:00",
        session_close = "16:00:00", knowledge_time = as.POSIXct(days, tz = "UTC") - 1, stringsAsFactors = FALSE),
        venue_id = "XNYS")
      path <- tempfile("s4_opening_sessions-", fileext = ".duckdb")
      ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
        facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted", db_path = path,
        snapshot_id = "s4_opening_sessions"))
      snapshot <- ledgr::ledgr_snapshot_open(path, "s4_opening_sessions")
      on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
      plan <- list("2020-01-04T16:00:00Z" = c(A = 3), "2020-01-07T16:00:00Z" = c(B = 9))
      strategy <- function(ctx, params) {
        target <- ctx$hold()
        step <- plan[[ctx$ts_utc]]
        if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
        target
      }
      experiment <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
        opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 6), cost_basis = c(A = 29)))
      bt <- ledgr::ledgr_run(experiment, run_id = "s4-s4_opening_sessions", seed = 21L)
      config <<- bt$config
      close(bt)
    }
    config
  }
})

timing_case <- function(version) {
  force(version)
  function() {
    changed <- sessions_config()
    changed$availability["execution_timing_version"] <- list(version)
    ledgr:::ledgr_execution_timing_require_current(changed)
  }
}

cases <- list(timing_version_null = timing_case(NULL), timing_version_1 = timing_case(1L))
