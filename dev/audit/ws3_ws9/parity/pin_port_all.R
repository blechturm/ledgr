# Untimed, serial public-surface port of the recorded pin recipes.
# Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R <library> <root> <records> <out> [workload,...] [recorded]
# Optional selectors: step1,...,step6. `recorded` disables strategy repairs.
# Recipe expressions are read from the recorded files, never edited there.
# Internal workloads are excluded by pin_port_classes.csv before evaluation.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 4L)
lib <- normalizePath(a[[1L]], winslash = "/")
root <- normalizePath(a[[2L]], winslash = "/")
records <- normalizePath(a[[3L]], winslash = "/")
out_dir <- a[[4L]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
scratch <- tempfile("session_", tmpdir = "E:/ledgr-tmp/pin-port-all")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch)
# R chooses its session tempdir at startup; explicit scratch paths keep every
# disposable store under the requested temporary root.
work <- tempfile("stores_", tmpdir = scratch)
dir.create(work)
on.exit_cleanup <- function() unlink(scratch, recursive = TRUE)
here <- file.path(root, "dev/audit/ws3_ws9/parity")
source(file.path(here, "compare.R"))
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
build_id <- substr(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]], 1L, 8L)
classes <- read.csv(file.path(here, "pin_port_classes.csv"), stringsAsFactors = FALSE)
selected <- if (length(a) >= 5L && a[[5L]] != "recorded") strsplit(a[[5L]], ",", fixed = TRUE)[[1L]] else paste0("step", 1:6)
recorded <- "recorded" %in% a
ids <- unique(unlist(lapply(selected, function(s) if (grepl("^step[1-6]$", s))
  classes$workload[classes$step == as.integer(sub("step", "", s)) & (classes$ported == "yes" | recorded)] else s)))
stopifnot(all(ids %in% classes$workload[(classes$ported == "yes" & classes$step > 0L) | (recorded & classes$step %in% 1:6)]))
ids <- ids[order(classes$step[match(ids, classes$workload)], match(ids, classes$workload))]
ns <- as.environment("package:ledgr") # attached exports only; no namespace access
`%||%` <- function(x, y) if (is.null(x)) y else x
state <- new.env(parent = emptyenv())
state$stage <- "fixture"
state$issues <- list()
state$repair <- "none"
state$params <- list()
issue <- function(stage, e) {
  state$issues[[length(state$issues) + 1L]] <- data.frame(stage = stage,
    condition_class = paste(class(e), collapse = "/"), detail = conditionMessage(e), stringsAsFactors = FALSE)
}
at <- function(stage, expr) { state$stage <- stage; force(expr) }
safe_text <- function(x) {
  x <- gsub(root, "<ROOT>", x, fixed = TRUE)
  x <- gsub(lib, "<LIBRARY>", x, fixed = TRUE)
  x <- gsub(records, "<RECORDS>", x, fixed = TRUE)
  x <- gsub(scratch, "<TEMP>", x, fixed = TRUE)
  gsub("[A-Za-z]:[/\\\\][Uu]sers[/\\\\][^/\\\\ ;:\"']+", "<USER_HOME>", x, perl = TRUE)
}

