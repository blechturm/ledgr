# The typed lot book and its one FIFO implementation.
#
# Carrier contract: inst/design/rfc/rfc_typed_fold_carrier_v0_2_3_synthesis.md
# Section 4, groups "book", "lot input" and "applied row"; the operations are
# Section 3.4. Every consumer (fold, replay, readers, opening publication,
# walk-forward carry, dispositions, terminal recovery, the handler's accounting
# fact and the compiled boundary) uses these functions; there is no second
# FIFO. Instruments are integer positions on the book's axis (the run axis
# inside the fold). ID-to-position conversion happens only in the named
# boundary helpers that build books from openings or ledger events.
#
# Book layout: flat segments. Instrument i owns the slots
# offset[i] + 1 .. offset[i] + capacity[i] of lot_qty and lot_price; its live
# FIFO lots are the segment slots head[i] .. tail[i] (empty: head 1, tail 0).
# Dead and unused slots hold NA. net_by_inst and cost_basis_by_inst are cached
# lot-derived aggregates maintained by the operations, never recomputed by a
# reduction. The kernel copies on modify; no book column is written by
# reference (decision 7).

# Lot input operation codes. They equal the prepared accounting-event codes of
# ledgr_prepare_accounting_events() (1 FILL, 3 opening CASHFLOW, 4
# DISPOSITION), so replay passes its operation column through unchanged.
.ledgr_lot_fill <- 1L
.ledgr_lot_opening <- 3L
.ledgr_lot_disposition <- 4L

ledgr_lot_book <- function(n = 0L) {
  n <- as.integer(n)
  list(
    offset = integer(n),
    capacity = integer(n),
    head = rep(1L, n),
    tail = integer(n),
    lot_qty = numeric(),
    lot_price = numeric(),
    net_by_inst = numeric(n),
    cost_basis_by_inst = numeric(n),
    total_cost_basis = 0,
    realized_pnl = 0,
    realized_comp = 0
  )
}

.ledgr_lot_book_fields <- c(
  "offset", "capacity", "head", "tail", "lot_qty", "lot_price",
  "net_by_inst", "cost_basis_by_inst", "total_cost_basis", "realized_pnl",
  "realized_comp"
)

# V-book: the first violated rule of the book group, or NULL. Types, exact
# lengths, disjoint prefix segments, live bounds, finite live and NA dead
# slots, and lot-derived aggregates.
#
# How the cached aggregates are derived decides what can be checked. An
# opening adds its quantity to the net and quantity times basis to the cost
# basis, so a book built by openings alone (`reduction = TRUE`) caches the
# left-to-right sums of its live lots in FIFO order, and the same additions
# repeated here are equal exactly. A fill or disposition that consumes lots
# takes its net from the live lots it leaves, the same left-to-right sum
# (Cut 44, LDG-3353; before, the net was updated as (net - consumed lot) +
# remainder and carried its rounding over the instrument's history). Its cost
# basis is still updated by its consumed and appended amounts, which round
# along the history, so books reached by transitions (`reduction = FALSE`)
# are checked only where the arithmetic is exact: a flat instrument's net is
# 0. Transitions are checked where they happen (V-applied-row).
ledgr_lot_book_problem <- function(book, n = NULL, reduction = TRUE) {
  if (!is.list(book) || !identical(names(book), .ledgr_lot_book_fields)) {
    return("the book does not have exactly the typed book fields")
  }
  axis <- list(book$offset, book$capacity, book$head, book$tail)
  if (!all(vapply(axis, is.integer, logical(1))) ||
      !is.double(book$lot_qty) || !is.double(book$lot_price) ||
      !is.double(book$net_by_inst) || !is.double(book$cost_basis_by_inst)) {
    return("a book column has the wrong storage type")
  }
  totals <- list(book$total_cost_basis, book$realized_pnl, book$realized_comp)
  if (!all(vapply(totals, function(v) {
    is.double(v) && length(v) == 1L && is.finite(v)
  }, logical(1)))) {
    return("book totals must be finite double scalars")
  }
  size <- length(book$offset)
  if (!is.null(n) && size != n) return("the book axis does not match the run axis")
  if (any(lengths(axis) != size) || length(book$net_by_inst) != size ||
      length(book$cost_basis_by_inst) != size) {
    return("book axis columns have unequal lengths")
  }
  if (anyNA(book$capacity) || any(book$capacity < 0L) ||
      length(book$lot_qty) != sum(as.numeric(book$capacity)) ||
      length(book$lot_price) != length(book$lot_qty)) {
    return("book slot columns do not match the segment capacities")
  }
  # Segments are disjoint and laid out in axis order from slot 1.
  if (size > 0L && !identical(book$offset, c(0L, cumsum(book$capacity)[-size]))) {
    return("book segments are not disjoint prefix segments")
  }
  if (anyNA(book$head) || anyNA(book$tail) || any(book$head < 1L) ||
      any(book$tail > book$capacity) || any(book$head > book$tail + 1L)) {
    return("book live bounds are outside their segments")
  }
  live_n <- book$tail - book$head + 1L
  if (any(live_n == 0L & (book$head != 1L | book$tail != 0L))) {
    return("an empty segment must have head 1 and tail 0")
  }
  live <- ledgr_lot_book_live(book)
  dead <- rep(TRUE, length(book$lot_qty))
  dead[live$slot] <- FALSE
  if (!all(is.finite(live$qty)) || !all(is.finite(live$price)) ||
      !all(is.na(book$lot_qty[dead])) || !all(is.na(book$lot_price[dead]))) {
    return("live lots must be finite and dead slots NA")
  }
  if (!all(is.finite(book$net_by_inst)) || !all(is.finite(book$cost_basis_by_inst))) {
    return("book aggregates must be finite")
  }
  if (any(book$net_by_inst[live_n == 0L] != 0)) {
    return("a cached net position is not derived from its live lots")
  }
  if (isTRUE(reduction)) {
    net <- numeric(size)
    basis <- numeric(size)
    # FIFO depth iteration, vectorized across instruments.
    for (k in seq_len(max(0L, live_n))) {
      i <- which(live_n >= k)
      slot <- book$offset[i] + book$head[i] + k - 1L
      net[i] <- net[i] + book$lot_qty[slot]
      basis[i] <- basis[i] + book$lot_qty[slot] * book$lot_price[slot]
    }
    if (any(net != book$net_by_inst)) {
      return("a cached net position is not derived from its live lots")
    }
    if (any(basis != book$cost_basis_by_inst)) {
      return("a cached cost basis is not derived from its live lots")
    }
  }
  NULL
}

