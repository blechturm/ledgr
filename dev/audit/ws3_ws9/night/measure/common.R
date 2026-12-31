# Usage: source("dev/audit/ws3_ws9/night/measure/common.R") from the checkout root.
# Shared helpers only; sourcing this file starts no work and loads no ledgr build.
# Dispatch is synchronous: only one workload runs at a time. Idle R supervisors
# implement the requested fresh-process dispatch and existing guard; unrelated
# sessions are expected on the shared machine and do not block preparation.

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
  if (!is.finite(max_minutes) || max_minutes <= 0 || max_minutes > 2) {
    stop("A worker must have a positive time limit of at most two minutes")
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
       result = if (file.exists(result)) measure_read_rds(result) else NULL)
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
measure_complete <- function(expected, directory, verify_digest = TRUE) {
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
  for (path in paths) measure_read_rds(path, verify_digest)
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
