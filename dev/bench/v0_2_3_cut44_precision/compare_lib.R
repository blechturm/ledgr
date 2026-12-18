# Cut 44, LDG-3345: the comparison of two record tables written by
# run_cases.R. Sourced by check_cases.R and check_selftest.R.

read_records <- function(path) {
  x <- utils::read.csv(path, colClasses = "character", na.strings = character(), fileEncoding = "UTF-8")
  stopifnot(identical(names(x), c("case", "lane", "table", "key", "field", "value", "bits")))
  id <- paste(x$case, x$lane, x$table, x$key, x$field, sep = "\r")
  stopifnot(!anyDuplicated(id))
  x$id <- id
  x
}

# Cell-by-cell comparison. Returns one row per (case, lane, table) with the
# number of cells, differing cells and cells present on one side only.
compare_records <- function(a, b) {
  ids <- union(a$id, b$id)
  ia <- match(ids, a$id)
  ib <- match(ids, b$id)
  src <- ifelse(is.na(ia), ib, ia)
  from <- ifelse(is.na(ia), "b", "a")
  pick <- function(col) ifelse(from == "a", a[[col]][src], b[[col]][src])
  both <- !is.na(ia) & !is.na(ib)
  differ <- both & (a$value[ia] != b$value[ib] | a$bits[ia] != b$bits[ib])
  group <- paste(pick("case"), pick("lane"), pick("table"), sep = " / ")
  out <- data.frame(
    group = sort(unique(group)), stringsAsFactors = FALSE)
  count <- function(flag) as.integer(tapply(flag, group, sum)[out$group])
  out$cells <- count(rep(TRUE, length(ids)))
  out$differ <- count(differ)
  out$only_a <- count(is.na(ib))
  out$only_b <- count(is.na(ia))
  attr(out, "cells") <- data.frame(id = ids, case = pick("case"), lane = pick("lane"), table = pick("table"),
    key = pick("key"), field = pick("field"), a = a$value[ia], b = b$value[ib],
    a_bits = a$bits[ia], b_bits = b$bits[ib], differ = differ, stringsAsFactors = FALSE)
  out
}

unbits <- function(h) {
  vapply(h, function(s) {
    readBin(as.raw(strtoi(substring(s, seq(1L, 15L, 2L), seq(2L, 16L, 2L)), 16L)), "double", size = 8L, endian = "big")
  }, numeric(1), USE.NAMES = FALSE)
}

# What a lane stored against the raw doubles it was given, per (lane, field):
# how many stored cells equal the input bit for bit, how many equal its
# eight-decimal round bit for bit, and how many are neither. Only rows that
# were stored are counted (a quarantined or refused row has no stored cell).
stored_relation <- function(x) {
  cell <- function(table) {
    y <- x[x$table == table & x$field %in% c("open", "high", "low", "close", "volume"), ]
    stats::setNames(y$bits, paste(y$case, y$lane, y$key, y$field, sep = "\r"))
  }
  input <- cell("input")
  bars <- cell("bars")
  keys <- intersect(names(bars), names(input))
  parts <- strsplit(keys, "\r", fixed = TRUE)
  lane <- vapply(parts, `[[`, "", 2L)
  field <- ifelse(vapply(parts, `[[`, "", 4L) == "volume", "volume", "ohlc")
  given <- unbits(input[keys])
  stored <- bars[keys]
  as_bits <- function(v) {
    m <- matrix(sprintf("%02x", as.integer(writeBin(as.numeric(v), raw(), size = 8L, endian = "big"))), nrow = 8L)
    do.call(paste0, lapply(1:8, function(i) m[i, ]))
  }
  exact <- stored == input[keys]
  rounded <- stored == as_bits(round(given, 8L))
  group <- paste(lane, field, sep = " / ")
  out <- data.frame(group = sort(unique(group)), stringsAsFactors = FALSE)
  count <- function(flag) as.integer(tapply(flag, group, sum)[out$group])
  out$stored <- count(rep(TRUE, length(keys)))
  out$equals_input <- count(exact)
  out$equals_round8 <- count(rounded)
  out$round_changes_value <- count(as_bits(round(given, 8L)) != input[keys])
  out$neither <- count(!exact & !rounded)
  out
}

# The fill-round relation of Cut 44 decision (13), on two record tables whose
# stored bars are equal (baseline against fill, or import against both). For
# every ledger event present in both with equal side and quantity: the fee is
# equal bit for bit and the old price is the eight-decimal round of the new
# one. Events whose quantity differs are counted apart; they need the cash
# trace. Returns counts per (case, lane).
fill_relation <- function(a, b) {
  wide <- function(x) {
    x <- x[x$table == "ledger" & x$field %in% c("side", "qty", "price", "fee", "instrument_id"), ]
    k <- paste(x$case, x$lane, x$key, sep = "\r")
    f <- function(field, col) {
      y <- x[x$field == field, ]
      stats::setNames(y[[col]], paste(y$case, y$lane, y$key, sep = "\r"))
    }
    list(keys = unique(k), side = f("side", "value"), qty = f("qty", "bits"), price = f("price", "bits"), fee = f("fee", "bits"))
  }
  wa <- wide(a)
  wb <- wide(b)
  keys <- intersect(wa$keys, wb$keys)
  group <- vapply(strsplit(keys, "\r", fixed = TRUE), function(p) paste(p[[1L]], p[[2L]], sep = " / "), character(1))
  same_input <- wa$side[keys] == wb$side[keys] & wa$qty[keys] == wb$qty[keys]
  fee_equal <- wa$fee[keys] == wb$fee[keys]
  old <- unbits(wa$price[keys])
  new <- unbits(wb$price[keys])
  rounds <- round(new, 8L) == old
  price_changed <- wa$price[keys] != wb$price[keys]
  out <- data.frame(group = sort(unique(group)), stringsAsFactors = FALSE)
  count <- function(flag) as.integer(tapply(flag, group, sum)[out$group])
  out$events <- count(rep(TRUE, length(keys)))
  out$same_side_qty <- count(same_input)
  out$price_changed <- count(same_input & price_changed)
  out$fee_differs <- count(same_input & !fee_equal)
  out$not_the_round <- count(same_input & !rounds)
  out$qty_differs <- count(!same_input)
  only <- function(x, y) length(setdiff(x$keys, y$keys))
  attr(out, "events_only_a") <- only(wa, wb)
  attr(out, "events_only_b") <- only(wb, wa)
  out
}
