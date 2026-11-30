# Strategy outputs and helper values (contracts.md#contract-strategy-outputs).
# Declared patches: contracts.md#contract-availability-context-and-state.
# Reference: recorded R3/R4/R5 boundary values, including all attributes,
# and a small diagnostic prefix from the pin's sizing-notice run.
# Invariant: shared conservation and lookahead checkers on that cached run.
# Negative: recorded classes and literal messages for malformed inputs.
# Not tested here: schedule transport, workers, restart, walk-forward, derived
# readers and the full helper guard matrix; their old witnesses are retained.

strategy_boundary_inputs <- function() {
  ids <- c("CCC", "AAA", "BBB")
  nmd <- function(x) stats::setNames(x, ids)
  ctx <- list(universe = ids, close = nmd(c(37.13, 101.7, 9.83)), equity = 1e6,
    position = nmd(c(10, 0, 0)), holding_value = nmd(c(371.3, 0, 0)),
    buyable = nmd(c(TRUE, TRUE, TRUE)), member = nmd(c(TRUE, TRUE, TRUE)))
  helper <- ledgr_target_rebalance(ctx, weights = nmd(c(0.2, 0.3, 0.1)), invest_fraction = 0.9)
  reorder <- unclass(helper)[c(2, 3, 1)]
  attributes(reorder) <- c(attributes(unclass(helper))[setdiff(names(attributes(unclass(helper))), "names")],
    list(names = ids[c(2, 3, 1)]))
  class(reorder) <- class(helper)
  bad_helper <- helper; bad_helper[[2L]] <- NaN
  extra_class <- helper; class(extra_class) <- c("mine", class(helper))
  targets <- list(plain_in_order = nmd(c(1, 2, 3)), plain_integer_in_order = nmd(1:3),
    plain_reordered = nmd(c(1, 2, 3))[c(2, 3, 1)], plain_extra_attribute = structure(nmd(c(1, 2, 3)), note = 1),
    helper_in_order = helper, helper_reordered = reorder,
    helper_empty_axis = ledgr_target(numeric(), universe = character(), origin = "review"),
    empty_axis_empty_targets = stats::setNames(numeric(), character()), plain_unnamed = c(1, 2, 3),
    plain_nan = nmd(c(1, NaN, 3)), helper_nan = bad_helper, helper_extra_class = extra_class,
    helper_missing_instrument = helper[1:2],
    signal_intermediate = structure(nmd(c(1, 0, 1)), class = c("ledgr_signal", "numeric")),
    extra_instrument = c(nmd(c(1, 2, 3)), ZZZ = 4), duplicate_names = stats::setNames(c(1, 2, 3), c("CCC", "AAA", "AAA")),
    character_targets = nmd(c("1", "2", "3")), list_targets = as.list(nmd(c(1, 2, 3))))
  R3 <- lapply(names(targets), function(id) {
    raw <- targets[[id]]
    axis <- if (id %in% c("helper_empty_axis", "empty_axis_empty_targets")) character() else ids
    function() ledgr:::ledgr_validate_strategy_targets(raw, axis, allow_empty = TRUE,
      axis_ok = ledgr:::ledgr_targets_axis_ok(axis), axis_attr = list(names = axis))
  })
  names(R3) <- names(targets)
  ev <- attr(helper, "sizing_evidence")
  tg <- ledgr:::ledgr_validate_strategy_targets(helper, ids, allow_empty = TRUE)
  pos <- as.numeric(ctx$position); mark <- as.numeric(ctx$close)
  one <- function(x, targets = tg, position = pos, marks = mark) {
    force(x); force(targets); force(position); force(marks)
    function() ledgr:::ledgr_validate_sizing_evidence(x, targets = targets,
      context_ids = ids, position = position, mark = marks)
  }
  mod <- function(f) f(ev)
  R4 <- list(valid = one(ev), null = one(NULL),
    stale_rounded = one(ev, targets = local({ x <- tg; x[[1L]] <- x[[1L]] + 1; x })),
    stale_position = one(ev, position = pos + c(1, 0, 0)), stale_price = one(ev, marks = mark * 1.01),
    wrong_class = one(mod(function(x) { class(x) <- "list"; x })),
    length_mismatch = one(mod(function(x) { x$price <- x$price[1:2]; x })),
    requested_nan = one(mod(function(x) { x$requested_quantity[[1L]] <- NaN; x })),
    unavailable_row_valid = one(mod(function(x) {
      x$reason_code[[3L]] <- "sizing_unavailable"; x$requested_quantity[[3L]] <- NA
      x$pre_floor_quantity[[3L]] <- NA; x$price[[3L]] <- NA; x
    })),
    unavailable_row_with_price = one(mod(function(x) {
      x$reason_code[[3L]] <- "sizing_unavailable"; x$requested_quantity[[3L]] <- NA
      x$pre_floor_quantity[[3L]] <- NA; x
    })),
    unavailable_row_with_quantities = one(mod(function(x) {
      x$reason_code[[3L]] <- "sizing_unavailable"; x$price[[3L]] <- NA; x
    })),
    atomic_numeric = one(1), empty_list_classed = one(structure(list(), class = "ledgr_sizing_evidence")),
    column_classed_plain = one(mod(function(x) { x$price <- structure(x$price, class = "plain_units"); x })),
    column_subset_dispatch = one(structure(list(instrument_id = "AAA",
      requested_quantity = structure(0, class = "review_quantity"), pre_floor_quantity = 0,
      rounded_quantity = 0, price = NA_real_, position_before = 0, reason_code = "sizing_zero_target"),
      class = "ledgr_sizing_evidence"), targets = c(0, 0, 0), position = c(0, 0, 0)))
  decl <- ledgr:::ledgr_strategy_state_normalize(asset_state = list(above = FALSE, w = 0.5, tag = "x"),
    portfolio_state = list(k = 0L, x = 1.5, on = TRUE))
  fields <- decl$fields; names(fields) <- vapply(fields, function(x) x$name, "")
  defaults <- ledgr:::ledgr_strategy_state_default_scalars(decl)
  state <- ledgr:::ledgr_strategy_state_defaults(decl, ids, default_scalars = defaults)
  reset <- list(above = nmd(c(NA, TRUE, FALSE)), w = nmd(c(0.4, NA, 0.6)), tag = nmd(c("p", NA, "r")),
    k = NA_integer_, x = NA_real_, on = NA)[names(state)]
  patch <- function(update) {
    force(update)
    function() ledgr:::ledgr_strategy_state_apply_values(state, update, decl, ids, patch = TRUE,
      default_scalars = defaults, fields = fields, axis_attr = list(names = ids), state_names = names(state), names_ok = TRUE)
  }
  values <- list(
    asset_logical_named = list("above", nmd(c(TRUE, FALSE, TRUE))),
    asset_logical_na = list("above", nmd(c(NA, FALSE, TRUE))),
    asset_double_named = list("w", nmd(c(0.1, 0.2, 0.3))),
    asset_double_na = list("w", nmd(c(NA, 0.2, 0.3))),
    asset_double_nan = list("w", nmd(c(NaN, 0.2, 0.3))),
    asset_double_inf = list("w", nmd(c(Inf, 0.2, 0.3))),
    asset_character = list("tag", nmd(c("a", "b", "c"))),
    asset_broadcast_scalar = list("above", TRUE),
    asset_reordered_names = list("above", stats::setNames(c(TRUE, FALSE, TRUE), rev(ids))),
    asset_unnamed_full = list("above", c(TRUE, FALSE, TRUE)),
    asset_partial_names = list("above", stats::setNames(c(TRUE, FALSE), ids[1:2])),
    asset_wrong_type = list("above", nmd(c(1, 0, 1))),
    asset_classed = list("above", structure(nmd(c(TRUE, FALSE, TRUE)), class = "myclass")),
    asset_extra_attribute = list("above", structure(nmd(c(TRUE, FALSE, TRUE)), note = 1)),
    asset_integer_for_double = list("w", nmd(1:3)), portfolio_integer = list("k", 3L),
    portfolio_integer_na = list("k", NA_integer_), portfolio_double = list("x", 2.5),
    portfolio_double_nan = list("x", NaN), portfolio_logical = list("on", FALSE),
    portfolio_named_scalar = list("k", c(a = 3L)), portfolio_length_two = list("k", c(1L, 2L)),
    portfolio_double_for_integer = list("k", 3), portfolio_attribute = list("k", structure(3L, note = 1)))
  R5 <- lapply(values, function(x) {
    force(x)
    function() ledgr:::ledgr_strategy_state_validate_value(x[[2L]], fields[[x[[1L]]]], ids, axis_attr = list(names = ids))
  })
  names(R5) <- paste0("value_", names(values))
  full <- list(above = nmd(c(TRUE, TRUE, FALSE)), w = nmd(c(0.4, 0.5, 0.6)),
    tag = nmd(c("p", "q", "r")), k = 4L, x = 0.25, on = FALSE)[names(state)]
  list(R3 = R3, R4 = R4, R5 = c(R5, list(patch_full_with_reset = patch(reset),
    patch_broadcast = patch(list(above = TRUE, w = 0.9)), patch_reordered = patch(rev(full)),
    patch_subset = patch(list(k = 7L)), patch_unknown_field = patch(list(k = 1L, zzz = 2)),
    patch_data_frame = patch(data.frame(k = 1L)), patch_not_a_list = patch(5L))))
}

