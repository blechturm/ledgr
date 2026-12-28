# WS11b C1/C2 probe: walk-forward navigation and resource ownership.
#
#   Rscript nav_probe.R <out dir> <work dir>
#
# Installed ledgr from the WS11b audit library, public calls only, except the
# block marked INTERNAL (C2 handle state), which runs after the public answer
# is recorded. One fault is planted with testthat::with_mocked_bindings (a
# test-run scoring failure after successful execution), as in
# tests/testthat/test-walk-forward-fold-lifecycle.R; no test helper is sourced.
# Writes <out>/nav_checks.csv and <out>/nav_log.txt. Stores go under <work>.
# Audit library first, then the default user library (see ../environment.md).
.libPaths(c("E:/ledgr-tmp/ws11b/lib", .libPaths()))
args <- commandArgs(TRUE)
out <- args[[1L]]
work <- file.path(args[[2L]], format(Sys.time(), "run-%Y%m%d-%H%M%S"))
dir.create(out, recursive = TRUE, showWarnings = FALSE)
dir.create(work, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(args[[2L]], "tmp"))
suppressPackageStartupMessages(library(ledgr))
options(width = 100)

checks <- list()
logs <- character()
obs_text <- function(x) {
  if (inherits(x, "condition")) return(paste0("<", class(x)[[1L]], "> ", conditionMessage(x)))
  if (is.null(x)) return("NULL")
  if (is.list(x)) return(vapply(x, function(e) paste(trimws(format(e)), collapse = ","), ""))
  trimws(format(x))
}
rec <- function(fixture, id, question, observed, ok = NA) {
  checks[[length(checks) + 1L]] <<- data.frame(fixture = fixture, id = id, question = question,
    result = if (is.na(ok)) "INFO" else if (isTRUE(ok)) "YES" else "NO",
    observed = substr(gsub("[\r\n]+", " ", paste(obs_text(observed), collapse = " | ")), 1L, 600L),
    stringsAsFactors = FALSE)
}
show <- function(label, x) logs <<- c(logs, paste("####", label), utils::capture.output(print(x)), "")
attempt <- function(expr) tryCatch(expr, error = function(e) e)
is_err <- function(x) inherits(x, "error")
utc <- function(x) as.POSIXct(x, tz = "UTC")

bars_of <- function(prices, hour = 0) {
  n <- length(prices[[1L]])
  ts <- utc("2020-01-01") + 86400 * (seq_len(n) - 1L) + hour * 3600
  b <- do.call(rbind, lapply(names(prices), function(id) data.frame(instrument_id = id, ts_utc = ts,
    open = prices[[id]], high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000,
    stringsAsFactors = FALSE)))
  b[!is.na(b$close), ]
}
declared_snapshot <- function(prices, families, path, id) {
  n <- length(prices[[1L]])
  sess <- ledgr_facts_sessions(data.frame(session_date = as.Date("2020-01-01") + seq_len(n) - 1L,
    status = "open", session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = utc("2019-12-31")), "V", knowledge = "evidenced")
  ledgr_snapshot_from_df(bars_of(prices, 16), instruments_df = data.frame(instrument_id = names(prices)),
    facts = do.call(ledgr_facts, c(list(sess), families)), price_basis = "split_adjusted",
    db_path = path, snapshot_id = id)
}
terminal_fact <- function(ids, day, label) {
  at <- utc("2020-01-01 16:00:00") + (day - 1) * 86400
  ledgr_facts_lifetime(data.frame(instrument_id = ids, effective_from = at, knowledge_time = at - 1,
    assertion = "known_inactive", terminal_event = label))
}
run_ids_of <- function(test_runs) vapply(test_runs, function(x) if (is.character(x)) x else x$run_id, "")
store_movable <- function(path) {
  moved <- paste0(path, ".moved")
  ok <- suppressWarnings(file.rename(path, moved))
  if (ok) file.rename(moved, path)
  ok
}

