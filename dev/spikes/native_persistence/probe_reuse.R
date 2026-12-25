# Use only our own values and freshly created temporary files.
suppressPackageStartupMessages(library(duckdb))
Sys.setenv(TZ = "UTC")
check <- function(expr) tryCatch(expr, error = function(e) {
  cat("error", class(e)[1], conditionMessage(e), "\n")
})
db_probe <- function() {
  args <- commandArgs(TRUE)
  exchange <- length(args) == 1L
  path <- tempfile(fileext = ".duckdb")
  cp <- if (exchange) args[1L] else tempfile(fileext = ".duckdb")
  pq <- tempfile(fileext = ".parquet")
  db <- dbConnect(duckdb(), path)
  params <- list(weights = c(z = 1, a = 2), nested = list(x = 1L, y = NULL),
                 factor = factor("b", levels = c("b", "unused")),
                 clock = as.POSIXct("2024-01-01", tz = "UTC"))
  raw <- serialize(params, NULL, version = 2)
  f <- tempfile()
  saveRDS(params, f, version = 2, compress = FALSE)
  cat("uncompressed RDS equals serialize", identical(readBin(f, "raw", n = file.size(f)), raw), "\n")
  check(dbWriteTable(db, "payload", data.frame(id = 1L, val = I(list(raw)))))
  d <- data.frame(id = 1:4, side = factor(c("b", "a", "b", "a"), levels = c("b", "a", "unused")),
                  day = as.Date("2024-01-01") + 0:3,
                  instant = as.POSIXct("2024-01-01", tz = "UTC") + 0:3)
  d$w <- list(params$weights, c(0.1, -as.numeric("0"), NA_real_), numeric(), NULL)
  d$labels <- list(names(params$weights), NULL, character(), NULL)
  d$has_names <- vapply(d$w, function(z) !is.null(names(z)), TRUE)
  sha <- function(x) digest::digest(x, algo = "sha256", serializeVersion = 2L, skip = "auto")
  original <- sha(as.list(d))
  cat("input digest", original, "\n")
  check(dbWriteTable(db, "typed", d))
  check(dbExecute(db, paste("COPY typed TO", dbQuoteString(db, pq), "(FORMAT PARQUET)")))
  check(dbExecute(db, paste("CREATE TABLE vals AS SELECT {z: 1, a: 2}::VARIANT AS v,",
                            "[1::INTEGER, 2::DOUBLE] AS mixed,",
                            "{z: 1, a: 2} AS fields")))
  dbDisconnect(db, shutdown = TRUE)
  if (exchange && file.exists(cp)) {
    cat("Reading previously copied file from other R patch (typed data only)\n")
  } else stopifnot(file.copy(path, cp))
  db <- dbConnect(duckdb(), cp, read_only = TRUE)
  on.exit(dbDisconnect(db, shutdown = TRUE))
  if (!exchange) check({
    blob <- dbGetQuery(db, "SELECT val FROM payload WHERE id = 1")$val[[1L]]
    cat("BLOB exact", identical(blob, raw), "\n")
    stopifnot(identical(blob, raw))
    cat("self-written value exact", identical(unserialize(blob), params, num.eq = FALSE), "\n")
  })
  for (table in c("typed", if (!exchange) paste0("read_parquet(", dbQuoteString(db, pq), ")"))) check({
    out <- dbGetQuery(db, paste("SELECT * FROM", table, "ORDER BY id"))
    str(out)
    print(vapply(names(d), function(k) identical(d[[k]], out[[k]], num.eq = FALSE), TRUE))
    cat("payloads exact without names", identical(lapply(d$w, unname), out$w, num.eq = FALSE),
        "repaired first", identical(setNames(out$w[[1]], out$labels[[1]]), params$weights),
        "zero reciprocal", 1 / out$w[[2]][2], "\n")
    restored <- as.list(out)
    for (i in seq_along(restored$w)) if (!is.null(restored$labels[[i]]))
      names(restored$w[[i]]) <- restored$labels[[i]]
    cat("whole columns with names, value exact", identical(as.list(d), restored, num.eq = FALSE),
        "hash exact", identical(original, sha(restored)), "\n")
    cat("mismatch rows before presence check", which(!vapply(seq_along(d$w), function(i)
      identical(d$w[[i]], restored$w[[i]], num.eq = FALSE), TRUE)), "\n")
    for (i in seq_along(restored$w)) if (!restored$has_names[i] && !is.null(restored$w[[i]]))
      names(restored$w[[i]]) <- NULL
    cat("after names-presence check, value exact", identical(as.list(d), restored, num.eq = FALSE),
        "hash exact", identical(original, sha(restored)), "\n")
    for (field in names(d)) if (!identical(sha(d[[field]]), sha(restored[[field]])))
      cat("different digest", field, "attributes", names(attributes(d[[field]])), "->",
          names(attributes(restored[[field]])), "\n")
    print(dbGetQuery(db, paste("SELECT id, w[1] AS first_weight FROM", table, "WHERE w[1] > 0.5")))
  })
  check(str(dbGetQuery(db, "SELECT v, variant_typeof(v) AS kind, mixed, fields FROM vals")))
}
db_probe()
