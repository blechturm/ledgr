# R180 identity probe (LDG-3286 correction round 1, review F3), on the installed pin.
# The file helper availability_plan() is run as written and with its closure resolver
# replaced by the package resolver at price_round_digits = 16L, for every call of the
# helper in test-availability-economics.R. The default eight-digit package resolver is
# also run, as the negative control the review found (case 3 changes).
#   Rscript identity_probe.R <repository> <pin library> <out dir>
args <- commandArgs(TRUE)
repo <- args[[1L]]; lib <- args[[2L]]; out <- args[[3L]]
.libPaths(c(lib, .libPaths()))
library(ledgr)
stopifnot(grepl("pin-lib-7f65733f", find.package("ledgr"), fixed = TRUE))
path <- file.path(repo, "tests", "testthat", "test-availability-economics.R")
expr <- parse(path, keep.source = FALSE)
is_def <- function(e) is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("availability_plan"))
helper <- Filter(is_def, expr)
stopifnot(length(helper) == 1L)
eval(helper[[1L]])
original <- availability_plan
swap <- function(e, replacement) {
  if (!is.call(e)) return(e)
  if (!is.null(names(e)) && "cost_resolver" %in% names(e)) e[["cost_resolver"]] <- replacement
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) e[[i]] <- swap(e[[i]], replacement)
  e
}
exact <- original
body(exact) <- swap(body(exact), quote(ledgr:::ledgr_cost_resolver_from_model(ledgr_cost_zero(), price_round_digits = 16L)))
default8 <- original
body(default8) <- swap(body(default8), quote(ledgr:::ledgr_cost_resolver_from_model(ledgr_cost_zero())))
stopifnot(!identical(body(exact), body(original)), !identical(body(default8), body(original)))

# The helper's calls in the file, found by parsing; each must be one of the cases below.
calls <- list()
walk <- function(e) {
  if (!is.call(e)) return(invisible())
  if (identical(e[[1L]], as.name("availability_plan"))) calls[[length(calls) + 1L]] <<- e
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
}
for (e in expr) if (!is_def(e)) walk(e)
found <- vapply(calls, function(x) paste(deparse(x, width.cutoff = 500L), collapse = ""), "")
ids <- c("BUY_EXACT", "SELL", "BUY_EXTRA")
cases <- list(
  quote(availability_plan(ids, c(0, 10, 0), c(10, 0, 1), c(10, 10, 10), cash = 0)),
  quote(availability_plan(rev(ids), c(0, 10, 0), c(1, 0, 10), c(10, 10, 10), cash = 0)),
  quote(availability_plan("BUY_EXACT", 0, 1, 5e-09, cash = 0)),
  quote(availability_plan("BUY_EXACT", 0, 10, 10, cash = 0, blocked = "BUY_EXACT")),
  quote(availability_plan("AAA", -2, -1, 100, cash = 100)))
expected <- vapply(cases, function(x) paste(deparse(x, width.cutoff = 500L), collapse = ""), "")
stopifnot(length(found) == 5L, setequal(found, expected))

run <- function(fn, call) {
  call[[1L]] <- fn
  tryCatch(eval(call), error = identity)
}
res <- do.call(rbind, lapply(seq_along(cases), function(k) {
  o <- run(original, cases[[k]]); x <- run(exact, cases[[k]]); d <- run(default8, cases[[k]])
  data.frame(case = k, call = expected[[k]], original_ok = !inherits(o, "condition"),
    exact16_identical = identical(o, x), default8_identical = identical(o, d),
    original_fills = if (inherits(o, "condition")) NA else length(o$fill$k),
    original_cash = if (inherits(o, "condition")) NA else o$expected_final_cash,
    default8_fills = if (inherits(d, "condition")) NA else length(d$fill$k),
    default8_cash = if (inherits(d, "condition")) NA else d$expected_final_cash)
}))
dir.create(out, showWarnings = FALSE, recursive = TRUE)
utils::write.csv(res, file.path(out, "identity_probe.csv"), row.names = FALSE)
print(res[, -2L])
# Positive: every call succeeds and the 16-digit package resolver gives identical plans.
stopifnot(all(res$original_ok), all(res$exact16_identical))
# Negative control: the default eight-digit resolver changes exactly the 5e-9 boundary call.
stopifnot(identical(which(!res$default8_identical), 3L),
  res$original_fills[[3L]] == 1L, res$default8_fills[[3L]] == 0L)
cat("R180 PASS: five calls identical at price_round_digits = 16L; default 8 digits differs on case 3 only\n")
