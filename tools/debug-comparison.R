# Debug comparison: runs the same deterministic workload on the installed
# ledgr in two fresh R processes, one with LEDGR_INTERNAL_DEBUG=0 and one with
# LEDGR_INTERNAL_DEBUG=1 (set before ledgr loads), checks that each process
# runs in the mode it was given, and compares their outputs: fills, ledger,
# equity and final positions of each run, and the class chain and message of
# each production refusal. Any difference exits with status 1.
#
# The debug mode adds internal checks only; it must never change a result or a
# production refusal (contracts.md#contract-execution-fold-core; pulse-plumbing
# synthesis R1). Plain-test-suite synthesis Section 4.
#
#   Rscript tools/debug-comparison.R [--lib=<library holding the installed ledgr>]
#
# The workloads are the scenario inputs of tests/testthat/helper-workloads.R,
# each building its own input in a temporary directory. A topic that adds a
# run against a pin fixture adds its scenario there and its call here.

worker <- function(out, lib, root) {
  if (nzchar(lib)) .libPaths(c(lib, .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  observed <- isTRUE(get(".ledgr_debug", envir = asNamespace("ledgr")))
  # The workloads are the tests' own scenario inputs, written once.
  env <- new.env()
  for (f in c("helper-data.R", "helper-workloads.R")) sys.source(file.path(root, "tests", "testthat", f), envir = env)

  with_positions <- function(tables) {
    l <- tables$ledger
    tables$final_positions <- if (nrow(l)) tapply(l$position_delta, l$instrument_id, sum) else numeric()
    tables
  }
  refusal <- function(e) {
    if (is.null(e) || !inherits(e, "error")) return(c(class = "none", message = NA_character_))
    msg <- conditionMessage(e)
    for (t in unique(c(normalizePath(tempdir(), winslash = "/"), normalizePath(tempdir(), winslash = "\\"), tempdir()))) {
      msg <- gsub(t, "<tmp>", msg, fixed = TRUE)
    }
    c(class = paste(class(e), collapse = "/"), message = msg)
  }
  short <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- -150
    targets
  }
  workloads <- list(
    costed_run = function() with_positions(env$costed_run()),
    opening_fee = function() {
      with_positions(env$opening_run(function(ctx, params) ctx$flat(), ledgr::ledgr_cost_fixed_fee(5)))
    },
    refusals = function() {
      list(
        earlier_cash_overflow = refusal(env$overflow_run(c(A = 1.9, B = 1e308), c(A = 1e308, B = 2))),
        lot_overflow = refusal(env$overflow_run(c(A = 1e308, B = 1.9), c(A = 2, B = 1e308))),
        short_exposure = refusal(env$opening_run(short, ledgr::ledgr_cost_zero())),
        invalid_lot_fill = refusal(tryCatch(ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book(1L), 1L, 1L, 1, 100, -0.01),
                                            error = identity))
      )
    },
    tight_cash = function() with_positions(env$tight_cash_run()),
    opening_book = function() with_positions(env$opening_book_run()),
    refused_runs = function() {
      lapply(c(s4_cash_overflow = "s4_cash_overflow", ovf_hold_1.9 = "ovf_hold_1.9", ovf_sell_1.9 = "ovf_sell_1.9",
               ovf_sell_10 = "ovf_sell_10"), function(w) {
        got <- env$refused_run(w)
        c(refusal(got$condition), status = got$status, kept_events = got$kept_events)
      })
    },
    entitlement_refusals = function() {
      list(
        late_acquisition = refusal(env$entitlement_run("cash_acquisition", effective = 4L, known = 7L)),
        late_dividend = refusal(env$entitlement_run("ordinary_cash_dividend", effective = 4L, known = 7L)),
        inside_spin_off = refusal(env$entitlement_run("spin_off", effective = 7L))
      )
    },
    sizing_notice = function() with_positions(env$sizing_notice_run()),
    seeded_restart = function() with_positions(env$seeded_restart_run()),
    entitlement_windows = function() {
      late <- lapply(c(cash_acquisition = "cash_acquisition", ordinary_cash_dividend = "ordinary_cash_dividend"), function(subtype) {
        list(
          before = refusal(env$entitlement_run(subtype, effective = 4L, known = 7L, window = c(3L, 6L))),
          due = refusal(env$entitlement_run(subtype, effective = 4L, known = 7L, window = c(3L, 7L))),
          carried_before = refusal(env$entitlement_run(subtype, effective = 4L, known = 7L,
            folds = list(c(3L, 4L), c(5L, 6L)))),
          carried_due = refusal(env$entitlement_run(subtype, effective = 4L, known = 7L,
            folds = list(c(3L, 4L), c(5L, 7L))))
        )
      })
      c(late, list(spin_off = list(
        before = refusal(env$entitlement_run("spin_off", effective = 7L, window = c(3L, 6L))),
        due = refusal(env$entitlement_run("spin_off", effective = 7L, window = c(3L, 7L)))
      )))
    },
    # Scheduled skips on the held valuation record, its two exceptions (a
    # refusal for an instrument already sold, a frozen holding that left the
    # book) and the stops and dispositions a skip can reach: economics, the
    # complete diagnostics and the completion record with its affected
    # exposure and time.
    scheduled_skips = function() {
      cases <- c("no_holding", "freeze_exit", "sold_frozen", "terminal", "held_nonmember", "reentry_state",
                 "horizon_stop", "refusal_sold")
      lapply(stats::setNames(cases, cases), function(case) {
        got <- env$scheduled_skip_run(case)
        if (inherits(got, "error")) refusal(got) else with_positions(got)
      })
    },
    refused_sweeps = function() {
      lapply(c(s4_cash_overflow = "s4_cash_overflow", ovf_hold_1.9 = "ovf_hold_1.9",
        ovf_sell_1.9 = "ovf_sell_1.9", ovf_sell_10 = "ovf_sell_10"), function(w) {
        env$refused_run(w, sweep = TRUE)
      })
    }
  )
  results <- lapply(workloads, function(w) w())
  saveRDS(list(debug = observed, results = results), out)
}

