source("dev/audit/m1/common.R")
# Narrow connection fault injection. No corruption of a user store.
attempt <- function(temporary) {
  count <- 0L
  connect <- DBI::dbConnect
  testthat::local_mocked_bindings(dbConnect = function(...) {
    count <<- count + 1L
    if (!temporary || count == 1L) stop(paste("connect",count))
    connect(...)
  }, .package = "DBI")
  x <- tryCatch(ledgr:::ledgr_open_duckdb_with_retry(tempfile(fileext=".duckdb"),
    attempts = 3L, sleep_s = 0), error=identity)
  cat("connect attempts",count,"result",if (inherits(x,"error")) conditionMessage(x) else "opened","\n")
  if (!inherits(x,"error")) ledgr:::ledgr_close_duckdb(x$con,x$drv)
}
attempt(TRUE)
attempt(FALSE)
# An independent public open of an actual DuckDB file with no ledgr markers.
path <- tempfile(fileext = ".duckdb")
conn <- DBI::dbConnect(duckdb::duckdb(),dbdir=path)
DBI::dbDisconnect(conn,shutdown=TRUE)
print(tryCatch(ledgr_snapshot_open(path),error=function(e) class(e)[1]))
tol <- ledgr:::ledgr_availability_cash_tolerance
edges <- c(0, tol/2, tol, 2*tol, -1, 1, 1e8, 1e16)
for (a in edges) for (b in c(edges,a+tol,a*(1+tol),a*(1-tol))) {
  stopifnot(identical(ledgr:::ledgr_cash_reconciles(a,b),
                      isTRUE(all.equal(a,b,tolerance=tol))))
}
cat("scalar comparisons",length(edges)*(length(edges)+3),"\n")
