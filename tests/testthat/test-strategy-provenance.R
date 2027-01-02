# Strategy provenance and recovery: what a run stores about its strategy and
# params, and what ledgr_run_strategy() returns from it with and without
# trust.
# contracts.md#contract-strategy-provenance
#
# Independent references: the stored source read back, the original run's
# fills, and the pin's recorded refusals
# (fixtures/strategy-surface/refusals.csv; PROVENANCE.md there).

# LDG-3376. A wrapper label used to bypass inspection of its settings and inner code.
test_that("a signal wrapper cannot confer trust on a modified binding or a disguised strategy", {
  prepare <- ledgr:::ledgr_strategy_prepare_signal
  signal <- function(ctx) "LONG"
  fake <- function(ctx, params) c(AAA = 1)
  attr(fake, "ledgr_signal_strategy_wrapper") <- TRUE
  expect_error(prepare(fake), class = "ledgr_signal_wrapper_invalid")
  reads <- 0L
  for (key in c("fn", "long_qty", "flat_qty", "short_qty")) {
    wrapper <- ledgr::ledgr_signal_strategy(signal)
    env <- environment(wrapper)
    assign(key, if (key == "fn") function(ctx) "SHORT" else 7, env)
    expect_error(prepare(wrapper), class = "ledgr_signal_wrapper_invalid")
    rm(list = key, envir = env)
    makeActiveBinding(key, function() {
      reads <<- reads + 1L
      1 }, env)
    expect_error(prepare(wrapper), class = "ledgr_signal_wrapper_invalid")
    rm(list = key, envir = env)
    delayedAssign(key, {
      reads <<- reads + 1L
      1 }, assign.env = env)
    expect_error(prepare(wrapper), class = "ledgr_signal_wrapper_invalid")
  }
  expect_identical(reads, 0L)
  hidden <- "LONG"
  helper <- function(x) "LONG"
  for (inner in list(function(ctx) params$direction, function(ctx) hidden,
                     function(ctx) helper(ctx), function(ctx, x = getOption("qty")) x)) {
    rejected <- prepare(ledgr::ledgr_signal_strategy(inner))
    expect_identical(rejected$preflight$tier, "tier_3")
    expect_null(rejected$fn)
  }
  rng <- prepare(ledgr::ledgr_signal_strategy(function(ctx) {
    if (runif(1) > 0.5) "LONG" else "FLAT"
  }))
  expect_identical(rng$preflight$tier, "tier_2")
  expect_identical(rng$preflight$ambient_rng_symbols, "runif")
})

# LDG-3376. The wrapper source alone lost the signal definition and all three settings.
test_that("a rebuilt signal maps exact quantities and holds ineligible positions", {
  prepare <- ledgr:::ledgr_strategy_prepare_signal
  inner <- function(ctx, params = "LONG") c(A = params, B = "FLAT", C = "SHORT")
  wrapper <- ledgr::ledgr_signal_strategy(inner, 1 + 2^-52, 0.125, -2.25)
  admitted <- prepare(wrapper)
  expect_identical(admitted$preflight$tier, "tier_1")
  expect_identical(admitted$quantities, list(long_qty = 1 + 2^-52, flat_qty = 0.125, short_qty = -2.25))
  ctx <- list(universe = LETTERS[1:4], buyable = c(TRUE, TRUE, TRUE, FALSE), position = 1:4)
  expected <- c(A = 1 + 2^-52, B = 0.125, C = -2.25, D = 4)
  expect_identical(wrapper(ctx, list()), expected)
  expect_identical(admitted$fn(ctx, list()), expected)
  # LDG-3385. Rebuilding the wrapper around a compiled inner function must
  # preserve non-default quantities, including the low bit of long_qty.
  sealed <- ledgr:::ledgr_strategy_admit(wrapper)
  expect_true(identical(sealed$fn(ctx, list()), expected, num.eq = FALSE))
  expect_true(identical(sealed$record[names(admitted$quantities)], admitted$quantities, num.eq = FALSE))
  empty <- prepare(ledgr::ledgr_signal_strategy(function(ctx, params) character()))
  expect_identical(empty$fn(list(universe = character(), buyable = logical()), list()),
                   stats::setNames(numeric(), character()))
  expect_error(empty$fn(ctx, list()), class = "ledgr_invalid_strategy_result")
})

