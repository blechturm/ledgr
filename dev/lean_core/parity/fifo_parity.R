# The FIFO corpus on the switched package (Cut 28, LDG-3288 obligation O3;
# run by LDG-3292). The lean FIFO kernel is now the body of the package's lot
# functions (R/lot-accounting.R); the pin's outcomes are its recorded
# captures. One process per debug mode, on an installed switched build:
#
#   Rscript fifo_parity.R --lib=<installed switched library> --debug=0|1
#     --captures=<recorder lot captures> --tests=<test-suite capture dir>
#     --pin=<fifo_pin_capture.R output> --src=<R/lot-accounting.R of the build>
#     --terminal=<R/terminal-outcomes.R of the build> --out=<evidence dir>
#
# 1. Captured calls: every ledgr_lot_apply() call of the A0 workloads,
#    momentum and fill-heavy (recorder) and of the pinned test suite, through
#    the switched ledgr_lot_apply(). The whole result (book and the eight
#    applied fields) or the condition's class and message must be
#    identical() to the pin's captured outcome; inputs must be unchanged
#    (serialized bytes); edits to results must not reach inputs and edits to
#    inputs must not reach results; fill rows' leg fees from
#    ledgr_fill_leg_fees() on the result must equal those of the pin's
#    result (the package function's body is the pin's, compared with the
#    capture's deparsed pin body). Calls made while a test had mocked a
#    kernel helper are counted, not compared. The test-suite calls are also
#    counted by caller, so the opening-import, replay and terminal-
#    disposition traffic the suite drove is shown compared. The suite's
#    ledgr_lot_input refusals are replayed through the merged
#    ledgr_lot_input: an economic-rule refusal must match in both modes, a
#    shape-only one with debug on (debug-only, LR-18).
# 2. Generated kernel streams (fifo_streams.R), each step's recorded pin
#    arguments and outcome (fifo_pin_capture.R), replayed on the switched
#    operation wrappers, the block driver and the input boundary.
# 2b. The kernel's two non-fold production callers (deletion-readiness
#    addendum 1, rule 8): the opening-import cases
#    (ledgr_lot_book_from_opening) and the terminal-disposition streams
#    (ledgr_disposition_post with kernel fills between posts;
#    fifo_caller_streams.R), replayed the same way: every result, appended
#    event row set, state and refusal identical.
# 3. The registered mutations, on the switched source: one textual change to
#    --src each, evaluated into an environment whose parent is the
#    namespace (ledgr_disposition_post rebound to it); each must make a
#    stream step or a fill-heavy call differ. The two simple-path ones must
#    be reached with debug on (the simple path's debug comparator refuses);
#    the control raises an unrelated error and must not count as reached.
# 4. Static calls: the ledgr functions the kernel's functions call.

here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (!length(hit)) stop("--", name, "= is required", call. = FALSE)
  sub(paste0("^--", name, "="), "", hit[[1L]])
}
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
mode <- arg("debug")
stopifnot(mode %in% c("0", "1"))
Sys.setenv(LEDGR_INTERNAL_DEBUG = mode)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
debug <- get(".ledgr_debug", envir = ns)
stopifnot(identical(debug, mode == "1"))
tag <- paste0("_debug", mode)
cat(sprintf("candidate %s, observed .ledgr_debug = %s\n", origin, debug))
out <- arg("out")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
`%||%` <- function(a, b) if (is.null(a)) b else a
rec_env <- new.env()
for (f in c("capture.R", "replay.R")) sys.source(file.path(here, "..", "recorder", f), envir = rec_env)
source(file.path(here, "fifo_caller_streams.R"))
pin <- readRDS(arg("pin"))
if (!identical(pin$leg_fees_body, deparse(body(ns$ledgr_fill_leg_fees)))) stop("ledgr_fill_leg_fees differs from the pin's", call. = FALSE)
fields <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close",
            "realized_delta", "event_realized", "event_cost_basis")

outcome <- function(expr) {
  tryCatch(expr, error = function(e) list(class = class(e), message = conditionMessage(e)))
}
bytes <- function(x) serialize(x, NULL, version = 2L)
refused <- function(x) !is.null(x$class)
legs <- function(f, fee, res) f(fee, res$applied$close_qty, res$applied$open_qty)

