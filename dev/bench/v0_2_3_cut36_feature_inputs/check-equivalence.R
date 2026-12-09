# Cut 36 value equivalence (LDG-3332), outside the suite. Runs the same cases
# on two installed ledgr builds, each in a fresh process, and compares every
# returned value, type, attribute, name and order and every refusal's class
# and message. Exits 1 on any difference.
#   Rscript check-equivalence.R <repository root> <library A> <library B>
# The cases cover the two edited sites and their callers:
#   carry      ledgr_history_input_carry_calculation() and the evidence
#              ledgr_history_input_carry() manifests from it, on every
#              observed/expected/terminal mask up to length four, with and
#              without a carry limit, and on attributed, named, matrix,
#              all-missing, NA and misaligned inputs;
#   state      the state plane of ledgr_history_segments_materialize() on
#              empty fact families, after a serialization round trip, on
#              empty and partial observation ranges, and its refusal when a
#              requested observation is not covered;
#   callers    on every substrate of the feature-path corpus and two
#              knowledge cutoffs: the expected and terminal planes, the
#              history-read masks, the treated-field read of each field and
#              the feature inputs of each instrument.
# The fact reader's returned list is compared by its state plane only: the
# other two planes are what the cut removes, and no caller reads them.
a <- commandArgs(trailingOnly = TRUE)

