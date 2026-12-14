# Cut 43 (LDG-3340): the boundary map witnessed on one run, from its public
# reads. Sourced by run.R; its two tables are part of every run's record.
#
# The map (tickets.yml, cut 43, measured input (f)): a position changes at an
# opening posting (phase 0), at a disposition in P1 of its pulse (phase 1) or
# at a fill in P4 of its recording pulse (phase 4), and nowhere else; the
# position the trace shows after a boundary is the lot kernel's net, and
# before the first later event it is the configured opening position.
#
# boundaries: one row per instrument, pulse and phase that has such ledger
#   events, with the sum of their deltas, the net the lot kernel gives when
#   the instrument's events are replayed through it, and the position the
#   trace shows at the instrument's next decision.
# boundary_checks: counts over the run: the boundaries by phase, and those of
#   phase 1 and 4 with more than one ledger event. `unexplained_changes` is the number
#   of times a shown position changes between two decisions with no boundary
#   between them; `shown_differs_from_kernel` counts boundaries after the
#   opening whose shown position is not the kernel's net bit for bit;
#   `opening_differs_from_configuration` counts openings shown otherwise than
#   configured; `rule_refusals` counts boundaries the rounding rule of the
#   derivation would refuse when the shown positions are taken as anchors.

c43_boundaries <- function(bt, ledger, fills, diagnostics) {
  empty <- list(
    boundaries = data.frame(instrument_id = character(), pulse_ts_utc = as.POSIXct(character(), tz = "UTC"),
      phase = integer(), events = integer(), last_event_seq = integer(), delta_sum = numeric(), kernel_net = numeric(),
      shown_after = numeric(), stringsAsFactors = FALSE),
    boundary_checks = data.frame(boundaries = 0L, shown = 0L, openings = 0L, p1 = 0L, p4 = 0L, several_events_p1 = 0L,
      several_events_p4 = 0L, unexplained_changes = 0L, shown_differs_from_kernel = 0L,
      opening_differs_from_configuration = 0L, rule_refusals = 0L))
  need <- c("event_seq", "ts_utc", "event_type", "instrument_id", "price", "position_delta", "source")
  if (!all(need %in% names(ledger)) || !"diagnostic_seq" %in% names(diagnostics)) return(empty)
  ns <- asNamespace("ledgr")
  bits <- function(x) c43_bits(x)
  opening <- ledger$source %in% "opening_position"
  ev <- ledger[opening | ledger$event_type %in% c("FILL", "DISPOSITION"), need, drop = FALSE]
  ev <- ev[order(ev$event_seq), , drop = FALSE]
  if (!nrow(ev)) return(empty)
  # Phase and pulse. A fill belongs to P4 of the pulse that decided it: the
  # time of its execution row in the trace, found through the event sequence.
  # (The fills table's recording_pulse_ts_utc is the pulse the execution
  # falls in, one pulse later.)
  ev$phase <- ifelse(ev$source %in% "opening_position", 0L, ifelse(ev$event_type == "DISPOSITION", 1L, 4L))
  ev$pulse <- ev$ts_utc
  executed <- diagnostics[diagnostics$stage == "execution" & diagnostics$outcome == "filled" & !is.na(diagnostics$event_seq),
    c("event_seq", "ts_utc"), drop = FALSE]
  m <- match(ev$event_seq, executed$event_seq)
  if (any(ev$phase == 4L & is.na(m))) stop("a fill has no execution row in the trace")
  ev$pulse[ev$phase == 4L] <- executed$ts_utc[m[ev$phase == 4L]]
  # The position each instrument's decisions show, in sequence order.
  dec <- diagnostics[diagnostics$stage == "decision" & nzchar(diagnostics$instrument_id) & !is.na(diagnostics$position_before),
    c("diagnostic_seq", "ts_utc", "instrument_id", "position_before"), drop = FALSE]
  dec <- dec[order(dec$diagnostic_seq), , drop = FALSE]
  configured <- unlist(bt$config$opening$positions)
  parts <- list()
  unexplained <- 0L
  ev_rows <- split(seq_len(nrow(ev)), ev$instrument_id)
  dec_rows <- split(seq_len(nrow(dec)), dec$instrument_id)
  for (id in unique(ev$instrument_id)) {
    e <- ev[ev_rows[[id]], , drop = FALSE]
    d <- dec[if (is.null(dec_rows[[id]])) integer() else dec_rows[[id]], , drop = FALSE]
    # Replay through the lot kernel. A disposition takes the shown position.
    book <- ns$ledgr_lot_book(1L)
    net <- numeric(nrow(e))
    for (i in seq_len(nrow(e))) {
      delta <- e$position_delta[[i]]
      res <- if (e$phase[[i]] == 0L) {
        ns$ledgr_lot_opening(book, 1L, delta, e$price[[i]])
      } else if (e$phase[[i]] == 1L) {
        ns$ledgr_lot_disposition(book, 1L, if (delta < 0) -1L else 1L, abs(delta), e$price[[i]])
      } else {
        ns$ledgr_lot_fill(book, 1L, if (delta > 0) 1L else -1L, abs(delta), e$price[[i]], 0)
      }
      book <- res$book
      net[[i]] <- res$applied$position_after
    }
    key <- paste(format(e$pulse, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), e$phase)
    last <- !duplicated(key, fromLast = TRUE)
    b <- data.frame(instrument_id = id, pulse_ts_utc = e$pulse[last], phase = e$phase[last],
      events = as.integer(table(factor(key, levels = unique(key)))), last_event_seq = e$event_seq[last],
      delta_sum = as.numeric(tapply(e$position_delta, factor(key, levels = unique(key)), sum)),
      kernel_net = net[last], shown_after = NA_real_, stringsAsFactors = FALSE)
    # The first decision that can show a boundary: at its own pulse for
    # phases 0 and 1, at a later pulse for phase 4; and before the next
    # boundary's own first decision.
    first_seen <- vapply(seq_len(nrow(b)), function(i) {
      hit <- which(if (b$phase[[i]] == 4L) d$ts_utc > b$pulse_ts_utc[[i]] else d$ts_utc >= b$pulse_ts_utc[[i]])
      if (length(hit)) hit[[1L]] else NA_integer_
    }, integer(1L))
    for (i in seq_len(nrow(b))) {
      if (is.na(first_seen[[i]])) next
      if (i < nrow(b) && !is.na(first_seen[[i + 1L]]) && first_seen[[i + 1L]] <= first_seen[[i]]) next
      b$shown_after[[i]] <- d$position_before[[first_seen[[i]]]]
    }
    # A shown position that changes between two decisions needs a boundary
    # that the later decision is the first to show, or one hidden behind it.
    if (nrow(d) > 1L) {
      changed <- which(bits(d$position_before[-1L]) != bits(d$position_before[-nrow(d)])) + 1L
      unexplained <- unexplained + sum(!changed %in% first_seen)
    }
    parts[[length(parts) + 1L]] <- b
  }
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  shown <- !is.na(out$shown_after)
  open0 <- out$phase == 0L
  conf <- configured[out$instrument_id]
  # The rounding rule (derivation.md): chain over the boundaries after the
  # opening, opening postings counted with the first of them, start 0.
  eps <- 2^-52
  refusals <- 0L
  out_rows <- split(seq_len(nrow(out)), out$instrument_id)
  for (id in unique(out$instrument_id)) {
    r <- out[out_rows[[id]], , drop = FALSE]
    e <- ev[ev_rows[[id]], , drop = FALSE]
    prev <- 0
    h <- 0L
    scale <- 1
    carry_delta <- 0
    carry_abs <- 0
    key <- paste(format(e$pulse, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), e$phase)
    for (i in seq_len(nrow(r))) {
      mine <- key == paste(format(r$pulse_ts_utc[[i]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), r$phase[[i]])
      h <- h + sum(mine)
      carry_delta <- carry_delta + sum(e$position_delta[mine])
      carry_abs <- carry_abs + sum(abs(e$position_delta[mine]))
      if (r$phase[[i]] == 0L || is.na(r$shown_after[[i]])) next
      scale <- max(scale, abs(r$shown_after[[i]]), carry_abs)
      k <- 8 * (h + 1) * eps
      bound <- k / (1 - k) * scale
      err <- abs(r$shown_after[[i]] - (prev + carry_delta))
      if (!is.finite(err) || !is.finite(bound) || k > 2^-9 || err > bound) refusals <- refusals + 1L
      prev <- r$shown_after[[i]]
      carry_delta <- 0
      carry_abs <- 0
    }
  }
  list(boundaries = out, boundary_checks = data.frame(
    boundaries = nrow(out), shown = sum(shown), openings = sum(open0), p1 = sum(out$phase == 1L), p4 = sum(out$phase == 4L),
    several_events_p1 = sum(out$phase == 1L & out$events > 1L), several_events_p4 = sum(out$phase == 4L & out$events > 1L),
    unexplained_changes = unexplained,
    shown_differs_from_kernel = sum(shown & !open0 & bits(out$shown_after) != bits(out$kernel_net)),
    opening_differs_from_configuration = sum(shown & open0 & (is.na(conf) | bits(out$shown_after) != bits(conf))),
    rule_refusals = refusals))
}
