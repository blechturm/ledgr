# Follow-up to Stage 7. Run with the checked Windows library on R_LIBS.
# These characterize current defects and the unchanged research projection.
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TZ = "UTC")
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "projection.R"))

observe <- function(a, b) {
  fp <- ledgr:::ledgr_indicator_fingerprint
  cat("results", a$fn(NULL, a$params), b$fn(NULL, b$params),
      "same fingerprint", identical(fp(a), fp(b)), "\n")
}
make <- function(p) ledgr_indicator("demo", function(window, params) params[[1L]],
                                   requires_bars = 1L, params = p)
observe(make(list(slow = 50L, fast = 10L)), make(list(fast = 10L, slow = 50L)))
capture <- function(tbl) {
  force(tbl)
  ledgr_indicator("demo", function(window, params) as.numeric(is.data.frame(tbl)),
                  requires_bars = 1L)
}
observe(capture(data.frame(x = 1:2)), capture(list(x = 1:2)))

probe_values <- function() {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  both <- factor(c("x", NA), exclude = NULL)
  is.na(both)[1L] <- TRUE
  cases <- list(vector = c(tech = 1, tech = 2), nested = list(tech = 1, tech = 2),
                missing_code = factor(c("x", NA)), missing_level = factor(c("x", NA), exclude = NULL),
                both = both)
  for (k in names(cases)) {
    x <- normalize(list(strategy = list(values = cases[[k]]), feature = list()))
    rows <- flatten("a", x, 12L)
    DBI::dbWriteTable(con, "candidates", rows, overwrite = TRUE)
    y <- inflate(DBI::dbGetQuery(con, "SELECT * FROM candidates ORDER BY node"))
    cat(k, "same value", same(x, y), "same fingerprint", identical(fingerprint(x), fingerprint(y)), "\n")
    stopifnot(same(x, y), identical(fingerprint(x), fingerprint(y)))
    if (k == "both") stopifnot(identical(is.na(y$strategy$values), c(TRUE, FALSE)))
  }
}
probe_values()
