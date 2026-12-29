# Parity port, pin outcomes: run the pin's crossover workloads on an installed
# build through public readers and list every difference from the outcomes
# recorded on the pin (7f65733f, the old fold engine at the switch).
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port.R <ledgr library> <repository root> <pin outcomes dir> <out dir> [workload,...]
#
# <pin outcomes dir> holds gate/<workload>.rds, recorded outside the
# repository. The recorded runner (dev/lean_core/parity/oracle_candidate.R)
# no longer starts: it sources two test helpers that the test rebuild
# removed. It is left as recorded. This port covers the five crossover
# workloads, whose recipe (oracle_candidate.R, crossover_exp) needs only the
# shared fixture; the other 230 recorded workloads are not ported here.
# It lists; it does not gate and accepts nothing. Serial, disposable stores
# in tempdir(), about two minutes for all five. Writes pin_port_<build>_runs.csv,
# pin_port_<build>.csv, pin_port_<build>_kinds.csv and pin_port_<build>_stages.csv.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 4L)
lib <- normalizePath(a[[1L]], winslash = "/"); root <- normalizePath(a[[2L]], winslash = "/")
records <- normalizePath(a[[3L]], winslash = "/"); out_dir <- a[[4L]]
stopifnot(dir.exists(out_dir), dir.exists(file.path(records, "gate")))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
source(file.path(here, "compare.R"))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
source(file.path(root, "dev/spikes/r_floor/fixture.R"))
shapes <- list(crossover_3x40 = c(3L, 40L), crossover_10x300 = c(10L, 300L), crossover_10x7200 = c(10L, 7200L),
  crossover_20x23400 = c(20L, 23400L), crossover_500x1260 = c(500L, 1260L))
ids <- if (length(a) >= 5L) strsplit(a[[5L]], ",", fixed = TRUE)[[1L]] else names(shapes)
stopifnot(all(ids %in% names(shapes)))

# The recorded recipe, unchanged: oracle_candidate.R's crossover_exp.
run_case <- function(id) {
  shape <- shapes[[id]]
  path <- tempfile(fileext = ".duckdb", tmpdir = out_dir)
  snapshot <- attempt(ledgr_snapshot_from_df(r_floor_fixture(shape[[1L]], shape[[2L]])$bars, db_path = path,
    snapshot_id = id, price_basis = "split_adjusted"))
  if (refused(snapshot)) return(list(stage = "snapshot", error = snapshot))
  on.exit({ try(ledgr_snapshot_close(snapshot), silent = TRUE); unlink(c(path, paste0(path, ".wal"))) }, add = TRUE)
  strategy <- r_floor_transition
  environment(strategy) <- asNamespace("ledgr")
  experiment <- attempt(ledgr_experiment(snapshot, strategy,
    features = ledgr_feature_map(fast = ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
      slow = ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L)),
    opening = ledgr_opening(cash = 1e7), cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_none(),
    asset_state = list(above = FALSE, usable = FALSE)))
  if (refused(experiment)) return(list(stage = "experiment", error = experiment))
  warnings <- character()
  bt <- attempt(withCallingHandlers(ledgr_run(experiment, run_id = "lp-crossover", seed = 20260530L),
    warning = function(w) { warnings <<- c(warnings, conditionMessage(w)); invokeRestart("muffleWarning") }))
  if (refused(bt)) return(list(stage = "run", error = bt))
  on.exit(try(close(bt), silent = TRUE), add = TRUE, after = FALSE)
  read <- function(what) attempt(as.data.frame(ledgr_results(bt, what)))
  list(stage = "done", warnings = warnings, tables = list(fills = read("fills"), trades = read("trades"),
    equity_curve = read("equity"), ledger_events = read("ledger"), run_diagnostics = read("diagnostics")))
}
# The pin's recorded run_diagnostics is the logical trace (its certified
# pairs are recorded a second time in run_diagnostic_implicit, which is not
# compared). Both sides in diagnostic sequence order.
in_sequence <- function(d) if (is.data.frame(d) && nrow(d)) d[order(as.numeric(d$diagnostic_seq)), , drop = FALSE] else d

rows <- list(); runs <- list(); stages <- list()
for (id in ids) {
  started <- as.numeric(Sys.time())
  oracle <- readRDS(file.path(records, "gate", paste0(id, ".rds")))$run
  result <- run_case(id)
  last <- function(x) if (is.data.frame(x) && nrow(x)) show(reread(utils::tail(x$equity, 1L), 1)) else NA_character_
  if (result$stage != "done") {
    runs[[id]] <- data.frame(case = id, outcome = paste("stops at", result$stage), detail = substr(unclass(result$error), 1L, 300L),
      fills_pin = nrow(oracle$fills), fills_now = NA_integer_, final_equity_pin = last(oracle$equity_curve), final_equity_now = NA_character_,
      warnings_pin = nrow(oracle$run_conditions), warnings_now = NA_integer_, stringsAsFactors = FALSE)
    cat(id, ": stops at ", result$stage, "\n", sep = ""); next
  }
  now <- result$tables
  runs[[id]] <- data.frame(case = id, outcome = "ran", detail = "", fills_pin = nrow(oracle$fills),
    fills_now = if (is.data.frame(now$fills)) nrow(now$fills) else NA_integer_,
    final_equity_pin = last(oracle$equity_curve), final_equity_now = last(now$equity_curve),
    warnings_pin = nrow(oracle$run_conditions), warnings_now = length(result$warnings), stringsAsFactors = FALSE)
  for (table in c("fills", "trades", "equity_curve", "ledger_events")) rows[[length(rows) + 1L]] <- compare_table(id, table, oracle[[table]], now[[table]])
  for (table in setdiff(names(oracle), c("fills", "trades", "equity_curve", "ledger_events", "run_diagnostics", "run_conditions"))) {
    rows[[length(rows) + 1L]] <- compare_table(id, table, oracle[[table]], NULL)
  }
  rows[[length(rows) + 1L]] <- compare_table(id, "run_diagnostics", in_sequence(oracle$run_diagnostics), in_sequence(now$run_diagnostics))
  if (is.data.frame(now$run_diagnostics)) rows[[length(rows) + 1L]] <- compare_decisions(id, oracle$run_diagnostics, now$run_diagnostics)
  stages[[length(stages) + 1L]] <- rbind(stage_counts(id, "pin, stored rows", oracle$run_diagnostics),
    stage_counts(id, "this build, reader", now$run_diagnostics))
  cat(sprintf("%s: ran, %.0f s\n", id, as.numeric(Sys.time()) - started))
}
write <- function(x, suffix) {
  if (is.null(x) || nrow(x) == 0L) return(invisible(NULL))
  x$build <- build
  utils::write.csv(x, file.path(out_dir, sprintf("pin_port_%s%s.csv", build, suffix)), row.names = FALSE, fileEncoding = "UTF-8")
}
runs <- do.call(rbind, runs); rows <- if (length(rows)) do.call(rbind, rows) else data.frame()
write(runs, "_runs"); write(rows, ""); write(do.call(rbind, stages), "_stages")
if (nrow(rows)) write(difference_kinds(rows), "_kinds")
print(runs[c("case", "outcome", "fills_pin", "fills_now", "final_equity_pin", "final_equity_now", "warnings_pin", "warnings_now")], row.names = FALSE, right = FALSE)
if (any(nzchar(runs$detail))) print(runs[nzchar(runs$detail), c("case", "detail")], row.names = FALSE, right = FALSE)
if (nrow(rows)) print(as.data.frame(table(status = sub("keys differ.*", "keys differ", rows$status))), row.names = FALSE)
