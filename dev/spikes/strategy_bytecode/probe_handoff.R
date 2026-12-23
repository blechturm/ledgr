# Post-review B1 verification only. Run in a fresh session as in probe_extension.md.
# Supply compiled copies to the installed constructor. No replacement of ledgr code.
library(ledgr)
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
arm <- readLines(file.path(dirname(getNamespaceInfo("ledgr", "path")), "timing_arm.txt"))[1L]
stopifnot(identical(arm, "226135504704105d11bc15ce0f10b995aad04ef9"),
          !ledgr:::.ledgr_debug)
bytecode <- function(f) tryCatch({invisible(capture.output(compiler::disassemble(f)));TRUE},
                                  error=function(e) FALSE)
s <- ledgr_snapshot_from_df(cut45_book(4L, 70L), snapshot_id="handoff",
  price_basis="split_adjusted",db_path=tempfile(fileext=".duckdb"))
step <- function(ctx, params) {
  q <- ctx$hold()
  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))
  q
}
for (label in c("script","transition","signal")) {
  ex <- if (label == "script") ledgr_experiment(s, step, opening=ledgr_opening(100000),
    cost_model=ledgr_cost_zero()) else cut52_make(s,label,FALSE)
  params <- if(label=="signal") list() else list(goal=6L)
  bt <- ledgr_run(ex, params, seed=42L, run_id=label)
  close(bt)
  rec <- ledgr_run_strategy(s, label, trust=TRUE)
  stopifnot(isTRUE(rec$hash_verified))
  fn <- rec$strategy_function
  inner <- function(f) if (label=="signal") ledgr:::ledgr_signal_settings(f)$fn else f
  g <- compiler::cmpfun(inner(fn))
  supplied <- if(label=="signal") {
    args <- ledgr:::ledgr_signal_settings(fn)
    args$fn <- g
    do.call(ledgr_signal_strategy, args)
  } else g
  admitted <- ledgr_experiment(s, supplied, opening=ledgr_opening(100000),
    cost_model=ledgr_cost_zero(),schedule=rec$strategy_schedule)
  got <- inner(admitted$strategy)
  cat(label,"recovered/input/admitted",bytecode(inner(fn)),bytecode(inner(supplied)),
      bytecode(got),"same environment",identical(environment(g),environment(got)),
      "same identity",identical(rec$strategy_identity,admitted$strategy_admission$identity$digest),"\n")
}
ledgr_snapshot_close(s)
