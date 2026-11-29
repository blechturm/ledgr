# LDG-3292 (Cut 28 amendment_ws49d): the red/green proofs of the maintainer's
# O6 and O8 decisions, in one driver, in each debug mode, on the installed
# candidate. Each new or named witness passes on the clean build and fails
# with its fault bound over the installed function (o6_mutate.R), the fault's
# marker reached:
#   O6 (2)  [R230] (test-strategy-state-ws17.R) against state_view_fast;
#   O8 (5)  [LTB-0568] (test-incomplete-zero-valued-prefix.R) against
#           zv_valued_prefix_reported and zv_metrics_not_withheld;
#   O8 (7)  [LTB-0569] (test-handler-leg-failure.R) against
#           leg_error_replaced and leg_rollback_skipped;
#   O8 (6)  the pre-commit leg-visibility witness of point (b)
#           (oracle_points.R): all 29 prefix workloads OK, and
#           witness_prefix_reads FAIL under write_in_loop;
#   O6 (1)  captured_row_duplicated, corporate_rows_after_fills and
#           capture_validation_deferred registered debug on: o6_driver.R
#           --extra rows at LEDGR_INTERNAL_DEBUG=1, each CAUGHT.
#
#   Rscript o8_proofs_driver.R --lib=<library> --records=<pin outcomes> --commit=<sha>
#     --work=<dir outside the repository> --evidence=<evidence/ldg3292>
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("pd", list(here = here, lib = arg("lib"), records = arg("records"), commit = arg("commit"), work = arg("work"),
                    evidence = arg("evidence"), repo = normalizePath(file.path(here, "..", "..", ".."), winslash = "/")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(pd$work, recursive = TRUE, showWarnings = FALSE)
tests <- file.path(pd$repo, "tests", "testthat")
o6_sites <- file.path(pd$evidence, "o6", "sites.csv"); o8_sites <- file.path(pd$evidence, "o8", "sites_o8.csv")
cases <- list(
  list(item = "O6 (2)", test = "test-strategy-state-ws17.R", desc = "[R230] the shared state view keeps the list class",
       fault = "state_view_fast", sites = o6_sites),
  list(item = "O8 (5)", test = "test-incomplete-zero-valued-prefix.R", desc = "", fault = "zv_valued_prefix_reported", sites = o8_sites),
  list(item = "O8 (5)", test = "test-incomplete-zero-valued-prefix.R", desc = "", fault = "zv_metrics_not_withheld", sites = o8_sites),
  list(item = "O8 (7)", test = "test-handler-leg-failure.R", desc = "", fault = "leg_error_replaced", sites = o8_sites),
  list(item = "O8 (7)", test = "test-handler-leg-failure.R", desc = "", fault = "leg_rollback_skipped", sites = o8_sites))
run_test <- function(cs, d, fault) {
  out <- file.path(pd$work, sprintf("%s_%s_d%d.csv", sub("[.]R$", "", cs$test), if (nzchar(fault)) fault else "clean", d))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = d); on.exit(Sys.unsetenv("LEDGR_INTERNAL_DEBUG"))
  suppressWarnings(system2(rscript, c(file.path(pd$here, "suite_fault_run.R"), paste0("--lib=", pd$lib), paste0("--test=", file.path(tests, cs$test)),
    paste0("--out=", out), if (nzchar(cs$desc)) shQuote(paste0("--desc=", cs$desc), type = "cmd"),
    if (nzchar(fault)) c(paste0("--mutation=", fault), paste0("--sites=", cs$sites), paste0("--commit=", pd$commit), paste0("--repo=", pd$repo))),
    stdout = paste0(out, ".log"), stderr = paste0(out, ".log")))
  utils::read.csv(out, stringsAsFactors = FALSE)
}
rows <- list()
for (cs in cases) for (d in 0:1) {
  clean <- run_test(cs, d, ""); faulty <- run_test(cs, d, cs$fault)
  ok <- clean$verdict == "PASS" && faulty$verdict == "FAIL" && isTRUE(faulty$reached)
  rows[[length(rows) + 1L]] <- data.frame(item = cs$item, witness = if (nzchar(cs$desc)) cs$desc else cs$test, fault = cs$fault, debug = d,
    clean = clean$verdict, with_fault = faulty$verdict, fault_reached = faulty$reached, fault_failed_expectations = faulty$failed,
    fault_errors = faulty$errors, fault_messages = faulty$messages,
    verdict = if (ok) "OK" else "PROOF FAILED", stringsAsFactors = FALSE)
  cat(sprintf("%s %s d%d: clean %s, %s %s (reached %s)\n", cs$item, cs$test, d, clean$verdict, cs$fault, faulty$verdict, faulty$reached))
}
# O8 (6): the point (b) leg-visibility witness
prefix <- c("witness_prefix_reads", "witness_prefix_reads_sweep", "witness_state_refusal", "s4_prefix_opening_sweep", "s4_prefix_opening_run",
  "s4_prefix_dividend_sweep", "s4_prefix_dividend_bought", "s4_prefix_dividend_run", "s4_prefix_dividend_stop", "s4_capacity_prefix",
  "s4_capacity_after_fill", "s4_capacity_fill", "s4_prefix_dispose_sweep", "s4_prefix_terminal_sweep", "s4_prefix_dispose_stop",
  "s4_life_capacity_p1", "s4_life_capacity_p1_ok", "s4_life_capacity_p5", "s4_life_capacity_p5_ok", "s4_wrap_plan_p1", "s4_wrap_plan_p1_eq",
  "s4_wrap_plan_p5", "s4_wrap_plan_p5_eq", "s4_wrap_life_p1", "s4_wrap_life_p1_eq", "s4_wrap_life_p5", "s4_wrap_life_p5_eq",
  "s5_compiled_capacity_at", "s5_compiled_capacity_over")
cand <- function(tag, d, workloads, fault = "") {
  out <- file.path(pd$work, sprintf("%s_d%d", tag, d))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = d); on.exit(Sys.unsetenv("LEDGR_INTERNAL_DEBUG"))
  suppressWarnings(system2(rscript, c(file.path(pd$here, "oracle_candidate.R"), paste0("--lib=", pd$lib), paste0("--out=", out),
    paste0("--workloads=", paste(workloads, collapse = ",")), if (nzchar(fault)) c(paste0("--mutation=", fault), paste0("--commit=", pd$commit))),
    stdout = paste0(out, ".log"), stderr = paste0(out, ".log")))
  list(points = utils::read.csv(file.path(out, sprintf("points_debug%d.csv", d)), stringsAsFactors = FALSE),
       log = utils::read.csv(file.path(out, sprintf("candidate_debug%d.csv", d)), stringsAsFactors = FALSE))
}
legs <- list()
for (d in 0:1) {
  clean <- cand("legs_clean", d, prefix)
  faulty <- cand("legs_write_in_loop", d, "witness_prefix_reads", "write_in_loop")
  ok_clean <- nrow(clean$points) == 29L && all(clean$points$verdict == "OK") && all(clean$points$handler_legs_max %in% c(0L, NA))
  ok_fault <- faulty$points$verdict == "FAIL" && grepl("visible in the output handler before the terminal transfer", faulty$points$problems) &&
    isTRUE(faulty$log$reached)
  legs[[length(legs) + 1L]] <- data.frame(item = "O8 (6)", debug = d, clean_workloads = nrow(clean$points), clean_ok = sum(clean$points$verdict == "OK"),
    clean_legs_max = max(c(0L, clean$points$handler_legs_max), na.rm = TRUE), fault = "write_in_loop", fault_workload = "witness_prefix_reads",
    fault_verdict = faulty$points$verdict, fault_legs_max = faulty$points$handler_legs_max, fault_reached = faulty$log$reached,
    verdict = if (ok_clean && ok_fault) "OK" else "PROOF FAILED", stringsAsFactors = FALSE)
  cat(sprintf("O8 (6) d%d: clean %d/%d OK, write_in_loop %s (legs %s)\n", d, sum(clean$points$verdict == "OK"), nrow(clean$points),
              faulty$points$verdict, faulty$points$handler_legs_max))
}
# O6 (1): the three faults registered debug on
ev6 <- file.path(pd$work, "o6_debug_on"); dir.create(file.path(ev6, "o6"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(ev6, "o1"), showWarnings = FALSE)
file.copy(o6_sites, file.path(ev6, "o6", "sites.csv"), overwrite = TRUE)
file.copy(file.path(pd$evidence, "o1", "accepted.csv"), file.path(ev6, "o1", "accepted.csv"), overwrite = TRUE)
st <- suppressWarnings(system2(rscript, c(file.path(pd$here, "o6_driver.R"), paste0("--lib=", pd$lib), paste0("--records=", pd$records),
  paste0("--commit=", pd$commit), paste0("--work=", file.path(pd$work, "o6_debug_on_run")), paste0("--evidence=", file.path(ev6, "o6")),
  "--extra=captured_row_duplicated:s4_dividend_mixed:1:1,corporate_rows_after_fills:s4_dividend_mixed:1:65536,capture_validation_deferred:s4_cash_overflow:1:65536"),
  stdout = file.path(pd$work, "o6_debug_on.log"), stderr = file.path(pd$work, "o6_debug_on.log")))
reg <- utils::read.csv(file.path(ev6, "o6", "o6_gate_results.csv"), stringsAsFactors = FALSE)
reg$new_messages <- iconv(reg$new_messages, "UTF-8", "ASCII", sub = "?")
reg$authority <- "Cut 28 amendment_ws49d (1): caught only by debug detectors; registered as a debug-on case"
utils::write.csv(reg, file.path(pd$evidence, "o6", "o6_debug_on_registered.csv"), row.names = FALSE)
res <- do.call(rbind, rows); lg <- do.call(rbind, legs)
utils::write.csv(res, file.path(pd$evidence, "o8", "red_green_tests.csv"), row.names = FALSE)
utils::write.csv(lg, file.path(pd$evidence, "o8", "red_green_leg_visibility.csv"), row.names = FALSE)
all_ok <- all(res$verdict == "OK") && all(lg$verdict == "OK") && all(reg$verdict == "CAUGHT")
print(res); print(lg); print(reg[, c("mutation", "workload", "debug", "verdict")])
cat(if (all_ok) "PROOFS DRIVER DONE: all proofs hold\n" else "PROOFS DRIVER DONE WITH FAILURES\n")
