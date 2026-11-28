ledgr_finalize_fold_telemetry <- function(output_handler,
                                          status,
                                          telemetry,
                                          processed,
                                          strict = TRUE) {
  if (!is.null(telemetry)) {
    samples <- as.integer(telemetry$telemetry_samples %||% 0L)
    keep <- if (samples > 0L) seq_len(samples) else integer()
    telemetry_names <- ls(telemetry, all.names = TRUE)
    telemetry_scalars <- c(
      "t_pre",
      "t_post",
      "t_loop",
      "telemetry_stride",
      "telemetry_samples"
    )
    trimmed <- lapply(telemetry_names, function(name) {
      x <- telemetry[[name]]
      if (name %in% telemetry_scalars) {
        return(x)
      }
      x[keep]
    })
    names(trimmed) <- telemetry_names
    output_handler$store_session_telemetry(trimmed)
    telemetry <- trimmed
  }
  output_handler$write_telemetry(
    status = status,
    telemetry = telemetry,
    processed = processed,
    strict = strict
  )
}

ledgr_fold_positions_to_vec <- function(positions, instrument_ids) {
  if (is.null(positions) || length(positions) == 0L) {
    return(rep(0, length(instrument_ids)))
  }
  if (!is.numeric(positions)) {
    rlang::abort("Fold state positions must be numeric.", class = "ledgr_invalid_fold_execution")
  }
  if (!is.null(names(positions))) {
    out <- rep(0, length(instrument_ids))
    matched <- intersect(names(positions), instrument_ids)
    if (length(matched) > 0L) {
      out[match(matched, instrument_ids)] <- as.numeric(positions[matched])
    }
    return(out)
  }
  if (length(positions) != length(instrument_ids)) {
    rlang::abort("Primitive fold state positions must align with instrument_ids.", class = "ledgr_invalid_fold_execution")
  }
  as.numeric(positions)
}

ledgr_fold_positions_snapshot <- function(position_vec, instrument_ids) {
  stats::setNames(as.numeric(position_vec), instrument_ids)
}


ledgr_fold_target_changed <- function(target, reference,
                                      tolerance = sqrt(.Machine$double.eps)) {
  target <- as.numeric(target)
  reference <- as.numeric(reference)
  difference <- abs(target - reference)
  scale <- abs(target)
  threshold <- ifelse(scale > tolerance, tolerance * scale, tolerance)
  difference > threshold
}

ledgr_fold_reconciliation_detail <- function(cash_before,
                                             virtual_final_cash,
                                             recorded_final_cash,
                                             intended_gross_exposure,
                                             post_risk_gross_exposure,
                                             actual_gross_exposure) {
  values <- c(
    actual_gross_exposure,
    cash_before,
    intended_gross_exposure,
    post_risk_gross_exposure,
    recorded_final_cash,
    virtual_final_cash
  )
  if (any(!is.finite(values))) {
    rlang::abort(
      "canonical_json() does not allow non-finite numeric values in config (Inf/-Inf/NaN).",
      class = "ledgr_config_non_finite"
    )
  }
  out <- ledgr_json_write_canonical_v2(list(
    actual_gross_exposure = as.numeric(actual_gross_exposure),
    cash_before = as.numeric(cash_before),
    exposure_basis = "decision_mark_gross",
    intended_gross_exposure = as.numeric(intended_gross_exposure),
    post_risk_gross_exposure = as.numeric(post_risk_gross_exposure),
    recorded_final_cash = as.numeric(recorded_final_cash),
    virtual_final_cash = as.numeric(virtual_final_cash)
  ))
  attr(out, "ledgr_canonical_json") <- TRUE
  out
}

ledgr_fold_reconciliation_check <- function(cash_before,
                                            virtual_final_cash,
                                            recorded_final_cash,
                                            intended_gross_exposure,
                                            post_risk_gross_exposure,
                                            actual_gross_exposure) {
  values <- c(
    actual_gross_exposure,
    cash_before,
    intended_gross_exposure,
    post_risk_gross_exposure,
    recorded_final_cash,
    virtual_final_cash
  )
  if (any(!is.finite(values))) {
    rlang::abort(
      "canonical_json() does not allow non-finite numeric values in config (Inf/-Inf/NaN).",
      class = "ledgr_config_non_finite"
    )
  }
  invisible(TRUE)
}


