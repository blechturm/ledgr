# WS11b C1/C2/C4 shortest public recipes, executed (WS12 handoff).
#
#   Rscript recipes.R <out dir> <work dir>
#
# Fixture S of nav_probe.R (declared sessions; folds none, train, previous;
# a failing training candidate). Each recipe runs live and after reopening,
# and checks its answer against the fold it was asked about. Output:
# <out>/recipes_output.txt. Public calls and dplyr only.
# Audit library first, then the default user library (see ../environment.md).
.libPaths(c("E:/ledgr-tmp/ws11b/lib", .libPaths()))
args <- commandArgs(TRUE)
out <- args[[1L]]
work <- file.path(args[[2L]], format(Sys.time(), "recipes-%Y%m%d-%H%M%S"))
dir.create(work, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(args[[2L]], "tmp"))
suppressPackageStartupMessages({
  library(ledgr)
  library(dplyr)
})
options(width = 100)
lines <- character()
say <- function(...) lines <<- c(lines, ...)
show <- function(label, x) say(paste("####", label), utils::capture.output(print(x)), "")
check <- function(label, ok) say(sprintf("CHECK %-70s %s", label, if (isTRUE(ok)) "PASS" else "FAIL"))
utc <- function(x) as.POSIXct(x, tz = "UTC")

# ---- Fixture S ----
na <- rep(NA_real_, 10)
prices <- list(AAA = c(rep(10, 10), na), BBB = c(rep(10, 6), 11, 13, 14, 17, rep(17, 10)),
               CCC = c(rep(30, 6), 29, 27, 28, 25, na), DDD = c(rep(20, 6), 21, 23, 22, 24, na))
ts <- utc("2020-01-01 16:00:00") + 86400 * (seq_len(20) - 1L)
bars <- bind_rows(lapply(names(prices), function(id) tibble(instrument_id = id, ts_utc = ts,
  open = prices[[id]], high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000))) |>
  filter(!is.na(close))
sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date("2020-01-01") + 0:19, status = "open",
  session_open = "09:30:00", session_close = "16:00:00", knowledge_time = utc("2019-12-31")), "V", knowledge = "evidenced")
terminal <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "CCC", "DDD"),
  effective_from = utc("2020-01-10 16:00:00"), knowledge_time = utc("2020-01-10 15:59:59"),
  assertion = "known_inactive", terminal_event = c("delisted", "bankruptcy", "delisted")))
db_path <- file.path(work, "recipes.duckdb")
snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
  facts = ledgr_facts(sessions, terminal), price_basis = "split_adjusted", db_path = db_path, snapshot_id = "recipes")
