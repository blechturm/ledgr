# C3 probe, part 5: what a large persisted relation costs in process memory
# when a small answer is wanted from it, by route. No ledgr code runs here.
#
# The rule-3 record (LDG-3019) attributed about 125 MB of process peak per
# million bars to "DuckDB retrieval". Later records moved work into DuckDB
# and saw peaks fall, and saw other in-engine statements set multi-GiB
# peaks. This separates four things one fixture at a time: holding the
# result in R, fetching it in chunks, sorting it, and reducing it in-engine.
#
# Usage: Rscript dev/spikes/persisted_data_placement/retrieval.R <out dir>
# Writes retrieval.csv. Bar-shaped made-up rows (one text key, one timestamp,
# five doubles), 50 instruments inserted in shuffled order, 0.5, 1 and 2
# million rows. One fresh R process per cell, serially. Peak is the Windows
# process high-water working set read in that process before disconnect.
# About two minutes; the largest cell stays well under 1 GB.

a <- commandArgs(trailingOnly = TRUE)
here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
routes <- c(
  "count rows in SQL" = "count",
  "whole ordered result into one R data frame" = "whole",
  "ordered result fetched in 10,000-row chunks, each discarded" = "chunks",
  "unordered result fetched in 10,000-row chunks, each discarded" = "unordered",
  "ordered reduction in SQL, one row returned" = "reduce"
)

if (identical(a[[1L]], "--child")) {
  path <- a[[2L]]; route <- a[[3L]]; threads <- a[[4L]]
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path, read_only = TRUE)
  if (threads != "default") DBI::dbExecute(con, sprintf("SET threads = %d", as.integer(threads)))
  columns <- "instrument_id, ts_utc, open, high, low, close, volume"
  started <- as.double(Sys.time())
  answer <- switch(route,
    count = DBI::dbGetQuery(con, "SELECT count(*) AS n FROM bars")$n,
    whole = sum(DBI::dbGetQuery(con, sprintf("SELECT %s FROM bars ORDER BY instrument_id, ts_utc", columns))$close),
    chunks = , unordered = {
      result <- DBI::dbSendQuery(con, sprintf("SELECT %s FROM bars%s", columns,
        if (route == "chunks") " ORDER BY instrument_id, ts_utc" else ""))
      total <- 0
      repeat {
        chunk <- DBI::dbFetch(result, n = 10000L)
        if (!nrow(chunk)) break
        total <- total + sum(chunk$close)
      }
      DBI::dbClearResult(result)
      total
    },
    reduce = DBI::dbGetQuery(con, paste("SELECT sum(close * (rn % 7)) AS s FROM (SELECT close,",
      "row_number() OVER (ORDER BY instrument_id, ts_utc) AS rn FROM bars)"))$s)
  seconds <- as.double(Sys.time()) - started
  peak <- unname(ps::ps_memory_info()[["peak_wset"]])
  DBI::dbDisconnect(con, shutdown = TRUE)
  cat(sprintf("RESULT %.6f %.0f %.6g\n", seconds, peak, answer))
  quit(save = "no")
}

out_dir <- a[[1L]]
stopifnot(dir.exists(out_dir))
rscript <- file.path(R.home("bin"), "Rscript")
rows <- list()
for (n in c(500000L, 1000000L, 2000000L)) {
  path <- file.path(tempdir(), sprintf("retrieval_%d.duckdb", n))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbExecute(con, sprintf(paste(
    "CREATE TABLE bars AS SELECT 'INST_' || lpad((i %% 50)::VARCHAR, 3, '0') AS instrument_id,",
    "TIMESTAMP '2000-01-03' + to_seconds(60 * (i // 50)) AS ts_utc, 100 + (i %% 977) / 7.0 AS open,",
    "101 + (i %% 977) / 7.0 AS high, 99 + (i %% 977) / 7.0 AS low, 100 + (i %% 991) / 7.0 AS close,",
    "1000.0 + (i %% 13) AS volume FROM (SELECT i FROM range(%d) t(i) ORDER BY hash(i))"), n))
  DBI::dbExecute(con, "CHECKPOINT")
  DBI::dbDisconnect(con, shutdown = TRUE)
  for (threads in c("1", "default")) for (label in names(routes)) {
    out <- system2(rscript, c("--no-init-file", shQuote(file.path(here, "retrieval.R")), "--child", shQuote(path),
      routes[[label]], threads), stdout = TRUE, stderr = FALSE)
    result <- strsplit(grep("^RESULT ", out, value = TRUE)[[1L]], " ", fixed = TRUE)[[1L]]
    rows[[length(rows) + 1L]] <- data.frame(rows = n, threads = threads, route = label, seconds = as.numeric(result[[2L]]),
      peak_working_set_mib = round(as.numeric(result[[3L]]) / 2^20, 1), answer = result[[4L]], stringsAsFactors = FALSE)
    cat(sprintf("%8d %-7s %-62s %6.2f s %7.1f MiB\n", n, threads, label, as.numeric(result[[2L]]),
      as.numeric(result[[3L]]) / 2^20))
  }
  unlink(path)
}
out <- do.call(rbind, rows)
out$duckdb <- as.character(utils::packageVersion("duckdb")); out$logical_cores <- parallel::detectCores()
utils::write.csv(out, file.path(out_dir, "retrieval.csv"), row.names = FALSE, fileEncoding = "UTF-8")
