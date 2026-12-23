source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])), "common.R"))
recipient <- argv[4] == "read"
if (!recipient) author() else stopifnot(!exists("step", globalenv(), inherits = FALSE))
set.seed(811L)
counts <- new.env(parent = emptyenv())
counts$n <- 0L
# Observe explicit compiler calls from admission, apart from R's own JIT.
tick <- function(expr) {
  if (identical(expr, quote(prepared$fn)) || identical(expr, quote(settings$fn)))
    counts$n <- counts$n + 1L
}
invisible(trace("cmpfun", where = asNamespace("compiler"), print = FALSE,
                tracer = quote(tick(substitute(f)))))
see <- function(f) {
  n <<- n + 1L
  if (n %in% c(1L, 25L, 70L)) {
    states <<- c(states, bytecode(user_fn(f)))
  }
}
invisible(trace("ledgr_call_strategy_fn", where = ns, print = FALSE, tracer = quote(see(fn))))
for (shape in shapes) {
  initial <- counts$n
  path <- file.path(folder, paste0(shape, ".duckdb"))
  id <- if (recipient) "recipient" else "sender"
  rec <- NULL
  if (recipient) {
    dest <- file.path(folder, paste0(shape, "-copy.duckdb"))
    stopifnot(file.copy(path, dest))
    s <- ledgr_snapshot_open(dest, "probe", verify = TRUE)
    inert <- ledgr_run_strategy(s, "sender")
    stopifnot(isTRUE(inert$hash_verified), !inert$trust, is.null(inert$strategy_function))
    rec <- ledgr_run_strategy(s, "sender", trust = TRUE)
    stopifnot(rec$trust, rec$hash_verified, identical(inert$strategy_record, rec$strategy_record))
  } else s <- snapshot(path)
  input <- setup(s, shape, rec)
  pf <- do.call(ledgr_strategy_preflight, input[intersect(c("strategy","helpers"), names(input))])
  stopifnot(pf$allowed)
  n <- 0L
  states <- logical()
  start <- counts$n
  stopifnot(start == initial)
  prior <- .Random.seed
  ex <- do.call(ledgr_experiment, input)
  stopifnot(identical(prior, .Random.seed))
  admitted <- counts$n - start
  stopifnot(environmentIsLocked(environment(user_fn(ex$strategy))),
            identical(parent.env(environment(user_fn(ex$strategy))), baseenv()))
  entered <- bytecode(user_fn(ex$strategy))
  results <- work(ledgr_run(ex, parameters(shape), seed = 42L, run_id = id))
  info <- ledgr_run_strategy(s, id)
  stopifnot(info$hash_verified, !info$trust, is.null(info$strategy_function),
            identical(info$strategy_identity, ex$strategy_admission$identity$digest),
            identical(info$strategy_record, ex$strategy_admission$record),
            identical(info$strategy_source_text, ex$strategy_admission$source),
            nrow(results$equity) == 70L, nrow(results$fills) > 0L, length(states) == 3L)
  stopifnot(counts$n - start == admitted)
  info$run_id <- NULL
  evidence <- list(info = info, results = results, root = ex$snapshot_hash)
  saveRDS(evidence, file.path(folder, paste0(shape, "-", id, ".rds")))
  row <- data.frame(arm, id, shape, recovered = if (recipient) bytecode(user_fn(rec$strategy_function)) else NA,
    compile_calls = counts$n - start, entered, first = states[1], later = states[2], last = states[3],
    invocations = n, kind = info$strategy_source_capture_method, identity = info$strategy_identity,
    fills = nrow(results$fills), decisions = nrow(results$diagnostics), work = w$cut52_hash(results))
  cat(arm, id, shape, "compiles", admitted, "states", states, "\n")
  write.csv(row, file.path(folder, paste0(shape, "-", id, ".csv")), row.names = FALSE)
  ledgr_snapshot_close(s)
}