# Edits every column of x at its first element (ordinary R edits).
poke <- function(x) {
  for (f in names(x)) if (length(x[[f]]) > 0L) x[[f]][[1L]] <- x[[f]][[1L]] + 1L
  x
}

# `env` holds the kernel under test: the namespace, or a mutated copy.
check_call <- function(env, book, input, expected) {
  before <- bytes(list(book, input))
  got <- outcome(env$ledgr_lot_apply(book, input))
  same <- identical(got, expected)
  kept <- identical(bytes(list(book, input)), before)
  owned <- leg_ok <- TRUE
  if (!refused(got)) {
    held <- bytes(got)
    book2 <- poke(book)
    input2 <- poke(input)
    got2 <- got
    got2$book <- poke(got2$book)
    got2$applied <- poke(got2$applied)
    owned <- identical(bytes(got), held) && identical(bytes(list(book, input)), before)
    if (all(input$operation == 1L) && !refused(expected)) {
      leg_ok <- identical(legs(env$ledgr_fill_leg_fees, input$fee, got), legs(ns$ledgr_fill_leg_fees, input$fee, expected))
    }
  }
  c(same = same, kept = kept, owned = owned, legs = leg_ok)
}

sources <- list()
first_failures <- list()
tally <- function(source, calls) {
  n <- length(calls)
  rows <- sum(vapply(calls, function(k) length(k$input$pos), integer(1)))
  mocked <- vapply(calls, function(k) length(k$mocked) > 0L, logical(1))
  refusals <- vapply(calls, function(k) refused(k$expected), logical(1))
  row <- data.frame(source = source, debug = as.integer(debug), calls = n, rows = rows, refusals = sum(refusals),
                    mocked_not_compared = sum(mocked), refusals_compared = sum(refusals[!mocked]))
  res <- vapply(calls[!mocked], function(k) check_call(ns, k$book, k$input, k$expected), logical(4))
  if (!length(res)) res <- matrix(TRUE, 4L, 0L, dimnames = list(c("same", "kept", "owned", "legs"), NULL))
  row$identical <- sum(res["same", ])
  row$refusals_identical <- sum(res["same", refusals[!mocked]])
  row$inputs_kept <- sum(res["kept", ])
  row$ownership <- sum(res["owned", ])
  row$leg_fees <- sum(res["legs", ])
  bad <- which(!apply(res, 2L, all))
  if (length(bad)) first_failures[[source]] <<- which(!mocked)[bad]
  sources[[source]] <<- row
  invisible(list(calls = calls, same = res["same", ], mocked = mocked))
}

recorder_calls <- function(workload) {
  cap <- rec_env$lc_read_capture(file.path(arg("captures"), paste0(workload, ".rds")))
  lapply(cap$records, function(r) {
    x <- rec_env$lc_thaw(r$input, cap$store)
    expected <- if (is.null(r$cond)) rec_env$lc_thaw(r$output, cap$store)$value else r$cond
    list(book = x[["arg:book"]], input = x[["arg:input"]], expected = expected, mocked = character())
  })
}
a0 <- c("dense_cost", "dense_risk_features", "dense_dividend_state", "avail_terminal_resume",
        "avail_acquisition", "avail_incomplete", "walk_forward", "failures")
