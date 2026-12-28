# Installed Cut 58. CLI arguments are scratch directory and evidence CSV.
.libPaths(c('E:/ledgr-tmp/ws11b/lib', .libPaths()))
library(ledgr)
args <- commandArgs(TRUE)
work <- tempfile('folds-', tmpdir = args[[1L]])
dir.create(work)
rows <- list()
record <- function(case, mode, check, observed) {
  rows[[length(rows) + 1L]] <<- data.frame(case, mode, check, observed = paste(observed, collapse = ' | '))
}
attempt <- function(x) tryCatch(x, error = identity, interrupt = identity)
first_class <- function(x) class(x)[[1L]]
close_handles <- function(xs) {
  for (x in xs) if (inherits(x, 'ledgr_backtest')) close(x)
}
id_of <- function(x) {
  if (is.null(x)) return(NA_character_)
  if (is.character(x)) return(x)
  x$run_id
}
is_empty <- function(xs) vapply(xs, is.null, logical(1))
was_released <- function(state) isTRUE(state$closed) && is.null(state$con)
test_rows <- function(wf) !is.na(wf$folds$test_run_id) & wf$folds$status %in% c('DONE', 'PARTIAL')

# Representation control on real results. No namespace patches to construct it.
aligned_view <- function(wf) {
  fold <- wf$folds
  if (!identical(fold$fold_seq, seq_len(nrow(fold)))) stop('noncontiguous recorded sequence')
  exposed <- test_rows(wf)
  out <- setNames(vector('list', nrow(fold)), as.character(fold$fold_seq))
  stopifnot(identical(vapply(wf$test_runs, id_of, ''), fold$test_run_id[exposed]))
  out[exposed] <- wf$test_runs
  out
}

inspect <- function(case, mode, wf, snapshot, planned) {
  f <- wf$folds
  stopifnot(nrow(f) <= planned, identical(f$fold_seq, seq_len(nrow(f))))
  aligned <- aligned_view(wf)
  named_compact <- setNames(wf$test_runs, as.character(f$fold_seq[test_rows(wf)]))
  stopifnot(length(aligned) == nrow(f), identical(names(aligned), as.character(f$fold_seq)))
  record(case, mode, 'session; planned/recorded/compact/aligned',
         c(wf$status, planned, nrow(f), length(wf$test_runs), length(aligned)))
  for (k in f$fold_seq) {
    want <- if (test_rows(wf)[k]) f$test_run_id[k] else NA_character_
    by_id <- if (!is.na(f$test_run_id[k])) attempt(ledgr_run_open(snapshot, f$test_run_id[k])) else NULL
    stopifnot(identical(aligned[[k]], aligned[[as.character(k)]]),
              identical(id_of(aligned[[k]]), want), identical(id_of(named_compact[[as.character(k)]]), want))
    if (inherits(by_id, 'ledgr_backtest')) {
      stopifnot(identical(by_id$run_id, f$test_run_id[k]))
      if (mode == 'live' && !is.na(want)) {
        stopifnot(identical(ledgr_results(aligned[[k]], 'equity'), ledgr_results(by_id, 'equity')))
      }
      close(by_id)
    }
    compact <- if (k <= length(wf$test_runs)) id_of(wf$test_runs[[k]]) else NA_character_
    compact_named <- if (k <= length(named_compact)) id_of(named_compact[[k]]) else NA_character_
    stopifnot(identical(compact, compact_named))
    if (case == 'first-empty' && k == 2L) {
      stopifnot(!is.na(compact), compact != want, identical(compact, f$test_run_id[3L]))
    }
    comp <- wf$candidate_comparison
    state <- unique(comp$test_score_state[comp$fold_seq == k & comp$selected])
    record(case, mode, sprintf('fold %d: outcome; source; recorded ID; compact numeric owner; aligned; ID open; score', k),
           c(f$status[k], f$selection_source[k], if (is.na(f$test_run_id[k])) 'none' else f$test_run_id[k],
             match(compact, f$test_run_id, incomparables = NA), if (is.na(want)) 'NULL' else first_class(aligned[[k]]),
             if (is.null(by_id)) 'no ID' else first_class(by_id), if (length(state)) state else 'no selected row'))
  }
  if (any(is_empty(aligned))) {
    record(case, mode, 'old cleanup on explicit empty entry', first_class(attempt(close(NULL))))
  }
  if (case == 'first-empty') {
    stopifnot(is.null(aligned[['not-a-fold']]), is.null(aligned[['1']]),
              identical(unname(Filter(Negate(is.null), aligned)), wf$test_runs),
              identical(id_of(aligned[2:4][[1L]]), f$test_run_id[2L]))
    record(case, mode, 'unknown string and empty fold both NULL; compact iteration still expressible',
           c(is.null(aligned[['not-a-fold']]), is.null(aligned[['1']]), length(Filter(Negate(is.null), aligned))))
  }
  close_handles(aligned)
  invisible(aligned)
}

