# Development fixtures only. Replay saved Git responses without writing Git objects.
g9 <- new.env()
sys.source("tools/check-terminal-evidence.R", g9)
source("dev/release_tooling/finalize.R")
source("dev/bench/v0_2_2_long_window_regression/terminal_build.R")
source(file.path(terminal_dir, "check_terminal_record.R"))
candidate <- terminal_git(".", "rev-parse", "HEAD")
evidence <- strrep("e", 40)
version <- read.dcf("DESCRIPTION", "Version")[[1]]
target <- terminal_transition_target(".", terminal_dir)
cat("LDG-3463 accepted", candidate, "\n")
tmp <- tempfile("development-")
dir.create(tmp)
json <- function(x, path) jsonlite::write_json(x, path, auto_unbox = TRUE, digits = NA, null = "null")
hash <- strrep("a", 64)
for (i in 1:2) {
  dir <- file.path(tmp, paste0("clone-", i))
  dir.create(dir)
  repo <- paste0("<home>/dev-", i)
  out <- paste0("<home>/out-", i)
  json(c(target, list(commit = candidate, package_version = version, loaded_version = version,
    checkout = repo, loaded_library = "ledgr.so", loaded_sha256 = hash)), file.path(dir, "terminal_release.json"))
  json(list(commit = candidate, version = version, repo = repo, compiler = "development",
    library = "ledgr.so", outputs = list("src/ledgr.so" = hash)), file.path(dir, "build.json"))
  script <- file.path(repo, terminal_dir)
  json(list(fixture = list(exit = 0, argv = c("Rscript", "--vanilla", file.path(script, "run_release.R"), "--release", "terminal", repo, out)),
    checker = list(exit = 0, argv = c("Rscript", "--vanilla", file.path(script, "check_terminal_record.R"), paste0(out, "/terminal_release.json"),
      paste0("--repo=", repo), "--self-test"))), file.path(dir, "commands.json"))
  writeLines("LEDGR_TERMINAL_RELEASE_OK", file.path(dir, "fixture.stdout"))
  writeLines("LWREG_TERMINAL_CHECK_OK", file.path(dir, "checker.stdout"))
  file.create(file.path(dir, c("terminal_diagnostic.json", "terminal_diff.csv", "build.log", "fixture.stderr", "checker.stderr")))
}
paths <- list.files(tmp, recursive = TRUE)
manifest <- data.frame(path = paths, sha256 = vapply(file.path(tmp, paths), terminal_sha, "", USE.NAMES = FALSE))
index <- file.path(tmp, "manifest.csv")
write.csv(manifest, index, row.names = FALSE)
paths <- c(paths, "manifest.csv")
diff <- sprintf(":000000 100644 %s %040d A\t%s%s", strrep("0", 40), seq_along(paths), g9$prefix, paths)
parent <- candidate
g9$git_output <- function(cmd, ...) switch(cmd,
  "cat-file" = if (..1 == "-t") "commit" else c("tree fixture", paste("parent", parent), ""),
  "ls-tree" = character(), "diff-tree" = diff, terminal_git(".", cmd, ...))
g9$extract_blob <- function(blob, path) as.integer(!file.copy(file.path(tmp, paths[as.integer(blob)]), path))
proof <- file.path(tmp, "terminal.json")
refusals <- character()
verify_transition <- g9$verify_pin_and_transition
g9$verify_pin_and_transition <- function(candidate, suite) {
  constructor <- suite$terminal_transition_target
  suite$terminal_transition_target <- function(repo, script) {
    withCallingHandlers(constructor(repo, script), error = function(e) {
      record <- file.path(script, dirname(suite$terminal_pin), "identity_transition.json")
      edits <- length(jsonlite::read_json(record)$edits)
      refusals <<- c(refusals, paste(edits, conditionMessage(e)))
    })
  }
  verify_transition(candidate, suite)
}
g9$main(c(candidate, evidence, proof))
stopifnot(length(refusals) == 4L, startsWith(sort(refusals), c("24 LDG-3463 requires exactly 25",
  "25 LDG-3463 base pin", "25 LDG-3463 old value mismatch", "26 LDG-3463 requires exactly 25")))
