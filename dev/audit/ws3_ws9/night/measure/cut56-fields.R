# Usage: Rscript --vanilla dev/audit/ws3_ws9/night/measure/cut56-fields.R <lib> <arm> <sweep|walk> <csv-dir> <scratch-dir>
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, a[3] %in% c("sweep", "walk"))
.libPaths(c(a[1], .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
library(ledgr)
stopifnot(!ledgr:::.ledgr_debug)
arm <- a[2]; kind <- a[3]; dest <- a[4]; scratch <- a[5]
dir.create(dest, recursive = TRUE, showWarnings = FALSE)
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
defs <- parse("dev/bench/timing/protocols/cut56-assembly/workloads.R")
needed <- c("assembly_snapshot", "assembly_run", "assembly_check")
for (nm in needed) {
  def <- Filter(function(x) is.call(x) && identical(x[[1]], as.name("<-")) &&
                  identical(x[[2]], as.name(nm)), as.list(defs))
  stopifnot(length(def) == 1L)
  eval(def[[1]], envir = .GlobalEnv)
}
# Keep every historical check before the digest assertion, including 46 columns.
b <- as.list(body(assembly_check))
at <- which(vapply(b, identical, logical(1),
                  quote(stopifnot(identical(hash, expected[[kind]])))))
stopifnot(length(at) == 1L)
body(assembly_check) <- as.call(c(b[seq_len(at - 1L)],
  list(quote(list(facts = facts, hash = hash, expected = expected[[kind]])))))
emit <- function(x, suffix) {
  # 17 significant decimal digits round-trip every finite binary64 value.
  x[] <- lapply(x, function(y) if (is.double(y)) sprintf("%.17g", y) else y)
  write.csv(x, file.path(dest, paste0(arm, "-", suffix, ".csv")), row.names = FALSE,
            na = "NA", fileEncoding = "UTF-8")
}
main <- function() {
  path <- tempfile(paste0(arm, "-", kind, "-"), tmpdir = scratch, fileext = ".duckdb")
  s <- assembly_snapshot(kind, path)
  on.exit(ledgr_snapshot_close(s))
  v <- assembly_run(s, kind)
  check <- assembly_check(v, kind)
  commit <- readLines(file.path(a[1], "SOURCE_COMMIT.txt"), warn = FALSE)
  stopifnot(length(commit) == 1L)
  emit(data.frame(build = commit, kind = kind, actual_digest = check$hash,
    historical_expected_digest = check$expected, digest_matches = check$hash == check$expected,
    historical_checks_before_digest = TRUE), paste0(kind, "-checks"))
  schema <- function(x) data.frame(position = seq_along(x), column = names(x),
    storage = vapply(x, typeof, ""), class = vapply(x, function(y) paste(class(y), collapse = "/"), ""))
  if (kind == "sweep") {
    emit(data.frame(position = seq_len(nrow(v)), candidate_row = v$candidate_row,
      strategy_n = vapply(v$params, function(p) p$n, integer(1)),
      candidate_id = v$candidate_id, execution_seed = v$execution_seed,
      final_equity = v$final_equity, n_trades = v$n_trades), "sweep")
    emit(schema(v), "sweep-schema")
    emit(data.frame(rows = nrow(v), columns = ncol(v), expected_columns = 46L,
      column_check_passes = ncol(v) == 46L), "sweep-shape")
  } else {
    z <- v$scores
    emit(data.frame(position = seq_len(nrow(z)), z[, c("fold_seq", "window",
      "candidate_label", "candidate_key", "metric_name", "metric_value", "execution_seed")]), "walk-scores")
    emit(data.frame(position = seq_len(nrow(v$folds)), v$folds[, c("fold_seq",
      "selected_candidate_key", "selection_source")]), "walk-folds")
    emit(schema(z), "walk-schema")
    emit(data.frame(position = seq_along(v$test_runs),
      fold_name = if (is.null(names(v$test_runs))) rep(NA_character_, length(v$test_runs)) else names(v$test_runs),
      storage = vapply(v$test_runs, typeof, ""),
      class = vapply(v$test_runs, function(x) paste(class(x), collapse = "/"), "")), "walk-handles")
  }
  # Native vectors support an exact, type-aware comparison outside CSV formatting.
  saveRDS(check$facts, file.path(scratch, paste0(arm, "-", kind, "-facts.rds")))
  cat(arm, kind, "historical pre-digest checks passed; fields recorded\n")
}
main()
