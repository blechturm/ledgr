# contracts.md#contract-availability-disclosure
# contracts.md#contract-execution-decision-and-fill-contexts
# contracts.md#contract-context-pulse-data
# contracts.md#contract-context-strict-features
# contracts.md#contract-strategy-decision-axis
# contracts.md#contract-strategy-outputs
# Fold contexts: pulse data and axis-aligned accessors
# (contracts.md#contract-context-pulse-data).
# Reference: the pin's retained views and non-fill history, canonical text;
# fixtures/context/PROVENANCE.md names every selection and difference.
# Invariant: shared accounting and no-lookahead checkers on the reference.
# Negative: ownership of saved views and of non-fill history at publication.
# The duplicate-axis witness belongs to contract-strategy-outputs; it stays
# here because the pin recorded the fold's context-axis hand-off.
# Not tested here: exhaustive helper arguments (test-strategy-context-entrances.R)
# or the preflight classifier (test-strategy-private-context.R).

# Uses the optional TTR reference paired with a second durable perturbation run.
# ledgr-test-profile: review
testthat::test_that("saved views retain the pin's cash state positions features and unforced columns", {
  ledgr_test_claim("LCL-0660", block = "LTB-0660", rule = "contract-context-pulse-data", kind = "reference",
    faults = c("feat_value_perturbed", "feat_alias_swapped", "reused_lookup", "batch_fault", "fault_before_append", "fill_price_ulp", "cost_columns_short", "drop_hold",
      "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  testthat::skip_if_not_installed("TTR")
  run <- ledgr_test_reference("context_retained")
  d <- run$diagnostics
  d <- d[!is.na(d$reason_code) & d$reason_code == "strategy_intent", ]
  frozen <- ledgr_test_frozen("context", "retained-reads.csv")
  testthat::expect_identical(ledgr_test_canonical(d, names(frozen)), frozen)
  for (table in c("fills", "equity")) {
    frozen <- ledgr_test_frozen("context", paste0("retained-", table, ".csv"))
    rows <- if (table == "fills") run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ] else run$equity
    testthat::expect_identical(ledgr_test_canonical(rows, names(frozen)), frozen, label = table)
  }
})

testthat::test_that("a duplicate decision axis refuses before a classed target can take the fast path", {
  ledgr_test_claim("LCL-0664", block = "LTB-0664", rule = "contract-strategy-outputs",
    kind = "negative", faults = "targets_axis_check_skipped")
  # R3|helper_axis_invalid: the classed helper payload on duplicated ids.
  frozen <- ledgr_test_frozen("context", "duplicate-axis-refusal.csv")
  target <- stats::setNames(structure(c(1, 2), class = c("ledgr_target", "numeric")), c("A", "A"))
  axis <- c("A", "A")
  refused <- tryCatch(ledgr:::ledgr_validate_strategy_targets(target, axis, allow_empty = TRUE,
    axis_ok = ledgr:::ledgr_targets_axis_ok(axis), axis_attr = list(names = axis)), error = identity)
  testthat::expect_s3_class(refused, "ledgr_invalid_strategy_result")
  testthat::expect_identical(paste(class(refused), collapse = "/"), frozen$class[[1L]])
  testthat::expect_identical(conditionMessage(refused), frozen$message[[1L]])
})

testthat::test_that("editing returned columns and hold targets cannot mutate the pulse's positions or bars", {
  ledgr_test_claim("LCL-0665", block = "LTB-0665", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = rep(ts, 2L), instrument_id = c("BBB", "AAA"),
    open = c(20, 10), high = c(21, 11), low = c(19, 9), close = c(20.5, 10.5), volume = c(200, 100))
  positions <- c(AAA = 3, BBB = 0)
  ctx <- ledgr:::ledgr_pulse_context("column-owner", ts, c("AAA", "BBB"), bars, positions = positions,
    cash = 100, equity = 131.5)
  bars$close[] <- 999
  positions[] <- 99
  target <- ctx$hold()
  column <- ctx$close
  target[] <- 99
  column[] <- 999
  testthat::expect_identical(ctx$hold(), c(AAA = 3, BBB = 0))
  testthat::expect_identical(ctx$position, c(AAA = 3, BBB = 0))
  testthat::expect_identical(ctx$close, c(AAA = 10.5, BBB = 20.5))
  testthat::expect_identical(ctx$holding_value, c(AAA = 31.5, BBB = 0))
})

testthat::test_that("an unpriced holding cannot acquire a fabricated holding value", {
  ledgr_test_claim("LCL-0666", block = "LTB-0666", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = NA_real_, high = NA_real_,
    low = NA_real_, close = NA_real_, volume = NA_real_)
  ctx <- ledgr:::ledgr_pulse_context("unpriced", ts, "AAA", bars, positions = c(AAA = 2), cash = 0, equity = 0)
  testthat::expect_identical(ctx$holding_value, c(AAA = NA_real_))
  testthat::expect_identical(ctx$position, c(AAA = 2))
})

testthat::test_that("unknown and retired context names retain the pin's refusal classes and messages", {
  ledgr_test_claim("LCL-0671", block = "LTB-0671", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
  ctx <- ledgr:::ledgr_pulse_context("field-refusal", ts, "AAA", bars, cash = 1000, equity = 1000)
  ledgr_test_expect_refusal("context", "unknown_field", ctx$returns_20)
  ledgr_test_expect_refusal("context", "retired_feature", ctx$feature)
  ledgr_test_expect_refusal("context", "retired_features", ctx$features)
})

testthat::test_that("changing the decision axis cannot leak names or membership from an earlier context", {
  ledgr_test_claim("LCL-0667", block = "LTB-0667", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = rep(ts, 2L), instrument_id = c("AAA", "OLD"),
    open = c(10, 20), high = c(11, 21), low = c(9, 19), close = c(10, 20), volume = c(100, 200))
  first <- ledgr:::ledgr_pulse_context("holdings-only", ts, c("AAA", "OLD"), bars,
    positions = c(AAA = 0, OLD = 2), cash = 100, equity = 140)
  first <- ledgr_test_context_build(first, availability = list(
    member = c(AAA = TRUE, OLD = FALSE), held = c(AAA = FALSE, OLD = TRUE),
    target_restricted = c(AAA = FALSE, OLD = TRUE), target_restriction_reason = c(AAA = "", OLD = "not_member"),
    priced = c(AAA = TRUE, OLD = TRUE), mark_age = c(AAA = 0L, OLD = 0L),
    risk_mark = c(AAA = 10, OLD = 20), mark_source = c(AAA = "current_close", OLD = "current_close")))
  later <- ledgr:::ledgr_pulse_context("changed", ts, "AAA", bars[1L, , drop = FALSE],
    positions = c(AAA = 0), cash = 100, equity = 100)
  testthat::expect_identical(first$member, c(AAA = TRUE, OLD = FALSE))
  testthat::expect_identical(first$held, c(AAA = FALSE, OLD = TRUE))
  testthat::expect_identical(first$position, c(AAA = 0, OLD = 2))
  testthat::expect_identical(later$close, c(AAA = 10))
  testthat::expect_identical(later$position, c(AAA = 0))
})

testthat::test_that("growing context and non-fill history buffers cannot overwrite their earlier entries", {
  ledgr_test_claim("LCL-0668", block = "LTB-0668", rule = "contract-context-pulse-data", kind = "negative",
    faults = c("moves_lost_at_growth", "context_lost_at_growth"))
  # Repeat the pin's eight dispositions, then reopen/close one instrument
  # without a fill to cross the next move boundary (4 -> 8 -> 16). The
  # context grows 32 -> 64 -> 128. Earlier primitives must survive both.
  state <- new.env(parent = emptyenv())
  state$mv <- list(pulse = integer(4L), pos = integer(4L), net = numeric(4L))
  state$nmv <- 0L
  state$cx <- integer(32L)
  state$cxi <- matrix(0L, 2L, 10L)
  state$ncx <- 0L
  days <- c(3L, 3L, 4L, 5L, 6L, 7L, 7L, 8L)
  expected_pulses <- c(days, 9L, 10L)
  expected_positions <- c(1:8, 1L, 1L)
  expected_nets <- c(rep(0, 8L), 10, 0)
  positions <- c(rep(10, 7L), 12)
  for (i in 1:10) {
    ledgr:::ledgr_facts_context(state, i, 1:8)
    after <- positions
    after[days == i] <- 0
    if (i == 9L) after[[1L]] <- 10
    if (i == 10L) after[[1L]] <- 0
    ledgr:::ledgr_facts_moved(state, i, positions, after)
    positions <- after
    testthat::expect_identical(state$cx[seq_len(state$ncx)], rep(1:8, i))
    n <- sum(expected_pulses <= i)
    testthat::expect_identical(state$mv$pulse[seq_len(n)], expected_pulses[seq_len(n)])
    testthat::expect_identical(state$mv$pos[seq_len(n)], expected_positions[seq_len(n)])
    testthat::expect_identical(state$mv$net[seq_len(n)], expected_nets[seq_len(n)])
  }
})

# Shares the optional-TTR retained reference workload above.
# ledgr-test-profile: review
testthat::test_that("the retained-context reference conserves cash and reconciles fees and lot positions", {
  ledgr_test_claim("LCL-0661", block = "LTB-0661", rule = "contract-context-pulse-data", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_reference("context_retained"), 5000), character())
})

# A second durable execution changes future input, outside the fast lane.
# ledgr-test-profile: review
testthat::test_that("halving later bars leaves retained-context decisions and economics before the cutoff intact", {
  ledgr_test_claim("LCL-0662", block = "LTB-0662", rule = "contract-context-pulse-data", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_lookahead_violations("context_retained",
    as.POSIXct("2021-01-10", tz = "UTC")), character())
})

# These two odd-input pin workloads carry their own bars and facts. Their
# closures run uncached through the shared scenario runner, including in the
# invariant block. Every call builds its own bars and unchanged fact input.
context_nonfill <- function(case) {
  pulses <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:9
  ids <- if (case == "s4_moves_growth") paste0("M", 1:8) else c("A", "B", "C", "D", "E")
  closes <- if (case == "s4_moves_growth") {
    lapply(seq_along(ids), function(k) 20 + k + seq_len(10L) / 5)
  } else {
    list(10 + seq_len(10L) / 10, 20 + seq_len(10L) / 5, 30 - seq_len(10L) / 10,
      40 + seq_len(10L) / 4, 50 - seq_len(10L) / 5)
  }
  bars <- do.call(rbind, lapply(seq_along(ids), function(k) data.frame(ts_utc = pulses,
    instrument_id = ids[[k]], open = closes[[k]], high = closes[[k]] + 1,
    low = closes[[k]] - 1, close = closes[[k]], volume = 1000)))
  days <- if (case == "s4_moves_growth") c(3L, 3L, 4L, 5L, 6L, 7L, 7L, 8L) else 5L
  acts <- data.frame(fact_id = if (case == "s4_moves_growth") paste0("q", 1:8) else "a1",
    subtype = "cash_acquisition", parent_instrument_id = if (case == "s4_moves_growth") ids else "A",
    entitlement_time = pulses[days], effective_time = pulses[days], knowledge_time = pulses[[1L]] - 3600,
    complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = if (case == "s4_moves_growth") 30 else 12,
    gross_cash_validated = TRUE, recipient_instrument_id = NA_character_, recipient_quantity_per_parent_unit = NA_real_,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "s4")
  sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = as.POSIXct(as.Date(pulses), tz = "UTC") - 1),
    venue_id = "XNYS")
  facts <- ledgr_facts(sessions, ledgr_facts_equity_corporate_actions(acts))
  strategy <- if (case == "s4_moves_growth") function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["M8"]] <- 12
    target
  } else function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["A"]] <- 14
    if (ctx$ts_utc == "2020-01-06T16:00:00Z") target[["B"]] <- 5
    target
  }
  cash <- if (case == "s4_moves_growth") 1e5 else 1e4
  opening <- if (case == "s4_moves_growth") ledgr_opening(cash = cash,
    positions = stats::setNames(rep(10, 8L), ids), cost_basis = stats::setNames(rep(20, 8L), ids)) else
    ledgr_opening(cash = cash, positions = c(A = 10), cost_basis = c(A = 10))
  def <- list(snapshot_id = case, bars = function() bars, facts = function() facts,
    snapshot_args = list(instruments_df = data.frame(instrument_id = ids), price_basis = "split_adjusted"),
    run_id = paste0("s4-", case), seed = 21L,
    experiment = function(snapshot) ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero()))
  list(def = def, cash = cash)
}

