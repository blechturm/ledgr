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
# WS89 additions to expressions.R and models.R. Same four economic controls.
score_root <- function(ctx, params) score_fn(ctx, params)
for (i in seq_along(cases)) {
  fn <- cases[[i]]
  bundle <- list(score_fn = fn)
  built <- ledgr_experiment(s,score_root,opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),helpers=bundle)
  id <- paste0("helper", i)
  stopifnot(identical(run(fn, paste0("reference",i)),run(built$strategy, id)))
  recovered <- ledgr_run_strategy(s, id, trust=TRUE)$strategy_function
  stopifnot(identical(recovered(NULL, list()), c(AAA=1)))
}
bad <- list(function() bquote(.(threshold)), function() bquote(..(threshold), splice=TRUE),
            function() bquote(column, splice=threshold), function() bquote(column, where=list()),
            function() y ~ .GlobalEnv$x, function() y ~ masked(x),
            function() { quote <- identity; quote(getOption("digits")) })
threshold <- 4
masked <- function(x) x
reasons <- c(rep("threshold resolves to user data", 3), "where = <env>", "option access: .GlobalEnv",
             "masked resolves to a user function", "option access: getOption")
for (i in seq_along(bad)) {
  report <- ledgr_strategy_preflight(function(ctx,params) compute_fn(), list(compute_fn=bad[[i]]))
  stopifnot(!report$allowed, grepl(reasons[i], report$reason, fixed=TRUE))
}
for (name in c("quote","bquote")) {
  box <- new.env(parent=baseenv())
  box[[name]] <- eval(quote(function(x) x),box)
  root <- eval(parse(text=paste0("function(ctx,params) ",name,"(getOption('digits'))")),box)
  report <- ledgr_strategy_preflight(root, as.list(box))
  stopifnot(!report$allowed, grepl("option access",report$reason), identical(name,report$reachable))
}
provider <- function() {
  d <- data.frame(y=1:3,x=1:3)
  stats::coef(stats::lm(y ~ poly(x,1),data=d))
}
root <- function(ctx,params) { model_fn(); c(AAA=1) }
fit <- ledgr_experiment(s,root,opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
                        helpers=list(model_fn=provider))
close(ledgr_run(fit,run_id="provider"))
stored <- ledgr_run_strategy(s,"provider",trust=TRUE)
stopifnot(stored$strategy_record$providers$poly=="stats",
          identical(stored$strategy_function(NULL,list()), c(AAA=1)))
reads <- 0L
missing_model <- function() stats::lm(y ~ absent_column, data=data.frame(y=1:3))
makeActiveBinding("absent_column",function() { reads <<- reads + 1L; 1:3 },environment())
broken <- ledgr_experiment(s,root,opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
                           helpers=list(model_fn=missing_model))
failure <- tryCatch(ledgr_run(broken,run_id="broken"),error=identity)
stopifnot(inherits(failure,"error"), grepl("absent_column",conditionMessage(failure)), reads==0L,
          ledgr_run_info(s,"broken")$status=="FAILED")
cat("HELPER EXPRESSIONS PASS\n")
ledgr_snapshot_close(s)
cat("EXPRESSION ECONOMICS PASS: four pairs\n")
