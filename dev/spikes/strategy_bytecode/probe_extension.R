# Charter prerequisite only. No replacement of any ledgr callable.
# At the repository root, run probe.R then this script in fresh R sessions.
library(ledgr)
arm <- readLines(file.path(dirname(getNamespaceInfo("ledgr", "path")), "timing_arm.txt"))[1L]
stopifnot(identical(arm, "226135504704105d11bc15ce0f10b995aad04ef9"),
          !ledgr:::.ledgr_debug)
cat(arm, "R", as.character(getRversion()), R.version$platform,
    "optimize", compiler::getCompilerOption("optimize"), "\n")
# As in measure.R, keep the short plain rule in a child environment.
work <- new.env()
sys.source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R", envir = work)
script <- tempfile(fileext = ".R")
writeLines(c("step <- function(ctx, params) {", "  q <- ctx$hold()",
             "  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))",
             "  q", "}"), script)
source(script)
stopifnot(identical(environment(step), globalenv()),
          identical(environment(work$cut52_plain), work))
bytecode <- function(f) {
  tryCatch({invisible(capture.output(compiler::disassemble(f))); TRUE},
           error = function(e) FALSE)
}
observe <- function(rule, label) {
  s <- ledgr_snapshot_from_df(work$cut45_book(4L, 70L), snapshot_id = label,
    price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, rule, opening = ledgr_opening(100000), cost_model = ledgr_cost_zero())
  params <- list(goal = 6L)
  bt <- ledgr_run(ex, params, seed = 42L, run_id = label)
  stopifnot(nrow(ledgr_run_fills(bt)) > 0L)
  close(bt)
  rec <- ledgr_run_strategy(s, label, trust = TRUE)
  stopifnot(isTRUE(rec$hash_verified), isTRUE(rec$trust))
  p <- ledgr_pulse_snapshot(ex, ts_utc = "2020-02-04T16:00:00Z")
  on.exit(close(p), add = TRUE, after = FALSE)
  for (path in c("admitted", "recovered")) {
    f <- if (path == "admitted") ex$strategy else rec$strategy_function
    g <- compiler::cmpfun(f)
    raw <- serialize(g, NULL)
    h <- unserialize(raw)
    # Check before invocation so first-use JIT cannot masquerade as transport.
    stopifnot(!bytecode(f), bytecode(g), bytecode(h),
              identical(environment(f), environment(g)), environmentIsLocked(environment(h)),
              identical(parent.env(environment(h)), baseenv()),
              identical(formals(f), formals(h)), identical(body(f), body(h)),
              identical(ledgr:::ledgr_deparse_one(h), rec$strategy_source_text),
              identical(attr(environment(f), "ledgr_providers"),
                        attr(environment(h), "ledgr_providers")))
    expected <- f(p, params)
    stopifnot(!identical(expected, p$hold()), identical(g(p, params), expected),
              identical(h(p, params), expected))
    cat(label, path, "before/copy/roundtrip FALSE TRUE TRUE bytes",
        length(serialize(f, NULL)), length(raw), "targets identical\n")
  }
  ex$strategy
}
fns <- list(script = observe(step, "script"), plain = observe(work$cut52_plain, "plain"))
# Component cost only. Fresh call to cmpfun on the same interpreted input
# for each iteration. Reverse order each batch. No forced GC inside a batch.
batch <- function(f) {
  stopifnot(!bytecode(f))
  t <- proc.time()
  for (i in seq_len(200L)) g <- compiler::cmpfun(f)
  delta <- proc.time() - t
  stopifnot(!bytecode(f), bytecode(g))
  c(cpu = sum(delta[1:2]), elapsed = unname(delta[3L])) * 1000 / 200
}
for (i in 1:4) {
  for (name in if (i %% 2L) names(fns) else rev(names(fns))) {
    cost <- batch(fns[[name]])
    cat("batch", i, name, "ms/compile CPU elapsed", sprintf("%.3f", cost), "\n")
  }
}
# Context only. No rerun or change to a registered operation.
slots <- read.csv("dev/bench/timing/records/cut52-helpers-1/ws90-final/attempt-1/raw.csv")
for (op in c("preflight_plain", "construct_plain", "trust_plain")) {
  x <- slots[slots$cell == op, ]
  n <- unique(as.numeric(vapply(strsplit(x$work, "|", fixed = TRUE), "[", "", 3L)))
  stopifnot(length(n) == 1L, n > 0, all(x$outcome == "ok"), nrow(x) == 24L)
  cat(op, "historical ms/action base candidate",
      sprintf("%.3f", tapply(x$seconds, x$arm, median)[c("base", "candidate")] * 1000 / n), "\n")
}
