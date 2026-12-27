# One fresh process per arm, settings and round. No open gate.
library(DBI)
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "fork.R"))
a <- commandArgs(TRUE)
input <- read.csv(a[1])
x <- input[input$fixture == "sharadar" & input$schema == 135L, ]
stopifnot(nrow(x) == 1L, !ledgr:::.ledgr_debug)
threads <- a[3]
mode <- a[4]
round_id <- as.integer(a[5])
stem <- file.path(a[2], paste(threads, mode, round_id, sep = "_"))
stopifnot(!file.exists(paste0(stem, "_times.csv")))
cfg <- if (threads == "default") list() else list(threads = threads)
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), x$path, read_only = TRUE, config = cfg)
ns <- asNamespace("ledgr")
ns$ledgr_r5_require_engine(con)
observed <- dbGetQuery(con, "SELECT current_setting('threads') AS n")$n
src <- ns$ledgr_r5_store(con, NULL)
keys <- ns$ledgr_r5_catalogue(con, src)
tab <- "snapshot_bars"
n <- ns$ledgr_r5_counts(con, src, x$id, keys)$n[[tab]]
stopifnot(all(keys), n == 5481906)
from <- paste(src$relation[[tab]], "WHERE", ns$ledgr_r5_snapshot_filter)
v <- variant(mode)
one <- function(i) {
  v$blocks <- list()
  v$planning <- 0
  start <- Sys.time()
  digest <- v$ledgr_r5_batched_section(con, tab, from, x$id, ns$ledgr_r5_layout[[tab]],
                                      ns$ledgr_r5_keys[[tab]], n, 400000L)
  seconds <- as.numeric(difftime(Sys.time(), start, units = "secs"))
  peak <- unname(ps::ps_memory_info()[["peak_wset"]]) / 2^20
  blocks <- do.call(rbind, v$blocks)
  stopifnot(length(v$blocks) == 14L, nrow(blocks) == 549L, sum(blocks$n) == n,
            all(blocks$block_no == 0:548), v$changed == if (mode == "current") 0 else i * 14)
  result <- list(digest, blocks)
  if (i == 1L) reference <<- result else stopifnot(identical(result, reference))
  data.frame(threads, observed, mode, round_id, i, seconds, planning = v$planning, peak_MiB = peak)
}
times <- rbind(one(1L), one(2L))
saveRDS(reference, paste0(stem, ".rds"))
write.csv(times, paste0(stem, "_times.csv"), row.names = FALSE)
print(times)
if (round_id == 1L) {
  plan <- dbGetQuery(con, "EXPLAIN (ANALYZE, FORMAT JSON) " |> paste(v$sql), params = v$params)
  z <- jsonlite::fromJSON(plan[[2]][1], simplifyVector = FALSE)
  walk <- function(x) c(list(data.frame(threads, mode, operator = x$name, rows = x$intermediate_rows,
    bytes = x$intermediate_size_bytes, seconds = x$timing)), unlist(lapply(x$children, walk), recursive = FALSE))
  write.csv(do.call(rbind, walk(z$operator[[1L]])), paste0(stem, "_plan.csv"), row.names = FALSE)
}
dbDisconnect(con, shutdown = TRUE)
