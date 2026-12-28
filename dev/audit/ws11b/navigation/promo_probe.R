# WS11b C4 probe: promotion provenance from a promoted run.
#
#   Rscript promo_probe.R <out dir> <work dir>
#
# Installed ledgr from the WS11b audit library, public calls only. Promotes
# four candidates on one bar-native store: from a never-saved sweep's review
# ranking, from a filtered and sorted view, from a saved and reopened sweep,
# and from a walk-forward fold. For each it asks the C4 questions of
# ledgr_promotion_context(bt) (live and after ledgr_run_open()) and of
# ledgr_run_promotion_context(exp, run_id). Writes <out>/promo_checks.csv,
# <out>/promo_log.txt (prints) and <out>/promo_paths.txt (record shape).
# Audit library first, then the default user library (see ../environment.md).
.libPaths(c("E:/ledgr-tmp/ws11b/lib", .libPaths()))
args <- commandArgs(TRUE)
out <- args[[1L]]
work <- file.path(args[[2L]], format(Sys.time(), "promo-%Y%m%d-%H%M%S"))
dir.create(out, recursive = TRUE, showWarnings = FALSE)
dir.create(work, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(args[[2L]], "tmp"))
suppressPackageStartupMessages({
  library(ledgr)
  library(dplyr)
})
options(width = 100)

checks <- list()
logs <- character()
paths <- character()
obs_text <- function(x) {
  if (inherits(x, "condition")) return(paste0("<", class(x)[[1L]], "> ", conditionMessage(x)))
  if (is.null(x)) return("NULL")
  if (is.list(x)) return(vapply(x, function(e) paste(trimws(format(e)), collapse = ","), ""))
  trimws(format(x))
}
rec <- function(case, id, question, observed, ok = NA) {
  checks[[length(checks) + 1L]] <<- data.frame(case = case, id = id, question = question,
    result = if (is.na(ok)) "INFO" else if (isTRUE(ok)) "YES" else "NO",
    observed = substr(gsub("[\r\n]+", " ", paste(obs_text(observed), collapse = " | ")), 1L, 700L),
    stringsAsFactors = FALSE)
}
show <- function(label, x) logs <<- c(logs, paste("####", label), utils::capture.output(print(x)), "")
attempt <- function(expr) tryCatch(expr, error = function(e) e)
is_err <- function(x) inherits(x, "error")
leaf_paths <- function(x, prefix = "") {
  if (is.list(x) && !is.data.frame(x) && length(x)) {
    nms <- names(x)
    if (is.null(nms)) nms <- paste0("[[", seq_along(x), "]]")
    nms[!nzchar(nms)] <- paste0("[[", which(!nzchar(nms)), "]]")
    unlist(Map(function(v, n) leaf_paths(v, paste0(prefix, "$", n)), x, nms), use.names = FALSE)
  } else {
    paste0(prefix, " <", class(x)[[1L]], if (is.data.frame(x)) paste0(" ", nrow(x), "x", ncol(x)) else "", ">")
  }
}
depth <- function(p) lengths(regmatches(p, gregexpr("\\$", p)))

bars <- ledgr_sim_bars(n_instruments = 3, n_days = 80, seed = 2)
path <- file.path(work, "promo.duckdb")
s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "promo")
strategy <- function(ctx, params) {
  if (isTRUE(params$fail)) stop("planted candidate failure")
  targets <- ctx$flat()
  targets[] <- params$qty
  targets
}
exp <- ledgr_experiment(s, strategy, opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero())
grid <- ledgr_strategy_grid(qty = c(1, 2, 3, 5), fail = c(FALSE, TRUE))
sw <- ledgr_sweep(exp, grid, seed = 1L, stop_on_error = FALSE)
rec("setup", "sweep", "Sweep statuses", paste(sw$candidate_id, sw$status))

