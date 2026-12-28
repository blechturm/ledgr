# WS11b surfaces: H1 overlap rows and the teaching/developer H4 areas on
# independent synthetic fixtures, installed Cut 58 baseline, public calls.
#
#   Rscript synthetic.R <out-notes.csv>
#
# Parts: H1-2 pulse layouts; H1-3 promotion readers (source requirements);
# H1-4 fills edges; H1-5 broker placeholder; strategy_identity shapes;
# H4-4 synthetic PIT inputs; H4-5 indicator development; H4-6 signal helpers.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "common.R"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr) })
out_csv <- commandArgs(TRUE)[[1]]
work <- file.path(scratch, "synthetic")
dir.create(work, showWarnings = FALSE)
unlink(list.files(work, full.names = TRUE))
db <- function(name) file.path(work, paste0(name, ".duckdb"))

# ---- Fixture 1: dense bars, SMA demo strategy, sweep, promotion -------------
bars <- ledgr_sim_bars(n_instruments = 3, n_days = 120, seed = 7)
snapshot <- ledgr_snapshot_from_df(bars, db_path = db("dense"), snapshot_id = "dense")
fmap <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(ledgr_param("slow_n")))
exp <- ledgr_experiment(snapshot, ledgr_demo_sma_crossover_strategy(), features = fmap,
                        opening = ledgr_opening(cash = 1e5), cost_model = ledgr_cost_zero())
grid <- ledgr_grid_cross(ledgr_feature_grid(fast_n = c(3L, 5L), slow_n = c(10L, 20L)),
                         ledgr_strategy_grid(qty = c(1, 2), threshold = 0))
sw <- ledgr_sweep(exp, grid, seed = 1L, retain = ledgr_sweep_retention("completed", "closed"))
ledgr_sweep_save(sw, snapshot)
ranked <- sw |> filter(status == "DONE") |> arrange(desc(sharpe_ratio))
cand <- ledgr_candidate(ranked, 1)
bt <- ledgr_promote(exp, cand, run_id = "promoted", note = "probe")
direct <- ledgr_run(exp, params = cand$params, feature_params = cand$feature_params, run_id = "direct")

# ---- H1-2: pulse layouts ----------------------------------------------------
ts <- sort(unique(bars$ts_utc))[60]
pulse <- ledgr_pulse_snapshot(snapshot, universe = sort(unique(bars$instrument_id)), ts_utc = ts,
                              features = fmap, feature_params = list(fast_n = 3L, slow_n = 10L))
attempt("H1-2 pulse", "ledgr_pulse_features(pulse, the parameterized map used to build it)", ledgr_pulse_features(pulse, fmap))
attempt("H1-2 pulse", "ledgr_pulse_wide(pulse, the parameterized map used to build it)", ledgr_pulse_wide(pulse, fmap))
long <- attempt("H1-2 pulse", "ledgr_pulse_features(pulse)", ledgr_pulse_features(pulse))
wide <- attempt("H1-2 pulse", "ledgr_pulse_wide(pulse)", ledgr_pulse_wide(pulse))
note("H1-2 pulse", "long columns", names(long))
note("H1-2 pulse", "long alias values", unique(long$alias))
note("H1-2 pulse", "wide columns (count)", ncol(wide))
note("H1-2 pulse", "wide column name sample", head(names(wide), 8))
key <- if (all(!is.na(long$alias))) long$alias else long$feature_id
rebuilt <- long |> mutate(col = paste0(instrument_id, "__feature_", key)) |>
  select(col, feature_value) |> pivot_wider(names_from = col, values_from = feature_value)
note("H1-2 pulse", "pivot_wider(long) reproduces wide feature columns",
     same(as.numeric(rebuilt[1, ]), as.numeric(wide[1, names(rebuilt)])))
ohlcv <- c(paste0(sort(unique(bars$instrument_id)), "__ohlcv_close"))
note("H1-2 pulse", "wide close block equals pulse$close", same(as.numeric(wide[1, ohlcv]), as.numeric(pulse$close)))
note("H1-2 pulse", "wide carries cash and equity", all(c("cash", "equity") %in% names(wide)))
note("H1-2 pulse", "pulse exposes cash and equity accessors", c(!is.null(pulse$cash), !is.null(pulse$equity)))
close(pulse)

# ---- H1-3: promotion readers, source requirements ---------------------------
pc_h <- ledgr_promotion_context(bt)
pc_e <- ledgr_run_promotion_context(exp, "promoted")
pc_i <- ledgr_run_info(snapshot, "promoted")$promotion_context
note("H1-3 promotion", "handle == experiment reader == run_info field", c(identical(pc_h, pc_e), identical(unclass(pc_h), unclass(pc_i))))
note("H1-3 promotion", "run_info field class", class(pc_i))
note("H1-3 promotion", "direct run: handle / experiment readers return NULL",
     c(is.null(ledgr_promotion_context(direct)), is.null(ledgr_run_promotion_context(exp, "direct"))))
