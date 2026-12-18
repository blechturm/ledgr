# Cut 44, LDG-3348: compares a sizing rule with the oracle's case tables,
# bit for bit.
#
#   Rscript sizing_check.R <oracle dir> <variant> [<frozen table csv>]
#   Rscript sizing_check.R <oracle dir> product <library> [<frozen table csv>]
#
# <variant> is one of the rules of sizing_candidates.R (exact, quotient,
# one_neighbour, no_upper_bound, nominal_increment). `product` takes the
# rule from an installed ledgr instead (its internal ledgr_step_size()).
# Compared: the budget table (weighted rule, digits 1 to 7; the whole-unit
# rows against floor(A / P)) and the add table. With a frozen table only
# that table is compared. An oracle status other than ok is a refusal.
# Prints the number of cases and of differences per table and exits 1 when
# any case differs.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 2L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
variant <- a[[2L]]
if (identical(variant, "product")) {
  .libPaths(c(a[[3L]], .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  kernel <- get("ledgr_step_size", envir = asNamespace("ledgr"))
  rule <- function(budget, price, digits, holding = NULL) kernel(budget, price, digits, holding)
  frozen <- if (length(a) >= 4L) a[[4L]] else NULL
} else {
  source(file.path(here, "sizing_candidates.R"))
  rule <- function(budget, price, digits, holding = NULL) step_size(budget, price, digits, holding, variant = variant)
  frozen <- if (length(a) >= 3L) a[[3L]] else NULL
}
unhex <- function(h) {
  out <- rep(NA_real_, length(h))
  ok <- nzchar(h)
  if (any(ok)) {
    bytes <- as.raw(strtoi(unlist(lapply(h[ok], function(s) substring(s, seq(1L, 15L, 2L), seq(2L, 16L, 2L)))), 16L))
    out[ok] <- readBin(bytes, "double", n = sum(ok), size = 8L, endian = "big")
  }
  out
}
hex <- function(x) {
  m <- matrix(sprintf("%02x", as.integer(writeBin(as.numeric(x), raw(), size = 8L, endian = "big"))), nrow = 8L)
  do.call(paste0, lapply(1:8, function(i) m[i, ]))
}
read <- function(path) utils::read.csv(path, colClasses = "character", na.strings = character())
compare <- function(label, digits, budget, price, holding, status, target) {
  refused <- status != "ok"
  got <- rule(unhex(budget), unhex(price), as.integer(digits), if (is.null(holding)) NULL else unhex(holding))
  got_target <- ifelse(got$refuse, "", hex(got$value))
  bad <- got$refuse != refused | (!refused & got_target != target)
  cat(sprintf("%-22s cases %6d, differing %5d (refusal %d, value %d)%s\n", label, length(bad), sum(bad),
    sum(got$refuse != refused), sum(got$refuse == refused & !refused & got_target != target),
    if (is.null(attr(got, "searched"))) "" else sprintf(", searched %d", attr(got, "searched"))))
  sum(bad)
}
bad <- 0L
if (is.null(frozen)) {
  budget <- read(file.path(a[[1L]], "budget_cases.csv"))
  d <- suppressWarnings(as.numeric(budget$decimals))
  step <- !is.na(d) & d %in% 1:7
  bad <- bad + with(budget[step, ], compare("weighted", decimals, budget, price, NULL, status, target))
  # The whole-unit rows: today's floor of the quotient, as a control.
  whole <- which(!is.na(d) & d == 0 & budget$status == "ok")
  q <- unhex(budget$budget[whole]) / unhex(budget$price[whole])
  legacy <- ifelse(unhex(budget$budget[whole]) == 0, unhex(budget$budget[whole]), floor(q))
  n_whole <- sum(hex(legacy) != budget$target[whole])
  cat(sprintf("%-22s cases %6d, differing %5d\n", "whole units (floor)", length(whole), n_whole))
  bad <- bad + n_whole
  add <- read(file.path(a[[1L]], "add_cases.csv"))
  d <- suppressWarnings(as.numeric(add$decimals))
  step <- !is.na(d) & d %in% 1:7
  bad <- bad + with(add[step, ], compare("add_value", decimals, budget, price, holding, status, target))
} else {
  f <- read(frozen)
  w <- f$rule == "weighted"
  bad <- bad + with(f[w, ], compare("frozen weighted", decimals, budget, price, NULL, status, target))
  bad <- bad + with(f[!w, ], compare("frozen add_value", decimals, budget, price, holding, status, target))
}
cat("SIZING CHECK", variant, if (bad == 0L) "EQUAL" else "DIFFERS", "\n")
quit(status = if (bad == 0L) 0L else 1L)
