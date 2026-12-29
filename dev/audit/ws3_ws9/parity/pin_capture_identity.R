# Usage: Rscript --vanilla pin_capture_identity.R <library> <identity-inputs.json> <pin-source> <fresh-out> <old|new>
# Separate process per build. Every package call below is exported. Component
# hashes are projected from the public experiment constructor, using the exact
# recorded component payloads; its snapshot/hold strategy are ancillary and
# are never used to claim a snapshot or strategy identity reconstruction.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, a[[5L]] %in% c("old", "new"), !dir.exists(a[[4L]]))
lib <- normalizePath(a[[1L]], winslash = "/")
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), paste0(lib, "/ledgr")))
out <- a[[4L]]
stopifnot(startsWith(out, "E:/ledgr-tmp/pin-port-all/"))
dir.create(out, recursive = TRUE)
inputs <- jsonlite::read_json(a[[2L]], simplifyVector = FALSE)
repo <- normalizePath(a[[3L]], winslash = "/")
work <- out
runner <- parse(file.path(repo, "dev/lean_core/parity/loop_parity.R"))
for (expr in runner) if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
  identical(expr[[2L]], as.name("build"))) eval(expr, globalenv())
defs <- parse(file.path(repo, "dev/lean_core/parity/loop_workloads_slice3.R"))
for (expr in defs) if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
  as.character(expr[[2L]]) %in% c("s3_dates", "s3_close_values", "s3_closes", "s3_snapshot")) eval(expr, globalenv())
db <- s3_snapshot("s3_sched_sweep", s3_closes(list(B = 8:14)))
snapshot <- ledgr_snapshot_open(db, "s3_sched_sweep", verify = TRUE)
hold <- function(ctx, params) ctx$hold()
cost_from <- function(p) {
  if (p$type_id == "zero") return(ledgr_cost_zero())
  step <- function(s) switch(s$type_id,
    spread_bps = ledgr_cost_spread_bps(s$args$bps), fixed_fee = ledgr_cost_fixed_fee(s$args$amount),
    notional_bps_fee = ledgr_cost_notional_bps_fee(s$args$bps), stop("Unsupported recorded cost step"))
  if (p$type_id == "chain") return(do.call(ledgr_cost_chain, lapply(p$steps, step)))
  step(p)
}
risk_from <- function(p) {
  if (p$type_id == "none") return(ledgr_risk_none())
  step <- function(s) {
    if (s$type_id == "long_only") return(ledgr_risk_long_only())
    stopifnot(s$type_id == "max_weight")
    w <- s$args$max_weight
    if (is.list(w)) { stopifnot(w$kind == "param_ref"); w <- ledgr_param(w$name) }
    ledgr_risk_max_weight(w)
  }
  do.call(ledgr_risk_chain, lapply(p$steps, step))
}
metric_from <- function(p) {
  rf <- do.call(ledgr_risk_free_rate, p$risk_free_rate)
  cal <- do.call(ledgr_calendar, p$calendar[c("trading_days_per_year", "bars_per_day", "label", "source")])
  ledgr_metric_context(risk_free_rate = rf, calendar = cal, benchmark = p$benchmark, market_factor = p$market_factor, mar = p$mar)
}
plain <- function(x) {
  if (is.list(x)) return(lapply(x, plain))
  attributes(x) <- NULL
  x
}
same <- function(x, y) identical(jsonlite::toJSON(plain(x), auto_unbox = TRUE, null = "null", digits = NA),
  jsonlite::toJSON(plain(y), auto_unbox = TRUE, null = "null", digits = NA))
