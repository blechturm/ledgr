ledgr_validate_strategy_helper_ctx <- function(ctx, helper) {
  if (!is.list(ctx) && !is.environment(ctx)) {
    rlang::abort(sprintf("`ctx` must be a ledgr strategy context for `%s()`.", helper), class = "ledgr_invalid_strategy_helper")
  }
  universe <- ctx$universe
  if (!is.character(universe) ||
      anyNA(universe) || any(!nzchar(universe)) || anyDuplicated(universe)) {
    rlang::abort(sprintf("`ctx$universe` must be a unique character vector for `%s()`.", helper), class = "ledgr_invalid_strategy_helper")
  }
  universe
}

ledgr_strategy_helper_validate_lookback <- function(lookback) {
  if (!is.numeric(lookback) || length(lookback) != 1L || is.na(lookback) || !is.finite(lookback) || lookback < 1L || lookback != as.integer(lookback)) {
    rlang::abort("`lookback` must be a positive integer scalar.", class = "ledgr_invalid_strategy_helper")
  }
  as.integer(lookback)
}

ledgr_strategy_helper_validate_invest_fraction <- function(invest_fraction) {
  if (!is.numeric(invest_fraction) || length(invest_fraction) != 1L || is.na(invest_fraction) || !is.finite(invest_fraction) || invest_fraction < 0 || invest_fraction > 1) {
    rlang::abort("`invest_fraction` must be a finite numeric scalar between 0 and 1.", class = "ledgr_invalid_strategy_helper")
  }
  as.numeric(invest_fraction)
}

ledgr_strategy_helper_context_equity <- function(ctx) {
  equity <- ctx$equity
  if (!is.numeric(equity) || length(equity) != 1L || is.na(equity) || !is.finite(equity) || equity < 0) {
    rlang::abort("`ctx$equity` must be a finite non-negative numeric scalar.", class = "ledgr_invalid_strategy_helper")
  }
  as.numeric(equity)
}

ledgr_signal_values <- function(ctx, feature_id, universe) {
  values <- if (length(universe) == 0L) numeric() else as.numeric(ctx[[feature_id]])
  signal <- ledgr_signal(stats::setNames(values, universe), universe = universe, origin = feature_id)
  attr(signal, "eligible") <- ledgr_strategy_eligible(ctx, universe)
  signal
}

#' Build a return signal from registered return features
#'
#' `ledgr_signal_return()` reads the `return_<lookback>` feature for every instrument
#' in `ctx$universe` and returns a `ledgr_signal`. The required indicator must
#' already be registered on the experiment, for example with
#' `features = list(ledgr_ind_returns(20))`; this helper never auto-registers
#' indicators. It returns raw scores over the whole decision axis and marks
#' eligibility in the `eligible` attribute.
#'
#' For a fixed concrete lookback, register the matching return indicator. For
#' a parameterized sweep, put `ledgr_ind_returns(ledgr_param("lookback"))` in a
#' feature map and read its stable active alias directly from the flat context.
#'
#' @param ctx ledgr strategy context.
#' @param lookback Positive integer return lookback.
#' @return A `ledgr_signal` object.
#' @examples
#' ctx <- list(
#'   universe = c("AAA", "BBB"),
#'   return_5 = c(AAA = 0.03, BBB = NA_real_),
#'   buyable = c(AAA = TRUE, BBB = TRUE)
#' )
#' ledgr_signal_return(ctx, lookback = 5)
#'
#' @seealso [ledgr_signal()]
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#' @export
ledgr_signal_return <- function(ctx, lookback = 20L) {
  universe <- ledgr_validate_strategy_helper_ctx(ctx, "ledgr_signal_return")
  lookback <- ledgr_strategy_helper_validate_lookback(lookback)
  feature_id <- sprintf("return_%d", lookback)
  ledgr_signal_values(ctx, feature_id, universe)
}

#' Select instruments by ranked score
#'
#' These helpers rank an ordinary named numeric score vector. Missing scores
#' and unknown logical pool decisions are excluded. Ties use instrument-ID byte
#' order, independently of the process locale. Supply exactly one of `n` or
#' `fraction`; a fraction selects the floored share of the candidate pool, with
#' a minimum of one from a non-empty pool.
#'
#' @param score Named numeric scores.
#' @param n Non-negative whole number of instruments to request.
#' @param fraction Fraction in `(0, 1]` of the candidate pool to request.
#' @param within Candidate IDs or a logical vector aligned by name or exact
#'   position. `NULL` uses the whole score axis.
#' @return A plain character vector of instrument IDs.
#' @examples
#' score <- c(AAA = 0.03, BBB = NA_real_, CCC = 0.01)
#' ledgr_select_top(score, n = 1)
#' ledgr_select_lowest(score, fraction = 0.5)
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#' @export
ledgr_select_top <- function(score, n = NULL, fraction = NULL, within = NULL) {
  ledgr_select_ranked(score, n, fraction, within, decreasing = TRUE)
}

#' @rdname ledgr_select_top
#' @export
ledgr_select_lowest <- function(score, n = NULL, fraction = NULL, within = NULL) {
  ledgr_select_ranked(score, n, fraction, within, decreasing = FALSE)
}

ledgr_select_ranked <- function(score, n, fraction, within, decreasing) {
  if (!is.numeric(score) || is.factor(score)) {
    rlang::abort("`score` must be a named numeric vector.", class = "ledgr_invalid_strategy_type")
  }
  ids <- names(score)
  if (is.null(ids) || length(ids) != length(score) || anyNA(ids) ||
      any(!nzchar(ids)) || anyDuplicated(ids)) {
    rlang::abort(
      "`score` must have unique, non-missing instrument names.",
      class = "ledgr_invalid_strategy_type"
    )
  }
  if (is.null(n) == is.null(fraction)) {
    rlang::abort(
      "Supply exactly one of `n` or `fraction`.",
      class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
    )
  }
  pool <- ledgr_select_pool(within, ids)
  requested <- if (!is.null(n)) {
    if (!is.numeric(n) || length(n) != 1L || is.na(n) || !is.finite(n) ||
        n < 0 || n != floor(n) || n > .Machine$integer.max) {
      rlang::abort(
        "`n` must be one non-negative whole number.",
        class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
      )
    }
    as.integer(n)
  } else {
    if (!is.numeric(fraction) || length(fraction) != 1L || is.na(fraction) ||
        !is.finite(fraction) || fraction <= 0 || fraction > 1) {
      rlang::abort(
        "`fraction` must be one finite number in (0, 1].",
        class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
      )
    }
    if (length(pool) == 0L) 0L else max(1L, floor(length(pool) * fraction))
  }
  if (requested == 0L || length(pool) == 0L) return(character())
  index <- match(pool, ids)
  usable <- index[!is.na(score[index])]
  if (length(usable) == 0L) return(character())
  primary <- if (decreasing) -as.numeric(score[usable]) else as.numeric(score[usable])
  ranked <- usable[order(primary, ids[usable], method = "radix")]
  ids[ranked[seq_len(min(requested, length(ranked)))]]
}

