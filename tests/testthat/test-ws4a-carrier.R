# ledgr-test-file-profile: review
#
# WS4a typed fold carrier: the LDG-3164 to LDG-3167 detectors and
# validators (inst/design/ledgr_v0_2_3_spec_packet/ws4a_carrier_design.md
# Section 6 and Section 3.2, rows owned by those tickets). Each predicate
# runs on production code and must pass there; each also shows its own
# compliant control passing and its own violating control failing.

ws4a_ns <- function() asNamespace("ledgr")

# Attachment adapter for Cut 5 planner oracles. Workstream 14 deleted the
# second (dense) planner; these inherited tests now drive the one canonical
# planner with fixed-basket values expressed through its typed execution
# packet and unrestricted execution view.
ws4b_test_build_pulse_plan <- function(context_pos,
                                       target_qty,
                                       position,
                                       actionable_k,
                                       pulse_idx,
                                       has_next,
                                       exec_ts,
                                       epoch_valid,
                                       bars_mat,
                                       cost_resolver,
                                       n_run) {
  ns <- ws4a_ns()
  open <- if (isTRUE(has_next)) {
    as.numeric(bars_mat$open[, pulse_idx + 1L])
  } else {
    rep(NA_real_, n_run)
  }
  n <- length(actionable_k)
  # The one planner of the switched fold (Cut 28, LDG-3286 R194): its
  # execution input is the epoch and the next open.
  ns$ledgr_plan_pulse(
    context_pos = context_pos,
    target_qty = target_qty,
    position = position,
    actionable_k = actionable_k,
    member = rep(TRUE, length(context_pos)),
    exec_ts = if (isTRUE(has_next)) exec_ts else NA_real_,
    next_open = open,
    execution_view = list(
      member = rep(TRUE, n),
      restricted = rep(FALSE, n),
      reason_offset = rep(0L, n),
      reason_count = rep(0L, n),
      reason_code = integer()
    ),
    epoch_valid = epoch_valid,
    cost_resolver = cost_resolver,
    cash = 1e300,
    instrument_ids = paste0("I", seq_len(n_run))
  )
}

# A small typed book: AAA holds two lots, BBB is short one lot, CCC is empty.
ws4a_book <- function() {
  ns <- ws4a_ns()
  book <- ns$ledgr_lot_book(3L)
  book <- ns$ledgr_lot_fill(book, 1L, 1L, 2, 100, 0.5)$book
  book <- ns$ledgr_lot_fill(book, 1L, 1L, 1.5, 102, 0)$book
  ns$ledgr_lot_fill(book, 2L, -1L, 3, 50, 0.25)$book
}

ws4a_refused <- function(expr) {
  inherits(tryCatch({
    force(expr)
    NULL
  }, error = identity), "error")
}

# Schema 125 stores fill effects in typed columns. Hand-built ledger fixtures
# state the independently expected publication values instead of calling the
# product formula whose behavior they are meant to expose.
ws4a_fill_effects <- function(side, qty, price, fee) {
  cash <- ifelse(side == "BUY", -(qty * price + fee), qty * price - fee)
  position <- ifelse(side == "BUY", qty, -qty)
  list(cash_delta = cash, position_delta = position)
}

# Static helpers over the package's R/ sources (the fold phase checker's
# parser is reused, not copied). The fold's stages are closures inside
# ledgr_fold_envelope_plain (Cut 28; LDG-3286 R192): each closure defined
# among the envelope body's top-level statements is also returned, keyed
# "ledgr_fold_envelope_plain/<name>".
ws4a_sources <- function() {
  root <- ledgr_test_source_root()
  checker <- new.env(parent = baseenv())
  sys.source(file.path(root, "tools", "check-fold-phase-contract.R"), envir = checker)
  files <- list.files(file.path(root, "R"), "\\.R$", full.names = TRUE)
  out <- checker$ledgr_fold_phase_function_sources(files)
  envelope <- out[["ledgr_fold_envelope_plain"]]
  if (!is.null(envelope)) {
    for (s in as.list(envelope[[3L]])[-1L]) {
      if (is.call(s) && identical(s[[1L]], as.name("<-")) && is.symbol(s[[2L]]) && is.call(s[[3L]]) &&
          identical(s[[3L]][[1L]], as.name("function"))) {
        out[[paste0("ledgr_fold_envelope_plain/", as.character(s[[2L]]))]] <- s[[3L]]
      }
    }
  }
  out
}
ws4a_calls <- function(e) {
  if (is.call(e)) c(list(e), unlist(lapply(as.list(e), ws4a_calls), recursive = FALSE))
}
ws4a_head <- function(e) {
  h <- if (is.call(e[[1L]]) && as.character(e[[1L]][[1L]]) %in% c("::", ":::")) e[[1L]][[3L]] else e[[1L]]
  if (is.symbol(h)) as.character(h) else ""
}
ws4a_heads <- function(e) vapply(ws4a_calls(e), ws4a_head, "")
ws4a_txt <- function(e) paste(deparse(e, width.cutoff = 500L), collapse = " ")
ws4a_assigns <- function(e) Filter(function(x) ws4a_head(x) %in% c("<-", "<<-", "="), ws4a_calls(e))
ws4a_loop_bodies <- function(e) {
  unlist(lapply(ws4a_calls(e), function(x) {
    switch(ws4a_head(x),
      `for` = list(x[[4L]]), `while` = list(x[[3L]]), `repeat` = list(x[[2L]]),
      lapply = , vapply = , sapply = , Map = , mapply = Filter(function(y) {
        is.call(y) && identical(y[[1L]], as.name("function"))
      }, as.list(x)[-1L]),
      NULL
    )
  }), recursive = FALSE)
}
# Adds one statement at the start of a function definition's body.
ws4a_inject <- function(e, stmt) {
  e[[3L]] <- as.call(c(as.list(e[[3L]])[1L], list(str2lang(stmt)), as.list(e[[3L]])[-1L]))
  e
}
ws4a_hits <- function(fns, check) {
  unlist(Map(function(nm, e) {
    h <- unique(check(e))
    if (length(h)) paste0(nm, ": ", h)
  }, names(fns), fns))
}

# The typed lot kernel: the operations and their shared implementation.
# Cut 28 merged the lean kernel (LDG-3286 R131, R215): ledgr_lot_apply is the
# dispatcher over ledgr_lot_simple and ledgr_lot_general; P4's checked fill
# and its refusal-path bisection join the kernel.
ws4a_kernel_names <- c(
  "ledgr_lot_apply", "ledgr_lot_opening", "ledgr_lot_fill",
  "ledgr_lot_disposition", "ledgr_lot_input", "ledgr_lot_applied",
  "ledgr_lot_blocks",
  "ledgr_lot_simple", "ledgr_lot_general", "ledgr_lot_first_failure", "ledgr_lot_fill_checked"
)

testthat::test_that("[WS4a V-book] the typed book group refuses the construction controls", {
  ns <- ws4a_ns()
  book <- ws4a_book()
  testthat::expect_null(ns$ledgr_lot_book_problem(book, 3L))
  testthat::expect_null(ns$ledgr_lot_book_problem(ns$ledgr_lot_book(0L), 0L))
  testthat::expect_identical(ns$ledgr_lot_book_validate(book, 3L), book)

  refused <- function(mutate) !is.null(ns$ledgr_lot_book_problem(mutate(book)))
  controls <- list(
    storage_type = function(b) {
      b$offset <- as.numeric(b$offset)
      b
    },
    shortened_column = function(b) {
      b$net_by_inst <- b$net_by_inst[-1L]
      b
    },
    bound = function(b) {
      b$tail[[1L]] <- b$capacity[[1L]] + 1L
      b
    },
    untyped_empty = function(b) {
      b$lot_qty <- list()
      b
    },
    overlapping_segments = function(b) {
      b$offset[[2L]] <- b$offset[[2L]] - 1L
      b
    },
    live_slot_na = function(b) {
      b$lot_qty[[b$offset[[1L]] + b$head[[1L]]]] <- NA_real_
      b
    },
    net_not_lot_derived = function(b) {
      b$net_by_inst[[1L]] <- b$net_by_inst[[1L]] + 1
      b
    },
    total_nan = function(b) {
      b$realized_comp <- NaN
      b
    },
    empty_head_tail = function(b) {
      b$head[[3L]] <- 2L
      b$tail[[3L]] <- 1L
      b
    }
  )
  for (name in names(controls)) {
    testthat::expect_true(refused(controls[[name]]), info = name)
  }
  testthat::expect_error(
    ns$ledgr_lot_book_validate(controls$bound(book)),
    class = "ledgr_lot_state_invariant"
  )
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(book, 2L)))
})

testthat::test_that("[WS4a V-lot-input] lot input rows are typed, distinct and bounded per operation", {
  ns <- ws4a_ns()
  fill <- ns$.ledgr_lot_fill
  ok <- ns$ledgr_lot_input(fill, c(1L, 2L), c(1L, -1L), c(1, 2), c(10, 20), 0.5)
  testthat::expect_identical(ok$fee, c(0.5, 0.5))
  testthat::expect_identical(length(ns$ledgr_lot_input(fill, integer(), integer(), numeric(), numeric())$pos), 0L)
  invalid <- list(
    storage_type = quote(ns$ledgr_lot_input(fill, 1L, "BUY", 1, 10)),
    shortened_column = quote(ns$ledgr_lot_input(fill, c(1L, 2L), c(1L, 1L), 1, c(10, 20))),
    bound = quote(ns$ledgr_lot_input(fill, 0L, 1L, 1, 10)),
    untyped_empty = quote(ns$ledgr_lot_input(fill, integer(), integer(), list(), numeric())),
    duplicate_instrument = quote(ns$ledgr_lot_input(fill, c(1L, 1L), c(1L, 1L), c(1, 1), c(10, 10))),
    opening_zero = quote(ns$ledgr_lot_input(ns$.ledgr_lot_opening, 1L, 0L, 0, 10)),
    opening_side = quote(ns$ledgr_lot_input(ns$.ledgr_lot_opening, 1L, 1L, 2, 10)),
    disposition_fee = quote(ns$ledgr_lot_input(ns$.ledgr_lot_disposition, 1L, -1L, 2, 10, 1)),
    disposition_negative_price = quote(ns$ledgr_lot_input(ns$.ledgr_lot_disposition, 1L, -1L, 2, -1))
  )
  # The merged boundary (Cut 28; LDG-3286 R216; deletion-readiness addendum 1
  # rule 8): production checks each operation's economic rules; the shape,
  # empty-column type and distinct-position checks run in debug only (pulse
  # plumbing Section 4, Lot input/book/applied).
  shape <- c("shortened_column", "untyped_empty", "duplicate_instrument")
  for (name in names(invalid)) {
    if (name %in% shape && !get(".ledgr_debug", envir = ns)) next
    testthat::expect_error(eval(invalid[[name]]), class = "ledgr_invalid_lot_fill", info = name)
  }
  # Openings accept a signed quantity and a basis of either sign; a
  # disposition may close at zero price.
  testthat::expect_silent(ns$ledgr_lot_input(ns$.ledgr_lot_opening, c(1L, 2L), c(0L, 0L), c(-2, 3), c(-4, 0)))
  testthat::expect_silent(ns$ledgr_lot_input(ns$.ledgr_lot_disposition, 1L, -1L, 2, 0))
})

testthat::test_that("[WS4a V-applied-row] applied rows carry actual lot facts and refuse the controls", {
  ns <- ws4a_ns()
  book <- ws4a_book()
  input <- ns$ledgr_lot_input(ns$.ledgr_lot_fill, 1L, -1L, 2, 105, 0)
  applied <- ns$ledgr_lot_apply(book, input)$applied
  testthat::expect_identical(applied$position_before, 3.5)
  testthat::expect_identical(applied$position_after, 1.5)
  testthat::expect_identical(applied$close_qty, 2)
  testthat::expect_identical(applied$open_qty, 0)
  args <- applied
  build <- function(values) do.call(ns$ledgr_lot_applied, c(list(input), values))
  testthat::expect_identical(build(args), applied)
  controls <- list(
    storage_type = function(a) {
      a$close_qty <- 2L
      a
    },
    shortened_column = function(a) {
      a$event_realized <- numeric()
      a
    },
    bound = function(a) {
      a$close_qty <- -1
      a
    },
    untyped_empty = function(a) {
      a$open_qty <- list()
      a
    },
    open_on_pure_close = function(a) {
      a$open_qty <- 1
      a
    }
  )
  for (name in names(controls)) {
    testthat::expect_error(build(controls[[name]](args)), class = "ledgr_lot_state_invariant", info = name)
  }
  opening <- ns$ledgr_lot_input(ns$.ledgr_lot_opening, 3L, 0L, 1, 7)
  opened <- ns$ledgr_lot_apply(book, opening)$applied
  testthat::expect_identical(c(opened$close_qty, opened$open_qty, opened$realized_delta), c(0, 0, 0))
  testthat::expect_error(
    do.call(ns$ledgr_lot_applied, c(list(opening), utils::modifyList(opened, list(open_qty = 1)))),
    class = "ledgr_lot_state_invariant"
  )
})

# [WS4a V-state] retired at Cut 28 (LDG-3286 R130; LR-17, pulse plumbing
# R1/R2): ledgr_fold_state_new() and its locked state environment left with
# the old fold. The fold keeps position-indexed closure state declared per
# stage (the "Shared envelope state" headers in R/fold-loop.R); its internal
# hand-off assertions run in debug only. The one imported-state guard that
# stays in production, a corrupt book, is witnessed by [WS4a import] through
# ledgr_carrier_import_state().

testthat::test_that("[WS4a import] E import maps openings onto the run axis and refuses corrupt books", {
  ns <- ws4a_ns()
  ids <- c("AAA", "BBB", "CCC")
  opening <- ns$ledgr_lot_book_from_opening(ids, c(CCC = 2, AAA = -1), c(CCC = 10, AAA = 5))
  imported <- ns$ledgr_carrier_import_state(
    list(cash = 100, positions = c(CCC = 2, AAA = -1), lot_state = opening),
    ids
  )
  testthat::expect_identical(imported$positions, c(-1, 0, 2))
  testthat::expect_identical(imported$lot_state$net_by_inst, c(-1, 0, 2))
  testthat::expect_identical(imported$cash, 100)
  empty <- ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL), ids)
  testthat::expect_identical(empty$lot_state, ns$ledgr_lot_book(3L))
  # A replayed book may extend the axis with entries that hold nothing.
  extended <- ns$ledgr_lot_book_extend(opening, 4L)
  testthat::expect_identical(
    ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL, lot_state = extended), ids)$lot_state,
    opening
  )
  corrupt <- opening
  corrupt$lot_qty[[1L]] <- NA_real_
  testthat::expect_error(
    ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL, lot_state = corrupt), ids),
    class = "ledgr_lot_state_invariant"
  )
  held_outside <- ns$ledgr_lot_fill(extended, 4L, 1L, 1, 1)$book
  testthat::expect_error(
    ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL, lot_state = held_outside), ids),
    class = "ledgr_lot_state_invariant"
  )
  testthat::expect_error(
    ns$ledgr_lot_book_from_opening(ids, c(ZZZ = 1), c(ZZZ = 1)),
    class = "ledgr_lot_state_invariant"
  )
})

# D3's name-keyed lookups: match()-family calls, setNames(), intersect(),
# names<- and `[`/`[[` with a character index (a string, an ID-named symbol,
# or a names()/as.character()/paste() call).
ws4a_name_keyed <- function(e) {
  id_like <- function(i) {
    is.character(i) || (is.symbol(i) && grepl("(^|_)(ids?|names?)$|^matched$", as.character(i))) ||
      (is.call(i) && ws4a_head(i) %in% c("names", "as.character", "paste", "paste0"))
  }
  unlist(lapply(ws4a_calls(e), function(x) {
    h <- ws4a_head(x)
    if (h %in% c("match", "fmatch", "chmatch", "setNames", "intersect") ||
        (h %in% c("<-", "=") && is.call(x[[2L]]) && ws4a_head(x[[2L]]) == "names") ||
        (h %in% c("[", "[[") && length(x) >= 3L && any(vapply(as.list(x)[-(1:2)], id_like, logical(1))))) {
      substr(ws4a_txt(x), 1L, 70L)
    }
  }))
}
# Statements of a function body, descending through blocks, branches and loops.
ws4a_statements <- function(e) {
  if (!is.call(e)) return(list())
  h <- ws4a_head(e)
  if (h == "{") return(unlist(lapply(as.list(e)[-1L], ws4a_statements), recursive = FALSE))
  if (h == "if") return(c(list(e[[2L]]), unlist(lapply(as.list(e)[-(1:2)], ws4a_statements), recursive = FALSE)))
  if (h %in% c("for", "while")) return(ws4a_statements(e[[length(e)]]))
  if (h == "function") return(ws4a_statements(e[[3L]]))
  list(e)
}
# The book region of a large function: its statements that touch the book.
ws4a_book_region <- function(e) {
  as.call(c(as.name("{"), Filter(function(s) {
    n <- all.names(s)
    any(n %in% c("lot_state", "initial_lot_state", "book", "net_by_inst", "cost_basis_by_inst", "lot_res", "lot_result", "applied")) ||
      any(grepl("^ledgr_(lot_(book|apply|opening|fill|disposition)|carrier_)", n))
  }, ws4a_statements(e))))
}

# The name-keyed boundary census of LDG-3164 (ws4a_carrier_design.md
# Section 1.6): every name-keyed lookup in the lot kernel, the migrated book
# consumers and the book regions of the run, sweep, handler and envelope
# functions, each with its boundary role. Anything else is a D3 hit.
# Cut 28 (LDG-3286 R131): ledgr_carrier_result_state and the old P4
# (ledgr_fold_stage_apply) left with the old fold; P4 is the envelope's
# p4_apply closure, and the envelope region is ledgr_fold_envelope_plain.
ws4a_d3_whole <- c(
  ws4a_kernel_names, "ledgr_lot_apply_blocks", "ledgr_lot_book", "ledgr_lot_book_live", "ledgr_lot_book_live_count",
  "ledgr_lot_book_problem", "ledgr_lot_book_validate", "ledgr_lot_book_extend", "ledgr_lot_book_restrict",
  "ledgr_lot_book_from_opening", "ledgr_lot_book_from_events", "ledgr_lot_book_asof", "ledgr_prepare_accounting_events",
  "ledgr_replay_accounting_events", "ledgr_carrier_import_state", "ledgr_fold_positions_to_vec",
  "ledgr_carrier_settlement_state", "ledgr_carrier_settlement_install",
  "ledgr_carrier_compiled_pack", "ledgr_carrier_compiled_unpack", "ledgr_run_compiled_spot_fifo_batch",
  "ledgr_fold_envelope_plain/p4_apply", "ledgr_disposition_post", "ledgr_walk_forward_opening_from_run",
  "ledgr_walk_forward_carried_opening", "ledgr_state_asof", "ledgr_extract_fills_impl", "ledgr_run_terminal_recovery_equity"
)
ws4a_d3_region <- c("ledgr_run_fold_impl", "ledgr_sweep_candidate_execution", "ledgr_output_handler", "ledgr_fold_envelope_plain")
ws4a_d3_census <- c(
  # E opening import: opening positions, basis and carried lots onto the run axis.
  ledgr_lot_book_from_opening = "match(ids, basis_ids)",
  ledgr_lot_book_from_opening = "match(ids, instrument_ids)",
  ledgr_fold_positions_to_vec = "intersect(names(positions), instrument_ids)",
  ledgr_fold_positions_to_vec = "match(matched, instrument_ids)",
  ledgr_fold_positions_to_vec = "positions[matched]",
  # Replay import: ledger rows onto the replay axis.
  ledgr_prepare_accounting_events = "match(instrument_id, ids)",
  # Replay initial positions (imported as given) and its named result.
  ledgr_replay_accounting_events = "stats::setNames(rep(0, length(ids)), ids)",
  ledgr_replay_accounting_events = "intersect(names(initial_positions), ids)",
  ledgr_replay_accounting_events = "positions[matched]",
  ledgr_replay_accounting_events = "initial_positions[matched]",
  # Settlement: named state out; disposition parent IDs to book positions.
  ledgr_carrier_settlement_state = "stats::setNames(fold_state$positions, instrument_ids)",
  ledgr_disposition_post = "match(ids, position_names)",
  # Result: replayed state valued and recovered by ID (ledgr_carrier_result_state
  # and its named fold state left with the old fold, Cut 28).
  ledgr_state_asof = "stats::setNames(as.numeric(bars$close), bars$instrument_id)",
  ledgr_state_asof = "close_by_id[held_ids]",
  ledgr_run_terminal_recovery_equity = "match(held, instrument_ids)",
  # Walk-forward: as-of book and carried lots to the next window's opening.
  ledgr_walk_forward_opening_from_run = "stats::setNames(timeline$position[, 1L], timeline$ids)",
  ledgr_walk_forward_opening_from_run = "names(held) <- positions$instrument_id",
  ledgr_walk_forward_opening_from_run = "match(names(held), exp$universe)",
  ledgr_walk_forward_opening_from_run = "names(cost_basis) <- names(held)",
  ledgr_walk_forward_carried_opening = "match(ids, axis)",
  ledgr_walk_forward_carried_opening = "held[ids]",
  ledgr_walk_forward_carried_opening = "stats::setNames(basis, ids)",
  # P4 (the envelope's p4_apply): the explicit decision rows less the clean
  # fills, integer ordinals matched to ordinals, not names.
  "ledgr_fold_envelope_plain/p4_apply" = "match(differs, clean_k, 0L)",
  # The envelope's book region (its statements that touch the book, nested
  # stages included): P4's ordinal match and the named result state out
  # (approved 2026-11-27). Re-checked on the switched body: the P3 debug
  # execution-view field comparison left with the class (b) comparators; P2's
  # named positions snapshot and its setNames(tq, ids) post-risk checks stay
  # in P2, whose closure no longer touches the book (the context builder
  # reads it), so they are outside the region and leave the census.
  ledgr_fold_envelope_plain = "match(differs, clean_k, 0L)",
  ledgr_fold_envelope_plain = "stats::setNames(pos, ids)"
  # LDG-3167: the handler's accounting fact splits leg fees by row position;
  # its former close/open name pair is gone.
)
ws4a_d3_hits <- function(fns) {
  unlist(lapply(names(fns), function(nm) {
    e <- if (nm %in% ws4a_d3_region) ws4a_book_region(fns[[nm]]) else fns[[nm]]
    h <- setdiff(unique(ws4a_name_keyed(e)), ws4a_d3_census[names(ws4a_d3_census) == nm])
    if (length(h)) paste0(nm, ": ", h)
  }))
}

testthat::test_that("[WS4a D3] the lot kernel and migrated book consumers index by position outside the census", {
  fns <- ws4a_sources()
  examined <- c(ws4a_d3_whole, ws4a_d3_region)
  testthat::expect_true(all(examined %in% names(fns)))
  testthat::expect_length(ws4a_d3_hits(fns[examined]), 0L)
  # Every census entry is still present: the census is exact, not a superset.
  found <- unlist(lapply(unique(names(ws4a_d3_census)), function(nm) {
    e <- if (nm %in% ws4a_d3_region) ws4a_book_region(fns[[nm]]) else fns[[nm]]
    paste(nm, unique(ws4a_name_keyed(e)))
  }))
  testthat::expect_setequal(paste(names(ws4a_d3_census), ws4a_d3_census), found)
  # Each large function's book region is found and non-empty.
  for (nm in ws4a_d3_region) testthat::expect_gt(length(ws4a_book_region(fns[[nm]])), 1L)
  testthat::expect_length(ws4a_hits(list(good = str2lang("function(b, pos) b$net_by_inst[[pos]]")), ws4a_name_keyed), 0L)
  testthat::expect_gt(length(ws4a_hits(list(bad = str2lang("function(b, id) b$net_by_inst[[id]]")), ws4a_name_keyed)), 0L)
  # Violating controls on production regions: a literal instrument index and a
  # match() lookup in the kernel; a new name-keyed site in a census boundary;
  # a name lookup in the run's book region.
  inject_hits <- function(nm, stmt) {
    bad <- fns[nm]
    bad[[nm]] <- ws4a_inject(bad[[nm]], stmt)
    ws4a_d3_hits(bad)
  }
  testthat::expect_gt(length(inject_hits("ledgr_lot_apply", "net <- book$net_by_inst[[\"synthetic\"]]")), 0L)
  testthat::expect_gt(length(inject_hits("ledgr_lot_apply", "pos <- match(input$instrument_id, book$ids)")), 0L)
  testthat::expect_gt(length(inject_hits("ledgr_disposition_post", "before <- state_value$positions[ids]")), 0L)
  testthat::expect_gt(length(inject_hits("ledgr_run_fold_impl", "initial_lot_state$net_by_inst <- opening_positions[instrument_ids]")), 0L)
})

# D7 on the merged kernel (Cut 28; LDG-3286 R132; seam seed v3 Section 6):
# the compensated (Kahan) step is inline in the scans of ledgr_lot_simple and
# ledgr_lot_general; the top-level-function probe marks each execution of the
# step and attributes it to its kernel invocation.
ws4a_d7_step <- quote(comp <- (t - realized) - y)
ws4a_d7_guard <- quote(if (consuming[[k]]) {
  y <- realized_delta[[k]] - comp
  t <- realized + y
  comp <- (t - realized) - y
  realized <- t
})
# M6: the guard removed, so an opening takes the step and keeps it.
ws4a_d7_m6 <- list(quote(y <- realized_delta[[k]] - comp), quote(t <- realized + y),
  quote(comp <- (t - realized) - y), quote(realized <- t))
# M6 discarded: an opening takes the step and restores the totals.
ws4a_d7_m6_discarded <- quote(if (consuming[[k]]) {
  y <- realized_delta[[k]] - comp
  t <- realized + y
  comp <- (t - realized) - y
  realized <- t
} else {
  saved <- c(realized, comp)
  y <- realized_delta[[k]] - comp
  t <- realized + y
  comp <- (t - realized) - y
  realized <- t
  realized <- saved[[1L]]
  comp <- saved[[2L]]
})
# Runs `call` with both kernels probed (the general kernel's step anchor
# expected `general_steps` times in its body) and returns its value and the
# kernel invocations.
ws4a_d7_probe <- function(call, general_steps = 1L) {
  rec <- ledgr_test_fn_probe(c("ledgr_lot_simple", "ledgr_lot_general"), mark = list(
    list(id = "step_simple", where = "ledgr_lot_simple", after = ws4a_d7_step),
    list(id = "step_general", where = "ledgr_lot_general", after = ws4a_d7_step, n = general_steps)))
  value <- call()
  list(value = value, inv = ledgr_test_probe_invocations(rec))
}

testthat::test_that("[WS4a D7] openings take no Kahan step and keep a nonzero compensation", {
  ns <- ws4a_ns()
  start <- ns$ledgr_lot_book(2L)
  start$realized_pnl <- 5
  start$realized_comp <- 1e-13
  no_kahan <- function(general_steps = 1L) {
    got <- ws4a_d7_probe(function() ns$ledgr_lot_opening(start, c(1L, 2L), c(3, -1.5), c(10, -2))$book, general_steps)
    nrow(got$inv) > 0L && all(got$inv$marks == 0L) && identical(got$value$realized_comp, start$realized_comp) &&
      identical(got$value$realized_pnl, start$realized_pnl)
  }
  testthat::expect_true(no_kahan())
  # M6 (an opening that takes the step and keeps it) and M6 discarded (takes
  # it and throws the result away): each applied to the product's general
  # kernel before the probe is built; the opening predicate rejects both.
  witness <- function(new, general_steps) {
    ledgr_test_mutate("ledgr_lot_general", replace = list(list(where = "ledgr_lot_general", old = ws4a_d7_guard, new = new)))
    no_kahan(general_steps)
  }
  testthat::expect_false(witness(ws4a_d7_m6, 1L))
  testthat::expect_false(witness(ws4a_d7_m6_discarded, 2L))
  # A fill takes exactly one step in each kernel invocation that returns a
  # result and none in one that returns NULL: on this book the simple kernel
  # declines (no capacity) and the general kernel takes the step.
  fill <- ws4a_d7_probe(function() ns$ledgr_lot_fill(start, 1L, 1L, 1, 10))
  testthat::expect_true(any(fill$inv$kind == "result"))
  testthat::expect_true(all(fill$inv$marks[fill$inv$kind == "result"] == 1L))
  testthat::expect_true(all(fill$inv$marks[fill$inv$kind == "NULL"] == 0L))
  testthat::expect_identical(fill$inv$scope, c("ledgr_lot_simple", "ledgr_lot_general"))
  testthat::expect_identical(fill$inv$kind, c("NULL", "result"))
  testthat::expect_identical(fill$inv$marks, c(0L, 1L))
})

# D11: every write of a position in P4, replay, dispositions and the
# settlement install reads the lot-derived net (net_by_inst, no arithmetic),
# or is one of these named sources.
ws4a_d11_sources <- c(
  # P4 (the envelope's p4_apply; Cut 28, LDG-3286 R133): the fill and
  # rejection records' instrument columns (run-axis indices, not positions);
  # P4 writes positions only from the lot net. The rejection record is the
  # typed, indexed one of LDG-3290 (holistic A H9).
  "ledgr_fold_envelope_plain/p4_apply" = "fl$pos[rows] <<- fill$pos",
  "ledgr_fold_envelope_plain/p4_apply" = "rj$pos[rows] <<- rejection$pos",
  # Replay: initial positions imported as given (cut 5 amendment); each
  # touched instrument's position_after from its applied rows (lot net).
  ledgr_replay_accounting_events = "positions <- stats::setNames(rep(0, length(ids)), ids)",
  ledgr_replay_accounting_events = "positions[matched] <- as.numeric(initial_positions[matched])",
  ledgr_replay_accounting_events = "positions[idx[last]] <- position_after[last]",
  # Settlement install: positions returned by the settlement boundary (LR-18
  # moves only its shape assertion into debug; the three sources stay in
  # production, LDG-3286 R232).
  ledgr_carrier_settlement_install = "positions <- value$positions",
  ledgr_carrier_settlement_install = "positions <- as.numeric(positions)",
  ledgr_carrier_settlement_install = "fold_state$positions <- positions"
)
ws4a_d11_hits <- function(fns) {
  unlist(lapply(names(fns), function(nm) {
    unlist(lapply(ws4a_assigns(fns[[nm]]), function(x) {
      # The fold's positions are `pos` in the envelope (Cut 28).
      if (!any(c("positions", "pos") %in% all.names(x[[2L]]))) return(NULL)
      rhs <- all.names(x[[3L]])
      from_net <- "net_by_inst" %in% rhs && !any(c("+", "-", "*", "/") %in% rhs)
      if (!from_net && !ws4a_txt(x) %in% ws4a_d11_sources[names(ws4a_d11_sources) == nm]) paste0(nm, ": ", ws4a_txt(x))
    }))
  }))
}

