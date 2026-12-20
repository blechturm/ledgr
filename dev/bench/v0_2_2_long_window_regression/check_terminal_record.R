terminal_payload <- function(record) {
  if (anyDuplicated(names(record))) stop("Duplicate terminal fields")
  record[c("snapshot", "native_identities", "outputs")]
}

check_provenance <- function(record, build) {
  dll <- basename(build$library)
  if (!identical(record$commit, build$commit) ||
      !identical(record$package_version, build$version) ||
      !identical(record$loaded_version, build$version) ||
      !identical(record$checkout, build$repo) ||
      !is.character(record$loaded_library) || length(record$loaded_library) != 1L ||
      !identical(basename(record$loaded_library), dll) ||
      !identical(record$loaded_sha256, build$outputs[[paste0("src/", dll)]])) {
    stop("Terminal record provenance differs from the verified build")
  }
}

check_terminal <- function(record, expected) {
  errors <- character()
  fail <- function(message) errors <<- c(errors, message)
  observed <- terminal_payload(record)
  if (!identical(observed, expected)) fail("Terminal record differs from its oracle")
  required_arms <- c("straight", "reopened", "interrupted", "resumed")
  if (!identical(names(record$native_identities), required_arms)) {
    fail("Terminal native identity arms are incomplete")
  } else {
    required <- c("kind", "run_id", "snapshot_id", "snapshot_hash",
                  "config_hash", "feature_set_hash")
    for (arm in required_arms) {
      value <- record$native_identities[[arm]]
      if (!all(required %in% names(value)) ||
          any(!nzchar(unlist(value[required], use.names = FALSE)))) {
        fail(paste("Terminal native identity is incomplete:", arm))
      }
      if (!identical(value$snapshot_id, record$snapshot$snapshot_id) ||
          !identical(value$snapshot_hash, record$snapshot$snapshot_hash)) {
        fail(paste("Terminal snapshot identity is inconsistent:", arm))
      }
    }
    if (!identical(record$native_identities$straight,
                   record$native_identities$reopened)) {
      fail("Straight and reopened native identities differ")
    }
    if (!identical(record$native_identities$interrupted,
                   record$native_identities$resumed)) {
      fail("Interrupted and resumed native identities differ")
    }
  }
  errors
}

# LDG-3363 is a single transition. Construct its comparison target from
# the prior Git pin and the reviewed edits, never from candidate results.
terminal_update_target <- function(repo, script) {
  previous <- "d2f5c5752a17d014ca90491812d13ab701467ca3"
  path <- file.path(terminal_dir, terminal_pin)
  if (!identical(terminal_git(repo, "rev-parse", paste0("HEAD:", path)), previous)) {
    stop("--accept requires the original LDG-3363 pin")
  }
  target <- jsonlite::read_json(file.path(repo, path))
  control <- "dev/bench/v0_2_2_release_closeout/evidence/release_gate_terminal_5fb8aad8/terminal_release.json"
  stopifnot(identical(terminal_git(repo, "hash-object", control),
                      "6155cb7e6347d17513cba202dfd1948b8755ad8e"),
            identical(terminal_payload(jsonlite::read_json(file.path(repo, control))), target))
  edits <- read.csv(file.path(script, "evidence/terminal_release/rebaseline.csv"),
                    colClasses = "character")
  stopifnot(nrow(edits) == 16L, !anyDuplicated(edits$path),
            all(edits$prior_blob == previous), all(edits$ticket == "LDG-3363"))
  for (i in seq_len(nrow(edits))) {
    keys <- strsplit(sub("^/", "", edits$path[i]), "/", fixed = TRUE)[[1L]]
    keys <- gsub("~1", "/", keys, fixed = TRUE)
    if (edits$old[i] == "<absent>") {
      stopifnot(identical(keys[1:2], c("outputs", "diagnostics")),
                !keys[3] %in% names(target$outputs$diagnostics))
      target[[keys]] <- as.integer(edits$new[i])
    } else {
      stopifnot(identical(target[[keys]], edits$old[i]))
      target[[keys]] <- edits$new[i]
    }
  }
  counts <- target$outputs$diagnostics
  target$outputs$diagnostics <- counts[order(names(counts))]
  target
}

replace_terminal_pin <- function(record, build, expected, path, failures) {
  if (length(failures)) stop(paste(failures, collapse = "\n"))
  check_provenance(record, build)
  errors <- check_terminal(record, expected)
  if (length(errors)) stop(paste(errors, collapse = "\n"))
  temp <- tempfile("candidate-", tmpdir = dirname(path))
  on.exit(unlink(temp))
  observed <- terminal_payload(record)
  # Keep the original one-line vectors so unchanged arrays stay out of the diff.
  formatted <- observed
  for (field in c("events", "equity", "terminal_outcomes", "warning")) {
    formatted$outputs[[field]] <- unlist(observed$outputs[[field]], use.names = FALSE)
  }
  jsonlite::write_json(formatted, temp, auto_unbox = TRUE, pretty = TRUE,
                       null = "null", digits = NA)
  saved <- jsonlite::read_json(temp)
  stopifnot(identical(saved, expected), identical(saved, observed))
  if (!file.rename(temp, path)) stop("Cannot replace terminal pin")
}

# Sourced by the child for the same provenance and identity checks before
# updating. Direct calls always require equality with the committed pin.
if (sys.nframe() == 0L) {
  args <- commandArgs(TRUE)
  self_test <- "--self-test" %in% args
  args <- args[args != "--self-test"]
  if (length(args) != 2L || !startsWith(args[[2L]], "--repo=")) {
    stop("Usage: check_terminal_record.R <terminal_release.json> --repo=<checkout> [--self-test]")
  }
  script <- dirname(normalizePath(sub("^--file=", "", grep(
    "^--file=", commandArgs(FALSE), value = TRUE
  )[[1L]]), winslash = "/"))
  source(file.path(script, "terminal_build.R"), local = TRUE)
  repo <- terminal_path(sub("^--repo=", "", args[[2L]]))
  path <- terminal_path(args[[1L]])
  build <- terminal_verify_build(repo, script, dirname(path))
  record <- jsonlite::read_json(path)
  check_provenance(record, build)
  expected <- jsonlite::read_json(file.path(script, terminal_pin))
  errors <- check_terminal(record, expected)
  if (length(errors)) stop(paste(errors, collapse = "\n"))
  if (self_test) {
    for (field in c("commit", "package_version", "loaded_version", "loaded_sha256",
                    "loaded_library", "checkout")) {
      bad <- record
      bad[[field]] <- "gutted"
      stopifnot(inherits(try(check_provenance(bad, build), silent = TRUE), "try-error"))
    }
    bad <- record
    bad$native_identities$straight$config_hash <- "gutted"
    stopifnot(any(grepl("differs", check_terminal(bad, expected))))
    bad <- record
    bad$outputs$events[[1L]] <- "gutted"
    stopifnot(any(grepl("differs", check_terminal(bad, expected))))
    bad <- record
    price <- bad$outputs$events[[404L]]
    stopifnot(startsWith(price, "DISPOSITION|T10|"), endsWith(price, "|0"))
    bad$outputs$events[[404L]] <- sub("0$", "1", price)
    stopifnot(any(grepl("differs", check_terminal(bad, expected))))
  }
  cat("LWREG_TERMINAL_CHECK_OK\n")
}