ledgr_select_pool <- function(within, ids) {
  if (is.null(within)) return(ids)
  if (is.character(within) && !is.factor(within)) {
    if (anyNA(within) || any(!nzchar(within)) || anyDuplicated(within)) {
      rlang::abort(
        "Character `within` must contain unique, non-missing instrument IDs.",
        class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
      )
    }
    unknown <- setdiff(within, ids)
    if (length(unknown) > 0L) {
      rlang::abort(
        sprintf("`within` names instruments outside `score`: %s.", paste(unknown, collapse = ", ")),
        class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
      )
    }
    return(within)
  }
  if (!is.logical(within)) {
    rlang::abort(
      "`within` must be instrument IDs or a logical vector.",
      class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
    )
  }
  within_names <- names(within)
  if (is.null(within_names)) {
    if (length(within) != length(ids)) {
      rlang::abort(
        "Unnamed logical `within` must have one value per score.",
        class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
      )
    }
    return(ids[!is.na(within) & within])
  }
  if (length(within_names) != length(within) || anyNA(within_names) ||
      any(!nzchar(within_names)) || anyDuplicated(within_names) ||
      !setequal(within_names, ids)) {
    rlang::abort(
      "Named logical `within` must cover the score axis exactly once.",
      class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
    )
  }
  aligned <- within[match(ids, within_names)]
  ids[!is.na(aligned) & aligned]
}

#' Convert a selection to equal long-only weights
#'
#' `ledgr_weight_equal()` assigns equal non-negative weights to an ordinary
#' character selection. Empty selections produce a plain named `numeric(0)`.
#'
#' @param selection Unique instrument IDs.
#' @param each Optional finite non-negative weight assigned to every selected
#'   instrument. Without it, the selected instruments share weight one.
#' @return A plain named double vector.
#' @examples
#' selection <- c("AAA", "BBB")
#' ledgr_weight_equal(selection)
#' ledgr_weight_equal(selection, each = 0.2)
#'
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#' @export
ledgr_weight_equal <- function(selection, each = NULL) {
  if (!is.character(selection) || is.factor(selection) || anyNA(selection) ||
      any(!nzchar(selection)) || anyDuplicated(selection)) {
    rlang::abort(
      "`selection` must be a unique character vector of instrument IDs.",
      class = "ledgr_invalid_strategy_type"
    )
  }
  if (length(selection) == 0L) return(stats::setNames(numeric(), character()))
  if (is.null(each)) {
    each <- 1 / length(selection)
  } else if (!is.numeric(each) || length(each) != 1L || is.na(each) ||
             !is.finite(each) || each < 0) {
    rlang::abort(
      "`each` must be one finite non-negative number.",
      class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
    )
  }
  weights <- stats::setNames(rep(as.numeric(each), length(selection)), selection)
  if (sum(weights) > 1 + sqrt(.Machine$double.eps)) {
    rlang::abort(
      "Equal weights must sum to at most one.",
      class = "ledgr_invalid_strategy_type"
    )
  }
  weights
}

#' Size a full-axis portfolio target
#'
#' `ledgr_target_rebalance()` replaces the decided eligible allocation.
#' `ledgr_target_adjust()` changes only the named positions. Both use the same
#' sizing engine and return a complete `ledgr_target` over `ctx$universe`.
#'
#' ledgr reserves the absolute marked exposure of every preserved position
#' exactly once before sizing weighted requests. In availability-aware runs,
#' this includes ineligible holdings, held nonmembers and target-restricted
#' members; weights may name buyable instruments only. IDs named by a character
#' `keep` are also preserved. `invest_fraction` applies to the chosen capital
#' base; with `capital_base = "remaining_equity"`, that base is equity after
#' preserved and added exposure has been reserved.
#' By default share quantities are floored to whole numbers with
#' `floor(weight * invest_fraction * allocation_equity / close_price)`. An
#' exact zero member weight targets zero without consulting that instrument's
#' sizing close.
#'
#' An instrument with a quantity step declared on the experiment
#' (`ledgr_experiment(quantity_step = )`) is sized on that grid instead: the
#' largest number of steps whose cost at the sizing close stays within the
#' same budget, and for `add_value` the largest addition to the current
#' holding whose cost does. Other instruments stay in whole units. A request
#' that needs more than 2^52 - 2 steps refuses the whole call; nothing is
#' clamped. Not every one-step change trades: the fold does not act on a
#' change of at most `sqrt(.Machine$double.eps)` units, and at a large holding
#' a small step can leave the stored quantity unchanged. Raw named targets a
#' strategy returns
#' itself are executed as given and are not put on the grid. A context from
#' [ledgr_pulse_snapshot()] built from an experiment sizes on that
#' experiment's steps; the snapshot form sizes in whole units.
#'
#' In an availability-aware run, an eligible member with a positive weight but
#' no positive current close is skipped for that rebalance: it keeps its
#' current quantity (zero if not held) and its weight is not redistributed.
#' Priced members keep their fully priced size, unless the skipped members'
#' held exposure at their risk marks plus the priced value would exceed
#' allocatable equity; then the priced quantities are scaled down, before
#' flooring, by `max(0, allocatable - held_exposure) / priced_value`. Each skip
#' is recorded as a `sizing_unavailable` decision row in
#' `ledgr_results(bt, "diagnostics")`.
#' The same typed diagnostic rows preserve requested, pre-floor and rounded
#' quantities for committed runs. `summary(bt)` and `print(bt)` report their
#' exposure-weighted coverage separately from final actual exposure. Raw named
#' quantity strategies have no helper sizing evidence and report that coverage
#' as unavailable; ledgr does not infer it from fills.
#'
#' Warning and error classes:
#' - `ledgr_target_sizing_unavailable` when an availability-aware rebalance
#'   must keep a held member, or reserve a preserved holding, that has no
#'   permissible valuation mark.
#' - `ledgr_quantity_step_out_of_range` (also `ledgr_invalid_strategy_result`)
#'   when an instrument's request needs more than 2^52 - 2 of its quantity
#'   steps.
#'
#' @param ctx ledgr strategy context.
#' @param weights Optional ordinary named finite non-negative weights summing
#'   to at most one.
#' @param invest_fraction Fraction of the chosen capital base to invest.
#' @param capital_base Optional allocation base: `"total_equity"` or
#'   `"remaining_equity"`. Weighted rebalance requires a choice when preserved
#'   or added exposure makes the bases differ; weighted adjust defaults to
#'   `"total_equity"`.
#' @param keep Current decision-axis positions to preserve. Kept IDs must not
#'   also appear in `weights`, even at zero weight. A character keep decides
#'   named leavers first; `index_leavers` then decides all other held leavers;
#'   a logical keep has lowest precedence and cannot override a leaver sale.
#' @param index_leavers Required policy for held instruments outside current
#'   membership that are not named by a character `keep`: `"sell"` or
#'   `"keep"`. There is no implicit leaver policy.
#' @return A full-universe `ledgr_target` object.
#' @examples
#' weights <- c(AAA = 0.5, BBB = 0.5)
#' ctx <- list(
#'   universe = c("AAA", "BBB"),
#'   equity = 1000,
#'   close = c(AAA = 50, BBB = 100),
#'   member = c(AAA = TRUE, BBB = TRUE),
#'   buyable = c(AAA = TRUE, BBB = TRUE),
#'   position = c(AAA = 0, BBB = 0),
#'   holding_value = c(AAA = 0, BBB = 0)
#' )
#' ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.5)
#'
#' ctx$position <- c(AAA = 2, BBB = 0)
#' weights <- c(BBB = 1)
#' ledgr_target_rebalance(ctx, weights = weights, keep = "AAA")
#'
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#' @export
ledgr_target_rebalance <- function(ctx,
                                   weights = NULL,
                                   keep = NULL,
                                   index_leavers = NULL,
                                   invest_fraction = 1,
                                   capital_base = NULL) {
  ledgr_target_size(
    ctx = ctx,
    verb = "rebalance",
    weights = weights,
    keep = keep,
    index_leavers = index_leavers,
    invest_fraction = invest_fraction,
    capital_base = capital_base
  )
}

