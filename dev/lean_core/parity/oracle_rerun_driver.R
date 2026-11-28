# LDG-3292 O1/O4 rerun after amendment_ws49b, in one driver: O1 through
# oracle_o1_driver.R, then O4: cut18_witness.R in each debug mode on the same
# library, o34_cut18_check.R with the frozen call-field acceptances, and their
# controls.
#
#   Rscript oracle_rerun_driver.R --lib=<installed library> --records=<pin outcomes>
#     --work=<dir outside the repository> --evidence=<evidence/ldg3292>
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("rv", list(here = here, lib = arg("lib"), records = arg("records"), work = arg("work"), evidence = arg("evidence")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
step <- function(name, args, log) {
  t0 <- Sys.time()
  status <- suppressWarnings(system2(rscript, args, stdout = log, stderr = log))
  cat(sprintf("%s: exit %s, %.1f min\n", name, status, as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  status
}
o1e <- file.path(rv$evidence, "o1_final"); o4e <- file.path(rv$evidence, "o4_final")
dir.create(o1e, recursive = TRUE, showWarnings = FALSE); dir.create(o4e, recursive = TRUE, showWarnings = FALSE)
file.copy(file.path(rv$evidence, "o1", "accepted.csv"), file.path(o1e, "accepted.csv"), overwrite = FALSE)
s <- c(o1 = step("O1 driver", c(file.path(rv$here, "oracle_o1_driver.R"), paste0("--lib=", rv$lib), paste0("--records=", rv$records),
  paste0("--work=", file.path(rv$work, "o1")), paste0("--evidence=", o1e)), file.path(o1e, "o1_driver.log")))
dump <- file.path(rv$work, "o4", "candidate")
for (d in 0:1) {
  s[[sprintf("cut18_d%d", d)]] <- step(sprintf("cut18_witness d%d", d), c(file.path(rv$here, "cut18_witness.R"), paste0("--lib=", rv$lib),
    paste0("--debug=", d), paste0("--dump=", dump), paste0("--out=", file.path(o4e, sprintf("cut18_witness_d%d.csv", d))),
    paste0("--pin=", file.path(rv$records, "cut18", "cut18_pin.rds"))), file.path(o4e, sprintf("cut18_witness_d%d.log", d)))
}
s[["o4_check"]] <- step("o34_cut18_check", c(file.path(rv$here, "o34_cut18_check.R"), paste0("--records=", rv$records),
  paste0("--candidate=", dump), paste0("--work=", file.path(rv$work, "o4", "check")), paste0("--out=", file.path(o4e, "oracle_check_cut18.csv")),
  paste0("--accepted=", file.path(o4e, "accepted_cut18.csv"))), file.path(o4e, "oracle_check_cut18.log"))
s[["o4_controls"]] <- step("O4 acceptance controls", c(file.path(rv$here, "o4_accept_controls.R"), paste0("--records=", rv$records),
  paste0("--candidate=", dump), paste0("--accepted=", file.path(o4e, "accepted_cut18.csv")),
  paste0("--scratch=", file.path(rv$work, "o4", "controls")), paste0("--out=", file.path(o4e, "accept_controls_cut18.csv"))),
  file.path(o4e, "accept_controls_cut18.log"))
utils::write.csv(data.frame(step = names(s), exit = unname(s)), file.path(rv$evidence, "rerun_summary.csv"), row.names = FALSE)
print(s)
cat(if (all(s == 0)) "RERUN DRIVER DONE: all steps passed\n" else "RERUN DRIVER DONE WITH FAILURES\n")