worker <- function(root, lib, out) {
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
  .libPaths(c(lib, .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  stopifnot(identical(normalizePath(dirname(find.package("ledgr")), winslash = "/"), normalizePath(lib, winslash = "/")))
  ns <- asNamespace("ledgr")
  g <- function(name) get(name, envir = ns)
  seen <- function(expr) tryCatch(list(value = expr), error = function(e) list(class = class(e), message = conditionMessage(e)))
  res <- list()

  # ---- carry ---------------------------------------------------------------
  carry <- function(args) {
    list(calculation = seen(do.call(g("ledgr_history_input_carry_calculation"), args)),
         evidence = seen(do.call(g("ledgr_history_input_carry"),
                                 c(args, list(axis = .POSIXct(seq_along(args$value) * 86400, tz = "UTC"))))))
  }
  masks <- function(n) {
    if (n == 0L) return(list(logical()))
    lapply(0:(2^n - 1L), function(i) as.logical(intToBits(i)[seq_len(n)]))
  }
  k <- 0L
  for (n in 0:4) for (observed in masks(n)) for (expected in masks(n)) for (terminal in masks(n)) {
    for (limit in list(NULL, 0L, 2L)) {
      value <- seq_len(n) * 2
      value[!observed] <- NA_real_
      k <- k + 1L
      res$carry[[k]] <- carry(list(value = value, expected = expected, max_sessions = limit, terminal_barrier = terminal))
    }
  }
  res$carry_special <- lapply(list(
    list(value = c(a = 1, b = NA, c = Inf, d = NaN), expected = c(a = TRUE, b = TRUE, c = TRUE, d = TRUE), max_sessions = 3L),
    list(value = structure(c(1, NA, 3), foo = "value"), expected = structure(c(TRUE, TRUE, TRUE), foo = "flag"),
         terminal_barrier = structure(c(FALSE, FALSE, TRUE), foo = "term"), max_sessions = 2L),
    list(value = matrix(c(1, NA, NA, 4), 2L), expected = matrix(c(TRUE, FALSE, TRUE, TRUE), 2L), max_sessions = 2L),
    list(value = rep(NA_real_, 5L), expected = rep(TRUE, 5L), max_sessions = 5L),
    list(value = c(1, NA, NA, 5), expected = rep(TRUE, 4L), carry_allowed = FALSE, max_sessions = 2L),
    list(value = c(1L, NA, NA), expected = c(1, 1, 1), max_sessions = 1),
    list(value = c(1, NA), expected = c(TRUE, NA)),
    list(value = c(1, NA), expected = c(TRUE, TRUE), terminal_barrier = c(FALSE, NA)),
    list(value = c(1, NA), expected = TRUE),
    list(value = c(1, NA), expected = c(TRUE, TRUE), terminal_barrier = FALSE)), carry)

  # ---- state ---------------------------------------------------------------
  axis <- .POSIXct(1:4 * 86400, tz = "UTC")
  state <- function(...) {
    r <- seen(g("ledgr_history_segments_materialize")(...))
    if (!is.null(r$value)) r$value <- r$value["state"]
    r
  }
  for (builder in c("ledgr_history_lifetime_segments", "ledgr_history_terminal_segments")) {
    s <- g(builder)(list(lifetime = data.frame()), c("A", "B"), axis, 100000L)
    res$state[[builder]] <- list(
      whole = state(s, axis[[4L]], 1:4, 1:2), round_trip = state(unserialize(serialize(s, NULL)), axis[[4L]], 1:4, 1:2),
      early_cutoff = state(s, axis[[1L]], 1:4, 2L), no_observation = state(s, axis[[4L]], integer(), 1L),
      no_instrument = state(s, axis[[4L]], 1:4, integer()), partial = state(s, axis[[4L]], c(4L, 2L), 2:1),
      uncovered = state(s, axis[[4L]], 1:5, 1L), uncovered_zero = state(s, axis[[4L]], 0:2, 1L))
  }

  # ---- callers -------------------------------------------------------------
  corpus <- new.env(parent = globalenv())
  corpus$ns <- ns
  sys.source(file.path(root, "dev", "feature_parity", "corpus.R"), envir = corpus)
  subs <- corpus$fx_substrates()
  for (name in names(subs)) {
    s <- subs[[name]]
    n <- length(s$axis)
    for (at in unique(c(1L, max(1L, n %/% 2L), n))) {
      cutoff <- s$axis[[at]]
      one <- list(
        expected = seen(g("ledgr_history_substrate_expected_at")(s, cutoff)),
        terminal = seen(g("ledgr_history_substrate_terminal_planes")(s, cutoff)),
        terminal_tail = seen(g("ledgr_history_substrate_terminal_at")(s, cutoff, n, seq_along(s$instrument_ids))),
        masks = seen(g("ledgr_history_prepare_masks")(s, cutoff, seq_along(s$instrument_ids))),
        uncovered = seen(g("ledgr_history_substrate_expected_at")(s, cutoff, seq_len(n + 1L))),
        unknown_family = seen(g("ledgr_history_substrate_fact_plane")(s, "no_such_family", cutoff)))
      one$treated <- lapply(c("open", "high", "low", "close", "volume"), function(field) {
        seen(g("ledgr_history_substrate_treated_field")(s, field, cutoff))
      })
      one$inputs <- lapply(seq_along(s$instrument_ids), function(i) seen(g("ledgr_history_feature_inputs")(s, i, n, cutoff)))
      one$inputs_prefix <- lapply(seq_along(s$instrument_ids), function(i) seen(g("ledgr_history_feature_inputs")(s, i, at, cutoff)))
      res$callers[[paste(name, at)]] <- one
    }
  }
  saveRDS(res, out)
  cat("WORKER", basename(lib), "engine", substr(g("ledgr_feature_engine_version")(), 1L, 8L), "\n")
}

if (identical(a[[1L]], "--worker")) {
  worker(a[[2L]], a[[3L]], a[[4L]])
} else {
  stopifnot(length(a) == 3L)
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
  out <- c(tempfile(fileext = ".rds"), tempfile(fileext = ".rds"))
  for (k in 1:2) {
    code <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(script), "--worker", shQuote(a[[1L]]),
      shQuote(a[[k + 1L]]), shQuote(out[[k]])))
    if (code != 0L) stop("worker failed on ", a[[k + 1L]])
  }
  x <- readRDS(out[[1L]]); y <- readRDS(out[[2L]])
  # One case is one seen() result: a value or a refusal.
  is_case <- function(v) is.list(v) && (identical(names(v), "value") || identical(names(v), c("class", "message")))
  leaves <- function(v, path = "") {
    if (is_case(v) || !is.list(v)) return(stats::setNames(list(v), path))
    keys <- if (is.null(names(v))) as.character(seq_along(v)) else ifelse(nzchar(names(v)), names(v), as.character(seq_along(v)))
    unlist(lapply(seq_along(v), function(k) leaves(v[[k]], paste0(path, "/", keys[[k]]))), recursive = FALSE)
  }
  lx <- leaves(x); ly <- leaves(y)
  refusals <- sum(vapply(lx, function(v) identical(names(v), c("class", "message")), logical(1L)))
  missing <- sum(vapply(lx, function(v) "ledgr_history_segment_missing" %in% v$class, logical(1L)))
  differs <- if (identical(names(lx), names(ly))) names(lx)[!mapply(identical, lx, ly)] else "(different case sets)"
  cat(sprintf("cases %d, of which refusals %d (segment-missing %d); differing %d\n", length(lx), refusals, missing, length(differs)))
  if (length(differs) > 0L || !identical(x, y) || missing == 0L) {
    cat("CUT36_EQUIVALENCE_DIFFERS\n", paste(utils::head(differs, 40L), collapse = "\n "), "\n")
    quit(status = 1L)
  }
  cat("CUT36_EQUIVALENCE_OK\n")
}
