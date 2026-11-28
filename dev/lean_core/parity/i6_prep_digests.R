# LDG-3292 item 6, preparation family: prep_digests.R (LDG-3215) rehosted on
# the installed switched package. Every public ledgr_history_matrix() and
# ledgr_history_frame() call of the request set (prep_fixture.R) on the
# fixture and the three intraday shapes is digested in call order, with its
# function and pulse, on the candidate (the package's own preparation: what
# `--lean` installed before the switch), in one debug mode
# (LEDGR_INTERNAL_DEBUG, observed and recorded).
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript i6_prep_digests.R --lib=<candidate library>
#     --out=<dir> --against=<pin stream dir> --manifest=<recorded prep_digests.csv>
#     [--workloads=id,...]
#
# --against: the pin's streams on 7f65733f (LDG-3283's prep_digests_pin
# step, <id>_reads.csv). Each candidate stream must equal its pin stream call
# by call (function, pulse, digest), and the candidate's manifest row (count,
# first and last pulse, SHA-256 over the call digests) the recorded one.
# Writes <out>/<id>_reads.csv and <out>/prep_digests_debug<d>.csv; exits 1 on
# any difference. All data is simulated.
pd_arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
`%||%` <- function(a, b) if (is.null(a)) b else a
pd_here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
lib <- normalizePath(pd_arg("lib") %||% stop("--lib= is required", call. = FALSE), winslash = "/", mustWork = TRUE)
out <- pd_arg("out") %||% stop("--out= is required", call. = FALSE)
dir.create(out, recursive = TRUE, showWarnings = FALSE)
summary_dir <- pd_arg("summary", out)   # the per-workload verdicts and manifest (the streams stay in --out)
dir.create(summary_dir, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
debug <- isTRUE(get(".ledgr_debug", envir = ns))
cat(sprintf("candidate %s, observed debug %s\n", origin, debug))
source(file.path(pd_here, "prep_fixture.R"))
work <- file.path(tempdir(), "i6_prep_digests")
dir.create(work, showWarnings = FALSE)

pd_intraday <- function(n_inst, n_days) function() {
  id <- sprintf("lc_prep_intraday_%dx%d", n_inst, n_days)
  db <- file.path(work, paste0("digests_", id, ".duckdb"))
  if (file.exists(db)) unlink(db)
  ledgr::ledgr_snapshot_close(lc_prep_intraday_snapshot(n_inst, n_days, db, id))
  snapshot <- ledgr::ledgr_snapshot_open(db, id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot))
  close(ledgr::ledgr_run(lc_prep_intraday_experiment(snapshot), params = lc_prep_intraday_params,
                         run_id = "lc-prep", seed = 1L))
}
pd_workloads <- list(
  prep_fixture = function() {
    db <- file.path(work, "digests_prep_fixture.duckdb")
    if (file.exists(db)) unlink(db)
    fx <- lc_prep_fixture(db)
    on.exit(ledgr::ledgr_snapshot_close(fx$snapshot))
    close(ledgr::ledgr_run(fx$exp, params = lc_prep_fixture_params, run_id = "lc-prep-fixture", seed = 1L))
  },
  prep_intraday_1x100k = pd_intraday(1L, 1290L),
  prep_intraday_5x100k = pd_intraday(5L, 1290L),
  prep_intraday_20x50k = pd_intraday(20L, 645L)
)
pd_digest <- function(x) digest::digest(serialize(x, NULL, version = 2L)[-seq_len(14L)], algo = "sha256", serialize = FALSE)
pd_stream <- function(id) {
  rec <- new.env()
  rec$fn <- rec$ts <- rec$digest <- character()
  rec$inside <- FALSE
  fns <- c("ledgr_history_matrix", "ledgr_history_frame")
  originals <- mget(fns, envir = ns)
  for (name in fns) local({
    orig <- originals[[name]]
    fn <- name
    wrapped <- function(ctx, ...) {
      if (rec$inside) return(orig(ctx, ...))
      rec$inside <- TRUE
      on.exit(rec$inside <- FALSE)
      res <- orig(ctx, ...)
      rec$fn <- c(rec$fn, fn)
      rec$ts <- c(rec$ts, ctx$ts_utc)
      rec$digest <- c(rec$digest, pd_digest(res))
      res
    }
    unlockBinding(fn, ns); assign(fn, wrapped, envir = ns); lockBinding(fn, ns)
  })
  on.exit(for (fn in fns) { unlockBinding(fn, ns); assign(fn, originals[[fn]], envir = ns); lockBinding(fn, ns) })
  pd_workloads[[id]]()
  data.frame(call = seq_along(rec$fn), fn = rec$fn, ts_utc = rec$ts, digest = rec$digest)
}
ids <- strsplit(pd_arg("workloads", paste(names(pd_workloads), collapse = ",")), ",")[[1L]]
against <- pd_arg("against") %||% stop("--against= is required", call. = FALSE)
manifest <- utils::read.csv(pd_arg("manifest") %||% stop("--manifest= is required", call. = FALSE), stringsAsFactors = FALSE)
rows <- list(); verdicts <- list()
for (id in ids) {
  t0 <- proc.time()[["elapsed"]]
  s <- pd_stream(id)
  utils::write.csv(s, file.path(out, paste0(id, "_reads_debug", as.integer(debug), ".csv")), row.names = FALSE)
  for (fn in c("all", unique(s$fn))) {
    k <- if (fn == "all") s else s[s$fn == fn, ]
    rows[[paste(id, fn)]] <- data.frame(workload = id, fn = fn, calls = nrow(k), first_ts = k$ts_utc[[1L]], last_ts = k$ts_utc[[nrow(k)]],
      sha256 = digest::digest(paste(k$digest, collapse = "\n"), algo = "sha256", serialize = FALSE), stringsAsFactors = FALSE)
  }
  ref <- utils::read.csv(file.path(against, paste0(id, "_reads.csv")), colClasses = "character")
  ref$call <- as.integer(ref$call)
  bad <- if (nrow(ref) != nrow(s)) seq_len(max(nrow(ref), nrow(s))) else which(ref$fn != s$fn | ref$ts_utc != s$ts_utc | ref$digest != s$digest)
  mine <- do.call(rbind, rows[startsWith(names(rows), paste0(id, " "))])
  rec_m <- manifest[manifest$workload == id, ]
  man_ok <- nrow(rec_m) == nrow(mine) && all(mine$calls == rec_m$calls[match(mine$fn, rec_m$fn)]) &&
    all(mine$sha256 == rec_m$sha256[match(mine$fn, rec_m$fn)]) && all(mine$first_ts == rec_m$first_ts[match(mine$fn, rec_m$fn)]) &&
    all(mine$last_ts == rec_m$last_ts[match(mine$fn, rec_m$fn)])
  verdicts[[id]] <- data.frame(workload = id, debug = as.integer(debug), reads = nrow(s), pin_reads = nrow(ref),
    differing_reads = length(bad), first_difference = if (length(bad)) bad[[1L]] else NA_integer_, manifest_match = man_ok,
    verdict = if (!length(bad) && man_ok) "identical" else "DIFFERENT", seconds = round(proc.time()[["elapsed"]] - t0), stringsAsFactors = FALSE)
  cat(sprintf("%s: %d reads in %.0fs; %s\n", id, nrow(s), proc.time()[["elapsed"]] - t0, verdicts[[id]]$verdict))
}
res <- do.call(rbind, verdicts)
utils::write.csv(do.call(rbind, rows), file.path(summary_dir, sprintf("prep_digests_manifest_debug%d.csv", as.integer(debug))), row.names = FALSE)
utils::write.csv(res, file.path(summary_dir, sprintf("prep_digests_debug%d.csv", as.integer(debug))), row.names = FALSE)
print(res, row.names = FALSE)
if (any(res$verdict != "identical")) quit(save = "no", status = 1L)
cat("DIGESTS IDENTICAL\n")
