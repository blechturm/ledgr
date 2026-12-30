# Shared runner executes one public reader per fresh process.
read65_prepare <- function(path) {
  input <- Sys.getenv("LEDGR_READ65_STORE")
  stopifnot(!ledgr:::.ledgr_debug, ledgr:::ledgr_experiment_store_schema_version == 137L,
            file.copy(input, path))
  s <- ledgr_snapshot_open(path, "read65", verify = TRUE)
  x <- ledgr_sweep_open(s, "all")
  stopifnot(identical(x$candidate_row, 1:128), all(x$status == "DONE"),
            sum(x$n_trades) == 34048, nrow(attr(x, "sweep_returns")) == 131072L)
  obj <- ledgr_business_objective(ledgr_objective_positive_trajectory(0),
                                  ledgr_objective_even_profit())
  list(s = s, x = x, objective = obj)
}

read65_call <- function(op, v, i) {
  switch(op,
    reopen = ledgr_sweep_open(v$s, "all"),
    long = ledgr_sweep_returns(v$x),
    trades = ledgr_sweep_trades(v$x),
    panel = ledgr_sweep_returns_panel(v$x),
    filter = ledgr_sweep_filter(v$x, v$objective)$tear_down,
    save = ledgr_sweep_save(v$x[seq.int(128L, 2L, -2L), ], v$s, paste0("half", i)),
    stop("Unknown read operation"))
}

# Outside the clock. Only the new public status column differs on the
# completed pool. Save destinations and creation instants are per call.
read65_comparable <- function(op, v, value) {
  if (op == "save") {
    value <- ledgr_sweep_open(v$s, value)
    stopifnot(identical(value$candidate_row, seq.int(2L, 128L, 2L)),
              nrow(attr(value, "sweep_returns")) == 65536L,
              nrow(attr(value, "sweep_trades")) == 17024L)
    attr(value, "saved_sweep")$created_at_utc <- NULL
  }
  if (op == "trades" && "status" %in% names(value)) {
    stopifnot(identical(value$status, rep("DONE", 34048L)))
    value$status <- NULL
  }
  value
}

read65 <- function(args, work_dir) {
  v <- read65_prepare(file.path(work_dir, "read65.duckdb"))
  on.exit(ledgr_snapshot_close(v$s))
  op <- args$op
  n <- as.integer(args$n)
  gc()
  t0 <- as.numeric(Sys.time())
  for (i in seq_len(n)) result <- read65_call(op, v, i)
  elapsed <- as.numeric(Sys.time()) - t0
  value <- read65_comparable(op, v, result)
  hash <- digest::digest(value, algo = "sha256", serializeVersion = 2L)
  list(seconds = c(read = elapsed), work = paste(op, n, hash, sep = "-"))
}