# Two durable executions compare these odd inputs with the pin.
# ledgr-test-profile: review
testthat::test_that("non-fill changes and growing position history preserve the pin's publication quantities and order", {
  ledgr_test_claim("LCL-0663", block = "LTB-0663", rule = "contract-context-pulse-data", kind = "reference",
    faults = c("nonfill_position_history_ignored",
      "captured_row_dropped", "captured_row_duplicated", "corporate_rows_after_fills", "disposition_skipped",
      "batch_fault", "fault_before_append", "fill_price_ulp", "cost_columns_short", "drop_hold", "hold_position"))
  for (case in c("s4_moves_growth", "s4_acq_fills")) {
    run <- ledgr_test_scenario_run(context_nonfill(case)$def)
    for (table in c("diagnostics", "ledger")) {
      frozen <- ledgr_test_frozen("context", paste0(case, "-", table, ".csv"))
      testthat::expect_identical(ledgr_test_canonical(run[[table]], names(frozen)), frozen, label = paste(case, table))
    }
  }
})

# Repeats both uncached scenarios; all rules include openings/dispositions.
# ledgr-test-profile: review
testthat::test_that("both non-fill references conserve cash reconcile fees and reconcile opening and disposed lots", {
  ledgr_test_claim("LCL-0669", block = "LTB-0669", rule = "contract-context-pulse-data", kind = "invariant")
  for (case in c("s4_moves_growth", "s4_acq_fills")) {
    reference <- context_nonfill(case)
    testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_scenario_run(reference$def), reference$cash), character(), label = case)
  }
})

# Each case executes again on its own facts and on halved post-cutoff bars.
# ledgr-test-profile: review
testthat::test_that("halving later bars preserves both non-fill references' earlier decisions and economics", {
  ledgr_test_claim("LCL-0670", block = "LTB-0670", rule = "contract-context-pulse-data", kind = "invariant")
  for (case in c("s4_moves_growth", "s4_acq_fills")) {
    testthat::expect_identical(ledgr_test_lookahead_violations(case,
      as.POSIXct("2020-01-06 16:00:00", tz = "UTC"), def = context_nonfill(case)$def), character(), label = case)
  }
})

# Independent oracles for inputs without a pin record.
# contracts.md#contract-context-pulse-data
# contracts.md#contract-strategy-decision-axis
# contracts.md#contract-strategy-outputs
# Reference: literal values, hand arithmetic and canonical resolver comparisons.
# Invariant: alignment, admission and representation over the stated input.
# Negative: ownership, entrance refusal and persistent-table atomicity.
# Not tested here: accounting (test-fold-accounting.R), execution timing
# (test-fold-execution-timing.R) and publication (test-fold-publication.R).

context_has_data_frame <- function(ctx) {
    seen <- new.env(parent = emptyenv())
    contains <- function(value) {
        if (is.data.frame(value))
            return(TRUE)
        if (is.function(value)) {
            value <- environment(value)
            if (isNamespace(value) || identical(value, globalenv()) || grepl("^package:", environmentName(value)))
                return(FALSE)
        }
        if (is.environment(value)) {
            key <- format(value)
            if (exists(key, envir = seen, inherits = FALSE))
                return(FALSE)
            assign(key, TRUE, envir = seen)
            value <- as.list.environment(value, all.names = TRUE)
        }
        if (!is.list(value))
            return(FALSE)
        any(vapply(unclass(value), contains, logical(1)))
    }
    raw <- unclass(ctx)
    direct <- any(vapply(raw, is.data.frame, logical(1)))
    direct || contains(raw[[".pulse_lookup"]])
}

ledgr_pulse_feature_parity_fixture <- function() {
    ids <- c("AAA", "BBB")
    pulses <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:19
    close_a <- cumsum(c(100, rep(c(2, -1, 3, -2), length.out = 19L)))
    close_b <- cumsum(c(80, rep(c(-1, 2, -2, 3), length.out = 19L)))
    closes <- c(close_a, close_b)
    bars <- data.frame(instrument_id = rep(ids, each = length(pulses)), ts_utc = rep(pulses, times = length(ids)),
        open = closes, high = closes + 1, low = closes - 1, close = closes, volume = 1000, stringsAsFactors = FALSE)
    features <- list(ledgr_ind_sma(3), ledgr_indicator(id = "series_path", fn = function(window, params) -999,
        requires_bars = 2, stable_after = 3, params = list(scale = 2), series_fn = function(bars, params) seq_len(nrow(bars)) *
            params$scale), ledgr_indicator(id = "window_only", fn = function(window) mean(window$close), requires_bars = 2,
        stable_after = 3), ledgr_indicator(id = "window_params", fn = function(window, params) nrow(window) * params$scale,
        requires_bars = 2, stable_after = 4, params = list(scale = 10)))
    if (requireNamespace("TTR", quietly = TRUE)) {
        features[[length(features) + 1L]] <- ledgr_ind_ttr("RSI", input = "close", n = 14)
    }
    list(ids = ids, pulses = pulses, bars = bars, features = features)
}

ledgr_pulse_feature_values <- function(ctx, ids, feature_ids) {
    values <- unlist(lapply(ids, function(id) {
        vapply(feature_ids, function(feature_id) {
            ctx[[feature_id]][[id]]
        }, numeric(1))
    }), use.names = FALSE)
    names(values) <- as.vector(t(outer(ids, feature_ids, paste, sep = "::")))
    values
}

strategy_context_projection_capture <- function(ctx, params) {
    retired_names <- c(".feature_projection", ".feature_pulse_idx", ".feature_ids")
    context_values <- unclass(ctx)
    exposed_value <- function(value) {
        !is.function(value) && inherits(value, "ledgr_runtime_projection")
    }
    exposed_container <- function(value) {
        if (is.function(value))
            return(FALSE)
        nested <- if (is.environment(value)) {
            as.list.environment(value, all.names = TRUE)
        }
        else if (is.list(value)) {
            unclass(value)
        }
        else {
            return(FALSE)
        }
        any(c(retired_names %in% names(nested), vapply(nested, exposed_value, logical(1))))
    }
    projection_exposed <- any(c(retired_names %in% names(context_values), vapply(context_values, exposed_value,
        logical(1)), vapply(context_values, exposed_container, logical(1))))
    scalar <- ctx[["sma_2"]][["AAA"]]
    plane <- ctx[["sma_2"]][[1L]]
    bundle <- ctx$signal[["AAA"]]
    encode <- function(value) {
        if (is.na(value))
            "NA"
        else format(value, digits = 17, trim = TRUE)
    }
    entry <- paste(vapply(c(scalar, plane, bundle), encode, character(1)), collapse = "|")
    ledgr_strategy_result(ctx$hold(), entry = entry, projection_exposed = projection_exposed)
}

strategy_context_run_capture_updates <- function(experiment, seen) {
    rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(exit = function(ev, value) {
        if (!isTRUE(value$skip) && !isTRUE(value$stop)) {
            seen$state <- append(seen$state, list(unclass(value$result$state_update)))
        }
        value
    })))
    out <- ledgr_run(experiment)
    ledgr_test_probe_check(rec, fired = "p2_decide")
    out
}

strategy_context_surface_capture <- function(ctx, params) {
    classify <- function(value, name, scope) {
        if (is.null(value)) {
            return("NULL")
        }
        if (is.function(value)) {
            return("function")
        }
        if (is.data.frame(value)) {
            return("data_frame")
        }
        if (is.list(value)) {
            return("list")
        }
        prefix <- if (is.character(value)) {
            "character"
        }
        else if (is.logical(value)) {
            "logical"
        }
        else if (is.integer(value)) {
            "integer"
        }
        else if (is.numeric(value)) {
            "numeric"
        }
        else {
            typeof(value)
        }
        vector_shape <- identical(scope, "plane") || name %in% c("universe", "members")
        paste0(prefix, if (vector_shape || length(value) != 1L) {
            "_vector"
        }
        else {
            "_scalar"
        })
    }
    plane <- intersect(c("open", "high", "low", "close", "volume", "position", "held", "member", "buyable", "holding_value",
        "entry_price", "entry_at", "exit_at", "bars_since_entry", "bars_since_exit", "signal"), names(ctx))
    plane_labels <- ifelse(plane == "signal", "declared_feature", plane)
    public <- setdiff(names(ctx)[!startsWith(names(ctx), ".")], plane)
    encode <- function(names, values, scope) {
        paste(paste(names, vapply(seq_along(values), function(index) classify(values[[index]], names[[index]],
            scope), character(1)), sep = "="), collapse = ";")
    }
    entry <- list(top = encode(public, lapply(public, function(name) ctx[[name]]), "top"), plane = encode(plane_labels,
        lapply(plane, function(name) ctx[[name]]), "plane"), plane_lengths = paste(vapply(lapply(plane, function(name) ctx[[name]]),
        function(value) if (is.function(value)) -1L else length(value), integer(1)), collapse = ","), plane_named = paste(vapply(lapply(plane,
        function(name) ctx[[name]]), function(value) is.function(value) || is.null(names(value)), logical(1)),
        collapse = ","), universe = paste(ctx$universe, collapse = ","), members = paste(if (is.null(ctx$members)) ctx$universe else ctx$members,
        collapse = ","))
    target <- ctx$hold()
    step <- ctx$state$step + 1L
    if (step == 1L && "AAA" %in% names(target))
        target[["AAA"]] <- 1
    if (step == 2L && "AAA" %in% names(target))
        target[["AAA"]] <- 0
    do.call(ledgr_strategy_result, c(list(targets = target, step = step), entry))
}

strategy_context_surface_table <- function() {
    root <- ledgr_test_source_root()
    lines <- trimws(readLines(file.path(root, "man", "ledgr_strategy_context.Rd"), warn = FALSE))
    rows <- lines[grepl("^(top|plane) \\|", lines)]
    fields <- strsplit(rows, "|", fixed = TRUE)
    out <- as.data.frame(do.call(rbind, lapply(fields, trimws)), stringsAsFactors = FALSE)
    names(out) <- c("scope", "member", "applies", "shape", "axis", "units", "missingness", "counterpart")
    out
}

strategy_context_surface_shape_matches <- function(observed, documented) {
    if (documented == "nullable_scalar") {
        return(observed %in% c("NULL", "integer_scalar", "numeric_scalar"))
    }
    if (documented == "nullable_list") {
        return(observed %in% c("NULL", "list"))
    }
    identical(observed, documented)
}

eligibility_plane_capture <- function(ctx, params) {
    masked <- ctx$flat()
    masked[ctx$buyable & ctx$close > 0] <- 1
    ledgr_strategy_result(ctx$hold(), members_text = paste(ctx$members, collapse = ","), member_text = paste(ctx$member,
        collapse = ","), buyable_text = paste(ctx$buyable, collapse = ","), masked_text = paste(unname(masked),
        collapse = ","))
}

