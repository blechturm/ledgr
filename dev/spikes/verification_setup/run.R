library(DBI)
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "fork.R"))
a <- commandArgs(TRUE)
out <- a[1]
dir.create(out, showWarnings = FALSE)
gut <- identical(a[2], "gut")
profile <- identical(a[2], "profile")
stopifnot(!ns$.ledgr_debug)
rows <- list()
times <- list()
put <- function(item, mode, value, expected) {
  rows[[length(rows)+1L]] <<- data.frame(item, mode, value = paste(value, collapse = "|"),
                                         equal = identical(value, expected))
}
measure <- function(item, fns, args, reps, rounds, expected) {
  for (round in seq_len(rounds)) {
    ord <- names(fns)
    if (round %% 2L == 0L) ord <- rev(ord)
    for (mode in ord) {
      f <- fns[[mode]]
      t <- Sys.time()
      for (i in seq_len(reps)) value <- do.call(f, args)
      ms <- as.numeric(difftime(Sys.time(), t, units = "secs")) * 1000 / reps
      stopifnot(identical(value, expected))
      times[[length(times)+1L]] <<- data.frame(item, mode, round, reps, ms)
    }
  }
}
con <- ledgr_db_init(tempfile(fileext = ".duckdb"))
id <- ledgr_snapshot_create(con, "setup")
src <- ns$ledgr_r5_store(con, NULL)
modes <- c("installed", "base", "collapse")
strategies <- function(f) setNames(lapply(modes, f), modes)
result <- function(f, ...) tryCatch(f(...), ledgr_invalid_state = function(e) class(e)[1])
check_cat <- function(label, meta = NULL) {
  methods <- strategies(function(m) catalogue(m, meta))
  oracle <- result(methods$installed, con, src)
  for (m in names(methods)) put(label, m, result(methods[[m]], con, src), oracle)
  if (profile && label %in% c("catalogue","captured"))
    measure(label, methods, list(con, src), if (is.null(meta)) 4L else 40L, 6L, oracle)
}
check_cat("catalogue")
meta <- capture_catalogue()
check_cat("captured", meta)
key <- meta$table_name == "snapshot_bars"
no_key <- meta[!(key & is.na(meta$column_name)), ]
check_cat("missing_pk", no_key)
bad <- meta
bad$data_type[which(key & meta$column_name == "open")] <- "VARCHAR"
check_cat("bad_type", bad)
ns$ledgr_r5_require_engine(con)
for (n in c(2L, 1166L)) {
  invisible(dbExecute(con, "DELETE FROM snapshot_instruments"))
  invisible(dbExecute(con, sprintf(paste("INSERT INTO snapshot_instruments (snapshot_id, instrument_id, symbol, currency,",
    "asset_class, multiplier, tick_size) SELECT 'setup', printf('A%%05d', i), 'AAA', 'USD', 'equity',",
    "CASE WHEN i%%2=0 THEN 1.000000009 ELSE 1 END, 0.01 FROM range(%d) t(i)"), n)))
  args <- list(con, src, id, n, 10000L)
  methods <- list(installed = ns$ledgr_instrument_section, single = single())
  oracle <- do.call(methods$installed, args)
  item <- paste0("instruments_",n)
  for (m in names(methods)) put(item,m,do.call(methods[[m]],args),oracle)
  if (profile) measure(item, methods, args, 4L, 6L, oracle)
}
dbDisconnect(con, shutdown = TRUE)
# Exercise the exact installed conflict resolver beyond the replaced grouping.
status_rows <- function(n, copies) {
  i <- seq_len(n)
  at <- as.POSIXct("2024-01-02 16:00:00", tz = "UTC")
  x <- data.frame(instrument_id = sprintf("T%06d", i), source = "feed", status = "active",
                  effective_from = at, knowledge_time = at - 86400 + i)
  r <- ledgr_facts_trading_status(x)$rows
  if (copies == 1L) return(r)
  b <- r
  b$fact_id <- paste0("second-",i)
  b$status <- ifelse(i %% 2L == 1L, "halted", "active")
  b$knowledge_time <- at + i
  b$supersedes_fact_id[i %% 5L == 0L] <- r$fact_id[i %% 5L == 0L]
  b$precedence[i %% 7L == 0L] <- r$precedence[i %% 7L == 0L] + 1L
  rbind(r,b)
}
r <- status_rows(11L,2L)
r$instrument_id[c(1,12)] <- "a"
r$instrument_id[c(3,14)] <- "A"
r$effective_to[9] <- r$knowledge_time[20]
methods <- strategies(function(m) status(m, gut))
for (item in c("status_mixed","status_reverse","status_unique")) {
  x <- switch(item,status_mixed=r,status_reverse=r[rev(seq_len(nrow(r))),],status_unique=r[1:11,])
  oracle <- methods$installed(x)
  for (m in modes) put(item,m,methods[[m]](x),oracle)
}
write.csv(do.call(rbind,rows), file.path(out,"answers.csv"),row.names = FALSE)
if (!gut) stopifnot(all(do.call(rbind,rows)$equal))
if (profile) {
  for (n in c(2000L, 50000L)) {
    x <- status_rows(n, if (n==2000L) 2L else 1L)
    label <- if (n==2000L) "status_2000_pairs" else "status_50000_singletons"
    t <- Sys.time()
    answer <- methods$installed(x)
    ms <- as.numeric(difftime(Sys.time(), t, units = "secs")) * 1000
    times[[length(times)+1L]] <- data.frame(item = label, mode = "installed", round = 1L, reps = 1L, ms)
    measure(label, methods[-1L], list(x), if (n==2000L) 1L else 10L, 6L, answer)
  }
  write.csv(do.call(rbind,times),file.path(out,"local.csv"),row.names=FALSE)
}