# The next-open fill model's input refusals with the base 953338df classes
# and messages. The open's label names its input form: `next_open_price` for
# a price read from bars_mat, `next_bar$open` for a next bar.
ledgr_plan_refuse_delta <- function() {
  rlang::abort("`desired_qty_delta` must be a finite numeric scalar.", class = "ledgr_invalid_fill_input")
}

ledgr_plan_refuse_open <- function(open_label = "`next_open_price`") {
  rlang::abort(sprintf("%s must be a finite numeric scalar > 0.", open_label), class = "ledgr_invalid_fill_input")
}

# Refuses the first failing row, in decision order, with its first failing
# check: `fails` lists one logical column per check in the base per-row check
# order, `refusals` the matching refusal of a row index. The loop runs over
# the fixed checks, not over rows.
ledgr_plan_refuse_first <- function(fails, refusals) {
  row <- which(Reduce(`|`, fails, logical(length(fails[[1L]]))))
  if (length(row) == 0L) return(invisible(NULL))
  row <- row[[1L]]
  for (j in seq_along(fails)) if (fails[[j]][[row]]) refusals[[j]](row)
  invisible(NULL)
}

# The next-open inputs of rows that have a next bar, in the base per-row
# order: target delta, next open, then the shared execution epoch.
ledgr_plan_refuse_inputs <- function(delta, open, epoch_valid, exec_ts, open_label = "`next_open_price`") {
  ledgr_plan_refuse_first(
    list(!is.finite(delta), !is.finite(open) | open <= 0, rep(!epoch_valid, length(delta))),
    list(
      function(i) ledgr_plan_refuse_delta(),
      function(i) ledgr_plan_refuse_open(open_label),
      function(i) ledgr_plan_refuse_epoch(exec_ts)
    )
  )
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

# E import boundary (Synthesis 3.1): opening or carried state into
# the fold's typed state. Named or run-aligned positions become the unnamed
# run-axis vector; the lot book must be a typed book on the run axis (a
# replayed book may extend the axis with entries that hold nothing). NULL
# means an empty book.
ledgr_carrier_import_state <- function(state, instrument_ids) {
  n <- length(instrument_ids)
  book <- state$lot_state %||% ledgr_lot_book(n)
  problem <- ledgr_lot_book_problem(book, reduction = FALSE)
  if (!is.null(problem)) {
    rlang::abort(
      paste0("Invalid typed lot book at fold entry: ", problem, "."),
      class = c("ledgr_lot_state_invariant", "ledgr_invalid_state")
    )
  }
  book <- ledgr_lot_book_restrict(book, n)
  list(
    cash = state$cash,
    positions = as.numeric(ledgr_fold_positions_to_vec(state$positions, instrument_ids)),
    lot_state = book
  )
}

# Transitional settlement boundary (corporate actions and dispositions; the
# remover is WS8): that code reads positions by instrument ID, so the
# adapter names them on the way out and installs them back by position.
ledgr_carrier_settlement_state <- function(fold_state, instrument_ids) {
  list(
    cash = fold_state$cash,
    positions = stats::setNames(fold_state$positions, instrument_ids),
    lot_state = fold_state$lot_state
  )
}

ledgr_carrier_settlement_install <- function(fold_state, value, bar_index = NULL) {
  positions <- value$positions
  if (!is.double(positions) || length(positions) != length(fold_state$positions)) {
    rlang::abort(
      "Settlement returned positions that are not on the run axis.",
      class = "ledgr_invalid_fold_execution"
    )
  }
  positions <- as.numeric(positions)
  if (!is.null(bar_index)) {
    before <- fold_state$positions
    changed <- which(abs(before - positions) > 1e-12)
    if (length(changed) > 0L) {
      fold_state$position_facts <- ledgr_position_facts_apply(
        fold_state$position_facts, changed, before[changed], positions[changed],
        bar_index, FALSE
      )
    }
  }
  fold_state$cash <- value$cash
  fold_state$positions <- positions
  fold_state$lot_state <- value$lot_state
  invisible(NULL)
}











ledgr_execute_fold <- function(execution, output_handler) {
  ledgr_fold_envelope(execution, output_handler)
}

