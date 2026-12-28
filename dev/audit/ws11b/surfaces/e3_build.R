# WS11b surfaces, E3: run the private Sharadar adapter's production entry
# point against the installed Cut 58 baseline.
#
#   Rscript e3_build.R <private-research-root> <private-data-root> <reference-build-state.json> <out-dir>
#
# Installs the adapter (and its private companion) from a copy of its source
# into <out-dir>/adapter-lib, resolving ledgr to the audit library; builds the
# sealed snapshot through the adapter's entry point; writes a private
# build-state JSON (paths, ids) under <out-dir> and prints aggregates only.
# Committed evidence: the printed aggregates (hash equality, counts, timing).
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "common.R"))
args <- commandArgs(TRUE)
stopifnot(length(args) %in% 4:5)
root <- args[[1]]; data_root <- args[[2]]; ref <- jsonlite::read_json(args[[3]], simplifyVector = TRUE)
out <- args[[4]]
# Optional 5th argument: a directory holding an already prepared adapter
# source copy (for a migration probe); the private source is never edited.
adapter_override <- if (length(args) == 5L) args[[5]] else NULL
dir.create(out, recursive = TRUE, showWarnings = FALSE)
lib <- file.path(out, "adapter-lib")
src <- file.path(out, "adapter-src")
dir.create(lib, showWarnings = FALSE); dir.create(src, showWarnings = FALSE)
for (p in c("ledgr.universe", "ledgr.sharadar")) {
  if (!dir.exists(file.path(lib, p))) {
    if (identical(p, "ledgr.sharadar") && !is.null(adapter_override)) {
      from <- file.path(adapter_override, p)
    } else {
      unlink(file.path(src, p), recursive = TRUE)
      stopifnot(file.copy(file.path(root, "packages", p), src, recursive = TRUE))
      from <- file.path(src, p)
    }
    utils::install.packages(from, repos = NULL, type = "source", lib = lib, quiet = TRUE)
  }
}
note("e3_build", "adapter source", if (is.null(adapter_override)) "unchanged private source" else "migrated scratch copy")
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr.sharadar))
note("e3_build", "ledgr resolved to audit lib", startsWith(normalizePath(find.package("ledgr"), winslash = "/"), "E:/ledgr-tmp/ws11b/lib"))
note("e3_build", "adapter Imports ledgr floor", utils::packageDescription("ledgr.sharadar")$Imports)

Sys.setenv(SHARADAR_DATA_ROOT = data_root)
lake <- sharadar_connect_lake(file.path(data_root, "lake", "ledgr-research.duckdb"),
                              read_only = TRUE, require_sentinel = TRUE)
# The adapter writes only beneath a sentinel-marked private root; use a
# scratch root so nothing is written to the shared private data root.
scratch_root <- file.path(out, "data-root")
dir.create(scratch_root, showWarnings = FALSE)
file.create(file.path(scratch_root, ".ledgr-sharadar-private-root"))
Sys.setenv(SHARADAR_DATA_ROOT = normalizePath(scratch_root, winslash = "/"))
snapshot_path <- file.path(normalizePath(scratch_root, winslash = "/"), "sharadar.duckdb")
if (file.exists(snapshot_path)) stop("Snapshot already exists; use a new <out-dir>.", call. = FALSE)
t0 <- clock()
built <- tryCatch(
  sharadar_ledgr_snapshot(lake, ref$canonical_build_id, as.Date("1998-01-02"), as.Date("2026-09-04"), snapshot_path),
  error = function(e) e)
DBI::dbDisconnect(lake, shutdown = TRUE)
note("e3_build", "adapter entry point outcome", if (inherits(built, "error")) paste(class(built), collapse = "/") else "ok")
if (inherits(built, "error")) {
  writeLines(conditionMessage(built), file.path(out, "private-build-error.txt"))
  flush_notes(file.path(out, "e3_build_notes.csv"))
  quit(status = 1L)
}
note("e3_build", "build seconds", round(clock() - t0))
info <- ledgr_snapshot_info(built)
note("e3_build", "snapshot status", info$status)
note("e3_build", "snapshot hash equals the Cut 57 candidate build", identical(info$snapshot_hash[[1]], ref$snapshot_hash))
id <- built$snapshot_id
ledgr_snapshot_close(built)
t1 <- clock()
reopened <- ledgr_snapshot_open(snapshot_path, id, verify = TRUE)
note("e3_build", "reopen with verify seconds", round(clock() - t1, 1))
note("e3_build", "reopened hash identical", identical(ledgr_snapshot_info(reopened)$snapshot_hash[[1]], info$snapshot_hash[[1]]))
ledgr_snapshot_close(reopened)
jsonlite::write_json(list(snapshot_path = snapshot_path, snapshot_id = id,
                          snapshot_hash = info$snapshot_hash[[1]], universe_id = ref$universe_id),
                     file.path(out, "build-state.json"), auto_unbox = TRUE, pretty = TRUE)
flush_notes(file.path(out, "e3_build_notes.csv"))
