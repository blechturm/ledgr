# Installed-package witness, not a timing gate. Run outside a source tree.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, !file.exists("DESCRIPTION"), !file.exists(args[[2L]]))
.libPaths(c(normalizePath(args[[1L]], winslash = "/"), .libPaths()))
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
           OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1")
library(ledgr)
ns <- asNamespace("ledgr")
g <- function(n) get(n, envir = ns, inherits = FALSE)
swap <- function(n, v) {
  unlockBinding(n, ns)
  assign(n, v, envir = ns)
  lockBinding(n, ns)
}
threads <- function(db) as.integer(DBI::dbGetQuery(db, "SELECT current_setting('threads') n")$n[[1L]])
path <- tempfile(fileext = ".duckdb")
snap <- ledgr_snapshot_from_df(ledgr_sim_bars(2L, 16L, seed = 420L), db_path = path, snapshot_id = "workers")
ledgr_snapshot_close(snap)
hash <- g("ledgr_snapshot_hash")
setup <- g("ledgr_parallel_worker_setup")
seen <- new.env(parent = emptyenv())
swap("ledgr_snapshot_hash", function(con, snapshot_id, ...) {
  seen$hashes <- c(seen$hashes, threads(con))
  hash(con, snapshot_id, ...)
})
swap("ledgr_parallel_worker_setup", function(...) {
  result <- setup(...)
  if (isTRUE(result$initialized)) g("ledgr_parallel_mirai_everywhere_expr")(bquote({
    ns <- asNamespace("ledgr")
    db <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
    n <- DBI::dbGetQuery(db, "SELECT current_setting('threads') n")$n[[1L]]
    DBI::dbDisconnect(db, shutdown = TRUE)
    entries <- get("ledgr_snapshot_verified_generation", envir = ns)()$entries
    stopifnot(length(ls(entries)) == 0L)
    write.csv(data.frame(pid = Sys.getpid(), threads = n, omp = Sys.getenv("OMP_NUM_THREADS"),
                         blas = Sys.getenv("OPENBLAS_NUM_THREADS"), proof_count = 0L),
              file.path(.(seen$dir), paste0(Sys.getpid(), ".csv")), row.names = FALSE)
    for (name in c("ledgr_snapshot_hash", "ledgr_snapshot_ensure_verified", "ledgr_store_open")) {
      suppressMessages(trace(name, where = ns, print = FALSE,
        tracer = quote(stop("A sweep worker tried to open a ledgr store or verify a snapshot"))))
    }
    suppressMessages(trace("duckdb", where = asNamespace("duckdb"), print = FALSE,
      tracer = quote(stop("A sweep worker tried to open a DuckDB driver"))))
    TRUE
  }), workers = result$workers)
  result
})
hold <- function(ctx, params) list(targets = ctx$hold())
probe <- function(n) {
  seen$dir <- tempfile("worker-isolation-")
  stopifnot(dir.create(seen$dir))
  seen$hashes <- integer()
  g("ledgr_snapshot_verified_reset")()
  snap <- local({
    db <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path, config = list(threads = as.character(n)))
    on.exit(DBI::dbDisconnect(db, shutdown = TRUE))
    release <- g("ledgr_store_register")(path, db)
    on.exit(release(), after = FALSE, add = TRUE)
    verified <- ledgr_snapshot_open(path, "workers", verify = TRUE)
    stopifnot(threads(db) == n)
    verified
  })
  on.exit(ledgr_snapshot_close(snap))
  exp <- ledgr_experiment(snap, hold, opening = ledgr_opening(1e6), cost_model = ledgr_cost_zero())
  result <- as.data.frame(ledgr_sweep(exp, data.frame(label = 1:8), seed = 1L, workers = 2L, stop_on_error = TRUE))
  stopifnot(identical(seen$hashes, n), nrow(result) == 8L, all(result$status == "DONE"))
  observed <- do.call(rbind, lapply(list.files(seen$dir, full.names = TRUE), read.csv))
  stopifnot(nrow(observed) == 2L, length(unique(observed$pid)) == 2L, all(observed$pid != Sys.getpid()))
  list(observed = cbind(parent_threads = n, parent_full_hashes = 1L, observed),
       outcome = result[setdiff(names(result), c("t_engine", "t_results", "t_fills_extract"))])
}
a <- probe(1L)
b <- probe(4L)
stopifnot(identical(a$outcome, b$outcome), identical(sort(a$observed$threads), sort(b$observed$threads)),
          identical(sort(a$observed$omp), sort(b$observed$omp)), identical(sort(a$observed$blas), sort(b$observed$blas)))
write.csv(rbind(a$observed, b$observed), args[[2L]], row.names = FALSE)
