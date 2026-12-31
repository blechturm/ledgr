# Usage: Rscript --vanilla <this script> <new output directory> [before]
# Planted records only: no window, host probe, package load or registration.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 1:2, !file.exists(a[[1L]]))
dir.create(a[[1L]], recursive = TRUE)
out <- normalizePath(a[[1L]], winslash = "/")
root <- normalizePath(".", winslash = "/")
# Explicit repository context avoids changing Git's configuration in a worktree.
Sys.setenv(GIT_DIR = sub("^gitdir: ", "", readLines(".git")), GIT_WORK_TREE = root)
harness <- "dev/bench/timing"
draft <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1"
checker <- paste0(draft, "-check-pairs.R")
checker_text <- if (length(a) == 2L) system2("git", c("show", paste0("HEAD:", checker)), stdout = TRUE) else readLines(checker)
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
base <- "be7c1d873846ff886f0a34719b5d038ce62e952c"
candidate <- "5bec69a3e7e5846789bbb221d46d12dae865450d"
spec <- timing_read_protocol(draft)
protocol_source <- draft
# Synthetic validity records use committed inputs; exercise the current companion
# against those records without pretending uncommitted inputs are registered.
draft <- file.path(out, "protocols", "ws9-verified-open-1")
dir.create(draft, recursive = TRUE)
for (f in timing_protocol_files) writeLines(system2("git", c("show", paste0(commit, ":", protocol_source, "/", f)), stdout = TRUE), file.path(draft, f))
plan <- timing_plan(spec)
write <- function(x, p) write.csv(x, p, row.names = FALSE)
record <- function(dir, aa) {
  dir.create(file.path(dir, "protocol"), recursive = TRUE)
  dir.create(file.path(dir, "harness"))
  stopifnot(all(file.copy(file.path(draft, timing_protocol_files), file.path(dir, "protocol"))),
    all(file.copy(file.path(harness, timing_harness_files), file.path(dir, "harness"))))
  for (f in timing_harness_files) writeLines(system2("git", c("show", paste0(commit, ":", harness, "/", f)), stdout = TRUE), file.path(dir, "harness", f))
  s <- list(protocol = spec$id, attempt = sub("^attempt-", "", basename(dir)),
    label = if (aa) "calibration" else "comparison", mode = if (aa) "aa" else "gate",
    test_hook = "none", disposition = "synthetic approved attempt", disposition_role = "maintainer",
    disposition_ref = "synthetic-only", status = "complete", status_reason = "none",
    harness_commit = commit, harness_source = harness, protocol_source = protocol_source,
    inputs_start = "verified", inputs_end = "verified", base_commit = base, base_product = base,
    base_lib = "E:/synthetic/base", candidate_commit = if (aa) base else candidate,
    candidate_product = if (aa) base else candidate, candidate_lib = "E:/synthetic/candidate",
    root_id = "100@1700000000000", root_affinity = "65535", plan_guid = timing_plan_guid)
  timing_write_kv(s, file.path(dir, "session.csv"))
  write(plan, file.path(dir, "plan.csv"))
  n <- nrow(plan)
  r <- as.data.frame(setNames(rep(list(rep("none", n)), length(timing_raw_fields)), timing_raw_fields))
  r[c("slot", "pair", "cell", "arm")] <- plan
  r$seq <- seq_len(n); r$clock <- "cold"; r$outcome <- "ok"; r$exit_status <- "0"
  r$seconds <- ifelse(r$arm == "candidate", if (aa) 1.001 else 0.999, 1)
  r$work <- paste0(r$cell, ":synthetic")
  r$launched <- 1700000000 + seq_len(n)
  r$pid <- 1000L + seq_len(n); r$created <- sprintf("%.0f", r$launched * 1000)
  r$affinity <- "65535"
  r$chain <- paste0(r$pid, "@", r$created, "=65535;", s$root_id, "=65535")
  r$plan_guid <- timing_plan_guid
  r$ledgr_path <- paste0(ifelse(r$arm == "base", s$base_lib, s$candidate_lib), "/ledgr")
  r$ledgr_commit <- ifelse(r$arm == "base", base, s$candidate_commit)
  write(r, file.path(dir, "raw.csv"))
  host <- data.frame(phase = c("before", rep("during", n), "after"), slot = c(NA, plan$slot, NA),
    at = c(1700000000, r$launched - 0.1, tail(r$launched, 1L) + 1), plan_guid = timing_plan_guid,
    cpu_percent = 0, root_chain = paste0(s$root_id, "=65535"), foreign_r = "none",
    cpu_max_ms = 0, cpu_top = "none", cpu_unreadable = 0)
  write(host, file.path(dir, "host.csv"))
  invisible(dir)
}
run <- function(comparison, calibration, observations) {
  e <- new.env(parent = globalenv())
  e$commandArgs <- function(trailingOnly = FALSE) if (trailingOnly)
    c(comparison, candidate, calibration) else paste0("--file=", checker)
  # Only redirect the unregistered protocol location; execute the real shared checker.
  e$source <- function(file) {
    target <- parent.frame(); sys.source(file, envir = target); target$protocol <- draft
  }
  e$quit <- function(save, status) e$exit_status <- status
  e$stopifnot <- function(...) tryCatch(base::stopifnot(...), error = function(err) {
    e$failure <- conditionMessage(err); stop(err)
  })
  lines <- capture.output(eval(parse(text = checker_text), envir = e), type = "output")
  list(status = e$exit_status, lines = c(lines, e$failure))
}
cases <- c("same_ordinals", "separate_ordinals", "wrong_ordinal", "other_protocol", "other_build", "other_work",
           "tiny_noise", "missing_calibration", "unapproved_comparison")
