# Cut 42 exposure check, second disposition (LDG-3338): the rule for two runs
# of the frozen plan judged together, fixed before the second run started.
# The first run alone was UNINFORMATIVE (exposure_check.R); the maintainer
# ordered one second run. Prints counts and the outcome; no timing is read
# and no private value is printed.
#   Rscript exposure_check_combined.R <exposure_plan.csv> <records 1> <records 2> [aggregates.csv]
# Outcome:
#   RETURN         in either run a slot is missing, a candidate slot failed,
#                  a control slot failed with another error, or a row does
#                  not match the plan
#   UNINFORMATIVE  fewer than three control slots across both runs failed
#                  with the Roaring error; returned without a further run
#   PASS           otherwise: no candidate failure observed in 200 runs, at
#                  least three matching control failures in 200. Not proof
#                  that the fault is gone. No slot of either run is excluded.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) %in% 3:4, !identical(normalizePath(a[[2L]]), normalizePath(a[[3L]])))
plan <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
fault <- "Corrupted Roaring segment: invalid run bounds or ordering"
complete <- TRUE
rows <- do.call(rbind, lapply(2:3, function(k) {
  files <- file.path(a[[k]], "rows", sprintf("slot-%03d.csv", plan$slot))
  have <- file.exists(files)
  r <- do.call(rbind, lapply(files[have], utils::read.csv, stringsAsFactors = FALSE, colClasses = "character"))
  got <- plan[have, , drop = FALSE]
  if (!all(have) || nrow(r) != nrow(got) || any(as.integer(r$slot) != got$slot) || any(r$arm != got$arm) ||
      any(as.integer(r$pair) != got$pair) || any(r$cell != "run_sharadar_long_unscheduled")) complete <<- FALSE
  cbind(run = k - 1L, r)
}))
ok <- rows$outcome == "ok"
roaring <- !ok & !is.na(rows$error) & grepl(fault, rows$error, fixed = TRUE)
other <- !ok & !roaring
agg <- do.call(rbind, lapply(c("base", "candidate"), function(arm) {
  i <- rows$arm == arm
  data.frame(arm = arm, planned = 2L * sum(plan$arm == arm), attempted = sum(i), ok = sum(ok[i]),
    roaring_fault = sum(roaring[i]), roaring_fault_run1 = sum(roaring[i & rows$run == 1L]),
    roaring_fault_run2 = sum(roaring[i & rows$run == 2L]), other_error = sum(other[i]),
    commits = paste(unique(rows$ledgr_commit[i]), collapse = ";"),
    libraries = length(unique(rows$ledgr_path[i])),
    plan_guids = paste(unique(rows$plan_guid[i]), collapse = ";"),
    affinities = paste(unique(rows$affinity[i]), collapse = ";"),
    work = paste(unique(rows$work[i & ok]), collapse = ";"), stringsAsFactors = FALSE)
}))
print(agg[c("arm", "planned", "attempted", "ok", "roaring_fault", "roaring_fault_run1", "roaring_fault_run2", "other_error")],
  row.names = FALSE)
cat("commits:", paste(agg$arm, agg$commits, collapse = "; "), "\n")
cat("power plan:", paste(unique(rows$plan_guid), collapse = ";"), " affinity:", paste(unique(rows$affinity), collapse = ";"), "\n")
base <- agg[agg$arm == "base", ]; cand <- agg[agg$arm == "candidate", ]
outcome <- if (!complete || cand$roaring_fault + cand$other_error > 0L || base$other_error > 0L) {
  "RETURN"
} else if (base$roaring_fault < 3L) "UNINFORMATIVE" else "PASS"
cat("CUT42_EXPOSURE_COMBINED", outcome, "\n")
if (length(a) == 4L) utils::write.csv(cbind(agg, outcome = outcome), a[[4L]], row.names = FALSE)
