# Direct calls, one backend per process. Isolate variations in
# argument conventions and expose named columns, without value correction.
calculate <- function(pkg, family, d) {
  x <- d$close
  if (pkg == "TTR") {
    m <- as.matrix(d[c("high","low","close")])
    colnames(m) <- c("High","Low","Close")
    z <- switch(family,
      SMA = TTR::SMA(x,20), EMA = TTR::EMA(x,14),
      MFI = TTR::MFI(m,d$volume,14), CMF = TTR::CMF(m,d$volume,20),
      CCI = TTR::CCI(m,20), BBands = TTR::BBands(x,20),
      RSI = TTR::RSI(x,14), ATR = TTR::ATR(m,14)[,"atr"],
      MACD = TTR::MACD(x,12,26,9,percent=FALSE),
      SAR = TTR::SAR(m[,1:2]))
  } else {
    input <- switch(family, SAR=d[c("high","low")],
      CCI=, ATR=d[c("high","low","close")], MFI=, CMF=d[c("high","low","close","volume")], x)
    args <- if (family %in% c("SAR","MACD")) list() else
      list(timePeriod = if (family %in% c("SMA","CMF","BBands","CCI")) 20L else 14L)
    z <- do.call(getExportedValue("talib",toupper(family)),c(list(input),args))
  }
  z <- as.matrix(z)
  if (ncol(z)==1L) colnames(z) <- family
  stopifnot(is.numeric(z),nrow(z)==nrow(d),!is.null(colnames(z)),!anyDuplicated(colnames(z)))
  z
}

cash <- function(bars,seed) {
  u <- bars[1:80,]
  u[46:60,] <- list(100,101,99,100,1000)
  set.seed(seed)
  u$volume[1:45] <- round(runif(45,900,1100))
  u
}
