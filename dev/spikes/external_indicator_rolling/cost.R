# Rscript --vanilla cost.R columns|external ordinary|constant <scratch>
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"setup.R"))
args <- commandArgs(TRUE)
method <- args[1]
shape <- args[2]
stopifnot(method %in% names(reducers),shape %in% c("ordinary","constant"),
          Sys.getenv("LEDGR_INTERNAL_DEBUG")=="0",requireNamespace("microbenchmark",quietly=TRUE))
assignInNamespace("ledgr_ttr_raw_call",adapter(reducers[[method]]),ns="ledgr")
clock <- function() microbenchmark::get_nanotime()/1e6
measure <- function() {
  bars <- if(shape=="ordinary") ttr_bars(5000L) else prices(rep(100.1,5000L),TRUE)
  s <- ledgr_snapshot_from_df(bars,price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) ctx$hold(),features=unname(defs),
     opening=ledgr_opening(10000),cost_model=ledgr_cost_zero(),
     history_policy=ledgr_history_policy(price_carry=NULL,output_carry=NULL))
  grid <- ledgr_grid_named(a=list(strategy=list(q=1)),b=list(strategy=list(q=2)))
  once <- function(i) {
    invisible(gc(reset=TRUE))
    t <- clock()
    obj <- ledgr_precompute_features(ex,grid)
    ms <- clock()-t
    peak <- sum(gc()[,"max used"]*c(56,8))
    data.frame(method,shape,i,ms,heap_bytes=peak,object_bytes=as.numeric(object.size(obj)))
  }
  invisible(once(0))
  do.call(rbind,lapply(1:4,once))
}
dir.create(args[3],recursive=TRUE,showWarnings=FALSE)
write.csv(measure(),file.path(args[3],paste0(method,"-",shape,".csv")),row.names=FALSE)