cat("G9 accepted README commands and complete clones, refused wrong base, missing/extra edit and altered old value\n")
real_git <- g9$git_output
g9$git_output <- function(cmd, ...) if (cmd %in% c("rev-parse", "hash-object")) evidence else real_git(cmd, ...)
stopifnot(inherits(try(g9$verify_pin_and_transition(candidate, globalenv()), silent = TRUE), "try-error"))
g9$git_output <- real_git
verify <- function() g9$verify_clone(dir, candidate, version, globalenv(), target)
commands <- file.path(dir, "commands.json")
saved <- readBin(commands, "raw", file.size(commands))
bad <- jsonlite::read_json(commands)
bad$fixture$argv <- bad$fixture$argv[-2]
json(bad, commands)
stopifnot(inherits(try(verify(), silent = TRUE), "try-error"))
writeBin(saved, commands)
for (name in c("terminal_diagnostic.json", "terminal_diff.csv")) {
  path <- file.path(dir, name)
  stopifnot(file.remove(path), inherits(try(verify(), silent = TRUE), "try-error"), file.create(path))
}
invisible(verify())
cat("G9 refused changed transition, omitted --vanilla and each missing output\n")
transport <- function(reason) {
  error <- tryCatch(g9$verify_transport(candidate, evidence, tempfile()), error = conditionMessage)
  stopifnot(is.character(error), grepl(reason, error, fixed = TRUE))
}
parent <- evidence
transport("sole parent")
parent <- candidate
saved <- diff
diff[1] <- sub(g9$prefix, "", diff[1], fixed = TRUE)
transport("outside the terminal directory")
diff <- saved
log <- file.path(tmp, "clone-1/build.log")
writeLines("changed", log)
transport("SHA-256 mismatch")
writeLines(character(), log)
write.csv(manifest[-1, ], index, row.names = FALSE)
transport("list each payload file exactly once")

expected <- "dev/release_tooling/expected-jobs.txt"
rows <- read.delim(expected, sep = "|", header = FALSE, comment.char = "#")
jobs <- Map(function(name, steps) {
  if (startsWith(name, "Certify / R-CMD-check ("))
    steps <- c(steps, "Verify G0 archive", "Record R session", "Upload job evidence")
  list(name = name, status = "completed", conclusion = "success", run_attempt = 1,
       steps = lapply(steps, function(s) list(name = s, conclusion = "success")))
}, rows[[1]], strsplit(rows[[2]], ";"), USE.NAMES = FALSE)
dir.create(file.path(tmp, dirname(expected)), recursive = TRUE)
stopifnot(file.copy(expected, file.path(tmp, expected)))
setwd(tmp)
needs <- c("plan", "cert-build", "lint-format", "R-CMD-check", "R-CMD-check-minimal", "cert-site", "cert-terminal")
Sys.setenv(CANDIDATE = candidate, GITHUB_RUN_ATTEMPT = 1,
           NEEDS = jsonlite::toJSON(setNames(rep(list(list(result = "success")), length(needs)), needs), auto_unbox = TRUE))
build <- "bundle/jobs/cert-job-1-cert-build-job/g0"
site <- "bundle/jobs/cert-job-1-site/site.sha256"
terminal <- "bundle/jobs/cert-job-1-cert-terminal-job/terminal.json"
for (d in c(build, dirname(site), dirname(terminal))) dir.create(d, recursive = TRUE)
writeLines(evidence, file.path(build, "evidence.sha"))
original <- jsonlite::read_json(proof)
test <- function(reason = NULL, legs = jobs, binding = original, archive = hash, tree = hash) {
  json(list(jobs = legs, total_count = length(legs)), "bundle/jobs.json")
  json(binding, terminal)
  writeLines(archive, file.path(build, "tarball.sha256"))
  writeLines(tree, site)
  output <- capture.output(error <- tryCatch({main(); NULL}, error = conditionMessage))
  if (is.null(reason)) stopifnot(is.null(error)) else
    stopifnot(identical(error, "Certification census refused."), reason %in% output)
}
test()
test("Certify / plan missing", jobs[-1])
for (status in c("failure", "cancelled", "skipped")) {
  bad <- jobs
  bad[[1]]$conclusion <- status
  test(paste("Certify / plan", status), bad)
}
bad <- jobs
bad[[1]]$steps[[1]]$conclusion <- "skipped"
test("Certify / plan / Decide tier missing or unsuccessful", bad)
bad[[1]]$steps <- list()
test("Certify / plan / Decide tier missing or unsuccessful", bad)
test("Missing or invalid archive hash", archive = "")
test("Missing or invalid site hash", tree = "")
test("Missing or invalid terminal binding", binding = within(original, pin_blob <- NULL))
test("Wrong terminal candidate or parent", binding = within(original, candidate <- evidence))
test("Wrong terminal evidence", binding = within(original, evidence <- candidate))
for (name in c("clone-1/terminal_diff.csv", "clone-2/terminal_diagnostic.json")) {
  bad <- original
  bad$transport$files[[name]] <- NULL
  test("Missing or invalid terminal binding", binding = bad)
}
saved <- Sys.getenv("NEEDS")
Sys.setenv(NEEDS = "{}")
test("Unexpected dependency set")
Sys.setenv(NEEDS = saved, GITHUB_RUN_ATTEMPT = 2)
retry <- jobs[startsWith(rows[[1]], "Certify / G7 ") | startsWith(rows[[1]], "Certify / G9 ")]
for (i in 1:2) retry[[i]]$run_attempt <- 2
test("Missing or invalid site hash", c(jobs, retry))
test("Missing or invalid terminal binding", c(jobs, retry))
for (path in c(site, terminal)) {
  dest <- sub("job-1", "job-2", path)
  dir.create(dirname(dest), recursive = TRUE)
  stopifnot(file.copy(path, dest))
}
test(legs = c(jobs, retry), tree = "", binding = list())
cat("CERTIFICATION_DEVELOPMENT_FIXTURES_OK\n")
