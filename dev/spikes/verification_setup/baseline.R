# Isolated original-base stages. No verification or timing runner.
library(ledgr)
library(DBI)
ns <- asNamespace("ledgr")
a <- commandArgs(TRUE)
input <- read.csv(a[1])
x <- input[input$schema == 134L & input$fixture == a[2], ]
stopifnot(nrow(x) == 1L, ns$ledgr_experiment_store_schema_version == 134L, !ns$.ledgr_debug)
path <- tempfile(fileext = ".duckdb")
stopifnot(file.copy(x$path, path))
invisible(gc.time(TRUE))
clock <- function(name, expr) {
  g <- gc.time()
  t <- Sys.time()
  answer <- force(expr)
  ms <- as.numeric(difftime(Sys.time(), t, units = "secs")) * 1000
  timing[[length(timing)+1L]] <<- data.frame(iter = as.integer(a[3]), fixture = a[2],
    name, ms, gc_ms = (gc.time()[3] - g[3]) * 1000)
  answer
}
timing <- list()
o <- clock("connect_and_guard", ns$ledgr_store_open(path,"open"))
con <- o$con
threads <- dbGetQuery(con, "SELECT current_setting('threads') n")$n
record <- clock("info", ledgr_snapshot_info(con,x$id))
stopifnot(identical(record$snapshot_hash, x$root))
src <- ns$ledgr_r5_store(con,NULL)
clock("engine", ns$ledgr_r5_require_engine(con))
keys <- clock("catalogue", ns$ledgr_r5_catalogue(con,src))
counts <- clock("counts", ns$ledgr_r5_counts(con,src,x$id,keys))
clock("close", ns$ledgr_run_store_close(o))
z <- do.call(rbind, timing)
z$threads <- threads
write.csv(z,file.path(a[4],paste0("base-",a[3],".csv")),row.names=FALSE)
