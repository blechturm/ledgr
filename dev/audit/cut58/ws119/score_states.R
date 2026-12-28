# Cut 58 WS119 (LDG-3439) score-state check, added for the M1 follow-up
# (coordinator, 2026-12-28). Cut 58 scope is unchanged: this records, it
# changes no metric or eligibility policy.
#
#   Rscript score_states.R <base lib> <candidate lib> <out dir> <work dir>
#
# One store per library, each in its own process (mode `capture`), built on
# the inputs of E:/ledgr-tmp/c58/closeout/repro_partial_sharpe.R (AAA has no
# bar on session 9, so holding it under ledgr_valuation_stale(0, "refuse")
# stops INCOMPLETE), with two more candidates: FLAT (no position: DONE with no
# defined Sharpe ratio) and FAIL (the strategy stops: FAILED). Surfaces: the
# sweep rows and print, the review (top, issues and issue print), the
# walk-forward scores, print and degradation, wf$candidate_comparison score
# states (candidate only), and a committed INCOMPLETE and FAILED run's
# summary and completion. Each state is checked against the documented
# definitions applied to the recorded status, completeness and value
# (?print.ledgr_candidate_comparison, "Score states"): a failure must never
# read as withholding or an incomplete value, and the reverse. Mode `compare`
# marks a check failing on the candidate but passing on the base, or on a
# surface the base lacks, as NEW (an inspection correctness defect: stop and
# report), and one failing on both as PRE-EXISTING (recorded for M1). The M1
# evidence section records findings (1)-(3) on both builds without gating.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)

