# The refusals of the strategy helper, surface, provenance and
# reproducibility files whose literal message contracts.md does not carry,
# made on the pin by capture.R. Each case makes the call that
# tests/testthat/test-strategy-outputs.R (LTB-1918),
# test-strategy-supported-surface.R (LTB-1920, LTB-1921),
# test-strategy-provenance.R (LTB-1927) and test-strategy-reproducibility.R
# (LTB-1933) make, on the same input.
sys.source(file.path(repo, "tests", "testthat", "fixtures", "test_bars.R"), envir = environment())
ts <- "2020-01-02T00:00:00Z"
two_ctx <- function() {
  ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = c("AAA", "BBB"),
    bars = data.frame(instrument_id = c("AAA", "BBB"), ts_utc = c(ts, ts), close = c(1, 2), stringsAsFactors = FALSE),
    cash = 1000, equity = 1000)
}
# A snapshot of test_bars and an experiment over all its instruments, as
# helper-fixtures.R's ledgr_test_run() builds them.
with_experiment <- function(strategy, f) {
  snapshot <- ledgr::ledgr_snapshot_from_df(test_bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  f(ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100000),
                            cost_model = ledgr::ledgr_cost_zero()))
}
tier3 <- function(strategy) with_experiment(strategy, function(exp) ledgr::ledgr_run(exp, params = list()))
# A completed run whose stored source is then replaced, as
# test-strategy-provenance.R's ledgr_test_replace_run_provenance() does.
rewritten <- function(source, hash, trust) {
  db_path <- tempfile(fileext = ".duckdb")
  external_qty <- 0
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- external_qty
    targets
  }
  snapshot <- ledgr::ledgr_snapshot_from_df(test_bars, db_path = db_path)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100000),
                                 cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, params = list(), run_id = "extract-mismatch"))
  ledgr::ledgr_snapshot_close(snapshot)
  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = db_path)
  DBI::dbExecute(con, "UPDATE run_provenance SET strategy_source = ?, strategy_source_hash = ? WHERE run_id = ?",
                 params = list(source, hash, "extract-mismatch"))
  DBI::dbDisconnect(con, shutdown = TRUE)
  reopened <- ledgr::ledgr_snapshot_open(db_path, snapshot$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
  ledgr::ledgr_run_strategy(reopened, "extract-mismatch", trust = trust)
}

cases <- list(
  signal_infinite = function() ledgr::ledgr_signal(c(AAA = Inf)),
  signal_unnamed = function() ledgr::ledgr_signal(c(0.2, 0.5)),
  selection_missing = function() ledgr::ledgr_selection(c(AAA = NA)),
  weights_missing = function() ledgr::ledgr_weights(c(AAA = NA_real_)),
  target_missing_instrument = function() ledgr::ledgr_target(c(AAA = 1), universe = c("AAA", "BBB")),
  wrapper_scalar_on_two = function() ledgr::ledgr_signal_strategy(function(ctx, params) "LONG")(two_ctx()),
  wrapper_unknown_code = function() ledgr::ledgr_signal_strategy(function(ctx, params) c(AAA = "BUY", BBB = "FLAT"))(two_ctx()),
  signature_extra_argument = function() with_experiment(function(ctx, params, extra) ctx$flat(), identity),
  params_function = function() {
    with_experiment(function(ctx, params) ctx$flat(), function(exp) ledgr::ledgr_run(exp, params = list(fn = function() 1)))
  },
  source_hash_mismatch = function() {
    rewritten("function(ctx, params) ctx$flat()", "definitely-not-the-current-source-hash", trust = FALSE)
  },
  trusted_source_unparsable = function() {
    rewritten("function(ctx, params) {", digest::digest("function(ctx, params) {", algo = "sha256"), trust = TRUE)
  },
  tier3_user_helper = function() {
    my_helper <- function(ctx) ctx$flat()
    tier3(function(ctx, params) my_helper(ctx))
  },
  tier3_sys_time = function() tier3(function(ctx, params) {
    Sys.time()
    ctx$flat()
  }),
  tier3_do_call = function() tier3(function(ctx, params) {
    do.call("Sys.time", list())
    ctx$flat()
  }),
  tier3_context_attribute = function() tier3(function(ctx, params) {
    attr(ctx, "secret") <- 1
    ctx$flat()
  }),
  tier3_global_assignment = function() {
    counter <- 0L
    tier3(function(ctx, params) {
      counter <<- counter + 1L
      ctx$flat()
    })
  }
)