#' Adjust named positions without replacing the rest of the portfolio
#'
#' `ledgr_target_adjust()` keeps every unmentioned position at its current
#' quantity. Named weights replace exposure for those IDs, `add_value` adds
#' decision-value exposure, and `exit` closes the selected positions.
#'
#' With `basis`, a [ledgr_adjust_basis()] prepared from the same pulse
#' context, the call sizes against that basis's resolution: `weights` must
#' name exactly its instruments (in any order, zero allowed), and its exit
#' mask, capital base and investment fraction apply; `add_value`, `exit`,
#' `invest_fraction` and `capital_base` may not be supplied at all. The
#' sizing arithmetic, price checks, quantity steps and sizing evidence are
#' those of the call without a basis. A positive weight on a zero-budget
#' basis refuses before any target is built; all-zero weights still close
#' the named positions and apply the exits. Omitting `basis` or passing
#' `NULL` leaves the call as it is without one.
#'
#' Error class `ledgr_invalid_adjust_basis` (also
#' `ledgr_invalid_strategy_helper`) when `basis` is not a basis, was prepared
#' from another pulse context, does not match the weights' instruments, is
#' given with a competing argument, or has a zero budget and a positive
#' weight.
#'
#' @inheritParams ledgr_target_rebalance
#' @param add_value Optional named finite non-negative currency exposure to add.
#' @param exit Optional logical mask over the decision axis.
#' @param basis Optional [ledgr_adjust_basis()] from the same pulse context.
#' @return A full-universe `ledgr_target` object.
#' @examples
#' ctx <- list(
#'   universe = c("AAA", "BBB"), equity = 1000,
#'   close = c(AAA = 50, BBB = 100),
#'   member = c(AAA = TRUE, BBB = TRUE),
#'   buyable = c(AAA = TRUE, BBB = TRUE),
#'   position = c(AAA = 2, BBB = 0),
#'   holding_value = c(AAA = 100, BBB = 0)
#' )
#' ledgr_target_adjust(ctx, add_value = c(BBB = 200))
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#' @export
ledgr_target_adjust <- function(ctx,
                                weights = NULL,
                                add_value = NULL,
                                exit = NULL,
                                invest_fraction = 1,
                                capital_base = NULL,
                                basis = NULL) {
  if (!is.null(basis)) {
    supplied <- c(add_value = !missing(add_value), exit = !missing(exit),
      invest_fraction = !missing(invest_fraction), capital_base = !missing(capital_base))
    return(ledgr_target_adjust_with_basis(ctx, weights, basis, names(supplied)[supplied]))
  }
  ledgr_target_size(
    ctx = ctx,
    verb = "adjust",
    weights = weights,
    add_value = add_value,
    exit = exit,
    invest_fraction = invest_fraction,
    capital_base = capital_base
  )
}

#' Quote a selective adjustment before choosing its weights
#'
#' `ledgr_adjust_basis()` prepares one [ledgr_target_adjust()] call whose
#' weights depend on its own sizing budget or on the current weights of the
#' names it resizes, such as a turnover-aware estimator or a rotation that
#' caps an entrant in currency. It resolves, once, which positions are
#' resized, which are explicitly exited and which keep their exact
#' quantities, reserves the kept exposure and returns the budget and the
#' current weights against it. Choose the weights in ordinary R and pass the
#' basis to `ledgr_target_adjust(ctx, weights = , basis = )`, which sizes
#' against exactly this resolution. Strategies that need neither reading use
#' the target verbs directly; the basis is optional.
#'
#' The budget is `invest_fraction` times the chosen base: equity for
#' `"total_equity"`, or equity less the absolute marked exposure of every
#' other held position that is not explicitly exited for
#' `"remaining_equity"`, never below zero. Kept positions include held
#' instruments a history read excluded, held nonmembers and kept shorts;
#' explicit exits reserve nothing. `current_weights` are the resized
#' instruments' marked position values divided by the budget, in the order
#' of `instruments`; an unheld instrument reads 0. They are not normalized
#' and include no cash entry. With a zero budget `current_weights` is `NULL`,
#' and consuming the basis with any positive weight refuses.
#'
#' A basis belongs to the pulse context it was prepared from: a later pulse,
#' or a second inspection context at the same time, refuses it. Its readable
#' elements are observations; changing them changes nothing that is sized.
#' It is not a plan to store, serialize or send to a worker. The budget is
#' not cash and not exit proceeds; risk and execution may still refuse
#' trades.
#'
#' Error classes:
#' - `ledgr_invalid_strategy_helper` for a context that is not a prepared
#'   ledgr pulse context, an empty or malformed instrument set, an
#'   instrument that is not buyable, a short-held instrument, or an invalid
#'   `capital_base` or `invest_fraction`.
#' - `ledgr_invalid_strategy_type` for an instrument outside the decision
#'   axis or a malformed `exit`.
#' - `ledgr_invalid_history_result` for `instruments` that are neither
#'   instrument IDs nor an intact [ledgr_history_matrix()].
#' - `ledgr_invalid_strategy_result` for an instrument both resized and
#'   exited.
#' - `ledgr_target_sizing_unavailable` for a held resized or kept position
#'   without a permissible valuation mark.
#'
#' @param ctx A ledgr pulse context (a running strategy's context, or one
#'   from [ledgr_pulse_snapshot()]).
#' @param instruments The instruments to resize: a character vector of
#'   unique decision-axis IDs, or an intact [ledgr_history_matrix()], whose
#'   included instruments are used without reading its values.
#' @param capital_base The sizing base, `"total_equity"` or
#'   `"remaining_equity"`; required.
#' @param invest_fraction Fraction of the base to invest.
#' @param exit Optional logical mask over the decision axis of positions to
#'   close; an instrument cannot be both resized and exited.
#' @return A `ledgr_adjust_basis` object with elements `instruments`,
#'   `capital_base`, `invest_fraction`, `budget` and `current_weights`.
#' @seealso [ledgr_target_adjust()]
#' @examples
#' \dontrun{
#' strategy <- function(ctx, params) {
#'   resize <- c("BBB", "CCC", "DDD")
#'   b <- ledgr_adjust_basis(ctx, resize, capital_base = "remaining_equity",
#'                           invest_fraction = 0.9, exit = ctx$universe == "EEE")
#'   if (b$budget == 0) return(ctx$hold())
#'   w <- ledgr_weight_equal(resize)
#'   entrant <- !ctx$held[resize]
#'   w[entrant] <- pmin(w[entrant], params$entrant_cap / b$budget)
#'   ledgr_target_adjust(ctx, weights = w, basis = b)
#' }
#' }
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-authoring-tools", package = "ledgr")`
#' `system.file("doc", "strategy-authoring-tools.html", package = "ledgr")`
#' @export
ledgr_adjust_basis <- function(ctx, instruments, capital_base, invest_fraction = 1, exit = NULL) {
  lookup <- if (inherits(ctx, "ledgr_pulse_context")) unclass(ctx)[[".pulse_lookup"]] else NULL
  if (!is.environment(lookup)) {
    rlang::abort(
      "`ctx` must be a native prepared ledgr_pulse_context with a pulse lookup environment.",
      class = "ledgr_invalid_strategy_helper"
    )
  }
  universe <- ledgr_validate_strategy_helper_ctx(ctx, "ledgr_adjust_basis")
  equity <- ledgr_strategy_helper_context_equity(ctx)
  if (missing(capital_base) || is.null(capital_base) || !is.character(capital_base) ||
      length(capital_base) != 1L || is.na(capital_base) ||
      !capital_base %in% c("total_equity", "remaining_equity")) {
    rlang::abort(
      "`capital_base` must be \"total_equity\" or \"remaining_equity\" for ledgr_adjust_basis().",
      class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
    )
  }
  invest_fraction <- ledgr_strategy_helper_validate_invest_fraction(invest_fraction)
  ids <- ledgr_adjust_basis_ids(instruments)
  unknown <- ids[match(ids, universe, 0L) == 0L]
  if (length(unknown) > 0L) {
    rlang::abort(
      sprintf("`instruments` names instruments outside the decision axis: %s.", paste(unknown, collapse = ", ")),
      class = "ledgr_invalid_strategy_type"
    )
  }
  # The shared resolution, with the resized IDs as the weighted IDs and no
  # additions (Cut 45 decision (3)); no weight is invented and nothing sized.
  res <- ledgr_target_resolve(ctx, "adjust", universe, equity, ids,
    stats::setNames(numeric(), character()), exit = exit)
  held <- unname(res$position[ids] != 0)
  short <- ids[unname(res$position[ids] < 0)]
  if (length(short) > 0L) {
    rlang::abort(sprintf("Cannot resize short-held instruments: %s.", paste(short, collapse = ", ")),
      class = "ledgr_invalid_strategy_helper")
  }
  value <- unname(res$holding_value[ids])
  value[!held] <- 0
  unmarked <- ids[held & !is.finite(value)]
  if (length(unmarked) > 0L) {
    ledgr_target_sizing_abort(
      sprintf("Cannot quote held resize `%s` without a permissible valuation mark.", unmarked[[1L]]),
      unmarked[[1L]]
    )
  }
  base <- ledgr_target_base(res, capital_base)
  budget <- invest_fraction * base
  structure(
    list(
      instruments = ids,
      capital_base = capital_base,
      invest_fraction = invest_fraction,
      budget = budget,
      current_weights = if (budget > 0) stats::setNames(value / budget, ids) else NULL
    ),
    class = "ledgr_adjust_basis",
    ledgr_adjust_resolution = list(lookup = lookup, res = res, ids = ids, base = base, budget = budget,
      capital_base = capital_base, invest_fraction = invest_fraction)
  )
}

