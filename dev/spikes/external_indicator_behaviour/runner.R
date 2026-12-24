# Rscript --vanilla runner.R TTR|talib output_directory [gut]
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"provider.R"))
source(file.path(here,"../indicator_compatibility/probe.R")) # synthetic market fixture
args <- commandArgs(TRUE)
pkg <- args[1]
stopifnot(pkg %in% c("TTR","talib"), packageVersion(pkg) ==
            package_version(if (pkg=="TTR") "0.24.4" else "0.9-6"))
out <- args[2]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
write <- function(rows,name)
  write.csv(do.call(rbind,rows),file.path(out,paste0(pkg,"-",name,".csv")),row.names=FALSE)
fmt <- function(x) sprintf("%.17g",x)
first <- function(x) if (length(x)) unname(which(x)[1L]) else NA_integer_
same <- function(a,b) {
  # NA, NaN and signed infinities are distinct outcomes.
  stopifnot(length(a)==length(b))
  (is.na(a)&is.na(b)&is.nan(a)==is.nan(b)) | (!is.na(a)&!is.na(b)&a==b)
}
test <- function(k,x,v,y) {
  if(y=="pctB") return(ifelse(is.finite(v),v>1,NA))
  ifelse(is.finite(v),switch(k,
    SMA=, EMA=, BBands=, SAR=x>v, RSI=v>50, MFI=v<20,
    CCI=, CMF=, MACD=, ATR=v>0),NA)
}
# Missing cells are not decisions. Count flips only when both sides are finite.
flips <- function(a,b) sum(a!=b,na.rm=TRUE)
biggest <- function(a,b) {
  valid <- is.finite(a)&is.finite(b)
  if (any(valid)) fmt(max(abs(a[valid]-b[valid]))) else "none"
}
families <- c("SMA","MFI","CMF","CCI","BBands","EMA","RSI","ATR","MACD","SAR")
widths <- c(SMA=20L,MFI=15L,CMF=20L,CCI=20L,BBands=20L)
# Use the earlier compatibility study's ordinary OHLCV generator.
bars <- fixture(17L,10000L)
changed <- bars
changed[1:800,1:4] <- changed[1:800,1:4]*1.125
changed$volume[1:800] <- changed$volume[1:800]+0.375
stopifnot(identical(changed[801:10000,],bars[801:10000,]))
gap <- bars[1:900,]
gap[101:110,] <- NA_real_
# Independently vary decimal, range, flows and flat-after-movement conditions.
plain <- function(x) data.frame(open=x,high=x,low=x,close=x,volume=1000)
tie <- function(seed) {
  set.seed(seed)
  plain(c(round(runif(26,4.25,5.75)*20,4),rep(c(99,101),16),100,100,rep(100,20)))
}
quiet <- function(seed) {
  u <- bars[1:80,]
  if (seed>0) { set.seed(seed);u$volume[1:39] <- round(runif(39,900,1040),4) }
  u[41:60,1:4] <- u$close[40]
  u$volume[41:60] <- 0
  u
}
flat <- plain(rep(100.1,80))
small <- flat
small[60,1:4] <- 100.1001
zero <- bars[1:80,]
zero$volume <- 0
facts <- list(constant=flat,near=small,tie2=tie(2),tie1=tie(1),zero_volume=zero,
              quiet_a=quiet(0),quiet_b=quiet(1),no_flow_a=cash(bars,15),no_flow_b=cash(bars,8))
