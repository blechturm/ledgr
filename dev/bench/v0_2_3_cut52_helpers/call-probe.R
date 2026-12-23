# WS90 review F1. Development probe, installed arms only. No timing gate.
library(ledgr)
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
if (identical(commandArgs(TRUE)[2L], "private")) {
  load_workloads <- function() {
    workloads <- new.env()
    sys.source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R", envir = workloads)
    workloads$cut52_make
  }
  cut52_make <- load_workloads()
}
s <- ledgr_snapshot_from_df(cut45_book(4L, 70L), snapshot_id = "fixture",
                             price_basis = "split_adjusted")
kind <- match.arg(commandArgs(TRUE)[1], c("nested", "script", "factory"))
script <- tempfile(fileext = ".R")
writeLines(c("simple <- function(ctx, params) {", "  q <- ctx$hold()",
             "  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))",
             "  q", "}"), script)
source(script)
factory <- compiler::cmpfun(function() function(ctx, params) {
  q <- ctx$hold()
  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))
  q
})
ex <- if (kind == "nested") cut52_make(s, "transition", TRUE) else
  ledgr_experiment(s, if (kind == "script") simple else factory(),
                   opening = ledgr_opening(100000), cost_model = ledgr_cost_zero())
params <- list(goal = 6L)
p <- ledgr_pulse_snapshot(ex, ts_utc = "2020-02-04T16:00:00Z")
compiled <- function(f) {
  tryCatch({invisible(capture.output(compiler::disassemble(f))); TRUE},
           error = function(e) FALSE)
}
fn <- ex$strategy
cat("initial compiled", compiled(fn), "locked", environmentIsLocked(environment(fn)),
    "parent", environmentName(parent.env(environment(fn))), "\n")
# Observe real input and callable at the execution boundary, without changing either.
ns <- asNamespace("ledgr")
verify <- identical(commandArgs(TRUE)[2L], "verify")
calls <- 0L
capture <- function(f, context) {
  if (verify) {
    calls <<- calls + 1L
    if (calls %in% c(1L, 25L, 70L)) {
      cat("live call", calls, "compiled", compiled(f), "\n")
      stopifnot(compiled(f), identical(f, fn, ignore.bytecode = FALSE))
    }
  }
  if (identical(context$ts_utc, "2020-02-04T16:00:00Z")) {
    actual <<- context
    invoked <<- f
    cat("fold compiled", compiled(f), "same callable", identical(f, fn), "\n")
  }
}
invisible(trace("ledgr_call_strategy_fn", where = ns, print = FALSE,
  tracer = quote(capture(fn, ctx))))
economics <- cut52_economics(ledgr_run(ex, params, seed = 42L, run_id = "observed"))
untrace("ledgr_call_strategy_fn", where = ns)
cat("economic digest", cut52_hash(economics), "snapshot", class(p), "live", class(actual), "\n")
stopifnot(identical(body(invoked), body(fn)), identical(formals(invoked), formals(fn)))
if (verify) {
  # The registered timing workload loads into a child of globalenv().
  # A small sourced script in globalenv() exposed the regression instead.
  stopifnot(kind == "script", identical(environment(simple), globalenv()),
            calls == 70L, environmentIsLocked(environment(fn)),
            identical(parent.env(environment(fn)), baseenv()))
  frozen <- read.csv("dev/spikes/strategy_bytecode/evidence/work.csv")
  expected <- unique(frozen$work[frozen$arm == "ws90" & frozen$shape == "script"])
  stopifnot(identical(cut52_hash(economics), expected))
  close(p)
  ledgr_snapshot_close(s)
  quit("no")
}
if (identical(commandArgs(TRUE)[2L], "scope")) {
  # Vary parent and lock separately. Reparse for each closure so a previous
  # evaluation cannot share the same body object. No change to admission.
  for (scope in c("global", "global_child", "base_child")) {
    for (locked in if (scope == "global") FALSE else c(FALSE, TRUE)) {
      env <- switch(scope, global = globalenv(), global_child = new.env(parent = globalenv()),
                    base_child = new.env(parent = baseenv()))
      f <- eval(parse(text = paste(deparse(fn), collapse = "\n"), keep.source = FALSE), env)
      if (locked) lockEnvironment(env, bindings = TRUE)
      before <- compiled(f)
      for (i in 1:100) stopifnot(identical(f(actual, params), fn(actual, params)))
      cat(scope, "locked", locked, "initial", before, "warm", compiled(f), "\n")
    }
  }
  close(p)
  ledgr_snapshot_close(s)
  quit("no")
}
# Only this pure kernel. Empty bindings, identical AST. Hold compiler state fixed
# while varying the parent, then force bytecode in both enclosures.
expr <- as.call(list(quote(`function`), formals(fn), body(fn), NULL))
isolated <- new.env(parent = baseenv())
lockEnvironment(isolated, bindings = TRUE)
make <- function(env) eval(expr, envir = env)
enclosed <- new.env(parent = globalenv())
functions <- list(admitted = invoked, global = make(enclosed), isolated = make(isolated),
                  global_bc = compiler::cmpfun(make(enclosed)), isolated_bc = compiler::cmpfun(make(isolated)))
cost <- function(f, context) {
  t <- proc.time()
  for (i in seq_len(60000L)) f(context, params)
  sum((proc.time() - t)[1:2]) * 1e6 / 60000L
}
for (kind in c("snapshot", "fold")) {
  context <- if (kind == "snapshot") p else actual
  for (f in functions) {
    for (i in 1:100) stopifnot(identical(f(context, params), fn(context, params)))
  }
  cat(kind, "compiled after warmup", vapply(functions, compiled, TRUE), "\n")
  v <- vapply(1:3, function(i) {
    order <- if (i %% 2L) names(functions) else rev(names(functions))
    vapply(functions[order], cost, 0, context = context)[names(functions)]
  }, numeric(length(functions)))
  print(apply(v, 1, median))
}
close(p)
ledgr_snapshot_close(s)