ledgr_lot_book_validate <- function(book, n = NULL, reduction = TRUE) {
  problem <- ledgr_lot_book_problem(book, n, reduction)
  if (!is.null(problem)) {
    rlang::abort(
      paste0("Invalid typed lot book: ", problem, "."),
      class = c("ledgr_lot_state_invariant", "ledgr_invalid_state")
    )
  }
  invisible(book)
}

# Appends empty instruments at the end of the axis. Used where a book's axis
# is a prefix of a longer one (a chunked or seeded replay meeting new IDs).
ledgr_lot_book_extend <- function(book, n) {
  size <- length(book$offset)
  if (n < size) {
    rlang::abort(
      "A lot book axis cannot shrink.",
      class = c("ledgr_lot_state_invariant", "ledgr_invalid_state")
    )
  }
  if (n == size) return(book)
  added <- n - size
  book$offset <- c(book$offset, rep(length(book$lot_qty), added))
  book$capacity <- c(book$capacity, integer(added))
  book$head <- c(book$head, rep(1L, added))
  book$tail <- c(book$tail, integer(added))
  book$net_by_inst <- c(book$net_by_inst, numeric(added))
  book$cost_basis_by_inst <- c(book$cost_basis_by_inst, numeric(added))
  book
}

# Keeps the first n axis entries. A replay book's axis starts with the run's
# instrument IDs; any further entry must hold nothing, so truncating it
# changes no aggregate.
ledgr_lot_book_restrict <- function(book, n) {
  size <- length(book$offset)
  if (size == n) return(book)
  extra <- seq_len(size)[seq_len(size) > n]
  if (size < n || any(book$tail[extra] >= book$head[extra]) ||
      any(book$net_by_inst[extra] != 0) || any(book$cost_basis_by_inst[extra] != 0)) {
    rlang::abort(
      "A lot book does not fit the run's instrument axis.",
      class = c("ledgr_lot_state_invariant", "ledgr_invalid_state")
    )
  }
  keep <- seq_len(n)
  slots <- sum(book$capacity[keep])
  book$offset <- book$offset[keep]
  book$capacity <- book$capacity[keep]
  book$head <- book$head[keep]
  book$tail <- book$tail[keep]
  book$lot_qty <- book$lot_qty[seq_len(slots)]
  book$lot_price <- book$lot_price[seq_len(slots)]
  book$net_by_inst <- book$net_by_inst[keep]
  book$cost_basis_by_inst <- book$cost_basis_by_inst[keep]
  book
}

ledgr_lot_book_live_count <- function(book, pos = seq_along(book$offset)) {
  pmax(0L, book$tail[pos] - book$head[pos] + 1L)
}

# Live lots of the axis positions `pos`, in the order of `pos` and FIFO order
# within each, gathered by slot index.
ledgr_lot_book_live <- function(book, pos = seq_along(book$offset)) {
  pos <- as.integer(pos)
  count <- ledgr_lot_book_live_count(book, pos)
  owner <- rep.int(pos, count)
  # The k-th live lot of instrument i sits at offset[i] + head[i] + k - 1.
  slot <- book$offset[owner] + book$head[owner] + sequence(count) - 1L
  list(pos = owner, slot = slot, qty = book$lot_qty[slot], price = book$lot_price[slot])
}


# The canonical leg-fee split of each fill row: the closing leg takes the fee
# in proportion to its quantity, the opening leg the rest; a row with no
# positive finite quantity splits nothing.
ledgr_fill_leg_fees <- function(fee, close_qty, open_qty) {
  fee <- as.numeric(fee)
  close_qty <- as.numeric(close_qty)
  open_qty <- as.numeric(open_qty)
  total_qty <- close_qty + open_qty
  split <- is.finite(total_qty) & total_qty > 0
  close_fee <- numeric(length(fee))
  open_fee <- numeric(length(fee))
  closing <- split & close_qty > 0
  close_fee[closing] <- fee[closing] * close_qty[closing] / total_qty[closing]
  opening <- split & open_qty > 0
  open_fee[opening] <- fee[opening] - close_fee[opening]
  list(close = close_fee, open = open_fee)
}

# Cash after each effect, added in event order. cumsum() accumulates in long
# double and can differ in the last bit, so this ordered scan stays scalar.
# It applies effects that were already computed; the lot kernel computes no
# cash.
ledgr_cash_scan <- function(cash, effects) {
  cash <- as.numeric(cash)
  out <- numeric(length(effects))
  for (i in seq_along(effects)) {
    cash <- cash + effects[[i]]
    out[[i]] <- cash
  }
  out
}

# Side tokens to carrier sides: BUY +1, SELL -1, anything else NA.
ledgr_lot_side <- function(side) {
  c(1L, -1L)[match(toupper(as.character(side)), c("BUY", "SELL"))]
}


