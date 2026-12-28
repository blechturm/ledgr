# Quantity steps (Cut 44; precision synthesis Section 2;
# contract-availability-targets, contract-execution-identity). A step is an
# experiment-owned simulation assumption in the existing quantity units: the
# grid a native sizing verb sizes an instrument on. It is declared once on
# the experiment, normalized to one policy, carried by the run config and by
# every sweep, promotion and walk-forward carrier, and handed to sizing
# through one private slot of the pulse context. Raw strategy targets are
# never put on the grid.

# The stored form's version. A constant of this name is part of the store
# fingerprint (store-gate.R), so a store written before the policy existed
# refuses. It is not part of a whole-unit run's execution identity: a
# whole-unit config carries no step field.
ledgr_quantity_step_rule_version <- 1L

# The eight admitted steps; an entry's digit count is its position minus one.
.ledgr_quantity_step_values <- c(1, 0.1, 0.01, 0.001, 1e-4, 1e-5, 1e-6, 1e-7)
.ledgr_quantity_step_labels <- c("0.1", "0.01", "0.001", "0.0001", "0.00001", "0.000001", "0.0000001")

ledgr_quantity_step_abort <- function(message) {
  rlang::abort(message, class = c("ledgr_invalid_quantity_step", "ledgr_invalid_experiment"))
}

# The declaration of ledgr_experiment(quantity_step = ): a named numeric
# vector, names instrument IDs of the snapshot, each value one of the eight
# steps. Returns the normalized policy, or NULL for whole units: entries of 1
# and entries for snapshot instruments outside the experiment's universe have
# no effect and are dropped, so equal effective steps give one policy.
ledgr_quantity_step_normalize <- function(quantity_step, snapshot_instruments, universe) {
  if (is.null(quantity_step)) return(NULL)
  if (ledgr_is_param_ref(quantity_step)) {
    ledgr_quantity_step_abort("`quantity_step` must be a literal named numeric vector; a `ledgr_param()` value is not accepted.")
  }
  if (!is.numeric(quantity_step) || is.factor(quantity_step) || !is.null(dim(quantity_step))) {
    ledgr_quantity_step_abort("`quantity_step` must be NULL or a numeric vector named by instrument ID.")
  }
  ids <- names(quantity_step)
  if (is.null(ids)) {
    ledgr_quantity_step_abort("`quantity_step` must be named by instrument ID; there is no unnamed or scalar form.")
  }
  if (length(quantity_step) == 0L) {
    ledgr_quantity_step_abort("`quantity_step` must name at least one instrument; use NULL for whole units.")
  }
  blank <- is.na(ids) | !nzchar(ids)
  if (any(blank)) {
    ledgr_quantity_step_abort(sprintf("`quantity_step` entry %d has no instrument name.", which(blank)[[1L]]))
  }
  if (anyDuplicated(ids)) {
    ledgr_quantity_step_abort(sprintf("`quantity_step` names `%s` more than once.", ids[duplicated(ids)][[1L]]))
  }
  unknown <- ids[!ids %in% snapshot_instruments]
  if (length(unknown) > 0L) {
    ledgr_quantity_step_abort(sprintf("`quantity_step` names an instrument that is not in the snapshot: %s.",
      paste(unknown, collapse = ", ")))
  }
  digits <- match(as.numeric(quantity_step), .ledgr_quantity_step_values) - 1L
  bad <- is.na(digits)
  if (any(bad)) {
    i <- which(bad)[[1L]]
    ledgr_quantity_step_abort(sprintf(
      "`quantity_step` for `%s` is %s; a step must be exactly 1, 0.1, 0.01, 0.001, 1e-4, 1e-5, 1e-6 or 1e-7.",
      ids[[i]], format(unname(quantity_step[[i]]), digits = 17)))
  }
  keep <- digits > 0L & ids %in% universe
  if (!any(keep)) return(NULL)
  ids <- ids[keep]
  digits <- digits[keep]
  o <- order(enc2utf8(ids), method = "radix")
  list(rule_version = ledgr_quantity_step_rule_version, instrument_ids = unname(ids[o]), digits = as.integer(digits[o]))
}

