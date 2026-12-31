# This tests orchestration only. Invoke ONLY with --dry-run. No child R,
# step, benchmark, package load, power mutation or affinity mutation runs.
args <- commandArgs(TRUE)
if (!"--dry-run" %in% args) stop("Self-test requires --dry-run")
source("dev/audit/ws3_ws9/night/night.R")
root <- sub("^--report=", "", grep("^--report=", args, value = TRUE))
if (length(root) != 1L) root <- file.path("E:/ledgr-tmp/night-prep", paste0("selftest-", format(Sys.time(), "%Y%m%dT%H%M%S")))
root_slash <- gsub("\\", "/", root, fixed = TRUE)
if (grepl("(^|/)\\.\\.(/|$)", root_slash) ||
    !(startsWith(root_slash, "E:/ledgr-tmp/night-prep/") || startsWith(root_slash, "dev/audit/ws3_ws9/night/")))
  stop("Self-test report must be below an authorized output root")
dir.create(root, recursive = TRUE, showWarnings = FALSE)
if (file.exists(file.path(root, "fixture.csv"))) stop("Choose a fresh self-test directory")
plan <- data.frame(
  step = c("cut43_gate", "verified_open_calibration", "verified_open_comparison", "verified_open_v2", "b_compare", "b_tail", "last"),
  campaign = c("cut43", "H", "H", "H", "B", "B", "Z"),
  command = "PENDING: self-test only; never execute", library = "host", estimate_min = 10,
  limit_min = 20, limit_gib = 24, kind = c("harness", "harness", "harness", "script", "harness", "script", "script"),
  gate = c("yes", "yes", "yes", "no", "no", "no", "no"), stringsAsFactors = FALSE)