# Direct references only where the facts determine a result, without imposing
# a convention on a provider's zero denominator or recursive start.
reference <- function(f,y,d) {
  x <- d$close
  const <- length(unique(x))==1L
  if (f=="SMA" || y %in% c("MiddleBand","mavg")) return(mean(tail(x,20)))
  if (f=="EMA" && const) return(x[1])
  if (f=="MACD" && const) return(0)
  if (f=="ATR" && length(unique(unlist(d[1:4])))==1L) return(0)
  if (f=="BBands" && y!="pctB" && length(unique(tail(x,20)))==1L) return(x[60])
  NA_real_
}
domain <- function(f,y,d) {
  hlc <- as.matrix(d[,c("high","low","close")])
  if(f=="MFI" && all(diff(tail(rowMeans(hlc),15)) * tail(d$volume,14)==0)) return("no directional flow")
  if(f=="CMF" && !any(tail(d$volume,20)>0)) return("zero total volume")
  if(f=="CCI" && length(unique(tail(rowMeans(hlc),20)))==1L) return("zero deviation")
  if(f=="RSI" && !any(diff(d$close)!=0)) return("no price movement since start")
  if(f=="BBands" && y=="pctB" && !any(diff(tail(d$close,20))!=0)) return("zero dispersion")
  "ordinary or defined"
}
summary_rows <- windows <- stress <- gaps <- future <- list()
for (f in families) {
  bounded <- f %in% names(widths)
  w <- if (bounded) widths[[f]] else NA_integer_
  raw <- function(d) calculate(pkg,f,d)
  a <- raw(bars)
  labels <- colnames(a)
  get_rows <- function(d) {
    m <- raw(d)
    stopifnot(identical(colnames(m),labels))
    m
  }
  again <- get_rows(bars)
  b <- get_rows(changed)
  fresh <- get_rows(bars[801:10000,])
  after <- get_rows(gap[111:900,])
  g <- tryCatch(get_rows(gap),error=identity)
  for (j in seq_along(labels)) {
    y <- labels[j]
    # Compare the same 9,160 rows with at least 40 identical prior bars.
    ii <- 841:10000
    u <- a[ii,j]; v <- b[ii,j]; z <- fresh[ii-800,j]
    idx <- first(!same(u,v)); del <- first(!same(u,z))
    pred <- function(q) test(f,bars$close[ii],q,y)
    summary_rows[[length(summary_rows)+1L]] <- data.frame(pkg,f,y,width=w,
      first_finite=first(is.finite(a[,j])),repeat_diffs=sum(!same(a[,j],again[,j])),
      prefix_diffs=sum(!same(u,v)),first_prefix=ii[idx],original=fmt(u[idx]),changed=fmt(v[idx]),
      removed_diffs=sum(!same(u,z)),first_removed=ii[del],full=fmt(u[del]),fresh=fmt(z[del]),
      max_changed=biggest(u,v),max_removed=biggest(u,z),
      changed_flags=sum(is.finite(u)!=is.finite(v)),removed_flags=sum(is.finite(u)!=is.finite(z)),
      prefix_flips=flips(pred(u),pred(v)),removed_flips=flips(pred(u),pred(z)))
    actual <- if (inherits(g,"error")) NULL else g[111:900,j]
    want <- after[,j]
    gapdiff <- if(!is.null(actual)) !same(actual,want)
    gaps[[length(gaps)+1L]] <- data.frame(pkg,f,y,raw_status=if(is.null(actual)) conditionMessage(g) else "returned",
      first_fresh=first(is.finite(want)),first_after_gap=first(is.finite(actual)),
      different=if(is.null(actual)) NA_integer_ else sum(gapdiff),
      different_finite=if(is.null(actual)) NA_integer_ else sum(is.finite(actual)!=is.finite(want)),
      first_difference=first(gapdiff),fresh_last=fmt(tail(want,1)),
      raw_last=if(is.null(actual)) "error" else fmt(tail(actual,1)))
  }
  for (end in c(313L,817L,7200L)) {
    part <- get_rows(bars[1:end,])
    if ("gut" %in% args) part <- a[1:end,,drop=FALSE]
    for (j in seq_along(labels)) {
      v <- part[,j]; z <- a[1:end,j]; diff <- !same(v,z); k <- first(diff)
      future[[length(future)+1L]] <- data.frame(pkg,f,y=labels[j],end,
        changes=sum(diff),first=k,before=fmt(v[k]),after=fmt(z[k]),
        flag_changes=sum(is.finite(v)!=is.finite(z)),
        flips=flips(test(f,bars$close[1:end],v,labels[j]),test(f,bars$close[1:end],z,labels[j])))
    }
  }
  if (bounded) for (end in c(60L,313L,1000L,5000L,7200L,10000L)) {
    obs <- get_rows(bars[(end-w+1L):end,])[w,]
    windows[[length(windows)+1L]] <- data.frame(pkg,f,y=labels,end,
      series=fmt(a[end,]),isolated=fmt(obs),equal=same(a[end,],obs))
  }
  for (tag in names(facts)) {
    d <- facts[[tag]]; values <- get_rows(d)
    isolated <- if(bounded) get_rows(d[(61L-w):60L,])[w,] else rep(NA_real_,length(labels))
    for(j in seq_along(labels)) {
      y <- labels[j]; v <- values[60,j]; z <- isolated[j]
      ref <- reference(f,y,d[1:60,])
      stress[[length(stress)+1L]] <- data.frame(pkg,f,y,tag,domain=domain(f,y,d[1:60,]),
        close=fmt(d$close[60]),series=fmt(v),isolated=if(bounded) fmt(z) else "recursive",
        reference=if(is.na(ref)) "none" else fmt(ref),predicate=test(f,d$close[60],v,y),
        isolated_predicate=if(bounded) test(f,d$close[60],z,y) else NA,
        expected_predicate=test(f,d$close[60],ref,y),
        next_finite=first(is.finite(values[61:80,j])),at_80=fmt(values[80,j]))
    }
  }
}
stopifnot(!"ledgr" %in% loadedNamespaces(),!all(c("talib","TTR") %in% loadedNamespaces()))
write(summary_rows,"history")
write(windows,"windows")
write(stress,"stress")
write(gaps,"gaps")
write(future,"future")
