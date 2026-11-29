# The switch's candidate runner (Cut 28, LDG-3292 obligation O1): runs the
# recorded gate workloads on an installed switched package and writes each
# workload's tables as oracle_check.R reads candidate outputs
# (<out>/gate/<workload>_lean.rds). One arm, the package itself: no pin, no
# dev/lean_core loader. The workload definitions are loop_parity.R's; the
# harness they once probed (lw_lean_installed(), the lean_entry seams) is
# reported absent, which is how the pin's recorded arm ran them, except for
# the workloads that read the committed prefix or lower the fill-event
# limit: those run under the seam seed's observation points (a) and (b)
# (oracle_points.R), which replace the retired hooks test-side.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript oracle_candidate.R --lib=<installed switched library>
#     --out=<dir> [--workloads=<id,...>] [--records=<pin outcomes dir>]
#     [--dispositions=<ldg3285 dispositions.csv>]
#
# Without --workloads it runs every workload with a recorded gate output under
# --records (default: none; then the full workload list), less the workloads
# --dispositions retargets or retires. The run works in a
# fresh directory outside any ledgr source package, so sweep workers load the
# installed build; each worker's ledgr origin and debug mode are checked
# against the parent's (oracle_workers.R; until 2026-11-28 only the parent's
# origin was checked). Writes <out>/points_debug<d>.csv (one row per observed
# workload) and <out>/workers_debug<d>.csv (one row per workload that ran
# sweep workers), and exits 1 when a point or worker check fails.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
out <- normalizePath(arg("out"), winslash = "/", mustWork = FALSE)
records <- arg("records", "")
dir.create(file.path(out, "gate"), recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, ", not ", lib, call. = FALSE)
debug <- isTRUE(get(".ledgr_debug", envir = ns))
cat(sprintf("candidate: %s; observed debug mode: %s\n", origin, debug))

# The harness is absent: the workloads' lean-only branches do not run.
lean <- new.env(parent = emptyenv())
lean$lean_fold_envelope <- NULL

repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
source(file.path(repo, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
source(file.path(repo, "dev/bench/v0_2_3_output_freeze/lib.R"))
source(file.path(repo, "dev/spikes/r_floor/fixture.R"))
source(file.path(here, "prep_fixture.R"))
wd <- tempfile("oracle_candidate_wd_"); dir.create(wd); setwd(wd)
work <- file.path(tempdir(), "oracle_candidate")
dir.create(work, showWarnings = FALSE)

collect_open <- function(snapshot, db, run_id, exp, ...) {
  sink <- a0_new_sink()
  ok <- a0_run_or_record(close(ledgr::ledgr_run(exp, run_id = run_id, ...)), run_id, sink)
  readers <- if (ok) tryCatch(a0_reader_tables(snapshot, run_id), error = function(e) {
    list(reader_refusal = data.frame(class = class(e)[[1L]], message = conditionMessage(e), stringsAsFactors = FALSE))
  })
  list(run = c(a0_store_tables(db, run_id), readers,
               list(run_conditions = a0_canon(sink$rows, "run_conditions", "seq"))))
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
crossover_exp <- function(snapshot) {
  strategy <- r_floor_transition
  environment(strategy) <- ns
  ledgr::ledgr_experiment(snapshot, strategy,
    features = ledgr::ledgr_feature_map(
      fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
      slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L)),
    opening = ledgr::ledgr_opening(cash = 1e7), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_none(), asset_state = list(above = FALSE, usable = FALSE))
}
crossover <- function(n_inst, n_days) function() {
  name <- sprintf("crossover_%dx%d", n_inst, n_days)
  db <- build(name, function(db) ledgr::ledgr_snapshot_from_df(r_floor_fixture(n_inst, n_days)$bars, db_path = db,
                                                              snapshot_id = name, price_basis = "split_adjusted"))
  collect(db, name, "lp-crossover", crossover_exp, seed = 20260530L)
}
source(file.path(here, "loop_workloads.R"))
source(file.path(here, "loop_workloads_slice2.R"))
source(file.path(here, "loop_workloads_slice3.R"))
source(file.path(here, "loop_workloads_slice4.R"))
source(file.path(here, "loop_workloads_slice5.R"))
source(file.path(here, "loop_workloads_overflow.R"))
source(file.path(here, "loop_workloads_features.R"))
extra <- c(list(
  crossover_3x40 = crossover(3L, 40L),
  crossover_10x300 = crossover(10L, 300L),
  crossover_10x7200 = crossover(10L, 7200L),
  crossover_20x23400 = crossover(20L, 23400L),
  crossover_500x1260 = crossover(500L, 1260L),
  fill_heavy_500x1260 = function() {
    db <- build("fill", function(db) ledgr::ledgr_snapshot_from_df(ws16_fill_heavy_bars(), db_path = db,
                                                                   snapshot_id = "lp_fill"))
    collect(db, "lp_fill", "lp-fill", ws16_fill_heavy_experiment, seed = 20260530L)
  },
  momentum_40x504 = function() {
    db <- build("momentum", function(db) ws16_momentum_snapshot(40L, 504L, db, "lp_momentum"))
    collect(db, "lp_momentum", "lp-momentum", function(s) ws16_momentum_experiment(s, 63L),
            params = list(lookback = 63L, n = 10L), seed = 1L)
  },
  prep_fixture = function() {
    db <- file.path(work, "prep_fixture.duckdb")
    if (file.exists(db)) unlink(db)
    fx <- lc_prep_fixture(db)
    on.exit(ledgr::ledgr_snapshot_close(fx$snapshot))
    collect_open(fx$snapshot, db, "lp-prep-fixture", fx$exp, seed = 1L,
                 params = utils::modifyList(lc_prep_fixture_params, list(trade = TRUE, lookback = 10L, n = 3L)))
  }
), loop_constructed, loop_witnesses, loop_slice2, loop_slice3, loop_slice4, loop_slice5, loop_overflow, loop_features)
source(file.path(here, "o6_mutate.R"))   # O6: --mutation / --bound (inert without them)
source(file.path(here, "oracle_workers.R"))   # before the points: their restore check reads the counted seat
source(file.path(here, "oracle_points.R"))
all_ids <- c(names(a0_workloads), names(extra))
if (length(bad <- setdiff(o1_observed, all_ids))) stop("observed workload(s) not defined: ", paste(bad, collapse = ", "), call. = FALSE)
recorded <- if (nzchar(records)) sub("[.]rds$", "", list.files(file.path(records, "gate"), pattern = "[.]rds$")) else all_ids
recorded <- recorded[!grepl("__workers$|_lean$", recorded)]
# --dispositions (LDG-3285): a workload whose disposition retargets or retires
# it is not a surviving output and is not run.
dispositions <- arg("dispositions", "")
if (nzchar(dispositions)) {
  disp <- utils::read.csv(dispositions, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
  retired <- disp$id[disp$kind == "workload" & disp$disposition %in% c("retarget", "retire_harness_only")]
  recorded <- setdiff(recorded, retired)
}
ids <- strsplit(arg("workloads", paste(intersect(all_ids, recorded), collapse = ",")), ",")[[1L]]
if (length(bad <- setdiff(ids, all_ids))) stop("unknown workload(s): ", paste(bad, collapse = ", "), call. = FALSE)
run_base <- function(id) {
  if (id %in% names(a0_workloads)) a0_run_workload(id, work)$tables else extra[[id]]()
}
points <- list()
run_tables <- function(id) {
  if (!id %in% o1_observed) return(run_base(id))
  r <- tryCatch(o1_run_observed(id, function() run_base(id)), error = function(e) {
    points[[length(points) + 1L]] <<- data.frame(workload = id, debug = debug, entries = NA_integer_,
      capacity_k = NA_integer_, declared = "", strategy_reads = NA_integer_, reconciliation_reads = NA_integer_, handler_legs_max = NA_integer_,
      branch = NA, verdict = "FAIL", problems = paste("escaped:", conditionMessage(e)), stringsAsFactors = FALSE)
    stop(e)
  })
  if (!o1_restored()) {
    r$row$verdict <- "FAIL"
    r$row$problems <- paste(c(if (nzchar(r$row$problems)) r$row$problems, "the probed bindings were not restored"), collapse = "; ")
  }
  points[[length(points) + 1L]] <<- r$row
  r$tables
}
escaped <- function(e) list(escaped = list(error = data.frame(class = class(e)[[1L]], message = conditionMessage(e),
                                                              stringsAsFactors = FALSE)))
log <- list()
worker_rows <- list()
for (id in ids) {
  entry_rng <- loop_entry_rng[[id]] %||% function() NULL
  entry_rng()
  t0 <- proc.time()[["elapsed"]]
  o1w_begin()
  o6_reset()
  value <- tryCatch(run_tables(id), error = escaped)
  worker_rows[[length(worker_rows) + 1L]] <- o1w_end(id)
  if (!is.null(loop_entry_rng[[id]])) RNGkind("default", "default", "default")
  saveRDS(value, file.path(out, "gate", paste0(id, "_lean.rds")))
  log[[length(log) + 1L]] <- data.frame(workload = id, debug = debug, seconds = round(proc.time()[["elapsed"]] - t0, 2),
    escaped = !is.null(value$escaped), reached = o6_reached(), workers_reached = o1w$reached,
    parent_fold_entries = o1w$parent_entries + if (length(points) && identical(points[[length(points)]]$workload, id)) points[[length(points)]]$entries else 0L)
  cat(sprintf("%-40s %6.1f s%s\n", id, log[[length(log)]]$seconds, if (!is.null(value$escaped)) "  (escaped)" else ""))
}
utils::write.csv(do.call(rbind, log), file.path(out, sprintf("candidate_debug%d.csv", as.integer(debug))), row.names = FALSE)
pts <- do.call(rbind, points)
point_fail <- NROW(pts) > 0L && any(pts$verdict != "OK")
if (NROW(pts)) {
  utils::write.csv(pts, file.path(out, sprintf("points_debug%d.csv", as.integer(debug))), row.names = FALSE)
  cat(sprintf("POINTS: %d observed workloads, %d OK\n", nrow(pts), sum(pts$verdict == "OK")))
  if (point_fail) print(pts[pts$verdict != "OK", c("workload", "problems")], row.names = FALSE)
}
wk <- do.call(rbind, worker_rows)
worker_fail <- NROW(wk) > 0L && any(wk$verdict != "OK")
if (NROW(wk)) {
  utils::write.csv(wk, file.path(out, sprintf("workers_debug%d.csv", as.integer(debug))), row.names = FALSE)
  cat(sprintf("WORKERS: %d workloads ran sweep workers, %d OK\n", nrow(wk), sum(wk$verdict == "OK")))
  if (worker_fail) print(wk[wk$verdict != "OK", c("workload", "problems")], row.names = FALSE)
}
cat("CANDIDATE DONE:", length(ids), "workloads\n")
if (point_fail || worker_fail) quit(save = "no", status = 1L)
