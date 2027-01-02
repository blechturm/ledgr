# Reconcile native job results. A retry inherits jobs that GitHub did not rerun.
read_jobs <- function(path, attempt) {
  result <- jsonlite::read_json(path)
  jobs <- setNames(result$jobs, vapply(result$jobs, "[[", character(1L), "name"))
  attempts <- vapply(jobs, function(job) job$run_attempt %or% if (attempt == 1L) 1L else NA_integer_, integer(1L))
  stopifnot(length(jobs) == result$total_count, all(attempts %in% seq_len(attempt)),
            !anyDuplicated(paste(attempts, names(jobs))))
  split(jobs, attempts)
}

census <- function(jobs, needs, expected) {
  final <- "Certify / G10 final"
  errors <- paste0("Unexpected job: ", setdiff(names(jobs), c(names(expected), final)), recycle0 = TRUE)
  dependencies <- c("plan", "cert-build", "lint-format", "R-CMD-check", "R-CMD-check-minimal", "cert-site", "cert-terminal")
  if (!setequal(names(needs), dependencies)) errors <- c(errors, "Unexpected dependency set")
  for (name in names(needs)) {
    if (!identical(needs[[name]]$result, "success")) errors <- c(errors, paste(name, needs[[name]]$result))
  }
  for (name in names(expected)) {
    job <- jobs[[name]]
    if (!identical(job$status, "completed") || !identical(job$conclusion, "success")) {
      errors <- c(errors, paste(name, job$conclusion %or% job$status %or% "missing"))
      next
    }
    for (step in expected[[name]]) {
      matches <- Filter(function(result) identical(result$name, step), job$steps)
      if (length(matches) != 1L || !identical(matches[[1L]]$conclusion, "success")) {
        errors <- c(errors, paste(name, "/", step, "missing or unsuccessful"))
      }
    }
  }
  errors
}

`%or%` <- function(a, b) if (is.null(a)) b else a

main <- function() {
  sha <- Sys.getenv("CANDIDATE")
  attempt <- as.integer(Sys.getenv("GITHUB_RUN_ATTEMPT"))
  stopifnot(attempt %in% c(1L, 2L))
  cat("Candidate", sha, "run", Sys.getenv("GITHUB_RUN_ID"), "attempt", attempt, "\n\n")
  history <- read_jobs("bundle/jobs.json", attempt)
  for (i in names(history)) {
    cat("### Attempt", i, "\n\n")
    for (job in history[[i]]) {
      cat(sprintf("- [%s](%s) | %s\n", job$name, job$html_url, job$conclusion %or% job$status))
    }
    cat("\n")
  }
  expected <- read.delim("dev/release_tooling/expected-jobs.txt", sep = "|", header = FALSE,
                         comment.char = "#", quote = "", colClasses = "character")
  required <- setNames(strsplit(expected[[2L]], ";", fixed = TRUE), expected[[1L]])
  common <- c("Verify G0 archive", "Record R session", "Upload job evidence")
  regular <- startsWith(names(required), "Certify / R-CMD-check (")
  required[regular] <- lapply(required[regular], c, common)
  latest <- do.call(c, unname(rev(history)))
  latest <- latest[!duplicated(names(latest))]
  errors <- census(latest, jsonlite::fromJSON(Sys.getenv("NEEDS"), simplifyVector = FALSE), required)

  build <- "bundle/jobs/cert-job-1-cert-build-job/g0/"
  if ((latest[["Certify / G0 build"]]$run_attempt %or% 1L) != 1L) errors <- c(errors, "Repeated G0 build")
  artifact <- function(job, suffix) sprintf("bundle/jobs/cert-job-%d-%s",
    latest[[paste0("Certify / ", job)]]$run_attempt %or% 1L, suffix)
  site <- artifact("G7 site / Build site", "site/site.sha256")
  terminal <- artifact("G9 terminal evidence", "cert-terminal-job/terminal.json")
  hash <- function(path) if (file.exists(path)) readLines(path, warn = FALSE) else ""
  evidence <- hash(paste0(build, "evidence.sha"))
  archive <- hash(paste0(build, "tarball.sha256"))
  site_hash <- hash(site)
  proof <- if (file.exists(terminal)) jsonlite::read_json(terminal) else list()
  cat(sprintf("Evidence %s\n\nArchive %s\n\nSite SHA-256 %s\n\n", evidence, archive, site_hash))
  valid <- function(value, width) is.character(value) && length(value) == 1L &&
    nchar(value) == width && grepl("^[0-9a-f]+$", value)
  if (!valid(substr(archive, 1L, 64L), 64L)) errors <- c(errors, "Missing or invalid archive hash")
  if (!valid(site_hash, 64L)) errors <- c(errors, "Missing or invalid site hash")
  if (!valid(sha, 40L) || !identical(proof$candidate, sha) || !identical(proof$transport$parent, sha))
    errors <- c(errors, "Wrong terminal candidate or parent")
  if (!valid(evidence, 40L) || !identical(proof$evidence, evidence)) errors <- c(errors, "Wrong terminal evidence")
  hashes <- function(x) length(x) > 0L && all(nzchar(names(x))) && !is.null(names(x)) &&
    !anyDuplicated(names(x)) && all(vapply(x, valid, logical(1L), 64L))
  files <- proof$transport$files
  required_files <- c("terminal_diagnostic.json", "terminal_diff.csv", "terminal_release.json", "build.json", "build.log", "commands.json",
                      "fixture.stdout", "fixture.stderr", "checker.stdout", "checker.stderr")
  if (!hashes(files) || !"manifest.csv" %in% names(files) ||
      !all(file.path(rep(c("clone-1", "clone-2"), each = length(required_files)), required_files) %in% names(files)) ||
      !valid(proof$pin_blob, 40L) || !valid(proof$transition_blob, 40L) ||
      !identical(unlist(proof$checks), rep("success", 7L)) || length(proof$clones) != 2L ||
      !all(vapply(proof$clones, function(clone) hashes(clone$outputs) &&
        is.character(clone$compiler) && length(clone$compiler) == 1L && nzchar(clone$compiler), logical(1L)))) {
    errors <- c(errors, "Missing or invalid terminal binding")
  }
  writeLines(errors, "bundle/refusals.txt")
  writeLines(errors)
  if (length(errors)) stop("Certification census refused.", call. = FALSE)
}
if (sys.nframe() == 0L) main()
