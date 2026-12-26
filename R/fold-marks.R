# Section 19.11: marks on a run whose prepared planes hold a missing bar or
# a non-finite close, schedules and the mark records.
# The fold (fold-loop.R) holds this run state as one environment,
# `marks_state` (ledgr_marks_run_state); the other helpers are pure. The mark
# rule itself lives in ledgr_availability_valuation_state(), the provider's
# decision view, ledgr_availability_restrict_frozen() and
# ledgr_carrier_provider_view(); nothing here copies it.

# The marks run state. One environment, so it adds one binding to the
# loop's frame: R searches that frame's bindings one by one for every name a
# pulse stage looks up, and twelve more cost about 12 us per pulse
# (measured). Fields: the valuation state on a marked run (NULL
# otherwise), the schedule's decision flags (NULL: every pulse is decided),
# the frozen set, the stop's affected exposure, and the mark rows, typed
# and preallocated: valuation, risk and stop rows, pulse-ordered and within
# a pulse in logical order (part 1 opens the pulse: valuation, scheduled-skip
# and evidence rows; part 2 follows the decision cells: stale-mark risk rows;
# part 3 closes it: stop rows).
ledgr_marks_run_state <- function(bars, ids, substrate, provider, history_reader, due, frozen = character(),
                                 marked = FALSE) {
  marks_state <- new.env(parent = emptyenv())
  # A carried opening's frozen holdings start the frozen set, so freeze
  # entry is not recorded twice; such a
  # run takes the marked path, since only the valuation state can exit or
  # keep a frozen holding. So does a run with a corporate-action plan: its
  # refusal stops at the valuation; and one that declares a fact family
  # other than sessions: its decision axis is the provider's per-pulse
  # context.
  marks_state$state <- if (ledgr_marks_needed(bars) || length(frozen) > 0L || marked) {
    ledgr_marks_state(bars, ids, substrate, provider, history_reader)
  }
  marks_state$due <- due
  marks_state$frozen <- frozen
  marks_state$affected <- list(value = NA_real_, contribution = numeric(), ts_utc = as.POSIXct(NA, tz = "UTC"), specified = FALSE)
  marks_state$xcap <- cap <- 64L
  marks_state$xr <- list(pulse = integer(cap), part = integer(cap), instrument_id = character(cap), stage = character(cap),
    outcome = character(cap), reason_code = character(cap), reasons = character(cap), target = numeric(cap),
    quantity = numeric(cap), price = numeric(cap), mark_source = character(cap), mark_age = integer(cap),
    target_before_risk = numeric(cap), target_after_risk = numeric(cap), position_before = numeric(cap),
    position_after = numeric(cap), source_ts_utc = numeric(cap), mark_permissible = logical(cap),
    contribution = numeric(cap), risk_step = character(cap), event_seq = rep(NA_integer_, cap))
  marks_state$nx <- 0L
  marks_state
}

# Appends a group of rows of one part, written by index, the buffer doubled
# when full; a field the group does not carry takes the diagnostic default
# (.ledgr_diagnostic_defaults). The buffer is detached while written, so its columns change in
# place.
ledgr_marks_add_rows <- function(marks_state, i, part, g) {
  m <- length(g$instrument_id)
  rows <- marks_state$nx + seq_len(m)
  xr <- marks_state$xr
  marks_state$xr <- NULL
  if (marks_state$nx + m > marks_state$xcap) {
    while (marks_state$nx + m > marks_state$xcap) marks_state$xcap <- marks_state$xcap * 2L
    xr <- lapply(xr, function(v) {
      length(v) <- marks_state$xcap
      v
    })
  }
  xr$pulse[rows] <- i
  xr$part[rows] <- part
  for (f in names(xr)[-(1:2)]) xr[[f]][rows] <- rep_len(g[[f]] %||% .ledgr_diagnostic_defaults[[f]], m)
  marks_state$xr <- xr
  marks_state$nx <- marks_state$nx + m
}