# Saved views are checked across three durable runs and a candidate sweep.
# ledgr-test-profile: review
testthat::test_that("runtime and inspected contexts share frozen primitive columns", {
  ledgr_test_claim("LCL-1129", block = "LTB-1128", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "cost_columns_short", "drop_hold", "fault_before_append", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  local({
    ids <- c("BBB", "AAA")
    dates <- as.Date("2020-01-01") + 0:4
    bars <- ledgr_test_make_bars(ids, dates)
    target_ts <- as.POSIXct(dates[[3L]], tz = "UTC")
    snapshot <- ledgr_snapshot_from_df(bars)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    features <- ledgr_feature_map(z_ret = ledgr_ind_returns(1), a_sma = ledgr_ind_sma(2))
    captured <- new.env(parent = emptyenv())
    target_iso <- ledgr_iso_utc(as.POSIXct(dates[[3L]], tz = "UTC"))
    unread_iso <- ledgr_iso_utc(as.POSIXct(dates[[2L]], tz = "UTC"))
    strategy <- function(ctx, params) {
        if (identical(ctx$ts_utc, target_iso)) {
            captured$ctx <- ctx
            captured$long <- ledgr_pulse_features(ctx)
            captured$wide <- ledgr_pulse_wide(ctx)
        }
        else if (identical(ctx$ts_utc, unread_iso)) {
            captured$unread_ctx <- ctx
        }
        ctx$hold()
    }
    experiment <- ledgr_experiment(snapshot, strategy, universe = ids, features = features, opening = ledgr_opening(cash = 1000),
        cost_model = ledgr_cost_zero())
    name_preparations <- 0L
    lookup_preparations <- 0L
    original_name_state <- ledgr:::ledgr_projection_feature_name_state
    original_lookup_state <- ledgr:::ledgr_projection_feature_lookup_state
    count_lookup_state <- function(...) {
        lookup_preparations <<- lookup_preparations + 1L
        original_lookup_state(...)
    }
    run <- testthat::with_mocked_bindings(ledgr_run(experiment, run_id = "context-frame-retirement"), ledgr_projection_feature_name_state = function(...) {
        name_preparations <<- name_preparations + 1L
        original_name_state(...)
    }, ledgr_projection_feature_lookup_state = count_lookup_state, .package = "ledgr")
    on.exit(close(run), add = TRUE)
    testthat::expect_identical(name_preparations, 1L)
    ctx <- captured$ctx
    testthat::expect_s3_class(ctx, "ledgr_pulse_context")
    testthat::expect_false(context_has_data_frame(ctx))
    retired <- c("bars", "bar", "feature_table", "features_wide")
    testthat::expect_length(intersect(names(ctx), retired), 0L)
    for (name in retired) {
        testthat::expect_error(ctx[[name]], class = "ledgr_unknown_context_field")
    }
    testthat::expect_error(ledgr_feature_map(bars = ledgr_ind_sma(2)), class = "ledgr_invalid_feature_map")
    testthat::expect_identical(captured$long$instrument_id, rep(ids, each = 2L))
    testthat::expect_identical(captured$long$alias, rep(c("z_ret", "a_sma"), times = 2L))
    testthat::expect_identical(names(captured$wide)[4:10], c("AAA__ohlcv_open", "AAA__ohlcv_high", "AAA__ohlcv_low",
        "AAA__ohlcv_close", "AAA__ohlcv_volume", "AAA__feature_z_ret", "AAA__feature_a_sma"))
    pulse_ts <- ctx$ts_utc
    from_experiment <- ledgr_pulse_snapshot(experiment, ts_utc = pulse_ts)
    from_snapshot <- ledgr_pulse_snapshot(snapshot, universe = ids, ts_utc = pulse_ts, features = features)
    on.exit(close(from_experiment), add = TRUE)
    on.exit(close(from_snapshot), add = TRUE)
    testthat::expect_identical(names(from_experiment), names(ctx))
    testthat::expect_identical(names(from_snapshot), names(ctx))
    testthat::expect_identical(ledgr_pulse_features(from_experiment), captured$long)
    testthat::expect_identical(ledgr_pulse_features(from_snapshot), captured$long)
    for (removed in c("feature_params", "active_alias_map", "alias_map_json", "alias_map_hash", "alias_map_version")) {
        testthat::expect_error(from_snapshot[[removed]], class = "ledgr_unknown_context_field")
    }
    expected_close <- stats::setNames(vapply(ids, function(id) {
        bars$close[bars$instrument_id == id & bars$ts_utc == target_ts]
    }, numeric(1)), ids)
    testthat::expect_identical(ctx$close, expected_close)
    # An unread earlier context must retain its own bar, not the live buffer.
    unread_ts <- as.POSIXct(dates[[2L]], tz = "UTC")
    unread_close <- stats::setNames(vapply(ids, function(id) {
        bars$close[bars$instrument_id == id & bars$ts_utc == unread_ts]
    }, numeric(1)), ids)
    testthat::expect_identical(captured$unread_ctx$close, unread_close)
    saved_long <- captured$long
    saved_wide <- captured$wide
    testthat::expect_identical(ledgr_pulse_features(ctx), saved_long)
    testthat::expect_identical(ledgr_pulse_wide(ctx), saved_wide)
    testthat::expect_identical(ledgr:::ledgr_strategy_error_features(ctx), "return_1, sma_2")
    printed_and_ids <- testthat::with_mocked_bindings(list(printed = paste(utils::capture.output(print(ctx)), collapse = "\n"),
        ids = ledgr:::ledgr_strategy_error_features(ctx)), ledgr_pulse_features = function(...) stop("long frame must not be built"),
        .package = "ledgr")
    testthat::expect_identical(printed_and_ids$ids, "return_1, sma_2")
    printed <- printed_and_ids$printed
    testthat::expect_match(printed, "Daxis:     2 instruments", fixed = TRUE)
    testthat::expect_match(printed, "Features:  2 columns", fixed = TRUE)
    before <- lookup_preparations
    testthat::with_mocked_bindings({
        invisible(names(ctx))
        invisible(names(ctx))
        invisible(ctx$z_ret)
        invisible(ctx$return_1)
    }, ledgr_projection_feature_lookup_state = count_lookup_state, .package = "ledgr")
    testthat::expect_identical(lookup_preparations, before)
    testthat::expect_identical(before, 1L)
    testthat::expect_identical(ctx$.pulse_lookup$projection_idx, 3L)
    testthat::expect_identical(ctx$.pulse_lookup$cutoff_num, as.numeric(target_ts))
    first_map <- c(first = "return_1")
    second_map <- c(second = "sma_2")
    testthat::expect_identical(ledgr_pulse_features(ctx, first_map)$alias, rep("first", 2L))
    testthat::expect_identical(ledgr_pulse_features(ctx, second_map)$alias, rep("second", 2L))
    unmapped <- ledgr_pulse_snapshot(snapshot, universe = ids, ts_utc = pulse_ts, features = list(ledgr_ind_sma(2),
        ledgr_ind_returns(1)))
    on.exit(close(unmapped), add = TRUE)
    testthat::expect_identical(unique(ledgr_pulse_features(unmapped)$feature_id), c("return_1", "sma_2"))
    missing_snapshot <- availability_runtime_fixture(days = 5L, bar_days = c(1L, 2L, 4L, 5L))
    on.exit(ledgr_snapshot_close(missing_snapshot), add = TRUE)
    missing <- new.env(parent = emptyenv())
    missing_run <- ledgr_run(ledgr_experiment(missing_snapshot, function(ctx, params) {
        if (identical(as.Date(ctx$ts_utc), as.Date("2020-01-03"))) {
            missing$close <- ctx$close
        }
        ctx$hold()
    }, universe = "AAA", opening = ledgr_opening(cash = 1000), valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero()),
        run_id = "context-missing-bar")
    on.exit(close(missing_run), add = TRUE)
    testthat::expect_true(is.na(missing$close[["AAA"]]))
  })
  local({
    dates <- as.Date("2020-01-01") + 0:3
    bars <- ledgr_test_make_bars("AAA", dates)
    snapshot <- ledgr_snapshot_from_df(bars)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    saved <- new.env(parent = emptyenv())
    strategy <- function(ctx, params) {
        if (is.null(saved$ctx)) {
            saved$ctx <- ctx
        }
        else {
            saved$later_open <- saved$ctx$open
        }
        ctx$flat()
    }
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    run <- ledgr_run(exp, run_id = "flat-buffer-freeze")
    close(run)
    testthat::expect_identical(saved$later_open, c(AAA = bars$open[[1L]]))
    testthat::expect_false(identical(saved$later_open, c(AAA = bars$open[[2L]])))
    starts <- new.env(parent = emptyenv())
    candidate_strategy <- function(ctx, params) {
        if (!exists(params$tag, starts, inherits = FALSE)) {
            starts[[params$tag]] <- ctx$position
        }
        target <- ctx$hold()
        target[["AAA"]] <- params$qty
        target
    }
    candidate_exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, candidate_strategy, cost_model = ledgr_cost_zero())
    result <- ledgr_sweep(candidate_exp, ledgr_grid_named(first = list(strategy = list(tag = "first", qty = 1)), second = list(strategy = list(tag = "second",
        qty = 2))), workers = 1L)
    testthat::expect_true(all(result$status == "DONE"))
    testthat::expect_identical(starts$first, c(AAA = 0))
    testthat::expect_identical(starts$second, c(AAA = 0))
  })
})

testthat::test_that("ctx$hold() reaches its one owner through both helper constructors", {
  ledgr_test_claim("LCL-0552", block = "LTB-0570", rule = "contract-context-pulse-data", kind = "negative")
  owner <- ledgr:::ledgr_pulse_context_current_targets
  calls <- 0L
  testthat::local_mocked_bindings(ledgr_pulse_context_current_targets = function(lookup) {
      calls <<- calls + 1L
      owner(lookup)
  }, .package = "ledgr")
  aligned <- list(universe = c("AAA", "BBB"), positions = c(AAA = 2, BBB = 0))
  constructors <- list(helpers = ledgr:::ledgr_pulse_context_helpers, bundle = ledgr:::ledgr_pulse_context_helper_bundle)
  for (nm in names(constructors)) {
      before <- calls
      testthat::expect_identical(constructors[[nm]](aligned)$hold(), c(AAA = 2, BBB = 0), info = nm)
      testthat::expect_identical(calls, before + 1L, info = nm)
  }
  testthat::expect_identical(owner(aligned), c(AAA = 2, BBB = 0))
  testthat::expect_identical(owner(list(universe = c("AAA", "BBB"), positions = c(BBB = 1))), c(AAA = 0, BBB = 1))
  testthat::expect_identical(owner(list(universe = c("AAA", "BBB"), positions = NULL)), c(AAA = 0, BBB = 0))
  testthat::expect_error(owner(list(universe = "AAA", positions = c(AAA = Inf))), "Pulse context `positions` must contain only finite numbers.",
      fixed = TRUE, class = "ledgr_invalid_pulse_context")
  testthat::expect_error(owner(list(universe = "AAA", positions = c(ZZZ = 1))), "Pulse context `positions` contains instrument_ids not in universe: ZZZ",
      fixed = TRUE, class = "ledgr_invalid_pulse_context")
  testthat::expect_error(owner(list(universe = "AAA", positions = c(AAA = "1"))), "Pulse context `positions` must be numeric.",
      fixed = TRUE, class = "ledgr_invalid_pulse_context")
})

