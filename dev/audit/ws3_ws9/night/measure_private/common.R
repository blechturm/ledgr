measure_selection_reference <- function() "Score values are computed by the package; only selection is recomputed."
# Usage: source("dev/audit/ws3_ws9/night/measure_private/common.R") from the checkout root.
# Shared helpers only; sourcing this file starts no work and loads no ledgr build.
# Dispatch is synchronous: only one workload runs at a time. Idle R supervisors
# implement the requested fresh-process dispatch and existing guard; unrelated
# sessions are expected on the shared machine and do not block preparation.

measure_input <- function(path, extra = c("folds", "gap_folds", "seed", "rule", "run_id", "kind", "instrument", "point", "points", "answers", "session_id", "promotion_run_id", "build")) {
  m <- measure_read_rds(path)
  if (Sys.getenv("LEDGR_MEASURE_VERBOSE") == "1" && !identical(m$outside, FALSE)) stop("verbose_outside_refused")
  required <- c("db_path", "snapshot_id", "root", "universe", "axis", "input_digest", "experiment", "grid", "outside")
  refuse <- function(field) stop("descriptor_field: ", field, call. = FALSE)
  if (!is.list(m) || is.null(names(m)) || anyDuplicated(names(m))) refuse("names")
  unknown <- setdiff(names(m), c(required, extra))
  missing <- setdiff(required, names(m))
  if (length(unknown)) refuse(unknown[1L])
  if (length(missing)) refuse(missing[1L])
  callback <- function(x) is.function(x) || is.environment(x) ||
    (is.list(x) && any(vapply(x, callback, TRUE))) ||
    (!is.null(attributes(x)) && any(vapply(attributes(x), callback, TRUE)))
  for (field in names(m)) if (callback(m[[field]])) refuse(field)
  for (field in setdiff(required, c("universe", "axis", "outside")))
    if (!is.character(m[[field]]) || length(m[[field]]) != 1L || is.na(m[[field]]) || !nzchar(m[[field]])) refuse(field)
  if (!is.character(m$universe) || !length(m$universe) || anyNA(m$universe) ||
      any(!nzchar(m$universe)) || anyDuplicated(m$universe)) refuse("universe")
  if (!is.double(m$axis) || length(m$axis) < 2L || any(!is.finite(m$axis)) || any(diff(m$axis) <= 0)) refuse("axis")
  if (!is.logical(m$outside) || length(m$outside) != 1L || is.na(m$outside)) refuse("outside")
  m
}

measure_universe <- function(ex, input) {
  if (!input$outside && is.null(input$run_id)) return(invisible(NULL))
  config <- ledgr::ledgr_run_info(ex$snapshot, input$run_id)$config
  if (!identical(ex$universe, config$universe$instrument_ids) ||
      !identical(unclass(ex$universe_rule), config$availability$universe_rule)) stop("descriptor_universe")
}

measure_copy <- function(m, path) {
  path <- measure_output(path)
  if (file.exists(path) || !file.copy(m$db_path, path)) stop("fresh_copy_required")
  s <- ledgr::ledgr_snapshot_open(path, m$snapshot_id, verify = TRUE)
  info <- ledgr::ledgr_snapshot_info(s)
  if (!identical(info$snapshot_hash[[1L]], m$root) || info$status != "SEALED") {
    ledgr::ledgr_snapshot_close(s); stop("descriptor_root")
  }
  s
}

measure_limits <- function(minutes, gib, outside) {
  if (outside && (is.na(minutes) || is.na(gib))) stop("outside_limits_required")
  x <- as.numeric(c(if (is.na(minutes)) 2 else minutes, if (is.na(gib)) 2 else gib))
  if (any(!is.finite(x) | x <= 0)) stop("invalid_limits")
  x
}