# LDG-3376/3377. Before admission, two settings shared a wrapper identity.
test_that("a signal trades its own default and keeps that mapping through recovery and reuse", {
  bars <- constant_bars(list(AAA = as.numeric(10:18)))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  inner <- function(ctx, direction = "LONG") direction
  make <- function(fn) {
    ledgr::ledgr_experiment(snapshot, fn,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  one <- make(ledgr::ledgr_signal_strategy(inner))
  two <- make(ledgr::ledgr_signal_strategy(inner, long_qty = 2))
  flat <- make(ledgr::ledgr_signal_strategy(function(ctx) "FLAT"))
  keys <- character()
  for (id in c("one", "two", "flat", "again", "one")) {
    q <- switch(id, two = 2, flat = 0, 1)
    exp <- switch(id, two = two, flat = flat, one)
    bt <- ledgr::ledgr_run(exp, run_id = id)
    fills <- ledgr::ledgr_results(bt, "fills")
    expect_identical(fills$qty, if (q) q else numeric())
    expect_identical(fills$price, if (q) 11 else numeric())
    expect_identical(fills$ts_utc, bars$ts_utc[if (q) 2L else integer()])
    d <- ledgr::ledgr_results(bt, "diagnostics")
    expect_identical(d$target[d$stage == "decision"], rep(q, 9))
    expect_identical(d$position_after[d$stage == "decision"], c(0, rep(q, 8)))
    expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 1000 + 7 * q)
    recovered <- ledgr::ledgr_run_strategy(snapshot, id, trust = TRUE)
    expect_identical(recovered$strategy_source_capture_method, "signal_strategy")
    expect_identical(recovered$strategy_record$mapping_rule, 1L)
    ctx <- list(universe = "AAA", buyable = TRUE, position = 0)
    expect_identical(recovered$strategy_function(ctx, list()), c(AAA = q))
    expect_identical(exp$strategy(ctx, list()), c(AAA = q))
    keys[[id]] <- recovered$strategy_identity
    close(bt)
  }
  expect_identical(keys[["one"]], keys[["again"]])
  expect_length(unique(keys), 3L)
  expect_error(ledgr::ledgr_run(two, run_id = "one"), class = "ledgr_run_hash_mismatch")
  expect_identical(ledgr::ledgr_run_strategy(snapshot, "one")$strategy_identity, keys[["one"]])
  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(con, "UPDATE run_provenance SET strategy_params_hash = 'changed' WHERE run_id = 'two'")
  expect_error(ledgr::ledgr_run_strategy(snapshot, "two", TRUE), class = "ledgr_strategy_hash_mismatch")
  evidence <- stored_record(con, "one", "identity")
  expect_identical(evidence$record$mapping_rule, 1L)
  evidence$record$mapping_rule <- 2L
  stored_record(con, "one", "identity", evidence)
  expect_error(ledgr::ledgr_run_open(snapshot, "one"), class = "ledgr_strategy_hash_mismatch")
  expect_error(ledgr::ledgr_run_strategy(snapshot, "one", trust = TRUE), class = "ledgr_strategy_hash_mismatch")
  expect_error(ledgr::ledgr_run(one, run_id = "one"), class = "ledgr_strategy_hash_mismatch")
})

# AAA and BBB on five daily bars from 2020-01-01 (closes 10 + k and 20 + k).
provenance_snapshot <- function(db_path = tempfile(fileext = ".duckdb")) {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + 1:5, BBB = 20 + 1:5)), db_path = db_path)
}

qty_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  targets[["AAA"]] <- if (is.null(params$qty)) 1 else params$qty
  targets
}