testthat::test_that("canonical fill transitions maintain flat context position facts", {
  ledgr_test_claim("LCL-1154", block = "LTB-1153", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "cost_columns_short", "fault_before_append", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  dates <- as.Date("2020-01-01") + 0:5
  bars <- ledgr_test_make_bars("AAA", dates)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$value <- list()
  strategy <- function(ctx, params) {
      seen$value[[length(seen$value) + 1L]] <- list(ts = ctx$ts_utc, position = ctx$position[["AAA"]], entry_price = ctx$entry_price[["AAA"]],
          entry_at = ctx$entry_at[["AAA"]], exit_at = ctx$exit_at[["AAA"]], since_entry = ctx$bars_since_entry[["AAA"]],
          since_exit = ctx$bars_since_exit[["AAA"]])
      target <- ctx$hold()
      day <- substr(ctx$ts_utc, 1L, 10L)
      if (day == "2020-01-01")
          target[["AAA"]] <- 2
      if (day == "2020-01-02")
          target[["AAA"]] <- 3
      if (day == "2020-01-03")
          target[["AAA"]] <- 1
      if (day == "2020-01-04")
          target[["AAA"]] <- 0
      if (day == "2020-01-05")
          target[["AAA"]] <- 1
      target
  }
  exp <- ledgr_experiment(snapshot, strategy, universe = "AAA", opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "position-facts-live")
  on.exit(close(bt), add = TRUE)
  x <- seen$value
  testthat::expect_identical(vapply(x, `[[`, numeric(1), "position"), c(0, 2, 3, 1, 0, 1))
  testthat::expect_true(is.na(x[[1L]]$entry_at))
  testthat::expect_equal(x[[2L]]$entry_at, as.POSIXct("2020-01-02", tz = "UTC"))
  testthat::expect_identical(x[[2L]]$since_entry, 0)
  testthat::expect_identical(x[[3L]]$since_entry, 1)
  testthat::expect_identical(x[[4L]]$since_entry, 2)
  testthat::expect_true(is.finite(x[[4L]]$entry_price))
  testthat::expect_equal(x[[5L]]$exit_at, as.POSIXct("2020-01-05", tz = "UTC"))
  testthat::expect_identical(x[[5L]]$since_exit, 0)
  testthat::expect_equal(x[[6L]]$entry_at, as.POSIXct("2020-01-06", tz = "UTC"))
  testthat::expect_equal(x[[6L]]$exit_at, as.POSIXct("2020-01-05", tz = "UTC"))
  testthat::expect_identical(x[[6L]]$since_entry, 0)
  testthat::expect_identical(x[[6L]]$since_exit, 1)
  testthat::expect_true(all(vapply(x[1:4], function(v) is.infinite(v$since_exit), logical(1))))
})

testthat::test_that("canonical replay preserves real same-bar order and non-fill semantics", {
  ledgr_test_claim("LCL-1156", block = "LTB-1155", rule = "contract-context-pulse-data", kind = "negative", faults = c("merged_repeated_openings"))
  axis <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3
  fill_rows <- ledgr_test_complete_fill_rows(data.frame(event_id = paste0("same-bar-", 1:3), run_id = "same-bar",
      ts_utc = rep(axis[[2L]], 3L), event_type = "FILL", instrument_id = "AAA", side = c("BUY", "SELL", "BUY"), qty = c(1,
          1, 2), price = c(100, 101, 102), fee = 0, event_seq = 1:3, stringsAsFactors = FALSE))
  replay <- ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(fill_rows, "AAA"), initial_cash = 1000)
  facts <- ledgr:::ledgr_position_facts_from_replay(replay, axis)
  testthat::expect_identical(facts$entry_bar, 2L)
  testthat::expect_identical(facts$exit_bar, 2L)
  reordered <- fill_rows[c(1L, 3L, 2L), , drop = FALSE]
  reordered$event_seq <- seq_len(nrow(reordered))
  reordered_replay <- ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(reordered, "AAA"),
      initial_cash = 1000)
  testthat::expect_false(identical(ledgr:::ledgr_position_facts_from_replay(reordered_replay, axis), facts))
  nonfill_rows <- fill_rows[1L, , drop = FALSE]
  nonfill_rows$event_id <- "entry"
  nonfill_rows$ts_utc <- axis[[2L]]
  nonfill_rows$event_seq <- 1L
  disposition <- ledgr:::ledgr_accounting_rows(event_id = "disposition", run_id = "same-bar", ts_utc = axis[[3L]],
      event_type = "DISPOSITION", instrument_id = "AAA", side = NA_character_, qty = 1, price = 90, fee = 0, event_seq = 2L,
      cash_delta = 90, position_delta = -1, source = "corporate_action_disposition", source_fact_id = "fact-1", disposition_policy_id = "test-policy",
      disposition_choice = "last_mark", disposition_basis = "evidence", mark_source = "current_close", mark_source_ts_utc = axis[[3L]],
      mark_age = 0L, affected_marked_exposure = 90, position_before = 1, realized_model_pnl = -10)
  replay <- ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(rbind(nonfill_rows, disposition),
      "AAA"), initial_cash = 1000)
  rebuilt <- ledgr:::ledgr_position_facts_from_replay(replay, axis)
  live <- ledgr:::ledgr_position_fact_state(1L)
  live <- ledgr:::ledgr_position_facts_apply(live, 1L, 0, 1, 2L, TRUE)
  live <- ledgr:::ledgr_position_facts_apply(live, 1L, 1, 0, 3L, FALSE)
  testthat::expect_identical(rebuilt, live)
  testthat::expect_true(is.na(rebuilt$entry_bar))
  testthat::expect_true(is.na(rebuilt$exit_bar))
  fills_only <- ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(nonfill_rows, "AAA"),
      initial_cash = 1000)
  testthat::expect_false(identical(ledgr:::ledgr_position_facts_from_replay(fills_only, axis), rebuilt))
  disposition_as_fill <- ledgr:::ledgr_position_fact_state(1L)
  disposition_as_fill <- ledgr:::ledgr_position_facts_apply(disposition_as_fill, 1L, 0, 1, 2L, TRUE)
  disposition_as_fill <- ledgr:::ledgr_position_facts_apply(disposition_as_fill, 1L, 1, 0, 3L, TRUE)
  testthat::expect_false(identical(disposition_as_fill, rebuilt))
})

# Compares carried and uncarried restarts with uninterrupted durable execution.
# ledgr-test-profile: review
testthat::test_that("durable restart preserves carried opening anchors", {
  ledgr_test_claim("LCL-1160", block = "LTB-1159", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  dates <- as.Date("2020-01-01") + 0:5
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", dates))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$rows <- list()
  strategy <- function(ctx, params) {
      seen$rows[[length(seen$rows) + 1L]] <- list(ts = ctx$ts_utc, entry_at = ctx$entry_at[["AAA"]],
          bars_since_entry = ctx$bars_since_entry[["AAA"]], entry_price = ctx$entry_price[["AAA"]],
          exit_at = ctx$exit_at[["AAA"]], bars_since_exit = ctx$bars_since_exit[["AAA"]])
      target <- ctx$hold()
      if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) target[["AAA"]] <- 2
      target
  }
  opening <- ledgr_opening(cash = 10000, positions = c(AAA = 2), cost_basis = c(AAA = 100))
  opening$carried <- list(lots = NULL, pending = NULL, frozen = character(), position_facts = list(instrument_id = "AAA",
      entry_at = "2020-01-01T00:00:00Z", exit_at = "2020-01-01T00:00:00Z"))
  exp <- ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero())
  seed_run <- ledgr_run(exp, run_id = "carried-facts-config")
  config <- seed_run$config
  close(seed_run)
  seen$rows <- list()
  substrate <- ledgr_test_config_substrate(config)
  live <- ledgr_run_config(config, run_id = "carried-facts-live", history_substrate = substrate)
  live_rows <- seen$rows
  seen$rows <- list()
  partial <- ledgr:::ledgr_run_fold(config, run_id = "carried-facts-resume", control = list(max_pulses = 2L), history_substrate = substrate)
  prefix_n <- length(seen$rows)
  ledgr_run_config(config, run_id = "carried-facts-resume", history_substrate = substrate)
  restarted_rows <- seen$rows[(prefix_n + 1L):length(seen$rows)]
  testthat::expect_equal(restarted_rows, live_rows)
  seen$rows <- list()
  plain <- config
  plain$opening <- unclass(ledgr_opening(cash = 10000))
  substrate <- ledgr_test_config_substrate(plain)
  partial <- ledgr:::ledgr_run_fold(plain, run_id = "facts-resume", control = list(max_pulses = 3L), history_substrate = substrate)
  before <- length(seen$rows)
  ledgr_run_config(plain, run_id = "facts-resume", history_substrate = substrate)
  restarted <- seen$rows[(before + 1L):length(seen$rows)]
  testthat::expect_length(restarted, length(dates))
  testthat::expect_identical(restarted[[1L]]$ts, "2020-01-01T00:00:00Z")
  testthat::expect_true(is.na(restarted[[1L]]$entry_at))
  testthat::expect_true(is.na(restarted[[1L]]$bars_since_entry))
  fourth <- restarted[[4L]]
  testthat::expect_equal(fourth$entry_at, as.POSIXct("2020-01-02", tz = "UTC"))
  testthat::expect_identical(fourth$bars_since_entry, 2)
  testthat::expect_true(is.finite(fourth$entry_price))
})

# Three contiguous walk-forward windows preserve entry and exit facts.
# ledgr-test-profile: review
testthat::test_that("three contiguous walk-forward windows retain entry and exit facts", {
  ledgr_test_claim("LCL-1162", block = "LTB-1161", rule = "contract-context-pulse-data", kind = "invariant", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  dates <- as.Date("2020-01-01") + 0:14
  sessions <- as.POSIXct(paste(dates, "21:00:00"), tz = "UTC")
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", sessions))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$rows <- list()
  strategy <- function(ctx, params) {
      rows <- seen$rows[[ctx$run_id]] %||% list()
      rows[[length(rows) + 1L]] <- list(ts = ctx$ts_utc, entry_at = ctx$entry_at[["AAA"]], exit_at = ctx$exit_at[["AAA"]],
          entry_age = ctx$bars_since_entry[["AAA"]], exit_age = ctx$bars_since_exit[["AAA"]])
      seen$rows[[ctx$run_id]] <- rows
      target <- ctx$hold()
      day <- substr(ctx$ts_utc, 1L, 10L)
      if (identical(day, "2020-01-04"))
          target[["AAA"]] <- 1
      if (identical(day, "2020-01-05"))
          target[["AAA"]] <- 0
      if (identical(day, "2020-01-06"))
          target[["AAA"]] <- 1
      target
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(sessions[[1L]], sessions[[3L]], sessions[[4L]], sessions[[7L]],
      fold_seq = 1L), ledgr_fold(sessions[[4L]], sessions[[7L]], sessions[[8L]], sessions[[10L]], fold_seq = 2L),
      ledgr_fold(sessions[[8L]], sessions[[10L]], sessions[[11L]], sessions[[13L]], fold_seq = 3L)), constructor = list(type_id = "position_fact_chain"))
  wf <- ledgr_walk_forward(exp, ledgr_grid_named(only = list(strategy = list())), folds, ledgr_rule_argmax("annualized_return"),
      opening_state_policy = "carry_test_state", no_selection = "previous", seed = 17L)
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  testthat::expect_length(wf$test_runs, 3L)
  rows <- lapply(wf$test_runs, function(run) seen$rows[[run$run_id]][[1L]])
  testthat::expect_equal(rows[[2L]]$entry_at, as.POSIXct("2020-01-07 21:00:00", tz = "UTC"))
  testthat::expect_equal(rows[[3L]]$entry_at, rows[[2L]]$entry_at)
  testthat::expect_equal(rows[[2L]]$exit_at, as.POSIXct("2020-01-06 21:00:00", tz = "UTC"))
  testthat::expect_equal(rows[[3L]]$exit_at, rows[[2L]]$exit_at)
  testthat::expect_identical(rows[[2L]]$entry_age, 1)
  testthat::expect_identical(rows[[3L]]$entry_age, 4)
  testthat::expect_identical(rows[[2L]]$exit_age, 2)
  testthat::expect_identical(rows[[3L]]$exit_age, 5)
})

