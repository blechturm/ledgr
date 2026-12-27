# Descriptive after the registered comparison. Time component calls only,
# with a held connection. No cold verified open, retry or gate statistic.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
input <- read.csv(args[1])
id <- ledgr:::ledgr_experiment_store_schema_version
input <- input[input$fixture == "tiny_bars" & input$schema == id, ]
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), input$path, read_only = TRUE)
ns <- asNamespace("ledgr")
record <- new.env()
record$data <- data.frame()
watch <- function(label) {
  suppressMessages(trace(label, where = ns, print = FALSE,
    tracer = quote(.bench_start <- as.numeric(Sys.time())),
    exit = substitute({
      .bench_end <- as.numeric(Sys.time())
      .bench_record <- get("record", envir = .GlobalEnv)
      .bench_record$data <- rbind(.bench_record$data,
        data.frame(schema = ID, iteration = get("i", envir = .GlobalEnv), fn = LABEL,
                   ms = 1000 * (.bench_end - .bench_start)))
    }, list(ID = id, LABEL = label))))
}
for (label in c("ledgr_snapshot_info", "ledgr_snapshot_read_header", "ledgr_metadata_read",
                "ledgr_parameter_read", "ledgr_snapshot_hash", "ledgr_r5_catalogue",
                "ledgr_r5_counts", "ledgr_r5_sections", "ledgr_instrument_section",
                "ledgr_admission_connection", "ledgr_native_query", "ledgr_observation_section")) {
  if (exists(label, ns, inherits = FALSE)) watch(label)
}
for (i in 1:5) {
  info <- ledgr:::ledgr_snapshot_info(con, input$id)
  root <- ledgr:::ledgr_snapshot_hash(con, input$id)
  stopifnot(identical(root, input$root), identical(info$snapshot_hash, input$root))
}
dbDisconnect(con, shutdown = TRUE)
write.csv(record$data, args[2], row.names = FALSE)