# Replaces run `run_id`'s stored strategy source and hash in the closed store
# at `db_path` (the stored-text tampering a hash check must catch).
rewrite_stored_source <- function(db_path, run_id, source, hash) {
  con <- DBI::dbConnect(duckdb::duckdb(), db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "UPDATE run_provenance SET strategy_source = ?, strategy_source_hash = ? WHERE run_id = ?",
                 params = list(source, hash, run_id))
  # LDG-3377 S11. To exercise parsing after integrity checks, replace all
  # copies of the text identity together. Leave deliberately bad hashes bad.
  if (!identical(hash, digest::digest(source, algo = "sha256"))) return(invisible(NULL))
  evidence <- stored_record(con, run_id, "identity")
  cfg <- stored_record(con, run_id)
  evidence$record$text_hash <- hash
  evidence$identity <- ledgr:::ledgr_strategy_identity(evidence$record)
  cfg$strategy$params$strategy_key <- evidence$identity$digest
  cfg$strategy$provenance$strategy_source_hash <- hash
  stored_record(con, run_id, "identity", evidence)
  stored_record(con, run_id, value = cfg)
  DBI::dbExecute(con, "UPDATE runs SET config_hash = ? WHERE run_id = ?",
    params = list(ledgr:::config_hash(cfg), run_id))
}

test_that("a run passes its params to the strategy, list() by default, and stores the strategy's provenance", {
  snapshot <- provenance_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, qty_strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                 cost_model = ledgr::ledgr_cost_zero())
  seen <- new.env()
  withCallingHandlers({
    probe <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(value = params),
        class = c("decision_observed", "condition")))
      ctx$flat()
    }, opening = ledgr::ledgr_opening(cash = 10000), cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(probe, run_id = "default-params"))
    expect_identical(seen$params, list())

    bt <- ledgr::ledgr_run(exp, params = list(qty = 2), run_id = "params-run")
    fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
    close(bt)
    expect_identical(fills$qty, 2)
    stored <- ledgr::ledgr_run_strategy(snapshot, "params-run")
    expect_s3_class(stored, "ledgr_extracted_strategy")
    expect_identical(stored$strategy_type, "functional")
    expect_identical(stored$reproducibility_level, "tier_1")
    expect_identical(stored$strategy_source_capture_method, "deparse_function")
    expect_match(stored$strategy_source_text, "params$qty", fixed = TRUE)
    expect_match(stored$strategy_source_hash, "^[0-9a-f]{64}$")
    expect_match(stored$strategy_params_hash, "^[0-9a-f]{64}$")
    expect_identical(stored$strategy_params, list(qty = 2))
    expect_identical(stored$R_version, as.character(getRversion()))
    expect_identical(stored$ledgr_version, as.character(utils::packageVersion("ledgr")))
    expect_identical(stored$dependency_versions$ledgr, as.character(utils::packageVersion("ledgr")))
    info <- ledgr::ledgr_run_info(snapshot, "params-run")
    expect_identical(info$strategy_source_hash, stored$strategy_source_hash)
    expect_identical(info$strategy_params_hash, stored$strategy_params_hash)
    versions <- info$dependency_versions
    expect_identical(versions, stored$dependency_versions)
    expect_setequal(names(versions), c("R", "ledgr", "engine", "providers"))
    expect_identical(versions$R, as.character(getRversion()))
    engine <- c("collapse", "duckdb", "DBI", "digest", "tibble")
    expect_setequal(names(versions$engine), engine)
    for (pkg in engine) {
      expect_identical(versions$engine[[pkg]], as.character(utils::packageVersion(pkg)))
    }
    expect_identical(versions$providers, list())
  }, decision_observed = function(event) {
    seen$params <- event$value })
})

test_that("run readers refuse versions that disagree with the provenance row", {
  snapshot <- provenance_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, qty_strategy,
    opening = ledgr::ledgr_opening(10000), cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, params = list(qty = 2), run_id = "versions"))
  con <- disposable_connection(snapshot$db_path)
  for (column in c("R_version", "ledgr_version")) {
    prior <- DBI::dbGetQuery(con, paste("SELECT", column, "FROM run_provenance"))[[1L]]
    update <- paste("UPDATE run_provenance SET", column, "= ?")
    DBI::dbExecute(con, update, params = list("0.0.0"))
    expect_error(ledgr::ledgr_run_info(snapshot, "versions"), class = "ledgr_invalid_run")
    expect_error(ledgr::ledgr_run_strategy(snapshot, "versions"), class = "ledgr_invalid_run")
    DBI::dbExecute(con, update, params = list(prior))
  }
})

