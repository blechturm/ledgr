# Rscript --vanilla segments.R <root> <base|candidate> <output-directory>
library(ledgr)
args <- commandArgs(TRUE)
candidate <- args[2] == "candidate"
src <- parse(file.path(args[1], "tests/testthat/test-context-ttr-adapter.R"))
for (expr in src) if (is.call(expr) && identical(expr[[1]], quote(`<-`))) eval(expr)
ns <- asNamespace("ledgr")
d <- ttr_bars()
fields <- as.list(d[3:7])
inputs <- list(axis = d$ts_utc, instrument_id = "AAA", expected = rep(TRUE, 80),
               terminal = rep(FALSE, 80), terminal_asserted = rep(FALSE, 80), raw = fields, treated = fields)
bundles <- list(bands = ledgr_ind_ttr_outputs("BBands", "close", n = 20),
                ema_bands = ledgr_ind_ttr_outputs("BBands", "close", n = 20, maType = "EMA"),
                macd = ledgr_ind_ttr_outputs("MACD", "close", nFast = 12, nSlow = 26, nSig = 9, maType = "SMA"),
                atr = ledgr_ind_ttr_outputs("ATR", "hlc", n = 20),
                sma_atr = ledgr_ind_ttr_outputs("ATR", "hlc", n = 20, maType = "SMA"))
certs <- lapply(bundles, function(bundle) lapply(bundle$indicators, ns$ledgr_feature_certify))
trace("ledgr_ttr_raw_call", quote(calls <<- calls + 1L), where = ns, print = FALSE)
group <- function(name) {
  cert <- certs[[name]]
  cache <- new.env(parent = emptyenv())
  observe <- function(rows, shared = TRUE) {
    calls <<- 0L
    values <- lapply(cert, function(c) ns$ledgr_feature_adapter_ttr_segment(
      c, inputs, fields, rows, if (shared) cache else new.env(parent = emptyenv())))
    list(values = values, calls = calls)
  }
  first <- observe(1:80)
  hit <- observe(1:80)
  other <- observe(2:80)
  alone <- observe(1:80, FALSE)
  want <- c(bands = 2, ema_bands = 2, macd = 1, atr = 2, sma_atr = if (candidate) 2 else 1)
  stopifnot(first$calls == want[name], !hit$calls, identical(hit$values, first$values),
            other$calls == want[name], alone$calls == length(cert), identical(alone$values, first$values))
  data.frame(arm = args[2], name, first = first$calls, hit = hit$calls, shifted = other$calls, alone = alone$calls)
}
calls <- 0L
groups <- do.call(rbind, lapply(names(certs), group))
untrace("ledgr_ttr_raw_call", where = ns)
write.csv(groups, file.path(args[3], paste0(args[2], "-groups.csv")), row.names = FALSE)

# Nonterminal inactivity. Bars on the inactive dates cannot join the series.
inputs$expected[40:42] <- FALSE
cases <- Filter(function(z) {
  sma <- identical(z$args$maType, "SMA")
  (is.null(z$args$maType) && z$fn %in% c("SMA", "runMean", "BBands", "CCI", "MFI", "CMF")) ||
    (sma && (z$fn %in% c("RSI", "MACD") || (z$fn == "ATR" && z$output == "atr"))) ||
    z$fn == "WMA"
}, ttr_cases())
for (n in 1:2) cases <- c(cases, list(list(fn = "WMA", input = "close", args = list(n = n), width = n)))
one <- function(z) {
  ind <- ttr_indicator(z)
  cert <- ns$ledgr_feature_certify(ind)
  got <- ns$ledgr_history_feature_calculate(cert, inputs, 1L, cache = new.env(parent = emptyenv()))
  restart <- candidate && !(z$fn == "WMA" && z$args$n > 1)
  spans <- if (restart) list(1:39, 43:80) else list(c(1:39, 43:80))
  ref <- rep(NA_real_, 80)
  ready <- rep(FALSE, 80)
  for (ix in spans) {
    raw <- ttr_direct(z, d[ix, ])
    stopifnot(!any(is.nan(raw)), !any(is.infinite(raw)))
    take <- seq.int(z$width, length(ix))
    ready[ix[take]] <- TRUE
    ref[ix[take]] <- raw[take]
  }
  stopifnot(identical(got$ready, ready), identical(got$calculated, is.finite(ref)), identical(got$raw, ref))
  data.frame(id = ind$id, restart, first_ready = which(ready & seq_along(ready) >= 43)[1],
    first_valid = which(is.finite(ref) & seq_along(ref) >= 43)[1], count = sum(got$calculated),
    values = digest::digest(ref, algo = "sha256"))
}
stopifnot(length(cases) == 17L)
gap <- do.call(rbind, lapply(cases, one))
write.csv(gap, file.path(args[3], paste0(args[2], "-gap.csv")), row.names = FALSE)