# A marks stop: its rows close the pulse, and the completion row records
# its affected exposure.
ledgr_marks_stop <- function(marks_state, i, s) {
  ledgr_marks_add_rows(marks_state, i, 3L, s$rows)
  marks_state$affected <- s$affected
}

# TRUE when any prepared bar is unobserved or any prepared close is not
# finite. Such a run takes its marks from the valuation state; a run
# with complete planes keeps the constant fixed-basket packet, whose marks
# are the current closes.
ledgr_marks_needed <- function(bars) !all(bars$observed) || !all(is.finite(bars$close))

# The valuation state for the run, built once in E from the full prepared
# bars and session axis and the history reader's pulse columns.
ledgr_marks_state <- function(bars, ids, substrate, provider, history_reader) {
  ledgr_availability_valuation_state(bars, ids, substrate$axis, as.integer(provider$valuation_policy$max_sessions),
    ledgr_availability_exhausted_choice(provider$valuation_policy), pulse_columns = history_reader$pulse_columns)
}

# One pulse's marks: the provider's decision view on the run's positions,
# the valuation state advanced to the pulse with the held set, the frozen
# restriction and the carrier's provider view, in P1's order.
# Returns the view columns, the valuation, the named full positions, the
# restricted view (lifetime and terminal facts), the context ids `cids` (the
# decision axis: members, then held nonmembers, as the prepared provider
# orders them; no run-axis refusal) and the P2 input on that axis.
#
# `held_only` builds an eligible initial scheduled-skip view instead
# (held-valuation amendment, Sections 2.2 and 2.3): the same complete ordered
# axis and its run positions `context_pos`, and in place of the columns and
# the P2 input the held valuation record `held`, one entry per holding. The
# provider's view and the valuation then cover the held instruments only; the
# valuation state still advances over every prepared instrument.
# `count_lookups` is the valuation state's own switch.
ledgr_marks_pulse <- function(provider, vs, i, ts_posix, pos, ids, held_only = FALSE, count_lookups = TRUE) {
  full <- stats::setNames(pos, ids)
  if (held_only) {
    view <- provider$decision_view(ts_posix, full, held_only = TRUE)
    axis <- as.character(view$axis)
    valuation <- vs$advance(i, axis[view$held_k], held = rep(TRUE, length(view$held_k)),
                            count_lookups = count_lookups)
    record <- ledgr_carrier_held_valuation(view, valuation, ids, pos)
    return(list(held = record$record, context_pos = record$context_pos, valuation = valuation, full = full,
                view = view, cids = axis))
  }
  view <- provider$decision_view(ts_posix, full)
  axis <- as.character(view$axis)
  valuation <- vs$advance(i, axis, held = unname(view$held), count_lookups = count_lookups)
  view <- ledgr_availability_restrict_frozen(view, valuation)
  columns <- ledgr_carrier_provider_view(view, valuation)
  list(columns = columns, valuation = valuation, full = full, view = view, cids = axis,
       p2 = ledgr_carrier_p2_input(columns, axis))
}

# The readers below take a pulse's marks in either form: the decision packet
# columns of a full view, or the held valuation record.

# The run positions of the pulse's context, in context order.
ledgr_marks_context_pos <- function(m) if (is.null(m$held)) m$columns$context_pos else m$context_pos

# The held instruments in context order, with their priced and frozen flags.
ledgr_marks_held <- function(m) {
  if (is.null(m$held)) {
    h <- m$columns$held
    return(list(ids = m$cids[h], priced = m$columns$priced[h], frozen = m$columns$frozen[h]))
  }
  list(ids = m$cids[m$held$context_k], priced = m$held$priced, frozen = m$held$frozen)
}

# The marks scattered onto the run axis of length `n`, NA where the pulse
# carries none; the equity row sums the holdings there in run order.
ledgr_marks_run_marks <- function(m, n) {
  if (is.null(m$held)) return(replace(rep(NA_real_, n), m$columns$context_pos, m$columns$mark))
  replace(rep(NA_real_, n), m$held$pos, m$held$mark)
}