testthat::test_that("[WS4a D11] P4 and replay read positions from the lot-derived net", {
  fns <- ws4a_sources()
  examined <- fns[c("ledgr_fold_envelope_plain/p4_apply", "ledgr_replay_accounting_events", "ledgr_disposition_post",
    "ledgr_carrier_settlement_install")]
  testthat::expect_length(ws4a_d11_hits(examined), 0L)
  testthat::expect_true(any(grepl("net_by_inst", vapply(examined, ws4a_txt, ""))))
  # Every named source is still a write in its function.
  writes <- unlist(lapply(names(examined), function(nm) paste(nm, vapply(ws4a_assigns(examined[[nm]]), ws4a_txt, ""))))
  testthat::expect_true(all(paste(names(ws4a_d11_sources), ws4a_d11_sources) %in% writes))
  p4 <- function(stmt) {
    list("ledgr_fold_envelope_plain/p4_apply" = ws4a_inject(fns[["ledgr_fold_envelope_plain/p4_apply"]], stmt))
  }
  testthat::expect_gt(length(ws4a_d11_hits(p4("positions[[inst_idx]] <- positions[[inst_idx]] + qty"))), 0L)
  testthat::expect_gt(length(ws4a_d11_hits(p4("fold_state$positions <- planned"))), 0L)
  testthat::expect_gt(length(ws4a_d11_hits(p4("positions[[inst_idx]] <- lot_res$book$net_by_inst[[inst_idx]] + qty"))), 0L)
  # The changed settlement install (LR-18) is examined too (LDG-3286 R232).
  testthat::expect_gt(length(ws4a_d11_hits(list(ledgr_carrier_settlement_install =
    ws4a_inject(fns$ledgr_carrier_settlement_install, "fold_state$positions <- planned")))), 0L)
})

testthat::test_that("[WS4a D12a-c D12e] identity, dependency, export and compiled-default boundaries are unchanged", {
  root <- ledgr_test_source_root()
  records <- file.path(root, "dev", "bench", "v0_2_3_ws4a", "records")
  testthat::skip_if_not(dir.exists(records), "WS4a frozen detector records are in the source checkout only")
  frozen <- utils::read.csv(file.path(records, "detectors", "frozen.csv"), colClasses = "character")
  frozen <- stats::setNames(frozen$value, frozen$id)
  desc <- read.dcf(file.path(root, "DESCRIPTION"))
  deps <- function(d) {
    paste(gsub("\\s+", "", d[, intersect(c("Depends", "Imports", "LinkingTo", "Suggests"), colnames(d))]), collapse = ";")
  }
  ns_lines <- readLines(file.path(root, "NAMESPACE"))
  exports <- function(lines) {
    paste(sort(grep("^(export|S3method)\\(", lines, value = TRUE), method = "radix"), collapse = ";")
  }
  default_model <- function(f) deparse(formals(f)$compiled_accounting_model)
  testthat::expect_identical(deps(desc), frozen[["D12b"]])
  frozen_exports <- strsplit(frozen[["D12c"]], ";", fixed = TRUE)[[1L]]
  expected_exports <- paste(sort(c(
    setdiff(frozen_exports, c(
      "export(ledgr_backtest)", "export(ledgr_select_top_n)",
      "export(ledgr_signal_feature)", "export(ledgr_strategy_schedule)"
    )),
    'S3method("$",ledgr_pulse_context)',
    'S3method("$",ledgr_strategy_state_view)',
    'S3method("[[",ledgr_pulse_context)',
    'S3method("[[",ledgr_strategy_state_view)',
    "S3method(names,ledgr_pulse_context)",
    "S3method(str,ledgr_pulse_context)",
    "export(ledgr_schedule_due)", "export(ledgr_select_lowest)",
    "export(ledgr_select_top)", "export(ledgr_strategy_result)",
    "export(ledgr_target_adjust)"
  ), method = "radix"), collapse = ";")
  testthat::expect_identical(exports(ns_lines), expected_exports)
  testthat::expect_identical(default_model(ledgr_run), frozen[["D12e"]])
  changed <- desc
  changed[, "Imports"] <- paste0(changed[, "Imports"], ", newpkg")
  testthat::expect_false(identical(deps(changed), frozen[["D12b"]]))
  testthat::expect_false(identical(exports(c(ns_lines, "export(ledgr_new)")), expected_exports))
  flipped <- ledgr_run
  formals(flipped)$compiled_accounting_model <- "spot_fifo"
  testthat::expect_false(identical(default_model(flipped), frozen[["D12e"]]))

  # D12a: C1's recorded configuration hash is still config_hash() of its
  # recorded configuration; one changed configuration field breaks it.
  c1 <- utils::read.csv(file.path(records, "C1", "run.runs.csv"), colClasses = "character", check.names = FALSE)
  c1_hash <- function(json) {
    ledgr:::config_hash(yyjsonr::read_json_str(
      gsub("\\\\", "\\", json, fixed = TRUE),
      opts = yyjsonr::opts_read_json(arr_of_objs_to_df = FALSE, obj_of_arrs_to_df = FALSE, length1_array_asis = TRUE)
    ))
  }
  config_json <- c1[["config_json:character"]]
  config <- yyjsonr::read_json_str(
    gsub("\\\\", "\\", config_json, fixed = TRUE),
    opts = yyjsonr::opts_read_json(
      arr_of_objs_to_df = FALSE,
      obj_of_arrs_to_df = FALSE,
      length1_array_asis = TRUE
    )
  )
  testthat::expect_error(
    ledgr:::config_hash(config),
    class = "ledgr_invalid_config"
  )
  # The recorded expected difference of Cut 28 (LDG-3286 R134; pulse plumbing
  # Section 5 Q4, LR-12, LR-20): identity rule 5 -> 6 and both execution-mode
  # fields removed from the configuration (engine.execution_mode,
  # engine.checkpoint_every) and the runs table (execution_mode).
  ws4a_retired_fields <- c("engine/checkpoint_every", "engine/execution_mode")
  config$identity_rule_version <- 6L
  config$engine[c("checkpoint_every", "execution_mode")] <- NULL
  current_hash <- ledgr:::config_hash(config)
  edited <- config
  edited$initial_cash <- edited$initial_cash + 1
  testthat::expect_false(identical(ledgr:::config_hash(edited), current_hash))

  # D12a production predicate: a run built now by the production configuration
  # constructor and run store binds the runs table as C1's base record does
  # (A0's wall-clock and version exclusions aside), records C1's configuration
  # fields to two levels (strategy parameters are the run's own), and stores
  # config_hash() of its stored configuration. Control: one added field.
  db <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = db)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr_cost_zero())
  close(ledgr_run(exp, run_id = "d12a", seed = 1L))
  h <- ledgr_test_open_duckdb(db)
  runs <- DBI::dbGetQuery(h$con, "SELECT * FROM runs WHERE run_id = 'd12a'")
  ledgr_test_close_duckdb(h$con, h$drv)
  runs <- runs[setdiff(names(runs), c("created_at_utc", "engine_version"))]
  testthat::expect_identical(paste0(names(runs), ":", vapply(runs, function(x) paste(class(x), collapse = "/"), "")),
    setdiff(names(c1), "execution_mode:character"))
  read <- function(json) {
    yyjsonr::read_json_str(json, opts = yyjsonr::opts_read_json(
      arr_of_objs_to_df = FALSE, obj_of_arrs_to_df = FALSE, length1_array_asis = TRUE))
  }
  fields <- function(cfg) {
    sort(c(names(cfg), unlist(lapply(setdiff(names(cfg), c("strategy", "strategy_params")), function(k) {
      if (is.list(cfg[[k]]) && !is.null(names(cfg[[k]]))) paste0(k, "/", names(cfg[[k]]))
    }))))
  }
  stored <- read(runs$config_json)
  testthat::expect_identical(ledgr:::config_hash(stored), runs$config_hash)
  recorded_fields <- fields(read(gsub("\\\\", "\\", config_json, fixed = TRUE)))
  testthat::expect_identical(
    fields(stored),
    sort(c(
      setdiff(recorded_fields, ws4a_retired_fields),
      "strategy_state", "strategy_state/fields", "strategy_state/rule_version"
    ), method = "radix")
  )
  added <- utils::modifyList(stored, list(engine = list(added_field = 1)))
  testthat::expect_false(identical(fields(added), fields(stored)))
  testthat::expect_false(identical(ledgr:::config_hash(added), runs$config_hash))
})

testthat::test_that("[WS4a D15] the lot kernel never writes a book column by reference", {
  fns <- ws4a_sources()
  lot <- fns[grepl("^ledgr_lot_", names(fns))]
  check <- function(e) intersect(ws4a_heads(e), c("setv", "set", "setattr", ":=", "setDT"))
  testthat::expect_length(ws4a_hits(lot, check), 0L)
  bad <- ws4a_inject(fns$ledgr_lot_apply, "collapse::setv(book$lot_qty, 1L, 0)")
  testthat::expect_gt(length(ws4a_hits(list(kernel = bad), check)), 0L)

  # Runtime: a kernel call leaves its input book untouched.
  ns <- ws4a_ns()
  book <- ws4a_book()
  before <- unserialize(serialize(book, NULL))
  ns$ledgr_lot_fill(book, c(1L, 2L, 3L), c(-1L, 1L, 1L), c(2.5, 4, 1), c(99, 49, 10), c(0, 0.1, 0))
  testthat::expect_identical(book, before)
  by_reference <- function(b) {
    out <- ns$ledgr_lot_fill(b, 1L, 1L, 1, 101)
    collapse::setv(b$lot_qty, seq_along(out$book$lot_qty), out$book$lot_qty, vind1 = TRUE)
    out
  }
  shared <- unserialize(serialize(book, NULL))
  by_reference(shared)
  testthat::expect_false(identical(shared, before))
})

testthat::test_that("[WS4a D17 F4.35] the lot kernel computes no cash and openings move no cash", {
  fns <- ws4a_sources()
  kernel <- fns[intersect(ws4a_kernel_names, names(fns))]
  testthat::expect_length(kernel, length(ws4a_kernel_names))
  check <- function(e) grep("cash", all.names(e), value = TRUE)
  testthat::expect_length(ws4a_hits(kernel, check), 0L)
  # The merged kernel's arithmetic is in ledgr_lot_general (LDG-3286 R215).
  bad <- ws4a_inject(fns$ledgr_lot_general, "cash <- cash - qty * price")
  testthat::expect_gt(length(ws4a_hits(list(kernel = bad), check)), 0L)

  # Opening caller witness: an opening event replays with its published zero
  # cash effect and leaves cash unchanged.
  ns <- ws4a_ns()
  rows <- ns$ledgr_accounting_rows(
    event_id = "o1", run_id = "r", ts_utc = as.POSIXct("2020-01-02", tz = "UTC"),
    event_type = "CASHFLOW", instrument_id = "AAA", side = NA_character_, qty = 3,
    price = 12, fee = 0, event_seq = 1L,
    source = "opening_position", cash_delta = 0, position_delta = 3
  )
  prepared <- ns$ledgr_prepare_accounting_events(rows, "AAA")
  cash_after <- function(replay) replay(prepared, initial_cash = 100)$cash_after
  testthat::expect_identical(cash_after(ns$ledgr_replay_accounting_events), 100)
  mutant <- ns$ledgr_replay_accounting_events
  body(mutant) <- str2lang(sub(
    "ledgr_cash_scan(initial_cash, prepared$cash_delta)",
    "ledgr_cash_scan(initial_cash, prepared$cash_delta - prepared$lot_qty * prepared$lot_price)",
    paste(deparse(body(mutant), width.cutoff = 500L), collapse = "\n"),
    fixed = TRUE
  ))
  testthat::expect_false(identical(cash_after(mutant), 100))
})

testthat::test_that("[WS4a D18] a kernel call refuses duplicate instruments", {
  # LDG-3286 R217: every kernel caller hands distinct positions; the merged
  # kernel runs the package input checks in debug only.
  testthat::skip_if_not(get(".ledgr_debug", envir = asNamespace("ledgr")),
    "the duplicate-instrument refusal runs in debug only (pulse plumbing Section 4, Lot input/book/applied)")
  ns <- ws4a_ns()
  refuses <- function(kernel) ws4a_refused(kernel(ns$ledgr_lot_book(2L), c(1L, 1L), c(1L, 1L), c(1, 2), c(10, 11)))
  testthat::expect_true(refuses(ns$ledgr_lot_fill))
  testthat::expect_error(
    ns$ledgr_lot_fill(ns$ledgr_lot_book(2L), c(1L, 1L), c(1L, 1L), c(1, 2), c(10, 11)),
    class = "ledgr_invalid_lot_fill"
  )
  accepting <- function(book, pos, side, qty, price) {
    input <- list(operation = rep(ns$.ledgr_lot_fill, length(pos)), pos = pos, side = side, qty = qty,
      price = price, fee = numeric(length(pos)), position_before = rep(NA_real_, length(pos)),
      realized_model_pnl = rep(NA_real_, length(pos)))
    ns$ledgr_lot_apply(book, input)
  }
  testthat::expect_false(refuses(accepting))
})

testthat::test_that("[WS4a D19] no named-list FIFO implementation is defined", {
  fns <- ws4a_sources()
  fifo <- c(
    "ledgr_lot_state", "ledgr_lot_apply_fill", "ledgr_position_from_lots",
    "ledgr_lot_ensure_instrument", "ledgr_lot_values", "ledgr_lot_count",
    "ledgr_lot_apply_opening", "ledgr_lot_apply_event", "ledgr_lot_compact",
    "ledgr_lot_append_vectors", "ledgr_lot_direction", "ledgr_lot_state_from_opening",
    "ledgr_lot_state_from_events", "ledgr_lot_state_asof",
    "ledgr_compiled_spot_fifo_pack_lots", "ledgr_compiled_spot_fifo_unpack_lots"
  )
  testthat::expect_length(intersect(names(fns), fifo), 0L)
  testthat::expect_true("ledgr_lot_apply" %in% names(fns))
  with_old <- c(names(fns), "ledgr_lot_apply_fill")
  testthat::expect_gt(length(intersect(with_old, fifo)), 0L)
})

testthat::test_that("[WS4a D23] replay adds each published cash effect exactly once", {
  ns <- ws4a_ns()
  effects <- ws4a_fill_effects(c("BUY", "SELL"), c(2, 1), c(10, 12), c(1, 1))
  ev <- ns$ledgr_accounting_rows(
    event_id = c("e1", "e2"), run_id = c("r", "r"),
    ts_utc = as.POSIXct(c("2020-01-02 21:00:00", "2020-01-03 21:00:00"), tz = "UTC"),
    event_type = c("FILL", "FILL"), instrument_id = c("A", "A"), side = c("BUY", "SELL"),
    qty = c(2, 1), price = c(10, 12), fee = c(1, 1),
    cash_delta = effects$cash_delta, position_delta = effects$position_delta,
    event_seq = 1:2
  )
  cash_ok <- function(replay) {
    isTRUE(all.equal(replay(ns$ledgr_prepare_accounting_events(ev, "A"), initial_cash = 100)$cash, 100 - 21 + 11))
  }
  testthat::expect_true(cash_ok(ns$ledgr_replay_accounting_events))
  twice <- ns$ledgr_replay_accounting_events
  body(twice) <- str2lang(sub(
    "ledgr_cash_scan(initial_cash, prepared$cash_delta)",
    "ledgr_cash_scan(initial_cash, 2 * prepared$cash_delta)",
    paste(deparse(body(twice), width.cutoff = 500L), collapse = "\n"),
    fixed = TRUE
  ))
  testthat::expect_false(cash_ok(twice))
})

testthat::test_that("[WS4a D25] independent lot work is vectorized; replay applies whole blocks", {
  fns <- ws4a_sources()
  ops <- c("ledgr_lot_apply", "ledgr_lot_opening", "ledgr_lot_fill", "ledgr_lot_disposition", "ledgr_lot_input")
  # Lot work: a lot operation call, or a write to the book or to the kernel's
  # per-instrument lot and consumption vectors.
  lot_names <- c("book", "lot_qty", "lot_price", "offset", "capacity", "head", "tail", "net_by_inst", "cost_basis_by_inst",
    "q", "p", "off", "cap", "net", "remaining", "close_qty", "open_qty", "realized_close", "basis_delta", "new_basis", "steps")
  lot_work <- function(b) {
    c(intersect(ws4a_heads(b), ops),
      unlist(lapply(ws4a_assigns(b), function(x) intersect(all.names(x[[2L]]), lot_names))))
  }
  # The explicitly identified loops: the FIFO depth loop of the general
  # kernel; its ordered aggregate scan, which may write only the totals, the
  # inline compensated step's scalars and the per-event aggregate facts; the
  # simple kernel's ordered scan, held to the same scan-writes rule (Cut 28,
  # LDG-3286 R135); and replay's consecutive conflict-free block loop
  # (decision 6), which applies one whole block per operation call (its
  # field copy does no lot work). The refusal path's bisection in
  # ledgr_lot_first_failure (`while (failed - ok > 1L)`, about log2(n) kernel
  # calls) does no lot work in its body and needs no exemption.
  depth <- "while (length(active) > 0L)"
  scan <- "for (k in seq_len(m))"
  simple_scan <- "for (j in seq_len(m))"
  scan_writes <- c("total", "realized", "comp", "y", "t", "event_cost_basis", "event_realized")
  block <- "for (b in seq_along(starts))"
  # Callback loops (lapply and friends) may do no lot work at all.
  callback_check <- function(e) {
    callbacks <- Filter(function(x) {
      ws4a_head(x) %in%
        c("lapply", "vapply", "sapply", "Map", "mapply")
    }, ws4a_calls(e))
    unlist(lapply(callbacks, function(x) {
        unlist(lapply(ws4a_loop_bodies(x), lot_work))
    }))
  }
  check <- function(e) {
    c(callback_check(e), unlist(lapply(Filter(function(x) ws4a_head(x) %in% c("for", "while", "repeat"), ws4a_calls(e)), function(x) {
      header <- sub(" \\{.*$", "", ws4a_txt(x))
      body <- x[[length(x)]]
      if (header %in% c(depth, block)) return(NULL)
      if (header %in% c(scan, simple_scan)) {
        targets <- vapply(ws4a_assigns(body), function(a) {
          v <- a[[2L]]
          while (is.call(v)) v <- v[[2L]]
          as.character(v)
        }, "")
        return(if (!all(targets %in% scan_writes)) paste("aggregate scan writes", setdiff(targets, scan_writes)))
      }
      if (length(lot_work(body))) paste(header, "does lot work:", paste(unique(lot_work(body)), collapse = ","))
    })))
  }
  # LDG-3167: P4 applies the pulse's fills as one candidate block, so P4 and
  # its candidate join the examined functions. Cut 28 (LDG-3286 R135): the
  # whole merged kernel through the name map (the dispatcher, both kernels,
  # the operations, the merged input boundary, the block replay, the
  # refusal-path bisection, P4's checked fill and their helpers) and P4, the
  # envelope's p4_apply.
  kernel <- fns[c(intersect(ws4a_kernel_names, names(fns)), "ledgr_lot_apply_blocks", "ledgr_lot_tol",
    "ledgr_lot_head_sign", "ledgr_fill_deltas_finite", "ledgr_fold_envelope_plain/p4_apply")]
  testthat::expect_false(any(vapply(kernel, is.null, NA)))
  testthat::expect_length(ws4a_hits(kernel, check), 0L)
  p4_loop <- paste("for (i in seq_along(fill$k)) book <<- ledgr_lot_fill(book,",
    "fill$pos[[i]], fill$side[[i]], fill$qty[[i]], fill$price[[i]], fill$fee[[i]])$book")
  testthat::expect_gt(length(ws4a_hits(list(p4 = ws4a_inject(fns[["ledgr_fold_envelope_plain/p4_apply"]], p4_loop)), check)), 0L)
  headers <- function(f) vapply(Filter(function(x) ws4a_head(x) %in% c("for", "while"), ws4a_calls(f)), function(x) sub(" \\{.*$", "", ws4a_txt(x)), "")
  testthat::expect_true(all(c(depth, scan) %in% headers(fns$ledgr_lot_general)))
  testthat::expect_true(simple_scan %in% headers(fns$ledgr_lot_simple))
  testthat::expect_true(block %in% headers(fns$ledgr_lot_apply_blocks))
  scan_txt <- grep("^for \\(k in seq_len\\(m\\)\\)", vapply(Filter(function(x) ws4a_head(x) == "for",
    ws4a_calls(fns$ledgr_lot_general)), ws4a_txt, ""), value = TRUE)
  testthat::expect_length(scan_txt, 1L)
  testthat::expect_true(grepl("comp <- (t - realized) - y", scan_txt, fixed = TRUE))
  permitted <- str2lang("function(b, pos, q, basis) { b <- ledgr_lot_apply(b, pos); s <- 0; for (i in seq_along(basis)) s <- s + basis[[i]]; b }")
  per_instrument <- str2lang("function(b, pos, q) { for (k in seq_along(pos)) b <- ledgr_lot_fill(b, pos[k], 1L, q[k], 1); b }")
  testthat::expect_length(ws4a_hits(list(ok = permitted), check), 0L)
  testthat::expect_gt(length(ws4a_hits(list(bad = per_instrument), check)), 0L)
  # Violating controls on the kernel: an inline per-instrument segment write
  # in a loop, and lot work moved into the ordered aggregate scan.
  inline <- "for (k in seq_along(pos)) book$lot_qty[book$offset[pos[k]] + 1L] <- quantity[k]"
  testthat::expect_gt(length(ws4a_hits(list(kernel = ws4a_inject(fns$ledgr_lot_general, inline)), check)), 0L)
  # Callback controls: per-instrument dispatch through lapply (close review
  # re-review 1, N2).
  for (stmt in c(
    "lapply(seq_along(pos), function(k) ledgr_lot_fill(book, pos[k], 1L, quantity[k], 1))",
    "lapply(seq_along(pos), function(k) book$lot_qty[book$offset[pos[k]] + 1L] <- quantity[k])"
  )) testthat::expect_gt(length(ws4a_hits(
    list(kernel = ws4a_inject(fns$ledgr_lot_general, stmt)), check)), 0L)
  in_scan <- function(nm, old, new) {
    bad <- str2lang(sub(old, new, paste(deparse(fns[[nm]], width.cutoff = 500L), collapse = "\n"), fixed = TRUE))
    testthat::expect_false(identical(bad, fns[[nm]]), info = nm)
    length(ws4a_hits(list(kernel = bad), check))
  }
  testthat::expect_gt(in_scan("ledgr_lot_general", "event_realized[[k]] <- realized",
    "event_realized[[k]] <- realized; q[[k]] <- NA_real_"), 0L)
  testthat::expect_gt(in_scan("ledgr_lot_simple", "event_realized[[j]] <- realized",
    "event_realized[[j]] <- realized; q[[j]] <- NA_real_"), 0L)

  # Runtime: replaying one pulse's fills on distinct instruments is one
  # fill-operation call (blocks), not one call per instrument.
  ns <- ws4a_ns()
  effects <- ws4a_fill_effects(
    c("BUY", "BUY", "SELL", "SELL"), c(2, 1, 3, 1),
    c(10, 12, 9, 11), c(1, 0, 0.5, 0)
  )
  ev <- ns$ledgr_accounting_rows(
    event_id = paste0("e", 1:4), run_id = rep("r", 4),
    ts_utc = as.POSIXct("2020-01-02 21:00:00", tz = "UTC") + c(0, 0, 0, 86400),
    event_type = rep("FILL", 4), instrument_id = c("A", "B", "C", "A"), side = c("BUY", "BUY", "SELL", "SELL"),
    qty = c(2, 1, 3, 1), price = c(10, 12, 9, 11), fee = c(1, 0, 0.5, 0),
    cash_delta = effects$cash_delta, position_delta = effects$position_delta,
    event_seq = 1:4
  )
  prepared <- ns$ledgr_prepare_accounting_events(ev, c("A", "B", "C"))
  calls <- 0L
  fill <- ns$ledgr_lot_fill
  testthat::local_mocked_bindings(
    ledgr_lot_fill = function(...) {
      calls <<- calls + 1L
      fill(...)
    },
    .package = "ledgr"
  )
  ns$ledgr_replay_accounting_events(prepared)
  testthat::expect_identical(calls, 2L)
})

testthat::test_that("[WS4a replay blocks] block replay equals one operation per event", {
  ns <- ws4a_ns()
  ts <- as.POSIXct("2020-01-02 21:00:00", tz = "UTC")
  sell <- ws4a_fill_effects(c("SELL", "SELL"), c(2.5, 1.25), c(11.37, 20.11), c(0.4, 0.2))
  buy <- ws4a_fill_effects(c("BUY", "BUY"), c(3, 0.75), c(19.5, 33.3), c(0, 0.1))
  source <- rep(NA_character_, 9L)
  source[1:4] <- "opening_position"
  source[[7L]] <- "corporate_action_cash"
  source_fact_id <- rep(NA_character_, 9L)
  source_fact_id[[7L]] <- "cash-7"
  ev <- ns$ledgr_accounting_rows(
    event_id = paste0("e", 1:9), run_id = "r",
    ts_utc = ts + c(0, 0, 0, 0, 86400, 86400, 86400, 172800, 172800),
    event_type = c("CASHFLOW", "CASHFLOW", "CASHFLOW", "CASHFLOW", "FILL", "FILL", "CASHFLOW", "FILL", "FILL"),
    instrument_id = c("A", "A", "B", "C", "A", "B", "A", "B", "C"),
    side = c(NA, NA, NA, NA, "SELL", "SELL", NA, "BUY", "BUY"),
    qty = c(1.5, 1.75, 0.5, -2, 2.5, 1.25, NA, 3, 0.75),
    price = c(10.25, 10.5, 21, 30, 11.37, 20.11, NA, 19.5, 33.3),
    fee = c(0, 0, 0, 0, 0.4, 0.2, 0, 0, 0.1),
    cash_delta = c(0, 0, 0, 0, sell$cash_delta, 3.5, buy$cash_delta),
    position_delta = c(1.5, 1.75, 0.5, -2, sell$position_delta, 0, buy$position_delta),
    source = source, source_fact_id = source_fact_id,
    entitled_quantity = c(rep(NA_real_, 6L), 1, NA_real_, NA_real_),
    gross_cash_per_parent_unit = c(rep(NA_real_, 6L), 3.5, NA_real_, NA_real_),
    amount_policy_id = c(rep(NA_character_, 6L), "gross", NA_character_, NA_character_),
    posting_policy_id = c(rep(NA_character_, 6L), "effective_close", NA_character_, NA_character_),
    late_arrival = c(rep(NA, 6L), FALSE, NA, NA),
    affected_marked_exposure = c(rep(NA_real_, 6L), 0, NA_real_, NA_real_),
    event_seq = 1:9
  )
  prepared <- ns$ledgr_prepare_accounting_events(ev, c("A", "B", "C"))
  replay <- ns$ledgr_replay_accounting_events(prepared, initial_cash = 50)
  book <- ns$ledgr_lot_book(3L)
  rows <- which(prepared$operation != 2L)
  for (i in rows) {
    res <- if (prepared$operation[[i]] == 3L) {
      ns$ledgr_lot_opening(book, prepared$instrument_index[[i]], prepared$lot_qty[[i]], prepared$lot_price[[i]])
    } else {
      ns$ledgr_lot_fill(book, prepared$instrument_index[[i]], prepared$lot_side[[i]],
        prepared$lot_qty[[i]], prepared$lot_price[[i]], prepared$fee[[i]])
    }
    book <- res$book
    testthat::expect_identical(replay$event_realized[[i]], res$applied$event_realized)
    testthat::expect_identical(replay$event_cost_basis[[i]], res$applied$event_cost_basis)
    testthat::expect_identical(replay$position_after[[i]], res$applied$position_after)
    testthat::expect_identical(replay$close_qty[[i]], res$applied$close_qty)
    testthat::expect_identical(replay$open_qty[[i]], res$applied$open_qty)
  }
  testthat::expect_identical(replay$lot_state, book)
  testthat::expect_identical(replay$position_after[[7L]], book$net_by_inst[[1L]])
  # Cash adds each published effect once, in event order.
  effects <- c(0, 0, 0, 0, 2.5 * 11.37 - 0.4, 1.25 * 20.11 - 0.2, 3.5, -(3 * 19.5), -(0.75 * 33.3 + 0.1))
  testthat::expect_identical(replay$cash, Reduce(`+`, effects, 50))
  testthat::expect_identical(unname(replay$positions), book$net_by_inst)
})