measure_output <- function(path) {
  if (length(path) != 1L || is.na(path) || !grepl("^([A-Za-z]:[/\\\\]|/)", path)) stop("absolute_output_required")
  parent <- normalizePath(dirname(path), winslash = "/", mustWork = TRUE)
  path <- file.path(parent, basename(path))
  if (file.exists(path)) path <- normalizePath(path, winslash = "/", mustWork = TRUE)
  parent <- if (dir.exists(path)) path else dirname(path)
  repeat {
    if (file.exists(file.path(parent, ".git"))) stop("checkout_output_refused")
    next_parent <- dirname(parent)
    if (identical(parent, next_parent)) break
    parent <- next_parent
  }
  path
}
measure_binding <- function(input, grid = NULL, expected = NULL) {
  m <- measure_input(input)
  files <- c(list(descriptor = input), m[intersect(c("experiment", "grid", "folds", "gap_folds", "answers"), names(m))])
  if (!is.null(grid)) files$grid <- grid
  if (!is.null(m$run_id)) {
    files$store <- m$db_path
    if (file.exists(paste0(m$db_path, ".wal"))) files$wal <- paste0(m$db_path, ".wal")
  }
  binding <- list(input = input, grid = files$grid,
    digests = vapply(files, function(path) digest::digest(file = path, algo = "sha256"), ""),
    identity = m[intersect(c("snapshot_id", "root", "seed", "run_id", "session_id", "promotion_run_id"), names(m))])
  if (!missing(expected) && !identical(binding, expected)) stop("expected_input_files_mismatch")
  binding
}
measure_entry <- function(main, a, output_at) {
  options(measure.scratch = if (dir.exists(a[output_at])) a[output_at] else dirname(a[output_at]))
  main(a)
}
# The supervisor inspects arguments only. OS descriptors catch native/descendant output.
measure_launch <- function(main, a, script, output_at) {
  reasons <- c("driver_error", "aggregate_evidence_refused", "absolute_output_required", "checkout_output_refused", "verbose_outside_refused",
    paste0("reference_", c("preflight_failed", "test_handle_unavailable", "metric_unverified", "zero_fees_required", "long_only_required", "complete_lots_required", "argmax_required", "flat_opening_required", "fill_only_required")))
  if (Sys.getenv("LEDGR_MEASURE_CHILD") == "1") {
    tryCatch({
      if (Sys.getenv("LEDGR_MEASURE_VERBOSE") == "1" && a[1] == "check") stop("verbose_outside_refused")
      main(); quit(status = 0L)
    }, error = function(e) {
      cat(conditionMessage(e), "\n", file = stderr())
      cat(paste0("REFUSE ", if (conditionMessage(e) %in% reasons) conditionMessage(e) else "driver_error", "\n")); quit(status = 1L)
    })
  }
  label <- "REFUSE driver_error"
  tryCatch(suppressWarnings({
    out <- measure_output(a[output_at])
    directory_mode <- a[1] %in% c("schedule", "schedule-check", "dispatch", "profile", "startup", "plan") ||
      (basename(script) %in% c("grids.R", "grid-phases.R") && a[1] %in% c("check", "faults"))
    if (directory_mode && !dir.exists(out) && !dir.create(out)) stop("driver_error")
    prefix <- if (dir.exists(out)) file.path(out, "driver") else out
    logs <- vapply(paste0(prefix, c(".console.log", ".error.log")), measure_output, "")
    child <- processx::run(file.path(R.home("bin"), "Rscript"), c("--vanilla", script, a),
      env = c("current", LEDGR_MEASURE_CHILD = "1"), stdout = logs[1], stderr = logs[2], error_on_status = FALSE)
    if (child$status == 0L) {
      label <- "PASS"
      if (Sys.getenv("LEDGR_MEASURE_VERBOSE") == "1") cat(readLines(paste0(prefix, ".console.log"), warn = FALSE), sep = "\n")
    } else {
      fixed <- paste("REFUSE", reasons)
      lines <- trimws(readLines(paste0(prefix, ".console.log"), warn = FALSE))
      if (any(lines %in% fixed)) label <- tail(lines[lines %in% fixed], 1L)
    }
  }), error = function(e) { if (conditionMessage(e) %in% reasons) label <<- paste("REFUSE", conditionMessage(e)) })
  cat(paste0(label, "\n")); if (label != "PASS") quit(status = 1L)
}