testthat::test_that("preparation counters increment at one site per run and candidate", {
  ledgr_test_claim("LCL-1164", block = "LTB-1163", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  dates <- as.Date("2020-01-01") + 0:1
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", dates))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  observed <- new.env(parent = emptyenv())
  count <- function(name, f) {
      force(f)
      function(...) {
          observed[[name]] <- as.integer(observed[[name]] %||% 0L) + 1L
          f(...)
      }
  }
  testthat::local_mocked_bindings(ledgr_strategy_schedule_query = count("service", ledgr:::ledgr_strategy_schedule_query),
      ledgr_projection_feature_name_state = count("feature_names", ledgr:::ledgr_projection_feature_name_state),
      ledgr_projection_feature_lookup_state = count("feature_resolver", ledgr:::ledgr_projection_feature_lookup_state),
      ledgr_position_fact_fill_axis = count("fill_axis_map", ledgr:::ledgr_position_fact_fill_axis), .package = "ledgr")
  strategy <- function(ctx, params) {
      invisible(ctx$entry_price)
      invisible(ctx$entry_price)
      ctx$flat()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
  run <- ledgr_run(exp, run_id = "preparation-one-run")
  close(run)
  testthat::expect_identical(mget(c("service", "feature_resolver", "fill_axis_map", "feature_names"), observed), list(service = 1L,
      feature_resolver = 1L, fill_axis_map = 1L, feature_names = 1L))
  rm(list = ls(observed, all.names = TRUE), envir = observed)
  sweep <- ledgr_sweep(exp, ledgr_grid_named(a = list(strategy = list(tag = "a")), b = list(strategy = list(tag = "b"))),
      workers = 1L)
  testthat::expect_true(all(sweep$status == "DONE"))
  testthat::expect_identical(mget(c("service", "feature_resolver", "fill_axis_map", "feature_names"), observed), list(service = 2L,
      feature_resolver = 2L, fill_axis_map = 2L, feature_names = 2L))
})

testthat::test_that("scheduled decision skips still count absolute entry age", {
  ledgr_test_claim("LCL-1166", block = "LTB-1165", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "reused_lookup", "skip_calls_strategy", "targets_wrong_refusal"))
  seen <- new.env(parent = emptyenv())
  seen$rows <- list()
  strategy <- function(ctx, params) {
      rows <- seen$rows
      rows[[length(rows) + 1L]] <- list(ts = ctx$ts_utc, entry = ctx$entry_at[["AAA"]], age = ctx$bars_since_entry[["AAA"]])
      seen$rows <- rows
      target <- ctx$hold()
      if (length(rows) == 1L)
          target[["AAA"]] <- 1
      target
  }
  fixture <- history_fixture(strategy = strategy, features = list(), schedule = ledgr_schedule_dates(as.Date(c("2021-01-04",
      "2021-01-13"))))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  run <- ledgr_run(fixture$exp, run_id = "position-fact-skipped-decisions")
  close(run)
  testthat::expect_length(seen$rows, 2L)
  testthat::expect_equal(seen$rows[[2L]]$entry, fixture$axis[[2L]])
  testthat::expect_identical(seen$rows[[2L]]$age, 6)
})

testthat::test_that("ctx$buyable is eligibility and not a price plane", {
  ledgr_test_claim("LCL-0061", block = "LTB-0061", rule = "contract-context-pulse-data", kind = "reference")
  ids <- c("HALTED", "UNPRICED", "HELD_NONMEMBER", "MEMBER")
  bars <- data.frame(instrument_id = ids, ts_utc = rep(as.POSIXct("2020-01-02", tz = "UTC"), length(ids)), open = rep(10,
      length(ids)), high = rep(11, length(ids)), low = rep(9, length(ids)), close = c(10, NA_real_, 8, 12), volume = rep(100,
      length(ids)), stringsAsFactors = FALSE)
  ctx <- ledgr:::ledgr_pulse_context(run_id = "tradable", ts_utc = bars$ts_utc[[1L]], universe = ids, bars = bars,
      positions = stats::setNames(2, "HELD_NONMEMBER"), cash = 1000, equity = 1000)
  availability <- list(member = stats::setNames(c(TRUE, TRUE, FALSE, TRUE), ids), held = stats::setNames(c(FALSE,
      FALSE, TRUE, FALSE), ids), target_restricted = stats::setNames(c(TRUE, FALSE, TRUE, FALSE), ids), target_restriction_reason = stats::setNames(c("halted",
      "", "nonmember", ""), ids), priced = stats::setNames(c(TRUE, FALSE, TRUE, TRUE), ids), mark_age = stats::setNames(rep(0L,
      length(ids)), ids), risk_mark = stats::setNames(c(10, NA_real_, 8, 12), ids), mark_source = stats::setNames(c("current_close",
      "", "current_close", "current_close"), ids))
  ctx <- ledgr_test_context_build(ctx, bars = bars, positions = ctx$.positions, universe = ids, availability = availability)
  testthat::expect_identical(names(ctx$buyable)[ctx$buyable], c("UNPRICED", "MEMBER"))
  weights <- ledgr_weight_equal(names(ctx$buyable)[ctx$buyable])
  testthat::expect_error(ledgr_target_rebalance(ctx, weights = weights, index_leavers = "keep", capital_base = "total_equity"),
      NA)
  dense <- ledgr:::ledgr_pulse_context(run_id = "dense", ts_utc = bars$ts_utc[[1L]], universe = ids, bars = transform(bars,
      close = c(10, 0, -1, Inf)), cash = 1000, equity = 1000)
  testthat::expect_identical(names(dense$buyable)[dense$buyable], ids)
  availability$member[] <- FALSE
  empty <- ledgr_test_context_build(ctx, bars = bars, positions = ctx$.positions, universe = ids, availability = availability)
  targets <- empty$flat()
  targets[names(empty$buyable)[empty$buyable]] <- 1
  testthat::expect_identical(names(empty$buyable)[empty$buyable], character())
  testthat::expect_identical(targets, stats::setNames(rep(0, length(ids)), ids))
})

# Exercises runtime helper calls over the compact multi-instrument execution.
# ledgr-test-profile: heavy_protocol
testthat::test_that("runtime strategy contexts expose strategy authoring helpers", {
  ledgr_test_claim("LCL-1169", block = "LTB-1168", rule = "contract-context-pulse-data", kind = "invariant", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered", "write_in_loop", "zv_valued_prefix_reported"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  bars <- ledgr_test_compact_bars()
  snap <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  observed <- new.env(parent = emptyenv())
  observed$count <- 0L
  helper_strategy <- function(ctx, params) {
      if (!is.numeric(ctx$close) || !is.function(ctx$flat) || !is.numeric(ctx$position) || !is.function(ctx$hold)) {
          stop("runtime context accessors are missing")
      }
      if (is.function(ctx$cash) || is.function(ctx$equity)) {
          stop("cash/equity must remain scalar fields")
      }
      if (!identical(ctx$position[["TEST_A"]], unname(ctx$position[[match("TEST_A", ctx$universe)]]))) {
          stop("runtime scalar position does not match ctx$position")
      }
      expected_current <- stats::setNames(as.numeric(ctx$position), ctx$universe)
      if (!identical(ctx$hold(), expected_current)) {
          stop("runtime hold accessor does not match ctx$position")
      }
      observed$count <- observed$count + 1L
      targets <- ctx$flat()
      if (observed$count == 1L && ctx$close[["TEST_A"]] > 0) {
          targets["TEST_A"] <- 1
      }
      targets
  }
  testthat::expect_error(ledgr_test_run(snapshot = snap, strategy = helper_strategy, universe = c("TEST_A", "TEST_B"),
      start = "2020-01-01", end = max(bars$ts_utc), db_path = db_path, cost_model = ledgr_cost_zero()), NA)
  testthat::expect_gt(observed$count, 0L)
})

# Executes a durable mapped-feature strategy and checks its completion.
# ledgr-test-profile: heavy_protocol
testthat::test_that("feature-map strategies match across execution entrances", {
  ledgr_test_claim("LCL-1171", block = "LTB-1170", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(ret = ledgr_ind_returns(2))
  strategy <- function(ctx, params) {
      x <- ctx$ret[["AAA"]]
      if (!identical(x, ctx[["return_2"]][["AAA"]])) {
          stop("mapped feature value does not match scalar feature accessor")
      }
      targets <- ctx$flat()
      if (ledgr_passed_warmup(x) && x > 0) {
          targets["AAA"] <- 1
      }
      targets
  }
  exp <- ledgr_experiment(snapshot = snapshot, strategy = strategy, features = features, opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, params = list(), run_id = "feature-map-run")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(ledgr_run_info(snapshot, "feature-map-run")$status, "DONE")
})

testthat::test_that("pulse inspection uses the run feature path", {
  ledgr_test_claim("LCL-0100", block = "LTB-0100", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append", "feat_value_perturbed", "sizing_skip_recorded", "targets_wrong_refusal"))
  fixture <- ledgr_pulse_feature_parity_fixture()
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  counted <- ledgr_indicator(id = "counted_window", fn = function(window) {
      calls$n <- calls$n + 1L
      mean(window$close)
  }, requires_bars = 2, stable_after = 4)
  fixture$features <- c(fixture$features, list(counted))
  snapshot <- ledgr_snapshot_from_df(fixture$bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  feature_ids <- vapply(fixture$features, function(feature) feature$id, character(1))
  target_ts <- ledgr_iso_utc(tail(fixture$pulses, 1L))
  seen <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
      if (identical(ledgr_iso_utc(ctx$ts_utc), params$target_ts)) {
          values <- unlist(lapply(params$ids, function(id) {
              vapply(params$feature_ids, function(feature_id) {
                  ctx[[feature_id]][[id]]
              }, numeric(1))
          }), use.names = FALSE)
          names(values) <- as.vector(t(outer(params$ids, params$feature_ids, paste, sep = "::")))
          seen$values <- paste(names(values), format(values, digits = 17), sep = "=", collapse = ";")
          return(ledgr_strategy_result(ctx$flat(), values = seen$values))
      }
      ctx$flat()
  }
  experiment <- ledgr_experiment(snapshot, strategy, features = fixture$features, opening = ledgr_opening(cash = 10000),
      cost_model = ledgr_cost_zero(), portfolio_state = list(values = ""))
  run <- ledgr_run(experiment, params = list(target_ts = target_ts, ids = fixture$ids, feature_ids = feature_ids),
      run_id = "pulse-feature-parity")
  on.exit(close(run), add = TRUE)
  run_calls <- calls$n
  calls$n <- 0L
  encoded <- seen$values
  pieces <- strsplit(encoded, ";", fixed = TRUE)[[1L]]
  run_values <- stats::setNames(as.numeric(sub("^[^=]*=", "", pieces)), sub("=.*$", "", pieces))
  pulse <- ledgr_pulse_snapshot(snapshot, universe = fixture$ids, ts_utc = target_ts, features = fixture$features,
      cash = 10000)
  on.exit(close(pulse), add = TRUE)
  pulse_values <- ledgr_pulse_feature_values(pulse, fixture$ids, feature_ids)
  run_values <- run_values[names(pulse_values)]
  testthat::expect_identical(pulse_values, run_values)
  testthat::expect_identical(unname(pulse_values[paste0(fixture$ids, "::window_params")]), c(20, 20))
  testthat::expect_identical(unname(pulse_values[paste0(fixture$ids, "::series_path")]), c(40, 40))
  testthat::expect_gt(calls$n, 0L)
  testthat::expect_identical(calls$n, run_calls)
  testthat::expect_identical(unname(pulse[["counted_window"]]), c(110.5, 88))
})

testthat::test_that("fixed-quantity targets follow the selection", {
  ledgr_test_claim("LCL-0117", block = "LTB-0117", rule = "contract-strategy-decision-axis", kind = "reference")
  dense <- strategy_context_entrance_fixture()
  pick <- ledgr_selection(dense, where = c(TRUE, FALSE))
  testthat::expect_identical(unclass(ledgr_target_quantity(pick, dense, qty = 10)), c(AAA = 10, BBB = 0))
  none <- ledgr_selection(dense, ids = character())
  testthat::expect_identical(unclass(ledgr_target_quantity(none, dense, qty = 10)), c(AAA = 0, BBB = 0))
  warmup <- ledgr_selection(dense, where = c(NA, TRUE), missing = "exclude")
  testthat::expect_identical(unclass(ledgr_target_quantity(warmup, dense, qty = 7)), c(AAA = 0, BBB = 7))
  available <- strategy_context_entrance_fixture(availability = TRUE, positions = c(OLD = 2))
  testthat::expect_identical(unclass(ledgr_target_quantity(ledgr_selection(available), available, qty = 5)), c(AAA = 5,
      OLD = 2))
  for (bad in list(-1, NA_real_, Inf, c(1, 2), "10")) {
      testthat::expect_error(ledgr_target_quantity(pick, dense, qty = bad), class = "ledgr_invalid_strategy_helper")
  }
  testthat::expect_error(ledgr_target_quantity(ledgr_selection(c(AAA = TRUE, OLD = TRUE)), available, qty = 1), class = "ledgr_invalid_strategy_helper")
  testthat::expect_error(ledgr_target_quantity(c(AAA = TRUE, BBB = FALSE), dense, qty = 1), class = "ledgr_invalid_strategy_helper")
})

testthat::test_that("strategy contexts expose only current feature values", {
  ledgr_test_claim("LCL-0089", block = "LTB-0089", rule = "contract-context-pulse-data", kind = "negative")
  pulses <- as.POSIXct("2026-01-01", tz = "UTC") + 86400 * 0:2
  projection <- ledgr:::ledgr_runtime_projection(feature_values = list(signal = matrix(c(NA, NA, 11, 21, 12, 22),
      nrow = 2L)), universe = c("AAA", "BBB"), pulses_posix = pulses)
  bars <- data.frame(instrument_id = c("AAA", "BBB"), ts_utc = rep(pulses[[1L]], 2L), open = c(10, 20), high = c(10,
      20), low = c(10, 20), close = c(10, 20), volume = c(100, 100), stringsAsFactors = FALSE)
  ctx <- ledgr:::ledgr_pulse_context("bounded", pulses[[1L]], c("AAA", "BBB"), bars, cash = 100, equity = 100)
  ctx <- ledgr_test_context_build(ctx, bars = bars, universe = c("AAA", "BBB"), projection = projection, pulse_idx = 1L,
      feature_ids = "signal")
  ledgr_test_expect_refusal("context", "field__feature_projection", ctx$.feature_projection)
  ledgr_test_expect_refusal("context", "field__feature_pulse_idx", ctx$.feature_pulse_idx)
  ledgr_test_expect_refusal("context", "field__feature_ids", ctx$.feature_ids)
  testthat::expect_false(any(vapply(unclass(ctx), function(value) inherits(value, "ledgr_runtime_projection"), logical(1))))
  ledgr_test_expect_refusal("context", "field__feature_table_current", ctx$.feature_table_current)
  testthat::expect_identical(ctx[["signal"]][["AAA"]], NA_real_)
  testthat::expect_identical(ctx[["signal"]], c(AAA = NA_real_, BBB = NA_real_))
  first_table <- ledgr_pulse_features(ctx)
  testthat::expect_true(all(first_table$ts_utc == pulses[[1L]]))
  testthat::expect_equal(first_table$feature_value, c(NA_real_, NA_real_))
  testthat::expect_error(ctx[["future_signal"]][["AAA"]], class = "ledgr_unknown_context_field")
  second_bars <- bars
  second_bars$ts_utc <- pulses[[2L]]
  second <- ctx
  second$ts_utc <- ledgr_iso_utc(pulses[[2L]])
  second <- ledgr_test_context_build(second, bars = second_bars, universe = c("AAA", "BBB"), projection = projection,
      pulse_idx = 2L, feature_ids = "signal")
  testthat::expect_identical(second[["signal"]], c(AAA = 11, BBB = 21))
  second_table <- ledgr_pulse_features(second)
  testthat::expect_true(all(second_table$ts_utc == pulses[[2L]]))
  testthat::expect_equal(second_table$feature_value, c(11, 21))
  raw <- unclass(second)
  context_pos <- match("AAA", c("AAA", "BBB"))
  filtered_vector <- function(feature_name, default = NA_real_) {
      raw$.feature_vector(feature_name, default = default)[context_pos]
  }
  raw$.pulse_lookup$feature_vector <- filtered_vector
  filtered <- ledgr:::ledgr_pulse_context_build(raw$run_id, raw$ts_utc, "AAA", raw$.pulse_lookup, raw$.positions[context_pos],
      raw$cash, raw$equity, raw$state, feature_vector = filtered_vector)
  filtered_table <- ledgr_pulse_features(filtered)
  testthat::expect_identical(unique(filtered_table$instrument_id), "AAA")
})

# Compares documented fixed-basket, held-only and empty surfaces across several durable runs.
# ledgr-test-profile: review
testthat::test_that("authored surface table matches real callback contexts", {
  ledgr_test_claim("LCL-1176", block = "LTB-0091", rule = "contract-context-pulse-data", kind = "invariant")
  table <- strategy_context_surface_table()
  dates <- as.Date("2026-02-01") + 0:3
  bars <- data.frame(ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), instrument_id = "AAA", open = 10:13,
      high = 10:13, low = 10:13, close = 10:13, volume = 1000, stringsAsFactors = FALSE)
  dense_snapshot <- ledgr_snapshot_from_df(bars)
  membership_input <- data.frame(effective_from = as.POSIXct(paste(dates[1:2], "16:00:00"), tz = "UTC"), knowledge_time = as.POSIXct(paste(dates[1:2],
      "16:00:00"), tz = "UTC") - 1, source = "surface", stringsAsFactors = FALSE)
  membership_input$members <- list("AAA", character())
  membership <- ledgr_facts_membership_snapshots(membership_input, universe_id = "surface", complete = TRUE)
  availability_snapshot <- availability_runtime_fixture(days = 4L, membership = membership)
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(availability_snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(2))
  dense_seen <- new.env(parent = emptyenv())
  dense_seen$state <- list()
  availability_seen <- new.env(parent = emptyenv())
  availability_seen$state <- list()
  dense_run <- strategy_context_run_capture_updates(ledgr_experiment(opening = ledgr_opening(cash = 1e+05), dense_snapshot,
      strategy_context_surface_capture, features = features, cost_model = ledgr_cost_zero(), portfolio_state = list(step = 0L,
          top = "", plane = "", plane_lengths = "", plane_named = "", universe = "", members = "")), dense_seen)
  availability_run <- strategy_context_run_capture_updates(ledgr_experiment(availability_snapshot, strategy_context_surface_capture,
      universe = ledgr_universe_members("surface"), features = features, opening = ledgr_opening(cash = 1e+05, positions = c(AAA = 1),
          cost_basis = c(AAA = 10)), valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(),
      portfolio_state = list(step = 0L, top = "", plane = "", plane_lengths = "", plane_named = "", universe = "",
          members = "")), availability_seen)
  on.exit(close(dense_run), add = TRUE)
  on.exit(close(availability_run), add = TRUE)
  dense <- utils::tail(dense_seen$state, 1L)[[1L]]
  availability_history <- availability_seen$state
  held <- availability_history[[2L]]
  empty <- availability_history[[3L]]
  testthat::expect_identical(held$members, "")
  testthat::expect_identical(held$universe, "AAA")
  testthat::expect_identical(empty$members, "")
  testthat::expect_identical(empty$universe, "")
  decode <- function(value) {
      pieces <- strsplit(value, ";", fixed = TRUE)[[1L]]
      stats::setNames(sub("^[^=]*=", "", pieces), sub("=.*$", "", pieces))
  }
  assert_surface <- function(observed, mode) {
      expected <- table[table$applies == "all" | (mode == "availability" & table$applies == "availability"), ]
      for (scope in c("top", "plane")) {
          actual <- decode(observed[[scope]])
          wanted <- expected[expected$scope == scope, ]
          testthat::expect_identical(names(actual), wanted$member)
          shape_matches <- vapply(seq_len(nrow(wanted)), function(index) {
              strategy_context_surface_shape_matches(actual[[wanted$member[[index]]]], wanted$shape[[index]])
          }, logical(1))
          testthat::expect_true(all(shape_matches), info = paste(paste0(wanted$member[!shape_matches], "=", actual[wanted$member[!shape_matches]],
              " (documented ", wanted$shape[!shape_matches], ")"), collapse = "; "))
      }
      plane <- expected[expected$scope == "plane", ]
      lengths <- as.integer(strsplit(observed$plane_lengths, ",", fixed = TRUE)[[1L]])
      unnamed <- as.logical(strsplit(observed$plane_named, ",", fixed = TRUE)[[1L]])
      vector <- plane$shape != "function"
      axis_length <- if (identical(observed$universe, "")) {
          0L
      }
      else {
          length(strsplit(observed$universe, ",", fixed = TRUE)[[1L]])
      }
      testthat::expect_true(all(lengths[vector] == axis_length))
      testthat::expect_true(all(!unnamed[vector]))
  }
  assert_surface(dense, "dense")
  assert_surface(held, "availability")
  assert_surface(empty, "availability")
  local({
    dates <- as.Date("2026-02-01") + 0:3
    bars <- data.frame(ts_utc = rep(as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), each = 2L), instrument_id = rep(c("AAA",
        "BBB"), times = 4L), open = 10, high = 10, low = 10, close = 10, volume = 1000, stringsAsFactors = FALSE)
    dense_snapshot <- ledgr_snapshot_from_df(bars)
    on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
    dense_seen <- new.env(parent = emptyenv())
    dense_seen$state <- list()
    dense_run <- strategy_context_run_capture_updates(ledgr_experiment(opening = ledgr_opening(cash = 1e+05), dense_snapshot,
        eligibility_plane_capture, cost_model = ledgr_cost_zero(), portfolio_state = list(members_text = "", member_text = "",
            buyable_text = "", masked_text = "")), dense_seen)
    on.exit(close(dense_run), add = TRUE)
    dense_last <- utils::tail(dense_seen$state, 1L)[[1L]]
    testthat::expect_identical(dense_last$members_text, "AAA,BBB")
    testthat::expect_identical(dense_last$member_text, "TRUE,TRUE")
    testthat::expect_identical(dense_last$buyable_text, "TRUE,TRUE")
    testthat::expect_identical(dense_last$masked_text, "1,1")
    membership_input <- data.frame(effective_from = as.POSIXct(paste(as.Date("2020-01-01") + 0:1, "16:00:00"), tz = "UTC"),
        knowledge_time = as.POSIXct(paste(as.Date("2020-01-01") + 0:1, "16:00:00"), tz = "UTC") - 1, source = "eligibility",
        stringsAsFactors = FALSE)
    membership_input$members <- list("AAA", character())
    availability_snapshot <- availability_runtime_fixture(days = 3L, membership = ledgr_facts_membership_snapshots(membership_input,
        universe_id = "eligibility", complete = TRUE))
    on.exit(ledgr_snapshot_close(availability_snapshot), add = TRUE)
    availability_seen <- new.env(parent = emptyenv())
    availability_seen$state <- list()
    availability_run <- strategy_context_run_capture_updates(ledgr_experiment(availability_snapshot, eligibility_plane_capture,
        universe = ledgr_universe_members("eligibility"), opening = ledgr_opening(cash = 1e+05, positions = c(AAA = 1),
            cost_basis = c(AAA = 100)), valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(),
        portfolio_state = list(members_text = "", member_text = "", buyable_text = "", masked_text = "")), availability_seen)
    on.exit(close(availability_run), add = TRUE)
    ragged_seen <- availability_seen$state
    testthat::expect_identical(ragged_seen[[1L]]$buyable_text, "TRUE")
    testthat::expect_identical(ragged_seen[[1L]]$masked_text, "1")
    testthat::expect_identical(ragged_seen[[2L]]$members_text, "")
    testthat::expect_identical(ragged_seen[[2L]]$member_text, "FALSE")
    testthat::expect_identical(ragged_seen[[2L]]$buyable_text, "FALSE")
    testthat::expect_identical(ragged_seen[[2L]]$masked_text, "0")
  })
})

testthat::test_that("construction refuses a missing opening or cost model and admits an evidenced zero-cash book", {
  ledgr_test_claim("LCL-2002", block = "LTB-2002", rule = "contract-execution-decision-and-fill-contexts", kind = "negative")
  snapshot <- history_dense_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$hold()
  testthat::expect_error(ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment", regexp = "ledgr_opening")
  testthat::expect_error(ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1)),
    class = "ledgr_cost_model_unspecified", regexp = "ledgr_cost_zero")
  zero <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 0, positions = c(AAA = 1), cost_basis = c(AAA = 11)),
      cost_model = ledgr_cost_zero())
  testthat::expect_identical(zero$opening$cash, 0)
})