testthat::test_that("[WS4a compiled boundary] pack and unpack gather typed lots and keep the Kahan state", {
  ns <- ws4a_ns()
  book <- ws4a_book()
  book$realized_comp <- -1.5 * 2^-52
  pack <- ns$ledgr_carrier_compiled_pack(book)
  testthat::expect_identical(pack$lot_inst_idx, c(1L, 1L, 2L))
  testthat::expect_identical(pack$lot_qty, c(2, 1.5, -3))
  batch <- c(pack, list(
    net_by_inst = book$net_by_inst, cost_basis_by_inst = book$cost_basis_by_inst,
    total_cost_basis = book$total_cost_basis, realized_pnl = book$realized_pnl,
    realized_comp = book$realized_comp
  ))
  unpacked <- ns$ledgr_carrier_compiled_unpack(batch, 3L)
  live <- function(b) ns$ledgr_lot_book_live(b)[c("pos", "qty", "price")]
  testthat::expect_identical(live(unpacked), live(book))
  testthat::expect_identical(unpacked[c("net_by_inst", "cost_basis_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")],
    book[c("net_by_inst", "cost_basis_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")])
  shuffled <- batch
  shuffled[c("lot_inst_idx", "lot_qty", "lot_price")] <- lapply(batch[c("lot_inst_idx", "lot_qty", "lot_price")], `[`, c(3L, 1L, 2L))
  testthat::expect_identical(live(ns$ledgr_carrier_compiled_unpack(shuffled, 3L)), live(book))
  dropped <- batch
  dropped$realized_comp <- 0
  testthat::expect_false(identical(ns$ledgr_carrier_compiled_unpack(dropped, 3L)$realized_comp, book$realized_comp))
})

testthat::test_that("[WS4a U-3164] book totals are typed scalars; empty operations keep the book and type their rows", {
  ns <- ws4a_ns()
  book <- ws4a_book()
  for (field in c("total_cost_basis", "realized_pnl", "realized_comp")) {
    controls <- list(integer = 0L, two = c(book[[field]], 1), empty = numeric(), na = NA_real_)
    for (name in names(controls)) {
      bad <- book
      bad[[field]] <- controls[[name]]
      testthat::expect_false(is.null(ns$ledgr_lot_book_problem(bad)), info = paste(field, name))
    }
  }
  # The review's control: a length-2 and a length-0 total that concatenate to three.
  bad <- book
  bad$total_cost_basis <- c(0, 1)
  bad$realized_pnl <- numeric()
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(bad)))
  typed_empty <- function(applied) {
    identical(names(applied), c("position_before", "position_after", "close_qty", "open_qty", "realized_close",
      "realized_delta", "event_realized", "event_cost_basis")) &&
      all(vapply(applied, function(v) is.double(v) && length(v) == 0L, logical(1)))
  }
  empty <- list(
    opening = ns$ledgr_lot_opening(book, integer(), numeric(), numeric()),
    fill = ns$ledgr_lot_fill(book, integer(), integer(), numeric(), numeric()),
    disposition = ns$ledgr_lot_disposition(book, integer(), integer(), numeric(), numeric())
  )
  for (name in names(empty)) {
    testthat::expect_identical(empty[[name]]$book, book, info = name)
    testthat::expect_true(typed_empty(empty[[name]]$applied), info = name)
  }
})

testthat::test_that("[WS4a V-book F4.12] aggregates are exact reductions at construction and exact zero when flat", {
  ns <- ws4a_ns()
  # The review's control: one lot of 1e9 whose cached net is corrupted to 1e9 + 1.
  big <- ns$ledgr_lot_book_from_opening("AAA", c(AAA = 1e9), c(AAA = 3.25))
  testthat::expect_null(ns$ledgr_lot_book_problem(big))
  corrupt <- big
  corrupt$net_by_inst[[1L]] <- 1e9 + 1
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(corrupt)))
  basis <- big
  basis$cost_basis_by_inst[[1L]] <- 42
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(basis)))
  # A book reached by fills: buy 1e9, buy 0.1, sell 1e9 leaves a 0.1 lot under
  # a cached net of 0.10000002384, as on the base. No bound in terms of the
  # live lots admits it and refuses the corruption above, so books reached by
  # transitions are checked only where the arithmetic is exact.
  drift <- ns$ledgr_lot_book(1L)
  drift <- ns$ledgr_lot_fill(drift, 1L, 1L, 1e9, 1)$book
  drift <- ns$ledgr_lot_fill(drift, 1L, 1L, 0.1, 1)$book
  drift <- ns$ledgr_lot_fill(drift, 1L, -1L, 1e9, 1)$book
  testthat::expect_identical(ns$ledgr_lot_book_live(drift)$qty, 0.1)
  testthat::expect_false(identical(drift$net_by_inst, 0.1))
  testthat::expect_null(ns$ledgr_lot_book_problem(drift, reduction = FALSE))
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(drift)))
  flat <- ws4a_book()
  flat$net_by_inst[[3L]] <- 1e-300
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(flat, reduction = FALSE)))
  # Production boundaries: fold entry and the compiled unpack accept the
  # drifted book; the opening construction refuses a corrupted opening.
  imported <- ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL, lot_state = drift), "AAA")
  testthat::expect_identical(imported$lot_state, drift)
  batch <- c(ns$ledgr_carrier_compiled_pack(drift),
    drift[c("net_by_inst", "cost_basis_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")])
  testthat::expect_identical(ns$ledgr_carrier_compiled_unpack(batch, 1L)$net_by_inst, drift$net_by_inst)
  opening <- ns$ledgr_lot_opening
  for (field in c("net_by_inst", "cost_basis_by_inst")) {
    testthat::local_mocked_bindings(
      ledgr_lot_opening = function(book, pos, qty, price) {
        out <- opening(book, pos, qty, price)
        out$book[[field]][pos] <- out$book[[field]][pos] * (1 + 1e-12)
        out
      },
      .package = "ledgr"
    )
    testthat::expect_error(
      ns$ledgr_lot_book_from_opening(c("AAA", "BBB"), c(AAA = 2, BBB = -1), c(AAA = 10, BBB = 5)),
      class = "ledgr_lot_state_invariant", info = field
    )
  }
})

testthat::test_that("[WS4a V-applied-row] the close/open split is checked against the lots before and after", {
  # LDG-3286 R218: the merged kernel runs the applied-row split check in
  # debug only (pulse plumbing Section 4, Lot input/book/applied).
  testthat::skip_if_not(get(".ledgr_debug", envir = asNamespace("ledgr")), "the applied-row split check runs in debug only")
  ns <- ws4a_ns()
  book <- ws4a_book()
  applied <- ns$ledgr_lot_applied
  seen <- NULL
  testthat::local_mocked_bindings(
    ledgr_lot_applied = function(...) {
      seen <<- list(...)
      applied(...)
    },
    .package = "ledgr"
  )
  # A pure close of 2 from the 3.5 AAA holding: closes 2, opens nothing.
  out <- ns$ledgr_lot_fill(book, 1L, -1L, 2, 105)
  testthat::expect_identical(c(out$applied$close_qty, out$applied$open_qty), c(2, 0))
  testthat::expect_identical(c(seen$lots$before, seen$lots$after), c(1, 1))
  testthat::expect_identical(do.call(applied, seen), out$applied)
  split <- function(close, open) do.call(applied, utils::modifyList(seen, list(close_qty = close, open_qty = open)))
  testthat::expect_error(split(1, 1), class = "ledgr_lot_state_invariant")
  testthat::expect_error(split(0, 2), class = "ledgr_lot_state_invariant")
  testthat::expect_error(split(1.5, 0), class = "ledgr_lot_state_invariant")
  testthat::expect_error(split(2, 1), class = "ledgr_lot_state_invariant")
  # A reversal: selling 5 from 3.5 closes 3.5 and opens 1.5; reported as a
  # pure close it is refused.
  out <- ns$ledgr_lot_fill(book, 1L, -1L, 5, 105)
  testthat::expect_identical(c(out$applied$close_qty, out$applied$open_qty), c(3.5, 1.5))
  testthat::expect_identical(c(seen$lots$before, seen$lots$after, seen$lots$steps), c(1, -1, 2))
  testthat::expect_error(split(5, 0), class = "ledgr_lot_state_invariant")
  # Signed openings: a sell of 2 against +2 then -1 closes 2 and opens nothing,
  # as on the base (re-review 1, N1).
  b <- ns$ledgr_lot_book_from_opening("S", lots = list(
    instrument_id = c("S", "S"), qty = c(2, -1), price = c(10, 10)))
  out <- ns$ledgr_lot_fill(b, 1L, -1L, 2, 10)
  testthat::expect_identical(out$book$net_by_inst, -1)
  testthat::expect_identical(c(out$applied$close_qty, out$applied$open_qty), c(2, 0))
})

# The two multi-error controls of the workstream 12 close review (F1), and
# their reversals. Each expects the base 953338df condition class and message,
# confirmed by running the same ledgers against the base library.
testthat::test_that("[WS4a F1] replay refuses the earliest failing event with the base precedence", {
  ns <- ws4a_ns()
  d1 <- as.POSIXct("2020-01-02 21:00:00", tz = "UTC")
  disp <- function(x, event_seq) {
    ns$ledgr_accounting_rows(
      event_id = paste0("e", event_seq), run_id = "r",
      ts_utc = d1 + 86400 * x$day, event_type = "DISPOSITION",
      instrument_id = x$id, side = NA_character_, qty = x$quantity,
      price = x$mark, fee = 0, event_seq = event_seq,
      cash_delta = x$before * x$mark, position_delta = -x$before,
      source = "corporate_action_disposition", source_fact_id = paste0("f-", x$id),
      disposition_policy_id = "p", disposition_choice = "last_mark",
      disposition_basis = "evidence", mark_source = "current_close",
      mark_source_ts_utc = as.POSIXct("2020-01-03 21:00:00", tz = "UTC"),
      mark_age = 0L, affected_marked_exposure = abs(x$before * x$mark),
      position_before = x$before, realized_model_pnl = x$pnl
    )
  }
  # Buys AAA 2 at 10 and BBB 3 at 20, then the given dispositions.
  replay <- function(...) {
    d <- list(...)
    fills <- ledgr_test_complete_fill_rows(data.frame(
      event_id = c("e1", "e2"), run_id = "r", ts_utc = d1,
      event_type = "FILL", instrument_id = c("AAA", "BBB"),
      side = "BUY", qty = c(2, 3), price = c(10, 20), fee = 0,
      event_seq = 1:2, stringsAsFactors = FALSE
    ))
    dispositions <- Map(disp, d, seq_along(d) + 2L)
    ev <- do.call(rbind, c(list(fills), dispositions))
    ns$ledgr_replay_accounting_events(ns$ledgr_prepare_accounting_events(ev, c("AAA", "BBB")))
  }
  witness_a <- list(id = "AAA", before = 2, quantity = 2, mark = 12, pnl = 999, day = 1)
  malformed_b <- list(id = "BBB", before = 2, quantity = 2.5, mark = 25, pnl = 10, day = 1)
  live_b <- list(id = "BBB", before = 2, quantity = 2, mark = 25, pnl = 10, day = 1)
  witness <- "^DISPOSITION realized model PnL does not match canonical FIFO realization[.]$"
  exhaust <- "^DISPOSITION must consume the position and every live lot exactly[.]$"
  malformed <- "^DISPOSITION lot metadata is malformed[.]$"
  testthat::expect_identical(replay(utils::modifyList(witness_a, list(pnl = 4)))$realized_delta[[3L]], 4)
  # A witness error followed by a malformed quantity; then by a leftover live lot.
  testthat::expect_error(replay(witness_a, malformed_b), witness, class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(replay(witness_a, live_b), witness, class = "ledgr_invalid_ledger_meta")
  # The same pairs a day apart (separate blocks), and reversed.
  later <- function(x) utils::modifyList(x, list(day = 2))
  testthat::expect_error(replay(witness_a, later(malformed_b)), witness, class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(replay(witness_a, later(live_b)), witness, class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(replay(malformed_b, witness_a), malformed, class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(replay(live_b, witness_a), exhaust, class = "ledgr_lot_state_invariant")
  # Within one event, exhaustion precedes the witness.
  testthat::expect_error(replay(utils::modifyList(live_b, list(pnl = 999))), exhaust, class = "ledgr_lot_state_invariant")
})

# --- LDG-3165: typed observation and decision -------------------------------

# The v0.2.0.1 availability witness (helper-availability-v0-2-0-1-witnesses.R,
# unchanged): a changing context with held nonmembers, halted (restricted)
# instruments, a stale mark and an early stop. Returns the run's handle or
# its error.
ws4a_v201_run <- function(run_id = "ws4a-3165") {
  f <- availability_v201_fold_fixture()
  snap <- ledgr_snapshot_from_df(f$bars, instruments_df = f$instruments,
    db_path = tempfile(fileext = ".duckdb"), snapshot_id = "witness", facts = f$facts,
    price_basis = "split_adjusted")
  withr::defer(ledgr_snapshot_close(snap), envir = parent.frame())
  withr::local_options(list(ledgr.v201.interrupt_at = "", ledgr.v201.fail_at = "",
    ledgr.v201.increase_nonmember_at = "", ledgr.v201.exit_eee_from = ""))
  exp <- ledgr_experiment(snap, availability_v201_fold_strategy, universe = ledgr_universe_members("U"),
    valuation_policy = ledgr_valuation_stale(max_sessions = 2L, exhausted = "refuse"),
    corporate_action_policy = ledgr_corporate_actions(held_terminal_position = "refuse"),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1e6))
  out <- tryCatch(ledgr_run(exp, run_id = run_id), error = identity)
  if (!inherits(out, "error")) close(out)
  out
}

# [WS4a V-packet U-3165] and its capture ws4a_v201_groups() retired at Cut 28
# (LDG-3286 R138, R193; LR-13, pulse plumbing Section 4 'Packet/data/
# execution'): the fold builds no P1 packet groups, and the debug comparator
# of the lean packet with the package's was deleted with the class (b)
# comparators (Cut 28 decision 4); no replacement detector is claimed.
# No-lookahead stays witnessed at the fold's own context by [WS4a D5 D21].
#
# [WS4a V-decision U-3165] retired at Cut 28 (LDG-3286 R139; LR-13, pulse
# plumbing Section 4 'Decision/execution-view'): ledgr_carrier_decision()
# left with the old fold; the external strategy-return refusals (missing or
# NA targets) stay witnessed by [WS4a missing targets] through ledgr_run().
# F4.19: the adapter's packet columns against its provider and valuation
# inputs, field by field; returns the fields that differ.
ws4a_f419 <- function(view, valuation, cols) {
  ns <- ws4a_ns()
  plain <- function(x) unname(x)
  text <- ns$ledgr_carrier_restriction_text(list(restriction_count = cols$restriction_count,
    restriction_offset = cols$restriction_offset, restriction_code = cols$restriction_code))
  ok <- c(
    context_pos = identical(cols$context_pos, as.integer(plain(valuation$source_row))),
    mark = identical(cols$mark, plain(valuation$mark)),
    reference = identical(cols$reference, plain(valuation$reference)),
    source_ts = identical(cols$source_ts, as.numeric(plain(valuation$source_ts))),
    mark_age = identical(cols$mark_age, plain(valuation$age)),
    mark_source = identical(ns$ledgr_carrier_mark_source_text(cols$mark_source), plain(valuation$source)),
    priced = identical(cols$priced, plain(valuation$priced)),
    permissible = identical(cols$permissible, plain(valuation$permissible)),
    frozen = identical(cols$frozen, plain(valuation$frozen)),
    member = identical(cols$member, plain(view$member)),
    held = identical(cols$held, plain(view$held)),
    target_restricted = identical(cols$target_restricted, plain(view$target_restricted)),
    restriction_reason = identical(text$reason, plain(view$target_restriction_reason)),
    restriction_reasons = identical(text$reasons, plain(view$target_restriction_reasons)),
    status = identical(ns$.ledgr_carrier_status_levels[cols$status], plain(view$status)),
    lifetime = identical(ns$.ledgr_carrier_lifetime_levels[cols$lifetime], plain(view$lifetime)),
    terminal_event = identical(cols$terminal_event, plain(view$terminal_event)),
    lifetime_fact_id = identical(cols$lifetime_fact_id, plain(view$lifetime_fact_id))
  )
  names(ok)[!ok]
}

testthat::test_that("[WS4a F4.19] the provider adapter keeps unpriced provenance field by field", {
  ns <- ws4a_ns()
  ids <- c("AAA", "BBB", "CCC")
  pulses <- as.POSIXct("2021-01-04 21:00:00", tz = "UTC") + 86400 * 0:4
  close <- rbind(AAA = c(10, 11, 12, 13, 14), BBB = c(20, NA, NA, NA, NA), CCC = c(30, 31, 32, NA, NA))
  # BBB's last close is four sessions old: expired and unpriced under a
  # one-session limit, its reference, source time and age retained; CCC is
  # stale; under "freeze" the held BBB is frozen at its reference.
  valuation_at <- function(exhausted) {
    ns$ledgr_availability_valuation_state(list(close = close), ids, pulses, 2L, exhausted)$advance(
      5L, c("CCC", "BBB", "AAA"), held = c(TRUE, TRUE, FALSE))
  }
  status <- stats::setNames(c("active", "halted", "active"), c("CCC", "BBB", "AAA"))
  lifetime <- stats::setNames(c("known_active", "known_inactive", "unknown"), names(status))
  restrictions <- ns$ledgr_availability_restrictions(status, lifetime, TRUE, TRUE)
  axis <- names(status)
  view <- c(list(axis = axis, members = c("CCC", "AAA"),
    member = stats::setNames(c(TRUE, FALSE, TRUE), axis), held = stats::setNames(c(TRUE, TRUE, FALSE), axis),
    target_restricted = restrictions$restricted, target_restriction_reason = restrictions$reason,
    target_restriction_reasons = restrictions$reasons, status = status, lifetime = lifetime,
    terminal_event = stats::setNames(c("", "delisted", ""), axis),
    lifetime_fact_id = stats::setNames(c("", "f-1", ""), axis)))
  for (exhausted in c("refuse", "freeze")) {
    valuation <- valuation_at(exhausted)
    v <- ns$ledgr_availability_restrict_frozen(view, valuation)
    cols <- ns$ledgr_carrier_provider_view(v, valuation)
    testthat::expect_identical(ws4a_f419(v, valuation, cols), character(), info = exhausted)
    # The expired holding: no mark, its provenance kept.
    testthat::expect_true(is.na(cols$mark[[2L]]) || exhausted == "freeze")
    testthat::expect_identical(c(cols$reference[[2L]], cols$mark_age[[2L]]), c(20, 4))
    testthat::expect_false(is.na(cols$source_ts[[2L]]))
  }
  testthat::expect_identical(ns$ledgr_carrier_mark_source_text(cols$mark_source), c("stale_close", "frozen_close", "current_close"))
  # Controls: an adapter that erases the age, the source or the reference of
  # an unpriced mark fails the check.
  valuation <- valuation_at("refuse")
  cols <- ns$ledgr_carrier_provider_view(view, valuation)
  unpriced <- !cols$priced
  erased <- list(mark_age = replace(cols$mark_age, unpriced, NA_integer_),
    mark_source = replace(cols$mark_source, unpriced, 1L), reference = replace(cols$reference, unpriced, NA_real_))
  for (field in names(erased)) {
    bad <- cols
    bad[[field]] <- erased[[field]]
    testthat::expect_identical(ws4a_f419(view, valuation, bad), field, info = field)
  }

  # Production: every adapter call of the witness run keeps every field.
  diffs <- character()
  calls <- 0L
  adapter <- ns$ledgr_carrier_provider_view
  testthat::local_mocked_bindings(
    ledgr_carrier_provider_view = function(view, valuation) {
      out <- adapter(view, valuation)
      calls <<- calls + 1L
      diffs <<- c(diffs, ws4a_f419(view, valuation, out))
      out
    },
    .package = "ledgr"
  )
  ws4a_v201_run()
  testthat::expect_gt(calls, 5L)
  testthat::expect_identical(diffs, character())
})

testthat::test_that("[WS4a D16] the provider adapter converts each produced view once", {
  ns <- ws4a_ns()
  count_views <- function(second = FALSE) {
    n <- c(adapter = 0L, views = 0L)
    adapter <- ns$ledgr_carrier_provider_view
    valuation_state <- ns$ledgr_availability_valuation_state
    restrict <- ns$ledgr_availability_restrict_frozen
    testthat::local_mocked_bindings(
      ledgr_carrier_provider_view = function(...) {
        n[["adapter"]] <<- n[["adapter"]] + 1L
        adapter(...)
      },
      # Each produced view advances the valuation state exactly once.
      ledgr_availability_valuation_state = function(...) {
        s <- valuation_state(...)
        advance <- s$advance
        s$advance <- function(...) {
          n[["views"]] <<- n[["views"]] + 1L
          advance(...)
        }
        s
      },
      # Control: a second conversion of the same view.
      ledgr_availability_restrict_frozen = function(view, valuation) {
        out <- restrict(view, valuation)
        if (second) ns$ledgr_carrier_provider_view(out, valuation)
        out
      },
      .package = "ledgr"
    )
    ws4a_v201_run()
    n
  }
  once <- function(n) n[["views"]] > 0L && identical(n[["adapter"]], n[["views"]])
  testthat::expect_true(once(count_views()))
  testthat::expect_false(once(count_views(second = TRUE)))
})

# A fixture file redefining ledgr_fold_envelope_plain with `stmt` added at
# the start of its stage closure `closure` (the rebuilt phase checker reads
# the envelope's closures; Cut 28).
ws4a_envelope_fixture <- function(closure, stmt) {
  envelope <- ws4a_sources()$ledgr_fold_envelope_plain
  body <- envelope[[3L]]
  hit <- 0L
  for (k in seq_along(body)[-1L]) {
    s <- body[[k]]
    if (is.call(s) && identical(s[[1L]], as.name("<-")) && identical(s[[2L]], as.name(closure))) {
      body[[k]][[3L]] <- ws4a_inject(s[[3L]], stmt)
      hit <- hit + 1L
    }
  }
  stopifnot(hit == 1L)
  envelope[[3L]] <- body
  path <- tempfile(fileext = ".R")
  writeLines(c("ledgr_fold_envelope_plain <-", deparse(envelope, width.cutoff = 500L)), path)
  path
}

# D5: names that only the execution packet carries.
ws4a_execution_names <- c("execution", "exec_ts", "has_next", "next_bar", "next_bars")
# D5's predicate: an execution-only name, the execution packet object, or one
# of its next-bar price columns under any name, anywhere in `x`.
ws4a_p2_leaks <- function(x, execution, depth = 0L) {
  if (!is.list(x) || depth > 4L) return(character())
  carried <- if (is.null(execution)) {
    list()
  } else {
    c(list(execution), if (isTRUE(execution$has_next)) execution[c("open", "high", "low", "close")])
  }
  same <- vapply(x, function(v) any(vapply(carried, identical, logical(1), v)), logical(1))
  hits <- c(intersect(names(x), ws4a_execution_names), if (any(same)) "execution packet value")
  unname(c(hits, unlist(lapply(x, ws4a_p2_leaks, execution = execution, depth = depth + 1L))))
}

testthat::test_that("[WS4a D5 D21] P2's input carries no execution-packet field; P3-P5 read no history", {
  ns <- ws4a_ns()
  # Cut 28 (LDG-3286 R140; seam seed v3 Section 7.2): the context P2 hands
  # the strategy is built by the package builder ledgr_pulse_context_build
  # (S1, wrapped), correlated with the fold's p2_decide window (S2). Each
  # pulse's next bar is read from the test-owned fixture planes in run-axis
  # order, then taken on the pulse's context universe.
  f <- availability_v201_fold_fixture()
  bar_ts <- sort(unique(f$bars$ts_utc))
  bar_ids <- sort(unique(f$bars$instrument_id))
  plane <- function(field) {
    m <- matrix(NA_real_, length(bar_ids), length(bar_ts), dimnames = list(bar_ids, NULL))
    m[cbind(match(f$bars$instrument_id, bar_ids), match(f$bars$ts_utc, bar_ts))] <- as.numeric(f$bars[[field]])
    m
  }
  planes <- lapply(stats::setNames(nm = c("open", "high", "low", "close")), plane)
  next_col <- function(ts_iso) {
    match(as.numeric(as.POSIXct(ts_iso, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")),
      as.numeric(bar_ts)) + 1L
  }
  next_bar <- function(ts_iso, universe) {
    j <- next_col(ts_iso)
    if (is.na(j) || j > length(bar_ts)) return(list(has_next = FALSE))
    c(list(has_next = TRUE), lapply(planes, function(p) unname(p[universe, j])))
  }
  # The frozen projection of a delivered context: its fields and its pulse
  # lookup's values, without functions or environments.
  frozen <- function(x) is.null(ledgr_test_probe_problem(x))
  projection <- function(ctx) {
    lookup <- unclass(ctx)$.pulse_lookup
    c(Filter(frozen, unclass(ctx)), list(lookup = Filter(frozen, mget(ls(lookup, all.names = TRUE), envir = lookup))))
  }
  build <- ns$ledgr_pulse_context_build
  plan <- ns$ledgr_plan_pulse
  leak_run <- function(leak) {
    state <- new.env()
    state$inside <- FALSE
    state$hits <- character()
    state$builds <- integer()
    state$outside <- 0L
    state$planned <- list()
    rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(
      enter = function(ev) {
        state$inside <- TRUE
        state$entry <- ev$entry
        state$n <- 0L
      },
      exit = function(ev, value) {
        state$inside <- FALSE
        if (!isTRUE(value$skip)) state$builds <- c(state$builds, state$n)
        value
      })))
    testthat::local_mocked_bindings(
      ledgr_pulse_context_build = function(...) {
        ctx <- build(...)
        if (!state$inside) {
          state$outside <- state$outside + 1L
          return(ctx)
        }
        state$n <- state$n + 1L
        state$ts <- ctx$ts_utc
        nb <- next_bar(ctx$ts_utc, ctx$universe)
        # Controls: the next bar handed to the strategy inside its context, as
        # the packet or as one unlabeled price column.
        if (leak != "none" && isTRUE(nb$has_next)) {
          x <- unclass(ctx)
          if (leak == "packet") x$execution <- nb
          if (leak == "column") x$extra <- nb$open
          ctx <- structure(x, class = class(ctx))
        }
        state$hits <- c(state$hits, ws4a_p2_leaks(projection(ctx), nb))
        ctx
      },
      # Planning: the planner takes the next bar where P3 plans; its inputs
      # carry no observation or context.
      ledgr_plan_pulse = function(...) {
        args <- list(...)
        state$planned[[length(state$planned) + 1L]] <- list(next_open = unname(as.numeric(args$next_open)),
          exec_ts = args$exec_ts, ids = args$instrument_ids, col = next_col(state$ts),
          observation = intersect(names(args), c("observation", "ctx", "history", "data")),
          context = any(vapply(args, inherits, NA, "ledgr_pulse_context")))
        plan(...)
      },
      .package = "ledgr"
    )
    ws4a_v201_run()
    ledgr_test_probe_check(rec, fired = "p2_decide")
    state
  }
  clean <- leak_run("none")
  # Exactly one fold builder call per decided pulse; none counted outside
  # the fold window.
  testthat::expect_gt(length(clean$builds), 0L)
  testthat::expect_true(all(clean$builds == 1L))
  testthat::expect_identical(clean$hits, character())
  testthat::expect_gt(length(clean$planned), 0L)
  for (p in clean$planned) {
    testthat::expect_identical(p$observation, character())
    testthat::expect_false(p$context)
  }
  # The test-owned planes are the planner's next bar (run-axis order) on
  # every planned pulse with an execution bar.
  with_next <- Filter(function(p) !is.na(p$exec_ts) && !all(is.na(p$next_open)), clean$planned)
  testthat::expect_gt(length(with_next), 0L)
  for (p in with_next) {
    testthat::expect_true(is.finite(p$exec_ts))
    testthat::expect_identical(unname(planes$open[p$ids, p$col]), p$next_open)
  }
  testthat::expect_true(all(c("execution", "execution packet value") %in% leak_run("packet")$hits))
  testthat::expect_identical(unique(leak_run("column")$hits), "execution packet value")
  testthat::expect_identical(ws4a_p2_leaks(list(history_bars = list(next_bar = 1)), NULL), "next_bar")

  # D21: the phase checker, rebuilt on the fold's stages (Cut 28, LDG-3291 rows
  # R044/R196), finds no history or substrate access in P3-P5; an injected P3
  # history read in a fixture envelope is a finding.
  root <- ledgr_test_source_root()
  checker <- new.env(parent = baseenv())
  sys.source(file.path(root, "tools", "check-fold-phase-contract.R"), envir = checker)
  files <- list.files(file.path(root, "R"), "\\.R$", full.names = TRUE)
  stages <- "ledgr_fold_envelope_plain/(p3_plan|p4_apply|p5_commit)"
  rx <- paste0("^substrate_reference:", stages, "|^service_owner:", stages, ":decision_history")
  findings <- checker$ledgr_fold_phase_source_findings(files)
  testthat::expect_false(any(grepl("^(envelope|stage)_missing", findings)))
  testthat::expect_length(grep(rx, findings, value = TRUE), 0L)
  bad <- ws4a_envelope_fixture("p3_plan", "services$history_substrate$read(1L)")
  testthat::expect_gt(length(grep(rx, checker$ledgr_fold_phase_source_findings(c(files, bad)), value = TRUE)), 0L)
})

testthat::test_that("[WS4a D4] the strategy return is normalized once per decided pulse", {
  ns <- ws4a_ns()
  normalize <- ns$ledgr_validate_strategy_targets
  risk <- ns$ledgr_apply_risk_plan
  # Cut 28 (LDG-3286 R141; seam seed v3 Section 7.2): the decided pulses are
  # the exits of the fold's p2_decide (S2) without a skip or a stop; the
  # merged target validator is counted (S1). The control: the merged risk
  # function validating the targets a second time.
  counts <- function(run, second = FALSE) {
    n <- new.env()
    n$normalize <- 0L
    n$decided <- 0L
    n$risk <- 0L
    rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(exit = function(ev, value) {
      if (!isTRUE(value$skip) && !isTRUE(value$stop)) n$decided <- n$decided + 1L
      value
    })))
    testthat::local_mocked_bindings(
      ledgr_validate_strategy_targets = function(...) {
        n$normalize <- n$normalize + 1L
        normalize(...)
      },
      ledgr_apply_risk_plan = function(sq, steps, equity, close, ids) {
        n$risk <- n$risk + 1L
        out <- risk(sq, steps, equity, close, ids)
        if (second) ns$ledgr_validate_strategy_targets(stats::setNames(out, ids), ids)
        out
      },
      .package = "ledgr"
    )
    run()
    ledgr_test_probe_check(rec, fired = "p2_decide")
    as.list(n)
  }
  once <- function(n) n$decided > 0L && identical(n$normalize, n$decided)
  dense <- function() {
    snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      target <- ctx$hold()
      target[[1L]] <- 1
      target
    }, cost_model = ledgr_cost_zero())
    close(ledgr_run(exp, run_id = "d4-dense"))
  }
  testthat::expect_true(once(counts(ws4a_v201_run)))
  testthat::expect_true(once(counts(dense)))
  # Cut 28 amendment_ws49 (4), LDG-3286 row R141: the control wraps the merged
  # risk function, which runs only for a plan with a risk step (the fast path
  # skips an empty plan), so one fixture carries a risk step and the control
  # fires on it, as R040's companion does.
  with_risk <- function() {
    snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      target <- ctx$hold()
      target[[1L]] <- 1
      target
    }, cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_chain(ledgr_risk_long_only()))
    close(ledgr_run(exp, run_id = "d4-risk"))
  }
  risk_counts <- counts(with_risk)
  testthat::expect_true(once(risk_counts))
  testthat::expect_identical(risk_counts$risk, risk_counts$decided)
  testthat::expect_false(once(counts(with_risk, second = TRUE)))
  # Static: P2 calls the normalizer once and no longer calls the deleted
  # post-risk revalidation; an injected second call is found.
  fns <- ws4a_sources()
  p2 <- fns[["ledgr_fold_envelope_plain/p2_decide"]]
  calls <- function(f) sum(ws4a_heads(f) %in% c("ledgr_validate_strategy_targets", "ledgr_validate_post_risk_targets"))
  testthat::expect_identical(calls(p2), 1L)
  testthat::expect_false("ledgr_validate_post_risk_targets" %in% names(fns))
  testthat::expect_identical(calls(ws4a_inject(p2, "ledgr_validate_strategy_targets(x, ids)")), 2L)
})
testthat::test_that("[WS4a missing targets] a missing target is refused on both producers, never zero-filled", {
  drop_first <- function(ctx, params) {
    target <- ctx$hold()
    target[-1L]
  }
  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  dense <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, drop_first, cost_model = ledgr_cost_zero())
  testthat::expect_error(ledgr_run(dense, run_id = "missing-dense"), "missing instruments",
    class = "ledgr_invalid_strategy_result")
  f <- availability_v201_fold_fixture()
  snap <- ledgr_snapshot_from_df(f$bars, instruments_df = f$instruments, db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "witness", facts = f$facts, price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  avail <- ledgr_experiment(snap, drop_first, universe = ledgr_universe_members("U"),
    valuation_policy = ledgr_valuation_stale(max_sessions = 2L, exhausted = "refuse"),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1e6))
  testthat::expect_error(ledgr_run(avail, run_id = "missing-avail"), "missing instruments",
    class = "ledgr_invalid_strategy_result")
  # Past normalization, a missing post-risk quantity is refused, not replaced
  # by zero. A direct validator test: the fold runs this post-risk check in
  # debug only (Cut 28, LDG-3286 R142; LR-16, pulse plumbing Section 7); the
  # production claim is the two public refusals above. The decision-group
  # check (ledgr_carrier_decision) left with the old fold (LR-13).
  ns <- ws4a_ns()
  testthat::expect_error(ns$ledgr_validate_post_risk_quantities(c(A = 1, B = NA), 2L),
    class = "ledgr_invalid_post_risk_targets")
})

