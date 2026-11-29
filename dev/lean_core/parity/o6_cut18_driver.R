# O6 (LDG-3292): rehosts cut18_witness.R's registered faults on the
# installed candidate. For each fault in evidence/ldg3292/o6/sites_cut18.csv
# and each debug mode, cut18_witness.R runs in a child process with
# --pre=o6_cut18_pre.R (the fault bound over the merged owner in that
# process), dumping its cases; o34_cut18_check.R then compares the dumps with
# cut18_pin.rds under the frozen call-field acceptances
# (o4_final/accepted_cut18.csv). A fault is CAUGHT in a mode when its marker
# ran there and the check fails on that mode's cases; UNREACHED when the
# marker did not run; MISSED when it ran and every case still matched. The
# control: the same run without a fault passes.
#
#   Rscript o6_cut18_driver.R --lib=<library> --records=<pin outcomes> --commit=<sha>
#     --repo=<worktree> --work=<dir> --evidence=<evidence/ldg3292/o6>
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("dv", list(here = here, lib = arg("lib"), records = arg("records"), commit = arg("commit"), repo = arg("repo"),
                    work = arg("work"), evidence = arg("evidence")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
sites <- file.path(dv$evidence, "sites_cut18.csv")
faults <- unique(utils::read.csv(sites, stringsAsFactors = FALSE)$mutation)
accepted <- file.path(dirname(dv$evidence), "o4_final", "accepted_cut18.csv")
run <- function(tag, fault) {
  dir <- file.path(dv$work, tag)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  reached <- c()
  for (d in 0:1) {
    log <- suppressWarnings(system2(rscript, c(file.path(dv$here, "cut18_witness.R"), paste0("--lib=", dv$lib), paste0("--debug=", d),
      paste0("--dump=", dir), paste0("--out=", file.path(dir, sprintf("witness_d%d.csv", d))),
      if (nzchar(fault)) c(paste0("--pre=", file.path(dv$here, "o6_cut18_pre.R")), paste0("--o6-mutation=", fault),
        paste0("--sites=", sites), paste0("--commit=", dv$commit), paste0("--repo=", dv$repo))), stdout = TRUE, stderr = TRUE))
    writeLines(log, file.path(dir, sprintf("witness_d%d.log", d)))
    reached[[paste0("d", d)]] <- any(grepl("^O6 REACHED: TRUE", log))
  }
  out <- file.path(dir, "check.csv")
  st <- suppressWarnings(system2(rscript, c(file.path(dv$here, "o34_cut18_check.R"), paste0("--records=", dv$records),
    paste0("--candidate=", dir), paste0("--work=", file.path(dir, "check_work")), paste0("--out=", out),
    paste0("--accepted=", accepted)), stdout = file.path(dir, "check.log"), stderr = file.path(dir, "check.log")))
  res <- tryCatch(utils::read.csv(out, stringsAsFactors = FALSE), error = function(e) NULL)
  lapply(c("d0", "d1"), function(d) {
    f <- if (is.null(res)) NULL else res[res$kind == "cut18" & res$key == d & res$status == "FAIL", ]
    data.frame(fault = if (nzchar(fault)) fault else "(control: no fault)", debug = d, reached = isTRUE(reached[[d]]),
      check_exit = st, failing_cases = paste(f$path, collapse = ","),
      verdict = if (!nzchar(fault)) (if (st == 0L) "PASS" else "FAIL") else if (!isTRUE(reached[[d]])) "UNREACHED" else
        if (NROW(f)) "CAUGHT" else "MISSED", stringsAsFactors = FALSE)
  })
}
rows <- run("control", "")
for (f in faults) {
  rows <- c(rows, run(f, f))
  cat(f, ":", vapply(utils::tail(rows, 2L), function(r) r$verdict, ""), "\n")
}
res <- do.call(rbind, rows)
utils::write.csv(res, file.path(dv$evidence, "o6_cut18_results.csv"), row.names = FALSE)
print(table(res$verdict))
