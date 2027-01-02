# Hosted G9 reads evidence blobs without checking out the evidence commit.
prefix <- "dev/release_evidence/terminal/"

git_output <- function(...) {
  out <- system2("git", c(...), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(out, "status"))) stop("Git evidence check failed: ", toString(out))
  out
}

extract_blob <- function(blob, path) system2("git", c("cat-file", "blob", blob), stdout = path)

verify_transport <- function(candidate, evidence, out) {
  stopifnot(all(grepl("^[0-9a-f]{40}$", c(candidate, evidence))))
  stopifnot(identical(git_output("rev-parse", "HEAD"), candidate))
  stopifnot(identical(git_output("cat-file", "-t", evidence), "commit"))
  commit <- git_output("cat-file", "commit", evidence)
  parents <- grep("^parent ", head(commit, match("", commit) - 1L), value = TRUE)
  if (!identical(parents, paste("parent", candidate))) {
    stop("Evidence commit's sole parent must be the candidate.")
  }
  if (length(git_output("ls-tree", "-r", "--name-only", candidate, "--", prefix))) {
    stop("Candidate already contains terminal evidence.")
  }
  diff <- git_output("diff-tree", "-r", "--raw", "--no-abbrev", "--no-renames",
                     "--no-commit-id", candidate, evidence)
  addition <- "^:000000 100(644|755) 0{40} ([0-9a-f]{40}) A\t"
  if (!length(diff) || !all(grepl(addition, diff))) stop("Expected only regular file additions.")
  paths <- sub(addition, "", diff)
  if (!all(startsWith(paths, prefix))) stop("Evidence addition outside the terminal directory.")
  paths <- substring(paths, nchar(prefix) + 1L)
  allowed <- "^clone-[12]/[A-Za-z0-9._/-]+$"
  if (!all(paths == "manifest.csv" | grepl(allowed, paths)) || anyDuplicated(paths)) {
    stop("Unexpected terminal evidence path.")
  }
  blobs <- sub(paste0(addition, ".*$"), "\\2", diff)
  for (i in seq_along(paths)) {
    path <- file.path(out, paths[i])
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    if (extract_blob(blobs[i], path) != 0L) stop("Cannot extract evidence blob.")
  }
  manifest <- read.csv(file.path(out, "manifest.csv"), colClasses = "character", na.strings = NULL,
                       row.names = NULL, check.names = FALSE, fill = FALSE)
  if (!identical(names(manifest), c("path", "sha256")) || anyNA(manifest) ||
      anyDuplicated(manifest$path) || !setequal(manifest$path, setdiff(paths, "manifest.csv")) ||
      !all(grepl("^[0-9a-f]{64}$", manifest$sha256))) {
    stop("Terminal manifest must list each payload file exactly once with SHA-256.")
  }
  files <- c("manifest.csv", manifest$path)
  actual <- vapply(file.path(out, files), digest::digest, character(1L),
                   algo = "sha256", file = TRUE, USE.NAMES = FALSE)
  if (!identical(actual[-1L], manifest$sha256)) stop("Terminal manifest SHA-256 mismatch.")
  list(parent = candidate, files = as.list(setNames(actual, files)))
}

verify_pin_and_transition <- function(candidate, suite) {
  pin <- file.path(suite$terminal_dir, suite$terminal_pin)
  record <- file.path(dirname(pin), "identity_transition.json")
  blob <- function(path) git_output("rev-parse", paste0(candidate, ":", path))
  accepted <- "214850a70021dc397fa1d4a136fc6d2fa79191f5"
  stopifnot(identical(blob(record), accepted), identical(git_output("hash-object", record), accepted))
  target <- suite$terminal_transition_target(".", suite$terminal_dir)

  # The constructor resolves its comparison evidence relative to the script directory.
  tmp <- tempfile("transition-")
  on.exit(unlink(tmp, recursive = TRUE))
  script <- file.path(tmp, suite$terminal_dir)
  copy <- file.path(tmp, record)
  dir.create(dirname(copy), recursive = TRUE)
  audit <- "dev/audit/ws134/transition"
  dir.create(file.path(tmp, audit), recursive = TRUE)
  original <- jsonlite::read_json(record)
  stopifnot(all(file.copy(file.path(audit, names(original$evidence_sha256)), file.path(tmp, audit))))
  refuses <- function(bad, reason) {
    jsonlite::write_json(bad, copy, auto_unbox = TRUE)
    error <- tryCatch(suite$terminal_transition_target(".", script), error = conditionMessage)
    stopifnot(is.character(error), startsWith(error, paste("LDG-3463", reason)))
  }
  refuses(within(original, pin$blob <- strrep("0", 40)), "base pin")
  refuses(within(original, edits <- edits[-1]), "requires exactly 25")
  refuses(within(original, edits <- c(edits, edits[1])), "requires exactly 25")
  refuses(within(original, edits[[1]]$old <- "changed"), "old value mismatch")
  list(target = target,
       pin_blob = blob(pin), transition_blob = blob(record))
}

