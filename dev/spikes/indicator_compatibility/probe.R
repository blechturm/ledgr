# Upstream screen only. Run once per backend in separate R sessions.
# Rscript --vanilla probe.R TTR    (or talib)
# See probe_findings.md for input conventions and limitations.
words <- function(x) strsplit(x, " ", fixed = TRUE)[[1L]]

fields <- function(pkg, fn) {
  groups <- if (pkg == "TTR") {
    list(
      HL = "aroon DonchianChannel SAR ZigZag chaikinVolatility",
      HLC = paste("ADX ATR CCI CLV SMI SNR TR WPR keltnerChannels stoch",
                  "ultimateOscillator williamsAD"),
      HLCV = "CMF MFI chaikinAD", HLV = "EMV", CV = "EVWMA VWAP VWMA OBV",
      PAIR = "runCor runCov rollSFM",
      OMIT = "getYahooData stockSymbols naCheck adjRatios growth lags"
    )
  } else {
    list(
      HL = paste("AC ADR ALLIGATOR AO AROON AROONOSC CVI DONCHIAN FISHER",
                 "FRACTAL FRAMA GATOR ICHIMOKU MASSI MEDPRICE MIDPRICE",
                 "MINUS_DM PLUS_DM RVIR SAR SAREXT"),
      HLC = paste("ACCBANDS ADX ADXR ATR CCI CE CHOP CHOPTR CKSP CPR DX ERI",
                  "IBS KC KDJ MACDV MINUS_DI NATR PLUS_DI PSO SMI STOCH",
                  "STOCHF TRANGE TYPPRICE ULTOSC VORTEX WAD WAVETREND WCLPRICE WILLR"),
      HLCV = "AD ADOSC CMF KVO MFI VWAP", OHLC = "ASI AVGPRICE BOP HA ROGERSSATCHELL SI",
      CV = "EFI NVI OBV PVI PVT VWMA", HLV = "EMV MARKETFI", OC = "IMI QSTICK",
      V = "PVO RVOL", VOC = "VOLUME", PAIR = "BETA CORREL", RET = "SHARPE SORTINO",
      PERIOD = "MAVP"
    )
  }
  if (startsWith(fn, "CDL")) return("OHLC")
  for (k in names(groups)) if (fn %in% words(groups[[k]])) return(k)
  "C"
}

fixture <- function(seed = 17L, n = 900L) {
  set.seed(seed)
  close <- 100 * exp(cumsum(rnorm(n, 0, 0.016)))
  open <- close * exp(rnorm(n, 0, 0.009))
  data.frame(open, high = pmax(open, close) + runif(n, 0.01, 2),
             low = pmin(open, close) - runif(n, 0.01, 2), close,
             volume = round(runif(n, 1000, 1e6)))
}

inputs <- function(pkg, k, x) {
  ret <- function(y) c(0, diff(log(y)))
  if (k == "C") return(list(x$close))
  if (k == "PAIR") return(list(ret(x$close), ret(x$open)))
  if (k == "RET") return(list(ret(x$close)))
  if (k == "PERIOD") return(list(x$close, periods = rep(10, nrow(x))))
  idx <- match(strsplit(k, "")[[1L]], words("O H L C V"))
  z <- x[, idx, drop = FALSE]
  if (pkg == "talib") return(list(z))
  m <- as.matrix(z)
  colnames(m) <- words("Open High Low Close Volume")[idx]
  switch(k, CV = list(x$close, x$volume), HLV = list(m[, 1:2], x$volume),
         HLCV = list(m[, 1:3], x$volume), list(m))
}

attempt <- function(e) {
  tryCatch(suppressWarnings(e), error = function(e) substr(conditionMessage(e), 1, 140))
}

# talib inspects the expression supplied as FUN. Keep the qualified symbol.
lookback <- function(fn, alternate = FALSE) {
  expr <- if (alternate) {
    substitute(talib::lookback(talib::FUN, timePeriod = 17L), list(FUN = as.name(fn)))
  } else {
    substitute(talib::lookback(talib::FUN), list(FUN = as.name(fn)))
  }
  attempt(eval(expr))
}

first_finite <- function(y) apply(y, 2, function(z) which(is.finite(z))[1L])