tally("a0", do.call(c, lapply(a0, recorder_calls)))
tally("momentum_40x504", recorder_calls("momentum_40x504"))
fill_heavy <- recorder_calls("fill_heavy_500x1260")
tally("fill_heavy_500x1260", fill_heavy)
test_calls <- do.call(c, lapply(sort(list.files(arg("tests"), "^tests_[0-9]+[.]rds$", full.names = TRUE)), readRDS))
is_input <- vapply(test_calls, function(k) !is.null(k$input_args), logical(1))
input_refusals <- test_calls[is_input]
callers <- vapply(test_calls[!is_input], function(k) paste(k$caller %||% "<none>", collapse = " < "), "")
test_calls <- lapply(test_calls[!is_input], function(k) list(book = k$book, input = k$input, expected = k$value, mocked = k$mocked))
tt <- tally("tests", test_calls)
# the suite's kernel traffic by caller (the first caller outside the kernel)
by_caller <- do.call(rbind, lapply(split(seq_along(callers), callers), function(i) {
  compared <- i[!tt$mocked[i]]
  data.frame(caller = callers[[i[[1L]]]], debug = as.integer(debug), calls = length(i), compared = length(compared),
             identical = sum(tt$same[match(compared, which(!tt$mocked))]), stringsAsFactors = FALSE)
}))
by_caller <- by_caller[order(-by_caller$calls, by_caller$caller, method = "radix"), ]
utils::write.csv(by_caller, file.path(out, paste0("fifo_test_callers", tag, ".csv")), row.names = FALSE)
label <- function(k) paste(k$expected$class[[1L]], k$expected$message, sep = ": ")
test_refusals <- table(c(paste0("kernel ", vapply(Filter(function(k) refused(k$expected), test_calls), label, "")),
                         paste0("input ", vapply(input_refusals, function(k) label(list(expected = k$value)), ""))))
rm(test_calls, tt)
shape_bad <- function(operation, pos, side, qty, price, fee = 0, position_before = NA_real_,
                      realized_model_pnl = NA_real_) {
  m <- length(pos)
  shared <- list(fee, position_before, realized_model_pnl)
  !is.integer(operation) || length(operation) != 1L || !is.integer(pos) || !is.integer(side) ||
    length(side) != m || !is.double(qty) || length(qty) != m || !is.double(price) || length(price) != m ||
    !all(vapply(shared, is.double, logical(1))) || !all(lengths(shared) %in% unique(c(1L, m))) ||
    anyDuplicated(pos) > 0L
}
same_input <- vapply(input_refusals, function(k) identical(outcome(do.call(ns$ledgr_lot_input, k$input_args)), k$value), logical(1))
shape <- vapply(input_refusals, function(k) do.call(shape_bad, k$input_args), logical(1))
input_out <- data.frame(kind = c("economic rule", "shape only (debug-only, LR-18)"), debug = as.integer(debug),
                        calls = c(sum(!shape), sum(shape)), identical = c(sum(same_input[!shape]), sum(same_input[shape])))
utils::write.csv(input_out, file.path(out, paste0("fifo_input_refusals", tag, ".csv")), row.names = FALSE)
parity <- do.call(rbind, sources)
utils::write.csv(parity, file.path(out, paste0("fifo_parity", tag, ".csv")), row.names = FALSE)
utils::write.csv(data.frame(refusal = names(test_refusals), n = as.integer(test_refusals)),
                 file.path(out, paste0("fifo_test_refusals", tag, ".csv")), row.names = FALSE)

# 2. Kernel streams: the pin's recorded steps replayed.
run_stream <- function(stream, env) {
  book <- stream$book
  same <- rows <- refusals <- 0L
  messages <- character()
  for (s in stream$steps) {
    got <- if (identical(s$op, "input")) outcome(do.call(env$ledgr_lot_input, s$args)) else
      outcome(do.call(env[[paste0("ledgr_lot_", s$op)]], c(list(book), s$args)))
    ok <- identical(got, s$outcome)
    if (ok && identical(s$op, "fill") && !refused(got)) {
      ok <- identical(legs(env$ledgr_fill_leg_fees, rep_len(s$args$fee %||% 0, length(s$args$pos)), got), s$legs)
    }
    same <- same + ok
    rows <- rows + length(s$args$pos %||% s$args$input$pos)
    refusals <- refusals + refused(s$outcome)
    if (refused(got)) messages <- c(messages, got$message)
    if (!refused(got) && !identical(s$op, "input")) book <- got$book
  }
  list(same = same, rows = rows, refusals = refusals, messages = messages)
}
streams_out <- do.call(rbind, lapply(names(pin$streams), function(s) {
  r <- run_stream(pin$streams[[s]], ns)
  data.frame(stream = s, debug = as.integer(debug), steps = length(pin$streams[[s]]$steps), rows = r$rows,
             refusals = r$refusals, identical = r$same)
}))
utils::write.csv(streams_out, file.path(out, paste0("fifo_streams", tag, ".csv")), row.names = FALSE)

