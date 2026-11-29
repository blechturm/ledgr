# The pin side of the FIFO corpus's live parts (Cut 28, LDG-3288 O3; run by
# LDG-3292): on the pin library alone, in its own process, builds the
# generated kernel streams (fifo_streams.R), the simple-path cases
# (fifo_simple_cases.R's table, fifo_simple_case_table()), and the opening-
# import and terminal-disposition caller streams (fifo_caller_streams.R),
# runs every step on the pin's own functions, and saves each step's resolved
# arguments and outcome. fifo_parity.R replays them on the switched package.
#
#   Rscript fifo_pin_capture.R --lib=<pin library> --out=<rds>
#
# The pin's package lot kernel (ledgr_lot_apply and its operations) is the
# oracle; the pin library carries LEDGR_SOURCE_COMMIT-free installs, so the
# origin path and the package version are recorded with the capture.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
if (exists("ledgr_fold_envelope_plain", envir = ns, inherits = FALSE)) stop("this is not the pin: it has the switched fold", call. = FALSE)
`%||%` <- function(a, b) if (is.null(a)) b else a
outcome <- function(expr) tryCatch(expr, error = function(e) list(class = class(e), message = conditionMessage(e)))
refused <- function(x) !is.null(x$class)
source(file.path(here, "fifo_streams.R"))
source(file.path(here, "fifo_simple_cases.R"))
source(file.path(here, "fifo_caller_streams.R"))
legs <- function(fee, res) ns$ledgr_fill_leg_fees(fee, res$applied$close_qty, res$applied$open_qty)

# 1. kernel streams: each step's resolved arguments, outcome and (fills) leg fees
streams <- lapply(fifo_streams(ns), function(stream) {
  book <- stream$book
  steps <- lapply(stream$steps, function(s) {
    args <- if (is.function(s$args)) s$args(book) else s$args
    out <- if (identical(s$op, "input")) outcome(do.call(ns$ledgr_lot_input, args)) else
      outcome(do.call(ns[[paste0("ledgr_lot_", s$op)]], c(list(book), args)))
    leg <- if (identical(s$op, "fill") && !refused(out)) legs(rep_len(args$fee %||% 0, length(args$pos)), out)
    if (!refused(out) && !identical(s$op, "input")) book <<- out$book
    list(op = s$op, args = args, outcome = out, legs = leg)
  })
  list(book = stream$book, steps = steps)
})

# 2. simple-path cases: the pin's ledgr_lot_fill on each case
simple <- lapply(fifo_simple_case_table(ns), function(k) {
  k$fee <- k$fee %||% 0
  k$outcome <- outcome(ns$ledgr_lot_fill(k$book, k$pos, k$side, k$qty, k$price, k$fee))
  k
})

# 3. opening import: one call per case
opening <- lapply(fifo_opening_cases(ns), function(a) list(args = a, outcome = outcome(do.call(ns$ledgr_lot_book_from_opening, a))))

# 4. terminal disposition: posts and fills on the carried state
disposition <- lapply(fifo_disposition_streams(ns), function(stream) {
  state <- stream$state
  seq <- 1L
  steps <- lapply(stream$steps, function(s) {
    args <- if (!is.null(s$make)) s$make(state, seq) else s$args
    args$state_value <- NULL
    r <- fifo_disposition_step(ns, s$op, args, state, outcome)
    if (identical(s$op, "post") && !refused(r$outcome)) seq <<- r$outcome$result$next_event_seq
    state <<- r$state
    list(op = s$op, args = args, outcome = r$outcome)
  })
  list(state = stream$state, steps = steps)
})

saveRDS(list(origin = origin, version = as.character(utils::packageVersion("ledgr")),
             leg_fees_body = deparse(body(ns$ledgr_fill_leg_fees)),
             streams = streams, simple = simple, opening = opening, disposition = disposition), arg("out"))
n_ref <- function(x) sum(vapply(x, function(s) refused(s$outcome), logical(1)))
cat(sprintf("pin %s (%s): %d kernel streams (%d steps), %d simple cases, %d opening cases (%d refused), %d disposition streams (%d steps, %d refused)\n",
            origin, utils::packageVersion("ledgr"), length(streams), sum(lengths(lapply(streams, `[[`, "steps"))), length(simple),
            length(opening), n_ref(opening), length(disposition), sum(lengths(lapply(disposition, `[[`, "steps"))),
            sum(vapply(disposition, function(d) n_ref(d$steps), 0))))
