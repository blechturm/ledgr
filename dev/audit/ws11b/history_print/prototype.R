# WS11b P3 prototype (maintainer disposition 2026-12-28): a bounded print
# fallback for ledgr_history frames, tested as local functions against the
# installed Cut 58 baseline. No product change.
#
# Proposal under test:
#   print: rich header only when the frame still passes the existing
#     consistency check (columns, axis, instruments, and for the long layout a
#     numeric `value` column); otherwise print an ordinary table with one note.
#   long consistency: additionally require a numeric `value` column, so the
#     matrix adapter refuses with ledgr_invalid_history_result instead of a raw
#     simpleError after rename(value = ...).
# Usage: Rscript prototype.R <audit lib> <scratch dir> <out.csv> <out.txt>
args <- commandArgs(TRUE)
.libPaths(c(args[[1]], .libPaths()))
scratch <- args[[2]]
dir.create(file.path(scratch, "tmp"), recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"), TZ = "UTC")
suppressPackageStartupMessages({ library(ledgr); library(dplyr) })
ns <- asNamespace("ledgr")

# Proposed long-layout consistency: the existing check plus a numeric value column.
proposed_consistent <- function(x) {
  checked <- ns$ledgr_history_require_consistent(x)
  if (identical(checked$meta$layout, "long") && !(("value" %in% names(x)) && is.numeric(x$value))) {
    rlang::abort("`x` no longer matches its recorded history axis and instruments.",
                 class = c("ledgr_invalid_history_result", "ledgr_invalid_args"))
  }
  checked
}
# Proposed print: rich when consistent, ordinary table otherwise; never errors.
proposed_print <- function(x, ...) {
  intact <- tryCatch({ proposed_consistent(x); TRUE }, ledgr_invalid_history_result = function(e) FALSE)
  if (intact) return(invisible(print(x, ...)))
  frame <- x
  attr(frame, "ledgr_history") <- NULL
  class(frame) <- "data.frame"
  print(utils::head(frame, 10L), ...)
  cat("# i Changed since it was read (rows, columns or metadata): printed as a table.\n",
      "#   History metadata describes the original read: ledgr_history_info() on that result.\n", sep = "")
  invisible(x)
}

bars <- ledgr_demo_bars |>
  filter(instrument_id %in% c("DEMO_01", "DEMO_02"),
         between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-02-28")))
snap <- ledgr_snapshot_from_df(bars, snapshot_id = "p3", db_path = file.path(scratch, "p3.duckdb"))
exp <- ledgr_experiment(snap, function(ctx, params) ctx$flat(),
                        features = ledgr_feature_map(sma = ledgr_ind_sma(5L)),
                        opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
pulse <- ledgr_pulse_snapshot(exp, ts_utc = ledgr_utc("2019-02-28"))
frames <- list(wide = ledgr_history_frame(pulse, bar = "close", lookback = 10L),
               long = ledgr_history_frame(pulse, bar = "close", lookback = 10L, layout = "long"))
other_long <- ledgr_history_frame(pulse, feature = "sma", lookback = 10L, layout = "long")
other_wide <- ledgr_history_frame(pulse, feature = "sma", lookback = 10L)
verbs <- list(
  identity    = function(x, l) x,
  head        = function(x, l) head(x, 3),
  filter_rows = function(x, l) if (l == "long") filter(x, instrument_id == "DEMO_01") else filter(x, ts_utc > min(ts_utc)),
  arrange     = function(x, l) arrange(x, desc(ts_utc)),
  select      = function(x, l) if (l == "long") select(x, ts_utc, instrument_id, value) else select(x, ts_utc, DEMO_01),
  rename      = function(x, l) if (l == "long") rename(x, close = value) else rename(x, first = DEMO_01),
  mutate      = function(x, l) if (l == "long") mutate(x, pct = value / 100) else mutate(x, spread = DEMO_01 - DEMO_02),
  left_join   = function(x, l) if (l == "long") left_join(x, select(as.data.frame(other_long), ts_utc, instrument_id, sma = value), by = c("ts_utc", "instrument_id")) else left_join(x, as.data.frame(other_wide), by = "ts_utc", suffix = c("", "_sma")),
  bind_rows   = function(x, l) bind_rows(x, if (l == "long") other_long else other_wide),
  base_subset = function(x, l) x[x$ts_utc > min(x$ts_utc), ]
)
outcome <- function(f) tryCatch({ f(); "ok" }, error = function(e) paste0("error:", class(e)[[1L]]))
printed <- function(f) {
  out <- tryCatch(utils::capture.output(f()), error = function(e) paste0("error:", class(e)[[1L]]))
  if (length(out) == 1L && startsWith(out, "error:")) return(out)
  if (any(startsWith(out, "ledgr_history"))) "rich header" else if (any(grepl("printed as a table", out, fixed = TRUE))) "table + note" else "other"
}
txt <- file(args[[4]], open = "wt", encoding = "UTF-8")
rows <- list()
for (l in names(frames)) for (v in names(verbs)) {
  x <- verbs[[v]](frames[[l]], l)
  rows[[length(rows) + 1L]] <- data.frame(
    layout = l, verb = v,
    current_print = printed(function() print(x)),
    proposed_print = printed(function() proposed_print(x)),
    current_matrix = outcome(function() ledgr_history_matrix(x)),
    proposed_consistent = outcome(function() proposed_consistent(x)))
  if (v %in% c("select", "head", "rename") ) {
    writeLines(c(sprintf("==== %s / %s (proposed print)", l, v), utils::capture.output(proposed_print(x)), ""), txt)
  }
}
close(txt)
res <- do.call(rbind, rows)
write.csv(res, args[[3]], row.names = FALSE)
print(res, right = FALSE, row.names = FALSE)
ledgr_snapshot_close(snap)
