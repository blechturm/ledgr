# Refusals of test-fold-publication.R recorded from the pin (capture.R).
#
# chunk_*: the production diagnostic writer refuses a chunk size that is not
# one positive integer (ledgr_columnar_diagnostic_writer, LTB-0714).
publication_writer <- function(chunk_rows) {
  sink <- list(write_run_diagnostics = function(rows) invisible(TRUE))
  ledgr:::ledgr_columnar_diagnostic_writer("publication", sink, chunk_rows = chunk_rows)
}

cases <- list(
  chunk_zero = function() publication_writer(0L),
  chunk_negative = function() publication_writer(-1L),
  chunk_fractional = function() publication_writer(1.5),
  chunk_na = function() publication_writer(NA_integer_),
  chunk_infinite = function() publication_writer(Inf),
  chunk_nan = function() publication_writer(NaN),
  chunk_two = function() publication_writer(c(1L, 2L)),
  chunk_text = function() publication_writer("7")
)
