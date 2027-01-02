# contracts.md#contract-persistence-run-lifecycle
# Independent reference: metadata operations leave recorded identity/economics intact.

test_that("labels, archives and tags preserve identity and artifacts and archived runs still open", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "metadata")
  on.exit(close(bt), add = TRUE)
  before <- ledgr::ledgr_run_info(snapshot, "metadata")
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(before$tags, NA_character_)
  ledgr::ledgr_run_label(snapshot, "metadata", "baseline")
  expect_identical(ledgr::ledgr_run_info(snapshot, "metadata")$label, "baseline")
  ledgr::ledgr_run_label(snapshot, "metadata", NULL)
  expect_identical(ledgr::ledgr_run_info(snapshot, "metadata")$label, NA_character_)
  ledgr::ledgr_run_tag(snapshot, "metadata", c(" first ", "second", "first"))
  expect_identical(ledgr::ledgr_run_tags(snapshot, "metadata")$tag, c("first", "second"))
  expect_identical(ledgr::ledgr_run_info(snapshot, "metadata")$tags, "first, second")
  ledgr::ledgr_run_untag(snapshot, "metadata", "second")
  expect_identical(ledgr::ledgr_run_tags(snapshot)$tag, "first")
  ledgr::ledgr_run_untag(snapshot, "metadata")
  empty <- ledgr::ledgr_run_tags(snapshot, "metadata")
  expect_identical(empty$tag, character())
  expect_identical(empty$run_id, character())
  ledgr::ledgr_run_archive(snapshot, "metadata", reason = "retain")
  ledgr::ledgr_run_archive(snapshot, "metadata", reason = "retain")
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
  expect_identical(ledgr::ledgr_run_list(snapshot, include_archived = TRUE)$run_id, "metadata")
  reopened <- ledgr::ledgr_run_open(snapshot, "metadata")
  on.exit(close(reopened), add = TRUE)
  expect_identical(ledgr::ledgr_results(reopened, "equity"), equity)
  after <- ledgr::ledgr_run_info(snapshot, "metadata")
  for (field in c("run_id", "snapshot_id", "config_hash", "strategy_source_hash", "strategy_params_hash", "risk_chain_hash")) {
    expect_identical(after[[field]], before[[field]], info = field)
  }
  expect_error(ledgr::ledgr_run_tag(snapshot, "metadata", "bad,tag"), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_run_tag(snapshot, "metadata", ""), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_run_untag(snapshot, "metadata", character()), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_run_tags(snapshot, "absent"), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_label(snapshot, "absent", "label"), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_open(snapshot, "absent"), class = "ledgr_run_not_found")
})

test_that("failed runs report their original error and cannot open as completed handles", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("original failure"),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "failed"), "original failure")
  expect_identical(ledgr::ledgr_run_info(snapshot, "failed")$status, "FAILED")
  expect_error(ledgr::ledgr_run_open(snapshot, "failed"), class = "ledgr_run_not_complete")
})

test_that("embedded registration drops both paths and preserves each declared parameter shape", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), snapshot_id = "study")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  cases <- list(scalar = 1, pair = list(1, 2), mixed = list(1L, 2.1),
                single = list(1L), named = list(a = 1L), nested = list(a = list(1L, 2L)))
  for (value in cases) {
    bt <- ledgr::ledgr_run(exp, params = list(p = value))
    row <- store_rows(bt$db_path, "SELECT * FROM runs WHERE run_id = ?", list(bt$run_id))
    cfg <- local({
      con <- DBI::dbConnect(duckdb::duckdb(), bt$db_path, read_only = TRUE)
      on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
      stored_record(con, bt$run_id)
    })
    expect_false("db_path" %in% names(cfg))
    expect_false("snapshot_db_path" %in% names(cfg$data))
    expect_identical(row$snapshot_id, "study")
    expect_identical(row$snapshot_hash, exp$snapshot_hash)
    expect_identical(row$snapshot_source, "embedded")
    expect_identical(row$snapshot_locator, NA_character_)
    expect_identical(row$config_hash, ledgr:::config_hash(bt$config))
    again <- ledgr::ledgr_run(exp, params = list(p = value))
    expect_identical(again$run_id, bt$run_id)
    reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
    expect_identical(ledgr::ledgr_results(reopened, "equity")$equity, c(1000, 1000, 1001))
    close(reopened)
    close(again)
    close(bt)
  }
})