# V-applied-row: per-event facts of one kernel call, actual positions from
# lots. Openings close and open nothing; a fill or disposition splits its
# quantity into a closing and an opening part. `lots`, which the kernel always
# supplies, holds each row's FIFO step count and the sign of its head lot
# before and after the operation (0 when flat).
#
# The split is checked against the lots, before and after: a row closes iff
# its head lot opposed it before, and opens iff it appended a lot, after which
# its head lot is on its own side. The sum of the parts misses the quantity only by rounding and
# one dust snap: the k FIFO steps add each take to close_qty and subtract it
# from the remainder (each rounding at most eps/2 of a value no larger than
# the quantity), and a snapped remainder is at most eps * max(1, quantity).
# Twice that, 2 * (k + 1) * eps * max(1, quantity), is the allowance.
ledgr_lot_applied <- function(input,
                              position_before,
                              position_after,
                              close_qty,
                              open_qty,
                              realized_close,
                              realized_delta,
                              event_realized,
                              event_cost_basis,
                              lots = NULL) {
  out <- list(
    position_before = position_before,
    position_after = position_after,
    close_qty = close_qty,
    open_qty = open_qty,
    realized_close = realized_close,
    realized_delta = realized_delta,
    event_realized = event_realized,
    event_cost_basis = event_cost_basis
  )
  m <- length(input$pos)
  opening <- input$operation == .ledgr_lot_opening
  cons <- !opening
  steps <- lots$steps %||% integer(m)
  slack <- 2 * (steps + 1) * .Machine$double.eps * pmax(1, input$qty)
  split <- if (is.null(lots)) {
    TRUE
  } else {
    (close_qty[cons] > 0) == (lots$before[cons] == -input$side[cons]) &
      (open_qty[cons] > 0) == lots$appended[cons] &
      (open_qty[cons] == 0 | lots$after[cons] == input$side[cons])
  }
  if (!all(vapply(out, is.double, logical(1))) || any(lengths(out) != m) ||
      !all(is.finite(unlist(out, use.names = FALSE))) ||
      any(close_qty < 0) || any(open_qty < 0) ||
      any(close_qty[opening] != 0) || any(open_qty[opening] != 0) ||
      any(abs(close_qty + open_qty - input$qty)[cons] > slack[cons]) || !all(split)) {
    rlang::abort(
      "Invalid applied lot rows.",
      class = c("ledgr_lot_state_invariant", "ledgr_invalid_state")
    )
  }
  out
}





# Consecutive conflict-free blocks of a row stream, as block numbers. A block
# ends where `new_run` starts a run or where an instrument repeats within
# its run; rows are never reordered, so repeated openings of one instrument
# stay successive transitions in successive blocks.
ledgr_lot_blocks <- function(pos, new_run) {
  n <- length(pos)
  if (n == 0L) return(integer())
  run <- cumsum(new_run)
  # A within-run repeat: the run number and position pair seen before.
  repeated <- duplicated(as.numeric(run) * (max(pos) + 1) + pos)
  cumsum(new_run | repeated)
}


# Opening and carried-lot import (E boundary): a typed book on the axis
# `instrument_ids`. Carried lots, when given, are the book; otherwise each
# opening position with a cost basis becomes one lot. Entries without a
# usable ID, a nonzero finite quantity or a finite basis carry no lot, as
# before. Repeated carried lots of one instrument stay successive openings.
ledgr_lot_book_from_opening <- function(instrument_ids,
                                        positions = numeric(0),
                                        cost_basis = numeric(0),
                                        lots = NULL) {
  instrument_ids <- as.character(instrument_ids)
  book <- ledgr_lot_book(length(instrument_ids))
  if (!is.null(lots) && length(lots$instrument_id) > 0L) {
    ids <- as.character(lots$instrument_id)
    qty <- suppressWarnings(as.numeric(lots$qty))
    price <- suppressWarnings(as.numeric(lots$price))
  } else {
    if (is.null(positions) || length(positions) == 0L) return(book)
    ids <- names(positions) %||% character(length(positions))
    qty <- suppressWarnings(as.numeric(positions))
    basis_ids <- names(cost_basis) %||% character(length(cost_basis))
    price <- suppressWarnings(as.numeric(cost_basis))[match(ids, basis_ids)]
  }
  usable <- !is.na(ids) & nzchar(ids) & is.finite(qty) & qty != 0 & is.finite(price)
  ids <- ids[usable]
  pos <- match(ids, instrument_ids)
  if (anyNA(pos)) {
    rlang::abort(
      "Opening lots name instruments outside the run's instrument axis.",
      class = c("ledgr_lot_state_invariant", "ledgr_invalid_state")
    )
  }
  book <- ledgr_lot_apply_blocks(
    book, rep(.ledgr_lot_opening, length(pos)), pos, integer(length(pos)),
    qty[usable], price[usable], numeric(length(pos)), rep(NA_real_, length(pos)),
    new_run = c(TRUE, logical(max(0L, length(pos) - 1L)))
  )$book
  # Construction boundary: openings alone built this book, so its net and
  # cost basis are exactly the FIFO-order reductions of its lots.
  ledgr_lot_book_validate(book)
}

# The book after replaying ledger events. Its axis is the prepared axis:
# `instrument_ids` first, then any further ledger IDs.
ledgr_lot_book_from_events <- function(events, instrument_ids = character()) {
  if (is.null(events) || nrow(events) == 0L) {
    ids <- unique(as.character(instrument_ids))
    return(ledgr_lot_book(sum(!is.na(ids) & nzchar(ids))))
  }
  prepared <- ledgr_prepare_accounting_events(events, instrument_ids)
  ledgr_replay_accounting_events(prepared)$lot_state
}

ledgr_lot_book_asof <- function(con, run_id, instrument_ids, ts_utc) {
  rows <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT *
    FROM {run}ledger_events
    WHERE run_id = ? AND ts_utc <= ?
      AND event_type IN ('CASHFLOW', 'DISPOSITION', 'FILL')
    ORDER BY event_seq
    "),
    params = list(run_id, ts_utc)
  )
  ledgr_lot_book_from_events(rows, instrument_ids = instrument_ids)
}

# The FIFO lot kernel: the one R implementation of opening, fill and
# disposition over the typed lot book, for the fold (P4), replay, opening
# import and terminal disposition callers. It is the executable oracle for
# any later compiled kernel.
#
# It keeps the lot accounting behaviour bit for bit: the same floating-point
# operations in the same order, the same refusals in the same order. Its
# boundary validators and condition constructors are ledgr_lot_input,
# ledgr_lot_applied, ledgr_lot_book_problem, ledgr_accounting_event_error
# and ledgr_lot_blocks.
#
# Validation (interface table Section 11):
# - ledgr_lot_input() is the trusted boundary. It keeps the economic input
#   rules in production; shape, type and distinct-position checks run only in
#   debug (LR-18).
# - ledgr_lot_apply() keeps every contracted refusal: position outside the
#   axis, fill overflow, opening through an opposing lot, disposition
#   exhaustion, replay witness, capacity, and a non-finite result from a
#   corrupt book. The applied-row self-check (LR-13) and the book check after
#   the call run only in debug.
#
# Choices that do not change any bit: masked assignment instead of
# ifelse(), the dust tolerance computed with one pmax() (exact for finite
# values, falling back to the row-wise rule otherwise), and the finiteness
# predicates evaluated only when one cheap sum() says some value is not
# finite.
#
# `.ledgr_debug` is the package debug flag, read from LEDGR_INTERNAL_DEBUG
# at load (R/internal-debug.R).

