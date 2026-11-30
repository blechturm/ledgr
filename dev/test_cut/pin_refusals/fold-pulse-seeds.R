# Refusal cases of tests/testthat/test-fold-pulse-seeds.R, recorded on the pin
# by capture.R: a seeded run's configuration with its pulse-seed rule changed
# to 1 or set to NULL, checked by the configuration validator.

# The configuration of a seeded (seed 5) holding run on the 14-bar witness
# snapshot (A, B, C from 2021-01-04, the helper's wave rule), built once.
seeded_config <- local({
  config <- NULL
  function() {
    if (is.null(config)) {
      dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * (0:13)
      px <- c(A = 30, B = 45, C = 12)
      bars <- do.call(rbind, lapply(names(px), function(i) {
        close <- px[[i]] * (1 + 0.05 * sin(1:14 + match(i, names(px))))
        open <- px[[i]] * (1 + 0.05 * cos(1:14 + match(i, names(px))))
        data.frame(instrument_id = i, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
                   low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
      }))
      path <- tempfile("lw_witness-", fileext = ".duckdb")
      ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "lw_witness"))
      snapshot <- ledgr::ledgr_snapshot_open(path, "lw_witness")
      on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
      experiment <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
        opening = ledgr::ledgr_opening(cash = 5000), cost_model = ledgr::ledgr_cost_zero())
      bt <- ledgr::ledgr_run(experiment, run_id = "lw-surface-seeded", seed = 5L)
      config <<- bt$config
      close(bt)
    }
    config
  }
})

rule_case <- function(rule) {
  force(rule)
  function() {
    changed <- seeded_config()
    changed$engine["pulse_seed_rule"] <- list(rule)
    ledgr:::validate_ledgr_config(changed)
  }
}

cases <- list(seed_rule_1 = rule_case(1L), seed_rule_null = rule_case(NULL))
