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

# Until fractional sizing is installed (Cut 44 LDG-3350), a fractional
# policy refuses before anything executes: a committed run, a sweep
# candidate, a walk-forward execution and experiment-derived inspection. It
# is never sized in whole units.
ledgr_quantity_step_refuse_execution <- function(policy, what) {
  if (is.null(policy)) return(invisible(TRUE))
  rlang::abort(
    sprintf("%s cannot execute a fractional `quantity_step` yet: this build records the declaration and does not size on it.", what),
    class = c("ledgr_quantity_step_not_executable", "ledgr_invalid_experiment")
  )
}
