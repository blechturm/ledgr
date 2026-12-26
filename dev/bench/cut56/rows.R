# Replay the installed baseline inputs and actual rows, including telemetry.
library(ledgr)
args <- commandArgs(TRUE)
x <- readRDS(args[1])
candidate <- args[2] == "candidate"
rows <- lapply(x$inputs, function(i) do.call(ledgr:::ledgr_sweep_row, i))
exact <- function(a,b) identical(a,b,num.eq = FALSE)
for (j in seq_along(rows)) {
  actual <- if (candidate) rows[[j]] else as.list(rows[[j]])
  stopifnot(length(actual) == 46L, exact(actual, as.list(x$ref[[j]])))
}
for (i in list(1L, 3L, 1:3, 3:1, seq_along(rows), rep(seq_along(rows),length.out = 1000L))) {
  expected <- tibble::as_tibble(do.call(rbind, x$ref[i]))
  actual <- if (candidate) ledgr:::ledgr_sweep_bind(rows[i]) else tibble::as_tibble(do.call(rbind,rows[i]))
  stopifnot(exact(actual,expected), ncol(actual) == 46L,
            all(vapply(names(expected),function(n) exact(actual[[n]],expected[[n]]),logical(1))))
  actual$requested_start_utc <- as.numeric(actual$requested_start_utc)
  stopifnot(!exact(actual,expected))
}
cat("ROW AND TABLE PASS\n")