strategy_boundary_check <- function(group, refusal) {
  frozen <- ledgr_test_frozen("strategy-outputs", "boundary-cases.csv")
  frozen <- frozen[frozen$group == group & (!is.na(frozen$class)) == refusal, ]
  cases <- strategy_boundary_inputs()[[group]]
  # The recorded column method makes fallback subsetting observable. Register
  # locally so namespace dispatch sees the same method as the pin witness did.
  testthat::local_mocked_s3_method("[", "review_quantity", function(x, i) NA_real_)
  for (i in seq_len(nrow(frozen))) {
    actual <- tryCatch(cases[[frozen$case[[i]]]](), error = identity)
    if (refusal) {
      testthat::expect_s3_class(actual, frozen$class[[i]])
      testthat::expect_identical(conditionMessage(actual), frozen$message[[i]], info = frozen$case[[i]])
    } else {
      testthat::expect_identical(actual, eval(str2lang(frozen$value[[i]])), info = frozen$case[[i]])
    }
  }
}

testthat::test_that("plain and helper targets normalize to the pin's exact values and attributes", {
  ledgr_test_claim("LCL-0860", block = "LTB-0860", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("targets_empty_helper_taken", "targets_helper_attributes_kept", "targets_helper_reorder_accepted"))
  strategy_boundary_check("R3", FALSE)
})

