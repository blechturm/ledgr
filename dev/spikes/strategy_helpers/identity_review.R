# Run inside the author session of response_review_probe.R, on a separate store.
db_study <- db
db <- tempfile(fileext = ".duckdb")
s <- snapshot()
capture <- function(amount) {
  holding <- amount
  function(ctx, params) c(AAA = holding)
}
first <- make(capture(1))
one <- grid[1, , drop = FALSE]
sw <- ledgr_sweep(first, one, seed = 42)
invisible(ledgr_sweep_save(sw, s, sweep_id = "only"))
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(db, "study", verify = TRUE)
saved <- ledgr_sweep_open(s, "only")
chosen <- ledgr_candidate(saved, 1L)
store("saved", data.frame(runs = nrow(ledgr_run_list(s)), equity = saved$final_equity,
  has_hash = isTRUE(nzchar(chosen$provenance$strategy_hash, keepNA = TRUE)),
  source_field = any(c("strategy_source", "strategy_source_text") %in%
    c(names(saved), names(attributes(saved)), names(chosen), names(chosen$provenance),
      names(chosen$sweep_meta), names(chosen$sweep_meta$execution_assumptions)))))
first <- make(capture(1))
second <- make(capture(2))
regular <- result(ledgr_run(first, params = chosen$params, seed = chosen$execution_seed, run_id = "direct"))
promote <- function(experiment, id) {
  warnings <- character()
  bt <- withCallingHandlers(ledgr_promote(experiment, chosen, run_id = id),
    warning = function(w) {
      warnings <<- c(warnings, class(w)[1])
      invokeRestart("muffleWarning")
    })
  check <- ledgr_promotion_context(bt)$identity_check
  z <- result(bt)
  data.frame(id, qty = z$qty, end = z$equity, same_config = identical(regular$hash, z$hash),
             same_source = identical(regular$source, z$source),
             same_audit_strategy = identical(check$candidate$strategy_hash, check$promoting$strategy_hash),
             mismatched = collapse(check$mismatched), warnings = collapse(warnings))
}
store("promotion", rbind(promote(first, "unchanged"), promote(second, "changed_capture"),
  promote(make(function(ctx, params) c(AAA = 3)), "changed_body")))
walk <- function(experiment) {
  w <- ledgr_walk_forward(experiment, one, ledgr_folds_rolling("2020-01-01", "2020-01-09",
    train_window = "3 days", test_window = "3 days"), ledgr_rule_argmax("annualized_return"), seed = 42)
  on.exit(invisible(lapply(w$test_runs, close)))
  scores <- unique(w$scores[c("fold_id", "window", "candidate_key", "execution_seed")])
  list(session = w$session_id, scores = scores,
       qty = collapse(ledgr_results(w$test_runs[[1]], "fills")$qty))
}
x <- walk(first)
y <- walk(second)
stopifnot(nrow(x$scores) > 0L, identical(x$scores$window, y$scores$window),
          !anyNA(x$scores$candidate_key), !anyNA(x$scores$execution_seed))
store("walk", data.frame(window = x$scores$window, same_session = identical(x$session, y$session),
  same_key = x$scores$candidate_key == y$scores$candidate_key,
  same_seed = x$scores$execution_seed == y$scores$execution_seed,
  first_test_fills = x$qty, second_test_fills = y$qty))
ledgr_snapshot_close(s)
db <- db_study

# A named list retains a closure. Does it also retain the nested call's target?
env <- new.env(parent = baseenv())
code <- readLines(file.path(study, "research.R"))
script <- tempfile(fileext = ".R")
writeLines(code, script)
sys.source(script, envir = env)
steps <- list(move_book = env$move_book, limit_step = env$limit_step)
ctx <- list(hold = function() c(AAA = 0))
before <- steps$move_book(ctx, 5)
writeLines(sub("min(2,", "min(1,", code, fixed = TRUE), script)
sys.source(script, envir = env)
store("resourcing", data.frame(before = unname(before), after = unname(steps$move_book(ctx, 5)),
  listed_leaf = steps$limit_step(5), current_leaf = env$limit_step(5),
  same_outer_body = identical(body(steps$move_book), body(env$move_book))))

# Check evaluation side effects with harmless counters before considering a resolver.
check_binding <- function(kind) {
  box <- new.env(parent = baseenv())
  counter <- new.env(parent = emptyenv())
  counter$hits <- 0L
  if (kind == "active") {
    makeActiveBinding("user_call", function() {counter$hits <- counter$hits + 1L; function(x) 2}, box)
  } else {
    delayedAssign("user_call", {counter$hits <- counter$hits + 1L; function(x) 2}, assign.env = box)
  }
  f <- function(ctx, params) c(AAA = user_call(params))
  environment(f) <- box
  active <- rlang::env_binding_are_active(box, "user_call")
  lazy <- rlang::env_binding_are_lazy(box, "user_call")
  checked <- counter$hits
  preflight <- ledgr_strategy_preflight(f)
  data.frame(kind, active = unname(active), lazy = unname(lazy), reads_after_flags = checked,
             reads_after_preflight = counter$hits, tier = preflight$tier)
}
store("bindings", rbind(check_binding("active"), check_binding("lazy")))
