# Differential dispatch cases for the simple lot path (Cut 15, LDG-3223,
# decision 2): constructed books and fill blocks on both sides of the simple
# path's predicate and at its boundaries. Retargeted at the switch (Cut 28,
# LDG-3288 O3; run by LDG-3292): the simple path is ledgr_lot_simple() in
# R/lot-accounting.R, under the merged ledgr_lot_fill().
#
# fifo_simple_case_table(ns) builds the cases (books from `ns`); sourced by
# fifo_pin_capture.R, which records the pin's ledgr_lot_fill() outcome of
# each. Run as a script, it replays the recorded cases on the switched
# package in one debug mode: the result (book and applied rows) or refusal
# (class and message) must be identical to the pin's, and the path taken
# must be the expected one.
#
#   Rscript fifo_simple_cases.R --lib=<installed switched library> --debug=0|1
#     --pin=<fifo_pin_capture.R output> --out=<csv>

fifo_simple_case_table <- function(ns) {
  lots <- function(...) fifo_lots_book(ns, list(...))
  lot <- function(qty, price) list(qty = qty, price = price)
  flat <- list(qty = numeric(), price = numeric())
  # A flat instrument whose segment keeps capacity one (its lot was closed).
  flat_cap1 <- function(book, at) {
    book$lot_qty[book$offset[[at]] + 1L] <- NA_real_
    book$lot_price[book$offset[[at]] + 1L] <- NA_real_
    book$total_cost_basis <- book$total_cost_basis - book$cost_basis_by_inst[[at]]
    book$head[[at]] <- 1L
    book$tail[[at]] <- 0L
    book$net_by_inst[[at]] <- 0
    book$cost_basis_by_inst[[at]] <- 0
    book
  }
  two <- flat_cap1(lots(lot(5, 10), lot(2, 20)), 1L)        # A flat (capacity 1), B long 2 @ 20
  list(
    empty_block = list(book = two, pos = integer(), side = integer(), qty = numeric(), price = numeric(), simple = FALSE),
    open_flat_capacity_one = list(book = two, pos = 1L, side = 1L, qty = 3, price = 11, simple = TRUE),
    open_flat_capacity_zero = list(book = lots(flat, lot(2, 20)), pos = 1L, side = 1L, qty = 3, price = 11, simple = FALSE),
    close_exact_long = list(book = two, pos = 2L, side = -1L, qty = 2, price = 21, simple = TRUE),
    close_exact_short = list(book = lots(lot(-4, 7)), pos = 1L, side = 1L, qty = 4, price = 6.5, simple = TRUE),
    close_partial = list(book = two, pos = 2L, side = -1L, qty = 1, price = 21, simple = FALSE),
    close_through = list(book = two, pos = 2L, side = -1L, qty = 3, price = 21, simple = FALSE),
    add_to_long = list(book = two, pos = 2L, side = 1L, qty = 1, price = 21, simple = FALSE),
    two_live_lots = list(book = lots(list(qty = c(1, 1), price = c(10, 12))), pos = 1L, side = -1L, qty = 1, price = 11,
                         simple = FALSE),
    sell_then_buy = list(book = two, pos = c(2L, 1L), side = c(-1L, 1L), qty = c(2, 3), price = c(21, 11), simple = TRUE),
    buy_then_sell = list(book = two, pos = c(1L, 2L), side = c(1L, -1L), qty = c(3, 2), price = c(11, 21), simple = TRUE),
    one_row_not_simple = list(book = two, pos = c(1L, 2L), side = c(1L, -1L), qty = c(3, 1), price = c(11, 21), simple = FALSE),
    close_one_ulp_short = list(book = lots(lot(1 + 2^-52, 10)), pos = 1L, side = -1L, qty = 1, price = 10, simple = FALSE),
    close_one_ulp_over = list(book = lots(lot(1, 10)), pos = 1L, side = -1L, qty = 1 + 2^-52, price = 10, simple = FALSE),
    basis_dust_snapped = list(book = within(lots(lot(0.1, 0.3)), cost_basis_by_inst <- cost_basis_by_inst + 1e-18),
                              pos = 1L, side = -1L, qty = 0.1, price = 0.3, simple = TRUE),
    fee_on_both = list(book = two, pos = c(2L, 1L), side = c(-1L, 1L), qty = c(2, 3), price = c(21, 11), fee = c(0.5, 0.25),
                       simple = TRUE),
    flat_with_cached_net = list(book = within(two, net_by_inst[[1L]] <- 3), pos = 1L, side = 1L, qty = 1, price = 11,
                                simple = FALSE),
    open_overflow = list(book = two, pos = 1L, side = 1L, qty = 1e300, price = 1e300, simple = FALSE),
    close_overflow = list(book = lots(lot(1e300, 1e300)), pos = 1L, side = -1L, qty = 1e300, price = 1e-300, simple = FALSE),
    invalid_price = list(book = two, pos = 1L, side = 1L, qty = 1, price = 0, simple = NA),
    position_outside_axis = list(book = two, pos = 3L, side = 1L, qty = 1, price = 11, simple = FALSE)
  )
}

if (sys.nframe() == 0L) {
  arg <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)[[1L]])
  lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
  mode <- arg("debug")
  stopifnot(mode %in% c("0", "1"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = mode)
  .libPaths(c(lib, .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  ns <- asNamespace("ledgr")
  if (!identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), normalizePath(file.path(lib, "ledgr"), winslash = "/"))) {
    stop("ledgr loaded from elsewhere", call. = FALSE)
  }
  debug <- get(".ledgr_debug", envir = ns)
  stopifnot(identical(debug, mode == "1"))
  outcome <- function(expr) tryCatch(expr, error = function(e) list(class = class(e), message = conditionMessage(e)))
  rec <- readRDS(arg("pin"))$simple
  rows <- lapply(names(rec), function(id) {
    k <- rec[[id]]
    got <- outcome(ns$ledgr_lot_fill(k$book, k$pos, k$side, k$qty, k$price, k$fee))
    input <- outcome(ns$ledgr_lot_input(1L, k$pos, k$side, k$qty, k$price, k$fee))
    took <- if (!is.null(input$class)) NA else !is.null(ns$ledgr_lot_simple(k$book, input))
    data.frame(case = id, debug = as.integer(debug), simple_expected = k$simple, simple_taken = took,
               pin_refused = !is.null(k$outcome$class), identical = identical(got, k$outcome),
               ok = identical(took, k$simple) && identical(got, k$outcome), stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  utils::write.csv(out, arg("out"), row.names = FALSE)
  print(out, row.names = FALSE)
  if (!all(out$ok)) quit(status = 1L)
}