test_that("changing params changes the params hash and changing source changes the source hash", {
  snapshot <- provenance_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run <- function(strategy, params, run_id) {
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                   cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, params = params, run_id = run_id))
    ledgr::ledgr_run_info(snapshot, run_id)
  }
  a <- run(qty_strategy, list(qty = 1), "hash-a")
  b <- run(qty_strategy, list(qty = 2), "hash-b")
  changed <- run(function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- params$qty + 1
    targets
  }, list(qty = 1), "hash-c")
  expect_identical(b$strategy_source_hash, a$strategy_source_hash)
  expect_false(identical(b$strategy_params_hash, a$strategy_params_hash))
  expect_identical(changed$strategy_params_hash, a$strategy_params_hash)
  expect_false(identical(changed$strategy_source_hash, a$strategy_source_hash))
  # The stored settings distinguish an explicit NULL from missing logical data.
  missing_value <- run(qty_strategy, list(qty = 1, note = NA), "hash-na")
  null_value <- run(qty_strategy, list(qty = 1, note = NULL), "hash-null")
  expect_false(identical(null_value$strategy_params_hash, missing_value$strategy_params_hash))
  expect_identical(null_value$params, list(note = NULL, qty = 1))
  expect_identical(missing_value$params, list(note = NA, qty = 1))
})

test_that("without trust the stored source is returned as text, unparsed, with tier warnings", {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- provenance_snapshot(db_path)
  exp <- ledgr::ledgr_experiment(snapshot, qty_strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                 cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, params = list(qty = 2), run_id = "extract"))
  stored <- ledgr::ledgr_run_strategy(snapshot, "extract", trust = FALSE)
  expect_null(stored$strategy_function)
  expect_true(stored$hash_verified)
  expect_false(stored$trust)
  expect_identical(stored$strategy_params$qty, 2)
  expect_output(print(stored), "ledgr Extracted Strategy", fixed = TRUE)
  expect_identical(stored$warnings, character())
  # S4 and SR9. Retain the capture as a refusal and exercise a direct package warning.
  extra <- 1
  expect_error(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat() + 0 * extra,
    opening = ledgr::ledgr_opening(cash = 10000), cost_model = ledgr::ledgr_cost_zero()),
    "extra", class = "ledgr_strategy_tier3")
  tier2 <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat() + 0 * tibble::tibble(q = 1)$q,
                                   opening = ledgr::ledgr_opening(cash = 10000), cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(tier2, run_id = "extract-tier-2"))
  warned <- ledgr::ledgr_run_strategy(snapshot, "extract-tier-2", trust = FALSE)
  expect_identical(warned$reproducibility_level, "tier_2")
  expect_true(any(grepl("may depend on external state", warned$warnings, fixed = TRUE)))
  snapshot_id <- snapshot$snapshot_id
  ledgr::ledgr_snapshot_close(snapshot)

  # Text that does not parse comes back verbatim without trust.
  broken <- "function(ctx, params) {"
  rewrite_stored_source(db_path, "extract", broken, digest::digest(broken, algo = "sha256"))
  reopened <- ledgr::ledgr_snapshot_open(db_path, snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
  untrusted <- ledgr::ledgr_run_strategy(reopened, "extract", trust = FALSE)
  expect_identical(untrusted$strategy_source_text, broken)
  expect_null(untrusted$strategy_function)
})

test_that("a stored source whose hash does not match, and a trusted source that cannot parse, refuse as recorded", {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- provenance_snapshot(db_path)
  exp <- ledgr::ledgr_experiment(snapshot, qty_strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                 cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, run_id = "extract-mismatch"))
  snapshot_id <- snapshot$snapshot_id
  ledgr::ledgr_snapshot_close(snapshot)
  read <- function(trust) {
    reopened <- ledgr::ledgr_snapshot_open(db_path, snapshot_id)
    on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
    ledgr::ledgr_run_strategy(reopened, "extract-mismatch", trust = trust)
  }
  rewrite_stored_source(db_path, "extract-mismatch", "function(ctx, params) ctx$flat()", "definitely-not-the-current-source-hash")
  expect_identical(refusal_of(read(FALSE)), refusal_record("strategy-surface", "source_hash_mismatch"))
  broken <- "function(ctx, params) {"
  rewrite_stored_source(db_path, "extract-mismatch", broken, digest::digest(broken, algo = "sha256"))
  expect_error(read(TRUE), "unexpected end of input", class = "ledgr_strategy_parse_failed")
  rewrite_stored_source(db_path, "extract-mismatch", "function(ctx, params) ctx$flat()", NA_character_)
  expect_error(read(TRUE), class = "ledgr_strategy_hash_unverified")
})