testthat::test_that("[WS4a O3.28] the compiled risk plan is validated in E, not per pulse", {
  ns <- ws4a_ns()
  validate <- ns$ledgr_risk_validate_compiled_plan
  # Cut 28 (LDG-3286 R143; seam seed v3 Section 7.2): the window is the fold's
  # p2_decide (S2); the compiled-plan check is counted inside and outside it
  # (S1). The spec validator checks the plan before the stages (holistic
  # A H8), so the counter is shown to bind outside P2.
  in_pulse <- 0L
  outside <- 0L
  inside <- FALSE
  rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(
    enter = function(ev) inside <<- TRUE,
    exit = function(ev, value) {
      inside <<- FALSE
      value
    })))
  testthat::local_mocked_bindings(
    ledgr_risk_validate_compiled_plan = function(...) {
      if (inside) in_pulse <<- in_pulse + 1L else outside <<- outside + 1L
      validate(...)
    },
    .package = "ledgr"
  )
  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
    target <- ctx$hold()
    target[[1L]] <- 2
    target
  }, cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_max_weight(0.5))
  close(ledgr_run(exp, run_id = "o328"))
  ledgr_test_probe_check(rec, fired = "p2_decide")
  testthat::expect_identical(in_pulse, 0L)
  testthat::expect_gt(outside, 0L)
  # The short-exposure check stays: an availability target opening a short
  # position is refused.
  testthat::expect_error(ns$ledgr_availability_validate_short_exposure(c(A = -1), c(A = 0)),
    class = "ledgr_short_exposure_unsupported")
})

# D3 for the LDG-3165 regions: P2's decision logic, P3's decision and packet
# reads, P5 and the scheduled skip use positions on the context axis. The
# shared name-keyed predicate also flags %in% here; the census lists the P2
# input and return boundaries that name instruments.
ws4a_d3_3165 <- c(
  # Cut 28 (LDG-3286 R144): P2, P3 and P5 are the envelope's closures and the
  # scheduled skip's rows are ledgr_marks_skip_rows (allowances approved
  # 2026-11-27). P2 input boundary: the context's positions snapshot is
  # named by the decision axis for the strategy context and the target checks.
  "ledgr_fold_envelope_plain/p2_decide" = "names(positions_snapshot) <- ids",
  # Debug only: the post-risk quantity check takes the targets by ID.
  "ledgr_fold_envelope_plain/p2_decide" = "stats::setNames(tq, ids)",
  # Mark-source tokens of the decoded dictionary, not instruments.
  ledgr_marks_skip_rows = "src %in% c(\"stale_close\", \"frozen_close\")"
  # P3's debug execution-view field comparison left with the class (b)
  # comparators.
)
ws4a_d3_3165_found <- function(e) {
  c(ws4a_name_keyed(e), vapply(Filter(function(x) ws4a_head(x) == "%in%", ws4a_calls(e)),
    function(x) substr(ws4a_txt(x), 1L, 70L), ""))
}
ws4a_d3_3165_hits <- function(fns) {
  unlist(lapply(names(fns), function(nm) {
    h <- setdiff(unique(ws4a_d3_3165_found(fns[[nm]])), ws4a_d3_3165[names(ws4a_d3_3165) == nm])
    if (length(h)) paste0(nm, ": ", h)
  }))
}

testthat::test_that("[WS4a D3 3165] P2, P3, P5 and the skip read the decision by position", {
  fns <- ws4a_sources()
  p2 <- "ledgr_fold_envelope_plain/p2_decide"
  p3 <- "ledgr_fold_envelope_plain/p3_plan"
  p5 <- "ledgr_fold_envelope_plain/p5_commit"
  examined <- c(p2, p3, p5, "ledgr_marks_skip_rows")
  testthat::expect_true(all(examined %in% names(fns)))
  testthat::expect_length(ws4a_d3_3165_hits(fns[examined]), 0L)
  # The census is exact: every entry is still present.
  found <- unlist(lapply(unique(names(ws4a_d3_3165)), function(nm) paste(nm, unique(ws4a_d3_3165_found(fns[[nm]])))))
  testthat::expect_setequal(found, paste(names(ws4a_d3_3165), ws4a_d3_3165))
  inject <- function(nm, stmt) {
    bad <- fns[nm]
    bad[[nm]] <- ws4a_inject(bad[[nm]], stmt)
    ws4a_d3_3165_hits(bad)
  }
  testthat::expect_gt(length(inject(p2, "k <- match(id, context_ids)")), 0L)
  testthat::expect_gt(length(inject(p2, "m <- packet$mark[context_ids]")), 0L)
  testthat::expect_gt(length(inject(p3, "idx <- services$id_to_idx[target_names]")), 0L)
  testthat::expect_gt(length(inject(p5, "keep <- context_ids %in% held")), 0L)
})
testthat::test_that("[WS4b D12d D13 successor] the fold has one substrate and one planner", {
  fns <- ws4a_sources()
  # Cut 28 (LDG-3286 R145): the old stages, the old availability planner and
  # the lean fold's P3 seat (lean_stage_plan) are retired with the old fold;
  # the one planner is ledgr_plan_pulse.
  retired <- c(
    "ledgr_fold_build_pulse_plan",
    "ledgr_dense_eligibility_planes",
    "ledgr_bars_pulse_views",
    "ledgr_projection_pulse_views",
    "ledgr_fast_context_state",
    "ledgr_update_fast_pulse_context_helpers",
    paste0("ledgr_fold_stage_", c("observe_settle", "decide", "plan", "apply", "commit")),
    "ledgr_fold_build_availability_pulse_plan",
    "lean_stage_plan"
  )
  testthat::expect_length(intersect(retired, names(fns)), 0L)
  testthat::expect_true("ledgr_plan_pulse" %in% names(fns))

  hot <- c(
    "ledgr_execute_fold",
    "ledgr_fold_envelope_plain",
    paste0("ledgr_fold_envelope_plain/", c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance")),
    "ledgr_pulse_context"
  )
  testthat::expect_true(all(hot %in% names(fns)))
  mode_hits <- function(x) {
    grep(
      "availability_active|fast_context|dense_eligibility|bars_pulse_views|projection_pulse_views",
      vapply(x, ws4a_txt, ""),
      value = TRUE
    )
  }
  testthat::expect_length(mode_hits(fns[hot]), 0L)
  changed <- fns["ledgr_fold_envelope_plain/p5_commit"]
  changed[[1L]] <- ws4a_inject(
    changed[[1L]],
    "if (services$availability_active) NULL"
  )
  testthat::expect_length(mode_hits(changed), 1L)
})
# --- LDG-3166: typed plan batch ---------------------------------------------

# Fixed-basket and declared-session snapshots of AAA and BBB over five
# sessions, chained costs (spread, fixed, notional) and a long-only strategy
# that buys and sells, so plans hold both sides and fee splits.
ws4a_3166_fixture <- function(avail) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:4
  open <- list(AAA = c(100, 101.37, 103.11, 99.73, 102.29), BBB = 50 + 0:4 / 3)
  bars <- do.call(rbind, lapply(names(open), function(id) {
    data.frame(ts_utc = pulses, instrument_id = id,
      open = open[[id]], high = open[[id]] + 1, low = open[[id]] - 1, close = open[[id]] + 0.5, volume = 1000,
      stringsAsFactors = FALSE)
  }))
  db <- tempfile(fileext = ".duckdb")
  snap <- if (avail) {
    sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400,
      stringsAsFactors = FALSE), venue_id = "XNYS")
    ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(open)),
      facts = ledgr_facts(sessions), price_basis = "split_adjusted", db_path = db)
  } else {
    ledgr_snapshot_from_df(bars, db_path = db)
  }
  plan <- list(c(AAA = 3, BBB = 2), c(AAA = 5), c(AAA = 1, BBB = 0), c(AAA = 0), c(AAA = 0))
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    set <- params$plan[[match(substr(ctx$ts_utc, 1L, 10L), params$days)]]
    target[names(set)] <- set
    target
  }
  exp <- function(...) {
    ledgr_experiment(snap, strategy, opening = ledgr_opening(cash = 1e5),
      cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(7), ledgr_cost_fixed_fee(1.25), ledgr_cost_notional_bps_fee(3)), ...)
  }
  list(snap = snap, exp = exp, params = list(plan = plan, days = format(as.Date(pulses))))
}
# Runs a dense durable run and an availability sweep (the db_live run left
# with execution_mode at Cut 28: LDG-3286 R190, LR-12).
ws4a_3166_runs <- function() {
  dense <- ws4a_3166_fixture(FALSE)
  withr::defer(ledgr_snapshot_close(dense$snap), envir = parent.frame())
  close(ledgr_run(dense$exp(), params = dense$params, run_id = "ws4a-3166-dense", seed = 1L))
  avail <- ws4a_3166_fixture(TRUE)
  withr::defer(ledgr_snapshot_close(avail$snap), envir = parent.frame())
  ledgr_sweep(avail$exp(), ledgr_grid_named(a = list(strategy = avail$params)), seed = 1L)
}

# A plan of the availability planner on decision order D, A, C, B over the
# run axis A, B, C, D: D sells (a funding reduction), A buys with a changed
# membership, C has no execution bar, B is restricted (trading_halted).
ws4a_3166_plan <- function(cash = 0) {
  ns <- ws4a_ns()
  view <- ns$ledgr_carrier_segments(4L, 4L, 5L)
  # The one planner of the switched fold (Cut 28, LDG-3286 R189).
  ns$ledgr_plan_pulse(
    context_pos = c(4L, 1L, 3L, 2L), target_qty = c(0, 2, 1, 1), position = c(5, 0, 0, 0),
    actionable_k = 1:4, member = rep(TRUE, 4L),
    exec_ts = 1704292200, next_open = c(10, 10, NA, 10),
    execution_view = list(member = c(TRUE, FALSE, TRUE, TRUE), restricted = c(FALSE, FALSE, FALSE, TRUE),
      reason_offset = view$offset, reason_count = view$count, reason_code = view$code),
    epoch_valid = TRUE,
    cost_resolver = ns$ledgr_cost_resolver_from_model(ledgr_cost_fixed_fee(0.5)),
    cash = cash, instrument_ids = c("A", "B", "C", "D")
  )
}
ws4a_refuses_plan <- function(x, axis = list(context_pos = c(4L, 1L, 3L, 2L), actionable_k = 1:4), n_run = 4L) {
  inherits(tryCatch(ws4a_ns()$ledgr_carrier_new(x, "plan", n_run, axis), error = identity), "ledgr_invalid_pulse_plan")
}

testthat::test_that("[WS4a V-execution-view V-plan V-fill V-rejection U-3166] the P3 groups are typed and refuse the controls", {
  ns <- ws4a_ns()
  p <- ws4a_3166_plan()
  # The planner's rows: fills D and A in decision order, early rejection C,
  # affordability rejection B; A carries membership_changed_before_execution.
  testthat::expect_identical(p$fill$k, 1:2)
  testthat::expect_identical(p$fill$pos, c(4L, 1L))
  testthat::expect_identical(p$fill$info_code, 4L)
  testthat::expect_identical(p$rejection$k, 3:4)
  testthat::expect_identical(p$rejection$emit, 1:2)
  testthat::expect_identical(ns$.ledgr_plan_reason_levels[p$rejection$primary], c("execution_bar_missing", "trading_halted"))
  testthat::expect_identical(p$economic_event_kinds, 1L)
  testthat::expect_false(ws4a_refuses_plan(p))
  # Typed empty groups (n = 0) are accepted; a plan without rows declares no kind.
  empty <- p
  empty$fill <- lapply(p$fill, `[`, 0L)
  empty$rejection <- lapply(p$rejection, `[`, 0L)
  empty$economic_event_kinds <- integer()
  no_rows <- list(context_pos = c(4L, 1L, 3L, 2L), actionable_k = integer())
  testthat::expect_false(ws4a_refuses_plan(empty, no_rows))
  edit <- function(x, part, ...) {
    x[[part]] <- utils::modifyList(x[[part]], list(...))
    x
  }
  controls <- list(
    fill_storage_type = edit(p, "fill", k = as.numeric(p$fill$k)),
    fill_shortened_column = edit(p, "fill", qty = p$fill$qty[-1L]),
    fill_bound = edit(p, "fill", pos = c(4L, 9L)),
    rejection_storage_type = edit(p, "rejection", emit = as.numeric(p$rejection$emit)),
    rejection_shortened_column = edit(p, "rejection", position = p$rejection$position[-1L]),
    rejection_bound = edit(p, "rejection", reason_code = c(2L, 10L)),
    plan_storage_type = utils::modifyList(p, list(expected_final_cash = 1L)),
    plan_shortened_column = utils::modifyList(p, list(expected_final_cash = numeric())),
    O3.03_pos_not_context_pos = edit(p, "fill", pos = c(4L, 2L)),
    O3.33_duplicate_row = edit(p, "rejection", k = c(1L, 4L), pos = c(4L, 2L)),
    O3.40_permutation_returned = c(p, list(afford_order = 2:1)),
    F4.28_unsupported_code = utils::modifyList(p, list(economic_event_kinds = c(1L, 7L))),
    F4.29_side_0 = edit(p, "fill", side = c(-1L, 0L)),
    F4.30_negative_fee = edit(p, "fill", fee = c(0.5, -0.5)),
    F4.31_na_planned = edit(p, "fill", planned_position_after = c(0, NA)),
    F4.32_duplicate_code = edit(p, "fill", info_offset = c(0L, 0L), info_count = c(0L, 2L), info_code = c(4L, 4L)),
    F4.33_emit_out_of_order = edit(p, "rejection", emit = 2:1),
    F4.34_na_position = edit(p, "rejection", position = c(0, NA)),
    primary_not_first = edit(p, "rejection", primary = c(5L, 2L)),
    fills_without_fill_kind = utils::modifyList(p, list(economic_event_kinds = integer())),
    # Correction round 1 (ws13_checkpoint_review.md F3): only an early row
    # lacks a resolved price; only a row without an opportunity lacks an epoch.
    F4.34_late_rejection_na_price = edit(p, "rejection", resolved_price = c(NA, NA)),
    F4.34_late_rejection_na_epoch = edit(p, "rejection", exec_ts = c(1704292200, NA))
  )
  for (name in names(controls)) testthat::expect_true(ws4a_refuses_plan(controls[[name]]), info = name)
  # A final-pulse plan: every row rejected without an opportunity (primary
  # final_pulse_no_execution, no price, no epoch); present values are refused.
  final <- ws4a_ns()$ledgr_plan_pulse(
    context_pos = c(4L, 1L, 3L, 2L), target_qty = c(0, 2, 1, 1), position = c(5, 0, 0, 0), actionable_k = 1:4,
    member = rep(TRUE, 4L), exec_ts = NA_real_, next_open = rep(NA_real_, 4L),
    execution_view = NULL, epoch_valid = TRUE, cost_resolver = ledgr_test_cost_resolver(), cash = 0,
    instrument_ids = c("A", "B", "C", "D"))
  testthat::expect_identical(final$rejection$primary, rep(1L, 4L))
  testthat::expect_false(ws4a_refuses_plan(final))
  testthat::expect_true(ws4a_refuses_plan(edit(final, "rejection", exec_ts = c(1704292200, NA, NA, NA))))
  testthat::expect_true(ws4a_refuses_plan(edit(final, "rejection", resolved_price = c(10, NA, NA, NA))))
  empty_controls <- list(
    fill_kind_on_empty_plan = utils::modifyList(empty, list(economic_event_kinds = 1L)),
    cashflow_kind_on_empty_plan = utils::modifyList(empty, list(economic_event_kinds = 2L)),
    disposition_kind_on_empty_plan = utils::modifyList(empty, list(economic_event_kinds = 3L)),
    fill_untyped_empty = edit(empty, "fill", qty = list()),
    rejection_untyped_empty = edit(empty, "rejection", exec_ts = list())
  )
  for (name in names(empty_controls)) testthat::expect_true(ws4a_refuses_plan(empty_controls[[name]], no_rows), info = name)
  # The execution view group (V-execution-view).
  v <- list(member = c(TRUE, FALSE), restricted = c(FALSE, TRUE), reason_offset = c(0L, 0L), reason_count = c(0L, 2L),
    reason_code = c(5L, 9L))
  view_refused <- function(x) {
    inherits(tryCatch(ns$ledgr_carrier_new(x, "execution_view", NA_integer_), error = identity),
      "ledgr_invalid_pulse_plan")
  }
  testthat::expect_false(view_refused(v))
  testthat::expect_false(view_refused(lapply(v, `[`, 0L)))
  view_controls <- list(
    storage_type = utils::modifyList(v, list(member = c(1L, 0L))),
    shortened_column = utils::modifyList(v, list(restricted = TRUE)),
    bound = utils::modifyList(v, list(reason_code = c(5L, 10L))),
    untyped_empty = utils::modifyList(lapply(v, `[`, 0L), list(member = list())),
    F4.24_unequal_segment_lengths = utils::modifyList(v, list(reason_code = 5L)),
    restricted_without_reasons = utils::modifyList(v, list(restricted = c(TRUE, TRUE)))
  )
  for (name in names(view_controls)) testthat::expect_true(view_refused(view_controls[[name]]), info = name)
  # The adapter: a token outside the dictionary refuses with the pulse-plan
  # class; a repeated token keeps its first occurrence.
  provider <- list(execution_view = function(cutoff, ids) {
    list(member = stats::setNames(TRUE, ids),
      restricted = stats::setNames(TRUE, ids), reasons = stats::setNames("trading_halted|valuation_frozen", ids))
  })
  testthat::expect_error(ns$ledgr_carrier_execution_view(provider, 1704292200, "A"), class = "ledgr_invalid_pulse_plan")
  provider$execution_view <- function(cutoff, ids) {
    list(member = stats::setNames(TRUE, ids),
      restricted = stats::setNames(TRUE, ids), reasons = stats::setNames("lifetime_inactive|trading_halted|lifetime_inactive", ids))
  }
  testthat::expect_identical(ns$ledgr_carrier_execution_view(provider, 1704292200, "A")$reason_code, c(9L, 5L))
})

# The reconciliation of every scheduled skip pulse of a run (Cut 28,
# LDG-3286 R147; seam seed v3 Section 7.2): the skip population is the fold's
# p2_decide exits with a skip and p3_plan exits with no batch (S2); at P5's
# exit, the pulse's reconciliation row (hd_recon[i, ]) and the fold cash.
# Returns, per skip pulse, the expected cash and the fold cash.
ws4a_f427_skips <- function(exp, params, run_id) {
  rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(), p3_plan = list(),
    p5_commit = list(observe = c("hd_recon", "cash"))))
  close(ledgr_run(exp, params = params, run_id = run_id, seed = 1L))
  ledgr_test_probe_check(rec, fired = c("p2_decide", "p3_plan", "p5_commit"))
  pulses <- function(site, keep) {
    ev <- Filter(keep, ledgr_test_probe_events(rec, site, "exit"))
    vapply(ev, function(e) e$i, integer(1))
  }
  skipped <- intersect(pulses("p2_decide", function(e) isTRUE(e$value$skip)),
    pulses("p3_plan", function(e) is.null(e$value$batch)))
  p5 <- ledgr_test_probe_events(rec, "p5_commit", "exit")
  p5 <- p5[vapply(p5, function(e) e$i %in% skipped, NA)]
  list(n = length(skipped), expected = vapply(p5, function(e) e$observed$hd_recon[e$i, 6L], 0),
    cash = vapply(p5, function(e) e$observed$cash, 0))
}

testthat::test_that("[WS4a F4.27 empty plan] skip plans plan nothing at the fold cash; empty plans declare no kind", {
  # A scheduled availability run that decides on Mondays only: its other
  # pulses are skips, which plan nothing (no batch) and reconcile at the fold
  # cash.
  fx <- ws4a_3166_fixture(TRUE)
  on.exit(ledgr_snapshot_close(fx$snap), add = TRUE)
  exp <- fx$exp(schedule = ledgr_schedule_weekday("monday"))
  skip_ok <- function(s) s$n > 0L && length(s$expected) == s$n && identical(s$expected, s$cash)
  testthat::expect_true(skip_ok(ws4a_f427_skips(exp, fx$params, "f427")))
  # Control: a skip pulse whose expected cash differs from the fold cash.
  mutant <- function() {
    ledgr_test_mutate("ledgr_fold_envelope_plain", replace = list(list(where = "p5_commit",
      old = quote(expected <- if (is.null(batch)) cash else batch$expected_final_cash),
      new = quote(expected <- if (is.null(batch)) cash + 1 else batch$expected_final_cash))))
    ws4a_f427_skips(exp, fx$params, "f427-mutant")
  }
  testthat::expect_false(skip_ok(mutant()))
  # An empty production plan (no actionable ordinal) declares no kind; the
  # constructor refuses an empty plan declaring FILL.
  empty <- ws4b_test_build_pulse_plan(1L, 0, 0, integer(), 1L, TRUE, 1704292200, TRUE,
    list(open = matrix(10, 1L, 2L)), ledgr_test_cost_resolver(), 1L)
  testthat::expect_identical(empty$economic_event_kinds, integer())
  testthat::expect_true(ws4a_refuses_plan(utils::modifyList(empty, list(economic_event_kinds = 1L)),
    list(context_pos = 1L, actionable_k = integer()), 1L))
})
testthat::test_that("[WS4a 3166 precedence] batched planning refuses in the base order", {
  ns <- ws4a_ns()
  # An invalid epoch is a sub-second one, as E flags it.
  short <- function(order, epoch_valid = TRUE, open = c(10, 10)) {
    ns$ledgr_plan_pulse(
      context_pos = order, target_qty = c(-1, -2), position = c(0, 0), actionable_k = 1:2, member = c(TRUE, TRUE),
      exec_ts = if (epoch_valid) 1704292200 else 1704292200.25, next_open = open,
      execution_view = list(member = c(TRUE, TRUE), restricted = c(FALSE, FALSE), reason_offset = c(0L, 0L),
        reason_count = c(0L, 0L), reason_code = integer()),
      epoch_valid = epoch_valid, cost_resolver = ledgr_test_cost_resolver(), cash = 100, instrument_ids = c("A", "B"))
  }
  # Two short-exposure violations: the first in decision order refuses alone.
  first <- tryCatch(short(1:2), error = identity)
  testthat::expect_s3_class(first, "ledgr_short_exposure_unsupported")
  testthat::expect_identical(first$instrument_ids, "A")
  testthat::expect_identical(tryCatch(short(2:1), error = identity)$instrument_ids, "B")
  # An invalid execution epoch refuses before any short-exposure check; with
  # no execution bar it is never needed.
  testthat::expect_error(short(1:2, epoch_valid = FALSE), class = "LEDGR_SUBSECOND_TIMESTAMP")
  testthat::expect_length(short(1:2, epoch_valid = FALSE, open = c(NA, NA))$rejection$k, 2L)
})

# D1 for the planners: no proposal, fill-context or fill-intent object, no
# S3 constructor and no POSIXct conversion; no per-row list or apply-family
# callback; the only loops are the identified ones below (the affordability
# scan, the cost-step loop and the per-target final-bar warning), and none of
# them builds a list.
# Cut 28 (LDG-3286 R149): P3 is the envelope's p3_plan and the planner is
# ledgr_plan_pulse with its plan.R helpers (name map); the merged batch
# resolve is ledgr_cost_model_resolve; ledgr_plan_resolve and the old P3 seat
# left the package.
ws4a_d1_planners <- c("ledgr_fold_envelope_plain/p3_plan", "ledgr_plan_pulse", "ledgr_plan_result",
  "ledgr_plan_affordability", "ledgr_plan_groups", "ledgr_plan_segments", "ledgr_plan_segment_rows",
  "ledgr_plan_side", "ledgr_carrier_segments", "ledgr_carrier_segment_rows", "ledgr_carrier_execution_view",
  "ledgr_cost_model_resolve", "ledgr_fill_publication_deltas", "ledgr_plan_refuse_first", "ledgr_plan_refuse_inputs")
ws4a_d1_loops <- c(
  ledgr_plan_refuse_first = "for (j in seq_along(fails))",
  ledgr_plan_affordability = "for (idx in priority)",
  ledgr_cost_model_resolve = "for (step in steps)"
)
# The execution-view adapter is the provider boundary: one cutoff per pulse.
ws4a_d1_allowed <- c(ledgr_carrier_execution_view = ".POSIXct")
ws4a_d1_hits <- function(fns) {
  banned <- c("structure", "class<-", "oldClass<-", "as.POSIXct", ".POSIXct", "as.POSIXlt", "strptime",
    "ledgr_ts_utc_posix", "ledgr_normalize_ts_utc", "ledgr_next_open_fill_proposal", "ledgr_resolve_fill_proposal",
    "ledgr_fill_context", "lapply", "vapply", "sapply", "Map", "mapply")
  unlist(lapply(names(fns), function(nm) {
    calls <- ws4a_calls(fns[[nm]])
    heads <- vapply(calls, ws4a_head, "")
    hits <- setdiff(intersect(heads, banned), ws4a_d1_allowed[names(ws4a_d1_allowed) == nm])
    lists <- Filter(function(x) ws4a_head(x) == "vector" && "\"list\"" %in% vapply(as.list(x)[-1L], ws4a_txt, ""), calls)
    loops <- vapply(Filter(function(x) ws4a_head(x) %in% c("for", "while", "repeat"), calls), function(x) {
      if (ws4a_head(x) == "for") paste0("for (", ws4a_txt(x[[2L]]), " in ", ws4a_txt(x[[3L]]), ")") else ws4a_head(x)
    }, "")
    loops <- setdiff(loops, ws4a_d1_loops[names(ws4a_d1_loops) == nm])
    in_loops <- unlist(lapply(ws4a_loop_bodies(fns[[nm]]), function(b) intersect(ws4a_heads(b), c("list", "vector"))))
    h <- c(hits, if (length(lists)) "vector(\"list\")", loops, in_loops)
    if (length(h)) paste0(nm, ": ", h)
  }))
}

