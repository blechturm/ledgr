# LDG-3292 item 6: the batch-one and normal-bound proofs (and the planner
# reach count) on the installed switched package. Adapted from
# oracle_candidate.R (its setup and workload definitions, copied): every
# listed workload runs under one fold probe carrying the seam seed's
# observation points (a)-(d) (i6_points.R, i6_probe_core.R), and its tables
# are written as oracle_check.R reads candidate outputs
# (<out>/gate/<workload>_lean.rds), to be compared with the pin's records
# under the frozen O1 acceptances.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript i6_bound.R --lib=<installed switched library>
#     --out=<dir> --workloads=<id,...> [--bound=<n>] [--control=<name>]
#     [--fault=first|middle|final|before_append --fault-k=<n>] [--mutate=nonfill_block_unsplit]
#     [--plan-count=1] [--tag=<name>]
#
# --bound=1: batch one (the replaced `bound <- 65536L`); omitted: the normal
# bound, observed (no replacement). --control and --fault are the (c)/(d)
# controls and the terminal faults (CW-5); --mutate a product mutation
# (ledgr_test_mutate) before the probe. --plan-count=1 counts the
# planner's (ledgr_plan_pulse) calls in the parent, a pass-through S1 wrapper.
# Writes <out>/points_<tag>_debug<d>.csv (one row per workload) and exits 1
# when a point check fails (always 0 with --control, --fault or --mutate:
# their verdicts are the controls driver's).
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
out <- normalizePath(arg("out"), winslash = "/", mustWork = FALSE)
dir.create(file.path(out, "gate"), recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, ", not ", lib, call. = FALSE)
debug <- isTRUE(get(".ledgr_debug", envir = ns))
cat(sprintf("candidate: %s; observed debug mode: %s\n", origin, debug))
lean <- new.env(parent = emptyenv())
lean$lean_fold_envelope <- NULL

repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
source(file.path(repo, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
source(file.path(repo, "dev/bench/v0_2_3_output_freeze/lib.R"))
source(file.path(repo, "dev/spikes/r_floor/fixture.R"))
source(file.path(here, "prep_fixture.R"))
wd <- tempfile("oracle_candidate_wd_"); dir.create(wd); setwd(wd)
# The work directory keeps oracle_candidate's name: the frozen acceptances'
# environment item (ENV_DB_PATH) normalizes Rtmp<id>/oracle_candidate/.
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
source(file.path(here, "i6_extra_workloads.R"))   # plan_parity's portable shapes and the rejection-heavy witness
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
), i6_extra, loop_constructed, loop_witnesses, loop_slice2, loop_slice3, loop_slice4, loop_slice5, loop_overflow, loop_features)
source(file.path(here, "i6_points.R"))
all_ids <- c(names(a0_workloads), names(extra))
ids <- strsplit(arg("workloads") %||% stop("--workloads= is required", call. = FALSE), ",")[[1L]]
if (length(bad <- setdiff(ids, all_ids))) stop("unknown workload(s): ", paste(bad, collapse = ", "), call. = FALSE)
run_base <- function(id) if (id %in% names(a0_workloads)) a0_run_workload(id, work)$tables else extra[[id]]()

opts <- list(bound = if (!is.null(arg("bound"))) as.integer(arg("bound")), control = arg("control", ""))
fault <- arg("fault", "")
if (nzchar(fault)) {
  if (!fault %in% c("first", "middle", "final", "before_append")) stop("unknown --fault: ", fault, call. = FALSE)
  opts$fault <- list(kind = if (fault == "before_append") "before_append" else "after_events_append",
                     k = as.integer(arg("fault-k", "1")), label = fault)
}
mutate <- arg("mutate", "")
mutations <- list(
  # the registered variant (loop_parity.R): a captured block written whole, past the bound
  # the retired inert mode's control (loop_inert_mutation.csv, fill_price_ulp):
  # a product change in the normal-bound arm changes its output
  fill_price_ulp = list(name = "ledgr_fold_envelope_plain", replace = list(list(where = "loop_publish",
    old = quote(ca <- ledgr_facts_rows(facts_state)),
    new = list(quote(ca <- ledgr_facts_rows(facts_state)), quote(if (nf > 0L) fl$price[[1L]] <<- fl$price[[1L]] * (1 + .Machine$double.eps)))))),
  nonfill_block_unsplit = list(name = "ledgr_facts_emit_ca", replace = list(list(old = quote(e <- min(last, cur + bound - 1L)), new = quote(e <- last)))),
  # the growth witness's control: at each growth of the rejection record the
  # last two used rows are swapped (the prefix's order broken at growth)
  rejection_order_swapped_at_growth = list(name = "ledgr_fold_envelope_plain", replace = list(list(where = "p4_apply",
    old = quote(rj <<- grow(rj, rcap)),
    new = list(quote(rj <<- grow(rj, rcap)), quote(rj <<- lapply(rj, function(v) { v[c(nrj - 1L, nrj)] <- v[c(nrj, nrj - 1L)]; v })))))))