other_exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr_opening(cash = 1),
                              cost_model = ledgr_cost_zero())
pc_o <- attempt("H1-3 promotion", "ledgr_run_promotion_context(unrelated experiment on same snapshot, run_id)",
                ledgr_run_promotion_context(other_exp, "promoted"))
note("H1-3 promotion", "unrelated experiment returns the same record", identical(pc_o, pc_h))
unk <- attempt("H1-3 promotion", "ledgr_run_promotion_context(exp, unknown run)", ledgr_run_promotion_context(exp, "nope"))
note("H1-3 promotion", "experiment reader returns NULL for an unknown run_id (same as a direct run)", is.null(unk))
attempt("H1-3 promotion", "ledgr_run_info(snapshot, unknown run)", ledgr_run_info(snapshot, "nope"))
attempt("H1-3 promotion", "ledgr_run_open(snapshot, unknown run)", ledgr_run_open(snapshot, "nope"))
attempt("H1-3 promotion", "ledgr_promotion_context(non-backtest)", ledgr_promotion_context(list()))
attempt("H1-3 promotion", "ledgr_run_promotion_context(snapshot instead of experiment)", ledgr_run_promotion_context(snapshot, "promoted"))
for (k in 1:3) {
  attempt("H1-3 promotion", sprintf("timing run_open+context+close %d", k),
          { r <- ledgr_run_open(snapshot, "promoted"); x <- ledgr_promotion_context(r); close(r); x })
  attempt("H1-3 promotion", sprintf("timing experiment reader %d", k), ledgr_run_promotion_context(exp, "promoted"))
  attempt("H1-3 promotion", sprintf("timing run_info reader %d", k), ledgr_run_info(snapshot, "promoted")$promotion_context)
}

# ---- H1-4: fills edges -------------------------------------------------------
fa <- ledgr_run_fills(bt); fb <- ledgr_results(bt, "fills")
note("H1-4 fills", "identical live", identical(fa, fb))
note("H1-4 fills", "classes run_fills | results", c(paste(class(fa), collapse = "/"), paste(class(fb), collapse = "/")))
note("H1-4 fills", "same column names and order", identical(names(fa), names(fb)))
note("H1-4 fills", "values equal ignoring class", same(as.data.frame(fa), as.data.frame(fb)))
note("H1-4 fills", "attributes only on results", setdiff(names(attributes(fb)), names(attributes(fa))))
note("H1-4 fills", "attributes only on run_fills", setdiff(names(attributes(fa)), names(attributes(fb))))
note("H1-4 fills", "identical after tibble::as_tibble on both", identical(tibble::as_tibble(fa), tibble::as_tibble(fb)))
empty <- ledgr_run(other_exp, run_id = "empty")
note("H1-4 fills", "zero-fill run identical", identical(ledgr_run_fills(empty), ledgr_results(empty, "fills")))
note("H1-4 fills", "zero-fill rows", nrow(ledgr_run_fills(empty)))
attempt("H1-4 fills", "ledgr_run_fills(list())", ledgr_run_fills(list()))
attempt("H1-4 fills", "ledgr_results(list(), 'fills')", ledgr_results(list(), "fills"))
attempt("H1-4 fills", "ledgr_run_fills(bt, extra arg)", ledgr_run_fills(bt, "fills"))
close(empty)

# ---- strategy_identity shapes ------------------------------------------------
find_paths <- function(x, target, path = "") {
  out <- list()
  if (is.list(x)) {
    nms <- names(x) %||% rep("", length(x))
    for (i in seq_along(x)) {
      p <- paste0(path, "$", if (nzchar(nms[[i]])) nms[[i]] else paste0("[[", i, "]]"))
      if (identical(nms[[i]], target)) out[[p]] <- if (is.list(x[[i]])) paste0("list(", paste(names(x[[i]]), collapse = ","), ")") else paste(class(x[[i]]), collapse = "/")
      out <- c(out, find_paths(x[[i]], target, p))
    }
  }
  out
}
holders <- list(
  `ledgr_run_strategy(snapshot, run_id)` = unclass(ledgr_run_strategy(snapshot, "promoted")),
  `ledgr_sweep_strategy(snapshot, sweep_id)` = unclass(ledgr_sweep_strategy(snapshot, attr(sw, "sweep_id"))),
  `attributes(sweep)` = attributes(sw)[c("strategy_identity", "strategy_record", "strategy_hash")],
  `ledgr_candidate(sweep, 1)` = unclass(cand),
  `ledgr_promotion_context(bt)` = unclass(pc_h),
  `ledgr_run_info(snapshot, run_id)` = unclass(ledgr_run_info(snapshot, "promoted"))
)
digests <- character()
for (h in names(holders)) {
  paths <- find_paths(holders[[h]], "strategy_identity")
  note("strategy_identity", h, if (length(paths)) paste(names(paths), unlist(paths), sep = " = ") else "absent")
}
d_run <- ledgr_run_strategy(snapshot, "promoted")$strategy_identity
d_sweep_attr <- attr(sw, "strategy_identity")$digest
d_pc <- pc_h$selected_candidate$provenance$strategy_identity$digest
note("strategy_identity", "run digest == sweep record $digest == promotion record $digest",
     c(identical(d_run, d_sweep_attr), identical(d_run, d_pc)))