# The strict reader of a recorded policy (a config, sweep metadata, a
# candidate's provenance): exactly the three members, the current rule as an
# exact integer, the fractional instruments in ID byte order with their digit
# counts as integers 1 to 7. Anything else refuses; nothing is repaired.
# NULL is the whole-unit policy.
ledgr_quantity_step_policy <- function(policy, where = "The quantity-step policy") {
  if (is.null(policy)) return(NULL)
  abort <- function(why) {
    rlang::abort(sprintf("%s is not a current quantity-step policy: %s.", where, why),
      class = c("ledgr_invalid_quantity_step_policy", "ledgr_invalid_config"))
  }
  if (!is.list(policy) || is.null(names(policy)) || length(policy) != 3L ||
      !setequal(names(policy), c("rule_version", "instrument_ids", "digits"))) {
    abort("it must have exactly the members rule_version, instrument_ids and digits")
  }
  if (!identical(policy$rule_version, ledgr_quantity_step_rule_version)) {
    abort(sprintf("rule_version must be the integer %dL", ledgr_quantity_step_rule_version))
  }
  ids <- policy$instrument_ids
  digits <- policy$digits
  if (!is.character(ids) || !is.null(dim(ids)) || length(ids) == 0L || anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids)) {
    abort("instrument_ids must be unique non-empty instrument IDs")
  }
  if (!identical(order(enc2utf8(ids), method = "radix"), seq_along(ids))) {
    abort("instrument_ids must be in ID byte order")
  }
  if (!is.integer(digits) || !is.null(dim(digits)) || length(digits) != length(ids) || anyNA(digits) || any(digits < 1L | digits > 7L)) {
    abort("digits must be one integer from 1 to 7 per instrument")
  }
  list(rule_version = ledgr_quantity_step_rule_version, instrument_ids = as.character(ids), digits = as.integer(digits))
}

# The policy a recorded object holds (a config's `sizing`, a sweep's
# execution assumptions, a candidate's provenance): its `quantity_step`
# member read exactly, by `[[`. An absent member is whole units; a member
# that is present but null is not a current record and refuses, so a record
# cannot carry a whole-unit policy under another identity.
ledgr_quantity_step_recorded <- function(record, where) {
  if (!is.list(record)) return(NULL)
  if ("quantity_step" %in% names(record) && is.null(record[["quantity_step"]])) {
    rlang::abort(sprintf("%s is not a current quantity-step policy: a present member must not be null.", where),
      class = c("ledgr_invalid_quantity_step_policy", "ledgr_invalid_config"))
  }
  ledgr_quantity_step_policy(record[["quantity_step"]], where)
}

# The private hand-off to sizing: one digit count per instrument of the run
# axis (0 is whole units), named by instrument, prepared once per run; every
# pulse context refers to this one vector. NULL when no instrument of the
# axis has a fractional step, which is the whole-unit path unchanged.
ledgr_quantity_step_axis <- function(policy, instrument_ids) {
  if (is.null(policy)) return(NULL)
  digits <- policy$digits[match(instrument_ids, policy$instrument_ids)]
  digits[is.na(digits)] <- 0L
  if (!any(digits > 0L)) return(NULL)
  stats::setNames(as.integer(digits), instrument_ids)
}

# Disclosure for plans, prints and reopened evidence.
ledgr_quantity_step_describe <- function(policy) {
  if (is.null(policy)) return("Quantity steps: whole units (default).")
  c(sprintf("Quantity steps: %s.", paste(sprintf("%s %s", policy$instrument_ids,
      .ledgr_quantity_step_labels[policy$digits]), collapse = ", ")),
    "Unlisted instruments: whole units.")
}

# Printed disclosure: the description plus its scope. Steps govern the two
# sizing verbs only; raw and risk-transformed targets are executed as given
# (contracts.md#contract-availability-targets). Returned values keep the
# description alone.
.ledgr_quantity_step_scope <- "Steps govern the sizing verbs; raw and risk targets stay literal."

ledgr_quantity_step_lines <- function(policy, described = ledgr_quantity_step_describe(policy)) {
  c(described, .ledgr_quantity_step_scope)
}

