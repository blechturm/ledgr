src <- "<home>/ledgr-wt/qual-c72"
tests <- file.path(src, "tests/testthat")
libs <- c(candidate = "E:/ledgr-tmp/q15/lib",
          red63 = "E:/ledgr-tmp/M1-Cut63-65ac3a8d/baseline-lib",
          red65 = "E:/ledgr-tmp/M1-WS127/cut64-lib")
arm <- if (length(commandArgs(TRUE))) commandArgs(TRUE)[1] else "candidate"
stopifnot(Sys.getenv("LEDGR_INTERNAL_DEBUG") %in% c("0", "1"),
          startsWith(normalizePath(tempdir(), winslash = "/"), paste0(getwd(), "/tmp/")),
          identical(readLines("<home>/Documents/GitHub/ledgr/.git/worktrees/qual-c72/HEAD"),
                    "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6"))
.libPaths(c(libs[[arm]], .libPaths()))
library(testthat)
old <- getwd()
setwd(src)
source("dev/audit/m1/common.R")
setwd(old)
cat(arm, Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")

# Register fixture bodies without running unrelated package tests.
fixtures <- new.env()
test_that <- function(desc, code) assign(desc, substitute(code), fixtures)
load_fixtures <- function(file) sys.source(file.path(tests, paste0("test-", file, ".R")), .GlobalEnv)
fixture <- function(name, before = NULL, inject = quote(NULL), after_nested = NULL) {
  local_edition(3)
  body <- as.list(get(name, fixtures, inherits = FALSE))
  if (!is.null(before)) {
    anchors <- vapply(body, function(expr) paste(deparse(expr), collapse = " "), "")
    at <- which(startsWith(anchors, before))
    stopifnot(length(at) == 1L)
    body <- append(body[seq_len(at - 1L)], list(inject))
  }
  if (!is.null(after_nested)) {
    hooks <- if (is.character(after_nested)) setNames(list(inject), after_nested) else after_nested
    count <- 0L
    insert <- function(expr) {
      if (!is.call(expr)) return(expr)
      parts <- as.list(expr)
      if (identical(expr[[1]], as.name("for")) || identical(expr[[1]], quote(local))) {
        parts[[length(parts)]] <- insert(parts[[length(parts)]])
      }
      if (identical(expr[[1]], quote(`{`))) {
        parts[-1] <- lapply(parts[-1], insert)
        anchors <- vapply(parts, function(x) paste(deparse(x), collapse = " "), "")
        for (hook in names(hooks)) {
          index <- which(startsWith(anchors, hook))
          if (length(index)) {
            stopifnot(length(index) == 1L)
            count <<- count + 1L
            parts[[index]] <- call("{", parts[[index]], hooks[[hook]])
          }
        }
      }
      as.call(parts)
    }
    body <- lapply(body, insert)
    eq(count, length(hooks))
  }
  eval(call("function", pairlist(), as.call(body)), parent.frame())()
}
eq <- function(actual, expected) {
  if (!identical(actual, expected)) {
    stop(paste(deparse(substitute(actual)), collapse = " "), " differs: ",
         paste(head(all.equal(expected, actual), 4), collapse = "; "), call. = FALSE)
  }
}
nonempty <- function(...) stopifnot(all(vapply(list(...), function(x) NROW(x) > 0L, TRUE)))
refuses <- function(expr, class, reason = NULL, message = NULL) {
  err <- tryCatch(force(expr), error = identity)
  if (!inherits(err, class)) stop("Expected ", class, ", got ", paste(class(err), collapse = "/"),
    if (inherits(err, "error")) paste0(": ", conditionMessage(err)), call. = FALSE)
  if (!is.null(reason)) eq(err$reason, reason)
  if (!is.null(message)) stopifnot(grepl(message, conditionMessage(err), fixed = TRUE))
  err
}
failed <- FALSE
check <- function(ids, expr) {
  start <- proc.time()[["elapsed"]]
  outcome <- tryCatch({force(expr); "PASS"}, error = function(e) {
    failed <<- TRUE
    paste("FAIL", conditionMessage(e))
  })
  cat(ids, outcome, sprintf("(%.2fs)", proc.time()[["elapsed"]] - start), "\n")
}
finish <- function() quit(status = as.integer(failed))
native <- function(con, tables) setNames(lapply(tables, function(tab)
  DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL"))), tables)
without_locator <- function(x) x[setdiff(names(x), "sweep_id")]
sweep_tables <- c("snapshots", "sweeps", "sweep_parameter_map", "sweep_candidates",
                  "sweep_returns", "sweep_trades", "parameter_owners", "parameter_nodes")
copy_closed <- function(s) {
  ledgr_snapshot_close(s)
  path <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(s$db_path, path))
  ledgr_snapshot_open(path, s$snapshot_id, verify = TRUE)
}
