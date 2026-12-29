# Prepared availability provider promoted from the reviewed provider spike.
# It is the production default while the temporary two-arm seam remains for
# the Batch 4 parity gate.
#
# Canonical sparse facts remain the durable input. The build step compiles them
# once, before the fold, into instrument-indexed primitive vectors plus monotone
# change cursors:
#   - membership: headers in the resolver's processing order with eligibility
#     times, per-header member index sets, and interval assertions as flat
#     start/end/member vectors; the eligible-header cursor only advances;
#   - trading status, lifetime, and terminal event: per-instrument piecewise
#     constant segments (flat boundary and code vectors in CSR layout) whose
#     values were resolved with the production rules at compile time; one
#     cursor per instrument advances vectorised, and a cutoff below the previous
#     one re-seeks every cursor, so answers never depend on query order.
# No fact data frame is filtered, sorted, split, or subset per instrument and
# pulse; the returned views keep the current list shape, names, types, and
# order. Everything outside the closures (facts tables, history, identity,
# sessions, valuation policy, provider version) is unchanged.

ledgr_availability_prepared_seconds <- function(x) as.numeric(as.POSIXct(x, tz = "UTC"))

ledgr_membership_advance_prepared_header <- function(state,
                                                      header,
                                                      headers,
                                                      header_complete,
                                                      header_knowledge,
                                                      set_index,
                                                      key) {
  if (isTRUE(header_complete[[header]]) &&
      header > state$latest_complete) {
    state$latest_complete <- header
  }
  selected_rows <- set_index$by_header[[header]]
  if (length(selected_rows) == 0L) return(invisible(NULL))
  selected_rows <- selected_rows[
    !duplicated(set_index$rows$instrument_id[selected_rows])
  ]
  selected <- match(
    as.character(set_index$rows$instrument_id[selected_rows]), key
  )
  keep <- !is.na(selected) & header > state$member_header[selected]
  if (!any(keep)) return(invisible(NULL))
  selected <- selected[keep]
  selected_rows <- selected_rows[keep]
  state$member_header[selected] <- header
  state$member_row[selected] <- selected_rows
  state$member_knowledge[selected] <- header_knowledge[[header]]
  invisible(NULL)
}

ledgr_availability_prepared_membership_plan <- function(data, universe_id, key) {
  headers <- data$membership_sets
  headers <- headers[as.character(headers$universe_id) == universe_id, , drop = FALSE]
  rows <- data$membership
  rows <- rows[as.character(rows$universe_id) == universe_id, , drop = FALSE]
  headers <- headers[order(headers$effective_from, headers$knowledge_time, headers$set_id, method = "radix"), , drop = FALSE]
  n_headers <- nrow(headers)
  h_effective <- ledgr_availability_prepared_seconds(headers$effective_from)
  h_knowledge <- ledgr_availability_prepared_seconds(headers$knowledge_time)
  h_from <- pmax(h_effective, h_knowledge)
  h_from[is.na(h_from)] <- Inf
  h_complete <- !is.na(headers$complete) & as.logical(headers$complete)
  set_index <- ledgr_membership_index_set_rows(
    rows,
    universe_id,
    headers$set_id
  )
  elig_order <- order(h_from)
  elig_times <- h_from[elig_order]

  interval <- rows[is.na(rows$set_id), , drop = FALSE]
  interval <- interval[order(interval$effective_from, interval$knowledge_time, interval$fact_id, method = "radix"), , drop = FALSE]
  iv_effective <- ledgr_availability_prepared_seconds(interval$effective_from)
  iv_knowledge <- ledgr_availability_prepared_seconds(interval$knowledge_time)
  iv_start <- pmax(iv_effective, iv_knowledge)
  iv_start[is.na(iv_start)] <- Inf
  iv_end <- ledgr_availability_prepared_seconds(interval$effective_to)
  iv_end[is.na(iv_end)] <- Inf
  iv_member <- !is.na(interval$member) & as.logical(interval$member)
  iv_idx <- match(as.character(interval$instrument_id), key)
  n_interval <- nrow(interval)
  # The cursor and its attached resolver read only these columns; clocks,
  # states and provenance are compiled into the vectors above, so the plan
  # every run, sweep and staged worker holds keeps no other fact column
  # (audit F03).
  set_index$rows <- set_index$rows[c("instrument_id", "fact_id")]
  headers <- headers["set_id"]
  interval <- interval["fact_id"]

  list(
    key = key,
    headers = headers,
    header_from = h_from,
    header_complete = h_complete,
    header_effective = h_effective,
    header_knowledge = h_knowledge,
    set_index = set_index,
    eligibility_order = elig_order,
    eligibility_times = elig_times,
    interval = interval,
    interval_start = iv_start,
    interval_end = iv_end,
    interval_knowledge = iv_knowledge,
    interval_member = iv_member,
    interval_index = iv_idx,
    n_headers = n_headers,
    n_interval = n_interval
  )
}