.ledgr_lot_eps <- .Machine$double.eps

# Row-wise dust tolerance: eps * max(1, |a|, |b|, |c|, |d|) per row, where a
# non-finite value counts as 0.
# pmax() of finite values is exact in any order, so the common case is one
# call; only a row with a non-finite value takes the second pass.
ledgr_lot_tol <- function(a, b = 0, c = 0, d = 0) {
  s <- pmax(1, abs(a), abs(b), abs(c), abs(d))
  if (is.finite(sum(s))) return(.ledgr_lot_eps * s)
  fin <- function(v) {
    v <- abs(v)
    v[!is.finite(v)] <- 0
    v
  }
  .ledgr_lot_eps * pmax(1, fin(a), fin(b), fin(c), fin(d))
}

# The sign of each row's head lot (0 when the row's segment is empty).
# Debug only: it feeds the applied-row self-check.
ledgr_lot_head_sign <- function(q, off, pos, head, tail) {
  s <- numeric(length(pos))
  held <- which(head <= tail)
  s[held] <- sign(q[off[pos[held]] + head[held]])
  s
}

ledgr_invalid_input <- function() {
  rlang::abort("Invalid fill input for lot accounting.", class = "ledgr_invalid_lot_fill")
}

ledgr_state_invariant <- function(message) {
  rlang::abort(message, class = c("ledgr_lot_state_invariant", "ledgr_invalid_state"))
}

# Lot input for one operation (deletion-readiness addendum 1 rule 8): the
# merged boundary. Production checks the economic rules of each operation;
# debug first runs the full input contract (shape, type and distinct-position
# checks, then the economic rules), with the same class and message (LR-18).
# Returns the input list: operation, fee and the two witnesses recycled to
# the rows.
ledgr_lot_input <- function(operation, pos, side, qty, price, fee = 0,
                           position_before = NA_real_, realized_model_pnl = NA_real_) {
  if (.ledgr_debug) {
    invalid <- function() {
      rlang::abort(
        "Invalid fill input for lot accounting.",
        class = "ledgr_invalid_lot_fill"
      )
    }
    m <- length(pos)
    shared <- list(fee, position_before, realized_model_pnl)
    if (!is.integer(operation) || length(operation) != 1L ||
        !is.integer(pos) || !is.integer(side) || length(side) != m ||
        !is.double(qty) || length(qty) != m ||
        !is.double(price) || length(price) != m ||
        !all(vapply(shared, is.double, logical(1))) ||
        !all(lengths(shared) %in% unique(c(1L, m)))) {
      invalid()
    }
    input <- list(
      operation = rep_len(operation, m),
      pos = pos,
      side = side,
      qty = qty,
      price = price,
      fee = rep_len(fee, m),
      position_before = rep_len(position_before, m),
      realized_model_pnl = rep_len(realized_model_pnl, m)
    )
    op <- input$operation
    opening <- op %in% .ledgr_lot_opening
    disposition <- op %in% .ledgr_lot_disposition
    if (!all(op %in% c(.ledgr_lot_fill, .ledgr_lot_opening, .ledgr_lot_disposition)) ||
        anyNA(input$pos) || any(input$pos < 1L) || anyDuplicated(input$pos) ||
        anyNA(input$side) || any(input$side[opening] != 0L) ||
        any(!input$side[!opening] %in% c(-1L, 1L)) ||
        any(!is.finite(input$qty)) || any(input$qty[!opening] <= 0) ||
        any(input$qty[opening] == 0) ||
        any(!is.finite(input$price)) || any(input$price[op == .ledgr_lot_fill] <= 0) ||
        any(input$price[disposition] < 0) ||
        any(!is.finite(input$fee)) || any(input$fee < 0) ||
        any(input$fee[!(op == .ledgr_lot_fill)] != 0)) {
      invalid()
    }
  }
  m <- length(pos)
  fee <- rep_len(fee, m)
  # One message for every rule, so their order is free. min() and one sum()
  # (non-finite or overflowing) replace the element-wise predicates; the
  # exact finiteness checks run only when the sum is not finite or a value
  # is not double (a mistyped value still refuses here).
  bad <- m > 0L && (anyNA(pos) || anyNA(side) || min(pos) < 1L ||
    (!(is.double(qty) && is.double(price) && is.double(fee) && is.finite(sum(qty, price, fee))) &&
       (any(!is.finite(qty)) || any(!is.finite(price)) || any(!is.finite(fee)))) ||
    min(fee) < 0)
  if (!bad) {
    bad <- if (identical(operation, .ledgr_lot_opening)) {
      m > 0L && (any(side != 0L) || any(qty == 0) || any(fee != 0))
    } else if (identical(operation, .ledgr_lot_fill)) {
      m > 0L && (any(side != 1L & side != -1L) || min(qty) <= 0 || min(price) <= 0)
    } else if (identical(operation, .ledgr_lot_disposition)) {
      m > 0L && (any(side != 1L & side != -1L) || min(qty) <= 0 || min(price) < 0 || any(fee != 0))
    } else {
      TRUE
    }
  }
  if (bad) ledgr_invalid_input()
  list(operation = rep_len(operation, m), pos = pos, side = side, qty = qty, price = price,
       fee = fee, position_before = rep_len(position_before, m),
       realized_model_pnl = rep_len(realized_model_pnl, m))
}

# The three operations, each building its input with ledgr_lot_input().
ledgr_lot_opening <- function(book, pos, qty, price) {
  ledgr_lot_apply(book, ledgr_lot_input(.ledgr_lot_opening, pos, rep_len(0L, length(pos)), qty, price))
}

