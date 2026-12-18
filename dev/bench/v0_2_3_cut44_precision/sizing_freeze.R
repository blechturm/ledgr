# Cut 44, LDG-3348: selects the frozen table of detecting cases for the
# suite from the oracle's case tables.
#
#   Rscript sizing_freeze.R <oracle dir> <out csv>
#
# The table is plain data: rule (weighted or add_value), the oracle's case
# family, digits, budget, price, holding, status and target, doubles as
# their sixteen hexadecimal digits. Selection, all in file order and
# without any random draw:
#   - the named witnesses and every invalid row of digits 1 to 7;
#   - per planted fault of sizing_candidates.R, per rule and per digit count,
#     the first eight rows the fault gets wrong;
#   - per rule and digit count the first four zero-budget rows, the first
#     four range refusals and the first four underflow rows;
#   - every 400th remaining row.
# The expected values are the oracle's; the candidates only choose rows.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "sizing_candidates.R"))
unhex <- function(h) {
  bytes <- as.raw(strtoi(unlist(lapply(h, function(s) substring(s, seq(1L, 15L, 2L), seq(2L, 16L, 2L)))), 16L))
  readBin(bytes, "double", n = length(h), size = 8L, endian = "big")
}
hex <- function(x) {
  m <- matrix(sprintf("%02x", as.integer(writeBin(as.numeric(x), raw(), size = 8L, endian = "big"))), nrow = 8L)
  do.call(paste0, lapply(1:8, function(i) m[i, ]))
}
read <- function(name) utils::read.csv(file.path(a[[1L]], name), colClasses = "character", na.strings = character())
budget <- read("budget_cases.csv")
add <- read("add_cases.csv")
tables <- list(
  weighted = data.frame(rule = "weighted", case = budget$case, decimals = budget$decimals, budget = budget$budget,
    price = budget$price, holding = "", status = budget$status, target = budget$target, stringsAsFactors = FALSE),
  add_value = data.frame(rule = "add_value", case = add$case, decimals = add$decimals, budget = add$budget,
    price = add$price, holding = add$holding, status = add$status, target = add$target, stringsAsFactors = FALSE))
variants <- c("quotient", "one_neighbour", "no_upper_bound", "nominal_increment")
picked <- lapply(tables, function(x) {
  d <- suppressWarnings(as.numeric(x$decimals))
  x <- x[!is.na(d) & d %in% 1:7, ]
  d <- as.integer(x$decimals)
  keep <- x$case %in% c("quotient_overshoot", "quotient_undershoot", "ordinary_exact_fit", "named_witness", "invalid")
  first <- function(flag, n) {
    for (digits in 1:7) {
      i <- which(flag & d == digits)
      keep[utils::head(i, n)] <<- TRUE
    }
  }
  refused <- x$status != "ok"
  holding <- if (identical(x$rule[[1L]], "add_value")) unhex(x$holding) else NULL
  for (v in variants) {
    got <- step_size(unhex(x$budget), unhex(x$price), d, holding, variant = v)
    wrong <- got$refuse != refused | (!refused & ifelse(got$refuse, "", hex(got$value)) != x$target)
    first(wrong, 8L)
  }
  first(x$case == "zero_budget", 4L)
  first(x$status == "range", 4L)
  first(x$case == "underflow_plateaus", 4L)
  rest <- which(!keep)
  keep[rest[seq(1L, length(rest), by = 400L)]] <- TRUE
  x[keep, ]
})
out <- do.call(rbind, picked)
out <- out[!duplicated(out), ]
rownames(out) <- NULL
utils::write.csv(out, a[[2L]], row.names = FALSE, quote = TRUE)
print(table(out$rule, out$status))
cat("FROZEN rows", nrow(out), "\n")