# The navigation questions, asked of one live or reopened result.
navigate <- function(fx, mode, wf, snapshot, instrument) {
  folds <- wf$folds
  ids <- run_ids_of(wf$test_runs)
  rec(fx, paste0(mode, "-shape"), "wf$test_runs: element class, names, length against folds",
      c(paste("status", wf$status), paste("n_folds", nrow(folds)), paste("n_test_runs", length(wf$test_runs)),
        paste("element class", paste(unique(vapply(wf$test_runs, function(x) class(x)[[1L]], "")), collapse = "/")),
        paste("named", !is.null(names(wf$test_runs))),
        paste("fold sources", paste(folds$selection_source, collapse = ",")),
        paste("fold status", paste(folds$status, collapse = ","))))
  for (k in folds$fold_seq) {
    fold_id <- as.character(folds$test_run_id[folds$fold_seq == k])
    pos <- if (k <= length(ids)) ids[[k]] else NA_character_
    rec(fx, sprintf("%s-position-%d", mode, k), sprintf("Is wf$test_runs[[%d]] fold %d's test run?", k, k),
        c(paste("fold test_run_id", fold_id), paste("test_runs[[k]]", pos)), ok = identical(pos, fold_id))
  }
  in_list <- folds$test_run_id[!is.na(folds$test_run_id)] %in% ids
  rec(fx, paste0(mode, "-listed"), "Is every fold's recorded test_run_id among wf$test_runs?",
      paste(folds$fold_seq[!is.na(folds$test_run_id)], folds$status[!is.na(folds$test_run_id)],
            ifelse(in_list, "listed", "NOT listed")), ok = all(in_list))
  cmp <- wf$candidate_comparison
  sel <- cmp[cmp$selected, ]
  rec(fx, paste0(mode, "-keys"), "Do the selected comparison rows, wf$selected and wf$folds name one test_run_id per fold?",
      paste(sel$fold_seq, sel$test_run_id), ok = identical(sel$test_run_id,
        as.character(folds$test_run_id[match(sel$fold_seq, folds$fold_seq)])) &&
        identical(as.character(wf$selected$test_run_id), as.character(folds$test_run_id[match(wf$selected$fold_seq, folds$fold_seq)])))
  rec(fx, paste0(mode, "-trainkey"), "For selected rows, does the training key equal the test key (key matching across windows)?",
      paste(sel$fold_seq, sel$selection_source, substr(sel$train_candidate_key, 1, 8), substr(sel$test_candidate_key, 1, 8),
            substr(folds$selected_candidate_key[match(sel$fold_seq, folds$fold_seq)], 1, 8)),
      ok = identical(sel$train_candidate_key, sel$test_candidate_key))
  metric <- wf$selection_metric
  for (k in folds$fold_seq) {
    id <- as.character(folds$test_run_id[folds$fold_seq == k])
    if (is.na(id)) {
      cand <- attempt(ledgr_candidate(wf, k))
      rec(fx, sprintf("%s-fold%d-notest", mode, k), "A fold without a test: what do candidate extraction and the comparison say?",
          c(paste("candidate", obs_text(if (is_err(cand)) cand else cand$candidate_id)),
            paste("comparison test states", paste(unique(cmp$test_score_state[cmp$fold_seq == k]), collapse = ","))))
      next
    }
    info <- attempt(ledgr_run_info(snapshot, id))
    bt <- attempt(ledgr_run_open(snapshot, id))
    row <- sel[sel$fold_seq == k, ]
    if (is_err(bt)) {
      rec(fx, sprintf("%s-fold%d-open", mode, k), "Can the fold's held-out run be opened by its recorded ID?",
          c(paste("fold status", folds$status[folds$fold_seq == k]),
            paste("run status", if (is_err(info)) obs_text(info) else info$status),
            paste("open", obs_text(bt)),
            paste("comparison test", row$test_status, row$test_score_state)), ok = FALSE)
    } else {
      fills <- attempt(ledgr_results(bt, "fills"))
      comp <- attempt(summary(bt, what = "completion"))
      m <- attempt(ledgr_compute_metrics(bt))
      diag <- attempt(ledgr_results(bt, "diagnostics"))
      why <- attempt(ledgr_run_explain(bt, instrument))
      deg <- wf$degradation$test_metric_value[wf$degradation$fold_seq == k]
      mine <- if (is_err(m)) NA_real_ else m[[metric]]
      rec(fx, sprintf("%s-fold%d-open", mode, k), "Opened by recorded ID: fills, completion, metric, diagnostics, explanation",
          c(paste("fold status", folds$status[folds$fold_seq == k]), paste("run status", info$status),
            paste("fills", if (is_err(fills)) obs_text(fills) else nrow(fills)),
            paste("completion", if (is_err(comp)) obs_text(comp) else comp$completion_status),
            paste(metric, "from run", mine, "| degradation", deg, "| comparison", row$test_score, row$test_score_state),
            paste("withheld", paste(if (is_err(m)) "" else attr(m, "withheld"), collapse = ",")),
            paste("diagnostics", if (is_err(diag)) obs_text(diag) else nrow(diag)),
            paste("explain", if (is_err(why)) obs_text(why) else nrow(why))), ok = TRUE)
      if (identical(mode, "live")) {
        j <- match(id, ids)
        if (!is.na(j)) {
          same <- attempt(identical(ledgr_results(wf$test_runs[[j]], "fills"), fills) &&
                            identical(ledgr_results(wf$test_runs[[j]], "equity"), ledgr_results(bt, "equity")))
          rec(fx, sprintf("%s-fold%d-handle", mode, k), "Live handle and ledgr_run_open() give identical fills and equity",
              obs_text(same), ok = isTRUE(same))
        }
      }
      close(bt)
    }
    cand <- attempt(ledgr_candidate(wf, k))
    walk <- if (is_err(cand)) NULL else cand$provenance$walk_forward
    rec(fx, sprintf("%s-fold%d-candidate", mode, k), "ledgr_candidate(wf, fold_seq): what it gives and whether it names the test run",
        if (is_err(cand)) obs_text(cand) else c(paste("candidate_id", cand$candidate_id),
          paste("params", paste(names(cand$params), unlist(cand$params), collapse = ";")),
          paste("walk_forward fields", paste(names(walk), collapse = ",")),
          paste("test_run_id matches fold", identical(walk$test_run_id, id)),
          paste("source fold", walk$selection_source_fold_seq)))
  }
}

