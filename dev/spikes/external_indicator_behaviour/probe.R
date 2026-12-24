# Rscript --vanilla probe.R TTR|talib output.csv
args <- commandArgs(TRUE)
pkg <- args[1]
stopifnot(pkg %in% c("TTR","talib"))
library(ledgr)
stopifnot(packageVersion(pkg) == package_version(if(pkg=="TTR") "0.24.4" else "0.9-6"),
          packageVersion("ledgr") == package_version("0.3.0"))
arm <- file.path(dirname(find.package("ledgr")),"ledgr_arm_commit.txt")
if (file.exists(arm)) stopifnot(startsWith(readLines(arm,n=1L),"24299fa7"))
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"provider.R"))
source(file.path(here,"../indicator_compatibility/probe.R"))
backend <- if (pkg == "TTR") function(x) as.numeric(TTR::SMA(x, n = 20L)) else
  function(x) as.numeric(talib::SMA(x, timePeriod = 20L))
definition <- if (pkg == "TTR") ledgr_ind_ttr("SMA", "close", n = 20L, id = "test_sma") else
  ledgr_indicator("test_sma", function(bars, params) tail(talib::SMA(bars$close, timePeriod = 20L), 1),
    requires_bars = 20L, required_fields = "close", history_class = "history_dependent",
    series_fn = function(bars, params) as.numeric(talib::SMA(bars$close, timePeriod = 20L)),
    params = list(backend_version = as.character(packageVersion("talib"))))
strategy <- function(ctx, params) {
  y <- ctx$flat()
  if (ctx$ts_utc == "2020-02-29T00:00:00Z") {
    z <- ctx$test_sma[["AAA"]]
    signalCondition(structure(list(z = z), class = c("observed_sma","condition")))
    if (isTRUE(ctx$close[["AAA"]] > z)) y[] <- 1
  }
  y
}
probe <- function(tag, x) {
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01",tz="UTC") + 86400*(seq_along(x)-1),
                     instrument_id = "AAA", open=x, high=x, low=x, close=x, volume=1000)
  s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  con <- ledgr:::ledgr_snapshot_connection(s)$con
  y <- DBI::dbGetQuery(con, "SELECT close FROM snapshot_bars ORDER BY ts_utc")$close
  stopifnot(identical(x,y))
  ex <- ledgr_experiment(s, strategy, features = list(definition), opening = ledgr_opening(10000),
                         cost_model = ledgr_cost_zero(), history_policy = ledgr_history_policy(output_carry = NULL))
  seen <- new.env()
  bt <- withCallingHandlers(ledgr_run(ex, run_id = "probe"), observed_sma = function(e) seen$z <- e$z)
  on.exit(close(bt), add=TRUE, after=FALSE)
  vals <- c(close=y[60], reference=mean(y[41:60]), isolated=backend(y[41:60])[20],
            raw=backend(y)[60], pulse=seen$z)
  # ledgr_dependency_versions_json also loads installed optional packages.
  stopifnot(length(vals) == 5L, pkg %in% loadedNamespaces())
  data.frame(pkg, tag, as.list(setNames(sprintf("%.17g",vals),names(vals))),
             fills=nrow(ledgr_run_fills(bt)))
}
tie <- function(seed) {
  set.seed(seed)
  c(round(runif(26,4.25,5.75)*20,4),rep(c(99,101),16),100,100,rep(100,20))
}
rows <- rbind(probe("constant", rep(100.1,80)), probe("tie_2",tie(2)), probe("tie_1",tie(1)))
write.csv(rows,args[2],row.names=FALSE)

# Follow up the out-of-range upstream observation with actual strategy calls.
flow <- if(pkg=="TTR") ledgr_ind_ttr("MFI","hlcv",n=14L,id="test_mfi") else
  ledgr_indicator("test_mfi",function(bars,params)
    tail(talib::MFI(bars[c("high","low","close","volume")],timePeriod=14L)[["MFI"]],1),
    requires_bars=15L,required_fields=c("high","low","close","volume"),
    history_class="history_dependent",input_carry="excluded",
    series_fn=function(bars,params)
      talib::MFI(bars[c("high","low","close","volume")],timePeriod=14L)[["MFI"]],
    params=list(backend_version=as.character(packageVersion("talib"))))
flow_probe <- function(seed) {
  d <- cash(fixture(17L,10000L),seed)
  bars <- data.frame(ts_utc=as.POSIXct("2020-01-01",tz="UTC")+86400*(0:79),instrument_id="AAA",d)
  s <- ledgr_snapshot_from_df(bars,price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  con <- ledgr:::ledgr_snapshot_connection(s)$con
  stored <- DBI::dbGetQuery(con,"SELECT open, high, low, close, volume FROM snapshot_bars ORDER BY ts_utc")
  rownames(d) <- NULL # The database does not store data frame row names.
  stopifnot(identical(as.matrix(stored),as.matrix(d)))
  ex <- ledgr_experiment(s,function(ctx,params) {
    y <- ctx$flat()
    if(ctx$ts_utc=="2020-02-29T00:00:00Z") {
      v <- ctx$test_mfi[["AAA"]]
      signalCondition(structure(list(z=v),class=c("observed_flow","condition")))
      if(isTRUE(v>80)) y[] <- 1
    }
    y
  },features=list(flow),opening=ledgr_opening(10000),cost_model=ledgr_cost_zero(),
  history_policy=ledgr_history_policy(output_carry=NULL))
  seen <- new.env()
  bt <- withCallingHandlers(ledgr_run(ex,run_id="flow"),observed_flow=function(e) seen$z <- e$z)
  on.exit(close(bt),add=TRUE,after=FALSE)
  data.frame(pkg,seed,series=sprintf("%.17g",calculate(pkg,"MFI",stored)[60,1]),
             isolated=sprintf("%.17g",calculate(pkg,"MFI",stored[46:60,])[15,1]),
             pulse=sprintf("%.17g",seen$z),fills=nrow(ledgr_run_fills(bt)))
}
write.csv(rbind(flow_probe(15L),flow_probe(8L)),file.path(dirname(args[2]),paste0(pkg,"-flow.csv")),row.names=FALSE)