measure_schedule <- function(a, script) {
  grid_mode <- basename(script) == "grids.R"
  e <- utils::read.csv(a[6], stringsAsFactors = FALSE)
  fields <- c("cell", "repetition", "file", "input", "grid", "workers", "n", "minutes", "gib", "mode", "selector", "reference")
  if (grid_mode) fields <- fields[1:9]
  ws3_require(e, fields, "expected")
  if (!nrow(e) || anyNA(e) || anyDuplicated(e$file) || any(!grepl("^[A-Za-z0-9._-]+[.]rds$", e$file)) || anyDuplicated(paste(e$cell, e$repetition)) ||
      any(e$repetition < 1 | e$repetition != as.integer(e$repetition)) || any(!e$workers %in% if (grid_mode) c(1L, 2L, 4L) else 1L)) stop("expected_rows")
  out <- measure_scratch(a[7]); options(measure.commit = a[4])
  records <- vector("list", nrow(e))
  phase <- basename(script) == "grid-phases.R"
  if (phase || grid_mode) build <- grid_build(a[2], a[3], a[4]) else { .libPaths(c(a[3], .libPaths())); p28_start(a[2], out) }
  for (i in seq_len(nrow(e))) {
    row <- e[i, ]; row.names(row) <- NULL; m <- measure_input(row$input)
    limits <- measure_limits(row$minutes, row$gib, m$outside)
    if ((!grid_mode && !identical(row$grid, m$grid)) || nrow(read.csv(row$grid)) != row$n) stop("expected_grid_mismatch")
    allowed <- if (phase) "profile" else if (basename(script) == "reads.R") c("read", "lifecycle") else "run"
    if (!grid_mode && !row$mode %in% allowed) stop("expected_mode_mismatch")
    result <- measure_output(file.path(out, row$file)); scratch <- file.path(out, paste0("temp-", i))
    args <- if (grid_mode) c("run", a[2:4], row$input, row$grid, result, row$workers, "booked", limits) else if (phase) c(paste0("run-", row$mode), a[2:4], row$input, row$grid, result, row$workers, "unused", limits) else
      c(row$mode, a[2], row$input, if (basename(script) == "walk-forward.R") row$n else row$selector, scratch, result, a[4], limits)
    if (a[1] == "schedule") {
      launched <- measure_worker(script, args, a[2], a[4], "2.0.0", scratch, result, max_minutes = limits[1], max_gib = limits[2])
      x <- launched$result
      utils::write.csv(data.frame(row, status = launched$status, wall_seconds = launched$wall_seconds,
        selection_reference = if (!phase && basename(script) == "walk-forward.R") measure_selection_reference() else "not_applicable",
        pid = if ((phase || grid_mode) && !is.null(x)) x$pid else 0L,
        created = if ((phase || grid_mode) && !is.null(x)) sprintf("%.17g", as.numeric(x$created)) else "0"),
        paste0(result, ".launch.csv"), row.names = FALSE)
    }
    launch <- read.csv(paste0(result, ".launch.csv"), stringsAsFactors = FALSE)
    if (nrow(launch) == 1L && launch$status != 0L) {
      labels <- grep("^REFUSE reference_", readLines(paste0(result, ".stdout.log"), warn = FALSE), value = TRUE)
      if (length(labels)) stop(sub("^REFUSE ", "", tail(labels, 1)))
    }
    if (nrow(launch) != 1L || !identical(as.list(launch[fields]), as.list(row[fields])) || launch$status != 0L ||
        !is.finite(launch$wall_seconds) || launch$wall_seconds <= 0) stop("expected_run_mismatch")
    x <- measure_read_rds(result, verify_digest = !grid_mode && !phase)
    measure_binding(row$input, row$grid, x$input_files)
    if (!phase && basename(script) == "walk-forward.R" && !identical(launch$selection_reference, measure_selection_reference())) stop("expected_reference_mismatch")
    records[[i]] <- x
    if (phase || grid_mode) {
      grid_validate(x, m, grid_read(row$grid), row$workers, build, clocked = grid_mode || row$mode == "startup")
      if (phase) grid_validate(measure_read_rds(row$reference), m, grid_read(row$grid), 1L, build)
    } else {
      if (!identical(x$input_digest, m$input_digest) || !identical(x$build, a[4])) stop("expected_work_mismatch")
      if (basename(script) == "walk-forward.R") { if (x$n != row$n) stop("expected_work_mismatch"); p28_equal(x$rule, p28_wf_rule(m$rule), "expected rule"); p28_wf_check(x) }
      else if (basename(script) == "read-counts.R") { if (x$surface != row$selector) stop("expected_work_mismatch"); p28_count_check(x) }
      else if (row$mode == "lifecycle") p28_lifecycle_check(x)
      else { if (x$surface != row$selector) stop("expected_work_mismatch"); p28_check(x) }
    }
  }
  if (grid_mode) {
    if (anyDuplicated(vapply(records, function(x) paste(x$pid, x$created), ""))) stop("Observation process reused")
    for (group in split(seq_along(records), vapply(records, function(x) digest::digest(x$work, algo = "sha256"), "")))
      for (i in group) if (!identical(grid_projection(records[[i]]$result), grid_projection(records[[group[1]]]$result))) stop("Whole candidate result differs")
  }
  measure_complete(e, out, verify_digest = !grid_mode && !phase, sidecars = if (basename(script) == "walk-forward.R") c(".answers.rds", ".input.rds", ".counts.rds") else character())
  if (phase) phase_check(out, measure_input(e$input[1]), grid_read(e$grid[1]), e$workers[1], build, e$reference[1])
  invisible(NULL)
}

