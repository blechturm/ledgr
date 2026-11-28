# Lean P3, the order planner (chosen by the per-stage profile).
#
# lean_stage_plan() replaces the package's ledgr_fold_stage_plan() inside an
# otherwise pinned run, through lean_plan_install(), which only harnesses
# call. It reads and writes the pin's fold state and stage groups unchanged: the plan (`batch`) it returns
# is the pin's, field for field, and it stages the same diagnostic rows and
# implicit blocks in the same order.
#
# What changes (profile: dev/bench/v0_2_3_ws16_stage_profile/):
#   - internal hand-offs are checked only in debug (AGENTS.md, interface
#     Section 13): the execution view, plan, fill and rejection carriers, the
#     staged diagnostic rows and the event-kind gates, whose inputs are this
#     stage's own output (kinds are {} or FILL);
#   - empty reason segments are built directly;
#   - fill and rejection diagnostic segments are built only when a row of
#     them is staged; logical positions advance as before;
#   - the reconciliation compares exactly first and calls all.equal() only
#     when the sums differ.
# Kept in production: the cost resolver's shape refusal, the target-delta,
# epoch and short-exposure refusals, the execution-view dictionary refusal,
# the affordability scan and the reconciliation stop.

ledgr_plan_empty_segments <- function(n) list(offset = integer(n), count = integer(n), code = integer())

ledgr_plan_segments <- function(n, row, code) {
  if (length(row) == 0L) return(ledgr_plan_empty_segments(n))
  ledgr_carrier_segments(n, row, code)
}

ledgr_plan_segment_rows <- function(segment, idx) {
  if (length(segment$code) == 0L) return(ledgr_plan_empty_segments(length(idx)))
  ledgr_carrier_segment_rows(segment$offset, segment$count, segment$code, idx)
}

# The provider's execution view of the candidates as the typed view
# (the package's ledgr_carrier_execution_view()).
lean_plan_execution_view <- function(provider, exec_ts, ids) {
  view <- provider$execution_view(.POSIXct(exec_ts, tz = "UTC"), ids)
  if (.ledgr_debug && !(identical(names(view$member), ids) && identical(names(view$restricted), ids) &&
                       identical(names(view$reasons), ids))) {
    rlang::abort("The execution view must be keyed by the candidate IDs in order.", class = "ledgr_internal_error")
  }
  n <- length(ids)
  restricted <- unname(view$restricted)
  segment <- if (anyNA(restricted) || any(restricted)) {
    tokens <- strsplit(unname(view$reasons)[restricted], "|", fixed = TRUE)
    code <- match(unlist(tokens, use.names = FALSE), .ledgr_plan_reason_levels)
    if (anyNA(code)) {
      rlang::abort(
        "An execution-view reason is outside the pulse-plan dictionary.",
        class = c("ledgr_invalid_pulse_plan", "ledgr_invalid_fold_execution")
      )
    }
    ledgr_carrier_segments(n, rep.int(which(restricted), lengths(tokens)), code)
  } else {
    ledgr_plan_empty_segments(n)
  }
  x <- list(member = unname(view$member), restricted = restricted,
            reason_offset = segment$offset, reason_count = segment$count, reason_code = segment$code)
  if (.ledgr_debug) ledgr_carrier_new(x, "execution_view", NA_integer_) else x
}

# The fill and rejection groups (the package's ledgr_plan_groups()).
ledgr_plan_groups <- function(k, pos, side, qty, price, fee, exec_ts, before, segment,
                             fills, effects, rejected, emit, resolved_price) {
  info <- ledgr_plan_segment_rows(segment, fills)
  reasons <- ledgr_plan_segment_rows(segment, rejected)
  list(
    fill = list(
      k = k[fills], pos = pos[fills], side = side[fills],
      qty = qty[fills], price = price[fills], fee = fee[fills],
      cash_delta = effects$cash_delta, position_delta = effects$position_delta,
      exec_ts = rep(exec_ts, length(fills)),
      position_before = before[fills],
      planned_position_after = before[fills] + effects$position_delta,
      info_offset = info$offset, info_count = info$count, info_code = info$code
    ),
    rejection = list(
      k = k[rejected], pos = pos[rejected], emit = emit,
      primary = reasons$code[reasons$offset + 1L],
      reason_offset = reasons$offset, reason_count = reasons$count, reason_code = reasons$code,
      resolved_price = resolved_price,
      exec_ts = rep(exec_ts, length(rejected)),
      position = before[rejected]
    )
  )
}