# The positions and marks a scheduled skip's reconciliation reduces, in
# context order: its targets equal its positions, so its three gross exposures
# are the holdings at their marks. A zero position contributes exactly 0
# (ledgr_availability_marked_gross()), so the record's holdings and the full
# context give the same sums.
ledgr_marks_gross_operands <- function(m, pos) {
  if (is.null(m$held)) return(list(position = pos[m$columns$context_pos], mark = m$columns$mark))
  list(position = pos[m$held$pos], mark = m$held$mark)
}

# Debug only (held-valuation amendment, Section 2.5): an eligible initial
# scheduled-skip view built in both forms from the same pulse and positions,
# before any consumer effect, and compared in what its readers are handed.
# The canonical form is the full view. Returns the held form, the production
# representation; a difference raises ledgr_internal_error. A refusal is an
# outcome too: both builders must refuse alike, and the held builder's
# condition is then signalled unchanged.
#
# Building both is safe: the valuation state advances to a pulse once (a
# second advance to the same pulse reads and writes no history), and only the
# held build, the production one, counts its index lookups, so the state's
# statistics are those of a production run. The provider's cursors answer by
# cutoff whatever was read before, and neither builder draws random numbers,
# writes a diagnostic or posts.
ledgr_marks_pulse_differential <- function(provider, vs, i, ts_posix, pos, ids, frozen, policy, refused = NULL) {
  build <- function(held_only) {
    tryCatch(list(value = ledgr_marks_pulse(provider, vs, i, ts_posix, pos, ids, held_only = held_only,
                                            count_lookups = held_only)),
             error = function(e) list(error = e))
  }
  fail <- function(what) {
    rlang::abort(sprintf("The held valuation record and the full view differ at pulse %d: %s.", i, what),
                 class = "ledgr_internal_error")
  }
  held <- build(TRUE)
  full <- build(FALSE)
  if (!is.null(held$error) || !is.null(full$error)) {
    if (is.null(held$error) || is.null(full$error)) fail("one builder refused")
    if (!identical(ledgr_marks_condition(held$error), ledgr_marks_condition(full$error))) {
      fail("the builders refuse differently")
    }
    stop(held$error)
  }
  a <- ledgr_marks_skip_projection(held$value, pos, ids, frozen, policy, ts_posix, refused)
  b <- ledgr_marks_skip_projection(full$value, pos, ids, frozen, policy, ts_posix, refused)
  differs <- names(a)[!unlist(Map(identical, a, b), use.names = FALSE)]
  if (length(differs) > 0L) fail(paste(differs, collapse = ", "))
  held$value
}

# Debug only: a condition as the comparison reads it: its class vector, its
# message and every semantic field, and its parent conditions the same way.
# The call and the trace say where it was raised, not what it refuses.
ledgr_marks_condition <- function(e) {
  fields <- unclass(e)
  fields[c("call", "trace")] <- NULL
  if (inherits(fields$parent, "condition")) {
    fields$parent <- ledgr_marks_condition(fields$parent)
  }
  c(list(class = class(e)), fields)
}