testthat::test_that("[WS4a D1 planners] no per-fill list, S3 object or timestamp parse in either planner", {
  fns <- ws4a_sources()
  testthat::expect_true(all(ws4a_d1_planners %in% names(fns)))
  testthat::expect_length(ws4a_d1_hits(fns[ws4a_d1_planners]), 0L)
  # The retired per-fill objects and helpers are gone.
  testthat::expect_length(intersect(names(fns), c("ledgr_next_open_fill_proposal", "ledgr_resolve_fill_proposal",
    "ledgr_fill_context", "ledgr_availability_apply_affordability", "ledgr_fold_pulse_plan_fill_intents")), 0L)
  inject <- function(nm, stmt) {
    bad <- fns[nm]
    bad[[nm]] <- ws4a_inject(bad[[nm]], stmt)
    ws4a_d1_hits(bad)
  }
  testthat::expect_gt(length(inject("ledgr_plan_pulse", "rows <- vector(\"list\", n)")), 0L)
  testthat::expect_gt(length(inject("ledgr_plan_pulse", "ts <- as.POSIXct(exec_ts, tz = \"UTC\")")), 0L)
  testthat::expect_gt(length(inject("ledgr_plan_pulse",
    "for (i in seq_len(n)) rows[[i]] <- list(k = k[[i]])")), 0L)
  testthat::expect_gt(length(inject("ledgr_plan_pulse",
    "fill <- structure(list(qty = qty), class = \"ledgr_fill_intent\")")), 0L)
  testthat::expect_gt(length(inject("ledgr_plan_pulse", "qty <- vapply(seq_len(n), function(i) qty[[i]], 0)")), 0L)
  # A list built inside the identified scan fails.
  testthat::expect_gt(length(inject("ledgr_plan_affordability", "for (idx in priority) seen <- list(idx)")), 0L)
  # P3 itself is in scope (ws13_checkpoint_review.md F4): a per-row callback there fails.
  testthat::expect_gt(length(inject("ledgr_fold_envelope_plain/p3_plan", "rows <- vapply(seq_along(fill$k), function(i) fill$qty[[i]], 0)")), 0L)
})

# D3 for the LDG-3166 regions: the planners, P3's plan helpers, the
# execution-view adapter and the publication input boundaries, with the
# name-keyed predicate plus %in%. Census: the short-exposure refusal names its
# instrument; the rest test dictionary tokens, codes or field names.
# Cut 28 (LDG-3286 R150): the scan set through the name map. The old
# availability planner and skip plan left with the old fold, and the durable
# fill writer ledgr_write_fill_events with db_live (pulse plumbing Section 7,
# LR-12), its census entry 'side %in% c(1L, -1L)' with it; P3's debug
# execution-view field comparison left with the class (b) comparators.
ws4a_d3_3166_fns <- c("ledgr_fold_envelope_plain/p3_plan", "ledgr_plan_pulse", "ledgr_plan_result",
  "ledgr_plan_affordability", "ledgr_plan_groups", "ledgr_plan_segments", "ledgr_plan_segment_rows",
  "ledgr_carrier_segments", "ledgr_carrier_segment_rows", "ledgr_carrier_execution_view",
  "ledgr_cost_model_resolve", "ledgr_fill_publication_deltas", "ledgr_fold_plan_event_kinds",
  "ledgr_fill_event_payload", "ledgr_fill_input_check")
ws4a_d3_3166 <- c(
  ledgr_plan_pulse = "stats::setNames(resulting[[i]], id)",
  ledgr_plan_pulse = "stats::setNames(before[[i]], id)",
  # The run-long radix ID permutation walked by the candidates' integer axis
  # positions (positions matched to positions, not names).
  ledgr_plan_affordability = "match(id_perm, axis_pos, 0L)",
  ledgr_carrier_execution_view = "match(unlist(tokens, use.names = FALSE), .ledgr_plan_reason_levels)",
  ledgr_fold_plan_event_kinds = "1L %in% kinds",
  ledgr_fill_input_check = "columns %in% names(fill)"
)
ws4a_d3_3166_found <- function(e) {
  c(ws4a_name_keyed(e), vapply(Filter(function(x) ws4a_head(x) == "%in%", ws4a_calls(e)),
    function(x) substr(ws4a_txt(x), 1L, 70L), ""))
}

testthat::test_that("[WS4a D3 3166] the planners and publication inputs index by position", {
  fns <- ws4a_sources()
  hits <- function(f) {
    unlist(lapply(names(f), function(nm) {
      h <- setdiff(unique(ws4a_d3_3166_found(f[[nm]])), ws4a_d3_3166[names(ws4a_d3_3166) == nm])
      if (length(h)) paste0(nm, ": ", h)
    }))
  }
  testthat::expect_true(all(ws4a_d3_3166_fns %in% names(fns)))
  testthat::expect_length(hits(fns[ws4a_d3_3166_fns]), 0L)
  found <- unlist(lapply(unique(names(ws4a_d3_3166)), function(nm) paste(nm, ws4a_d3_3166_found(fns[[nm]]))))
  testthat::expect_setequal(found, paste(names(ws4a_d3_3166), ws4a_d3_3166))
  inject <- function(nm, stmt) {
    bad <- fns[nm]
    bad[[nm]] <- ws4a_inject(bad[[nm]], stmt)
    hits(bad)
  }
  testthat::expect_gt(length(inject("ledgr_plan_pulse", "open <- execution$open[instrument_ids]")), 0L)
  testthat::expect_gt(length(inject("ledgr_plan_pulse", "pos <- match(ids, rownames(execution$open))")), 0L)
  testthat::expect_gt(length(inject("ledgr_fill_event_payload", "keep <- instrument_id %in% held")), 0L)
})

# D8: the fold and the sinks hold no fill-intent object and never recompute
# publication effects: ledgr_fill_publication_deltas() is called by the
# planners only. Cut 28 (LDG-3286 R151): the regions are the fold's stages
# (the envelope's p3_plan, p4_apply and p5_commit), the handler and sinks and
# the block builders; the old stages, the skip plan, the durable writer
# ledgr_write_fill_events and ledgr_write_fill_publication_row left with the
# old fold and db_live (LR-12); the compiled wrapper stays (decision 10).
ws4a_d8_regions <- c(paste0("ledgr_fold_envelope_plain/", c("p3_plan", "p4_apply", "p5_commit")),
  "ledgr_output_handler", "ledgr_output_sink_duckdb", "ledgr_output_sink_memory", "ledgr_fill_event_payload",
  "ledgr_fill_leg_block", "ledgr_run_compiled_spot_fifo_batch")
ws4a_d8_hits <- function(fns) {
  intent <- c("ledgr_fill_intent", "ledgr_fill_none", "ledgr_fill_proposal", "ledgr_fill_context")
  unlist(lapply(names(fns), function(nm) {
    calls <- ws4a_calls(fns[[nm]])
    strings <- unlist(lapply(calls, function(x) Filter(is.character, as.list(x)[-1L])))
    # Inline effect arithmetic (correction round 1, F4): a quantity times a
    # price is a cash effect, a negated quantity a position effect; consumers
    # read P3's columns instead, whatever the numbers.
    arith <- Filter(function(x) {
      h <- ws4a_head(x)
      (h == "*" && "qty" %in% all.names(x) && any(c("price", "fill_price") %in% all.names(x))) ||
        (h == "-" && length(x) == 2L && "qty" %in% all.names(x[[2L]]))
    }, calls)
    h <- c(intersect(strings, intent), intersect(vapply(calls, ws4a_head, ""),
      c(
        "ledgr_fill_publication_deltas", ".ledgr_fill_publication_formula",
        "ledgr_next_open_fill_proposal", "ledgr_resolve_fill_proposal",
        "ledgr_fill_context"
      )),
      vapply(arith, function(x) substr(ws4a_txt(x), 1L, 60L), ""))
    if (length(h)) paste0(nm, ": ", h)
  }))
}

testthat::test_that("[WS4a D8] no fill-intent object in the fold or sinks; effects are computed once, in P3", {
  fns <- ws4a_sources()
  testthat::expect_true(all(ws4a_d8_regions %in% names(fns)))
  testthat::expect_length(ws4a_d8_hits(fns[ws4a_d8_regions]), 0L)
  inject <- function(nm, stmt) {
    bad <- fns[nm]
    bad[[nm]] <- ws4a_inject(bad[[nm]], stmt)
    ws4a_d8_hits(bad)
  }
  # The writer and publication-row injections go to the handler and the
  # durable sink that replaced those functions (Cut 28).
  testthat::expect_gt(length(inject("ledgr_fill_event_payload", "intent <- structure(list(), class = \"ledgr_fill_intent\")")), 0L)
  testthat::expect_gt(length(inject("ledgr_output_handler", "fx <- ledgr_fill_publication_deltas(side, qty, fill_price, fee)")), 0L)
  testthat::expect_gt(length(inject("ledgr_output_handler", "fx <- .ledgr_fill_publication_formula(side, qty, fill_price, fee)")), 0L)
  testthat::expect_gt(length(inject("ledgr_output_sink_duckdb", "fx <- ledgr_fill_publication_deltas(side, qty, fill_price, fee)")), 0L)
  # Inline recomputation is caught even though it yields identical numbers.
  testthat::expect_gt(length(inject("ledgr_fill_event_payload", "cash_delta <- -(fill$qty[[i]] * fill$price[[i]] + fill$fee[[i]])")), 0L)
  testthat::expect_gt(length(inject("ledgr_output_handler", "signed_qty <- -fill$qty[[i]]")), 0L)
  testthat::expect_gt(length(inject("ledgr_run_compiled_spot_fifo_batch", "batch$cash_delta <- -(fills$qty * fills$price + fills$fee)")), 0L)
  testthat::expect_gt(length(inject("ledgr_fold_envelope_plain/p4_apply", "cash <- cash - fill$qty[[i]] * fill$price[[i]]")), 0L)

  # Runtime: every computation happens inside P3 (the fold's p3_plan, S2),
  # at most once per P3 call, and covers every published fill, on the
  # durable and memory paths (seam seed v3 Section 7.2).
  ns <- ws4a_ns()
  count <- function(recompute = FALSE, twice = FALSE) {
    n <- new.env()
    n$inside <- FALSE
    n$here <- 0L
    n$outside <- 0L
    n$max_per_p3 <- 0L
    n$rows <- 0L
    n$fills <- 0L
    deltas <- ns$ledgr_fill_publication_deltas
    handler <- ns$ledgr_output_handler
    plan <- ns$ledgr_plan_pulse
    rec <- ledgr_test_fold_probe(wrap = list(p3_plan = list(
      enter = function(ev) {
        n$inside <- TRUE
        n$here <- 0L
      },
      exit = function(ev, value) {
        n$inside <- FALSE
        n$fills <- n$fills + length(value$batch$fill$k)
        value
      })))
    testthat::local_mocked_bindings(
      ledgr_fill_publication_deltas = function(side, qty, fill_price, fee) {
        if (n$inside) {
          n$here <- n$here + 1L
          n$max_per_p3 <- max(n$max_per_p3, n$here)
          n$rows <- n$rows + length(qty)
        } else {
          n$outside <- n$outside + 1L
        }
        deltas(side, qty, fill_price, fee)
      },
      # Controls: the handler recomputing the effects when the terminal
      # transfer hands it the fills; a planner computing them twice.
      ledgr_output_handler = function(sink, ...) {
        h <- handler(sink, ...)
        write <- h$write_fill_events
        h$write_fill_events <- function(fill, i, ...) {
          if (recompute && length(i)) ns$ledgr_fill_publication_deltas(fill$side[i], fill$qty[i], fill$price[i], fill$fee[i])
          write(fill, i, ...)
        }
        h
      },
      ledgr_plan_pulse = function(...) {
        out <- plan(...)
        if (twice) ns$ledgr_fill_publication_deltas(out$fill$side, out$fill$qty, out$fill$price, out$fill$fee)
        out
      },
      .package = "ledgr"
    )
    ws4a_3166_runs()
    ledgr_test_probe_check(rec, fired = "p3_plan")
    as.list(n)
  }
  ok <- function(n) n$fills > 0L && n$outside == 0L && n$max_per_p3 == 1L && n$rows >= n$fills
  testthat::expect_true(ok(count()))
  testthat::expect_false(ok(count(recompute = TRUE)))
  testthat::expect_false(ok(count(twice = TRUE)))
})
testthat::test_that("[WS4a 2.5] reused effects equal both base formulas on every fill", {
  ns <- ws4a_ns()
  fills <- list()
  # P3's batch is the planner's return (Cut 28, LDG-3286 R152; S1).
  plan <- ns$ledgr_plan_pulse
  testthat::local_mocked_bindings(
    ledgr_plan_pulse = function(...) {
      out <- plan(...)
      if (length(out$fill$k)) fills[[length(fills) + 1L]] <<- out$fill
      out
    },
    .package = "ledgr"
  )
  ws4a_3166_runs()
  # The base scalar formulas: ledgr_fill_publication_deltas() and
  # ledgr_availability_fill_cash_delta() at 953338df.
  base_publication <- function(side, qty, price, fee) {
    list(cash_delta = if (side == "BUY") -(qty * price + fee) else +(qty * price - fee),
      position_delta = if (side == "BUY") qty else -qty)
  }
  base_affordability <- function(side, qty, price, fee) if (identical(side, "BUY")) -(qty * price + fee) else qty * price - fee
  same <- function(f) {
    all(vapply(seq_along(f$k), function(i) {
      side <- if (f$side[[i]] > 0L) "BUY" else "SELL"
      b <- base_publication(side, f$qty[[i]], f$price[[i]], f$fee[[i]])
      identical(f$cash_delta[[i]], b$cash_delta) && identical(f$position_delta[[i]], b$position_delta) &&
        identical(f$cash_delta[[i]], base_affordability(side, f$qty[[i]], f$price[[i]], f$fee[[i]]))
    }, logical(1)))
  }
  testthat::expect_gt(length(fills), 5L)
  testthat::expect_true(any(vapply(fills, function(f) any(f$side < 0L), logical(1))))
  testthat::expect_true(all(vapply(fills, same, logical(1))))
  bad <- fills[[1L]]
  bad$cash_delta[[1L]] <- bad$cash_delta[[1L]] + 1e-9
  testthat::expect_false(same(bad))
})

testthat::test_that("[WS4a D22] the P3, restriction, mark-source, kind and side dictionaries match their literal fixtures", {
  ns <- ws4a_ns()
  fixtures <- list(
    plan_reason = c("final_pulse_no_execution", "execution_bar_missing", "insufficient_cash",
      "membership_changed_before_execution", "trading_halted", "quotation_only", "status_unknown",
      "status_unknown_or_conflicting", "lifetime_inactive"),
    restriction = c("trading_halted", "quotation_only", "status_unknown", "status_unknown_or_conflicting",
      "lifetime_inactive", "valuation_frozen"),
    mark_source = c("missing", "expired_close", "current_close", "stale_close", "frozen_close"),
    kind = c("FILL", "CASHFLOW", "DISPOSITION")
  )
  levels <- list(plan_reason = ns$.ledgr_plan_reason_levels, restriction = ns$.ledgr_carrier_restriction_levels,
    mark_source = ns$.ledgr_carrier_mark_source_levels, kind = ns$.ledgr_plan_kind_levels)
  for (name in names(fixtures)) testthat::expect_identical(levels[[name]], fixtures[[name]], info = name)
  # Code 0 is the empty string, never an index; kinds decode by code.
  testthat::expect_identical(ns$ledgr_carrier_segment_text(0L, 0L, integer(), fixtures$plan_reason)$reasons, "")
  testthat::expect_identical(ns$ledgr_plan_kind_text(c(1L, 3L, 99L)), c("FILL", "DISPOSITION", "99"))
  # Side: +1 BUY, -1 SELL in the carrier; tokens at publication.
  testthat::expect_identical(ns$ledgr_plan_side(c(2, -0.5)), c(1L, -1L))
  buy <- ledgr_test_next_open_fill(1, list(instrument_id = "A", ts_utc = "2020-01-02T00:00:00Z", open = 10))
  sell <- ledgr_test_next_open_fill(-1, list(instrument_id = "A", ts_utc = "2020-01-02T00:00:00Z", open = 10))
  testthat::expect_identical(c(ns$ledgr_fill_event_payload("r", buy$fill, 1L, "A", 1L)$side,
    ns$ledgr_fill_event_payload("r", sell$fill, 1L, "A", 1L)$side), c("BUY", "SELL"))
  # Control: a renumbered token fails the fixture comparison.
  renumbered <- replace(levels$plan_reason, 2:3, levels$plan_reason[3:2])
  testthat::expect_false(identical(renumbered, fixtures$plan_reason))
})

testthat::test_that("[WS4a D24] the execution view is called only from P3", {
  root <- ledgr_test_source_root()
  checker <- new.env(parent = baseenv())
  sys.source(file.path(root, "tools", "check-fold-phase-contract.R"), envir = checker)
  files <- list.files(file.path(root, "R"), "\\.R$", full.names = TRUE)
  # Cut 28 (LDG-3286 R154): the rebuilt checker (LDG-3291 rows R044/R196)
  # owns the execution view by P3, the envelope's p3_plan; a call from
  # p4_apply in a fixture envelope is a finding.
  rx <- "^service_owner:[^:]+:execution_view$"
  findings <- checker$ledgr_fold_phase_source_findings(files)
  testthat::expect_false(any(grepl("^(envelope|stage)_missing", findings)))
  testthat::expect_length(grep(rx, findings, value = TRUE), 0L)
  fns <- ws4a_sources()
  testthat::expect_true("ledgr_carrier_execution_view" %in% ws4a_heads(fns[["ledgr_fold_envelope_plain/p3_plan"]]))
  bad <- ws4a_envelope_fixture("p4_apply", "view <- ledgr_carrier_execution_view(provider, 1, \"A\")")
  testthat::expect_identical(grep(rx, checker$ledgr_fold_phase_source_findings(c(files, bad)), value = TRUE),
    "service_owner:ledgr_fold_envelope_plain/p4_apply:execution_view")
})

# --- LDG-3166 correction round 1 (ws13_checkpoint_review.md) ----------------

# D8 production handoff: every published fill's cash effect is P3's carried
# column. Cut 28 (LDG-3286 R155, R190; pulse plumbing Section 7): the paths
# are a dense durable run, a compiled-selector dense sweep (which runs the R
# lot kernel, LR-25) and a canonical availability sweep (db_live left with
# LR-12). P3's carried effects are read, and in the routing control shifted,
# at the fold's p3_plan exit (S2).
ws4a_handoff <- function(wrong_effect = FALSE) {
  ns <- ws4a_ns()
  seen <- new.env()
  seen$carried <- list()
  seen$handlers <- list()
  shift <- function(plan) {
    if (wrong_effect && length(plan$fill$k)) {
      plan$fill$cash_delta <- plan$fill$cash_delta + 0.5
      if (!is.na(plan$expected_final_cash)) {
        plan$expected_final_cash <- plan$expected_final_cash + 0.5 * length(plan$fill$k)
      }
    }
    key <- seen$key
    seen$carried[[key]] <- c(seen$carried[[key]], plan$fill$cash_delta)
    plan
  }
  rec <- ledgr_test_fold_probe(wrap = list(p3_plan = list(exit = function(ev, value) {
    if (!is.null(value$batch)) value$batch <- shift(value$batch)
    value
  })))
  handler <- ns$ledgr_output_handler
  testthat::local_mocked_bindings(
    ledgr_output_handler = function(sink, ...) {
      seen$key <- sink$run_id
      h <- handler(sink, ...)
      seen$handlers[[sink$run_id]] <- h
      h
    },
    .package = "ledgr"
  )
  dense <- ws4a_3166_fixture(FALSE)
  withr::defer(ledgr_snapshot_close(dense$snap))
  close(ledgr_run(dense$exp(), params = dense$params, run_id = "ws4a-handoff-dense", seed = 1L))
  ledgr_sweep(dense$exp(), ledgr_grid_named(c = list(strategy = dense$params)), seed = 1L, compiled_accounting_model = "spot_fifo")
  avail <- ws4a_3166_fixture(TRUE)
  withr::defer(ledgr_snapshot_close(avail$snap))
  ledgr_sweep(avail$exp(), ledgr_grid_named(a = list(strategy = avail$params)), seed = 1L)
  ledgr_test_probe_check(rec, fired = "p3_plan")
  opened <- ledgr_test_open_duckdb(dense$snap$db_path)
  rows <- DBI::dbGetQuery(opened$con, paste("SELECT run_id, cash_delta FROM ledger_events",
    "WHERE event_type = 'FILL' ORDER BY run_id, event_seq"))
  ledgr_test_close_duckdb(opened$con, opened$drv)
  published <- split(as.numeric(rows$cash_delta), rows$run_id)
  for (key in setdiff(names(seen$carried), names(published))) {
    events <- seen$handlers[[key]]$typed_events()
    published[[key]] <- events$cash_delta[events$event_type == "FILL"]
  }
  keys <- names(seen$carried)
  list(keys = keys, carried = seen$carried,
    same = vapply(keys, function(k) identical(unname(published[[k]]), seen$carried[[k]]), logical(1)))
}

testthat::test_that("[WS4a D8 handoff] durable, db_live, memory and compiled publication publish P3's carried effects", {
  clean <- ws4a_handoff()
  # Three paths, each with fills: dense durable, compiled-selector dense
  # sweep candidate, canonical availability sweep candidate.
  testthat::expect_length(clean$keys, 3L)
  testthat::expect_true(all(lengths(clean$carried) > 0L))
  testthat::expect_true(all(clean$same))
  # The routing control: a finite wrong effect carried out of P3. With debug
  # on the typed-accounting check refuses it before publication; in
  # production that check is debug-only (pulse plumbing R4; LR-26 keeps the
  # non-finite refusal), and publication still routes P3's carried values.
  if (get(".ledgr_debug", envir = asNamespace("ledgr"))) {
    testthat::expect_error(ws4a_handoff(wrong_effect = TRUE), class = "ledgr_invalid_ledger_meta")
  } else {
    shifted <- ws4a_handoff(wrong_effect = TRUE)
    testthat::expect_identical(shifted$keys, clean$keys)
    testthat::expect_true(all(shifted$same))
    testthat::expect_false(identical(shifted$carried, clean$carried))
  }
})
# F1 successor: Workstream 14 deleted the dense planner. Its inherited
# multi-error controls now pin the one canonical planner's order.
testthat::test_that("[WS4b F1 canonical refusals] the planner refuses with the canonical class, message and order", {
  ns <- ws4a_ns()
  t1 <- 1704292200
  big <- 1e308
  base <- list(
    delta = c("ledgr_invalid_fill_input", "`desired_qty_delta` must be a finite numeric scalar."),
    open = c("ledgr_invalid_fill_input", "`next_open_price` must be a finite numeric scalar > 0."),
    epoch = c("LEDGR_SUBSECOND_TIMESTAMP", paste("`next_bar$ts_utc` must use whole-second UTC timestamps;",
      "sub-second timestamps are out of scope.")),
    short_a = c("ledgr_short_exposure_unsupported", "Availability-aware execution cannot open or enlarge short exposure: A."),
    short_b = c("ledgr_short_exposure_unsupported", "Availability-aware execution cannot open or enlarge short exposure: B.")
  )
  overflow <- ns$ledgr_cost_resolver_from_model(ledgr_cost_chain(ledgr_cost_fixed_fee(1e308), ledgr_cost_notional_bps_fee(1e308)))
  avail <- function(position, target, open = c(10, 10), sub = FALSE, cost = ledgr_test_cost_resolver()) {
    ts <- t1 + if (sub) 0.25 else 0
    ns$ledgr_plan_pulse(1:2, target, position, 1:2, c(TRUE, TRUE),
      ts, open,
      list(member = c(TRUE, TRUE), restricted = c(FALSE, FALSE), reason_offset = c(0L, 0L), reason_count = c(0L, 0L),
        reason_code = integer()), ns$ledgr_plan_epoch_valid(ts), cost, 1000, c("A", "B"))
  }
  refusal <- function(expr) {
    warnings <- 0L
    e <- withCallingHandlers(tryCatch({
      force(expr)
      NULL
    }, error = identity),
      warning = function(w) {
        warnings <<- warnings + 1L
        invokeRestart("muffleWarning")
      })
    if (is.null(e)) return(c("none", "", warnings))
    c(class(e)[[1L]], conditionMessage(e), warnings)
  }
  cases <- list(
    avail_short1_delta2 = list(function() avail(c(0, -big), c(-1, big)), c(base$short_a, 0)),
    avail_delta1_short2 = list(function() avail(c(-big, 0), c(big, -1)), c(base$delta, 0)),
    avail_nobar_delta1_short2 = list(function() avail(c(-big, 0), c(big, -1), open = c(NA, 10)), c(base$short_b, 0)),
    avail_nobar1_delta2_sub = list(function() avail(c(0, -big), c(1, big), open = c(NA, 10), sub = TRUE), c(base$delta, 0)),
    avail_ok1_sub = list(function() avail(c(0, 0), c(1, 1), sub = TRUE), c(base$epoch, 0)),
    avail_short1_sub = list(function() avail(c(0, 0), c(-1, 1), sub = TRUE), c(base$epoch, 0))
  )
  for (name in names(cases)) {
    testthat::expect_identical(refusal(cases[[name]][[1L]]()), as.character(cases[[name]][[2L]]), info = name)
  }
  # Without an execution bar the epoch is never needed (base: two rejections).
  testthat::expect_length(avail(c(0, 0), c(1, 1), open = c(NA, NA), sub = TRUE)$rejection$k, 2L)
  # Fee overflow is rejected by the canonical affordability path.
  ovf_avail <- avail(c(0, 0), c(2, 1), cost = overflow)
  testthat::expect_identical(ns$.ledgr_plan_reason_levels[ovf_avail$rejection$primary], rep("insufficient_cash", 2L))
})

# Checkpoint re-review 1, N1: finite public cost inputs that produce an
# arithmetic NaN fee or cash effect keep the base accounting refusal, and the
# plan still refuses an ordinary NA or a NaN cash effect with a finite fee.
testthat::test_that("[WS4b F1 arithmetic NaN] typed plan validation keeps accounting refusals", {
  for (field in c("fee", "cash_delta")) {
    p <- ws4a_3166_plan()
    p$fill[[field]][1L] <- NA_real_
    testthat::expect_true(ws4a_refuses_plan(p))
  }
  p <- ws4a_3166_plan()
  p$fill$fee[1L] <- 0
  p$fill$cash_delta[1L] <- NaN
  testthat::expect_true(ws4a_refuses_plan(p))
})

# --- LDG-3167: batched application and indexed publication -------------------

# The publication path: P4 and its candidate, the block, leg and routed
# metadata builders, the leg-fee split, the result-buffer writer, and the
# handler and sink closures that publish fills, keyed "<function>/<assigned
# name>" for a closure (two definitions of one name are joined). Cut 28
# (LDG-3286 R158, R159): P4 is the envelope's p4_apply with the refusal
# path's bisection ledgr_lot_first_failure; the terminal transfer (the
# envelope's loop_publish, ledgr_facts_emit and ledgr_facts_emit_ca)
# publishes after the loop; ledgr_write_fill_publication_row and
# sink$write_fill_live left with db_live (LR-12).
ws4a_pub_fns <- c("ledgr_fold_envelope_plain/p4_apply", "ledgr_lot_first_failure",
  "ledgr_fold_envelope_plain/loop_publish", "ledgr_facts_emit", "ledgr_facts_emit_ca", "ledgr_fill_event_payload",
  "ledgr_fill_leg_block", "ledgr_fill_leg_fees", "ledgr_fill_row_buffer_add_many")
ws4a_pub_closures <- c(
  ledgr_output_handler = "stage_fill_block", ledgr_output_handler = "handler$write_fill_events",
  ledgr_output_handler = "handler$flush_pulse_events", ledgr_output_handler = "handler$record_accounting_fact",
  ledgr_output_handler = "handler$append_event_rows", ledgr_output_sink_memory = "sink$stage_legs",
  ledgr_output_sink_memory = "add_legs", ledgr_output_sink_memory = "sink$flush_legs"
)
ws4a_publication <- function(fns) {
  out <- fns[ws4a_pub_fns]
  for (parent in unique(names(ws4a_pub_closures))) {
    for (a in ws4a_assigns(fns[[parent]])) {
      lhs <- ws4a_txt(a[[2L]])
      key <- paste0(parent, "/", lhs)
      if (lhs %in% ws4a_pub_closures[names(ws4a_pub_closures) == parent] && is.call(a[[3L]]) &&
          ws4a_head(a[[3L]]) == "function") {
        out[[key]] <- if (is.null(out[[key]])) a[[3L]] else call("function", NULL, call("{", out[[key]], a[[3L]]))
      }
    }
  }
  out
}
ws4a_inject_into <- function(fns, nm, stmt) {
  fns[[nm]] <- ws4a_inject(fns[[nm]], stmt)
  fns[nm]
}