testthat::test_that("printing discloses the investor inputs, schedule queries are pure and a pre-attached schedule refuses", {
  ledgr_test_claim("LCL-0521", block = "LTB-0531", rule = "contract-availability-disclosure", kind = "negative")
  snapshot <- history_dense_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$hold()
  zero <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 0, positions = c(AAA = 1), cost_basis = c(AAA = 11)),
      cost_model = ledgr_cost_zero())
  experiment_text <- paste(utils::capture.output(print(zero)), collapse = "\n")
  plan_text <- paste(utils::capture.output(print(ledgr_experiment_plan(zero))), collapse = "\n")
  for (text in list(experiment_text, plan_text)) {
      testthat::expect_match(text, "Opening:", fixed = TRUE)
      testthat::expect_match(text, "cash=0", fixed = TRUE)
      testthat::expect_match(text, "positions=1", fixed = TRUE)
      testthat::expect_match(text, "Costs:", fixed = TRUE)
      testthat::expect_match(text, "ledgr cost model: zero cost", fixed = TRUE)
      testthat::expect_match(text, "Strategy schedule: every pulse", fixed = TRUE)
  }
  calls <- 0L
  ctx <- structure(list(.schedule_query = function(schedule) {
      calls <<- calls + 1L
      identical(schedule$type_id, "month_start")
  }), class = c("ledgr_pulse_context", "list"))
  declaration <- ledgr_schedule_month_start()
  testthat::expect_true(ledgr_schedule_due(ctx, declaration))
  testthat::expect_true(ledgr_schedule_due(ctx, declaration))
  testthat::expect_identical(calls, 2L)
  compiler_calls <- 0L
  hash_calls <- 0L
  validation_calls <- 0L
  weekly <- ledgr_schedule_week_start()
  monthly <- ledgr_schedule_month_start()
  validate_schedule <- ledgr:::ledgr_schedule_validate
  hash_schedule <- ledgr:::ledgr_strategy_schedule_hash_validated
  testthat::with_mocked_bindings({
    query <- ledgr:::ledgr_strategy_schedule_query(
      sessions = data.frame(),
      pulses_posix = as.POSIXct("2021-01-04", tz = "UTC") + 86400 * 0:7,
      strategy_params = list()
    )
    pulse <- 0L
    query_ctx <- structure(
      list(.schedule_query = function(schedule) {
        pulse <<- pulse + 1L
        query(schedule, pulse)
      }),
      class = c("ledgr_pulse_context", "list")
    )
    for (i in seq_len(8L)) {
      use_weekly <- i %% 2L == 1L
      testthat::expect_true(
        ledgr_schedule_due(query_ctx, if (use_weekly) weekly else monthly)
      )
    }
    testthat::expect_identical(validation_calls, 8L)
    testthat::expect_identical(hash_calls, 2L)
    testthat::expect_identical(compiler_calls, 2L)
  },
    ledgr_schedule_validate = function(schedule) {
      validation_calls <<- validation_calls + 1L
      validate_schedule(schedule)
    },
    ledgr_strategy_schedule_hash_validated = function(schedule) {
      hash_calls <<- hash_calls + 1L
      hash_schedule(schedule)
    },
    ledgr_compile_strategy_schedule = function(...) {
      compiler_calls <<- compiler_calls + 1L
      list(decision_due = if (compiler_calls == 1L) {
        rep(c(TRUE, FALSE), 4L)
      } else {
        rep(c(FALSE, TRUE), 4L)
      })
    },
    .package = "ledgr"
  )

  attached <- strategy
  attr(attached, "ledgr_schedule") <- unclass(ledgr_schedule_month_start())
  testthat::expect_error(ledgr_experiment(snapshot, attached, opening = ledgr_opening(cash = 1),
    cost_model = ledgr_cost_zero()), class = "ledgr_schedule_identity_mismatch", regexp = "schedule")
})