# Debug only: what the readers of a scheduled skip are handed from marks `m`
# of either form. The ordered context, its run positions, the held mask and
# the record's fields; then, each computed by the production helper its
# reader calls: the equity reduction's operands in run order and its result;
# the lifetime facts and the valuation the disposition step reads by held ID,
# with the scheduled and the lifetime resolution and its mark metadata; the
# valuation stop, the stop evidence of every holding (any P1 stop on such a
# pulse names holdings) and the stop of a pending refusal, which names
# instruments by entitlement; the freeze transitions against the carried
# set; the skip row and its valuation evidence; P3's input (targets equal
# these positions, so it plans nothing); and the reconciliation's gross.
# P4 binds the next boundary from the run positions alone and writes no
# decision cell on a skip, and the carried strategy state follows the
# context; neither reads the marks. A helper's refusal is an outcome,
# compared as ledgr_marks_condition() reads it.
ledgr_marks_skip_projection <- function(m, pos, ids, frozen, policy, ts_posix, refused = NULL) {
  outcome <- function(expr) {
    tryCatch(list(value = expr),
      error = function(e) list(error = ledgr_marks_condition(e)))
  }
  context_pos <- ledgr_marks_context_pos(m)
  held <- ledgr_marks_held(m)
  if (is.null(m$held)) {
    k <- which(m$columns$held)
    record <- c(list(context_k = k, pos = context_pos[k]),
      lapply(m$columns[setdiff(names(.ledgr_carrier_fields$held_valuation), c("context_k", "pos"))], `[`, k))
    held_mask <- m$columns$held
    source_text <- m$p2$mark_source[k]
  } else {
    record <- m$held
    held_mask <- replace(logical(length(context_pos)), m$held$context_k, TRUE)
    source_text <- .ledgr_carrier_mark_source_levels[m$held$mark_source]
  }
  run_marks <- ledgr_marks_run_marks(m, length(ids))
  active <- pos != 0
  gross <- ledgr_marks_gross_operands(m, pos)
  v <- m$valuation
  list(
    context = m$cids, context_pos = context_pos, held_mask = held_mask, record = record,
    skip_source = source_text,
    equity = list(position = pos[active], mark = run_marks[active],
                  value = if (any(active)) sum(pos[active] * run_marks[active]) else 0),
    facts = lapply(m$view[c("lifetime", "terminal_event", "lifetime_fact_id")], `[`, held$ids),
    valuation = lapply(v[c("mark", "reference", "source_ts", "age", "source", "permissible", "frozen", "priced")],
                       `[`, held$ids),
    scheduled = outcome(ledgr_terminal_resolve_scheduled(policy, held$ids, v)),
    terminal = outcome({
      resolved <- ledgr_terminal_resolve(policy, held$ids, as.character(m$view$terminal_event[held$ids]), v)
      list(resolution = resolved, mark_meta = ledgr_terminal_mark_meta(resolved, v, ts_posix))
    }),
    stop = outcome(ledgr_marks_valuation_stop(m, ts_posix)),
    stop_evidence = outcome(ledgr_marks_valuation_stop(m, ts_posix, held$ids, "held", "held")),
    refusal = if (!is.null(refused)) {
      outcome(ledgr_marks_valuation_stop(m, ts_posix, refused$ids, refused$reason_code,
                                         rep_len(refused$reasons, length(refused$ids))))
    },
    freeze = outcome(ledgr_marks_frozen(m, frozen)),
    skip_rows = outcome(ledgr_marks_skip_rows(m, m$cids, pos[context_pos])),
    plan_position = pos[context_pos],
    reconciliation = ledgr_availability_marked_gross(gross$position, gross$mark)
  )
}

# A group of diagnostic rows (one per entry of `ids`), with the segment
# default: `reasons` is the reason code unless given.
ledgr_marks_group <- function(ids, stage, outcome, reason_code, ..., reasons = reason_code) {
  c(list(instrument_id = ids, stage = stage, outcome = outcome, reason_code = reason_code, reasons = reasons), list(...))
}

# A P1 stop: by default the valuation-horizon
# stop, the held instruments without a usable mark, NULL when every holding
# is priced; or a given stop, such as a corporate-action refusal. Its rows,
# reason and the affected exposure the completion row records.
ledgr_marks_valuation_stop <- function(m, ts_posix, ids = with(ledgr_marks_held(m), ids[!priced]),
                                      reason_code = "valuation_horizon_exhausted", reasons = reason_code) {
  if (length(ids) == 0L) return(NULL)
  v <- m$valuation
  affected <- ledgr_availability_affected_exposure(ids, m$full, v)
  q <- unname(m$full[ids])
  list(reason = reason_code, affected = c(affected, list(ts_utc = ts_posix, specified = TRUE)),
       rows = ledgr_marks_group(ids, "valuation", "stopped", reason_code, reasons = reasons, quantity = q,
         price = unname(v$reference[ids]), mark_source = unname(v$source[ids]), mark_age = unname(v$age[ids]),
         position_before = q, position_after = q,
         source_ts_utc = as.numeric(v$source_ts[ids]), mark_permissible = unname(v$permissible[ids] %in% TRUE),
         contribution = unname(affected$contribution[ids])))
}