# The affordability scan (the package's ledgr_plan_affordability()), a
# justified sequential loop. The package orders generators first, then
# stable ID; candidates are distinct instruments, so the stable IDs have no
# ties: generators, then the rest, each in the run's radix ID order (id_perm,
# walked by the candidates' axis positions) is the package's permutation.
# Zero or one candidate needs no order. A missing generator flag (an
# undefined cash effect) keeps the package's formula, which leaves that row
# out of the scan.
ledgr_plan_affordability <- function(cash_delta, blocked, generator, stable_id, cash, id_perm, axis_pos,
                                    tolerance = ledgr_availability_cash_tolerance) {
  n <- length(cash_delta)
  priority <- if (anyNA(generator)) {
    p <- c(which(generator), which(!generator))
    p[order(!generator[p], enc2utf8(stable_id[p]), method = "radix")]
  } else if (n <= 1L) {
    seq_len(n)
  } else {
    # Generators first, then the rest, each in the radix order of
    # the run's IDs (distinct IDs, so no ties): the run-long permutation
    # walked by the candidates' axis positions, without a sort per pulse.
    o <- match(id_perm, axis_pos, 0L)   # each ID-ordered axis position's candidate, or 0
    o <- o[o > 0L]
    c(o[generator[o]], o[!generator[o]])
  }
  accepted <- logical(n)
  insufficient <- logical(n)
  virtual_cash <- as.numeric(cash)
  for (idx in priority) {
    next_cash <- virtual_cash + cash_delta[[idx]]
    affordable <- cash_delta[[idx]] >= 0 || next_cash >= -tolerance
    if (!blocked[[idx]] && affordable) {
      accepted[[idx]] <- TRUE
      virtual_cash <- next_cash
    } else if (!affordable) {
      insufficient[[idx]] <- TRUE
    }
  }
  list(accepted = accepted, insufficient = insufficient, final_cash = virtual_cash)
}

# The run-axis positions in the radix order of the stable IDs (UTF-8 bytes),
# computed once per instrument axis.
ledgr_plan_rank_cache <- new.env(parent = emptyenv())
ledgr_plan_id_perm <- function(ids) {
  if (!identical(ledgr_plan_rank_cache$ids, ids)) {
    ledgr_plan_rank_cache$ids <- ids
    ledgr_plan_rank_cache$perm <- order(enc2utf8(ids), method = "radix")
  }
  ledgr_plan_rank_cache$perm
}

# The availability planner (the package's
# ledgr_fold_build_availability_pulse_plan()), same order of checks and rows.
# The plan from its groups (one function, not a closure built on
# every ledgr_plan_pulse() call); with debug on the pin checks its carrier.
ledgr_plan_result <- function(groups, kinds, final_cash, context_pos, actionable_k, n_ids) {
  x <- list(expected_final_cash = as.numeric(final_cash), economic_event_kinds = kinds, fill = groups$fill, rejection = groups$rejection)
  if (.ledgr_debug) ledgr_carrier_plan(x, context_pos, actionable_k, n_ids) else x
}