test_that("trusted recovery keeps the bare strategy and its separate schedule declaration", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = 1)
  schedule <- ledgr::ledgr_schedule_dates(as.Date(c("2021-01-04", "2021-01-06")))
  exp <- ledgr::ledgr_experiment(snapshot, strategy, schedule = schedule,
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "scheduled-source")
  on.exit(close(bt), add = TRUE)
  recovered <- ledgr::ledgr_run_strategy(snapshot, "scheduled-source", trust = TRUE)
  expect_identical(recovered$strategy_function(NULL, list()), c(AAA = 1))
  expect_identical(recovered$strategy_schedule, unclass(schedule))
  rebuilt <- ledgr::ledgr_experiment(snapshot, recovered$strategy_function, schedule = recovered$strategy_schedule,
    opening = exp$opening, cost_model = ledgr::ledgr_cost_zero())
  rerun <- ledgr::ledgr_run(rebuilt, run_id = "recovered-schedule")
  on.exit(close(rerun), add = TRUE)
  keep <- c("ts_utc", "instrument_id", "side", "qty", "price")
  expect_identical(as.data.frame(ledgr::ledgr_results(rerun, "fills"))[keep],
    as.data.frame(ledgr::ledgr_results(bt, "fills"))[keep])
})

test_that("trusted recovery reproduces the run and resolves what Tier 1 allows and nothing more", {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 100 + 0:11, BBB = 100 - (0:11) / 2)), db_path = db_path)
  strategy <- function(ctx, params) {
    returns <- ledgr::ledgr_signal_return(ctx, 5)
    if (!ledgr::ledgr_passed_warmup(ctx, returns)) return(ctx$flat())
    picked <- ledgr::ledgr_selection(ctx, where = returns > stats::median(c(params$min_return, returns)))
    ledgr::ledgr_target_quantity(picked, ctx, params$qty)
  }
  expect_identical(ledgr::ledgr_strategy_preflight(strategy)$tier, "tier_1")
  exp <- ledgr::ledgr_experiment(snapshot, strategy, features = list(ledgr::ledgr_ind_returns(5)),
                                 opening = ledgr::ledgr_opening(cash = 10000), cost_model = ledgr::ledgr_cost_zero())
  original <- ledgr::ledgr_run(exp, params = list(min_return = 0, qty = 3), run_id = "original")
  original_fills <- as.data.frame(ledgr::ledgr_results(original, "fills"))
  close(original)
  expect_true(nrow(original_fills) > 0L)

  recovered <- ledgr::ledgr_run_strategy(snapshot, "original", trust = TRUE)
  expect_true(recovered$hash_verified)
  expect_true(recovered$trust)
  expect_identical(names(formals(recovered$strategy_function)), c("ctx", "params"))
  rerun_exp <- ledgr::ledgr_experiment(snapshot, recovered$strategy_function, features = list(ledgr::ledgr_ind_returns(5)),
                                       opening = ledgr::ledgr_opening(cash = 10000), cost_model = ledgr::ledgr_cost_zero())
  rerun <- ledgr::ledgr_run(rerun_exp, params = recovered$strategy_params, run_id = "recovered")
  rerun_fills <- as.data.frame(ledgr::ledgr_results(rerun, "fills"))
  close(rerun)
  keep <- setdiff(names(original_fills), c("run_id", "event_id"))
  expect_identical(rerun_fills[keep], original_fills[keep])
  snapshot_id <- snapshot$snapshot_id
  ledgr::ledgr_snapshot_close(snapshot)

  # S11. Unavailable names now fail at recovery, before a strategy call.
  for (body in c("ledgr_test_recovery_global", "ledgr_strategy_tier1_package(\"sum\")")) {
    source <- paste0("function(ctx, params) { x <- ", body, "; ctx$flat() }")
    rewrite_stored_source(db_path, "original", source, digest::digest(source, algo = "sha256"))
    reopened <- ledgr::ledgr_snapshot_open(db_path, snapshot_id)
    expect_error(ledgr::ledgr_run_strategy(reopened, "original", trust = TRUE),
      sub("[(].*$", "", body), fixed = TRUE, class = "ledgr_strategy_provider_unavailable")
    ledgr::ledgr_snapshot_close(reopened)
  }
})

