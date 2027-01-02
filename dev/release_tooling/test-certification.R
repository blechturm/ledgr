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
  json(list(fixture = list(exit = 0, argv = c("Rscript", "run_release.R", "--release", "terminal", repo, out)),
    checker = list(exit = 0, argv = c("Rscript", "check_terminal_record.R", paste0(out, "/terminal_release.json"),
      paste0("--repo=", repo), "--self-test"))), file.path(dir, "commands.json"))
  writeLines("LEDGR_TERMINAL_RELEASE_OK", file.path(dir, "fixture.stdout"))
  writeLines("LWREG_TERMINAL_CHECK_OK", file.path(dir, "checker.stdout"))
  file.create(file.path(dir, c("build.log", "fixture.stderr", "checker.stderr")))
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
g9$main(c(candidate, evidence, proof))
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
bad[[1]]$steps <- list()
test("Certify / plan / Decide tier missing or unsuccessful", bad)
test("Missing or invalid archive hash", archive = "")
test("Missing or invalid site hash", tree = "")
test("Missing or invalid terminal binding", binding = within(original, pin_blob <- NULL))
test("Wrong terminal candidate or parent", binding = within(original, candidate <- evidence))
test("Wrong terminal evidence", binding = within(original, evidence <- candidate))
cat("CERTIFICATION_DEVELOPMENT_FIXTURES_OK\n")