ledgr_lot_fill <- function(book, pos, side, qty, price, fee = 0) {
  ledgr_lot_apply(book, ledgr_lot_input(.ledgr_lot_fill, pos, side, qty, price, fee))
}

ledgr_lot_disposition <- function(book, pos, side, qty, price,
                                 position_before = NA_real_, realized_model_pnl = NA_real_) {
  ledgr_lot_apply(book, ledgr_lot_input(.ledgr_lot_disposition, pos, side, qty, price, 0,
                                      position_before = position_before,
                                      realized_model_pnl = realized_model_pnl))
}

# The first failing row of a refused fill batch and its condition, found by
# prefix bisection, as ledgr_fold_fill_candidate() finds it:
# about log2(n) kernel calls, on the refusal path only.
ledgr_lot_first_failure <- function(book, fill, error) {
  prefix <- function(m) {
    j <- seq_len(m)
    tryCatch(ledgr_lot_fill(book, fill$pos[j], fill$side[j], fill$qty[j], fill$price[j], fill$fee[j]),
             error = identity)
  }
  ok <- 0L
  failed <- length(fill$k)
  while (failed - ok > 1L) {
    mid <- (ok + failed) %/% 2L
    out <- prefix(mid)
    if (inherits(out, "error")) {
      failed <- mid
      error <- out
    } else {
      ok <- mid
    }
  }
  list(row = failed, error = error)
}

# A pulse's fill batch through the lot kernel with the fill-delta refusal
# (LR-26): a refused batch checks the rows before its first failing row,
# then raises that row's lot refusal; a successful one checks all its rows.
ledgr_lot_fill_checked <- function(book, fill) {
  applied <- tryCatch(ledgr_lot_fill(book, fill$pos, fill$side, fill$qty, fill$price, fill$fee), error = identity)
  if (inherits(applied, "error")) {
    failed <- ledgr_lot_first_failure(book, fill, applied)
    ledgr_fill_deltas_finite(fill, seq_len(failed$row - 1L))
    stop(failed$error)
  }
  ledgr_fill_deltas_finite(fill, seq_along(fill$k))
  applied
}

# The fill-delta finiteness refusal of the accounting-event check on
# publication (LR-26): every published fill row needs a finite cash
# and position delta. One vectorised test over the rows.
ledgr_fill_deltas_finite <- function(fill, rows) {
  if (length(rows) && !all(is.finite(fill$cash_delta[rows]) & is.finite(fill$position_delta[rows]))) {
    ledgr_accounting_event_error("Accounting event metadata must provide finite cash_delta and position_delta values.",
                                 "ledgr_invalid_ledger_meta")
  }
  invisible(NULL)
}


# The kernel: ledgr_lot_simple() when it admits the block, else the general
# kernel; in debug a served block is also run through the general kernel and
# the two results must be identical.
ledgr_lot_apply <- function(book, input) {
  simple <- ledgr_lot_simple(book, input)
  if (is.null(simple)) return(ledgr_lot_general(book, input))
  if (.ledgr_debug && !identical(simple, ledgr_lot_general(book, input))) {
    rlang::abort("Lean simple lot path differs from the general kernel.", class = "ledgr_internal_error")
  }
  simple
}

# The simple fill block: every row a fill that either
# opens from a flat instrument with an empty segment of capacity at least
# one, or closes exactly the one live lot it opposes. Anything else returns
# NULL (the general kernel). The arithmetic is the general kernel's for
# these rows, operation for operation (one consumption step, no remainder,
# no compaction, no growth); a value that is not finite returns NULL, so
# the general kernel refuses or reports it.
ledgr_lot_simple <- function(book, input) {
  pos <- input$pos
  m <- length(pos)
  op <- input$operation
  if (m == 0L || !all(op == .ledgr_lot_fill) || max(pos) > length(book$offset) || anyDuplicated(pos)) return(NULL)
  side <- input$side
  quantity <- input$qty
  price <- input$price
  fee <- input$fee
  q <- book$lot_qty
  p <- book$lot_price
  base <- book$offset[pos]
  head <- book$head[pos]
  tail <- book$tail[pos]
  net <- book$net_by_inst[pos]
  old_basis <- book$cost_basis_by_inst[pos]
  live <- tail - head + 1L
  slot <- base + head
  lot <- rep(NA_real_, m)
  held <- which(live == 1L)
  lot[held] <- q[slot[held]]
  opens <- live <= 0L & net == 0 & book$capacity[pos] >= 1L
  closes <- live == 1L & !is.na(lot) & lot * side < 0 & abs(lot) == quantity
  opens[is.na(opens)] <- FALSE
  closes[is.na(closes)] <- FALSE
  if (!all(opens | closes)) return(NULL)
  o <- which(opens)
  k <- which(closes)
  close_qty <- numeric(m)
  realized_close <- numeric(m)
  basis_delta <- numeric(m)
  open_qty <- numeric(m)
  position_before <- net
  net_closing <- 0
  if (length(k) > 0L) {
    # one consumption step: take = |lot| = quantity, nothing left
    s <- side[k]
    take <- abs(lot[k])
    net_closing <- (net[k] - lot[k]) + 0   # the general kernel's overflow check reads it
    realized_close[k] <- 0 + ((price[k] - p[slot[k]]) * -s) * take
    basis_delta[k] <- 0 + s * (take * p[slot[k]])
    close_qty[k] <- 0 + take
    net[k] <- 0
    q[slot[k]] <- NA_real_
    p[slot[k]] <- NA_real_
  }
  if (length(o) > 0L) {
    open_qty[o] <- as.numeric(quantity[o])
    signed <- side[o] * open_qty[o]
    basis_delta[o] <- 0 + signed * price[o]
    net[o] <- net[o] + signed
    q[base[o] + 1L] <- signed
    p[base[o] + 1L] <- price[o]
  }
  realized_delta <- realized_close - fee
  new_basis <- old_basis + basis_delta
  tol <- ledgr_lot_tol(new_basis, net, quantity, price)
  new_basis[abs(new_basis) <= tol] <- 0
  total <- book$total_cost_basis
  realized <- book$realized_pnl
  comp <- book$realized_comp
  event_cost_basis <- numeric(m)
  event_realized <- numeric(m)
  for (j in seq_len(m)) {
    total <- total - old_basis[[j]] + new_basis[[j]]
    y <- realized_delta[[j]] - comp
    t <- realized + y
    comp <- (t - realized) - y
    realized <- t
    event_cost_basis[[j]] <- total
    event_realized[[j]] <- realized
  }
  if (!is.finite(sum(position_before, net, close_qty, open_qty, realized_close, realized_delta,
                     event_realized, event_cost_basis, new_basis, basis_delta, net_closing, comp))) return(NULL)
  head[] <- 1L
  tail[] <- 0L
  tail[o] <- 1L
  book$head[pos] <- head
  book$tail[pos] <- tail
  book$lot_qty <- q
  book$lot_price <- p
  book$net_by_inst[pos] <- net
  book$cost_basis_by_inst[pos] <- new_basis
  book$total_cost_basis <- total
  book$realized_pnl <- realized
  book$realized_comp <- comp
  list(book = book, applied = list(position_before = position_before, position_after = net,
    close_qty = close_qty, open_qty = open_qty, realized_close = realized_close, realized_delta = realized_delta,
    event_realized = event_realized, event_cost_basis = event_cost_basis))
}