# Move captured static values into a named parameter record. Callable plan
# entries are emitted as ordinary local function expressions, recursively
# moving their captured values into the same record. No callable is a param.
repair_strategy <- function(f) {
  values <- list()
  option_reads <- list()
  replace_tree <- function(x, replacements) {
    if (is.symbol(x)) return(replacements[[as.character(x)]] %||% x)
    if (!is.call(x)) return(x)
    if (identical(x[[1L]], as.name("getOption"))) {
      stopifnot(is.character(x[[2L]]), length(x[[2L]]) == 1L)
      key <- paste0(".pin_option_", length(option_reads) + 1L)
      default <- if (length(x) >= 3L) x[[3L]] else NULL
      option_reads[[key]] <<- list(name = x[[2L]], default = default)
      return(substitute(params[[KEY]], list(KEY = key)))
    }
    if (identical(x[[1L]], as.name("$")) || identical(x[[1L]], as.name("::"))) {
      if (identical(x[[1L]], as.name("$"))) x[[2L]] <- replace_tree(x[[2L]], replacements)
      return(x)
    }
    if (identical(x[[1L]], as.name("%||%"))) return(substitute(if (is.null(X)) Y else X,
      list(X = replace_tree(x[[2L]], replacements), Y = replace_tree(x[[3L]], replacements))))
    for (i in seq_along(x)) if (!identical(x[[i]], quote(expr = ))) x[i] <- list(replace_tree(x[[i]], replacements))
    x
  }
  encode <- function(v) {
    if (is.function(v)) return(freeze(v))
    if (is.environment(v)) stop(structure(list(message = "Captured mutable environment cannot be moved to typed params without changing the recipe", call = NULL),
      class = c("pin_port_unrepresentable_strategy", "error", "condition")))
    if (is.list(v) && !is.object(v) && any(vapply(v, is.function, logical(1)))) {
      return(as.call(c(list(as.name("list")), lapply(v, encode))))
    }
    key <- paste0("v", length(values) + 1L)
    values[key] <<- list(v)
    substitute(params$.pin_port[[KEY]], list(KEY = key))
  }
  freeze <- function(fn) {
    globals <- codetools::findGlobals(fn, merge = FALSE)
    repl <- list()
    for (name in globals$variables) {
      if (name %in% c("...", "ctx", "params")) next
      if (exists(name, environment(fn), inherits = TRUE)) repl[[name]] <- encode(get(name, environment(fn), inherits = TRUE))
    }
    # Explicit, local helpers are ordinary source, not a way to capture data.
    for (name in globals$functions) {
      if (name == "%||%" || !exists(name, environment(fn), inherits = TRUE)) next
      helper <- get(name, environment(fn), inherits = TRUE)
      if (is.function(helper) && !is.primitive(helper) && identical(environment(helper), globalenv()) &&
          !name %in% getNamespaceExports("ledgr")) repl[[name]] <- freeze(helper)
    }
    b <- replace_tree(body(fn), repl)
    as.call(list(as.name("function"), formals(fn), b, NULL))
  }
  expr <- freeze(f)
  fn <- eval(expr, envir = ns)
  list(fn = fn, params = if (length(values)) list(.pin_port = values) else list(),
    options = option_reads, changed = !identical(body(f), body(fn)))
}
port_experiment <- function(snapshot, strategy, ...) {
  state$stage <- "experiment"
  if (recorded) return(ledgr_experiment(snapshot, strategy, ...))
  r <- repair_strategy(strategy)
  if (r$changed) state$repair <- if (length(r$params) || length(r$options)) "params" else "other"
  e <- ledgr_experiment(snapshot, r$fn, ...)
  attr(e, "pin_port_params") <- r$params
  attr(e, "pin_port_options") <- r$options
  e
}
params_for <- function(e, params = list()) {
  p <- attr(e, "pin_port_params") %||% list()
  # Options in the two restart recipes are sampled at each invocation.
  if (!is.null(attr(e, "pin_port_options"))) for (key in names(attr(e, "pin_port_options")))
    p[key] <- list(getOption(attr(e, "pin_port_options")[[key]]$name, attr(e, "pin_port_options")[[key]]$default))
  c(params, p[setdiff(names(p), names(params))])
}
port_run <- function(experiment, params = list(), ...) {
  force(experiment)
  supplied <- params_for(experiment, params)
  at("run", ledgr_run(experiment, params = supplied, ...))
}
port_sweep <- function(experiment, grid, ...) {
  extra <- params_for(experiment)
  if (length(extra)) {
    specs <- lapply(grid$params, function(p) list(feature = p$feature_params,
      strategy = c(p$strategy_params, extra[setdiff(names(extra), names(p$strategy_params))])))
    names(specs) <- grid$labels
    grid <- do.call(ledgr_grid_named, specs)
  }
  at("sweep", ledgr_sweep(experiment, grid, ...))
}

