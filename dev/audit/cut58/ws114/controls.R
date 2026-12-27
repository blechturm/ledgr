# Cut 58 WS114 controls (LDG-3427): the values, prints, damaged-copy outcomes
# and read counts of one ledgr build, saved as the oracle for LDG-3428 and the
# base of LDG-3439.
#
#   Rscript controls.R <ledgr library dir | ledgr source tree> <output dir> <work dir> [floor library]
#
# A library dir is put first on .libPaths(); a source tree (a DESCRIPTION
# file) is loaded with pkgload::load_all(compile = FALSE). The floor library
# supplies the dependencies (default: the maintainer's Windows user library).
# Stores and damaged copies go to <work dir>; only <output dir> is evidence.
# The focused values are read through the exported producers where they
# exist (the base) and through summary(bt, what = ) otherwise (a candidate),
# so the same runner reads either build. Nothing here edits a fixture's
# original store or computes an expected value.
args <- commandArgs(TRUE)
if (length(args) < 3L) stop("usage: controls.R <library dir | source tree> <output dir> <work dir> [floor library]")
target <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
out <- normalizePath(args[[2]], winslash = "/", mustWork = FALSE)
work <- normalizePath(args[[3]], winslash = "/", mustWork = FALSE)
floor_lib <- if (length(args) >= 4L) args[[4]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]),
                              winslash = "/"))
repo <- normalizePath(file.path(here, "..", "..", "..", ".."), winslash = "/")

if (file.exists(file.path(target, "DESCRIPTION"))) {
  .libPaths(c(floor_lib, .libPaths()))
  pkgload::load_all(target, export_all = FALSE, compile = FALSE, quiet = TRUE)
  build <- paste("source tree", target)
} else {
  .libPaths(c(target, floor_lib, .libPaths()))
  build <- paste("library", target)
}
source(file.path(repo, "dev", "audit", "ws11a", "round3", "probes", "common.R"))
source(file.path(here, "fixtures.R"))
ns <- asNamespace("ledgr")

