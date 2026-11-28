# R199 / seed v3 Section 8.6 point 3 (correction round 1, review F7): the retained
# class (a) guard in the plan builder (candidate lean_plan_result, plan.R:144-147;
# ledgr_plan_result after the name map). The malformed input must refuse with
# ledgr_invalid_pulse_plan with debug on and return a plan with debug off. Run on the
# installed pin plus the candidate lean core. Preparatory only: the switched package's
# .ledgr_debug and .onLoad exist after LDG-3287, so the final proof is a Cut 28 gate.
#   Rscript guard_probe.R <repo> <pin library> <out dir>
a <- commandArgs(TRUE)
repo <- a[[1L]]; lib <- a[[2L]]; out <- a[[3L]]
source(file.path(repo, "dev", "lean_core", "load.R"))
on <- lean_core_load(lib, debug = TRUE)
off <- lean_core_load(lib, debug = FALSE)
call_guard <- function(lean) tryCatch(
  lean$lean_plan_result(list(fill = list(), rejection = list()), character(), 0, 1L, integer(), 1L),
  error = identity)
r_on <- call_guard(on)
r_off <- call_guard(off)
res <- data.frame(mode = c("debug on", "debug off"),
  outcome = c(if (inherits(r_on, "error")) paste(class(r_on), collapse = " ") else "returned",
              if (inherits(r_off, "error")) paste(class(r_off), collapse = " ") else "returned"),
  message = c(if (inherits(r_on, "error")) conditionMessage(r_on) else "",
              if (inherits(r_off, "error")) conditionMessage(r_off) else ""))
dir.create(out, showWarnings = FALSE, recursive = TRUE)
utils::write.csv(res, file.path(out, "guard_probe.csv"), row.names = FALSE)
print(res)
stopifnot(inherits(r_on, "ledgr_invalid_pulse_plan"), !inherits(r_off, "error"),
  identical(names(r_off), c("expected_final_cash", "economic_event_kinds", "fill", "rejection")))
cat("R199 guard PASS: refuses with ledgr_invalid_pulse_plan in debug, returns the plan in production\n")
