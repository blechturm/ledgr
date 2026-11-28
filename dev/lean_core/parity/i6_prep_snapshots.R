# LDG-3292 item 6, preparation family: the recorded captures' snapshots,
# rebuilt in the switched package's store format. The pin's snapshot stores
# (ledgr_lean_core_work, schema 125) are refused by the candidate (an older
# store format; store schema 126, Cut 28), so each capture's snapshot is
# rebuilt here from the same fixture builder and inputs the recorder used
# (recorder/run.R: lc_prep_fixture, ws16_momentum_snapshot,
# lc_prep_intraday_snapshot) and must carry the captured snapshot_hash
# (snapshot content identity is unchanged by the switch, rule 5).
#
#   Rscript i6_prep_snapshots.R --lib=<candidate library> --captures=<rds,...> --out=<dir>
#
# Writes <out>/<capture>.duckdb and <out>/snapshots.csv (capture,
# snapshot_id, captured and rebuilt snapshot_hash, match); exits 1 on a
# mismatch.
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  assign("ps", list(lib = normalizePath(a("lib"), winslash = "/", mustWork = TRUE),
                    captures = strsplit(a("captures"), ",")[[1L]], out = a("out")), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
.libPaths(c(ps$lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
cat("candidate:", getNamespaceInfo("ledgr", "path"), "\n")
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
source(file.path(repo, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
source(file.path(here, "prep_fixture.R"))
for (f in c("capture.R", "compare.R", "replay.R")) sys.source(file.path(here, "..", "recorder", f), envir = globalenv())
dir.create(ps$out, recursive = TRUE, showWarnings = FALSE)
build <- function(name, db) {
  if (identical(name, "prep_fixture")) return(lc_prep_fixture(db)$snapshot)
  m <- regmatches(name, regexec("^prep_500x([0-9]+)$", name))[[1L]]
  if (length(m)) return(ws16_momentum_snapshot(500L, as.integer(m[[2L]]), db, sprintf("lc_prep_500x%s", m[[2L]])))
  shapes <- list(prep_intraday_1x100k = c(1L, 1290L), prep_intraday_5x100k = c(5L, 1290L), prep_intraday_20x50k = c(20L, 645L))
  if (!is.null(shapes[[name]])) {
    d <- shapes[[name]]
    return(lc_prep_intraday_snapshot(d[[1L]], d[[2L]], db, sprintf("lc_prep_intraday_%dx%d", d[[1L]], d[[2L]])))
  }
  stop("no snapshot builder for capture ", name, call. = FALSE)
}
rows <- list()
for (path in ps$captures) {
  name <- sub("[.]rds$", "", basename(path))
  cap <- lc_read_capture(path)
  recs <- split(seq_along(cap$records), vapply(cap$records, `[[`, "", "boundary"))
  s <- lc_part(lc_thaw(cap$records[[recs$substrate[[1L]]]]$input, cap$store), "arg:")
  h <- lc_part(lc_thaw(cap$records[[recs$hydrate[[1L]]]]$input, cap$store), "arg:")
  rm(cap); invisible(gc())
  db <- file.path(ps$out, paste0(name, ".duckdb"))
  if (file.exists(db)) unlink(db)
  t0 <- proc.time()[["elapsed"]]
  set.seed(1L)   # as the recorder (lc_capture_workload) before each workload
  snap <- build(name, db)
  ledgr::ledgr_snapshot_close(snap)
  snap <- ledgr::ledgr_snapshot_open(db, h$snapshot$snapshot_id, verify = TRUE)
  hash <- ns$ledgr_precompute_snapshot_meta(snap)$snapshot_hash
  ledgr::ledgr_snapshot_close(snap)
  rows[[name]] <- data.frame(capture = name, snapshot_id = h$snapshot$snapshot_id, captured_hash = s$snapshot_hash,
                             rebuilt_hash = hash, match = identical(hash, s$snapshot_hash), stringsAsFactors = FALSE)
  cat(sprintf("%s: %s, hash %s, %.0f s\n", name, h$snapshot$snapshot_id, if (rows[[name]]$match) "matches" else "DIFFERS",
              proc.time()[["elapsed"]] - t0))
}
out <- do.call(rbind, rows)
utils::write.csv(out, file.path(ps$out, "snapshots.csv"), row.names = FALSE)
if (!all(out$match)) quit(save = "no", status = 1L)
cat("SNAPSHOTS OK\n")
