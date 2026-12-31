# profile|startup LIB DEPS COMMIT INPUT.rds GRID.csv OUT WORKERS
# check|faults LIB DEPS COMMIT INPUT.rds GRID.csv OUT WORKERS REFERENCE.rds
# Profile: samples only. Startup: unprofiled end-to-end public workflow;
# it does not isolate daemon launch, replication, dispatch or first/later jobs.
source("dev/audit/ws3_ws9/night/measure_private/grids.R")
phase_profile <- function(path) {
  raw <- readLines(path, warn = FALSE)
  interval <- as.numeric(sub(".*sample.interval=", "", raw[1])) / 1e6
  stacks <- raw[grepl('^"', raw)]
  if (!length(stacks) || !is.finite(interval) || interval <= 0) stop("Empty or invalid raw profile")
  patterns <- c(preparation = "grid_prepare|ledgr_precompute|ledgr_history_substrate_for_experiment",
    candidate_start = "ledgr_sweep_candidate_execution", market_valuation = "^p1_value$",
    context = "pulse_context", strategy = "ledgr_call_strategy_fn|cut33_momentum",
    transitions = "^p[2345]_(decide|plan|apply|commit)$", diagnostics = "loop_(expand|publish|keep|layout)|diagnostic",
    results = "inline_summary|ledgr_sweep_(bind|success_row)")
  # Innermost matching named frame owns the sample, once. Everything else is other.
  bucket <- vapply(stacks, function(stack) {
    frames <- regmatches(stack, gregexpr('"[^"]+"', stack))[[1]]
    frames <- substring(frames, 2, nchar(frames) - 1L)
    hits <- vapply(patterns, function(pattern) { i <- which(grepl(pattern, frames)); if (length(i)) i[1] else Inf }, 0)
    if (all(is.infinite(hits))) "other" else names(hits)[which.min(hits)]
  }, "", USE.NAMES = FALSE)
  counts <- tabulate(match(bucket, c(names(patterns), "other")), length(patterns) + 1L)
  selected <- data.frame(phase = c(names(patterns), "other"), samples = counts, sample_seconds = counts * interval)
  p <- utils::summaryRprof(path)
  if (abs(sum(selected$sample_seconds) - p$sampling.time) > 1e-8) stop("Raw sample total differs")
  list(selected = selected, sample_seconds = length(stacks) * interval, interval = interval,
    all = data.frame(function_name = rownames(p$by.total), p$by.total, row.names = NULL),
    method = "One sample, innermost matching phase; inclusive function table is nonadditive")
}
phase_normalization <- function(result, grid, input) {
  c(candidates = nrow(grid), pulses = nrow(grid) * length(input$axis), instruments = length(attr(result, "universe")),
    retained_returns = nrow(attr(result, "sweep_returns")), retained_trades = nrow(attr(result, "sweep_trades")),
    returned_diagnostics = sum(vapply(result[["diagnostics"]], function(d) if (is.null(d)) 0L else nrow(d), 0L)))
}
phase_costs <- function(profile, normalization) {
  x <- profile$selected
  x$basis <- ifelse(x$phase %in% c("candidate_start", "results"), "candidates", ifelse(x$phase == "diagnostics",
    "returned_diagnostics", ifelse(x$phase %in% c("market_valuation", "context", "strategy", "transitions"), "pulses", NA_character_)))
  x$units <- unname(normalization[x$basis])
  x$sample_seconds_per_unit <- ifelse(is.na(x$units) | x$units == 0, NA_real_, x$sample_seconds / x$units)
  x # Descriptive allocation at sample resolution, not isolated elapsed costs.
}
phase_run <- function(input, grid, workers, build, out, mode, binding) {
  grid_destination(grid, workers, out)
  if (nrow(grid) > 100L || file.exists(out)) stop("Large profile or existing result")
  if (mode == "profile") {
    grid_qualify_universe(input)
    utils::Rprof(paste0(out, ".Rprof"), interval = 0.01)
    on.exit(utils::Rprof(NULL), add = TRUE)
    p <- grid_prepare(input, grid)
    on.exit(ledgr::ledgr_snapshot_close(p$snapshot), add = TRUE)
    declaration <- grid_declaration(p$experiment)
    result <- grid_sweep(p, grid, workers)
    utils::Rprof(NULL)
    result[c("t_engine", "t_results", "t_fills_extract")] <- NULL
    x <- grid_record(result, grid, input, workers, build, NULL, declaration)
    x$raw_digest <- digest::digest(file = paste0(out, ".Rprof"), algo = "sha256")
    x$profile <- phase_profile(paste0(out, ".Rprof"))
    x$normalization <- phase_normalization(result, grid, input); x$costs <- phase_costs(x$profile, x$normalization)
    utils::write.csv(x$costs, paste0(out, ".phases.csv"), row.names = FALSE)
    utils::write.csv(x$profile$all, paste0(out, ".functions.csv"), row.names = FALSE)
  } else x <- grid_observe(input, grid, workers, build)
  x$input_files <- measure_binding(binding$input, binding$grid, binding)
  x$mode <- mode; x$file <- basename(out)
  # Final independent validation belongs to the parent after the guarded observation exits.
  saveRDS(x, out); invisible(x)
}
phase_check <- function(out, input, grid, workers, build, reference) {
  mode <- if (workers == 1L) "profile" else "startup"
  expected <- if (workers == 1L) c("profile1.rds", "profile2.rds") else "startup1.rds"
  files <- measure_complete(data.frame(cell = mode, repetition = seq_along(expected), file = expected), out, verify_digest = FALSE)
  ref <- measure_read_rds(reference); measure_binding(ref$input_files$input, ref$input_files$grid, ref$input_files); plan <- grid_expected(input, grid)
  grid_validate(ref, input, grid, 1L, build, plan)
  identities <- character(length(files))
  for (i in seq_along(files)) {
    file <- files[i]; x <- readRDS(file); measure_binding(x$input_files$input, x$input_files$grid, x$input_files)
    grid_validate(x, input, grid, workers, build, plan, clocked = mode == "startup")
    created <- sprintf("%.17g", as.numeric(x$created))
    identities[i] <- paste(x$pid, created)
    launch <- utils::read.csv(paste0(file, ".launch.csv"), stringsAsFactors = FALSE,
      colClasses = c(created = "character"))
    if (nrow(launch) != 1L || anyNA(launch) || launch$status != 0L || !is.finite(launch$wall_seconds) ||
        launch$wall_seconds < 0 || !identical(x$mode, mode) || !identical(x$file, basename(file)) ||
        !identical(launch$file, x$file) || !identical(launch$mode, mode) || launch$pid != x$pid ||
        !identical(launch$created, created)) stop("Invalid phase launch/mode association")
    if (!identical(grid_projection(x$result), grid_projection(ref$result))) stop("Phase candidate parity differs")
    if (mode == "profile") {
      if (!identical(x$raw_digest, digest::digest(file = paste0(file, ".Rprof"), algo = "sha256"))) stop("Raw profile digest differs from worker record")
      actual <- phase_profile(paste0(file, ".Rprof"))
      if (!identical(x$profile, actual)) stop("Profile summary differs from raw samples")
      if (!identical(x$normalization, phase_normalization(x$result, grid, input)) ||
          !identical(x$costs, phase_costs(actual, x$normalization))) stop("Invalid phase normalization")
      for (table in c("phases", "functions")) {
        want <- if (table == "phases") phase_costs(actual, x$normalization) else actual$all
        encoded <- textConnection("text", "w", local = TRUE); utils::write.csv(want, encoded, row.names = FALSE); close(encoded)
        decoded <- utils::read.csv(text = paste(text, collapse = "\n"), stringsAsFactors = FALSE)
        published <- utils::read.csv(paste0(file, ".", table, ".csv"), stringsAsFactors = FALSE)
        if (!identical(published, decoded)) stop("Published profile table differs: ", table)
      }
    } else if (!is.null(x$profile)) stop("Startup is an unprofiled end-to-end workflow")
  }
  if (anyDuplicated(identities)) stop("Profile process replayed")
  invisible(TRUE)
}
phase_main <- function(a) {
  if (a[1] %in% c("schedule", "schedule-check")) return(measure_schedule(a, "dev/audit/ws3_ws9/night/measure_private/grid-phases.R"))
  if (length(a) < 8L) stop("See positional usage")
  input <- measure_input(a[5]); limits <- measure_limits(a[10], a[11], input$outside)
  mode <- a[1]; build <- grid_build(a[2], a[3], a[4]); input <- measure_input(a[5]); grid <- grid_read(a[6]); workers <- as.integer(a[8])
  if (!workers %in% c(1L, 2L, 4L)) stop("Unsupported workers")
  if (mode %in% c("run-profile", "run-startup")) {
    if ((mode == "run-profile") != (workers == 1L)) stop("Mode/worker mismatch")
    return(phase_run(input, grid, workers, build, a[7], substring(mode, 5), measure_binding(a[5], a[6])))
  }
  if (mode == "check") return(phase_check(a[7], input, grid, workers, build, a[9]))
  if (mode == "faults") {
    phase_check(a[7], input, grid, workers, build, a[9])
    faults <- if (workers == 1L) c("replay", "empty", "total", "mode", "elapsed", "raw", "parity", "normalization", "exit") else c("parity", "mode", "exit")
    for (fault in faults) {
      dest <- paste0(a[7], "-", fault); dir.create(dest, showWarnings = FALSE)
      files <- list.files(a[7], full.names = TRUE); files <- files[!dir.exists(files)]
      if (!all(file.copy(files, dest))) stop("Fault destination exists")
      name <- if (workers == 1L) "profile2.rds" else "startup1.rds"; x <- readRDS(file.path(dest, name))
      if (fault == "replay") x <- readRDS(file.path(dest, "profile1.rds"))
      if (fault == "empty") x$profile$selected <- x$profile$selected[FALSE, ]
      if (fault == "total") x$profile$sample_seconds <- 99999
      if (fault == "mode") x$mode <- "wrong"
      if (fault == "elapsed") x$seconds <- c(preparation = 1, sweep = 1)
      if (fault == "parity") x$result$final_equity[1] <- x$result$final_equity[1] + 1
      if (fault == "normalization") x$normalization[["returned_diagnostics"]] <- -1
      if (fault == "raw") cat('"invented_frame"\n', file = file.path(dest, paste0(name, ".Rprof")), append = TRUE)
      if (fault == "exit") {
        launch <- utils::read.csv(file.path(dest, paste0(name, ".launch.csv")), colClasses = c(created = "character")); launch$status <- 1L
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
    launched <- measure_worker("dev/audit/ws3_ws9/night/measure_private/grid-phases.R",
      c(paste0("run-", mode), a[2:6], result, workers, "unused", limits), a[2], a[4], "2.0.0", file.path(out, paste0("temp", i)), result, max_minutes = limits[1], max_gib = limits[2])
    if (launched$status != 0L || is.null(launched$result)) stop("Observation failed; preserved, no automatic retry")
    x <- launched$result
    utils::write.csv(data.frame(file = basename(result), mode = mode, pid = x$pid, created = sprintf("%.17g", as.numeric(x$created)),
      status = launched$status, wall_seconds = launched$wall_seconds), paste0(result, ".launch.csv"), row.names = FALSE)
    grid_validate(x, input, grid, workers, build, clocked = mode == "startup") # parent, guard/clock already ended
  }
}
if (sys.nframe() == 0L) measure_launch(function() measure_entry(phase_main, commandArgs(TRUE), 7L), commandArgs(TRUE), "dev/audit/ws3_ws9/night/measure_private/grid-phases.R", 7L)
