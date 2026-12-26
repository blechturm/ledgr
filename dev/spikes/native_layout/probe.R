# Current product plus one research relation in a disposable copy.
library(ledgr)
library(DBI)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_reuse/projection.R"))
fixture <- function(path) {
  px <- 10:15
  b <- data.frame(instrument_id = "A", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * px,
                  open = px, high = px, low = px, close = px, volume = 100)
  s <- ledgr_snapshot_from_df(b, db_path = path, snapshot_id = "case", price_basis = "split_adjusted")
  ledgr_snapshot_close(s)
}
make_record <- function() {
  f <- structure(c(1L, NA_integer_, 3L), levels = c("ä", "未", NA_character_), class = "factor")
  list(a = c(NA_real_, -0, 0), b = c(NA_integer_, 3L), c = c(TRUE, NA),
       d = c("測", NA_character_), e = f, g = list(NULL, list(), integer(), character()),
       h = setNames(list(1, 2), c("ü", "ü")), i = setNames(1:2, c("λ", "λ")),
       j = structure(c(1L, NA_integer_), class = "Date"),
       k = structure(c(0, NA_real_), class = c("POSIXct", "POSIXt"), tzone = "UTC"))
}
probe <- function() {
  path <- tempfile(fileext = ".duckdb")
  fixture(path)
  v <- make_record()
  rows <- flatten("case", v, NA_integer_)
  con <- dbConnect(duckdb::duckdb(), path)
  dbWriteTable(con, "probe_nodes", rows)
  print(dbGetQuery(con, "describe probe_nodes")[,1:2])
  dbDisconnect(con, shutdown = TRUE)
  s <- ledgr_snapshot_open(path, "case", verify = TRUE)
  ledgr_snapshot_close(s)
  con <- dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  on.exit(dbDisconnect(con, shutdown = TRUE))
  x <- inflate(dbGetQuery(con, "select * from probe_nodes order by node"))
  print(vapply(names(v), function(n) same(x[[n]],v[[n]]), logical(1)))
  print(identical(fingerprint(x), fingerprint(v)))
}
if (sys.nframe() == 0L) probe()