measure_build <- function(lib, commit, duckdb) {
  lib <- normalizePath(lib, winslash = "/", mustWork = TRUE)
  marker <- file.path(lib, "SOURCE_COMMIT.txt")
  if (!file.exists(marker) ||
      !identical(trimws(readLines(marker, warn = FALSE)), commit)) {
    stop("The library SOURCE_COMMIT.txt does not equal the requested commit")
  }
  package <- find.package("ledgr", lib.loc = lib, quiet = TRUE)
  if (length(package) != 1L) stop("The named library has no ledgr build")
  .libPaths(c(lib, .libPaths()))
  actual <- as.character(utils::packageVersion("duckdb", lib.loc = .libPaths()))
  if (!identical(actual, duckdb)) stop("DuckDB version differs from the requested version")
  if ("duckdb" %in% loadedNamespaces() && !identical(as.character(getNamespaceVersion("duckdb")), duckdb))
    stop("Loaded DuckDB namespace differs from the requested version")
  if ("ledgr" %in% loadedNamespaces() &&
      !identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"),
                 normalizePath(package, winslash = "/"))) {
    stop("Another ledgr build is already loaded")
  }
  invisible(list(lib = lib, commit = commit, duckdb = actual))
}

measure_scratch <- function(path) {
  path <- measure_output(path)
  if (!grepl("^E:[/\\\\]", path, ignore.case = TRUE)) stop("Scratch must be on E:")
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  path <- normalizePath(path, winslash = "/", mustWork = TRUE)
  if (!dir.exists(path)) stop("Scratch is not a directory")
  path
}

measure_elapsed <- function(start, end = as.numeric(Sys.time()), timed = TRUE) {
  if (!timed) return(NA_real_)
  if (length(start) != 1L || length(end) != 1L || !is.finite(start) || !is.finite(end) || end <= start)
    stop(structure(list(message = "Invalid observation: clock_end_not_later", call = NULL,
      reason = "clock_end_not_later"), class = c("measure_invalid_observation", "error", "condition")))
  end - start
}

measure_worker <- function(script, args, lib, commit, duckdb, temp, result,
                           max_minutes = 2, max_gib = 2, min_free_gib = 1) {
  result <- measure_output(result)
  measure_build(lib, commit, duckdb)
  temp <- measure_scratch(temp)
  if (file.exists(result)) stop("Worker result already exists: ", result)
  if (!is.finite(max_minutes) || max_minutes <= 0) {
    stop("A worker must have a positive time limit")
  }
  guard <- "dev/audit/ws3_ws9/tools/guarded_run.R"
  if (!file.exists(guard)) stop("Run from the checkout root; guard not found")
  started <- as.numeric(Sys.time())
  child <- processx::run(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", guard, temp, max_gib, max_minutes, min_free_gib, script, args),
    env = c("current", R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
            TMPDIR = temp, TMP = temp, TEMP = temp),
    stdout = measure_output(paste0(result, ".stdout.log")), stderr = measure_output(paste0(result, ".stderr.log")),
    error_on_status = FALSE, timeout = 1000 * (60 * max_minutes + 10))
  wall <- measure_elapsed(started)
  list(status = child$status, wall_seconds = wall, result_file = result,
       result = if (file.exists(result)) measure_read_rds(result,
         verify_digest = basename(script) %in% c("reads.R", "read-counts.R", "reconstruction-peak.R", "walk-forward.R")) else NULL)
}

