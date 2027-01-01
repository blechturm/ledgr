# Run from the transition checkout with Rscript --vanilla witness.R <candidate>
# <definitive-output>. Use a writable TMPDIR outside both checkouts.
args <- commandArgs(TRUE)
fixture_dir <- "dev/bench/v0_2_2_long_window_regression"
audit_dir <- "dev/audit/ws134/transition"
transition_name <- "evidence/terminal_release/identity_transition.json"
audit_script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))

if (identical(args[[1L]], "--child")) {
  script <- args[[2L]]
  repo <- args[[3L]]
  record_path <- args[[4L]]
  out_dir <- args[[5L]]
  review_pending <- args[[6L]] == "review"
  accept <- args[[6L]] == "legacy"
  source(file.path(script, "terminal_build.R"))
  source(file.path(script, "check_terminal_record.R"))
  expected_path <- file.path(repo, terminal_dir, terminal_pin)
  verified <- terminal_verify_build(repo, file.path(repo, terminal_dir), dirname(record_path))
  saved <- jsonlite::read_json(record_path)
  check_provenance(saved, verified)
  child <- parse(file.path(script, "terminal_release.R"))
  assignment <- vapply(child, function(x) {
    if (is.call(x) && identical(x[[1L]], quote(`<-`)) && is.symbol(x[[2L]])) {
      as.character(x[[2L]])
    } else {
      ""
    }
  }, character(1L))
  for (expr in child[startsWith(assignment, "report_")]) eval(expr)
  report <- jsonlite::read_json(file.path(args[[7L]], "terminal_diagnostic.json"))
  report$completed <- FALSE
  report$stages$oracle_comparison <- "unreached"
  failures <- character()
  # Replay the child's real early --accept preflight and final comparison.
  legacy <- quote(if (accept) invisible(terminal_update_target(repo, script)))
  stopifnot(any(vapply(child, identical, logical(1L), legacy)))
  eval(legacy)
  last <- child[[length(child)]]
  stopifnot(identical(last[[1L]], quote(`if`)), identical(last[[2L]], quote(accept)))
  eval(last)
  quit(status = 0L)
}

stopifnot(length(args) == 2L)
root <- normalizePath(".", winslash = "/")
repo <- normalizePath(args[[1L]], winslash = "/")
definitive <- normalizePath(args[[2L]], winslash = "/")
saved <- file.path(definitive, "terminal_release.json")
script <- file.path(root, fixture_dir)
source(file.path(script, "terminal_build.R"))
original <- jsonlite::read_json(file.path(script, transition_name))
expected_blob <- original$pin$blob
pin_path <- file.path(terminal_dir, terminal_pin)
pin_blob <- function(where) terminal_git(where, "hash-object", pin_path)
stopifnot(identical(pin_blob(root), expected_blob), identical(pin_blob(repo), expected_blob))
cat(R.version.string, "| LC_ALL =", Sys.getenv("LC_ALL"), "\n")
cat("Pin blob before, both checkouts:", expected_blob, "\n")

scratch <- tempfile("transition-witness-")
copy_script <- file.path(scratch, fixture_dir)
copy_evidence <- file.path(scratch, audit_dir)
dir.create(file.path(copy_script, dirname(transition_name)), recursive = TRUE)
dir.create(copy_evidence, recursive = TRUE)
scripts <- c("terminal_release.R", "terminal_build.R", "check_terminal_record.R")
stopifnot(all(file.copy(file.path(script, scripts), copy_script)))
stopifnot(all(file.copy(file.path(root, audit_dir, names(original$evidence_sha256)), copy_evidence)))

run <- function(label, tooling = script, record = saved, mode = "review", status, message) {
  out <- tempfile("child-", tmpdir = scratch)
  dir.create(out)
  launch <- function(checker, args) {
    output <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(args)), stdout = TRUE, stderr = TRUE))
    exit <- attr(output, "status", exact = TRUE)
    if (is.null(exit)) exit <- 0L
    cat(label, "/", checker, "/ exit", exit, "\n", sep = " ")
    output <- gsub("(?i)[a-z]:[/\\\\]+users[/\\\\]+[^/\\\\]+[/\\\\]+", "<home>/", output, perl = TRUE)
    cat(output, sep = "\n")
    stopifnot(identical(exit, status), any(grepl(message, output, fixed = TRUE)),
              !any(grepl("LEDGR_TERMINAL_RELEASE_OK|LWREG_TERMINAL_CHECK_OK|LEDGR_TERMINAL_PIN_UPDATED",
                         output)))
  }
  launch("child", c(audit_script, "--child", tooling, repo, record, out, mode, definitive))
  if (mode != "legacy") {
    launch("standalone", c(file.path(tooling, "check_terminal_record.R"), record, paste0("--repo=", repo),
                            if (mode == "review") "--review-pending", "--self-test"))
  }
  if (status == 2L) {
    report <- jsonlite::read_json(file.path(out, "terminal_diagnostic.json"))
    stopifnot(report$completed, report$comparison$difference_count == 0L,
              report$comparison$payload_schema$identical, length(report$final_failures) == 0L)
  }
}

run("clean pending review", status = 2L, message = "LDG-3463 PENDING")
mutate <- function(label, edit, message) {
  jsonlite::write_json(edit, file.path(copy_script, transition_name), auto_unbox = TRUE, pretty = TRUE)
  run(label, tooling = copy_script, status = 1L, message = message)
}
bad <- original
bad$pin$blob <- paste(rep("0", 40L), collapse = "")
mutate("wrong base blob", bad, "base pin does not match")
bad <- original
bad$edits <- bad$edits[-1L]
mutate("missing entry", bad, "requires exactly 25")
bad <- original
bad$edits[[26L]] <- bad$edits[[1L]]
bad$edits[[26L]]$path <- "/native_identities/straight/run_id"
mutate("extra entry", bad, "requires exactly 25")
bad <- original
bad$edits[[2L]] <- bad$edits[[1L]]
mutate("duplicate entry", bad, "Duplicate LDG-3463 transition path")
bad <- original
bad$edits[[1L]]$old <- bad$edits[[1L]]$new
mutate("altered old value", bad, "old value mismatch")
bad <- original
bad$edits[[1L]]$new <- bad$edits[[1L]]$old
mutate("altered new value", bad, "transition entry differs from its evidence")
bad <- original
bad$edits[[1L]]$path <- "/outputs/events/404"
mutate("out-of-scope path", bad, "Out-of-scope LDG-3463 transition path")
bad <- original
bad$acceptance <- NULL
mutate("missing acceptance state", bad, "Invalid LDG-3463 acceptance record")

bad_record <- jsonlite::read_json(saved)
price <- bad_record$outputs$events[[404L]]
stopifnot(startsWith(price, "DISPOSITION|T10|"), endsWith(price, "|0"))
bad_record$outputs$events[[404L]] <- sub("0$", "1", price)
bad_record_path <- file.path(scratch, "terminal_release.json")
stopifnot(file.copy(file.path(definitive, "build.json"), scratch))
jsonlite::write_json(bad_record, bad_record_path, auto_unbox = TRUE, digits = NA, null = "null")
run("economic value changed", record = bad_record_path, status = 1L,
    message = "Terminal record differs from its oracle")
run("pending in normal mode", mode = "normal", status = 1L, message = "acceptance is pending")
run("legacy --accept", mode = "legacy", status = 1L, message = "--accept requires the original LDG-3363 pin")
stopifnot(identical(pin_blob(root), expected_blob), identical(pin_blob(repo), expected_blob))
cat("Pin blob after, both checkouts:", expected_blob, "\n")