testthat::test_that("ledgr_target unwraps through the strategy target validator", {
  ledgr_test_claim("LCL-1185", block = "LTB-1184", rule = "contract-strategy-outputs", kind = "reference")
  universe <- c("AAA", "BBB")
  target <- ledgr_target(c(BBB = 2, AAA = 1), universe = universe)
  out <- ledgr:::ledgr_validate_strategy_targets(target, universe)
  testthat::expect_identical(out, c(AAA = 1, BBB = 2))
  testthat::expect_false(inherits(out, "ledgr_target"))
  testthat::expect_error(ledgr:::ledgr_validate_strategy_targets(ledgr_signal(c(AAA = 1, BBB = 2)), universe), "must not return `ledgr_signal` directly",
      fixed = TRUE, class = "ledgr_invalid_strategy_result")
  testthat::expect_error(ledgr:::ledgr_validate_strategy_targets(ledgr_weights(c(AAA = 0.5, BBB = 0.5)), universe),
      "must not return `ledgr_weights` directly", fixed = TRUE, class = "ledgr_invalid_strategy_result")
})

testthat::test_that("flat columns build once without forcing unread fields and expose only primitive accessors", {
  ledgr_test_claim("LCL-1188", block = "LTB-1188", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = rep(ts, 2L), instrument_id = c("BBB", "AAA"), open = c(20, 10), high = c(21, 11), low = c(19, 9), close = c(20.5, 10.5), volume = c(200, 100))
  features <- data.frame(ts_utc = rep(ts, 2L), instrument_id = c("AAA", "BBB"), feature_name = "score", feature_value = c(1, 2))
  positions <- c(AAA = 3, BBB = 0)
  counts <- new.env(parent = emptyenv())
  ctx <- ledgr:::ledgr_pulse_context("flat", ts, c("AAA", "BBB"), bars, features, positions, cash = 100, equity = 131.5)
  ctx$.pulse_lookup$build_counts <- counts
  testthat::expect_identical(ctx$close, c(AAA = 10.5, BBB = 20.5))
  testthat::expect_identical(ctx$position, c(AAA = 3, BBB = 0))
  testthat::expect_identical(ctx$held, c(AAA = TRUE, BBB = FALSE))
  testthat::expect_identical(ctx$buyable, c(AAA = TRUE, BBB = TRUE))
  testthat::expect_identical(ctx$holding_value, c(AAA = 31.5, BBB = 0))
  testthat::expect_identical(ctx$score, c(AAA = 1, BBB = 2))
  invisible(ctx$close)
  testthat::expect_identical(counts$close, 1L)
  testthat::expect_identical(counts$score, 1L)
  before_names <- names(ctx)
  utils::capture.output(str(ctx))
  testthat::expect_identical(names(ctx), before_names)
  testthat::expect_false(exists("open", counts, inherits = FALSE))
  bars$close[] <- 999
  positions[] <- 99
  testthat::expect_identical(ctx$close, c(AAA = 10.5, BBB = 20.5))
  testthat::expect_identical(ctx$position, c(AAA = 3, BBB = 0))
  ledgr_test_expect_refusal("context", "field_missing_column", ctx$missing_column)
  ledgr_test_expect_refusal("context", "field_vec", ctx$vec)
  ledgr_test_expect_refusal("context", "retired_feature", ctx$feature)
  local({
    ts <- "2020-01-02T00:00:00Z"
    bars <- data.frame(instrument_id = c("AAA", "BBB"), ts_utc = c(ts, ts), open = c(10, 20), high = c(11, 21), low = c(9,
        19), close = c(10.5, 20.5), stringsAsFactors = FALSE)
    ctx <- ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = c("AAA", "BBB"), bars = bars, cash = 1000,
        equity = 1000)
    testthat::expect_error(ctx$close[["AA"]], "subscript out of bounds", fixed = TRUE)
    testthat::expect_true(is.na(ctx$volume[["AAA"]]))
    testthat::expect_error(ctx$flat(default = NA_real_), "`default` must be a finite numeric scalar", fixed = TRUE)
  })
  local({
    ts <- "2020-01-02T00:00:00Z"
    universe <- c("A", "B")
    bars <- data.frame(instrument_id = universe, ts_utc = c(ts, ts), open = c(10, 20), high = c(11, 21), low = c(9,
        19), close = c(10.5, 20.5), volume = c(100, 200), stringsAsFactors = FALSE)
    positions <- stats::setNames(c(3), "B")
    ctx <- ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = universe, bars = bars, positions = positions,
        cash = 1000, equity = 1061.5)
    for (retired in c("bars", "bar", "feature_table", "features_wide")) {
        testthat::expect_error(ctx[[retired]], class = "ledgr_unknown_context_field")
    }
    testthat::expect_true(is.numeric(ctx$open))
    testthat::expect_true(is.numeric(ctx$high))
    testthat::expect_true(is.numeric(ctx$low))
    testthat::expect_true(is.numeric(ctx$close))
    testthat::expect_true(is.numeric(ctx$volume))
    testthat::expect_true(is.numeric(ctx$position))
    testthat::expect_true(is.function(ctx$flat))
    testthat::expect_true(is.function(ctx$hold))
    ledgr_test_expect_refusal("context", "field_idx", ctx$idx)
    ledgr_test_expect_refusal("context", "field_tradable", ctx$tradable)
    ledgr_test_expect_refusal("context", "field_positions", ctx$positions)
    ledgr_test_expect_refusal("context", "field_targets", ctx$targets)
    ledgr_test_expect_refusal("context", "field_current_targets", ctx$current_targets)
    ledgr_test_expect_refusal("context", "field_safety_state", ctx$safety_state)
    testthat::expect_equal(ctx$open[["A"]], 10)
    testthat::expect_equal(ctx$high[["A"]], 11)
    testthat::expect_equal(ctx$low[["A"]], 9)
    testthat::expect_equal(ctx$close[["A"]], 10.5)
    testthat::expect_equal(ctx$volume[["B"]], 200)
    testthat::expect_null(names(ctx$close[["A"]]))
    testthat::expect_identical(match("A", ctx$universe), 1L)
    testthat::expect_identical(match("Z", ctx$universe), NA_integer_)
    ledgr_test_expect_refusal("context", "field_vec", ctx$vec)
    testthat::expect_equal(ctx$open, c(A = 10, B = 20))
    testthat::expect_equal(ctx$high, c(A = 11, B = 21))
    testthat::expect_equal(ctx$low, c(A = 9, B = 19))
    testthat::expect_equal(ctx$close, c(A = 10.5, B = 20.5))
    testthat::expect_equal(ctx$volume, c(A = 100, B = 200))
    testthat::expect_equal(ctx$position, c(A = 0, B = 3))
    testthat::expect_equal(ctx$position[["A"]], 0)
    testthat::expect_equal(ctx$position[["B"]], 3)
    testthat::expect_identical(ctx$flat(), stats::setNames(c(0, 0), universe))
    testthat::expect_identical(ctx$flat(default = 2), stats::setNames(c(2, 2), universe))
    testthat::expect_identical(ctx$hold(), stats::setNames(c(0, 3), universe))
    testthat::expect_identical(names(ctx$buyable)[ctx$buyable], universe)
    testthat::expect_true(is.numeric(ctx$cash))
    testthat::expect_true(is.numeric(ctx$equity))
    testthat::expect_false(is.function(ctx$cash))
    testthat::expect_false(is.function(ctx$equity))
    testthat::expect_true(is.environment(ctx$.pulse_lookup))
    testthat::expect_false(any(vapply(as.list.environment(ctx$.pulse_lookup, all.names = TRUE), is.data.frame, logical(1))))
  })
})

testthat::test_that("strict scalar series retain missingness fingerprints and gap parity", {
  ledgr_test_claim("LCL-1189", block = "LTB-1189", rule = "contract-context-strict-features", kind = "negative")
  local({
    strict <- indicator_history_substrate(c(100, 101, NA, 103), policy = ledgr_history_policy(price_carry = NULL))
    sma <- ledgr_ind_sma(2)
    dense_sma <- sma
    dense_sma$gap_contract <- NULL
    testthat::expect_equal(indicator_feature_values(strict, sma), c(NA, 100.5, NA, NA))
    testthat::expect_identical(ledgr_indicator_fingerprint(sma), ledgr_indicator_fingerprint(dense_sma))
    disagreeing <- ledgr_indicator("disagreeing", function(window) mean(window$close), requires_bars = 2, series_fn = function(bars,
        params) rep(0, nrow(bars)), gap_contract = "strict_window")
    testthat::expect_error(indicator_feature_values(strict, disagreeing), class = "ledgr_indicator_gap_parity")
  })
})

