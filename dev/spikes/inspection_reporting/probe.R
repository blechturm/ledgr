# Stage 4. Exercise existing public readers only, using the WS11a fixtures.
# Run with Rscript --vanilla /path/to/probe.R against installed ledgr.
# Historical (Cut 58): calls the focused readers Cut 58 retired; run it on a
# build at or before d22beb29.
Sys.setenv(TZ = "UTC", LEDGR_INTERNAL_DEBUG = "1")
suppressPackageStartupMessages(library(ledgr))
options(width = 80, pillar.width = 80, crayon.enabled = FALSE, cli.num_colors = 1)
set.seed(11)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
gallery <- readLines(file.path(here, "../../audit/ws11a/capture.R"), encoding = "UTF-8")
stopifnot(grepl("bars <- function", gallery[75], fixed = TRUE),
          grepl("wf <- ledgr_walk_forward(", gallery[334], fixed = TRUE))
fixture <- function(i) eval(parse(text = gallery[i]), envir = .GlobalEnv)
cat(R.version.string, "ledgr", as.character(packageVersion("ledgr")), "\n")
cat("exports", length(getNamespaceExports("ledgr")), "\n")
db <- tempfile(fileext = ".duckdb")
fixture(75:89)
read_one <- function(bt) {
  raw <- capture.output(x <- withVisible(summary(bt)))
  trial <- capture.output(y <- withVisible(summary(bt, what = "actions")))
  cat("overview lines", length(raw), "visible", x$visible, "returns handle",
      identical(x$value, bt), "same with what", identical(x, y) && identical(raw, trial), "\n")
  probe <- tryCatch({
    invisible(capture.output(summary(bt, "actions")))
    "accepted"
  }, error = function(e) class(e)[1])
  cat("positional actions", probe, "\n")
  ans <- list(completion = ledgr_run_completion(bt), valuation = ledgr_valuation_summary(bt),
              actions = ledgr_corporate_action_summary(bt), why = ledgr_run_explain(bt, "AAA"))
  cat("cash", ans$completion$insufficient_cash_count, "valuation", ans$valuation$valuation_state,
      "actions", ans$actions$corporate_action_fidelity, "decisions", nrow(ans$why), "\n")
  ans
}
bt <- ledgr_run(ex, params = list(qty = 2L), run_id = "refused")
a <- read_one(bt)
d <- ledgr_results(bt, "diagnostics")
events <- d[d$stage == "execution", ]
when <- rep(as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"), nrow(a$why))
when[match(events$decision_ts_utc, a$why$ts_utc)] <- events$execution_ts_utc
hit <- when == events$execution_ts_utc[1]
cat("reverse subset R example, direct vs guarded", nrow(a$why[hit, ]),
    nrow(a$why[!is.na(when) & hit, ]), "\n")
print(as.data.frame(events)[, c("decision_ts_utc", "execution_ts_utc", "reason_code")])
close(bt)
bt <- ledgr_run_open(s, "refused")
cat("same on reopen", identical(a, read_one(bt)), "\n")
close(bt)
ledgr_snapshot_close(s)

fixture(c(120:126, 132, 150:154))
b <- read_one(bt)
m <- ledgr_compute_metrics(bt)
cat("withheld attributes on original, assignment, subset, unlist\n")
assigned <- m
print(vapply(list(m, assigned, m[1], unlist(m)), function(z) !is.null(attr(z, "withheld")), logical(1)))
cat("completion", b$completion$completion_status, "stop", b$completion$stop_reason,
    "valuation stop", b$valuation$valuation_stop_reason, "\n")
cat("run completion fields", names(b$completion), "\n")
close(bt)
ledgr_snapshot_close(s)

fixture(c(176:184, 284, 329:330, 334))
id <- wf$session_id
close(wf$test_runs[[1]])
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(db, verify = TRUE)
w <- ledgr_walk_forward_open(s, id)
cat("reopened by-ID scores and folds equal components",
    identical(w$scores, ledgr_walk_forward_scores(s, id)),
    identical(w$folds, ledgr_walk_forward_folds(s, id)), "\n")
cat("test_run_id on folds", "test_run_id" %in% names(w$folds),
    "run_id on scores", any(c("run_id", "test_run_id") %in% names(w$scores)), "\n")
cat("score dimensions", dim(w$scores), "\n")
cat("score columns", names(w$scores), "\n")
print(as.data.frame(w$scores)[w$scores$metric_name == "total_return",
                              c("fold_seq", "window", "candidate_label", "metric_value")])
ledgr_snapshot_close(s)
