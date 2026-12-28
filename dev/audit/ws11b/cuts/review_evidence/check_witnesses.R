# Run from the repository root with the installed baseline library and the
# scratch folds directory from challenge/folds.R as the two arguments.
args <- commandArgs(TRUE)
.libPaths(c(args[[1L]], .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
library(ledgr)

outcome <- function(x) tryCatch({ force(x); "ok" }, error = function(e) class(e)[[1L]])
bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
bars <- subset(bars, ts_utc >= ledgr_utc("2019-01-01") & ts_utc <= ledgr_utc("2019-02-01"))
s <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
exp <- ledgr_experiment(s, function(ctx, params) c(DEMO_01 = params$qty),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
pulse <- ledgr_pulse_snapshot(exp, ts_utc = max(bars$ts_utc))
history <- ledgr_history_frame(pulse, bar = "close", lookback = 12L, layout = "long")
with_extra <- history
with_extra[["extra"]] <- seq_len(nrow(history))
with_source <- history
with_source[["source"]][[1L]] <- "other source"
no_metadata <- history
attr(no_metadata, "ledgr_history") <- NULL
cat("Long appended column, matrix and info:", outcome(ledgr_history_matrix(with_extra)),
    outcome(ledgr_history_info(with_extra)), "\n")
cat("Long wrong source, matrix and info:", outcome(ledgr_history_matrix(with_source)),
    outcome(ledgr_history_info(with_source)), "\n")
cat("Absent metadata, print and info:", outcome(capture.output(print(no_metadata))),
    outcome(ledgr_history_info(no_metadata)), "\n")
close(pulse)

prefix <- paste(rep("a", 24L), collapse = "")
suffix <- paste(rep("z", 24L), collapse = "")
clipped_a <- paste0(prefix, "x", suffix)
clipped_b <- paste0(prefix, "y", suffix)
stopifnot(clipped_a != clipped_b,
          identical(ledgr:::ledgr_clip_middle(clipped_a, 30L), ledgr:::ledgr_clip_middle(clipped_b, 30L)))
grid <- ledgr_grid_named(one = list(strategy = list(first_constant = TRUE,
  clipped_tie = clipped_a, third_constant = 3L, qty = 1L, missing_value = 10L)),
  two = list(strategy = list(first_constant = TRUE,
    clipped_tie = clipped_b, third_constant = 3L, qty = 2L)))
sw <- ledgr_sweep(exp, grid)
review <- ledgr_sweep_review(sw, rank_by = desc(total_return))
for (preview in list(sw, review)) {
  for (width in c(80L, 120L)) {
    lines <- withr::with_options(list(width = width), capture.output(print(preview, n = 2L, width = width)))
    header <- trimws(lines[grep("^# A tibble:", lines)[1L] + 1L])
    cat(class(preview)[[1L]], width, "clipped tie / qty / missing in header:",
        grepl("clipped_tie", header), grepl("qty", header), grepl("missing_value", header), "\n")
  }
}
ledgr_snapshot_close(s)

for (entry in c("first-empty", "interrupt-empty", "multiple-empty-copy")) {
  path <- file.path(args[[2L]], paste0(entry, ".duckdb"))
  snapshot <- ledgr_snapshot_open(path, sub("-copy$", "", entry), verify = TRUE)
  sid <- ledgr_walk_forward_list(snapshot)$session_id[[1L]]
  wf <- ledgr_walk_forward_open(snapshot, sid)
  cat(entry, "folds:", paste(wf$folds$fold_seq, collapse = ","),
      "length matches:", length(wf$test_runs) == nrow(wf$folds),
      "names match:", identical(names(wf$test_runs), as.character(wf$folds$fold_seq)), "\n")
  if (entry == "multiple-empty-copy") {
    cat("Gapped by-ID folds and scores:", outcome(ledgr_walk_forward_folds(snapshot, sid)),
        outcome(ledgr_walk_forward_scores(snapshot, sid)), "\n")
  }
  ledgr_snapshot_close(snapshot)
}