# Consumption of a basis (Cut 45 decisions (6), (8) and (9)): admission,
# then the shared sizer once on the stored resolution, with the masks and
# origin metadata derived from the actual weights.
ledgr_target_adjust_with_basis <- function(ctx, weights, basis, competing) {
  refuse <- function(message) {
    rlang::abort(message, class = c("ledgr_invalid_adjust_basis", "ledgr_invalid_strategy_helper"))
  }
  r <- if (inherits(basis, "ledgr_adjust_basis")) attr(basis, "ledgr_adjust_resolution", exact = TRUE) else NULL
  if (!is.list(r) || !is.list(r$res)) refuse("`basis` must be a ledgr_adjust_basis object.")
  if (length(competing) > 0L) {
    refuse(sprintf("With `basis`, do not supply %s.", paste0("`", competing, "`", collapse = ", ")))
  }
  lookup <- if (inherits(ctx, "ledgr_pulse_context")) unclass(ctx)[[".pulse_lookup"]] else NULL
  if (!is.environment(lookup) || !identical(lookup, r$lookup)) {
    refuse("`basis` was prepared from a different pulse context.")
  }
  res <- r$res
  weights <- ledgr_target_named_amount(weights, "weights", res$universe, allow_null = TRUE)
  if (sum(weights) > 1 + sqrt(.Machine$double.eps)) {
    rlang::abort("`weights` must sum to at most one.", class = "ledgr_invalid_strategy_type")
  }
  if (length(weights) != length(r$ids) || anyNA(match(names(weights), r$ids))) {
    refuse("`weights` must name exactly the basis instruments.")
  }
  positive <- any(weights > 0)
  if (positive && r$budget == 0) refuse("Positive `weights` cannot consume a zero-budget basis.")
  gate <- ledgr_target_match_gate(res$universe, names(weights), res$addition_ids)
  ledgr_target_size_apply(res, unclass(ctx)[[".notes"]], "adjust", weights, r$invest_fraction,
    r$capital_base, if (positive) "supplied" else "not_required", r$base,
    fast = gate$fast, id_match = gate$id_match)
}

# The instruments of a basis: unique character IDs, or the included
# instruments of an intact native history matrix (its metadata only).
ledgr_adjust_basis_ids <- function(instruments) {
  malformed <- function() {
    rlang::abort("`instruments` must contain at least one unique, non-missing, nonempty instrument ID.",
      class = "ledgr_invalid_strategy_helper")
  }
  if (is.character(instruments) && is.null(dim(instruments))) {
    ids <- unname(as.character(instruments))
  } else if (inherits(instruments, "ledgr_history_matrix")) {
    ids <- as.character(ledgr_history_require_consistent(instruments)$meta$instrument_ids)
  } else {
    rlang::abort("`instruments` must be character instrument IDs or an intact ledgr_history_matrix.",
      class = c("ledgr_invalid_history_result", "ledgr_invalid_args"))
  }
  if (length(ids) == 0L || anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids)) malformed()
  ids
}

#' @export
print.ledgr_adjust_basis <- function(x, ...) {
  y <- unclass(x)
  cat("<ledgr_adjust_basis>\n")
  cat("Capital base:    ", y$capital_base, "\n", sep = "")
  cat("Invest fraction: ", format(y$invest_fraction), "\n", sep = "")
  cat("Budget:          ", format(y$budget), "\n", sep = "")
  cat("Instruments:     ", paste(y$instruments, collapse = ", "), "\n", sep = "")
  if (is.null(y$current_weights)) {
    cat("Current weights: NULL (zero budget)\n")
  } else {
    cat("Current weights:\n")
    print(y$current_weights)
  }
  invisible(x)
}

ledgr_target_size <- function(ctx,
                              verb,
                              weights = NULL,
                              keep = NULL,
                              index_leavers = NULL,
                              add_value = NULL,
                              exit = NULL,
                              invest_fraction = 1,
                              capital_base = NULL) {
  universe <- ledgr_validate_strategy_helper_ctx(ctx, paste0("ledgr_target_", verb))
  equity <- ledgr_strategy_helper_context_equity(ctx)
  invest_fraction <- ledgr_strategy_helper_validate_invest_fraction(invest_fraction)
  weights <- ledgr_target_named_amount(weights, "weights", universe, allow_null = TRUE)
  add_value <- ledgr_target_named_amount(add_value, "add_value", universe, allow_null = TRUE)
  if (sum(weights) > 1 + sqrt(.Machine$double.eps)) {
    rlang::abort("`weights` must sum to at most one.", class = "ledgr_invalid_strategy_type")
  }
  res <- ledgr_target_resolve(ctx, verb, universe, equity, names(weights), add_value,
    keep = keep, index_leavers = index_leavers, exit = exit)
  # The capital base: its default and requirement depend on the weights.
  positive_weights <- weights > 0
  needs_base <- any(positive_weights)
  bases_differ <- res$reserved + res$additions > 0
  base_origin <- "not_required"
  if (needs_base) {
    if (is.null(capital_base)) {
      if (identical(verb, "rebalance") && bases_differ) {
        rlang::abort(
          "Choose `capital_base = \"total_equity\"` or `\"remaining_equity\"` because preserved or added exposure makes them differ.",
          class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
        )
      }
      capital_base <- "total_equity"
      base_origin <- "default"
    } else {
      base_origin <- "supplied"
    }
  }
  if (!is.null(capital_base) &&
      (!is.character(capital_base) || length(capital_base) != 1L ||
       is.na(capital_base) || !capital_base %in% c("total_equity", "remaining_equity"))) {
    rlang::abort(
      "`capital_base` must be NULL, \"total_equity\", or \"remaining_equity\".",
      class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
    )
  }
  ledgr_target_size_apply(res, unclass(ctx)[[".notes"]], verb, weights, invest_fraction,
    capital_base, base_origin, ledgr_target_base(res, capital_base))
}