# Promotion 1: from the review ranking of a never-saved sweep (vignette shape).
rv <- ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio), n = 3)
c1 <- ledgr_candidate(rv$ranked, 1)
b1 <- ledgr_promote(exp, c1, run_id = "promo-ranked", note = "Top Sharpe ratio in the review ranking.")
unsaved_id <- ledgr_promotion_context(b1)$source_sweep$sweep_id
unsaved <- attempt(ledgr_sweep_open(s, unsaved_id))
rec("ranked", "source-unsaved", "Before any save: can the recorded source sweep ID be reopened?",
    c(paste("sweep_id", unsaved_id), paste("reopen", obs_text(if (is_err(unsaved)) unsaved else "reopened")),
      paste("saved sweeps", nrow(ledgr_sweep_list(s)))), ok = !is_err(unsaved))
# Promotion 2: second row of a filtered, sorted, truncated view.
view <- sw |> filter(status == "DONE", total_return > 0) |> arrange(desc(total_return)) |> head(2)
c2 <- ledgr_candidate(view, 2)
b2 <- ledgr_promote(exp, c2, run_id = "promo-view", note = "Second of two positive-return rows.")
# Promotion 3: from a saved and reopened sweep.
saved <- ledgr_sweep_save(sw, s, note = "probe sweep")
sw_r <- ledgr_sweep_open(s, saved)
c3 <- ledgr_candidate(ledgr_sweep_review(sw_r, rank_by = desc(sharpe_ratio))$ranked, 1)
b3 <- ledgr_promote(exp, c3, run_id = "promo-saved", note = "Top Sharpe ratio after reopening the saved sweep.")
# Promotion 4: a walk-forward fold.
folds <- ledgr_folds_rolling(start = min(bars$ts_utc), end = max(bars$ts_utc), train_window = "6 weeks",
                             test_window = "3 weeks", step = "3 weeks")
