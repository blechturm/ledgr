# Cut 42 exposure check (LDG-3338, decision (6)): the frozen rule, applied to
# the rows exposure.ps1 wrote. Prints counts and the outcome; no timing is
# read and no private value is printed.
#   Rscript exposure_check.R <exposure_plan.csv> <records folder> [aggregates.csv]
# Outcome, fixed before the run:
#   RETURN         a slot is missing, a candidate slot failed, a control slot
#                  failed with another error, or a row does not match the plan
#   UNINFORMATIVE  fewer than three control slots failed with the Roaring error
#   PASS           otherwise: no candidate failure observed, at least three
#                  matching control failures. Not proof that the fault is gone.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) %in% 2:3)
plan <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
fault <- "Corrupted Roaring segment: invalid run bounds or ordering"
files <- file.path(a[[2L]], "rows", sprintf("slot-%03d.csv", plan$slot))
have <- file.exists(files)
rows <- do.call(rbind, lapply(files[have], utils::read.csv, stringsAsFactors = FALSE, colClasses = "character"))
got <- plan[have, , drop = FALSE]
matches <- nrow(rows) == nrow(got) && all(as.integer(rows$slot) == got$slot) && all(rows$arm == got$arm) &&
  all(as.integer(rows$pair) == got$pair) && all(rows$cell == "run_sharadar_long_unscheduled")
ok <- rows$outcome == "ok"
roaring <- !ok & !is.na(rows$error) & grepl(fault, rows$error, fixed = TRUE)
other <- !ok & !roaring
agg <- do.call(rbind, lapply(c("base", "candidate"), function(arm) {
  i <- rows$arm == arm
  data.frame(arm = arm, planned = sum(plan$arm == arm), attempted = sum(i), ok = sum(ok[i]),
    roaring_fault = sum(roaring[i]), other_error = sum(other[i]),
    commits = paste(unique(rows$ledgr_commit[i]), collapse = ";"),
    libraries = length(unique(rows$ledgr_path[i])),
    plan_guids = paste(unique(rows$plan_guid[i]), collapse = ";"),
    affinities = paste(unique(rows$affinity[i]), collapse = ";"),
    work = paste(unique(rows$work[i & ok]), collapse = ";"), stringsAsFactors = FALSE)
}))
print(agg[c("arm", "planned", "attempted", "ok", "roaring_fault", "other_error")], row.names = FALSE)
cat("commits:", paste(agg$arm, agg$commits, collapse = "; "), "\n")
cat("power plan:", paste(unique(rows$plan_guid), collapse = ";"), " affinity:", paste(unique(rows$affinity), collapse = ";"), "\n")
base <- agg[agg$arm == "base", ]; cand <- agg[agg$arm == "candidate", ]
outcome <- if (!all(have) || !matches || cand$roaring_fault + cand$other_error > 0L || base$other_error > 0L) {
  "RETURN"
} else if (base$roaring_fault < 3L) "UNINFORMATIVE" else "PASS"
cat("CUT42_EXPOSURE", outcome, "\n")
if (length(a) == 3L) utils::write.csv(cbind(agg, outcome = outcome), a[[3L]], row.names = FALSE)
