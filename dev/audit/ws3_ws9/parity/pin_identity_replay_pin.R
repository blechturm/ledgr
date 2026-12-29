# Usage: Rscript --vanilla pin_identity_replay_pin.R <pin-lib> <recipes> <records> <fresh-out> feasibility <workloads>
# Reuse prep 8's canonical digest and recorded-run setup without its workload guard.
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
support <- dirname(script)
for (expr in parse(file.path(support, "pin_capture_probe.R"), keep.source = FALSE)) {
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("worker_ids"))) break
  eval(expr, globalenv())
}
lean <- new.env(parent = emptyenv()); lean$lean_fold_envelope <- NULL
keys$condition <- c("class", "message") # overflow recipe's declared condition row
source(file.path(here, "loop_workloads_overflow.R"))
recipes <- c(recipes, loop_overflow)
for (id in intersect(ids, names(a0_workloads))) recipes[[id]] <- local({
  key <- id; function() a0_run_workload(key, work)$tables
})
for (id in ids) {
  if (!is.null(loop_entry_rng[[id]])) loop_entry_rng[[id]]()
  result <- tryCatch(recipes[[id]](), error = function(e) list(escaped = list(error = data.frame(
    class = class(e)[[1L]], message = redact(conditionMessage(e))))))
  recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
  cmp <- list()
  for (p in union(names(recorded), names(result))) for (tab in union(names(recorded[[p]]), names(result[[p]]))) {
    x <- recorded[[p]][[tab]]; y <- result[[p]][[tab]]
    h0 <- table_digest(x, tab); h1 <- table_digest(y, tab)
    if (!identical(h0, h1) && is.data.frame(x) && is.data.frame(y) && nrow(x) == nrow(y)) {
      for (column in intersect(names(x), names(y))) if (!identical(x[[column]], y[[column]])) {
        # Diagnose locator drift without exporting historical personal paths.
        locator_only <- FALSE
        if (column == "config_json") {
          strip <- function(v) {
            z <- jsonlite::fromJSON(gsub("\\\\", "\\", v, fixed = TRUE), simplifyVector = FALSE)
            z$db_path <- NULL; z$data$snapshot_db_path <- NULL
            z
          }
          locator_only <- identical(lapply(x[[column]], strip), lapply(y[[column]], strip))
        }
        cat("DIFFERENCE", id, p, tab, column, "only_db_locators", locator_only, "\n")
        rows[[length(rows) + 1L]] <- data.frame(workload = id, path = p, table = tab,
          column = column, only_db_locators = locator_only)
      }
    }
    cmp[[length(cmp) + 1L]] <- data.frame(workload = id, path = p, table = tab,
      recorded_rows = NROW(x), rerun_rows = NROW(y), recorded_digest = h0, rerun_digest = h1,
      equal = !is.na(h0) && !is.na(h1) && identical(h0, h1))
  }
  cmp <- do.call(rbind, cmp); digests[[id]] <- cmp
  write.csv(do.call(rbind, digests), file.path(out, "table_digests.csv"), row.names = FALSE)
  if (length(rows)) write.csv(do.call(rbind, rows), file.path(out, "digest_differences.csv"), row.names = FALSE)
  # Nothing is retained from a rerun unless every recorded table reproduces.
  if (all(cmp$equal)) jsonlite::write_json(lapply(result, function(t) t[intersect(names(t), c("sweep", "sweep_attrs"))]),
    file.path(out, paste0(id, "_identity.json")), dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
  cat(id, "tables", nrow(cmp), "equal", sum(cmp$equal), "\n")
  if (!is.null(loop_entry_rng[[id]])) RNGkind("default", "default", "default")
}