ledgr_availability_prepared_membership_from_plan <- function(plan) {
  key <- plan$key
  headers <- plan$headers
  h_complete <- plan$header_complete
  h_effective <- plan$header_effective
  h_knowledge <- plan$header_knowledge
  set_index <- plan$set_index
  elig_order <- plan$eligibility_order
  elig_times <- plan$eligibility_times
  interval <- plan$interval
  iv_start <- plan$interval_start
  iv_end <- plan$interval_end
  iv_knowledge <- plan$interval_knowledge
  iv_member <- plan$interval_member
  iv_idx <- plan$interval_index
  n_headers <- plan$n_headers
  n_interval <- plan$n_interval

  n_key <- length(key)
  eligible_count <- 0L
  last_cutoff <- NA_real_
  header_state <- new.env(parent = emptyenv())
  header_state$latest_complete <- 0L
  header_state$member_header <- integer(n_key)
  header_state$member_row <- integer(n_key)
  header_state$member_knowledge <- rep(-Inf, n_key)

  # Header-derived planes change only when a header becomes eligible or the
  # cursor rewinds. Cache them between those events so a pulse that admits no
  # new header does no per-instrument work beyond the interval overlay.
  cached_known <- logical(n_key)
  cached_member <- logical(n_key)
  cached_detail <- NULL

  # Attribution cites by clock group: the declarations that share both clocks.
  # A run asks for positions and members only, so the two indexes below are
  # built on the first detail request that needs them, from the numeric
  # clocks, and hold integers only.
  #
  # Headers are in clock order, so a clock group is a run of headers: each
  # header's group and each group's first and last header.
  groups <- NULL
  clock_groups <- function() {
    if (is.null(groups)) {
      same <- h_effective[-1L] == h_effective[-n_headers] & h_knowledge[-1L] == h_knowledge[-n_headers]
      starts <- c(TRUE, !(same %in% TRUE))
      first <- which(starts)
      groups <<- list(of_header = cumsum(starts), first = first, last = c(first[-1L] - 1L, n_headers))
    }
    groups
  }
  # The set rows by cell, where a cell is one clock group and one instrument.
  cells <- NULL
  group_cells <- function() {
    if (is.null(cells)) {
      position <- match(as.character(set_index$rows$instrument_id), key)
      header <- integer(length(position))
      header[unlist(set_index$by_header, use.names = FALSE)] <-
        rep(seq_len(n_headers), lengths(set_index$by_header))
      pair <- clock_groups()$of_header[header] * (n_key + 1) + position
      by <- order(pair, na.last = NA)
      first <- which(c(TRUE, pair[by][-1L] != pair[by][-length(by)]))
      size <- diff(c(first, length(by) + 1L))
      of_row <- integer(length(position))
      of_row[by] <- rep(seq_along(first), size)
      cells <<- list(of_row = of_row, rows = by, header = header, start = first, size = size)
    }
    cells
  }
  # The evidence text of the members whose winning set rows are `rows`: each
  # cites its cell, collapsed here, where the citations become text.
  member_citations <- function(rows) {
    cell <- group_cells()
    wanted <- cell$of_row[rows]
    size <- cell$size[wanted]
    cited <- cell$rows[sequence(size, cell$start[wanted])]
    citations <- ledgr_membership_citations(
      rep(seq_along(wanted), size),
      headers$set_id[cell$header[cited]],
      set_index$rows$fact_id[cited]
    )
    vapply(split(citations$id, citations$cell), paste, character(1), collapse = "|", USE.NAMES = FALSE)
  }

  reset_headers <- function() {
    eligible_count <<- 0L
    header_state$latest_complete <- 0L
    header_state$member_header[] <- 0L
    header_state$member_row[] <- 0L
    header_state$member_knowledge[] <- -Inf
    cached_known[] <<- FALSE
    cached_member[] <<- FALSE
    cached_detail <<- NULL
  }

  advance_headers <- function(cutoff) {
    if (is.na(last_cutoff) || cutoff < last_cutoff) {
      reset_headers()
    }
    last_cutoff <<- cutoff
    target_count <- findInterval(cutoff, elig_times)
    if (target_count <= eligible_count) return(invisible(NULL))
    for (position in seq.int(eligible_count + 1L, target_count)) {
      ledgr_membership_advance_prepared_header(
        header_state,
        elig_order[[position]],
        headers,
        h_complete,
        h_knowledge,
        set_index,
        key
      )
    }
    eligible_count <<- target_count
    latest_complete <- header_state$latest_complete
    member_header <- header_state$member_header
    cached_member <<- member_header > 0L & member_header >= latest_complete
    cached_known <<- member_header > 0L | latest_complete > 0L
    cached_detail <<- NULL
    invisible(NULL)
  }

  header_detail <- function() {
    if (!is.null(cached_detail)) return(cached_detail)
    latest_complete <- header_state$latest_complete
    known <- cached_known
    member <- cached_member
    reason <- rep("", n_key)
    reason[known & !member] <- "omitted_from_complete_set"
    reason[member] <- "member_asserted"
    winner <- rep("", n_key)
    selected_knowledge <- rep(-Inf, n_key)
    if (latest_complete > 0L) {
      # An omission cites every complete declaration of the latest complete
      # clock group: only that group's span of headers is read, and headers
      # are in byte order within it.
      omitted <- known & !member
      if (any(omitted)) {
        group <- clock_groups()
        winning <- group$of_header[[latest_complete]]
        span <- group$first[[winning]]:group$last[[winning]]
        winner[omitted] <- paste0("set:", headers$set_id[span[h_complete[span]]], collapse = "|")
      }
      selected_knowledge[omitted] <- h_knowledge[[latest_complete]]
    }
    if (any(member)) {
      winner[member] <- member_citations(header_state$member_row[member])
      selected_knowledge[member] <- header_state$member_knowledge[member]
    }
    cached_detail <<- list(
      reason = reason,
      winner = winner,
      knowledge = selected_knowledge
    )
    cached_detail
  }

  interval_applicable <- function(cutoff) {
    if (n_interval == 0L) return(integer())
    applicable <- which(iv_start <= cutoff & cutoff < iv_end)
    if (length(applicable) == 0L) return(integer())
    applicable <- applicable[!duplicated(iv_idx[applicable], fromLast = TRUE)]
    applicable[!is.na(iv_idx[applicable])]
  }

  prepared_resolve_at <- function(cutoff) {
    advance_headers(cutoff)
    detail <- header_detail()
    known <- cached_known
    state <- cached_member
    reason <- detail$reason
    winner <- detail$winner
    selected_knowledge <- detail$knowledge
    applicable <- interval_applicable(cutoff)
    if (length(applicable) > 0L) {
      selected <- iv_idx[applicable]
      known[selected] <- TRUE
      state[selected] <- iv_member[applicable]
      reason[selected] <- ifelse(
        iv_member[applicable], "member_asserted", "nonmember_asserted"
      )
      winner[selected] <- paste0(
        "fact:", as.character(interval$fact_id[applicable])
      )
      selected_knowledge[selected] <- iv_knowledge[applicable]
    }
    list(
      known = known,
      member = state,
      reason = reason,
      winner = winner,
      knowledge = selected_knowledge
    )
  }
  # The members' key positions at a cutoff; the members are those keys.
  prepared_positions_at <- function(cutoff) {
    advance_headers(cutoff)
    known <- cached_known
    member <- cached_member
    applicable <- interval_applicable(cutoff)
    if (length(applicable) > 0L) {
      selected <- iv_idx[applicable]
      known[selected] <- TRUE
      member[selected] <- iv_member[applicable]
    }
    which(known & member)
  }
  prepared_members_at <- function(cutoff) key[prepared_positions_at(cutoff)]
  attr(prepared_members_at, "resolve") <- prepared_resolve_at
  attr(prepared_members_at, "positions") <- prepared_positions_at
  prepared_members_at
}

