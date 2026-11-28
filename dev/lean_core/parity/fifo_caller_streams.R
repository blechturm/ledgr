# The lot kernel's two non-fold production callers as streams (deletion-
# readiness addendum 1, rule 8 "Proof": fifo_check.R extended to the
# opening-import and terminal-disposition streams; Cut 28, LDG-3288 O3).
#
# - opening import: ledgr_lot_book_from_opening(instrument_ids, positions,
#   cost_basis, lots), one call per case (each case is a one-step stream);
# - terminal disposition: ledgr_disposition_post() on a carried state, with
#   kernel fills between posts so lots of several prices, mixed signs and
#   dust are disposed; each step is a post or a fill, from the state the
#   previous step left.
#
# Built and run on the pin library by fifo_pin_capture.R, which records each
# step's resolved arguments and outcome; fifo_parity.R replays the recorded
# arguments on the switched package and requires every outcome identical.
# `ns` is the namespace the streams are built with (the pin's).

fifo_opening_cases <- function(ns) {
  ax <- c("AAA", "BBB", "CCC", "DDD")
  lots <- function(id, qty, price) list(instrument_id = id, qty = qty, price = price)
  big <- function(seed, n = 60L, k = 150L) {
    set.seed(seed)
    ids <- sprintf("I%03d", seq_len(n))
    pick <- sample(ids, k, replace = TRUE)
    q <- ifelse(stats::runif(k) < 0.1, 1e-13 * sample(1:9, k, TRUE), round(stats::runif(k, -40, 40), 3))
    q[q == 0] <- 1
    list(instrument_ids = ids, lots = lots(pick, q, round(stats::runif(k, -20, 400), 4) * (stats::runif(k) < 0.95)))
  }
  list(
    empty_positions = list(instrument_ids = ax),
    empty_axis = list(instrument_ids = character()),
    positions_with_basis = list(instrument_ids = ax, positions = c(AAA = 10, BBB = -5), cost_basis = c(AAA = 12.5, BBB = 30)),
    basis_other_order = list(instrument_ids = ax, positions = c(CCC = 3, AAA = 7.5), cost_basis = c(AAA = 1.25, CCC = 99.125)),
    basis_missing = list(instrument_ids = ax, positions = c(AAA = 10, BBB = 4), cost_basis = c(AAA = 12)),
    unusable_entries = list(instrument_ids = ax, positions = c(AAA = 0, BBB = NA, CCC = 2, DDD = Inf),
                            cost_basis = c(AAA = 1, BBB = 1, CCC = Inf, DDD = 1)),
    unnamed_positions = list(instrument_ids = ax, positions = c(10, 5), cost_basis = c(1, 2)),
    empty_name = list(instrument_ids = ax, positions = stats::setNames(c(1, 2), c("", "BBB")), cost_basis = c(BBB = 3)),
    negative_and_zero_basis = list(instrument_ids = ax, positions = c(AAA = 5, BBB = -2, CCC = 1),
                                   cost_basis = c(AAA = -2.5, BBB = 0, CCC = 1e-300)),
    dust_position = list(instrument_ids = ax, positions = c(AAA = 1e-13, BBB = 2e-300), cost_basis = c(AAA = 10, BBB = 10)),
    outside_axis_position = list(instrument_ids = ax, positions = c(ZZZ = 1), cost_basis = c(ZZZ = 5)),
    lots_given = list(instrument_ids = ax, lots = lots(c("AAA", "AAA", "BBB"), c(5, 3, -2), c(10, 11, 4))),
    lots_override_positions = list(instrument_ids = ax, positions = c(DDD = 50), cost_basis = c(DDD = 2),
                                   lots = lots("CCC", 4, 3.5)),
    lots_empty_uses_positions = list(instrument_ids = ax, positions = c(DDD = 50), cost_basis = c(DDD = 2),
                                     lots = lots(character(), numeric(), numeric())),
    lots_mixed_signs_one_instrument = list(instrument_ids = ax, lots = lots(c("AAA", "AAA", "AAA"), c(5, -3, 2), c(10, 12, 9))),
    lots_offsetting_to_flat = list(instrument_ids = ax, lots = lots(c("BBB", "BBB"), c(4, -4), c(10, 10))),
    lots_character_values = list(instrument_ids = ax, lots = lots(c("AAA", "BBB"), c("7", "x"), c("2.5", "3"))),
    lots_unusable_rows = list(instrument_ids = ax, lots = lots(c("AAA", NA, "", "CCC", "DDD"), c(1, 2, 3, 0, NaN), c(1, 1, 1, 1, 1))),
    lots_outside_axis = list(instrument_ids = ax, lots = lots(c("AAA", "QQQ"), c(1, 2), c(1, 2))),
    lots_many_repeats = list(instrument_ids = ax, lots = lots(rep(c("AAA", "BBB"), 12), rep(c(1.5, -0.25, 3), 8),
                                                               seq(1, 24) * 1.125)),
    lots_large_axis_1 = big(1L),
    lots_large_axis_2 = big(2L),
    lots_large_axis_3 = big(3L))
}