ledgr_plan_pulse <- function(context_pos, target_qty, position, actionable_k, member, exec_ts, next_open,
                            execution_view, epoch_valid, cost_resolver, cash, instrument_ids) {
  k <- actionable_k
  n <- length(k)
  pos <- context_pos[k]
  before <- position[k]
  delta <- target_qty[k] - before
  side <- ledgr_plan_side(delta)
  qty <- abs(delta)
  none <- integer()
  if (is.na(exec_ts)) {
    segment <- ledgr_carrier_segments(n, seq_len(n), rep(1L, n))
    groups <- ledgr_plan_groups(k, pos, side, qty, rep(NA_real_, n), rep(NA_real_, n), exec_ts, before, segment,
      none, list(cash_delta = numeric(), position_delta = numeric()), seq_len(n), rep(1L, n), rep(NA_real_, n))
    return(ledgr_plan_result(groups, none, cash, context_pos, actionable_k, length(instrument_ids)))
  }

  view_member <- if (n > 0L) execution_view$member else logical()
  informational <- which(member[k] != view_member)
  open <- next_open[pos]
  bad_open <- !is.finite(open) | open <= 0
  bad_delta <- !is.finite(delta)
  passed <- which(!bad_open & !bad_delta & epoch_valid)
  resolved <- cost_resolver(side[passed], qty[passed], open[passed])
  price <- rep(NA_real_, n)
  fee <- rep(NA_real_, n)
  price[passed] <- resolved$price
  fee[passed] <- resolved$fee
  bad_price <- !bad_open & !(is.finite(price) & price > 0)
  candidates <- passed[!bad_price[passed]]

  effects <- ledgr_fill_publication_deltas(side[candidates], qty[candidates], price[candidates], fee[candidates])
  resulting <- rep(NA_real_, n)
  resulting[candidates] <- before[candidates] + effects$position_delta
  short <- logical(n)
  floor_qty <- before[candidates]
  floor_qty[floor_qty > 0] <- 0
  short[candidates] <- resulting[candidates] < floor_qty
  if (any(bad_delta) || (!epoch_valid && n > 0L) || any(short)) {
    ledgr_plan_refuse_first(
      list(!bad_open & bad_delta, !bad_open & !epoch_valid, short),
      list(
        function(i) ledgr_plan_refuse_delta(),
        function(i) ledgr_plan_refuse_epoch(exec_ts),
        function(i) {
          id <- instrument_ids[[pos[[i]]]]
          ledgr_availability_validate_short_exposure(stats::setNames(resulting[[i]], id), stats::setNames(before[[i]], id))
        }
      )
    )
  }
  early <- which(bad_open | bad_price)

  view_count <- if (n > 0L) execution_view$reason_count else integer()
  blocked <- view_count[candidates] > 0L
  generator <- side[candidates] == -1L & before[candidates] > 0 & delta[candidates] < 0 &
    effects$cash_delta >= 0 & !blocked
  scan <- ledgr_plan_affordability(effects$cash_delta, blocked, generator,
    instrument_ids[pos[candidates]], cash, ledgr_plan_id_perm(instrument_ids), pos[candidates])
  fills <- candidates[scan$accepted]
  late <- candidates[!scan$accepted]

  view_code <- if (n > 0L) execution_view$reason_code else integer()
  short_cash <- candidates[scan$insufficient]
  segment <- ledgr_plan_segments(n,
    c(rep.int(seq_len(n), view_count), early, short_cash, informational),
    c(view_code, rep(2L, length(early)), rep(3L, length(short_cash)), rep(4L, length(informational))))
  groups <- ledgr_plan_groups(k, pos, side, qty, price, fee, exec_ts, before, segment,
    fills, list(cash_delta = effects$cash_delta[scan$accepted], position_delta = effects$position_delta[scan$accepted]),
    c(early, late), rep(c(1L, 2L), c(length(early), length(late))),
    c(rep(NA_real_, length(early)), price[late]))
  ledgr_plan_result(groups, if (length(fills) > 0L) 1L else none, scan$final_cash, context_pos, actionable_k, length(instrument_ids))
}





# P3's event-kind gate (before any mutation): a plan with fills declares
# FILL; canonical R accounting executes only `canonical_event_kinds`.
ledgr_fold_plan_event_kinds <- function(plan, canonical_event_kinds = NULL) {
  kinds <- unique(plan$economic_event_kinds)
  if (length(plan$fill$k) > 0L && !1L %in% kinds) {
    rlang::abort(
      "A pulse plan containing fills must declare the FILL economic-event kind.",
      class = c("ledgr_invalid_pulse_plan", "ledgr_invalid_fold_execution")
    )
  }
  if (!is.null(canonical_event_kinds)) {
    unsupported <- setdiff(kinds, canonical_event_kinds)
    if (length(unsupported) > 0L) {
      rlang::abort(
        paste0(
          "Canonical R accounting cannot execute pulse-plan economic event ",
          "kind(s): ", paste(ledgr_plan_kind_text(unsupported), collapse = ", "), "."
        ),
        class = c("ledgr_invalid_pulse_plan", "ledgr_invalid_fold_execution")
      )
    }
  }
  ledgr_plan_kind_text(kinds)
}

# The economic event kinds as their tokens; a code outside the dictionary
# shows as its number.
ledgr_plan_kind_text <- function(kinds) {
  out <- as.character(kinds)
  known <- kinds %in% seq_along(.ledgr_plan_kind_levels)
  out[known] <- .ledgr_plan_kind_levels[kinds[known]]
  out
}