# D1 (publication): no S3 object, POSIXct conversion, list staging or
# apply-family recovery per fill. The identified exceptions: the boundary
# conversions (epochs validated once per block, POSIXct where a buffer is
# written); the routed metadata (one list per row, its JSON and the non-fill
# rows' parsed metadata; WS7/WS8); field-name loops over a block's fixed
# columns; the refusal path's bisection. Cut 28 (LDG-3286 R158; approved
# 2026-11-27, re-derived on LDG-3290's terminal code): the terminal transfer
# works per batch of at most `bound` rows, never per fill: the batch ranges
# (pieces()), the explicit and implicit blocks cut column by column with
# lapply(), each implicit batch's row count, the completion row's two
# epochs, and one applied-columns list per fill batch. db_live's per-fill
# INSERT and the durable publication-row writer left with LR-12.
# The handler's write_fill_events and append_event_rows conversions, the
# payload's vapply and ledgr_fill_meta_rows (absent) no longer occur in the
# switched code and leave the list.
ws4a_d1_pub_allowed <- c(
  ledgr_fill_event_payload = ".POSIXct", "ledgr_output_handler/handler$flush_pulse_events" = ".POSIXct",
  ledgr_fill_row_buffer_add_many = "as.POSIXct",
  "ledgr_fold_envelope_plain/loop_publish" = "lapply", "ledgr_fold_envelope_plain/loop_publish" = "list",
  "ledgr_fold_envelope_plain/loop_publish" = ".POSIXct", ledgr_facts_emit = "list"
)
ws4a_d1_pub_loops <- c(
  ledgr_lot_first_failure = "while (failed - ok > 1L)",
  "ledgr_output_handler/stage_fill_block" = "for (name in setdiff(names(block), c(\"status\", \"next_event_seq\")))",
  "ledgr_output_handler/handler$flush_pulse_events" = "for (name in setdiff(ledgr_output_event_columns, \"ts_utc\"))",
  "ledgr_output_sink_memory/sink$stage_legs" = "for (name in names(legs))",
  "ledgr_output_handler/handler$append_event_rows" = "for (name in ledgr_output_event_columns)",
  # P4 grows its fill record by doubling; the terminal
  # transfer loops over pulse ranges, batches and contiguous event-sequence
  # runs.
  "ledgr_fold_envelope_plain/p4_apply" = "while (nf + n_fill > fcap)",
  "ledgr_fold_envelope_plain/loop_publish" = "while (a <= lay$np)",
  "ledgr_fold_envelope_plain/loop_publish" = "for (r in pieces(length(ex$explicit$diagnostic_seq)))",
  "ledgr_fold_envelope_plain/loop_publish" = "for (r in pieces(if (is.null(imp)) 0L else imp$n))",
  ledgr_facts_emit = "for (r in split(seq_along(fr), cumsum(c(TRUE, diff(ev) != 1L))))",
  ledgr_facts_emit = "for (s in seq.int(1L, length(r), by = bound))",
  ledgr_facts_emit_ca = "while (cur <= last)"
)
ws4a_d1_pub_hits <- function(fns) {
  banned <- c("structure", "class<-", "oldClass<-", "as.POSIXct", ".POSIXct", "as.POSIXlt", "strptime",
    "ledgr_normalize_ts_utc", "lapply", "vapply", "sapply", "Map", "mapply")
  unlist(lapply(names(fns), function(nm) {
    allowed <- ws4a_d1_pub_allowed[names(ws4a_d1_pub_allowed) == nm]
    calls <- ws4a_calls(fns[[nm]])
    hits <- setdiff(intersect(vapply(calls, ws4a_head, ""), banned), allowed)
    lists <- Filter(function(x) ws4a_head(x) == "vector" && "\"list\"" %in% vapply(as.list(x)[-1L], ws4a_txt, ""), calls)
    loops <- vapply(Filter(function(x) ws4a_head(x) %in% c("for", "while", "repeat"), calls), function(x) {
      switch(ws4a_head(x), `for` = paste0("for (", ws4a_txt(x[[2L]]), " in ", ws4a_txt(x[[3L]]), ")"),
        `while` = paste0("while (", ws4a_txt(x[[2L]]), ")"), "repeat")
    }, "")
    loops <- setdiff(loops, ws4a_d1_pub_loops[names(ws4a_d1_pub_loops) == nm])
    in_loops <- setdiff(unlist(lapply(ws4a_loop_bodies(fns[[nm]]), function(b) {
      intersect(ws4a_heads(b), c("list", "vector"))
    })), allowed)
    h <- c(hits, if (length(lists)) "vector(\"list\")", loops, in_loops)
    if (length(h)) paste0(nm, ": ", h)
  }))
}

testthat::test_that("[WS4a D1 publication] P4 and publication build no per-fill object, list or timestamp", {
  fns <- ws4a_sources()
  pub <- ws4a_publication(fns)
  testthat::expect_true(all(c(ws4a_pub_fns, paste0(names(ws4a_pub_closures), "/", ws4a_pub_closures)) %in% names(pub)))
  testthat::expect_length(ws4a_d1_pub_hits(pub), 0L)
  # The retired per-fill publication helpers are gone.
  testthat::expect_length(intersect(names(fns), c("ledgr_fill_event_row", "ledgr_event_buffer_write_rows")), 0L)
  hit <- function(nm, stmt) length(ws4a_d1_pub_hits(ws4a_inject_into(pub, nm, stmt))) > 0L
  testthat::expect_true(hit("ledgr_output_handler/handler$write_fill_events", "pulse_fill_rows <- vector(\"list\", 256L)"))
  testthat::expect_true(hit("ledgr_fill_event_payload", "for (k in seq_along(i)) row <- list(qty = fill$qty[[k]])"))
  testthat::expect_true(hit("ledgr_fill_event_payload", "res <- structure(list(), class = \"ledgr_ledger_write_result\")"))
  testthat::expect_true(hit("ledgr_output_handler/handler$flush_pulse_events", "cash <- vapply(staged, `[[`, numeric(1), \"cash_delta\")"))
  testthat::expect_true(hit("ledgr_output_handler/handler$record_accounting_fact", "ts <- as.POSIXct(block$ts_utc, tz = \"UTC\")"))
  testthat::expect_true(hit("ledgr_fold_envelope_plain/p4_apply", paste("for (i in seq_along(fill$k)) lot_res <- ledgr_lot_fill(",
    "fold_state$lot_state, fill$pos[[i]], fill$side[[i]], fill$qty[[i]], fill$price[[i]], fill$fee[[i]])")))
})

# D9: no per-fill economic staging list and no per-leg staging list in the
# handler, the sinks or the block builders. The retained, routed
# representations pass: fixed-column materialization and retained diagnostic
# chunks.
ws4a_d9_allowed <- c(
  "diagnostic_parts <- vector(\"list\", 64L)",
  "diagnostic_parts <<- c(diagnostic_parts, vector(\"list\", length(diagnostic_parts)))",
  "lapply(ledgr_output_event_columns, function(name) cols[[name]][keep])",
  "lapply(ledgr_output_event_columns, function(name) cols[[name]][idx])",
  # The terminal transfer's batch-level sites (Cut 28, LDG-3286 R231, judged on
  # LDG-3290's terminal code by R158's rule): the envelope's loop_publish cuts
  # its pulse ranges into pieces of at most `bound` rows, loops over those
  # ranges and pieces, and cuts each explicit and implicit block column by
  # column per piece; never per fill.
  "lapply(seq.int(1L, m, by = bound), function(s) seq.int(s, min(m, s + bound - 1L)))",
  "while (a <= lay$np) {     b <- max(a, findInterval(cs[[a]] - lay$rows[[a]] + bound, cs, checkSorted = FALSE, checkNA = FALSE))     ex <- loop_expand(a, b, lay, carry)     carry <- ex$carry     cur <- ledgr_facts_emit(output_handler, fl, ids, ex$fill_rows, ca, cur, bound, tick)     for (r in pieces(length(ex$explicit$diagnostic_seq))) {         tick()         writer$append_block(lapply(ex$explicit, `[`, r))     }     imp <- ex$implicit     for (r in pieces(if (is.null(imp))          0L     else imp$n)) {         tick()         writer$append_implicit(c(list(n = length(r)), lapply(imp[names(imp) != \"n\"], `[`, r)))     }     a <- b + 1L }",
  "lapply(ex$explicit, `[`, r)",
  "for (r in pieces(if (is.null(imp)) 0L else imp$n)) {     tick()     writer$append_implicit(c(list(n = length(r)), lapply(imp[names(imp) != \"n\"], `[`, r))) }",
  "lapply(imp[names(imp) != \"n\"], `[`, r)",
  # ledgr_facts_emit's three per-run sites (Cut 28 amendment_ws49 (7), LDG-3286
  # row R231, D9): it splits the run's accepted fills into runs of consecutive
  # event sequences and writes each run in pieces of at most `bound` rows. A
  # run of fills is broken only by a corporate-action posting, so the lists
  # are bounded by postings, not fills (R158's D1 allowances admit them).
  "for (r in split(seq_along(fr), cumsum(c(TRUE, diff(ev) != 1L)))) {     cur <- ledgr_facts_emit_ca(h, ca, cur, ev[[r[[1L]]]], bound, tick)     for (s in seq.int(1L, length(r), by = bound)) {         tick()         rows <- fr[r[seq.int(s, min(length(r), s + bound - 1L))]]         block <- h$write_fill_events(fill = fl, i = rows, instrument_id = ids[fl$pos[rows]], event_seq = fl$evseq[[rows[[1L]]]], use_transaction = FALSE)         if (is.function(h$record_accounting_fact)) {             h$record_accounting_fact(block = block, applied = list(close_qty = fl$close_qty[rows], open_qty = fl$open_qty[rows], realized_close = fl$realized_close[rows]))         }         h$flush_pulse_events()         if (h$pending_event_count() > 0L)              h$flush_pending()     } }",
  "split(seq_along(fr), cumsum(c(TRUE, diff(ev) != 1L)))",
  "for (s in seq.int(1L, length(r), by = bound)) {     tick()     rows <- fr[r[seq.int(s, min(length(r), s + bound - 1L))]]     block <- h$write_fill_events(fill = fl, i = rows, instrument_id = ids[fl$pos[rows]], event_seq = fl$evseq[[rows[[1L]]]], use_transaction = FALSE)     if (is.function(h$record_accounting_fact)) {         h$record_accounting_fact(block = block, applied = list(close_qty = fl$close_qty[rows], open_qty = fl$open_qty[rows], realized_close = fl$realized_close[rows]))     }     h$flush_pulse_events()     if (h$pending_event_count() > 0L)          h$flush_pending() }"
)
ws4a_d9_hits <- function(fns) {
  unlist(lapply(names(fns), function(nm) {
    assigns <- ws4a_assigns(fns[[nm]])
    alloc <- vapply(Filter(function(a) {
      is.call(a[[3L]]) && ws4a_head(a[[3L]]) %in% c("vector", "c") &&
        grepl("vector(\"list\"", ws4a_txt(a[[3L]]), fixed = TRUE)
    }, assigns), ws4a_txt, "")
    entries <- vapply(Filter(function(a) {
      is.call(a[[2L]]) && ws4a_head(a[[2L]]) == "[[" &&
        is.call(a[[3L]]) && ws4a_head(a[[3L]]) == "list"
    }, assigns), ws4a_txt, "")
    recover <- vapply(Filter(function(x) {
      ws4a_head(x) %in% c("lapply", "vapply", "sapply", "Map", "mapply") &&
        any(vapply(as.list(x)[-1L], function(y) identical(y, as.name("[[")) || identical(y, "[["), NA))
    },
      ws4a_calls(fns[[nm]])), ws4a_txt, "")
    h <- setdiff(c(alloc, entries, recover, ws4a_d9_iterated(fns[[nm]])), ws4a_d9_allowed)
    if (length(h)) paste0(nm, ": ", substr(h, 1L, 80L))
  }))
}
# The operation, whatever the names (WS13 close review F4): a list built by
# iteration. A list-returning apply call, an apply call whose inline function
# or FUN.VALUE builds a list, or a loop body that builds one. The routed
# metadata is the identified exception: a per-row record of exactly the
# routed fields, and the metadata parser over the routed JSON (WS7/WS8).
# Field-name loops build no list and pass.
ws4a_d9_meta_fields <- c("fee", "cash_delta", "position_delta", "realized_pnl")
ws4a_d9_iterated <- function(e) {
  inline <- function(x) Filter(function(y) is.call(y) && identical(y[[1L]], as.name("function")), as.list(x)[-1L])
  lists <- function(b) Filter(function(y) ws4a_head(y) == "list", ws4a_calls(b))
  routed <- function(l) identical(sort(names(l)[-1L]), sort(ws4a_d9_meta_fields))
  hits <- lapply(ws4a_calls(e), function(x) {
    h <- ws4a_head(x)
    if (h %in% c("for", "while", "repeat")) {
      body <- switch(h, `for` = x[[4L]], `while` = x[[3L]], x[[2L]])
      return(if (length(lists(body))) ws4a_txt(x))
    }
    if (!h %in% c("lapply", "vapply", "sapply", "Map", "mapply", "rapply", "Reduce", "split")) return(NULL)
    built <- unlist(lapply(inline(x), lists), recursive = FALSE)
    value <- if (h == "vapply") as.list(x)[-(1:3)] else list()
    built <- c(built, Filter(function(y) is.call(y) && ws4a_head(y) == "list", value))
    returns_list <- h %in% c("lapply", "Map", "mapply", "sapply", "rapply", "split")
    if (!returns_list && !length(built)) return(NULL)
    ws4a_txt(x)
  })
  unlist(hits)
}

testthat::test_that("[WS4a D9] publication stages no per-fill or per-leg list; the routed metadata is retained", {
  fns <- ws4a_sources()
  # The terminal transfer publishes since Cut 28 (LDG-3286 R231; LR-20, D3-A
  # R7/R9): ledgr_facts_emit and the envelope's loop_publish join the five.
  examined <- c("ledgr_output_handler", "ledgr_output_sink_memory", "ledgr_output_sink_duckdb",
    "ledgr_fill_event_payload", "ledgr_fill_leg_block", "ledgr_facts_emit", "ledgr_fold_envelope_plain/loop_publish")
  testthat::expect_true(all(examined %in% names(fns)))
  testthat::expect_length(ws4a_d9_hits(fns[examined]), 0L)
  # Typed accounting columns are atomic; no per-event metadata list remains.
  testthat::expect_false(any(vapply(ledgr:::ledgr_accounting_empty_columns(2L), is.list, FALSE)))
  # Injected economic staging fails: a staged per-fill list, a per-fill
  # entry write, a per-leg entry write and a column recovered from entries.
  hit <- function(nm, stmt) length(ws4a_d9_hits(ws4a_inject_into(fns, nm, stmt))) > 0L
  testthat::expect_true(hit("ledgr_output_handler", "pulse_fill_rows <- vector(\"list\", 256L)"))
  testthat::expect_true(hit("ledgr_output_handler", "pulse_fill_rows[[i]] <<- list(row = row, cash_delta = cash_delta)"))
  testthat::expect_true(hit("ledgr_output_sink_memory", "pulse_fill_legs[[i]] <<- list(qty = qty, fee = fee, action = action)"))
  testthat::expect_true(hit("ledgr_output_handler", "cash <- vapply(staged, `[[`, numeric(1), \"cash_delta\")"))
  # WS13 close review F4: economic lists built through iteration fail,
  # whatever their names; the routed metadata and field-name loops pass.
  testthat::expect_true(hit("ledgr_fill_event_payload",
    "staged <- lapply(seq_along(i), function(k) list(qty = fill$qty[[k]], fee = fill$fee[[k]]))"))
  testthat::expect_true(hit("ledgr_output_handler",
    "staged <- lapply(seq_len(nrow(rows)), function(k) list(qty = rows$qty[[k]], price = rows$price[[k]]))"))
  testthat::expect_true(hit("ledgr_fill_leg_block", "legs <- Map(function(q, f) list(qty = q, fee = f), block$qty, block$fee)"))
  testthat::expect_true(hit("ledgr_fill_event_payload",
    "staged <- vapply(seq_along(i), function(k) fill$qty[[k]], list(1))"))
  testthat::expect_true(hit("ledgr_fill_event_payload", "for (k in seq_along(i)) rows <- c(rows, list(list(qty = fill$qty[[k]])))"))
  testthat::expect_true(hit("ledgr_fill_event_payload", "staged <- lapply(seq_along(i), make_row)"))
  pass <- function(nm, stmt) length(ws4a_d9_hits(ws4a_inject_into(fns, nm, stmt))) == 0L
  testthat::expect_true(pass("ledgr_fill_event_payload", "for (name in names(fill)) out[[name]] <- fill[[name]][i]"))
  testthat::expect_true(pass("ledgr_fill_event_payload", "q <- vapply(seq_along(i), function(k) fill$qty[[k]] * 2, numeric(1))"))
  testthat::expect_true(hit("ledgr_fill_event_payload", paste("staged <- Map(function(fee, cash_delta, position_delta)",
    "list(fee = fee, cash_delta = cash_delta, position_delta = position_delta, realized_pnl = NULL), fee, cash_delta, position_delta)")))
  testthat::expect_true(hit("ledgr_output_handler", "staged <- lapply(seq_len(nrow(rows)), function(k) as.list(rows[k, ]))"))
})

# D3 for the LDG-3167 regions: P4, its candidate and the publication path,
# with the name-keyed predicate plus %in%. Census: the field-name loops over
# a block's own columns (names of fields, not instruments).
# Cut 28 (LDG-3286 R159): ledgr_write_fill_publication_row left with db_live
# (LR-12) and its two field-name entries with it; P4's ordinal match of the
# explicit decision rows to the clean fills (approved 2026-11-27).
ws4a_d3_3167 <- c(
  "ledgr_fold_envelope_plain/p4_apply" = "match(differs, clean_k, 0L)",
  "ledgr_output_handler/stage_fill_block" = "pending_fills[[name]]",
  "ledgr_output_handler/stage_fill_block" = "block[[name]]",
  "ledgr_output_handler/handler$flush_pulse_events" = "block[[name]]",
  "ledgr_output_handler/handler$append_event_rows" = "rows[[name]]",
  "ledgr_output_sink_memory/sink$stage_legs" = "pending_legs[[name]]",
  "ledgr_output_sink_memory/sink$stage_legs" = "legs[[name]]"
)

testthat::test_that("[WS4a D3 3167] P4 and publication index instruments by position", {
  pub <- ws4a_publication(ws4a_sources())
  found <- function(e) {
    c(ws4a_name_keyed(e), vapply(Filter(function(x) ws4a_head(x) == "%in%", ws4a_calls(e)),
      function(x) substr(ws4a_txt(x), 1L, 70L), ""))
  }
  hits <- function(f) {
    unlist(lapply(names(f), function(nm) {
      h <- setdiff(unique(found(f[[nm]])), ws4a_d3_3167[names(ws4a_d3_3167) == nm])
      if (length(h)) paste0(nm, ": ", h)
    }))
  }
  testthat::expect_length(hits(pub), 0L)
  census <- unlist(lapply(unique(names(ws4a_d3_3167)), function(nm) paste(nm, unique(found(pub[[nm]])))))
  testthat::expect_setequal(census, paste(names(ws4a_d3_3167), ws4a_d3_3167))
  inject <- function(nm, stmt) hits(ws4a_inject_into(pub, nm, stmt))
  testthat::expect_gt(length(inject("ledgr_fold_envelope_plain/p4_apply", "net <- candidate$book$net_by_inst[instrument_id]")), 0L)
  testthat::expect_gt(length(inject("ledgr_fill_leg_block", "row <- match(block$instrument_id, names(applied$close_qty))")), 0L)
  testthat::expect_gt(length(inject("ledgr_output_handler/handler$record_accounting_fact", "keep <- block$instrument_id %in% held_ids")), 0L)
})

# D6: JSON encodes and parses in the fold stages only at their routed sites,
# keyed by owning stage and call shape; P4 and its candidate have none.
ws4a_json_shapes <- function(e) {
  shape <- function(x) {
    paste0(ws4a_head(x), "(", paste(vapply(as.list(x)[-1L], function(y) {
      if (is.call(y) && ws4a_head(y) == "list") paste0("list(", paste(names(y)[-1L], collapse = ","), ")") else ws4a_txt(y)
    }, ""), collapse = "; "), ")")
  }
  vapply(Filter(function(x) grepl("json|JSON", ws4a_head(x)), ws4a_calls(e)), shape, "")
}
# Cut 28 (LDG-3286 R160): the stages are the envelope's p1_value..p5_commit
# and the refusal path's bisection. The stages encode one routed detail
# themselves: P3's affordability stop. P1's valuation-stop detail and P2's
# risk-gate detail are encoded in the fold-marks.R helpers the stages call;
# P2's intent reason is stored raw and P5's reconciliation detail is encoded
# at the terminal transfer (loop_expand).
ws4a_d6_routed <- c(
  "ledgr_fold_envelope_plain/p3_plan" = "canonical_json(list(cash_before,virtual_final_cash,recorded_final_cash))"
)
ws4a_d6_hits <- function(fns) {
  unlist(lapply(names(fns), function(nm) {
    s <- ws4a_json_shapes(fns[[nm]])
    u <- unique(s)
    n <- vapply(u, function(v) sum(s == v) - sum(ws4a_d6_routed[names(ws4a_d6_routed) == nm] == v), 0)
    if (any(n > 0)) paste0(nm, ": ", u[n > 0])
  }))
}

