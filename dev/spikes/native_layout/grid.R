# Follow the fixture at tests/testthat/test-event-staging-and-parallel-sweeps.R:358-373.
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../../../tests/testthat/helper-data.R"))
probe <- function() {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- availability_snapshot(db_path = path, prices = list(AAA = c(10, 10, 12, 12), BBB = c(50, 50, 50, NA)),
    families = list(availability_terminal("BBB", day = 3L, label = "delisted")),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$mode == "fail" && ctx$ts_utc >= "2020-01-03") stop("first candidate fails")
    targets <- ctx$hold()
    targets[["AAA"]] <- if (params$mode == "fail") 5 else 1
    if (params$mode == "stop" && ctx$ts_utc == "2020-01-01T16:00:00Z") targets[["BBB"]] <- 1
    targets
  }, schedule = ledgr::ledgr_schedule_dates(as.Date("2020-01-01") + 0:2),
  opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  grid <- ledgr::ledgr_grid_named(fail = list(strategy = list(mode = "fail")),
    stop = list(strategy = list(mode = "stop")), plain = list(strategy = list(mode = "plain")))
  sw <- ledgr_sweep(exp, grid, seed = 5L)
  for (k in c("all", "rev", "sub")) {
    x <- switch(k, all = sw, rev = sw[3:1, ], sub = sw[c(3, 2), ])
    tryCatch({
      id <- ledgr_sweep_save(x, snapshot, sweep_id = k)
      y <- ledgr_sweep_open(snapshot, id)
      cat(k, "source", x$candidate_row, "opened", y$candidate_row, y$status,
          "feature map", attr(x, "candidate_features")$candidate_label, "->",
          attr(y, "candidate_features")$candidate_label, "\n")
    }, error = function(e) cat(k, class(e)[1], conditionMessage(e), "\n"))
  }
  mapped <- ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = ledgr_feature_map(avg = ledgr_ind_sma(ledgr_param("n"))),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  x <- ledgr_sweep(mapped, ledgr_grid_cross(features = ledgr_feature_grid(n = 1:3)), seed = 12L)
  for (k in c("features", "reversed", "subset")) {
    v <- switch(k, features = x, reversed = x[3:1, ], subset = x[c(3, 2), ])
    tryCatch({
      id <- ledgr_sweep_save(v, snapshot, sweep_id = k)
      y <- ledgr_sweep_open(snapshot, id)
      cat(k, "source", v$candidate_row, "opened", y$candidate_row, y$status, "\n")
    }, error = function(e) cat(k, class(e)[1], conditionMessage(e), "\n"))
  }
  ledgr_snapshot_close(snapshot)
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path, copy))
  con <- DBI::dbConnect(duckdb::duckdb(), copy)
  ids <- DBI::dbGetQuery(con, "select sweep_id from sweeps order by 1")$sweep_id
  print(DBI::dbGetQuery(con, "select sweep_id, contains(candidate_features_json, 'mode') as has_input,
    contains(candidate_features_json, 'fail') as has_failed_label from sweeps order by 1"))
  DBI::dbExecute(con, "UPDATE sweeps SET grid_json = '[]'")
  DBI::dbDisconnect(con, shutdown = TRUE)
  h <- ledgr_snapshot_open(copy, verify = TRUE)
  on.exit(ledgr_snapshot_close(h))
  for (k in ids) tryCatch({
    y <- ledgr_sweep_open(h, k)
    cat(k, "emptied", y$candidate_row, y$status, "\n")
  }, error = function(e) cat(k, class(e)[1], conditionMessage(e), "\n"))
}
probe()
