# Hosted G9. Read evidence blobs from Git without checking them out.
prefix <- "dev/release_evidence/terminal/"

git_output <- function(...) {
  result <- system2("git", c(...), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(result, "status"))) stop("Git evidence check failed: ", toString(result))
  result
}

git_to_file <- function(args, path) {
  if (system2("git", args, stdout = path) != 0L) stop("Cannot read evidence from Git.")
}

verify_transport <- function(candidate, evidence, out) {
  stopifnot(grepl("^[0-9a-f]{40}$", candidate), grepl("^[0-9a-f]{40}$", evidence))
  if (!identical(git_output("rev-parse", "HEAD"), candidate)) stop("Wrong candidate checkout.")
  if (!identical(git_output("cat-file", "-t", evidence), "commit")) {
    stop("Evidence SHA must name a commit.")
  }
  commit <- git_output("cat-file", "-p", evidence)
  headers <- head(commit, match("", commit) - 1L)
  if (!identical(grep("^parent ", headers, value = TRUE), paste("parent", candidate))) {
    stop("Evidence commit's sole parent must be the candidate.")
  }
  if (length(git_output("ls-tree", "-r", "--name-only", candidate, "--", prefix))) {
    stop("Candidate already contains terminal evidence.")
  }

  diff <- tempfile()
  on.exit(unlink(diff), add = TRUE)
  git_to_file(c("diff-tree", "-r", "--raw", "--no-abbrev", "--no-renames",
                "--no-commit-id", "-z", candidate, evidence), diff)
  bytes <- readBin(diff, "raw", n = file.size(diff))
  ends <- which(bytes == as.raw(0))
  if (!length(ends) || length(ends) %% 2L != 0L || tail(ends, 1L) != length(bytes)) {
    stop("Expected an additions-only terminal evidence diff.")
  }
  starts <- c(1L, head(ends, -1L) + 1L)
  fields <- vapply(seq_along(ends), function(i) {
    rawToChar(bytes[seq.int(starts[i], ends[i] - 1L)])
  }, character(1L))
  metadata <- fields[seq.int(1L, length(fields), 2L)]
  paths <- fields[seq.int(2L, length(fields), 2L)]
  added_blob <- "^:000000 100(644|755) 0{40} ([0-9a-f]{40}) A$"
  if (!all(grepl(added_blob, metadata))) stop("Evidence must contain only regular file additions.")
  if (!all(startsWith(paths, prefix))) stop("Evidence addition outside the terminal directory.")
  paths <- substring(paths, nchar(prefix) + 1L)
  allowed <- "^clone-[12]/[A-Za-z0-9._/-]+$"
  if (!all(paths == "manifest.csv" | grepl(allowed, paths)) || anyDuplicated(paths)) {
    stop("Unexpected terminal evidence path.")
  }
  for (i in seq_along(paths)) {
    path <- file.path(out, paths[i])
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    git_to_file(c("cat-file", "blob", sub(added_blob, "\\2", metadata[i])), path)
  }

  path <- file.path(out, "manifest.csv")
  if (!file.exists(path)) stop("Missing terminal manifest.csv.")
  manifest <- read.csv(path, colClasses = "character", na.strings = NULL,
                       row.names = NULL, check.names = FALSE, fill = FALSE)
  files <- setdiff(paths, "manifest.csv")
  if (!identical(names(manifest), c("path", "sha256")) || anyNA(manifest) ||
      anyDuplicated(manifest$path) || !setequal(manifest$path, files) ||
      !all(grepl("^[0-9a-f]{64}$", manifest$sha256))) {
    stop("Terminal manifest must list each payload file exactly once with SHA-256.")
  }
  sha <- function(path) digest::digest(file = path, algo = "sha256")
  actual <- vapply(file.path(out, manifest$path), sha, character(1L), USE.NAMES = FALSE)
  if (!identical(actual, manifest$sha256)) {
    stop("Terminal manifest SHA-256 mismatch: ", toString(manifest$path[actual != manifest$sha256]))
  }
  list(parent = candidate, files = as.list(setNames(c(sha(path), actual), c("manifest.csv", manifest$path))))
}

verify_pin_and_transition <- function(candidate, suite) {
  stop("Pin and accepted transition record check waits for LDG-3463.")
}

construct_terminal_target <- function(suite, transition) {
  # The shared constructor and its four refusals must use the accepted record's path set.
  stop("Shared constructor waits for LDG-3463.")
}

verify_clone <- function(out, candidate, version, suite, target) {
  record <- jsonlite::read_json(file.path(out, "terminal_release.json"))
  build <- jsonlite::read_json(file.path(out, "build.json"))
  if (!identical(record$commit, candidate) || !identical(build$commit, candidate) ||
      !identical(record$package_version, version) || !identical(build$version, version)) {
    stop("Terminal clone candidate or package version differs.")
  }
  outputs <- unlist(build$outputs, use.names = TRUE)
  if (!length(outputs) || is.null(names(outputs)) || anyDuplicated(names(outputs)) ||
      !all(grepl("^[0-9a-f]{64}$", outputs)) ||
      !is.character(record$loaded_sha256) || length(record$loaded_sha256) != 1L ||
      !grepl("^[0-9a-f]{64}$", record$loaded_sha256) ||
      !is.character(build$compiler) || length(build$compiler) != 1L || !nzchar(build$compiler)) {
    stop("Terminal build outputs or compiler are missing.")
  }
  suite$check_provenance(record, build)
  errors <- suite$check_terminal(record, target)
  if (length(errors)) stop(paste(errors, collapse = "\n"))
  list(record = record, build = build)
}