testthat::test_that("[WS4a D6] the fold stages encode JSON only at the routed sites; P4 encodes none", {
  fns <- ws4a_sources()
  p <- function(stage) paste0("ledgr_fold_envelope_plain/", stage)
  stages <- c(p(c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit")), "ledgr_lot_first_failure")
  testthat::expect_true(all(stages %in% names(fns)))
  testthat::expect_length(ws4a_d6_hits(fns[stages]), 0L)
  testthat::expect_length(ws4a_json_shapes(fns[[p("p4_apply")]]), 0L)
  hit <- function(nm, stmt) length(ws4a_d6_hits(ws4a_inject_into(fns, nm, stmt))) > 0L
  testthat::expect_true(hit(p("p4_apply"), "encoded <- canonical_json(list(fee = fill$fee))"))
  testthat::expect_true(hit(p("p3_plan"), "canonical_json(list(intent_reason = x))"))
  testthat::expect_true(hit(
    p("p5_commit"),
    "canonical_json(list(state_update = next_state))"
  ))
})

# The published blocks and legs of the dense fixture: its durable run
# (serialized metadata) and a memory sweep (legs, with the reversal's CLOSE
# and OPEN legs). The final pulse's unfillable change warns, as it should.
# Cut 28 (LDG-3286 R161; LR-20, D3-A R7/R9): the terminal transfer publishes
# the committed fills after the loop in batches that span pulses; each
# payload call is kept with its fill rows, their pulses and first sequence.
ws4a_3167_capture <- function() {
  ns <- ws4a_ns()
  seen <- new.env()
  seen$blocks <- list()
  seen$calls <- list()
  seen$legs <- list()
  payload <- ns$ledgr_fill_event_payload
  leg <- ns$ledgr_fill_leg_block
  testthat::local_mocked_bindings(
    ledgr_fill_event_payload = function(run_id, fill, i, instrument_id, event_seq) {
      out <- payload(run_id, fill, i, instrument_id, event_seq)
      seen$blocks[[length(seen$blocks) + 1L]] <- out
      seen$calls[[length(seen$calls) + 1L]] <- list(run_id = run_id, fill = fill, i = i, instrument_id = instrument_id,
        event_seq = event_seq, pulse = fill$pulse[i])
      out
    },
    ledgr_fill_leg_block = function(...) {
      out <- leg(...)
      seen$legs[[length(seen$legs) + 1L]] <- out
      out
    },
    .package = "ledgr"
  )
  dense <- ws4a_3166_fixture(FALSE)
  on.exit(ledgr_snapshot_close(dense$snap), add = TRUE)
  suppressWarnings({
    close(ledgr_run(dense$exp(), params = dense$params, run_id = "ws4a-3167-dense", seed = 1L))
    ledgr_sweep(dense$exp(), ledgr_grid_named(c = list(strategy = dense$params)), seed = 1L)
  })
  as.list(seen)
}

testthat::test_that("[WS4a V-publication V-leg U-3167] published blocks and legs are typed and refuse the controls", {
  ns <- ws4a_ns()
  got <- ws4a_3167_capture()
  ok <- function(x, group) is.null(ns$ledgr_carrier_problem(x, group, NA_integer_))
  refuses <- function(x, group) {
    inherits(tryCatch(ns$ledgr_carrier_new(x, group, NA_integer_), error = identity), "ledgr_internal_error")
  }
  wrote <- vapply(got$blocks, function(b) identical(b$status, "WROTE"), NA)
  blocks <- got$blocks[wrote]
  calls <- got$calls[wrote]
  testthat::expect_gt(length(blocks), 0L)
  testthat::expect_true(all(vapply(blocks, ok, NA, group = "publication")))
  testthat::expect_true(all(vapply(got$legs, ok, NA, group = "leg")))
  # Committed ranges: per fold (the run and the sweep candidate), the
  # published blocks hand each committed fill row once, in order, with
  # consecutive sequences; each pulse's fills form one consecutive range.
  folds <- split(seq_along(calls), vapply(calls, `[[`, "", "run_id"))
  testthat::expect_length(folds, 2L)
  for (f in folds) {
    rows <- unlist(lapply(calls[f], `[[`, "i"))
    seqs <- unlist(lapply(blocks[f], `[[`, "event_seq"))
    pulses <- unlist(lapply(calls[f], `[[`, "pulse"))
    testthat::expect_identical(rows, seq_along(rows))
    testthat::expect_identical(seqs, seqs[[1L]] + seq_along(seqs) - 1L)
    testthat::expect_false(is.unsorted(pulses))
    for (p in unique(pulses)) testthat::expect_identical(diff(seqs[pulses == p]), rep(1L, sum(pulses == p) - 1L))
  }
  # Pulse one publishes both buys: its rows of the first batch, through the
  # production payload builder. A direct typed lot operation supplies the
  # two-leg reversal validator fixture now that public fixed baskets follow
  # the canonical long-only target rule.
  first <- calls[[1L]]
  one <- first$pulse == first$pulse[[1L]]
  b <- ns$ledgr_fill_event_payload(first$run_id, first$fill, first$i[one], first$instrument_id[one], first$event_seq)
  testthat::expect_true(ok(b, "publication"))
  testthat::expect_identical(b$side, c("BUY", "BUY"))
  testthat::expect_false(anyNA(b$cash_delta))
  testthat::expect_false(anyNA(b$position_delta))
  testthat::expect_true(all(is.na(b$source)))
  b1 <- lapply(b, function(x) x[1L])
  b1$side <- "SELL"
  b1$qty <- 2
  book <- ns$ledgr_lot_book(1L)
  book <- ns$ledgr_lot_fill(book, 1L, 1L, 1, b1$price, 0)$book
  applied <- ns$ledgr_lot_fill(book, 1L, -1L, 2, b1$price, b1$fee)$applied
  l <- ns$ledgr_fill_leg_block(b1, applied)
  testthat::expect_identical(l$action, c("CLOSE", "OPEN"))
  # Typed empty groups are accepted; the universal controls are refused:
  # storage type, a shortened column, a bound, an untyped empty column.
  empty <- lapply(b, function(v) v[0L])
  empty$status <- "NO_OP"
  empty$next_event_seq <- 4L
  testthat::expect_true(ok(empty, "publication"))
  empty_leg <- lapply(l, function(v) v[0L])
  testthat::expect_true(ok(empty_leg, "leg"))
  set <- function(x, field, value) {
    x[[field]] <- value
    x
  }
  testthat::expect_true(refuses(set(b, "event_seq", as.numeric(b$event_seq)), "publication"))
  testthat::expect_true(refuses(set(b, "qty", b$qty[-1L]), "publication"))
  testthat::expect_true(refuses(set(b, "fee", c(-1, b$fee[-1L])), "publication"))
  testthat::expect_true(refuses(set(empty, "event_id", list()), "publication"))
  testthat::expect_true(refuses(set(l, "qty", as.integer(ceiling(l$qty))), "leg"))
  testthat::expect_true(refuses(set(l, "price", l$price[-1L]), "leg"))
  testthat::expect_true(refuses(set(l, "qty", c(0, l$qty[-1L])), "leg"))
  testthat::expect_true(refuses(set(empty_leg, "fee", list()), "leg"))
  # Section 3.2 rows: F4.38 NA instrument on a FILL; F4.39 a gap in the fill
  # sequence; O3.08 a duplicate sequence; F4.40 forbidden fill evidence;
  # F4.41 OPEN before CLOSE; F4.42 an OPEN leg with P&L; and bad tokens.
  testthat::expect_true(refuses(set(b, "instrument_id", c(NA, b$instrument_id[-1L])), "publication"))
  testthat::expect_true(refuses(set(b, "event_seq", b$event_seq + c(0L, 1L)), "publication"))
  testthat::expect_true(refuses(set(b, "event_seq", rep(b$event_seq[[1L]], 2L)), "publication"))
  testthat::expect_true(refuses(set(b, "source", c("unexpected", b$source[-1L])), "publication"))
  testthat::expect_true(refuses(set(b, "source", b$source[1L]), "publication"))
  testthat::expect_true(refuses(set(b, "side", c("HOLD", "BUY")), "publication"))
  testthat::expect_true(refuses(set(b, "status", "NO_OP"), "publication"))
  testthat::expect_true(refuses(lapply(l, rev), "leg"))
  testthat::expect_true(refuses(set(l, "realized_pnl", l$realized_pnl + c(0, 1)), "leg"))
  testthat::expect_true(refuses(set(l, "action", c("CLOSE", "HOLD")), "leg"))
})

# C13b (Synthesis 3.5): a failure while the candidate is computed leaves the
# book, cash, positions, event_seq and the publication buffers exactly as
# they were at P4 entry, on the durable and memory sinks. Pulse one's second
# row gets a NaN fee inside the batch's typed fill operation, a genuine
# second-row lot refusal. Cut 28 (LDG-3286 R162; seam seed v3 Section 7.2):
# the NaN is injected through the merged ledgr_lot_fill (S1); the fold's
# p4_apply (S2) freezes, at entry and in its calling error handler, the
# fold-owned fields and the actual output handler's publication buffers and
# durable ledger population; db_live left with LR-12.
ws4a_buffers <- function(handler) {
  h <- environment(handler$flush_pulse_events)
  s <- environment(Filter(is.function, h$sink)[[1L]])
  snapshot <- function(e) if (is.environment(e)) mget(sort(ls(e, all.names = TRUE)), e)
  list(count = h$state$event_count, cols = snapshot(h$state$event_cols), pending = h$pending_fills,
    legs = s$pending_legs, inline = snapshot(s$inline_fills),
    ledger = if (!is.null(s$con)) DBI::dbGetQuery(s$con, "SELECT COUNT(*) AS n FROM ledger_events")$n)
}
ws4a_c13b_fields <- c("book", "cash", "pos", "event_seq", "nf", "fl", "hd_fill_start", "hd_nfill", "hd_nrej", "rj", "nrj",
  "position_facts", "last_executed")
# P4's candidate calculation; a control runs just before it.
ws4a_c13b_anchor <- quote(applied <- ledgr_lot_fill_checked(book, fill))
ws4a_c13b <- function(control = NULL, paths = c("durable", "memory")) {
  ns <- ws4a_ns()
  seen <- new.env()
  seen$injected <- 0L
  lot_fill <- ns$ledgr_lot_fill
  # Deep copies: a by-reference buffer write would otherwise reach both.
  rec <- ledgr_test_fold_probe(
    wrap = list(p4_apply = list(callbacks = list(
      state = function(frame) unserialize(serialize(mget(ws4a_c13b_fields, envir = frame), NULL)),
      buffers = function(frame) unserialize(serialize(ws4a_buffers(get("output_handler", envir = frame)), NULL))))),
    replace = if (is.null(control)) list() else
      list(list(id = "control", where = "p4_apply", old = ws4a_c13b_anchor, new = list(control, ws4a_c13b_anchor))))
  testthat::local_mocked_bindings(
    ledgr_lot_fill = function(book, pos, side, qty, price, fee = 0) {
      if (length(pos) >= 2L) {
        fee[[2L]] <- NaN
        seen$injected <- seen$injected + 1L
      }
      lot_fill(book, pos, side, qty, price, fee)
    },
    .package = "ledgr"
  )
  dense <- ws4a_3166_fixture(FALSE)
  on.exit(ledgr_snapshot_close(dense$snap), add = TRUE)
  out <- list()
  if ("durable" %in% paths) {
    out$durable <- tryCatch(ledgr_run(dense$exp(), params = dense$params, run_id = "c13b-durable", seed = 1L), error = identity)
  }
  if ("memory" %in% paths) {
    out$memory <- ledgr_sweep(dense$exp(), ledgr_grid_named(c = list(strategy = dense$params)), seed = 1L)
  }
  ledgr_test_probe_check(rec, fired = c("p4_apply", if (!is.null(control)) "control"))
  # One pair per P4 invocation that raised: its entry and error snapshots.
  key <- function(ev) paste(ev$entry, ev$invocation)
  enters <- ledgr_test_probe_events(rec, "p4_apply", "enter")
  errors <- ledgr_test_probe_events(rec, "p4_apply", "error")
  pairs <- lapply(errors, function(e) {
    b <- enters[[match(key(e), vapply(enters, key, ""))]]
    list(class = e$error$class[[1L]], before = b$callbacks, after = e$callbacks)
  })
  c(out, list(pairs = pairs, injected = seen$injected))
}
ws4a_unchanged <- function(pair, part = c("state", "buffers")) identical(pair$before[part], pair$after[part])

testthat::test_that("[WS4a C13b] a candidate-calculation error leaves state and buffers unchanged", {
  got <- ws4a_c13b()
  testthat::expect_s3_class(got$durable, "ledgr_invalid_lot_fill")
  testthat::expect_identical(got$memory$status, "FAILED")
  testthat::expect_identical(got$memory$error_class[[1L]], "ledgr_invalid_lot_fill")
  testthat::expect_gt(got$injected, 0L)
  testthat::expect_length(got$pairs, 2L)
  testthat::expect_identical(vapply(got$pairs, `[[`, "", "class"), rep("ledgr_invalid_lot_fill", 2L))
  testthat::expect_true(all(vapply(got$pairs, ws4a_unchanged, NA)))
  # Controls, each reaching the intended lot refusal: the book installed
  # before the candidate is computed; row one published through the actual
  # output handler before it; row one written to the fill record (fl, nf)
  # before it. Each changes the snapshot it touches.
  controls <- list(
    state = quote(if (n_fill > 1L) book <<- ledgr_lot_fill(book, fill$pos[1L], fill$side[1L], fill$qty[1L],
      fill$price[1L], fill$fee[1L])$book),
    buffers = quote(if (n_fill > 1L) output_handler$write_fill_events(fill = fill, i = 1L,
      instrument_id = ids[fill$pos[1L]], event_seq = event_seq)),
    state = quote(if (n_fill > 1L) {
      fl$qty[nf + 1L] <<- fill$qty[[1L]]
      nf <<- nf + 1L
    })
  )
  for (k in seq_along(controls)) {
    bad <- ws4a_c13b(controls[[k]], paths = "memory")
    testthat::expect_identical(bad$memory$status, "FAILED", info = k)
    testthat::expect_identical(bad$memory$error_class[[1L]], "ledgr_invalid_lot_fill", info = k)
    testthat::expect_length(bad$pairs, 1L)
    testthat::expect_false(all(vapply(bad$pairs, ws4a_unchanged, NA, part = names(controls)[[k]])), info = k)
  }
})
# Refusal order (Synthesis 3.5 keeps classes, messages and precedence): a
# batch refuses with its earliest failing fill, as one typed fill operation
# per fill did; a fill's publication refusal precedes a later fill's lot
# refusal. Unit cases compare with the per-fill sequence; public cases are
# the base 953338df outcomes of records/ldg3167/probe_multi.R.
testthat::test_that("[WS4a 3167 precedence] a batch refuses in the per-fill order with the base conditions", {
  ns <- ws4a_ns()
  book <- ns$ledgr_lot_book(3L)
  group <- function(qty, fee) list(k = 1:3, pos = 1:3, side = rep(1L, 3L), qty = qty, price = rep(10, 3L), fee = fee)
  condition <- function(e) c(class(e)[[1L]], conditionMessage(e))
  sequential <- function(f) {
    b <- book
    for (r in seq_along(f$pos)) {
      out <- tryCatch(ns$ledgr_lot_fill(b, f$pos[r], f$side[r], f$qty[r], f$price[r], f$fee[r]), error = identity)
      if (inherits(out, "error")) return(c(r, condition(out)))
      b <- out$book
    }
    "none"
  }
  # P4's candidate path (Cut 28, LDG-3286 R163): the batch through the merged
  # kernel, then the refusal path's bisection to its first failing row.
  batched <- function(f) {
    out <- tryCatch(ns$ledgr_lot_fill(book, f$pos, f$side, f$qty, f$price, f$fee), error = identity)
    if (!inherits(out, "error")) return("none")
    out <- ns$ledgr_lot_first_failure(book, f, out)
    c(out$row, condition(out$error))
  }
  applied <- c("ledgr_lot_state_invariant", "Invalid applied lot rows.")
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  # The 1e308 rows overflow the lot basis; cut 5 amendment_overflow refuses
  # them as invalid fill input (they were ledgr_lot_state_invariant).
  cases <- list(
    applied1_input2 = list(group(c(1e308, 1, 1), c(0, NaN, 0)), c(1, input)),
    input2_applied3 = list(group(c(1, 1, 1e308), c(0, NaN, 0)), c(2, input)),
    applied2_input3 = list(group(c(1, 1e308, 1), c(0, 0, Inf)), c(2, input)),
    input3 = list(group(c(1, 1, 1), c(0, 0, NaN)), c(3, input)),
    none = list(group(c(1, 2, 3), c(0, 0.5, 1)), "none")
  )
  for (name in names(cases)) {
    f <- cases[[name]][[1L]]
    testthat::expect_identical(batched(f), as.character(cases[[name]][[2L]]), info = name)
    testthat::expect_identical(batched(f), sequential(f), info = name)
  }
  # Control: the batch operation alone reports a later row's input refusal.
  plain <- tryCatch(ns$ledgr_lot_fill(book, 1:3, rep(1L, 3L), c(1e308, 1, 1), rep(10, 3L), c(0, NaN, 0)), error = identity)
  testthat::expect_false(identical(condition(plain), applied))

})

# Cut 5 amendment_overflow (maintainer, 2026-10-31): a fill whose lot
# accounting overflows to a non-finite value from finite inputs is refused at
# the fill as invalid fill input, on runs and sweeps and on both producers.
# The base accepted it (a durable run failed later at metadata encoding or
# completed, a sweep completed with infinite values). A corrupt book keeps
# the applied-row invariant.
testthat::test_that("[WS4a overflow refusal] a fill whose lot accounting overflows is refused as invalid fill input", {
  ns <- ws4a_ns()
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  applied <- c("ledgr_lot_state_invariant", "Invalid applied lot rows.")
  through <- c("ledgr_lot_state_invariant", "Lot accounting cannot open through an unconsumed opposing lot.")
  condition <- function(expr) {
    e <- tryCatch({
      force(expr)
      NULL
    }, error = identity)
    if (is.null(e)) "none" else c(class(e)[[1L]], conditionMessage(e))
  }
  # A two-instrument book whose first instrument holds the given lots. The
  # cached basis may differ from the lots (V-book checks it only on openings).
  lots <- function(qty, price, basis = sum(qty * price), realized = 0) {
    b <- ns$ledgr_lot_book(2L)
    n <- length(qty)
    b$capacity <- c(n, 0L)
    b$offset <- c(0L, n)
    b$tail <- c(n, 0L)
    b$lot_qty <- qty
    b$lot_price <- price
    b$net_by_inst <- c(sum(qty), 0)
    b$cost_basis_by_inst <- c(basis, 0)
    b$total_cost_basis <- basis
    b$realized_pnl <- realized
    b
  }
  # The rows and book the kernel computes with the refusal taken away: the
  # book reported corrupt (no overflow refusal), and the merged kernel's own
  # refusal of a non-finite applied row and its debug applied-row and book
  # checks passed (Cut 28, LDG-3286 R164).
  unchecked <- function(b, ...) {
    testthat::with_mocked_bindings(
      ledgr_lot_book_problem = function(...) "reported corrupt",
      ledgr_state_invariant = function(message) invisible(NULL),
      ledgr_lot_applied = function(input, ...) list(...),
      ledgr_lot_book_validate = function(book, ...) invisible(book),
      ns$ledgr_lot_fill(b, ...),
      .package = "ledgr"
    )
  }
  # Unit controls, one per overflowing field: each refuses, and without the
  # refusal the named field is non-finite while the fill inputs are finite.
  fields <- list(
    opened_basis = list(ns$ledgr_lot_book(2L), 1L, 1L, 1e308, 10, 0, function(o) o$book$cost_basis_by_inst[[1L]]),
    realized_close = list(lots(-1e308, 1), 1L, 1L, 1e308, 10, 0, function(o) o$applied$realized_close),
    closing_basis = list(lots(c(-1e300, -1e300), c(1e8, 1e8), basis = -1.7e308), 1L, 1L, 2e300, 1e8, 0,
      function(o) o$book$cost_basis_by_inst[[1L]]),
    position = list(lots(1e308, 1e-10), 1L, 1L, 1e308, 1e-10, 0, function(o) o$applied$position_after),
    realized_after_fee = list(lots(-1e308, 1), 1L, 1L, 1e308, 2, 1e308, function(o) o$applied$realized_delta),
    realized_total = list(lots(-1, 1, realized = -1.7e308), 1L, 1L, 1, 5e307, 0, function(o) o$applied$event_realized),
    basis_total = list(ns$ledgr_lot_book(2L), 1:2, c(1L, 1L), c(1e307, 1e307), c(10, 10), 0,
      function(o) o$applied$event_cost_basis[[2L]])
  )
  for (name in names(fields)) {
    a <- fields[[name]]
    testthat::expect_null(ns$ledgr_lot_book_problem(a[[1L]], reduction = FALSE), info = name)
    testthat::expect_identical(condition(ns$ledgr_lot_fill(a[[1L]], a[[2L]], a[[3L]], a[[4L]], a[[5L]], a[[6L]])),
      input, info = name)
    o <- unchecked(a[[1L]], a[[2L]], a[[3L]], a[[4L]], a[[5L]], a[[6L]])
    testthat::expect_false(is.finite(a[[7L]](o)), info = name)
  }
  # Only the field named fails in the row-level controls.
  o <- unchecked(lots(-1e308, 1), 1L, 1L, 1e308, 2, 1e308)
  testthat::expect_true(is.finite(o$applied$realized_close))
  o <- unchecked(lots(-1, 1, realized = -1.7e308), 1L, 1L, 1, 5e307)
  testthat::expect_true(is.finite(o$applied$realized_delta))
  o <- unchecked(ns$ledgr_lot_book(2L), 1:2, c(1L, 1L), c(1e307, 1e307), c(10, 10))
  testthat::expect_true(all(is.finite(o$book$cost_basis_by_inst)))
  # Control: a corrupt book keeps the applied-row invariant (a live lot
  # without a price; an infinite total), and a valid book reported corrupt
  # falls back to it too.
  corrupt <- lots(-1, NA_real_, basis = -1)
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(corrupt, reduction = FALSE)))
  testthat::expect_identical(condition(ns$ledgr_lot_fill(corrupt, 1L, 1L, 1, 10)), applied)
  infinite <- ns$ledgr_lot_book(2L)
  infinite$total_cost_basis <- Inf
  testthat::expect_identical(condition(ns$ledgr_lot_fill(infinite, 1L, 1L, 1, 10)), applied)
  testthat::with_mocked_bindings(
    ledgr_lot_book_problem = function(...) "reported corrupt",
    testthat::expect_identical(condition(ns$ledgr_lot_fill(ns$ledgr_lot_book(2L), 1L, 1L, 1e308, 10)), applied),
    .package = "ledgr"
  )

  # Precedence. A zero live lot passes V-book and refuses as an opening
  # through an opposing lot. Within a row a closing overflow comes before
  # that check and an opened-basis overflow after it; across rows the
  # earliest failing row refuses, in the kernel and in P4's candidate.
  zero <- lots(0, 1, basis = 0)
  testthat::expect_identical(condition(ns$ledgr_lot_fill(zero, 1L, 1L, 1e308, 10)), through)
  testthat::expect_identical(condition(ns$ledgr_lot_fill(lots(c(-1e308, 0), c(1, 1), basis = -1e308), 1L, 1L, 1.5e308, 10)),
    input)
  testthat::expect_identical(condition(ns$ledgr_lot_fill(zero, 1:2, c(1L, 1L), c(1, 1e308), c(10, 10))), through)
  testthat::expect_identical(condition(ns$ledgr_lot_fill(zero, 2:1, c(1L, 1L), c(1e308, 1), c(10, 10))), input)
  # P4's candidate path: the merged kernel, then the bisection (LDG-3286 R164).
  batch <- function(pos, qty, fee = c(0, 0)) {
    f <- list(k = 1:2, pos = pos, side = c(1L, 1L), qty = qty, price = c(10, 10), fee = fee)
    out <- tryCatch(ns$ledgr_lot_fill(zero, f$pos, f$side, f$qty, f$price, f$fee), error = identity)
    out <- ns$ledgr_lot_first_failure(zero, f, out)
    c(out$row, condition(stop(out$error)))
  }
  testthat::expect_identical(batch(1:2, c(1, 1e308)), c("1", through))
  testthat::expect_identical(batch(2:1, c(1e308, 1)), c("1", input))
  testthat::expect_identical(batch(c(2L, 1L), c(1, 1e308), c(NaN, 0)), c("1", input))
  testthat::expect_identical(batch(c(2L, 1L), c(1, 1), c(0, 0)), c("2", through))

})

# Public runs and sweeps for the WS13 close review's F1 and F2 (correction
# round 1): one instrument S, four daily pulses, no costs; "none" for a run
# that returns, the sweep's status, condition and final equity otherwise.
ws4a_public_ovf <- function(avail, price, opening, targets, compiled = FALSE) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  bars <- data.frame(ts_utc = pulses, instrument_id = "S", open = price, high = price, low = price,
    close = price, volume = 1000, stringsAsFactors = FALSE)
  db <- tempfile(fileext = ".duckdb")
  snap <- if (avail) {
    sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400,
      stringsAsFactors = FALSE), venue_id = "XNYS")
    ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "S"),
      facts = ledgr_facts(sessions), price_basis = "split_adjusted", db_path = db)
  } else {
    ledgr_snapshot_from_df(bars, db_path = db)
  }
  on.exit(ledgr_snapshot_close(snap))
  exp <- ledgr_experiment(snap, function(ctx, params) {
    t <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) t[names(params$t)] <- unlist(params$t)
    t
  }, cost_model = ledgr_cost_zero(), opening = opening)
  condition <- function(e) c(class(e)[[1L]], conditionMessage(e))
  run <- if (!compiled) {
    e <- tryCatch({
      close(suppressWarnings(ledgr_run(exp, params = list(t = targets), run_id = "ovf", seed = 1L)))
      NULL
    }, error = identity)
    if (is.null(e)) "none" else condition(e)
  }
  s <- suppressWarnings(ledgr_sweep(exp, ledgr_grid_named(c = list(strategy = list(t = targets))), seed = 1L,
    compiled_accounting_model = if (compiled) "spot_fifo" else NULL))
  sweep <- if (identical(s$status[[1L]], "DONE")) c("DONE", s$final_equity[[1L]]) else c(s$error_class[[1L]], s$error_msg[[1L]])
  list(run = run, sweep = sweep)
}

# Cut 5 amendment_valuation (maintainer, 2026-10-31; ws13_close_review.md F1):
# a non-finite run-order valuation of finite admitted holdings is carried by
# the decision packet, and the run reaches the base refusal point and
# condition. Base outcomes (953338df) are in the comments.
testthat::test_that("[WS4a valuation overflow] a non-finite valuation reaches the base refusal point", {
  ns <- ws4a_ns()
  non_finite <- c("ledgr_config_non_finite",
    "canonical_json() does not allow non-finite numeric values in config (Inf/-Inf/NaN).")
  invalid_effect <- c("ledgr_invalid_accounting_event",
    "Accounting event metadata must provide finite cash_delta and position_delta values.")
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  long <- ledgr_opening(cash = 1000, positions = c(S = 1e308), cost_basis = c(S = 1))
  # Holding 1e308 marked at 10 (and at 1.9) values to Inf; the base and the
  # candidate both refuse at P5's reconciliation detail on the run and the
  # sweep. Before the amendment the packet refused as ledgr_internal_error.
  testthat::expect_identical(ws4a_public_ovf(TRUE, 10, long, list()), list(run = non_finite, sweep = non_finite))
  testthat::expect_identical(ws4a_public_ovf(TRUE, 1.9, long, list()), list(run = non_finite, sweep = non_finite))
  # Selling it at 1.9: the proceeds are infinite but the lot accounting is
  # finite. The run refuses at the fill's metadata (P4), the sweep at P5, as
  # on the base (P3's expected final cash carries the Inf).
  testthat::expect_identical(ws4a_public_ovf(TRUE, 1.9, long, list(S = 0)), list(run = invalid_effect, sweep = invalid_effect))
  # The review's case, selling it at 10: valued without refusal, the sale's
  # realized P&L (10 - 1) * 1e308 overflows, so amendment_overflow refuses the
  # fill (base: ledgr_config_non_finite later, at P4's metadata on the run
  # and at P5 on the sweep).
  testthat::expect_identical(ws4a_public_ovf(TRUE, 10, long, list(S = 0)), list(run = input, sweep = input))
  # A fixed basket now follows the same canonical valuation rule.
  testthat::expect_identical(ws4a_public_ovf(FALSE, 1.9, long, list()), list(run = non_finite, sweep = non_finite))
  # The decision-packet half (the captured P1 packet's derived valuation and
  # the pre-amendment field-token control) retired at Cut 28 with the P1
  # packet groups (LDG-3286 R165; LR-13, as [WS4a V-packet U-3165]); the
  # overflow witnesses above stay (LDG-3276, LR-26).
})

# Cut 5 amendment_overflow on the compiled spot_fifo path (ws13_close_review.md
# F2): the C++ batch is unchanged; its R wrapper refuses a fill whose lot
# accounting overflows with the canonical condition at the earliest row, and
# installs and publishes nothing for the refused batch.
testthat::test_that("[WS4a compiled overflow] the compiled path refuses an overflowing fill as invalid fill input", {
  ns <- ws4a_ns()
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  cash <- ledgr_opening(cash = 1000)
  negative <- ledgr_opening(cash = 1000, positions = c(S = 1e308), cost_basis = c(S = -1))
  # LR-25 (Cut 28, LDG-3286 R166): the public spot_fifo path runs the R lot
  # kernel, so the compiled append count retires, with the handler mock that
  # attached it; the sweep result stays.
  testthat::expect_identical(ws4a_public_ovf(FALSE, 10, cash, list(S = 5), compiled = TRUE)$sweep,
    c("DONE", "1000"))
  # Earliest-row precedence at the wrapper: row 1 overflows its opened basis,
  # row 2 has an infinite fee, which the native batch refuses with its own
  # input message. Row 1 refuses first, as in the canonical candidate;
  # reversed, the native input refusal of row 1 keeps its condition.
  condition <- function(expr) {
    e <- tryCatch({
      force(expr)
      NULL
    }, error = identity)
    if (is.null(e)) "none" else conditionMessage(e)
  }
  state <- list(cash = 1000, positions = c(0, 0), lot_state = ns$ledgr_lot_book(2L))
  fills <- function(qty, fee) {
    list(k = 1:2, pos = 1:2, side = c(1L, 1L), qty = qty, price = c(10, 10), fee = fee,
      exec_ts = c(86400, 86400), cash_delta = -(qty * 10 + fee), position_delta = qty)
  }
  wrapper <- function(f) condition(ns$ledgr_run_compiled_spot_fifo_batch("w", f, state, c("A", "B"), 1L))
  testthat::expect_identical(wrapper(fills(c(1e308, 1), c(0, Inf))), input[[2L]])
  # The canonical candidate (P4's path): the merged kernel, then the bisection.
  canonical <- fills(c(1e308, 1), c(0, Inf))
  refused <- tryCatch(ns$ledgr_lot_fill(state$lot_state, canonical$pos, canonical$side, canonical$qty, canonical$price,
    canonical$fee), error = identity)
  testthat::expect_s3_class(refused, "error")
  testthat::expect_identical(ns$ledgr_lot_first_failure(state$lot_state, canonical, refused)$row, 1L)
  testthat::expect_identical(wrapper(fills(c(1, 1e308), c(Inf, 0))), "`fill_fee` must be finite >= 0.")
  testthat::expect_identical(wrapper(fills(c(1, 1e308), c(0, 0))), input[[2L]])
  testthat::expect_identical(wrapper(fills(c(1, 2), c(0, 0))), "none")
  # Close re-review 1, N2: on suspicion an earlier canonical transition
  # refusal keeps its condition instead of being discarded.
  z <- ns$ledgr_lot_book(2L)
  z$capacity <- c(1L, 0L)
  z$offset <- c(0L, 1L)
  z$tail <- c(1L, 0L)
  z$lot_qty <- 0
  z$lot_price <- 1
  testthat::expect_null(ns$ledgr_lot_book_problem(z, reduction = FALSE))
  state$lot_state <- z
  testthat::expect_error(
    ns$ledgr_run_compiled_spot_fifo_batch("w", fills(c(1, 1e308), c(0, 0)), state, c("A", "B"), 1L),
    "Lot accounting cannot open through an unconsumed opposing lot.",
    fixed = TRUE, class = "ledgr_lot_state_invariant"
  )
})

# U-3168 and U-3167 at construction (ws13_close_review.md F3): a diagnostic
# segment is validated where it enters production, and the empty publication
# block is validated like a written one.
testthat::test_that("[WS4a U-3168 U-3167 construction] staging segments and empty blocks are validated where built", {
  ns <- ws4a_ns()
  # The staging half (ledgr_fold_state_new, ledgr_fold_diagnostic_staging,
  # ledgr_fold_staging_add and its row-builder control) retired at Cut 28 with
  # the old fold's staging object (LDG-3286 R167; LR-17, D3-A R10: P5 or an
  # E stop drains into owned in-memory records).

  # The empty publication: an event sequence of 0 is the argument refusal
  # (before: a NO_OP block with next_event_seq 0, which the publication
  # validator refuses); a numeric sequence is normalized to an integer.
  # Cut 28 amendment_ws49 (5), LDG-3286 row R167: the event-sequence check is
  # an internal hand-off check, placed in debug (LR-18), so the refusal half
  # runs only with debug on.
  if (ns$.ledgr_debug) {
    testthat::expect_error(ns$ledgr_fill_event_payload("review", NULL, integer(), character(), 0L),
      "`event_seq` must be an integer >= 1.", fixed = TRUE, class = "ledgr_invalid_args")
  }
  empty <- ns$ledgr_fill_event_payload("review", NULL, integer(), character(), 3)
  testthat::expect_identical(empty$status, "NO_OP")
  testthat::expect_identical(empty$next_event_seq, 3L)
  testthat::expect_null(ns$ledgr_carrier_problem(empty, "publication", NA_integer_))
  old <- utils::modifyList(empty, list(next_event_seq = 0L))
  testthat::expect_false(is.null(ns$ledgr_carrier_problem(old, "publication", NA_integer_)))
})

# W1: the observed application order inside P4 (Cut 28, LDG-3286 R168; seam
# seed v3 Sections 7.2 and 7.3; pulse plumbing R9 as amended, 'the order
# inside P4'): P4 installs the successful book, writes the compact rows with
# their leg columns, advances the event sequence, then installs the
# lot-derived positions and the ordered cash. The fold's p4_apply (S2) is
# marked after the candidate calculation (the baseline) and after each
# install statement; at each mark the actual state is frozen, and each change
# is first seen done at the mark that follows it in time. The fold records
# the leg columns with every compact row on every path, so the old
# handler-specific leg and no-leg branches have no successor; the compiled
# arm left with LR-25.
ws4a_w1_order <- c("book_installed", "rows_with_legs", "sequence_advanced", "positions_installed", "cash_installed")
ws4a_w1_legs <- c("close_qty", "open_qty", "realized_close")
ws4a_w1_stmt <- list(
  candidate = quote(applied <- ledgr_lot_fill_checked(book, fill)),
  book = quote(book <<- applied$book),
  legs = quote(fl$realized_close[rows] <<- a$realized_close),
  sequence = quote(event_seq <<- event_seq + n_fill),
  positions = quote(pos[fill$pos] <<- book$net_by_inst[fill$pos]),
  cash = quote(cash <<- ledgr_cash_scan(cash, fill$cash_delta)[[n_fill]])
)
# The frozen state at a mark (deep copies), read through P4's frame; at the
# baseline also the candidate and the expected installed values.
ws4a_w1_state <- function(frame) {
  fl <- get("fl", envir = frame)
  # P4's rows of this pulse (`rows`, once assigned; before that, after the
  # current used count).
  rows <- get0("rows", envir = frame, inherits = FALSE)
  if (is.null(rows)) rows <- get("nf", envir = frame) + seq_len(get("n_fill", envir = frame))
  s <- list(book = get("book", envir = frame), event_seq = get("event_seq", envir = frame),
    pos = get("pos", envir = frame), cash = get("cash", envir = frame),
    legs = lapply(fl[ws4a_w1_legs], `[`, rows))
  applied <- get0("applied", envir = frame, inherits = FALSE)
  if (!is.null(applied) && is.null(get0("a", envir = frame, inherits = FALSE))) {
    fill <- get("fill", envir = frame)
    s$expected <- list(book = applied$book, legs = applied$applied[ws4a_w1_legs],
      event_seq = s$event_seq + length(fill$k), fill_pos = fill$pos,
      cash = ledgr_cash_scan(s$cash, fill$cash_delta)[[length(fill$k)]])
  }
  unserialize(serialize(s, NULL))
}
# Runs the fixture's durable run and memory sweep under the probe with the
# given P4 edits; returns, per P4 invocation with fills, the time-ordered
# mark at which each change is first seen done.
ws4a_w1 <- function(replace = list()) {
  marks <- lapply(names(ws4a_w1_stmt), function(nm) {
    list(id = paste0("w1_", nm), where = "p4_apply",
      after = ws4a_w1_stmt[[nm]], callbacks = list(state = ws4a_w1_state))
  })
  rec <- ledgr_test_fold_probe(replace = replace, mark = marks)
  dense <- ws4a_3166_fixture(FALSE)
  on.exit(ledgr_snapshot_close(dense$snap), add = TRUE)
  error <- tryCatch(suppressWarnings({
    close(ledgr_run(dense$exp(), params = dense$params, run_id = "w1-durable", seed = 1L))
    ledgr_sweep(dense$exp(), ledgr_grid_named(c = list(strategy = dense$params)), seed = 1L)
    NULL
  }), error = identity)
  ledgr_test_probe_check(rec, fired = c(vapply(marks, `[[`, "", "id"), names(replace)))
  events <- ledgr_test_probe_events(rec, phase = "mark")
  key <- vapply(events, function(ev) paste(ev$entry, ev$invocation), "")
  firsts <- lapply(split(events, factor(key, unique(key))), function(evs) {
    b <- evs[[1L]]$callbacks$state
    e <- b$expected
    done <- function(s) {
      c(book_installed = identical(s$book, e$book), rows_with_legs = identical(unname(s$legs), unname(e$legs)),
        sequence_advanced = identical(s$event_seq, e$event_seq),
        positions_installed = identical(s$pos[e$fill_pos], e$book$net_by_inst[e$fill_pos]),
        cash_installed = identical(s$cash, e$cash))
    }
    first <- stats::setNames(rep(NA_integer_, length(ws4a_w1_order)), ws4a_w1_order)
    for (k in seq_along(evs)[-1L]) {
      d <- done(evs[[k]]$callbacks$state)
      first[d & is.na(first)] <- k - 1L
    }
    list(baseline = done(b), first = first, entry = evs[[1L]]$entry)
  })
  list(firsts = firsts, entries = rec$entries, error = error)
}
ws4a_w1_ok <- function(first) identical(unname(first), seq_along(ws4a_w1_order))

