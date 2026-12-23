# Prerequisite only. Run at the repo root, R_LIBS pointing at the WS90 install.
# No patch to admission, execution, stored source or recovery.
library(ledgr)
lib <- dirname(getNamespaceInfo("ledgr", "path"))
arm <- readLines(file.path(lib, "timing_arm.txt"))[1L]
stopifnot(identical(arm, "226135504704105d11bc15ce0f10b995aad04ef9"),
          !ledgr:::.ledgr_debug)
cat("installed", arm, "\n")
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
bytecode <- function(f) {
  tryCatch({invisible(capture.output(compiler::disassemble(f))); TRUE},
           error = function(e) FALSE)
}
file <- tempfile(fileext = ".R")
writeLines(c("step <- function(ctx, params) {", "  q <- ctx$hold()",
             "  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))",
             "  q", "}"), file)
source(file)
s <- ledgr_snapshot_from_df(cut45_book(4L, 70L), snapshot_id = "probe",
  price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
params <- list(goal = 6L)
experiment <- ledgr_experiment(s, step, cost_model = ledgr_cost_zero(),
                               opening = ledgr_opening(100000))
bt <- ledgr_run(experiment, params, seed = 42L, run_id = "script")
stopifnot(nrow(ledgr_run_fills(bt)) > 0)
close(bt)
plain <- ledgr_run_strategy(s, "script")
trusted <- ledgr_run_strategy(s, "script", trust = TRUE)
stopifnot(isTRUE(plain$hash_verified), isTRUE(trusted$hash_verified), isTRUE(trusted$trust),
          nzchar(plain$strategy_identity), !plain$trust, is.null(plain$strategy_function),
          identical(plain$strategy_identity, trusted$strategy_identity),
          identical(plain$strategy_source_text, trusted$strategy_source_text))
pulse <- ledgr_pulse_snapshot(experiment, ts_utc = "2020-02-04T16:00:00Z")
observe <- function(f, label) {
  f0 <- bytecode(f)
  g <- compiler::cmpfun(f)
  stopifnot(identical(environment(f), environment(g)), environmentIsLocked(environment(g)),
            identical(formals(g), formals(f)), identical(body(g), body(f)),
            identical(ledgr:::ledgr_deparse_one(g), plain$strategy_source_text))
  stopifnot(!identical(f(pulse, params), pulse$hold()))
  for (i in seq_len(100L)) stopifnot(identical(g(pulse, params), f(pulse, params)))
  cat(label, "bytecode before/warm/copy", f0, bytecode(f), bytecode(g),
      "serialized bytes original/copy", length(serialize(f, NULL)), length(serialize(g, NULL)),
      "identical default/including bytecode", identical(f, g),
      identical(f, g, ignore.bytecode = FALSE), "\n")
}
observe(experiment$strategy, "admitted")
observe(trusted$strategy_function, "recovered")
cat("R", as.character(getRversion()), "ledgr", as.character(packageVersion("ledgr")),
    "platform", R.version$platform, "\n")
close(pulse)
ledgr_snapshot_close(s)