# 2b. The callers: opening import and terminal disposition.
run_opening <- function(env) vapply(pin$opening, function(k) identical(outcome(do.call(env$ledgr_lot_book_from_opening, k$args)), k$outcome),
                                    logical(1))
run_disposition <- function(stream, env) {
  state <- stream$state
  same <- 0L
  for (s in stream$steps) {
    r <- fifo_disposition_step(env, s$op, s$args, state, outcome)
    same <- same + identical(r$outcome, s$outcome)
    state <- r$state
  }
  same
}
opening_same <- run_opening(ns)
callers_out <- rbind(
  data.frame(caller = "ledgr_lot_book_from_opening", stream = names(pin$opening), debug = as.integer(debug), steps = 1L,
             posts = 0L, refusals = vapply(pin$opening, function(k) as.integer(refused(k$outcome)), 1L),
             identical = as.integer(opening_same), stringsAsFactors = FALSE),
  do.call(rbind, lapply(names(pin$disposition), function(s) {
    st <- pin$disposition[[s]]$steps
    data.frame(caller = "ledgr_disposition_post", stream = s, debug = as.integer(debug), steps = length(st),
               posts = sum(vapply(st, function(k) k$op == "post", logical(1))),
               refusals = sum(vapply(st, function(k) refused(k$outcome), logical(1))),
               identical = run_disposition(pin$disposition[[s]], ns), stringsAsFactors = FALSE)
  })))
utils::write.csv(callers_out, file.path(out, paste0("fifo_caller_streams", tag, ".csv")), row.names = FALSE)

# 3. Mutations of the switched kernel source.
lot_src <- readLines(arg("src"))
terminal_src <- readLines(arg("terminal"))
mutations <- list(
  ordered_total_by_sum = c("total <- total - old_basis[[k]] + new_basis[[k]]",
                           "total <- book$total_cost_basis + sum(new_basis[seq_len(k)] - old_basis[seq_len(k)])"),
  no_dust_snap = c("left[abs(left) <= tol] <- 0", "left <- left"),
  swapped_fee_split = c("list(close = close_fee, open = open_fee)", "list(close = open_fee, open = close_fee)"),
  kahan_step_on_openings = c("if (consuming[[k]]) {", "if (TRUE) {"),
  merged_repeated_openings = c("block <- ledgr_lot_blocks(pos, new_run)", "block <- cumsum(new_run)"),
  last_row_refusal = c("k <- first[[1L]]", "k <- first[[length(first)]]"),
  simple_admits_over = c("lot * side < 0 & abs(lot) == quantity", "lot * side < 0 & abs(lot) <= quantity"),
  simple_close_sign = c("((price[k] - p[slot[k]]) * -s) * take", "((price[k] - p[slot[k]]) * s) * take"),
  control_simple_unrelated_error = c("((price[k] - p[slot[k]]) * -s) * take", "stop(\"control: unrelated failure\")")
)
simple_signal <- "Lean simple lot path differs from the general kernel."
# the post's own source, so its kernel calls resolve in the mutated copy
post_src <- local({
  start <- grep("^ledgr_disposition_post <- function", terminal_src)
  stopifnot(length(start) == 1L)
  end <- start - 1L + which(terminal_src[start:length(terminal_src)] == "}")[[1L]]
  terminal_src[start:end]
})
mutation_env <- function(text) {
  env <- new.env(parent = ns)
  env$.ledgr_debug <- debug
  eval(parse(text = c(text, post_src), keep.source = FALSE), envir = env)
  env
}
# The unmutated copy must reproduce the package (the mechanism's control).
control_env <- mutation_env(lot_src)
control_ok <- all(vapply(pin$streams, function(s) run_stream(s, control_env)$same == length(s$steps), logical(1))) &&
  all(run_opening(control_env)) &&
  all(vapply(pin$disposition, function(s) run_disposition(s, control_env) == length(s$steps), logical(1)))
