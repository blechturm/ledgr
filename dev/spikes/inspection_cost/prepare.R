here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "core.R"))
where <- commandArgs(TRUE)[1L]
allow_session()
space <- function(con) dbGetQuery(con, "SELECT block_size, used_blocks, free_blocks FROM pragma_database_size()")
heap <- function(g, col = 1L) sum(g[, col] * c(56, 8))
kind <- commandArgs(TRUE)[2L]
{
  target <- file.path(where, if (kind == "two") "published.duckdb" else paste0(kind, "-extended.duckdb"))
  stopifnot(file.copy(file.path(where, paste0(kind, ".duckdb")), target))
  s <- ledgr_snapshot_open(target, verify = TRUE)
  con <- ledgr:::get_connection(s)
  before <- file.size(target)
  if (kind %in% c("trace", "large", "single")) {
    bt <- ledgr_run_open(s, "case")
    rec <- reconcile(ledgr_results(bt, "diagnostics"))
    close(bt)
    print(system.time(dbWriteTable(con, "proto_cash", rec)))
  } else {
    h <- dbReadTable(con, "walk_forward_sessions")
    m <- readRDS(file.path(where, paste0(kind, ".rds")))
    before_space <- space(con)
    base <- heap(gc(reset = TRUE))
    t <- proc.time()[["elapsed"]]
    publish(con, h, m)
    write_s <- proc.time()[["elapsed"]] - t
    g <- gc()
    peak <- ps::ps_memory_info()[["peak_wset"]]
    counts <- dbGetQuery(con, "SELECT count(*) AS records, sum(node_count) AS nodes FROM parameter_owners WHERE owner_kind='session'")
    flush_s <- system.time(dbExecute(con, "CHECKPOINT"))[["elapsed"]]
    after <- space(con)
    print(after)
  }
  ledgr_snapshot_close(s)
  cat(kind, before, file.size(target), "\n")
  if (kind %in% c("one","two")) {
    results <- data.frame(kind, candidates = nrow(m), counts, before, closed = file.size(target),
      block_size = after$block_size, used_before = before_space$used_blocks, used_after = after$used_blocks,
      free_before = before_space$free_blocks, free_after = after$free_blocks,
      write_s, flush_s, heap_delta = heap(g) - base, heap_high_sum = heap(g, 5L) - base, peak)
    print(results)
    write.csv(results, file.path(where, paste0(kind, "-grid.csv")), row.names = FALSE)
  }
}