screen_one <- function(pkg, fn) {
  k <- fields(pkg, fn)
  ans <- list(package = pkg, fn = fn, fields = k, output = "", lb = "", first = "",
              prefix = "", flat = "", flatVol = "", zeroVol = "", restart = "",
              locked = "", boundary = "", alt = "", diff313 = "", firstChanged = "", issue = "")
  if (k == "OMIT") return(ans)
  if (pkg == "talib") ans$lb <- lookback(fn)
  backend <- getExportedValue(pkg, fn)
  calculate <- function(x, extra = list()) attempt({
    args <- inputs(pkg, k, x)
    if (pkg == "TTR" && fn == "SNR" && !length(extra)) args$n <- 14L
    y <- do.call(backend, c(args, extra))
    if (is.null(dim(y))) y <- matrix(as.numeric(y), ncol = 1L)
    y <- as.matrix(y)
    stopifnot(is.numeric(y), nrow(y) == nrow(x))
    y
  })
  x <- fixture()
  y <- calculate(x)
  if (is.character(y)) {
    ans$issue <- y
    return(ans)
  }
  labels <- if (is.null(colnames(y))) paste0("out", seq_len(ncol(y))) else colnames(y)
  ans$output <- paste(labels, collapse = ", ")
  first <- first_finite(y)
  ans$first <- paste(first, collapse = ",")
  if (anyNA(first) || any(is.infinite(y)) || any(is.nan(y))) {
    ans$issue <- "No finite start, NaN or infinity"
  }
  last <- max(c(1L, first), na.rm = TRUE)

  # Compare every output through the cutoff, including its missingness.
  compare <- function(bars, full, i, extra = list()) {
    if (is.character(full)) return("error")
    part <- calculate(bars[seq_len(i), ], extra)
    if (is.character(part)) return("error")
    target <- full[seq_len(i), , drop = FALSE]
    if (identical(as.numeric(part), as.numeric(target))) "ok" else "changed"
  }
  z <- fixture(234L)
  zz <- calculate(z)
  cuts <- c(313L, 457L, 641L, 817L)
  cmp <- unlist(lapply(cuts, function(i) c(compare(x, y, i), compare(z, zz, i))))
  ans$prefix <- paste(unique(cmp), collapse = ",")
  ans$boundary <- if (last < 3L) "guard" else compare(x, y, last)
  if ("changed" %in% cmp) {
    u <- calculate(x[1:313, ])
    if (is.matrix(u)) {
      v <- y[1:313, , drop = FALSE]
      d <- which(rowSums((u != v) | xor(is.na(u), is.na(v)), na.rm = TRUE) > 0)
      ans$diff313 <- length(d)
      if (length(d)) ans$firstChanged <- min(d)
    }
  }

  stress <- function(bars) {
    a <- calculate(bars)
    if (is.character(a)) return("error")
    if (any(is.infinite(a))) return("Inf")
    if (any(is.nan(a))) return("NaN")
    if (nrow(a) < last) return("short")
    w <- a[last:nrow(a), , drop = FALSE]
    if (all(is.na(w))) return("all NA")
    if (anyNA(w)) return("some NA")
    "ok"
  }
  flat <- locked <- x
  flat[1:4] <- 100
  ans$flat <- stress(flat)
  locked[400:460, 1:4] <- 100
  ans$locked <- stress(locked)
  flat$volume <- 0
  ans$flatVol <- stress(flat)
  x$volume[400:460] <- 0
  ans$zeroVol <- stress(x)
  ans$restart <- stress(z[401:900, ])

  arg <- if (pkg == "TTR") "n" else "timePeriod"
  if (arg %in% names(formals(backend)) && !fn %in% c("KST", "ultimateOscillator", "DVI")) {
    more <- setNames(list(17L), arg)
    b <- calculate(z, more)
    ans$alt <- compare(z, b, 641L, more)
    if (pkg == "talib" && ans$alt == "ok") {
      lb <- lookback(fn, TRUE)
      if (!isTRUE(is.numeric(lb) && lb + 1 == max(first_finite(b)))) ans$alt <- "check width"
    }
  }
  ans
}

main <- function(pkg) {
  versions <- c(TTR = "0.24.4", talib = "0.9-6")
  stopifnot(length(pkg) == 1L, pkg %in% names(versions),
            packageVersion(pkg) == package_version(versions[[pkg]]))
  ids <- sort(getNamespaceExports(pkg))
  if (pkg == "talib") ids <- grep("^[A-Z0-9_]+$", ids, value = TRUE)
  rows <- lapply(ids, function(fn) as.data.frame(screen_one(pkg, fn), stringsAsFactors = FALSE))
  write.csv(do.call(rbind, rows), paste0(pkg, ".csv"), row.names = FALSE, na = "")
}

if (sys.nframe() == 0L) main(commandArgs(trailingOnly = TRUE))
