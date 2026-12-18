# Cut 44, LDG-3345: shows that the comparison can fail. Takes one record
# table, plants one fault at a time in a copy and requires the comparison to
# report it: one price bit, one quantity, one key, and (for the fill-round
# relation) one fee bit and one price that is not the round.
#
#   Rscript check_selftest.R <records csv>
a <- commandArgs(TRUE)
stopifnot(length(a) == 1L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "compare_lib.R"))
base <- read_records(a[[1L]])
flip_last_bit <- function(h) {
  last <- strtoi(substr(h, 16L, 16L), 16L)
  paste0(substr(h, 1L, 15L), sprintf("%x", bitwXor(last, 1L)))
}
first <- function(table, field) which(base$table == table & base$field == field & nzchar(base$bits))[[1L]]
plant <- function(label, edit, detect) {
  x <- edit(base)
  x$id <- paste(x$case, x$lane, x$table, x$key, x$field, sep = "\r")
  found <- detect(x)
  cat(sprintf("%-44s %s\n", label, if (found) "detected" else "NOT DETECTED"))
  found
}
total <- function(x) {
  cmp <- compare_records(base, x)
  sum(cmp$differ) + sum(cmp$only_a) + sum(cmp$only_b)
}
ok <- c(
  plant("no change", function(x) x, function(x) total(x) == 0L),
  plant("one price bit in a ledger event", function(x) {
    i <- first("ledger", "price")
    x$bits[[i]] <- flip_last_bit(x$bits[[i]])
    x
  }, function(x) total(x) == 1L),
  plant("one quantity in a fill", function(x) {
    i <- first("fills", "qty")
    x$bits[[i]] <- flip_last_bit(x$bits[[i]])
    x$value[[i]] <- "changed"
    x
  }, function(x) total(x) == 1L),
  plant("one key of a ledger event", function(x) {
    i <- which(x$table == "ledger")
    k <- x$key[[i[[1L]]]]
    x$key[x$table == "ledger" & x$key == k & x$case == x$case[[i[[1L]]]] & x$lane == x$lane[[i[[1L]]]]] <- paste0(k, "9")
    x
  }, function(x) total(x) > 1L),
  plant("one stored bar bit", function(x) {
    i <- first("bars", "close")
    x$bits[[i]] <- flip_last_bit(x$bits[[i]])
    x
  }, function(x) total(x) == 1L),
  plant("fill relation: one fee bit", function(x) {
    i <- first("ledger", "fee")
    x$bits[[i]] <- flip_last_bit(x$bits[[i]])
    x
  }, function(x) sum(fill_relation(base, x)$fee_differs) == 1L),
  plant("fill relation: a price that is not the round", function(x) {
    i <- first("ledger", "price")
    p <- unbits(x$bits[[i]]) * (1 + 1e-6)
    x$bits[[i]] <- paste(sprintf("%02x", as.integer(writeBin(p, raw(), size = 8L, endian = "big"))), collapse = "")
    x
  }, function(x) sum(fill_relation(x, base)$not_the_round) == 1L))
cat("SELFTEST", if (all(ok)) "OK" else "FAILED", "\n")
quit(status = if (all(ok)) 0L else 1L)
