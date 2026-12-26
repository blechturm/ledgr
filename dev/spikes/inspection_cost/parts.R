# Additional timings on real readers, inclusive inside a call, never subtracted.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "core.R"))
where <- commandArgs(TRUE)[1L]
clock <- function() as.numeric(Sys.time())
store <- function(kind) {
  path <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(file.path(where, paste0(kind, ".duckdb")), path))
  ledgr_snapshot_open(path, verify = TRUE)
}
s <- store("published")
con <- ledgr:::get_connection(s)
id <- dbReadTable(con, "walk_forward_sessions")$session_id
# Use actual current bindings as data. This does not replace the store check.
b <- ledgr:::ledgr_store_format_bindings()
types <- vapply(b, typeof, "")
stopifnot(all(types %in% c("character", "integer")))
bind <- data.frame(name = names(b), int_value = vapply(b, function(x) if (is.integer(x)) x else NA_integer_, 0L),
                   text_value = vapply(b, function(x) if (is.character(x)) x else NA_character_, ""))
dbExecute(con, "CREATE TEMP TABLE typed_versions(name VARCHAR PRIMARY KEY, int_value INTEGER,
  text_value VARCHAR, CHECK ((int_value IS NULL) <> (text_value IS NULL)))")
dbAppendTable(con, "typed_versions", bind)
typed <- function() {
  version <- dbGetQuery(con, "SELECT value FROM ledgr_schema_metadata WHERE key='experiment_store_schema_version'")
  x <- dbGetQuery(con, "SELECT * FROM typed_versions ORDER BY name")
  stopifnot(identical(version$value, as.character(ledgr:::ledgr_experiment_store_schema_version)),
            identical(x$name, bind$name), identical(x$int_value, bind$int_value),
            identical(x$text_value, bind$text_value))
}
times <- new.env(parent = emptyenv())
wrap <- function(name, label) {
  f <- get(name, asNamespace("ledgr"))
  body(f) <- substitute({
    start55 <- clock55()
    on.exit(assign(LABEL, T55[[LABEL]] + (clock55() - start55), envir = T55), add = TRUE)
    BODY
  }, list(T55 = times, clock55 = clock, LABEL = label, BODY = body(f)))
  assignInNamespace(name, f, ns = "ledgr")
}
wrap("ledgr_walk_forward_verify_linked_runs", "linked")
wrap("ledgr_add_completion_columns", "completion")
wrap("ledgr_backtest_terminal_evidence", "terminal")
measure <- function(op, f, n) do.call(rbind, lapply(seq_len(n), function(i) {
  times$linked <- times$completion <- times$terminal <- 0
  start <- clock()
  x <- f()
  data.frame(op, i, elapsed = clock() - start, linked = times$linked,
    completion = times$completion, terminal = times$terminal)
}))
out <- rbind(measure("current_gate", function() ledgr:::ledgr_store_assert_current(con), 21L),
             measure("typed_query", typed, 21L),
             measure("folds", function() ledgr_walk_forward_folds(s, id), 4L))
z <- ledgr_walk_forward_open(s, id)
stopifnot(identical(z$folds, ledgr_walk_forward_folds(s, id)), identical(z$scores, ledgr_walk_forward_scores(s, id)))
draws <- unique(z$scores[c("fold_seq", "window", "params_hash", "feature_params_hash", "execution_seed")])
seed <- dbReadTable(con, "walk_forward_sessions")$master_seed
out <- rbind(out, measure("isolated_seeds", function() {
  expected <- vapply(seq_len(nrow(draws)), function(i) {
    ledgr:::ledgr_walk_forward_execution_seed(seed, draws$fold_seq[[i]], draws$window[[i]],
                                            draws$params_hash[[i]], draws$feature_params_hash[[i]])
  }, 0L)
  stopifnot(identical(expected, draws$execution_seed))
}, 4L))
ledgr_snapshot_close(s)
s <- store("large-extended")
bt <- ledgr_run_open(s, "case")
point <- as.POSIXct("2020-01-04 16:00:00", tz = "UTC")
out <- rbind(out, measure("point", function() ledgr_run_explain(bt, "A001", point), 4L))
h <- ledgr_run_explain(bt, "A001")
stopifnot(identical(ledgr_run_explain(bt, "A001", point), h[h$ts_utc == point, ]))
rec <- reconcile(ledgr_results(bt, "diagnostics"))
a <- dbGetQuery(ledgr:::get_connection(s), "SELECT c.* FROM proto_cash c JOIN run_diagnostics d
  USING(run_id,diagnostic_seq) WHERE c.run_id=? AND d.stage='reconciliation' ORDER BY c.diagnostic_seq",
  params = list(bt$run_id))
# Compare DB columns, excluding wrapper metadata inherited from ledgr_results.
stopifnot(identical(names(rec), names(a)))
for (nm in names(rec)) stopifnot(identical(rec[[nm]], a[[nm]]))
close(bt)
ledgr_snapshot_close(s)
print(table(types))
print(nrow(draws))
print(aggregate(. ~ op, out[out$i > 1, -2], median))
write.csv(out, file.path(where, "parts.csv"), row.names = FALSE)
