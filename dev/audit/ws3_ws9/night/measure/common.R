# Usage: source("dev/audit/ws3_ws9/night/measure/common.R") from the checkout root.
# Shared helpers only; sourcing this file starts no work and loads no ledgr build.
# Dispatch is synchronous: only one workload runs at a time. Idle R supervisors
# implement the requested fresh-process dispatch and existing guard; unrelated
# sessions are expected on the shared machine and do not block preparation.

measure_input <- function(path, extra = c("folds", "gap_folds", "seed", "rule", "run_id", "kind", "instrument", "point", "points", "answers", "session_id", "promotion_run_id", "build")) {
  m <- readRDS(path)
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

measure_copy <- function(m, path) {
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

# Capture before inspecting the descriptor, including malformed-input errors.
# Outside console output is fixed; full conditions and incidental prints stay local.
measure_entry <- function(main, a, input_at, output_at) {
  if (length(a) < output_at) stop("driver_arguments")
  if (identical(a[1L], "init")) return(invisible(main(a)))
  log <- if (dir.exists(a[output_at])) file.path(a[output_at], "driver.log") else paste0(a[output_at], ".log")
  con <- tryCatch(suppressWarnings(file(log, "at")), error = function(e) NULL)
  if (is.null(con)) { cat("REFUSE log_unavailable\n"); quit(status = 1L) }
  sink(con); sink(con, type = "message")
  active <- TRUE; reason <- "driver_error"
  reference_reasons <- paste0("reference_", c("zero_fees_required", "long_only_required", "complete_lots_required", "argmax_required", "flat_opening_required", "fill_only_required"))
  restore <- function() { if (active) { sink(type = "message"); sink(); close(con); active <<- FALSE } }
  on.exit(restore())
  ok <- tryCatch({
    m <- readRDS(a[input_at])
    if (identical(m$outside, FALSE)) restore()
    options(measure.scratch = if (dir.exists(a[output_at])) a[output_at] else dirname(a[output_at]))
    withCallingHandlers(main(a), warning = function(w) {
      if (active) { cat(conditionMessage(w), "\n", file = stderr()); invokeRestart("muffleWarning") }
    }, message = function(m) {
      if (active) { cat(conditionMessage(m), "\n", file = stderr()); invokeRestart("muffleMessage") }
    }); TRUE
  }, error = function(e) { cat(conditionMessage(e), "\n", file = stderr()); if (conditionMessage(e) %in% reference_reasons) reason <<- conditionMessage(e); FALSE })
  restore()
  cat(if (ok) "PASS\n" else paste0("REFUSE ", reason, "\n"))
  if (!ok) quit(status = 1L)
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
    stdout = paste0(result, ".stdout.log"), stderr = paste0(result, ".stderr.log"),
    error_on_status = FALSE, timeout = 1000 * (60 * max_minutes + 10))
  wall <- measure_elapsed(started)
  list(status = child$status, wall_seconds = wall, result_file = result,
       result = if (file.exists(result)) readRDS(result) else NULL)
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
measure_complete <- function(expected, directory) {
  stopifnot(is.data.frame(expected), all(c("cell", "repetition", "file") %in% names(expected)))
  key <- paste(expected$cell, expected$repetition, sep = ":")
  if (!nrow(expected) || anyNA(expected) || anyDuplicated(key) ||
      anyDuplicated(expected$file)) stop("Invalid expected cells or repetitions")
  present <- list.files(directory, pattern = "[.]rds$", full.names = FALSE)
  missing <- setdiff(expected$file, present)
  extra <- setdiff(present, expected$file)
  if (length(missing)) stop("Missing result: ", paste(missing, collapse = ", "))
  if (length(extra)) stop("Unexpected result: ", paste(extra, collapse = ", "))
  paths <- file.path(directory, expected$file)
  if (any(!file_test("-f", paths))) stop("Expected result is not a regular file")
  invisible(paths)
}
