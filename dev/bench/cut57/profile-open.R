# Descriptive component clocks only. One installed library and one fixture
# per R process. Never call snapshot_open, issue a proof or time a gate.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
input <- read.csv(args[1])
ns <- asNamespace("ledgr")
schema <- ledgr:::ledgr_experiment_store_schema_version
input <- input[input$schema == schema & input$fixture == args[2], ]
stopifnot(nrow(input) == 1L)
config <- if (args[3] == "default") list() else list(threads = args[3])
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), input$path, read_only = TRUE, config = config)
id <- input$id
focused <- exists("ledgr_snapshot_open_record", ns, inherits = FALSE)
arm <- if (focused) "focus" else if (schema == 135L) "initial" else "base"
timings <- numeric()
clock <- function(label, expr) {
  t <- Sys.time()
  value <- force(expr)
  ms <- as.numeric(difftime(Sys.time(), t, units = "secs")) * 1000
  timings <<- c(timings, setNames(ms, label))
  value
}
# Wrap the installed functions in this disposable process. The wrapped
# functions keep their own exit handlers. Parent clocks include children.
watch <- function(label) {
  name <- paste0("ledgr_", label)
  if (!exists(name, ns, inherits = FALSE)) return()
  fn <- get(name, ns)
  force(label)
  assignInNamespace(name, function(...) clock(label, fn(...)), ns = "ledgr")
}
for (label in c("snapshot_read_header", "snapshot_metadata_rows", "metadata_read",
                "r5_require_engine", "r5_catalogue", "r5_counts", "r5_sections",
                "r5_batched_section", "r5_batch_ranges", "instrument_section",
                "snapshot_hash_stream_section", "admission_connection",
                "observation_section", "r5_quarantine")) watch(label)
iterations <- if (startsWith(input$fixture, "tiny")) 6L else 4L
rows <- lapply(seq_len(iterations), function(i) {
  timings <<- numeric()
  meta <- clock("record", if (focused) ledgr:::ledgr_snapshot_open_record(con, id)$metadata else
    ledgr_snapshot_info(con, id)$metadata[[1L]])
  root <- clock("hash", ledgr:::ledgr_snapshot_hash(con, id))
  stopifnot(identical(root, input$root))
  times <- timings
  if (focused) {
    timings <<- numeric()
    info <- clock("report", ledgr_snapshot_info(con, id))
    stopifnot(identical(info$metadata[[1L]], meta), identical(info$snapshot_hash, root))
    clock("group_bars", dbGetQuery(con, paste("SELECT system.main.encode(snapshot_id) AS owner_id,",
      "COUNT(*) AS bar_count FROM snapshot_bars GROUP BY owner_id")))
    times <- c(times, timings[c("report", "group_bars")])
  }
  data.frame(arm, fixture = input$fixture, threads = args[3], iteration = i,
             component = names(times), ms = round(unname(times), 3))
})
dbDisconnect(con, shutdown = TRUE)
write.csv(do.call(rbind, rows), args[4], row.names = FALSE)
