# Refusals of test-fold-carrier.R recorded from the pin (capture.R): an
# imported lot book corrupted in one field refuses at fold entry
# (ledgr_carrier_import_state, LTB-0701). Each case builds the opening book
# AAA -1 at 5, CCC 2 at 10 on the axis AAA, BBB, CCC and corrupts it.
carrier_ids <- c("AAA", "BBB", "CCC")
carrier_opening <- function() {
  ledgr:::ledgr_lot_book_from_opening(carrier_ids, c(CCC = 2, AAA = -1), c(CCC = 10, AAA = 5))
}
carrier_import <- function(book) {
  ledgr:::ledgr_carrier_import_state(list(cash = 100, positions = NULL, lot_state = book), carrier_ids)
}

cases <- list(
  # The first live lot of AAA is not finite.
  dead_live_slot = function() {
    carrier_import(within(carrier_opening(), lot_qty[[offset[[1L]] + head[[1L]]]] <- NA_real_))
  },
  # BBB holds no lot but carries a nonzero net.
  flat_net_nonzero = function() {
    carrier_import(within(carrier_opening(), net_by_inst[[2L]] <- 1e-300))
  },
  # A fourth instrument, off the run axis, holds a bought lot.
  held_off_axis = function() {
    carrier_import(ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book_extend(carrier_opening(), 4L), 4L, 1L, 1, 1)$book)
  }
)
