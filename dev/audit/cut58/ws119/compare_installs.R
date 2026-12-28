# Cut 58 WS119 (LDG-3439) acceptance 1: unchanged economics on two installs.
#
#   Rscript compare_installs.R <base lib> <candidate lib> <out dir> <work dir> [--ldg3437]
#
# Runs the same public calls with fixed inputs once per library, each in its
# own process (mode `capture`), then compares the two captures (mode
# `compare`). Identities are compared exactly and one by one; economic tables
# in order on the shared columns other than labels and run_id; selections by
# fold, candidate key, both fingerprints and test run ID. The intended
# differences (the run_id column, M1; the versions record, LDG-3433) are
# asserted on their own. Labels and the label-dependent strategies go to the
# LDG-3437 slot: before LDG-3437 is merged the slot checks that labels and
# label-dependent results equal the base and reports its post-merge
# assertions as PENDING; with --ldg3437 it runs them as gates.
# This is separate from tools/debug-comparison.R, which compares debug off
# and on within one build.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)

# ---- Capture (child process, one library) ----------------------------------
ws119_capture <- function(lib, rds, work) {
  ws119_use_lib(lib)
  source(file.path(ws119_repo(), "dev", "audit", "ws11a", "round3", "probes", "common.R"))
  source(file.path(ws119_repo(), "dev", "audit", "cut58", "ws114", "fixtures.R"))
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)
  cap <- list(meta = list(lib = lib, ledgr = as.character(utils::packageVersion("ledgr")),
                          path = find.package("ledgr")),
              identity = list(), economics = list(), selections = list(), labels = list(),
              intended = list(), label_dependent = list(), stored = list())
  id <- function(name, value) cap$identity[[name]] <<- value
  econ <- function(name, value) cap$economics[[name]] <<- value
  run_tables <- function(prefix, bt) {
    for (w in c("equity", "fills", "trades", "returns")) econ(paste(prefix, w, sep = ":"), ledgr_results(bt, w))
    econ(paste(prefix, "metrics", sep = ":"), ledgr_compute_metrics(bt))
    cap$intended[[paste(prefix, "run_id_columns", sep = ":")]] <<- list(run_id = bt$run_id,
      tables = lapply(stats::setNames(nm = c("equity", "fills", "trades", "availability", "returns")),
                      function(w) {
                        x <- ledgr_results(bt, w)
                        list(names = names(x), run_id = if ("run_id" %in% names(x)) x$run_id else NULL,
                             tibble_names = names(tibble::as_tibble(x)), rows = nrow(x))
                      }))
  }
  run_identity <- function(prefix, s, run_id) {
    ri <- ledgr_run_info(s, run_id)
    for (k in c("snapshot_hash", "config_hash", "strategy_source_hash", "strategy_params_hash",
                "feature_set_hash", "risk_chain_hash", "schedule_hash", "status"))
      id(paste(prefix, k, sep = ":"), ri[[k]])
    cap$intended[[paste(prefix, "versions", sep = ":")]] <<- list(dependency_versions = ri$dependency_versions,
                                                                  schema_version = ri$schema_version)
  }

  # 1. The eight LDG-3427 fixtures, live (the handle ledgr_run() returned) and
  # reopened.
  fixtures <- ws114_build_fixtures(file.path(work, "fixtures"), live = function(name, bt) {
    run_tables(paste("fixture", name, "live", sep = ":"), bt)
  })
  for (fx in fixtures) {
    s <- ledgr_snapshot_open(fx$db_path, fx$snapshot_id)
    bt <- ledgr_run_open(s, fx$run_id)
    run_tables(paste("fixture", fx$name, "reopened", sep = ":"), bt)
    close(bt)
    run_identity(paste("fixture", fx$name, sep = ":"), s, fx$run_id)
    ledgr_snapshot_close(s)
  }

  # 2. Two years of two demo instruments: a TTR-attested run, a generated-label
  # sweep with retention, an author-named sweep, a walk-forward session,
  # promotions from both, and the label-dependent strategies.
  db <- file.path(work, "research.duckdb")
  bars2 <- ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
                             ledgr_demo_bars$ts_utc < ledgr_utc("2020-01-01"), ]
  s <- ledgr_snapshot_from_df(bars2, db_path = db, snapshot_id = "two_years")
  crossing_fn <- function(ctx, params) {
    t <- ctx$flat()
    ok <- is.finite(ctx$fast) & is.finite(ctx$slow)
    t[ok & ctx$fast > ctx$slow] <- params$qty
    t
  }
  features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(20))
  crossing <- ledgr_experiment(s, crossing_fn, features = features, opening = ledgr_opening(10000),
                               cost_model = ledgr_cost_zero())
  crossed <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L)),
                              strategy = data.frame(qty = c(0, 10)))
  named <- ledgr_grid_named(small = list(strategy = list(qty = 5), feature = list(fast_n = 5L)),
                            large = list(strategy = list(qty = 10), feature = list(fast_n = 10L)))
  cap$labels$grid_crossed <- crossed$labels
  cap$labels$grid_named <- named$labels

  ttr_ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    ok <- is.finite(ctx$ttr_sma_5)
    t[ok & ctx$close > ctx$ttr_sma_5] <- 10
    t
  }, features = list(ledgr_ind_ttr("SMA", "close", n = 5)), opening = ledgr_opening(10000),
  cost_model = ledgr_cost_zero())
  bt <- ledgr_run(ttr_ex, run_id = "ttr")
  run_tables("ttr:live", bt)
  close(bt)
  run_identity("ttr", s, "ttr")
  cap$intended[["ttr:feature_ids"]] <- vapply(list(ledgr_ind_ttr("SMA", "close", n = 5)), `[[`, "", "id")

  sweep_view <- function(prefix, sw) {
    rows <- as.data.frame(sw)
    econ(paste(prefix, "rows", sep = ":"), rows)
    id(paste(prefix, "execution_seed", sep = ":"), sw$execution_seed)
    id(paste(prefix, "feature_fingerprints", sep = ":"), sw$feature_fingerprints)
    for (a in c("snapshot_hash", "master_seed", "strategy_hash", "feature_union_hash", "identity_rule_version",
                "candidate_seed_contract", "pulse_seed_contract", "metric_context_hash", "cost_model_hash",
                "risk_chain_hash"))
      id(paste(prefix, a, sep = ":"), attr(sw, a, exact = TRUE))
    r <- tryCatch(ledgr_sweep_returns(sw), error = function(e) NULL)
    if (!is.null(r)) econ(paste(prefix, "retained_returns", sep = ":"), r)
    tr <- tryCatch(ledgr_sweep_trades(sw), error = function(e) NULL)
    if (!is.null(tr)) econ(paste(prefix, "retained_trades", sep = ":"), tr)
    cap$labels[[paste(prefix, "candidate_id", sep = ":")]] <<- sw$candidate_id
    if (!is.null(r)) cap$labels[[paste(prefix, "retained_returns_candidate_id", sep = ":")]] <<- unique(r$candidate_id)
    if (!is.null(tr)) cap$labels[[paste(prefix, "retained_trades_candidate_id", sep = ":")]] <<- unique(tr$candidate_id)
  }
  retain <- ledgr_sweep_retention(returns = "completed", trades = "closed")
  sw <- ledgr_sweep(crossing, crossed, seed = 3L, retain = retain)
  sweep_view("sweep_crossed:live", sw)
  sweep_view("sweep_named:live", ledgr_sweep(crossing, named, seed = 3L, retain = retain))
  saved <- ledgr_sweep_save(sw, s, sweep_id = "crossed")
  sweep_view("sweep_crossed:reopened", ledgr_sweep_open(s, saved))
  subset_saved <- tryCatch(ledgr_sweep_save(sw[sw$candidate_row %in% c(2L, 4L), ], s, sweep_id = "crossed_subset"),
                           error = function(e) e)
  if (inherits(subset_saved, "error")) {
    cap$labels[["sweep_subset:error"]] <- conditionMessage(subset_saved)
  } else {
    sweep_view("sweep_subset:reopened", ledgr_sweep_open(s, subset_saved))
  }

  picked <- ledgr_candidate(sw, which = 2)
  pr <- ledgr_promote(crossing, picked, run_id = "promoted_sweep", note = "ws119")
  pc <- ledgr_promotion_context(pr)
  run_tables("promoted_sweep:live", pr)
  close(pr)
  run_identity("promoted_sweep", s, "promoted_sweep")
  cap$labels[["promotion_sweep:live"]] <- pc$selected_candidate$candidate_id
  cap$labels[["promotion_sweep:by_id"]] <- ledgr_run_promotion_context(crossing, "promoted_sweep")$selected_candidate$candidate_id

  monthly <- ledgr_folds_rolling("2018-01-01", "2019-12-31", train_window = "6 months",
                                 test_window = "2 months", step = "2 months")
  wf_view <- function(prefix, wf, mode) {
    sc <- as.data.frame(wf$scores)
    fo <- as.data.frame(wf$folds)
    econ(paste(prefix, mode, "scores", sep = ":"), sc)
    id(paste(prefix, mode, "session_id", sep = ":"), wf$session_id)
    id(paste(prefix, mode, "fold_ids", sep = ":"), fo$fold_id)
    id(paste(prefix, mode, "candidate_key", sep = ":"), sc$candidate_key)
    id(paste(prefix, mode, "params_hash", sep = ":"), sc$params_hash)
    id(paste(prefix, mode, "feature_params_hash", sep = ":"), sc$feature_params_hash)
    id(paste(prefix, mode, "execution_seed", sep = ":"), sc$execution_seed)
    id(paste(prefix, mode, "test_run_id", sep = ":"), fo$test_run_id)
    train <- sc[sc$window == "train", ]
    key <- match(fo$selected_candidate_key, train$candidate_key)
    cap$selections[[paste(prefix, mode, sep = ":")]] <<- data.frame(
      fold_seq = fo$fold_seq, candidate_key = fo$selected_candidate_key,
      params_hash = train$params_hash[key], feature_params_hash = train$feature_params_hash[key],
      test_run_id = fo$test_run_id, selection_source = fo$selection_source, stringsAsFactors = FALSE)
    sel <- as.data.frame(wf$selected)
    cap$selections[[paste(prefix, mode, "selected", sep = ":")]] <<- sel[setdiff(names(sel), "candidate_id")]
    cap$labels[[paste(prefix, mode, "train_labels", sep = ":")]] <<- unique(sc$candidate_label[sc$window == "train"])
    cap$labels[[paste(prefix, mode, "test_labels", sep = ":")]] <<- unique(sc$candidate_label[sc$window == "test"])
    cap$labels[[paste(prefix, mode, "selected_candidate_id", sep = ":")]] <<- sel$candidate_id
    cap$labels[[paste(prefix, mode, "degradation_selected", sep = ":")]] <<- wf$degradation$selected_candidate
    if (!is.null(wf$candidate_comparison))
      cap$labels[[paste(prefix, mode, "comparison_label", sep = ":")]] <<- wf$candidate_comparison$candidate_label
  }
  wf <- ledgr_walk_forward(crossing, crossed, monthly, ledgr_rule_argmax("sharpe_ratio"), seed = 5L)
  wf_view("wf", wf, "live")
  test_ids <- as.character(wf$folds$test_run_id)
  invisible(lapply(wf$test_runs, close))
  wf_open <- ledgr_walk_forward_open(s, wf$session_id)
  wf_view("wf", wf_open, "reopened")
  cap$labels[["wf:grid"]] <- ledgr_walk_forward_grid(s, wf$session_id)$candidate_label
  for (tid in test_ids[!is.na(test_ids)]) {
    bt <- ledgr_run_open(s, tid)
    run_tables(paste("wf_test", tid, "reopened", sep = ":"), bt)
    close(bt)
    run_identity(paste("wf_test", tid, sep = ":"), s, tid)
  }
  wpick <- ledgr_candidate(wf, fold_seq = 3L)
  wpr <- ledgr_promote(crossing, wpick, run_id = "promoted_wf", note = "ws119")
  cap$labels[["promotion_wf:live"]] <- ledgr_promotion_context(wpr)$selected_candidate$candidate_id
  run_tables("promoted_wf:live", wpr)
  close(wpr)
  run_identity("promoted_wf", s, "promoted_wf")
  cap$labels[["promotion_wf:by_id"]] <- ledgr_run_promotion_context(crossing, "promoted_wf")$selected_candidate$candidate_id

  # 3. Label-dependent strategies (LDG-3437): the position size follows the
  # last character of ctx$run_id.
  label_fn <- function(ctx, params) {
    t <- ctx$flat()
    id <- ctx$run_id
    k <- utf8ToInt(substr(id, nchar(id), nchar(id))) %% 3L
    ok <- is.finite(ctx$fast) & is.finite(ctx$slow)
    t[ok & ctx$fast > ctx$slow] <- params$qty * k
    t
  }
  labelled <- ledgr_experiment(s, label_fn, features = features, opening = ledgr_opening(10000),
                               cost_model = ledgr_cost_zero())
  lsw <- ledgr_sweep(labelled, crossed, seed = 3L)
  cap$label_dependent$sweep <- as.data.frame(lsw)
  lwf <- ledgr_walk_forward(labelled, crossed, monthly, ledgr_rule_argmax("sharpe_ratio"), seed = 5L)
  cap$label_dependent$wf_scores <- as.data.frame(lwf$scores)
  cap$label_dependent$wf_folds <- as.data.frame(lwf$folds)
  cap$label_dependent$wf_selected <- as.data.frame(lwf$selected)
  invisible(lapply(lwf$test_runs, close))
  lpr <- ledgr_promote(labelled, ledgr_candidate(lsw, which = 4), run_id = "label_promoted", note = "ws119")
  cap$label_dependent$promoted_fills <- as.data.frame(ledgr_results(lpr, "fills"))
  cap$label_dependent$promoted_metrics <- ledgr_compute_metrics(lpr)
  close(lpr)
  # S6 inputs (LDG-3437 slot). The expected label of each crossed-grid pair is
  # computed here, independently of ledgr's label code: "c" plus the first
  # seven hex digits of SHA-256 over the XDR v2 body of
  # list("ledgr.candidate_label", 1L, strategy, feature), the hash the LDG-3437
  # witness ("generated labels are c and seven pair-hash digits",
  # tests/testthat/test-native-sweep-inputs.R) uses, applied to the grid's own
  # records. Then each sweep candidate is committed once with that expected
  # label as its run ID, so ctx$run_id carries the label written in; its
  # economics are what the sweep row must show. Same calls on both builds.
  pair_hex <- function(strategy, feature) {
    digest::digest(serialize(list("ledgr.candidate_label", 1L, strategy, feature), NULL, version = 2L)[-(1:14)],
                   algo = "sha256", serialize = FALSE)
  }
  pairs <- lapply(crossed$params, function(p) list(strategy = p$strategy_params, feature = p$feature_params))
  hex <- vapply(pairs, function(p) pair_hex(p$strategy, p$feature), "")
  expected <- paste0("c", substr(hex, 1L, 7L))
  stopifnot(!anyDuplicated(expected))
  cap$label_dependent$grid_pairs <- pairs
  cap$label_dependent$expected_labels <- expected
  cap$label_dependent$written <- lapply(seq_along(expected), function(i) {
    wr <- ledgr_promote(labelled, ledgr_candidate(lsw, which = i), run_id = expected[[i]], note = "ws119 S6")
    on.exit(close(wr))
    eq <- ledgr_results(wr, "equity")
    list(run_id = wr$run_id, candidate_row = i,
         context_candidate_id = ledgr_promotion_context(wr)$selected_candidate$candidate_id,
         metrics = unclass(ledgr_compute_metrics(wr)), final_equity = eq$equity[nrow(eq)],
         n_fills = nrow(ledgr_results(wr, "fills")))
  })
  ledgr_snapshot_close(s)

  # 4. Partial performance (M1 follow-up): the inputs of
  # E:/ledgr-tmp/c58/closeout/repro_partial_sharpe.R. AAA has no bar on
  # session 9, so holding it under ledgr_valuation_stale(0, "refuse") stops
  # INCOMPLETE; its sweep and training rows keep a finite prefix Sharpe ratio
  # and volatility (pre-existing). Cut 58 must neither fix nor worsen this:
  # the values are compared exactly below.
  dates <- as.Date("2025-01-06") + 0:13
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO", knowledge = "assume_effective")
  pbar <- function(id, day, price) data.frame(ts_utc = as.POSIXct(day, tz = "UTC") + 16 * 3600, instrument_id = id,
                                              open = price, high = price, low = price, close = price, volume = 1000)
  aaa <- 100 * cumprod(c(1, rep(c(1.010, 1.012), length.out = 13)))
  bbb <- c(50, 51, 49.5, 51.5, 50.5, 52, 51, 50, 52.5, 51.5, 53, 52, 53.5, 54)
  ps <- ledgr_snapshot_from_df(rbind(pbar("AAA", dates[-9], aaa[-9]), pbar("BBB", dates, bbb)),
                               facts = ledgr_facts(sessions), price_basis = "split_adjusted",
                               db_path = file.path(work, "partial.duckdb"), snapshot_id = "partial")
  pex <- ledgr_experiment(ps, function(ctx, params) {
    targets <- ctx$flat()
    targets[[params$asset]] <- 10
    targets
  }, opening = ledgr_opening(10000), valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
  cost_model = ledgr_cost_zero())
  pgrid <- ledgr_grid_named(complete = list(strategy = list(asset = "BBB")),
                            incomplete = list(strategy = list(asset = "AAA")))
  psw <- ledgr_sweep(pex, pgrid, seed = 1L)
  sweep_view("partial_sweep:live", psw)
  sweep_view("partial_sweep:reopened", ledgr_sweep_open(ps, ledgr_sweep_save(psw, ps, sweep_id = "partial")))
  pbt <- ledgr_run(pex, params = list(asset = "AAA"), run_id = "incomplete-run")
  run_tables("partial_run:live", pbt)
  close(pbt)
  run_identity("partial_run", ps, "incomplete-run")
  pwf <- ledgr_walk_forward(pex, grid = pgrid, folds = ledgr_folds_rolling(dates[1], dates[14] + 1L,
    train_window = "10 days", test_window = "4 days"), selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
  invisible(lapply(pwf$test_runs, close))
  wf_view("partial_wf", pwf, "live")
  cap$m1 <- list(sweep = as.data.frame(psw)[c("candidate_id", "status", "annualized_return", "volatility", "sharpe_ratio")],
                 train = as.data.frame(pwf$scores)[pwf$scores$window == "train" &
                                                     pwf$scores$metric_name %in% c("sharpe_ratio", "volatility", "annualized_return"),
                                                   c("candidate_label", "status", "metric_name", "metric_value")])
  ledgr_snapshot_close(ps)

  # 5. Stored fields the identity note lists, read from a copy.
  copy <- file.path(work, "research-copy.duckdb")
  stopifnot(file.copy(db, copy))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = copy, read_only = TRUE)
  q <- function(sql) DBI::dbGetQuery(con, sql)
  cap$stored$walk_forward_grid <- q("SELECT session_id, member, candidate_label, params_hash, feature_params_hash FROM walk_forward_grid ORDER BY session_id, member")
  cap$stored$walk_forward_sessions <- q("SELECT session_id, snapshot_hash, experiment_hash, param_grid_hash, fold_list_hash, selection_rule_hash, master_seed, grid_count, grid_binding FROM walk_forward_sessions ORDER BY session_id")
  cap$stored$walk_forward_evaluations <- q("SELECT session_id, fold_seq, \"window\", candidate_key, candidate_label FROM walk_forward_evaluations ORDER BY session_id, fold_seq, \"window\", candidate_key")
  cap$stored$sweep_candidates <- q("SELECT s.note, c.candidate_row, c.candidate_id, c.execution_seed FROM sweep_candidates c JOIN sweeps s USING (sweep_id) ORDER BY s.note, c.candidate_row")
  cap$stored$sweep_parameter_map <- q("SELECT s.note, m.map_position, m.candidate_row, m.label, m.strategy_hash, m.feature_hash FROM sweep_parameter_map m JOIN sweeps s USING (sweep_id) ORDER BY s.note, m.map_position")
  cap$stored$sweeps <- q("SELECT note, map_count, map_digest, saved_count, saved_digest, master_seed FROM sweeps ORDER BY note, saved_count")
  cap$stored$run_promotion_members <- q("SELECT run_id, member, candidate_row, strategy_hash, feature_hash, train_candidate_key, test_candidate_key, test_run_id FROM run_promotion_members ORDER BY run_id, member")
  DBI::dbDisconnect(con, shutdown = TRUE)
  saveRDS(cap, rds)
  cat("capture written:", rds, "ledgr", cap$meta$ledgr, "from", cap$meta$path, "\n")
}

