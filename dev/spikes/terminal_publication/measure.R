# A single diagnostic worker per arm. Windows peak is process cumulative.
source("dev/spikes/terminal_publication/fork.R")
source("dev/spikes/terminal_publication/fixtures.R")
argv <- commandArgs(TRUE)
side <- argv[1]
pair <- argv[2]
profile <- startsWith(pair,"alloc")
record_elapsed <- function(seconds) pub <<- seconds
worker <- function() {
  testthat::local_mocked_bindings(ledgr_fold_envelope = arm(side == "B", timed = TRUE),
                                 .package = "ledgr")
  one <- function(mode, warm) {
    pub <<- NA_real_
    gc(reset = TRUE)
    file <- tempfile()
    if (profile) Rprofmem(file)
    start <- as.numeric(Sys.time())
    if (!warm) s <<- fixture("sample")
    ex <- setup(s,"sample")
    if (mode == "run") {
      b <- ledgr_run(ex, run_id = if (warm) "warm" else "cold")
      fills <- nrow(ledgr_results(b,"fills"))
      eq <- tail(ledgr_results(b,"equity")$equity, 1)
      close(b)
    } else {
      sw <- ledgr_sweep(ex, grid, retain = retention)
      eq <- sw$final_equity
      fills <- nrow(ledgr_sweep_returns(sw))
      invisible(ledgr_sweep_trades(sw))
    }
    end <- as.numeric(Sys.time())
    if (profile) Rprofmem(NULL)
    heap <- gc()
    peak <- ps::ps_memory_info()[["peak_wset"]]
    allocated <- publish_alloc <- NA_real_
    if (profile) {
      lines <- readLines(file)
      bytes <- suppressWarnings(as.numeric(sub(" .*", "", lines)))
      allocated <- sum(bytes,na.rm=TRUE)
      publish_alloc <- sum(bytes[grepl('"loop_publish"', lines, fixed=TRUE)], na.rm=TRUE)
      unlink(file)
    }
    stopifnot(is.finite(pub), is.finite(eq), fills > 0L)
    data.frame(pair, side, mode, warm, pub_ms=1000*pub, total_ms=1000*(end-start),
      allocated, publish_alloc, vector_peak=8*heap["Vcells","max used"], peak, eq, rows=fills)
  }
  rows <- list()
  for (mode in c("sweep","run")) {
    for (warm in c(FALSE,TRUE)) rows[[length(rows)+1L]] <- one(mode,warm)
    ledgr_snapshot_close(s)
  }
  write.csv(do.call(rbind,rows),argv[3],row.names=FALSE)
}
worker()