ws119_states_capture <- function(lib, rds, work) {
  ws119_use_lib(lib)
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)
  checks <- list()
  check <- function(surface, id, what, ok, observed = "") {
    checks[[length(checks) + 1L]] <<- data.frame(surface = surface, id = id, check = what,
      status = if (is.na(ok)) "INFO" else if (isTRUE(ok)) "PASS" else "FAIL",
      observed = substr(paste(observed, collapse = " | "), 1L, 400L), stringsAsFactors = FALSE)
  }
  texts <- character()
  at <- function(id, value, width = 100L) {
    old <- options(width = width, pillar.width = width)
    on.exit(options(old))
    x <- utils::capture.output(print(value))
    texts <<- c(texts, sprintf("==== %s @ %d", id, width), ws119_mask(x), "")
    x
  }
  # The documented state definitions applied to recorded rows.
  expected_state <- function(window, status, complete, value, metric) {
    withheld_metric <- metric == "annualized_return" | (window == "test" & metric %in% c("volatility", "sharpe_ratio"))
    ifelse(status == "FAILED", "failed",
      ifelse(status == "DONE" & is.finite(value), "observed",
        ifelse(status == "DONE" & !is.finite(value) & complete %in% TRUE, "undefined",
          ifelse(status == "INCOMPLETE" & is.finite(value), "incomplete",
            ifelse(status == "INCOMPLETE" & !is.finite(value) & withheld_metric, "withheld", "unknown")))))
  }

  # Inputs of repro_partial_sharpe.R plus FLAT and FAIL.
  dates <- as.Date("2025-01-06") + 0:13
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO", knowledge = "assume_effective")
  bar <- function(id, day, price) data.frame(ts_utc = as.POSIXct(day, tz = "UTC") + 16 * 3600, instrument_id = id,
                                             open = price, high = price, low = price, close = price, volume = 1000)
  aaa <- 100 * cumprod(c(1, rep(c(1.010, 1.012), length.out = 13)))
  bbb <- c(50, 51, 49.5, 51.5, 50.5, 52, 51, 50, 52.5, 51.5, 53, 52, 53.5, 54)
  bars <- rbind(bar("AAA", dates[-9], aaa[-9]), bar("BBB", dates, bbb))
  s <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(sessions), price_basis = "split_adjusted",
                              db_path = file.path(work, "states.duckdb"), snapshot_id = "states")
  fn <- function(ctx, params) {
    if (identical(params$asset, "FAIL")) stop("planned candidate failure")
    targets <- ctx$flat()
    if (!identical(params$asset, "FLAT")) targets[[params$asset]] <- 10
    targets
  }
  ex <- ledgr_experiment(s, fn, opening = ledgr_opening(10000),
                         valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(complete = list(strategy = list(asset = "BBB")),
                           incomplete = list(strategy = list(asset = "AAA")),
                           flat = list(strategy = list(asset = "FLAT")),
                           failed = list(strategy = list(asset = "FAIL")))
  cap <- list(meta = list(ledgr = as.character(utils::packageVersion("ledgr")), lib = lib))

  # ---- Sweep, print, review ---------------------------------------------------
  sw <- ledgr_sweep(ex, grid, seed = 1L, stop_on_error = FALSE,
                    retain = ledgr_sweep_retention(returns = "completed", trades = "closed"))
  rows <- as.data.frame(sw)
  cap$sweep_rows <- rows[c("candidate_id", "status", "complete_performance", "total_return", "annualized_return",
                           "volatility", "sharpe_ratio", "error_class", "stop_reason")]
  st <- stats::setNames(rows$status, rows$candidate_id)
  check("sweep rows", "S1", "each candidate's recorded status", identical(unname(st), c("DONE", "INCOMPLETE", "DONE", "FAILED")),
        paste(names(st), st))
  check("sweep rows", "S2", "the failed row carries no metric value (no failure shown as a score)",
        all(is.na(unlist(rows[rows$status == "FAILED", c("total_return", "volatility", "sharpe_ratio")]))),
        unlist(rows[rows$status == "FAILED", c("total_return", "sharpe_ratio")]))
  check("sweep rows", "S3", "the flat DONE row has no defined Sharpe ratio (undefined, not withheld)",
        rows$status[rows$candidate_id == "flat"] == "DONE" && is.na(rows$sharpe_ratio[rows$candidate_id == "flat"]) &&
          isTRUE(rows$complete_performance[rows$candidate_id == "flat"]), rows$sharpe_ratio[rows$candidate_id == "flat"])
  check("sweep rows", "M1-1", "M1 (1): the INCOMPLETE candidate keeps a finite prefix Sharpe ratio and volatility",
        NA, sprintf("sharpe_ratio %s, volatility %s, annualized_return %s", rows$sharpe_ratio[2], rows$volatility[2],
                    rows$annualized_return[2]))
  sp <- at("sweep", sw)
  status_cells <- vapply(c("complete", "incomplete", "flat", "failed"), function(id) {
    line <- grep(paste0(" ", id, " "), sp, value = TRUE)[1L]
    m <- regmatches(line, regexpr("DONE|INCOMPLETE|FAILED", line))
    if (length(m)) m else NA_character_
  }, "")
  check("sweep print", "S4", "the sweep print shows each candidate's recorded status", identical(unname(status_cells), unname(st)),
        paste(names(status_cells), status_cells))
  fail_line <- grep(" failed ", sp, value = TRUE)[1L]
  check("sweep print", "S5", "the failed row prints no metric value", !grepl("[0-9]\\.[0-9]+%", fail_line), fail_line)
  check("sweep print", "S6", "the count line separates done, incomplete and failed",
        any(grepl("4 candidates attempted: 2 done, 1 incomplete, 1 failed", sp, fixed = TRUE)), grep("attempted", sp, value = TRUE))
  rv <- ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio), n = 5)
  cap$review <- list(top = rv$top$candidate_id, issues = rv$issues$candidate_id)
  check("review", "R1", "review top holds only DONE candidates; issues hold the INCOMPLETE and FAILED ones",
        all(rv$top$status == "DONE") && setequal(rv$issues$candidate_id, c("incomplete", "failed")),
        paste("top:", paste(rv$top$candidate_id, collapse = ","), "issues:", paste(rv$issues$candidate_id, collapse = ",")))
  rp <- at("review", rv)
  li <- grep("^  incomplete ", rp, value = TRUE)
  lf <- grep("^  failed ", rp, value = TRUE)
  check("review print", "R2", "the issue print gives the failure its error class and message, not a stop or withholding",
        if (length(lf)) grepl("ledgr_strategy_error", lf[1]) && !grepl("valuation_horizon|withheld", lf[1]) else NA,
        if (length(lf)) lf[1] else "no issue line in this build's print")
  check("review print", "R3", "the issue print gives the incomplete row its stop reason, not an error",
        if (length(li)) grepl("valuation_horizon_exhausted", li[1]) && !grepl("error", li[1], ignore.case = TRUE) else NA,
        if (length(li)) li[1] else "no issue line in this build's print")

  # ---- Walk-forward: one session per state pattern -----------------------------
  sessions_def <- list(
    sharpe = list(metric = "sharpe_ratio", train = "10 days", test = "4 days"),
    annualized = list(metric = "annualized_return", train = "10 days", test = "4 days"),
    test_incomplete = list(metric = "sharpe_ratio", train = "6 days", test = "8 days"))
  cap$wf <- list()
  for (nm in names(sessions_def)) {
    d <- sessions_def[[nm]]
    folds <- ledgr_folds_rolling(dates[1], dates[14] + 1L, train_window = d$train, test_window = d$test)
    wf <- ledgr_walk_forward(ex, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax(d$metric), seed = 1L)
    invisible(lapply(wf$test_runs, close))
    sc <- as.data.frame(wf$scores)
    crit <- sc[sc$metric_name == d$metric, ]
    ev <- unique(sc[c("fold_seq", "window", "candidate_key", "candidate_label", "status", "complete_performance")])
    ev$value <- crit$metric_value[match(paste(ev$fold_seq, ev$window, ev$candidate_key),
                                        paste(crit$fold_seq, crit$window, crit$candidate_key))]
    ev$expected <- expected_state(ev$window, ev$status, ev$complete_performance, ev$value, d$metric)
    cap$wf[[nm]] <- list(evaluations = ev, selected = as.data.frame(wf$selected)[c("fold_seq", "candidate_key")])
    wp <- at(paste0("walk-forward-", nm), wf)
    counts <- table(factor(ev$status[ev$window == "train"], levels = c("DONE", "INCOMPLETE", "FAILED")))
    want <- sprintf("%d train evaluations attempted: %d done, %d incomplete, %d failed.", sum(counts), counts[["DONE"]],
                    counts[["INCOMPLETE"]], counts[["FAILED"]])
    check(paste("walk-forward print", nm), "W1", "the train count line separates done, incomplete and failed",
          any(grepl(want, wp, fixed = TRUE)), c(want, grep("attempted", wp, value = TRUE)))
    tcounts <- table(factor(ev$status[ev$window == "test"], levels = c("DONE", "INCOMPLETE", "FAILED")))
    twant <- sprintf("%d test runs attempted: %d done, %d incomplete, %d failed.", sum(tcounts), tcounts[["DONE"]],
                     tcounts[["INCOMPLETE"]], tcounts[["FAILED"]])
    check(paste("walk-forward print", nm), "W2", "the test count line separates done, incomplete and failed",
          any(grepl(twant, wp, fixed = TRUE)), c(twant, grep("test runs", wp, value = TRUE)))
    check(paste("walk-forward scores", nm), "W3", "the FAILED training candidate has no score row value",
          all(is.na(crit$metric_value[crit$status == "FAILED"])), paste(sum(crit$status == "FAILED"), "rows"))
    sel_status <- ev$status[ev$window == "train" & ev$candidate_key %in% wf$selected$candidate_key]
    check(paste("walk-forward selection", nm), "W4", "selection never takes a FAILED or INCOMPLETE training candidate",
          all(sel_status == "DONE"), paste(sel_status, collapse = ","))
    cmp <- wf$candidate_comparison
    if (!is.null(cmp)) {
      at(paste0("comparison-", nm), cmp)
      tr <- ev[ev$window == "train", ]
      got <- cmp$train_score_state[match(tr$candidate_key, cmp$train_candidate_key)]
      check(paste("comparison", nm), "C1", "every training score state equals the documented definition",
            identical(got, tr$expected), paste(tr$candidate_label, tr$status, signif(tr$value, 4), got, "want", tr$expected))
      failed_states <- got[tr$status == "FAILED"]
      check(paste("comparison", nm), "C2", "a failed candidate is never shown as withheld, incomplete or missing_criterion",
            !any(failed_states %in% c("withheld", "incomplete", "missing_criterion", "observed", "undefined")),
            paste(failed_states, collapse = ","))
      done_states <- got[tr$status == "DONE"]
      check(paste("comparison", nm), "C3", "a DONE candidate is never shown as withheld, incomplete or failed",
            !any(done_states %in% c("withheld", "incomplete", "failed")), paste(done_states, collapse = ","))
      inc_states <- got[tr$status == "INCOMPLETE"]
      check(paste("comparison", nm), "C4", "an INCOMPLETE candidate is never shown as failed, observed or undefined",
            !any(inc_states %in% c("failed", "observed", "undefined")), paste(inc_states, collapse = ","))
      te <- ev[ev$window == "test", ]
      sel <- cmp[cmp$selected, ]
      want_t <- te$expected[match(sel$fold_seq, te$fold_seq)]
      check(paste("comparison", nm), "C5", "the selected row's test score state equals the documented definition",
            identical(sel$test_score_state, want_t), paste(sel$test_status, sel$test_score, sel$test_score_state, "want", want_t))
      cp <- at(paste0("comparison-print-", nm), cmp)
      tally <- grep("^# Train scores:", cp, value = TRUE)
      tab <- table(got)
      want_tally <- paste(sprintf("%d %s", as.integer(tab), names(tab)), collapse = ", ")
      check(paste("comparison print", nm), "C6", "the comparison print tallies the training states it holds",
            identical(tally, paste0("# Train scores: ", want_tally, ".")), tally)
      reopened <- ledgr_walk_forward_open(s, wf$session_id)$candidate_comparison
      check(paste("comparison", nm), "C7", "live and reopened score states are identical",
            identical(reopened$train_score_state, cmp$train_score_state) && identical(reopened$test_score_state, cmp$test_score_state))
    }
  }

  # ---- Committed INCOMPLETE and FAILED runs -------------------------------------
  bt <- ledgr_run(ex, params = list(asset = "AAA"), run_id = "incomplete-run")
  m <- ledgr_compute_metrics(bt)
  cap$run_metrics <- unclass(m)
  check("run metrics", "U1", "a committed INCOMPLETE run withholds annualized return, volatility and Sharpe ratio",
        all(is.na(unlist(m[c("annualized_return", "volatility", "sharpe_ratio")]))) &&
          setequal(attr(m, "withheld"), c("annualized_return", "volatility", "sharpe_ratio")),
        paste(attr(m, "withheld"), collapse = ","))
  utils::capture.output(sv <- tryCatch(summary(bt), error = identity))
  sp2 <- at("summary-incomplete-run", if (inherits(sv, "ledgr_backtest") || inherits(sv, "error")) bt else sv)
  if (!"what" %in% names(formals(getS3method("summary", "ledgr_backtest")))) sp2 <- at("summary-incomplete-run-base", utils::capture.output(summary(bt)))
  check("run summary", "U2", "the summary print states INCOMPLETE and names the withheld metrics in its lead",
        any(grepl("INCOMPLETE", sp2[1:8])) && any(grepl("[Ww]ithheld", sp2[1:8])), sp2[1:8])
  close(bt)
  fr <- tryCatch(ledgr_run(ex, params = list(asset = "FAIL"), run_id = "failed-run"), error = identity)
  ob <- tryCatch(ledgr_run_open(s, "failed-run"), error = identity)
  if (inherits(ob, "error")) {
    check("run summary", "U3", "a committed FAILED run reads as FAILED", NA, paste("open refused:", class(ob)[1]))
  } else {
    comp <- tryCatch(if ("what" %in% names(formals(getS3method("summary", "ledgr_backtest")))) summary(ob, what = "completion")
                     else get("ledgr_run_completion", asNamespace("ledgr"))(ob), error = identity)
    check("run summary", "U3", "a committed FAILED run's completion reads FAILED, never withheld or incomplete",
          if (inherits(comp, "error")) NA else identical(comp$completion_status, "FAILED"),
          if (inherits(comp, "error")) paste("refused:", class(comp)[1]) else comp$completion_status)
    close(ob)
  }

  # ---- M1 evidence (recorded, not gated) ---------------------------------------
  no_status <- sw[setdiff(names(sw), "status")]
  pick <- tryCatch(ledgr_candidate(no_status, "incomplete"), error = identity)
  check("M1 evidence", "M1-2a", "M1 (2): extraction from a sweep without its status column",
        NA, if (inherits(pick, "error")) paste("refused:", class(pick)[1]) else "extracted the INCOMPLETE candidate")
  pick_f <- tryCatch(ledgr_candidate(no_status, "failed", allow_failed = TRUE), error = identity)
  check("M1 evidence", "M1-2b", "M1 (2): extraction of the failed row without its status column",
        NA, if (inherits(pick_f, "error")) paste("refused:", class(pick_f)[1]) else "extracted the FAILED candidate")
  if (!inherits(pick, "error")) {
    pr <- tryCatch(ledgr_promote(ex, pick, run_id = "promoted-incomplete", note = "M1 probe"), error = identity)
    check("M1 evidence", "M1-2c", "M1 (2): promotion of the candidate extracted without status",
          NA, if (inherits(pr, "error")) paste("refused:", class(pr)[1]) else paste("promoted; run status",
                                                                                    ledgr_run_info(s, "promoted-incomplete")$status))
    if (!inherits(pr, "error")) close(pr)
  }
  wide <- tryCatch(ledgr_sweep_returns_wide(sw), error = identity)
  check("M1 evidence", "M1-3", "M1 (3): default wide-return projection",
        NA, if (inherits(wide, "error")) paste("refused:", class(wide)[1]) else
          paste("columns:", paste(names(wide), collapse = ","), "| attributes:",
                paste(setdiff(names(attributes(wide)), c("names", "row.names", "class")), collapse = ",")))
  if (!inherits(wide, "error")) at("wide-returns", wide)
  ledgr_snapshot_close(s)
  cap$checks <- do.call(rbind, checks)
  cap$texts <- texts
  saveRDS(cap, rds)
  cat("captured", nrow(cap$checks), "checks with ledgr from", lib, "\n")
}

