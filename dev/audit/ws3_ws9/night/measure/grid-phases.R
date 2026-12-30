# Separate, profiled processes only. No timing verdict or namespace tracing.
# profile|startup LIB DEPS COMMIT INPUT.rds GRID.csv OUT WORKERS
# profile dispatches two one-worker profiles; startup one at the requested 2/4.
# check|faults LIB DEPS COMMIT INPUT.rds GRID.csv OUT WORKERS REFERENCE.rds
# A confirmation uses a NEW OUT directory; never automatically retry failures.
source("dev/audit/ws3_ws9/night/measure/grids.R")
phase_seams <- function() {
  data.frame(figure = c("exact fixed candidate cost", "exact context/strategy and pulse stages",
    "diagnostic initialization/materialization", "daemon launch apart from staging",
    "immutable input replication", "isolated dispatch and collection", "first/later actual worker jobs",
    "wire payload bytes/action column use", "effective engine threads and eight-worker margin"),
    obligation = c("5/22", "5/22", "5/22", "26", "26", "26", "26", "27", "24/25/29"),
    seam = c("ledgr_sweep_candidate_execution", "ledgr_fold_envelope: pulse_context,p1_value,p2_decide,p3_plan,p4_apply,p5_commit",
      "ledgr_fold_envelope: loop_expand,loop_publish; output_handler$diagnostics",
      "ledgr_parallel_worker_setup / ledgr_parallel_mirai_start", "ledgr_parallel_mirai_stage_history",
      "ledgr_sweep_eval_candidate_tasks_parallel", "ledgr_sweep_worker_eval_candidate_task",
      "ledgr_sweep_stage_history_tasks / mirai::mirai serialization; ledgr_history_worker_stage",
      "ledgr_open_duckdb_with_retry; private native observer"),
    reason = c("public sweep owns preparation; profiler samples are not exact boundary clocks",
      "local closures have no public entry; sampling cannot disjoint all nested costs",
      "buffer writes interleave pulse work; returned rows do not count all generated diagnostics",
      "public sweep starts/stops its own backend; no public ready boundary",
      "staging is internal; returned census reports R serialization, not transport time",
      "public sweep encompasses submission, worker execution and collection",
      "returned order is submission order; no PID or worker start/completion chronology",
      "public census measures staged objects; no wire counter or column-use observer",
      "no public handle exposes effective connection settings; sampler awaits private code"),
    remedy = c("opt-in entry/exit event around candidate preparation",
      "opt-in events at named closures and strategy call, mutually exclusive attribution",
      "opt-in counters and durations at diagnostic buffer and manifest boundaries",
      "opt-in parent launch/ready events", "opt-in staging begin/ack events",
      "opt-in submit/collect events excluding execution and staging",
      "opt-in worker PID/job/start/end events, synchronized with parent",
      "opt-in transport serializer byte counters plus native action read counters",
      "read-only effective-thread disclosure and qualified private observer"),
    price = "Unpriced implementation/qualification; return under Q7; no instrumentation built")
}
phase_profile <- function(path) {
  p <- utils::summaryRprof(path)
  if (!is.finite(p$sampling.time) || p$sampling.time <= 0 || !nrow(p$by.total)) stop("Empty profile")
  inclusive <- data.frame(function_name = rownames(p$by.total), p$by.total, row.names = NULL)
  # Inclusive function costs overlap. Keep the complete table; do not sum it,
  # fit a fixed-cost model, or call a profile share an available saving.
  patterns <- c(preparation = "ledgr_(precompute|history_substrate|history_compute)",
    candidate_start = "ledgr_sweep_candidate_execution", market_valuation = "p1_value",
    context = "pulse_context", strategy = "cut33_momentum", transitions = "p[2345]_(decide|plan|apply|commit)",
    diagnostics = "loop_(expand|publish|keep|layout)|diagnostic", results = "inline_summary|ledgr_sweep_(bind|success_row)",
    launch = "ledgr_parallel_(worker_setup|mirai_start)", replication = "ledgr_parallel_mirai_stage_history",
    dispatch_collection = "ledgr_sweep_eval_candidate_tasks_parallel")
  pieces <- lapply(names(patterns), function(name) {
    hits <- grepl(patterns[[name]], inclusive$function_name)
    data.frame(phase = rep(name, sum(hits)), inclusive[hits, , drop = FALSE], row.names = NULL)
  })
  list(all = inclusive, selected = do.call(rbind, pieces), sample_seconds = p$sampling.time,
    header = readLines(path, n = 1L), method = "Rprof inclusive samples, overlapping; not isolated elapsed clocks")
}
phase_normalization <- function(result, grid, input) {
  c(candidates = nrow(grid), pulses = nrow(grid) * length(input$axis), instruments = input$instruments,
    retained_returns = nrow(attr(result, "sweep_returns")), retained_trades = nrow(attr(result, "sweep_trades")),
    returned_diagnostics = sum(vapply(result$diagnostics, nrow, 0L)))
}
phase_run <- function(input, grid, workers, build, out, mode) {
  if (nrow(grid) > 100L) stop("Book large profiles separately")
  if (file.exists(out)) stop("Result already exists")
  raw <- paste0(out, ".Rprof")
  utils::Rprof(raw, interval = 0.01)
  on.exit(utils::Rprof(NULL), add = TRUE)
  prepared <- grid_prepare(input, grid)
  on.exit(ledgr::ledgr_snapshot_close(prepared$snapshot), add = TRUE)
  t <- grid_clock(); result <- grid_sweep(prepared, grid, workers); elapsed <- grid_clock() - t
  utils::Rprof(NULL)
  x <- grid_record(result, grid, input, workers, build, c(preparation = prepared$seconds, sweep = elapsed))
  x$mode <- mode; x$profile <- phase_profile(raw); x$seams <- phase_seams()
  x$normalization <- phase_normalization(result, grid, input)
  saveRDS(x, out)
  utils::write.csv(as.data.frame(as.list(x$normalization)), paste0(out, ".normalization.csv"), row.names = FALSE)
  utils::write.csv(x$profile$all, paste0(out, ".functions.csv"), row.names = FALSE)
  utils::write.csv(x$profile$selected, paste0(out, ".phases.csv"), row.names = FALSE)
  utils::write.csv(x$seams, paste0(out, ".seams.csv"), row.names = FALSE)
  # Actual public telemetry, labelled by submitted candidate, not worker chronology.
  utils::write.csv(as.data.frame(result)[c("candidate_row", "execution_seed", "t_engine", "t_results", "t_fills_extract")],
    paste0(out, ".candidate-telemetry.csv"), row.names = FALSE)
  grid_validate(x, input, grid, workers, build)
  invisible(x)
}
phase_check <- function(out, input, grid, workers, build, reference) {
  files <- list.files(out, pattern = "^profile[12][.]rds$|^startup1[.]rds$", full.names = TRUE)
  expected <- if (workers == 1L) c("profile1.rds", "profile2.rds") else "startup1.rds"
  measure_complete(data.frame(cell = "phase", repetition = seq_along(expected), file = expected), out)
  ref <- readRDS(reference)
  grid_validate(ref, input, grid, 1L, build)
  for (file in files) {
    x <- readRDS(file); grid_validate(x, input, grid, workers, build)
    launch <- utils::read.csv(paste0(file, ".launch.csv"))
    if (nrow(launch) != 1L || anyNA(launch) || launch$status != 0L ||
        !is.finite(launch$wall_seconds) || launch$wall_seconds < 0) stop("Invalid phase process exit")
    if (!identical(grid_projection(x$result), grid_projection(ref$result))) stop("Phase candidate parity differs")
    if (!is.finite(x$profile$sample_seconds) || x$profile$sample_seconds <= 0 || !nrow(x$profile$all)) stop("Empty profile")
    if (!identical(x$seams, phase_seams()) ||
        !identical(x$normalization, phase_normalization(x$result, grid, input))) stop("Invalid phase disclosure")
  }
  invisible(TRUE)
}
phase_main <- function(a) {
  if (length(a) < 8L) stop("See positional usage at top of grid-phases.R")
  mode <- a[1]; build <- grid_build(a[2], a[3], a[4]); input <- readRDS(a[5]); grid <- grid_read(a[6])
  workers <- as.integer(a[8])
  if (!workers %in% c(1L, 2L, 4L)) stop("Unsupported workers")
  if (mode %in% c("run-profile", "run-startup")) {
    if ((mode == "run-profile") != (workers == 1L)) stop("Mode/worker mismatch")
    return(phase_run(input, grid, workers, build, a[7], substring(mode, 5)))
  }
  if (mode == "check") return(phase_check(a[7], input, grid, workers, build, a[9]))
  if (mode == "faults") {
    phase_check(a[7], input, grid, workers, build, a[9])
    name <- if (workers == 1L) "profile1.rds" else "startup1.rds"
    for (fault in c("parity", "profile", "disclosure", "normalization", "exit")) {
      dest <- paste0(a[7], "-", fault); dir.create(dest, showWarnings = FALSE)
      files <- list.files(a[7], pattern = "[.]rds$", full.names = TRUE)
      if (!all(file.copy(files, dest))) stop("Fault destination exists")
      if (!all(file.copy(paste0(files, ".launch.csv"), dest))) stop("Fault destination exists")
      x <- readRDS(file.path(dest, name))
      if (fault == "parity") x$result$final_equity[1] <- x$result$final_equity[1] + 1
      if (fault == "profile") x$profile$sample_seconds <- 0
      if (fault == "disclosure") x$seams <- x$seams[-1, ]
      if (fault == "normalization") x$normalization[["returned_diagnostics"]] <- -1
      if (fault == "exit") {
        launch <- utils::read.csv(file.path(dest, paste0(name, ".launch.csv"))); launch$status <- 1L
        utils::write.csv(launch, file.path(dest, paste0(name, ".launch.csv")), row.names = FALSE)
      }
      saveRDS(x, file.path(dest, name))
      message <- tryCatch({ phase_check(dest, input, grid, workers, build, a[9]); "ACCEPTED" }, error = conditionMessage)
      writeLines(message, file.path(dest, "refusal.txt")); if (message == "ACCEPTED") stop("Accepted defect")
    }
    return(invisible(NULL))
  }
  if (!mode %in% c("profile", "startup") || (mode == "profile") != (workers == 1L)) stop("Mode/worker mismatch")
  out <- measure_scratch(a[7])
  for (i in seq_len(if (mode == "profile") 2L else 1L)) {
    result <- file.path(out, paste0(mode, i, ".rds"))
    launched <- measure_worker("dev/audit/ws3_ws9/night/measure/grid-phases.R",
      c(paste0("run-", mode), a[2:6], result, workers), a[2], a[4], "2.0.0",
      file.path(out, paste0("temp", i)), result)
    utils::write.csv(data.frame(observation = i, status = launched$status, wall_seconds = launched$wall_seconds),
      paste0(result, ".launch.csv"), row.names = FALSE)
    if (launched$status != 0L || is.null(launched$result)) stop("Profile failed; preserved, no automatic retry")
  }
}
if (sys.nframe() == 0L) phase_main(commandArgs(TRUE))