# The shared resolver (Cut 45 decision (3)): the context's book on the
# decision axis, the verb's classification (keeps, leavers, exits) with
# their liquidation evidence, the preserved IDs and their reservation, and
# the additions. Weighted IDs enter as IDs only; nothing here reads a weight
# value, sizes a target or writes a note. Both bare verbs and
# ledgr_adjust_basis() use it; ledgr_target_size_apply() consumes it.
ledgr_target_resolve <- function(ctx, verb, universe, equity, weighted_ids, add_value,
                                 keep = NULL, index_leavers = NULL, exit = NULL) {
  buyable <- ledgr_strategy_eligible(ctx, universe)
  member <- as.logical(ctx$member)
  if (length(member) != length(universe) || anyNA(member)) {
    rlang::abort("`ctx$member` must cover the decision axis.", class = "ledgr_invalid_strategy_helper")
  }
  position <- as.numeric(ctx$position)
  if (length(position) != length(universe) || any(!is.finite(position))) {
    rlang::abort("`ctx$position` must provide one finite value per decision-axis instrument.", class = "ledgr_invalid_strategy_helper")
  }
  names(position) <- universe
  holding_value <- as.numeric(ctx$holding_value)
  if (length(holding_value) != length(universe)) {
    rlang::abort("`ctx$holding_value` must cover the decision axis.", class = "ledgr_invalid_strategy_helper")
  }
  names(holding_value) <- universe
  close <- as.numeric(ctx$close)
  if (length(close) != length(universe)) {
    rlang::abort("`ctx$close` must cover the decision axis.", class = "ledgr_invalid_strategy_helper")
  }
  names(close) <- universe
  # The run's quantity steps on this axis; NULL for whole units.
  step_digits <- ledgr_target_step_digits(ctx, universe)

  # The sizing helper carries typed, per-instrument evidence to the fold. The
  # public target remains the ordinary complete quantity vector; these
  # columns are consumed once at the strategy-return boundary and never
  # encoded as JSON in the pulse loop.
  sizing_requested <- rep(NA_real_, length(universe))
  sizing_pre_floor <- rep(NA_real_, length(universe))
  sizing_price <- rep(NA_real_, length(universe))
  sizing_reason <- rep("", length(universe))
  sizing_used <- rep(FALSE, length(universe))

  # `fast` holds when every ID operand below is plain and unique: a universe
  # without attributes passed the entrance's anyDuplicated(), so it and each
  # subset of it are unique; the amounts' IDs are checked here for
  # attributes (an amount class may keep a names() method through
  # normalisation) and duplicates; a keep vector is checked in its branch.
  # No caller-supplied ID may be marked "bytes": fmatch() refuses to translate
  # them where match() accepts them, and without them match() on character
  # vectors cannot fail, so no fast path raises a condition the base would not.
  # The universe is not scanned: ledgr builds it from the snapshot, read back
  # from DuckDB as UTF-8 or unknown, never "bytes" (maintainer decision
  # 2026-11-14: trust internal inputs; a hand-built byte-marked universe is
  # outside the contract).
  # There match() gives base union()/intersect()/setdiff() exactly, without
  # their per-call dispatch, and collapse::fmatch() replaces match() from 32
  # IDs, where it is faster (dev/bench/v0_2_3_helper/results/fmatch_compare.csv)
  # with identical results (results/collapse_semantics.csv). Otherwise every
  # site keeps the base operation and match(), which dispatches through
  # mtfrm() for classed objects.
  addition_ids <- names(add_value)
  gate <- ledgr_target_match_gate(universe, weighted_ids, addition_ids)
  fast <- gate$fast
  id_match <- gate$id_match
  requested_ids <- if (fast) {
    c(weighted_ids, addition_ids[id_match(addition_ids, weighted_ids, 0L) == 0L])
  } else {
    union(weighted_ids, addition_ids)
  }
  ineligible <- requested_ids[!buyable[id_match(requested_ids, universe)]]
  if (length(ineligible) > 0L) {
    rlang::abort(
      sprintf("Sizing requests name instruments that are not buyable: %s.", paste(ineligible, collapse = ", ")),
      class = "ledgr_invalid_strategy_helper"
    )
  }
  if (if (fast) any(id_match(weighted_ids, addition_ids, 0L) > 0L) else length(intersect(weighted_ids, addition_ids)) > 0L) {
    rlang::abort("An instrument cannot be both weighted and added.", class = "ledgr_invalid_strategy_result")
  }

  target <- position
  preserve <- rep(TRUE, length(universe))

  if (identical(verb, "rebalance")) {
    parsed_keep <- ledgr_target_keep(keep, universe)
    explicit_keep <- parsed_keep$ids
    logical_keep <- parsed_keep$mask
    if (!is.null(index_leavers) &&
        (!is.character(index_leavers) || length(index_leavers) != 1L ||
         is.na(index_leavers) || !index_leavers %in% c("sell", "keep"))) {
      rlang::abort(
        "`index_leavers` must be NULL, \"sell\", or \"keep\".",
        class = c("ledgr_invalid_strategy_helper", "ledgr_invalid_args")
      )
    }
    held_leavers <- universe[position != 0 & !member]
    fast_keep <- fast && is.character(explicit_keep) && is.null(attributes(explicit_keep)) &&
      !("bytes" %in% Encoding(explicit_keep))
    keep_match <- if (fast_keep) id_match else match
    undecided <- if (fast_keep) {
      held_leavers[id_match(held_leavers, explicit_keep, 0L) == 0L]
    } else {
      setdiff(held_leavers, explicit_keep)
    }
    if (length(undecided) > 0L && is.null(index_leavers)) {
      rlang::abort(
        sprintf(
          paste0("Held index leavers need an explicit decision: %s. Name exceptions in `keep`, ",
                 "or set `index_leavers = \"sell\"` or `\"keep\"`."),
          paste(undecided, collapse = ", ")
        ),
        class = "ledgr_invalid_strategy_result"
      )
    }
    if (identical(index_leavers, "sell") && length(undecided) > 0L) {
      target[undecided] <- 0
      leaver_pos <- keep_match(undecided, universe)
      preserve[leaver_pos] <- FALSE
      sizing_used[leaver_pos] <- TRUE
      sizing_requested[leaver_pos] <- 0
      sizing_pre_floor[leaver_pos] <- 0
      sizing_price[leaver_pos] <- close[undecided]
      sizing_reason[leaver_pos] <- "sizing_liquidation"
    }
    replaceable <- buyable & !logical_keep & !universe %in% explicit_keep
    target[replaceable] <- 0
    preserve[replaceable] <- FALSE
    liquidated <- replaceable & position != 0
    sizing_used[liquidated] <- TRUE
    sizing_requested[liquidated] <- 0
    sizing_pre_floor[liquidated] <- 0
    sizing_price[liquidated] <- close[liquidated]
    sizing_reason[liquidated] <- "sizing_liquidation"
    kept_mask_ids <- universe[logical_keep & (member | !identical(index_leavers, "sell"))]
    keep_ids <- if (fast_keep) {
      c(explicit_keep, kept_mask_ids[id_match(kept_mask_ids, explicit_keep, 0L) == 0L])
    } else {
      union(explicit_keep, kept_mask_ids)
    }
    target[keep_ids] <- position[keep_ids]
    preserve[keep_match(keep_ids, universe)] <- TRUE
    overlap <- if (fast_keep) weighted_ids[id_match(weighted_ids, keep_ids, 0L) > 0L] else intersect(weighted_ids, keep_ids)
    if (length(overlap) > 0L) {
      rlang::abort(
        sprintf("Instruments cannot be both weighted and kept: %s.", paste(overlap, collapse = ", ")),
        class = "ledgr_invalid_strategy_result"
      )
    }
  } else {
    if (!is.null(keep) || !is.null(index_leavers)) {
      rlang::abort("`keep` and `index_leavers` belong to `ledgr_target_rebalance()`.", class = "ledgr_invalid_strategy_helper")
    }
    exits <- ledgr_target_logical(exit, universe, "exit")
    exit_ids <- universe[exits]
    conflict <- if (fast) {
      weighted_exits <- weighted_ids[id_match(weighted_ids, exit_ids, 0L) > 0L]
      added_exits <- addition_ids[id_match(addition_ids, exit_ids, 0L) > 0L]
      c(weighted_exits, added_exits[id_match(added_exits, weighted_exits, 0L) == 0L])
    } else {
      union(intersect(weighted_ids, exit_ids), intersect(addition_ids, exit_ids))
    }
    if (length(conflict) > 0L) {
      rlang::abort(
        sprintf("Instruments cannot be both sized and exited: %s.", paste(conflict, collapse = ", ")),
        class = "ledgr_invalid_strategy_result"
      )
    }
    target[exits] <- 0
    preserve[exits] <- FALSE
    held_exits <- exits & position != 0
    sizing_used[held_exits] <- TRUE
    sizing_requested[held_exits] <- 0
    sizing_pre_floor[held_exits] <- 0
    sizing_price[held_exits] <- close[held_exits]
    sizing_reason[held_exits] <- "sizing_liquidation"
  }

  preserved_ids <- universe[preserve & position != 0 & id_match(universe, weighted_ids, 0L) == 0L]
  # Existing quantities in addition IDs are preserved and therefore reserve
  # their marked exposure; the requested additions themselves enter A once.
  preserved_values <- holding_value[id_match(preserved_ids, universe)]
  if (any(!is.finite(preserved_values))) {
    bad <- preserved_ids[which(!is.finite(preserved_values))[[1L]]]
    ledgr_target_sizing_abort(sprintf("Cannot preserve `%s` without a permissible valuation mark.", bad), bad)
  }
  reserved <- sum(abs(preserved_values))
  additions <- sum(add_value)
  if (!is.finite(reserved) || !is.finite(additions)) {
    rlang::abort(
      "Preserved and added exposure must have finite totals.",
      class = "ledgr_invalid_strategy_type"
    )
  }
  list(
    universe = universe, equity = equity, position = position, holding_value = holding_value,
    close = close, step_digits = step_digits, fast = fast, id_match = id_match,
    weighted_ids = weighted_ids, addition_ids = addition_ids, add_value = add_value,
    target = target, sizing_used = sizing_used, sizing_requested = sizing_requested,
    sizing_pre_floor = sizing_pre_floor, sizing_price = sizing_price, sizing_reason = sizing_reason,
    reserved = reserved, additions = additions
  )
}

