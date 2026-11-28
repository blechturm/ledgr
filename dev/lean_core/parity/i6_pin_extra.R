# LDG-3292 item 6: fresh pin outcomes for the proofs with no gate record,
# taken on the pin library in its own process, from a directory outside any
# ledgr source package:
# - the workloads of i6_extra_workloads.R (plan_parity.R's portable shapes,
#   the rejection-heavy growth witness), in gate form (run_tables(), A0
#   canonical), written to <records>/gate/<id>.rds for oracle_manifest.R and
#   oracle_check.R;
# - the dispatch witness's pin values (i6_dispatch_cases.R): the two
#   workloads' fills and ledgr_strategy_state_view() on the direct and
#   outside-guarantee inputs, to <records>/../dispatch_pin.rds.
#
#   Rscript i6_pin_extra.R --lib=<pin library> --records=<dir> [--workloads=<id,...>] [--dispatch=1]
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
records <- normalizePath(arg("records"), winslash = "/", mustWork = FALSE)
dir.create(file.path(records, "gate"), recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
cat("pin:", origin, "\n")
lean <- new.env(parent = emptyenv())
lean$lean_fold_envelope <- NULL
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
source(file.path(repo, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
source(file.path(repo, "dev/bench/v0_2_3_output_freeze/lib.R"))
source(file.path(repo, "dev/spikes/r_floor/fixture.R"))
source(file.path(here, "prep_fixture.R"))
wd <- tempfile("oracle_candidate_wd_"); dir.create(wd); setwd(wd)
work <- file.path(tempdir(), "oracle_candidate")   # the runner directory name the acceptances' ENV_DB_PATH normalizes
dir.create(work, showWarnings = FALSE)
collect_open <- function(snapshot, db, run_id, exp, ...) {
  sink <- a0_new_sink()
  ok <- a0_run_or_record(close(ledgr::ledgr_run(exp, run_id = run_id, ...)), run_id, sink)
  readers <- if (ok) tryCatch(a0_reader_tables(snapshot, run_id), error = function(e) {
    list(reader_refusal = data.frame(class = class(e)[[1L]], message = conditionMessage(e), stringsAsFactors = FALSE))
  })
  list(run = c(a0_store_tables(db, run_id), readers, list(run_conditions = a0_canon(sink$rows, "run_conditions", "seq"))))
}
collect <- function(db, snapshot_id, run_id, experiment, ...) {
  snapshot <- ledgr::ledgr_snapshot_open(db, snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot))
  collect_open(snapshot, db, run_id, experiment(snapshot), ...)
}
build <- function(name, make) {
  db <- file.path(work, paste0(name, ".duckdb"))
  if (file.exists(db)) unlink(db)
  ledgr::ledgr_snapshot_close(make(db))
  db
}
source(file.path(here, "loop_workloads.R"))
source(file.path(here, "loop_workloads_slice2.R"))
source(file.path(here, "loop_workloads_slice3.R"))
source(file.path(here, "i6_extra_workloads.R"))
escaped <- function(e) list(escaped = list(error = data.frame(class = class(e)[[1L]], message = conditionMessage(e), stringsAsFactors = FALSE)))
ids <- strsplit(arg("workloads", paste(names(i6_extra), collapse = ",")), ",")[[1L]]
for (id in ids) {
  t0 <- proc.time()[["elapsed"]]
  value <- tryCatch(i6_extra[[id]](), error = escaped)
  saveRDS(value, file.path(records, "gate", paste0(id, ".rds")))
  cat(sprintf("%-24s %6.1f s%s\n", id, proc.time()[["elapsed"]] - t0, if (!is.null(value$escaped)) "  (escaped)" else ""))
}
if (identical(arg("dispatch", "0"), "1")) {
  source(file.path(here, "i6_dispatch_cases.R"))
  db <- tempfile(fileext = ".duckdb")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(i6d_bars(), db_path = db, snapshot_id = "dispatch"))
  pin <- list(fills = lapply(i6d_workloads, function(w) NULL), direct = list(), outside = list(), origin = origin)
  for (id in names(i6d_workloads)) pin$fills[[id]] <- i6d_run(db, id, i6d_workloads[[id]])
  view <- get("ledgr_strategy_state_view", envir = ns)
  for (id in names(i6d_direct)) pin$direct[[id]] <- i6d_caught(view(i6d_direct[[id]]))
  for (id in names(i6d_outside)) pin$outside[[id]] <- i6d_caught(view(i6d_outside[[id]]))
  saveRDS(pin, file.path(dirname(records), "dispatch_pin.rds"))
  cat("dispatch pin values written\n")
}
cat("PIN EXTRA DONE\n")
