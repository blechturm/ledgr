library(ledgr)

# One share or two? Choose on a rising week, then hold the winner on a falling week.
day <- as.Date("2025-01-06") + c(0:4, 7:11)
price <- c(100, 100, 102, 104, 106, 106, 106, 104, 102, 100)
bars <- data.frame(
  ts_utc = as.POSIXct(day, tz = "UTC"), instrument_id = "AAA",
  open = price, high = price, low = price, close = price, volume = 1000
)
snapshot <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted")
hold <- function(ctx, params) {
  targets <- ctx$flat()
  targets[] <- params$qty
  targets
}
experiment <- ledgr_experiment(
  snapshot, strategy = hold, opening = ledgr_opening(cash = 1000),
  cost_model = ledgr_cost_zero()
)
fold <- ledgr_folds_rolling(
  day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days"
)
qty <- c(one_share = 1L, two_shares = 2L)
variants <- lapply(qty, function(n) list(strategy = list(qty = n)))
grid <- do.call(ledgr_grid_named, variants)
rule <- ledgr_rule_argmax("annualized_return")
wf <- ledgr_walk_forward(
  experiment, grid = grid, folds = fold,
  selection_rule = rule, seed = 1L
)

# The test rows use the run ID as their label. For this single fold with only
# strategy parameters varying, params_hash identifies the same qty across windows.
scores <- as.data.frame(wf$scores)
returns <- subset(scores, status == "DONE" & metric_name == "total_return")
train <- subset(returns, window == "train")
test <- subset(returns, window == "test")
train <- train[match(names(qty), train$candidate_label), ]
tested <- match(train$params_hash, test$params_hash)
ranked <- subset(scores, window == "train" & metric_name == rule$metric)
selected <- ledgr_candidate(wf, fold_seq = 1L)
evidence <- data.frame(
  candidate = train$candidate_label, qty = unname(qty[train$candidate_label]),
  selected = train$candidate_label == selected$candidate_id,
  criterion = paste(rule$type_id, rule$metric),
  training_score = ranked$metric_value[match(train$candidate_key, ranked$candidate_key)],
  training_return = train$metric_value,
  held_out_return = test$metric_value[tested],
  held_out_observed = !is.na(tested)
)
write.csv(evidence, file.path(output_dir, "selection.csv"), row.names = FALSE)
close(wf$test_runs[[1]])
ledgr_snapshot_close(snapshot)
