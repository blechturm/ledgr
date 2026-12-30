# Preparation only; run from checkout root. Positional commands:
# init LIB DEPS COMMIT INPUT.rds GRID_DIRECTORY SCRATCH
# run LIB DEPS COMMIT INPUT.rds GRID.csv RESULT.rds WORKERS [booked]
# dispatch|check|faults LIB DEPS COMMIT INPUT.rds GRID_DIRECTORY OUT SIZES REPS
# SIZES is comma-separated; rehearsal dispatch accepts 10,100 only, REPS=5.
# plan LIB DEPS COMMIT INPUT.rds GRID_DIRECTORY OUT (lists all 45 slots).
# Outside run appends booked MINUTES GIB; schedule|schedule-check replaces GRID_DIRECTORY with EXPECTED.csv.
source("dev/audit/ws3_ws9/night/measure/common.R")
source("dev/audit/ws3_ws9/protocol_draft/ws3-integrated-1/workloads.R")

# Frozen body from cut33-snapshot-1, lines 1-8; never source the old protocol.
cut33_momentum <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 252L)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  weights <- ledgr::ledgr_weight_equal(selected)
  target <- ledgr::ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.95,
    index_leavers = "keep", capital_base = "remaining_equity")
  list(targets = target)
}
grid_clock <- function() as.numeric(Sys.time())
grid_build <- function(lib, deps, commit) {
  .libPaths(c(normalizePath(deps, winslash = "/", mustWork = TRUE), .libPaths()))
  build <- measure_build(lib, commit, "2.0.0")
  options(ledgr.debug = FALSE)
  if (!Sys.getenv("LEDGR_INTERNAL_DEBUG") %in% c("", "0")) stop("Debug must be off")
  for (p in c("ledgr", "mirai", "digest", "processx", "ps"))
    if (!requireNamespace(p, quietly = TRUE)) stop("Missing dependency: ", p)
  build$versions <- vapply(c("ledgr", "duckdb", "mirai", "nanonext", "collapse"),
    function(p) as.character(utils::packageVersion(p)), "")
  build$thread_environment <- Sys.getenv(ws3_thread_vars) # disclose; do not change defaults
  build
}
grid_read <- function(path) {
  g <- utils::read.csv(path, stringsAsFactors = FALSE)
  ws3_require(g, "n", "grid")
  if (!nrow(g) || anyNA(g) || anyDuplicated(g) || any(g$n < 1 | g$n != as.integer(g$n)))
    stop("Invalid submitted grid")
  g
}
grid_cell <- function(path, count) {
  g <- grid_read(path)
  if (nrow(g) != count) stop("Grid count differs from planned cell")
  g
}
grid_destination <- function(grid, workers, path, booked = FALSE) {
  cell <- regmatches(basename(path), regexec("^n([0-9]+)_w([0-9]+)_r([0-9]+)[.]rds$", basename(path)))[[1L]]
  if (length(cell) && (nrow(grid) != as.integer(cell[2]) || workers != as.integer(cell[3]))) stop("Planned result name differs from grid/worker")
  if (booked && !length(cell)) stop("Booked result needs a planned cell name")
}
grid_declaration <- function(exp) {
  # Transport handle/path are excluded; their logical snapshot id/root remain.
  exp$snapshot <- list(id = exp$snapshot$snapshot_id, root = exp$snapshot_hash)
  canonical <- function(x) {
    if (is.function(x)) {
      node <- list(formals = formals(x), body = paste(deparse(body(x)), collapse = "\n"), scope = canonical(environment(x)))
      attrs <- attributes(x)[setdiff(names(attributes(x)), c("srcref", "wholeSrcref", "srcfile"))]
      if (length(attrs)) node$attributes <- canonical(attrs) # semantic function attributes bind too
      return(node)
    }
    if (is.environment(x)) {
      if (identical(x, globalenv()) || identical(x, baseenv()) || identical(x, emptyenv()) || isNamespace(x))
        return(environmentName(x)) # ambient runtime, not a captured strategy binding; admission evidence is retained
      return(list(bindings = canonical(as.list(x, all.names = TRUE)[sort(ls(x, all.names = TRUE))]),
        parent = canonical(parent.env(x))))
    }
    if (typeof(x) == "externalptr") stop("Unsupported pointer in experiment declaration")
    if (is.list(x)) { out <- lapply(x, canonical); attributes(out) <- attributes(x); return(out) }
    x
  }
  canonical(exp) # every declared field, including future fields, not an allowlist
}
grid_work <- function(result, grid, declaration) {
  list(root = attr(result, "snapshot_hash"), grid = grid, count = nrow(result), seed = attr(result, "master_seed"),
    features = attr(result, "candidate_features"), instruments = attr(result, "universe"),
    window = range(as.double(attr(result, "sweep_returns")$ts_utc)), experiment = declaration)
}
grid_expected <- function(input, grid, prepared = NULL) {
  if (is.null(prepared)) {
    prepared <- grid_prepare(input, grid)
    on.exit(ledgr::ledgr_snapshot_close(prepared$snapshot))
  }
  f <- prepared$features
  if (!identical(f$universe, input$universe)) stop("descriptor_universe")
  list(root = input$root, grid = grid, count = nrow(grid), seed = 420L,
    features = f$candidate_features, instruments = f$universe, window = range(input$axis), experiment = grid_declaration(prepared$experiment))
}
grid_init <- function(input, grids, scratch) {
  scratch <- measure_scratch(scratch)
  if (file.exists(input)) stop("Input already exists")
  dir.create(grids, recursive = TRUE, showWarnings = FALSE)
  bars <- ledgr::ledgr_sim_bars(100L, 756L, seed = 420L)
  store <- file.path(scratch, "dense.duckdb")
  if (file.exists(store)) stop("Store already exists")
  s <- ledgr::ledgr_snapshot_from_df(bars, db_path = store, snapshot_id = "dense", price_basis = "split_adjusted")
  sealed <- ledgr::ledgr_snapshot_info(s)
  ledgr::ledgr_snapshot_close(s)
  s <- ledgr::ledgr_snapshot_open(store, "dense", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(s))
  info <- ledgr::ledgr_snapshot_info(s)
  stopifnot(identical(info$snapshot_hash, sealed$snapshot_hash), info$status == "SEALED")
  factory <- paste0(input, ".experiment.rds")
  factory_fun <- function(snapshot, universe) ledgr::ledgr_experiment(snapshot, cut33_momentum,
    universe = universe, features = list(ledgr::ledgr_ind_returns(252L)),
    opening = ledgr::ledgr_opening(1e6), cost_model = ledgr::ledgr_cost_zero())
  environment(factory_fun) <- globalenv(); saveRDS(factory_fun, factory)
  saveRDS(list(db_path = normalizePath(store, winslash = "/"), snapshot_id = "dense", root = info$snapshot_hash[[1L]],
    input_digest = ws3_input_digest(bars), universe = sort(unique(bars$instrument_id)),
    axis = sort(unique(as.double(bars$ts_utc))), experiment = factory,
    grid = file.path(grids, "10.csv"), outside = FALSE), input)
  # n cycles through the historical 8/10/12 settings. candidate makes rows distinct;
  # it is ignored by the frozen strategy. Larger grids repeat economic settings.
  for (n in c(10L, 100L, 1000L)) {
    path <- file.path(grids, paste0(n, ".csv"))
    if (file.exists(path)) stop("Grid already exists")
    utils::write.csv(data.frame(n = rep(c(8L, 10L, 12L), length.out = n), candidate = seq_len(n)), path, row.names = FALSE)
  }
}
grid_prepare <- function(input, grid) {
  s <- measure_copy(input, tempfile("grid-", tmpdir = getOption("measure.scratch", tempdir()), fileext = ".duckdb"))
  ok <- FALSE
  on.exit(if (!ok) ledgr::ledgr_snapshot_close(s))
  factory <- readRDS(input$experiment)
  if (!is.function(factory)) stop("descriptor_experiment")
  exp <- factory(s, input$universe)
  if (!inherits(exp, "ledgr_experiment") || !identical(exp$snapshot, s)) stop("descriptor_experiment")
  if (!identical(exp$universe, input$universe)) stop("descriptor_universe")
  # One experiment and one reusable feature payload for this exact grid.
  features <- ledgr::ledgr_precompute_features(exp, grid)
  axis <- as.double(features$projection$pulses_posix)
  range <- features$scoring_range
  bounds <- as.double(ledgr::ledgr_utc(c(range$start, range$end)))
  axis <- axis[axis >= bounds[1L] & axis <= bounds[2L]]
  if (!identical(axis, input$axis)) stop("descriptor_axis")
  ok <- TRUE
  list(snapshot = s, experiment = exp, features = features)
}
grid_sweep <- function(prepared, grid, workers) {
  ledgr::ledgr_sweep(prepared$experiment, grid, precomputed_features = prepared$features,
    retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"),
    seed = 420L, stop_on_error = TRUE, workers = workers)
}
grid_observe <- function(input, grid, workers, build) {
  t <- grid_clock(); p <- grid_prepare(input, grid); preparation <- grid_clock() - t
  on.exit(ledgr::ledgr_snapshot_close(p$snapshot))
  declaration <- grid_declaration(p$experiment)
  t <- grid_clock(); result <- grid_sweep(p, grid, workers); elapsed <- grid_clock() - t
  x <- grid_record(result, grid, input, workers, build, c(preparation = preparation, sweep = elapsed), declaration)
  grid_validate(x, input, grid, workers, build, grid_expected(input, grid, p))
  x
}
# Only generated wall durations and sweep identity are removed from candidate
# evidence. Candidate IDs, seeds, economic timestamps and nested provenance stay.
grid_projection <- function(x) {
  rows <- as.list(x); attributes(rows) <- list(names = names(x))
  rows[c("t_engine", "t_results", "t_fills_extract")] <- NULL
  a <- attributes(x)
  # These three attributes describe transport, not candidate results. Preserve
  # their originals in every raw record; compare the entire remaining envelope.
  a[c("names", "row.names", "class", "sweep_id", "staged_invariant_bytes",
      "staged_payload_census", "history_worker_support")] <- NULL
  for (name in c("sweep_returns", "sweep_trades")) {
    a[[name]] <- as.data.frame(a[[name]])
    a[[name]]$sweep_id <- NULL # owning sweep's generated ID, not economic identity
  }
  list(rows = rows, metadata = a)
}
grid_record <- function(result, grid, input, workers, build, seconds, declaration) {
  list(result = result, grid = grid, input = input, workers = workers, build = build,
    work = grid_work(result, grid, declaration), seconds = seconds, pid = Sys.getpid(), created = ps::ps_create_time(), rng = RNGkind())
}
grid_validate <- function(x, input, grid, workers, build, expected = grid_expected(input, grid), clocked = TRUE) {
  if (!identical(x$input, input) || !identical(x$grid, grid) || !identical(x$workers, workers) ||
      !identical(x$build, build)) stop("Build/input/grid/worker declaration differs")
  if (clocked) {
    if (!identical(names(x$seconds), c("preparation", "sweep")) ||
        any(!is.finite(x$seconds) | x$seconds < 0)) stop("Invalid clock")
  } else if (!is.null(x$seconds) || any(c("t_engine", "t_results", "t_fills_extract") %in% names(x$result))) stop("Profile contains elapsed clocks")
  if (!identical(grid_work(x$result, grid, x$work$experiment), expected) || !identical(x$work, expected)) stop("Executed work differs from frozen plan")
  meta <- c(attributes(x$result), attr(x$result, "execution_assumptions"))
  for (name in intersect(names(expected$experiment), names(meta)))
    if (!identical(expected$experiment[[name]], meta[[name]])) stop("Result experiment evidence differs: ", name)
  if (length(x$pid) != 1L || !is.finite(x$pid) || x$pid <= 0 ||
      !inherits(x$created, "POSIXt") || length(x$created) != 1L || !is.finite(x$created)) stop("Invalid process identity")
  if (!identical(x$rng, c("Mersenne-Twister", "Inversion", "Rejection")) ||
      !identical(attr(x$result, "master_seed"), 420L)) stop("Seed/RNG declaration differs")
  r <- ws3_require(x$result, c("candidate_row", "candidate_id", "params", "status", "execution_seed",
    "final_equity", "n_trades", "diagnostics", "provenance"), "candidate results")
  submitted <- lapply(seq_len(nrow(grid)), function(i) as.list(grid[i, sort(names(grid)), drop = FALSE]))
  if (nrow(r) != nrow(grid) || !identical(r$candidate_row, seq_len(nrow(grid))) ||
      !identical(r$params, submitted) || anyDuplicated(r$candidate_id)) stop("Candidate population/order differs")
  if (anyNA(r$status) || any(r$status != "DONE") || anyNA(r$execution_seed) ||
      any(!is.finite(r$final_equity)) || anyNA(r$n_trades) || any(r$n_trades <= 0)) stop("Invalid candidate work")
  returns <- as.data.frame(attr(x$result, "sweep_returns"))
  ws3_require(returns, c("candidate_id", "ts_utc", "equity"), "retained returns")
  axis <- split(as.double(returns$ts_utc), factor(returns$candidate_id, levels = r$candidate_id))
  if (length(axis) != nrow(grid) || !all(vapply(axis, identical, logical(1), input$axis)) ||
      any(!is.finite(returns$equity))) stop("Incomplete retained equity axis")
  invisible(grid_projection(x$result))
}
grid_manifest <- function(sizes, reps) {
  e <- expand.grid(workers = c(1L, 2L, 4L), n = sizes, repetition = seq_len(reps))
  e$cell <- paste0(e$n, "x", e$workers)
  e$file <- sprintf("n%d_w%d_r%d.rds", e$n, e$workers, e$repetition)
  e
}
grid_check <- function(input, grids, out, sizes, reps, build) {
  plans <- lapply(sizes, function(n) grid_expected(input, grid_cell(file.path(grids, paste0(n, ".csv")), n)))
  expected <- grid_manifest(sizes, reps)
  paths <- measure_complete(expected, out)
  records <- lapply(paths, readRDS)
  for (i in seq_along(paths)) {
    launch <- utils::read.csv(paste0(paths[i], ".launch.csv"), stringsAsFactors = FALSE)
    if (nrow(launch) != 1L || anyNA(launch) || launch$status != 0L ||
        !is.finite(launch$wall_seconds) || launch$wall_seconds < 0 ||
        !identical(launch$file, expected$file[i])) stop("Invalid process exit/launch record")
  }
  process <- vapply(records, function(x) paste(x$pid, x$created), "")
  if (anyDuplicated(process)) stop("Observation process reused")
  # Serial observation-boundary iteration, outside all product/timing paths.
  for (i in seq_along(records)) grid_validate(records[[i]], input,
    grid_cell(file.path(grids, paste0(expected$n[i], ".csv")), expected$n[i]), expected$workers[i], build,
    plans[[match(expected$n[i], sizes)]])
  for (n in sizes) {
    group <- which(expected$n == n)
    reference <- grid_projection(records[[group[1L]]]$result)
    for (i in group) if (!identical(grid_projection(records[[i]]$result), reference))
      stop("Whole candidate result differs: ", expected$file[i])
  }
  clocks <- transform(expected, seconds = vapply(records, function(x) x$seconds[["sweep"]], 0))
  clocks$work <- vapply(records, function(x) digest::digest(x$work, algo = "sha256", serializeVersion = 2L), "")
  saveRDS(plans, file.path(out, "checked-work-plans")) # exact records, outside result completeness set
  names(clocks)[names(clocks) == "n"] <- "candidates"
  utils::write.csv(measure_summary(clocks, c("candidates", "workers", "work")), file.path(out, "summary.csv"), row.names = FALSE)
  invisible(records)
}
grid_faults <- function(input, grids, out, sizes, reps, build) {
  good <- grid_check(input, grids, out, sizes, reps, build)
  e <- grid_manifest(sizes, reps); path <- file.path(out, e$file[2L])
  faults <- list(economics = function(x) { x$result$final_equity[1] <- x$result$final_equity[1] + 1; x },
    seeds = function(x) { x$result$execution_seed[1] <- 1L; x },
    order = function(x) { x$result <- x$result[rev(seq_len(nrow(x$result))), ]; x },
    status = function(x) { x$result$status[1] <- NA_character_; x },
    retention = function(x) { attr(x$result, "sweep_returns") <- attr(x$result, "sweep_returns")[-1, ]; x },
    nested = function(x) { x$result$provenance[[1]]$master_seed <- 1L; x },
    declaration = function(x) { x$build$commit <- "wrong"; x },
    clock = function(x) { x$seconds[1] <- Inf; x },
    rng = function(x) { x$rng[1] <- "Wichmann-Hill"; x },
    process = function(x) { x$pid <- good[[1L]]$pid; x$created <- good[[1L]]$created; x })
  faultroot <- paste0(out, "-faults"); dir.create(faultroot, showWarnings = FALSE)
  faults$quantity <- function(x) { x$result$diagnostics[[1]]$quantity[1] <- x$result$diagnostics[[1]]$quantity[1] + 1; x }
  faults$trades <- function(x) { attr(x$result, "sweep_trades")$realized_pnl[1] <- attr(x$result, "sweep_trades")$realized_pnl[1] + 1; x }
  for (name in c(names(faults), "missing", "extra", "exit")) {
    dest <- file.path(faultroot, name); dir.create(dest, showWarnings = FALSE)
    if (!all(file.copy(file.path(out, e$file), dest, overwrite = FALSE))) stop("Fault destination exists")
    if (!all(file.copy(paste0(file.path(out, e$file), ".launch.csv"), dest))) stop("Fault destination exists")
    target <- file.path(dest, basename(path))
    if (name == "exit") {
      launch <- utils::read.csv(paste0(target, ".launch.csv")); launch$status <- 1L
      utils::write.csv(launch, paste0(target, ".launch.csv"), row.names = FALSE)
    } else if (name == "missing") unlink(target) else if (name == "extra") saveRDS(good[[2L]], file.path(dest, "extra.rds"))
    else saveRDS(faults[[name]](readRDS(path)), target)
    message <- tryCatch({ grid_check(input, grids, dest, sizes, reps, build); "ACCEPTED" }, error = conditionMessage)
    writeLines(message, file.path(dest, "refusal.txt"))
    if (message == "ACCEPTED") stop("Planted defect accepted: ", name)
  }
}
grid_schedule <- function(a, build) {
  e <- utils::read.csv(a[6], stringsAsFactors = FALSE)
  fields <- c("cell", "repetition", "file", "input", "grid", "workers", "n", "minutes", "gib")
  ws3_require(e, fields, "expected")
  if (!nrow(e) || anyNA(e) || anyDuplicated(e$file) || anyDuplicated(paste(e$cell, e$repetition)) ||
      any(!e$workers %in% c(1L, 2L, 4L)) || any(e$repetition < 1 | e$repetition != as.integer(e$repetition))) stop("expected_rows")
  out <- measure_scratch(a[7]); records <- vector("list", nrow(e))
  for (i in seq_len(nrow(e))) {
    row <- e[i, ]; row.names(row) <- NULL; m <- measure_input(row$input); g <- grid_cell(row$grid, row$n)
    limits <- measure_limits(row$minutes, row$gib, m$outside)
    result <- file.path(out, row$file); grid_destination(g, row$workers, result, TRUE)
    if (a[1] == "schedule") {
      launched <- measure_worker("dev/audit/ws3_ws9/night/measure/grids.R",
        c("run", a[2:4], row$input, row$grid, result, row$workers, "booked", limits),
        a[2], a[4], "2.0.0", file.path(out, paste0("temp-", i)), result,
        max_minutes = limits[1L], max_gib = limits[2L])
      utils::write.csv(data.frame(row, status = launched$status, wall_seconds = launched$wall_seconds),
        paste0(result, ".launch.csv"), row.names = FALSE)
    }
    launch <- utils::read.csv(paste0(result, ".launch.csv"), stringsAsFactors = FALSE)
    if (nrow(launch) != 1L || !identical(launch[fields], row[fields]) || launch$status != 0L ||
        !is.finite(launch$wall_seconds) || launch$wall_seconds <= 0) stop("expected_run_mismatch")
    x <- readRDS(result); grid_validate(x, m, g, row$workers, build); records[[i]] <- x
  }
  measure_complete(e, out)
  identities <- vapply(records, function(x) paste(x$pid, x$created), "")
  if (anyDuplicated(identities)) stop("Observation process reused")
  groups <- split(seq_len(nrow(e)), vapply(records, function(x) digest::digest(x$work, algo = "sha256"), ""))
  for (group in groups) for (i in group)
    if (!identical(grid_projection(records[[i]]$result), grid_projection(records[[group[1L]]]$result))) stop("Whole candidate result differs")
  invisible(records)
}

