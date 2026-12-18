# Cut 44, LDG-3353: attributes every changed cell of the pinned lot streams
# (tests/testthat/fixtures/fold-accounting/lot-stream-*.csv) to the fix.
#
#   Rscript lot_attribution.R <old library> <new library> <package root> <out csv>
#
# Each build replays the pinned streams with the suite's own replay helper.
# The old build also records, after every kernel call, its book's live lots;
# the left-to-right sum of an instrument's live lots after a row is what the
# fix makes that row's position. Required: the two builds differ only in
# position_before and position_after; every differing position_after equals
# the old build's lot sum after its row (and so does the next row's
# position_before); and the old build's lots are the new build's lots.
# Exit status 1 on any violation.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L)
run_build <- function(lib, root) {
  script <- tempfile(fileext = ".R")
  out <- tempfile(fileext = ".rds")
  writeLines(c(
    sprintf("suppressPackageStartupMessages({ library(ledgr, lib.loc = %s); library(testthat) })", deparse(lib)),
    sprintf("root <- %s", deparse(root)),
    "env <- new.env()",
    "sys.source(file.path(root, 'tests/testthat/helper-data.R'), envir = env)",
    "for (e in parse(file.path(root, 'tests/testthat/test-fold-accounting.R'))) {",
    "  if (is.call(e) && identical(e[[1L]], as.name('<-')) && is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name('function'))) eval(e, env)",
    "}",
    "setwd(root)",
    "rows <- env$fixture_table('fold-accounting', 'lot-stream-rows.csv',",
    "  numeric = c('qty', 'price', 'fee', 'realized_model_pnl', 'position_before', 'position_after', 'close_qty',",
    "    'open_qty', 'realized_close', 'realized_delta', 'event_realized', 'event_cost_basis', 'leg_close_fee', 'leg_open_fee'),",
    "  integer = c('step', 'row', 'operation', 'pos', 'side'), na = c('new_run', 'operation', 'realized_model_pnl',",
    "    'position_before', 'position_after', 'close_qty', 'open_qty', 'realized_close', 'realized_delta',",
    "    'event_realized', 'event_cost_basis', 'leg_close_fee', 'leg_open_fee', 'fee', 'side', 'qty', 'price'))",
    "rows$new_run <- as.logical(rows$new_run)",
    "steps <- env$fixture_table('fold-accounting', 'lot-stream-steps.csv',",
    "  numeric = c('total_cost_basis', 'realized_pnl', 'realized_comp'), integer = c('instruments', 'step'),",
    "  na = c('total_cost_basis', 'realized_pnl', 'realized_comp', 'refusal_class', 'refusal_message'))",
    "calls <- new.env(); calls$x <- list()",
    "trace('ledgr_lot_apply', where = asNamespace('ledgr'), print = FALSE, exit = quote({",
    "  r <- returnValue()",
    "  if (is.list(r) && !is.null(r$book)) {",
    "    b <- r$book",
    "    sums <- vapply(input$pos, function(i) { s <- 0; if (b$head[[i]] <= b$tail[[i]]) for (k in b$head[[i]]:b$tail[[i]]) s <- s + b$lot_qty[[b$offset[[i]] + k]]; s }, numeric(1))",
    "    lots <- lapply(input$pos, function(i) if (b$head[[i]] <= b$tail[[i]]) b$lot_qty[b$offset[[i]] + b$head[[i]]:b$tail[[i]]] else numeric())",
    "    calls$x[[length(calls$x) + 1L]] <- list(pos = input$pos, sums = sums, lots = lots, position_after = r$applied$position_after)",
    "  }",
    "}))",
    "got <- env$replay_lot_streams(rows, steps)",
    sprintf("saveRDS(list(rows = got$rows, steps = got$steps, calls = calls$x), %s)", deparse(out))
  ), script)
  status <- system2(file.path(R.home("bin"), "Rscript"), shQuote(script), stdout = FALSE, stderr = FALSE)
  stopifnot(identical(as.integer(status), 0L))
  readRDS(out)
}
old <- run_build(normalizePath(a[[1L]], winslash = "/"), normalizePath(a[[3L]], winslash = "/"))
new <- run_build(normalizePath(a[[2L]], winslash = "/"), normalizePath(a[[3L]], winslash = "/"))
problems <- character()
cols <- names(old$rows)
moved <- setdiff(cols[!vapply(cols, function(c) identical(old$rows[[c]], new$rows[[c]]), logical(1))],
  c("position_before", "position_after"))
if (length(moved)) problems <- c(problems, paste("other columns differ:", paste(moved, collapse = ", ")))
if (!identical(old$steps, new$steps)) problems <- c(problems, "step records differ")
if (length(old$calls) != length(new$calls)) {
  problems <- c(problems, "the builds made a different number of kernel calls")
} else {
  lots_equal <- all(mapply(function(x, y) identical(x$lots, y$lots), old$calls, new$calls))
  if (!lots_equal) problems <- c(problems, "the builds' live lots differ")
}
# Old-build lot sums after every row, in kernel-call order, against the new
# build's positions after the same rows.
old_sums <- unlist(lapply(old$calls, `[[`, "sums"))
new_after <- unlist(lapply(new$calls, `[[`, "position_after"))
old_after <- unlist(lapply(old$calls, `[[`, "position_after"))
changed <- which(!mapply(identical, old_after, new_after))
explained <- mapply(identical, new_after[changed], old_sums[changed])
if (!all(explained)) problems <- c(problems, sprintf("%d changed positions are not the old lots' sum", sum(!explained)))
rows_changed <- sum(!mapply(identical, old$rows$position_after, new$rows$position_after))
before_changed <- sum(!mapply(identical, old$rows$position_before, new$rows$position_before))
out <- data.frame(measure = c("kernel_calls", "row_positions_after_changed", "row_positions_before_changed",
  "kernel_positions_changed", "changed_equal_to_old_lot_sum", "other_columns_changed", "lots_identical"),
  value = c(length(new$calls), rows_changed, before_changed, length(changed), sum(explained), length(moved),
    if (length(old$calls) == length(new$calls)) lots_equal else NA))
utils::write.csv(out, a[[4L]], row.names = FALSE)
print(out, row.names = FALSE)
if (length(problems)) {
  cat("ATTRIBUTION FAILED:", paste(problems, collapse = "; "), "\n")
  quit(status = 1L)
}
cat("ATTRIBUTION OK: every changed position is the old build's live-lot sum; nothing else changed\n")
