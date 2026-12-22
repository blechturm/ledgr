# WS89 installed arms. Run with debug off. Component costs, not release gates.
library(ledgr)
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
arm <- match.arg(commandArgs(TRUE)[1], c("base","candidate"))
s <- ledgr_snapshot_from_df(cut45_book(4L, 70L), snapshot_id = "fixture",price_basis = "split_adjusted")
bytes <- function(x) length(serialize(x, NULL, version = 3L))
# Warm batches, alternating traversal, CPU seconds per process, no worker clocks.
batch <- function(f, n) {
  start <- proc.time()
  for (i in seq_len(n)) f()
  sum((proc.time() - start)[1:2]) * 1e6 / n
}
for (shape in c("transition","schur")) {
  transition <- shape == "transition"
  ordinary <- cut52_reference(shape)
  root <- if (transition) cut52_transition else cut52_schur
  pair <- if (transition) list(move_book = move_book, limit_step = limit_step) else
    list(conditional = conditional, fit_blocks = fit_blocks)
  large <- c(pair, setNames(rep(list(function(x) digest::digest(x)),6), paste0("unused_fn",1:6)))
  make <- function(fn, h) {
    common <- list(s, fn, opening = ledgr_opening(100000),cost_model = ledgr_cost_zero())
    if (!transition) common$features <- list(ledgr_ind_returns(1L))
    if (length(h)) common$helpers <- h
    do.call(ledgr_experiment, common)
  }
  setup <- function(fn, h) {
    force(fn)
    force(h)
    ex <- make(fn, h)
    p <- ledgr_pulse_snapshot(ex, ts_utc = "2020-02-04T16:00:00Z")
    pars <- list(goal = 6, gamma = .25, lookback = 10L)
    check <- if (!length(h)) function() ledgr_strategy_preflight(fn) else function() ledgr_strategy_preflight(fn,h)
    stopifnot(check()$allowed)
    payload <- ledgr:::ledgr_sweep_exp_payload(ex)
    evidence <- if (arm == "candidate") nchar(ex$strategy_admission$json, "bytes") +
      nchar(ex$strategy_admission$source,"bytes") else NA_integer_
    list(ex = ex, sizes = c(fn = bytes(ex$strategy), transfer = bytes(payload), evidence = evidence),
         ops = list(check = check, make = function() make(fn, h),
                    call = function() ex$strategy(p, pars), transfer = function() bytes(payload)))
  }
  inputs <- list(reference = setup(ordinary,list()))
  if (arm == "candidate") {
    inputs$pair <- setup(root,pair)
    inputs$eight <- setup(root,large)
    a <- inputs$pair$ex$strategy_admission
    b <- inputs$eight$ex$strategy_admission
    stopifnot(identical(a$identity, b$identity),identical(a$json,b$json),
              identical(a$preflight,b$preflight),identical(inputs$pair$sizes,inputs$eight$sizes))
  }
  for (input in inputs) stopifnot(identical(input$ops$call(), inputs$reference$ops$call()))
  print(list(arm = arm, strategy = shape, bytes = sapply(inputs, `[[`, "sizes")))
  n <- c(check = 40L, make = 24L, call = if (transition) 20000L else 400L, transfer = 1200L)
  for (op in names(n)) {
    f <- lapply(inputs, function(i) i$ops[[op]])
    times <- sapply(1:7, function(i) {
      order <- if (i %% 2L) names(f) else rev(names(f))
      vapply(f[order], batch, numeric(1), n = n[[op]])[names(f)]
    })
    times <- matrix(times,nrow = length(f),dimnames = list(names(f),NULL))
    result <- apply(times,1,median)
    if (length(f)>1L) result <- c(result, delta = median(times["eight",] - times["pair",]))
    cat(op, paste(names(result), round(result,2), collapse = ", "), "us\n")
  }
}
ledgr_snapshot_close(s)