# The plain-operand matching gate of ledgr_target_resolve() (see the comment
# there) for an axis and the weighted and addition IDs of one call.
ledgr_target_match_gate <- function(universe, weighted_ids, addition_ids) {
  fast <- is.character(universe) && is.null(attributes(universe)) && is.character(weighted_ids) &&
    is.null(attributes(weighted_ids)) && is.character(addition_ids) && is.null(attributes(addition_ids)) &&
    !anyDuplicated(weighted_ids) && !anyDuplicated(addition_ids) &&
    !("bytes" %in% Encoding(weighted_ids)) && !("bytes" %in% Encoding(addition_ids))
  list(fast = fast, id_match = if (fast && length(universe) >= 32L) collapse::fmatch else match)
}

# The decision base of a resolution for a chosen capital base: equity, or
# equity less the reserved and added exposure, never below zero.
ledgr_target_base <- function(res, capital_base) {
  if (identical(capital_base, "remaining_equity")) {
    max(0, res$equity - res$reserved - res$additions)
  } else {
    res$equity
  }
}

# The shared sizer: weighted sizing with the unavailable-price guard and
# quantity steps, additions, the skip note and the sizing evidence, once,
# from a resolution and the actual weights. `weights` must name the
# resolution's weighted IDs (in any order); `fast` and `id_match` are the
# matching gate for those names.
ledgr_target_size_apply <- function(res, notes, verb, weights, invest_fraction, capital_base,
                                    base_origin, base, fast = res$fast, id_match = res$id_match) {
  universe <- res$universe
  equity <- res$equity
  position <- res$position
  holding_value <- res$holding_value
  close <- res$close
  step_digits <- res$step_digits
  addition_ids <- res$addition_ids
  add_value <- res$add_value
  target <- res$target
  sizing_used <- res$sizing_used
  sizing_requested <- res$sizing_requested
  sizing_pre_floor <- res$sizing_pre_floor
  sizing_price <- res$sizing_price
  sizing_reason <- res$sizing_reason
  reserved <- res$reserved
  additions <- res$additions
  weighted_ids <- names(weights)
  positive_weights <- weights > 0

  skipped <- character()
  if (length(weighted_ids) > 0L) {
    zero <- weights == 0
    if (any(zero)) {
      zero_ids <- weighted_ids[zero]
      zero_pos <- id_match(zero_ids, universe)
      target[zero_ids] <- 0
      sizing_used[zero_pos] <- TRUE
      sizing_requested[zero_pos] <- 0
      sizing_pre_floor[zero_pos] <- 0
      sizing_price[zero_pos] <- close[zero_ids]
      sizing_reason[zero_pos] <- ifelse(
        position[zero_ids] != 0,
        "sizing_liquidation",
        "sizing_zero_target"
      )
    }
    positive_ids <- weighted_ids[positive_weights]
    if (length(positive_ids) > 0L) {
      price <- close[positive_ids]
      valid <- is.finite(price) & price > 0
      skipped_weight <- positive_ids[!valid]
      if (length(skipped_weight) > 0L) {
        target[skipped_weight] <- position[skipped_weight]
        skipped <- if (fast) c(skipped, skipped_weight[id_match(skipped_weight, skipped, 0L) == 0L]) else union(skipped, skipped_weight)
        skipped_pos <- id_match(skipped_weight, universe)
        sizing_used[skipped_pos] <- TRUE
        sizing_requested[skipped_pos] <- NA_real_
        sizing_pre_floor[skipped_pos] <- NA_real_
        sizing_price[skipped_pos] <- NA_real_
        sizing_reason[skipped_pos] <- "sizing_unavailable"
      }
      requested_value <- weights[positive_ids[valid]] * invest_fraction * base
      skipped_held <- skipped_weight[position[skipped_weight] != 0]
      unavailable_value <- if (length(skipped_held) == 0L) {
        0
      } else {
        value <- holding_value[skipped_held]
        if (any(!is.finite(value))) {
          bad <- skipped_held[which(!is.finite(value))[[1L]]]
          ledgr_target_sizing_abort(sprintf("Cannot keep skipped `%s` without a permissible valuation mark.", bad), bad)
        }
        total <- sum(abs(value))
        if (!is.finite(total)) {
          ledgr_target_sizing_abort("Skipped marked exposure must have a finite total.")
        }
        total
      }
      scale <- 1
      priced_value <- sum(requested_value)
      if (priced_value > 0 && priced_value + unavailable_value > base) {
        scale <- max(0, base - unavailable_value) / priced_value
      }
      if (length(requested_value) > 0L) {
        valid_ids <- positive_ids[valid]
        valid_pos <- id_match(valid_ids, universe)
        requested_quantity <- requested_value / price[valid]
        scaled_value <- requested_value * scale
        pre_floor_quantity <- scaled_value / price[valid]
        sized <- floor(pre_floor_quantity)
        # A fractional instrument takes the largest affordable grid value
        # from the same budget (quantity-step.R); the scale is not recomputed.
        fractional <- if (is.null(step_digits)) integer() else which(step_digits[valid_pos] > 0L)
        if (length(fractional) > 0L) {
          sized[fractional] <- ledgr_target_step(scaled_value[fractional], price[valid][fractional],
            step_digits[valid_pos][fractional], NULL, valid_ids[fractional])
        }
        target[valid_ids] <- sized
        sizing_used[valid_pos] <- TRUE
        sizing_requested[valid_pos] <- requested_quantity
        sizing_pre_floor[valid_pos] <- pre_floor_quantity
        sizing_price[valid_pos] <- price[valid]
        sizing_reason[valid_pos] <- "sizing_rounded"
        rounded_zero <- target[valid_ids] == 0 & pre_floor_quantity > 0
        if (any(rounded_zero)) {
          rounded_zero_pos <- valid_pos[rounded_zero]
          sizing_reason[rounded_zero_pos] <- ifelse(
            position[valid_ids[rounded_zero]] != 0,
            "sizing_rounded_to_zero_liquidation",
            "sizing_rounded_to_zero_addition"
          )
        }
      }
    }
  }
  if (length(addition_ids) > 0L) {
    price <- close[addition_ids]
    valid <- is.finite(price) & price > 0
    if (any(valid)) {
      valid_ids <- addition_ids[valid]
      valid_pos <- id_match(valid_ids, universe)
      requested_quantity <- position[valid_ids] + add_value[valid] / price[valid]
      sized <- position[valid_ids] + floor(add_value[valid] / price[valid])
      fractional <- if (is.null(step_digits)) integer() else which(step_digits[valid_pos] > 0L)
      if (length(fractional) > 0L) {
        sized[fractional] <- ledgr_target_step(add_value[valid][fractional], price[valid][fractional],
          step_digits[valid_pos][fractional], position[valid_ids][fractional], valid_ids[fractional])
      }
      target[valid_ids] <- sized
      sizing_used[valid_pos] <- TRUE
      sizing_requested[valid_pos] <- requested_quantity
      sizing_pre_floor[valid_pos] <- requested_quantity
      sizing_price[valid_pos] <- price[valid]
      sizing_reason[valid_pos] <- "sizing_rounded"
      rounded_zero <- target[valid_ids] == 0 & requested_quantity > 0
      # A positive fractional add from zero whose quotient underflows to zero
      # still collapses: decision (10) names it by its positive budget.
      if (length(fractional) > 0L) {
        rounded_zero[fractional] <- rounded_zero[fractional] |
          (target[valid_ids[fractional]] == 0 & position[valid_ids[fractional]] == 0 &
            add_value[valid][fractional] > 0)
      }
      if (any(rounded_zero)) {
        rounded_zero_pos <- valid_pos[rounded_zero]
        sizing_reason[rounded_zero_pos] <- ifelse(
          position[valid_ids[rounded_zero]] != 0,
          "sizing_rounded_to_zero_liquidation",
          "sizing_rounded_to_zero_addition"
        )
      }
    }
    if (any(!valid)) {
      skipped_ids <- addition_ids[!valid]
      skipped_pos <- id_match(skipped_ids, universe)
      target[skipped_ids] <- position[skipped_ids]
      skipped <- union(skipped, skipped_ids)
      sizing_used[skipped_pos] <- TRUE
      sizing_requested[skipped_pos] <- NA_real_
      sizing_pre_floor[skipped_pos] <- NA_real_
      sizing_price[skipped_pos] <- NA_real_
      sizing_reason[skipped_pos] <- "sizing_unavailable"
    }
  }

  if (is.environment(notes) && length(skipped) > 0L) {
    notes$sizing_skipped <- union(notes$sizing_skipped %||% character(), skipped)
  }
  out <- ledgr_target(target, universe = universe)
  attr(out, "origin") <- list(
    helper = paste0("ledgr_target_", verb),
    capital_base = capital_base %||% "not_required",
    capital_base_origin = base_origin,
    invest_fraction = invest_fraction
  )
  attr(out, "sizing") <- list(
    equity = equity,
    preserved_value = reserved,
    addition_value = additions,
    capital_base_value = base,
    unavailable_ids = skipped
  )
  if (length(skipped) > 0L) attr(out, "sizing_skipped") <- skipped
  attr(out, "sizing_evidence") <- structure(
    list(
      instrument_id = universe[sizing_used],
      requested_quantity = sizing_requested[sizing_used],
      pre_floor_quantity = sizing_pre_floor[sizing_used],
      rounded_quantity = as.numeric(target[sizing_used]),
      price = sizing_price[sizing_used],
      position_before = as.numeric(position[sizing_used]),
      reason_code = sizing_reason[sizing_used]
    ),
    class = "ledgr_sizing_evidence"
  )
  out
}