results <- list()
for (case in cases) {
  dir <- file.path(out, case)
  cal <- file.path(dir, "calibration", if (case == "same_ordinals") "attempt-2" else "attempt-1")
  cmp <- file.path(dir, "comparison", "attempt-2")
  record(cal, TRUE); record(cmp, FALSE)
  obs <- file.path(cmp, "observations"); dir.create(obs)
  for (i in seq_len(nrow(plan))) write(data.frame(slot = plan$slot[i], cell = plan$cell[i],
    arm = plan$arm[i], threads = if (plan$cell[i] == "sharadar_one") 1L else 4L, peak_bytes = 1e6,
    attempt = normalizePath(cmp, winslash = "/"), label = "comparison", attempt_ordinal = "2"),
    file.path(obs, paste0(plan$slot[i], ".csv")))
  s <- timing_read_kv(file.path(cal, "session.csv"))
  if (case == "wrong_ordinal") s$attempt <- "2"
  if (case == "other_protocol") s$protocol <- "another-protocol"
  r <- read.csv(file.path(cal, "raw.csv"))
  if (case == "other_build") {
    s$base_commit <- s$candidate_commit <- s$base_product <- s$candidate_product <- candidate
    r$ledgr_commit <- candidate
  }
  if (case == "other_work") r$work <- paste0(r$work, "-different")
  if (case == "tiny_noise") r$seconds[r$cell == "tiny_bars" & r$arm == "candidate"] <- 1.0051
  timing_write_kv(s, file.path(cal, "session.csv")); write(r, file.path(cal, "raw.csv"))
  if (case == "missing_calibration") cal <- file.path(dir, "absent", "attempt-1")
  if (case == "unapproved_comparison") {
    s <- timing_read_kv(file.path(cmp, "session.csv")); s$disposition <- "none"
    timing_write_kv(s, file.path(cmp, "session.csv"))
  }
  if (case == "separate_ordinals") {
    stopifnot(timing_check(draft, cmp, repo = root)$ok, timing_check(draft, cal, aa = TRUE, repo = root)$ok)
  }
  result <- run(cmp, cal, obs)
  writeLines(result$lines, file.path(dir, "pair-check.txt"))
  expected <- if (case == "same_ordinals" || (case == "separate_ordinals" && length(a) == 1L) ||
    (case == "wrong_ordinal" && length(a) == 2L)) 0L else if (case == "tiny_noise" && length(a) == 1L) 1L else 2L
  results[[case]] <- data.frame(case = case, expected = expected, actual = result$status)
  cat(case, result$status, "expected", expected, "\n")
}
results <- do.call(rbind, results)
write(results, file.path(out, "results.csv"))
stopifnot(identical(results$actual, results$expected))
