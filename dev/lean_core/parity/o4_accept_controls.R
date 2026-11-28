# Controls for the cut18 call-field acceptances (LDG-3292 O4 rerun; Cut 28
# amendment_ws49b (2)): each scenario runs o34_cut18_check.R in a child
# process on a scratch copy of the cut18 dumps (and of the acceptance table)
# and requires its exit status and the failing reason. Records only read.
#
#   Rscript o4_accept_controls.R --records=<pin outcomes> --candidate=<dir with cut18/>
#     --accepted=<csv> --scratch=<empty dir> --out=<csv>
#
# Scenarios: positive (PASS); extra_field (an accepted case's message also
# changed: FAIL); wrong_call (an accepted case's call names another function:
# FAIL); unaccepted_case (the call of a case outside the four changed: FAIL);
# unknown_authority (a row's authority outside the registry: FAIL);
# unused_acceptance (a row for an identical case: FAIL).
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("oc", list(here = here, records = arg("records"), candidate = arg("candidate"), accepted = arg("accepted"),
                    scratch = arg("scratch"), out = arg("out")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(file.path(oc$scratch, "candidate", "cut18"), recursive = TRUE, showWarnings = FALSE)
stopifnot(all(file.copy(list.files(file.path(oc$candidate, "cut18"), full.names = TRUE), file.path(oc$scratch, "candidate", "cut18"))))
acc0 <- utils::read.csv(oc$accepted, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
results <- list()
scenario <- function(tag, expect_status, expect, acc = acc0, edit = NULL) {
  af <- file.path(oc$scratch, paste0("accepted_", tag, ".csv"))
  utils::write.csv(acc, af, row.names = FALSE)
  f <- file.path(oc$scratch, "candidate", "cut18", "cut18_lean_d0.rds")
  orig <- readRDS(f)
  if (!is.null(edit)) saveRDS(edit(orig), f)
  out <- file.path(oc$scratch, paste0("check_", tag, ".csv"))
  log <- suppressWarnings(system2(rscript, c(file.path(oc$here, "o34_cut18_check.R"), paste0("--records=", oc$records),
    paste0("--candidate=", file.path(oc$scratch, "candidate")), paste0("--work=", file.path(oc$scratch, paste0("work_", tag))),
    paste0("--out=", out), paste0("--accepted=", af)), stdout = TRUE, stderr = TRUE))
  saveRDS(orig, f)
  status <- attr(log, "status"); if (is.null(status)) status <- 0L
  r <- if (file.exists(out)) utils::read.csv(out, stringsAsFactors = FALSE) else NULL
  fails <- if (is.null(r)) character() else r$detail[r$status == "FAIL"]
  ok <- identical(as.integer(status), as.integer(expect_status)) && (is.null(expect) || any(grepl(expect, fails, fixed = TRUE)))
  results[[length(results) + 1L]] <<- data.frame(scenario = tag, status = status, n_fail = length(fails),
    first_fail = if (length(fails)) fails[[1L]] else "", verdict = if (ok) "OK" else "CONTROL FAILED", stringsAsFactors = FALSE)
  cat(sprintf("%-18s status %s  %s\n", tag, status, if (ok) "OK" else "CONTROL FAILED"))
}
k <- "R1|max_weight_equity_negative"
scenario("positive", 0L, NULL)
scenario("extra_field", 1L, "after the scoped transformation the case outcomes still differ",
  edit = function(o) { o[[k]]$error$fields$message <- paste0(o[[k]]$error$fields$message, " "); o })
scenario("wrong_call", 1L, "after the scoped transformation the case outcomes still differ",
  edit = function(o) { o[[k]]$error$fields$call <- "ledgr_apply_risk_step_max_weight"; o })
other <- setdiff(names(Filter(function(v) is.character(v$error$fields$call), readRDS(file.path(oc$records, "cut18", "cut18_pin.rds")))),
                 unique(acc0$path))[[1L]]
scenario("unaccepted_case", 1L, "different, not an accepted difference",
  edit = function(o) { o[[other]]$error$fields$call <- "ledgr_apply_risk_plan"; o })
a <- acc0; a$rules[[1L]] <- sub("|RISK_MERGE_CALL", "|NOT_AN_AUTHORITY", a$rules[[1L]], fixed = TRUE); a$authority[[1L]] <- "NOT_AN_AUTHORITY"
scenario("unknown_authority", 1L, "unknown authority", acc = a)
x <- acc0[1L, ]; x$path <- other
scenario("unused_acceptance", 1L, "accepted difference not observed", acc = rbind(acc0, x))
res <- do.call(rbind, results)
utils::write.csv(res, oc$out, row.names = FALSE)
cat(if (all(res$verdict == "OK")) "O4 ACCEPT CONTROLS PASS\n" else "O4 ACCEPT CONTROLS FAIL\n")
quit(save = "no", status = if (all(res$verdict == "OK")) 0L else 1L)
