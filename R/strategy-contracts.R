ledgr_strategy_targets_contract <- function() {
  "a named numeric target vector, or ledgr_target, with names matching ctx$universe"
}

ledgr_strategy_intermediate_classes <- function() {
  c("ledgr_signal", "ledgr_selection", "ledgr_weights")
}

ledgr_is_strategy_intermediate <- function(x) {
  any(vapply(ledgr_strategy_intermediate_classes(), inherits, logical(1), x = x))
}

ledgr_abort_intermediate_strategy_result <- function(x) {
  cls <- intersect(class(x), ledgr_strategy_intermediate_classes())[[1]]
  rlang::abort(
    sprintf(
      "Strategies must not return `%s` directly. Helper pipelines must terminate in `ledgr_target` or a full named numeric target vector.",
      cls
    ),
    class = "ledgr_invalid_strategy_result"
  )
}


ledgr_validate_strategy_targets <- function(targets, universe, allow_empty = FALSE, axis_ok = FALSE, axis_attr = NULL) {
  # Fast path (deletion-readiness seed v2 Section 4.1), for a caller that
  # passes its run-constant universe predicate `axis_ok`
  # (ledgr_targets_axis_ok(universe)) and `axis_attr` (list(names = universe)):
  # a numeric vector whose only attribute is the axis as names is returned
  # as it is (targets[universe] of it is identical), and a helper's
  # ledgr_target with finite values named exactly by a non-empty axis is
  # returned unclassed, as below. Anything else takes the checks below.
  if (isTRUE(axis_ok) && isTRUE(allow_empty)) {
    if (is.numeric(targets) && identical(attributes(targets), axis_attr) && all(is.finite(targets))) return(targets)
    if (length(universe) > 0L && identical(class(targets), c("ledgr_target", "numeric"))) {
      u <- unclass(targets)
      if (is.numeric(u) && identical(names(u), universe) && all(is.finite(u))) {
        attributes(u) <- list(names = universe)   # u[universe]: the names just compared, nothing else
        return(u)
      }
    }
  }
  if (!is.character(universe) || (!isTRUE(allow_empty) && length(universe) < 1L) ||
      anyNA(universe) || any(!nzchar(universe))) {
    rlang::abort("`universe` must be a character vector.", class = "ledgr_invalid_strategy_result")
  }
  if (anyDuplicated(universe)) {
    rlang::abort("`universe` must not contain duplicates.", class = "ledgr_invalid_strategy_result")
  }

  # The intermediate refusal and the helper's normalisation (the unwrap step).
  if (ledgr_is_strategy_intermediate(targets)) {
    ledgr_abort_intermediate_strategy_result(targets)
  }
  if (inherits(targets, "ledgr_target")) {
    targets <- unclass(targets)
  }
  if (!is.numeric(targets) || (!isTRUE(allow_empty) && length(targets) < 1L)) {
    rlang::abort(
      sprintf(
        "`targets` must be %s; got %s.",
        ledgr_strategy_targets_contract(),
        paste(class(targets), collapse = "/")
      ),
      class = "ledgr_invalid_strategy_result"
    )
  }

  target_names <- names(targets)
  if (isTRUE(allow_empty) && length(universe) == 0L && length(targets) == 0L &&
      is.character(target_names) && length(target_names) == 0L) {
    return(targets)
  }
  if (is.null(target_names) ||
      length(target_names) != length(targets) ||
      anyNA(target_names) ||
      any(!nzchar(target_names)) ||
      anyDuplicated(target_names)) {
    rlang::abort(
      sprintf(
        "`targets` must be %s. Names must be unique, non-empty instrument IDs.",
        ledgr_strategy_targets_contract()
      ),
      class = "ledgr_invalid_strategy_result"
    )
  }
  if (any(!is.finite(targets))) {
    rlang::abort(
      sprintf(
        "`targets` must be %s. Target quantities must be finite numeric values.",
        ledgr_strategy_targets_contract()
      ),
      class = "ledgr_invalid_strategy_result"
    )
  }

  missing <- setdiff(universe, target_names)
  extra <- setdiff(target_names, universe)
  if (length(missing) > 0 || length(extra) > 0) {
    details <- c(
      if (length(missing) > 0) sprintf("missing instruments: %s", paste(missing, collapse = ", ")),
      if (length(extra) > 0) sprintf("extra instruments: %s", paste(extra, collapse = ", "))
    )
    rlang::abort(
      sprintf(
        "`targets` must be %s; %s.",
        ledgr_strategy_targets_contract(),
        paste(details, collapse = "; ")
      ),
      class = "ledgr_invalid_strategy_result"
    )
  }

  targets[universe]
}

ledgr_validate_strategy_intent_reason <- function(reason) {
  if (is.null(reason)) return(NULL)
  if (!is.character(reason) || length(reason) != 1L ||
      is.na(reason) || !nzchar(reason)) {
    rlang::abort(
      "`intent_reason` must be NULL or one non-empty character scalar.",
      class = "ledgr_invalid_strategy_result"
    )
  }
  as.character(reason)
}

ledgr_strategy_hold_zero <- function(ctx, params) {
  targets <- stats::setNames(rep(0, length(ctx$universe)), ctx$universe)
  list(targets = targets, state_update = list())
}

ledgr_strategy_echo <- function(ctx, params) {
  targets <- params$targets
  state_update <- params$state_update
  if (is.null(state_update)) state_update <- list()
  ledgr_validate_strategy_targets(targets, ctx$universe)
  list(targets = targets, state_update = state_update)
}

# The target check's universe predicate (allow_empty = TRUE), once per run
# for the fold's fixed axis.
ledgr_targets_axis_ok <- function(ids) {
  is.character(ids) && !anyNA(ids) && all(nzchar(ids)) && !anyDuplicated(ids)
}