utc <- function(x) as.POSIXct(x, tz = 'UTC')
days <- utc('2020-01-01') + 86400 * 0:14
settings <- data.frame(row.names = 1)
strategy <- function(ctx, params) c(AAA = 1)
varying <- function(ctx, params) {
  day <- as.integer(substr(ctx$ts_utc, 9L, 10L))
  if (day >= params$first && day <= params$first + 2L) c(AAA = 1) else ctx$flat()
}
scripted_error <- function(ctx, params) {
  if (substr(ctx$ts_utc, 1L, 10L) >= '2020-01-08') stop('test-window strategy error')
  c(AAA = 1)
}
generated <- ledgr_folds_rolling(days[1L], days[15L] + 86399, '3 days', '3 days')
anchored <- ledgr_folds_anchored(days[1L], days[15L] + 86399, '3 days', '3 days')
explicit_folds <- lapply(1:4, function(k) {
  i <- 3L * (k - 1L) + 1L
  ledgr_fold(days[i], days[i + 3L] - 1, days[i + 3L], days[i + 5L] + 86399, fold_seq = k)
})
explicit <- ledgr:::ledgr_fold_list(explicit_folds)
stopifnot(length(generated) == 4L, length(anchored) == 4L)
constructor_refusal <- attempt(ledgr:::ledgr_fold_list(explicit_folds[c(1L, 3L)]))
stopifnot(inherits(constructor_refusal, 'ledgr_walk_forward_invalid_fold_window'))
record('explicit', 'constructor', 'rejects gapped explicit input', first_class(constructor_refusal))

interrupt <- function() stop(structure(list(message = 'planted interrupt', call = NULL), class = c('interrupt', 'condition')))