for (d in c(out, work)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
unlink(file.path(work, c("stores", "damage")), recursive = TRUE)
unlink(file.path(out, c("values", "prints")), recursive = TRUE)
unlink(file.path(out, c("controls.rds", "damage.csv", "reads.csv", "hooks.csv", "meta.txt")))
for (d in file.path(out, c("values", "prints"))) dir.create(d)

# ---- Routes ---------------------------------------------------------------
# A build whose summary method takes `what` returns the summary value and
# reads the focused values through it; the base reads them through the
# exported producers and the internal sizing producer.
retired <- c(completion = "ledgr_run_completion", valuation = "ledgr_valuation_summary",
             actions = "ledgr_corporate_action_summary")
summary_value <- "what" %in% names(formals(getS3method("summary", "ledgr_backtest")))
base_routes <- !summary_value
focused <- function(bt, what) {
  if (summary_value) return(summary(bt, what = what))
  if (identical(what, "sizing")) return(ns$ledgr_run_sizing_summary(bt))
  get(retired[[what]], envir = ns)(bt)
}
focused_label <- function(what) {
  if (summary_value) return(sprintf('summary(bt, what = "%s")', what))
  if (identical(what, "sizing")) return("ledgr:::ledgr_run_sizing_summary(bt)")
  paste0(retired[[what]], "(bt)")
}
metric_context_override <- ledgr_metric_context(risk_free_rate = 0.04)
risk_free_override <- 0.03

# The structured values today's summary print reads for its remaining
# sections, from the same internal readers the print calls.
overview_fields <- function(bt) {
  cfg <- bt$config
  opened <- ns$ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  list(
    schedule = if (!is.null(cfg$strategy_schedule)) ns$ledgr_run_schedule_evidence(opened$con, bt$run_id) else NULL,
    warmup = ns$ledgr_backtest_warmup_diagnostics(bt),
    execution_timing = c(list(execution_clock = ns$ledgr_execution_clock_kind_from_config(cfg)),
                         ns$ledgr_execution_timing_provenance(cfg)),
    quantity_step = ns$ledgr_quantity_step_recorded(cfg[["sizing"]], "The run's recorded quantity-step policy"),
    off_session_bars = if (ns$ledgr_availability_config_active(cfg)) ns$ledgr_backtest_off_session_bar_count(bt) else 0L
  )
}
attempt <- function(expr) tryCatch(expr, error = function(e) e)
text_at <- function(expr, width) {
  old <- options(width = width)
  on.exit(options(old), add = TRUE)
  capture.output(eval.parent(substitute(expr)))
}
collect <- function(bt) {
  v <- list(
    completion = attempt(focused(bt, "completion")),
    valuation = attempt(focused(bt, "valuation")),
    actions = attempt(focused(bt, "actions")),
    sizing = attempt(focused(bt, "sizing")),
    metrics = attempt(ledgr_compute_metrics(bt)),
    metrics_context = attempt(ledgr_compute_metrics(bt, metric_context = metric_context_override)),
    metrics_rate = attempt(ledgr_compute_metrics(bt, risk_free_rate = risk_free_override))
  )
  fields <- attempt(overview_fields(bt))
  if (inherits(fields, "error")) v$overview_fields <- fields else v <- c(v, fields)
  if (summary_value) {
    # The summary value under the default and both metric overrides.
    v$summary <- attempt(summary(bt))
    v$summary_context <- attempt(summary(bt, metric_context = metric_context_override))
    v$summary_rate <- attempt(summary(bt, risk_free_rate = risk_free_override))
  }
  for (w in c(80L, 120L)) {
    v[[paste0("summary_text_", w)]] <- attempt(text_at(summary(bt), w))
    v[[paste0("print_text_", w)]] <- attempt(text_at(print(bt), w))
  }
  v
}

# ---- Values, live and reopened ---------------------------------------------
values <- list()
fixtures <- ws114_build_fixtures(file.path(work, "stores"), live = function(name, bt) {
  values[[name]] <<- list(live = collect(bt))
})
for (fx in fixtures) {
  s <- ledgr_snapshot_open(fx$db_path, fx$snapshot_id)
  bt <- ledgr_run_open(s, fx$run_id)
  values[[fx$name]]$reopened <- collect(bt)
  close(bt)
  ledgr_snapshot_close(s)
}
for (name in names(values)) for (mode in names(values[[name]])) {
  v <- values[[name]][[mode]]
  texts <- grep("_text_", names(v), value = TRUE)
  for (k in texts) {
    writeLines(if (inherits(v[[k]], "error")) paste("ERROR", conditionMessage(v[[k]])) else v[[k]],
               file.path(out, "prints", sprintf("%s-%s-%s.txt", name, mode, sub("_text_", "-w", k))))
  }
  dump <- unlist(lapply(setdiff(names(v), c(texts, "summary", "summary_context", "summary_rate")), function(k) {
    c(paste0("## ", k), capture.output(dput(v[[k]])), "")
  }))
  writeLines(dump, file.path(out, "values", sprintf("%s-%s.txt", name, mode)))
}

# ---- Damaged copies --------------------------------------------------------
dir.create(file.path(work, "damage"))
outcome <- function(expr, keep = TRUE) {
  value <- NULL
  res <- tryCatch({
    capture.output(value <- expr)
    list(status = "ok", class = NA_character_, message = NA_character_)
  }, error = function(e) list(status = "error", class = paste(class(e), collapse = "/"),
                              message = conditionMessage(e)))
  res$value <- if (keep && identical(res$status, "ok")) value else NULL
  res
}
damage <- list()
damage_rows <- list()
for (case_name in names(ws114_damage_cases)) {
  case <- ws114_damage_cases[[case_name]]
  fx <- fixtures[[case$fixture]]
  copy <- file.path(work, "damage", paste0(case_name, ".duckdb"))
  stopifnot(file.copy(fx$db_path, copy))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = copy)
  changed <- DBI::dbExecute(con, case$sql)
  DBI::dbDisconnect(con, shutdown = TRUE)
  stopifnot(changed >= 1L)
  ns$ledgr_snapshot_verified_reset()
  s <- ledgr_snapshot_open(copy, fx$snapshot_id, verify = FALSE)
  bt <- ledgr_run_open(s, fx$run_id)
  routes <- list(
    completion = outcome(focused(bt, "completion")),
    valuation = outcome(focused(bt, "valuation")),
    actions = outcome(focused(bt, "actions")),
    sizing = outcome(focused(bt, "sizing")),
    metrics = outcome(ledgr_compute_metrics(bt)),
    overview = outcome(summary(bt), keep = FALSE),
    print = outcome(print(bt), keep = FALSE)
  )
  close(bt)
  ledgr_snapshot_close(s)
  damage[[case_name]] <- c(case, list(changed_rows = changed, routes = routes))
  labels <- c(vapply(c("completion", "valuation", "actions", "sizing"), focused_label, ""),
              metrics = "ledgr_compute_metrics(bt)", overview = "summary(bt)", print = "print(bt)")
  for (r in names(routes)) {
    damage_rows[[length(damage_rows) + 1L]] <- data.frame(
      case = case_name, fixture = case$fixture, boundary = case$boundary, route = labels[[r]],
      status = routes[[r]]$status, class = routes[[r]]$class, message = routes[[r]]$message,
      stringsAsFactors = FALSE)
  }
}
write.csv(do.call(rbind, damage_rows), file.path(out, "damage.csv"), row.names = FALSE)