# The general kernel: one block of operations on distinct instruments. Work on
# different instruments is vectorized; FIFO consumption is sequential within
# an instrument (the depth loop); total basis and realized P&L are one scalar
# scan in row order, the canonical event order. Returns list(book, applied);
# the input book is not modified (copy on modify).
ledgr_lot_general <- function(book, input) {
  pos <- input$pos
  m <- length(pos)
  if (m > 0L && max(pos) > length(book$offset)) {
    rlang::abort("A lot operation names a position outside the book axis.",
                 class = "ledgr_invalid_lot_fill")
  }
  op <- input$operation
  side <- input$side
  quantity <- input$qty
  price <- input$price
  fee <- input$fee
  opening <- op == .ledgr_lot_opening
  consuming <- !opening
  debug <- .ledgr_debug

  q <- book$lot_qty
  p <- book$lot_price
  off <- book$offset
  # Each row's segment offset, fixed until the segments grow (below).
  base <- off[pos]
  cap <- book$capacity
  head <- book$head[pos]
  tail <- book$tail[pos]
  net <- book$net_by_inst[pos]
  old_basis <- book$cost_basis_by_inst[pos]
  position_before <- net
  if (debug) {
    before <- ledgr_lot_head_sign(q, off, pos, head, tail)
    steps <- integer(m)
  }

  # Fills and dispositions consume opposing lots from the segment head while
  # quantity is left and the head lot opposes the row (lot sign * side < 0).
  # A whole close, a quantity equal to the position whose live lots all
  # oppose it, consumes every live lot and leaves the instrument flat
  # (Cut 44, LDG-3353): the position
  # is the rounded sum of its lots, so the lots may differ from it by
  # rounding, and a lot below the position's last bit is never reached by
  # the remaining quantity. Every other close keeps the exact arithmetic.
  remaining <- quantity
  remaining[opening] <- 0
  # Openings may leave lots of both signs; a close is whole only when every
  # live lot opposes it. The scan runs over the lots of the rows whose
  # quantity equals their position, as the consumption loop does.
  whole <- consuming & head <= tail & net * side < 0 & abs(net) == quantity
  whole[is.na(whole)] <- FALSE
  w0 <- which(whole)
  if (length(w0) > 0L) {
    first <- base[w0] + head[w0]
    depth <- tail[w0] - head[w0] + 1L
    opposed <- rep(TRUE, length(w0))
    for (j in seq_len(max(depth))) {
      at <- which(depth >= j)
      opposed[at] <- opposed[at] & q[first[at] + j - 1L] * side[w0[at]] < 0
    }
    whole[w0] <- opposed %in% TRUE
  }
  close_qty <- numeric(m)
  realized_close <- numeric(m)
  basis_delta <- numeric(m)
  active <- which(consuming & head <= tail & q[base + head] * side < 0)
  while (length(active) > 0L) {
    a <- active
    if (debug) steps[a] <- steps[a] + 1L
    slot <- base[a] + head[a]
    old <- q[slot]
    old_price <- p[slot]
    s <- side[a]
    current <- abs(old)
    take <- pmin(current, remaining[a])
    w <- whole[a]
    take[w] <- current[w]
    # Buy closes a short: (old price - price) * take; sell: (price - old) *
    # take. The side (+1 or -1) carries the sign: negation and a product
    # with +-1 are exact, so these equal the per-side formulas bit for bit.
    realized_close[a] <- realized_close[a] + ((price[a] - old_price) * -s) * take
    basis_delta[a] <- basis_delta[a] + s * (take * old_price)
    current <- current - take
    left <- remaining[a] - take
    close_qty[a] <- close_qty[a] + take
    # Dust snap: a remainder or lot within eps * scale of zero is zero. The
    # full scale also takes |take| and |left|; both are at most the row's
    # quantity (take <= remaining <= quantity), so they never set the max.
    # A whole close takes each lot entire, so its lots leave no remainder.
    tol <- ledgr_lot_tol(quantity[a], current)
    left[abs(left) <= tol] <- 0
    remaining[a] <- left
    consumed <- current <= tol
    new_signed <- -s * current
    new_signed[consumed] <- 0
    written <- new_signed
    written[consumed] <- NA_real_
    q[slot] <- written
    p[slot[consumed]] <- NA_real_
    net[a] <- (net[a] - old) + new_signed
    head[a] <- head[a] + consumed
    rest <- a[(remaining[a] > 0 | whole[a]) & head[a] <= tail[a]]
    active <- rest[which(q[base[rest] + head[rest]] * side[rest] < 0)]
  }
  # A whole close closes exactly its quantity and opens nothing.
  remaining[whole] <- 0
  close_qty[whole] <- quantity[whole]
  open_qty <- as.numeric(remaining)

  # A consuming row that emptied its segment restarts it at slot 1.
  reset <- consuming & head > tail
  head[reset] <- 1L
  tail[reset] <- 0L
  live <- tail - head + 1L
  realized_delta <- realized_close - fee
  # A fill's closing results matter only to its overflow check: kept (copy
  # on modify) only when one sum() says some value is not finite.
  closing_nonfinite <- !is.finite(sum(realized_delta, basis_delta, net))
  if (closing_nonfinite) {
    basis_closing <- basis_delta
    net_closing <- net
  }

  # Appended lots: an opening's signed quantity at its basis (no realized
  # step, no cash), or a consuming row's remainder on its own side.
  appending <- opening | open_qty > 0
  a <- which(appending)
  if (length(a) > 0L) {
    signed <- quantity[a]
    cons_a <- consuming[a]
    signed[cons_a] <- side[a][cons_a] * open_qty[a][cons_a]
    bd <- signed * price[a]
    bd[cons_a] <- basis_delta[a][cons_a] + bd[cons_a]
    basis_delta[a] <- bd
    net[a] <- net[a] + signed
  }

  new_basis <- old_basis + basis_delta
  # Consuming rows: a flat instrument has net exactly 0 and dust basis snaps
  # to 0. Openings keep their arithmetic.
  net[consuming & head > tail & !appending] <- 0
  f <- which(consuming)
  if (length(f) > 0L) {
    tol <- ledgr_lot_tol(new_basis[f], net[f], quantity[f], price[f])
    new_basis[f[abs(new_basis[f]) <= tol]] <- 0
  }

  # A row that consumed lots and keeps live lots takes its net from them: the
  # left-to-right sum of its live lots in FIFO order, the reduction openings
  # maintain, with an appended lot last. The update (net - lot) + remainder
  # above would otherwise carry its rounding over the instrument's whole
  # history, so a later close of the whole position could leave a lot or a
  # shortfall beyond any dust bound in the live lots (Cut 44, LDG-3353). Rows
  # that consumed nothing keep their net + signed, which is that same sum. The
  # sum precedes the overflow decision below: lots of both signs can overflow
  # it. A net that already overflowed (closing or appending) is kept, so that
  # decision still sees it. The depth loop runs over the live lots of the
  # rows that sold in this block, as the consumption loop does.
  summed <- which(close_qty > 0 & (head <= tail | appending) & is.finite(net))
  if (length(summed) > 0L) {
    first <- base[summed] + head[summed]
    depth <- pmax(tail[summed] - head[summed] + 1L, 0L)
    acc <- numeric(length(summed))
    for (j in seq_len(max(depth))) {
      at <- which(depth >= j)
      acc[at] <- acc[at] + q[first[at] + j - 1L]
    }
    ap <- which(appending[summed])
    if (length(ap) > 0L) acc[ap] <- acc[ap] + signed[match(summed[ap], a)]
    net[summed] <- acc
  }

  # Event-order totals: one scalar scan in row order (sum() and cumsum()
  # would add in a different order). Fills and dispositions take one
  # compensated (Kahan) realized step each; openings take none.
  total <- book$total_cost_basis
  realized <- book$realized_pnl
  comp <- book$realized_comp
  event_cost_basis <- numeric(m)
  event_realized <- numeric(m)
  for (k in seq_len(m)) {
    total <- total - old_basis[[k]] + new_basis[[k]]
    if (consuming[[k]]) {
      y <- realized_delta[[k]] - comp
      t <- realized + y
      comp <- (t - realized) - y
      realized <- t
    }
    event_cost_basis[[k]] <- total
    event_realized[[k]] <- realized
  }

  # Overflow: only when some value is not finite (one sum() decides). A fill
  # refuses at its closing overflow or, after its through check, at a later
  # overflow; a non-finite compensation reaches only the last row. From a
  # corrupt book a non-finite result is a state invariant instead.
  overflow <- integer()
  nonfinite <- closing_nonfinite ||
    !is.finite(sum(position_before, net, close_qty, open_qty, realized_close,
                   realized_delta, event_realized, event_cost_basis, new_basis, comp))
  if (nonfinite) {
    fill <- op == .ledgr_lot_fill
    closing_overflow <- if (closing_nonfinite) {
      fill & !(is.finite(realized_delta) & is.finite(basis_closing) & is.finite(net_closing))
    } else {
      logical(m)
    }
    late_overflow <- fill & !closing_overflow & !(is.finite(new_basis) & is.finite(net) &
      is.finite(event_cost_basis) & is.finite(event_realized))
    if (m > 0L && fill[[m]] && !is.finite(comp)) late_overflow[[m]] <- !closing_overflow[[m]]
    overflow <- which(closing_overflow | late_overflow)
    if (length(overflow) > 0L && !is.null(ledgr_lot_book_problem(book, reduction = FALSE))) {
      overflow <- integer()
    }
  }

  # Refusals in scalar event order: the earliest failing row refuses. Within
  # a row: closing overflow, opening through an opposing lot, disposition
  # exhaustion, realized witness, later overflow.
  witness <- input$realized_model_pnl
  bad_through <- integer()
  through <- which(consuming & open_qty > 0 & live > 0L)
  if (length(through) > 0L) {
    front <- sign(q[base[through] + head[through]])
    bad_through <- through[is.na(front) | front != side[through]]
  }
  d <- which(op == .ledgr_lot_disposition)
  if (length(bad_through) > 0L || length(d) > 0L || length(overflow) > 0L) {
    fail <- integer(m)
    fail[bad_through] <- 1L
    if (length(overflow) > 0L) fail[overflow[fail[overflow] == 0L | closing_overflow[overflow]]] <- 4L
    d <- d[fail[d] == 0L]
    if (length(d) > 0L) {
      # The replay witness matches the FIFO realization at dust tolerance
      # (all.equal() semantics on scalars).
      target <- realized_delta[d]
      tol <- ledgr_lot_tol(target)
      diff <- abs(target - witness[d])
      relative <- is.finite(abs(target)) & abs(target) > tol
      diff[relative] <- diff[relative] / abs(target[relative])
      mismatch <- !is.na(witness[d]) & target != witness[d] & (is.na(diff) | diff > tol)
      # A disposition leaves no live lot: none after consumption, none appended.
      fail[d] <- ifelse(live[d] > 0L | open_qty[d] > 0, 2L, ifelse(mismatch, 3L, 0L))
    }
    first <- which(fail > 0L)
    if (length(first) > 0L) {
      k <- first[[1L]]
      if (fail[[k]] == 4L) ledgr_invalid_input()
      if (fail[[k]] == 3L) {
        ledgr_accounting_event_error(
          "DISPOSITION realized model PnL does not match canonical FIFO realization.",
          "ledgr_invalid_ledger_meta"
        )
      }
      ledgr_state_invariant(
        if (fail[[k]] == 1L) {
          "Lot accounting cannot open through an unconsumed opposing lot."
        } else if (is.na(witness[[k]])) {
          "Disposition left live lots after reaching zero position."
        } else {
          "DISPOSITION must consume the position and every live lot exactly."
        }
      )
    }
  }

  # Compaction moves the live lots to the segment start: after consumption
  # when dead slots outnumber live ones, and before an append into a full
  # segment whose head has moved.
  compact <- which(live > 0L & ((consuming & head - 1L > live) | (appending & tail >= cap[pos] & head > 1L)))
  if (length(compact) > 0L) {
    k <- compact
    moved <- rep.int(k, live[k])
    j <- sequence(live[k])
    src <- base[moved] + head[moved] + j - 1L
    dst <- base[moved] + j
    q[dst] <- q[src]
    p[dst] <- p[src]
    spare <- cap[pos[k]] - live[k]
    cleared <- rep.int(k, spare)
    clear <- base[cleared] + live[cleared] + sequence(spare)
    q[clear] <- NA_real_
    p[clear] <- NA_real_
    head[k] <- 1L
    tail[k] <- live[k]
  }

  # A full segment grows to max(4, 2 x capacity); every slot keeps its
  # segment position under the new offsets.
  grow <- which(appending & tail >= cap[pos])
  if (length(grow) > 0L) {
    new_cap <- cap
    new_cap[pos[grow]] <- pmax(4L, 2L * cap[pos[grow]])
    if (sum(as.numeric(new_cap)) > .Machine$integer.max) {
      ledgr_state_invariant("Lot book capacity exceeds the integer slot range.")
    }
    size <- length(new_cap)
    new_off <- c(0L, cumsum(new_cap)[-size])
    owner <- rep.int(seq_len(size), cap)
    dst <- new_off[owner] + sequence(cap)
    new_q <- rep(NA_real_, sum(new_cap))
    new_p <- new_q
    new_q[dst] <- q
    new_p[dst] <- p
    q <- new_q
    p <- new_p
    cap <- new_cap
    off <- new_off
  }

  if (debug) tail_before_append <- tail   # the debug witness below reads it
  if (length(a) > 0L) {
    slot <- off[pos[a]] + tail[a] + 1L
    q[slot] <- signed
    p[slot] <- price[a]
    tail[a] <- tail[a] + 1L
  }

  book$offset <- off
  book$capacity <- cap
  book$head[pos] <- head
  book$tail[pos] <- tail
  book$lot_qty <- q
  book$lot_price <- p
  book$net_by_inst[pos] <- net
  book$cost_basis_by_inst[pos] <- new_basis
  book$total_cost_basis <- total
  book$realized_pnl <- realized
  book$realized_comp <- comp
  applied <- list(position_before = position_before, position_after = net, close_qty = close_qty,
                  open_qty = open_qty, realized_close = realized_close, realized_delta = realized_delta,
                  event_realized = event_realized, event_cost_basis = event_cost_basis)
  # A non-finite applied value with no refusal above (an opening or
  # disposition overflow, or any overflow from a corrupt book).
  if (nonfinite && !all(is.finite(unlist(applied, use.names = FALSE)))) {
    ledgr_state_invariant("Invalid applied lot rows.")
  }
  if (debug) {
    ledgr_lot_applied(input = input, position_before = position_before, position_after = net,
                      close_qty = close_qty, open_qty = open_qty, realized_close = realized_close,
                      realized_delta = realized_delta, event_realized = event_realized,
                      event_cost_basis = event_cost_basis,
                      lots = list(steps = steps, before = before,
                                  after = ledgr_lot_head_sign(q, off, pos, head, tail),
                                  appended = tail > tail_before_append))
    ledgr_lot_book_validate(book, reduction = FALSE)
  }
  list(book = book, applied = applied)
}

