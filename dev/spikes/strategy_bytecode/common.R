# Child process. Every path is absolute. Work only on private scratch stores.
argv <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]),
                              winslash = "/"))
root <- normalizePath(file.path(here, "../../.."), winslash = "/")
source(file.path(here, "build.R"))
arm <- argv[1]
folder <- argv[2]
lib <- file.path(argv[3], arm, "lib")
library(ledgr, lib.loc = lib)
ns <- asNamespace("ledgr")
stopifnot(identical(normalizePath(getNamespaceInfo(ns, "path")), normalizePath(file.path(lib, "ledgr"))),
          identical(readLines(file.path(lib, "timing_arm.txt"))[1], pins[[arm]]),
          is.null(ledgr:::ledgr_parallel_ledgr_source_path()), !ledgr:::.ledgr_debug)
options(warn = 2)
w <- new.env()
sys.source(file.path(root, "dev/bench/timing/protocols/cut52-helpers-1/workloads.R"), w)
shapes <- c("script", "plain", "large", "signal", "transition")
bars <- w$cut45_book(4L, 70L)
snapshot <- function(path) ledgr_snapshot_from_df(bars, snapshot_id = "probe",
  price_basis = "split_adjusted", db_path = path)
author <- function() {
  path <- tempfile(fileext = ".R")
  writeLines(c("step <- function(ctx, params) {", "  q <- ctx$hold()",
               "  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))",
               "  q", "}"), path)
  source(path, local = globalenv())
  stopifnot(identical(environment(step), globalenv()))
}
# Use the registered large rule on the small book. The two averages vary.
setup <- function(s, shape, recovered = NULL) {
  input <- list(snapshot = s, opening = ledgr_opening(100000), cost_model = ledgr_cost_zero())
  if (shape == "large") {
    input$features <- ledgr_feature_map(
      fast = ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
      slow = ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L))
    input$asset_state <- list(above = FALSE, usable = FALSE)
  }
  if (!is.null(recovered)) {
    input$strategy <- recovered$strategy_function
    input$schedule <- recovered$strategy_schedule
    return(input)
  }
  input$strategy <- switch(shape, script = step, plain = w$cut52_plain,
    large = w$r_floor_transition, signal = ledgr_signal_strategy(w$cut52_signal),
    transition = if (arm == "base") w$cut52_reference("transition") else w$cut52_transition)
  if (shape == "transition" && arm != "base")
    input$helpers <- list(move_book = w$move_book, limit_step = w$limit_step)
  input
}
parameters <- function(shape) if (shape %in% c("large", "signal")) list() else list(goal = 6L)
bytecode <- function(f) {
  tryCatch({invisible(capture.output(compiler::disassemble(f))); TRUE}, error = function(e) FALSE)
}
user_fn <- function(f) {
  if (isTRUE(attr(f, "ledgr_signal_strategy_wrapper", exact = TRUE)))
    ledgr:::ledgr_signal_settings(f)$fn else f
}
# Product results compared in memory. The compact CSV uses work digests only.
work <- function(bt) {
  on.exit(close(bt))
  names <- c("equity", "fills", "returns", "trades", "availability", "diagnostics", "ledger")
  result <- setNames(lapply(names, function(k) ledgr_results(bt, k)), names)
  result$explain <- ledgr_run_explain(bt, "I001")
  for (k in c("diagnostics", "ledger", "explain")) {
    x <- result[[k]]
    stopifnot(all(x$run_id == bt$run_id))
    x$run_id <- NULL
    if (k == "ledger") {
      prefix <- paste0(bt$run_id, "_")
      stopifnot(all(startsWith(x$event_id, prefix)))
      x$event_id <- substring(x$event_id, nchar(prefix) + 1L)
    }
    result[[k]] <- x
  }
  result
}
sweep_work <- function(sw) {
  stopifnot(all(sw$status == "DONE"))
  list(sw$final_equity, sw$n_trades, sw$execution_seed)
}
