# One process per build, fixture and block. No traces in this process.
a <- commandArgs(TRUE)
lib <- normalizePath(a[1], winslash = "/")
options(ledgr.debug = FALSE)
library(ledgr, lib.loc = lib)
ns <- asNamespace("ledgr")
stopifnot(identical(normalizePath(dirname(getNamespaceInfo(ns, "path")), winslash = "/"), lib))
input <- read.csv(a[2])
schema <- ns$ledgr_experiment_store_schema_version
x <- input[input$fixture == a[3] & input$schema == schema, ]
stopifnot(nrow(x) == 1L, x$id == a[3], x$source == a[3], file.exists(x$path),
          schema == if (a[4] == "base") 134L else 135L)
path <- x$path
id <- x$id
clock <- function() as.numeric(Sys.time())
times <- numeric(21L)
start <- clock()
s <- ledgr_snapshot_open(path, id, verify = TRUE)
times[1] <- clock() - start
ledgr_snapshot_close(s)
batch <- clock()
for (i in 2:21) {
  start <- clock()
  s <- ledgr_snapshot_open(path, id, verify = TRUE)
  times[i] <- clock() - start
  ledgr_snapshot_close(s)
}
wall <- clock() - batch
stopifnot(all(times > 0), wall >= sum(times[-1]), identical(ns$ledgr_snapshot_stored_hash(s), x$root))
ledgr_snapshot_close(s)
write.csv(data.frame(block = as.integer(a[5]), fixture = id, build = a[4],
                     position = as.integer(a[6]), call = 1:21, open_ms = 1000 * times,
                     batch_wall_ms = 1000 * wall, schema = schema, root = x$root),
          a[7], row.names = FALSE)
