# --dry-run tests orchestration. --processes tests the guard with small child
# processes. Neither mode runs a night step or changes host settings.
args <- commandArgs(TRUE)
modes <- intersect(args, c("--dry-run", "--processes"))
if (length(modes) != 1L) stop("Self-test requires either --dry-run or --processes")
source("dev/audit/ws3_ws9/night/night.R")
root <- sub("^--report=", "", grep("^--report=", args, value = TRUE))
if (length(root) != 1L) root <- file.path("E:/ledgr-tmp/night-prep", paste0("selftest-", format(Sys.time(), "%Y%m%dT%H%M%S")))
root_slash <- gsub("\\", "/", root, fixed = TRUE)
if (grepl("(^|/)\\.\\.(/|$)", root_slash) ||
    !(startsWith(root_slash, "E:/ledgr-tmp/night-prep/") || startsWith(root_slash, "dev/audit/ws3_ws9/night/")))
  stop("Self-test report must be below an authorized output root")
dir.create(root, recursive = TRUE, showWarnings = FALSE)
if (file.exists(file.path(root, "fixture.csv"))) stop("Choose a fresh self-test directory")
if (modes == "--processes") {
  failures <- character()
  check <- function(name, expr) {
    result <- tryCatch({ force(expr); "PASS" },
      error = function(e) paste("FAIL", conditionMessage(e)))
    cat(name, ": ", result, "\n", sep = "")
    flush.console()
    if (result != "PASS") failures <<- c(failures, name)
  }
  write_script <- function(code) {
    path <- tempfile(tmpdir = root, fileext = ".R")
    writeLines(code, path)
    path
  }
  with_child <- function(code, check_child, args = character()) {
    child <- processx::process$new(night_rscript, c("--vanilla", write_script(code), args),
      env = c("current", TMPDIR = root, TMP = root, TEMP = root),
      stdout = tempfile(tmpdir = root, fileext = ".log"), stderr = "2>&1", cleanup_tree = TRUE)
    on.exit(if (child$is_alive()) { child$kill_tree(); child$wait() })
    check_child(child)
  }
  with_tree <- function(code, check_tree) {
    ready <- tempfile(tmpdir = root)
    script <- write_script(c(code, 'writeLines(as.character(Sys.getpid()), commandArgs(TRUE)[[1L]])',
      'Sys.sleep(12)'))
    with_child(c('args <- commandArgs(TRUE)',
      'quit(save = "no", status = system2(args[[1L]], c("--vanilla", shQuote(args[2:3]))))'),
      function(child) {
        for (i in seq_len(100L)) {
          if (isTRUE(file.size(ready) > 0) || !child$is_alive()) break
          Sys.sleep(0.05)
        }
        stopifnot(child$is_alive(), isTRUE(file.size(ready) > 0))
        check_tree(child, scan(ready, what = integer(), quiet = TRUE))
      }, c(night_rscript, script, ready))
  }
  pids <- function(handles) vapply(handles, ps::ps_pid, 0L)
  check("descendant_and_limit", with_tree(c('x <- numeric(8e7)',
    'x[seq.int(1L, length(x), by = 512L)] <- 1'), function(child, allocating_pid) {
      handles <- night_tree(child)
      stopifnot(allocating_pid %in% pids(handles), allocating_pid != child$get_pid(),
        night_rss(list(child$as_ps_handle())) < 0.25 * 2^30)
      watch <- night_watch(child, 0.25, 10, 0, 1)
      # A killed process ends shortly after the kill returns (0.26 s observed).
      for (i in seq_len(100L)) {
        if (!any(vapply(handles, ps::ps_is_running, TRUE))) break
        Sys.sleep(0.05)
      }
      stopifnot(watch$reason == "memory limit", watch$peak > 0.25,
        !child$is_alive(), !any(vapply(handles, ps::ps_is_running, TRUE)))
    }))
  check("same_tree_as_old_listing", with_tree(character(), function(child, descendant_pid) {
    root_handle <- child$as_ps_handle()
    old <- c(list(root_handle), ps::ps_children(root_handle, recursive = TRUE))
    stopifnot(descendant_pid %in% pids(old), setequal(pids(night_tree(child)), pids(old)))
  }))
  check("ended_process_dropped", {
    ended <- with_child('Sys.sleep(10)', function(other) {
      handle <- other$as_ps_handle()
      other$kill_tree()
      other$wait()
      stopifnot(!ps::ps_is_running(handle))
      handle
    })
    with_child('Sys.sleep(10)', function(child) {
      readings <- night_rss(list(ended, child$as_ps_handle()))
      stopifnot(length(readings) == 1L, !anyNA(readings))
    })
  })
  check("running_unreadable_process", {
    foreign <- NULL
    for (pid in ps::ps_pids()) {
      foreign <- tryCatch({
        handle <- ps::ps_handle(pid)
        readable <- tryCatch({ ps::ps_memory_info(handle); TRUE }, error = function(e) FALSE)
        if (!readable && isTRUE(ps::ps_is_running(handle))) handle
      }, error = function(e) NULL)
      if (!is.null(foreign)) break
    }
    # Where an unelevated user gets no handle to a process it cannot read, the
    # entry is an object whose memory and liveness both cannot be established.
    real <- !is.null(foreign)
    if (!real) foreign <- "not a process handle"
    cat("unreadable entry: ", if (real) "a real running process" else "not a process handle (no real one on this host)", "\n", sep = "")
    stopifnot(identical(night_rss(list(foreign)), NA_real_))
    with_child('Sys.sleep(10)', function(child) {
      watch <- night_watch(child, 0.25, 10, 0, 1,
        tree = function(ch) c(night_tree(ch), list(foreign)))
      stopifnot(watch$reason == "process memory unreadable", !child$is_alive(),
        !real || ps::ps_is_running(foreign))
    })
  })
  check("healthy_short_row", with_child(c('for (i in seq_len(20L)) {',
    '  stopifnot(system2("cmd.exe", c("/d", "/c", "exit", "0")) == 0L)',
    '  Sys.sleep(0.1)', '}'), function(child) {
      watch <- night_watch(child, 0.25, 10, 0, 1)
      stopifnot(watch$reason == "", identical(child$get_exit_status(), 0L))
    }))
  check("sampling_cost", with_child('Sys.sleep(10)', function(child) {
    elapsed <- replicate(5L, system.time(night_tree(child), gcFirst = FALSE)[["elapsed"]])
    stopifnot(child$is_alive())
    cat(sprintf("Median night_tree elapsed seconds (5 calls): %.3f\n", median(elapsed)))
  }))
  quit(save = "no", status = if (length(failures)) 1L else 0L)
}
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
  cutoff_at_boundary = list(spec = "", now = "2026-12-30T06:50:00", ran = 1L, skips = 2:7, reason = "07:00 cutoff"),
  daytime_without_until = list(spec = "", now = "2026-12-29T18:00:00", ran = integer(), skips = 1:7, reason = "07:00 cutoff"),
  until_past_seven = list(spec = "", now = "2026-12-30T06:55:00", until = "2026-12-30T12:00:00", ran = 1:7),
  until_daytime_launch = list(spec = "", now = "2026-12-29T18:00:00", until = "2026-12-30T12:00:00", ran = 1:7),
  # Row 5 starts at 11:40 and its maximum ends exactly at the deadline.
  until_maximum = list(spec = "", now = "2026-12-30T11:00:00", until = "2026-12-30T12:00:00",
    ran = 1:5, skips = 6:7, reason = "12:00 deadline: maximum of"),
  # A row that does not fit takes the rest of its campaign with it; others run.
  until_blocks_campaign = list(spec = "", now = "2026-12-30T11:00:00", until = "2026-12-30T12:00:00",
    long = 2L, ran = c(1, 5, 6, 7), skips = 2:4, reason = "maximum of verified_open_calibration does not fit")
)
failures <- character()
for (name in names(cases)) {
  case <- cases[[name]]
  dir <- file.path(root, name)
  result <- tryCatch({
    now <- if (is.null(case$now)) "2026-12-29T22:00:00" else case$now
    spec <- paste(c("host_check:pass", case$spec[nzchar(case$spec)]), collapse = ",")
    sheet <- file.path(root, "fixture.csv")
    if (length(case$long)) {
      long <- plan
      long$limit_min[case$long] <- 90
      sheet <- file.path(root, paste0(name, ".csv"))
      write.csv(long, sheet, row.names = FALSE)
    }
    status <- night_main(c("--dry-run", paste0("--plan=", sheet),
      paste0("--report=", dir), paste0("--simulate=", spec), paste0("--now=", now),
      if (length(case$until)) paste0("--until=", case$until)))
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
unknown <- c(unknown_option = "--dryrun", joined_option = "--dry-run,--now=2026-12-29T22:00:00")
for (name in names(unknown)) {
  dir <- file.path(root, name)
  stopifnot(!file.exists(dir))
  err <- tryCatch(night_main(c("--dry-run", paste0("--plan=", file.path(root, "fixture.csv")),
    paste0("--report=", dir), unknown[[name]])), error = identity)
  pass <- inherits(err, "error") && grepl(unknown[[name]], conditionMessage(err), fixed = TRUE) &&
    !file.exists(dir)
  cat(name, ": ", if (pass) "PASS" else "FAIL", "\n", sep = "")
  if (!pass) failures <- c(failures, name)
}
bad_until <- list(until_past = "2026-12-29T21:59:00", until_now = "2026-12-29T22:00:00",
  until_too_far = "2026-12-30T22:00:01", until_malformed = "12:00",
  until_zoned = "2026-12-30T11:00:00Z", until_impossible = "2026-12-30T11:59:60",
  until_twice = c("2026-12-30T11:00:00", "2026-12-30T12:00:00"))
for (name in names(bad_until)) {
  dir <- file.path(root, name)
  err <- tryCatch(night_main(c("--dry-run", paste0("--plan=", file.path(root, "fixture.csv")),
    paste0("--report=", dir), "--simulate=host_check:pass", "--now=2026-12-29T22:00:00",
    paste0("--until=", bad_until[[name]]))), error = identity)
  pass <- inherits(err, "error") && grepl("--until", conditionMessage(err), fixed = TRUE) && !file.exists(dir)
  cat(name, ": ", if (pass) "PASS" else "FAIL", "\n", sep = "")
  if (!pass) failures <- c(failures, name)
}
quit(save = "no", status = if (length(failures)) 1L else 0L)
