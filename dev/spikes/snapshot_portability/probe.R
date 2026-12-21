# Rscript --vanilla dev/spikes/snapshot_portability/probe.R
# Use an installed ledgr and callr. All writes are to synthetic temporary files.
library(ledgr)
cat(R.version.string, "ledgr", as.character(packageVersion("ledgr")),
    "DuckDB", as.character(packageVersion("duckdb")), "\n")

build <- function(path, px, separate = NULL, sessions = FALSE) {
  facts <- NULL
  if (sessions) {
    calendar <- ledgr_facts_sessions(data.frame(
      session_date = as.Date("2025-01-06") + 0:2, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = ledgr_utc("2024-12-01")
    ), "DEMO", timezone = "UTC")
    facts <- ledgr_facts(calendar)
  }
  bars <- data.frame(
    instrument_id = "AAA", open = px, high = px, low = px, close = px,
    volume = 1000, ts_utc = as.POSIXct("2025-01-06 16:00:00", tz = "UTC") + 0:2 * 86400
  )
  s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "study",
                              price_basis = "split_adjusted", facts = facts)
  on.exit(ledgr_snapshot_close(s))
  root <- ledgr_snapshot_info(s)$snapshot_hash
  stopifnot(is.character(root), length(root) == 1L, nzchar(root))
  if (is.null(separate) && !sessions) return(root)
  exp <- ledgr_experiment(s, function(ctx, params) c(AAA = 1),
                          opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "original")
  cfg <- tryCatch(bt$config, finally = close(bt))
  stopifnot(identical(cfg$data$snapshot_hash, root))
  if (sessions) return(root)
  # Internal split setup from test-result-reads-and-explanations.R:205-223.
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  ledgr_snapshot_close(s)
  on.exit(NULL)
  cfg$db_path <- separate
  invisible(ledgr:::ledgr_run_config(cfg, run_id = "separate", history_substrate = substrate))
  list(root = root, config = cfg)
}

