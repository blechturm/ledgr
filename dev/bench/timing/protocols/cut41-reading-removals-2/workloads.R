cut36_momentum <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 252L)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  weights <- ledgr::ledgr_weight_equal(selected)
  target <- ledgr::ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.95,
    index_leavers = "keep", capital_base = "remaining_equity")
  list(targets = target)
}

cut36_feature_inputs <- function(args, work_dir) {
  if (!requireNamespace("ps", quietly = TRUE)) stop("Cut 36 requires the declared peak sampler")
  ns <- asNamespace("ledgr")
  schema <- get("ledgr_experiment_store_schema_version", envir = ns)
  inputs <- utils::read.csv(Sys.getenv("CUT36_INPUTS"), stringsAsFactors = FALSE)
  input <- inputs[inputs$schema == schema & inputs$fixture == args$fixture, , drop = FALSE]
  if (nrow(input) != 1L || !file.exists(input$path) ||
      !grepl("^[a-zA-Z0-9_-]+$", input$source)) stop("Cut 36 input not registered")
  real <- identical(args$fixture, "sharadar")
  window <- args$window
  if (!isTRUE(window %in% (if (real) c("long", "short") else "all")) ||
      !isTRUE(args$cycle %in% c("run", "sweep"))) stop("Cut 36 cell arguments not registered")
  # Cut 41's sixth cell: the full-history Sharadar run with no schedule.
  unscheduled <- !is.null(args$schedule)
  if (unscheduled && !(identical(args$schedule, "none") && real && identical(window, "long") &&
      identical(args$cycle, "run"))) stop("Cut 41 cell arguments not registered")
  path <- input$path
  if (identical(args$cycle, "run")) {
    path <- file.path(work_dir, "working.duckdb")
    if (!file.copy(input$path, path)) stop("Cut 36 working store not copied")
  }
  options(ledgr.debug = FALSE)
  clock <- function() as.numeric(Sys.time())
  snapshot <- ledgr::ledgr_snapshot_open(path, input$id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  if (!identical(get("ledgr_snapshot_stored_hash", envir = ns)(snapshot), input$root)) {
    stop("Cut 36 snapshot identity does not match the declared input")
  }
  exp <- ledgr::ledgr_experiment(
    snapshot, cut36_momentum, features = list(ledgr::ledgr_ind_returns(252L)),
    opening = ledgr::ledgr_opening(1e6, date = if (identical(window, "short")) as.Date("2024-01-02") else NULL),
    schedule = if (real && !unscheduled) ledgr::ledgr_schedule_month_start() else NULL,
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
  seconds <- stats::setNames(clock() - t0, args$cycle)
  peak <- unname(ps::ps_memory_info()[["peak_wset"]])
  opt <- function(name) sub(paste0("^--", name, "="), "",
    grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE))
  dir <- Sys.getenv("CUT36_OBSERVATIONS")
  if (!dir.exists(dir)) stop("Cut 36 sidecar folder not set")
  slot <- opt("slot")
  out <- file.path(dir, paste0(slot, ".csv"))
  if (file.exists(out)) stop("Cut 36 sidecar already exists")
  utils::write.csv(data.frame(slot = slot, cell = opt("cell"), arm = opt("arm"), peak_bytes = peak),
                   out, row.names = FALSE)
  list(seconds = seconds, work = paste(c(args$fixture, window, input$source, if (unscheduled) "unscheduled"), collapse = ":"))
}