fixture <- function(case, strat = strategy, grid = settings, folds = generated,
                    metric = 'annualized_return', fault = NULL, partial = FALSE,
                    score_partial = FALSE, no_selection = 'previous') {
  path <- file.path(work, paste0(case, '.duckdb'))
  price <- if (partial) rep(10, length(days)) else 20 + cumsum(1 + seq_along(days) %% 3)
  bars <- data.frame(ts_utc = days, instrument_id = 'AAA', open = price, high = price, low = price, close = price, volume = 100)
  facts <- NULL
  opening <- ledgr_opening(1000)
  if (partial) {
    at <- days[8L]
    dividend <- ledgr_facts_equity_corporate_actions(data.frame(
      fact_id = 'dividend', subtype = 'ordinary_cash_dividend', parent_instrument_id = 'AAA',
      entitlement_time = at, effective_time = at, complete = TRUE, provenance_tier = 'snapshot_bound',
      gross_cash_per_parent_unit = 1.25, gross_cash_validated = TRUE,
      recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = 'probe'))
    facts <- ledgr_facts(dividend)
    opening <- ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10))
    strat <- function(ctx, params) ctx$hold()
  }
  s <- ledgr_snapshot_from_df(bars, facts = facts, price_basis = 'split_adjusted', db_path = path, snapshot_id = case)
  exp <- ledgr_experiment(s, strat, opening = opening, cost_model = ledgr_cost_zero(),
    corporate_action_policy = if (partial) ledgr_corporate_actions(cash_posting = 'refuse') else ledgr_corporate_actions())
  go <- function() ledgr_walk_forward(exp, grid, folds, ledgr_rule_argmax(metric), no_selection = no_selection)
  close_run <- ledgr:::close.ledgr_backtest
  events <- new.env(parent = emptyenv())
  events$closed <- list()
  watch_close <- function(con, ...) {
    on.exit({events$closed[[con$run_id]] <- con$.state})
    close_run(con, ...)
  }
  wf <- testthat::with_mocked_bindings(attempt({
    if (identical(fault, 'score') || score_partial) {
      compute <- ledgr::ledgr_compute_metrics
      testthat::with_mocked_bindings(go(), ledgr_compute_metrics = function(bt, ...) {
        if (grepl('_fold_2_', bt$run_id, fixed = TRUE)) rlang::abort('planted metric error', class = 'challenge_score_failure')
        compute(bt, ...)
      }, .package = 'ledgr')
    } else if (identical(fault, 'interrupt-prefix')) {
      withr::with_options(list(ledgr.walk_forward_interrupt_after_completed_folds = 2L), go())
    } else if (identical(fault, 'interrupt-empty')) {
      testthat::with_mocked_bindings(go(), ledgr_walk_forward_eval_fold = function(...) interrupt(), .package = 'ledgr')
    } else if (identical(fault, 'before-invocation')) {
      invoke <- ledgr:::ledgr_walk_forward_run_or_open
      testthat::with_mocked_bindings(go(), ledgr_walk_forward_run_or_open = function(..., run_id) {
        if (grepl('_fold_2_', run_id, fixed = TRUE)) rlang::abort('planted refusal before run', class = 'challenge_invocation_failure')
        invoke(..., run_id = run_id)
      }, .package = 'ledgr')
    } else if (identical(fault, 'publication')) {
      append <- DBI::dbAppendTable
      testthat::with_mocked_bindings(go(), dbAppendTable = function(conn, name, value, ...) {
        if (inherits(name, 'Id') && identical(name@name[['table']], 'walk_forward_scores')) {
          rlang::abort('planted publication error', class = 'challenge_publish_failure')
        }
        append(conn, name, value, ...)
      }, .package = 'DBI')
    } else {
      go()
    }
  }), close.ledgr_backtest = watch_close, .package = 'ledgr')
  cases_with_error <- c('execution', 'before-invocation', 'score', 'interrupt-prefix', 'interrupt-empty',
                        'publication', 'fail-no-selection')
  stopifnot(inherits(wf, 'condition') == (case %in% cases_with_error))
  if (inherits(wf, 'condition')) {
    record(case, 'live', 'refusal; collected closes during unwinding', c(first_class(wf), names(events$closed)))
    stopifnot(all(vapply(events$closed, was_released, logical(1))))
    expect_closed <- c(execution = 1L, 'before-invocation' = 1L, score = 2L, 'interrupt-prefix' = 2L, 'interrupt-empty' = 0L,
                       publication = 4L, 'fail-no-selection' = 0L)
    stopifnot(length(events$closed) == expect_closed[[case]])
  } else {
    ids <- vapply(wf$test_runs, id_of, '')
    message(case, ': ', paste(wf$folds$selection_source, collapse = ', '), ' (', length(ids), ' exposed)')
    stopifnot(!any(ids %in% names(events$closed)))
    states <- lapply(wf$test_runs, function(bt) bt$.state)
    stopifnot(all(vapply(states, function(st) !isTRUE(st$closed) && is.null(st$con), logical(1))))
    independent <- if (length(ids)) ledgr_run_open(s, ids[[1L]]) else NULL
    inspect(case, 'live', wf, s, length(folds))
    stopifnot(all(vapply(states, was_released, logical(1))))
    if (!is.null(independent)) {
      stopifnot(nrow(ledgr_results(independent, 'equity')) > 0L)
      close(independent)
    }
    close_handles(wf$test_runs)
    record(case, 'live', 'guarded close released live states; repeat is safe', length(states))
  }
  sessions <- ledgr_walk_forward_list(s)
  runs <- ledgr_run_list(s)
  stopifnot(nrow(sessions) == as.integer(!identical(fault, 'publication')))
  if (identical(fault, 'publication')) stopifnot(sum(runs$status == 'DONE') == 4L)
  record(case, 'borrowed snapshot', 'public reads after cleanup; published sessions and run statuses', c(nrow(sessions), runs$status))
  if (nrow(sessions)) {
    sid <- sessions$session_id[[1L]]
    reopened <- ledgr_walk_forward_open(s, sid)
    if (!inherits(wf, 'condition')) stopifnot(identical(reopened$folds, wf$folds))
    stopifnot(identical(ledgr_walk_forward_scores(s, sid), reopened$scores),
              identical(ledgr_walk_forward_folds(s, sid), reopened$folds))
    if (case == 'score') {
      id <- reopened$folds$test_run_id[2L]
      stopifnot(reopened$folds$status[2L] == 'FAILED', ledgr_run_info(s, id)$status == 'DONE',
                is.null(aligned_view(reopened)[[2L]]))
    }
    if (case == 'execution') {
      stopifnot(reopened$folds$status[2L] == 'FAILED', is.null(aligned_view(reopened)[[2L]]),
                !is.na(reopened$folds$test_run_id[2L]), !any(reopened$scores$fold_seq == 2L & reopened$scores$window == 'test'))
    }
    if (case == 'before-invocation') {
      stopifnot(reopened$folds$status[2L] == 'FAILED', is.null(aligned_view(reopened)[[2L]]),
                !is.na(reopened$folds$test_run_id[2L]), !reopened$folds$test_run_id[2L] %in% runs$run_id)
    }
    if (partial) {
      stopifnot(reopened$status == 'PARTIAL', reopened$folds$status[2L] == 'PARTIAL',
                is.character(aligned_view(reopened)[[2L]]))
      if (score_partial) stopifnot('failed' %in% reopened$candidate_comparison$test_score_state)
    }
    if (case == 'none') stopifnot(length(reopened$test_runs) == 0L)
    if (case %in% c('all-done', 'anchored')) stopifnot(length(reopened$test_runs) == 4L)
    if (case == 'multiple-empty') stopifnot(identical(reopened$folds$selection_source, c('none', 'none', 'train', 'previous')))
    if (case == 'first-empty') stopifnot(identical(reopened$folds$selection_source, c('none', 'train', 'previous', 'previous')))
    if (case == 'interrupt-prefix') stopifnot(reopened$status == 'PARTIAL', nrow(reopened$folds) == 2L)
    if (case == 'interrupt-empty') stopifnot(reopened$status == 'INTERRUPTED', nrow(reopened$folds) == 0L)
    inspect(case, 'reopened', reopened, s, length(folds))
  }
  ledgr_snapshot_close(s)
  copy_path <- file.path(work, paste0(case, '-copy.duckdb'))
  original <- paste0(path, '.held')
  stopifnot(file.copy(path, copy_path), file.rename(path, original))
  copy <- ledgr_snapshot_open(copy_path, case, verify = TRUE)
  if (nrow(sessions)) {
    copied <- ledgr_walk_forward_open(copy, sid)
    stopifnot(identical(copied$folds, reopened$folds), identical(copied$test_runs, reopened$test_runs))
    inspect(case, 'copied, original moved', copied, copy, length(folds))
  } else {
    stopifnot(nrow(ledgr_walk_forward_list(copy)) == 0L)
  }
  ledgr_snapshot_close(copy)
  stopifnot(file.rename(original, path))

  # Corruption control: remove the skipped middle record and its children
  # from a second disposable file. All remaining fold/run links stay intact.
  if (case == 'multiple-empty') {
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = copy_path)
    for (table in c('walk_forward_scores', 'walk_forward_evaluations', 'walk_forward_folds')) {
      DBI::dbExecute(con, paste('DELETE FROM', table, 'WHERE fold_seq = 2'))
    }
    DBI::dbDisconnect(con, shutdown = TRUE)
    copy <- ledgr_snapshot_open(copy_path, case, verify = TRUE)
    gapped <- ledgr_walk_forward_open(copy, sid)
    stopifnot(identical(gapped$folds$fold_seq, c(1L, 3L, 4L)),
              inherits(attempt(aligned_view(gapped)), 'simpleError'))
    record(case, 'corruption control', 'verified snapshot plus open accepts a gapped ledger', gapped$folds$fold_seq)
    ledgr_snapshot_close(copy)
  }
}

fixture('all-done', folds = explicit)
fixture('anchored', folds = anchored)
fixture('first-empty', varying, data.frame(first = 4L), metric = 'sharpe_ratio')
fixture('multiple-empty', varying, data.frame(first = 7L), metric = 'sharpe_ratio')
fixture('none', function(ctx, params) ctx$flat(), metric = 'sharpe_ratio')
fixture('fail-no-selection', function(ctx, params) ctx$flat(), metric = 'sharpe_ratio', no_selection = 'fail')
fixture('partial', partial = TRUE)
fixture('partial-score-error', partial = TRUE, score_partial = TRUE)
fixture('execution', scripted_error)
fixture('before-invocation', fault = 'before-invocation')
fixture('score', fault = 'score')
fixture('interrupt-prefix', fault = 'interrupt-prefix')
fixture('interrupt-empty', fault = 'interrupt-empty')
fixture('publication', fault = 'publication')
write.csv(do.call(rbind, rows), args[[2L]], row.names = FALSE)