ledgr_availability_prepared_membership <- function(data, universe_id, key) {
  ledgr_availability_prepared_membership_from_plan(
    ledgr_availability_prepared_membership_plan(data, universe_id, key)
  )
}

# Piecewise-constant segments per instrument for one fact family. `resolve`
# receives the row indices applicable at a segment start and returns the code
# vector (one code per output plane) that the production rule assigns there.
ledgr_availability_prepared_segments <- function(rows, key, n_planes, default_codes, resolve) {
  n_key <- length(key)
  inst <- match(as.character(rows$instrument_id), key)
  effective_start <- ledgr_availability_prepared_seconds(rows$effective_from)
  knowledge_start <- ledgr_availability_prepared_seconds(rows$knowledge_time)
  effective_start[is.na(effective_start)] <- Inf
  knowledge_start[is.na(knowledge_start)] <- Inf
  end <- ledgr_availability_prepared_seconds(rows$effective_to)
  end[is.na(end)] <- Inf
  by_inst <- split(seq_len(nrow(rows)), factor(inst, levels = seq_len(n_key)))
  bound <- vector("list", n_key)
  codes <- vector("list", n_key)
  for (i in seq_len(n_key)) {
    r <- by_inst[[i]]
    b <- sort(unique(c(effective_start[r], knowledge_start[r], end[r])))
    b <- b[is.finite(b)]
    seg_codes <- matrix(default_codes, nrow = n_planes, ncol = length(b) + 1L)
    for (j in seq_along(b)) {
      t <- b[[j]]
      applicable <- r[
        effective_start[r] <= t & knowledge_start[r] <= t & t < end[r]
      ]
      if (length(applicable) > 0L) seg_codes[, j + 1L] <- resolve(applicable)
    }
    bound[[i]] <- c(-Inf, b)
    codes[[i]] <- seg_codes
  }
  cnt <- lengths(bound)
  off <- cumsum(c(1L, cnt[-n_key]))
  list(
    off = as.integer(off), cnt = as.integer(cnt), bound = unlist(bound, use.names = FALSE),
    codes = do.call(cbind, codes), n_key = n_key,
    effective_start = effective_start,
    knowledge_start = knowledge_start
  )
}

