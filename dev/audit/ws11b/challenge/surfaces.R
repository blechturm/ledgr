# Installed Cut 58. CLI arguments are scratch directory and evidence CSV.
.libPaths(c('E:/ledgr-tmp/ws11b/lib', .libPaths()))
library(ledgr)
args <- commandArgs(TRUE)
work <- tempfile('surfaces-', tmpdir = args[[1L]])
dir.create(work)
rows <- list()
record <- function(surface, check, observed) {
  rows[[length(rows) + 1L]] <<- data.frame(surface, check, observed = paste(observed, collapse = ' | '))
}
condition <- function(x) tryCatch({force(x); 'ok'}, error = function(e) class(e)[[1L]])

bars <- ledgr_sim_bars(n_instruments = 3, n_days = 101, seed = 12L)
ids <- unique(bars$instrument_id)
s <- ledgr_snapshot_from_df(bars, db_path = file.path(work, 'surface.duckdb'))
exp <- ledgr_experiment(s, function(ctx, params) {
  out <- ctx$flat()
  out[[params$asset]] <- 10
  out
}, opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
grid <- do.call(ledgr_grid_named, setNames(lapply(ids, function(id) list(strategy = list(asset = id))),
                                          c('ts_utc', '..ledgr_candidate_example', 'ordinary')))
sw <- ledgr_sweep(exp, grid, retain = ledgr_sweep_retention('completed', 'closed'))
stopifnot(all(sw$status == 'DONE'))
bt <- ledgr_promote(exp, ledgr_candidate(sw, 1L), run_id = 'surface-promotion')
bare <- ledgr_run_fills(bt)
results <- ledgr_results(bt, 'fills')
stopifnot(identical(bare, tibble::as_tibble(results)))
record('fills', 'same rows and columns after tibble conversion', identical(bare, tibble::as_tibble(results)))
record('fills', 'raw vs typed classes', c(paste(class(bare), collapse = ','), paste(class(results), collapse = ',')))
record('fills', 'invalid handle classes', c(condition(ledgr_run_fills(list())), condition(ledgr_results(list(), 'fills'))))
close(bt)

wide <- ledgr_sweep_returns_wide(sw)
long <- ledgr_sweep_returns(sw)
panel <- ledgr_sweep_returns_panel(sw)
mat <- ledgr_sweep_returns_matrix(sw)
df <- ledgr_sweep_returns_data_frame(sw)
xt <- ledgr_sweep_returns_xts(sw)
stopifnot(all(sw$candidate_id %in% long$candidate_id),
          identical(colnames(mat), sw$candidate_id), names(wide)[[1L]] == 'ts_utc',
          sum(startsWith(names(wide), '..ledgr_candidate_')) == 2L,
          identical(as.numeric(mat), as.numeric(panel$matrix)),
          identical(as.numeric(as.matrix(df)), as.numeric(panel$matrix)),
          identical(as.numeric(as.matrix(xt)), as.numeric(panel$matrix)))
record('returns', 'wide reversible structural-name escapes; matrix retains original IDs', c(names(wide), colnames(mat)))
record('returns', 'long rows; wide rows; normalized rows', c(nrow(long), nrow(wide), nrow(mat)))
record('returns', 'panel vs matrix projection attributes', c(names(attributes(panel$matrix)), names(attributes(mat))))
record('returns', 'xts external evidence', unlist(attr(xt, 'ledgr_external_evidence')))
record('returns', 'as.matrix(panel) dimensions; numeric matrix dimensions', c(dim(as.matrix(panel)), dim(mat)))

S <- 4L
stopifnot(nrow(mat) %% S == 0L)
plain <- panel$matrix
diagnostic <- ledgr_pbo(sw, S = S)
metrics <- list(mean = function(m) colMeans(as.matrix(m)),
                sharpe = function(m) apply(as.matrix(m), 2L, function(z) mean(z) / stats::sd(z)))
for (metric in names(metrics)) {
  inner <- ledgr_pbo(sw, S = S, metric = metrics[[metric]], metric_name = metric)
  external <- suppressWarnings(pbo::pbo(as.data.frame(plain), s = S, f = metrics[[metric]],
                                         threshold = 0, allow_parallel = FALSE))
  stopifnot(isTRUE(all.equal(inner$summary$pbo[[1L]], external$phi, tolerance = 1e-12)))
  record('PBO', paste(metric, 'ledgr/external'), c(inner$summary$pbo[[1L]], external$phi))
  record('PBO', paste(metric, 'external result in diagnostic threshold'),
         condition(ledgr_objective_diagnostic_threshold(external, 'pbo', 0.5)))
}
stopifnot(identical(diagnostic$summary$panel_hash, panel$panel_hash),
          identical(diagnostic$summary$candidate_ids[[1L]], panel$candidate_ids))
external_panel <- ledgr_return_panel(plain, panel$ts_utc)
stopifnot(identical(ledgr_pbo(external_panel, S = S)$summary$pbo, diagnostic$summary$pbo))
record('PBO', 'raw matrix refusal; independent panel source; sweep panel source',
       c(condition(ledgr_pbo(plain, S = S)), external_panel$source, diagnostic$summary$source))
set.seed(100L)
mixed <- matrix(stats::rnorm(240L), ncol = 4L, dimnames = list(NULL, letters[1:4]))
mixed_panel <- ledgr_return_panel(mixed, ledgr_utc('2020-01-01') + 86400 * 0:59)
for (metric in names(metrics)) {
  inner <- ledgr_pbo(mixed_panel, S = S, metric = metrics[[metric]], metric_name = metric)
  external <- suppressWarnings(pbo::pbo(as.data.frame(mixed), s = S, f = metrics[[metric]],
                                         threshold = 0, allow_parallel = FALSE))
  stopifnot(isTRUE(all.equal(inner$summary$pbo[[1L]], external$phi, tolerance = 1e-12)))
  record('PBO', paste(metric, 'on independent mixed panel, ledgr/external'), c(inner$summary$pbo[[1L]], external$phi))
}
refusal <- condition(ledgr_objective_diagnostic_threshold(diagnostic, 'pbo', 0.5))
stopifnot(refusal == 'ledgr_invalid_diagnostic_threshold')
record('PBO', 'native PBO in diagnostic threshold', refusal)
dsr <- ledgr_dsr(sw, effective_trials = 3)
criterion <- ledgr_objective_diagnostic_threshold(dsr, 'dsr_probability', 0.5)
stopifnot(nzchar(criterion$params$source_hash))
record('DSR', 'objective binds a source hash', nzchar(criterion$params$source_hash))
record('broker', 'condition from an actual opening-ingress call; direct opening class',
       c(condition(ledgr_opening_from_broker(list(cash = 10000))), class(ledgr_opening(10000))[[1L]]))
strat <- ledgr_run_strategy(s, 'surface-promotion')
audit <- ledgr_run_info(s, 'surface-promotion')$promotion_context
stopifnot(identical(strat$strategy_identity, audit$selected_candidate$provenance$strategy_identity$digest))
record('strategy identity', 'extracted digest type; promotion identity fields',
       c(typeof(strat$strategy_identity), names(audit$selected_candidate$provenance$strategy_identity)))
ledgr_snapshot_close(s)

stamps <- ledgr_utc(paste(as.Date('2024-01-08') + 0:9, '21:00:00'))
prices <- c(100, 103, 101, 105, 107, 108, 104, 106, 109, 110)
calendar <- data.frame(session_date = as.Date(stamps), status = 'open', session_open = '14:30:00',
                       session_close = '21:00:00', knowledge_time = ledgr_utc('2024-01-01'))
bars <- data.frame(ts_utc = stamps, instrument_id = 'AAA', open = prices, high = prices,
                   low = prices, close = prices, volume = 100)
gap <- ledgr_snapshot_from_df(bars[-5L, ], db_path = file.path(work, 'gap.duckdb'),
  facts = ledgr_facts(ledgr_facts_sessions(calendar, venue_id = 'DEMO')))
calc <- function(w) mean(w$close)
feature <- ledgr_indicator('mean_three', fn = calc, requires_bars = 3L,
                           gap_contract = 'strict_window', required_fields = 'close')
gap_exp <- ledgr_experiment(gap, function(ctx, params) ctx$flat(), features = list(feature),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
dev <- ledgr_indicator_dev(gap, 'AAA', stamps[6L], lookback = 3L)
raw <- dev$test_dates(calc, stamps[c(4L, 6L, 9L)])
engine <- vapply(c(4L, 6L, 9L), function(i) {
  pulse <- ledgr_pulse_snapshot(gap_exp, ts_utc = stamps[i])
  on.exit(close(pulse))
  ledgr_pulse_features(pulse)$feature_value
}, 0.0)
stopifnot(isTRUE(all.equal(raw$value[c(1L, 3L)], engine[c(1L, 3L)])),
          !isTRUE(all.equal(raw$value[[2L]], engine[[2L]])))
record('indicator development', 'snapshot-only raw values before, within and beyond a gap', raw$value)
record('indicator development', 'same calculation from the experiment and pulse engine', engine)
close(dev)
ledgr_snapshot_close(gap)
write.csv(do.call(rbind, rows), args[[2L]], row.names = FALSE)