ledgr_target_named_amount <- function(x, label, universe, allow_null = FALSE) {
  if (is.null(x) && allow_null) return(stats::setNames(numeric(), character()))
  if (!is.numeric(x) || is.factor(x) || !is.null(dim(x))) {
    rlang::abort(sprintf("`%s` must be a named numeric vector.", label), class = "ledgr_invalid_strategy_type")
  }
  x_names <- names(x)
  if (is.null(x_names) || length(x_names) != length(x) || anyNA(x_names) ||
      any(!nzchar(x_names)) || anyDuplicated(x_names) || any(!is.finite(x)) || any(x < 0)) {
    rlang::abort(
      sprintf("`%s` must contain finite non-negative values with unique instrument names.", label),
      class = "ledgr_invalid_strategy_type"
    )
  }
  # Plain x_names passed anyDuplicated() above, so it is unique; with a
  # plain universe, match() gives setdiff() exactly (fmatch from 32 IDs).
  # Plain means a character vector without attributes; only the caller's
  # names are scanned for "bytes" marks (see ledgr_target_size()).
  plain <- is.character(universe) && is.null(attributes(universe)) && is.character(x_names) && is.null(attributes(x_names)) &&
    !("bytes" %in% Encoding(x_names))
  id_match <- if (plain && length(universe) >= 32L) collapse::fmatch else match
  unknown <- if (plain) x_names[id_match(x_names, universe, 0L) == 0L] else setdiff(x_names, universe)
  if (length(unknown) > 0L) {
    rlang::abort(
      sprintf("`%s` names instruments outside the decision axis: %s.", label, paste(unknown, collapse = ", ")),
      class = "ledgr_invalid_strategy_type"
    )
  }
  stats::setNames(as.numeric(x), x_names)
}