# ---- Compare ----------------------------------------------------------------
ws119_compare <- function(base, cand, out_csv, ldg3437 = FALSE) {
  rows <- list()
  note <- function(section, item, status, detail = "") {
    rows[[length(rows) + 1L]] <<- data.frame(section = section, item = item, status = status,
                                             detail = substr(detail, 1L, 300L), stringsAsFactors = FALSE)
  }
  same <- function(a, b) identical(a, b)
  # Identities: exactly and one by one.
  for (k in union(names(base$identity), names(cand$identity))) {
    if (!k %in% names(base$identity) || !k %in% names(cand$identity)) {
      note("identity", k, "FAIL", "present on one build only")
    } else {
      note("identity", k, if (same(base$identity[[k]], cand$identity[[k]])) "PASS" else "FAIL",
           if (!same(base$identity[[k]], cand$identity[[k]])) paste(utils::head(format(base$identity[[k]]), 2),
                                                                    "->", utils::head(format(cand$identity[[k]]), 2), collapse = " ") else "")
    }
  }
  # Economic tables: in order on shared columns other than labels and run_id.
  label_cols <- c("candidate_id", "candidate_label", "label", "selected_candidate", "run_id", "sweep_id")
  generated <- c("t_engine", "t_results", "t_fills_extract")
  for (k in union(names(base$economics), names(cand$economics))) {
    b <- base$economics[[k]]
    c <- cand$economics[[k]]
    if (is.null(b) || is.null(c)) { note("economics", k, "FAIL", "present on one build only"); next }
    if (inherits(b, "ledgr_metrics")) {
      note("economics", k, if (same(b, c)) "PASS" else "FAIL", "metric values with attributes")
      next
    }
    b <- as.data.frame(b, stringsAsFactors = FALSE)
    c <- as.data.frame(c, stringsAsFactors = FALSE)
    shared <- setdiff(intersect(names(b), names(c)), c(label_cols, generated))
    differ <- shared[!vapply(shared, function(col) same(b[[col]], c[[col]]), logical(1))]
    only <- setdiff(union(names(b), names(c)), c(shared, label_cols, generated))
    status <- if (nrow(b) != nrow(c) || length(differ)) "FAIL" else "PASS"
    note("economics", k, status, paste0(nrow(b), " rows, ", length(shared), " shared columns",
                                        if (length(differ)) paste0("; differ: ", paste(differ, collapse = ", ")) else "",
                                        if (length(only)) paste0("; on one build only: ", paste(only, collapse = ", ")) else ""))
  }
  # M1 follow-up: metric parity on the partial-performance fixture, including
  # the INCOMPLETE candidate's finite prefix Sharpe ratio and volatility.
  bm <- base$m1
  cm <- cand$m1
  inc_b <- bm$sweep[bm$sweep$status == "INCOMPLETE", ]
  inc_c <- cm$sweep[cm$sweep$status == "INCOMPLETE", ]
  note("M1 parity", "INCOMPLETE sweep candidate: volatility and sharpe_ratio identical on base and candidate",
       if (nrow(inc_b) == 1L && identical(inc_b, inc_c)) "PASS" else "FAIL",
       sprintf("base vol %s sharpe %s; candidate vol %s sharpe %s", inc_b$volatility, inc_b$sharpe_ratio,
               inc_c$volatility, inc_c$sharpe_ratio))
  note("M1 parity", "INCOMPLETE sweep candidate keeps finite prefix values on both (pre-existing, not fixed by Cut 58)",
       if (all(is.finite(c(inc_b$volatility, inc_b$sharpe_ratio, inc_c$volatility, inc_c$sharpe_ratio))) &&
           is.na(inc_b$annualized_return) && is.na(inc_c$annualized_return)) "INFO" else "FAIL",
       "annualized_return NA; volatility and sharpe_ratio finite")
  note("M1 parity", "walk-forward training rows (incl. the INCOMPLETE candidate) identical on base and candidate",
       if (identical(bm$train, cm$train)) "PASS" else "FAIL",
       paste(cm$train$candidate_label, cm$train$status, cm$train$metric_name, signif(cm$train$metric_value, 6), collapse = "; "))
  # Comparator self-test: one changed cell in a copy must fail.
  probe <- as.data.frame(cand$economics[["fixture:quickstart:live:fills"]])
  planted <- probe
  planted$qty[1] <- planted$qty[1] + 1
  note("self-test", "a planted change in one fill quantity is detected",
       if (!same(probe$qty, planted$qty) && same(probe$qty, as.data.frame(cand$economics[["fixture:quickstart:live:fills"]])$qty)) "PASS" else "FAIL")
  # Selections: by fold, candidate key, both fingerprints and test run ID.
  for (k in union(names(base$selections), names(cand$selections))) {
    note("selection", k, if (same(base$selections[[k]], cand$selections[[k]])) "PASS" else "FAIL")
  }
  # Intended difference 1 (M1): run_id first on five tables, equal to the run's ID.
  run_keys <- grep(":run_id_columns$", names(cand$intended), value = TRUE)
  m1 <- vapply(run_keys, function(k) {
    x <- cand$intended[[k]]
    all(vapply(x$tables, function(t) identical(t$names[1], "run_id") && identical(t$tibble_names[1], "run_id") &&
                 is.character(t$run_id) && length(t$run_id) == t$rows && all(t$run_id == x$run_id), logical(1)))
  }, logical(1))
  base_m1 <- vapply(run_keys, function(k) {
    x <- base$intended[[k]]
    !is.null(x) && !any(vapply(x$tables[c("equity", "fills", "trades", "availability", "returns")],
                               function(t) "run_id" %in% t$names, logical(1)))
  }, logical(1))
  note("intended", "M1 run_id first on equity, fills, trades, availability, returns (candidate)",
       if (all(m1)) "PASS" else "FAIL", paste(sum(m1), "of", length(m1), "runs; failing:",
                                              paste(names(m1)[!m1], collapse = ", ")))
  note("intended", "M1 base tables carry no run_id (the difference is real)",
       if (all(base_m1)) "PASS" else "FAIL", paste(sum(base_m1), "of", length(base_m1), "runs"))
  zero_rows <- unlist(lapply(run_keys, function(k) vapply(cand$intended[[k]]$tables, `[[`, 1L, "rows")))
  note("intended", "M1 includes zero-row tables", if (any(zero_rows == 0L)) "PASS" else "INFO",
       paste(sum(zero_rows == 0L), "zero-row tables among", length(zero_rows)))
  # Intended difference 2 (LDG-3433): the versions record.
  ver_keys <- grep(":versions$", names(cand$intended), value = TRUE)
  engine <- c("collapse", "duckdb", "DBI", "digest", "tibble")
  ttr_imports <- function(lib_hint) {
    dcf <- read.dcf(file.path(find.package("TTR", lib.loc = ws119_floor_lib), "DESCRIPTION"), fields = c("Version", "Imports"))
    list(version = unname(dcf[1, "Version"]),
         imports = trimws(sub("\\(.*", "", strsplit(dcf[1, "Imports"], ",", fixed = TRUE)[[1]])))
  }
  ttr <- ttr_imports()
  for (k in ver_keys) {
    bv <- base$intended[[k]]$dependency_versions
    cv <- cand$intended[[k]]$dependency_versions
    ok <- identical(names(cv), c("R", "ledgr", "engine", "providers")) &&
      identical(cv$R, bv$R) && identical(cv$ledgr, bv$ledgr) &&
      identical(names(cv$engine), engine) && identical(unlist(cv$engine), unlist(bv[engine]))
    is_ttr <- identical(k, "ttr:versions")
    prov_ok <- if (is_ttr) {
      p <- cv$providers$TTR
      identical(names(cv$providers), "TTR") && identical(p$version, ttr$version) &&
        identical(p$version, bv$TTR) && identical(names(p$imports), ttr$imports) &&
        identical(unname(p$definition_ids), cand$intended[["ttr:feature_ids"]])
    } else identical(cv$providers, list())
    note("intended", paste("LDG-3433 versions record", k), if (ok && prov_ok) "PASS" else "FAIL",
         paste0("groups: ", paste(names(cv), collapse = ","), "; providers: ",
                paste(names(cv$providers), collapse = ",") , "; base fields: ", paste(names(bv), collapse = ",")))
    note("intended", paste("LDG-3433 schema", k),
         if (identical(base$intended[[k]]$schema_version, 135L) && identical(cand$intended[[k]]$schema_version, 136L)) "PASS" else "FAIL",
         paste(base$intended[[k]]$schema_version, "->", cand$intended[[k]]$schema_version))
  }
  # Stored fields that carry no label: unchanged.
  sb <- base$stored
  sc <- cand$stored
  keep_cols <- function(x, drop) x[setdiff(names(x), drop)]
  note("identity", "stored walk_forward_sessions without grid_binding",
       if (same(keep_cols(sb$walk_forward_sessions, "grid_binding"), keep_cols(sc$walk_forward_sessions, "grid_binding"))) "PASS" else "FAIL",
       "session grid hash (param_grid_hash), experiment, fold list, rule hashes and seed")
  note("identity", "stored walk_forward_grid fingerprints",
       if (same(keep_cols(sb$walk_forward_grid, "candidate_label"), keep_cols(sc$walk_forward_grid, "candidate_label"))) "PASS" else "FAIL")
  note("identity", "stored sweep_parameter_map fingerprints",
       if (same(keep_cols(sb$sweep_parameter_map, "label"), keep_cols(sc$sweep_parameter_map, "label"))) "PASS" else "FAIL")
  note("identity", "stored promotion members",
       if (same(sb$run_promotion_members, sc$run_promotion_members)) "PASS" else "FAIL")

  # ---- LDG-3437 slot --------------------------------------------------------
  # Before LDG-3437 lands: labels and label-dependent results equal the base.
  # After it lands (--ldg3437), this block must assert, from the cut's
  # identity note and the LDG-3437 acceptance:
  #  S1 every generated label is "c" plus 7 hex characters of its pair hash,
  #     longer only where two pairs (or a pair and an authored name) collide
  #     in one grid; the same pair has the same label in every grid;
  #  S2 author-named grids keep their names (grid_named, sweep_named);
  #  S3 one mapping old label -> new label, keyed by both fingerprints, holds
  #     in every public view: sweep candidate_id (live, reopened, saved
  #     subset), retained sweep returns and trades, training labels in the
  #     joined wf$scores, live and reopened wf$selected$candidate_id,
  #     degradation, comparison candidate_label, promotion context
  #     candidate_id (live and by ID) and the walk-forward grid;
  #  S4 the same mapping holds in every stored field: walk_forward_grid
  #     members, walk_forward_evaluations.candidate_label,
  #     sweep_candidates.candidate_id, sweep_parameter_map.label, the saved
  #     sweep membership digests and the grid binding (both changed and
  #     verified by reopening), while param_grid_hash is unchanged;
  #  S5 test-role rows keep the unchanged test run ID as their label;
  #  S6 label-dependent strategies differ only as expected: in the sweep each
  #     candidate's targets follow the last character of its new label (its
  #     economics equal a run with that label hard-coded), the promoted run
  #     sees its own run ID (economics equal to base), and in the
  #     walk-forward the selection and test run follow the new labels as
  #     computed independently from the training scores.
  slot <- function(item, status, detail = "") note("LDG-3437 slot", item, status, detail)
  generated_views <- grep("^(grid_crossed|sweep_crossed|sweep_subset|wf:|promotion_)", names(cand$labels), value = TRUE)
  generated_views <- setdiff(generated_views, grep("test_labels$", generated_views, value = TRUE))
  if (!ldg3437) {
    for (k in union(names(base$labels), names(cand$labels))) {
      if (grepl("comparison_label$", k)) { slot(k, "INFO", "candidate only (LDG-3430)"); next }
      slot(paste("unchanged before LDG-3437:", k), if (same(base$labels[[k]], cand$labels[[k]])) "PASS" else "FAIL")
    }
    for (k in names(base$label_dependent)) {
      b <- base$label_dependent[[k]]
      c <- cand$label_dependent[[k]]
      if (is.data.frame(b)) {
        b <- b[setdiff(names(b), c("t_engine", "t_results", "t_fills_extract", "run_id"))]
        c <- c[names(b)]
      }
      slot(paste("label-dependent unchanged before LDG-3437:", k), if (same(b, c)) "PASS" else "FAIL")
    }
    stored_labels <- list(
      "walk_forward_grid.candidate_label" = function(x) x$walk_forward_grid$candidate_label,
      "walk_forward_evaluations.candidate_label" = function(x) x$walk_forward_evaluations$candidate_label,
      "sweep_candidates.candidate_id" = function(x) x$sweep_candidates$candidate_id,
      "sweep_parameter_map.label" = function(x) x$sweep_parameter_map$label,
      "sweeps membership digests" = function(x) x$sweeps[c("note", "map_digest", "saved_digest")],
      "walk_forward_sessions.grid_binding" = function(x) x$walk_forward_sessions$grid_binding)
    for (k in names(stored_labels))
      slot(paste("stored unchanged before LDG-3437:", k),
           if (same(stored_labels[[k]](sb), stored_labels[[k]](sc))) "PASS" else "FAIL")
    for (s in c("S1 label form", "S2 authored names kept", "S3 one mapping in every public view",
                "S4 one mapping in every stored field; grid hash unchanged", "S5 test rows keep test run ID",
                "S6 label-dependent strategies differ only as expected"))
      slot(s, "PENDING", "runs with --ldg3437 after LDG-3437 is merged")
  } else {
    pattern_ok <- vapply(generated_views, function(k) {
      v <- cand$labels[[k]]
      all(grepl("^c[0-9a-f]{7,}$", v))
    }, logical(1))
    slot("S1 label form", if (all(pattern_ok)) "PASS" else "FAIL",
         paste("views failing:", paste(names(pattern_ok)[!pattern_ok], collapse = ", ")))
    # The crossed grid's four pairs share no seven-digit prefix, so each label
    # is exactly "c" plus seven digits of its independently computed pair hash.
    expected <- cand$label_dependent$expected_labels
    slot("S1 crossed-grid labels equal the independently computed pair-hash labels",
         if (length(expected) == 4L && identical(cand$labels$grid_crossed, expected) &&
             identical(base$label_dependent$expected_labels, expected)) "PASS" else "FAIL",
         paste(cand$labels$grid_crossed, "expected", expected, collapse = "; "))
    slot("S2 authored names kept", if (same(base$labels$grid_named, cand$labels$grid_named) &&
                                          same(base$labels[["sweep_named:live:candidate_id"]], cand$labels[["sweep_named:live:candidate_id"]])) "PASS" else "FAIL")
    map <- stats::setNames(cand$labels$grid_crossed, base$labels$grid_crossed)
    mapped <- vapply(generated_views, function(k) {
      b <- base$labels[[k]]
      c <- cand$labels[[k]]
      # The comparison is new: its labels must be the session's own new
      # training labels.
      if (grepl("comparison_label$", k)) return(length(c) > 0L && all(c %in% cand$labels[[sub("comparison_label$", "train_labels", k)]]) &&
                                                  all(c %in% unname(map)))
      !is.null(b) && length(b) == length(c) && all(unname(map[b]) == c)
    }, logical(1))
    slot("S3 one mapping in every public view", if (all(mapped)) "PASS" else "FAIL",
         paste("views failing:", paste(names(mapped)[!mapped], collapse = ", ")))
    stored_ok <- c(
      grid = all(unname(map[sb$walk_forward_grid$candidate_label]) == sc$walk_forward_grid$candidate_label),
      sweep_candidates = all(ifelse(sb$sweep_candidates$candidate_id %in% names(map),
                                    unname(map[sb$sweep_candidates$candidate_id]),
                                    sb$sweep_candidates$candidate_id) == sc$sweep_candidates$candidate_id),
      map = all(ifelse(sb$sweep_parameter_map$label %in% names(map), unname(map[sb$sweep_parameter_map$label]),
                       sb$sweep_parameter_map$label) == sc$sweep_parameter_map$label),
      digests_changed = !identical(sb$sweeps$map_digest, sc$sweeps$map_digest),
      binding_changed = !identical(sb$walk_forward_sessions$grid_binding, sc$walk_forward_sessions$grid_binding),
      grid_hash_same = identical(sb$walk_forward_sessions$param_grid_hash, sc$walk_forward_sessions$param_grid_hash))
    slot("S4 one mapping in every stored field; grid hash unchanged", if (all(stored_ok)) "PASS" else "FAIL",
         paste(names(stored_ok)[!stored_ok], collapse = ", "))
    test_ok <- same(base$labels[["wf:live:test_labels"]], cand$labels[["wf:live:test_labels"]]) &&
      same(base$labels[["wf:reopened:test_labels"]], cand$labels[["wf:reopened:test_labels"]])
    slot("S5 test rows keep test run ID", if (test_ok) "PASS" else "FAIL")
    ws119_slot_s6(base, cand, slot)
  }
  out <- do.call(rbind, rows)
  ws119_write_csv(out, out_csv)
  cat(sprintf("%s: %d checks, %d FAIL, %d PENDING\n", out_csv, nrow(out), sum(out$status == "FAIL"),
              sum(out$status == "PENDING")))
  invisible(out)
}

