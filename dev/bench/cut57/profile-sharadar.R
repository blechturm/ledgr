# W1 component isolation. Output aggregate counts and milliseconds only.
# No cold open, proof, strategy or changes to the store. A control projection
# is never substituted for a verification query.
library(DBI)
library(ledgr)
args <- commandArgs(TRUE)
input <- read.csv(args[1])
schema <- ledgr:::ledgr_experiment_store_schema_version
input <- input[input$schema == schema & input$fixture == "sharadar", ]
stopifnot(nrow(input) == 1L)
config <- if (args[2] == "default") list() else list(threads = args[2])
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), input$path, read_only = TRUE, config = config)
id <- input$id
src <- ledgr:::ledgr_r5_store(con, NULL)
ledgr:::ledgr_r5_require_engine(con)
keys <- ledgr:::ledgr_r5_catalogue(con, src)
counts <- ledgr:::ledgr_r5_counts(con, src, id, keys)
tables <- names(ledgr:::ledgr_r5_layout)
small <- tables[counts$n[tables] > 0 & counts$n[tables] <= 400000L]
stopifnot(identical(tables[counts$n[tables] > 400000L], "snapshot_bars"),
          counts$n[["snapshot_bars"]] == 5481906)
# Only for fixture isolation. Compare each section with its actual digest
# from the installed fused query. Every predicate still selects its own id.
only <- function(tables) {
  subset <- counts
  subset$n[setdiff(names(subset$n), tables)] <- 0
  ledgr:::ledgr_r5_sections(con, src, id, subset, 400000L)[tables]
}
fused <- only(small)
bad <- if (schema == 135L) ledgr:::ledgr_snapshot_invalid_sql(ledgr:::ledgr_r5_layout$snapshot_bars, TRUE)
checks <- c(count = "FALSE", if (length(bad)) c(time = bad[1], numbers = bad[2], both = paste(bad, collapse = ", ")))
observe <- function(label, i) {
  t <- Sys.time()
  if (label %in% names(checks)) {
    x <- dbGetQuery(con, paste("SELECT count(*) AS n,", checks[[label]], "FROM", src$relation[["snapshot_bars"]],
      "WHERE", ledgr:::ledgr_r5_snapshot_filter), params = list(id))
    stopifnot(x$n == 5481906, !any(unlist(x[-1])))
    n <- x$n
  } else {
    stopifnot(identical(only(label), fused[label]))
    n <- counts$n[[label]]
  }
  data.frame(schema, threads = args[2], i, component = label, rows = n,
             ms = 1000 * as.numeric(difftime(Sys.time(), t, units = "secs")))
}
labels <- c(names(checks), small)
out <- lapply(1:4, function(i) do.call(rbind, lapply(if (i %% 2) labels else rev(labels), observe, i)))
dbDisconnect(con, shutdown = TRUE)
write.csv(do.call(rbind, out), args[3], row.names = FALSE)
