# Cut 45, LDG-3355: the bare sizing verbs on a fixed grid of hand-built
# contexts, recorded in full, so two builds can be compared.
#
#   Rscript bare_verbs.R <library> <out rds>
#
# Each case records either the returned target (values, names, class and
# every attribute: origin, sizing, sizing_evidence, sizing_skipped) and the
# notes environment's contents, or the condition's class vector and
# message. Contexts are plain lists with the fields the verbs read, with
# private .notes and .quantity_digits slots where a case needs them. The
# grid covers both verbs, positive, mixed and all-zero weights, omitted and
# supplied capital bases, keeps and index leavers, exits, additions,
# unavailable prices, missing marks, quantity steps and the refusals, on a
# 5-ID axis, a 40-ID axis (the fmatch gate from 32 IDs) and a 5-ID axis with
# a names attribute (the fallback matching path).
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
.libPaths(c(args[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))

make_ctx <- function(n, attr_universe = FALSE, digits = NULL) {
  ids <- sprintf("I%02d", seq_len(n))
  close <- stats::setNames(50 + 7 * seq_len(n) + 0.25, ids)
  position <- stats::setNames(rep(0, n), ids)
  position[1:3] <- c(10, 4, 3)
  mark <- close
  ctx <- list(
    universe = if (attr_universe) stats::setNames(ids, ids) else ids,
    equity = 10000,
    close = close,
    member = stats::setNames(c(rep(TRUE, n - 1L), FALSE), ids),
    buyable = stats::setNames(c(rep(TRUE, n - 1L), FALSE), ids),
    position = position,
    holding_value = position * mark,
    .notes = new.env(parent = emptyenv())
  )
  if (!is.null(digits)) ctx$.quantity_digits <- stats::setNames(digits, ids)
  ctx
}

record <- function(expr, ctx) {
  out <- tryCatch(expr, error = function(e) e)
  if (inherits(out, "error")) {
    return(list(error = TRUE, class = class(out), message = conditionMessage(out)))
  }
  notes <- ctx$.notes
  list(error = FALSE, value = unclass(as.numeric(out)), names = names(out), class = class(out),
    attributes = attributes(out)[setdiff(names(attributes(out)), c("names", "class"))],
    notes = if (is.environment(notes)) as.list(notes, sorted = TRUE) else NULL)
}

cases <- list()
add <- function(label, ctx, f) {
  cases[[label]] <<- record(f(ctx), ctx)
}

for (shape in c("n5", "n40", "n5attr")) {
  n <- if (identical(shape, "n40")) 40L else 5L
  attr_u <- identical(shape, "n5attr")
  mk <- function(digits = NULL) make_ctx(n, attr_u, digits)
  last <- sprintf("I%02d", n)
  p <- function(x) paste(shape, x)

  add(p("rebalance positive, base omitted, nothing preserved"), mk(), function(ctx) {
    ctx$position[] <- 0; ctx$holding_value[] <- 0
    ledgr_target_rebalance(ctx, weights = c(I01 = 0.4, I02 = 0.3, I04 = 0.2))
  })
  add(p("rebalance keep and sell leavers, remaining"), mk(), function(ctx) {
    ctx$position[[last]] <- 2; ctx$holding_value[[last]] <- 2 * ctx$close[[last]]
    ledgr_target_rebalance(ctx, weights = c(I02 = 0.5, I04 = 0.25), keep = "I01",
      index_leavers = "sell", capital_base = "remaining_equity")
  })
  add(p("rebalance keep leavers, total"), mk(), function(ctx) {
    ctx$position[[last]] <- 2; ctx$holding_value[[last]] <- 2 * ctx$close[[last]]
    ledgr_target_rebalance(ctx, weights = c(I02 = 0.5), keep = "I01",
      index_leavers = "keep", capital_base = "total_equity")
  })
  add(p("rebalance logical keep"), mk(), function(ctx) {
    keep <- stats::setNames(rep(FALSE, n), sprintf("I%02d", seq_len(n))); keep[["I03"]] <- TRUE
    ledgr_target_rebalance(ctx, weights = c(I02 = 0.5), keep = keep, capital_base = "remaining_equity")
  })
  add(p("rebalance refuses an omitted base when bases differ"), mk(), function(ctx) {
    ledgr_target_rebalance(ctx, weights = c(I02 = 0.5), keep = "I01")
  })
  add(p("rebalance refuses undecided leavers"), mk(), function(ctx) {
    ctx$position[[last]] <- 2; ctx$holding_value[[last]] <- 2 * ctx$close[[last]]
    ledgr_target_rebalance(ctx, weights = c(I02 = 0.5), capital_base = "total_equity")
  })
  add(p("rebalance refuses weighted and kept"), mk(), function(ctx) {
    ledgr_target_rebalance(ctx, weights = c(I01 = 0.5), keep = "I01", capital_base = "total_equity")
  })
  add(p("adjust mixed with exit, base omitted"), mk(), function(ctx) {
    exit <- stats::setNames(rep(FALSE, n), sprintf("I%02d", seq_len(n))); exit[["I03"]] <- TRUE
    ledgr_target_adjust(ctx, weights = c(I01 = 0, I02 = 0.3, I04 = 0.2), exit = exit)
  })
  add(p("adjust all zero with exit, remaining supplied"), mk(), function(ctx) {
    exit <- stats::setNames(rep(FALSE, n), sprintf("I%02d", seq_len(n))); exit[["I03"]] <- TRUE
    ledgr_target_adjust(ctx, weights = c(I01 = 0, I02 = 0), exit = exit, capital_base = "remaining_equity")
  })
  add(p("adjust weights and additions, remaining"), mk(), function(ctx) {
    ledgr_target_adjust(ctx, weights = c(I02 = 0.4), add_value = c(I04 = 900, I01 = 300),
      capital_base = "remaining_equity", invest_fraction = 0.9)
  })
  add(p("adjust zero remaining base with addition (M1)"), mk(), function(ctx) {
    ctx$equity <- 1500
    ledgr_target_adjust(ctx, weights = c(I02 = 1), add_value = c(I04 = 900),
      capital_base = "remaining_equity")
  })
  add(p("adjust zero fraction"), mk(), function(ctx) {
    ledgr_target_adjust(ctx, weights = c(I02 = 1), invest_fraction = 0)
  })
  add(p("adjust unpriced held member skipped, scaled"), mk(), function(ctx) {
    ctx$close[["I02"]] <- NA_real_
    ledgr_target_adjust(ctx, weights = c(I02 = 0.5, I04 = 0.5), capital_base = "total_equity")
  })
  add(p("adjust unpriced addition skipped"), mk(), function(ctx) {
    ctx$close[["I04"]] <- NA_real_
    ledgr_target_adjust(ctx, add_value = c(I04 = 500, I03 = 100))
  })
  add(p("adjust refuses a skipped held member without a mark"), mk(), function(ctx) {
    ctx$close[["I02"]] <- NA_real_; ctx$holding_value[["I02"]] <- NA_real_
    ledgr_target_adjust(ctx, weights = c(I02 = 0.5, I04 = 0.5), capital_base = "total_equity")
  })
  add(p("adjust refuses a preserved holding without a mark"), mk(), function(ctx) {
    ctx$holding_value[["I03"]] <- NA_real_
    ledgr_target_adjust(ctx, weights = c(I04 = 0.5))
  })
  add(p("adjust refuses weights over one"), mk(), function(ctx) {
    ledgr_target_adjust(ctx, weights = c(I02 = 0.7, I04 = 0.7))
  })
  add(p("adjust refuses an ineligible ID"), mk(), function(ctx) {
    ledgr_target_adjust(ctx, weights = stats::setNames(0, last))
  })
  add(p("adjust refuses weighted and added"), mk(), function(ctx) {
    ledgr_target_adjust(ctx, weights = c(I02 = 0.2), add_value = c(I02 = 10))
  })
  add(p("adjust refuses sized and exited"), mk(), function(ctx) {
    exit <- stats::setNames(rep(FALSE, n), sprintf("I%02d", seq_len(n))); exit[["I02"]] <- TRUE
    ledgr_target_adjust(ctx, weights = c(I02 = 0.2), exit = exit)
  })
  add(p("adjust refuses a bad capital base"), mk(), function(ctx) {
    ledgr_target_adjust(ctx, weights = c(I02 = 0.2), capital_base = "cash")
  })
  add(p("adjust refuses keep"), mk(), function(ctx) {
    ledgr:::ledgr_target_size(ctx, "adjust", weights = c(I02 = 0.2), keep = "I01")
  })
  digits <- rep(0L, n); digits[c(2L, 4L)] <- c(3L, 7L)
  add(p("adjust fractional and whole mixed"), mk(digits), function(ctx) {
    ledgr_target_adjust(ctx, weights = c(I01 = 0.2, I02 = 0.3, I04 = 0.1), add_value = c(I03 = 333.3),
      capital_base = "remaining_equity")
  })
  add(p("rebalance fractional"), mk(digits), function(ctx) {
    ledgr_target_rebalance(ctx, weights = c(I02 = 0.5, I04 = 0.3), keep = "I01",
      capital_base = "total_equity", index_leavers = "sell")
  })
  add(p("adjust refuses a step out of range"), mk(digits), function(ctx) {
    ctx$close[["I04"]] <- 1e-300
    ledgr_target_adjust(ctx, weights = c(I04 = 0.5))
  })
}

saveRDS(cases, args[[2L]])
cat("cases", length(cases), "errors", sum(vapply(cases, function(x) x$error, NA)), "\n")
