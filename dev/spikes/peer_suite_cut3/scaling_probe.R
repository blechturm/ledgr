# Input qualification only, not peer execution, performance or accounting.
lib <- "C:/Users/maxth/AppData/Local/Temp/ledgr-ws3-library-891c23c8"
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
args <- commandArgs(TRUE)
base <- if (length(args)) args[1L] else "C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/spikes/peer_suite_cut3/evidence"
dir.create(base, recursive=TRUE, showWarnings=FALSE)
shapes <- list(c(10L,7200L),c(1166L,252L),c(20L,23400L),c(1166L,7200L))
observed <- lapply(shapes, function(shape) {
  cat("qualifying generated input", paste(shape,collapse="x"), "\n")
  x <- as.data.frame(ledgr_sim_bars(shape[1L],shape[2L],seed=20260530L,start="2020-01-01",instrument_prefix="P"))
  fields <- c("open","high","low","close")
  stopifnot(all(vapply(x[fields],function(v) all(is.finite(v) & v > 0),logical(1))))
  invalid_before <- sum(x$low > pmin(x$open,x$close) | x$high < pmax(x$open,x$close))
  # Repair only the simulator's synthetic low floor, then use a common fixed
  # monotone geometry-price transformation, preserving row keys/OHLC order.
  x$low <- pmin(x$low,x$open,x$close)
  for (field in fields) x[[field]] <- 100 + log(x[[field]])
  stopifnot(nrow(x)==prod(shape),all(x$low<=pmin(x$open,x$close)),
    all(x$high>=pmax(x$open,x$close)),all(x$low>0))
  index <- order(x$instrument_id,x$ts_utc,method="radix")
  # Per-ID open/close path O1,C1,O2,C2,...; fixed rectangular fixture.
  path <- matrix(rbind(x$open[index],x$close[index]),nrow=2L*shape[2L])
  variation <- sum(abs(path[-1L,,drop=FALSE]-path[-nrow(path),,drop=FALSE]))
  gross_bound <- shape[1L]*max(path)
  requirement <- gross_bound+variation
  stopifnot(2*requirement < 1e7)
  data.frame(shape=paste(shape,collapse="x"),bars=nrow(x),
    raw_ohlc_floor_violations=invalid_before,min_price=min(x$low),max_price=max(x$high),
    gross_bound=gross_bound,total_open_close_variation=variation,
    cash_required_bound=requirement,cash=1e7,margin_fraction=requirement/1e7)
})
result <- do.call(rbind,observed)
write.csv(result,file.path(base,"scaling_inputs.csv"),row.names=FALSE)
saveRDS(result,file.path(base,"scaling_inputs.rds"),version=3)
print(result,row.names=FALSE)
