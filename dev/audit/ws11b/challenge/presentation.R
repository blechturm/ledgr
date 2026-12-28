# Installed Cut 58. CLI arguments are scratch directory and evidence directory.
.libPaths(c('E:/ledgr-tmp/ws11b/lib', .libPaths()))
library(ledgr)
library(dplyr)
args <- commandArgs(TRUE)
work <- tempfile('presentation-', tmpdir = args[[1L]])
dir.create(work)
ns <- asNamespace('ledgr')
attempt <- function(x) tryCatch(x, error = identity)
outcome <- function(x) if (inherits(x, 'error')) class(x)[[1L]] else 'ok'

bars <- subset(ledgr_demo_bars, instrument_id %in% c('DEMO_01', 'DEMO_02'))
bars <- subset(bars, ts_utc >= ledgr_utc('2019-01-01') & ts_utc <= ledgr_utc('2019-03-29'))
s <- ledgr_snapshot_from_df(bars, db_path = file.path(work, 'presentation.duckdb'))
exp <- ledgr_experiment(s, function(ctx, params) {
  if (params$z_qty > 50) stop('fixture candidate fails')
  targets <- ctx$flat()
  targets[['DEMO_01']] <- params$z_qty
  targets
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
parameters <- function(qty) list(first_constant = TRUE, second_constant = 'a', third_constant = 3L,
                                 z_qty = qty, y_mode = as.logical(qty %% 2))
by_name <- setNames(lapply(c(1L, 2L, 3L, 4L, 10L, 99L), function(qty) list(strategy = parameters(qty))),
                    c('one', 'two', 'three', 'four', 'ten', 'failed'))
sw <- ledgr_sweep(exp, do.call(ledgr_grid_named, by_name))
stopifnot(all(sw$status[1:5] == 'DONE'), sw$status[6L] == 'FAILED', length(unique(sw$total_return[1:5])) > 1L)

# Model only a preference order. Use the existing formatter under an
# isolated mock, including its row, cell and width machinery. Compare the
# values of bounded projected cells, with NA counting as visible missingness.
render <- function(x, width, n, prefer_varying) {
  is_review <- inherits(x, 'ledgr_sweep_review')
  source <- if (is_review) x$ranked else x
  nr <- if (is_review) nrow(x$top) else nrow(source)
  at <- seq_len(ns$ledgr_view_rows(nr, n))
  columns <- ns$ledgr_param_columns(source$params[at], source$feature_params[at])
  varying <- names(columns)[vapply(columns, function(z) length(unique(z)) > 1L, logical(1))]
  baseline_prefer <- ns$ledgr_sweep_print_prefer
  capture <- function() withr::with_options(list(width = width), capture.output(print(x, width = width, n = n)))
  lines <- if (prefer_varying) testthat::with_mocked_bindings(capture(),
    ledgr_sweep_print_prefer = function(settings) {
      baseline_prefer(c(intersect(settings, varying), setdiff(settings, varying)))
    }, .package = 'ledgr') else capture()
  head_at <- grep('^# A tibble:', lines)[1L] + 1L
  stopifnot(!is.na(head_at))
  header <- trimws(lines[[head_at]])
  if (!all(vapply(c('candidate_id', 'status', 'sharpe_ratio', 'total_return'),
                  function(z) grepl(z, header, fixed = TRUE), logical(1)))) {
    stop('Expected visible identity, status and metrics in ', paste(class(x), collapse = '/'),
         ' at width ', width, ': ', header, '\n', paste(utils::head(lines, 20L), collapse = '\n'))
  }
  list(header = header, varying = paste(varying, collapse = ', '), lines = lines)
}

compare_display <- function(case, sweep, n, tie = FALSE, review_n = 5L) {
  review <- if (tie) ledgr_sweep_review(sweep, rank_by = n_trades, n = review_n) else
    ledgr_sweep_review(sweep, rank_by = desc(total_return), n = review_n)
  rows <- list()
  for (input in list(sweep, review)) for (width in c(80L, 120L)) {
    raw <- serialize(input, NULL)
    old <- render(input, width, n, FALSE)
    revised <- render(input, width, n, TRUE)
    stopifnot(identical(raw, serialize(input, NULL)), identical(revised, render(input, width, n, TRUE)))
    rows[[length(rows) + 1L]] <- data.frame(case, kind = class(input)[[1L]], width, n,
      ranked = if (inherits(input, 'ledgr_sweep_review')) paste(input$ranked$candidate_id, collapse = ', ') else '',
      varying = revised$varying, current_header = old$header, model_header = revised$header)
  }
  do.call(rbind, rows)
}

options(pillar.print_max = 4L, pillar.print_min = 2L)
constant <- sw
constant$params <- rep(list(parameters(1L)), nrow(sw))
reversed <- sw
reversed$params <- lapply(sw$params, rev)
tail_only <- sw
tail_only$params <- lapply(seq_len(nrow(sw)), function(i) parameters(if (i <= 2L) 1L else i))
mixed <- sw
mixed$params <- lapply(seq_len(nrow(sw)), function(i) {
  c(parameters(sw$params[[i]]$z_qty),
    list(missing_val = c(NA_real_, 0, NA_real_, 2, 0, NA_real_)[i],
         typed_date = as.Date('2020-01-01') + i %% 2,
         vector = c(i %% 2, 3), detail = list(label = i %% 2)))
})
display <- rbind(compare_display('economic grid', sw, 5L),
                 compare_display('constant-only, tied', constant, 3L, tie = TRUE),
                 compare_display('reverse declaration', reversed, 3L, tie = TRUE),
                 compare_display('variation outside two shown rows', tail_only, 2L, tie = TRUE),
                 compare_display('missing, dates, vector and list', mixed, 4L),
                 compare_display('explicit single top row', mixed, 1L, review_n = 1L))
econ <- subset(display, case == 'economic grid' & width == 80L)
stopifnot(all(grepl('z_qty', econ$model_header)), any(!grepl('z_qty', econ$current_header)))
baseline_examples <- c('=== P2 economic grid, 80 columns ===', render(sw, 80L, 5L, FALSE)$lines,
  '', '=== Preference model ===', render(sw, 80L, 5L, TRUE)$lines,
  '', '=== P2 review, 80 columns ===',
  render(ledgr_sweep_review(sw, rank_by = desc(total_return)), 80L, 5L, FALSE)$lines,
  '', '=== Review preference model ===', render(ledgr_sweep_review(sw, rank_by = desc(total_return)), 80L, 5L, TRUE)$lines)
baseline_examples <- sub('^# ledgr sweep -- sweep_[0-9a-f]+$', '# ledgr sweep -- <generated sweep ID>', baseline_examples)
write.csv(display, file.path(args[[2L]], 'display.csv'), row.names = FALSE)
writeLines(baseline_examples, file.path(args[[2L]], 'display-example.txt'), useBytes = TRUE)

# Use the existing strict structural check plus exact column/type prechecks.
# This model tests the boundary of structural provenance, not edited values.
classify <- function(x) {
  meta <- ns$ledgr_history_require_result(x)
  regular_values <- function(z) is.numeric(z) && is.null(dim(z))
  columns_ok <- if (meta$layout == 'long') {
    regular_values(x[['value']]) && is.character(x[['instrument_id']])
  } else {
    ids <- as.character(meta$instrument_ids)
    all(ids %in% names(x)) && all(vapply(x[ids], regular_values, logical(1)))
  }
  if (!columns_ok || !inherits(x[['ts_utc']], 'POSIXct')) {
    rlang::abort('History columns no longer match their recorded shape.', class = 'ledgr_invalid_history_result')
  }
  ns$ledgr_history_require_consistent(x)
}
pulse <- ledgr_pulse_snapshot(exp, ts_utc = max(bars$ts_utc))
frames <- list(long = ledgr_history_frame(pulse, bar = 'close', lookback = 10L, layout = 'long'),
               wide = ledgr_history_frame(pulse, bar = 'close', lookback = 10L))
other_frames <- list(long = ledgr_history_frame(pulse, bar = 'volume', lookback = 10L, layout = 'long'),
                     wide = ledgr_history_frame(pulse, bar = 'volume', lookback = 10L))
verbs <- list(identity = function(x, key) x,
  head = function(x, key) head(x, 2L),
  filter = function(x, key) filter(x, ts_utc > min(ts_utc)),
  arrange = function(x, key) arrange(x, desc(ts_utc)),
  select = function(x, key) select(x, -all_of(key)),
  mutate = function(x, key) mutate(x, added = 0),
  rename = function(x, key) rename(x, replacement = all_of(key)),
  duplicate = function(x, key) bind_rows(x, x),
  numeric_edit = function(x, key) { x[[key]][1L] <- -1; x },
  exact_name = function(x, key) { names(x)[names(x) == key] <- paste0(key, '_renamed'); x },
  changed_type = function(x, key) { x[[key]] <- rep('bad', nrow(x)); x },
  ordinary = function(x, key) dplyr::filter(tibble::as_tibble(x), ts_utc > min(ts_utc)),
  mixed_source = function(x, key) {
    other <- other_frames[[if (key == 'value') 'long' else 'wide']]
    n <- nrow(x)
    bind_rows(head(x, n %/% 2L), tail(other, n - n %/% 2L))
  })
history <- list()
for (layout in names(frames)) for (verb in names(verbs)) {
  key <- if (layout == 'long') 'value' else 'DEMO_01'
  x <- verbs[[verb]](frames[[layout]], key)
  printed <- attempt(capture.output(print(x)))
  matrix <- suppressWarnings(attempt(ledgr_history_matrix(x)))
  structure_check <- attempt(classify(x))
  rich <- is.character(printed) && any(startsWith(printed, 'ledgr_history'))
  source_agrees <- if (layout == 'long' && rich && 'source' %in% names(x))
    identical(unique(x[['source']]), attr(x, 'ledgr_history', exact = TRUE)$source$label) else NA
  history[[length(history) + 1L]] <- data.frame(layout, verb,
    current_print = if (rich) 'rich' else if (is.character(printed)) 'table' else outcome(printed),
    matrix = outcome(matrix), has_na = if (is.matrix(matrix)) anyNA(matrix) else NA,
    model_print = if (inherits(structure_check, 'error')) 'bounded ordinary' else 'rich',
    model_class = outcome(structure_check), source_agrees)
}
history <- do.call(rbind, history)
stopifnot(subset(history, layout == 'long' & verb == 'rename')$matrix == 'simpleError',
          all(subset(history, verb %in% c('identity', 'numeric_edit'))$model_print == 'rich'),
          all(subset(history, verb %in% c('head', 'rename', 'changed_type'))$model_class == 'ledgr_invalid_history_result'),
          !subset(history, layout == 'long' & verb == 'mixed_source')$source_agrees)
write.csv(history, file.path(args[[2L]], 'history.csv'), row.names = FALSE)
close(pulse)
ledgr_snapshot_close(s)
