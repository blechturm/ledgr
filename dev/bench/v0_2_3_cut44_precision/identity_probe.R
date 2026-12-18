# Cut 44, LDG-3347: the identities of one fixed scenario under one build, so
# that two builds can be set side by side (decision (5)).
#
#   Rscript identity_probe.R <library> <out csv>
#
# One row per identity: the identity rule, the store fingerprint, a run's
# config_hash, a saved sweep candidate's reproduction key (whole, and each of
# its parts), a walk-forward session's session_id and candidate_key, and the
# reproduction key of a candidate taken from that session. Keys that are
# lists are written as the sha256 of their R serialization. Prices are whole
# numbers and costs are zero, so the two builds execute the same economics
# and only the rule can move an identity.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
.libPaths(c(a[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[1L]], winslash = "/"))))
sha <- function(x) digest::digest(x, algo = "sha256")
rows <- list()
put <- function(name, value) rows[[length(rows) + 1L]] <<- data.frame(identity = name, value = as.character(value), stringsAsFactors = FALSE)

ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5
bars <- data.frame(instrument_id = "AAA", ts_utc = ts, open = 10:15, high = 10:15, low = 10:15, close = 10:15, volume = 1000)
snapshot <- ledgr_snapshot_from_df(bars, snapshot_id = "probe", db_path = tempfile(fileext = ".duckdb"))
put("identity_rule_version", ledgr:::ledgr_identity_rule_version)
put("store_fingerprint", digest::digest(as.character(ledgr:::ledgr_store_current_fingerprint()), algo = "sha256", serialize = FALSE))
put("snapshot_hash", ledgr_snapshot_info(snapshot)$snapshot_hash)

sized <- function(ctx, params) c(AAA = params$qty)
exp <- ledgr_experiment(snapshot, sized, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
bt <- ledgr_run(exp, params = list(qty = 1), run_id = "probe-run", seed = 3L)
put("run.config_identity_rule", bt$config$identity_rule_version)
put("run.config_hash", ledgr:::config_hash(bt$config))
put("run.final_equity", sprintf("%.17g", utils::tail(ledgr_results(bt, "equity")$equity, 1L)))
close(bt)

sweep <- ledgr_sweep(exp, ledgr_grid_named(one = list(strategy = list(qty = 1))), seed = 4L)
ledgr_sweep_save(sweep, snapshot, sweep_id = "probe-sweep")
candidate <- ledgr_candidate(ledgr_sweep_open(snapshot, "probe-sweep"), "one")
key <- ledgr:::ledgr_candidate_reproduction_key(candidate)
put("sweep.reproduction_key", sha(key))
if (is.list(key)) for (part in names(key)) put(paste0("sweep.reproduction_key.", part), sha(key[[part]]))

fixed <- function(ctx, params) c(AAA = 1)
exp_wf <- ledgr_experiment(snapshot, fixed, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
folds <- ledgr_folds_rolling("2020-01-01", "2020-01-07", train_window = "3 days", test_window = "3 days")
wf <- ledgr_walk_forward(exp_wf, data.frame(row.names = 1), folds, ledgr_rule_argmax("annualized_return"), seed = 12L)
put("walk_forward.session_id", wf$session_id)
put("walk_forward.candidate_key", paste(unique(wf$scores$candidate_key), collapse = ";"))
put("walk_forward.test_run_config_hash", ledgr:::config_hash(wf$test_runs[[1L]]$config))
wf_key <- ledgr:::ledgr_candidate_reproduction_key(ledgr_candidate(wf, 1L))
put("walk_forward.reproduction_key", sha(wf_key))
if (is.list(wf_key)) for (part in names(wf_key)) put(paste0("walk_forward.reproduction_key.", part), sha(wf_key[[part]]))
invisible(lapply(wf$test_runs, close))
ledgr_snapshot_close(snapshot)

out <- do.call(rbind, rows)
utils::write.csv(out, a[[2L]], row.names = FALSE)
cat("IDENTITIES", nrow(out), "\n")