# ---- S6 (LDG-3437 slot, --ldg3437) ------------------------------------------
# The label-dependent strategy holds qty * k shares when the fast average is
# above the slow one, k being the code point of the last character of
# ctx$run_id modulo 3. In the sweep and in walk-forward training ctx$run_id is
# the candidate label; a committed run (promotion, test run) sees its run ID.
# Expected labels come from the capture's independent pair-hash computation.
ws119_slot_s6 <- function(base, cand, slot) {
  bl <- base$label_dependent
  cl <- cand$label_dependent
  k_of <- function(id) vapply(id, function(x) utf8ToInt(substr(x, nchar(x), nchar(x))) %% 3L, 1L, USE.NAMES = FALSE)
  num_same <- function(a, b) identical(as.numeric(a), as.numeric(b))
  expected <- cl$expected_labels
  qty <- vapply(cl$grid_pairs, function(p) as.numeric(p$strategy$qty), 0)
  by_row <- function(x) x[order(x$candidate_row), , drop = FALSE]
  sc <- by_row(cl$sweep)
  sb <- by_row(bl$sweep)
  metric_cols <- c("final_equity", "total_return", "annualized_return", "volatility", "sharpe_ratio",
                   "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market")
  k_new <- k_of(expected)
  k_old <- k_of(sb$candidate_id)
  eff_new <- qty * k_new
  eff_old <- qty * k_old

  # S6a: the sweep's ctx$run_id labels are the independently computed ones.
  slot("S6a sweep candidates carry the independently computed labels",
       if (identical(sc$candidate_id, expected) && identical(sc$candidate_row, seq_along(expected))) "PASS" else "FAIL",
       paste(sc$candidate_id, collapse = ", "))

  # S6b: each sweep row's economics equal the run with its label written in
  # (the expected label as run ID, so ctx$run_id is that label).
  b_rows <- vapply(seq_along(expected), function(i) {
    w <- cl$written[[i]]
    run_vals <- c(list(final_equity = w$final_equity), w$metrics)
    cols <- intersect(intersect(metric_cols, names(run_vals)), names(sc))
    differ <- cols[!vapply(cols, function(nm) num_same(sc[[nm]][[i]], run_vals[[nm]]), logical(1))]
    ok <- identical(w$run_id, expected[[i]]) && identical(w$candidate_row, i) &&
      identical(w$context_candidate_id, expected[[i]]) &&
      all(c("final_equity", "sharpe_ratio", "n_trades") %in% cols) && !length(differ)
    sprintf("%s|%s: %d metrics compared%s, final equity %s", if (ok) "ok" else "BAD", expected[[i]], length(cols),
            if (length(differ)) paste0(", differ: ", paste(differ, collapse = ",")) else "", format(w$final_equity, nsmall = 2))
  }, "")
  slot("S6b sweep economics equal a committed run with the expected label as its run ID",
       if (all(startsWith(b_rows, "ok|"))) "PASS" else "FAIL", paste(sub("^(ok|BAD)\\|", "", b_rows), collapse = "; "))

  # S6c: targets follow the last character of the new label. A candidate whose
  # position size (qty * k) is unchanged from the base label keeps the base
  # economics; one whose size changed differs; size zero never trades.
  c_rows <- vapply(seq_along(expected), function(i) {
    same_econ <- all(vapply(metric_cols, function(nm) num_same(sc[[nm]][[i]], sb[[nm]][[i]]), logical(1)))
    ok <- if (eff_new[[i]] == eff_old[[i]]) same_econ else !num_same(sc$final_equity[[i]], sb$final_equity[[i]])
    if (eff_new[[i]] == 0) ok <- ok && sc$n_trades[[i]] == 0L && num_same(sc$final_equity[[i]], 10000)
    sprintf("%s|row %d qty %g: base '%s' k=%d -> '%s' k=%d, size %g -> %g, economics %s", if (ok) "ok" else "BAD", i,
            qty[[i]], substring(sb$candidate_id[[i]], nchar(sb$candidate_id[[i]])), k_old[[i]], expected[[i]], k_new[[i]],
            eff_old[[i]], eff_new[[i]], if (same_econ) "equal to base" else "differ from base")
  }, "")
  slot("S6c sweep targets follow the last character of the new label (vs base)",
       if (all(startsWith(c_rows, "ok|"))) "PASS" else "FAIL", paste(sub("^(ok|BAD)\\|", "", c_rows), collapse = "; "))

  # S6d: the promoted run sees its own run ID, so its economics equal the base.
  fb <- bl$promoted_fills
  fc <- cl$promoted_fills
  cols <- setdiff(names(fc), "run_id")
  # Column by column: subsetting a data frame drops its ledgr_result_type
  # attribute, which is compared on its own.
  fills_same <- identical(names(fb), cols) && nrow(fb) == nrow(fc) &&
    all(vapply(cols, function(n) identical(fb[[n]], fc[[n]]), logical(1))) &&
    identical(attr(fb, "ledgr_result_type"), attr(fc, "ledgr_result_type"))
  slot("S6d promoted run sees its own run ID: fills and metrics equal the base",
       if (fills_same && identical(bl$promoted_metrics, cl$promoted_metrics)) "PASS" else "FAIL",
       sprintf("%d fills; run_id first on the candidate only", nrow(fc)))

  # S6e-h: walk-forward. Pair keys from the sweep rows' provenance.
  pair_key <- function(ph, fh) paste(ph, fh)
  prov <- function(x, f) vapply(x$provenance, `[[`, "", f)
  label_of <- stats::setNames(expected, pair_key(prov(sc, "params_hash"), prov(sc, "feature_params_hash")))
  row_of <- stats::setNames(seq_along(expected), names(label_of))
  ws <- cl$wf_scores
  wb <- bl$wf_scores
  fo <- cl$wf_folds
  fob <- bl$wf_folds
  tr <- ws[ws$window == "train", ]
  tr_key <- pair_key(tr$params_hash, tr$feature_params_hash)
  slot("S6e walk-forward training rows carry the independently computed labels",
       if (all(tr_key %in% names(label_of)) && identical(unname(label_of[tr_key]), tr$candidate_label)) "PASS" else "FAIL",
       paste(sort(unique(tr$candidate_label)), collapse = ", "))

  # Selection recomputed from the recorded training scores: argmax of the
  # rule's metric over DONE candidates with a finite value, per fold.
  sel <- tr[tr$metric_name == "sharpe_ratio", ]
  e_rows <- vapply(seq_len(nrow(fo)), function(j) {
    f <- fo$fold_seq[[j]]
    x <- sel[sel$fold_seq == f, ]
    elig <- x$status == "DONE" & is.finite(x$metric_value)
    winners <- if (any(elig)) x$candidate_key[elig & x$metric_value == max(x$metric_value[elig])] else character()
    exp_key <- if (length(winners) == 1L) winners else NA_character_
    ok <- if (any(elig)) identical(fo$selection_source[[j]], "train") && identical(fo$selected_candidate_key[[j]], exp_key) else
      !identical(fo$selection_source[[j]], "train")
    win_lab <- if (is.na(exp_key)) "none" else unique(x$candidate_label[x$candidate_key == exp_key])
    sprintf("%s|fold %d: %d eligible, expected %s, recorded %s (%s)", if (ok) "ok" else "BAD", f, sum(elig), win_lab,
            fo$selection_source[[j]], if (identical(fo$selected_candidate_key[[j]], exp_key)) "same key" else "other key")
  }, "")
  slot("S6f walk-forward selection follows the training scores of the new labels (recomputed independently)",
       if (all(startsWith(e_rows, "ok|"))) "PASS" else "FAIL", paste(sub("^(ok|BAD)\\|", "", e_rows), collapse = "; "))

  # The test run carries the selected pair's settings, is labelled by its own
  # run ID, and the selected view names the selected label.
  te <- ws[ws$window == "test", ]
  st <- cl$wf_selected
  t_ok <- vapply(seq_len(nrow(fo)), function(j) {
    f <- fo$fold_seq[[j]]
    key <- fo$selected_candidate_key[[j]]
    pick <- tr[tr$fold_seq == f & tr$candidate_key == key, ][1L, ]
    tst <- te[te$fold_seq == f, ]
    srow <- st[st$fold_seq == f, ]
    nrow(tst) > 0L && all(tst$params_hash == pick$params_hash) && all(tst$feature_params_hash == pick$feature_params_hash) &&
      all(tst$candidate_label == fo$test_run_id[[j]]) && identical(srow$candidate_key, key) &&
      identical(srow$candidate_id, unname(label_of[pair_key(pick$params_hash, pick$feature_params_hash)])) &&
      identical(as.character(srow$test_run_id), as.character(fo$test_run_id[[j]]))
  }, logical(1))
  slot("S6g walk-forward test run carries the selected settings and its own run ID; selected view names the new label",
       if (all(t_ok)) "PASS" else "FAIL", paste(sum(t_ok), "of", length(t_ok), "folds"))

  # Against the base: training rows of a pair whose size is unchanged keep the
  # base values; a pair of size zero never trades; a fold whose selected key
  # is unchanged keeps the base test run ID and test values.
  key_cols <- c("fold_seq", "window", "candidate_key", "metric_name")
  val_cols <- c("metric_value", "n_trades", "status")
  m <- merge(tr, wb[wb$window == "train", ], by = key_cols, suffixes = c(".c", ".b"))
  i_of <- row_of[pair_key(m$params_hash.c, m$feature_params_hash.c)]
  same_size <- eff_new[i_of] == eff_old[i_of]
  tr_same <- vapply(seq_len(nrow(m)), function(r) all(vapply(val_cols, function(v)
    identical(m[[paste0(v, ".c")]][[r]], m[[paste0(v, ".b")]][[r]]), logical(1))), logical(1))
  zero_ok <- all(m$n_trades.c[eff_new[i_of] == 0] == 0L)
  same_sel <- fo$selected_candidate_key == fob$selected_candidate_key[match(fo$fold_seq, fob$fold_seq)]
  tm <- merge(te, wb[wb$window == "test", ], by = c("fold_seq", "window", "metric_name"), suffixes = c(".c", ".b"))
  tm_same <- vapply(seq_len(nrow(tm)), function(r) all(vapply(c(val_cols, "candidate_label"), function(v)
    identical(tm[[paste0(v, ".c")]][[r]], tm[[paste0(v, ".b")]][[r]]), logical(1))), logical(1))
  tm_sel <- tm$fold_seq %in% fo$fold_seq[same_sel]
  same_test_id <- identical(fo$test_run_id[same_sel], fob$test_run_id[match(fo$fold_seq, fob$fold_seq)][same_sel])
  ok <- nrow(m) == nrow(tr) && all(tr_same[same_size]) && zero_ok && all(tm_same[tm_sel]) && same_test_id
  slot("S6h walk-forward differs from the base only as the labels predict",
       if (ok) "PASS" else "FAIL",
       sprintf(paste("training rows: %d of %d with unchanged size equal the base, %d with changed size (%d of them differ);",
                     "size-zero pairs never trade: %s; folds with the base's selected key: %d of %d, their test rows equal the base: %s;",
                     "their test run IDs equal the base: %s"),
               sum(tr_same[same_size]), sum(same_size), sum(!same_size), sum(!tr_same[!same_size]), zero_ok,
               sum(same_sel), length(same_sel), all(tm_same[tm_sel]), same_test_id))
}

