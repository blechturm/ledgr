# Stage 8 probe: the D2 demo figures and the M7 single-session receipt on the
# installed 2b5a36fd archive. Run with no arguments.
.libPaths(c("E:/ledgr-tmp/r2-docs/run1/archive/lib", "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
scratch <- file.path("E:/ledgr-tmp/r2-docs/final-review", format(Sys.time(), "probe-%Y%m%d-%H%M%S"))
dir.create(scratch, recursive = TRUE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch)
out <- "C:/Users/maxth/ledgr-wt/r2-docs/dev/spikes/documentation_roles/final_review/receipt_one_session.txt"
sink(out, split = TRUE)
suppressPackageStartupMessages(library(ledgr))
cat("ledgr loaded from:", find.package("ledgr"), "version", as.character(packageVersion("ledgr")), "\n")
stopifnot(normalizePath(find.package("ledgr")) ==
  normalizePath("E:/ledgr-tmp/r2-docs/run1/archive/lib/ledgr"))

# Sender side, one session (M7 step 0: the article builds the file).
original <- file.path(scratch, "original.duckdb")
snapshot <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = original)
above_trend <- function(ctx, params) {
  trend <- ctx$sma_20
  if (!ledgr_passed_warmup(trend)) return(ctx$flat())
  targets <- ctx$flat()
  targets[ctx$close > trend] <- params$qty
  targets
}
exp <- ledgr_experiment(snapshot, above_trend, features = list(ledgr_ind_sma(20)),
  opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
bt <- ledgr_run(exp, params = list(qty = 10), run_id = "first_run")
live_fills <- ledgr_results(bt, "fills")
live_missed <- ledgr_run_explain(bt, "DEMO_01", ledgr_utc("2021-12-14"))
cat("live fills:", nrow(live_fills), "\n")

# M7 steps 1-3: close every handle, copy and rename, delete the original.
close(bt)
ledgr_snapshot_close(snapshot)
cat("files beside original after close:", paste(list.files(scratch), collapse = ", "), "\n")
received <- file.path(scratch, "received_from_colleague.duckdb")
stopifnot(file.copy(original, received))
unlink_status <- unlink(original)
cat("unlink status:", unlink_status, " original exists after unlink:", file.exists(original), "\n")
before <- readBin(received, "raw", n = file.size(received))

# M7 step 4: reopen the copy in the same session and recover the answers.
snap2 <- ledgr_snapshot_open(received, verify = TRUE)
bt2 <- ledgr_run_open(snap2, "first_run")
fills <- ledgr_results(bt2, "fills")
completion <- ledgr_run_completion(bt2)
buy_why <- ledgr_run_explain(bt2, "DEMO_02", ledgr_utc("2018-01-26"))
missed <- ledgr_run_explain(bt2, "DEMO_01", ledgr_utc("2021-12-14"))
fd <- format(fills$ts_utc, "%Y-%m-%d", tz = "UTC")
buy <- fills[fills$instrument_id == "DEMO_02" & fd == "2018-01-29", ]
bars <- ledgr_demo_bars
bd <- format(bars$ts_utc, "%Y-%m-%d", tz = "UTC")
open_0129 <- bars$open[bars$instrument_id == "DEMO_02" & bd == "2018-01-29"]
cat("explanation columns:", paste(names(missed), collapse = ", "), "\n")
cat("fill rows:", nrow(fills), " insufficient_cash_count:", completion$insufficient_cash_count, "\n")
cat("buy rows on 2018-01-29 for DEMO_02:", nrow(buy), " side:", buy$side, " qty:", buy$qty,
  " price:", format(buy$price, digits = 15), " DEMO_02 open 2018-01-29:", format(open_0129, digits = 15), "\n")
cat("buy decision 2018-01-26 outcome:", buy_why$execution_outcome, " target_before_risk:", buy_why$target_before_risk, "\n")
cat("weekday 2018-01-26:", weekdays(as.Date("2018-01-26")), " 2018-01-29:", weekdays(as.Date("2018-01-29")), "\n")
cat("missed: instrument", missed$instrument_id, " target_before_risk", missed$target_before_risk,
  " quantity", missed$quantity, " outcome", missed$execution_outcome, " reason", missed$execution_reason,
  " resulting_position", missed$resulting_position, " completion", missed$completion_status, "\n")
cat("live and reopened fills identical:", identical(as.data.frame(live_fills), as.data.frame(fills)), "\n")
cat("live and reopened explanation identical:", identical(as.data.frame(live_missed), as.data.frame(missed)), "\n")
close(bt2)
ledgr_snapshot_close(snap2)
cat("bytes unchanged after reads:", identical(before, readBin(received, "raw", n = file.size(received))), "\n")
cat("received removable after close:", unlink(received) == 0L && !file.exists(received), "\n")
sink()