# ---- Fixture S: declared sessions; none, train and previous folds; failing and incomplete training ----
fxS <- function() {
  na <- rep(NA_real_, 10)
  terminal <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "CCC", "DDD"),
    effective_from = utc("2020-01-10 16:00:00"), knowledge_time = utc("2020-01-10 15:59:59"),
    assertion = "known_inactive", terminal_event = c("delisted", "bankruptcy", "delisted")))
  path <- file.path(work, "states.duckdb")
  s <- declared_snapshot(list(AAA = c(rep(10, 10), na), BBB = c(rep(10, 6), 11, 13, 14, 17, rep(17, 10)),
    CCC = c(rep(30, 6), 29, 27, 28, 25, na), DDD = c(rep(20, 6), 21, 23, 22, 24, na)),
    list(terminal), path, "states")
  exp <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$hold()
    if (params$asset == "boom") stop("planted training failure")
    if (params$asset != "none" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-06") t[[params$asset]] <- 1
    t
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
  corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  assets <- c("AAA", "BBB", "CCC", "DDD", "none", "boom")
  grid <- do.call(ledgr_grid_named, stats::setNames(lapply(assets, function(a) list(strategy = list(asset = a))), assets))
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-20T23:59:59Z", train_window = "5 days", test_window = "5 days")
  wf <- ledgr_walk_forward(exp, grid, folds, ledgr_rule_argmax("sharpe_ratio"))
  show("S live print", wf)
  show("S live folds", as.data.frame(wf$folds)[c("fold_seq", "status", "selection_source", "test_run_id")])
  navigate("S", "live", wf, s, "BBB")
  sid <- wf$session_id
  live <- wf
  invisible(lapply(wf$test_runs, close))
  ledgr_snapshot_close(s)
  s2 <- ledgr_snapshot_open(path, "states", verify = TRUE)
  listed <- ledgr_walk_forward_list(s2)
  rec("S", "reopen-list", "Can a colleague find the session without its ID?", paste(listed$session_id == sid, listed$status, listed$n_folds),
      ok = sid %in% listed$session_id)
  ro <- ledgr_walk_forward_open(s2, sid)
  for (f in c("folds", "scores", "degradation", "selected", "candidate_comparison")) {
    rec("S", paste0("reopen-equal-", f), sprintf("Is reopened %s identical to live?", f), "", ok = identical(ro[[f]], live[[f]]))
  }
  rec("S", "reopen-testruns", "Reopened test_runs: same run IDs, same order as live?",
      c(paste(run_ids_of(ro$test_runs), collapse = ","), paste(run_ids_of(live$test_runs), collapse = ",")),
      ok = identical(run_ids_of(ro$test_runs), run_ids_of(live$test_runs)))
  navigate("S", "reopened", ro, s2, "BBB")
  rl <- ledgr_run_list(s2)
  show("S run list", rl)
  rec("S", "runlist", "Does ledgr_run_list() show the test runs and a link to session or fold?",
      c(paste("columns", paste(names(rl), collapse = ",")), paste("test runs listed", all(run_ids_of(ro$test_runs) %in% rl$run_id))))
  info <- ledgr_run_info(s2, run_ids_of(ro$test_runs)[[1L]])
  rec("S", "runinfo", "Does ledgr_run_info() of a test run name its session or fold?", paste(names(info), collapse = ","))
  ledgr_snapshot_close(s2)
}

