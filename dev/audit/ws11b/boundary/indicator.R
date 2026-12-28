args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(3L, 4L))
scratch <- normalizePath(args[1], mustWork = TRUE)
output <- args[2]
.libPaths(c("E:/ledgr-tmp/ws11b/lib", args[3]))
Sys.setenv(TMPDIR = file.path(scratch, "tmp"))
library(ledgr)

main <- function() {
  topics <- c("ledgr_indicator", "ledgr_ind_ttr", "ledgr_facts",
              "ledgr_pulse_snapshot", "ledgr_run_preparation", "ledgr_run_info")
  stopifnot(all(vapply(topics, function(topic) {
    length(help(topic, package = "ledgr")) == 1L
  }, logical(1))))
  message("Installed help found for ", paste(topics, collapse = ", "))
  message("ledgr ", packageVersion("ledgr"), "; TTR ", packageVersion("TTR"))

  dates <- as.Date("2024-01-08") + 0:9
  stamps <- ledgr_utc(paste(dates, "21:00:00"))
  closes <- c(100, 103, 101, 105, 107, 108, 104, 106, 109, 110)
  calendar <- data.frame(session_date = dates, status = "open",
                         session_open = "14:30:00", session_close = "21:00:00",
                         knowledge_time = ledgr_utc("2024-01-01"))
  facts <- ledgr_facts(ledgr_facts_sessions(calendar, venue_id = "DEMO"))
  bars <- data.frame(ts_utc = stamps, instrument_id = "AAA", open = closes,
                     high = closes + 1, low = closes - 1, close = closes, volume = 1000)
  db <- tempfile("indicator-", tmpdir = scratch, fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(bars[-5, ], db_path = db,
                                    snapshot_id = "boundary", facts = facts)
  on.exit(ledgr_snapshot_close(snapshot))

  adapter <- ledgr_ind_ttr("SMA", input = "close", n = 3L)
  external <- ledgr_indicator(
    id = ledgr_feature_id(adapter),
    fn = function(window, params) tail(TTR::SMA(window$close, n = params$n), 1L) + params$offset,
    series_fn = function(bars, params) TTR::SMA(bars$close, n = params$n) + params$offset,
    requires_bars = 3L, history_class = "history_dependent", required_fields = "close",
    params = list(n = 3L, ttr_version = as.character(packageVersion("TTR")),
                  offset = as.integer(identical(args[4], "gut")))
  )
  experiments <- lapply(list(adapter = adapter, external = external), function(indicator) {
    ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
                     features = list(indicator), opening = ledgr_opening(cash = 10000),
                     cost_model = ledgr_cost_zero(),
                     history_policy = ledgr_history_policy(price_carry = NULL))
  })
  run_one <- function(experiment, run_id) {
    bt <- ledgr_run(experiment, run_id = run_id)
    on.exit(close(bt))
    prep <- ledgr_run_preparation(snapshot, bt$run_id)
    info <- ledgr_run_info(snapshot, bt$run_id)
    list(kind = prep$kind, attested = prep$provider_attested, version = prep$provider_version,
         status = info$status, feature_set_hash = info$feature_set_hash)
  }
  preparation <- Map(run_one, experiments, names(experiments))
  pulse_value <- function(experiment, day) {
    pulse <- ledgr_pulse_snapshot(experiment, ts_utc = day)
    on.exit(close(pulse))
    ledgr_pulse_features(pulse)$feature_value
  }
  values <- lapply(experiments, function(experiment) {
    vapply(seq_along(dates), function(i) pulse_value(experiment, dates[i]), numeric(1))
  })

  comparison <- data.frame(date = dates, observation = seq_along(dates) != 5L,
                           adapter = values$adapter, external = values$external)
  comparison$equal <- (is.na(comparison$adapter) & is.na(comparison$external)) |
    (!is.na(comparison$adapter) & !is.na(comparison$external) &
       comparison$adapter == comparison$external)
  for (name in names(preparation)) {
    fields <- preparation[[name]]
    for (field in setdiff(names(fields), "feature_set_hash")) {
      comparison[[paste(name, field, sep = "_")]] <- fields[[field]]
    }
  }
  comparison$same_feature_set_hash <- identical(preparation$adapter$feature_set_hash,
                                                preparation$external$feature_set_hash)
  write.csv(comparison, output, row.names = FALSE, na = "NA")
}

main()
