# Rscript --vanilla rates.R record NEW.rds in the predecessor library,
# then compare NEW.rds in the candidate. Each side makes its own store.
source("dev/audit/m1/common.R")
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L, args[1] %in% c("record", "compare"))
candidate <- args[1] == "compare"
stopifnot(file.exists(args[2]) == candidate)
probe <- function(seed) {
  path <- tempfile(fileext = ".duckdb")
  prices <- list(A = rep(c(100,100,110,97,103,91,104), 2),
                 B = c(100,100,101,103,104,rep(NA_real_,9)))
  bars <- constant_bars(prices, "2020-01-01")
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  facts <- ledgr_facts(availability_sessions(14L), availability_terminal("B",6L,"delisted"))
  s <- ledgr_snapshot_from_df(bars[!is.na(bars$close), ], data.frame(instrument_id=names(prices)),
    db_path=path, snapshot_id="rates", facts=facts, price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params)
    if (params$b) c(A=0,B=1) else c(A=1,B=0),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
    corporate_action_policy = ledgr_corporate_actions(
      held_terminal_position = c(delisted="refuse",default="last_permissible")))
  grid <- data.frame(b=c(FALSE,TRUE))
  folds <- ledgr_folds_rolling("2020-01-01","2020-01-14T23:59:59Z","7 days","7 days")
  wf <- ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed=seed)
  invisible(lapply(wf$test_runs,close))
  sw <- ledgr_sweep(ex, grid, seed=seed, retain=ledgr_sweep_retention("completed"))
  stopifnot(identical(sw$status, c("DONE","INCOMPLETE")))
  invisible(ledgr_sweep_save(sw,s,"mixed"))
  rows <- ledgr_sweep_open(s,"mixed")
  pick <- ledgr_candidate(rows,1L)
  bt <- ledgr_promote(ex,pick,"winner")
  audit <- ledgr_promotion_context(bt)
  equity <- ledgr_results(bt,"equity")
  close(bt)
  again <- ledgr_promote(ex,pick,"winner")
  stopifnot(identical(ledgr_promotion_context(again),audit))
  close(again)
  runs <- DBI::dbGetQuery(ledgr:::get_connection(s), "select run_id, config_hash, status from runs order by run_id")
  ledgr_snapshot_close(s)
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path,copy))
  s <- ledgr_snapshot_open(copy,verify=TRUE)
  saved <- ledgr_sweep_open(s,"mixed")
  opened <- ledgr_walk_forward_open(s,wf$session_id)
  stopifnot(identical(saved,rows), identical(wf$candidate_comparison,opened$candidate_comparison))
  rates <- c("volatility","sharpe_ratio")
  scores <- opened$scores
  remove <- scores$status == "INCOMPLETE" & scores$metric_name %in% rates
  stopifnot(sum(remove)==2L)
  cmp <- opened$candidate_comparison
  stopped <- cmp$train_status == "INCOMPLETE"
  stopifnot(identical(cmp$train_score_state[stopped],if(candidate) "withheld" else "incomplete"),
            !any(cmp$selected[stopped]))
  for (r in rates) {
    value <- rows[[r]][2L]
    stopifnot(if(candidate) identical(value,NA_real_) else is.finite(value),
              identical(value, sw[[r]][2L]),
              identical(value, scores$metric_value[remove & scores$metric_name == r]),
              identical(value, audit$candidate_summary[[2L]][[r]]))
    rows[[r]][2L] <- NA_real_
    audit$candidate_summary[[2L]][[r]] <- NA_real_
  }
  scores$metric_value[remove] <- NA_real_
  audit$promoted_at_utc <- NULL
  attr(rows,"saved_sweep")$created_at_utc <- NULL
  list(root=attr(rows,"snapshot_hash"), context=attr(rows,"metric_context_hash"),
       session=wf$session_id, runs=runs, scores=scores, saved=rows,
       equity=equity, key=ledgr_candidate_reproduction_key(pick),
       panel=ledgr_sweep_returns_panel(saved)$panel_hash, audit=audit)
}
result <- list(seeded=probe(8L), unseeded=probe(NULL))
if (!candidate) saveRDS(result,args[2]) else {
  baseline <- readRDS(args[2])
  print(all.equal(baseline,result))
  stopifnot(identical(baseline,result))
}