# The frozen set's transitions at this pulse: newly frozen holdings in
# context order, then holdings that left the frozen set in the previous
# set's order. Returns the new set and the row groups.
ledgr_marks_frozen <- function(m, before) {
  held <- ledgr_marks_held(m)
  now <- held$ids[held$frozen]
  # setdiff() of an empty set is that set; most pulses have no frozen holding.
  entered <- if (length(now) > 0L) setdiff(now, before) else now
  exited <- if (length(before) > 0L) setdiff(before, now) else before
  v <- m$valuation
  groups <- list()
  if (length(entered) > 0L) {
    q <- unname(m$full[entered])
    groups[[1L]] <- ledgr_marks_group(entered, "valuation", "frozen", "valuation_frozen", quantity = q,
      price = unname(v$mark[entered]), mark_source = unname(v$source[entered]), mark_age = unname(v$age[entered]),
      position_before = q, position_after = q)
  }
  if (length(exited) > 0L) {
    q <- unname(m$full[exited])
    src <- as.character(v$source[exited])
    src[is.na(src)] <- ""
    groups[[length(groups) + 1L]] <- ledgr_marks_group(exited, "valuation", "exited", "valuation_freeze_exited",
      quantity = q, price = as.numeric(v$mark[exited]), mark_source = src, mark_age = as.integer(v$age[exited]),
      position_before = q, position_after = q)
  }
  list(set = now, groups = groups)
}

# The decision rows' per-cell fields on a marked pulse: the mark, its
# source and age, and the reason: a
# restriction's reasons, or sizing_unavailable for an instrument a sizing
# helper skipped.
ledgr_marks_decision_fields <- function(m, ids, skipped_ids) {
  rs <- m$p2$restriction
  reason <- ifelse(nzchar(rs$reason), rs$reason, "decision_recorded")
  reasons <- ifelse(nzchar(rs$reasons), rs$reasons, reason)
  skipped <- ids %in% skipped_ids
  if (any(skipped)) {
    reason[skipped] <- "sizing_unavailable"
    reasons[skipped] <- ifelse(nzchar(rs$reasons[skipped]), paste(rs$reasons[skipped], "sizing_unavailable", sep = "|"),
                               "sizing_unavailable")
  }
  list(mark = m$columns$mark, source = m$p2$mark_source, age = m$columns$mark_age, reason = reason, reasons = reasons)
}

# A scheduled-skip pulse's rows: the skip row, then evidence for each
# holding marked from a stale or frozen close (none on a run with complete
# planes).
ledgr_marks_skip_rows <- function(m, ids, pos) {
  groups <- list(ledgr_marks_group("", "decision", "skipped", "scheduled_skip"))
  if (is.null(m)) return(groups)
  if (!is.null(m$held)) {
    # The held valuation record: every entry is a holding, in context order.
    h <- m$held
    src <- .ledgr_carrier_mark_source_levels[h$mark_source]
    ev <- which(src %in% c("stale_close", "frozen_close"))
    if (length(ev) > 0L) {
      k <- h$context_k[ev]
      groups[[2L]] <- ledgr_marks_group(ids[k], "valuation", "marked", "", reasons = "", quantity = pos[k],
        price = h$mark[ev], mark_source = src[ev], mark_age = h$mark_age[ev], position_before = pos[k],
        position_after = pos[k])
    }
    return(groups)
  }
  src <- m$p2$mark_source
  ev <- which(pos != 0 & src %in% c("stale_close", "frozen_close"))
  if (length(ev) > 0L) {
    groups[[2L]] <- ledgr_marks_group(ids[ev], "valuation", "marked", "", reasons = "", quantity = pos[ev],
      price = m$columns$mark[ev], mark_source = src[ev], mark_age = m$columns$mark_age[ev], position_before = pos[ev],
      position_after = pos[ev])
  }
  groups
}