grid_main <- function(a) {
  if (length(a) < 7L) stop("See positional usage at top of grids.R")
  mode <- a[1]; build <- grid_build(a[2], a[3], a[4])
  if (mode == "init") return(grid_init(a[5], a[6], a[7]))
  input <- measure_input(a[5])
  if (mode %in% c("schedule", "schedule-check")) return(grid_schedule(a, build))
  if (mode == "run" && a[6] == "descriptor") a[6] <- input$grid
  if (input$outside) {
    measure_limits(a[10], a[11], TRUE)
    if (mode != "run") stop("outside_use_expected_schedule")
  }
  if (mode == "run") {
    grid <- grid_read(a[6]); workers <- as.integer(a[8])
    grid_destination(grid, workers, a[7], identical(a[9], "booked"))
    if (!workers %in% c(1L, 2L, 4L)) stop("Unsupported workers")
    if (nrow(grid) > 100L && !identical(a[9], "booked")) stop("Book large cells; no rehearsal over 100")
    if (file.exists(a[7])) stop("Result already exists")
    x <- grid_observe(input, grid, workers, build)
    saveRDS(x, a[7])
    return(invisible(x))
  }
  sizes <- if (mode == "plan") c(10L, 100L, 1000L) else as.integer(strsplit(a[8], ",", fixed = TRUE)[[1]])
  reps <- if (mode == "plan") 5L else as.integer(a[9])
  if (anyNA(sizes) || anyDuplicated(sizes) || !all(sizes %in% c(10L, 100L, 1000L)) || reps != 5L) stop("Invalid cells/repetitions")
  if (mode == "check") return(grid_check(input, a[6], a[7], sizes, reps, build))
  if (mode == "faults") return(grid_faults(input, a[6], a[7], sizes, reps, build))
  out <- measure_scratch(a[7]); expected <- grid_manifest(sizes, reps)
  utils::write.csv(expected, file.path(out, "expected.csv"), row.names = FALSE)
  if (mode == "plan") {
    expected$command <- vapply(seq_len(nrow(expected)), function(i) paste("Rscript --vanilla",
      "dev/audit/ws3_ws9/night/measure/grids.R run", paste(shQuote(a[2:5]), collapse = " "),
      shQuote(file.path(a[6], paste0(expected$n[i], ".csv"))), shQuote(file.path(out, expected$file[i])),
      expected$workers[i], if (expected$n[i] > 100L) "booked" else ""), "")
    utils::write.csv(expected, file.path(out, "booked-commands.csv"), row.names = FALSE)
    return(invisible(expected)) # common.R caps guarded dispatch at two minutes
  }
  if (mode != "dispatch" || any(sizes > 100L)) stop("Only 10/100 rehearsal dispatch is authorized")
  for (n in sizes) grid_cell(file.path(a[6], paste0(n, ".csv")), n)
  for (i in seq_len(nrow(expected))) {
    e <- expected[i, ]; result <- file.path(out, e$file)
    launched <- measure_worker("dev/audit/ws3_ws9/night/measure/grids.R",
      c("run", a[2:5], file.path(a[6], paste0(e$n, ".csv")), result, e$workers),
      a[2], a[4], "2.0.0", file.path(out, paste0("temp-", e$cell, "-", e$repetition)), result)
    utils::write.csv(data.frame(e, status = launched$status, wall_seconds = launched$wall_seconds),
      file.path(out, paste0(e$file, ".launch.csv")), row.names = FALSE)
    if (launched$status != 0L || is.null(launched$result)) stop("Cell failed; preserved, no automatic retry: ", e$file)
    grid_validate(launched$result, input, grid_read(file.path(a[6], paste0(e$n, ".csv"))), e$workers, build)
  }
  grid_check(input, a[6], out, sizes, reps, build)
}
if (sys.nframe() == 0L) measure_entry(grid_main, commandArgs(TRUE), 5L, 7L)