note("strategy_identity", "strategy_hash attr equals digest", identical(attr(sw, "strategy_hash"), d_sweep_attr))

# ---- H1-5: broker placeholder ------------------------------------------------
attempt("H1-5 broker", "ledgr_opening_from_broker(list())", ledgr_opening_from_broker(list()))
attempt("H1-5 broker", "ledgr_opening_from_broker(structure(list(), class = 'my_broker'))",
        ledgr_opening_from_broker(structure(list(), class = "my_broker")))
note("H1-5 broker", "is an S3 generic (UseMethod)", any(grepl("UseMethod", deparse(body(ledgr_opening_from_broker)))))
note("H1-5 broker", "registered methods", paste(utils::methods("ledgr_opening_from_broker"), collapse = ","))

close(bt); close(direct)
ledgr_snapshot_close(snapshot)

# ---- H4-4 synthetic PIT inputs -> sealed snapshot ----------------------------
ids <- sprintf("DEMO_%02d", 1:6)
pit <- attempt("H4-4 sim PIT", "ledgr_sim_pit_inputs(6 ids, 2020)", ledgr_sim_pit_inputs(ids, from = "2020-01-01", to = "2020-06-30", seed = 7L))
note("H4-4 sim PIT", "components", names(pit))
note("H4-4 sim PIT", "cases located", paste(pit$cases$type, collapse = ","))
note("H4-4 sim PIT", "recipe fields", names(pit$recipe))
facts <- ledgr_facts(
  ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
  ledgr_facts_membership_snapshots(pit$membership, universe_id = "DEMO_UNIVERSE", complete = TRUE, knowledge = "evidenced"),
  ledgr_facts_trading_status(pit$trading_status, knowledge = "evidenced"),
  ledgr_facts_lifetime(pit$lifetime, knowledge = "evidenced"),
  ledgr_facts_equity_corporate_actions(pit$corporate_actions))
ps <- attempt("H4-4 sim PIT", "ledgr_snapshot_from_df(pit$bars, instruments, facts)",
              ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, facts = facts,
                                     db_path = db("pit"), snapshot_id = "pit", price_basis = "split_adjusted"))
note("H4-4 sim PIT", "public calls from generator to sealed snapshot", 7L)
attempt("H4-4 sim PIT", "ledgr_snapshot_from_df(pit) without facts", {
  s <- ledgr_snapshot_from_df(pit$bars, db_path = db("pit_nofacts"), snapshot_id = "nofacts"); ledgr_snapshot_close(s); "bars-only"
})
data("ledgr_demo_pit_inputs", package = "ledgr", envir = environment())
note("H4-4 sim PIT", "shipped ledgr_demo_pit_inputs components", names(ledgr_demo_pit_inputs))
# data-raw/make_demo_pit_inputs.R: the shipped bundle is one generator call
demo_regen <- ledgr_sim_pit_inputs(sprintf("DEMO_%02d", 1:5), from = "2020-01-01", to = "2020-01-31", seed = 1702L,
                                   venue_id = "DEMO_VENUE", universe_id = "demo_members", timezone = "America/New_York")
note("H4-4 sim PIT", "shipped demo bundle equals its data-raw generator call",
     same(as.data.frame(demo_regen$bars), as.data.frame(ledgr_demo_pit_inputs$bars)))

# ---- H4-5 indicator development vs the engine window --------------------------
note("H4-5 indicator dev", "teaching cases", paste(pit$cases$type, pit$cases$date, sep = "@", collapse = " "))
m5 <- ledgr_indicator("m5", fn = function(window) mean(window$close), requires_bars = 5L,
                      gap_contract = "strict_window", required_fields = "close")
pexp <- ledgr_experiment(ps, function(ctx, params) ctx$flat(), features = list(m5),
                         universe = ledgr_universe_members("DEMO_UNIVERSE"), opening = ledgr_opening(cash = 1e5),
                         cost_model = ledgr_cost_zero())