if (nzchar(mutate)) {
  if (is.null(mutations[[mutate]])) stop("unknown --mutate: ", mutate, call. = FALSE)
  opts$mutate <- mutations[[mutate]]
}
opts$registered <- arg("registered", "")   # a registered loop_parity.R fault rehosted at its site (i6_probe_core.R ip_registered)
opts$growth <- identical(arg("growth", "0"), "1")   # the rejection record's growth witness (i6_points.R)
tag <- arg("tag", if (is.null(opts$bound)) "normal" else paste0("bound", opts$bound))
plan_count <- identical(arg("plan-count", "0"), "1")
plan_calls <- 0L
if (plan_count) local({
  inner <- get("ledgr_plan_pulse", envir = ns)
  ip_rebind(ns, "ledgr_plan_pulse", function(...) { plan_calls <<- plan_calls + 1L; inner(...) })
})
escaped <- function(e) list(escaped = list(error = data.frame(class = class(e)[[1L]], message = conditionMessage(e), stringsAsFactors = FALSE)))
rows <- list()
for (id in ids) {
  entry_rng <- loop_entry_rng[[id]] %||% function() NULL
  entry_rng()
  t0 <- proc.time()[["elapsed"]]
  plan_calls <- 0L
  r <- tryCatch(i6_run(id, function() run_base(id), opts), error = function(e) {
    list(tables = escaped(e), row = data.frame(workload = id, debug = debug, verdict = "FAIL", problems = paste("escaped:", conditionMessage(e)),
                                              stringsAsFactors = FALSE))
  })
  if (!i6_restored()) { r$row$verdict <- "FAIL"; r$row$problems <- paste(c(if (nzchar(r$row$problems)) r$row$problems, "the probed bindings were not restored"), collapse = "; ") }
  if (!is.null(loop_entry_rng[[id]])) RNGkind("default", "default", "default")
  r$row$plan_calls <- if (plan_count) plan_calls else NA_integer_
  r$row$seconds <- round(proc.time()[["elapsed"]] - t0, 2)
  saveRDS(r$tables, file.path(out, "gate", paste0(id, "_lean.rds")))
  if (isTRUE(opts$growth) && !is.null(r$growth)) saveRDS(r$growth, file.path(out, sprintf("growth_%s_debug%d.rds", id, as.integer(debug))))
  rows[[length(rows) + 1L]] <- r$row
  cat(sprintf("%-34s %-4s entries %s bound %s range<=%s append<=%s oversized %s window %s/%s/%s%s %6.1f s%s\n", id, r$row$verdict,
              r$row$entries %||% NA, r$row$bounds %||% "", r$row$max_range_pulses %||% NA, r$row$max_append_rows %||% NA,
              r$row$oversized_pulses %||% NA, r$row$opens %||% NA, r$row$closes_mark %||% NA, r$row$closes_unwind %||% NA,
              if (plan_count) sprintf(" plan %d", plan_calls) else "", r$row$seconds,
              if (nzchar(r$row$problems %||% "")) paste0("  [", r$row$problems, "]") else ""))
}
all_cols <- unique(unlist(lapply(rows, names)))
pts <- do.call(rbind, lapply(rows, function(x) { for (c in setdiff(all_cols, names(x))) x[[c]] <- NA; x[all_cols] }))
utils::write.csv(pts, file.path(out, sprintf("points_%s_debug%d.csv", tag, as.integer(debug))), row.names = FALSE)
cat(sprintf("POINTS %s: %d workloads, %d OK\n", tag, nrow(pts), sum(pts$verdict == "OK")))
positive <- !nzchar(opts$control) && is.null(opts$fault) && is.null(opts$mutate) && !nzchar(opts$registered)
if (positive && any(pts$verdict != "OK")) quit(save = "no", status = 1L)