# A cursor over one segment table: vectorised advance for non-decreasing
# cutoffs, vectorised re-seek otherwise.
ledgr_availability_prepared_cursor <- function(segments) {
  off <- segments$off
  cnt <- segments$cnt
  bound <- segments$bound
  codes <- segments$codes
  limit <- off + cnt
  cur <- off
  last_cutoff <- NA_real_
  # The earliest boundary no cursor has passed (Inf when none is left),
  # recomputed after every re-seek and every advancing scan. A later cutoff
  # strictly below it moves no cursor, so its scan is skipped; debug compares
  # the cursor and readable codes with a full scan from the pre-seek cursor.
  next_bound <- -Inf
  unread <- function() {
    nxt <- cur + 1L
    can <- nxt < limit
    next_bound <<- if (any(can)) min(bound[nxt[can]]) else Inf
  }
  prepared_seek <- function(cutoff) {
    if (.ledgr_debug) cur_before <- cur
    if (is.na(last_cutoff) || cutoff < last_cutoff) {
      le <- bound <= cutoff
      cs <- c(0L, cumsum(le))
      cur <<- off + (cs[limit] - cs[off]) - 1L
      unread()
    } else if (cutoff > last_cutoff && cutoff >= next_bound) {
      repeat {
        nxt <- cur + 1L
        can <- nxt < limit
        adv <- can
        adv[can] <- bound[nxt[can]] <= cutoff
        if (!any(adv)) break
        cur[adv] <<- nxt[adv]
      }
      unread()
    } else if (.ledgr_debug && cutoff > last_cutoff) {
      expected <- cur_before
      repeat {
        nxt <- expected + 1L
        can <- nxt < limit
        adv <- can
        adv[can] <- bound[nxt[can]] <= cutoff
        if (!any(adv)) break
        expected[adv] <- nxt[adv]
      }
      if (!identical(cur, expected) ||
          (length(cur) > 0L && !identical(codes[, cur, drop = FALSE], codes[, expected, drop = FALSE]))) {
        rlang::abort("A skipped cursor seek would have advanced a cursor.", class = "ledgr_internal_error")
      }
    }
    last_cutoff <<- cutoff
    invisible(NULL)
  }
  prepared_read <- function(plane, idx) codes[plane, cur[idx]]
  list(seek = prepared_seek, read = prepared_read)
}