# Two durable references compare helper economics and fn-only values with memory sweeps.
# ledgr-test-profile: review
testthat::test_that("run and sweep features and helper economics agree", {
  ledgr_test_claim("LCL-1172", block = "LTB-1190", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "raw_notice_with_evidence", "reused_lookup", "sizing_rows_after_decisions", "sizing_skip_recorded", "targets_wrong_refusal"))
  local({
    db_path <- tempfile(fileext = ".duckdb")
    on.exit(unlink(db_path), add = TRUE)
    bars <- data.frame(ts_utc = rep(ledgr_utc(c("2020-01-01", "2020-01-02", "2020-01-03", "2020-01-04")), each = 2),
        instrument_id = rep(c("AAA", "BBB"), 4), open = c(100, 100, 105, 99, 110, 98, 115, 97), high = c(100, 100,
            105, 99, 110, 98, 115, 97), low = c(100, 100, 105, 99, 110, 98, 115, 97), close = c(100, 100, 105, 99,
            110, 98, 115, 97), volume = rep(1000, 8))
    snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    strategy <- function(ctx, params) {
        signal <- ledgr_signal(ctx, values = ctx[[paste0("return_", params$lookback)]])
        selection <- ledgr_select_top(signal, n = params$n)
        weights <- ledgr_weight_equal(selection)
        ledgr_target_rebalance(ctx, weights = weights, invest_fraction = params$equity_fraction)
    }
    exp <- ledgr_experiment(snapshot = snapshot, strategy = strategy, features = list(ledgr_ind_returns(2)), opening = ledgr_opening(cash = 1000),
        cost_model = ledgr_cost_zero())
    bt <- ledgr_run(exp, params = list(lookback = 2, n = 1, equity_fraction = 0.5), run_id = "helper-reference")
    on.exit(close(bt), add = TRUE)
    sweep <- ledgr_sweep(exp, ledgr_grid_named(candidate = list(strategy = list(lookback = 2, n = 1, equity_fraction = 0.5))))
    fills <- ledgr_results(bt, what = "fills")
    equity <- ledgr_results(bt, what = "equity")
    testthat::expect_gt(nrow(fills), 0L)
    testthat::expect_true(all(fills$instrument_id %in% c("AAA", "BBB")))
    testthat::expect_identical(sweep$status, "DONE")
    testthat::expect_equal(sweep$final_equity[[1L]], equity$equity[[nrow(equity)]], tolerance = 1e-12)
  })
  local({
    snapshot <- ledgr_snapshot_from_df(ledgr_test_sweep_bars(4L))
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    observed <- new.env(parent = emptyenv())
    observed$mode <- "sweep"
    observed$sweep <- numeric()
    observed$run <- numeric()
    ind <- ledgr_indicator(id = "custom_close", fn = function(window) tail(window$close, 1), requires_bars = 1)
    strategy <- function(ctx, params) {
        value <- ctx[["custom_close"]][["AAA"]]
        observed[[observed$mode]] <- c(observed[[observed$mode]], value)
        targets <- ctx$flat()
        targets["AAA"] <- if (value > 101)
            1
        else 0
        targets
    }
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = list(ind), cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(candidate = list(strategy = list()))
    out <- ledgr_sweep(exp, grid)
    observed$mode <- "run"
    bt <- ledgr_run(exp, params = list(), run_id = "feature-parity-run")
    on.exit(close(bt), add = TRUE)
    testthat::expect_identical(out$status[[1]], "DONE")
    testthat::expect_equal(observed$sweep, observed$run)
  })
})

# Compares fixed-basket and declared-session feature values through two durable runs.
# ledgr-test-profile: review
testthat::test_that("real callbacks expose only their current feature values", {
  ledgr_test_claim("LCL-1175", block = "LTB-1191", rule = "contract-context-pulse-data", kind = "negative")
  dates <- as.Date("2026-01-01") + 0:4
  dense_bars <- data.frame(ts_utc = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"), instrument_id = "AAA", open = 101:105,
      high = 101:105, low = 101:105, close = 101:105, volume = 1000, stringsAsFactors = FALSE)
  dense_snapshot <- ledgr_snapshot_from_df(dense_bars)
  availability_snapshot <- availability_runtime_fixture(days = 5L)
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(availability_snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(2))
  dense_seen <- new.env(parent = emptyenv())
  dense_seen$state <- list()
  availability_seen <- new.env(parent = emptyenv())
  availability_seen$state <- list()
  dense_run <- strategy_context_run_capture_updates(ledgr_experiment(opening = ledgr_opening(cash = 1e+05), dense_snapshot,
      strategy_context_projection_capture, features = features, cost_model = ledgr_cost_zero(), portfolio_state = list(entry = "",
          projection_exposed = FALSE)), dense_seen)
  availability_run <- strategy_context_run_capture_updates(ledgr_experiment(opening = ledgr_opening(cash = 1e+05), availability_snapshot,
      strategy_context_projection_capture, features = features, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(),
      portfolio_state = list(entry = "", projection_exposed = FALSE)), availability_seen)
  on.exit(close(dense_run), add = TRUE)
  on.exit(close(availability_run), add = TRUE)
  expected <- c("NA|NA|NA", "101.5|101.5|101.5", "102.5|102.5|102.5", "103.5|103.5|103.5", "104.5|104.5|104.5")
  dense_state <- dense_seen$state
  availability_state <- availability_seen$state
  testthat::expect_identical(vapply(dense_state, `[[`, character(1L), "entry"), expected)
  testthat::expect_identical(vapply(availability_state, `[[`, character(1L), "entry"), expected)
  testthat::expect_identical(vapply(dense_state, `[[`, logical(1L), "projection_exposed"), rep(FALSE, length(expected)))
  testthat::expect_identical(vapply(availability_state, `[[`, logical(1L), "projection_exposed"), rep(FALSE, length(expected)))
})

# Compares helper and hand-authored strategies through two durable executions.
# ledgr-test-profile: review
testthat::test_that("fixed-quantity helper fills equal hand-authored targets", {
  ledgr_test_claim("LCL-1187", block = "LTB-1193", rule = "contract-strategy-decision-axis", kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:29)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  pipeline <- function(ctx, params) {
      ledgr_target_quantity(ledgr_selection(ctx, where = ctx[["return_5"]] > 0, missing = "exclude"), ctx, params$qty)
  }
  by_hand <- function(ctx, params) {
      ret <- ctx[["return_5"]]
      targets <- ctx$flat()
      targets[which(ret > 0)] <- params$qty
      targets
  }
  run_fills <- function(strategy, run_id) {
      exp <- ledgr_experiment(snapshot, strategy, features = list(ledgr_ind_returns(5)), opening = ledgr_opening(cash = 10000),
          cost_model = ledgr_cost_zero())
      bt <- suppressWarnings(ledgr_run(exp, params = list(qty = 3), run_id = run_id))
      on.exit(close(bt), add = TRUE)
      fills <- as.data.frame(ledgr_results(bt, what = "fills"))
      fills[, intersect(c("ts_utc", "instrument_id", "side", "qty", "price", "fee"), names(fills))]
  }
  from_pipeline <- run_fills(pipeline, "quantity_pipeline")
  from_hand <- run_fills(by_hand, "quantity_by_hand")
  testthat::expect_gt(nrow(from_pipeline), 0L)
  testthat::expect_equal(from_pipeline, from_hand)
})

testthat::test_that("documented context rows are unique and inspected eligibility planes are exact", {
  ledgr_test_claim("LCL-1192", block = "LTB-1192", rule = "contract-context-pulse-data", kind = "reference")
  table <- strategy_context_surface_table()
  testthat::expect_identical(anyDuplicated(table[, c("scope", "member")]), 0L)
  testthat::expect_true(all(table$applies %in% c("all", "availability")))
  local({
    dates <- as.Date("2026-02-01") + 0:3
    bars <- data.frame(ts_utc = rep(as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), each = 2L), instrument_id = rep(c("AAA",
        "BBB"), times = 4L), open = 10, high = 10, low = 10, close = 10, volume = 1000, stringsAsFactors = FALSE)
    dense_snapshot <- ledgr_snapshot_from_df(bars)
    on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
    pulse <- ledgr_pulse_snapshot(dense_snapshot, universe = c("AAA", "BBB"), ts_utc = as.POSIXct(paste(dates[[2L]],
        "16:00:00"), tz = "UTC"))
    on.exit(close(pulse), add = TRUE)
    testthat::expect_identical(pulse$members, c("AAA", "BBB"))
    testthat::expect_identical(pulse$member, c(AAA = TRUE, BBB = TRUE))
    testthat::expect_identical(pulse$buyable, c(AAA = TRUE, BBB = TRUE))
    pulse_masked <- pulse$flat()
    pulse_masked[pulse$buyable & pulse$close > 0] <- 1
    testthat::expect_identical(pulse_masked, c(AAA = 1, BBB = 1))
  })
})

# Executes the zero-cash book and mixed-cadence scheduling through durable runs and memory sweeps.
# ledgr-test-profile: review
testthat::test_that("zero-cash valuation and mixed-cadence scheduling agree across run and sweep", {
  ledgr_test_claim("LCL-1183", block = "LTB-1194", rule = "contract-availability-disclosure", kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "lost_parent", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- history_dense_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$hold()
  zero <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 0, positions = c(AAA = 1), cost_basis = c(AAA = 11)),
      cost_model = ledgr_cost_zero())
  testthat::expect_identical(zero$opening$cash, 0)
  zero_run <- ledgr_run(zero, run_id = "schedule-zero-cash-opening")
  on.exit(close(zero_run), add = TRUE)
  zero_equity <- ledgr_results(zero_run, "equity")
  testthat::expect_gt(nrow(zero_equity), 0L)
  testthat::expect_true(all(zero_equity$equity > 0))
  due_strategy <- function(ctx, params) {
      ledgr_schedule_due(ctx, ledgr_schedule_month_start())
      ctx$hold()
  }
  dense_due <- ledgr_experiment(snapshot, due_strategy, opening = ledgr_opening(cash = 1), cost_model = ledgr_cost_zero())
  testthat::expect_error(ledgr_run(dense_due, run_id = "schedule-dense-due-run"), class = "ledgr_schedule_sessions_required")
  dense_sweep <- ledgr_sweep(dense_due, ledgr_grid_named(one = list(strategy = list())), seed = 532L)
  testthat::expect_identical(dense_sweep$status, "FAILED")
  testthat::expect_identical(dense_sweep$error_class, "ledgr_strategy_error")
  testthat::expect_match(dense_sweep$error_msg, "declared venue-session axis", fixed = TRUE)
  seen <- new.env(parent = emptyenv())
  stop_strategy <- function(ctx, params) {
      decision_day <- substr(ctx$ts_utc, 1L, 10L)
      dates <- paste(c(ctx$state$dates, decision_day), collapse = ",")
      due <- paste(c(ctx$state$due, as.character(ledgr_schedule_due(ctx, ledgr_schedule_weekday("wednesday")))),
          collapse = ",")
      dates <- sub("^,", "", dates)
      due <- sub("^,", "", due)
      seen$dates <- dates
      seen$due <- due
      targets <- if (identical(decision_day, "2021-01-05"))
          ctx$flat()
      else ctx$hold()
      ledgr_strategy_result(targets, dates = dates, due = due)
  }
  fixture <- history_fixture(strategy = stop_strategy, features = list(), opening = ledgr_opening(cash = 1000,
      positions = c(AAA = 1), cost_basis = c(AAA = 11)), portfolio_state = list(dates = "", due = ""))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  run <- ledgr_run(fixture$exp, run_id = "schedule-mixed-cadence-stop")
  on.exit(close(run), add = TRUE, after = FALSE)
  fills <- ledgr_results(run, "fills")
  testthat::expect_identical(strsplit(seen$dates, ",", fixed = TRUE)[[1L]], as.character(fixture$days))
  testthat::expect_identical(strsplit(seen$due, ",", fixed = TRUE)[[1L]] == "TRUE", as.integer(format(fixture$days,
      "%u")) == 3L)
  testthat::expect_identical(fills$side, "SELL")
  testthat::expect_identical(as.Date(fills$ts_utc), as.Date("2021-01-06"))
  sweep <- ledgr_sweep(fixture$exp, ledgr_grid_named(one = list(strategy = list())), seed = 531L)
  testthat::expect_identical(sweep$status, "DONE")
  testthat::expect_equal(sweep$final_equity[[1L]], tail(ledgr_results(run, "equity")$equity, 1L))
})