# A recording output handler: the rows ledgr_disposition_post() appends.
fifo_post_handler <- function() {
  h <- new.env(parent = emptyenv())
  h$rows <- list()
  h$append_event_rows <- function(rows) h$rows[[length(h$rows) + 1L]] <- rows
  h
}

# The post's arguments for disposing `ids` of `state` at `price`; the
# provenance columns are fixed strings, the timestamp a fixed instant.
fifo_post_args <- function(ids, price, state, instrument_ids, event_seq, exposure_mark = NULL) {
  n <- length(ids)
  ts <- as.POSIXct("2024-03-05 21:00:00", tz = "UTC")
  a <- list(ids = ids, price = price, source = rep("lifetime_terminal_disposition", n),
            source_fact_id = paste0("fact_", ids), disposition_policy_id = rep("policy_x", n),
            disposition_choice = rep("last_mark", n), disposition_basis = rep("default", n),
            mark_source = rep("close", n), mark_source_ts_utc = rep(ts - 86400, n), mark_age = rep(1L, n),
            ts = ts, run_id = "run_post", event_seq = event_seq, state_value = state, instrument_ids = instrument_ids)
  if (!is.null(exposure_mark)) a$exposure_mark <- exposure_mark
  a
}

# Disposition streams: a start state built by opening import, then steps.
# A step is list(op = "post" | "fill", make = function(state, event_seq)
# returning the call's arguments, or args = <arguments>); the pin side
# resolves `make` on its own state.
fifo_disposition_streams <- function(ns) {
  ax <- c("AAA", "BBB", "CCC", "DDD")
  start <- function(positions, basis, ids = ax, lots = NULL) {
    book <- ns$ledgr_lot_book_from_opening(ids, positions, basis, lots = lots)
    pos <- stats::setNames(book$net_by_inst, ids)
    list(cash = 10000, positions = pos, lot_state = book)
  }
  post <- function(ids, price, exposure_mark = NULL) list(op = "post", make = function(state, seq)
    fifo_post_args(ids, price, state, names(state$positions), seq, exposure_mark))
  post_held <- function(price) list(op = "post", make = function(state, seq) {
    held <- names(state$positions)[state$positions != 0]
    if (!length(held)) held <- names(state$positions)[[1L]]
    fifo_post_args(held, rep_len(price, length(held)), state, names(state$positions), seq)
  })
  fill <- function(pos, side, qty, price, fee = 0) list(op = "fill", args = list(pos = as.integer(pos), side = as.integer(side),
    qty = as.numeric(qty), price = as.numeric(price), fee = fee))
  s <- list()
  s$long_and_short_at_marks <- list(state = start(c(AAA = 10, BBB = -5, CCC = 2), c(AAA = 12.5, BBB = 30, CCC = 7)), steps = list(
    post(c("AAA", "BBB"), c(13.25, 28)),
    post("CCC", 0)))
  s$layered_lots_after_fills <- list(state = start(c(AAA = 10), c(AAA = 10)), steps = list(
    fill(1L, 1L, 5, 11, 0.5), fill(c(1L, 2L), c(1L, 1L), c(2.5, 7), c(12, 3), c(0, 0.1)),
    fill(2L, -1L, 3, 3.5, 0), post_held(10.75)))
  s$reversal_then_dispose <- list(state = start(c(BBB = 4), c(BBB = 20)), steps = list(
    fill(2L, -1L, 10, 19, 0.2), post("BBB", 18.5)))
  s$dust_lot <- list(state = start(c(AAA = 0.1 + 0.2, DDD = 1e-13), c(AAA = 10, DDD = 5)), steps = list(
    fill(1L, -1L, 0.3, 11, 0), post_held(9)))
  s$write_off_and_exposure_mark <- list(state = start(c(AAA = 3, CCC = -7.5), c(AAA = 4, CCC = 2)), steps = list(
    post(c("CCC", "AAA"), c(0, 0), exposure_mark = c(2.5, NA))))
  s$carried_lots_input <- list(state = start(numeric(), numeric(), lots = list(instrument_id = c("AAA", "AAA", "BBB", "AAA"),
    qty = c(5, 3, -2, 1.25), price = c(10, 11, 4, 9.5))), steps = list(post_held(12)))
  # refusals: a flat instrument, an unknown ID, a repeated ID, a negative
  # price (the lot input), positions that disagree with the lots (the lot
  # operation refuses a block that leaves a live lot), an over-close
  s$refuse_flat <- list(state = start(c(AAA = 10), c(AAA = 10)), steps = list(post("BBB", 5), post("AAA", 9)))
  s$refuse_unknown <- list(state = start(c(AAA = 10), c(AAA = 10)), steps = list(post("ZZZ", 5)))
  s$refuse_duplicate <- list(state = start(c(AAA = 10, BBB = 1), c(AAA = 10, BBB = 2)), steps = list(post(c("AAA", "AAA"), c(5, 5))))
  s$refuse_negative_price <- list(state = start(c(AAA = 10), c(AAA = 10)), steps = list(post("AAA", -1)))
  s$refuse_positions_short_of_lots <- list(state = within(start(c(AAA = 10), c(AAA = 10)), positions[["AAA"]] <- 8),
    steps = list(post("AAA", 11)))
  s$refuse_positions_beyond_lots <- list(state = within(start(c(AAA = 10), c(AAA = 10)), positions[["AAA"]] <- 12),
    steps = list(post("AAA", 11)))
  s$refuse_nonfinite <- list(state = start(c(AAA = 1e300), c(AAA = 1)), steps = list(post("AAA", 1e300)))
  for (seed in 1:4) s[[paste0("random_", seed)]] <- local({
    set.seed(100L + seed)
    n <- 6L
    ids <- sprintf("X%02d", seq_len(n))
    st <- start(stats::setNames(round(stats::runif(n, -30, 30), 2), ids), stats::setNames(round(stats::runif(n, 1, 200), 3), ids), ids = ids)
    steps <- lapply(seq_len(40L), function(i) {
      if (stats::runif(1L) < 0.75) {
        m <- sample.int(n, 1L)
        p <- sort(sample.int(n, m))
        fill(p, sample(c(-1L, 1L), m, TRUE), ifelse(stats::runif(m) < 0.1, 1e-13, round(stats::runif(m, 0.01, 25), 4)),
             round(stats::runif(m, 1, 300), 4), round(stats::runif(m, 0, 1), 2) * (stats::runif(m) < 0.4))
      } else {
        k <- sample.int(n, 2L)
        price <- if (stats::runif(1L) < 0.25) c(0, 0) else round(stats::runif(2L, 1, 300), 4)
        list(op = "post", make = function(state, seq) {
          held <- ids[k][state$positions[ids[k]] != 0]
          if (!length(held)) held <- ids[k][[1L]]
          fifo_post_args(held, price[seq_along(held)], state, ids, seq)
        })
      }
    })
    list(state = st, steps = steps)
  })
  s
}

# One disposition-stream step on `state` with namespace `ns`: the outcome
# (the post's result and appended rows, or the fill's kernel result, or the
# refusal's class and message) and the state the next step starts from.
fifo_disposition_step <- function(ns, op, args, state, outcome) {
  if (identical(op, "fill")) {
    got <- outcome(ns$ledgr_lot_fill(state$lot_state, args$pos, args$side, args$qty, args$price, args$fee))
    if (is.null(got$class)) {
      state$lot_state <- got$book
      state$positions[] <- got$book$net_by_inst
      state$cash <- state$cash - sum(args$side * args$qty * args$price) - sum(rep_len(args$fee, length(args$pos)))
    }
    return(list(outcome = got, state = state))
  }
  h <- fifo_post_handler()
  args$state_value <- state
  got <- outcome(do.call(ns$ledgr_disposition_post, c(args, list(output_handler = h))))
  if (is.null(got$class)) {
    got <- list(result = got, rows = h$rows)
    state <- got$result$state
  }
  list(outcome = got, state = state)
}