ledgr_target_logical <- function(x, universe, label) {
  if (is.null(x)) return(stats::setNames(rep(FALSE, length(universe)), universe))
  if (!is.logical(x) || is.factor(x) || anyNA(x)) {
    rlang::abort(sprintf("`%s` must be a non-missing logical vector.", label), class = "ledgr_invalid_strategy_type")
  }
  x_names <- names(x)
  if (is.null(x_names)) {
    if (length(x) != length(universe)) {
      rlang::abort(sprintf("Unnamed `%s` must cover the decision axis.", label), class = "ledgr_invalid_strategy_type")
    }
    return(stats::setNames(x, universe))
  }
  # With plain operands (character vectors without attributes), base
  # setequal() is exactly these two matches.
  plain <- is.character(universe) && is.null(attributes(universe)) && is.character(x_names) && is.null(attributes(x_names)) &&
    !("bytes" %in% Encoding(x_names))
  id_match <- if (plain && length(universe) >= 32L) collapse::fmatch else match
  if (length(x_names) != length(x) || anyNA(x_names) || any(!nzchar(x_names)) ||
      anyDuplicated(x_names) ||
      !(if (plain) !(anyNA(id_match(x_names, universe)) || anyNA(id_match(universe, x_names)))
        else setequal(x_names, universe))) {
    rlang::abort(sprintf("Named `%s` must cover the decision axis exactly once.", label), class = "ledgr_invalid_strategy_type")
  }
  stats::setNames(as.logical(x[id_match(universe, x_names)]), universe)
}

ledgr_target_keep <- function(keep, universe) {
  if (is.null(keep)) return(list(ids = character(), mask = rep(FALSE, length(universe))))
  if (is.character(keep) && !is.factor(keep)) {
    if (anyNA(keep) || any(!nzchar(keep)) || anyDuplicated(keep)) {
      rlang::abort("Character `keep` must contain unique instrument IDs.", class = "ledgr_invalid_strategy_type")
    }
    # Plain keep passed anyDuplicated() above, so it is unique.
    plain <- is.character(keep) && is.null(attributes(keep)) && is.character(universe) && is.null(attributes(universe)) &&
      !("bytes" %in% Encoding(keep))
    id_match <- if (plain && length(universe) >= 32L) collapse::fmatch else match
    unknown <- if (plain) {
      keep[id_match(keep, universe, 0L) == 0L]
    } else {
      setdiff(keep, universe)
    }
    if (length(unknown) > 0L) {
      rlang::abort(sprintf("`keep` names instruments outside the decision axis: %s.", paste(unknown, collapse = ", ")), class = "ledgr_invalid_strategy_type")
    }
    return(list(ids = keep, mask = rep(FALSE, length(universe))))
  }
  list(ids = character(), mask = as.logical(ledgr_target_logical(keep, universe, "keep")))
}

ledgr_target_sizing_abort <- function(message, instrument_id = NULL) {
  rlang::abort(
    message,
    class = c("ledgr_target_sizing_unavailable", "ledgr_invalid_strategy_helper"),
    instrument_id = instrument_id
  )
}

#' Construct full target quantities from a selection
#'
#' `ledgr_target_quantity()` converts a selection into a full-universe
#' `ledgr_target` that holds the same fixed quantity of every selected
#' instrument. Selected eligible instruments get `qty`; every other eligible
#' instrument gets zero. Use it for rules such as "hold 10 shares of each instrument that
#' passes the condition"; use [ledgr_weight_equal()] and
#' [ledgr_target_rebalance()] instead when positions should be sized from
#' account equity.
#'
#' Missing decisions are settled by the selection, not here: build the
#' selection with `ledgr_selection(ctx, where = ..., missing = "exclude")` when
#' a missing value, such as a feature still in warmup, should mean "not
#' selected".
#'
#' In an availability-aware run, every ineligible instrument, a held nonmember
#' or a target-restricted member, keeps its current quantity, exactly as
#' [ledgr_target_rebalance()] preserves it. The selection may name any instrument
#' on the decision axis, but may select eligible instruments only.
#'
#' Error class: `ledgr_invalid_strategy_helper` when `selection` is not a
#' `ledgr_selection`, names an instrument outside the decision axis, selects
#' an ineligible instrument, or
#' when `qty` is not one finite, non-negative number. Negative quantities stay
#' refused until short-selling semantics are defined.
#'
#' @param selection A `ledgr_selection` object.
#' @param ctx ledgr strategy context.
#' @param qty One finite, non-negative target quantity for each selected
#'   instrument.
#' @return A full-universe `ledgr_target` object.
#' @examples
#' selection <- ledgr_selection(c(AAA = TRUE, BBB = FALSE),
#'                              universe = c("AAA", "BBB"))
#' ctx <- list(
#'   universe = c("AAA", "BBB"),
#'   buyable = c(TRUE, TRUE),
#'   position = c(AAA = 0, BBB = 0)
#' )
#' ledgr_target_quantity(selection, ctx, qty = 10)
#'
#' @section Articles:
#' Strategy helper pipelines:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#' @export
ledgr_target_quantity <- function(selection, ctx, qty) {
  if (!inherits(selection, "ledgr_selection")) {
    rlang::abort("`selection` must be a ledgr_selection object.", class = "ledgr_invalid_strategy_helper")
  }
  universe <- ledgr_validate_strategy_helper_ctx(ctx, "ledgr_target_quantity")
  if (!is.numeric(qty) || length(qty) != 1L || is.na(qty) || !is.finite(qty) || qty < 0) {
    rlang::abort(
      "`qty` must be one finite, non-negative number; negative quantities are not supported until short-selling semantics are defined.",
      class = "ledgr_invalid_strategy_helper"
    )
  }

  eligible <- ledgr_strategy_eligible(ctx, universe)
  selection_ids <- names(selection)
  chosen <- as.logical(selection)
  unknown <- setdiff(selection_ids, universe)
  if (length(unknown) > 0L) {
    rlang::abort(
      sprintf("`selection` names instruments outside the decision axis: %s.", paste(unknown, collapse = ", ")),
      class = "ledgr_invalid_strategy_helper"
    )
  }
  selected_idx <- match(selection_ids[chosen], universe)
  if (any(!eligible[selected_idx])) {
    rlang::abort(
      sprintf("`selection` selects instruments that are not eligible: %s.",
              paste(universe[selected_idx[!eligible[selected_idx]]], collapse = ", ")),
      class = "ledgr_invalid_strategy_helper"
    )
  }

  position <- ctx$position
  if (is.null(position) || length(position) != length(universe)) {
    rlang::abort(
      "`ctx$position` must provide one value per decision-axis instrument.",
      class = "ledgr_invalid_strategy_helper"
    )
  }
  target <- stats::setNames(as.numeric(position), universe)
  target[eligible] <- 0
  target[selected_idx] <- as.numeric(qty)

  ledgr_target(target, universe = universe, origin = attr(selection, "origin"))
}
