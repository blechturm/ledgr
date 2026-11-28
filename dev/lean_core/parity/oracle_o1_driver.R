# LDG-3292 O1: the frozen final run. One driver, so nothing waits between
# steps: the candidate runner on every surviving recorded gate workload with
# LEDGR_INTERNAL_DEBUG=0 and =1, oracle_check.R on each with the approved
# dispositions and the frozen scoped acceptances, the observation-point and
# worker-origin controls in each mode, and the acceptance controls.
# Writes the result files to --evidence (small CSVs and logs) and the
# candidate outputs to --work (outside the repository).
#
#   Rscript oracle_o1_driver.R --lib=<installed switched library> --records=<pin outcomes>
#     --work=<dir> --evidence=<dir>
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("dv", list(here = here, lib = arg("lib"), records = arg("records"), work = arg("work"), evidence = arg("evidence"), commit = arg("commit", "")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(dv$evidence, recursive = TRUE, showWarnings = FALSE)
dir.create(dv$work, recursive = TRUE, showWarnings = FALSE)
manifest <- file.path(dv$here, "evidence", "ldg3282")
dispositions <- file.path(dv$here, "evidence", "ldg3285", "dispositions.csv")
accepted <- file.path(dv$evidence, "accepted.csv")
if (!file.exists(accepted)) stop("the frozen acceptance table is missing: ", accepted, call. = FALSE)
step <- function(name, args, log) {
  t0 <- Sys.time()
  status <- suppressWarnings(system2(rscript, args, stdout = log, stderr = log))
  cat(sprintf("%s: exit %s, %.1f min\n", name, status, as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  status
}
summary <- list()
for (d in 0:1) {
  out <- file.path(dv$work, sprintf("final_d%d", d))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = as.character(d))
  s1 <- step(sprintf("candidate d%d", d), c(file.path(dv$here, "oracle_candidate.R"), paste0("--lib=", dv$lib), paste0("--out=", out),
    paste0("--records=", dv$records), paste0("--dispositions=", dispositions)), file.path(dv$evidence, sprintf("candidate_d%d.log", d)))
  Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  for (f in c(sprintf("candidate_debug%d.csv", d), sprintf("points_debug%d.csv", d))) {
    if (file.exists(file.path(out, f))) file.copy(file.path(out, f), file.path(dv$evidence, f), overwrite = TRUE)
  }
  s2 <- step(sprintf("oracle_check d%d", d), c(file.path(dv$here, "oracle_check.R"), paste0("--records=", dv$records),
    paste0("--manifest=", manifest), paste0("--candidate=", out), paste0("--accepted=", accepted),
    paste0("--dispositions=", dispositions), "--gate-only=1", paste0("--out=", file.path(dv$evidence, sprintf("check_d%d.csv", d)))),
    file.path(dv$evidence, sprintf("check_d%d.log", d)))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = as.character(d))
  s4 <- step(sprintf("point controls d%d", d), c(file.path(dv$here, "oracle_points_controls.R"), paste0("--lib=", dv$lib),
    paste0("--records=", dv$records), paste0("--scratch=", file.path(dv$work, sprintf("point_controls_d%d", d))),
    paste0("--out=", file.path(dv$evidence, sprintf("point_controls_d%d.csv", d)))), file.path(dv$evidence, sprintf("point_controls_d%d.log", d)))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = as.character(d))
  s5 <- step(sprintf("worker controls d%d", d), c(file.path(dv$here, "oracle_workers_controls.R"), paste0("--lib=", dv$lib),
    paste0("--scratch=", file.path(dv$work, sprintf("worker_controls_d%d", d))),
    paste0("--out=", file.path(dv$evidence, sprintf("worker_controls_d%d.csv", d))), if (nzchar(dv$commit)) paste0("--commit=", dv$commit)), file.path(dv$evidence, sprintf("worker_controls_d%d.log", d)))
  Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  if (file.exists(file.path(out, sprintf("workers_debug%d.csv", d)))) {
    file.copy(file.path(out, sprintf("workers_debug%d.csv", d)), file.path(dv$evidence, sprintf("workers_debug%d.csv", d)), overwrite = TRUE)
  }
  summary[[length(summary) + 1L]] <- data.frame(debug = d, candidate_exit = s1, check_exit = s2, point_controls_exit = s4,
    worker_controls_exit = s5)
}
# The acceptance controls need a candidate whose positive check passes: the
# debug-on outputs (debug off carries s4_cash_overflow's unattributed
# difference, which confounds the positive scenario).
s3 <- step("acceptance controls", c(file.path(dv$here, "oracle_accept_controls.R"), paste0("--records=", dv$records),
  paste0("--manifest=", manifest), paste0("--candidate=", file.path(dv$work, "final_d1")), paste0("--accepted=", accepted),
  paste0("--dispositions=", dispositions), paste0("--scratch=", file.path(dv$work, "controls")),
  paste0("--out=", file.path(dv$evidence, "accept_controls.csv"))), file.path(dv$evidence, "accept_controls.log"))
s <- do.call(rbind, summary)
s$controls_exit <- s3
utils::write.csv(s, file.path(dv$evidence, "driver_summary.csv"), row.names = FALSE)
print(s)
cat(if (all(c(s$candidate_exit, s$check_exit, s$point_controls_exit, s$worker_controls_exit, s3) == 0)) "O1 DRIVER DONE: all steps passed\n" else "O1 DRIVER DONE WITH FAILURES\n")
