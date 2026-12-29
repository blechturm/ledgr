# Public collection adapters for oracle_candidate.R and output-freeze lib.R.
# Usage: sourced by pin_port_all.R <library> <root> <records> <out> [workloads]
# No internal observation seats are installed. Execution paths are retained.
source(file.path(here, "pin_port_v201_strategy.R"))
s4_v201 <- new.env(parent = ns)
s4_v201$availability_v201_fold_fixture <- availability_v201_fold_fixture
s4_v201$availability_v201_fold_strategy <- availability_v201_fold_strategy
pin_bundle_indicators <- function(bundle) unname(ledgr_feature_map(bundle)$indicators)
source(file.path(here, "pin_port_feature_recipes.R"))
load_assignments(file.path(root, "dev/lean_core/parity/loop_workloads_features.R"), keep = c("fe_features", "fe_grid", "fe_strategy"))
fe_public_routes <- function(name) {
  input <- if (name == "fe_bar_native") pin_inputs_fx_bar_native() else pin_inputs_fx_declared()
  db <- file.path(work, paste0(name, ".duckdb"))
  s <- at("snapshot", if (name == "fe_bar_native") ledgr_snapshot_from_df(input$bars, db_path = db, snapshot_id = name) else
    ledgr_snapshot_from_df(input$bars, data.frame(instrument_id = c("AAA", "BBB", "CCC")), db_path = db,
      snapshot_id = name, facts = input$facts, price_basis = "split_adjusted"))
  on.exit(ledgr_snapshot_close(s))
  e <- if (name == "fe_bar_native") port_experiment(s, fe_strategy(), universe = c("AAA", "BBB", "CCC"),
    features = fe_features(), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, date = NULL)) else
    port_experiment(s, fe_strategy(), universe = ledgr_universe_members("u"), features = fe_features(),
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, date = NULL),
      history_policy = ledgr_history_policy(price_carry = 2L, output_carry = 2L))
  grid <- fe_grid()
  pre <- at("precompute", ledgr_precompute_features(e, grid))
  sweep <- function(...) a0_sweep_tables(port_sweep(e, grid, seed = 3L, retain = a0_retain(), ...))
  list(implicit = sweep(), implicit_w2 = sweep(workers = 2L), reuse = sweep(precomputed_features = pre), reuse_w2 = sweep(precomputed_features = pre, workers = 2L))
}