verify_equal_clones <- function(clones, receipt, suite) {
  if (!identical(suite$terminal_payload(clones[[1L]]$record),
                  suite$terminal_payload(clones[[2L]]$record))) {
    stop("Terminal clone payloads differ.")
  }
  checkout <- vapply(clones, function(clone) clone$build$repo, character(1L))
  if (anyDuplicated(checkout) || anyDuplicated(receipt)) stop("Terminal clones reuse a checkout or output path.")
}

verify_commands <- function(out, checkout) {
  receipt <- jsonlite::read_json(file.path(out, "commands.json"), simplifyVector = TRUE)
  fixture <- receipt$fixture$argv
  checker <- receipt$checker$argv
  output <- fixture[6L]
  if (!is.character(fixture) || length(fixture) != 6L || !nzchar(output) ||
      !grepl("^<home>/", checkout) || !grepl("^<home>/", output) ||
      startsWith(paste0(output, "/"), paste0(checkout, "/")) ||
      !identical(fixture, c("Rscript", "run_release.R", "--release", "terminal", checkout, output)) ||
      !identical(checker, c("Rscript", "check_terminal_record.R", paste0(output, "/terminal_release.json"),
                            paste0("--repo=", checkout), "--self-test"))) {
    stop("Wrong terminal qualification commands.")
  }
  required <- c(fixture = "^LEDGR_TERMINAL_RELEASE_OK( |$)", checker = "^LWREG_TERMINAL_CHECK_OK$")
  for (command in names(required)) {
    streams <- file.path(out, paste0(command, c(".stdout", ".stderr")))
    lines <- unlist(lapply(streams, readLines, warn = FALSE), use.names = FALSE)
    if (!is.numeric(receipt[[command]]$exit) || length(receipt[[command]]$exit) != 1L ||
        is.na(receipt[[command]]$exit) || receipt[[command]]$exit != 0 ||
        !any(grepl(required[[command]], lines)) ||
        any(grepl("LEDGR_TERMINAL_PIN_UPDATED", lines, fixed = TRUE))) {
      stop("Terminal command exit or markers refused: ", command)
    }
  }
  if (!file.exists(file.path(out, "build.log"))) stop("Missing terminal build.log.")
  output
}

verify_record_refusals <- function(clone, suite, target) {
  record <- clone$record
  for (field in c("commit", "package_version", "loaded_version", "loaded_sha256",
                  "loaded_library", "checkout")) {
    bad <- record
    bad[[field]] <- "gutted"
    stopifnot(inherits(try(suite$check_provenance(bad, clone$build), silent = TRUE), "try-error"))
  }
  bad <- record
  bad$native_identities$straight$config_hash <- "gutted"
  stopifnot(any(grepl("differs", suite$check_terminal(bad, target))))
  bad <- record
  bad$outputs$events[[1L]] <- "gutted"
  stopifnot(any(grepl("differs", suite$check_terminal(bad, target))))
  bad <- record
  price <- bad$outputs$events[[404L]]
  stopifnot(startsWith(price, "DISPOSITION|T10|"), endsWith(price, "|0"))
  bad$outputs$events[[404L]] <- sub("0$", "1", price)
  stopifnot(any(grepl("differs", suite$check_terminal(bad, target))))
}

main <- function(args) {
  if (length(args) != 3L) stop("Usage: check-terminal-evidence.R <candidate> <evidence> <result.json>")
  candidate <- args[[1L]]
  evidence <- args[[2L]]
  out <- tempfile("terminal-evidence-")
  on.exit(unlink(out, recursive = TRUE), add = TRUE)
  transport <- verify_transport(candidate, evidence, out)
  cat("G9 transport verified for ", candidate, " / ", evidence, "\n", sep = "")
  suite <- new.env()
  source("dev/bench/v0_2_2_long_window_regression/terminal_build.R", local = suite)
  source(file.path(suite$terminal_dir, "check_terminal_record.R"), local = suite)
  transition <- verify_pin_and_transition(candidate, suite)
  target <- construct_terminal_target(suite, transition)
  version <- read.dcf("DESCRIPTION", "Version")[[1L]]
  paths <- file.path(out, c("clone-1", "clone-2"))
  clones <- lapply(paths, verify_clone, candidate, version, suite, target)
  receipts <- vapply(seq_along(paths), function(i) {
    verify_commands(paths[i], clones[[i]]$build$repo)
  }, character(1L))
  verify_equal_clones(clones, receipts, suite)
  invisible(lapply(clones, verify_record_refusals, suite, target))
  jsonlite::write_json(
    list(candidate = candidate, evidence = evidence, transport = transport, transition = transition,
         clones = lapply(clones, function(clone) clone$build[c("outputs", "compiler")]),
         checks = as.list(setNames(rep("success", 7L), as.character(seq_len(7L))))),
    args[[3L]], auto_unbox = TRUE, pretty = TRUE
  )
}

if (sys.nframe() == 0L) main(commandArgs(trailingOnly = TRUE))