# LDG-3375. Previously two different literal values shared one executable text.
test_that("the admitted function retains exact literal types and only loses source locations", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  bad <- prepare(function(ctx, params) 1.0000000000000002, "step")
  expect_false(bad$preflight$allowed)
  expect_match(bad$preflight$reason, "step")
  expect_match(bad$preflight$reason, "params")
  expect_null(bad$fn)
  for (fn in list(function(ctx, params) 1L, function(ctx, params) 1, function(ctx, params) NA,
                  function(ctx, params) NA_integer_, function(ctx, params) NA_real_,
                  function(ctx, params) NA_character_, function(ctx, params) 1 + .Machine$double.eps)) {
    expected <- fn(NULL, NULL)
    expect_identical(prepare(fn)$fn(NULL, NULL), expected)
  }
  attributed <- as.function(list(ctx = quote(expr = ), params = quote(expr = ), structure(1, units = "shares")))
  expect_false(prepare(attributed)$preflight$allowed)
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  box <- new.env(parent = baseenv())
  for (comment in c("# first", "# second")) {
    writeLines(c("pick <- function(ctx, params) {", comment,
                 "  g <- function(x = 1L) { x }", "  g()", "}"), script)
    sys.source(script, envir = box, keep.source = TRUE)
    result <- prepare(box$pick)
    expect_identical(result$fn(NULL, NULL), 1L)
    if (comment == "# first") text <- result$source
    else expect_identical(result$source, text)
  }
})

test_that("qualified requirements use loaded versions, while providers are sorted and isolated", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  result <- prepare(function(ctx, params) {
    digest::digest(list(a = 1))
    median(c(1, 2)) + head(1:3, 1)
  })
  expect_identical(result$requirements, list(digest = unname(as.character(getNamespaceVersion("digest")))))
  expect_identical(result$providers, list(head = "utils", median = "stats"))
  expect_identical(result$fn(NULL, NULL), 2.5)
  expect_identical(prepare(result$fn, recorded = result$providers)$providers, result$providers)
  expect_error(ledgr:::ledgr_strategy_requirements("digest", list(digest = "0.0.0")),
               class = "ledgr_strategy_version_mismatch")
  expect_error(prepare(function(ctx, params) ledgrMissingResearchPackage::pick()),
               class = "ledgr_strategy_version_mismatch")
  expect_error(ledgr:::ledgr_strategy_verify_providers(list(median = "utils")),
               class = "ledgr_strategy_provider_unavailable")
  expect_error(ledgr:::ledgr_strategy_verify_providers(list(median = "stats"), new.env(parent = baseenv())),
               class = "ledgr_strategy_provider_unavailable")
})

test_that("a non-function source is rejected before evaluation", {
  parse_definition <- ledgr:::ledgr_strategy_parse_definition
  expect_error(parse_definition("stop('unexpected')", "root"), class = "ledgr_strategy_not_function")
  expect_error(parse_definition("function(ctx, params) 1; stop('unexpected')", "root"),
               class = "ledgr_strategy_parse_failed")
  expect_error(parse_definition("function(", "root"), class = "ledgr_strategy_parse_failed")
})