verify_clone <- function(out, candidate, version, suite, target) {
  read <- function(name) jsonlite::read_json(file.path(out, name))
  record <- read("terminal_release.json")
  build <- read("build.json")
  stopifnot(identical(record$commit, candidate), identical(build$commit, candidate),
            identical(record$package_version, version), identical(build$version, version),
            is.character(build$compiler), length(build$compiler) == 1L, nzchar(build$compiler))
  outputs <- unlist(build$outputs)
  stopifnot(length(outputs) > 0L, !is.null(names(outputs)), !anyDuplicated(names(outputs)),
            all(grepl("^[0-9a-f]{64}$", outputs)))
  suite$check_provenance(record, build)
  errors <- suite$check_terminal(record, target)
  if (length(errors)) stop(paste(errors, collapse = "\n"))
  commands <- read("commands.json")
  argv <- function(command) unlist(commands[[command]]$argv, use.names = FALSE)
  output <- tail(argv("fixture"), 1L)
  checkout <- build$repo
  script <- function(name) file.path(checkout, suite$terminal_dir, name)
  stopifnot(all(file.exists(file.path(out, c("build.log", "terminal_diagnostic.json", "terminal_diff.csv")))), grepl("^<home>/", checkout),
            grepl("^<home>/", output), !startsWith(paste0(output, "/"), paste0(checkout, "/")),
            identical(argv("fixture"), c("Rscript", "--vanilla", script("run_release.R"), "--release", "terminal", checkout, output)),
            identical(argv("checker"), c("Rscript", "--vanilla", script("check_terminal_record.R"), paste0(output, "/terminal_release.json"),
                                         paste0("--repo=", checkout), "--self-test")))
  markers <- c(fixture = "^LEDGR_TERMINAL_RELEASE_OK( |$)", checker = "^LWREG_TERMINAL_CHECK_OK$")
  for (command in names(markers)) {
    streams <- file.path(out, paste0(command, c(".stdout", ".stderr")))
    lines <- unlist(lapply(streams, readLines, warn = FALSE), use.names = FALSE)
    stopifnot(identical(as.numeric(commands[[command]]$exit), 0), is.numeric(commands[[command]]$exit),
              any(grepl(markers[[command]], lines)),
              !any(grepl("LEDGR_TERMINAL_PIN_UPDATED", lines, fixed = TRUE)))
  }
  for (field in c("commit", "package_version", "loaded_version", "loaded_sha256", "loaded_library", "checkout")) {
    bad <- record
    bad[[field]] <- "gutted"
    stopifnot(inherits(try(suite$check_provenance(bad, build), silent = TRUE), "try-error"))
  }
  refuses <- function(bad) stopifnot(any(grepl("differs", suite$check_terminal(bad, target))))
  bad <- record
  bad$native_identities$straight$config_hash <- "gutted"
  refuses(bad)
  bad <- record
  bad$outputs$events[[1L]] <- "gutted"
  refuses(bad)
  bad <- record
  price <- bad$outputs$events[[404L]]
  stopifnot(startsWith(price, "DISPOSITION|T10|"), endsWith(price, "|0"))
  bad$outputs$events[[404L]] <- sub("0$", "1", price)
  refuses(bad)
  list(payload = suite$terminal_payload(record), checkout = checkout, output = output,
       build = build[c("outputs", "compiler")])
}
main <- function(args) {
  stopifnot(length(args) == 3L)
  candidate <- args[[1L]]
  evidence <- args[[2L]]
  out <- tempfile("terminal-evidence-")
  on.exit(unlink(out, recursive = TRUE))
  transport <- verify_transport(candidate, evidence, out)
  cat("G9 transport verified for ", candidate, " / ", evidence, "\n", sep = "")
  suite <- new.env()
  source("dev/bench/v0_2_2_long_window_regression/terminal_build.R", local = suite)
  source(file.path(suite$terminal_dir, "check_terminal_record.R"), local = suite)
  transition <- verify_pin_and_transition(candidate, suite)
  clones <- lapply(file.path(out, c("clone-1", "clone-2")), verify_clone, candidate,
                   read.dcf("DESCRIPTION", "Version")[[1L]], suite, transition$target)
  for (field in c("checkout", "output")) stopifnot(!identical(clones[[1L]][[field]], clones[[2L]][[field]]))
  stopifnot(identical(clones[[1L]]$payload, clones[[2L]]$payload))
  jsonlite::write_json(list(candidate = candidate, evidence = evidence, transport = transport,
    pin_blob = transition$pin_blob, transition_blob = transition$transition_blob,
    clones = lapply(clones, "[[", "build"), checks = rep("success", 7L)),
    args[[3L]], auto_unbox = TRUE, pretty = TRUE)
}

if (sys.nframe() == 0L) main(commandArgs(trailingOnly = TRUE))