# The largest step count k on the grid of 10^-d affordable from a budget
# (precision synthesis Section 3; contract-availability-targets). With
# n = 10^d, K = 2^52 - 2 and g(k) = fl(k / n):
#
#   weighted (holding NULL): the largest k in [0, K] with fl(g(k) * P) <= A;
#     the target is g(k).
#   add (holding H):          T(k) = fl(H + g(k)), D(k) = fl(T(k) - H); the
#     largest k with fl(D(k) * P) <= A; the target is T(k), or H itself
#     when T(k) == H.
#
# A of zero sizes nothing: a zero target, or the holding unchanged. An
# element with A > 0 and fl(A / P) above fl(K / n), or not finite, is
# refused and has no value; nothing is clamped. Equal-length vectors in,
# list(value, refuse) out; `digits` are 1 to 7. Callers pass only priced
# elements (finite P > 0) with finite budgets A >= 0.
#
# The search is written on whole vectors: a quotient guess, an exact check
# of it and of its neighbours, and a bisection over [0, K + 1) only for the
# elements the neighbours do not bracket. That loop is the stated exception
# to the optimization style: it runs over those elements of one sizing call,
# at most 53 times. The number of searched elements is returned as
# attribute `searched`.
ledgr_step_size <- function(budget, price, digits, holding = NULL) {
  m <- length(budget)
  add <- !is.null(holding)
  n <- 10^digits
  k_max <- 2^52 - 2
  valid <- is.finite(budget) & budget >= 0 & is.finite(price) & price > 0
  if (add) valid <- valid & is.finite(holding)
  q <- budget / price
  refuse <- !valid | (valid & budget > 0 & !(q <= k_max / n))
  value <- if (add) as.numeric(holding) else numeric(m)
  value[refuse] <- NA_real_
  act <- which(!refuse & budget > 0)
  searched <- 0L
  if (length(act) > 0L) {
    b <- budget[act]
    p <- price[act]
    nn <- n[act]
    h <- if (add) holding[act] else NULL
    cost <- if (add) {
      function(k, i = TRUE) ((h[i] + k / nn[i]) - h[i]) * p[i]
    } else {
      function(k, i = TRUE) (k / nn[i]) * p[i]
    }
    k <- pmin(floor(q[act] * nn), k_max)
    k[!is.finite(k)] <- k_max
    high <- cost(k) > b
    k[high] <- k[high] - 1
    room <- k < k_max & cost(k + 1) <= b
    k[room] <- k[room] + 1
    tricky <- which(cost(k) > b | (k < k_max & cost(k + 1) <= b))
    searched <- length(tricky)
    if (searched > 0L) {
      lo <- numeric(searched)
      hi <- rep(k_max + 1, searched)
      while (any(hi - lo > 1)) {
        mid <- lo + floor((hi - lo) / 2)
        fits <- cost(mid, tricky) <= b[tricky]
        lo[fits] <- mid[fits]
        hi[!fits] <- mid[!fits]
      }
      k[tricky] <- lo
    }
    if (add) {
      target <- h + k / nn
      same <- target == h
      target[same] <- h[same]
    } else {
      target <- k / nn
    }
    value[act] <- target
  }
  structure(list(value = value, refuse = refuse), searched = searched)
}

# The sizing verbs' use of the kernel: the targets of the fractional
# instruments `ids` of one call, or the classed refusal of the whole call
# when any of them is out of range.
ledgr_target_step <- function(budget, price, digits, holding, ids) {
  sized <- ledgr_step_size(budget, price, digits, holding)
  if (any(sized$refuse)) {
    bad <- ids[which(sized$refuse)[[1L]]]
    rlang::abort(
      sprintf(
        paste("Sizing `%s` on its quantity step of %s needs more than 2^52 - 2 steps;",
          "the request is out of range for that step and nothing is sized."),
        bad, .ledgr_quantity_step_labels[digits[which(sized$refuse)[[1L]]]]
      ),
      class = c("ledgr_quantity_step_out_of_range", "ledgr_invalid_strategy_result")
    )
  }
  sized$value
}

# The run's digit counts on a context's decision axis, or NULL for whole
# units. A marked run's context axis is a subset of the run axis.
ledgr_target_step_digits <- function(ctx, universe) {
  digits <- unclass(ctx)[[".quantity_digits"]]
  if (is.null(digits)) return(NULL)
  if (identical(names(digits), universe)) return(unname(digits))
  out <- unname(digits[match(universe, names(digits))])
  out[is.na(out)] <- 0L
  out
}