write.csv(plan, file.path(root, "fixture.csv"), row.names = FALSE)
cases <- list(
  clean = list(spec = "", ran = 1:7),
  gate_miss = list(spec = "cut43_gate:gate_miss", ran = 1:7, at = 1L, verdict = "dry_run_gate_miss"),
  invalid = list(spec = "verified_open_calibration:invalid", ran = c(1, 2, 5, 6, 7), skips = c(3, 4), reason = "campaign stopped"),
  failed_workload = list(spec = "verified_open_v2:fail", ran = 1:7, at = 4L, verdict = "dry_run_workload_fail"),
  failed_workload_skips_tail = list(spec = "b_compare:fail", ran = c(1:5, 7), skips = 6L, reason = "campaign stopped"),
  guard = list(spec = "b_compare:guard", ran = c(1:5, 7), skips = 6L, reason = "campaign stopped", at = 5L, verdict = "dry_run_guard"),
  host_failure = list(spec = "host_check@3:fail", ran = 1:2, skips = 3:7, reason = "host check failed"),
  preflight_host_failure = list(spec = "host_check@0:fail", ran = integer(), skips = 1:7, reason = "preflight host check failed"),
  preflight_exception = list(spec = "preflight:fail", ran = integer(), skips = 1:7, reason = "simulated preflight failure"),
  calibration_noise = list(spec = "verified_open_calibration:gate_miss", ran = c(1, 2, 4:7), skips = 3L, reason = "calibration prerequisite"),
  nongate_miss = list(spec = "b_compare:gate_miss", ran = c(1:5, 7), skips = 6L, reason = "campaign stopped"),
  cutoff_at_start = list(spec = "", now = "2026-12-30T07:00:00", ran = integer(), skips = 1:7, reason = "07:00 cutoff"),
  cutoff_during_step = list(spec = "", now = "2026-12-30T06:55:00", ran = 1L, skips = 2:7, reason = "07:00 cutoff"),
  cutoff_at_boundary = list(spec = "", now = "2026-12-30T06:50:00", ran = 1L, skips = 2:7, reason = "07:00 cutoff")
)
failures <- character()
for (name in names(cases)) {
  case <- cases[[name]]
  dir <- file.path(root, name)
  result <- tryCatch({
    now <- if (is.null(case$now)) "2026-12-29T22:00:00" else case$now
    spec <- paste(c("host_check:pass", case$spec[nzchar(case$spec)]), collapse = ",")
    status <- night_main(c("--dry-run", paste0("--plan=", file.path(root, "fixture.csv")),
      paste0("--report=", dir), paste0("--simulate=", spec), paste0("--now=", now)))
    r <- read.csv(file.path(dir, "steps.csv"), stringsAsFactors = FALSE, na.strings = "")
    a <- read.csv(file.path(dir, "actions.csv"), stringsAsFactors = FALSE)
    nr <- read.csv(file.path(dir, "not_reached.csv"), stringsAsFactors = FALSE)
    expected <- plan$step[case$ran]
    ran <- r$step[!is.na(r$start)]
    stopifnot(identical(ran, expected), identical(tail(a$action, 1L), "restore"),
      grepl("no change", tail(a$detail, 1L)), !anyDuplicated(a$action),
      setequal(nr$step, setdiff(plan$step, expected)))
    if (length(case$skips)) stopifnot(all(grepl(case$reason, r$reason[case$skips], fixed = TRUE)))
    if (length(case$at)) stopifnot(identical(r$verdict[case$at], case$verdict))
    if (name == "cutoff_during_step") stopifnot(grepl("07:05:00", r$end[[1L]], fixed = TRUE))
    if (name == "guard") stopifnot(grepl("STOPPED", r$guard_line[[5L]]))
    expected_status <- if (name %in% c("host_failure", "preflight_host_failure", "preflight_exception")) 2L else 0L
    stopifnot(identical(status, expected_status))
    "PASS"
  }, error = function(e) paste("FAIL", conditionMessage(e)))
  cat(name, ": ", result, "\n", sep = "")
  flush.console()
  if (result != "PASS") failures <- c(failures, name)
}
extra <- tryCatch({
  # Test the shared checker's ambiguous exit 1 using output-shaped strings.
  stopifnot(
    night_shared_verdict(0L, "CHECK PASS") == "pass",
    night_shared_verdict(0L, "A/A VALID (validity and noise only; never gate evidence)") == "pass",
    night_shared_verdict(1L, c("CHECK FAIL (1): ratio above bound 1", "  ratio above bound: x ratio 2 > 1")) == "gate_miss",
    night_shared_verdict(1L, c("CHECK FAIL (2): ratio above bound 1; work differs 1", "  work differs: x")) == "invalid",
    night_shared_verdict(1L, "CHECK FAIL (1): missing cell 1") == "invalid",
    night_shared_verdict(1L, "Error: refused") == "invalid",
    night_shared_verdict(0L, "unrecognized output") == "invalid")
  stopifnot(identical(night_tokens('"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" x.R --out="E:/folder with space"'),
    c(night_rscript, "x.R", "--out=E:/folder with space")))
  for (p in c("dev/audit/ws3_ws9/night/night.R", "dev/audit/ws3_ws9/night/night_selftest.R",
    "dev/audit/ws3_ws9/night/restore_plan.R", "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R"))
    invisible(parse(file = p))
  base <- "dev/bench/timing/protocols/cut57-snapshot"
  draft <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1"
  traced_open <- function(dir) {
    lines <- readLines(file.path(dir, "workloads.R"))
    lines[grep("^  options[(]ledgr.debug", lines):grep("^  seconds <- c[(]cold = cold[)]", lines)]
  }
  stopifnot(identical(traced_open(base), traced_open(draft)))
  m <- read.csv(file.path(base, "matrix.csv"))
  d <- read.csv(file.path(draft, "matrix.csv"))
  stopifnot(identical(d, m[m$cell %in% d$cell, , drop = FALSE] |> `rownames<-`(NULL)),
    nrow(d) == 6L, all(d$pairs == 12L), all(read.csv(file.path(draft, "thresholds.csv"))$bound == 1000))
  "PASS"
}, error = function(e) paste("FAIL", conditionMessage(e)))
cat("checker_parser_and_draft: ", extra, "\n", sep = "")
if (extra != "PASS") failures <- c(failures, "checker_parser_and_draft")
reads_order <- tryCatch({
  dir <- file.path(root, "reads_inventory_failure")
  rows <- read.csv("dev/audit/ws3_ws9/night/night2.csv", stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  keep <- c("reads", "reconstruction_peak", "reads_private", "walk_forward", "walk_forward_private")
  rows <- rows[rows$step %in% keep, ]
  peak <- match("reconstruction_peak", rows$step); walk <- match("walk_forward", rows$step)
  stopifnot(peak > walk)
  chain <- strsplit(rows$command[[1L]], " && ", fixed = TRUE)[[1L]]
  commands <- lapply(chain, night_tokens)
  scripts <- vapply(commands, function(tokens) basename(tokens[[2L]]), "")
  inventory <- which(scripts == "reads_inventory.R")
  stopifnot(length(inventory) == 1L, inventory > 1L, all(scripts[seq_len(inventory - 1L)] == "reads.R"),
    all(vapply(commands[seq_len(inventory - 1L)], function(tokens) tokens[[3L]] == "build", TRUE)),
    identical(unique(scripts[-seq_len(inventory)]), "reads.R"),
    !grepl("reads_inventory.R", rows$command[[peak]], fixed = TRUE))
  sheet <- file.path(root, "reads_fixture.csv")
  write.csv(rows, sheet, row.names = FALSE)
  result <- night_main(c("--dry-run", paste0("--plan=", sheet), paste0("--report=", dir),
    "--simulate=host_check:pass,reads:fail", "--now=2026-12-29T22:00:00"))
  steps <- read.csv(file.path(dir, "steps.csv"), stringsAsFactors = FALSE)
  stopifnot(identical(result, 0L), steps$verdict[[peak]] == "skipped",
    steps$reason[[peak]] == "campaign stopped: reads workload_fail", steps$verdict[[walk]] == "dry_run_pass")
  for (p in c("reads_inventory.R", "verified_open_window.R"))
    invisible(parse(file = file.path("dev/audit/ws3_ws9/night", p)))
  original <- read.csv("dev/audit/ws3_ws9/night/night1.csv", stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  for (cmd in original$command[original$step %in% c("b_aa", "b_compare")]) {
    tokens <- lapply(strsplit(cmd, " && ", fixed = TRUE)[[1L]], night_tokens)
    stopifnot(length(tokens) == 2L, all(vapply(tokens, function(x) x[[1L]] == night_rscript &&
      file.exists(x[[2L]]), TRUE)))
  }
  "PASS"
}, error = function(e) paste("FAIL", conditionMessage(e)))
cat("reads_inventory_failure_and_sheet_parse: ", reads_order, "\n", sep = "")
if (reads_order != "PASS") failures <- c(failures, "reads_inventory_failure_and_sheet_parse")
quit(save = "no", status = if (length(failures)) 1L else 0L)
