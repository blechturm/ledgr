# Cut 44, LDG-3353: writes the amended pinned lot-stream rows from the pin.
#
#   Rscript lot_fixture_amend.R <library> <package root> <pinned rows csv> <out csv>
#
# <pinned rows csv> is tests/testthat/fixtures/fold-accounting/lot-stream-rows.csv
# as pinned before the amendment (git show 95b8803e:<that path>). The build in
# <library> replays the pinned streams with the suite's replay helper; every
# position_before or position_after cell whose replayed value differs from
# the pinned value is rewritten as %.17g, the file's format, and no other
# byte changes. Refuses if any other column differs. lot_attribution.R then
# shows each rewritten position is the earlier build's live-lot sum.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L)
suppressPackageStartupMessages({ library(ledgr, lib.loc = a[[1L]]); library(testthat) })
root <- normalizePath(a[[2L]], winslash = "/")
pinned <- normalizePath(a[[3L]], winslash = "/")
env <- new.env()
sys.source(file.path(root, "tests/testthat/helper-data.R"), envir = env)
for (e in parse(file.path(root, "tests/testthat/test-fold-accounting.R"))) {
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.call(e[[3L]]) &&
      identical(e[[3L]][[1L]], as.name("function"))) eval(e, env)
}
read_rows <- function(path) {
  x <- utils::read.csv(path, colClasses = "character", na.strings = "NA", fileEncoding = "UTF-8")
  num <- c("qty", "price", "fee", "realized_model_pnl", "position_before", "position_after", "close_qty",
           "open_qty", "realized_close", "realized_delta", "event_realized", "event_cost_basis",
           "leg_close_fee", "leg_open_fee")
  for (col in num) x[[col]] <- as.numeric(x[[col]])
  for (col in c("step", "row", "operation", "pos", "side")) x[[col]] <- as.integer(x[[col]])
  x$new_run <- as.logical(x$new_run)
  x
}
rows <- read_rows(pinned)
old_wd <- setwd(root)
steps <- env$fixture_table("fold-accounting", "lot-stream-steps.csv",
  numeric = c("total_cost_basis", "realized_pnl", "realized_comp"), integer = c("instruments", "step"),
  na = c("total_cost_basis", "realized_pnl", "realized_comp", "refusal_class", "refusal_message"))
got <- env$replay_lot_streams(rows, steps)
setwd(old_wd)
others <- setdiff(names(rows), c("position_before", "position_after"))
moved <- others[!vapply(others, function(c) identical(got$rows[[c]], rows[[c]]), logical(1))]
if (length(moved)) stop("columns other than positions differ: ", paste(moved, collapse = ", "))
raw <- readBin(pinned, "raw", file.info(pinned)$size)
text <- rawToChar(raw)
sep <- if (grepl("\r\n", text, fixed = TRUE)) "\r\n" else "\n"
lines <- strsplit(text, sep, fixed = TRUE)[[1L]]
header <- gsub("\"", "", strsplit(lines[[1L]], ",", fixed = TRUE)[[1L]])
n <- 0L
for (col in c("position_before", "position_after")) {
  j <- match(col, header)
  for (i in which(!mapply(identical, got$rows[[col]], rows[[col]]))) {
    fields <- strsplit(lines[[i + 1L]], ",", fixed = TRUE)[[1L]]
    stopifnot(as.numeric(gsub("\"", "", fields[[j]])) == rows[[col]][[i]])
    fields[[j]] <- sprintf("\"%.17g\"", got$rows[[col]][[i]])
    lines[[i + 1L]] <- paste(fields, collapse = ",")
    n <- n + 1L
  }
}
out <- paste(lines, collapse = sep)
if (endsWith(text, sep)) out <- paste0(out, sep)
writeBin(charToRaw(out), a[[4L]])
cat("AMENDED", n, "cells\n")
