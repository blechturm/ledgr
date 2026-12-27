# Descriptive after the registered comparison. No verified opens, gate
# clocks, alternative encoder or changes to the store. Isolate the width
# of the sort input for one physical batch of the public facts fixture.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
input <- read.csv(args[1])
id <- ledgr:::ledgr_experiment_store_schema_version
path <- input$path[input$fixture == "large_facts" & input$schema == id]
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), path, read_only = TRUE, config = list(threads = "1"))
table <- "snapshot_lifetime"
fields <- ledgr:::ledgr_r5_layout[[table]]
keys <- ledgr:::ledgr_r5_keys[[table]]
common <- c("fact_id", "instrument_id", "effective_from", "effective_to",
            "knowledge_time", "assertion", "terminal_event")
stopifnot(all(common %in% names(fields)))
order <- paste(ledgr:::ledgr_r5_key_expr(keys, fields), "ASC NULLS LAST", collapse = ", ")
from <- "snapshot_lifetime WHERE fact_id < 'L0400000'"
sample <- function(which) {
  subset <- if (which == "common") fields[common] else fields
  row <- ledgr:::ledgr_r5_row(subset)
  sql <- ledgr:::ledgr_r5_block_sql(table, row, order, from)
  begin <- Sys.time()
  x <- dbGetQuery(con, sql)
  elapsed <- as.numeric(difftime(Sys.time(), begin, units = "secs"))
  stopifnot(sum(x$n) == 400000L, nrow(x) == 40L)
  data.frame(schema = id, projection = which, columns = length(subset), elapsed)
}
result <- do.call(rbind, lapply(rep(c("common", "full", "full", "common"), 2), sample))
dbDisconnect(con, shutdown = TRUE)
write.csv(result, args[2], row.names = FALSE)