# The seven A0 multi-path recipes, following a0_run_workload in lib.R.
# Mutable restart_once cannot be represented by params: that workload is
# classified not ported rather than dropping its failed/restarted paths.
run_output_freeze <- function(id) {
  w <- a0_workloads[[id]]
  db <- file.path(work, paste0(id, ".duckdb"))
  fx <- at("fixture", w$fixture(db))
  snapshots[[db]] <- fx$snapshot$snapshot_id
  state$snapshot_id <- fx$snapshot$snapshot_id
  on.exit(for (s in c(list(fx$snapshot), fx$close)) ledgr_snapshot_close(s))
  out <- list()
  sweep <- function(...) port_sweep(fx$exp, fx$grid, seed = fx$seed, retain = a0_retain(), ...)
  sw <- sweep()
  if (!identical(id, "failures") && any(sw$status == "FAILED"))
    stop(sprintf("a0: workload %s unexpectedly froze FAILED candidate(s): %s", id,
      paste(as.character(sw$candidate_id[sw$status == "FAILED"]), collapse = ", ")), call. = FALSE)
  out$sweep_w1 <- a0_sweep_tables(sw)
  if ("sweep_w2" %in% w$paths) out$sweep_w2 <- a0_sweep_tables(sweep(workers = 2L))
  if ("sweep_compiled" %in% w$paths) out$sweep_compiled <- a0_sweep_tables(sweep(compiled_accounting_model = "spot_fifo"))
  sink <- a0_new_sink(); run_ids <- character()
  if ("run" %in% w$paths) {
    for (i in seq_len(nrow(sw))) {
      rid <- a0_run_id(id, as.character(sw$candidate_id[[i]]))
      done <- a0_run_or_record(close(port_run(fx$exp, params = sw$params[[i]], feature_params = sw$feature_params[[i]],
        run_id = rid, seed = sw$execution_seed[[i]])), rid, sink)
      if (!identical(id, "failures") && !done) stop(sprintf("a0: workload %s unexpectedly froze FAILED run(s): %s", id, rid), call. = FALSE)
      run_ids <- c(run_ids, rid)
    }
    out$run <- c(public_tables(fx$snapshot, run_ids), list(run_conditions = a0_canon(sink$rows, "run_conditions", "seq")))
    if (identical(id, "dense_dividend_state")) {
      witness <- out$run$ledger_events
      if (!is.data.frame(witness) || !any(witness$source == "corporate_action_cash", na.rm = TRUE) || !any(witness$event_type == "FILL", na.rm = TRUE))
        stop("a0: dense_dividend_state did not exercise dividend cash and declared state", call. = FALSE)
    }
  }
  if ("run_abort" %in% w$paths) {
    rid <- a0_run_id(id, "abort"); sink <- a0_new_sink()
    a0_run_or_record(close(port_run(fx$abort_exp, params = fx$abort_params, run_id = rid)), rid, sink)
    out$run_abort <- c(public_tables(fx$close[[1L]], rid), list(run_conditions = a0_canon(sink$rows, "run_conditions", "seq")))
  }
  out
}
extra <- list(
  fill_heavy_500x1260 = function() {
    db <- build("fill", function(db) ledgr_snapshot_from_df(ws16_fill_heavy_bars(), db_path = db, snapshot_id = "lp_fill"))
    collect(db, "lp_fill", "lp-fill", ws16_fill_heavy_experiment, seed = 20260530L)
  },
  momentum_40x504 = function() {
    db <- build("momentum", function(db) ws16_momentum_snapshot(40L, 504L, db, "lp_momentum"))
    collect(db, "lp_momentum", "lp-momentum", function(s) ws16_momentum_experiment(s, 63L), params = list(lookback = 63L, n = 10L), seed = 1L)
  },
  prep_fixture = function() {
    db <- file.path(work, "prep_fixture.duckdb")
    fx <- at("fixture", lc_prep_fixture(db))
    on.exit(ledgr_snapshot_close(fx$snapshot))
    collect_open(fx$snapshot, db, "lp-prep-fixture", fx$exp, seed = 1L,
      params = utils::modifyList(lc_prep_fixture_params, list(trade = TRUE, lookback = 10L, n = 3L)))
  })
recipes <- c(extra, loop_constructed, loop_witnesses, loop_slice2, loop_slice3, loop_slice4, loop_slice5, loop_overflow)
recipes$fe_bar_native <- function() fe_public_routes("fe_bar_native")
recipes$fe_declared <- function() fe_public_routes("fe_declared")
for (id in intersect(names(a0_workloads), classes$workload[(classes$ported == "yes" | recorded) & classes$step == 4L]))
  recipes[[id]] <- local({ key <- id; function() run_output_freeze(key) })

# Preparation 13: replace the option-to-params repair for these two recipes.
# The fault mechanism is the caller-scoped marker used by seeded_restart_run;
# strategy, params, run ID and seed are unchanged between the two attempts.
pin_restart_strategy <- function() {
  helper <- new.env(parent = ns)
  for (expr in parse(file.path(root, "tests/testthat/helper-workloads.R")))
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("seeded_restart_run")))
      eval(expr, helper)
  strategy_expr <- Filter(function(x) is.call(x) && identical(x[[1L]], as.name("<-")) &&
    identical(x[[2L]], as.name("strategy")), as.list(body(helper$seeded_restart_run)))[[1L]][[3L]]
  eval(strategy_expr, ns)
}
pin_restart_failed <- function(name, positions = NULL, cost_basis = NULL) function() {
  db <- s4_snapshot(name, s4_closes(), NULL)
  snapshot <- ledgr_snapshot_open(db, name, verify = TRUE)
  on.exit(ledgr_snapshot_close(snapshot))
  exp <- s4_exp(pin_restart_strategy(), positions = positions, cost_basis = cost_basis)(snapshot)
  run_id <- paste0("s5-", name)
  first <- withRestarts(collect_open(snapshot, db, run_id, exp, seed = 21L), ledgr.s5_fail = identity)
  second <- collect_open(snapshot, db, run_id, exp, seed = 21L)
  list(attempt1 = first$run, run = second$run)
}
if (!recorded) {
  recipes$s5_restart_plain <- pin_restart_failed("s5_restart_plain")
  recipes$s5_restart_opening <- pin_restart_failed("s5_restart_opening", c(A = 3, B = 1), c(A = 30, B = 44))
}