exp <- ledgr_experiment(snapshot, function(ctx, params) {
  t <- ctx$hold()
  if (params$asset == "boom") stop("planted training failure")
  if (params$asset != "none" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-06") t[[params$asset]] <- 1
  t
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
assets <- c("AAA", "BBB", "CCC", "DDD", "none", "boom")
grid <- do.call(ledgr_grid_named, setNames(lapply(assets, function(a) list(strategy = list(asset = a))), assets))
folds <- ledgr_folds_rolling("2020-01-01", "2020-01-20T23:59:59Z", train_window = "5 days", test_window = "5 days")
wf <- ledgr_walk_forward(exp, grid, folds, ledgr_rule_argmax("sharpe_ratio"))

recipes <- function(wf, snapshot, mode) {
  say(paste("======== ", mode))
  # R1. One fold: its selected training candidate, held-out score and test run ID.
  k <- 3L
  picked <- wf$candidate_comparison |>
    filter(fold_seq == k, selected) |>
    select(fold_seq, fold_status, candidate_label, selection_source, source_fold_seq, selection_state,
           selection_score, test_run_id, test_status, test_score, test_score_state)
  show(paste(mode, "R1 picked row for fold", k), as.data.frame(picked))
  check(paste(mode, "R1 the picked row names fold 3's recorded test run"),
        identical(picked$test_run_id, wf$folds$test_run_id[wf$folds$fold_seq == k]))
  # R1b. Its full settings (refuses for a fold without a candidate or a failed fold).
  cand <- ledgr_candidate(wf, k)
  show(paste(mode, "R1b settings"), cand$params)
  check(paste(mode, "R1b fold 1 (no candidate yet) refuses extraction"),
        inherits(tryCatch(ledgr_candidate(wf, 1L), error = identity), "ledgr_walk_forward_candidate_not_found"))
  # R2. The actual held-out run of that fold, live or reopened alike.
  bt <- ledgr_run_open(snapshot, picked$test_run_id)
  on.exit(close(bt), add = TRUE)
  show(paste(mode, "R2 completion"), summary(bt, what = "completion")[c("completion_status", "complete_performance")])
  show(paste(mode, "R2 decisions for BBB"), ledgr_run_explain(bt, "BBB"))
  check(paste(mode, "R2 the opened run is the fold's run"), identical(bt$run_id, picked$test_run_id))
  # R3. Every held-out run's equity as one table keyed by fold.
  tests <- wf$folds |> filter(!is.na(test_run_id)) |> select(fold_seq, status, test_run_id)
  equity <- bind_rows(lapply(seq_len(nrow(tests)), function(i) {
    run <- ledgr_run_open(snapshot, tests$test_run_id[[i]])
    on.exit(close(run))
    ledgr_results(run, "equity") |> mutate(fold_seq = tests$fold_seq[[i]], .before = 1)
  }))
  show(paste(mode, "R3 held-out equity by fold"), as.data.frame(equity))
  check(paste(mode, "R3 folds in the equity table are the folds with a test"), setequal(unique(equity$fold_seq), tests$fold_seq))
}
recipes(wf, snapshot, "live")
# R5 (live only). Release the live handles, then the snapshot. A reopened
# result holds run IDs only, so there is nothing to close on it.
invisible(lapply(wf$test_runs, close))
sid <- wf$session_id
ledgr_snapshot_close(snapshot)

# R4. A colleague reopens the store without knowing the session ID.
snapshot <- ledgr_snapshot_open(db_path, "recipes", verify = TRUE)
sessions <- ledgr_walk_forward_list(snapshot)
show("R4 sessions", sessions)
reopened <- ledgr_walk_forward_open(snapshot, sessions$session_id[[1L]])
check("R4 the listed session is the one run", identical(reopened$session_id, sid))
recipes(reopened, snapshot, "reopened")

# R6. Promotion provenance from a fold: the compact audit and the population behind it.
promoted <- ledgr_promote(exp <- ledgr_experiment(snapshot, function(ctx, params) {
  t <- ctx$hold()
  if (params$asset == "boom") stop("planted training failure")
  if (params$asset != "none" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-06") t[[params$asset]] <- 1
  t
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(delisted = "refuse", default = "last_permissible"))),
ledgr_candidate(reopened, 2L), run_id = "fold-2-review", note = "Fold 2 training selection, for review.")
audit <- ledgr_promotion_context(promoted)
show("R6 audit print", audit)
walk <- audit$selected_candidate$provenance$walk_forward
population <- ledgr_walk_forward_open(snapshot, walk$session_id)$candidate_comparison |>
  filter(fold_seq == walk$fold_seq) |>
  select(candidate_label, train_status, train_score, train_score_state, selected)
show("R6 the fold's training population", as.data.frame(population))
check("R6 the population has every training candidate and one selected row", nrow(population) == 6L && sum(population$selected) == 1L)
members <- bind_rows(lapply(audit$candidate_summary, function(m) tibble(candidate_id = m$candidate_id,
  status = m$status, sharpe_ratio = m$sharpe_ratio, total_return = m$total_return)))
show("R6 recorded members as a table (per-member lapply; bind_rows on the raw list refuses)", as.data.frame(members))
close(promoted)
ledgr_snapshot_close(snapshot)

writeLines(c(sprintf("ledgr %s; R %s", utils::packageVersion("ledgr"), getRversion()), "", lines),
           file.path(out, "recipes_output.txt"), useBytes = TRUE)
cat(grep("^CHECK", lines, value = TRUE), sep = "\n")
