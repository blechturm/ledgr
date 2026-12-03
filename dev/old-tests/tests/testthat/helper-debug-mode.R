# The suite's observed debug mode (seam seed v3,
# rfc_lean_core_test_seams_v0_2_3_seed_v3.md, Sections 8.5 and 8.6; LDG-3286
# inventory row R199). Runs once when the helpers load, before any test.
#
# Point 1: the namespace flag `.ledgr_debug`, read with get() (no :::), is
# written to the run's output and must equal the mode LEDGR_INTERNAL_DEBUG
# requests (unset or "0": off; "1": on). Requesting a mode is not evidence.
# Point 3: the retained debug-only guard in ledgr_plan_result() runs and
# refuses with debug on, and is skipped with debug off: a plan whose
# economic_event_kinds are not a plain integer vector refuses with
# ledgr_invalid_pulse_plan, or comes back as the plan.
# Each check stops the suite with class ledgr_test_debug_mode_error.

ledgr_test_debug_mode_check <- function(requested = Sys.getenv("LEDGR_INTERNAL_DEBUG")) {
  fail <- function(message) {
    stop(structure(class = c("ledgr_test_debug_mode_error", "error", "condition"),
                   list(message = message, call = NULL)))
  }
  ns <- asNamespace("ledgr")
  observed <- get(".ledgr_debug", envir = ns, inherits = FALSE)
  message(sprintf("ledgr internal debug mode: observed %s (.ledgr_debug = %s; LEDGR_INTERNAL_DEBUG = %s)",
                  if (isTRUE(observed)) "on" else "off", format(observed),
                  if (nzchar(requested)) dQuote(requested, FALSE) else "unset"))
  if (!is.logical(observed) || length(observed) != 1L || is.na(observed)) {
    fail("The ledgr namespace flag `.ledgr_debug` is not TRUE or FALSE.")
  }
  expected <- if (requested %in% c("", "0")) FALSE else if (identical(requested, "1")) TRUE else NA
  if (is.na(expected)) {
    fail(sprintf("LEDGR_INTERNAL_DEBUG = \"%s\" is neither unset, \"0\" nor \"1\".", requested))
  }
  if (!identical(observed, expected)) {
    fail(sprintf("ledgr internal debug mode mismatch: the loaded namespace has .ledgr_debug = %s, but LEDGR_INTERNAL_DEBUG requests %s.",
                 observed, expected))
  }

  plan_result <- get("ledgr_plan_result", envir = ns, inherits = FALSE)
  got <- tryCatch(
    plan_result(list(fill = list(), rejection = list()), character(), 0, 1L, integer(), 1L),
    error = function(e) e
  )
  if (observed) {
    want <- "Invalid internal plan: `economic_event_kinds` is not a plain integer vector."
    if (!inherits(got, "ledgr_invalid_pulse_plan") || !identical(conditionMessage(got), want)) {
      fail(sprintf("With debug on, ledgr_plan_result() did not refuse the malformed plan with ledgr_invalid_pulse_plan (%s).",
                   if (inherits(got, "condition")) conditionMessage(got) else "it returned a value"))
    }
  } else {
    want <- list(expected_final_cash = 0, economic_event_kinds = character(), fill = list(), rejection = list())
    if (!identical(got, want)) {
      fail(sprintf("With debug off, ledgr_plan_result() did not return the plan unchecked (%s).",
                   if (inherits(got, "condition")) conditionMessage(got) else "a different value"))
    }
  }
  invisible(list(requested = requested, observed = observed))
}

ledgr_test_debug_mode <- ledgr_test_debug_mode_check()
