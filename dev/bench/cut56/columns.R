# Pre-cut comparison, installed Cut 55 only. Scratch results stay outside git.
library(ledgr)
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
src <- file.path(here, "../../spikes/sweep_cost")
bench <- here
here <- src
eval(parse(text = readLines(file.path(src, "probe.R"))[5:19]))
stopifnot(!ledgr:::.ledgr_debug)
inputs <- list()
old <- ledgr:::ledgr_sweep_row
capture <- function(...) {
  record <- list(...)
  inputs[[length(inputs)+1L]] <<- record
  old(...)
}
assignInNamespace("ledgr_sweep_row", capture, ns = "ledgr")
# Use the actual mixed-outcome case from the probe, including a failed first row.
text <- readLines(file.path(src, "witness.R"))
repo <- normalizePath(file.path(bench, "../../.."))
eval(parse(text = text[grep("^mixed <-", text):(grep("^for .kind", text)-1L)]))
m <- mixed()
for (kind in c("sweep","walk")) {
  s <- setup(kind)
  v <- work(s, kind, 6L)
  ledgr_snapshot_close(s)
}
assignInNamespace("ledgr_sweep_row", old, ns = "ledgr")
stopifnot(identical(m$status, c("FAILED","INCOMPLETE","DONE")))
inputs[[3]]$final_equity <- -0
inputs[[3]]$warnings <- list(simpleWarning("one"), simpleWarning("two"))
inputs[[3]]$evaluation$affected_instrument_ids <- list(c("BBB","AAA"))
inputs[[3]]$diagnostics <- NULL
ref <- lapply(inputs, function(rec) do.call(old, rec))
# Extract the exact list/cast expressions from the baseline constructor.
expr <- as.list(body(old)[[2]])
stopifnot(identical(expr[[1]], quote(tibble::tibble)), identical(expr[[5]], quote(!!!evaluation)))
record <- old
body(record) <- as.call(c(list(quote(c)), list(as.call(c(list(quote(list)), expr[2:4])),
                  quote(evaluation), as.call(c(list(quote(list)), expr[-(1:5)])))))
plain <- lapply(inputs, function(rec) do.call(record, rec))
# Model explicit typed preallocation by column and indexed writes, no growing vectors.
indexed <- function(rows) {
  n <- length(rows)
  cols <- lapply(seq_along(rows[[1L]]), function(j) {
    first <- rows[[1L]][[j]]
    value <- vector(typeof(first), n)
    for (i in seq_len(n)) value[i] <- unclass(rows[[i]][[j]])
    attributes(value) <- attributes(first)
    value
  })
  names(cols) <- names(rows[[1L]])
  tibble::new_tibble(cols, nrow = n)
}
bulk <- function(rows) tibble::new_tibble(collapse::rowbind(rows, return = "list"), nrow = length(rows))
frames <- function(rows) tibble::as_tibble(collapse::rowbind(lapply(rows, tibble::new_tibble, nrow = 1L)))
for (i in list(1L, 3L, 1:3, 3:1, seq_along(ref), rep(seq_along(ref), length.out = 1000L))) {
  expected <- tibble::as_tibble(do.call(rbind, ref[i]))
  for (fn in list(indexed, bulk, frames)) {
    actual <- fn(plain[i])
    stopifnot(identical(expected, actual, num.eq = FALSE))
  }
}
if (length(args)) saveRDS(list(inputs = inputs, ref = ref), args[1])
print(c(collapse = as.character(packageVersion("collapse")), tibble = as.character(packageVersion("tibble"))))
rows <- rep(plain, length.out = 1000L)
for (fn in c("frames","indexed","bulk")) {
  f <- get(fn)
  clock <- replicate(5, {
    start <- as.double(Sys.time())
    tab <- f(rows)
    as.double(Sys.time()) - start
  })
  path <- tempfile()
  Rprofmem(path, threshold = 0)
  tab <- f(rows)
  Rprofmem(NULL)
  sizes <- suppressWarnings(as.numeric(sub(" .*", "", readLines(path))))
  cat(fn, "median ms", round(1000*median(clock), 3), "profiled bytes", sum(sizes, na.rm = TRUE), "\n")
}
cat("Exact mixed, single, reverse and repeated controls passed\n")