test_that("a sweep alone carries a readable strategy and its reusable schedule", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13)))
  path <- ledgr:::ledgr_run_store_snapshot_path(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  id <- snapshot$snapshot_id
  schedule <- ledgr::ledgr_schedule_dates(as.Date(c("2021-01-04", "2021-01-06")))
  strategies <- list(
    ordinary = function(ctx, params) c(AAA = median(params$qty)),
    signal = ledgr::ledgr_signal_strategy(function(ctx) "LONG", long_qty = 2))
  # LDG-3379. Native UTF-8 and DuckDB's marked text used to hash differently.
  if (l10n_info()[["UTF-8"]]) {
    strategies$ordinary <- function(ctx, params) {
      "caf\u00e9"
      c(AAA = median(params$qty))
    }
  }
  for (key in names(strategies)) {
    exp <- ledgr::ledgr_experiment(snapshot, strategies[[key]], schedule = schedule,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    sw <- ledgr::ledgr_sweep(exp, data.frame(qty = 1:2))
    ledgr::ledgr_sweep_save(sw, snapshot, key)
    expect_output(print(sw), "before saving or sharing")
  }
  ledgr::ledgr_snapshot_close(snapshot)
  moved <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(path, moved))
  snapshot <- ledgr::ledgr_snapshot_open(moved, id)
  expect_error(ledgr::ledgr_sweep_strategy(snapshot, "missing"), class = "ledgr_sweep_not_found")
  expect_error(ledgr::ledgr_sweep_strategy(snapshot, "signal", trust = 1), class = "ledgr_invalid_args")
  for (key in names(strategies)) {
    info <- ledgr::ledgr_sweep_strategy(snapshot, key)
    expect_null(info$strategy_function)
    expect_true(info$hash_verified)
    expect_identical(info$strategy_schedule, unclass(schedule))
    expect_identical(info$strategy_record$kind, if (key == "ordinary") "function" else "signal")
    expect_output(print(info), if (key == "ordinary") "stats::median" else "long 2")
    expect_output(print(info), "function (ctx", fixed = TRUE)
    if (key == "signal") {
      expect_output(print(info), "Signal function.*Receives ctx only")
      expect_output(print(info), "Ineligible holdings.*Keep their current quantity")
    }
    recovered <- ledgr::ledgr_sweep_strategy(snapshot, key, trust = TRUE)
    again <- ledgr::ledgr_experiment(snapshot, recovered$strategy_function, schedule = recovered$strategy_schedule,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    expect_identical(again$strategy_admission$source, info$strategy_source_text)
    expect_identical(again$strategy_admission$record, info$strategy_record)
    expect_identical(again$strategy_admission$identity$digest, info$strategy_identity)
    row <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_open(snapshot, key), 2L)
    expect_equal(row$params$qty, 2, tolerance = 0)
  }
  con <- ledgr:::get_connection(snapshot)
  expect_identical(nrow(DBI::dbGetQuery(con, "SELECT * FROM runs")), 0L)
  # Rebind each changed native payload. An invalid storage digest alone
  # would stop before the semantic strategy and schedule checks.
  change <- function(id, role, damage) {
    parent <- ledgr:::ledgr_sweep_bound_records(con, ledgr:::ledgr_sweep_fetch_parent(con, id))
    record <- ledgr:::ledgr_run_record(damage(parent$records[[role]]))
    hash <- ledgr:::ledgr_run_record_hash(record, role)
    ledgr:::ledgr_store_transaction(con, function() {
      for (table in c("parameter_nodes", "parameter_owners")) {
        expect_gt(DBI::dbExecute(con, paste("DELETE FROM", table,
          "WHERE owner_kind='sweep_record' AND parent_id=? AND role=?"), params = list(id, role)), 0)
      }
      ledgr:::ledgr_parameter_write(con, "sweep_record", id, 1L, role, hash, list(record))
      DBI::dbExecute(con, paste0("UPDATE sweeps SET ", role, "_binding=? WHERE sweep_id=?"),
                     params = list(hash, id))
    })
  }
  change("ordinary", "execution", function(x) {
    x$strategy_schedule <- unclass(ledgr::ledgr_schedule_dates(as.Date(c("2021-01-05", "2021-01-06"))))
    x
  })
  expect_error(ledgr::ledgr_sweep_strategy(snapshot, "ordinary"), class = "ledgr_schedule_identity_mismatch")
  DBI::dbExecute(con, "UPDATE sweeps SET strategy_source = 'changed' WHERE sweep_id = 'ordinary'")
  change("signal", "strategy", function(x) {
    x$record$mapping_rule <- 2L
    x
  })
  for (key in names(strategies)) for (trust in c(FALSE, TRUE)) {
    expect_error(ledgr::ledgr_sweep_strategy(snapshot, key, trust), class = "ledgr_strategy_hash_mismatch")
  }
})
