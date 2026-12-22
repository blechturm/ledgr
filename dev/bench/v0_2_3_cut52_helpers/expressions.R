# Rscript --vanilla expressions.R. Direct and built functions use separate
# run IDs on the same book. No public activation or change to economics.R.
library(ledgr)
px <- as.numeric(10:18)
bars <- data.frame(instrument_id="AAA", ts_utc=ledgr_utc("2020-01-01 16:00:00")+86400*0:8,
                   open=px, high=px, low=px, close=px, volume=10000)
s <- ledgr_snapshot_from_df(bars,db_path=tempfile(fileext=".duckdb"))
cases <- list(
  function(ctx,params) {
    d <- data.frame(y=c(1,2,4), x=1:3)
    c(AAA=as.numeric(stats::coef(stats::lm(y ~ x,data=d))[2] > 1))
  },
  function(ctx,params) {
    d <- data.frame(y=1:4, z=factor(c("a","a","b","b")))
    fit <- stats::lm(y ~ z,data=d,contrasts=list(z="contr.sum"))
    c(AAA=as.numeric(stats::coef(fit)[2] < 0))
  },
  function(ctx,params) c(AAA=as.numeric(is.name(quote(missing_column)))),
  function(ctx,params) c(AAA=as.numeric(is.name(bquote(missing_column))))
)
run <- function(fn,id) {
  exp <- ledgr_experiment(s,fn,opening=ledgr_opening(1000),cost_model=ledgr_cost_zero())
  bt <- ledgr_run(exp,run_id=id)
  on.exit(close(bt))
  eq <- ledgr_results(bt,"equity")
  fills <- ledgr_results(bt,"fills")
  stopifnot(identical(eq$equity,c(1000,1000+0:7)),identical(fills$qty,1),identical(fills$price,11))
  list(eq$cash,eq$positions_value,eq$equity,fills$ts_utc,fills$qty,fills$price)
}
for (i in seq_along(cases)) {
  fn <- cases[[i]]
  a <- ledgr:::ledgr_strategy_prepare_definition(fn)
  stopifnot(a$preflight$allowed,identical(run(fn,paste0("direct",i)),run(a$fn,paste0("built",i))))
}
ledgr_snapshot_close(s)
cat("EXPRESSION ECONOMICS PASS: four pairs\n")