miss <- pit$cases[pit$cases$type == "missing_observation", ]
miss_inst <- miss$instrument_id[[1]]
miss_day <- as.Date(miss$date[[1]])
case_insts <- unique(pit$cases$instrument_id)
control <- setdiff(ids, case_insts)[[1]]
sessions_open <- sort(unique(as.Date(pit$bars$ts_utc)))
probe_dates <- sessions_open[sessions_open > miss_day][c(1, 2, 4)]
probe_dates <- c(probe_dates, sessions_open[sessions_open > as.Date("2020-02-01")][1])
for (d in as.list(probe_dates)) {
  ctx <- attempt("H4-5 indicator dev", paste("ledgr_pulse_snapshot(experiment, ts_utc =", format(d), ")"),
                 ledgr_pulse_snapshot(pexp, ts_utc = d))
  if (is.null(ctx)) next
  eng <- ledgr_pulse_features(ctx)
  hf <- tryCatch(ledgr_history_frame(ctx, bar = "close", lookback = 5L, layout = "long"), error = function(e) e)
  close_ts <- ctx$ts_utc
  close(ctx)
  for (who in c(case = miss_inst, control = control)) {
    lab <- if (identical(who, miss_inst)) "missing-obs instrument" else "control instrument"
    eng_v <- eng$feature_value[eng$instrument_id == who & eng$feature_id == "m5"]
    dev <- tryCatch(ledgr_indicator_dev(ps, who, close_ts, lookback = 5L), error = function(e) e)
    if (inherits(dev, "error")) { note("H4-5 indicator dev", paste(lab, format(d), "dev condition"), class(dev)[1]); next }
    utils::capture.output(v <- dev$test(function(window) mean(window$close)))
    hist_n <- if (inherits(hf, "error")) NA else sum(hf$instrument_id == who & !is.na(hf$value %||% hf$close))
    note("H4-5 indicator dev", paste(lab, format(d), "engine m5 | dev$test | dev window first date | history_frame non-NA closes"),
         c(signif(eng_v, 6), signif(v, 6), substr(dev$window$ts_utc[[1]], 1, 10), hist_n))
    close(dev)
  }
  if (inherits(hf, "error")) note("H4-5 indicator dev", "ledgr_history_frame(pulse ctx) condition", class(hf)[1])
}
note("H4-5 indicator dev", "help documents $window/$test/$test_dates/$plot",
     any(grepl("test_dates", readLines(file.path(here, "..", "..", "..", "..", "man", "ledgr_indicator_dev.Rd")))))

# ---- H4-6 signal helpers --------------------------------------------------------
sbars <- ledgr_sim_bars(n_instruments = 1, n_days = 60, seed = 3)
s1 <- ledgr_snapshot_from_df(sbars, db_path = db("signal"), snapshot_id = "signal")
sig_fn <- function(ctx) if (ctx$close[[1]] > ctx$open[[1]]) "LONG" else "FLAT"
wrapped <- ledgr_signal_strategy(sig_fn, long_qty = 3)
plain <- function(ctx, params) { t <- ctx$flat(); t[] <- if (ctx$close[[1]] > ctx$open[[1]]) 3 else 0; t }
e1 <- ledgr_experiment(s1, wrapped, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero())
e2 <- ledgr_experiment(s1, plain, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero())
r1 <- ledgr_run(e1, run_id = "wrapped"); r2 <- ledgr_run(e2, run_id = "plain")
note("H4-6 signal", "wrapped vs plain: identical fills and equity",
     c(same(as.data.frame(ledgr_results(r1, "fills"))[, -1], as.data.frame(ledgr_results(r2, "fills"))[, -1]),
       same(as.data.frame(ledgr_results(r1, "equity"))[, -1], as.data.frame(ledgr_results(r2, "equity"))[, -1])))
note("H4-6 signal", "strategy identity differs (wrapper is recorded)",
     !identical(ledgr_run_strategy(s1, "wrapped")$strategy_identity, ledgr_run_strategy(s1, "plain")$strategy_identity))
rec <- ledgr_run_strategy(s1, "wrapped")$strategy_record
note("H4-6 signal", "wrapper record fields", names(rec))
note("H4-6 signal", "wrapper record kind", rec$kind %||% NA)
bad <- ledgr_signal_strategy(function(ctx) "MAYBE")
eb <- ledgr_experiment(s1, bad, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero())
attempt("H4-6 signal", "signal outside LONG/FLAT/SHORT", ledgr_run(eb, run_id = "bad"))
na_sig <- ledgr_signal_strategy(function(ctx) NA_character_)
en <- ledgr_experiment(s1, na_sig, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero())
attempt("H4-6 signal", "NA signal (must not become a silent zero)", ledgr_run(en, run_id = "na"))
close(r1); close(r2)
ledgr_snapshot_close(s1)
ledgr_snapshot_close(ps)
flush_notes(out_csv)
cat("DONE\n")
