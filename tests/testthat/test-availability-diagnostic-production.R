diagnostic_production_handler <- function() {
  state <- new.env(parent = emptyenv())
  state$writes <- list()
  list(
    state = state,
    handler = list(
      write_run_diagnostics = function(rows) {
        state$writes[[length(state$writes) + 1L]] <- rows
        invisible(TRUE)
      }
    )
  )
}

# LDG-3168 (ws4a_carrier_design.md Section 5, category 1): the same segment
# becomes a typed block of the pulse staging schema and is drained into the
# writer's block, with the same run, sequence and pulse-time columns.
# LDG-3291 rows R004-R006: ledgr_fold_diagnostic_rows() and
# ledgr_fold_diagnostic_block() are deleted with the old fold; the typed block
# is written literally, with the 22 writer columns and storage types the
# fold's terminal expansion hands to writer$append_block() (the builder of
# dev/lean_core/parity/evidence/ldg3286/reconcile/probes/R004/after_1.R,
# identical() to the pin's block for the four fixture calls).
diagnostic_production_block <- function(n, first_seq = 1L, id_offset = 0L) {
  ts_num <- as.numeric(as.POSIXct("2020-01-02 21:00:00", tz = "UTC"))
  utc <- function(x) .POSIXct(x, tz = "UTC")
  na_num <- rep(NA_real_, n)
  list(
    run_id = rep("diagnostic-production", n),
    diagnostic_seq = as.integer(first_seq) + seq_len(n) - 1L,
    ts_utc = utc(rep(ts_num, n)),
    instrument_id = sprintf("I%02d", id_offset + seq_len(n)),
    stage = rep("decision", n),
    outcome = rep("observed", n),
    reason_code = rep("member_asserted", n),
    reasons = rep("member_asserted", n),
    target = as.numeric(seq_len(n)),
    quantity = na_num,
    price = na_num,
    mark_source = rep("", n),
    mark_age = seq_len(n) - 1L,
    decision_ts_utc = utc(rep(ts_num, n)),
    execution_ts_utc = utc(na_num),
    event_seq = rep(NA_integer_, n),
    target_before_risk = na_num,
    target_after_risk = na_num,
    position_before = na_num,
    position_after = na_num,
    feature_identity_json = rep(NA_character_, n),
    detail_json = rep("{}", n)
  )
}

testthat::test_that("the production diagnostic path defaults to one typed block", {
  sink <- diagnostic_production_handler()
  writer <- ledgr:::ledgr_fold_diagnostic_writer(
    "diagnostic-production",
    sink$handler
  )
  testthat::expect_identical(
    names(writer),
    c(
      "keep", "can_encode", "append_block", "append_implicit",
      "record_coverage", "drain", "release"
    )
  )

  writer$append_block(diagnostic_production_block(2L))
  testthat::expect_length(sink$state$writes, 0L)
  testthat::expect_equal(nrow(writer$drain()), 0L)
  testthat::expect_equal(vapply(sink$state$writes, nrow, integer(1L)), 2L)

})

testthat::test_that("typed diagnostic blocks split across injected chunks", {
  for (capacity in c(7L, 4096L)) {
    sink <- diagnostic_production_handler()
    writer <- ledgr:::ledgr_columnar_diagnostic_writer(
      "diagnostic-production",
      sink$handler,
      chunk_rows = capacity
    )
    block <- diagnostic_production_block(capacity + 3L)
    writer$append_block(block)
    testthat::expect_equal(
      vapply(sink$state$writes, nrow, integer(1)),
      capacity
    )
    tail <- writer$drain()
    testthat::expect_equal(nrow(tail), 0L)
    actual <- do.call(rbind, sink$state$writes)
    expected <- as.data.frame(block, stringsAsFactors = FALSE)
    rownames(actual) <- NULL
    rownames(expected) <- NULL
    testthat::expect_identical(actual, expected)
    testthat::expect_s3_class(actual$ts_utc, "POSIXct")
    testthat::expect_type(actual$diagnostic_seq, "integer")
    testthat::expect_type(actual$target, "double")
    testthat::expect_type(actual$instrument_id, "character")
  }

  for (bad in list(
    0L,
    -1L,
    1.5,
    NA_integer_,
    Inf,
    NaN,
    c(1L, 2L),
    "7"
  )) {
    testthat::expect_error(
      ledgr:::ledgr_columnar_diagnostic_writer(
        "diagnostic-production",
        sink$handler,
        chunk_rows = bad
      ),
      "positive integer",
      class = "ledgr_invalid_args"
    )
  }
})

testthat::test_that("a production block chunk remains available when its append fails", {
  state <- new.env(parent = emptyenv())
  state$fail <- TRUE
  state$writes <- list()
  handler <- list(write_run_diagnostics = function(rows) {
    if (state$fail) {
      state$fail <- FALSE
      stop("injected diagnostic append failure")
    }
    state$writes[[length(state$writes) + 1L]] <- rows
    invisible(TRUE)
  })
  writer <- ledgr:::ledgr_columnar_diagnostic_writer(
    "diagnostic-production",
    handler,
    chunk_rows = 2L
  )
  writer$append_block(diagnostic_production_block(2L))
  testthat::expect_error(
    writer$append_block(diagnostic_production_block(1L, first_seq = 3L, id_offset = 2L)),
    "injected diagnostic append failure"
  )
  writer$append_block(diagnostic_production_block(1L, first_seq = 3L, id_offset = 2L))
  tail <- writer$drain()
  testthat::expect_identical(writer$drain(), tail)
  writer$release()
  testthat::expect_equal(nrow(writer$drain()), 0L)
  actual <- do.call(rbind, state$writes)
  rownames(actual) <- NULL
  testthat::expect_identical(actual$instrument_id, c("I01", "I02", "I03"))
  testthat::expect_identical(actual$diagnostic_seq, 1:3)
})