e0 <- ledgr_experiment(snapshot, hold, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
sw0 <- ledgr_sweep(e0, ledgr_grid_named(probe = list(strategy = list())), workers = 1L)
result <- list()
add <- function(r, field, actual, expected, method) {
  result[[length(result) + 1L]] <<- data.frame(workload = r$workload, path = r$path, field = field,
    build = a[[5L]], equal = same(actual, expected),
    actual = as.character(jsonlite::toJSON(plain(actual), auto_unbox = TRUE, null = "null", digits = NA)),
    expected = as.character(jsonlite::toJSON(plain(expected), auto_unbox = TRUE, null = "null", digits = NA)), method = method)
  write.csv(do.call(rbind, result), file.path(out, "identity_recomputed.csv"), row.names = FALSE)
}
for (r in inputs) {
  recorded <- r$old
  expected <- r[[a[[5L]]]]
  cost <- cost_from(jsonlite::fromJSON(recorded$cost_plan_json, simplifyVector = FALSE))
  risk <- risk_from(jsonlite::fromJSON(recorded$risk_plan_json, simplifyVector = FALSE))
  exp <- ledgr_experiment(snapshot, hold, opening = ledgr_opening(cash = 5000), cost_model = cost, risk_chain = risk)
  add(r, "cost_model_hash", exp$cost_model_hash, expected$cost_model_hash, "ledgr_experiment; recorded cost_plan_json via public constructors")
  add(r, "risk_chain_hash", exp$risk_chain_hash, expected$risk_chain_hash, "ledgr_experiment; recorded risk_plan_json via public constructors")
  for (ci in seq_along(r[[paste0(a[[5L]], "_candidates")]])) {
    prior <- r[[paste0(a[[5L]], "_candidates")]][[ci]]$provenance
    for (field in c("cost_model_hash", "risk_chain_hash")) add(r, field, exp[[field]], prior[[field]],
      paste0("ledgr_experiment; candidate ", ci, " provenance; recorded component plan"))
  }
  mc <- metric_from(recorded$metric_context)
  add(r, "metric_context_hash", ledgr_metric_context_hash(mc), expected$metric_context_hash,
    "ledgr_metric_context_hash; recorded context via public constructors")
  for (field in c("identity_rule_version", "feature_engine_version")) add(r, field, attr(sw0, field), expected[[field]],
    "ledgr_sweep public metadata; build constant has no workload input")
  # A grid constructor cannot create the port's extra captured-parameter
  # subtree from unchanged original strategy parameters. Test that directly.
  p <- recorded$candidate_features$params
  labels <- recorded$candidate_features$candidate_label
  if (is.character(labels)) labels <- as.list(labels)
  if (!is.null(p)) {
    specs <- lapply(p, function(x) list(strategy = x))
    names(specs) <- unlist(labels)
    grid <- do.call(ledgr_grid_named, specs)
    ps <- lapply(grid$params, `[[`, "strategy_params")
    add(r, "params", ps, expected$candidate_features$params, "ledgr_grid_named with unchanged recorded strategy params")
  }
  if (!is.null(recorded$strategy_schedule)) {
    decl <- recorded$strategy_schedule
    stopifnot(decl$type_id == "param", decl$version == 1)
    exp <- ledgr_experiment(snapshot, hold, schedule = ledgr_schedule_from_param(decl$args$name),
      opening = ledgr_opening(cash = 5000), cost_model = cost, risk_chain = risk)
    grid <- do.call(ledgr_grid_named, specs)
    sw <- ledgr_sweep(exp, grid, workers = 1L, seed = 17L)
    add(r, "strategy_schedule_hash", attr(sw, "strategy_schedule_hash"), expected$strategy_schedule_hash,
      "ledgr_sweep; recorded authored declaration and unchanged recorded params")
    for (ci in seq_len(nrow(sw))) {
      prior <- r[[paste0(a[[5L]], "_candidates")]][[ci]]$provenance
      for (field in c("schedule_hash", "resolved_schedule_hash")) add(r, field, sw$provenance[[ci]][[field]], prior[[field]],
        paste0("ledgr_sweep candidate ", ci, "; recorded declaration and cadence"))
    }
  }
}
ledgr_snapshot_close(snapshot)
write.csv(do.call(rbind, result), file.path(out, "identity_recomputed.csv"), row.names = FALSE)
cat("Recomputed identity checks:", length(result), "\n")
print(with(do.call(rbind, result), table(field, equal)))
