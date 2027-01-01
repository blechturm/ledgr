# contracts.md#contract-strategy-reproducibility
# Independent references: ordinary R lookup, hand-calculated targets and
# the published definition and identity before and after each author edit.

test_that("a bundle is explicit, functional and exact at the experiment boundary", {
  root <- function(ctx, params) c(AAA = 1)
  id <- function(x) x
  for (bad in list(NULL, list(id), list(a = id, a = id), list("two words" = id),
                   list(a = 1), list(a = sum), list(a = stats::median),
                   list(a = structure(id, unit = "shares")))) {
    expect_error(ledgr::ledgr_strategy_preflight(root, bad), class = "ledgr_invalid_args")
  }
  signal <- ledgr::ledgr_signal_strategy(function(ctx) TRUE)
  expect_error(ledgr::ledgr_strategy_preflight(signal, list(a = id)), class = "ledgr_invalid_args")
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  make <- function(...) {
    ledgr::ledgr_experiment(s, root, opening = ledgr::ledgr_opening(1000),
                          cost_model = ledgr::ledgr_cost_zero(), ...)
  }
  expect_error(make(help = list(a = id)), class = "ledgr_invalid_args")
  expect_identical(make()$strategy_admission$evidence, make(helpers = list())$strategy_admission$evidence)
  unused <- make(helpers = list(unused_fn = function(x) x + captured))
  expect_identical(unused$strategy_admission$evidence, make()$strategy_admission$evidence)
  expect_null(unused$strategy_admission$preflight$unused)
})

test_that("a diamond uses one definition, preserving helper defaults and root locals", {
  leaf_fn <- function(x) min(x, 4)
  left_fn <- function(x, f = leaf_fn) f(x)
  right_fn <- function(x) vapply(x, leaf_fn, numeric(1L))
  root <- function(ctx, params) {
    min <- function(x) 10
    c(AAA = min(1) + left_fn(params$x) + right_fn(params$x))
  }
  bundle <- list(right_fn = right_fn, left_fn = left_fn, leaf_fn = leaf_fn,
                 ignore_fn = function(x) digest::digest(x))
  report <- ledgr::ledgr_strategy_preflight(root, bundle)
  expect_true(report$allowed, info = report$reason)
  expect_identical(report$reachable, c("leaf_fn", "left_fn", "right_fn"))
  expect_identical(report$unused, "ignore_fn")
  expect_identical(report$tier, "tier_1")
  expect_length(report$requirements, 0)
  expect_output(print(report), "ignore_fn")
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  make <- function(h) {
    ledgr::ledgr_experiment(s, root, opening = ledgr::ledgr_opening(1000),
                           cost_model = ledgr::ledgr_cost_zero(), helpers = h)
  }
  ex <- make(bundle)
  pulse <- ledgr::ledgr_pulse_snapshot(ex, ts_utc = "2020-01-03T16:00:00Z")
  # Flat insertion would let the root's min leak into leaf_fn.
  expect_identical(ex$strategy(pulse, list(x = 9)), c(AAA = 18))
  expect_identical(ex$strategy_admission$evidence, make(rev(bundle[-4]))$strategy_admission$evidence)
  hits <- gregexpr("leaf_fn <-", ex$strategy_admission$source, fixed = TRUE)[[1]]
  expect_equal(sum(hits > 0L), 1)
  expect_false(grepl("ignore_fn", ex$strategy_admission$source))
  leaf_fn <- function(x) min(x, 2)
  expect_false(ledgr::ledgr_strategy_preflight(root, bundle)$allowed)
  expect_error(make(bundle), "Rebuild", class = "ledgr_strategy_tier3")
  bundle$leaf_fn <- leaf_fn
  expect_false(identical(ex$strategy_admission$identity, make(bundle)$strategy_admission$identity))
  expect_identical(ex$strategy(pulse, list(x = 9)), c(AAA = 18))
  expect_identical(make(bundle)$strategy(pulse, list(x = 9)), c(AAA = 14))
})