test_that("a conflict never changes an unfinished attempt and a failed proof never starts another", {
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, run_id = "repeat"))
  con <- ledgr:::get_connection(s)
  DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING'")
  context <- stored_record(con, "repeat", "context")
  stored_record(con, "repeat", "context", ledgr:::ledgr_metric_context_record(ledgr::ledgr_metric_crypto()))
  damaged <- DBI::dbReadTable(con, "runs")
  expect_error(ledgr::ledgr_run(exp, run_id = "repeat"), class = "ledgr_invalid_metric_context")
  expect_identical(DBI::dbReadTable(con, "runs"), damaged)
  stored_record(con, "repeat", "context", context)
  DBI::dbExecute(con, "UPDATE snapshots SET snapshot_hash = 'other'")
  before <- DBI::dbReadTable(con, "runs")
  evidence <- DBI::dbReadTable(con, "ledger_events")
  other <- exp
  other$snapshot$snapshot_id <- "different"
  expect_error(ledgr::ledgr_run(other, run_id = "repeat"), class = "ledgr_run_hash_mismatch")
  expect_error(ledgr::ledgr_run(exp, run_id = "repeat", seed = 4), class = "ledgr_run_hash_mismatch")
  other <- exp
  other$metric_context <- ledgr::ledgr_metric_crypto()
  expect_error(ledgr::ledgr_run(other, run_id = "repeat"), class = "ledgr_run_hash_mismatch")
  expect_error(ledgr::ledgr_run(exp, run_id = "fresh"), class = "ledgr_run_snapshot_mismatch")
  expect_identical(DBI::dbReadTable(con, "runs"), before)
  expect_error(ledgr::ledgr_run(exp, run_id = "repeat"), class = "ledgr_run_snapshot_mismatch")
  ledgr::ledgr_snapshot_close(s)
  expect_identical(store_rows(s$db_path, "SELECT status FROM runs")$status, "FAILED")
  expect_identical(store_rows(s$db_path, "SELECT * FROM ledger_events"), evidence)
})