ledgr_availability_provider_prepare <- function(data, config) {
  family_order <- c("membership", "sessions", "trading_status", "lifetime")
  families <- family_order[family_order %in% as.character(data$families$family)]
  universe_rule <- config$availability$universe_rule
  if (!is.null(universe_rule)) class(universe_rule) <- c("ledgr_universe_rule", "list")
  status_declared <- "trading_status" %in% families
  lifetime_declared <- "lifetime" %in% families
  fixed_ids <- as.character(config$universe$instrument_ids)
  has_status <- is.data.frame(data$status) && nrow(data$status) > 0L
  has_lifetime <- is.data.frame(data$lifetime) && nrow(data$lifetime) > 0L
  key <- ledgr_availability_stable_ids(c(
    fixed_ids,
    if (is.data.frame(data$membership) && nrow(data$membership) > 0L) as.character(data$membership$instrument_id),
    if (has_status) as.character(data$status$instrument_id),
    if (has_lifetime) as.character(data$lifetime$instrument_id)
  ))

  membership_plan <- if (is.null(universe_rule)) {
    NULL
  } else {
    ledgr_availability_prepared_membership_plan(
      data,
      as.character(universe_rule$universe_id),
      key
    )
  }

  status_levels <- c("unknown", "conflicting", "active", "halted", "quotation_only")
  status_segments <- NULL
  if (has_status) {
    rows <- data$status
    status_levels <- unique(c(status_levels, as.character(rows$status)))
    status_value <- as.character(rows$status)
    precedence <- as.integer(rows$precedence)
    fact_id <- as.character(rows$fact_id)
    supersedes <- as.character(rows$supersedes_fact_id)
    lineage <- ledgr_status_lineage(rows)
    resolve_status <- function(applicable) {
      answer <- ledgr_history_status_resolve_applicable(
        applicable,
        status_value,
        precedence,
        fact_id,
        lineage
      )
      match(answer$state, status_levels)
    }
    status_segments <- ledgr_availability_prepared_segments(
      rows, key, 1L, 1L, resolve_status
    )
  }

  lifetime_levels <- c("unknown", "known_active", "known_inactive")
  terminal_levels <- ""
  lifetime_fact_ids <- character()
  lifetime_segments <- NULL
  if (has_lifetime) {
    rows <- data$lifetime
    lifetime_levels <- unique(c(lifetime_levels, as.character(rows$assertion)))
    terminal <- as.character(rows$terminal_event)
    terminal[is.na(terminal)] <- ""
    terminal_levels <- unique(c("", terminal))
    lifetime_code <- match(as.character(rows$assertion), lifetime_levels)
    terminal_code <- match(terminal, terminal_levels)
    lifetime_fact_ids <- as.character(rows$fact_id %||% rep("", nrow(rows)))
    rank <- order(order(
      ledgr_availability_prepared_seconds(rows$effective_from),
      ledgr_availability_prepared_seconds(rows$knowledge_time),
      seq_len(nrow(rows))
    ))
    resolve_lifetime <- function(applicable) {
      answer <- ledgr_history_lifetime_resolve_applicable(
        applicable,
        as.character(rows$assertion),
        terminal,
        lifetime_fact_ids,
        rank
      )
      winner <- match(answer$winner, lifetime_fact_ids)
      c(
        match(answer$state, lifetime_levels),
        match(answer$terminal_event, terminal_levels),
        winner
      )
    }
    lifetime_segments <- ledgr_availability_prepared_segments(
      rows, key, 3L, c(1L, 1L, 0L), resolve_lifetime
    )
  }

  list(
    families = families,
    universe_rule = universe_rule,
    status_declared = status_declared,
    lifetime_declared = lifetime_declared,
    fixed_ids = fixed_ids,
    key = key,
    has_status = has_status,
    has_lifetime = has_lifetime,
    membership = membership_plan,
    status_segments = status_segments,
    status_levels = status_levels,
    lifetime_segments = lifetime_segments,
    lifetime_levels = lifetime_levels,
    terminal_levels = terminal_levels,
    lifetime_fact_ids = lifetime_fact_ids,
    sessions = data$sessions
  )
}

