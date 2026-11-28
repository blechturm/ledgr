# LDG-3292 item 6, preparation family driver: the boundary/refusal and
# hydration-chunk proofs (i6_prep_check.R), the edge proof (prep_edges.R,
# unchanged: it reads only the fixture's input frames and loads no ledgr) and
# the digest streams (i6_prep_digests.R), each step a fresh Rscript, each
# debug mode its own process (LEDGR_INTERNAL_DEBUG set for the child).
#
#   Rscript i6_prep_driver.R --lib=<candidate> --pin=<pin library> --scratch=<dir>
#     --evidence=<dir> [--steps=check,edges,digests]
local({
  argv <- commandArgs(TRUE)
  a <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("dv", list(lib = a("lib"), pin = a("pin"), scratch = a("scratch"), evidence = a("evidence"),
                    steps = strsplit(a("steps", "check,edges,digests"), ",")[[1L]]), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(dv$evidence, recursive = TRUE, showWarnings = FALSE)
dir.create(dv$scratch, recursive = TRUE, showWarnings = FALSE)
status_file <- file.path(dv$evidence, "prep_driver_status.txt")
say <- function(...) { line <- sprintf(...); cat(format(Sys.time(), "%H:%M:%S"), line, "\n"); cat(line, "\n", file = status_file, append = TRUE); flush.console() }
step <- function(name, args, debug = NULL) {
  t0 <- proc.time()[["elapsed"]]
  if (!is.null(debug)) Sys.setenv(LEDGR_INTERNAL_DEBUG = debug) else Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  log <- file.path(dv$evidence, paste0(name, ".log"))
  st <- suppressWarnings(system2(rscript, args, stdout = log, stderr = log))
  say("%s: status %s, %.0f s; %s", name, st, proc.time()[["elapsed"]] - t0, paste(utils::tail(readLines(log, warn = FALSE), 1L), collapse = ""))
}
wd <- tempfile("i6_prep_wd_"); dir.create(wd); setwd(wd)
src <- file.path(dv$scratch, "src", "history-prepare.R")
if ("check" %in% dv$steps) step("prep_check", c(file.path(here, "i6_prep_check.R"), paste0("--lib=", dv$lib), paste0("--pin=", dv$pin),
  "--caps=C:/Users/maxth/ledgr-wt/cut27-scratch/close/prep_caps", "--caps-intraday=C:/Users/maxth/ledgr-wt/cut27-scratch/close/prep_caps_intraday",
  paste0("--source=", src), paste0("--scratch=", file.path(dv$scratch, "prep")), paste0("--out=", file.path(dv$evidence, "prep_check.csv"))))
if ("edges" %in% dv$steps) for (d in c("0", "1")) step(paste0("prep_edges_d", d), c(file.path(here, "prep_edges.R"),
  paste0("--out=", file.path(dv$evidence, sprintf("prep_edges_d%s.csv", d)))), debug = d)
if ("digests" %in% dv$steps) for (d in c("0", "1")) step(paste0("prep_digests_d", d), c(file.path(here, "i6_prep_digests.R"),
  paste0("--lib=", dv$lib), paste0("--out=", file.path(dv$scratch, "digests")), paste0("--summary=", dv$evidence), "--against=C:/Users/maxth/ledgr-wt/cut27-scratch/close/digests_pin",
  paste0("--manifest=", file.path(here, "evidence", "ldg3283", "prep_digests", "prep_digests.csv"))), debug = d)
say("PREP DRIVER DONE")
