# Twelve daily bars match the shared verification fixture exactly.
verification_case <- function(change, boundary = "ensure", wrong_root = FALSE) {
  bars <- data.frame(instrument_id = "AAA",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:11,
    open = 100 + 1:12, high = 101 + 1:12, low = 99 + 1:12,
    close = 100 + 1:12, volume = 1000, stringsAsFactors = FALSE)
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "n1-verification")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  if (wrong_root) DBI::dbExecute(con, "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = ?",
    params = list(strrep("0", 64L), snapshot$snapshot_id))
  DBI::dbExecute(con, change, params = list(snapshot$snapshot_id))
  ledgr:::ledgr_snapshot_verified_reset()
  if (boundary == "validate") ledgr:::ledgr_snapshot_validate(snapshot)
  else if (boundary == "open") ledgr::ledgr_snapshot_open(path, snapshot$snapshot_id, verify = TRUE)
  else ledgr:::ledgr_snapshot_ensure_handle(snapshot)
}
entitlement_case <- function(subtype, effective, known = NA_integer_) {
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + seq_along(days)),
    data.frame(instrument_id = "BBB", ts_utc = utc(days), close = 20 + seq_along(days)))
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
  membership <- data.frame(effective_from = utc(days[[1L]] - 1), knowledge_time = utc(days[[1L]] - 1), source = "t")
  membership$members <- I(list(c("AAA", "BBB")))
  action <- data.frame(fact_id = "ca-unentitled", subtype = subtype, parent_instrument_id = "BBB",
    effective_time = utc(days[[effective]]),
    knowledge_time = if (is.na(known)) as.POSIXct(NA, tz = "UTC") else utc(days[[known]]) - 6.5 * 3600,
    complete = TRUE, provenance_tier = "snapshot_bound", recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE, source = "ws45", stringsAsFactors = FALSE)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(action),
      ledgr::ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
      ledgr::ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE, knowledge = "assume_effective")),
    price_basis = "split_adjusted")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("u"), valuation_policy = ledgr::ledgr_valuation_stale(3),
    cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 1), cost_basis = c(AAA = 10, BBB = 21)),
    corporate_action_policy = ledgr::ledgr_corporate_actions_research())
  ledgr::ledgr_run(experiment, run_id = "entitlement-refusal")
}
cases <- list(
  ensure_changed_root = function() verification_case(
    "UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = ?", wrong_root = TRUE),
  ensure_changed_close = function() verification_case(
    "UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = ?"),
  validate_changed_close = function() verification_case(
    "UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = ?", "validate"),
  ensure_failed_status = function() verification_case(
    "UPDATE snapshots SET status = 'FAILED' WHERE snapshot_id = ?"),
  open_changed_time = function() verification_case(
    "UPDATE snapshot_bars SET ts_utc = ts_utc + INTERVAL 1 SECOND WHERE snapshot_id = ?", "open"),
  late_acquisition = function() entitlement_case("cash_acquisition", 4L, 7L),
  late_dividend = function() entitlement_case("ordinary_cash_dividend", 4L, 7L),
  inside_spin_off = function() entitlement_case("spin_off", 7L)
)