wf <- ledgr_walk_forward(exp, ledgr_strategy_grid(qty = c(1, 2, 3), fail = FALSE), folds,
                         ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
invisible(lapply(wf$test_runs, close))
k <- max(wf$folds$fold_seq[wf$folds$status == "DONE" & wf$folds$selection_source != "none"])
c4 <- ledgr_candidate(wf, k)
b4 <- ledgr_promote(exp, c4, run_id = "promo-fold", note = "Latest fold's training selection.")
direct <- ledgr_run(exp, params = list(qty = 1, fail = FALSE), run_id = "direct")

cases <- list(ranked = list(bt = b1, cand = c1, from = rv$ranked), view = list(bt = b2, cand = c2, from = view),
              saved = list(bt = b3, cand = c3, from = NULL), fold = list(bt = b4, cand = c4, from = NULL))
for (nm in names(cases)) {
  bt <- cases[[nm]]$bt
  pc <- ledgr_promotion_context(bt)
  rpc <- ledgr_run_promotion_context(exp, bt$run_id)
  if (nm %in% c("ranked", "fold")) {
    show(paste(nm, "print(ledgr_promotion_context(bt))"), pc)
    p <- leaf_paths(unclass(pc))
    paths <- c(paths, paste("####", nm, "unclass(ledgr_promotion_context(bt)):", length(p), "leaves, max depth",
                            max(depth(p))), p, "")
  }
  rec(nm, "twins", "Do ledgr_promotion_context(bt) and ledgr_run_promotion_context(exp, run_id) return identical values?",
      "", ok = identical(pc, rpc))
  rec(nm, "top", "Top-level fields and print length", c(paste(names(pc), collapse = ","),
      paste("print lines", length(utils::capture.output(print(pc))))))
  sel <- pc$selected_candidate
  cs <- pc$candidate_summary
  member_ids <- vapply(cs, function(m) m$candidate_id, "")
  rec(nm, "selected", "Selected candidate: id, position, and whether the population member at that position is it",
      c(paste("candidate_id", sel$candidate_id), paste("selected_position", pc$selected_position),
        paste("member id at position", member_ids[pc$selected_position]),
        paste("candidate_row", sel$candidate_row)),
      ok = identical(member_ids[pc$selected_position], sel$candidate_id))
  from <- cases[[nm]]$from
  rec(nm, "population", "Recorded comparison population: shape, members, statuses, and equality with the view selected from",
      c(paste("class", paste(class(cs), collapse = "/")), paste("members", length(cs), "of", nrow(sw), "attempted"),
        paste("statuses", paste(vapply(cs, function(m) m$status, ""), collapse = ",")),
        paste("member fields", paste(names(cs[[1L]]), collapse = ",")),
        paste("ids equal to view", if (is.null(from)) "n/a" else identical(member_ids, from$candidate_id))))
  # The shortest ordinary-R table of the population.
  bound <- attempt(dplyr::bind_rows(cs))
  flat <- attempt(do.call(rbind, lapply(cs, function(m) data.frame(position = NA, candidate_id = m$candidate_id,
    status = m$status, sharpe_ratio = m$sharpe_ratio, total_return = m$total_return, qty = m$params$qty))))
  rec(nm, "population-table", "Can the population become a table with ordinary R: bind_rows(), and a per-member lapply?",
      c(paste("bind_rows", if (is_err(bound)) obs_text(bound) else paste(nrow(bound), "x", ncol(bound))),
        paste("lapply", if (is_err(flat)) obs_text(flat) else paste(nrow(flat), "rows"))), ok = !is_err(bound))
  rec(nm, "params", "Effective parameters: recorded selection against the committed run's own record",
      c(paste("selected params", paste(names(sel$params), unlist(sel$params), collapse = ";")),
        paste("feature_params", length(sel$feature_params)),
        paste("run_info params", paste(names(ledgr_run_info(s, bt$run_id)$params), unlist(ledgr_run_info(s, bt$run_id)$params), collapse = ";"))),
      ok = identical(unname(unlist(sel$params)), unname(unlist(ledgr_run_info(s, bt$run_id)$params))))
  ranking <- grep("rank|filter|sort|order|rationale|objective|rule|metric", leaf_paths(unclass(pc)), value = TRUE)
  rec(nm, "ranking", "Which ranking or selection information is recorded (field paths matching rank/filter/sort/rule/metric/rationale)",
      if (length(ranking)) ranking else "none")
  src <- pc$source_sweep
  sid <- src$sweep_id %||% NA_character_
  reopen <- if (is.na(sid)) NULL else attempt(ledgr_sweep_open(s, sid))
  rec(nm, "source", "Source: recorded source fields; can the recorded source sweep be reopened?",
      c(paste("source", paste(obs_text(pc$source), collapse = ",")),
        paste("evaluation_scope", sel$provenance$evaluation_scope),
        paste("source_sweep fields", paste(names(src), collapse = ",")),
        paste("sweep_id", sid),
        paste("reopen", if (is.null(reopen)) "no sweep id" else if (is_err(reopen)) obs_text(reopen) else "reopened"),
        paste("saved sweeps", paste(ledgr_sweep_list(s)$sweep_id, collapse = ","))))
  if (identical(nm, "fold")) {
    walk <- sel$provenance$walk_forward
    sess <- attempt(ledgr_walk_forward_open(s, walk$session_id))
    pop <- if (is_err(sess)) sess else sess$candidate_comparison[sess$candidate_comparison$fold_seq == walk$fold_seq, ]
    rec(nm, "fold-population", "Fold promotion: recorded one-member view; is the fold's training population reachable from the record?",
        c(paste("view rows", nrow(cs)), paste("session_id", walk$session_id), paste("fold_seq", walk$fold_seq),
          paste("comparison rows for the fold", if (is_err(pop)) obs_text(pop) else nrow(pop)),
          paste("selected label in comparison", if (is_err(pop)) "" else pop$candidate_label[pop$selected])),
        ok = !is_err(pop) && nrow(pop) > 1L)
    rec(nm, "fold-scores", "Fold promotion: recorded scores and test run against the session",
        c(paste("train", walk$selected_train_metric_value, "| comparison", if (is_err(pop)) "" else pop$selection_score[pop$selected]),
          paste("test", walk$selected_test_metric_value, "| comparison", if (is_err(pop)) "" else pop$test_score[pop$selected]),
          paste("test_run_id", walk$test_run_id)))
  }
}

# The read-by-ID twin: locator only, and its answer for run IDs without a stored audit.
dummy <- ledgr_experiment(s, function(ctx, params) ctx$flat(), opening = ledgr_opening(cash = 1), cost_model = ledgr_cost_zero())
rec("by-id", "locator", "Does ledgr_run_promotion_context() need the promoting experiment, or does any experiment on the store do?",
    "", ok = identical(ledgr_run_promotion_context(dummy, "promo-ranked"), ledgr_promotion_context(b1)))
rec("by-id", "direct", "Direct run: what do both readers return?",
    c(obs_text(ledgr_promotion_context(direct)), obs_text(ledgr_run_promotion_context(exp, "direct"))))
info_pc <- attempt(ledgr_run_info(s, "promo-ranked")$promotion_context)
rec("by-id", "run-info", "Does ledgr_run_info(snapshot, run_id)$promotion_context carry the same audit?",
    if (is_err(info_pc)) obs_text(info_pc) else paste(class(info_pc), collapse = "/"),
    ok = !is_err(info_pc) && identical(info_pc, ledgr_promotion_context(b1)))
rec("by-id", "run-info-direct", "ledgr_run_info(snapshot, 'direct')$promotion_context", obs_text(ledgr_run_info(s, "direct")$promotion_context))
typo <- attempt(ledgr_run_promotion_context(exp, "promo-rankd"))
info_typo <- attempt(ledgr_run_info(s, "promo-rankd"))
open_typo <- attempt(ledgr_run_open(s, "promo-rankd"))
rec("by-id", "unknown-id", "A run ID that does not exist: ledgr_run_promotion_context() against ledgr_run_info() and ledgr_run_open()",
    c(paste("run_promotion_context", obs_text(typo)), paste("run_info", obs_text(info_typo)), paste("run_open", obs_text(open_typo))),
    ok = is_err(typo))
other <- ledgr_snapshot_from_df(bars, db_path = file.path(work, "other.duckdb"), snapshot_id = "promo")
exp_other <- ledgr_experiment(other, strategy, opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero())
wrong <- attempt(ledgr_run_promotion_context(exp_other, "promo-ranked"))
rec("by-id", "wrong-store", "An experiment on another store with the same snapshot ID and bars", obs_text(wrong), ok = is_err(wrong))
ledgr_snapshot_close(other)

# Reopen everything and repeat the handle reader.
for (b in list(b1, b2, b3, b4, direct)) close(b)
ledgr_snapshot_close(s)
s2 <- ledgr_snapshot_open(path, "promo", verify = TRUE)
for (nm in names(cases)) {
  id <- cases[[nm]]$bt$run_id
  r <- ledgr_run_open(s2, id)
  rec(nm, "reopened", "After ledgr_run_open(), is ledgr_promotion_context() identical to the by-ID read?",
      "", ok = identical(ledgr_promotion_context(r), ledgr_run_promotion_context(exp, id)))
  close(r)
}
ledgr_snapshot_close(s2)

res <- do.call(rbind, checks)
utils::write.csv(res, file.path(out, "promo_checks.csv"), row.names = FALSE)
writeLines(c(sprintf("ledgr %s; R %s", utils::packageVersion("ledgr"), getRversion()), "", logs),
           file.path(out, "promo_log.txt"), useBytes = TRUE)
writeLines(paths, file.path(out, "promo_paths.txt"), useBytes = TRUE)
cat(sprintf("%d checks: %d YES, %d NO, %d INFO\n", nrow(res), sum(res$result == "YES"), sum(res$result == "NO"), sum(res$result == "INFO")))
print(res[res$result == "NO", c("case", "id")], right = FALSE)
