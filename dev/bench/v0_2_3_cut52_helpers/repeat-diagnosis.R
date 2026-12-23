# WS90 diagnostic only. Run once per fresh installed arm, debug off.
# Rscript --vanilla repeat-diagnosis.R <new scratch directory>
args <- commandArgs(TRUE)
stopifnot(length(args) == 1L, dir.create(args[1L], recursive = TRUE))
out <- normalizePath(args[1L])
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1L])))
library(ledgr)
ns <- asNamespace("ledgr")
lib <- dirname(getNamespaceInfo(ns, "path"))
arm <- readLines(file.path(lib, "timing_arm.txt"))[1L]
candidate <- identical(arm, "226135504704105d11bc15ce0f10b995aad04ef9")
stopifnot(candidate || identical(arm, "19c05266c99693b8524e58fd34af0d61e86d17bb"),
          file.exists(file.path(lib, "ledgr", "Meta", "package.rds")), !ledgr:::.ledgr_debug)
source(file.path(here, "../timing/protocols/cut52-helpers-1/workloads.R"))
cat(arm, R.version.string, "DuckDB", as.character(packageVersion("duckdb")), "\n")

# Use exactly the reopened selection in audit-profile.R. Keep reads and
# assertions outside the counted promote stacks. The old writer replaces v3.
s <- ledgr_snapshot_from_df(cut45_book(10L, 252L), snapshot_id = "speed",
  price_basis = "split_adjusted", db_path = file.path(out, "speed.duckdb"))
ex <- cut52_make(s, "plain", TRUE)
sw <- ledgr_sweep(ex, data.frame(goal = 1:8), seed = 42L, stop_on_error = TRUE)
invisible(ledgr_sweep_save(sw, s, "saved"))
pick <- ledgr_candidate(ledgr_sweep_open(s, "saved"), 1L)
con <- ledgr:::get_connection(s)
promote <- function() ledgr_promote(ex, pick, run_id = "a1")
audit <- function() DBI::dbGetQuery(con, "SELECT * FROM run_promotion_context WHERE run_id = 'a1'")
first <- cut52_economics(promote())
original <- audit()
stopifnot(nrow(original) == 1L, nrow(pick$selection_view) == 8L,
          length(first[[1L]]) == 252L, length(first[[3L]]) > 0L)
cat("economics", cut52_hash(first), "view bytes", nchar(original$candidate_summary_json, "bytes"), "\n")
check <- function(bt) {
  stopifnot(identical(cut52_economics(bt), first))
  row <- audit()
  if (candidate) stopifnot(identical(row, original))
  else stopifnot(identical(row[names(row) != "promoted_at_utc"],
                          original[names(original) != "promoted_at_utc"]))
}

# One continuous profile includes result reads between calls. Classify only
# public promotion stacks, prioritising the lazy completion read over validate.
profile <- file.path(out, "repeat.prof")
Rprof(profile, interval = .01)
tryCatch(for (i in seq_len(80L)) {
  bt <- promote()
  check(bt)
}, finally = Rprof(NULL))
stacks <- readLines(profile)
stacks <- stacks[grepl('"ledgr_promote"', stacks, fixed = TRUE)]
stopifnot(length(stacks) > 0L)
has <- function(name) grepl(paste0('"ledgr_', name, '"'), stacks, fixed = TRUE)
axis <- has("bar_axis")
markers <- has("store_assert_current")
groups <- list(axis_markers = axis & markers,
               axis_other = axis & !markers,
               calendar = has("bar_native_sessions") | has("availability_run_calendar"),
               completion_read = has("run_completion_read"),
               completion_validate = has("run_completion_validate"),
               other_markers = markers,
               selection = has("candidate_summary_json") | has("selected_candidate_json"),
               prior_other = has("promotion_prior"),
               write_other = has("write_promotion_context"),
               run_other = has("run_experiment"), rest = rep(TRUE, length(stacks)))
bucket <- names(groups)[max.col(do.call(cbind, groups), ties.method = "first")]
samples <- table(factor(bucket, levels = names(groups)))
print(samples)
cat("total", sum(samples), "axis non-marker dbGetQuery",
    sum(bucket == "axis_other" & grepl("dbGetQuery", stacks, fixed = TRUE)), "\n")
write.csv(as.data.frame(samples), file.path(out, "samples.csv"), row.names = FALSE)

# Count the actual nesting separately, without tracing the profile.
targets <- paste0("ledgr_", c("store_read_markers", "snapshot_ensure_verified", "bar_axis",
  "run_completion_read", "run_completion_validate", "candidate_summary_record",
  "promotion_identity_check", "json_read_config", "strategy_check", "run_registration",
  "write_promotion_context", "fold_envelope", "hydrate"))
counts <- setNames(integer(length(targets)), targets)
marker_paths <- character()
record_boundary <- function(key, calls) {
  counts[key] <<- counts[key] + 1L
  if (key == "ledgr_store_read_markers") {
    heads <- vapply(calls, function(x) as.character(x[[1L]])[1L], "")
    marker_paths <<- c(marker_paths, paste(grep("^ledgr_|^get_connection$", heads, value = TRUE),
                                         collapse = " > "))
  }
}
traced <- intersect(targets, ls(ns, all.names = TRUE))
for (nm in traced) {
  hook <- substitute(record_boundary(key, sys.calls()), list(key = nm))
  suppressMessages(invisible(trace(nm, hook, where = ns, print = FALSE)))
}
bt <- promote()
for (nm in traced) suppressMessages(invisible(untrace(nm, where = ns)))
check(bt)
print(counts[traced])
writeLines(marker_paths, file.path(out, "markers.txt"))
cat("axis marker paths\n", paste(grep("ledgr_bar_axis", marker_paths, value = TRUE), collapse = "\n"), "\n")
stopifnot(counts[["ledgr_fold_envelope"]] == 0L, counts[["ledgr_hydrate"]] == 0L)
if (candidate) {
  stopifnot(counts[["ledgr_run_completion_validate"]] == 1L,
            counts[["ledgr_strategy_check"]] == 1L, counts[["ledgr_bar_axis"]] == 1L,
            counts[["ledgr_write_promotion_context"]] == 0L)
  # Negative controls are confined to this process's disposable store.
  refuse <- function(expr, expected) {
    err <- tryCatch(force(expr), error = identity)
    stopifnot(inherits(err, expected), identical(audit(), original))
    cat("refused", class(err)[1L], "audit unchanged\n")
  }
  changed <- pick
  changed$selection_view <- pick$selection_view[8:1, ]
  refuse(ledgr_promote(ex, changed, run_id = "a1"), "ledgr_selection_conflict")
  stopifnot(DBI::dbExecute(con, paste("UPDATE run_completion SET intended_start_utc =",
    "intended_start_utc + INTERVAL 1 SECOND WHERE run_id = 'a1'")) == 1L)
  refuse(promote(), "ledgr_run_terminal_evidence_invalid")
  stopifnot(DBI::dbExecute(con, "DELETE FROM run_completion WHERE run_id = 'a1'") == 1L)
  refuse(promote(), "ledgr_selection_conflict")
}
ledgr_snapshot_close(s)
