# Shared setup for these one-off scripts, never a suite helper.
#
# Arguments, the same for every script that sources this file:
#   <checkout | installed ledgr library> <expected duckdb version> [script's own] [--duckdb-lib=<library>]
# `--duckdb-lib=` names a library that holds another DuckDB version; it is put
# first on the library path before anything loads duckdb. The scripts run
# from the checkout root, which each script sets from its own location.
dir.create("E:/ledgr-tmp/ws133", recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = "E:/ledgr-tmp/ws133", TMP = "E:/ledgr-tmp/ws133", TEMP = "E:/ledgr-tmp/ws133",
           LEDGR_INTERNAL_DEBUG = "1")
if (.Platform$OS.type == "windows") invisible(Sys.setlocale("LC_CTYPE", "English_United States.utf8"))
args <- commandArgs(trailingOnly = TRUE)
duckdb_lib <- sub("^--duckdb-lib=", "", grep("^--duckdb-lib=", args, value = TRUE))
args <- args[!grepl("^--duckdb-lib=", args)]
target <- if (length(args)) args[[1L]] else "."
if (length(duckdb_lib)) {
  stopifnot(dir.exists(duckdb_lib[[1L]]))
  .libPaths(c(duckdb_lib[[1L]], .libPaths()))
}
# A wall clock finer than proc.time(), whose step on Windows is 10 to 16 ms.
now <- function() as.numeric(Sys.time())
if (file.exists(file.path(target, "DESCRIPTION"))) {
  suppressMessages(pkgload::load_all(target, quiet = TRUE))
} else suppressPackageStartupMessages(library(ledgr, lib.loc = target))
cat("duckdb", as.character(utils::packageVersion("duckdb")), "\n")
if (length(args) >= 2L && args[[2L]] == "2.0.0") stopifnot(utils::packageVersion("duckdb") == "2.0.0")
ns <- asNamespace("ledgr")
set_binding <- function(name, value, env = ns) {
  unlockBinding(name, env)
  assign(name, value, envir = env)
  lockBinding(name, env)
}
without_call <- function(name, callee, k = 1L) {
  seen <- 0L
  walk <- function(x) {
    if (is.call(x)) {
      if (identical(x[[1L]], as.name(callee))) {
        seen <<- seen + 1L
        if (seen == k) return(TRUE)
      }
      for (i in seq_along(x)) {
        el <- x[[i]]
        if (missing(el) || is.null(el)) next
        x[[i]] <- walk(el)
      }
    }
    x
  }
  fn <- get(name, envir = ns)
  body(fn) <- walk(body(fn))
  stopifnot(seen >= k)
  fn
}
scratch <- function(ext = ".duckdb") tempfile(tmpdir = "E:/ledgr-tmp/ws133", fileext = ext)
bars3 <- function(price = c(10, 11, 12)) data.frame(instrument_id = "A",
  ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
  open = price, high = price, low = price, close = price, volume = 1000)
attempt <- function(expr) tryCatch(force(expr), error = function(e) e)
describe <- function(x) {
  if (inherits(x, "condition")) return(paste(class(x)[[1L]], if (!is.null(x$setting)) x$setting else ""))
  paste(capture.output(dput(x)), collapse = " ")
}
