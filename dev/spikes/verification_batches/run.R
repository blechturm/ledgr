library(DBI)
library(ledgr)
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "fork.R"))
out <- args[1]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
put <- function(x, file) write.csv(x, file.path(out, paste0(file, ".csv")), row.names = FALSE)
if (length(args) == 1L) {
  source(file.path(here, "cases.R"))
  quit()
}
# One process per fixture, thread count and arm. Balance startup order
# between two rounds. Report absolute process peaks before diagnostics.
fixture <- args[2]
threads <- args[3]
mode <- args[4]
round_id <- args[5]
bars <- fixture == "sharadar"
stopifnot(mode %in% c("current", if (bars) "fused" else "late"))
config <- if (threads == "default") list() else list(threads = threads)
table <- if (bars) "snapshot_bars" else "snapshot_lifetime"
fields <- ledgr:::ledgr_r5_layout[[table]]
keys <- ledgr:::ledgr_r5_keys[[table]]
batch <- 400000L
if (fixture %in% c("sharadar", "large_facts")) {
  input <- read.csv(args[6])
  input <- input[input$fixture == fixture & input$schema == 135L, ]
  stopifnot(nrow(input) == 1L)
  con <- dbConnect(duckdb::duckdb(shared_home = FALSE), input$path, read_only = TRUE, config = config)
  id <- input$id
  src <- ledgr:::ledgr_r5_store(con, NULL)
  proven <- ledgr:::ledgr_r5_catalogue(con, src)
  n <- ledgr:::ledgr_r5_counts(con, src, id, proven)$n[[table]]
  stopifnot(all(proven), n == if (bars) 5481906L else 800000L)
  from <- paste(src$relation[[table]], "WHERE", ledgr:::ledgr_r5_snapshot_filter)
} else {
  con <- dbConnect(duckdb::duckdb(shared_home = FALSE), config = config)
  id <- "test"
  n <- 800000L
  shape <- strsplit(fixture, "-", fixed = TRUE)[[1L]]
  stopifnot(shape[1] %in% c("sparse", "matched", "wide"), shape[2] %in% c("key", "interleaved"))
  idx <- if (shape[2] == "key") "j" else "(j * 65537) % 800000"
  cols <- c(snapshot_id = "'test'", fact_id = "printf('L%07d', i)", instrument_id = "'A'",
    effective_from = "TIMESTAMP '2000-01-01'", effective_to = "TIMESTAMP '2000-01-02'",
    knowledge_time = "TIMESTAMP '2000-01-01'", assertion = "'known_active'", terminal_event = "NULL::VARCHAR")
  for (key in c("effective_from", "effective_to", "knowledge_time")) {
    cols[paste0(key, "_civil_date")] <- if (shape[1] == "sparse") "NULL::DATE" else paste0(key, "::DATE")
    cols[paste0(key, c("_calendar_id", "_timezone", "_venue_id"))] <-
      if (shape[1] == "wide") c("'calendar'", "'UTC'", "'market'") else "NULL::VARCHAR"
  }
  cols[c("source", "knowledge")] <- if (shape[1] == "sparse") "NULL::VARCHAR" else c("'feed'", "'evidenced'")
  cols[c("knowledge_reason", "source_text", "source_metadata_id")] <-
    if (shape[1] == "wide") c("'filing'", "'release'", "'reference'") else "NULL::VARCHAR"
  stopifnot(identical(names(cols), c("snapshot_id", names(fields))))
  invisible(dbExecute(con, sprintf("CREATE TABLE fixture AS SELECT %s FROM (SELECT %s AS i FROM range(%d) x(j))",
    paste(cols, "AS", names(cols), collapse = ", "), idx, n)))
  from <- paste("fixture WHERE", ledgr:::ledgr_r5_snapshot_filter)
}
ledgr:::ledgr_r5_require_engine(con)
prefix <- paste(fixture, threads, mode, round_id, sep = "_")
v <- variant(mode, capture = TRUE)
observe <- function(i) {
  v$blocks <- list()
  start <- Sys.time()
  if (bars) stopifnot(v$ledgr_r5_counts(con, src, id, proven)$n[[table]] == n)
  mid <- Sys.time()
  result <- v$ledgr_r5_batched_section(con, table, from, id, fields, keys, n, batch)
  end <- Sys.time()
  stopifnot(length(v$blocks) == ceiling(n / batch), mode == "current" || v$changed == ceiling(n / batch) * i)
  blocks <- do.call(rbind, v$blocks)
  stopifnot(identical(as.numeric(blocks$block_no), seq(0, ceiling(n / 10000) - 1, by = 1)),
            sum(blocks$n) == n)
  if (i == 1L) {
    reference <<- blocks
    section <<- result
  } else stopifnot(identical(blocks, reference), identical(section, result))
  elapsed <- function(x, y) as.numeric(difftime(x, y, units = "secs"))
  data.frame(fixture, threads, mode, round_id, i, counts = elapsed(mid, start),
             encode = elapsed(end, mid), total = elapsed(end, start),
             peak = unname(ps::ps_memory_info()[["peak_wset"]]) / 2^20)
}
times <- do.call(rbind, lapply(seq_len(if (bars) 2L else 3L), observe))
# Private block results stay in scratch for the cross-process diff.
saveRDS(list(section, reference), file.path(out, paste0(prefix, ".rds")))
if (round_id == "1") {
  plan <- dbGetQuery(con, paste("EXPLAIN (ANALYZE, FORMAT JSON)", v$sql), params = v$params)
  z <- jsonlite::fromJSON(plan[[2]][1], simplifyVector = FALSE)
  walk <- function(x) c(list(data.frame(fixture, threads, mode, operator = x$name,
      rows = x$intermediate_rows, bytes = x$intermediate_size_bytes, seconds = x$timing)),
      unlist(lapply(x$children, walk), recursive = FALSE))
  put(do.call(rbind, walk(z$operator[[1L]])), paste0(prefix, "_operators"))
}
dbDisconnect(con, shutdown = TRUE)
put(times, paste0(prefix, "_times"))
