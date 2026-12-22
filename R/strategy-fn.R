# Internal registry for functional strategies (keyed by digest).
ledgr_strategy_registry <- new.env(parent = emptyenv())

ledgr_get_strategy_admission <- function(key) {
  if (!is.character(key) || length(key) != 1 || is.na(key) || !nzchar(key)) {
    rlang::abort("Functional strategy key must be a non-empty string.", class = "ledgr_invalid_args")
  }
  if (!exists(key, envir = ledgr_strategy_registry, inherits = FALSE)) {
    rlang::abort(
      sprintf("Functional strategy not registered for key: %s", key),
      class = "ledgr_invalid_strategy"
    )
  }
  get(key, envir = ledgr_strategy_registry, inherits = FALSE)
}

ledgr_get_strategy_fn <- function(key) ledgr_get_strategy_admission(key)$fn
