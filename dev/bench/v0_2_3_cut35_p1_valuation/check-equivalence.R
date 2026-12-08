# Cut 35 value equivalence (LDG-3331), outside the suite. Runs the same
# synthetic cases on two installed ledgr builds, each in a fresh process, and
# compares every returned value, type, attribute, name and order and every
# refusal's class and message. Exits 1 on any difference.
#   Rscript check-equivalence.R <repository root> <library A> <library B>
# The cases cover the five edited sites on inputs beyond those the fold
# passes: empty and odd operands, and pulse indices that are not positions.
a <- commandArgs(trailingOnly = TRUE)

worker <- function(root, lib, out) {
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
  .libPaths(c(lib, .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  stopifnot(identical(normalizePath(dirname(find.package("ledgr")), winslash = "/"), normalizePath(lib, winslash = "/")))
  ns <- asNamespace("ledgr")
  g <- function(name) get(name, envir = ns)
  helpers <- new.env()
  sys.source(file.path(root, "tests", "testthat", "helper-data.R"), envir = helpers)
  seen <- function(expr) tryCatch(list(value = expr), error = function(e) list(class = class(e), message = conditionMessage(e)))
  res <- list()
  px <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:4

  # (a) the valuation state's source times: axes of length zero, one and
  # several, after the subassignment advance() makes; and its refusals.
  close <- rbind(c(10, NA, 12, 13, 14), c(NA, NA, 5, NA, 6), c(7, 8, NA, NA, NA))
  vs <- function() g("ledgr_availability_valuation_state")(list(close = close), c("A", "B", "C"), px, 1L, "freeze")
  v <- vs()
  res$advance <- list(seen(v$advance(1L, character())), seen(v$advance(2L, "B", held = TRUE)),
    seen(v$advance(3L, c("C", "A", "B"), held = c(TRUE, FALSE, TRUE))), seen(v$advance(4L, c("A", "B", "C"), held = rep(TRUE, 3L))),
    seen(v$advance(5L, c("B", "C"))))
  res$advance_refusals <- list(seen(v$advance(2L, "A")), seen(vs()$advance(1L, c("A", "A"))), seen(vs()$advance(6L, "A")),
    seen(vs()$advance(0L, "A")), seen(vs()$advance(1L, "Z")))

  # (b) frozen entry and exit, empty operands and a carried opening.
  marks <- function(cids, held, frozen) {
    n <- length(cids)
    list(cids = cids, columns = list(held = held, frozen = frozen), full = stats::setNames(as.numeric(seq_len(n)), cids),
      valuation = list(mark = stats::setNames(10 * seq_len(n), cids), source = stats::setNames(rep("frozen_close", n), cids),
        age = stats::setNames(rep(7L, n), cids)))
  }
  both <- c(TRUE, TRUE)
  res$frozen <- list(
    entry = seen(g("ledgr_marks_frozen")(marks(c("A", "B"), both, c(TRUE, FALSE)), character())),
    exit = seen(g("ledgr_marks_frozen")(marks(c("A", "B"), both, c(FALSE, FALSE)), "A")),
    entry_and_exit = seen(g("ledgr_marks_frozen")(marks(c("A", "B", "C"), rep(TRUE, 3L), c(FALSE, TRUE, TRUE)), c("A", "B"))),
    unchanged = seen(g("ledgr_marks_frozen")(marks(c("A", "B"), both, c(TRUE, FALSE)), "A")),
    none = seen(g("ledgr_marks_frozen")(marks(c("A", "B"), both, c(FALSE, FALSE)), character())),
    empty_context = seen(g("ledgr_marks_frozen")(marks(character(), logical(), logical()), character())),
    carried_not_in_context = seen(g("ledgr_marks_frozen")(marks("A", TRUE, FALSE), as.character(c("B", "A")))),
    not_held = seen(g("ledgr_marks_frozen")(marks(c("A", "B"), c(FALSE, TRUE), c(TRUE, TRUE)), "A")))

  # (c) the decision view: held nonmembers, none, duplicate, NA and empty
  # held names, on a membership universe and on a fixed basket.
  membership <- helpers$availability_membership(list(c("z", "B"), "a"), days = c(1, 3), known_days = c(1, 4))
  snapshot <- helpers$availability_snapshot(list(z = rep(10, 4), B = rep(10, 4), a = rep(10, 4), Zheld = rep(10, 4),
    Yheld = rep(10, 4)), families = list(membership))
  config <- list(data = list(snapshot_id = snapshot$snapshot_id),
    universe = list(instrument_ids = c("z", "B", "a", "Zheld", "Yheld")),
    availability = list(active = TRUE, universe_rule = unclass(ledgr::ledgr_universe_members("U")), execution_timing_version = 2L))
  hash <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  provider <- g("ledgr_availability_provider")(g("get_connection")(snapshot), config, hash)
  fixed_config <- config
  fixed_config$availability$universe_rule <- NULL
  fixed <- g("ledgr_availability_provider")(g("get_connection")(snapshot), fixed_config, hash)
  ids <- c("z", "B", "a", "Zheld", "Yheld")
  positions <- list(
    one_nonmember = stats::setNames(c(0, 0, 0, 2, 0), ids),
    two_nonmembers_unsorted = stats::setNames(c(0, 0, 0, 2, 3), ids),
    none_held = stats::setNames(rep(0, 5L), ids),
    member_held = stats::setNames(c(1, 0, 0, 0, 0), ids),
    duplicate_name = stats::setNames(c(0, 0, 0, 2, 1), c("z", "B", "a", "Zheld", "Zheld")),
    na_name = stats::setNames(c(0, 0, 0, 2, 3), c("z", "B", "a", "Zheld", NA)),
    empty_name = stats::setNames(c(0, 0, 0, 2, 3), c("z", "B", "a", "Zheld", "")),
    unnamed = c(0, 0, 0, 2, 3),
    empty = stats::setNames(numeric(), character()))
  times <- as.POSIXct(c("2020-01-03 16:00:00", "2020-01-04 16:00:00"), tz = "UTC")
  res$decision_view <- lapply(positions, function(p) lapply(seq_along(times), function(k)
    list(members = seen(provider$decision_view(times[[k]], p)), fixed = seen(fixed$decision_view(times[[k]], p)))))
  ledgr::ledgr_snapshot_close(snapshot)

  # (d) and (e) the corporate-action plan: has_disposition() and the six
  # per-pulse row lists, walked pulse by pulse and at indices that are not
  # pulse positions.
  fact <- function(id, subtype, parent, entitlement, effective, knowledge) data.frame(fact_id = id,
    parent_instrument_id = parent, subtype = subtype, complete = TRUE, entitlement_time = entitlement,
    effective_time = effective, knowledge_time = knowledge, gross_cash_validated = TRUE, gross_cash_per_parent_unit = 1,
    stringsAsFactors = FALSE)
  none <- px[NA_integer_]
  rows_main <- rbind(
    fact("cash_first", "ordinary_cash_dividend", "A", px[[1L]], px[[4L]], px[[1L]]),
    fact("cash_last", "ordinary_cash_dividend", "A", px[[5L]], px[[5L]], px[[1L]]),
    fact("acquired", "cash_acquisition", "B", px[[2L]], px[[3L]], px[[1L]]),
    fact("spun", "spin_off", "A", px[[2L]], px[[2L]], px[[2L]]),
    fact("before_window", "ordinary_cash_dividend", "B", px[[1L]] - 86400, px[[2L]], px[[1L]] - 2 * 86400),
    fact("late_known", "ordinary_cash_dividend", "B", px[[2L]], px[[3L]], px[[4L]]))
  rows_clock <- rbind(
    fact("cash_first", "ordinary_cash_dividend", "A", px[[1L]], px[[4L]], px[[1L]]),
    fact("no_clock", "ordinary_cash_dividend", "A", none, none, px[[4L]]),
    fact("no_entitlement", "ordinary_cash_dividend", "B", none, px[[4L]], px[[1L]]))
  rows_entitlement <- rows_clock[c(1L, 3L), ]
  policy <- g("ledgr_corporate_action_policy_identity")(ledgr::ledgr_corporate_actions())
  plan <- function(rows, ...) g("ledgr_corporate_action_plan")(rows, policy, px, c("A", "B"), ...)
  flags <- function(p) if (is.null(p)) NULL else mget(c("bound", "quantity", "cash_posted", "disposition_posted", "quantity_checked",
    "late", "cash_eligible", "disposition_eligible", "quantity_eligible"), envir = p$state)
  step <- function(p, i, held = c(A = 2, B = 3)) {
    emitted <- list()
    handler <- list(append_event_rows = function(rows) emitted[[length(emitted) + 1L]] <<- rows)
    book <- g("ledgr_lot_book_from_opening")(names(held), positions = held,
      cost_basis = stats::setNames(rep(8, length(held)), names(held)))
    value <- list(cash = 100, positions = held, lot_state = book)
    valuation <- seen(vs()$advance(min(max(as.integer(i), 1L), 5L), c("A", "B"), held = c(TRUE, TRUE)))$value
    list(index = i, has_before = seen(p$has_disposition()), kinds_before = seen(p$event_kinds()),
      bind = seen(p$bind_boundary(i, held)), clocks = seen(p$check_clocks(i)),
      cash = seen(p$post_cash(i, "run", 1L, handler, value, marks = c(A = 10, B = 20))),
      quantity = seen(p$check_quantity_effects(i)),
      disposition = seen(p$post_disposition(i, "run", 1L, handler, value, valuation)),
      has_after = seen(p$has_disposition()), cashflow = seen(p$has_cashflow()), emitted = emitted, flags = flags(p))
  }
  walk <- function(p, indices = 1:5) if (is.null(p)) NULL else c(lapply(indices, function(i) step(p, i)),
    list(carry = lapply(1:5, function(k) seen(p$carry_out(k)))))
  res$walk <- list(
    main = walk(plan(rows_main)),
    inactive = walk(plan(rows_main, dispositions_active = FALSE)),
    not_held = { p <- plan(rows_main); lapply(1:5, function(i) step(p, i, held = c(A = 0, B = 0))) },
    start_3 = walk(plan(rows_main, start_idx = 3L), 3:5),
    start_5 = walk(plan(rows_main, start_idx = 5L), 5L),
    carried = walk(plan(rows_main, carried = data.frame(fact_id = c("before_window", "late_known"), quantity = c(4, 6),
      posting_ts_utc = c("2019-12-31T16:00:00Z", ""), stringsAsFactors = FALSE))),
    clocks_together = walk(plan(rows_clock)),
    entitlement_only = walk(plan(rows_entitlement)))
  # Indices that are not pulse positions, on plans whose slots are occupied.
  odd <- list(zero = 0L, past_end = 6L, far = 100000L, negative = -1L, na = NA_integer_, na_real = NA_real_,
    fraction_1 = 1.5, fraction_2 = 2.5, fraction_3 = 3.5, fraction_4 = 4.5, fraction_5 = 5.5, fraction_0 = 0.5,
    whole_double = 2, first = 1L, last = 5L)
  res$odd <- lapply(odd, function(i) list(
    main = { p <- plan(rows_main); for (k in 1:5) p$bind_boundary(k, c(A = 2, B = 3)); step(p, i) },
    unbound = step(plan(rows_main), i),
    clocks = step(plan(rows_clock), i),
    entitlement = step(plan(rows_entitlement), i)))
  res$engine <- g("ledgr_feature_engine_version")()
  saveRDS(res, out)
  cat("WORKER", basename(lib), "groups", length(res), "\n")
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
  leaves <- function(v, path = "") {
    if (is.list(v) && !is.data.frame(v) && length(v) > 0L && is.null(v$class) && !identical(names(v), "value")) {
      keys <- if (is.null(names(v))) as.character(seq_along(v)) else ifelse(nzchar(names(v)), names(v), as.character(seq_along(v)))
      unlist(lapply(seq_along(v), function(k) leaves(v[[k]], paste0(path, "/", keys[[k]]))), recursive = FALSE)
    } else stats::setNames(list(v), path)
  }
  lx <- leaves(x); ly <- leaves(y)
  refusals <- sum(vapply(lx, function(v) is.list(v) && !is.null(v$class), logical(1L)))
  differs <- if (identical(names(lx), names(ly))) names(lx)[!mapply(identical, lx, ly)] else "(different case sets)"
  cat(sprintf("cases %d, of which refusals %d; differing %d\n", length(lx), refusals, length(differs)))
  if (length(differs) > 0L || !identical(x, y)) {
    cat("CUT35_EQUIVALENCE_DIFFERS\n", paste(utils::head(differs, 40L), collapse = "\n "), "\n")
    quit(status = 1L)
  }
  cat("CUT35_EQUIVALENCE_OK\n")
}
