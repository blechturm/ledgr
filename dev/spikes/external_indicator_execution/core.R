# A single seam at provider invocation. Use the existing argument mappings.
source(file.path(here,"../external_indicator_behaviour/provider.R"))
source(file.path(here,"../indicator_compatibility/probe.R"))
width <- c(SMA=20L,MFI=15L,CMF=20L,CCI=20L,BBands=20L,EMA=14L,RSI=15L)
execute <- function(pkg,f,d,mode) {
  w <- width[[f]]
  # Each call here receives one admitted, contiguous, finite segment.
  stopifnot(nrow(d)>=w,mode %in% c("segment","window"))
  rownames(d) <- NULL
  if(mode=="segment" || f %in% c("EMA","RSI")) return(calculate(pkg,f,d))
  first <- calculate(pkg,f,d[seq_len(w),,drop=FALSE])
  ans <- matrix(NA_real_,nrow(d),ncol(first),dimnames=list(NULL,colnames(first)))
  ans[w,] <- first[w,]
  if(nrow(d)>w) for(i in seq.int(w+1L,nrow(d))) {
    window <- d[(i-w+1L):i,,drop=FALSE]
    rownames(window) <- NULL # Match ledgr_history_feature_window's automatic labels.
    z <- calculate(pkg,f,window)
    stopifnot(identical(colnames(z),colnames(first)))
    ans[i,] <- z[w,]
  }
  ans
}