test_that("a split terminal repeat uses only its recorded calendar and preserves all terminal evidence", {
  s <- availability_snapshot(list(AAA = c(10, 11, NA_real_, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "local", params = list(x = c(b = 2L, a = 1L)),
                         feature_params = list(unused = list(NULL, NA)))
  cfg <- bt$config
  close(bt)
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  ledgr::ledgr_snapshot_close(s)
  source <- s$db_path
  cfg$data$snapshot_db_path <- source
  cfg$db_path <- tempfile(fileext = ".duckdb")
  invoke <- function(path = source) {
    ledgr:::ledgr_run_config(cfg, run_id = "separate",
      history_substrate = substrate, snapshot_source = path)
  }
  expect_error(invoke(NULL), class = "ledgr_invalid_config")
  expect_error(invoke(cfg$db_path), class = "ledgr_invalid_config")
  expect_error(invoke(""), class = "ledgr_invalid_config")
  invoke()
  tables <- c("runs", "ledger_events", "run_completion", "run_provenance", "run_telemetry",
              "run_diagnostics", "run_diagnostic_summary", "run_diagnostic_coverage", "equity_curve")
  evidence <- function() lapply(tables, function(name) store_rows(cfg$db_path, paste("SELECT * FROM", name)))
  tables <- c(tables, "parameter_owners", "parameter_nodes")
  before <- evidence()
  expect_identical(before[[1]]$status, "INCOMPLETE")
  expect_identical(before[[1]]$snapshot_source, "external")
  expect_identical(before[[1]]$snapshot_locator, normalizePath(source, winslash = "/"))
  invoke()
  locator <- ledgr:::new_ledgr_snapshot(cfg$db_path, s$snapshot_id)
  reopened <- ledgr::ledgr_run_open(locator, "separate")
  expect_identical(reopened$config$params, cfg$params)
  expect_identical(reopened$config$feature_params, cfg$feature_params)
  expect_identical(summary(reopened, what = "completion")$affected_instrument_ids, "AAA")
  close(reopened)
  alternate <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(source, alternate))
  cfg$data$snapshot_db_path <- alternate
  expect_error(invoke(alternate), class = "ledgr_run_hash_mismatch")
  cfg$data$snapshot_db_path <- source
  expect_error(invoke(), "missing", class = "ledgr_snapshot_source_unavailable")
  expect_error(ledgr::ledgr_run_open(locator, "separate"), class = "ledgr_snapshot_source_unavailable")
  expect_identical(ledgr::ledgr_run_list(locator)$affected_instrument_ids[[1L]], "AAA")
  info <- ledgr::ledgr_run_info(locator, "separate")
  expect_identical(info$snapshot_evidence_invalid, NA)
  expect_identical(info$snapshot_hash, before[[1]]$snapshot_hash)
  expect_identical(ledgr::ledgr_results(reopened, "equity")$equity, c(1010, 1011))
  expect_identical(attr(ledgr::ledgr_compute_metrics(reopened), "withheld"),
    c("annualized_return", "volatility", "sharpe_ratio"))
  expect_identical(evidence(), before)
  expect_true(file.rename(alternate, source))
  invoke()
  expect_identical(evidence(), before)
})

test_that("a proof interrupt invalidates warm trust and fails only a matching unfinished attempt", {
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, run_id = "interrupted"))
  con <- ledgr:::get_connection(s)
  DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING'")
  tables <- c("ledger_events", "equity_curve", "run_completion", "run_provenance", "run_telemetry",
              "run_diagnostics", "run_diagnostic_summary", "run_diagnostic_coverage")
  before <- lapply(tables, function(name) DBI::dbReadTable(con, name))
  expect_true(ledgr::ledgr_snapshot_info(s)$verified_in_process)
  testthat::local_mocked_bindings(ledgr_snapshot_hash = function(...) rlang::interrupt(), .package = "ledgr")
  forced <- tryCatch(ledgr:::ledgr_snapshot_ensure_handle(s, force = TRUE), interrupt = identity)
  expect_s3_class(forced, "interrupt")
  expect_false(ledgr::ledgr_snapshot_info(s)$verified_in_process)
  got <- tryCatch(ledgr::ledgr_run(exp, run_id = "interrupted"), interrupt = identity)
  expect_s3_class(got, "interrupt")
  expect_false(ledgr::ledgr_snapshot_info(s)$verified_in_process)
  ledgr::ledgr_snapshot_close(s)
  row <- store_rows(s$db_path, "SELECT status, error_msg FROM runs")
  expect_identical(row$status, "FAILED")
  expect_identical(row$error_msg, "Run interrupted before completion.")
  expect_identical(lapply(tables, function(name) store_rows(s$db_path, paste("SELECT * FROM", name))), before)
})

test_that("a missing split source keeps its literal filename across parent spellings", {
  directory <- tempfile("external snapshot directory ")
  expect_true(dir.create(directory))
  parent <- normalizePath(directory, winslash = "/")
  short <- if (.Platform$OS.type == "windows") utils::shortPathName(parent) else parent
  original <- file.path(parent, "prices.db")
  alias <- file.path(short, "prices.db")
  source <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = 10:12)), db_path = original)
  on.exit(ledgr::ledgr_snapshot_close(source), add = TRUE)
  exp <- ledgr::ledgr_experiment(source, function(ctx, params) c(A = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  cfg <- bt$config
  close(bt)
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  ledgr::ledgr_snapshot_close(source)
  cfg$db_path <- tempfile(fileext = ".duckdb")
  invoke <- function(path, declared = path) {
    cfg$data$snapshot_db_path <- declared
    ledgr:::ledgr_run_config(cfg, run_id = "split", history_substrate = substrate, snapshot_source = path)
  }
  invoke(alias, original)
  header <- function() store_rows(cfg$db_path, "SELECT * FROM runs")
  before <- header()
  expect_identical(before$status, "DONE")
  expect_identical(before$snapshot_locator, original)
  moved <- file.path(parent, "moved.db")
  expect_true(file.rename(original, moved))
  expect_error(invoke(alias, original), "missing", class = "ledgr_snapshot_source_unavailable")
  expect_error(invoke(original, alias), "missing", class = "ledgr_snapshot_source_unavailable")
  expect_error(invoke(moved), class = "ledgr_run_hash_mismatch")
  expect_error(invoke(file.path(short, "other.db")), class = "ledgr_run_hash_mismatch")
  expect_error(invoke(alias, moved), class = "ledgr_invalid_config")
  expect_identical(header(), before)
  expect_true(file.rename(moved, original))
  invoke(original, alias)
  expect_identical(header(), before)
})
