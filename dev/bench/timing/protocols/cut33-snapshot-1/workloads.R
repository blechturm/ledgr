cut33_momentum <- function(ctx, params) {
  weights <- ctx |>
    ledgr::ledgr_signal_return(lookback = 252L) |>
    ledgr::ledgr_select_top_n(params$n) |>
    ledgr::ledgr_weight_equal()
  ledgr::ledgr_target_rebalance(ctx, weights, equity_fraction = 0.95)
}

cut33_snapshot <- function(args, work_dir) {
  ns <- asNamespace("ledgr")
  schema <- get("ledgr_experiment_store_schema_version", envir = ns)
  inputs <- utils::read.csv(Sys.getenv("CUT33_INPUTS"), stringsAsFactors = FALSE)
  input <- inputs[inputs$schema == schema & inputs$fixture == args$fixture, , drop = FALSE]
  if (nrow(input) != 1L || !file.exists(input$path) ||
      !grepl("^[a-zA-Z0-9_-]+$", input$source)) stop("Cut 33 input not registered")
  path <- input$path
  if (identical(args$cycle, "run")) {
    path <- file.path(work_dir, "working.duckdb")
    if (!file.copy(input$path, path)) stop("Cut 33 working store not copied")
  }
  options(ledgr.debug = FALSE)
  clock <- function() as.numeric(Sys.time())
  obs <- new.env(parent = emptyenv())
  obs$requested <- args$threads
  obs$threads <- obs$peak <- NULL
  assign(".cut33_observation", obs, envir = .GlobalEnv)
  on.exit(rm(".cut33_observation", envir = .GlobalEnv), add = TRUE)
  suppressMessages(trace("ledgr_open_duckdb_with_retry", where = ns, print = FALSE,
    exit = quote({
      obs <- get(".cut33_observation", envir = .GlobalEnv)
      conn <- returnValue()$con
      if (!identical(obs$requested, "default")) {
        stopifnot(obs$requested %in% c("1", "4"))
        DBI::dbExecute(conn, paste0("SET threads = ", obs$requested))
      }
      obs$threads <- DBI::dbGetQuery(conn, "SELECT current_setting('threads') n")$n[[1L]]
    })))
  suppressMessages(trace("ledgr_run_store_close", where = ns, print = FALSE,
    tracer = quote({
      obs <- get(".cut33_observation", envir = .GlobalEnv)
      obs$peak <- unname(ps::ps_memory_info()[["peak_wset"]])
    })))
  clear_traces <- function() {
    suppressMessages(untrace("ledgr_open_duckdb_with_retry", where = ns))
    suppressMessages(untrace("ledgr_run_store_close", where = ns))
  }
  snapshot <- NULL
  tryCatch({
    t0 <- clock()
    snapshot <- ledgr::ledgr_snapshot_open(path, input$id, verify = TRUE)
    cold <- clock() - t0
  }, error = function(e) stop("Cut 33 forced-open slot failed"), finally = clear_traces())
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  if (length(obs$peak) != 1L || !is.finite(obs$peak) || obs$peak <= 0 ||
      length(obs$threads) != 1L ||
      (!identical(args$threads, "default") && obs$threads != as.integer(args$threads))) {
    stop("Cut 33 did not observe the selected connection and peak")
  }
  if (!identical(get("ledgr_snapshot_stored_hash", envir = ns)(snapshot), input$root)) {
    stop("Cut 33 snapshot identity does not match the declared input")
  }
  seconds <- c(cold = cold)
  if (!is.null(args$cycle)) {
    real <- identical(args$fixture, "sharadar")
    exp <- ledgr::ledgr_experiment(
      snapshot, cut33_momentum, features = list(ledgr::ledgr_ind_returns(252L)),
      opening = ledgr::ledgr_opening(1e6, date = if (real) as.Date("2024-01-02") else NULL),
      schedule = if (real) ledgr::ledgr_schedule_month_start() else NULL,
      universe = if (real) ledgr::ledgr_universe_members(input$universe) else NULL,
      valuation_policy = if (real) ledgr::ledgr_valuation_stale(5L) else NULL,
      cost_model = ledgr::ledgr_cost_zero()
    )
    t0 <- clock()
    if (identical(args$cycle, "run")) {
      invisible(ledgr::ledgr_run(exp, params = list(n = 10L), seed = 420L))
    } else {
      invisible(ledgr::ledgr_sweep(exp, data.frame(n = c(8L, 10L, 12L)),
                                   workers = 1L, stop_on_error = TRUE, seed = 420L))
    }
    seconds[[args$cycle]] <- clock() - t0
    obs$peak <- unname(ps::ps_memory_info()[["peak_wset"]])
  }
  opt <- function(name) sub(paste0("^--", name, "="), "",
    grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE))
  dir <- Sys.getenv("CUT33_OBSERVATIONS")
  if (!dir.exists(dir)) stop("Cut 33 sidecar folder not set")
  slot <- opt("slot")
  out <- file.path(dir, paste0(slot, ".csv"))
  if (file.exists(out)) stop("Cut 33 sidecar already exists")
  utils::write.csv(data.frame(slot = slot, cell = opt("cell"), arm = opt("arm"),
                              threads = obs$threads, peak_bytes = obs$peak),
                   out, row.names = FALSE)
  list(seconds = seconds, work = paste(args$fixture, input$source, sep = ":"))
}
