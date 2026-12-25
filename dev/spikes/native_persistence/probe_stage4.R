# Exercise the existing Spike 2 relation without extending its domain.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "projection.R"))
suppressPackageStartupMessages(library(ledgr))
extra <- function() {
  path <- tempfile(fileext = ".duckdb")
  values <- list(z = list(zz = list(front = 1, back = 2L), aa = c(3L, 4L)),
                 a = list(x = c(0.1, right = 0.3), y = c(-as.numeric("0"), as.numeric("0"))))
  stopifnot(1 / values$a$y[1] == -Inf, 1 / values$a$y[2] == Inf)
  rows <- project(list(sweep = c("s", "s"), id = names(values), value = values), "typed")
  store(path, rows)
  db <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(db, shutdown = TRUE))
  for (id in names(values)) {
    v <- fetch(db, "typed", "s", id)$values[[id]]
    cat(id, "exact", identical(v, values[[id]], num.eq = FALSE), deparse(v), "\n")
    if (id == "a") cat("zero reciprocals", 1 / v$y, "\n")
  }
}
extra()
