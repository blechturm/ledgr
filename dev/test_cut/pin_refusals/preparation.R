# Every case builds its own primitive input on the installed pin.
cases <- list(
  reserved_alias = function() ledgr::ledgr_feature_map(close = ledgr::ledgr_ind_sma(2)),
  alias_collision = function() ledgr::ledgr_feature_map(
    sma_10 = ledgr::ledgr_ind_sma(5), sma_5 = ledgr::ledgr_ind_sma(10)),
  history_contradiction = function() ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
    gap_contract = "strict_window", history_class = "history_dependent"),
  invalid_history = function() ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
    history_class = "recursive"),
  invalid_fields = function() ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
    required_fields = "adj_close"),
  invalid_tolerance = function() ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
    tolerance = -1),
  tolerance_without_series = function() ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
    history_class = "bounded", tolerance = 1e-8)
)
