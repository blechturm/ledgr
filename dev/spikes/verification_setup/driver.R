# Isolate replacing the temporary in-memory driver. Disposable files only.
library(ledgr)
library(DBI)
ns <- asNamespace("ledgr")
a <- commandArgs(TRUE)
direct <- function(path) {
  d <- duckdb::duckdb(dbdir = path, shared_home = FALSE)
  list(con = dbConnect(d), drv = d)
}
# Does the exact installed join handler recognize the direct refusal?
# The driver constructor itself can fail before a connection exists.
direct_join <- function(path) {
  tryCatch(direct(path), error = function(e) {
    joined <- ns$ledgr_join_open_duckdb(path, e)
    if (is.null(joined)) stop(e)
    joined
  })
}
seed <- function(path) ns$ledgr_open_duckdb_with_retry(path, attempts = 1L)
probe <- function(path, f) {
  t <- Sys.time()
  o <- f(path)
  stopifnot(identical(o$drv@database_ref, o$con@driver@database_ref))
  ms <- as.numeric(difftime(Sys.time(), t, units = "secs")) * 1000
  home <- o$drv@config[c("extension_directory","secret_directory")]
  ns$ledgr_store_assert_current(o$con, path)
  ns$ledgr_run_store_close(o)
  stopifnot(!dbIsValid(o$con))
  list(ms = ms, home = home)
}
if (length(a) == 1L) {
  path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(path)
  dbDisconnect(con, shutdown = TRUE)
  stopifnot(identical(probe(path, seed)$home, probe(path, direct)$home))
  result <- function(mode, owner, f, path) {
    status <- tryCatch({
      o <- f(path)
      ns$ledgr_run_store_close(o)
      "connected"
    }, error = function(e) {
      msg <- conditionMessage(e)
      if (grepl("read_only",msg,fixed=TRUE)) "refused_read_only" else
        if (grepl("shared_home",msg,fixed=TRUE)) "refused_shared_home" else stop(e)
    })
    stopifnot(dbIsValid(owner), dbGetQuery(owner, "SELECT 1 n")$n == 1L)
    data.frame(mode, status)
  }
  rows <- lapply(c(FALSE, TRUE), function(ro) {
    held <- tempfile(fileext = ".duckdb")
    stopifnot(file.copy(path, held))
    owner <- dbConnect(duckdb::duckdb(dbdir = held, read_only = ro, shared_home = FALSE))
    on.exit(dbDisconnect(owner, shutdown = TRUE))
    data.frame(read_only = ro, rbind(result("seed",owner,seed,held), result("direct",owner,direct,held),
                               result("direct_join",owner,direct_join,held)))
  })
  write.csv(do.call(rbind,rows), file.path(a[1],"driver_cases.csv"), row.names = FALSE)
} else {
  x <- read.csv(a[1])
  x <- x[x$fixture == "tiny_bars" & x$schema == 135, ]
  path <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(x$path, path))
  i <- as.integer(a[2])
  arms <- if (i %% 4 %in% c(0,1)) c("seed","direct") else c("direct","seed")
  z <- do.call(rbind, lapply(seq_len(4L), function(j) {
    mode <- c(arms,rev(arms))[j]
    out <- probe(path, get(mode))
    if (j==1) home <<- out$home else stopifnot(identical(home,out$home))
    data.frame(i, j, mode, ms = out$ms)
  }))
  write.csv(z, file.path(a[3], paste0("driver-",i,".csv")), row.names = FALSE)
}