test_that("all declared names are checked unread where unsafe, even from unused scopes", {
  root <- function(ctx, params) c(AAA = calc_fn(1))
  calc_fn <- function(x) x
  bundle <- list(calc_fn = calc_fn)
  for (key in c("min", "median")) {
    bad <- c(bundle, setNames(list(function() NULL), key))
    expect_match(ledgr::ledgr_strategy_preflight(root, bad)$reason, "different visible definition")
  }
  e <- new.env(parent = baseenv())
  delayedAssign("lazy_fn", stop("forced"), assign.env = e)
  makeActiveBinding("active_fn", function() stop("read"), e)
  extra <- eval(quote(function(x) x), e)
  report <- ledgr::ledgr_strategy_preflight(root, c(bundle, list(extra_fn = extra,
    lazy_fn = calc_fn, active_fn = calc_fn)))
  expect_false(report$allowed)
  expect_match(report$reason, "extra_fn -> lazy_fn: unforced promise")
  expect_match(report$reason, "extra_fn -> active_fn: active binding")
  allocate_fn <- function(x) x + 1
  saved <- c(bundle, list(allocate_fn = allocate_fn))
  allocate_fn <- function(x) digest::digest(x)
  expect_false(ledgr::ledgr_strategy_preflight(root, saved)$allowed)
  saved$allocate_fn <- allocate_fn
  expect_true(ledgr::ledgr_strategy_preflight(root, saved)$allowed)
  expect_length(ledgr::ledgr_strategy_preflight(root, saved)$requirements, 0)
})

test_that("preflight traverses both paths, defaults and nested scopes without execution", {
  root <- function(ctx, params) if (params$a) one_fn() else two_fn()
  bundle <- list(one_fn = function(x = third_fn()) x, two_fn = function() {
    inner <- function() third_fn()
    inner()
  }, third_fn = function() missing_fn() + params$n + ctx$n)
  report <- ledgr::ledgr_strategy_preflight(root, bundle)
  expect_false(report$allowed)
  expect_match(report$reason, "strategy -> one_fn -> third_fn")
  expect_match(report$reason, "strategy -> two_fn -> third_fn")
  expect_match(report$helper_call, "missing_fn = missing_fn")
  expect_false(grepl("params|ctx", report$helper_call))
  captured <- 17
  refused <- list(function() one_fn(), function() captured, function() get("x"),
                  function() {
                    n <<- 1 }, function(x) x$.history, function() getOption("foo"))
  reasons <- c("Helper cycle", "captured resolves to user data", "Forbidden calls or RNG mutation: get",
               "global assignment", "private context internals", "option access: getOption")
  for (i in seq_along(refused)) {
    bundle$third_fn <- refused[[i]]
    report <- ledgr::ledgr_strategy_preflight(root, bundle)
    expect_false(report$allowed)
    expect_match(report$reason, reasons[i], fixed = TRUE)
  }
  bundle$third_fn <- function() median(1:3)
  expect_identical(ledgr::ledgr_strategy_preflight(root, bundle)$providers$median, "stats")
  bundle$third_fn <- function() digest::digest(1)
  expect_named(ledgr::ledgr_strategy_preflight(root, bundle)$requirements, "digest")
})

test_that("call fallback differs from reading a value and respects an original local", {
  local_fn <- function(x) x + 1
  root <- function(ctx, params) {
    local_fn <- 0
    local_fn(1)
  }
  bundle <- list(local_fn = local_fn)
  expect_true(ledgr::ledgr_strategy_preflight(root, bundle)$allowed)
  environment(root) <- new.env(parent = baseenv())
  expect_false(ledgr::ledgr_strategy_preflight(root, bundle)$allowed)
  environment(root)$local_fn <- 2
  value <- function(ctx, params) vapply(1, local_fn, numeric(1))
  environment(value) <- environment(root)
  expect_false(ledgr::ledgr_strategy_preflight(value, bundle)$allowed)
  local <- function(ctx, params) {
    local_fn <- function(x) 7
    local_fn(1)
  }
  expect_length(ledgr::ledgr_strategy_preflight(local, bundle)$reachable, 0)
})

test_that("source comments and enclosures are outside direct definition comparison", {
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  e <- new.env(parent = baseenv())
  lines <- c("wrap_fn <- function(x, f = function(y) {", "  next_fn(y)", "}) {",
             "  inner <- function(z) {", "    f(z)", "  }", "  inner(x)", "}")
  writeLines(lines, script)
  sys.source(script, e, keep.source = TRUE)
  bundle <- list(wrap_fn = e$wrap_fn, next_fn = function(x) x + 1)
  root <- function(ctx, params) c(AAA = wrap_fn(1))
  for (text in list(lines, c("# shifted", lines[1:4], "    # comment", lines[5:8]))) {
    writeLines(text, script)
    sys.source(script, e, keep.source = TRUE)
    wrap_fn <- e$wrap_fn
    expect_true(ledgr::ledgr_strategy_preflight(root, bundle)$allowed)
  }
  expect_false(identical(body(wrap_fn), body(bundle$wrap_fn), ignore.srcref = FALSE))
  expect_false(identical(formals(wrap_fn), formals(bundle$wrap_fn), ignore.srcref = FALSE))
  other <- new.env(parent = baseenv())
  other$next_fn <- function(x) 99
  sys.source(script, other, keep.source = TRUE)
  wrap_fn <- other$wrap_fn
  # The visible same-text wrapper has different dependencies. Only the
  # explicitly listed wrapper and leaf are incorporated.
  expect_identical(wrap_fn(1), 99)
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  ex <- ledgr::ledgr_experiment(s, root, opening = ledgr::ledgr_opening(1000),
                               cost_model = ledgr::ledgr_cost_zero(), helpers = bundle)
  expect_identical(ex$strategy(NULL, list()), c(AAA = 2))
})