main <- function() {
  args <- commandArgs(TRUE)
  arg <- function(name) {
    v <- grep(paste0("^--", name, "="), args, value = TRUE)
    if (length(v)) sub(paste0("^--", name, "="), "", v[[1L]]) else ""
  }
  lib <- arg("lib")
  if (nzchar(lib)) lib <- normalizePath(lib, winslash = "/", mustWork = TRUE)
  # The child processes run this same file with --worker=<output file>.
  self <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]),
                        winslash = "/")
  root <- dirname(dirname(self))
  if (nzchar(arg("worker"))) return(worker(arg("worker"), lib, root))
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  arm <- function(debug) {
    out <- tempfile(fileext = ".rds")
    # system2(env = ) is ignored on Windows: the child inherits this process's
    # environment instead, set here and restored after.
    old <- Sys.getenv("LEDGR_INTERNAL_DEBUG", unset = NA)
    Sys.setenv(LEDGR_INTERNAL_DEBUG = debug)
    on.exit(if (is.na(old)) Sys.unsetenv("LEDGR_INTERNAL_DEBUG") else Sys.setenv(LEDGR_INTERNAL_DEBUG = old))
    status <- system2(rscript, c("--vanilla", shQuote(self), shQuote(paste0("--worker=", out)),
                                 if (nzchar(lib)) shQuote(paste0("--lib=", lib))))
    if (!identical(status, 0L) || !file.exists(out)) stop("the debug=", debug, " process failed (status ", status, ")", call. = FALSE)
    readRDS(out)
  }
  off <- arm("0")
  on <- arm("1")
  if (!identical(off$debug, FALSE) || !identical(on$debug, TRUE)) {
    stop(sprintf("observed debug modes off=%s on=%s, expected FALSE and TRUE", off$debug, on$debug), call. = FALSE)
  }
  differ <- character()
  for (w in names(off$results)) {
    for (k in names(off$results[[w]])) {
      if (!identical(off$results[[w]][[k]], on$results[[w]][[k]])) differ <- c(differ, paste0(w, "$", k))
    }
  }
  if (length(differ)) {
    cat("DEBUG_COMPARISON_DIFFERENT:", paste(differ, collapse = ", "), "\n")
    quit(save = "no", status = 1L)
  }
  n <- sum(lengths(off$results))
  cat(sprintf("DEBUG_COMPARISON_IDENTICAL: %d workloads, %d compared outputs, debug off and on\n",
              length(off$results), n))
}

if (sys.nframe() == 0L) main()