# ---- Fixture P: declared sessions; the second test window stops INCOMPLETE (PARTIAL session) ----
fxP <- function(tag, planted = FALSE) {
  path <- file.path(work, paste0(tag, ".duckdb"))
  s <- declared_snapshot(list(AAA = c(10:17, rep(NA_real_, 4)), CLOCK = rep(1, 12)),
    list(terminal_fact("AAA", 8L, "delisted")), path, tag)
  exp <- ledgr_experiment(s, function(ctx, params) {
    targets <- ctx$hold()
    if (ctx$ts_utc < "2020-01-08") targets[["AAA"]] <- 1
    targets
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
  corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z", train_window = "3 days", test_window = "3 days")
  go <- function() ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr_rule_argmax("annualized_return"))
  wf <- if (planted) {
    compute <- ledgr::ledgr_compute_metrics
    testthat::with_mocked_bindings(go(), ledgr_compute_metrics = function(bt, ...) {
      if (grepl("_fold_2_", bt$run_id, fixed = TRUE)) rlang::abort("planted metric production failure", class = "planted_score_error")
      compute(bt, ...)
    }, .package = "ledgr")
  } else go()
  show(paste(tag, "live print"), wf)
  navigate(tag, "live", wf, s, "AAA")
  sid <- wf$session_id
  invisible(lapply(wf$test_runs, close))
  ledgr_snapshot_close(s)
  s2 <- ledgr_snapshot_open(path, tag, verify = TRUE)
  ro <- ledgr_walk_forward_open(s2, sid)
  rec(tag, "reopen-equal", "Reopened folds, scores, degradation and comparison identical to live?", "",
      ok = identical(ro$folds, wf$folds) && identical(ro$scores, wf$scores) && identical(ro$candidate_comparison, wf$candidate_comparison))
  navigate(tag, "reopened", ro, s2, "AAA")
  ledgr_snapshot_close(s2)
}

# ---- Fixture PB: bar-native clock; a refused dividend posting stops the second test window ----
# Recipe after M1's reopen probe (branch fix/m1-incomplete-reopen history,
# dev/audit/m1/reopen/probe.R): the same holding on the bar clock.
fxPB <- function() {
  path <- file.path(work, "pb.duckdb")
  at <- utc("2020-01-08 16:00:00")
  div <- ledgr_facts_equity_corporate_actions(data.frame(fact_id = "dividend", subtype = "ordinary_cash_dividend",
    parent_instrument_id = "AAA", entitlement_time = at, effective_time = at, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1.25, gross_cash_validated = TRUE,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "probe"))
  s <- ledgr_snapshot_from_df(bars_of(list(AAA = rep(10, 12)), 16), instruments_df = data.frame(instrument_id = "AAA"),
    facts = ledgr_facts(div), price_basis = "split_adjusted", db_path = path, snapshot_id = "pb")
  exp <- ledgr_experiment(s, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    corporate_action_policy = ledgr_corporate_actions(cash_posting = "refuse"), cost_model = ledgr_cost_zero())
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z", train_window = "3 days", test_window = "3 days")
  wf <- attempt(ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr_rule_argmax("annualized_return")))
  if (is_err(wf)) {
    rec("PB", "live-result", "Bar-clock session with a stopped test window", obs_text(wf), ok = FALSE)
    ledgr_snapshot_close(s)
    return(invisible())
  }
  show("PB live print", wf)
  navigate("PB", "live", wf, s, "AAA")
  j <- match(wf$folds$test_run_id[wf$folds$fold_seq == 2L], run_ids_of(wf$test_runs))
  lh <- wf$test_runs[[j]]
  lc <- attempt(summary(lh, what = "completion"))
  le <- attempt(ledgr_results(lh, "equity"))
  rec("PB", "live-fold2-handle-only", "Can the stopped test run still be read through the live handle?",
      c(paste("completion", if (is_err(lc)) obs_text(lc) else paste(lc$completion_status, lc$stop_reason)),
        paste("equity rows", if (is_err(le)) obs_text(le) else nrow(le))), ok = !is_err(lc) && !is_err(le))
  sid <- wf$session_id
  invisible(lapply(wf$test_runs, close))
  ledgr_snapshot_close(s)
  s2 <- ledgr_snapshot_open(path, "pb", verify = TRUE)
  ro <- attempt(ledgr_walk_forward_open(s2, sid))
  rec("PB", "reopen", "Does the session itself reopen?", if (is_err(ro)) obs_text(ro) else ro$status, ok = !is_err(ro))
  if (!is_err(ro)) navigate("PB", "reopened", ro, s2, "AAA")
  ledgr_snapshot_close(s2)
}

