# Rscript --vanilla runner.R TTR|talib output_directory [gut]
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"core.R"))
args <- commandArgs(TRUE)
pkg <- args[1]
out <- args[2]
dir.create(out,showWarnings=FALSE,recursive=TRUE)
stopifnot(pkg %in% c("TTR","talib"), packageVersion(pkg)==
          package_version(if(pkg=="TTR") "0.24.4" else "0.9-6"))
same <- function(a,b) {
  stopifnot(length(a)==length(b))
  (is.na(a)&is.na(b)&is.nan(a)==is.nan(b)) | (!is.na(a)&!is.na(b)&a==b)
}
fmt <- function(x) sprintf("%.17g",x)
first <- function(x) unname(which(x)[1L])
save_rows <- function(rows,name)
  write.csv(do.call(rbind,rows),file.path(out,paste0(pkg,"-",name,".csv")),row.names=FALSE)
# Tick counts are integers. Test the crossing without first dividing by 20.
ticks <- function(n) {
  set.seed(87)
  cents <- 10000+cumsum(sample(-2:2,n,replace=TRUE))
  x <- cents/100
  data.frame(open=x,high=x+.01,low=x-.01,close=x,volume=1000)
}
pred <- function(f,y,x,z) ifelse(is.finite(z),switch(f,
  SMA=,EMA=x>z, MFI=z<20, CMF=,CCI=z>0, RSI=z>50,
  BBands=if(y=="pctB") z>1 else x>z),NA)
different <- function(a,b) sum(a!=b,na.rm=TRUE)
history <- endpoints <- ties <- list()
# The coprime deletions cover all phases on the 252-row series.
for (shape in c("ordinary","ticks","long_ticks")) {
  d <- switch(shape,ordinary=fixture(17L,10000L)[1:252,],ticks=ticks(252L),long_ticks=ticks(7200L))
  n <- nrow(d)
  for(f in if(shape=="long_ticks") "SMA" else names(width)) {
    w <- width[[f]]
    bounded <- !f %in% c("EMA","RSI")
    arm <- function(x,mode) {
      if("gut" %in% args && mode=="window" && f=="SMA") mode <- "segment"
      execute(pkg,f,x,mode)
    }
    seg <- arm(d,"segment")
    win <- arm(d,"window")
    stopifnot(identical(colnames(seg),colnames(win)))
    if (!bounded) stopifnot(identical(seg,win))
    for(mode in c("segment","window")) {
      a <- if(mode=="segment") seg else win
      end <- if(n==252L) 173L else 313L
      past <- arm(d[1:end,],mode)
      for(offset in if(n==252L) c(37L,41L) else 41L) {
        changed <- d
        changed[1:offset,1:4] <- changed[1:offset,1:4]+.17
        changed$volume[1:offset] <- changed$volume[1:offset]+13
        after <- (offset+1L):n
        stopifnot(identical(d[after,],changed[after,]))
        b <- arm(changed,mode)
        c0 <- arm(d[after,],mode)
        ii <- (offset+w):n
        for(j in seq_len(ncol(a))) {
          y <- colnames(a)[j]
          u <- a[ii,j]; v <- b[ii,j]; z <- c0[ii-offset,j]
          k <- first(!same(u,z))
          rule <- function(v) pred(f,y,d$close[ii],v)
          history[[length(history)+1L]] <- data.frame(pkg,shape,f,y,mode,offset,rows=length(ii),
            changed=sum(!same(u,v)),removed=sum(!same(u,z)),removed_at=ii[k],
            original=fmt(u[k]),shorter=fmt(z[k]),changed_flips=different(rule(u),rule(v)),
            removed_flips=different(rule(u),rule(z)),future=sum(!same(past[,j],a[1:end,j])),
            segment_diff=sum(!same(u,seg[ii,j])),window_diff=sum(!same(u,win[ii,j])),
            other_flips=different(rule(seg[ii,j]),rule(win[ii,j])),
            other_validity=sum(is.finite(seg[ii,j])!=is.finite(win[ii,j])))
        }
      }
      if(f=="SMA" && shape!="ordinary") {
        ii <- w:n
        cents <- round(d$close*100)
        stopifnot(identical(cents/100,d$close))
        total <- vapply(ii,function(i) sum(cents[(i-w+1L):i]),0)
        exact <- cents[ii]*w-total
        ref <- vapply(ii,function(i) mean(d$close[(i-w+1L):i]),0)
        buy <- d$close[ii]>a[ii,1]
        k <- first(buy!=(exact>0))
        ties[[length(ties)+1L]] <- data.frame(pkg,shape,mode,ready=length(ii),ties=sum(exact==0),
          false_buys=sum(buy & exact==0),missed_buys=sum(!buy & exact>0),other_buys=sum(buy & exact<0),
          r_mean_diffs=sum(!same(ref,a[ii,1])),r_mean_flips=sum(buy!=(d$close[ii]>ref)),
          first=ii[k],close=fmt(d$close[ii[k]]),tick_sum=total[k],value=fmt(a[ii[k],1]),r_mean=fmt(ref[k]))
      }
    }
    # Recalculate directly, outside both arm functions, at off-cycle endpoints.
    if(bounded) for(i in if(n==252L) c(59L,101L,173L,251L) else c(313L,817L,7199L)) {
      last <- d[(i-w+1L):i,]
      rownames(last) <- NULL
      ref <- calculate(pkg,f,last)
      stopifnot(identical(colnames(ref),colnames(seg)))
      endpoints[[length(endpoints)+1L]] <- data.frame(pkg,shape,f,y=colnames(seg),i,
        segment=fmt(seg[i,]),window=fmt(win[i,]),direct=fmt(ref[w,]),
        exact_segment=same(seg[i,],ref[w,]),exact_window=same(win[i,],ref[w,]))
    }
  }
}
stopifnot(!"ledgr" %in% loadedNamespaces(),!all(c("talib","TTR") %in% loadedNamespaces()))
save_rows(history,"history")
save_rows(endpoints,"endpoints")
save_rows(ties,"ticks")
