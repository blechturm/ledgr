# Inspect current R values. Reuse the synthetic WS11a audit, never the user's stores.
# Rscript --vanilla /absolute/path/to/probe_fields.R with ledgr installed.
Sys.setenv(TZ = "UTC", LEDGR_INTERNAL_DEBUG = "1")
suppressPackageStartupMessages(library(ledgr))
set.seed(12L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
src <- readLines(file.path(here, "../../audit/ws11a/json/probe.R"), encoding = "UTF-8")
stopifnot(grepl("make_facts <-", src[71]), grepl("ledgr_run_info", src[170]))
take <- function(i) eval(parse(text = src[i]), envir = .GlobalEnv)
observe <- function(label, expr) force(expr)
n <- 12L
declared <- full <- TRUE
take(c(71:84, 86:106))
close(bt)
take(c(139:140, 143:144, 149:151, 158:166, 170))
obj <- ledgr_business_objective(ledgr_objective_min_trades(1))
wf2 <- ledgr_walk_forward_open(s, wf$session_id)
run <- ledgr_run_open(s, "single")
featured <- ledgr_experiment(s, rule, features = ledgr_feature_map(sma = ledgr_ind_sma(2)),
                            opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
pc <- ledgr_precompute_features(featured, grid)
walk_pick <- ledgr_candidate(wf2, fold_seq = 1L, snapshot = s)
out <- list(experiment = ex, plan = ledgr_experiment_plan(ex), config = run$config,
  info = info, listing = ledgr_run_list(s), source = ledgr_run_strategy(s, "single"),
  sweep_source = ledgr_sweep_strategy(s, id), snapshot = ledgr_snapshot_info(s),
  snapshot_list = ledgr_snapshot_list(path), quarantine = ledgr_snapshot_quarantine(s),
  history = ledgr_facts_history(s, "membership", "U"),
  resolved = ledgr_facts_resolve(s, "sessions", "X", bars$ts_utc[5]),
  facts = facts, diagnostics = d, explain = e, live = sw, saved = saved,
  sweep_info = ledgr_sweep_info(saved), sweep_list = ledgr_sweep_list(s),
  picked = pick, key = ledgr_candidate_reproduction_key(pick), promotion = p,
  objective = obj, filter = ledgr_sweep_filter(sw, obj), review = ledgr_sweep_review(sw, rank_by = desc(annualized_return)),
  walk = wf2, scores = scores, walk_pick = walk_pick, precomputed = pc,
  wf_key = ledgr_candidate_reproduction_key(walk_pick),
  scheduled = ledgr_run_info(s, "scheduled"))
close(run)
ledgr_snapshot_close(s)
# Inspect list and attribute names only. Avoid traversal of functions or environments.
paths <- function(x, prefix = "") {
  if (!is.list(x) || is.environment(x) || is.function(x)) return(character())
  a <- attributes(x)
  a <- a[setdiff(names(a), c("names", "row.names", "class", "dim", "dimnames"))]
  z <- if (length(a)) paths(a, paste0(prefix, "@")) else character()
  keys <- names(x)
  for (i in seq_along(x)) {
    key <- if (is.null(keys) || !nzchar(keys[i])) "[]" else keys[i]
    p <- paste0(prefix, if (endsWith(prefix, "@") || !nzchar(prefix)) "" else ".", key)
    if (grepl("(^|_)json$", key)) z <- c(z, p)
    if (is.list(x[[i]])) z <- c(z, paths(x[[i]], p))
  }
  unique(z)
}
cat(R.version.string, "ledgr", as.character(packageVersion("ledgr")), "\n")
for (k in names(out)) cat(k, paste(paths(out[[k]]), collapse = " "), "\n")
for (k in c("source", "info", "picked", "history", "walk", "review"))
  cat(k, "fields", names(out[[k]]), "\n")
cat("feature mapping", names(attr(saved, "candidate_features")), "\n")
cat("run parameters", names(out$config$strategy_params), "\n")
cat("strategy identity", names(attr(saved, "strategy_identity")), "\n")
cat("strategy record", names(out$source$strategy_record), "\n")
cat("completion", names(ledgr:::ledgr_json_read_nested(scores$completion_json[1])), "\n")
cat("metadata", names(ledgr:::ledgr_json_read_nested(out$snapshot$meta_json[1])), "\n")
cat("schedule value", names(out$scheduled$strategy_schedule), "\n")
cat("feature aliases", names(pc$candidate_features$alias_map[[1]]), "\n")
cat("risk plan", names(ledgr:::ledgr_json_read_nested(ex$risk_plan_json)), "\n")
cat("cost plan", names(ledgr:::ledgr_json_read_nested(ex$cost_plan_json)), "\n")
cat("selected", names(p$selected_candidate), "\n")
cat("source sweep", names(p$source_sweep), "\n")
cat("quarantine original", names(ledgr:::ledgr_json_read_nested(out$quarantine$original_row_json[1])), "\n")
cat("quarantine source", names(ledgr:::ledgr_json_read_nested(out$quarantine$provenance_json[1])), "\n")
cat("live fingerprints", typeof(sw$feature_fingerprints[[1]]), "saved", typeof(saved$feature_fingerprints[[1]]), "\n")
for (k in c("config","snapshot","snapshot_list","listing","sweep_info","sweep_list","diagnostics"))
  cat(k, "names", names(out[[k]]), "\n")
cat("feature mapping content", names(pc$candidate_features), "\n")
cat("membership evidence", names(out$history$evidence), "\n")
cat("session evidence", names(out$resolved$evidence), "\n")
cat("provenance", names(sw$provenance[[1]]), "\n")
cat("plan", names(obj), "filter", names(out$filter$metadata$objective), "\n")
cat("schedule config", grep("schedule", names(ledgr:::ledgr_json_read_config(out$scheduled$config_json)), value = TRUE), "\n")
cat("retention", names(attr(sw, "sweep_retention")), "\n")
cat("sweep diagnostic", class(sw$diagnostics[[1]]), names(sw$diagnostics[[1]]), "\n")
cat("empty fingerprint lengths", length(sw$feature_fingerprints[[1]]), length(saved$feature_fingerprints[[1]]), "\n")
