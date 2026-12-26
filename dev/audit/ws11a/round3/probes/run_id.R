# R2 candidate A: does every result table need run_id?
# Rscript --vanilla run_id.R <probe-dir> <empty-output-dir>
args <- commandArgs(TRUE)
source(file.path(args[1], "common.R"))
out <- normalizePath(args[2], mustWork = TRUE)
suppressPackageStartupMessages({ library(dplyr); library(purrr) })
fx <- quickstart_run(file.path(out, "quick.duckdb"))
s <- fx$snapshot
ex <- fx$experiment
close(ledgr_run(ex, params = list(qty = 5, buffer = 0.01), run_id = "cautious"))
ids <- c("quickstart", "cautious")
tables <- c("equity", "fills", "trades", "ledger", "diagnostics", "reconciliation", "availability", "returns")
handles <- map(set_names(ids), \(id) ledgr_run_open(s, id))
carry <- map_dfr(tables, function(w) {
  x <- ledgr_results(handles[[1]], w)
  tibble(table = w, rows = nrow(x), has_run_id = "run_id" %in% names(x),
         attr_names = paste(setdiff(names(attributes(x)), c("names", "row.names", "class")), collapse = "/"),
         keys = paste(intersect(names(x), c("event_seq", "diagnostic_seq", "ts_utc", "decision_ts_utc",
                                              "instrument_id", "trade_id", "fill_id")), collapse = "/"),
         bytes = as.numeric(object.size(x)),
         bytes_with_run_id = as.numeric(object.size(mutate(x, run_id = handles[[1]]$run_id))))
})
write.csv(carry, file.path(out, "run_id_tables.csv"), row.names = FALSE)

# Natural tidyverse recipe: a named list keeps provenance without a column.
eq <- map(handles, \(bt) ledgr_results(bt, "equity")) |> list_rbind(names_to = "run")
eq_plain <- map(handles, \(bt) ledgr_results(bt, "equity")) |> list_rbind()
fills <- map(handles, \(bt) ledgr_results(bt, "fills")) |> list_rbind(names_to = "run")
# Zero-row result (a run with no trades) binds without error.
close(ledgr_run(ex, params = list(qty = 0, buffer = 0), run_id = "idle"))
idle <- ledgr_run_open(s, "idle")
zero <- list(idle = ledgr_results(idle, "trades"), quickstart = ledgr_results(handles[[1]], "trades")) |>
  list_rbind(names_to = "run")
# What survives a bind: the class and its result-type attribute.
lines <- c(
  sprintf("equity bound with names_to: %d rows, runs %s", nrow(eq), paste(unique(eq$run), collapse = ",")),
  sprintf("equity bound without names: columns %s", paste(names(eq_plain), collapse = ",")),
  sprintf("  can the two runs be told apart afterwards? %s", "run_id" %in% names(eq_plain)),
  sprintf("class after bind: %s", paste(class(eq), collapse = "/")),
  sprintf("fills bound: %d rows", nrow(fills)),
  sprintf("zero-row trades bind: %d rows, class %s", nrow(zero), paste(class(zero), collapse = "/")),
  "first rows of the plain bind:", capture.output(print(head(eq_plain, 3))))
# Joining fills to their decision evidence within one run.
bt <- handles[[1]]
f1 <- ledgr_results(bt, "fills")
dg <- ledgr_results(bt, "diagnostics")
lines <- c(lines, "fills columns:", paste(names(f1), collapse = ", "),
           "diagnostics key columns:", paste(intersect(names(dg), c("run_id", "diagnostic_seq", "event_seq",
             "decision_ts_utc", "execution_ts_utc", "instrument_id", "stage")), collapse = ", "))
writeLines(lines, file.path(out, "run_id_workflow.txt"))
walk(handles, close); close(idle)
ledgr_snapshot_close(s)
cat("done\n")
