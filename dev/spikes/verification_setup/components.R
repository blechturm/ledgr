# One focused process. Never call snapshot_open, snapshot_hash or ensure_verified.
library(ledgr)
library(DBI)
a <- commandArgs(TRUE)
ns <- asNamespace("ledgr")
x <- read.csv(a[1])
x <- x[x$schema == 135 & x$fixture == a[2], ]
stopifnot(nrow(x) == 1L, !ns$.ledgr_debug)
path <- tempfile(fileext = ".duckdb")
stopifnot(file.copy(x$path, path))
iter <- as.integer(a[3])
gc.time(TRUE)
clock <- function(label, expr) {
  before <- gc.time()
  t <- Sys.time()
  value <- force(expr)
  elapsed <- as.numeric(difftime(Sys.time(), t, units = "secs")) * 1000
  gc_ms <- (gc.time()[3] - before[3]) * 1000
  log[[length(log) + 1L]] <<- data.frame(iter, fixture = x$id, pass, label, ms = elapsed, gc_ms)
  value
}
watch <- function(label) {
  name <- paste0("ledgr_", label)
  fn <- get(name, ns)
  force(label)
  assignInNamespace(name, function(...) clock(label, fn(...)), ns = "ledgr")
}
for (label in c("duckdb_driver", "open_duckdb_with_retry", "store_assert_current", "store_expected_markers",
                "metadata_read", "checkpoint_duckdb", "close_duckdb")) watch(label)
log <- list()
for (pass in 1:3) {
  opened <- clock("connect_and_guard", ns$ledgr_store_open(path, "open"))
  con <- opened$con
  threads <- dbGetQuery(con, "SELECT current_setting('threads') n")$n
  record <- clock("record", ns$ledgr_snapshot_open_record(con, x$id))
  hdr <- clock("envelope", ns$ledgr_snapshot_verification_envelope(con, x$id))
  src <- clock("store", ns$ledgr_r5_store(con, NULL))
  marker <- clock("marker", ns$ledgr_r5_query(con, paste("SELECT hash_rule_version FROM",
    src$relation[["snapshots"]], "WHERE", ns$ledgr_r5_snapshot_filter), list(x$id)))
  stopifnot(identical(hdr$hash_rule_version, marker$hash_rule_version), hdr$snapshot_hash == x$root)
  clock("engine", ns$ledgr_r5_require_engine(con))
  keys <- clock("catalogue", ns$ledgr_r5_catalogue(con, src))
  counts <- clock("counts", ns$ledgr_r5_counts(con, src, x$id, keys))
  n <- counts$n[["snapshot_instruments"]]
  section <- clock("instruments", ns$ledgr_instrument_section(con, src, x$id, n, 10000L))
  clock("close", ns$ledgr_run_store_close(opened))
  if (pass == 1L) reference <- list(record, hdr, keys, counts, section, threads)
  stopifnot(identical(reference, list(record, hdr, keys, counts, section, threads)))
}
d <- do.call(rbind, log)
d$threads <- threads
d$occurrence <- ave(seq_len(nrow(d)), d$pass, d$label, FUN = seq_along)
write.csv(d, file.path(a[4], paste0("component-", iter, ".csv")), row.names = FALSE)