test_that("a default can use a later definition and a rebuilt unused entry changes no evidence", {
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  score <- function(x, f = transform_fn) f(x)
  transform_fn <- function(x) x * 2
  allocate <- function(x) x
  bundle <- list(score = score, transform_fn = transform_fn, allocate = allocate)
  root <- function(ctx, params = list(x = 3)) c(AAA = score(params$x))
  make <- function(h, fn = root) {
    ledgr::ledgr_experiment(s, fn, opening = ledgr::ledgr_opening(1000),
      cost_model = ledgr::ledgr_cost_zero(), helpers = h)
  }
  ex <- make(bundle)
  expect_identical(ex$strategy(NULL), c(AAA = 6))
  expect_identical(make(list(), ex$strategy)$strategy_admission$evidence, ex$strategy_admission$evidence)
  allocate <- function(x) digest::digest(x)
  expect_error(make(bundle), "allocate", class = "ledgr_strategy_tier3")
  bundle$allocate <- allocate
  expect_identical(make(bundle)$strategy_admission$evidence, ex$strategy_admission$evidence)
  edit <- ex$strategy
  body(edit)[[2]][[3]][[3]] <- quote(999)
  expect_error(make(list(), edit), class = "ledgr_strategy_hash_mismatch")
  # A root-local function is unavailable in the outer default frame.
  risky <- function(ctx, params = inside_fn()) {
    inside_fn <- function() 5
    c(AAA = score(params))
  }
  expect_false(ledgr::ledgr_strategy_preflight(risky, bundle)$allowed)
})

test_that("a stored composition needs trust, keeps its kind and rejects inconsistent evidence", {
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  root <- function(ctx, params) c(AAA = units_fn(params$n))
  make <- function(fn, h = list()) {
    ledgr::ledgr_experiment(s, fn, helpers = h,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  ex <- make(root, list(units_fn = function(x) x + 1))
  close(ledgr::ledgr_run(ex, params = list(n = 2), run_id = "composed"))
  info <- ledgr::ledgr_run_strategy(s, "composed")
  expect_identical(info$strategy_record$kind, "composed_helpers")
  expect_identical(info$strategy_source_capture_method, "composed_helpers")
  expect_null(info$strategy_function)
  fn <- ledgr::ledgr_run_strategy(s, "composed", trust = TRUE)$strategy_function
  expect_identical(fn(NULL, list(n = 2)), c(AAA = 3))
  expect_identical(make(fn)$strategy_admission$identity$digest, info$strategy_identity)
  # Valid text and digest, wrong kind for the shape. Reach the trusted
  # decoder independently of any store or JSON consistency failure.
  ordinary <- make(function(ctx, params) c(AAA = 3))$strategy_admission
  source <- ordinary$source
  record <- ordinary$record
  record$kind <- "composed_helpers"
  identity <- ledgr:::ledgr_strategy_identity(record)
  data <- list(capture_method = "composed_helpers", identity = identity, record = record, tier = "tier_1")
  verify <- function(data) ledgr:::ledgr_strategy_verify_record(source, data, identity$digest)
  evidence <- verify(data)
  expect_error(ledgr:::ledgr_strategy_recover(evidence), class = "ledgr_strategy_hash_mismatch")
  data$capture_method <- "deparse_function"
  expect_error(verify(data), class = "ledgr_strategy_hash_mismatch")
  identity <- ordinary$identity
  data$record <- ordinary$record
  data$identity <- identity
  data$capture_method <- "composed_helpers"
  expect_error(verify(data), class = "ledgr_strategy_hash_mismatch")
  data$capture_method <- "deparse_function"
  expect_identical(ledgr:::ledgr_strategy_recover(verify(data))(NULL, list()), c(AAA = 3))
})

test_that("dispatch alone does not include a method in the stored definition", {
  root <- function(ctx, params) mean(structure(1:3, class = "ws89_sample"))
  method <- function(x, ...) 98
  report <- ledgr::ledgr_strategy_preflight(root, list(mean.ws89_sample = method))
  expect_true(report$allowed, info = report$reason)
  expect_identical(report$unused, "mean.ws89_sample")
  expect_length(report$reachable, 0)
})
