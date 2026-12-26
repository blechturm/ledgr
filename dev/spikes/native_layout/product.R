# Run against a disposable install of the checkout. Only the six bars
# and make_record() fixture come from the physical layout investigation.
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe.R"), encoding = "UTF-8")

observe_storage <- function() {
  path <- tempfile(fileext = ".duckdb")
  fixture(path)
  cat("Original bytes", file.size(path), "\n")
  con <- dbConnect(duckdb::duckdb(shared_home = FALSE), path)
  on.exit(if (dbIsValid(con)) dbDisconnect(con, shutdown = TRUE))
  before <- ledgr:::ledgr_snapshot_hash(con, "case")
  slots <- rep(1:1000, 2L)
  roles <- rep(c("strategy", "feature"), each = 1000)
  admission <- system.time({
    a <- lapply(1:1000, function(i) {
      ledgr:::ledgr_parameter_value(list(a = as.integer((i - 1L) %/% 2L), z = make_record()))
    })
    b <- lapply(1:1000, function(i) ledgr:::ledgr_parameter_value(list(n = 2L + i %% 2L), "feature"))
    x <- c(a, b)
    h <- vapply(seq_along(x), function(i) {
      ledgr:::ledgr_parameter_hex(ledgr:::ledgr_parameter_fingerprint(x[[i]], roles[[i]]))
    }, "")
  })
  publication <- system.time(dbWithTransaction(con, ledgr:::ledgr_parameter_write(
    con, "sweep", "case", slots, roles, h, x
  )))
  print(dbGetQuery(con, "SELECT count(*) nodes FROM parameter_nodes"))
  dbDisconnect(con, shutdown = TRUE)
  cat("Closed bytes", file.size(path), "\n")
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path, copy))
  s <- ledgr_snapshot_open(copy, verify = TRUE)
  ledgr_snapshot_close(s)
  con <- dbConnect(duckdb::duckdb(shared_home = FALSE), copy, read_only = TRUE)
  stopifnot(identical(before, ledgr:::ledgr_snapshot_hash(con, "case")))
  full <- system.time(y <- ledgr:::ledgr_parameter_read(con, "sweep", "case", slots, roles, h))
  one <- system.time(z <- ledgr:::ledgr_parameter_read(con, "sweep", "case", 1000L, "feature", h[2000]))
  stopifnot(identical(x, y, num.eq = FALSE, attrib.as.set = FALSE), identical(z, list(b[[1000]])))
  print(rbind(admission, publication, full, one))
  cat("PASS\n")
}
observe_storage()