# ---- Read counts -----------------------------------------------------------
install_counters()
hooks <- do.call(rbind, lapply(names(counter_names), function(key) {
  counts[[key]] <- 0L
  counts$probe <- TRUE
  get(counter_names[[key]], envir = ns)()
  counts$probe <- NULL
  fired <- counts[[key]]
  counts[[key]] <- 0L
  data.frame(counter = key, function_name = counter_names[[key]], probe_calls = fired, stringsAsFactors = FALSE)
}))
write.csv(hooks, file.path(out, "hooks.csv"), row.names = FALSE)

calls <- c(list(
  "print(bt)" = quote(print(bt)),
  "summary(bt)" = quote(summary(bt)),
  "print(saved summary(bt) value)" = quote(print(saved)),
  "ledgr_compute_metrics(bt)" = quote(ledgr_compute_metrics(bt))),
  stats::setNames(lapply(c("completion", "valuation", "actions", "sizing"), function(k) {
    bquote(focused(bt, .(k)))
  }), vapply(c("completion", "valuation", "actions", "sizing"), focused_label, "")),
  stats::setNames(lapply(c("equity", "returns", "fills", "trades", "ledger", "diagnostics",
                           "availability", "reconciliation"), function(k) bquote(ledgr_results(bt, .(k)))),
                  sprintf('ledgr_results(bt, "%s")', c("equity", "returns", "fills", "trades", "ledger",
                                                     "diagnostics", "availability", "reconciliation"))))
reads <- list()
for (fx in fixtures) for (label in names(calls)) {
  s <- ledgr_snapshot_open(fx$db_path, fx$snapshot_id)
  bt <- ledgr_run_open(s, fx$run_id)
  if (identical(label, "print(saved summary(bt) value)")) capture.output(saved <- summary(bt))
  for (pass in c("cold", "warm")) {
    row <- measure(label, eval(calls[[label]]), fixture = fx$name)
    row$pass <- pass
    reads[[length(reads) + 1L]] <- row
  }
  close(bt)
  ledgr_snapshot_close(s)
}
reads <- do.call(rbind, reads)
reads$elapsed_s <- NULL
reads <- reads[c("fixture", "call", "pass", setdiff(names(reads), c("fixture", "call", "pass")))]
write.csv(reads, file.path(out, "reads.csv"), row.names = FALSE)

# ---- Save -------------------------------------------------------------------
meta <- list(build = build, ledgr_version = as.character(utils::packageVersion("ledgr")),
             r_version = R.version.string, base_routes = base_routes,
             metric_context_override = metric_context_override, risk_free_override = risk_free_override)
saveRDS(list(meta = meta, fixtures = fixtures, values = values, damage = damage, reads = reads, hooks = hooks),
        file.path(out, "controls.rds"))
writeLines(c(sprintf("build: %s", build), sprintf("ledgr %s", meta$ledgr_version), meta$r_version,
             sprintf("focused routes: %s", if (base_routes) "exported producers" else "summary(bt, what = )"),
             sprintf("summary value recorded: %s", summary_value)),
           file.path(out, "meta.txt"))
cat("controls written to", out, "\n")