inspect <- function(path, expected) {
  library(ledgr)
  s <- ledgr_snapshot_open(path, "study", verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  stopifnot(identical(ledgr_snapshot_info(s)$snapshot_hash, expected),
            "original" %in% ledgr_run_list(s)$run_id)
  bt <- ledgr_run_open(s, "original")
  on.exit(close(bt), add = TRUE, after = FALSE)
  observe <- function(x) tryCatch(paste(x, collapse = ","), error = function(e) class(e)[1])
  c(verified_listed_opened = TRUE,
    completion = observe(ledgr_run_completion(bt)$completion_status),
    equity = observe(ledgr_results(bt, "equity")$equity),
    fills = observe(ledgr_results(bt, "fills")$price),
    explanation_rows = observe(nrow(ledgr_run_explain(bt, "AAA"))))
}

rebuild <- function(path, id = "separate", warm_source = NULL) {
  library(ledgr)
  if (!is.null(warm_source)) {
    s <- ledgr_snapshot_open(warm_source, "study", verify = TRUE)
    ledgr_snapshot_close(s)
    # Simulate out-of-band damage without updating the sealed header.
    damage <- function() {
      con <- ledgr_db_init(warm_source)
      on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
      DBI::dbExecute(con, paste(
        "UPDATE snapshot_bars SET open = 42, high = 42, low = 42, close = 42",
        "WHERE ts_utc = (SELECT MAX(ts_utc) FROM snapshot_bars)"
      ))
    }
    stopifnot(damage() == 1)
  }
  equity <- function() {
    con <- ledgr_db_init(path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    DBI::dbGetQuery(con, "SELECT equity FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
                    params = list(id))$equity
  }
  recover <- function() {
    con <- ledgr_db_init(path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    tryCatch(ledgr_state_reconstruct(id, con)$equity_curve$equity,
             error = function(e) class(e)[1])
  }
  list(before = equity(), returned = recover(), reconnected = equity())
}

probe <- function() {
  dir <- tempfile("portability-")
  stopifnot(dir.create(dir), dir.create(file.path(dir, "recipient")))
  source <- file.path(dir, "author.duckdb")
  copy <- file.path(dir, "recipient", "renamed.duckdb")
  split <- file.path(dir, "separate.duckdb")
  fixture <- build(source, c(10, 11, 12), split)
  root <- fixture$root
  show_case <- function(label, fun, ...) {
    cat(label, "\n")
    result <- callr::r(fun, args = list(...), user_profile = FALSE, system_profile = FALSE)
    for (field in names(result)) cat(" ", field, result[[field]], "\n")
  }
  show_case("Original", inspect, source, root)
  show_case("Valid split", rebuild, split)
  stopifnot(file.copy(source, copy))
  show_case("Copy with original present", inspect, copy, root)
  stopifnot(file.rename(source, file.path(dir, "retained.duckdb")))
  show_case("Copy without original", inspect, copy, root)
  show_case("Reconstruct copy without original", rebuild, copy, "original")
  show_case("Split without source", rebuild, split)
  show_case("Split reads without source", function(path, cfg) {
    library(ledgr)
    bt <- ledgr:::new_ledgr_backtest("separate", path, cfg)
    on.exit(close(bt))
    vapply(c("equity", "fills", "diagnostics"), function(what) {
      tryCatch(paste(nrow(ledgr_results(bt, what)), "rows"), error = function(e) class(e)[1])
    }, character(1))
  }, split, fixture$config)
  other <- build(source, c(40, 11, 42))
  stopifnot(!identical(root, other))
  show_case("Copy with same-ID different-root original", inspect, copy, root)
  show_case("Split with same-ID different-root source", rebuild, split)

  # Isolate the warm proof case from the substitution above.
  warm <- file.path(dir, "warm.duckdb")
  run <- file.path(dir, "warm-run.duckdb")
  invisible(build(warm, c(10, 11, 12), run))
  show_case("Split damaged after verification", rebuild, run, warm_source = warm)
  show_case("Same damage in a fresh process", rebuild, run)
}
probe()

# Change only the sealed session close in a disposable, closed file.
calendar_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  build(path, c(10, 11, 12), sessions = TRUE)
  read_time <- function(path) {
    library(ledgr)
    s <- ledgr_snapshot_open(path, "study", verify = FALSE)
    on.exit(ledgr_snapshot_close(s))
    bt <- ledgr_run_open(s, "original")
    on.exit(close(bt), add = TRUE, after = FALSE)
    tryCatch(format(ledgr_run_fills(bt)$recording_pulse_ts_utc, tz = "UTC"),
             error = function(e) class(e)[1])
  }
  cat("Session recording close before", callr::r(read_time, list(path)), "\n")
  damage <- function() {
    con <- ledgr_db_init(path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    DBI::dbExecute(con, paste(
      "UPDATE snapshot_sessions SET session_close = TIMESTAMP '2025-01-07 17:00:00'",
      "WHERE session_close = TIMESTAMP '2025-01-07 16:00:00'"
    ))
  }
  stopifnot(damage() == 1)
  cat("Session recording close after", callr::r(read_time, list(path)), "\n")
  cat("Forced verification", tryCatch({
    verified <- ledgr_snapshot_open(path, "study", verify = TRUE)
    ledgr_snapshot_close(verified)
    "ok"
  }, error = function(e) paste(class(e)[1], conditionMessage(e))), "\n")
}
calendar_case()

# Can a reader compare the registered hash by simply rehashing decoded JSON?
identity_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  build(path, c(10, 11, 12))
  s <- ledgr_snapshot_open(path, "study", verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  exp <- ledgr_experiment(s, function(ctx, params) c(AAA = 1),
                          opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  cases <- list(scalar = 1, pair = list(1, 2), mixed = list(1L, 2.1),
                single = list(1L), named = list(a = 1L), nested = list(a = list(1L, 2L)))
  for (id in names(cases)) {
    bt <- ledgr_run(exp, params = list(p = cases[[id]]), run_id = id)
    close(bt)
  }
  ledgr_snapshot_close(s)
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  rows <- DBI::dbGetQuery(con, "SELECT config_json, config_hash, run_id FROM runs ORDER BY run_id")
  for (i in seq_len(nrow(rows))) {
    cfg <- ledgr:::ledgr_json_read_config(rows$config_json[[i]])
    cat(rows$run_id[[i]], "rehash matches",
        identical(rows$config_hash[[i]], ledgr:::config_hash(cfg)), "\n")
  }
}
identity_case()