# ---- Fixtures F and X: bar-native sessions that end FAILED after a completed fold ----
# F: the fold-2 test run executes DONE, then its scoring fails (planted).
# X: the strategy errors in the last test window (a failed test execution).
fx_failed <- function(tag) {
  path <- file.path(work, paste0(tag, ".duckdb"))
  s <- ledgr_snapshot_from_df(bars_of(list(AAA = as.numeric(10:21))), db_path = path, snapshot_id = tag)
  exp <- ledgr_experiment(s, function(ctx, params) {
    if (substr(ctx$ts_utc, 1L, 10L) >= params$fail_from) stop("planted test-window failure")
    c(AAA = params$qty)
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-12", train_window = "3 days", test_window = "3 days")
  # Two folds: train days 1-3 / test 4-6, train 4-6 / test 7-9. Day 8 is in
  # the second test window only.
  fail_from <- if (identical(tag, "X")) "2020-01-08" else "9999-12-31"
  go <- function() ledgr_walk_forward(exp, data.frame(qty = c(1, 2), fail_from = fail_from), folds,
                                      ledgr_rule_argmax("annualized_return"))
  res <- if (identical(tag, "F")) {
    compute <- ledgr::ledgr_compute_metrics
    attempt(testthat::with_mocked_bindings(go(), ledgr_compute_metrics = function(bt, ...) {
      if (grepl("_fold_2_", bt$run_id, fixed = TRUE)) rlang::abort("planted metric production failure", class = "planted_score_error")
      compute(bt, ...)
    }, .package = "ledgr"))
  } else attempt(go())
  rec(tag, "live-result", "Does the researcher receive a live result when the session ends FAILED?", obs_text(res), ok = !is_err(res))
  ledgr_snapshot_close(s)
  rec(tag, "leak", "After the refused call and closing the snapshot, can the store file be moved (no leaked handle)?",
      "", ok = store_movable(path))
  s2 <- ledgr_snapshot_open(path, tag, verify = TRUE)
  listed <- ledgr_walk_forward_list(s2)
  show(paste(tag, "session list"), listed)
  sid <- listed$session_id[[1L]]
  ro <- attempt(ledgr_walk_forward_open(s2, sid))
  if (is_err(ro)) {
    rec(tag, "reopen", "Can the FAILED session be reopened?", obs_text(ro), ok = FALSE)
  } else {
    show(paste(tag, "reopened print"), ro)
    show(paste(tag, "reopened folds"), as.data.frame(ro$folds)[c("fold_seq", "status", "selection_source", "test_run_id")])
    show(paste(tag, "reopened comparison (selected)"),
         as.data.frame(ro$candidate_comparison[ro$candidate_comparison$selected, c("fold_seq", "fold_status", "test_run_id", "test_status", "test_score_state")]))
    navigate(tag, "reopened", ro, s2, "AAA")
  }
  rr <- ledgr_run_list(s2)
  rec(tag, "runlist-status", "Run statuses in ledgr_run_list()", paste(rr$run_id, rr$status))
  ledgr_snapshot_close(s2)
}

# ---- Fixture B: bar-native DONE session (help-page shape) and the C2 ownership checks ----
fxB <- function() {
  path <- file.path(work, "bars.duckdb")
  bars <- ledgr_sim_bars(n_instruments = 2, n_days = 60, seed = 1)
  s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "bars")
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), s, function(ctx, params) {
    targets <- ctx$flat()
    targets[] <- params$qty
    targets
  }, cost_model = ledgr_cost_zero())
  folds <- ledgr_folds_rolling(start = min(bars$ts_utc), end = max(bars$ts_utc), train_window = "5 weeks",
                               test_window = "3 weeks", step = "3 weeks")
  wf <- ledgr_walk_forward(exp, grid = data.frame(qty = c(1, 2)), folds = folds,
                           selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
  navigate("B", "live", wf, s, unique(bars$instrument_id)[[1L]])
  wal <- function() file.exists(paste0(path, ".wal"))
  # C2: ownership, observed through public behaviour first.
  ledgr_snapshot_close(s)
  rec("B", "c2-unclosed-movable", "Live handles never closed, snapshot closed: can the store file be moved?",
      paste("wal present", wal()), ok = store_movable(path))
  f1 <- ledgr_results(wf$test_runs[[1L]], "fills")
  rec("B", "c2-after-read-movable", "After a read through a live handle, can the store file be moved?",
      paste("wal present", wal()), ok = store_movable(path))
  # INTERNAL: whether each live handle holds a connection (diagnostic only).
  held <- vapply(wf$test_runs, function(b) {
    con <- b$.state$con
    !is.null(con) && DBI::dbIsValid(con)
  }, NA)
  rec("B", "c2-internal-held", "INTERNAL: does any live test-run handle hold an open connection?", paste(held, collapse = ","))
  first <- attempt(invisible(lapply(wf$test_runs, close)))
  again <- attempt(invisible(lapply(wf$test_runs, close)))
  rec("B", "c2-close-twice", "Does the taught idiom run, and run again (repeated closure)?",
      c(obs_text(if (is_err(first)) first else "ok"), obs_text(if (is_err(again)) again else "ok")),
      ok = !is_err(first) && !is_err(again))
  after <- attempt(ledgr_results(wf$test_runs[[1L]], "fills"))
  rec("B", "c2-read-after-close", "Can a closed live handle still be read?", if (is_err(after)) obs_text(after) else paste(nrow(after), "fills"),
      ok = !is_err(after) && identical(after, f1))
  cw <- attempt(close(wf))
  rec("B", "c2-close-wf", "What does close(wf) do today?", obs_text(if (is_err(cw)) cw else "returned"))
  s2 <- ledgr_snapshot_open(path, "bars", verify = TRUE)
  ro <- ledgr_walk_forward_open(s2, wf$session_id)
  navigate("B", "reopened", ro, s2, unique(bars$instrument_id)[[1L]])
  rclose <- attempt(invisible(lapply(ro$test_runs, close)))
  rec("B", "c2-close-reopened", "Does the taught idiom run on a reopened result?", obs_text(if (is_err(rclose)) rclose else "ok"),
      ok = !is_err(rclose))
  h <- ledgr_run_open(s2, run_ids_of(ro$test_runs)[[1L]])
  invisible(lapply(wf$test_runs, close))
  hr <- attempt(ledgr_results(h, "fills"))
  rec("B", "c2-independent", "A separately opened handle survives closing the walk-forward handles", if (is_err(hr)) obs_text(hr) else paste(nrow(hr), "fills"),
      ok = !is_err(hr))
  rec("B", "c2-open-unclosed-movable", "With a ledgr_run_open() handle not closed and the snapshot closed, can the store file be moved?",
      "", ok = { ledgr_snapshot_close(s2); store_movable(path) })
  close(h)
  rec("B", "c2-final-movable", "After every close, can the store file be moved?", paste("wal present", wal()), ok = store_movable(path))
  # An unclosed handle reaching garbage collection.
  s3 <- ledgr_snapshot_open(path, "bars", verify = TRUE)
  local({
    h2 <- ledgr_run_open(s3, run_ids_of(ro$test_runs)[[1L]])
    invisible(ledgr_results(h2, "fills"))
  })
  msgs <- character()
  withCallingHandlers(invisible(gc()), message = function(m) {
    msgs <<- c(msgs, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  rec("B", "c2-gc-unclosed", "An unclosed handle reaching garbage collection: what does the researcher see?",
      if (length(msgs)) msgs else "no message")
  ledgr_snapshot_close(s3)
  # A colleague's store that is read-only on disk.
  ro_path <- file.path(work, "bars-readonly.duckdb")
  file.copy(path, ro_path)
  Sys.chmod(ro_path, "0444")
  s4 <- attempt(ledgr_snapshot_open(ro_path, "bars", verify = TRUE))
  if (is_err(s4)) {
    rec("B", "c2-readonly", "Read-only store: snapshot open", obs_text(s4), ok = FALSE)
  } else {
    w4 <- attempt(ledgr_walk_forward_open(s4, wf$session_id))
    h4 <- attempt(ledgr_run_open(s4, run_ids_of(ro$test_runs)[[1L]]))
    r4 <- if (is_err(h4)) h4 else attempt(ledgr_results(h4, "fills"))
    c4 <- if (is_err(h4)) h4 else attempt(close(h4))
    rec("B", "c2-readonly", "Read-only store: open session, open test run, read fills, close the handle",
        c(paste("session", if (is_err(w4)) obs_text(w4) else w4$status),
          paste("run", if (is_err(h4)) obs_text(h4) else "opened"),
          paste("fills", if (is_err(r4)) obs_text(r4) else nrow(r4)),
          paste("close", if (is_err(c4)) obs_text(c4) else "ok")),
        ok = !is_err(w4) && !is_err(h4) && !is_err(r4) && !is_err(c4))
    attempt(ledgr_snapshot_close(s4))
  }
  Sys.chmod(ro_path, "0666")
}

fixtures <- list(S = fxS, P = function() fxP("P"), PSF = function() fxP("PSF", planted = TRUE), PB = fxPB,
                 F = function() fx_failed("F"), X = function() fx_failed("X"), B = fxB)
# Any auto-checkpoint message from an unclosed handle, whenever garbage
# collection runs its finalizer, is recorded against the fixture running then.
current <- "start"
globalCallingHandlers(message = function(m) {
  if (grepl("auto-checkpointed", conditionMessage(m), fixed = TRUE)) {
    rec(current, "gc-message", "Auto-checkpoint message from an unclosed handle, emitted while this step ran",
        conditionMessage(m))
    invokeRestart("muffleMessage")
  }
})
for (nm in names(fixtures)) {
  current <- nm
  r <- attempt(fixtures[[nm]]())
  if (is_err(r)) rec(nm, "fixture-error", "The fixture stopped", obs_text(r), ok = FALSE)
}
current <- "after all fixtures (explicit gc)"
# Messages emitted outside any handler (a finalizer) go to the console; keep
# them in a file as well.
stderr_con <- file(file.path(out, "nav_stderr.txt"), open = "wt")
sink(stderr_con, type = "message")
invisible(gc())
invisible(gc())
sink(type = "message")
close(stderr_con)
res <- do.call(rbind, checks)
utils::write.csv(res, file.path(out, "nav_checks.csv"), row.names = FALSE)
writeLines(c(sprintf("ledgr %s; R %s; %s", utils::packageVersion("ledgr"), getRversion(), format(Sys.time(), tz = "UTC", usetz = TRUE)),
             "", logs), file.path(out, "nav_log.txt"), useBytes = TRUE)
cat(sprintf("%d checks: %d YES, %d NO, %d INFO\n", nrow(res), sum(res$result == "YES"), sum(res$result == "NO"), sum(res$result == "INFO")))
print(res[res$result == "NO", c("fixture", "id")], right = FALSE)