ledgr_availability_provider_from_plan <- function(plan,
                                                  config,
                                                  snapshot_hash,
                                                  sessions = plan$sessions,
                                                  history_substrate_version = NULL) {
  families <- plan$families
  status_declared <- plan$status_declared
  lifetime_declared <- plan$lifetime_declared
  fixed_ids <- plan$fixed_ids
  key <- plan$key
  has_status <- plan$has_status
  has_lifetime <- plan$has_lifetime
  status_levels <- plan$status_levels
  lifetime_levels <- plan$lifetime_levels
  terminal_levels <- plan$terminal_levels
  lifetime_fact_ids <- plan$lifetime_fact_ids
  members_at <- if (is.null(plan$membership)) {
    function(cutoff) fixed_ids
  } else {
    ledgr_availability_prepared_membership_from_plan(plan$membership)
  }
  # The members' key positions, in the members' order.
  fixed_positions <- match(fixed_ids, key)
  positions_at <- attr(members_at, "positions") %||% function(cutoff) fixed_positions
  status_cursor <- if (has_status) {
    ledgr_availability_prepared_cursor(plan$status_segments)
  } else {
    NULL
  }
  lifetime_cursor <- if (has_lifetime) {
    ledgr_availability_prepared_cursor(plan$lifetime_segments)
  } else {
    NULL
  }

  # The facts of `ids` at an epoch in seconds. `idx` are their key positions
  # when the caller already holds them (NA for an ID outside the key); with
  # debug on they are compared with the lookup they replace.
  facts_at <- function(seconds, ids, idx = NULL) {
    if (is.null(idx)) {
      idx <- match(as.character(ids), key)
    } else if (.ledgr_debug && !identical(idx, match(as.character(ids), key))) {
      rlang::abort("Carried key positions differ from the IDs' positions.", class = "ledgr_internal_error")
    }
    known <- !is.na(idx)
    status <- rep(if (has_status) "unknown" else "active", length(ids))
    lifetime <- rep("unknown", length(ids))
    terminal_event <- rep("", length(ids))
    lifetime_fact_id <- rep("", length(ids))
    if (has_status && any(known)) {
      status_cursor$seek(seconds)
      status[known] <- status_levels[status_cursor$read(1L, idx[known])]
    }
    if (has_lifetime && any(known)) {
      lifetime_cursor$seek(seconds)
      lifetime[known] <- lifetime_levels[lifetime_cursor$read(1L, idx[known])]
      terminal_event[known] <- terminal_levels[lifetime_cursor$read(2L, idx[known])]
      winner <- lifetime_cursor$read(3L, idx[known])
      won <- which(winner > 0L)
      fact <- character(length(winner))
      fact[won] <- lifetime_fact_ids[winner[won]]
      lifetime_fact_id[known] <- fact
    }
    list(
      status = stats::setNames(status, ids),
      lifetime = stats::setNames(lifetime, ids),
      terminal_event = stats::setNames(terminal_event, ids),
      lifetime_fact_id = stats::setNames(lifetime_fact_id, ids)
    )
  }
  prepared_facts <- function(cutoff, ids = config$universe$instrument_ids) {
    cutoff <- as.POSIXct(cutoff, tz = "UTC")
    c(facts_at(as.numeric(cutoff), ids), list(cutoff = cutoff))
  }

  # `held_only` is the internal projection of the held-valuation amendment
  # (Section 2.7): the complete ordered axis as always, with the lifetime and
  # terminal facts of the held instruments only, in axis order (`held_k` their
  # axis ordinals). Membership flags, trading status and restrictions are not
  # resolved. The default is the full view.
  decision_view <- function(cutoff, positions, held_only = FALSE) {
    seconds <- as.numeric(as.POSIXct(cutoff, tz = "UTC"))
    member_positions <- positions_at(seconds)
    members <- if (is.null(plan$membership)) fixed_ids else key[member_positions]
    held <- names(positions)[as.numeric(positions) != 0]
    # Held nonmembers, usually none; the stable-ID order drops duplicates.
    extra <- held[!held %in% members]
    held_nonmembers <- if (length(extra) > 0L) ledgr_availability_stable_ids(extra) else character()
    axis <- unique(c(members, held_nonmembers))
    # When unique() dropped nothing, the axis is the members followed by the
    # held nonmembers, so its key positions and member flags are known.
    whole <- length(axis) == length(members) + length(held_nonmembers)
    axis_positions <- if (whole) c(member_positions, match(held_nonmembers, key))
    if (held_only) {
      held_k <- which(axis %in% held)
      resolved <- facts_at(seconds, axis[held_k], axis_positions[held_k])
      return(list(axis = axis, held_k = held_k, lifetime = resolved$lifetime,
                  terminal_event = resolved$terminal_event, lifetime_fact_id = resolved$lifetime_fact_id))
    }
    resolved <- facts_at(seconds, axis, axis_positions)
    member <- if (whole) rep(c(TRUE, FALSE), c(length(members), length(held_nonmembers))) else axis %in% members
    if (.ledgr_debug && !identical(member, axis %in% members)) {
      rlang::abort("The member-prefix flags differ from the axis membership.", class = "ledgr_internal_error")
    }
    restrictions <- ledgr_availability_restrictions(
      resolved$status,
      resolved$lifetime,
      status_declared,
      lifetime_declared
    )
    list(
      axis = axis,
      members = members,
      member = stats::setNames(member, axis),
      held = stats::setNames(axis %in% held, axis),
      target_restricted = restrictions$restricted,
      target_restriction_reason = restrictions$reason,
      target_restriction_reasons = restrictions$reasons,
      status = resolved$status,
      lifetime = resolved$lifetime,
      terminal_event = resolved$terminal_event,
      lifetime_fact_id = resolved$lifetime_fact_id
    )
  }

  execution_view <- function(cutoff, ids) {
    cutoff <- as.POSIXct(cutoff, tz = "UTC")
    seconds <- as.numeric(cutoff)
    resolved <- c(facts_at(seconds, ids), list(cutoff = cutoff))
    members <- members_at(seconds)
    restrictions <- ledgr_availability_restrictions(
      resolved$status,
      resolved$lifetime,
      status_declared,
      lifetime_declared
    )
    c(
      resolved,
      list(member = stats::setNames(ids %in% members, ids)),
      restrictions
    )
  }

  identity <- function() {
    out <- list(
      provider_version = ledgr_availability_provider_version(),
      execution_timing_version = config$availability$execution_timing_version %||% NULL,
      snapshot_hash = snapshot_hash,
      declared_families = families
    )
    if (!is.null(history_substrate_version)) {
      out$history_substrate_version <- as.integer(history_substrate_version)
    }
    out
  }

  structure(
    list(
      facts = prepared_facts,
      decision_view = decision_view,
      execution_view = execution_view,
      identity = identity,
      sessions = sessions,
      valuation_policy = config$availability$valuation_policy
    ),
    class = c("ledgr_availability_provider", "list")
  )
}

ledgr_availability_provider_build_prepared <- function(data,
                                                       config,
                                                       snapshot_hash) {
  ledgr_availability_provider_from_plan(
    ledgr_availability_provider_prepare(data, config),
    config,
    snapshot_hash
  )
}
