# Cut 60 public alternatives only. No proposed dispatch is installed or simulated.
library(ledgr)
source("tests/testthat/helper-data.R")
review_paths <- function() {
  s <- availability_snapshot(list(A=c(100,100,101,103,104,106,108),
                                  B=c(100,100,101,103,104,NA,NA)),
    families=list(availability_terminal("B",6L,"delisted")))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) c(A=params$a,B=params$b),
    opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
    corporate_action_policy=ledgr_corporate_actions(
      held_terminal_position=c(delisted="refuse",default="last_permissible")))
  sw <- ledgr_sweep(ex,data.frame(a=c(0,1,2,0),b=c(0,0,0,1)),seed=8L)
  invisible(ledgr_sweep_save(sw,s,"review"))
  saved <- ledgr_sweep_open(s,"review")
  outcome <- function(z) tryCatch({force(z); "accepted"},error=function(e) class(e)[1])
  calls <- 0L
  key <- function(i) {
    calls <<- calls + 1L
    c("b","b","a")[i]
  }
  for (x in list(sw,saved)) {
    rv <- ledgr_sweep_review(x,key(candidate_row),n=1L)
    print(c(displayed=nrow(rv$top), ranked=nrow(rv$ranked), order=rv$ranked$candidate_row))
    print(c(review=outcome(ledgr_candidate(rv,2)), top=outcome(ledgr_candidate(rv$top,1))))
    id <- rv$ranked$candidate_id[2]
    by_pos <- ledgr_candidate(rv$ranked,2)
    by_id <- ledgr_candidate(rv$ranked,id)
    from_grid <- ledgr_candidate(x,id)
    print(c(same_candidate=identical(by_pos,by_id),
            same_key=identical(ledgr_candidate_reproduction_key(by_pos),
                               ledgr_candidate_reproduction_key(from_grid)),
            position=by_pos$selected_position, original=from_grid$selected_position,
            selected_sharpe=by_pos$row$sharpe_ratio))
    name <- paste0("ranked",calls)
    bt <- ledgr_promote(ex,by_pos,name)
    first <- ledgr_promotion_context(bt)
    close(bt)
    again <- ledgr_promote(ex,by_id,name)
    print(c(same_audit=identical(first,ledgr_promotion_context(again)),key_calls=calls))
    close(again)
    print(outcome({other <- ledgr_promote(ex,from_grid,name); close(other)}))
  }
  for(i in list(1L,4L,1:4)) {
    r <- ledgr_sweep_review(sw[i,],desc(sharpe_ratio))
    print(c(rows=nrow(r$ranked),finite=sum(is.finite(r$ranked$sharpe_ratio)),
            implicit_ranked=outcome(ledgr_candidate(r$ranked))))
  }
}
review_paths()