# Load only assignment expressions, not historical loader side effects.
# Calls to the two execution entry points and experiment constructor route
# through the public wrappers above; recipes otherwise retain their AST.
rewrite <- function(x) {
  if (!is.call(x)) return(x)
  name <- if (is.symbol(x[[1L]])) as.character(x[[1L]]) else if (is.call(x[[1L]]) &&
      identical(x[[1L]][[1L]], as.name("::"))) as.character(x[[1L]][[3L]]) else ""
  swap <- c(ledgr_experiment = "port_experiment", ledgr_run = "port_run", ledgr_sweep = "port_sweep")
  if (name %in% names(swap)) x[[1L]] <- as.name(swap[[name]])
  for (i in seq_along(x)) if (!identical(x[[i]], quote(expr = ))) x[i] <- list(rewrite(x[[i]]))
  x
}
load_assignments <- function(path, keep = NULL, skip = character()) {
  for (expr in parse(path, keep.source = FALSE)) {
    if (!is.call(expr) || !identical(expr[[1L]], as.name("<-")) || !is.symbol(expr[[2L]])) next
    name <- as.character(expr[[2L]])
    if (name %in% skip || (!is.null(keep) && !name %in% keep)) next
    eval(rewrite(expr), envir = globalenv())
  }
}
recipe_dir <- file.path(root, "dev/lean_core/parity")
load_assignments(file.path(root, "dev/spikes/r_floor/fixture.R"))
load_assignments(file.path(root, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
load_assignments(file.path(recipe_dir, "prep_fixture.R"))
load_assignments(file.path(root, "dev/bench/v0_2_3_output_freeze/lib.R"), keep = c(
  "a0_fmt_atomic", "a0_str", "a0_flat", "a0_fmt_col", "a0_exclusions", "a0_path_tokens", "a0_detokenize", "a0_canon",
  "a0_new_sink", "a0_sink_add", "a0_capture_warnings", "a0_sweep_tables", "a0_retain", "a0_run_id"))
load_assignments(file.path(root, "dev/bench/v0_2_3_output_freeze/fixtures.R"))
for (file in c("loop_workloads.R", "loop_workloads_slice2.R", "loop_workloads_slice3.R", "loop_workloads_slice4.R", "loop_workloads_slice5.R", "loop_workloads_overflow.R"))
  load_assignments(file.path(recipe_dir, file), skip = c("s4_v201", "loop_reach", "loop_expect_refused"))
source(file.path(here, "pin_port_fixtures.R"))

# Historical internal observers have no public reader. They never install a
# hook here; their absent tables are listed from each recorded outcome.
lw_lean_installed <- function() FALSE
a0_observe_memory <- function(expr, ...) list(value = force(expr), observed = NULL)
a0_memory_tables <- function(...) list()
s5_count_parallel <- s5_count_native <- function() function() invisible(NULL)

# Public result collection also works after a run error when run_open allows
# it. Each refused reader is retained independently, and conditions continue.
public_tables <- function(snapshot, run_ids) {
  parts <- list()
  for (rid in run_ids) {
    bt <- tryCatch(at("reader_open", ledgr_run_open(snapshot, rid)), error = function(e) { issue("reader_open", e); e })
    tags <- tryCatch(at("reader_tags", a0_canon(as.data.frame(ledgr_run_tags(snapshot, rid)), "run_tags", c("run_id", "tag"))),
      error = function(e) { issue("reader_tags", e); structure(paste0(class(e)[[1L]], ": ", conditionMessage(e)), class = "refused") })
    if (inherits(bt, "error")) {
      parts[[length(parts) + 1L]] <- list(reader_refusal = data.frame(class = class(bt)[[1L]], message = conditionMessage(bt)), run_tags = tags)
      next
    }
    tabs <- list(run_tags = tags)
    for (name in c(fills = "fills", trades = "trades", equity_curve = "equity", ledger_events = "ledger", run_diagnostics = "diagnostics")) {
      tab <- names(c(fills = "fills", trades = "trades", equity_curve = "equity", ledger_events = "ledger", run_diagnostics = "diagnostics"))[
        match(name, c("fills", "trades", "equity", "ledger", "diagnostics"))]
      tabs[[tab]] <- tryCatch(at(paste0("reader_", name), as.data.frame(ledgr_results(bt, name))),
        error = function(e) { issue(paste0("reader_", name), e); structure(paste0(class(e)[[1L]], ": ", conditionMessage(e)), class = "refused") })
    }
    m <- tryCatch(unclass(ledgr_compute_metrics(bt)), error = identity)
    tabs$metrics <- if (inherits(m, "error")) data.frame(run_id = rid, metric = "<error>", value = NA_real_, error = conditionMessage(m)) else
      data.frame(run_id = rid, metric = names(m), value = vapply(m, function(x) as.numeric(x)[[1L]], numeric(1)), error = NA_character_)
    close(bt)
    parts[[length(parts) + 1L]] <- tabs
  }
  out <- list()
  for (tab in unique(unlist(lapply(parts, names)))) {
    p <- lapply(parts, `[[`, tab); p <- Filter(Negate(is.null), p)
    out[[tab]] <- if (any(vapply(p, refused, logical(1)))) p[[which(vapply(p, refused, logical(1)))[[1L]]]] else do.call(rbind, p)
    keys <- list(fills = c("run_id", "event_seq", "action"), trades = c("run_id", "event_seq", "action"),
      equity_curve = c("run_id", "ts_utc"), ledger_events = c("run_id", "event_seq"),
      run_diagnostics = c("run_id", "diagnostic_seq"), metrics = c("run_id", "metric"), run_tags = c("run_id", "tag"))[[tab]]
    if (is.data.frame(out[[tab]]) && nrow(out[[tab]]) && length(keys) && all(keys %in% names(out[[tab]])))
      out[[tab]] <- out[[tab]][do.call(order, c(unname(out[[tab]][keys]), list(method = "radix"))), , drop = FALSE]
  }
  out
}
# Store-only call sites in the recorded recipes are redirected to public
# readers on the currently registered, sealed snapshot, never SQL or DBI.
snapshots <- new.env(parent = emptyenv())
build <- function(name, make) {
  state$stage <- "snapshot"
  db <- file.path(work, paste0(name, ".duckdb"))
  if (file.exists(db)) unlink(c(db, paste0(db, ".wal")))
  s <- make(db)
  snapshots[[db]] <- s$snapshot_id
  ledgr_snapshot_close(s)
  db
}
a0_store_tables <- function(db_path, run_ids) {
  sid <- snapshots[[db_path]]
  if (is.null(sid)) sid <- state$snapshot_id
  s <- at("snapshot_open", ledgr_snapshot_open(db_path, sid, verify = TRUE))
  on.exit(ledgr_snapshot_close(s))
  public_tables(s, run_ids)
}
a0_reader_tables <- function(snapshot, run_ids) list() # already collected above
a0_run_or_record <- function(expr, run_id, sink) {
  tryCatch({ a0_capture_warnings(expr, run_id, sink); TRUE }, error = function(e) {
    issue(state$stage, e); a0_sink_add(sink, run_id, "error", e); FALSE
  })
}
collect_open <- function(snapshot, db, run_id, exp, ...) {
  sink <- a0_new_sink()
  a0_run_or_record(close(port_run(exp, run_id = run_id, ...)), run_id, sink)
  list(run = c(public_tables(snapshot, run_id), list(run_conditions = a0_canon(sink$rows, "run_conditions", "seq"))))
}
collect <- function(db, snapshot_id, run_id, experiment, ...) {
  s <- at("snapshot_open", ledgr_snapshot_open(db, snapshot_id, verify = TRUE))
  on.exit(ledgr_snapshot_close(s))
  collect_open(s, db, run_id, at("experiment", experiment(s)), ...)
}
source(file.path(here, "pin_port_all_adapters.R"))
entry_wd <- getwd()
setwd(work) # as in oracle_candidate.R: worker recipes load the installed build

in_sequence <- function(d) if (is.data.frame(d) && nrow(d) && "diagnostic_seq" %in% names(d))
  d[order(if ("run_id" %in% names(d)) as.character(d$run_id) else rep("", nrow(d)), as.numeric(d$diagnostic_seq), method = "radix"), , drop = FALSE] else d
rows <- runs <- stages <- nc <- list()
write_outputs <- function() {
  write <- function(x, suffix, empty) {
    d <- if (length(x)) do.call(rbind, x) else empty
    for (n in names(d)) if (is.character(d[[n]])) d[[n]] <- safe_text(d[[n]])
    d$build <- rep(build_id, nrow(d))
    write.csv(d, file.path(out_dir, paste0("pin_port_all_", build_id, suffix, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
  }
  write(runs, "_runs", data.frame(case = character(), outcome = character(), stage = character(), condition_class = character(), detail = character(), strategy_repair = character()))
  write(rows, "", compare_table("", "", NULL, NULL)[0, ])
  write(stages, "_stages", stage_counts("", "", NULL)[0, ])
  write(nc, "_not_compared", data.frame(workload = character(), class = character(), path = character(), table = character(), reason = character()))
  kinds <- if (length(rows)) difference_kinds(do.call(rbind, rows)) else NULL
  write(if (is.null(kinds)) list() else list(kinds), "_kinds", data.frame(table = character(), column = character(), status = character(), comparisons = integer(), which = character(), max_abs = numeric(), example_oracle = character(), example_now = character()))
}
for (id in ids) {
  cat(id, ": starting\n", sep = "")
  state$issues <- list(); state$stage <- "fixture"; state$repair <- "none"; state$snapshot_id <- NULL
  oracle <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
  for (path in names(oracle)) for (tab in names(oracle[[path]])) {
    if (tab %in% c("runs", "run_provenance", "run_completion", "run_telemetry", "run_diagnostic_implicit", "run_diagnostic_coverage", "run_diagnostic_summary", "run_promotion_context", "strategy_state") || grepl("^memory_|^prefix_reads$|^wrap_route$|^plan_route$", tab))
      nc[[length(nc) + 1L]] <- data.frame(workload = id, class = classes$class[match(id, classes$workload)], path = path, table = tab,
        reason = if (tab == "run_promotion_context") "Public reader returns parsed promotion context, not the recorded raw table; raw shape not compared" else
          "No exported raw-table reader; public result projections are compared separately", stringsAsFactors = FALSE)
  }
  result <- tryCatch({
    if (!is.null(loop_entry_rng[[id]])) loop_entry_rng[[id]]()
    recipes[[id]]()
  }, error = function(e) { issue(state$stage, e); NULL })
  comparison_error <- tryCatch({
    if (!is.null(result)) for (path in union(names(oracle), names(result))) {
      old <- oracle[[path]]; now <- result[[path]]
      for (tab in union(names(old), names(now))) {
        omitted <- Filter(function(x) x$workload[[1L]] == id && x$path[[1L]] == path, nc)
        if (tab %in% unlist(lapply(omitted, `[[`, "table"))) next
        # A table can also be absent because execution stopped. It remains a
        # missing-counterpart comparison, never disguised as unavailable API.
        x <- old[[tab]]; y <- now[[tab]]
        if (tab == "run_diagnostics") { x <- in_sequence(x); y <- in_sequence(y) }
        rows[[length(rows) + 1L]] <- compare_table(paste(id, path, sep = "/"), tab, x, y)
        if (tab == "run_diagnostics") {
          stages[[length(stages) + 1L]] <- rbind(stage_counts(paste(id, path, sep = "/"), "pin, stored rows", x), stage_counts(paste(id, path, sep = "/"), "this build, reader", y))
          if (is.data.frame(y)) {
            if (is.data.frame(x) && "run_id" %in% names(x) && "run_id" %in% names(y)) {
              for (rid in union(unique(as.character(x$run_id)), unique(as.character(y$run_id))))
                rows[[length(rows) + 1L]] <- compare_decisions(paste(id, path, rid, sep = "/"),
                  x[x$run_id == rid, , drop = FALSE], y[y$run_id == rid, , drop = FALSE])
            } else rows[[length(rows) + 1L]] <- compare_decisions(paste(id, path, sep = "/"), x, y)
          }
        }
      }
    }
    NULL
  }, error = identity)
  if (inherits(comparison_error, "error")) issue("comparison", comparison_error)
  issues <- if (length(state$issues)) do.call(rbind, state$issues) else NULL
  runs[[length(runs) + 1L]] <- data.frame(case = id, outcome = if (is.null(result)) "stopped" else if (is.null(issues)) "ran" else "ran with conditions",
    stage = if (is.null(issues)) "done" else paste(unique(issues$stage), collapse = "; "),
    condition_class = if (is.null(issues)) "" else paste(unique(issues$condition_class), collapse = "; "),
    detail = if (is.null(issues)) "" else paste(unique(issues$detail), collapse = " | "), strategy_repair = state$repair, stringsAsFactors = FALSE)
  cat(id, ": ", runs[[length(runs)]]$outcome, " [", runs[[length(runs)]]$stage, "]\n", sep = "")
  write_outputs()
  for (db in list.files(work, full.names = TRUE, pattern = "[.]duckdb([.]wal)?$")) try(unlink(db), silent = TRUE)
  if (!is.null(loop_entry_rng[[id]])) RNGkind("default", "default", "default")
}
setwd(entry_wd)
on.exit_cleanup()
