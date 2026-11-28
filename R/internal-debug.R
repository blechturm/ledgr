# The package debug mode (lean core test-seams seed v3, Section 8). One flag,
# `.ledgr_debug`: with it on, every retained debug assertion runs and the fold
# seat calls ledgr_fold_envelope_plain() (the step-through path) instead of the
# compiled body in a hashed frame. It changes assertions and which form of the
# one body runs, never arithmetic, ownership or publication (pulse plumbing
# R1), and it is not part of any identity, store, config or result.
#
# For contributors, not users: set LEDGR_INTERNAL_DEBUG to "1" before ledgr
# loads. It is read once per namespace load (.onLoad); later Sys.setenv()
# calls do not change a loaded namespace, and there is no runtime setter.

# The installed default: production.
.ledgr_debug <- FALSE

# LEDGR_INTERNAL_DEBUG: unset or "0" is FALSE, "1" is TRUE, anything else is
# refused before any other load side effect.
ledgr_internal_debug_parse <- function(value) {
  if (identical(value, "") || identical(value, "0")) return(FALSE)
  if (identical(value, "1")) return(TRUE)
  rlang::abort(
    sprintf("LEDGR_INTERNAL_DEBUG must be unset, \"0\" or \"1\", not \"%s\".", value),
    class = "ledgr_invalid_internal_debug"
  )
}
