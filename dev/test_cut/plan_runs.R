# Cut 29, LDG-3294: the job list for run 1 (or run 2), one fresh process per
# (fault, bound) and one clean run per execution condition.
# A fault's selection is every test file in which some block, or the file's
# setup, entered a function that hosts one of the fault's sites (trace.R):
# the site's top-level function, or the fold envelope for a site in one of
# its closures (and for the value fault). No other block can reach the fault
# in this process. A clean run per (debug, bound) covers the union of the
# files its faults select.
#
#   Rscript plan_runs.R --trace=<trace dir> --faults=<faults dir> --runs=<dir for outputs>
#     --lib= --repo= --commit= --tests= [--only-files=<file: restrict to these test files (run 2)>]
# Writes <runs>/selection.csv, <runs>/files_*.txt, <runs>/jobs_clean.txt and <runs>/jobs_faults.txt.
argv <- commandArgs(TRUE)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
runs <- arg("runs"); dir.create(runs, recursive = TRUE, showWarnings = FALSE)
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
# --all-files=<file of test file names> (Cut 30, LDG-3310): every clean and fault job runs the
# complete list, not a trace selection; --trace is then not read.
all_files <- arg("all-files", "")
hits <- if (nzchar(all_files)) data.frame(file = character(), fn = character()) else rd(file.path(arg("trace"), "trace_hits.csv"))
faults <- rd(file.path(arg("faults"), "faults.csv")); sites <- rd(file.path(arg("faults"), "sites.csv"))
only <- arg("only-files", "")
if (nzchar(only)) hits <- hits[hits$file %in% readLines(only), ]
toplevel <- unique(hits$fn)
run_faults <- faults[faults$kind %in% c("product", "product (value binding)", "control"), ]
sel <- list()
for (k in seq_len(nrow(run_faults))) {
  id <- run_faults$fault[[k]]
  fns <- unique(sites$fn[sites$fault == id])
  host <- unique(ifelse(fns %in% toplevel & fns != "ledgr_fold_envelope_plain", fns, "ledgr_fold_envelope"))
  if (!length(host)) host <- "ledgr_fold_envelope"
  files <- if (nzchar(all_files)) readLines(all_files) else sort(unique(hits$file[hits$fn %in% host]))
  for (b in strsplit(as.character(run_faults$bounds[[k]]), "/", fixed = TRUE)[[1L]]) {
    sel[[length(sel) + 1L]] <- data.frame(fault = id, kind = run_faults$kind[[k]], debug = run_faults$debug[[k]], bound = as.integer(b),
      host = paste(host, collapse = ";"), n_files = length(files), files = paste(files, collapse = ";"))
  }
}
sel <- do.call(rbind, sel)
utils::write.csv(sel, file.path(runs, "selection.csv"), row.names = FALSE)
# --minus=<an earlier run's selection.csv>: plan only the files each (fault, debug, bound) adds to
# that run (a supplemental run; combine.R joins the two runs' records afterwards).
minus <- arg("minus", "")
if (nzchar(minus)) {
  old <- rd(minus); ok <- paste(old$fault, old$debug, old$bound)
  sel$files <- vapply(seq_len(nrow(sel)), function(k) {
    prev <- old$files[match(paste(sel$fault[[k]], sel$debug[[k]], sel$bound[[k]]), ok)]
    paste(setdiff(strsplit(sel$files[[k]], ";")[[1L]], if (is.na(prev)) character() else strsplit(prev, ";")[[1L]]), collapse = ";")
  }, "")
  sel$n_files <- lengths(strsplit(sel$files, ";")); sel <- sel[nzchar(sel$files), ]
  utils::write.csv(sel, file.path(runs, "selection_added.csv"), row.names = FALSE)
}
rscript <- "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
job <- function(fault, debug, bound, files_txt, out) sprintf(
  "cd %s && NOT_CRAN=true LEDGR_INTERNAL_DEBUG=%d \"%s\" %s --lib=%s --repo=%s --commit=%s --tests=%s --files=%s --sites=%s --fault=%s --bound=%d --out=%s > %s 2>&1",
  runs, debug, rscript, file.path(here, "fault_run.R"), arg("lib"), arg("repo"), arg("commit"), arg("tests"), files_txt,
  file.path(arg("faults"), "sites.csv"), fault, bound, out, sub("[.]csv$", ".log", out))
# Two job lists: the clean runs (one per condition) first; a driver runs the fault jobs only after
# check_clean.R has accepted every clean run (clean before mutation).
clean_jobs <- character(); fault_jobs <- character()
cond <- unique(sel[, c("debug", "bound")])
for (k in seq_len(nrow(cond))) {
  d <- cond$debug[[k]]; b <- cond$bound[[k]]
  files <- sort(unique(unlist(strsplit(sel$files[sel$debug == d & sel$bound == b], ";"))))
  ft <- file.path(runs, sprintf("files_clean_d%d_b%d.txt", d, b)); writeLines(files, ft)
  clean_jobs <- c(clean_jobs, job("clean", d, b, ft, file.path(runs, sprintf("clean_d%d_b%d.csv", d, b))))
}
for (k in seq_len(nrow(sel))) {
  ft <- file.path(runs, sprintf("files_%s_d%d_b%d.txt", sel$fault[[k]], sel$debug[[k]], sel$bound[[k]])); writeLines(strsplit(sel$files[[k]], ";")[[1L]], ft)
  fault_jobs <- c(fault_jobs, job(sel$fault[[k]], sel$debug[[k]], sel$bound[[k]], ft, file.path(runs, sprintf("fault_%s_d%d_b%d.csv", sel$fault[[k]], sel$debug[[k]], sel$bound[[k]]))))
}
writeLines(clean_jobs, file.path(runs, "jobs_clean.txt")); writeLines(fault_jobs, file.path(runs, "jobs_faults.txt"))
cat(sprintf("%d fault runs, %d clean runs; files per fault: median %d, max %d\n", nrow(sel), nrow(cond),
            as.integer(stats::median(sel$n_files)), max(sel$n_files)))