# Applies a row stream in consecutive conflict-free blocks (ledgr_lot_blocks:
# a block ends where `new_run` starts a run or an instrument repeats; rows
# are never reordered and repeated openings stay successive lots). Each
# block takes its first row's operation. Returns the final book and the
# applied rows in input order.
ledgr_lot_apply_blocks <- function(book, operation, pos, side, qty, price,
                                  fee, realized_model_pnl, new_run) {
  m <- length(pos)
  applied <- list(position_before = numeric(m), position_after = numeric(m),
                  close_qty = numeric(m), open_qty = numeric(m),
                  realized_close = numeric(m), realized_delta = numeric(m),
                  event_realized = numeric(m), event_cost_basis = numeric(m))
  if (m == 0L) return(list(book = book, applied = applied))
  block <- ledgr_lot_blocks(pos, new_run)
  starts <- which(c(TRUE, block[-1L] != block[-m]))
  ends <- c(starts[-1L] - 1L, m)
  for (b in seq_along(starts)) {
    j <- seq.int(starts[[b]], ends[[b]])
    op <- operation[[starts[[b]]]]
    res <- if (op == .ledgr_lot_opening) {
      ledgr_lot_opening(book, pos[j], qty[j], price[j])
    } else if (op == .ledgr_lot_fill) {
      ledgr_lot_fill(book, pos[j], side[j], qty[j], price[j], fee[j])
    } else {
      ledgr_lot_disposition(book, pos[j], side[j], qty[j], price[j],
                           realized_model_pnl = realized_model_pnl[j])
    }
    book <- res$book
    for (field in names(applied)) applied[[field]][j] <- res$applied[[field]]
  }
  list(book = book, applied = applied)
}
