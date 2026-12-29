# Usage: Rscript --vanilla pin_owed_captures.R <pin-lib> <recording-recipes> <records> <fresh-out> feasibility <six-workloads>
# Runs the original recipes on the pin and releases captures only after every
# outcome digest matches. No new namespace replacement is installed.
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
support <- dirname(script)
for (expr in parse(file.path(support, "pin_capture_probe.R"), keep.source = FALSE)) {
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("worker_ids"))) break
  eval(expr, globalenv())
}
stopifnot(setequal(ids, c("s2_sizing_sweep", "s3_sched_sweep", "s4_facts_sweep",
  "s5_workers_sizing", "s5_workers_facts", "s5_workers_dividend")))
capture_values <- function(fn) {
  values <- list(); paths <- character()
  visit <- function(f, path) {
    globals <- codetools::findGlobals(f, merge = FALSE)
    for (name in globals$variables) {
      if (name %in% c("...", "ctx", "params") || !exists(name, environment(f), inherits = TRUE)) next
      value <- get(name, environment(f), inherits = TRUE)
      take(value, paste0(path, "/", name))
    }
  }
  take <- function(value, path) {
    if (is.function(value)) return(visit(value, path))
    if (is.list(value) && !is.object(value) && any(vapply(value, is.function, logical(1)))) {
      for (j in seq_along(value)) take(value[[j]], paste0(path, "[[", names(value)[[j]], "]]"))
    } else {
      stopifnot(!is.environment(value))
      key <- paste0("v", length(values) + 1L)
      values[key] <<- list(value); paths[key] <<- path
    }
  }
  visit(fn, "strategy")
  list(values = values, paths = paths)
}
captured <- list(); all_rows <- list()
for (id in ids) {
  result <- recipes[[id]]()
  recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
  cmp <- list()
  for (p in union(names(recorded), names(result))) for (tab in union(names(recorded[[p]]), names(result[[p]]))) {
    x <- table_digest(recorded[[p]][[tab]], tab); y <- table_digest(result[[p]][[tab]], tab)
    cmp[[length(cmp) + 1L]] <- data.frame(workload = id, path = p, table = tab,
      recorded_digest = x, rerun_digest = y, equal = !is.na(x) && !is.na(y) && identical(x, y))
  }
  digests[[id]] <- do.call(rbind, cmp)
  write.csv(do.call(rbind, digests), file.path(out, "table_digests.csv"), row.names = FALSE)
  if (!all(digests[[id]]$equal)) { cat(id, "digest mismatch: capture withheld\n"); next }
  # Evaluate the literal original setup until its experiment exists. This
  # forces the original closure promises in this pin session, before extraction.
  if (id == "s4_facts_sweep") {
    call <- body(recipes[[id]])
    builder <- eval(call[[5L]], globalenv())
    snapshot <- ledgr_snapshot_open(file.path(work, paste0(id, ".duckdb")), id, verify = TRUE)
    original <- builder(snapshot)$strategy
  } else {
    e <- new.env(parent = environment(recipes[[id]]))
    for (x in as.list(body(recipes[[id]]))[-1L]) {
      if (is.call(x) && identical(x[[1L]], as.name("on.exit"))) next
      if (is.call(x) && identical(x[[1L]], as.name("<-")) && identical(x[[2L]], as.name("restore"))) break
      eval(x, e)
      if (exists("exp", e, inherits = FALSE)) break
    }
    if (is.function(e$exp)) {
      snapshot <- ledgr_snapshot_open(e$db, id, verify = TRUE)
      original <- e$exp(snapshot)$strategy
    } else { snapshot <- e$snapshot; original <- e$exp$strategy }
  }
  cap <- capture_values(original)
  captured[[id]] <- list(body = paste(deparse(original, width.cutoff = 500L, control = "all"), collapse = "\n"),
    captures = cap, flat_record = a0_flat(cap$values))
  ledgr_snapshot_close(snapshot)
  for (key in names(cap$values)) all_rows[[length(all_rows) + 1L]] <- data.frame(workload = id,
    key = key, closure_path = cap$paths[[key]], captured = a0_flat(cap$values[[key]]))
  cat(id, "digests", nrow(digests[[id]]), "captures", length(cap$values), "\n")
}
saveRDS(captured, file.path(out, "original_captures.rds"))
write.csv(do.call(rbind, all_rows), file.path(out, "original_captures.csv"), row.names = FALSE)
