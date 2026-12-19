# Cut 44, LDG-3353: derives the amended pinned lot-stream rows from the pin
# and the earlier build's live lots.
#
#   Rscript lot_fixture_amend.R <earlier library> <package root> <pinned rows csv> <out csv>
#
# <earlier library> holds the package at eba9e92c, the build before LDG-3353.
# <pinned rows csv> is tests/testthat/fixtures/fold-accounting/lot-stream-rows.csv
# as pinned before the amendment (git show 95b8803e:<that path>). The earlier
# build replays the pinned streams step by step, as the suite's replay helper
# does, and must reproduce every pinned applied cell, step total and refusal.
# Around every kernel call it records, for each row, the left-to-right sum of
# the row's instrument's live lots before and after the call. LDG-3353 makes
# a row's position after that sum after its row; its position before is the
# previous row's derived position after on the same instrument (checked).
# Every position cell whose derived value differs from the pinned value is
# rewritten as %.17g, the file's format; no other byte changes. No build with
# the fix supplies a cell; lot_attribution.R compares the fixed build.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L)
suppressPackageStartupMessages({ library(ledgr, lib.loc = a[[1L]]); library(testthat) })
root <- normalizePath(a[[2L]], winslash = "/")
pinned <- normalizePath(a[[3L]], winslash = "/")
env <- new.env()
sys.source(file.path(root, "tests/testthat/helper-data.R"), envir = env)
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
setwd(old_wd)

# The left-to-right sum of each named instrument's live lots, in FIFO order.
amend_lot_sums <- function(b, pos) {
  vapply(pos, function(i) {
    s <- 0
    if (b$head[[i]] <= b$tail[[i]]) for (k in b$head[[i]]:b$tail[[i]]) s <- s + b$lot_qty[[b$offset[[i]] + k]]
    s
  }, numeric(1))
}
amend_calls <- new.env()
invisible(suppressMessages(trace("ledgr_lot_apply", where = asNamespace("ledgr"), print = FALSE,
  tracer = quote(amend_calls$before <- c(amend_calls$before, amend_lot_sums(book, input$pos))),
  exit = quote({
    r <- returnValue()
    if (is.list(r) && !is.null(r$book)) amend_calls$after <- c(amend_calls$after, amend_lot_sums(r$book, input$pos))
  }))))

applied <- c("close_qty", "open_qty", "realized_close", "realized_delta", "event_realized", "event_cost_basis")
derived <- list(position_before = rows$position_before, position_after = rows$position_after)
for (stream in unique(steps$stream)) {
  book <- ledgr:::ledgr_lot_book(steps$instruments[steps$stream == stream][[1L]])
  last <- numeric(steps$instruments[steps$stream == stream][[1L]])
  for (i in which(steps$stream == stream)) {
    r <- which(rows$stream == stream & rows$step == steps$step[[i]])
    x <- rows[r, ]
    args <- switch(steps$op[[i]],
      fill = list(pos = x$pos, side = x$side, qty = x$qty, price = x$price, fee = x$fee),
      opening = list(pos = x$pos, qty = x$qty, price = x$price),
      disposition = list(pos = x$pos, side = x$side, qty = x$qty, price = x$price,
                         realized_model_pnl = x$realized_model_pnl),
      apply_blocks = list(operation = x$operation, pos = x$pos, side = x$side, qty = x$qty, price = x$price,
                          fee = x$fee, realized_model_pnl = x$realized_model_pnl, new_run = x$new_run))
    fn <- get(paste0("ledgr_lot_", steps$op[[i]]), envir = asNamespace("ledgr"))
    amend_calls$before <- numeric()
    amend_calls$after <- numeric()
    out <- tryCatch(do.call(fn, c(list(book), args)), error = identity)
    if (inherits(out, "error")) {
      if (!identical(c(class(out)[[1L]], conditionMessage(out)),
                     c(steps$refusal_class[[i]], steps$refusal_message[[i]]))) {
        stop("the earlier build does not reproduce the refusal of ", stream, " step ", steps$step[[i]])
      }
      next
    }
    same <- c(vapply(c(applied, "position_before", "position_after"),
                     function(k) identical(out$applied[[k]], rows[[k]][r]), logical(1)),
              identical(c(out$book$total_cost_basis, out$book$realized_pnl, out$book$realized_comp),
                        c(steps$total_cost_basis[[i]], steps$realized_pnl[[i]], steps$realized_comp[[i]])))
    if (!all(same)) stop("the earlier build does not reproduce the pin at ", stream, " step ", steps$step[[i]])
    stopifnot(length(amend_calls$before) == length(r), length(amend_calls$after) == length(r))
    # The derived position before is the previous derived position after.
    for (j in seq_along(r)) {
      stopifnot(identical(amend_calls$before[[j]], last[[x$pos[[j]]]]))
      last[[x$pos[[j]]]] <- amend_calls$after[[j]]
    }
    derived$position_before[r] <- amend_calls$before
    derived$position_after[r] <- amend_calls$after
    book <- out$book
  }
}
invisible(suppressMessages(untrace("ledgr_lot_apply", where = asNamespace("ledgr"))))

raw <- readBin(pinned, "raw", file.info(pinned)$size)
text <- rawToChar(raw)
sep <- if (grepl("\r\n", text, fixed = TRUE)) "\r\n" else "\n"
lines <- strsplit(text, sep, fixed = TRUE)[[1L]]
header <- gsub("\"", "", strsplit(lines[[1L]], ",", fixed = TRUE)[[1L]])
n <- 0L
for (col in c("position_before", "position_after")) {
  j <- match(col, header)
  for (i in which(!mapply(identical, derived[[col]], rows[[col]]))) {
    fields <- strsplit(lines[[i + 1L]], ",", fixed = TRUE)[[1L]]
    stopifnot(as.numeric(gsub("\"", "", fields[[j]])) == rows[[col]][[i]])
    fields[[j]] <- sprintf("\"%.17g\"", derived[[col]][[i]])
    lines[[i + 1L]] <- paste(fields, collapse = ",")
    n <- n + 1L
  }
}
out <- paste(lines, collapse = sep)
if (endsWith(text, sep)) out <- paste0(out, sep)
writeBin(charToRaw(out), a[[4L]])
cat("AMENDED", n, "cells from the earlier build's live lots\n")
