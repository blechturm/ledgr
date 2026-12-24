# Rscript --vanilla screen.R <package-root> <new-output-dir> with WS92 installed.
args <- commandArgs(TRUE)
library(ledgr)
out <- args[2]
stopifnot(dir.create(out), startsWith(ledgr:::ledgr_feature_engine_version(), "e8677360"))
src <- parse(file.path(args[1], "tests/testthat/test-context-ttr-adapter.R"))
for (expr in src) if (is.call(expr) && identical(expr[[1]], quote(`<-`))) eval(expr)
source(file.path(args[1], "dev/spikes/indicator_compatibility/probe.R"))
cat(R.version.string, "TTR", as.character(packageVersion("TTR")), ledgr:::ledgr_feature_engine_version(), "\n")
path <- function(seed) {
  d <- ttr_bars(900)
  d[3:7] <- fixture(seed, 900L)
  d
}
bars <- function(x, spread = 0) {
  a <- ttr_bars(length(x))
  a$high <- x + spread
  a$low <- x - spread
  a$close <- a$open <- x
  a$volume <- 1000
  a
}
tie <- function(seed) {
  set.seed(seed)
  prefix <- round(runif(26, 4.25, 5.75)*20,4)
  d <- bars(c(prefix, rep(c(99,101),16),rep(100,22)))
  d$high[1:26] <- round(prefix*1.01,4)
  d$low[1:26] <- round(prefix*.99,4)
  d
}
rsi <- c(56.45,51.82,71,78.31,65.61,51.58,66.58,53.87,50.2,56.27,67.63,79.25,51.57,54.98,72.7,51.82,52,53,54,55)
set.seed(37)
x <- (10000+cumsum(sample(-2:2,7200,replace=TRUE)))/100
flat <- ttr_bars()
flat[21:50,3:6] <- 100.10
fixtures <- list(stage4=path(17), tie2=tie(2),tie1=tie(1),ticks=bars(x[3257:3336]),flat=flat,
                 rsi=bars(rsi),rsi_spread=bars(rsi,1),wma=bars(101:110,1))
# Match NA and NaN separately. Compare against the actual, unsanitized provider.
same <- function(x,y) (is.na(x) & is.na(y) & is.nan(x)==is.nan(y)) | (!is.na(x) & !is.na(y) & x==y)
direct <- function(z,d) {
  hl <- cbind(High=d$high,Low=d$low)
  hlc <- cbind(hl,Close=d$close)
  a <- switch(z$input,close=list(d$close),hl=list(hl),hlc=list(hlc),hlcv=list(hlc,d$volume))
  y <- do.call(getExportedValue("TTR",z$fn),c(a,z$args))
  if (identical(z$output,"histogram")) y <- y[,"macd"] - y[,"signal"] else if (!is.null(z$output)) y <- y[,z$output]
  as.numeric(y)
}
cases <- list()
for (z in ttr_cases()) {
  cases[[length(cases)+1L]] <- z
  for (p in intersect(names(z$args),c("n","nFast","nSlow","nSig"))) {
    q <- z
    q$args[[p]] <- 1L
    cases[[length(cases)+1L]] <- q
  }
  if (z$fn=="WMA") for (i in 2:5) {
    q <- z
    q$args$n <- i
    cases[[length(cases)+1L]] <- q
  }
}
rows <- list()
for (z in cases) {
  def <- ttr_indicator(z)
  w <- def$requires_bars
  keep <- z$fn %in% c("ROC","momentum","runSD","runVar","runMAD","aroon","DonchianChannel") ||
     (z$fn=="WMA" && z$args$n>=2) || (z$fn=="ATR" && z$output!="atr")
  for (tag in names(fixtures)) {
    a <- fixtures[[tag]]
    n <- nrow(a)
    cut <- switch(tag,stage4=41L,tie1=23L,tie2=23L,ticks=23L,flat=17L,1L)
    if(n < w + cut) next
    other <- a
    if(tag=="stage4") other[1:41,3:7] <- path(234)[1:41,3:7] else if(startsWith(tag,"rsi")) {
      other[1,3:6] <- other[1,3:6] - 56.45 + 51.82
    } else other[seq_len(cut),3:6] <- a[seq_len(cut),3:6]+0.17
    check <- function() {
      y <- direct(z,a)
      at <- seq.int(w+cut,n)
      shifted <- direct(z,other)[at]
      shorter <- direct(z,a[-seq_len(cut),])[at-cut]
      prefix <- direct(z,a[-n,])
      got <- def$series_fn(a,def$params)
      isolated <- if(keep) vapply(at,function(j)tail(direct(z,a[seq.int(j-w+1L,j),]),1L),0) else y[at]
      moved <- !same(y[at], shifted)
      deleted <- !same(y[at], shorter)
      local <- !same(y[at], isolated)
      k <- which(moved | deleted | local)[1]
      ix <- seq.int(w,n)
      c(earlier=sum(moved),deleted=sum(deleted),isolated=sum(local),
        prefix=sum(!same(y[w:(n-1L)],prefix[w:(n-1L)])),adapter=sum(!same(y[ix],got[ix])),
        first=at[k],old=y[at[k]],shifted=shifted[k],shorter=shorter[k],window=if(keep) isolated[k] else NA_real_)
    }
    res <- tryCatch(check(),error=identity)
    if(inherits(res,"error")) {cat("ERROR",def$id,tag,conditionMessage(res),"\n");next}
    rows[[length(rows)+1L]] <- data.frame(id=def$id,tag,w,keep,as.list(res))
  }
  cat(def$id,w,keep,length(rows),"\n")
}
tab <- do.call(rbind,rows)
for (col in c("old","shifted","shorter","window")) tab[[col]] <- sprintf("%.17g",tab[[col]])
stopifnot(!any(with(tab,(keep & (earlier+deleted+isolated>0)) | prefix+adapter>0)))
write.csv(tab,file.path(out,"screen.csv"),row.names=FALSE)
print(subset(tab, (keep & (earlier+deleted+isolated>0)) | prefix+adapter>0))
print(unique(tab$id[tab$earlier+tab$deleted>0]))