# ---- Driver -----------------------------------------------------------------
if (identical(args[[1L]], "capture")) {
  ws119_capture(args[[2L]], args[[3L]], args[[4L]])
} else if (identical(args[[1L]], "compare")) {
  ws119_compare(readRDS(args[[2L]]), readRDS(args[[3L]]), args[[4L]], "--ldg3437" %in% args)
} else {
  if (length(args) < 4L) stop("usage: compare_installs.R <base lib> <candidate lib> <out dir> <work dir> [--ldg3437]")
  base_lib <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
  cand_lib <- normalizePath(args[[2L]], winslash = "/", mustWork = TRUE)
  out <- args[[3L]]
  work <- args[[4L]]
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  dir.create(work, recursive = TRUE, showWarnings = FALSE)
  rds <- c(base = file.path(work, "capture-base.rds"), candidate = file.path(work, "capture-candidate.rds"))
  unlink(rds)
  for (role in names(rds)) {
    status <- ws119_child(c("capture", if (role == "base") base_lib else cand_lib, rds[[role]],
                            file.path(work, paste0("stores-", role))), file.path(work, paste0("tmp-", role)))
    if (status != 0L) stop("capture failed for ", role)
  }
  status <- ws119_child(c("compare", rds[["base"]], rds[["candidate"]], file.path(out, "compare-installs.csv"),
                          if ("--ldg3437" %in% args) "--ldg3437"), file.path(work, "tmp-compare"))
  quit(status = status)
}
