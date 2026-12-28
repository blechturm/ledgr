# Shared setup for the WS11b surfaces probes. Source from a probe script:
#   source(file.path(dirname(this_script), "common.R"))
# Installed baseline only; never load the source tree.
.libPaths(c("E:/ledgr-tmp/ws11b/lib", .libPaths()))  # audit build first, then the user library
scratch <- "E:/ledgr-tmp/ws11b/surfaces"
dir.create(file.path(scratch, "tmp"), recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"), TZ = "UTC",
           R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))  # parallel workers resolve the audit build
suppressPackageStartupMessages(library(ledgr))
stopifnot(startsWith(normalizePath(find.package("ledgr"), winslash = "/"), "E:/ledgr-tmp/ws11b/lib"))

`%||%` <- function(a, b) if (is.null(a)) b else a
clock <- function() unname(proc.time()[["elapsed"]])

# Long observation log: area, check, value. Written once with flush_notes().
.notes <- new.env()
.notes$rows <- list()
note <- function(area, check, value) {
  v <- if (length(value) == 0L) "<empty>" else paste(format(value), collapse = "|")
  .notes$rows[[length(.notes$rows) + 1L]] <- data.frame(area = area, check = check, value = v)
  cat(sprintf("[%s] %s: %s\n", area, check, v))
  invisible(value)
}
# Run one step: note its seconds, or its condition class (message to a private log).
attempt <- function(area, check, expr, log = file.path(scratch, "conditions.txt")) {
  t0 <- clock()
  v <- tryCatch(expr, error = function(e) e)
  if (inherits(v, "error")) {
    cat(area, "|", check, "|", conditionMessage(v), "\n", file = log, append = TRUE)
    note(area, paste(check, "-> condition"), paste(class(v), collapse = "/"))
    return(NULL)
  }
  note(area, paste(check, "-> seconds"), round(clock() - t0, 3))
  v
}
flush_notes <- function(file) {
  utils::write.csv(do.call(rbind, .notes$rows), file, row.names = FALSE)
}

# Evaluate and classify: value or condition class, never the message for private runs.
try_class <- function(expr) {
  tryCatch({ force(expr); "ok" }, error = function(e) paste(class(e), collapse = "/"))
}
same <- function(a, b) isTRUE(all.equal(a, b, check.attributes = FALSE))
