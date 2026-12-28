# Planted-fault checks for the WS115 round 1 corrections (close review F1-F4).
# Each strengthened test runs unmodified (GREEN expected) and under a planted
# fault (RED expected); the fault is a mocked builder or helper, the test
# file is not edited. Usage (debug on, from any directory):
#   Rscript plant_r1.R <worktree> <output.txt>
args <- commandArgs(TRUE)
wt <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
out_file <- args[[2]]
unlink(out_file)
invisible(Sys.setlocale("LC_ALL", "English_United States.utf8"))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
.libPaths(c("C:/Users/maxth/AppData/Local/R/win-library/4.6", .libPaths()))
pkgload::load_all(wt, export_all = TRUE, compile = FALSE, quiet = TRUE)
library(testthat)
source(file.path(wt, "tests/testthat/helper-data.R"))
source(file.path(wt, "tests/testthat/helper-native-run.R"))

topic <- function(name) parse(file.path(wt, "tests/testthat", name))
native <- topic("test-native-selection.R")
lifecycle <- topic("test-walk-forward-fold-lifecycle.R")
persistence <- topic("test-persistence-current-format.R")
find_expression <- function(file, predicate) {
  found <- vapply(as.list(file), predicate, logical(1))
  stopifnot(sum(found) == 1L)
  file[[which(found)]]
}
load_helper <- function(file, name) {
  eval(find_expression(file, function(x) is.call(x) &&
    identical(x[[1L]], as.name("<-")) && identical(x[[2L]], as.name(name))), envir = .GlobalEnv)
}
find_test <- function(file, prefix) {
  find_expression(file, function(x) is.call(x) &&
    identical(x[[1L]], as.name("test_that")) && startsWith(x[[2L]], prefix))
}
run <- function(expr, ...) {
  report <- testthat::StopReporter$new()
  errors <- character()
  invisible(capture.output(tryCatch(
    testthat::with_reporter(report, {
      if (length(list(...))) {
        testthat::with_mocked_bindings(eval(expr, envir = .GlobalEnv), ..., .package = "ledgr")
      } else eval(expr, envir = .GlobalEnv)
    }), error = function(e) errors <<- conditionMessage(e)), type = "message"))
  if (length(errors)) paste("RED:", gsub("\\s+", " ", substr(errors[[1L]], 1L, 120L))) else "GREEN"
}
builder <- ledgr:::ledgr_walk_forward_candidate_comparison
mutate <- function(f) function(...) f(builder(...))
report <- function(label, result) {
  line <- sprintf("%-62s %s", label, result)
  cat(line, "\n", sep = "")
  cat(line, "\n", sep = "", file = out_file, append = TRUE)
}

load_helper(native, "comparison_walk")
load_helper(lifecycle, "comparison_states_book")
load_helper(persistence, "session_list_walk")
assoc <- find_test(native, "the candidate comparison pairs")
states <- find_test(lifecycle, "the candidate comparison keeps")
timed <- find_test(lifecycle, "the candidate comparison print keeps intraday")
listing <- find_test(persistence, "the session list holds")

report("F3 association, unmodified", run(assoc))
report("F3 association, wrong held-out score (positive control)", run(assoc,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    x$test_score[which(x$selected)[1L]] <- -1234
    x
  })))
report("F3 association, one alternative replaced by another", run(assoc,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    alternative <- which(x$fold_seq == 1L & !x$selected)
    idx <- seq_len(nrow(x))
    idx[alternative[2L]] <- alternative[1L]
    x[idx, ]
  })))
report("F3 association, feature fingerprints cross-assigned", run(assoc,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    rows <- which(x$fold_seq == 1L)
    other <- rows[x$feature_params_hash[rows] != x$feature_params_hash[rows[1L]]][1L]
    swap <- c(rows[1L], other)
    x$feature_params_hash[swap] <- x$feature_params_hash[rev(swap)]
    x
  })))
report("F4 states, unmodified", run(states))
report("F4 states, identity columns swapped and payload added", run(states,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    idx <- seq_along(x)
    idx[c(1L, 3L)] <- idx[c(3L, 1L)]
    x <- x[idx]
    x$params <- rep(list(list(qty = 42)), nrow(x))
    x
  })))
report("F4 states, a test bound moved", run(states,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    x$test_start_utc <- x$test_start_utc + 3600
    x
  })))
report("F4 states, a training flag changed", run(states,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    x$train_frozen_at_end_value[x$candidate_label == "CCC"] <- 1
    x
  })))
report("F4 states, a test flag filled on alternatives", run(states,
  ledgr_walk_forward_candidate_comparison = mutate(function(x) {
    x$test_valuation_state[!x$selected] <- "current"
    x
  })))
report("F1 timed print, unmodified", run(timed))
report("F1 timed print, time of day dropped (round 0 behaviour)", run(timed,
  ledgr_walk_forward_iso = function(x) format(as.POSIXct(x, tz = "UTC"), "%Y-%m-%dT00:00:00Z", tz = "UTC")))
report("F2 session list, unmodified", run(listing))
original_list <- ledgr:::ledgr_walk_forward_list
report("F2 session list, all header fields masked (round 0 behaviour)", run(listing,
  ledgr_walk_forward_list = function(snapshot) {
    out <- original_list(snapshot)
    bad <- out$invalid_evidence
    out$status[bad] <- NA_character_
    out$opening_state_policy[bad] <- NA_character_
    out$selection_metric[bad] <- NA_character_
    out
  }))
