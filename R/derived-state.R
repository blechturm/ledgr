ledgr_recovery_input <- function(con, run_id) {
  row <- ledgr_run_source_row(con, run_id)
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("run_id not found in runs table: %s", run_id), class = "ledgr_invalid_args")
  }
  json <- row$config_json[[1L]]
  cfg <- if (ledgr_binding_text(json)) tryCatch(ledgr_json_read_config(json), error = function(e) NULL)
  if (!is.list(cfg) || !is.list(cfg$backtest) || !is.list(cfg$universe)) {
    rlang::abort("Reconstruction requires a stored run config.", class = "ledgr_invalid_run")
  }
  cash <- cfg$backtest$initial_cash
  ids <- cfg$universe$instrument_ids
  if (!is.numeric(cash) || length(cash) != 1L || !is.finite(cash) ||
      !is.character(ids) || !length(ids) || anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids)) {
    rlang::abort("Reconstruction requires finite initial cash and unique instrument IDs.", class = "ledgr_invalid_run")
  }
  list(record = ledgr_recorded_source(row, cfg), config = cfg, status = row$status[[1L]])
}

# Called only within the recovery transaction, after proof of the bound source.
ledgr_rebuild_derived_state <- function(con, run_id, input) {
  cfg <- input$config
  record <- input$record
  instrument_ids <- cfg$universe$instrument_ids
  initial_cash <- as.numeric(cfg$backtest$initial_cash)
  start_ts_utc <- cfg$backtest$start_ts_utc
  end_ts_utc <- cfg$backtest$end_ts_utc
  availability_active <- ledgr_availability_config_active(cfg)
  if (availability_active) {
    provider <- ledgr_availability_session_source(con, record$id)
  } else {
    # Carry windows can execute the final decision on the next bar. Include
    # that bar in the proven clock, never in the valued window or its marks.
    axis <- ledgr_pulse_timestamps(con, record$id, instrument_ids, start_ts_utc,
      cfg$backtest$final_execution_ts_utc %||% end_ts_utc)
    provider <- list(sessions = ledgr_bar_native_sessions(axis))
  }
  calendar <- ledgr_availability_run_calendar(
    provider, start_ts_utc, end_ts_utc, cfg$backtest$final_execution_ts_utc
  )
  completion <- ledgr_run_completion_validate(
    ledgr_run_completion_read(con, run_id, required = TRUE), run_id, calendar, input$status
  )
  terminal <- completion$intended_terminal_status[[1L]]
  if (input$status %in% c("DONE", "INCOMPLETE") && !identical(input$status, terminal)) {
    ledgr_run_terminal_evidence_abort("Run status disagrees with terminal completion evidence.")
  }
  pulses <- ledgr_run_equity_prefix_expected(calendar, completion$achieved_end_utc[[1L]])
  if (!length(pulses)) {
    rlang::abort("The run has no fully valued pulse to reconstruct.", class = "ledgr_invalid_run")
  }
  if (terminal == "INCOMPLETE") ledgr_run_completion_require_stop(con, completion, run_id)

  events <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT *
    FROM {run}ledger_events
    WHERE run_id = ?
    ORDER BY event_seq
    "),
    params = list(run_id)
  )

  start_iso <- ledgr_normalize_ts_utc(start_ts_utc)
  end_iso <- ledgr_normalize_ts_utc(end_ts_utc)
  start_ts <- as.POSIXct(start_iso, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  end_ts <- as.POSIXct(end_iso, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  if (is.na(start_ts) || is.na(end_ts)) {
    rlang::abort("runs.config_json includes invalid backtest timestamps.", class = "ledgr_invalid_run")
  }

  ids_sql <- paste(DBI::dbQuoteString(con, instrument_ids), collapse = ", ")
  if (availability_active) {
    # Marks come from history starting at the data start, as in the fold.
    history_pulses <- ledgr_availability_calendar(
      provider,
      ledgr_run_snapshot_history_start(con, cfg$data$snapshot_id),
      end_ts_utc
    )$pulses_posix
    marks <- ledgr_derived_state_availability_marks(
      con, ids_sql, instrument_ids, pulses, end_ts,
      snapshot_id = cfg$data$snapshot_id,
      history_pulses = history_pulses
    )
  } else {
    marks <- ledgr_derived_state_dense_close_map(con, ids_sql, instrument_ids, pulses, start_ts, end_ts, record$id)
  }

  # The rebuild covers events through its last pulse. An INCOMPLETE run can hold
  # a fill executed after its last fully valued pulse (disclosed as
  # last_executed_ts_utc) that no equity row values; the identities and the
  # returned state describe the valued prefix. A continued test window can
  # also execute its last decision after the last valued close.
  last_pulse <- as.numeric(as.POSIXct(pulses[[length(pulses)]], tz = "UTC"))
  events <- events[as.numeric(as.POSIXct(events$ts_utc, tz = "UTC")) <= last_pulse, , drop = FALSE]

  prepared <- ledgr_prepare_accounting_events(events, instrument_ids)
  replay <- ledgr_replay_accounting_events(prepared, initial_cash = initial_cash)
  event_at_pulse <- findInterval(
    as.numeric(as.POSIXct(pulses, tz = "UTC")),
    as.numeric(prepared$ts_utc)
  )

  cash_at <- rep(as.numeric(initial_cash), length(pulses))
  realized_at <- numeric(length(pulses))
  basis_at <- numeric(length(pulses))
  has_event <- event_at_pulse > 0L
  cash_at[has_event] <- replay$cash_after[event_at_pulse[has_event]]
  realized_at[has_event] <- replay$event_realized[event_at_pulse[has_event]]
  basis_at[has_event] <- replay$event_cost_basis[event_at_pulse[has_event]]

  positions_mat <- ledgr_accounting_positions_at_pulses(
    replay,
    pulses,
    instrument_ids
  )

  # Preserve run-axis summation order. Only unheld cells may lack a mark.
  held <- positions_mat != 0
  if (any(held & !is.finite(marks))) {
    rlang::abort("A held instrument has no finite close on a valued pulse.", class = "ledgr_invalid_run")
  }
  marks[!held] <- 0
  positions_value <- colSums(positions_mat * marks)
  eq_df <- data.frame(
    run_id = rep(run_id, length(pulses)), ts_utc = pulses,
    cash = cash_at, positions_value = positions_value, equity = cash_at + positions_value,
    realized_pnl = realized_at, unrealized_pnl = positions_value - basis_at,
    stringsAsFactors = FALSE
  )

  # Internal invariant checks (I1/I2 level).
  expected_cash <- as.numeric(initial_cash) + sum(prepared$cash_delta)
  if (!isTRUE(all.equal(eq_df$cash[[nrow(eq_df)]], expected_cash, tolerance = 1e-10))) {
    rlang::abort("Cash identity violated: cash != initial_cash + sum(cash_delta).", class = "ledgr_invariant_violation")
  }
  final_positions <- replay$positions
  valid_position <- !is.na(prepared$instrument_id) & nzchar(prepared$instrument_id)
  position_totals <- if (any(valid_position)) {
    tapply(
      prepared$position_delta[valid_position],
      prepared$instrument_id[valid_position],
      sum
    )
  } else {
    numeric()
  }
  if (length(position_totals) > 0) {
    for (id in names(position_totals)) {
      final_val <- if (!(id %in% names(final_positions))) 0 else as.numeric(final_positions[[id]])
      if (!isTRUE(all.equal(final_val, as.numeric(position_totals[[id]]), tolerance = 1e-10))) {
        rlang::abort("Position identity violated: positions != cumulative position_delta.", class = "ledgr_invariant_violation")
      }
    }
  }

  stored <- ledgr_run_equity_prefix_read(con, run_id)
  # DuckDB timestamps can carry different display zones. Compare instants
  # and all values in run order, without tolerance or presentation metadata.
  stored$ts_utc <- as.numeric(stored$ts_utc)
  expected <- eq_df
  expected$ts_utc <- as.numeric(expected$ts_utc)
  if (!identical(stored, expected)) {
    DBI::dbExecute(con, ledgr_sql(con, "DELETE FROM {run}equity_curve WHERE run_id = ?"), params = list(run_id))
    ledgr_store_append(con, "equity_curve", eq_df)
  }

  touched_ids <- unique(prepared$instrument_id[
    !is.na(prepared$instrument_id) & nzchar(prepared$instrument_id)
  ])
  positions <- if (length(touched_ids) > 0L) replay$positions[touched_ids] else numeric()

  structure(
    list(
      positions = positions,
      cash = eq_df$cash[[nrow(eq_df)]],
      equity_curve = eq_df
    ),
    class = "ledgr_derived_state"
  )
}

# Dense reconstruction requires a finite close for every instrument at every
# pulse and returns them as an instrument x pulse matrix.
ledgr_derived_state_dense_close_map <- function(con, ids_sql, instrument_ids, pulses, start_ts, end_ts,
                                                snapshot_id) {
  bars_close <- DBI::dbGetQuery(
    con,
    paste0(
      "SELECT instrument_id, ts_utc, close ",
      ledgr_sql(con, "FROM {source}snapshot_bars WHERE snapshot_id = ? "),
      "AND instrument_id IN (", ids_sql, ") ",
      "AND ts_utc >= ? AND ts_utc <= ? ",
      "ORDER BY ts_utc, instrument_id"
    ),
    params = list(snapshot_id, start_ts, end_ts)
  )

  if (nrow(bars_close) == 0) {
    rlang::abort("No bars found for pulse calendar during derived-state reconstruction.", class = "ledgr_missing_bars")
  }

  # One pass by index (LDG-3006): each bar lands in an instrument x pulse
  # matrix shaped like the availability marks; the checks then run per pulse
  # in the original order and report the first failing pulse.
  n_inst <- length(instrument_ids)
  n_pulse <- length(pulses)
  pulse_idx <- match(as.numeric(as.POSIXct(bars_close$ts_utc, tz = "UTC")), as.numeric(as.POSIXct(pulses, tz = "UTC")))
  inst_idx <- match(as.character(bars_close$instrument_id), instrument_ids)
  placed <- !is.na(pulse_idx) & !is.na(inst_idx)
  cells <- cbind(inst_idx[placed], pulse_idx[placed])
  close_mat <- matrix(NA_real_, n_inst, n_pulse, dimnames = list(instrument_ids, NULL))
  close_mat[cells] <- as.numeric(bars_close$close[placed])
  present <- matrix(FALSE, n_inst, n_pulse)
  present[cells] <- TRUE
  bad_count <- tabulate(pulse_idx[!is.na(pulse_idx)], nbins = n_pulse) != n_inst
  bad_missing <- colSums(!present) > 0L
  bad_value <- colSums(!is.finite(close_mat)) > 0L
  first <- which(bad_count | bad_missing | bad_value)[1L]
  if (!is.na(first)) {
    key <- format(as.POSIXct(pulses[[first]], tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    message <- if (bad_count[[first]]) {
      "Missing bars.close for universe at ts_utc=%s."
    } else if (bad_missing[[first]]) {
      "Missing bars.close for some instruments at ts_utc=%s."
    } else {
      "bars.close must be finite (no NA) at ts_utc=%s for mark-to-market."
    }
    rlang::abort(sprintf(message, key), class = "ledgr_missing_bars")
  }
  close_mat
}

# The last observed close on or before each valued session, including
# history before a continued window. Never use a later observation.
ledgr_derived_state_availability_marks <- function(con, ids_sql, instrument_ids, run_pulses,
                                                   end_ts, snapshot_id, history_pulses) {
  pulses <- history_pulses
  rows <- DBI::dbGetQuery(
    con,
    paste0(
      ledgr_sql(con, "SELECT instrument_id, ts_utc, close FROM {source}snapshot_bars "),
      "WHERE snapshot_id = ? AND instrument_id IN (", ids_sql, ") AND ts_utc <= ?"
    ),
    params = list(snapshot_id, end_ts)
  )
  n_pulse <- length(pulses)
  n_inst <- length(instrument_ids)
  close <- matrix(NA_real_, nrow = n_pulse, ncol = n_inst)
  pulse_idx <- match(as.numeric(as.POSIXct(rows$ts_utc, tz = "UTC")), as.numeric(pulses))
  inst_idx <- match(as.character(rows$instrument_id), instrument_ids)
  value <- as.numeric(rows$close)
  keep <- !is.na(pulse_idx) & !is.na(inst_idx) & is.finite(value)
  close[cbind(pulse_idx[keep], inst_idx[keep])] <- value[keep]
  offset <- (col(close) - 1L) * (n_pulse + 1L)
  key <- ifelse(is.na(close), 0L, row(close)) + offset
  last <- matrix(cummax(as.vector(key)), nrow = n_pulse) - offset
  marks <- matrix(NA_real_, nrow = n_pulse, ncol = n_inst)
  seen <- last > 0L
  marks[seen] <- close[cbind(last[seen], col(close)[seen])]
  marks <- t(marks)
  marks <- marks[, match(as.numeric(run_pulses), as.numeric(history_pulses)), drop = FALSE]
  dimnames(marks) <- list(instrument_ids, NULL)
  marks
}