# LR-23 on marks: a decision cell is clean only on a current-close mark of
# age 0 with the plain decision reason and no risk row. With no marks (`d`
# NULL) the
# cell's close is the current close.
ledgr_marks_clean <- function(d, close, ids, risk_ids) {
  if (is.null(d)) return(is.finite(close))
  x <- d$source == "current_close" & !is.na(d$age) & d$age == 0L & is.finite(d$mark) &
    d$reason == "decision_recorded" & d$reasons == "decision_recorded" & !(ids %in% risk_ids)
  x[is.na(x)] <- FALSE
  x
}

# The decision fields of a cell on complete planes, apart from its mark.
ledgr_marks_current <- list(source = "current_close", age = 0L, reason = "decision_recorded", reasons = "decision_recorded")

# The mark rows of pulses 1..np by part (1 opens the pulse, 2 follows the
# decision cells, 3 closes it), and the pulses without decision cells: a
# scheduled skip and a P1 stop (any reason: the valuation horizon, a
# corporate-action refusal), each recognised by its row.
ledgr_marks_part_counts <- function(marks_state, np) {
  k <- seq_len(marks_state$nx)
  pulse <- marks_state$xr$pulse[k]
  part <- marks_state$xr$part[k]
  none <- marks_state$xr$reason_code[k] == "scheduled_skip" | (marks_state$xr$stage[k] == "valuation" & marks_state$xr$outcome[k] == "stopped")
  list(open = tabulate(pulse[part == 1L], np), risk = tabulate(pulse[part == 2L], np),
       stop = tabulate(pulse[part == 3L], np), no_decision = tabulate(pulse[none], np) > 0L)
}

# Logical sequence numbers of mark rows: rows of one (pulse, part) are
# contiguous and in order, each part starting at its pulse offset.
ledgr_marks_part_seq <- function(pulse, part, lay) {
  key <- pulse * 4L + part
  start <- ifelse(part == 1L, lay$base[pulse], ifelse(part == 2L, lay$risk0[pulse], lay$stop0[pulse]))
  start + seq_along(pulse) - match(key, key) + 1L
}

# The risk-mark gate: a new or larger long position on an instrument whose
# mark is not permissible stops the run. NULL when no target does so.
ledgr_marks_risk_stop <- function(m, ids, sq, pos, ts_posix) {
  st <- which(sq > pos & sq > 0 & !m$columns$permissible)
  if (length(st) == 0L) return(NULL)
  affected <- ledgr_availability_affected_exposure(ids[st], m$full, ledgr_carrier_p2_valuation(m$columns, ids))
  list(affected = c(affected, list(ts_utc = ts_posix, specified = TRUE)),
       rows = ledgr_marks_group(ids[st], "risk", "stopped", "risk_mark_unavailable", target = sq[st], quantity = pos[st],
         mark_source = m$p2$mark_source[st], mark_age = m$columns$mark_age[st], target_before_risk = sq[st],
         position_before = pos[st], position_after = pos[st],
         risk_step = "availability_risk_mark_gate"))
}

# Stale-mark risk rows after the risk plan: each holding or target at a
# permissible mark older than the pulse, reduced or passed through. NULL when there is none.
ledgr_marks_stale_rows <- function(m, ids, sq, tq, pos) {
  age <- m$columns$mark_age
  st <- which(m$columns$permissible & !is.na(age) & age > 0L & (pos != 0 | tq != 0))
  if (length(st) == 0L) return(NULL)
  reduced <- ledgr_fold_target_changed(tq[st], sq[st])
  ledgr_marks_group(ids[st], "risk", ifelse(reduced, "reduced", "passed"),
    ifelse(reduced, "stale_mark_reduction", "stale_mark_pass_through"), target = tq[st], quantity = pos[st],
    price = m$columns$mark[st], mark_source = m$p2$mark_source[st], mark_age = age[st], target_before_risk = sq[st],
    target_after_risk = tq[st], position_before = pos[st], position_after = pos[st])
}
