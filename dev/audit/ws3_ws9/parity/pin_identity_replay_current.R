# Usage: Rscript --vanilla pin_identity_replay_current.R <current-lib> <checkout> <records> <fresh-out> <workloads> <recipes>
# Reuse the public port's setup and adapters, without committed witness reruns.
task_args <- commandArgs(TRUE)
stopifnot(length(task_args) == 6L, !dir.exists(task_args[[4L]]))
task_root <- normalizePath(task_args[[2L]], winslash = "/")
task_recipes <- normalizePath(task_args[[6L]], winslash = "/")
task_support <- file.path(task_root, "dev/audit/ws3_ws9/parity")
task_entry <- getwd()
for (expr in parse(file.path(task_support, "pin_port_all.R"), keep.source = FALSE)) {
  if (is.call(expr) && identical(expr[[1L]], as.name("for")) && identical(expr[[2L]], as.name("id"))) break
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("a"))) next
  a <- task_args[1:5]
  eval(expr, globalenv())
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("load_assignments"))) {
    task_loader <- load_assignments
    load_assignments <- function(path, ...) {
      original <- sub(root, task_recipes, path, fixed = TRUE)
      task_loader(if (file.exists(original)) original else path, ...)
    }
  }
}
stopifnot(startsWith(out_dir, "E:/ledgr-tmp/pin-port-all/"))
task_port_experiment <- port_experiment
task_inputs <- list()
task_experiments <- list()
port_experiment <- function(snapshot, strategy, ...) {
  # Record the literal strategy and original closure data before the port repair.
  r <- repair_strategy(strategy)
  original <- tryCatch(ledgr_experiment(snapshot, strategy, ...), error = identity)
  txt <- function(f) paste(deparse(f, width.cutoff = 500L, control = "all"), collapse = "\n")
  task_inputs[[length(task_inputs) + 1L]] <<- list(original_strategy = txt(strategy),
    port_strategy = txt(r$fn), extra_params = r$params, changed = r$changed,
    original_preflight = a0_flat(ledgr_strategy_preflight(strategy)),
    original_admission = if (inherits(original, "error")) list(class = class(original)[[1L]],
      message = safe_text(conditionMessage(original))) else "admitted")
  port <- task_port_experiment(snapshot, strategy, ...)
  index <- length(task_inputs)
  task_experiments[[index]] <<- original
  attr(port, "replay_input_index") <- index
  port
}
task_port_sweep <- port_sweep
port_sweep <- function(experiment, grid, ...) {
  index <- attr(experiment, "replay_input_index")
  original <- task_experiments[[index]]
  value <- task_port_sweep(experiment, grid, ...)
  # Feature resolution does not execute the strategy. Use the unchanged grid
  # through public precompute to isolate the port's added parameter input.
  pre <- if (inherits(original, "error")) ledgr_precompute_features(experiment, grid) else NULL
  feature_projection <- if (is.null(pre)) NULL else list(sweep_attrs = data.frame(
    attribute = c("candidate_features", "snapshot_hash", "feature_union"),
    value = vapply(pre[c("candidate_features", "snapshot_hash", "feature_union")], a0_flat, "")), sweep = data.frame())
  original_value <- if (inherits(original, "error")) list(refusal = task_inputs[[index]]$original_admission) else
    if (!isTRUE(task_inputs[[index]]$changed)) a0_sweep_tables(value) else
      tryCatch(a0_sweep_tables(ledgr_sweep(original, grid, ...)),
        error = function(e) list(refusal = list(class = class(e)[[1L]], message = safe_text(conditionMessage(e)))))
  task_sweeps[[length(task_sweeps) + 1L]] <<- list(input_index = index, original = original_value, original_features = feature_projection,
    original_params = lapply(grid$params, `[[`, "strategy_params"), port_params = lapply(grid$params, function(p) params_for(experiment, p$strategy_params)))
  value
}
for (id in ids) {
  task_inputs <- task_experiments <- task_sweeps <- list(); state$issues <- list(); state$stage <- "fixture"; state$snapshot_id <- NULL
  if (!is.null(loop_entry_rng[[id]])) loop_entry_rng[[id]]()
  result <- tryCatch(recipes[[id]](), error = function(e) { issue(state$stage, e); NULL })
  jsonlite::write_json(lapply(result, function(t) t[intersect(names(t), c("sweep", "sweep_attrs"))]),
    file.path(out_dir, paste0(id, "_identity.json")), dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
  jsonlite::write_json(list(inputs = task_inputs, sweeps = task_sweeps, issues = state$issues), file.path(out_dir, paste0(id, "_inputs.json")),
    dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
  cat(id, "identity paths", length(result), "conditions", length(state$issues), "\n")
  if (!is.null(loop_entry_rng[[id]])) RNGkind("default", "default", "default")
}
setwd(task_entry)
on.exit_cleanup()