mutation_rows <- lapply(names(mutations), function(name) {
  mu <- mutations[[name]]
  hit <- grep(mu[[1L]], lot_src, fixed = TRUE)
  if (length(hit) != 1L) stop(sprintf("mutation %s: anchor found %d times", name, length(hit)), call. = FALSE)
  text <- lot_src
  text[hit] <- sub(mu[[1L]], mu[[2L]], text[hit], fixed = TRUE)
  env <- mutation_env(text)
  runs <- lapply(pin$streams, function(s) run_stream(s, env))
  differing <- Filter(function(s) runs[[s]]$same < length(pin$streams[[s]]$steps), names(runs))
  heavy <- sum(!vapply(fill_heavy, function(k) check_call(env, k$book, k$input, k$expected)[["same"]], logical(1)))
  callers_diff <- sum(!run_opening(env)) +
    sum(vapply(pin$disposition, function(s) run_disposition(s, env) < length(s$steps), logical(1)))
  r <- data.frame(mutation = name, debug = as.integer(debug), line = hit, streams_differing = length(differing),
                  fill_heavy_calls_differing = heavy, caller_streams_differing = callers_diff,
                  example_stream = c(differing, "")[[1L]],
                  simple_comparator_refusals = sum(unlist(lapply(runs, `[[`, "messages")) == simple_signal))
  r$fails_parity <- r$streams_differing > 0L || r$fill_heavy_calls_differing > 0L || r$caller_streams_differing > 0L
  r$reached <- if (startsWith(name, "simple_") || startsWith(name, "control_simple_")) {
    if (debug) r$simple_comparator_refusals > 0L else NA
  } else NA
  r
})
mutations_out <- do.call(rbind, mutation_rows)
mutations_out$unmutated_copy_identical <- control_ok
# The mutation source is the installed build's: every function --src (and
# the post) defines deparses as the namespace's binding does.
src_fns <- Filter(function(f) is.function(control_env[[f]]), ls(control_env, all.names = TRUE))
mutations_out$source_is_installed <- all(vapply(src_fns, function(f) identical(deparse(control_env[[f]]), deparse(get(f, envir = ns))),
                                                logical(1)))
utils::write.csv(mutations_out, file.path(out, paste0("fifo_mutations", tag, ".csv")), row.names = FALSE)

# 4. Static calls into the namespace from the kernel's functions.
kernel <- c("ledgr_lot_apply", "ledgr_lot_simple", "ledgr_lot_general", "ledgr_lot_opening", "ledgr_lot_fill",
            "ledgr_lot_disposition", "ledgr_lot_apply_blocks", "ledgr_lot_input", "ledgr_lot_tol", "ledgr_lot_head_sign",
            "ledgr_invalid_input", "ledgr_state_invariant", "ledgr_lot_first_failure", "ledgr_lot_fill_checked",
            "ledgr_fill_deltas_finite")
allowed <- c(kernel, "ledgr_lot_applied", "ledgr_lot_book_problem", "ledgr_lot_book_validate",
             "ledgr_accounting_event_error", "ledgr_lot_blocks")
called <- sort(unique(unlist(lapply(kernel, function(f) {
  g <- codetools::findGlobals(get(f, envir = ns), merge = FALSE)$functions
  g[startsWith(g, "ledgr_") & vapply(g, exists, logical(1), envir = ns, inherits = FALSE)]
}))))
calls_out <- data.frame(ledgr_function = called, allowed = called %in% allowed)
utils::write.csv(calls_out, file.path(out, paste0("fifo_calls", tag, ".csv")), row.names = FALSE)

print(parity, row.names = FALSE)
print(input_out, row.names = FALSE)
print(utils::head(by_caller, 15L), row.names = FALSE)
print(streams_out, row.names = FALSE)
print(callers_out, row.names = FALSE)
print(mutations_out, row.names = FALSE)
print(calls_out, row.names = FALSE)
if (length(first_failures)) {
  cat("first failing calls:\n")
  str(lapply(first_failures, utils::head, 5L))
}
