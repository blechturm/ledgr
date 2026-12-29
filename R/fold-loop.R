# The fold engine.
#
# ledgr_fold_envelope(execution, output_handler) runs one fold inside
# output_handler$run_transaction(). During the pulse loop it keeps its own
# position-indexed state and records only exceptions, fills and one compact
# header per pulse; it writes no store and builds no hold row. After the loop
# it expands the committed records and hands them to the handler and the
# diagnostic writer in bounded batches (diagnostic-records D3 synthesis).
# The marked gross exposure without ifelse(): a zero quantity contributes
# exactly 0.
ledgr_availability_marked_gross <- function(q, m) {
  v <- abs(q * m)
  v[which(q == 0)] <- 0
  if (anyNA(v) || !all(is.finite(v))) NA_real_ else sum(v)
}
# Whether recorded cash reconciles with the plan's expected cash: the scalar
# case of isTRUE(all.equal(target, current, tolerance = t)), which stays the
# canonical form (any other operand shape goes to it, and debug compares).
ledgr_cash_reconciles <- function(target, current, t = ledgr_availability_cash_tolerance) {
  a <- as.numeric(target)
  b <- as.numeric(current)
  if (length(a) != 1L || length(b) != 1L) return(isTRUE(all.equal(a, b, tolerance = t)))
  equal <- if (is.na(a) || is.na(b)) {
    is.na(a) && is.na(b)
  } else if (a == b) {
    TRUE
  } else {
    scale <- abs(a)
    if (!is.finite(scale) || scale <= t) scale <- 1
    d <- abs(a - b) / scale
    !is.na(d) && d <= t
  }
  if (.ledgr_debug && !identical(equal, isTRUE(all.equal(a, b, tolerance = t)))) {
    rlang::abort("The scalar cash comparison differs from all.equal().", class = "ledgr_internal_error")
  }
  equal
}
# The context helpers call their semantic owners: flat() reads the targets
# through ledgr_pulse_context_targets(), hold() the positions through
# ledgr_pulse_context_current_targets() (deletion-readiness addendum 1 rule 3).
ledgr_pulse_context_helpers <- function(lookup) {
  force(lookup)
  list(
    flat = function(default = 0) ledgr_pulse_context_targets(lookup, default = default),
    hold = function() ledgr_pulse_context_current_targets(lookup))
}
# --- the loop ---------------------------------------------------------------
# The envelope's body. ledgr_fold_envelope (at the end of this file) runs it
# in a hashed frame, or calls this function as it stands with debug on.
ledgr_fold_envelope_plain <- function(execution, output_handler) {
  execution <- ledgr_validate_execution_spec(execution)
  # The run's own ISO names index every pulse column below; they are the
  # calendar's formatting of these pulses, an internal hand-off.
  if (.ledgr_debug && !identical(execution$pulses_iso,
      ledgr_projection_pulse_names(as.POSIXct(execution$pulses_posix, tz = "UTC")))) {
    rlang::abort("The execution's pulse names are not the names of its pulses.", class = "ledgr_internal_error")
  }
  # The pulses' columns on the prepared axis. A pulse outside the axis is
  # refused at E by ledgr_history_substrate_fold_reader() below.
  pulse_cols <- unname(execution$history_substrate$pulse_index[execution$pulses_iso])
  run_id <- execution$run_id
  ids <- execution$instrument_ids
  n <- length(ids)
  pulses_posix <- execution$pulses_posix
  pulses_iso <- execution$pulses_iso
  n_pulse <- length(pulses_posix)
  ts_num <- as.numeric(pulses_posix)
  max_pulses <- execution$max_pulses
  state0 <- ledgr_carrier_import_state(execution$state, ids)
  substrate <- execution$history_substrate
  projection <- substrate$feature_projection
  bars <- substrate$bars
  feature_defs <- execution$feature_defs
  def_ids <- if (length(feature_defs) > 0L) vapply(feature_defs, function(def) def$id, character(1)) else character()
  active_alias_map <- ledgr_normalize_alias_map(execution$active_alias_map)
  cost_resolver <- execution$cost_resolver
  quantity_digits <- execution$quantity_digits   # NULL for whole units (quantity-step.R)
  # ledgr_validate_execution_spec() has already accepted the risk plan.
  risk_plan <- execution$risk_plan
  has_risk <- length(risk_plan$steps) > 0L
  risk_steps <- ledgr_risk_compile_steps(risk_plan)  # risk-model.R: the plan's steps, compiled once
  provider <- execution$availability_provider
  telemetry <- execution$telemetry
  seed <- execution$seed
  pulse_seeds <- NULL
  if (!is.null(seed)) {
    rng_state <- ledgr_rng_caller_state()
    on.exit(ledgr_rng_restore(rng_state), add = TRUE)
    ledgr_rng_seed_pinned(as.integer(seed))
    pulse_seeds <- ledgr_pulse_seeds(seed, seq_len(n_pulse))
  }
  history_reader <- ledgr_history_substrate_fold_reader(substrate, pulses_posix,
    feature_defs = feature_defs, active_alias_map = active_alias_map, pulse_names = pulses_iso)
  # The mark state owns the schedule, frozen holdings and valuation rows.
  marks_state <- ledgr_marks_run_state(bars, ids, substrate, provider, history_reader, execution$decision_due,
    as.character(execution$opening_frozen %||% character()), marked = !is.null(execution$corporate_action_plan) ||
      length(setdiff(provider$identity()$declared_families, "sessions")) > 0L)
  epochs <- as.numeric(execution$execution_opportunities_posix %||% pulses_posix[-1L])
  epoch_valid <- ledgr_plan_epoch_valid(epochs)
  # The compiled selector selects nothing: only its admission checks run
  # here; every fold uses the R lot kernel (lot-accounting.R).
  use_compiled_spot_fifo <- identical(ledgr_normalize_compiled_accounting_model(execution$compiled_accounting_model), "spot_fifo")
  if (use_compiled_spot_fifo) {
    ledgr_require_compiled_spot_fifo_dispatch(execution, output_handler)
    if (!is.null(execution$corporate_action_plan)) {
      ledgr_require_compiled_spot_fifo_event_kinds(execution$corporate_action_plan$event_kinds())
    }
  }
  max_events <- max(1L, n_pulse * n)
  bound <- 65536L                     # the terminal transfer's batch bound, in rows
  output_handler$init_buffers(max_events, bound)
  # Corporate actions (fold-facts.R, Section 19.13): the corporate-action
  # plan, its capture and the accepted rows, and on a marked run each pulse's
  # context; one binding, as marks_state. Built from the fold's own handler
  # after init_buffers() (its room).
  facts_state <- ledgr_facts_run_state(execution, output_handler, ids, !is.null(marks_state$state), max_events)
  projection_idx <- as.integer(unname(projection$pulse_index[pulses_iso]))
  if (anyNA(projection_idx)) {
    rlang::abort("Runtime projection must cover every fold pulse.", class = "ledgr_invalid_fold_execution")
  }
  feature_name_state <- ledgr_projection_feature_name_state(projection, feature_ids = def_ids,
    active_alias_map = active_alias_map)
  feature_lookup_state <- ledgr_projection_feature_lookup_state(projection, feature_ids = def_ids,
    universe = ids, active_alias_map = active_alias_map, feature_name_state = feature_name_state)
  fill_axis <- ledgr_position_fact_fill_axis(substrate$axis, pulses_posix, execution$execution_opportunities_posix)
  pulse_notes <- new.env(parent = emptyenv())
  pulse_notes$raw_sizing_notice_written <- isTRUE(execution$raw_sizing_notice_written)
  schedule_query <- ledgr_strategy_schedule_query(execution$schedule_sessions, pulses_posix, execution$schedule_params)
  state_declaration <- execution$strategy_state_declaration
  state_defaults <- execution$strategy_state_default_scalars
  strategy_fn <- execution$strategy_fn
  strategy_params <- execution$strategy_params
  strategy_signature <- execution$strategy_call_signature
  bar_axis <- substrate$axis
  # The handler's codec and keep rule, read directly (holistic B H5): the
  # diagnostic writer computes exactly these from the handler.
  can_encode <- is.function(output_handler$write_run_diagnostic_implicit)
  keep_fn <- output_handler$diagnostic_keep
  # Run-long state (Section 19.3).
  live <- new.env(parent = emptyenv())
  live$cur_ts <- NA_real_                 # epoch seconds
  live$cur_stage <- "fold"
  pos <- state0$positions
  cash <- state0$cash
  book <- state0$lot_state
  position_facts <- execution$position_facts %||% ledgr_position_fact_state(n)
  strategy_state <- execution$strategy_state$values
  state_axis <- execution$strategy_state$axis
  if (n_pulse > 0L && !identical(ids, state_axis)) {
    # The state is aligned to the run axis before the first pulse (with no
    # pulse, never); the fixed axis never changes.
    strategy_state <- ledgr_strategy_state_align(execution$strategy_state$values,
      execution$strategy_state_declaration, state_axis %||% character(), ids,
      default_scalars = execution$strategy_state_default_scalars)
  }
  status <- "DONE"
  stop_reason <- NA_character_
  processed <- 0L
  full_run <- TRUE
  event_seq <- as.integer(execution$event_seq_start)
  last_fully_valued <- NA_real_          # epoch seconds
  last_executed <- NA_real_             # epoch seconds
  eq <- list(ts = numeric(n_pulse), cash = numeric(n_pulse), positions_value = numeric(n_pulse),
             realized_pnl = numeric(n_pulse), cost_basis = numeric(n_pulse))
  n_eq <- 0L
  # fills: typed columns, doubling capacity
  fcap <- 1024L
  fl <- list(pulse = integer(fcap), k = integer(fcap), pos = integer(fcap), side = integer(fcap),
             qty = numeric(fcap), price = numeric(fcap), fee = numeric(fcap), cash_delta = numeric(fcap),
             position_delta = numeric(fcap), exec_ts = numeric(fcap), position_before = numeric(fcap),
             planned_position_after = numeric(fcap), clean = logical(fcap), info = character(fcap),
             infos = character(fcap), target = numeric(fcap), strategy_target = numeric(fcap),
             close_qty = numeric(fcap), open_qty = numeric(fcap), realized_close = numeric(fcap),
             net_after = numeric(fcap), evseq = integer(fcap))   # evseq: numbered around corporate-action rows
  nf <- 0L
  # explicit decision residuals: (pulse, k, strategy target, target, position)
  # Sizing evidence rows (Section 19.9), pulse-ordered.
  scap <- 64L
  szr <- list(pulse = integer(scap), id = character(scap), reason = character(scap), reasons = character(scap),
             target = numeric(scap), quantity = numeric(scap), price = numeric(scap), requested = numeric(scap),
             before = numeric(scap))
  nsz <- 0L
  dcap <- 1024L
  dr <- list(pulse = integer(dcap), k = integer(dcap), target = numeric(dcap), target_after = numeric(dcap),
             position = numeric(dcap), mark = numeric(dcap), source = character(dcap), age = integer(dcap),
             reason = character(dcap), reasons = character(dcap))
  nd <- 0L
  # rejections: typed columns, doubling capacity, `nrj` used (holistic A H9,
  # B H4); pulse-ordered, each pulse's early rejections before its
  # affordability rejections, as the plan lists them
  rcap <- 64L
  rj <- list(pulse = integer(rcap), k = integer(rcap), pos = integer(rcap), primary = character(rcap),
             reasons = character(rcap), target = numeric(rcap), strategy_target = numeric(rcap),
             position = numeric(rcap), resolved_price = numeric(rcap), exec_ts = numeric(rcap))
  nrj <- 0L
  # per pulse headers
  hd_pre <- integer(n_pulse)          # intent + sizing rows before the decision segment
  hd_intent <- rep(NA_character_, n_pulse)
  hd_sizing <- logical(n_pulse)
  hd_nrej <- integer(n_pulse)
  hd_nfill <- integer(n_pulse)
  hd_fill_start <- integer(n_pulse)   # fills of pulse i are rows hd_fill_start+1 .. +hd_nfill
  hd_all_explicit <- logical(n_pulse) # a stopped pulse stages its whole decision segment
  hd_recon <- matrix(NA_real_, n_pulse, 6L)
  hd_has_recon <- logical(n_pulse)
  hd_stop_detail <- logical(n_pulse)
  # The ordered member list each deciding pulse hands its strategy, as a
  # digest for its stored header: per pulse an index into the digests, one
  # per consecutive run of identical lists. A pulse reuses the last digest
  # only when it hands the identical list. A sink that stores no header
  # allocates and keeps none.
  hd_member <- if (can_encode) integer(n_pulse) else integer()
  member_digests <- character()
  member_last <- NULL
  n_done <- 0L                        # pulses with a header
  n_committed <- 0L                   # fill events of completed P5s
  # The run's fill-event limit, as handed to init_buffers() (D3-B).
  capacity <- as.integer(max_events)
  pre_events <- facts_state$pre                # the handler's entry events, read once (fold-facts.R)
  retains <- facts_state$retains
  grow <- function(x, cap) {
    lapply(x, function(v) {
      length(v) <- cap
      v
    })
  }
  # P2 constants of a fixed basket: the availability view is built once;
  # each pulse copies it and sets `held` and `risk_mark`.
  ctx_pos <- seq_len(n)
  ids_attr <- list(names = ids)
  member_all <- rep(TRUE, n)                  # a fixed basket's membership, for the planner
  ids_ok <- ledgr_targets_axis_ok(ids)          # strategy-contracts.R: the target check's universe predicate, once
  act_tol <- sqrt(.Machine$double.eps)
  exec_view <- function(m) {
    list(member = rep(TRUE, m), restricted = rep(FALSE, m),
      reason_offset = integer(m), reason_count = integer(m), reason_code = integer())
  }
  p2_0 <- ledgr_carrier_p2_input(list(member = rep(TRUE, n), held = rep(FALSE, n),
    target_restricted = rep(FALSE, n), restriction_offset = integer(n), restriction_count = integer(n),
    restriction_code = integer(), priced = rep(TRUE, n), mark_age = integer(n), mark = rep(NA_real_, n),
    mark_source = rep(3L, n)), ids)
  view0 <- p2_0$view
  members0 <- p2_0$members
  feature_values <- projection$feature_values
  name_lookup <- feature_lookup_state$name_lookup
  n_proj <- length(projection$instrument_index)
  no_basis <- ids %in% execution$position_fact_unknown_basis   # the unknown-basis mask
  schedule_fn <- function(i) {
    force(i)
    function(schedule) schedule_query(schedule, i)
  }
  # The projection accessor composed with its context filter, bound to
  # the pulse's context positions (a retained context reads its own).
  feature_fn <- function(pidx, cp) {
    force(pidx)
    force(cp)
    function(feature_name, default = NA_real_) {
      feature_name <- ledgr_resolve_feature_name(feature_name, name_lookup)
      mat <- feature_values[[feature_name]]
      if (is.null(mat)) return(rep(as.numeric(default), n_proj)[cp])
      as.numeric(mat[, pidx])[cp]
    }
  }
  # The pulse context: its class, raw-field order and lookup service,
  # filled directly from the prepared planes; on a marked run (`marks`) its
  # universe is the pulse's context, rows ctx_pos.
  pulse_context <- function(i, col, close, pv, positions_snapshot, view, marks = NULL) {
    fv <- feature_fn(projection_idx[[i]], ctx_pos)
    r <- if (is.null(marks)) TRUE else ctx_pos
    u <- if (is.null(marks)) ids else marks$cids
    lookup <- list2env(list(
      feature_lookup = feature_lookup_state, feature_vector = fv, cutoff_num = ts_num[[i]],
      bars = list(open = as.numeric(bars$open[r, col]), high = as.numeric(bars$high[r, col]),
                  low = as.numeric(bars$low[r, col]), close = as.numeric(close[r]),
                  volume = as.numeric(bars$volume[r, col])),
      positions = positions_snapshot, universe = u, bar_index = integer(),
      availability = view, bars_aligned = TRUE, positions_aligned = TRUE, availability_aligned = TRUE,
      position_facts = list(entry_bar = position_facts$entry_bar, exit_bar = position_facts$exit_bar,
        cost_basis = book$cost_basis_by_inst, position = pos, current_bar = projection_idx[[i]],
        bar_axis = bar_axis, context_pos = ctx_pos, unknown_basis = no_basis),
      cache = new.env(parent = emptyenv())), parent = emptyenv())
    ledgr_pulse_context_build(run_id, pulses_iso[[i]], u, lookup, positions_snapshot, cash, cash + pv,
      ledgr_strategy_state_view(strategy_state), seed = seed,
      pulse_seed = if (is.null(pulse_seeds)) NULL else pulse_seeds[[i]],
      members = if (is.null(marks)) members0 else marks$p2$members, schedule_query = schedule_fn(i),
      history = history_reader$view(i), notes = pulse_notes, feature_vector = fv,
      quantity_digits = quantity_digits)
  }
  # Declared-state patch (strategy-state.R,
  # ledgr_strategy_state_apply_values()): the field records
  # looked up once, the state's own names checked once (they change only by
  # reset or replacement, which the patch path re-checks each pulse).
  if (is.null(state_defaults)) state_defaults <- ledgr_strategy_state_default_scalars(state_declaration)
  state_fields <- state_declaration$fields %||% list()
  names(state_fields) <- vapply(state_fields, function(f) f$name, character(1L))
  state_names <- names(strategy_state)
  state_names_ok <- length(state_names) > 0L && !anyNA(state_names) && all(nzchar(state_names)) &&
    !anyDuplicated(state_names) && all(state_names %in% names(state_fields))
  # --- the pulse stages ----------------------------------------------------
  # Each stage takes the pulse index and what the earlier stages of the same
  # pulse returned, and writes by index into the run-long state above. The
  # loop body only calls them in order.
  # A settlement's returned state installed by
  # ledgr_carrier_settlement_install() (cash, positions, lot book; position
  # facts of changed positions), its position changes recorded for the
  # implicit records and the event_seq advanced; returns the installed state
  # (fold-facts.R).
  settle <- function(value, i, next_seq = event_seq) {
    fs <- list2env(list(positions = pos, position_facts = position_facts), parent = emptyenv())
    ledgr_carrier_settlement_install(fs, value, projection_idx[[i]])
    ledgr_facts_moved(facts_state, i, pos, fs$positions)
    cash <<- fs$cash
    pos <<- fs$positions
    book <<- fs$lot_state
    position_facts <<- fs$position_facts
    event_seq <<- next_seq
    list(cash = cash, positions = pos, lot_state = book, seq = event_seq)
  }
  # P1: corporate actions, then valuation at the marks (the close, or on a
  # marked run the valuation state's marks: the valuation stop, the frozen
  # set's rows) and the equity row.
  # Shared envelope state, including through settle:
  #   reads: bars, book, cash, ctx_pos, event_seq, execution, facts_state, ids, marks_state, n,
  #      n_eq, pos, position_facts, projection_idx, provider, pulse_cols, pulses_posix, run_id,
  #      state_declaration, strategy_state, ts_num.
  #   writes: book, cash, ctx_pos, eq, event_seq, facts_state, hd_all_explicit, last_fully_valued,
  #      live, marks_state, n_done, n_eq, pos, position_facts, status, stop_reason, strategy_state.
  p1_value <- function(i) {
    ts <- ts_num[[i]]
    live$cur_ts <- ts
    live$cur_stage <- "valuation"
    col <- pulse_cols[[i]]
    close <- bars$close[, col]
    refused <- NULL
    if (!is.null(facts_state$plan)) {
      # The plan's clocks, cash posting into the capture and quantity
      # checks, in their fixed order (fold-facts.R).
      posted <- ledgr_facts_post(facts_state, i, run_id, event_seq, cash, pos, book, ids, close)
      # A post that leaves the sequence unchanged returns the state it was
      # given: installing it would change nothing.
      if (posted$next_event_seq != event_seq) {
        settle(posted$state, i)
        event_seq <<- posted$next_event_seq
      }
      refused <- posted$stopped %||% facts_state$plan$check_quantity_effects(i)
    }
    if (.ledgr_debug && !is.null(facts_state$plan)) ledgr_facts_debug_settled(facts_state, i, cash, pos, book)
    mk <- close
    m <- NULL
    if (!is.null(marks_state$state)) {
      # An eligible initial scheduled-skip view takes the held valuation
      # record (contracts.md, Fold Core). Two cases keep the full view because
      # their evidence can name an instrument that is not held: a pending
      # corporate-action refusal, raised on the entitled quantity, and a
      # carried frozen holding that has left the book, whose exit row reads
      # its valuation. In debug the view is built in both forms and compared.
      held_only <- !is.null(marks_state$due) && !isTRUE(marks_state$due[[i]]) && is.null(refused) &&
        (length(marks_state$frozen) == 0L || all(marks_state$frozen %in% ids[pos != 0]))
      m <- if (held_only && .ledgr_debug) {
        ledgr_marks_pulse_differential(provider, marks_state$state, i, pulses_posix[[i]], pos, ids,
          marks_state$frozen, facts_state$policy, refused)
      } else {
        ledgr_marks_pulse(provider, marks_state$state, i, pulses_posix[[i]], pos, ids, held_only = held_only)
      }
      # The dispositions, then the one P1 stop path (fold-facts.R).
      d <- ledgr_facts_dispose(marks_state, facts_state, m, i, refused, list(cash = cash, positions = pos, lot_state = book, seq = event_seq),
        function(v, s) settle(v, i, s))
      m <- d$m
      st <- d$stop
      if (!is.null(st)) {
        # before the equity row; the pulse is not counted
        n_done <<- i
        ledgr_marks_stop(marks_state, i, st)
        hd_all_explicit[[i]] <<- TRUE
        status <<- "INCOMPLETE"
        stop_reason <<- st$reason
        return(list(stop = TRUE))
      }
      fz <- ledgr_marks_frozen(m, marks_state$frozen)
      marks_state$frozen <- fz$set
      for (g in fz$groups) ledgr_marks_add_rows(marks_state, i, 1L, g)
      # The context-length marks of a full view; a held valuation record has
      # none, and its readers take the record (fold-marks.R).
      mk <- m$columns$mark
      # The pulse's context: P2-P5 and the records use it, and
      # the strategy state follows it.
      ctx_pos <<- ledgr_marks_context_pos(m)
      ledgr_facts_context(facts_state, i, ctx_pos)
      if (!identical(m$cids, facts_state$axis)) strategy_state <<- ledgr_facts_align(facts_state, strategy_state, state_declaration,
        m$cids, execution$strategy_state_default_scalars)
    }
    # Marks scattered onto the run axis and summed in run order.
    mr <- if (is.null(m)) mk else ledgr_marks_run_marks(m, n)
    active <- pos != 0
    pv <- if (any(active)) sum(pos[active] * mr[active]) else 0
    last_fully_valued <<- ts
    n_eq <<- n_eq + 1L
    eq$ts[[n_eq]] <<- ts_num[[i]]
    eq$cash[[n_eq]] <<- cash
    eq$positions_value[[n_eq]] <<- pv
    eq$realized_pnl[[n_eq]] <<- book$realized_pnl
    eq$cost_basis[[n_eq]] <<- book$total_cost_basis
    n_done <<- i
    list(col = col, close = close, pv = pv, mk = mk, m = m, stop = FALSE)
  }
  # P2: a fresh context, the strategy call, the checks on its
  # output, the risk plan and the short-exposure refusal.
  # Shared envelope state, including through pulse_context, loop_add_sizing, loop_add_decisions, feature_fn, schedule_fn, grow:
  #   reads: bar_axis, bars, book, can_encode, cash, ctx_pos, dcap, dr, facts_state,
  #      feature_lookup_state, feature_values, has_risk, history_reader, ids,
  #      marks_state, member_digests, member_last, members0, n_proj, name_lookup, nd, no_basis, nsz, pos, position_facts,
  #      processed, projection_idx, pulse_cols, pulse_notes, pulse_seeds, pulses_iso, pulses_posix,
  #      risk_steps, run_id, scap, seed, strategy_fn, strategy_params, strategy_signature,
  #      strategy_state, szr, ts_num, view0.
  #   writes: dcap, dr, hd_all_explicit, hd_intent, hd_member, hd_pre, hd_sizing, live, marks_state,
  #      member_digests, member_last, nd, nsz, processed, pulse_notes, scap, status, stop_reason, szr.
  p2_decide <- function(i, v1) {
    marks <- v1$m
    # P2 runs on the pulse's decision axis: the run axis, or on a marked run
    # its context, bound here; targets and records stay on it.
    decision_ids <- if (is.null(marks)) ids else marks$cids
    pos_start <- if (is.null(marks)) pos else pos[ctx_pos]
    if (!is.null(marks_state$due) && !isTRUE(marks_state$due[[i]])) {
      # A pulse the schedule does not decide: no strategy
      # call; the skip row and the evidence rows (fold-marks.R), targets equal
      # positions, no decision cells and no holds.
      for (g in ledgr_marks_skip_rows(marks, decision_ids, pos_start)) ledgr_marks_add_rows(marks_state, i, 1L, g)
      hd_all_explicit[[i]] <<- TRUE
      return(list(result = list(state_update = NULL), sq = pos_start, tq = pos_start, pos_start = pos_start, fields = NULL,
                  risk_ids = character(), stop = FALSE, skip = TRUE))
    }
    decision_names <- if (is.null(marks)) ids_attr else list(names = decision_ids)
    decision_axis_ok <- if (is.null(marks)) ids_ok else facts_state$ok
    n_decision <- length(decision_ids)
    col <- v1$col
    close <- v1$close
    pv <- v1$pv
    mk <- v1$mk
    positions_snapshot <- pos_start
    names(positions_snapshot) <- decision_ids
    if (is.null(marks)) {
      view <- view0
      view$held[] <- pos_start != 0
      view$risk_mark[] <- close
    } else {
      view <- marks$p2$view
    }
    ctx <- pulse_context(i, col, close, pv, positions_snapshot, view, marks)
    if (can_encode && n_decision > 0L) {
      # Before the callback: the member list of the context it is about to
      # get. A pulse with no context cell has no header.
      members <- .subset2(ctx, "members")
      if (!identical(members, member_last)) {
        member_last <<- members
        member_digests[[length(member_digests) + 1L]] <<- ledgr_member_digest(members)
      }
      hd_member[[i]] <<- length(member_digests)
    }
    pulse_notes$sizing_skipped <- character()
    result <- tryCatch({
      live$cur_stage <- "strategy"
      ledgr_call_strategy_fn(strategy_fn, ctx, strategy_params, strategy_signature)
    }, error = function(e) {
      ledgr_abort_strategy_error(e, ctx)
    })
    if (is.object(result) && ledgr_is_strategy_intermediate(result)) ledgr_abort_intermediate_strategy_result(result)
    if (is.numeric(result)) result <- list(targets = result, state_update = NULL)
    if (!is.list(result) || is.null(result$targets)) {
      rlang::abort(sprintf("Strategy must return %s or a list with `targets`.", ledgr_strategy_targets_contract()),
                   class = "ledgr_invalid_strategy_result")
    }
    intent_reason <- ledgr_validate_strategy_intent_reason(result$intent_reason)
    sizing_evidence <- attr(result$targets, "sizing_evidence", exact = TRUE)
    raw_targets <- result$targets
    # Targets (strategy-contracts.R): the plain and helper accept paths, or
    # the full checks.
    targets <- ledgr_validate_strategy_targets(raw_targets, decision_ids, allow_empty = TRUE,
      axis_ok = decision_axis_ok, axis_attr = decision_names)
    sq <- as.numeric(targets)
    pre <- 0L
    if (!is.null(intent_reason)) {
      hd_intent[[i]] <<- intent_reason
      pre <- pre + 1L
    }
    # Sizing evidence: the
    # validated evidence, or NULL (none, or stale) for the raw path; zero
    # rows write nothing.
    sizing_evidence <- ledgr_validate_sizing_evidence(sizing_evidence, targets = targets,
      context_ids = decision_ids, position = pos_start, mark = mk)
    m <- length(sizing_evidence$instrument_id)
    if (m > 0L) {
      loop_add_sizing(sizing_evidence, intent_reason, i, m)
      pre <- pre + m
    } else if (is.null(sizing_evidence) && !isTRUE(pulse_notes$raw_sizing_notice_written)) {
      hd_sizing[[i]] <<- TRUE
      pre <- pre + 1L
      pulse_notes$raw_sizing_notice_written <- TRUE
    }
    hd_pre[[i]] <<- pre
    tq <- sq
    if (n_decision > 0L) {
      # A fixed basket has no restricted or nonmember instrument. The risk
      # plan's compiled steps (risk-model.R) transform the targets; its
      # post-risk quantity recheck runs in debug only (LR-16), its
      # admissibility and the short-exposure refusal in production. Without a
      # risk step the post-risk targets are the strategy targets.
      # A frozen holding is restricted to hold or exit: on a marked run the
      # availability check runs in production.
      if (.ledgr_debug || !is.null(marks)) ledgr_availability_validate_strategy_targets(targets, positions_snapshot, view)
      if (!is.null(marks)) {
        rs <- ledgr_marks_risk_stop(marks, decision_ids, sq, pos_start, pulses_posix[[i]])
        if (!is.null(rs)) {
          # the whole decision segment, no post-risk target, then the stop rows
          loop_add_decisions(seq_len(n_decision), i, sq, rep(NA_real_, n_decision), pos_start,
            ledgr_marks_decision_fields(marks, decision_ids, pulse_notes$sizing_skipped))
          processed <<- processed + 1L
          ledgr_marks_stop(marks_state, i, rs)
          hd_all_explicit[[i]] <<- TRUE
          status <<- "INCOMPLETE"
          stop_reason <<- "risk_mark_unavailable"
          return(list(stop = TRUE))
        }
      }
      live$cur_stage <- "risk"
      if (has_risk) {
        tq <- ledgr_apply_risk_plan(sq, risk_steps, cash + pv, mk, decision_ids)
        if (any(!(tq == 0 | (sign(tq) == sign(sq) & abs(tq) <= abs(sq))))) {
          ledgr_availability_validate_post_risk(stats::setNames(tq, decision_ids), targets)
        }
        if (any(tq < 0 & tq < pos_start)) {
          ledgr_availability_validate_short_exposure(stats::setNames(tq, decision_ids), positions_snapshot)
        }
        if (.ledgr_debug) ledgr_validate_post_risk_quantities(stats::setNames(tq, decision_ids), n_decision)
      } else if (any(sq < 0 & sq < pos_start)) {
        ledgr_availability_validate_short_exposure(targets, positions_snapshot)
      }
    }
    fields <- NULL
    risk_ids <- character()
    if (!is.null(marks)) {
      fields <- ledgr_marks_decision_fields(marks, decision_ids, pulse_notes$sizing_skipped)
      sr <- ledgr_marks_stale_rows(marks, decision_ids, sq, tq, pos_start)
      if (!is.null(sr)) {
        ledgr_marks_add_rows(marks_state, i, 2L, sr)
        risk_ids <- sr$instrument_id
      }
    }
    # An empty decision axis: one decision row.
    if (n_decision == 0L) ledgr_marks_add_rows(marks_state, i, 2L, ledgr_marks_group("", "decision", "recorded", "empty_public_domain"))
    list(result = result, sq = sq, tq = tq, pos_start = pos_start, fields = fields, risk_ids = risk_ids, stop = FALSE)
  }
  # P3: the order plan, or the affordability reconciliation stop (the whole
  # decision segment is staged, then the stop row; no P4 or P5). Returns the plan's batch and whether the run stops here.
  # Shared envelope state, including through exec_view, loop_add_decisions, grow:
  #   reads: act_tol, bar_axis, bars, cash, cost_resolver, ctx_pos, dcap, dr, epoch_valid, epochs,
  #      ids, marks_state, member_all, n, n_pulse, nd, pos, processed, provider, pulse_cols,
  #      use_compiled_spot_fifo.
  #   writes: dcap, dr, hd_all_explicit, hd_stop_detail, live, nd, processed, status, stop_reason.
  p3_plan <- function(i, v1, v2) {
    col <- v1$col
    sq <- v2$sq
    tq <- v2$tq
    marks <- v1$m
    pos_start <- v2$pos_start
    live$cur_stage <- "execution"
    # A scheduled skip's targets are its positions: nothing is planned.
    actionable <- if (isTRUE(v2$skip)) integer() else which(abs(tq - pos_start) > act_tol)
    exec_ts <- if (i <= length(epochs)) epochs[[i]] else NA_real_
    batch <- NULL
    if (length(actionable) > 0L) {
      next_col <- if (i < n_pulse) pulse_cols[[i + 1L]] else col + 1L
      has_next <- next_col <= length(bar_axis)
      # The planner in the context frame: on a marked run the provider's
      # execution view of the actionable instruments and the context's
      # membership.
      view <- if (is.na(exec_ts)) NULL else if (is.null(marks)) exec_view(length(actionable)) else
        ledgr_carrier_execution_view(provider, exec_ts, ids[ctx_pos[actionable]])
      batch <- ledgr_plan_pulse(context_pos = ctx_pos, target_qty = tq, position = pos_start,
        actionable_k = actionable, member = if (is.null(marks)) member_all else marks$columns$member, exec_ts = exec_ts,
        next_open = if (has_next) bars$open[, next_col] else rep(NA_real_, n),
        execution_view = view, epoch_valid = i > length(epochs) || epoch_valid[[i]],
        cost_resolver = cost_resolver, cash = cash, instrument_ids = ids)
      # LR-29: the plan's economic event kinds, checked in debug only; under
      # spot_fifo also the compiled selector's admission of those kinds.
      if (.ledgr_debug) {
        kinds <- ledgr_fold_plan_event_kinds(batch, canonical_event_kinds = if (use_compiled_spot_fifo) NULL else 1:2)
        if (use_compiled_spot_fifo) ledgr_require_compiled_spot_fifo_event_kinds(kinds)
      }
      fill <- batch$fill
      recorded <- cash + sum(fill$cash_delta)
      if (!isTRUE(recorded == batch$expected_final_cash) && !ledgr_cash_reconciles(recorded, batch$expected_final_cash)) {
        hd_all_explicit[[i]] <<- TRUE
        loop_add_decisions(seq_along(sq), i, sq, tq, pos_start, v2$fields)
        if (any(!is.finite(c(cash, batch$expected_final_cash, recorded)))) {
          rlang::abort("Fold accounting requires finite numeric values (no Inf, -Inf or NaN).", class = "ledgr_config_non_finite")
        }
        hd_recon[i, c(2L, 6L, 5L)] <<- c(cash, batch$expected_final_cash, recorded)
        hd_stop_detail[[i]] <<- TRUE
        status <<- "INCOMPLETE"
        stop_reason <<- "affordability_reconciliation_failed"
        processed <<- processed + 1L
        return(list(batch = batch, stop = TRUE))
      }
    }
    list(batch = batch, stop = FALSE)
  }
  # P4: the plan's fills applied to the book and the fill records, its
  # rejections, and the explicit decision rows (every target that differs
  # from the position, clean fills taken out). Returns the fill count.
  # Shared envelope state, including through grow, loop_add_decisions:
  #   reads: bars, book, can_encode, cash, ctx_pos, dcap, dr, event_seq, facts_state, fcap,
  #      fill_axis, fl, ids, last_executed, marks_state, n_pulse, nd, nf, nrj, pos, position_facts,
  #      pulse_cols, rcap, rj.
  #   writes: book, cash, dcap, dr, event_seq, facts_state, fcap, fl, hd_fill_start, hd_nfill,
  #      hd_nrej, last_executed, live, nd, nf, nrj, pos, position_facts, rcap, rj.
  p4_apply <- function(i, v1, v2, batch) {
    close <- v1$close
    sq <- v2$sq
    tq <- v2$tq
    # LR-23 on marks (fold-marks.R), on the decision axis (P2): decision
    # cells and fills are keyed by context ordinal.
    d <- v2$fields
    pos_start <- v2$pos_start
    # A scheduled skip has no decision cell and no fill, so nothing reads the clean marks.
    cleanc <- if (isTRUE(v2$skip)) NULL else ledgr_marks_clean(d, close, v1$m$cids %||% ids, v2$risk_ids)
    differs <- if (isTRUE(v2$skip)) integer() else which(!(is.finite(sq) & sq == pos_start & tq == sq & cleanc))
    # The next pulse's entitled holder of record, before fills.
    if (!is.null(facts_state$plan) && i < n_pulse) facts_state$plan$bind_boundary(i + 1L, ledgr_fold_positions_snapshot(pos, ids))
    n_fill <- if (is.null(batch)) 0L else length(batch$fill$k)
    n_rej <- if (is.null(batch)) 0L else length(batch$rejection$k)
    clean_k <- integer()
    if (n_fill > 0L) {
      fill <- batch$fill
      fr <- ledgr_carrier_segment_text(fill$info_offset, fill$info_count, fill$info_code, .ledgr_plan_reason_levels)
      k <- fill$k
      clean <- if (can_encode) {
        is.finite(sq[k]) & cleanc[k] & is.finite(fill$position_before) &
          pos_start[k] == fill$position_before & is.finite(fill$planned_position_after) &
          sq[k] == fill$planned_position_after & tq[k] == sq[k] & !nzchar(fr$reason) & !nzchar(fr$reasons)
      } else {
        rep(FALSE, n_fill)
      }
      clean[is.na(clean)] <- FALSE
      clean_k <- k[clean]
      live$cur_stage <- "accounting"
      # The lot kernel with the fill-delta finiteness refusal kept in
      # production (LR-26; lot-accounting.R).
      applied <- ledgr_lot_fill_checked(book, fill)
      book <<- applied$book
      fill_bar <- if (i <= length(fill_axis$bar) && !anyNA(fill$exec_ts) &&
                      all(fill$exec_ts == fill_axis$opportunity[[i]])) fill_axis$bar[[i]] else
        ledgr_position_fact_fill_bar(fill_axis, i, fill$exec_ts)
      position_facts <<- ledgr_position_facts_apply(position_facts, fill$pos, fill$position_before,
        fill$planned_position_after, fill_bar, TRUE)
      rows <- nf + seq_len(n_fill)
      if (nf + n_fill > fcap) {
        while (nf + n_fill > fcap) fcap <<- fcap * 2L
        fl <<- grow(fl, fcap)
      }
      hd_fill_start[[i]] <<- nf
      hd_nfill[[i]] <<- n_fill
      a <- applied$applied
      fl$pulse[rows] <<- i
      fl$k[rows] <<- k
      fl$pos[rows] <<- fill$pos
      fl$side[rows] <<- fill$side
      fl$qty[rows] <<- fill$qty
      fl$price[rows] <<- fill$price
      fl$fee[rows] <<- fill$fee
      fl$cash_delta[rows] <<- fill$cash_delta
      fl$position_delta[rows] <<- fill$position_delta
      fl$exec_ts[rows] <<- fill$exec_ts
      fl$position_before[rows] <<- fill$position_before
      fl$planned_position_after[rows] <<- fill$planned_position_after
      fl$clean[rows] <<- clean
      fl$info[rows] <<- fr$reason
      fl$infos[rows] <<- fr$reasons
      fl$target[rows] <<- tq[k]
      fl$strategy_target[rows] <<- sq[k]
      fl$close_qty[rows] <<- a$close_qty
      fl$open_qty[rows] <<- a$open_qty
      fl$realized_close[rows] <<- a$realized_close
      fl$evseq[rows] <<- event_seq + seq_len(n_fill) - 1L
      nf <<- nf + n_fill
      event_seq <<- event_seq + n_fill
      if (facts_state$captures) ledgr_facts_fills_accepted(facts_state, event_seq - 1L, fill$exec_ts[[n_fill]])
      pos[fill$pos] <<- book$net_by_inst[fill$pos]
      fl$net_after[rows] <<- book$net_by_inst[fill$pos]
      cash <<- ledgr_cash_scan(cash, fill$cash_delta)[[n_fill]]
      last_executed <<- max(last_executed, fill$exec_ts, na.rm = TRUE)
    }
    if (n_rej > 0L) {
      rejection <- batch$rejection
      rr <- ledgr_carrier_segment_text(rejection$reason_offset, rejection$reason_count,
        rejection$reason_code, .ledgr_plan_reason_levels)
      rows <- nrj + seq_len(n_rej)
      if (nrj + n_rej > rcap) {
        rcap <<- max(2L * rcap, nrj + n_rej)
        rj <<- grow(rj, rcap)
      }
      rj$pulse[rows] <<- i
      rj$k[rows] <<- rejection$k
      rj$pos[rows] <<- rejection$pos
      rj$primary[rows] <<- .ledgr_plan_reason_levels[rejection$primary]
      rj$reasons[rows] <<- rr$reasons
      rj$target[rows] <<- tq[rejection$k]
      rj$strategy_target[rows] <<- sq[rejection$k]
      rj$position[rows] <<- rejection$position
      rj$resolved_price[rows] <<- rejection$resolved_price
      rj$exec_ts[rows] <<- rejection$exec_ts
      nrj <<- nrj + n_rej
      hd_nrej[[i]] <<- n_rej
    }
    explicit_k <- if (length(clean_k)) differs[match(differs, clean_k, 0L) == 0L] else differs
    if (length(explicit_k) > 0L) {
      loop_add_decisions(explicit_k, i, sq, tq, v2$pos_start, d)
    }
    n_fill
  }
  # P5: the capacity refusal, commitment, the reconciliation record and the
  # declared-state update.
  # Shared envelope state:
  #   reads: capacity, cash, ctx_pos, facts_state, has_risk, nf, pos, state_declaration,
  #      state_defaults, state_fields, state_names, state_names_ok, strategy_state.
  #   writes: facts_state, hd_has_recon, hd_recon, live, n_committed, strategy_state.
  p5_commit <- function(i, v1, v2, batch, n_fill) {
    close <- v1$mk   # gross exposures at the decision marks
    sq <- v2$sq
    tq <- v2$tq
    # Gross and the state update on the decision axis (P2).
    decision_pos <- if (is.null(v1$m)) pos else pos[ctx_pos]
    decision_ids <- if (is.null(v1$m)) ids else v1$m$cids
    if (!is.null(v1$m$held)) {
      # A scheduled skip on the held valuation record: targets equal
      # positions, so the three gross exposures are the holdings at their marks.
      gross <- ledgr_marks_gross_operands(v1$m, pos)
      close <- gross$mark
      decision_pos <- sq <- tq <- gross$position
    }
    live$cur_stage <- "accounting"
    if (nf > capacity) {
      rlang::abort("Ledger event buffer exceeded the run's maximum event capacity.",
                   class = "ledgr_event_buffer_capacity_exceeded")
    }
    if (facts_state$captures) facts_state$nfc <- ledgr_facts_capacity(facts_state, nf)   # a retaining handler also holds captured rows
    n_committed <<- nf                # the pulse's fills are committed here, before reconciliation
    if (!is.null(batch) && !isTRUE(cash == batch$expected_final_cash) && !ledgr_cash_reconciles(cash, batch$expected_final_cash)) {
      rlang::abort("Recorded cash does not reconcile with the availability affordability ledger.",
        class = c("ledgr_affordability_reconciliation_failed", "ledgr_invalid_fold_execution"))
    }
    expected <- if (is.null(batch)) cash else batch$expected_final_cash
    fill_cash <- if (n_fill > 0L) batch$fill$cash_delta else numeric()
    gross_sq <- ledgr_availability_marked_gross(sq, close)
    skip <- isTRUE(v2$skip)   # targets equal positions: the three gross exposures are one
    recon <- c(
      if (skip) gross_sq else ledgr_availability_marked_gross(decision_pos, close),
      cash - sum(fill_cash),
      gross_sq,
      if (has_risk && !skip) ledgr_availability_marked_gross(tq, close) else gross_sq,   # no second gross without a risk step
      cash,
      expected)
    ledgr_fold_reconciliation_check(recon[[2L]], recon[[6L]], recon[[5L]], recon[[3L]], recon[[4L]], recon[[1L]])
    hd_recon[i, ] <<- recon
    hd_has_recon[[i]] <<- TRUE
    state_update <- v2$result$state_update
    if (is.null(state_update)) {
      NULL
    } else if (inherits(state_update, "ledgr_strategy_state_reset")) {
      strategy_state <<- ledgr_strategy_state_defaults(state_declaration, decision_ids, default_scalars = state_defaults)
    } else if (inherits(state_update, "ledgr_strategy_state_patch")) {
      update <- unclass(state_update)
      decision_names <- if (is.null(v1$m)) ids_attr else list(names = decision_ids)
      strategy_state <<- ledgr_strategy_state_apply_values(strategy_state, update, state_declaration, decision_ids, patch = TRUE,
        default_scalars = state_defaults, fields = state_fields, axis_attr = decision_names, state_names = state_names,
        names_ok = state_names_ok)
    } else {
      strategy_state <<- ledgr_strategy_state_apply_values(strategy_state, state_update,
        state_declaration, decision_ids, patch = FALSE, default_scalars = state_defaults)
    }
    invisible(NULL)
  }
  # E: counts the pulse; FALSE once max_pulses is reached.
  # Shared envelope state:
  #   reads: max_pulses, processed.
  #   writes: full_run, processed.
  e_advance <- function() {
    processed <<- processed + 1L
    if (processed >= max_pulses) {
      full_run <<- FALSE
      return(FALSE)
    }
    TRUE
  }
  # E: the pulse loop inside the run transaction, then the terminal transfer.
  run_loop <- function() {
    # The first pulse's entitled holder of record.
    if (!is.null(facts_state$plan) && n_pulse > 0L) facts_state$plan$bind_boundary(1L, ledgr_fold_positions_snapshot(pos, ids))
    for (i in seq_len(n_pulse)) {
      v1 <- p1_value(i)
      if (v1$stop) break
      v2 <- p2_decide(i, v1)
      if (v2$stop) break
      v3 <- p3_plan(i, v1, v2)
      if (v3$stop) break
      n_fill <- p4_apply(i, v1, v2, v3$batch)
      p5_commit(i, v1, v2, v3$batch, n_fill)
      if (!e_advance()) break
    }
    loop_publish()
    invisible(NULL)
  }
  loop_add_sizing <- function(e, intent, i, m) {
    rows <- nsz + seq_len(m)
    if (nsz + m > scap) {
      while (nsz + m > scap) scap <<- scap * 2L
      szr <<- grow(szr, scap)
    }
    szr$pulse[rows] <<- i
    szr$id[rows] <<- e$instrument_id
    szr$reason[rows] <<- e$reason_code
    szr$reasons[rows] <<- if (is.null(intent)) "" else intent
    szr$target[rows] <<- e$pre_floor_quantity
    szr$quantity[rows] <<- e$rounded_quantity
    szr$price[rows] <<- e$price
    szr$requested[rows] <<- e$requested_quantity
    szr$before[rows] <<- e$position_before
    nsz <<- nsz + m
  }
  # Explicit decision rows; `fields` (fold-marks.R) carries a marked pulse's
  # per-cell mark, source, age and reasons, NULL the current close's.
  loop_add_decisions <- function(k, i, sq, tq, position, fields = NULL) {
    m <- length(k)
    rows <- nd + seq_len(m)
    if (nd + m > dcap) {
      while (nd + m > dcap) dcap <<- dcap * 2L
      dr <<- grow(dr, dcap)
    }
    dr$pulse[rows] <<- i
    dr$k[rows] <<- k
    dr$target[rows] <<- sq[k]
    dr$target_after[rows] <<- tq[k]
    dr$position[rows] <<- position[k]
    # Mark fields only on a marked run; on complete planes they are the
    # current close's, filled at publish (loop_expand).
    if (!is.null(marks_state$state)) {
      dr$mark[rows] <<- if (is.null(fields)) bars$close[k, pulse_cols[[i]]] else fields$mark[k]
      for (f in c("source", "age", "reason", "reasons")) {
        dr[[f]][rows] <<- if (is.null(fields)) rep_len(ledgr_marks_current[[f]], m) else fields[[f]][k]
      }
    }
    nd <<- nd + m
  }
  # --- after the loop (Section 19.5; D3 Sections 1-3) ---------------------
  # The committed records go to the output handler and the diagnostic writer
  # in bounded terminal batches: pulse ranges whose rows fit the batch bound are
  # expanded one range at a time, and each range's writes are split into
  # batches of at most that many rows (a single pulse wider than the bound
  # is expanded alone and written in several batches). A draining handler
  # stages fills and accepted rows together and appends when the next block
  # would pass the bound; the rest is appended once after the last row.
  loop_publish <- function() {
    if (n_pulse == 0L) {
      # No pulse: drain the empty writer, no completion evidence.
      writer <- ledgr_fold_diagnostic_writer(run_id, output_handler, chunk_rows = 1L)
      output_handler$write_run_diagnostics(writer$drain())
      writer$release()
      loop_validate()
      return(invisible(NULL))
    }
    lay <- loop_layout()
    # The writer's chunk holds at most the rows this fold can write (the
    # layout's upper bound), never more than the batch bound (holistic B H5);
    # with fewer rows than the bound nothing flushes before drain(), as before.
    writer <- ledgr_fold_diagnostic_writer(run_id, output_handler,
      chunk_rows = max(1L, min(bound, sum(lay$rows))))
    pieces <- function(m) if (m > 0L) lapply(seq.int(1L, m, by = bound), function(s) seq.int(s, min(m, s + bound - 1L))) else list()
    tick <- function() {
    }
    ca <- ledgr_facts_rows(facts_state)   # accepted corporate-action rows
    cur <- 1L
    cs <- cumsum(lay$rows)
    # `cs` and the accepted rows' event_seq are fixed and increasing, so their
    # searches skip findInterval's whole-vector checks; asserted once here in
    # debug (holistic A H10).
    if (.ledgr_debug && (anyNA(cs) || is.unsorted(cs) ||
        (!is.null(ca) && (anyNA(ca$event_seq) || is.unsorted(ca$event_seq))))) {
      stop("loop_publish: the row bounds or the accepted event_seq are not increasing", call. = FALSE)
    }
    a <- 1L
    while (a <= lay$np) {
      b <- max(a, findInterval(cs[[a]] - lay$rows[[a]] + bound, cs, checkSorted = FALSE, checkNA = FALSE))
      ex <- loop_expand(a, b, lay)
      cur <- ledgr_facts_emit(output_handler, fl, ids, ex$fill_rows, ca, cur, bound, tick)
      for (r in pieces(length(ex$explicit$diagnostic_seq))) {
        tick()
        writer$append_block(lapply(ex$explicit, `[`, r))
      }
      imp <- ex$implicit
      for (r in pieces(if (is.null(imp)) 0L else imp$n)) {
        tick()
        writer$append_implicit(c(list(n = length(r)), lapply(imp[names(imp) != "n"], `[`, r)))
      }
      # The range's pulse headers and position anchors, in the same bound.
      for (r in pieces(length(ex$pulses$ts_utc))) {
        tick()
        writer$append_pulses(lapply(ex$pulses, `[`, r))
      }
      for (r in pieces(length(ex$anchors$ts_utc))) {
        tick()
        writer$append_anchors(lapply(ex$anchors, `[`, r))
      }
      a <- b + 1L
    }
    ledgr_facts_emit_ca(output_handler, ca, cur, .Machine$integer.max, bound, tick)   # rows after the last fill
    writer$record_coverage(as.integer(sum(lay$logical_per)))
    if (output_handler$pending_event_count() > 0L) output_handler$flush_pending()
    diagnostics <- writer$drain()
    if (full_run) {
      completion <- ledgr_availability_completion_row(run_id = run_id, pulses_posix = pulses_posix,
        status = status, stop_reason = stop_reason,
        affected = marks_state$affected,
        last_fully_valued_ts_utc = .POSIXct(last_fully_valued, tz = "UTC"), last_executed_ts_utc = .POSIXct(last_executed, tz = "UTC"))
      output_handler$write_run_evidence(completion, diagnostics)
    } else {
      output_handler$write_run_diagnostics(diagnostics)
    }
    writer$release()
    loop_validate()
  }
  # The persisted diagnostic evidence of the whole run is validated after the
  # terminal writes and before the fold's transaction commits, on a complete
  # fold, a stopped prefix and a fold without a pulse alike. A sink that
  # keeps no trace has nothing to validate.
  loop_validate <- function() {
    if (is.function(output_handler$validate_diagnostics)) output_handler$validate_diagnostics()
    invisible(NULL)
  }
  # Per pulse: logical rows and sequence offsets, and the rows a pulse
  # expands to in the stored tables (its clean holds are not rows).
  loop_layout <- function() {
    np <- n_done
    p <- seq_len(np)
    nrec <- as.integer(hd_has_recon[p])
    # Section 19.11: a pulse's logical rows are its opening rows
    # (valuation, skip and evidence), intent and sizing, its decision cells,
    # risk rows, rejections, fills, reconciliation and stop rows.
    pc <- ledgr_marks_part_counts(marks_state, np)
    nopen <- pc$open
    nrisk <- pc$risk
    nstop <- as.integer(hd_stop_detail[p]) + pc$stop
    nctx <- if (is.null(facts_state$cxi)) rep.int(n, np) else facts_state$cxi[2L, p]   # decision cells: the context's
    ndec <- nctx * !pc$no_decision                # none on a scheduled skip or a valuation stop
    logical_per <- nopen + hd_pre[p] + ndec + nrisk + hd_nrej[p] + hd_nfill[p] + nrec + nstop
    base <- c(0L, cumsum(logical_per))[p]
    pre0 <- base + nopen
    dec0 <- pre0 + hd_pre[p]                       # seq of decision k is dec0 + k
    rej0 <- dec0 + ndec + nrisk
    fill0 <- rej0 + hd_nrej[p]
    nd_p <- tabulate(dr$pulse[seq_len(nd)], np)
    xf_p <- tabulate(fl$pulse[seq_len(nf)][!fl$clean[seq_len(nf)]], np)
    rows <- nopen + hd_pre[p] + nd_p + nrisk + hd_nrej[p] + xf_p + nrec + nstop + hd_nfill[p]
    # Each pulse-ordered record's rows before pulse p, prepared once
    # (holistic A H10): pulse p's rows are off[p] + 1 .. off[p + 1], so a
    # range is selected without a search over the record. Rows of a pulse
    # past n_done (none are expanded) follow off[np + 1].
    mv_pulse <- facts_state$mv$pulse[seq_len(facts_state$nmv)]
    xr_pulse <- marks_state$xr$pulse[seq_len(marks_state$nx)]
    if (.ledgr_debug && (is.unsorted(szr$pulse[seq_len(nsz)]) || is.unsorted(dr$pulse[seq_len(nd)]) ||
        is.unsorted(xr_pulse) || is.unsorted(rj$pulse[seq_len(nrj)]) || is.unsorted(fl$pulse[seq_len(nf)]) ||
        is.unsorted(mv_pulse))) {
      stop("loop_layout: a fold record is not in pulse order", call. = FALSE)
    }
    off <- list(sz = c(0L, cumsum(tabulate(szr$pulse[seq_len(nsz)], np))), dr = c(0L, cumsum(nd_p)),
      xr = c(0L, cumsum(tabulate(xr_pulse, np))), rj = c(0L, cumsum(hd_nrej[p])), fl = c(0L, cumsum(hd_nfill[p])),
      mv = c(0L, cumsum(tabulate(mv_pulse, np))))
    list(np = np, logical_per = logical_per, base = base, pre0 = pre0, dec0 = dec0, risk0 = dec0 + ndec,
         rej0 = rej0, fill0 = fill0, stop0 = fill0 + hd_nfill[p] + nrec, rows = rows, nctx = nctx, ndec = ndec, off = off)
  }
  # Rows of pulses a..b of a record from its prepared offsets `off`.
  rows_in <- function(off, a, b) {
    lo <- off[[a]] + 1L
    hi <- off[[b + 1L]]
    if (hi >= lo) seq.int(lo, hi) else integer()
  }
  # Expands pulses a..b of the committed records into the writer's explicit
  # block (diagnostic sequence order), its clean-fill pairs, its pulse
  # headers and its position anchors. A clean hold is not a row: the header
  # counts it and the decoder generates it (diagnostic-decoder.R).
  loop_expand <- function(a, b, lay) {
    p <- seq.int(a, b)
    parts <- list()
    add <- function(seq, pulse, fields) parts[[length(parts) + 1L]] <<- c(list(seq = seq, pulse = pulse), fields)
    it <- p[!is.na(hd_intent[p])]
    if (length(it)) add(lay$pre0[it] + 1L, it, list(stage = "decision", outcome = "recorded",
      reason_code = "strategy_intent", reasons = hd_intent[it]))
    sz <- p[hd_sizing[p]]
    if (length(sz)) add(lay$pre0[sz] + as.integer(!is.na(hd_intent[sz])) + 1L, sz, list(stage = "sizing",
      outcome = "unavailable", reason_code = "sizing_intent_unavailable", reasons = "raw_quantity_targets"))
    sr <- rows_in(lay$off$sz, a, b)
    if (length(sr)) {
      sp <- szr$pulse[sr]
      within <- sr - lay$off$sz[sp]
      add(lay$pre0[sp] + as.integer(!is.na(hd_intent[sp])) + within, sp, list(instrument_id = szr$id[sr],
        stage = "sizing", outcome = "recorded", reason_code = szr$reason[sr], reasons = szr$reasons[sr],
        target = szr$target[sr], quantity = szr$quantity[sr], price = szr$price[sr],
        target_before_risk = szr$requested[sr], position_before = szr$before[sr]))
    }
    r <- rows_in(lay$off$dr, a, b)
    if (length(r)) {
      dp <- dr$pulse[r]
      dk <- dr$k[r]
      mf <- if (is.null(marks_state$state)) c(list(mark = bars$close[cbind(dk, pulse_cols[dp])]), ledgr_marks_current) else
        list(mark = dr$mark[r], source = dr$source[r], age = dr$age[r], reason = dr$reason[r], reasons = dr$reasons[r])
      add(lay$dec0[dp] + dk, dp, list(instrument_id = ids[ledgr_facts_rpos(facts_state, dk, dp)], stage = "decision", outcome = "recorded",
        reason_code = mf$reason, reasons = mf$reasons, target = dr$target[r],
        quantity = dr$position[r], price = mf$mark, mark_source = mf$source,
        mark_age = mf$age, target_before_risk = dr$target[r], target_after_risk = dr$target_after[r],
        position_before = dr$position[r], position_after = dr$position[r]))
    }
    xr <- marks_state$xr
    xx <- rows_in(lay$off$xr, a, b)
    if (length(xx)) add(ledgr_marks_part_seq(xr$pulse[xx], xr$part[xx], lay), xr$pulse[xx], lapply(xr[-(1:2)], `[`, xx))
    rr <- rows_in(lay$off$rj, a, b)
    if (length(rr)) {
      rp <- rj$pulse[rr]
      within <- rr - lay$off$rj[rp]
      add(lay$rej0[rp] + within, rp, list(instrument_id = ids[rj$pos[rr]], stage = "execution", outcome = "no_fill",
        reason_code = rj$primary[rr], reasons = rj$reasons[rr], target = rj$target[rr], quantity = rj$position[rr],
        price = rj$resolved_price[rr], execution_ts_utc = rj$exec_ts[rr], target_before_risk = rj$strategy_target[rr],
        target_after_risk = rj$target[rr], position_before = rj$position[rr], position_after = rj$position[rr]))
    }
    fr <- rows_in(lay$off$fl, a, b)
    xf <- fr[!fl$clean[fr]]
    if (length(xf)) {
      fp <- fl$pulse[xf]
      add(lay$fill0[fp] + xf - hd_fill_start[fp], fp, list(instrument_id = ids[fl$pos[xf]],
        stage = "execution", outcome = "filled", reason_code = fl$info[xf], reasons = fl$infos[xf],
        target = fl$target[xf], quantity = fl$qty[xf], price = fl$price[xf], execution_ts_utc = fl$exec_ts[xf],
        event_seq = fl$evseq[xf], target_before_risk = fl$strategy_target[xf],
        target_after_risk = fl$target[xf], position_before = fl$position_before[xf],
        position_after = fl$planned_position_after[xf]))
    }
    rc <- p[hd_has_recon[p]]
    if (length(rc)) add(lay$fill0[rc] + hd_nfill[rc] + 1L, rc, list(
      stage = "reconciliation", outcome = "reconciled", reason_code = "affordability_reconciled",
      reasons = "affordability_reconciled", cash_before = hd_recon[rc, 2L],
      virtual_final_cash = hd_recon[rc, 6L], recorded_final_cash = hd_recon[rc, 5L],
      intended_gross_exposure = hd_recon[rc, 3L], post_risk_gross_exposure = hd_recon[rc, 4L],
      actual_gross_exposure = hd_recon[rc, 1L], exposure_basis = "decision_mark_gross"))
    st <- p[hd_stop_detail[p]]
    if (length(st)) add(lay$fill0[st] + hd_nfill[st] + 1L, st, list(stage = "affordability", outcome = "stopped",
      reason_code = "affordability_reconciliation_failed", reasons = "affordability_reconciliation_failed",
      cash_before = hd_recon[st, 2L], virtual_final_cash = hd_recon[st, 6L], recorded_final_cash = hd_recon[st, 5L]))
    explicit <- loop_explicit_block(parts)
    # The sink's keep rule. A memory sink (no codec) never keeps a
    # current-close decision row or a fill row, so holds and clean fills are
    # not built for it.
    if (!is.null(keep_fn)) explicit <- loop_keep(explicit)
    implicit <- pulses <- anchors <- NULL
    if (can_encode) {
      # Clean fills: one certified pair per fill, in fill order.
      cf <- fr[fl$clean[fr]]
      fk <- fl$k[cf]
      fpl <- fl$pulse[cf]
      rq <- fl$pos[cf]
      m <- length(cf)
      implicit <- list(
        n = m,
        run_id = rep_len(as.character(run_id), m),
        decision_seq = as.integer(lay$dec0[fpl] + fk),
        execution_seq = as.integer(lay$fill0[fpl] + cf - hd_fill_start[fpl]),
        decision_order = as.numeric((fk - 1) * n + rq),   # (ordinal - 1) x axis size + run position
        ts_utc = ts_num[fpl],
        instrument_id = ids[rq],
        target = fl$target[cf],
        position_before = fl$position_before[cf],
        decision_price = bars$close[cbind(rq, pulse_cols[fpl])],
        decision_mark_source = rep_len("current_close", m),
        decision_mark_age = rep_len(0L, m),
        fill_quantity = fl$qty[cf],
        fill_price = fl$price[cf],
        execution_ts_utc = fl$exec_ts[cf],
        event_seq = fl$evseq[cf],
        position_after = fl$planned_position_after[cf]
      )
      # One header per pulse with instrument decisions: the sequence before
      # its first decision, its cells, and its clean holds, which are not
      # stored: every cell that is neither an explicit decision, a clean
      # fill nor a rejection (a cell is a context ordinal on a pulse).
      width <- b - a + 1L
      taken <- c((dr$pulse[r] - a) * n + dr$k[r], (fpl - a) * n + fk, (rj$pulse[rr] - a) * n + rj$k[rr])
      taken <- tabulate((unique(taken) - 1L) %/% n + 1L, width)
      block <- lay$ndec[p] > 0L
      holds <- ifelse(block & !hd_all_explicit[p], lay$nctx[p] - taken, 0L)
      hp <- p[block]
      if (any(holds < 0L) || any(!block & !hd_all_explicit[p] & lay$nctx[p] > 0L) || any(hd_member[hp] == 0L)) {
        rlang::abort("A pulse's decision cells do not account for its stored decisions.", class = "ledgr_internal_error")
      }
      pulses <- list(
        run_id = rep_len(as.character(run_id), length(hp)),
        ts_utc = ts_num[hp],
        base_seq = as.integer(lay$dec0[hp]),
        cells = as.integer(lay$ndec[hp]),
        holds = as.integer(holds[block]),
        member_digest = member_digests[hd_member[hp]]
      )
      # Position anchors of a..b, copied from the exact owner: the net each
      # P1 settlement installed (its last position-affecting event on the
      # instrument and pulse) and the book net after a pulse's fills. One
      # anchor per instrument, pulse and phase, a final zero included.
      t <- rows_in(lay$off$mv, a, b)
      mv <- facts_state$mv
      t <- t[!duplicated((mv$pulse[t] - a) * n + mv$pos[t], fromLast = TRUE)]
      pf <- fr[fl$position_delta[fr] != 0]
      pf <- pf[!duplicated((fl$pulse[pf] - a) * n + fl$pos[pf], fromLast = TRUE)]
      anchors <- list(
        run_id = rep_len(as.character(run_id), length(t) + length(pf)),
        instrument_id = ids[c(mv$pos[t], fl$pos[pf])],
        ts_utc = ts_num[c(mv$pulse[t], fl$pulse[pf])],
        phase = rep.int(c(1L, 4L), c(length(t), length(pf))),
        net = c(mv$net[t], fl$net_after[pf]),
        event_seq = as.integer(c(mv$evseq[t], fl$evseq[pf]))
      )
    }
    list(explicit = explicit, implicit = implicit, pulses = pulses, anchors = anchors, fill_rows = fr)
  }
  loop_keep <- function(block) {
    if (length(block$diagnostic_seq) == 0L) return(block)
    k <- keep_fn(block, length(block$diagnostic_seq))
    lapply(block, function(v) v[k])
  }
  names_out <- names(ledgr_availability_diagnostic_columns(0L))   # the explicit block's schema names, once
  loop_explicit_block <- function(parts) {
    if (length(parts) == 0L) {
      out <- ledgr_availability_diagnostic_columns(0L)
      return(out)
    }
    m <- vapply(parts, function(x) length(x$seq), integer(1))
    total <- sum(m)
    seq <- unlist(lapply(parts, `[[`, "seq"), use.names = FALSE)
    pulse <- unlist(lapply(parts, `[[`, "pulse"), use.names = FALSE)
    defaults <- .ledgr_diagnostic_defaults
    field <- function(name) {
      pieces <- lapply(seq_along(parts), function(j) {
        v <- parts[[j]][[name]]
        if (is.null(v)) v <- if (identical(name, "decision_ts_utc")) ts_num[parts[[j]]$pulse] else defaults[[name]]
        rep_len(v, m[[j]])
      })
      unlist(pieces, use.names = FALSE)
    }
    ord <- order(seq, method = "radix")
    col <- function(name, type) {
      v <- field(name)[ord]
      switch(type, character = as.character(v), integer = as.integer(v), double = as.numeric(v),
             logical = as.logical(v))
    }
    st <- .ledgr_diagnostic_storage
    out <- list(
      run_id = rep_len(as.character(run_id), total),
      diagnostic_seq = as.integer(seq[ord]),
      ts_utc = .POSIXct(ts_num[pulse[ord]], tz = "UTC"))
    for (name in setdiff(names_out, c("run_id", "diagnostic_seq", "ts_utc"))) {
      v <- col(name, st[[name]])
      if (name %in% .ledgr_diagnostic_epoch_fields) v <- .POSIXct(v, tz = "UTC")
      out[[name]] <- v
    }
    out   # built in schema order
  }
  loop_start <- ledgr_time_now()
  fold_error <- tryCatch({
    output_handler$run_transaction(run_loop)
    NULL
  }, error = function(e) e)
  if (!is.null(fold_error)) {
    if (is.function(output_handler$write_exception_diagnostic)) {
      reason <- as.character(fold_error$reason %||% "")
      if (!nzchar(reason)) reason <- "fold_exception"
      diagnostic <- ledgr_availability_diagnostic_row(run_id = run_id, diagnostic_seq = 1L, ts_utc = .POSIXct(live$cur_ts, tz = "UTC"),
        stage = live$cur_stage, outcome = "error", reason_code = reason,
        condition_class = class(fold_error), message = conditionMessage(fold_error))
      try(output_handler$write_exception_diagnostic(diagnostic), silent = TRUE)
    }
    rlang::cnd_signal(fold_error)
  }
  telemetry$t_loop <- ledgr_time_elapsed(loop_start, ledgr_time_now())
  telemetry$telemetry_samples <- as.integer(telemetry$telemetry_samples %||% 0L)
  # The fold's own equity record: its assertions run in debug only (LR-17).
  equity <- list(ts = eq$ts[seq_len(n_eq)], cash = eq$cash[seq_len(n_eq)],
    positions_value = eq$positions_value[seq_len(n_eq)], realized_pnl = eq$realized_pnl[seq_len(n_eq)],
    cost_basis = eq$cost_basis[seq_len(n_eq)], n = n_eq)
  if (.ledgr_debug) equity <- ledgr_carrier_new(equity, "equity", NA_integer_)
  list(
    status = status,
    processed = processed,
    full_run = full_run,
    telemetry = telemetry,
    state = list(cash = cash, positions = stats::setNames(pos, ids), lot_state = book),
    strategy_state = ledgr_strategy_state_view(strategy_state),
    next_event_seq = event_seq,
    equity_facts = equity
  )
}
# --- the hashed frame (interface Section 19.12) -----------------------------
#
# Why. R searches an ordinary function frame name by name. The envelope's
# frame holds about 140 names, and every lookup that passes them (base and
# package functions, the fold helpers, state the stage closures read) costs
# about 1 us per name per pulse. A hashed environment finds a name directly.
# Evaluating the envelope's compiled body in one saved 40-47 us per pulse on
# the comparison shapes with identical results (dev/spikes/hashed_frame).
#
# Form. With debug off ledgr_fold_envelope() evaluates ledgr_fold_envelope_code,
# the plain function's body compiled once when the package is installed, in a
# hashed child of its own call frame (so `execution` and `output_handler`
# resolve as arguments). With debug on it calls ledgr_fold_envelope_plain()
# itself, the path debug() can step through (seed v3 Section 8.4).
#
# Inside the evaluated body, on.exit() is registered on the eval context and
# runs when that context exits, normally or during unwinding; return() exits
# that eval context, and the wrapper returns its value. Do not use missing(),
# sys.call(), sys.function(), match.call(), nargs() or parent.frame() directly
# at the body's top level. Ordinary calls and lexical <<- updates from nested
# stage closures retain their intended state semantics. A nested function
# still has its own function frame, but code inspecting its caller, including
# a helper called from the body's top level, can observe the hashed
# environment and eval frames. Top-level stop() and rlang::abort() can
# consequently record a different condition call; rlang backtraces and caller
# environments are not identical. Audit any value that retains a call or
# environment before treating it as a compared or persisted result.
#
# Debugging. Set LEDGR_INTERNAL_DEBUG=1 before ledgr loads, then debug() or
# debugonce() on ledgr_fold_envelope_plain. With debug off, traceback() shows
# two eval() lines between ledgr_fold_envelope and the stage, and recover()
# can still open the hashed frame and read its state.
#
# Pattern and caveats: inst/design/manual/optimization_coding_style.qmd, "The
# hashed-frame pattern".
# The body is compiled for a local frame below the namespace, as it runs: the
# seat evaluates it in a hashed frame below its own frame. Compiled against
# the namespace itself, the body's locals would count as namespace variables,
# and a call to one (schedule_query, a closure) sends the compiler through
# the namespace imports, which fails under pkgload::load_all().
ledgr_fold_envelope_compile <- function(b) {
  compiler::compile(b, env = new.env(parent = environment(ledgr_fold_envelope_plain)))
}
ledgr_fold_envelope_code <- ledgr_fold_envelope_compile(body(ledgr_fold_envelope_plain))
ledgr_fold_envelope <- function(execution, output_handler) {
  if (.ledgr_debug) return(ledgr_fold_envelope_plain(execution, output_handler))
  eval(ledgr_fold_envelope_code, new.env(hash = TRUE, parent = environment()))
}