testthat::test_that("[WS4a W1] P4 installs the book, publishes, advances, records legs, then installs positions and cash", {
  got <- ws4a_w1()
  testthat::expect_null(got$error)
  # Both folds (the durable run and the sweep candidate) apply fills; nothing
  # is installed at the baseline, and each change is first seen in order.
  testthat::expect_identical(got$entries, 2L)
  testthat::expect_setequal(vapply(got$firsts, `[[`, 0L, "entry"), 1:2)
  testthat::expect_false(any(vapply(got$firsts, function(f) any(f$baseline), NA)))
  testthat::expect_true(all(vapply(got$firsts, function(f) ws4a_w1_ok(f$first), NA)))
  # The comparator fails every swapped pair of the declared order.
  first <- stats::setNames(seq_along(ws4a_w1_order), ws4a_w1_order)
  for (p in utils::combn(length(ws4a_w1_order), 2L, simplify = FALSE)) {
    swapped <- first
    swapped[p] <- swapped[rev(p)]
    testthat::expect_false(ws4a_w1_ok(swapped))
  }
  # P4 edits: the sequence advanced early and the positions installed early
  # (each leaving the canonical statement in place), and each statement moved
  # before the rows with legs.
  s <- ws4a_w1_stmt
  early_sequence <- quote(event_seq <<- event_seq + length(fill$k))
  early_positions <- quote(pos[fill$pos] <<- applied$book$net_by_inst[fill$pos])
  controls <- list(
    early_sequence = list(list(id = "early", where = "p4_apply", old = s$book, new = list(s$book, early_sequence))),
    early_positions = list(list(id = "early", where = "p4_apply", old = s$book, new = list(s$book, early_positions))),
    moved_sequence = list(list(id = "removed", where = "p4_apply", old = s$sequence, new = quote(NULL)),
      list(id = "moved", where = "p4_apply", old = s$book, new = list(s$book, s$sequence))),
    moved_positions = list(list(id = "removed", where = "p4_apply", old = s$positions, new = quote(NULL)),
      list(id = "moved", where = "p4_apply", old = s$book, new = list(s$book, s$positions)))
  )
  for (name in names(controls)) {
    replace <- controls[[name]]
    names(replace) <- vapply(replace, `[[`, "", "id")
    bad <- ws4a_w1(replace)
    testthat::expect_gt(length(bad$firsts), 0L)
    testthat::expect_false(all(vapply(bad$firsts, function(f) ws4a_w1_ok(f$first), NA)), info = name)
  }
})
# --- LDG-3168: diagnostics staging, equity record, stop results ------------

# Runs the 3166 fixture (availability or dense; durable run and memory sweep)
# and observes the fold at its boundaries (Cut 28, LDG-3286 R191; seam seed
# v3 Section 7.2): the five stages of the envelope (S2 wraps) with
# `processed` and `n_eq` at enter and exit, each exit's stop flag, P1's
# equity rows, the terminal transfer (loop_publish) and the seat result's
# equity record; the terminal writer (S1, wrapping ledgr_fold_diagnostic_
# writer) records each explicit block's sequences and outcomes before
# forwarding (with `dup_stopped`, it counts each stopped row twice, still
# forwarding the block unchanged), each implicit block's decision and
# execution sequences, and the logical coverage. `stop_at` perturbs the
# planner's expected cash when the fold's latest P3 entry is that pulse (a
# P3 affordability stop, as C8a; S1 on ledgr_plan_pulse), with its reach
# counted. `replace` is a list of S2 replace edits (product controls).
ws4a_3168_stages <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit")
ws4a_3168_capture <- function(avail, paths = c("run", "sweep"), stop_at = NA_integer_, replace = list(),
                              dup_stopped = FALSE, fixture = NULL) {
  ns <- ws4a_ns()
  seen <- new.env()
  seen$exits <- list()
  seen$handed <- list()
  seen$implicit <- list()
  seen$coverage <- list()
  seen$p3_i <- NA_integer_
  seen$reached <- 0L
  wrap <- lapply(stats::setNames(nm = ws4a_3168_stages), function(s) {
    list(observe = c("processed", "n_eq"),
      exit = function(ev, value) {
        seen$exits[[length(seen$exits) + 1L]] <- list(scope = ev$scope, entry = ev$entry, invocation = ev$invocation,
          i = ev$i, stop = is.list(value) && isTRUE(value$stop))
        value
      })
  })
  wrap$p1_value$observe <- c("processed", "n_eq", "eq")
  wrap$p3_plan$enter <- function(ev) seen$p3_i <- ev$i
  wrap$loop_publish <- list()
  rec <- ledgr_test_fold_probe(wrap = wrap, replace = replace, result = "equity_facts")
  plan <- ns$ledgr_plan_pulse
  writer <- ns$ledgr_fold_diagnostic_writer
  testthat::local_mocked_bindings(
    ledgr_plan_pulse = function(...) {
      out <- plan(...)
      if (identical(seen$p3_i, stop_at)) {
        out$expected_final_cash <- out$expected_final_cash + 1
        seen$reached <- seen$reached + 1L
      }
      out
    },
    ledgr_fold_diagnostic_writer = function(...) {
      w <- writer(...)
      append_block <- w$append_block
      append_implicit <- w$append_implicit
      record_coverage <- w$record_coverage
      w$append_block <- function(block) {
        handed <- seq_along(block$diagnostic_seq)
        if (dup_stopped) handed <- c(handed, which(block$outcome %in% "stopped"))
        seen$handed[[length(seen$handed) + 1L]] <- list(entry = rec$entries, seq = block$diagnostic_seq[handed],
          outcome = block$outcome[handed])
        append_block(block)
      }
      w$append_implicit <- function(block) {
        seen$implicit[[length(seen$implicit) + 1L]] <- list(entry = rec$entries, decision_seq = block$decision_seq,
          execution_seq = block$execution_seq)
        append_implicit(block)
      }
      w$record_coverage <- function(n) {
        seen$coverage[[length(seen$coverage) + 1L]] <- list(entry = rec$entries, n = as.integer(n),
          codec = isTRUE(w$can_encode))
        record_coverage(n)
      }
      w
    },
    .package = "ledgr"
  )
  out <- list()
  if (is.null(fixture)) {
    fx <- ws4a_3166_fixture(avail)
    on.exit(ledgr_snapshot_close(fx$snap), add = TRUE)
    if ("run" %in% paths) {
      out$run <- tryCatch({
        close(suppressWarnings(ledgr_run(fx$exp(), params = fx$params, run_id = "ws4a-3168-run", seed = 1L)))
        "returned"
      }, error = identity)
    }
    if ("sweep" %in% paths) {
      out$sweep <- tryCatch(suppressWarnings(ledgr_sweep(fx$exp(), ledgr_grid_named(c = list(strategy = fx$params)),
        seed = 1L)), error = identity)
    }
  } else {
    out$run <- fixture()
  }
  if (!is.na(stop_at)) testthat::expect_gt(seen$reached, 0L)
  ledgr_test_probe_check(rec, fired = c(ws4a_3168_stages, "loop_publish", vapply(replace, function(r) r$id, "")))
  c(out, list(rec = rec), as.list(seen))
}
# Each stage invocation's processed and n_eq at enter and exit and its stop
# flag.
ws4a_3168_steps <- function(got) {
  ev <- ledgr_test_probe_events(got$rec, ws4a_3168_stages, c("enter", "exit"))
  key <- function(e) paste(e$scope, e$entry, e$invocation)
  enters <- Filter(function(e) e$phase == "enter", ev)
  exits <- Filter(function(e) e$phase == "exit", ev)
  stops <- vapply(got$exits, function(x) isTRUE(x$stop), NA)
  stop_key <- vapply(got$exits, function(x) paste(x$scope, x$entry, x$invocation), "")
  lapply(exits, function(x) {
    b <- enters[[match(key(x), vapply(enters, key, ""))]]
    list(scope = x$scope, entry = x$entry, i = x$i, stop = stops[[match(key(x), stop_key)]],
      processed = x$observed$processed - b$observed$processed, n_eq = x$observed$n_eq - b$observed$n_eq,
      eq = x$observed$eq, n_eq_after = x$observed$n_eq)
  })
}

# D2 (runtime, Cut 28: LDG-3286 R170; D3-A amended R10, LR-20): the pulse
# loop drains into owned in-memory records and the terminal transfer hands
# them to the writer after the loop. Each committed logical row is handed
# once: per fold, the explicit blocks' sequences and the implicit blocks'
# decision and execution sequences hold no duplicate and lie within the
# recorded coverage, and a fold that hands its holds and clean fills (a
# codec sink) covers every logical row.
ws4a_d2_runtime <- function(got) {
  entries <- vapply(got$coverage, `[[`, 0L, "entry")
  unlist(lapply(seq_along(got$coverage), function(k) {
    e <- entries[[k]]
    n <- got$coverage[[k]]$n
    explicit <- unlist(lapply(Filter(function(h) h$entry == e, got$handed), `[[`, "seq"))
    imp <- Filter(function(h) h$entry == e, got$implicit)
    implicit <- unlist(lapply(imp, function(h) c(h$decision_seq, h$execution_seq[!is.na(h$execution_seq)])))
    all <- c(explicit, implicit)
    c(if (anyDuplicated(all)) sprintf("fold %d hands a logical row twice", e),
      if (any(all < 1L | all > n)) sprintf("fold %d hands a row outside its %d logical rows", e, n),
      if (got$coverage[[k]]$codec && !identical(sort(all), seq_len(n))) sprintf("fold %d hands %d of its %d logical rows", e,
        length(unique(all)), n))
  }))
}
# D10 (runtime, Cut 28: LDG-3286 R171): P1 writes exactly one equity row on
# every valued pulse and none on a stop; the fold's returned equity record
# holds exactly the valued rows, as P1 wrote them.
ws4a_d10_runtime <- function(got) {
  steps <- Filter(function(s) s$scope == "p1_value", ws4a_3168_steps(got))
  fields <- c("ts", "cash", "positions_value", "realized_pnl", "cost_basis")
  c(unlist(lapply(steps, function(s) {
      want <- if (s$stop) 0L else 1L
      if (!identical(s$n_eq, want)) sprintf("P1 of pulse %d (fold %d) writes %d equity rows", s$i, s$entry, s$n_eq)
    })),
    unlist(lapply(unique(vapply(steps, `[[`, 0L, "entry")), function(e) {
      valued <- Filter(function(s) s$entry == e && !s$stop, steps)
      rows <- lapply(stats::setNames(nm = fields), function(f) {
        vapply(valued, function(s) {
          if (s$n_eq_after >= 1L) s$eq[[f]][[s$n_eq_after]] else NA_real_
        }, 0)
      })
      record <- if (length(got$rec$results) >= e) got$rec$results[[e]]$equity_facts
      if (is.null(record) || !identical(record$n, length(valued)) || !identical(record[fields], rows)) {
        sprintf("fold %d's equity record does not hold exactly its valued rows", e)
      }
    })))
}

# [WS4a V-diagnostics V-equity V-stop U-3168] retired at Cut 28 (LDG-3286
# R169): the staging buffer and its capacity refusal retired under LR-28
# (dev/lean_core/parity/staging_reach_probe.R: no public input reached it);
# the staging, equity and stop group assertions are debug-only under LR-17
# (the envelope checks its equity record in debug), and the capture used
# deleted functions.

# D2 (static): no list-segment staging in the fold's pulse loop, its marks
# and corporate-action records, the terminal writer and the handler and
# memory sink: no list append (`x[[length(x) + 1L]] <-`), no `c(x,
# list(...))` growth, no staging slot reset to a list. The bounded writer and
# the memory sink's filtered retained chunks are accepted. Cut 28 (LDG-3286
# R170, R233): the functions of R/fold-loop.R, R/fold-marks.R and
# R/fold-facts.R replace the old stages, envelope and staging functions; the
# kept columnar writer, handler and memory sink stay examined on their
# switched bodies.
ws4a_d2_examined <- c("ledgr_availability_marked_gross", "ledgr_pulse_context_helpers", "ledgr_fold_envelope_plain",
  "ledgr_fold_envelope", paste0("ledgr_marks_", c("run_state", "add_rows", "stop", "needed", "state", "pulse", "group",
    "valuation_stop", "frozen", "decision_fields", "skip_rows", "clean", "part_counts", "part_seq", "risk_stop",
    "stale_rows")),
  paste0("ledgr_facts_", c("run_state", "accept", "capacity", "fills_accepted", "post", "debug_settled", "context",
    "rpos", "moved", "moves", "positions_at", "align", "dispose", "debug_posted", "rows", "emit", "emit_ca")),
  "ledgr_columnar_diagnostic_writer", "ledgr_output_handler", "ledgr_output_sink_memory")
# The accepted list growth (Cut 28 amendment_ws49 (6), LDG-3286 rows R170 and
# R233): loop_expand's per-range parts list, one entry per record kind at the
# terminal transfer, and ledgr_marks_frozen's groups, at most two per pulse.
ws4a_d2_allowed <- c(
  "parts[[length(parts) + 1L]] <<- c(list(seq = seq, pulse = pulse), fields)",
  "groups[[length(groups) + 1L]] <- ledgr_marks_group(exited, \"valuation\", \"exited\", \"valuation_freeze_exited\", quantity = q, price = as.numeric(v$mark[exited]), mark_source = src, mark_age = as.integer(v$age[exited]), position_before = q, position_after = q)"
)
# A `list(...)` call with an unnamed element: a list of segments or rows,
# not a record of named fields.
ws4a_unnamed_list <- function(e) {
  any(vapply(Filter(function(x) ws4a_head(x) == "list", ws4a_calls(e)), function(x) {
    length(x) > 1L && (is.null(names(x)) || any(!nzchar(names(x)[-1L])))
  }, NA))
}
ws4a_d2_hits <- function(fns) {
  unlist(lapply(names(fns), function(nm) {
    h <- vapply(Filter(function(a) {
      lhs <- a[[2L]]
      rhs <- a[[3L]]
      (is.call(lhs) && ws4a_head(lhs) == "[[" && length(lhs) >= 3L && "length" %in% all.names(lhs[[3L]])) ||
        (is.call(rhs) && ws4a_head(rhs) %in% c("c", "append") && ws4a_unnamed_list(rhs)) ||
        (grepl("pending_segments", ws4a_txt(lhs), fixed = TRUE) && is.call(rhs) && ws4a_head(rhs) == "list")
    }, ws4a_assigns(fns[[nm]])), ws4a_txt, "")
    h <- setdiff(h, ws4a_d2_allowed)
    if (length(h)) paste0(nm, ": ", substr(h, 1L, 80L))
  }))
}

testthat::test_that("[WS4a D2] the pulse staging is typed, drained whole and never retained across pulses", {
  fns <- ws4a_sources()
  testthat::expect_true(all(ws4a_d2_examined %in% names(fns)))
  testthat::expect_length(ws4a_d2_hits(fns[ws4a_d2_examined]), 0L)
  # The retired list-of-segments block builder is gone.
  testthat::expect_false("ledgr_availability_diagnostic_block" %in% names(fns))
  hit <- function(nm, stmt) length(ws4a_d2_hits(ws4a_inject_into(fns, nm, stmt))) > 0L
  testthat::expect_true(hit("ledgr_fold_envelope_plain",
    "fold_state$pending_segments[[length(fold_state$pending_segments) + 1L]] <- segment"))
  testthat::expect_true(hit("ledgr_fold_envelope_plain", "segments[[length(segments) + 1L]] <<- segment"))
  testthat::expect_true(hit("ledgr_fold_envelope_plain", "fold_state$pending_segments <- list()"))
  testthat::expect_true(hit("ledgr_marks_add_rows", "pending <- c(pending, list(rows))"))
  # The kept columnar writer on its switched body (LDG-3286 R233).
  testthat::expect_true(hit("ledgr_columnar_diagnostic_writer", "pending <- c(pending, list(rows))"))
  # Runtime, both producers, durable run and memory sweep: each committed
  # logical row is handed to the writer once.
  for (avail in c(TRUE, FALSE)) {
    got <- ws4a_3168_capture(avail, stop_at = if (avail) 3L else NA_integer_)
    testthat::expect_length(got$coverage, 2L)
    testthat::expect_gt(length(got$handed), 0L)
    testthat::expect_length(ws4a_d2_runtime(got), 0L)
  }
  # Controls: the terminal transfer handing an explicit piece twice, and
  # dropping the implicit blocks, each fail the runtime predicate.
  explicit <- quote(writer$append_block(lapply(ex$explicit, `[`, r)))
  implicit <- quote(writer$append_implicit(c(list(n = length(r)), lapply(imp[names(imp) != "n"], `[`, r))))
  controls <- list(
    list(id = "twice", where = "loop_publish", old = explicit, new = list(explicit, explicit)),
    list(id = "dropped", where = "loop_publish", old = implicit, new = quote(NULL)))
  for (control in controls) {
    got <- ws4a_3168_capture(TRUE, paths = "run", stop_at = 3L, replace = list(control))
    testthat::expect_gt(length(ws4a_d2_runtime(got)), 0L)
  }
})

# D10 (static): one equity writer, P1's write of the fold-owned record; no
# accumulator, sink equity method or sink-held equity buffer. Cut 28
# (LDG-3286 R171): the fold's record is the envelope's `eq`, allocated by E
# (the envelope's own statements) and written by P1 (p1_value: `n_eq` and
# `eq$<field>[[n_eq]]`); the examined scopes are the envelope's closures, its
# own statements, the handler and the sinks.
ws4a_d10_sources <- function(src) {
  envelope <- src$ledgr_fold_envelope_plain
  closures <- grep("^ledgr_fold_envelope_plain/", names(src), value = TRUE)
  own <- envelope
  own[[3L]] <- as.call(Filter(function(s) {
    !(is.call(s) && identical(s[[1L]], as.name("<-")) && is.symbol(s[[2L]]) && is.call(s[[3L]]) &&
      identical(s[[3L]][[1L]], as.name("function")))
  }, as.list(envelope[[3L]])))
  c(src[closures], list("ledgr_fold_envelope_plain/<envelope>" = own),
    src[c("ledgr_output_handler", "ledgr_output_sink_memory", "ledgr_output_sink_duckdb")])
}
ws4a_d10_hits <- function(fns, all = NULL) {
  targets <- lapply(fns, function(e) vapply(ws4a_assigns(e), function(a) ws4a_txt(a[[2L]]), ""))
  writes <- function(t) sum(startsWith(t, "eq$") | t %in% c("eq", "n_eq"))
  writers <- unlist(Map(function(nm, t) rep(nm, writes(t)), names(fns), targets))
  p1 <- "ledgr_fold_envelope_plain/p1_value"
  # E allocates the record and initializes the count, once each.
  e <- "ledgr_fold_envelope_plain/<envelope>"
  c(if (!all(writers %in% c(p1, e)) || !identical(sum(writers == e), 2L) || !any(writers == p1)) {
      paste("equity writers:", paste(writers, collapse = ", "))
    },
    unlist(lapply(names(fns), function(nm) {
      # The equity-named storage check reads the handler and the sinks; E's
      # own `equity` is the record it returns, built from `eq`.
      sink <- nm %in% c("ledgr_output_handler", "ledgr_output_sink_memory", "ledgr_output_sink_duckdb")
      h <- c(intersect(all.names(fns[[nm]]), c("equity_fact_accumulator", "record_equity_fact")),
        if (sink) grep("^equity(\\$| *$)", targets[[nm]], value = TRUE))
      if (length(h)) paste0(nm, ": ", h)
    })),
    ws4a_d10_storage_hits(fns, all))
}
# The operation, whatever the names (WS13 close review F4). Storage: every
# column allocation (a typed vector, list vector or environment, outside a
# vapply template) and every self-growth (`x <- c(x, ...)`) that the sinks or
# the handler hold is one of the census below; extra storage, such as a
# sink-held equity record, fails under any name. Ownership: across the whole
# package only the routed terminal recovery (WS7) allocates an equity record
# through ledgr_fold_equity_record (the fold allocates its own, `eq`).
ws4a_d10_storage <- c(
  ledgr_output_handler = "state", ledgr_output_handler = "cols",
  ledgr_output_handler = "cols$qty", ledgr_output_handler = "pending_fills[[name]]",
  ledgr_output_sink_memory = "diagnostic_parts",
  ledgr_output_sink_memory = "pending_legs[[name]]",
  ledgr_output_sink_duckdb = "state", ledgr_output_sink_duckdb = "state$state_ts",
  ledgr_output_sink_duckdb = "state$state_json",
  ledgr_output_sink_duckdb = "grown_ts", ledgr_output_sink_duckdb = "grown_json"
)
ws4a_d10_storage_targets <- function(e) {
  strip <- function(x) {
    if (!is.call(x)) return(x)
    h <- ws4a_head(x)
    if (h == "function") return(NULL)
    if (h == "vapply") x <- x[seq_len(min(length(x), 3L))]
    as.call(lapply(as.list(x), strip))
  }
  alloc <- c("numeric", "double", "integer", "character", "logical", "vector", "new.env", "matrix", "array")
  held <- Filter(function(a) {
    rhs <- a[[3L]]
    if (is.call(rhs) && ws4a_head(rhs) == "function") return(FALSE)
    grow <- is.call(rhs) && ws4a_head(rhs) %in% c("c", "append") && length(rhs) > 1L &&
      identical(ws4a_txt(rhs[[2L]]), ws4a_txt(a[[2L]]))
    grow || length(intersect(ws4a_heads(strip(rhs)), alloc)) > 0L
  }, ws4a_assigns(e))
  unique(vapply(held, function(a) ws4a_txt(a[[2L]]), ""))
}
ws4a_d10_storage_hits <- function(fns, all = NULL) {
  if (is.null(all)) all <- ws4a_sources()
  sinks <- intersect(names(fns), unique(names(ws4a_d10_storage)))
  extra <- unlist(lapply(sinks, function(nm) {
    h <- setdiff(ws4a_d10_storage_targets(fns[[nm]]), ws4a_d10_storage[names(ws4a_d10_storage) == nm])
    if (length(h)) paste0(nm, ": holds ", h)
  }))
  all[names(fns)] <- fns
  callers <- function(f) names(Filter(function(e) f %in% ws4a_heads(e), all))
  c(extra,
    if (!all(callers("ledgr_fold_equity_record") %in% "ledgr_run_terminal_recovery_equity")) {
      paste("equity record owners:", paste(callers("ledgr_fold_equity_record"), collapse = ", "))
    })
}

testthat::test_that("[WS4a D10] P1 writes one fold-owned equity row per valued pulse on both producers", {
  src <- ws4a_sources()
  fns <- ws4a_d10_sources(src)
  testthat::expect_true(all(paste0("ledgr_fold_envelope_plain/", ws4a_3168_stages) %in% names(fns)))
  testthat::expect_length(ws4a_d10_hits(fns, all = src), 0L)
  inject <- function(nm, stmt) {
    candidate <- fns
    candidate[[nm]] <- ws4a_inject(candidate[[nm]], stmt)
    length(ws4a_d10_hits(candidate, all = src)) > 0L
  }
  p <- function(stage) paste0("ledgr_fold_envelope_plain/", stage)
  testthat::expect_true(inject(p("p1_value"), "services$equity_fact_accumulator$append(x)"))
  testthat::expect_true(inject("ledgr_output_sink_memory", "equity <- new.env(parent = emptyenv())"))
  testthat::expect_true(inject(p("p5_commit"), "eq$cash[[n_eq]] <<- cash"))
  # WS13 close review F4: extra equity storage and writer ownership fail
  # whatever their names; a sink-held record (the review's exact control),
  # renamed, grown by c(), or a second writer or record owner elsewhere.
  testthat::expect_true(inject("ledgr_output_sink_memory",
    "sink$equity <- list(n = 0L, ts = numeric(1024L), cash = numeric(1024L))"))
  testthat::expect_true(inject("ledgr_output_sink_memory", "sink$vals <- list(n = 0L, a = numeric(1024L))"))
  testthat::expect_true(inject("ledgr_output_handler", "kept <<- c(kept, fold_cash)"))
  testthat::expect_true(inject("ledgr_output_sink_duckdb", "series <- new.env(parent = emptyenv())"))
  testthat::expect_true(inject(p("loop_publish"), "n_eq <<- n_eq + 1L"))
  other <- function(nm, stmt) {
    src[[nm]] <- ws4a_inject(src[[nm]], stmt)
    length(ws4a_d10_hits(fns, all = src)) > 0L
  }
  testthat::expect_true(other("ledgr_sweep_candidate_execution", "rec <- ledgr_fold_equity_record(10L)"))
  # Passing controls: a local temporary that is not held, a vapply template,
  # and the census's own event column.
  testthat::expect_false(inject("ledgr_output_handler", "x <- vapply(meta, length, integer(1))"))
  testthat::expect_false(inject("ledgr_output_handler", "cols$qty <- numeric(capacity)"))
  testthat::expect_false(inject("ledgr_output_sink_memory", "rows <- nrow(block)"))
  # Runtime: availability (with a P3 stop) and dense, durable run and sweep;
  # the valuation-stop run of the v0.2.0.1 witness gives the P1 stop
  # population.
  steps <- list()
  for (avail in c(TRUE, FALSE)) {
    got <- ws4a_3168_capture(avail, stop_at = if (avail) 3L else NA_integer_)
    testthat::expect_length(ws4a_d10_runtime(got), 0L)
    steps <- c(steps, Filter(function(s) s$scope == "p1_value", ws4a_3168_steps(got)))
  }
  v201 <- ws4a_3168_capture(TRUE, fixture = ws4a_v201_run)
  testthat::expect_length(ws4a_d10_runtime(v201), 0L)
  steps <- c(steps, Filter(function(s) s$scope == "p1_value", ws4a_3168_steps(v201)))
  testthat::expect_true(any(vapply(steps, `[[`, NA, "stop")) && any(!vapply(steps, `[[`, NA, "stop")))
  # Controls: a duplicate and a missing equity row in P1 fail the runtime
  # predicate.
  equity_block <- list(quote(n_eq <<- n_eq + 1L), quote(eq$ts[[n_eq]] <<- ts_num[[i]]), quote(eq$cash[[n_eq]] <<- cash),
    quote(eq$positions_value[[n_eq]] <<- pv), quote(eq$realized_pnl[[n_eq]] <<- book$realized_pnl),
    quote(eq$cost_basis[[n_eq]] <<- book$total_cost_basis))
  controls <- list(
    list(id = "twice", where = "p1_value", old = quote(n_eq <<- n_eq + 1L), new = quote(n_eq <<- n_eq + 2L)),
    list(id = "never", where = "p1_value", old = equity_block, new = quote(NULL)))
  for (control in controls) {
    got <- ws4a_3168_capture(FALSE, paths = "sweep", replace = list(control))
    testthat::expect_gt(length(ws4a_d10_runtime(got)), 0L)
  }
})

testthat::test_that("[WS4a F4.49 O3.78] E applies each stop result once; its rows and count are installed once", {
  # Cut 28 (LDG-3286 R172): an application is a stage exit with a stop (P1,
  # P2, P3), counted is that exit's change of `processed`, stopped rows are
  # the rows of outcome "stopped" handed to the terminal writer. The old
  # caller scan ('only the envelope calls ledgr_fold_apply_stop') retired
  # with that function; the stage ownership and write-set check rebuilt in
  # tools/check-fold-phase-contract.R (LTB-0279; rows R044/R196) owns where
  # `processed` and the stop fields are written.
  counter <- function(got) {
    stops <- Filter(function(s) s$stop, ws4a_3168_steps(got))
    c(applications = length(stops),
      stopped_rows = sum(vapply(got$handed, function(h) sum(h$outcome %in% "stopped"), 0L)),
      counted = sum(vapply(stops, `[[`, 0L, "processed")))
  }
  got <- ws4a_3168_capture(TRUE, stop_at = 3L)
  testthat::expect_identical(got$run, "returned")
  testthat::expect_identical(got$sweep$status[[1L]], "INCOMPLETE")
  testthat::expect_identical(counter(got), c(applications = 2L, stopped_rows = 2L, counted = 2L))
  # The P3 stops count their pulse; a P1 valuation stop does not.
  testthat::expect_true(all(vapply(Filter(function(s) s$stop, ws4a_3168_steps(got)), `[[`, "", "scope") == "p3_plan"))
  v201 <- Filter(function(s) s$stop, ws4a_3168_steps(ws4a_3168_capture(TRUE, fixture = ws4a_v201_run)))
  testthat::expect_identical(vapply(v201, `[[`, "", "scope"), "p1_value")
  testthat::expect_identical(vapply(v201, `[[`, 0L, "processed"), 0L)
  # Control: the P3 stop counted twice.
  twice <- list(id = "twice", where = "p3_plan", old = quote(processed <<- processed + 1L),
    new = quote(processed <<- processed + 2L))
  bad <- ws4a_3168_capture(TRUE, stop_at = 3L, replace = list(twice))
  testthat::expect_identical(counter(bad), c(applications = 2L, stopped_rows = 2L, counted = 4L))
  # Control: the stopped rows handed twice at the terminal writer.
  dup <- ws4a_3168_capture(TRUE, stop_at = 3L, dup_stopped = TRUE)
  testthat::expect_identical(counter(dup), c(applications = 2L, stopped_rows = 4L, counted = 2L))
  # A full run applies none.
  testthat::expect_length(Filter(function(s) s$stop, ws4a_3168_steps(ws4a_3168_capture(FALSE, paths = "sweep"))), 0L)
})
# Close re-review 1, N1: the P3 expected-cash domain is finite, NA or +Inf.
testthat::test_that("[WS4a expected cash domain] only finite, NA and positive infinity pass", {
  p <- ws4a_3166_plan()
  for (v in list(NA_real_, Inf, -1, 0, 1, NaN, -Inf)) {
    p$expected_final_cash <- v
    testthat::expect_identical(ws4a_refuses_plan(p), is.nan(v) || identical(v, -Inf))
  }
})