ws119_states_compare <- function(base_rds, cand_rds, out) {
  b <- readRDS(base_rds)
  c <- readRDS(cand_rds)
  key <- function(x) paste(x$surface, x$id, sep = " | ")
  bc <- b$checks
  cc <- c$checks
  cc$base_status <- bc$status[match(key(cc), key(bc))]
  cc$base_observed <- bc$observed[match(key(cc), key(bc))]
  cc$verdict <- ifelse(cc$status == "PASS", "ok",
    ifelse(cc$status == "INFO", "recorded",
      ifelse(is.na(cc$base_status) | cc$base_status == "PASS", "NEW: inspection correctness defect", "PRE-EXISTING: record for M1")))
  ws119_write_csv(cc, file.path(out, "score-states.csv"))
  writeLines(c("######## base", b$texts, "######## candidate", c$texts), file.path(out, "score-states-prints.txt"), useBytes = TRUE)
  cat(sprintf("score states: %d checks; %d NEW, %d PRE-EXISTING, %d recorded\n", nrow(cc),
              sum(grepl("^NEW", cc$verdict)), sum(grepl("^PRE", cc$verdict)), sum(cc$verdict == "recorded")))
  print(cc[c("verdict", "surface", "id")], right = FALSE)
}

mode <- args[[1L]]
if (identical(mode, "capture")) {
  ws119_states_capture(args[[2L]], args[[3L]], args[[4L]])
} else if (identical(mode, "compare")) {
  ws119_states_compare(args[[2L]], args[[3L]], args[[4L]])
} else {
  if (length(args) < 4L) stop("usage: score_states.R <base lib> <candidate lib> <out dir> <work dir>")
  libs <- c(base = normalizePath(args[[1L]], winslash = "/", mustWork = TRUE),
            candidate = normalizePath(args[[2L]], winslash = "/", mustWork = TRUE))
  out <- args[[3L]]
  work <- args[[4L]]
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  rds <- c(base = file.path(work, "states-base.rds"), candidate = file.path(work, "states-candidate.rds"))
  for (role in names(libs)) {
    st <- ws119_child(c("capture", libs[[role]], rds[[role]], file.path(work, role)), file.path(work, paste0("tmp-", role)))
    if (st != 0L) stop("capture failed: ", role)
  }
  quit(status = ws119_child(c("compare", rds[["base"]], rds[["candidate"]], out), file.path(work, "tmp-compare")))
}
