# Cut 29, LDG-3294: one traced run of the whole suite on an installed build.
# Every top-level function of the fold-core scope files (scope_files.csv) and
# the snapshot builders is traced; a reporter names the block that is
# running, so the record says, per block: which scope functions it entered,
# whether it entered the fold envelope, whether it started sweep workers,
# and how many snapshots it built. Code outside any block is recorded under
# the title "<file setup>". Worker processes run untraced: a worker entry is
# recorded as the parent starting workers (ledgr_parallel_mirai_start).
#
#   LEDGR_INTERNAL_DEBUG=0 Rscript trace.R --lib=<installed build> --tests=<tests/testthat>
#     --out=<dir>
# Writes <out>/trace_blocks.csv (file, title, status, seconds) and
# <out>/trace_hits.csv (file, title, fn, calls).
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
.libPaths(c(arg("lib"), .libPaths()))
out <- arg("out"); dir.create(out, recursive = TRUE, showWarnings = FALSE)
suppressPackageStartupMessages({ library(testthat); library(ledgr) })
ns <- asNamespace("ledgr")
scope <- utils::read.csv(file.path(here, "scope_files.csv"), stringsAsFactors = FALSE)
src <- file.path(dirname(dirname(here)), "R")   # the repository's R/, the build's source
fns <- unique(unlist(lapply(file.path(src, basename(scope$file)), function(p) {
  ex <- parse(p, keep.source = FALSE)
  nm <- vapply(ex, function(e) if (is.call(e) && is.name(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=") && is.name(e[[2L]]) &&
    is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) as.character(e[[2L]]) else NA_character_, "")
  nm[!is.na(nm)]
})))
fns <- union(fns, c("ledgr_snapshot_from_df", "ledgr_snapshot_seal", "ledgr_parallel_mirai_start"))
fns <- fns[vapply(fns, function(f) exists(f, envir = ns, inherits = FALSE) && is.function(get(f, envir = ns)), logical(1L))]

tc <- new.env(parent = emptyenv())
tc$block <- "<none>"; tc$hits <- new.env(parent = emptyenv())
hit <- function(fn) {
  key <- paste(tc$block, fn, sep = "\r")
  tc$hits[[key]] <- (if (is.null(tc$hits[[key]])) 0L else tc$hits[[key]]) + 1L
}
assign(".ledgr_test_cut_hit", hit, envir = globalenv())
for (f in fns) {
  suppressMessages(trace(f, tracer = bquote(.(as.name(".ledgr_test_cut_hit"))(.(f))), where = ns, print = FALSE))
}
cat(length(fns), "functions traced\n")
# A test may trace() and untrace() a ledgr function itself (helper-rng-isolation.R does,
# for ledgr_fold_envelope among others); untrace() also removes this tracer. Every
# function whose tracer is gone is traced again at each file and block start, and the
# re-arms are counted.
tc$rearmed <- 0L
rearm <- function() {
  for (f in fns) if (!inherits(get(f, envir = ns), "functionWithTrace")) {
    suppressMessages(trace(f, tracer = bquote(.(as.name(".ledgr_test_cut_hit"))(.(f))), where = ns, print = FALSE))
    tc$rearmed <- tc$rearmed + 1L
  }
}

TraceReporter <- R6::R6Class("TraceReporter", inherit = testthat::Reporter, public = list(
  file = "", rows = list(), t0 = NULL, status = "",
  start_file = function(filename) { rearm(); self$file <- basename(filename); tc$block <- paste(self$file, "<file setup>", sep = "\t") },
  start_test = function(context, test) { rearm(); tc$block <- paste(self$file, test, sep = "\t"); self$t0 <- Sys.time(); self$status <- "pass" },
  add_result = function(context, test, result) {
    if (inherits(result, "expectation_skip")) self$status <- "skip"
    else if (inherits(result, c("expectation_failure", "expectation_error"))) self$status <- "fail"
  },
  end_test = function(context, test) {
    self$rows[[length(self$rows) + 1L]] <- data.frame(file = self$file, title = test, status = self$status,
      seconds = as.numeric(difftime(Sys.time(), self$t0, units = "secs")))
    tc$block <- paste(self$file, "<file setup>", sep = "\t")
  }
))
rep <- TraceReporter$new()
testthat::test_dir(arg("tests"), package = "ledgr", load_package = "installed", reporter = rep, stop_on_failure = FALSE)
blocks <- do.call(rbind, rep$rows)
utils::write.csv(blocks, file.path(out, "trace_blocks.csv"), row.names = FALSE)
keys <- ls(tc$hits, all.names = TRUE)
parts <- strsplit(keys, "\r", fixed = TRUE)
blk <- strsplit(vapply(parts, `[[`, "", 1L), "\t", fixed = TRUE)
hits <- data.frame(file = vapply(blk, `[`, "", 1L), title = vapply(blk, function(b) if (length(b) > 1L) b[[2L]] else "", ""),
                   fn = vapply(parts, `[[`, "", 2L), calls = vapply(keys, function(k) tc$hits[[k]], 1L), row.names = NULL)
hits <- hits[order(hits$file, hits$title, hits$fn, method = "radix"), ]
utils::write.csv(hits, file.path(out, "trace_hits.csv"), row.names = FALSE)
cat(sprintf("%d blocks (%d failing, %d skipped); %d block-function pairs; %d tracers re-armed\n", nrow(blocks), sum(blocks$status == "fail"),
            sum(blocks$status == "skip"), nrow(hits), tc$rearmed))