# Summary is descriptive. Keeping orders as groups discloses carry-over rather
# than treating later clocks as independent of the clocks preceding them.
measure_summary <- function(rows, groups) {
  stopifnot(all(c(groups, "seconds") %in% names(rows)), nrow(rows) > 0L)
  if (any(!is.finite(rows$seconds) | rows$seconds <= 0)) stop("Invalid observation: clock_end_not_later")
  parts <- split(rows, interaction(rows[groups], drop = TRUE))
  do.call(rbind, lapply(parts, function(x) {
    cbind(x[1L, groups, drop = FALSE], n = nrow(x), median = median(x$seconds),
          minimum = min(x$seconds), maximum = max(x$seconds))
  }))
}

# Expected is an explicit table of cell, repetition and file. Callers enumerate
# their accepted budget, including separately labelled untimed observations.
measure_complete <- function(expected, directory, verify_digest = TRUE, sidecars = character()) {
  stopifnot(is.data.frame(expected), all(c("cell", "repetition", "file") %in% names(expected)))
  key <- paste(expected$cell, expected$repetition, sep = ":")
  if (!nrow(expected) || anyNA(expected) || anyDuplicated(key) ||
      anyDuplicated(expected$file)) stop("Invalid expected cells or repetitions")
  companions <- unlist(lapply(sidecars, function(suffix) paste0(expected$file, suffix)), use.names = FALSE)
  present <- list.files(directory, pattern = "[.]rds$", full.names = FALSE)
  missing <- setdiff(c(expected$file, companions), present)
  extra <- setdiff(present, c(expected$file, companions))
  if (length(missing)) stop("Missing result: ", paste(missing, collapse = ", "))
  if (length(extra)) stop("Unexpected result: ", paste(extra, collapse = ", "))
  paths <- file.path(directory, expected$file)
  companion_paths <- if (length(companions)) file.path(directory, companions) else character()
  if (any(!file_test("-f", c(paths, companion_paths)))) stop("Expected result is not a regular file")
  for (path in paths) measure_read_rds(path, verify_digest)
  for (path in companion_paths) measure_read_rds(path)
  invisible(paths)
}

measure_read <- function(path, value) {
  refuse <- function(c) stop(errorCondition(
    paste0("Unreadable result file: ", basename(path), " (", conditionMessage(c), ")"),
    class = "measure_unreadable_result"))
  tryCatch(tryCatch(force(value), error = refuse), warning = refuse)
}

measure_read_rds <- function(path, verify_digest = FALSE) {
  read <- function() {
    if (!identical(readBin(path, "raw", n = 2L), as.raw(c(31, 139)))) return(readRDS(path))
    con <- gzfile(path, "rb")
    on.exit(close(con))
    value <- readRDS(con)
    # Reading the object alone can stop before gzip validates its footer.
    while (length(readBin(con, "raw", n = 65536L))) {}
    value
  }
  value <- measure_read(path, read())
  if (verify_digest) measure_result_digest(path)
  value
}

# Each result has one manifest entry beside it, keyed by its filename.
measure_result_digest <- function(path, publish = FALSE) {
  entry <- paste0(path, ".sha256")
  if (!publish) {
    recorded <- if (file_test("-f", entry)) measure_read(entry, readLines(entry)) else character()
    if (length(recorded) != 1L || !grepl("^[0-9a-f]{64}$", recorded))
      stop(errorCondition(paste0("Missing or invalid result digest: ", basename(path)),
        class = "measure_missing_result_digest"))
  }
  sha256 <- digest::digest(file = path, algo = "sha256")
  if (publish) writeLines(sha256, entry, useBytes = TRUE)
  else if (!identical(sha256, recorded))
    stop(errorCondition(paste0("Result digest mismatch: ", basename(path)),
      class = "measure_result_digest_mismatch"))
}

# Same-directory temporary serialization is never an inventory-visible result.
measure_publish <- function(value, path) {
  if (file.exists(path) || file.exists(paste0(path, ".sha256"))) stop("Result already exists: ", path)
  tmp <- tempfile(pattern = paste0(".", basename(path), "-"), tmpdir = dirname(path), fileext = ".tmp")
  on.exit(unlink(tmp), add = TRUE)
  saveRDS(value, tmp)
  measure_read_rds(tmp)
  if (file.exists(path) || !file.rename(tmp, path)) stop("Result publication failed: ", path)
  measure_result_digest(path, publish = TRUE)
  invisible(path)
}
