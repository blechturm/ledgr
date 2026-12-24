# Rscript --vanilla runner.R <scratch> [gut]
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"setup.R"))
args <- commandArgs(TRUE)
out <- args[1]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
if("gut" %in% args) reducers$external <- function(x,n) as.numeric(TTR::SMA(x,n))
save_rows <- function(x,name) write.csv(do.call(rbind,x),file.path(out,name),row.names=FALSE)
value <- function(fun,d,p) ledgr:::ledgr_ttr_select_output(fun(d,p),p$output,p$ttr_fn)
# Independently average only the required prices or ranges.
scalar <- function(d,key) {
  x <- d$close
  if(key %in% c("sma","runMean")) return(mean(x))
  if(key=="atr") {
    prev <- head(x,-1)
    return(mean(pmax(d$high[-1],prev)-pmin(d$low[-1],prev)))
  }
  line <- vapply(26:34,function(i)
    100*(mean(x[(i-11):i])/mean(x[(i-25):i])-1),0)
  switch(key,macd=line[9],signal=mean(line),histogram=line[9]-mean(line))
}
# Full windows on a common binary grid. Centering keeps the sums exact.
audit <- function(seed,reduce,method) {
  x <- ticks(seed)
  stopifnot(all(x>=64 & x<128),identical(round(x*100)/100,x))
  z <- embed(x,20L)
  cts <- round(z*100)
  cent <- 20*cts[,1]-rowSums(cts)
  steps <- (z-z[,1])*2^46
  stopifnot(all(steps==round(steps)),all(rowSums(abs(steps))<2^53))
  delta <- rowSums(steps)
  # Nearest representable mean, resolving half steps toward even.
  lower <- delta %/% 20
  rem <- delta %% 20
  odd <- (z[,1]*2^46+lower) %% 2 == 1
  rounded <- z[,1]+(lower+(rem>10 | (rem==10 & odd)))*2^-46
  at <- 20:length(x)
  y <- reduce(x,20L)[at]
  ref <- vapply(at,function(i) mean(x[(i-19L):i]),0)
  strict <- sign(z[,1]-y)
  tie <- cent==0
  k <- which(tie & strict!=0)[1]
  data.frame(method,seed,ready=length(y),cent_ties=sum(tie),
    cent_buy=sum(tie & strict>0),cent_sell=sum(tie & strict<0),
    cent_other=sum(!tie & strict!=sign(cent)),stored_sign_diff=sum(strict!=sign(-delta)),
    halfway=sum(rem==10),rounded_diff=sum(y!=rounded),scalar_diff=sum(y!=ref),first_at=at[k],
    close=fmt(x[at[k]]),mean=fmt(y[k]),residual_steps=delta[k])
}
set.seed(2)
tie <- c(round(runif(26,4.25,5.75)*20,4),rep(c(99,101),16),100,100,rep(100,20))
cases <- list(ordinary=ttr_bars(252L),tie=prices(tie,TRUE),
              constant=prices(rep(100.1,80),TRUE),ticks=prices(ticks(87,380),TRUE))
# Rebase the discordant long-path window to bar 60, retaining both sides.
a <- ticks(37)
cases$boundary <- prices(a[(3316-59):(3316+20)],TRUE)
runs <- rows <- grids <- list()
for(method in names(reducers)) {
  reduce <- reducers[[method]]
  fun <- adapter(reduce)
  assignInNamespace("ledgr_ttr_raw_call",fun,ns="ledgr")
  for(seed in c(87,2,37)) grids[[length(grids)+1L]] <- audit(seed,reduce,method)
  for(tag in names(cases)) for(key in names(defs)) {
    def <- defs[[key]]
    d <- cases[[tag]]
    w <- def$requires_bars
    p <- def$params
    n <- nrow(d)
    cut <- 23L
    changed <- d
    changed[1:cut,3:6] <- changed[1:cut,3:6]+.17
    y <- value(fun,d,p)
    changed_y <- value(fun,changed,p)
    shorter <- value(fun,d[-seq_len(cut),],p)
    end <- n-7L
    prefix <- value(fun,d[seq_len(end),],p)
    ready <- ledgr:::ledgr_normalize_feature_series_output(y,n,as.integer(def$stable_after),def$id)
    ii <- (cut+w):n
    stopifnot(length(y)==n,identical(d[-seq_len(cut),],changed[-seq_len(cut),]))
    scalar_y <- vapply(ii,function(i) scalar(d[(i-w+1L):i,],key),0)
    upstream <- vapply(ii,function(i) value(backend,d[(i-w+1L):i,],p)[w],0)
    ref <- if(key %in% c("sma","runMean")) d$close[ii] else 0
    count_diff <- function(a,b) sum(is.na(a)!=is.na(b) | (!is.na(a)&!is.na(b)&a!=b))
    k <- which(y[ii]!=scalar_y)[1]
    rows[[length(rows)+1L]] <- data.frame(method,tag,key,w,first=which(is.finite(y))[1],
      admitted=which(is.finite(ready))[1],ready_diff=count_diff(ready[w:n],y[w:n]),
      compared=length(ii),invalid=sum(!is.finite(y[w:n])),older=count_diff(y[ii],changed_y[ii]),
      deleted=count_diff(y[ii],shorter[ii-cut]),future=count_diff(y[1:end],prefix),
      scalar_diff=count_diff(y[ii],scalar_y),first_diff=ii[k],series=fmt(y[ii[k]]),
      scalar=fmt(scalar_y[k]),strict_diff=count_diff(sign(y[ii]-ref),sign(scalar_y-ref)),
      isolated_TTR_diff=count_diff(y[ii],upstream))
    if(tag=="constant" || (tag %in% c("tie","boundary") && key %in% c("sma","runMean"))) {
      rule <- if(key %in% c("sma","runMean")) "cross" else "positive"
      runs[[length(runs)+1L]] <- data.frame(method,observe(d,tag,def,rule))
    }
  }
}
save_rows(rows,"windows.csv")
save_rows(grids,"grids.csv")
save_rows(runs,"runs.csv")