testthat::test_that("malformed, incomplete and intermediate targets retain their recorded refusal", {
  ledgr_test_claim("LCL-0861", block = "LTB-0861", rule = "contract-strategy-outputs", kind = "negative")
  strategy_boundary_check("R3", TRUE)
})

testthat::test_that("valid, stale and classed sizing evidence preserves the recorded outcome", {
  ledgr_test_claim("LCL-0862", block = "LTB-0862", rule = "contract-strategy-outputs", kind = "reference",
    faults = "sizing_stale_not_detected")
  strategy_boundary_check("R4", FALSE)
})

testthat::test_that("malformed sizing shape and values refuse before incidental field access", {
  ledgr_test_claim("LCL-0863", block = "LTB-0863", rule = "contract-strategy-outputs", kind = "negative",
    faults = c("sizing_field_before_shape", "sizing_requested_unchecked", "sizing_unavailable_on_plain_path", "sizing_classed_column_taken"))
  strategy_boundary_check("R4", TRUE)
})

testthat::test_that("state values, broadcasts, reordered patches and missing resets preserve the pin's exact axes and types", {
  ledgr_test_claim("LCL-0864", block = "LTB-0864", rule = "contract-availability-context-and-state", kind = "reference",
    faults = c("state_reset_skipped", "state_broadcast_accepted"))
  strategy_boundary_check("R5", FALSE)
})

testthat::test_that("invalid state values, fields and patch containers retain their recorded refusals", {
  ledgr_test_claim("LCL-0865", block = "LTB-0865", rule = "contract-availability-context-and-state", kind = "negative", faults = "patch_container")
  strategy_boundary_check("R5", TRUE)
})

# One durable recorded workload, shared by its reference and invariant blocks.
testthat::test_that("sizing rows and portfolio intent retain the pin's values, reasons and order", {
  ledgr_test_claim("LCL-0866", block = "LTB-0866", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("sizing_intent_dropped", "raw_notice_with_evidence"))
  run <- ledgr_test_reference("sizing_notice")
  frozen <- ledgr_test_frozen("strategy-outputs", "sizing-diagnostics.csv")
  got <- run$diagnostics[run$diagnostics$ts_utc <= as.POSIXct("2021-01-07", tz = "UTC"), ]
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen)
  for (table in c("fills", "ledger", "equity")) {
    frozen <- ledgr_test_frozen("strategy-outputs", paste0("sizing-", table, ".csv"))
    testthat::expect_identical(ledgr_test_canonical(run[[table]], names(frozen)), frozen, label = table)
  }
})

testthat::test_that("the sizing reference conserves cash and fees and reconciles positions with lots", {
  ledgr_test_claim("LCL-0867", block = "LTB-0867", rule = "contract-strategy-outputs", kind = "invariant")
  testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_reference("sizing_notice"), 5000), character())
})

# A second durable run perturbs later bars for the shared lookahead checker.
# ledgr-test-profile: review
testthat::test_that("halving later sizing bars changes no earlier decision, fill, ledger row or equity row", {
  ledgr_test_claim("LCL-0868", block = "LTB-0868", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("sizing_notice", as.POSIXct("2021-01-07", tz = "UTC")), character())
})
