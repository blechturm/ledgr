#' List walk-forward sessions on a snapshot
#'
#' `ledgr_walk_forward_list()` lists the walk-forward sessions recorded in the
#' snapshot's experiment store for this snapshot, newest first, so a received
#' file can be explored without knowing session IDs. It validates each session
#' header and reads one grouped fold count. It reads no scores, grid settings,
#' runs or linked runs, loads no feature provider and writes nothing.
#'
#' A session whose header fails validation stays listed with
#' `invalid_evidence = TRUE` and missing `status`, `opening_state_policy` and
#' `selection_metric`; the other sessions list normally.
#' [ledgr_walk_forward_open()] still refuses such a session.
#'
#' @param snapshot A sealed `ledgr_snapshot` locating the experiment store.
#' @return A `ledgr_walk_forward_sessions` tibble with one row per session
#'   whose snapshot hash is the snapshot's, ordered by `created_at_utc` and
#'   then `session_id`, both descending. Columns: `session_id`,
#'   `snapshot_hash`, `status`, `opening_state_policy`, `selection_metric`
#'   (`NA` when no criterion is recorded), UTC `created_at_utc`, integer
#'   `n_folds` (`0L` for a session without folds) and logical
#'   `invalid_evidence`. A store without sessions for the snapshot gives zero
#'   rows with these columns.
#' @examples
#' bars <- ledgr_sim_bars(n_instruments = 2, n_days = 60, seed = 1)
#' snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets[] <- params$qty
#'   targets
#' }
#' exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
#' folds <- ledgr_folds_rolling(
#'   start = min(bars$ts_utc),
#'   end = max(bars$ts_utc),
#'   train_window = "5 weeks",
#'   test_window = "3 weeks",
#'   step = "3 weeks"
#' )
#' wf <- ledgr_walk_forward(exp, data.frame(qty = c(1, 2)), folds,
#'                          ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
#' sessions <- ledgr_walk_forward_list(snapshot)
#' sessions
#' ledgr_walk_forward_open(snapshot, sessions$session_id[[1]])$status
#'
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_walk_forward_list <- function(snapshot) {
  ledgr_walk_forward_validate_snapshot(snapshot)
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  hash <- ledgr_feature_snapshot_header(snapshot)$snapshot_hash[[1L]]
  opened <- ledgr_run_store_open(ledgr_run_store_snapshot_path(snapshot))
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  rows <- DBI::dbGetQuery(opened$con, ledgr_sql(opened$con, paste(
    "SELECT s.*, COALESCE(f.n_folds, 0) AS n_folds FROM {run}walk_forward_sessions s",
    "LEFT JOIN (SELECT session_id, COUNT(*) AS n_folds FROM {run}walk_forward_folds",
    "GROUP BY session_id) f ON f.session_id = s.session_id",
    "WHERE s.snapshot_hash = ? ORDER BY s.created_at_utc DESC, s.session_id DESC")),
    params = list(as.character(hash)))
  # Header validation recomputes each session's identity; there is no grouped
  # form, and the loop runs once per session, not per fold or candidate.
  valid <- vapply(seq_len(nrow(rows)), function(i) {
    row <- rows[i, , drop = FALSE]
    tryCatch({
      ledgr_walk_forward_verify_header(row, row$session_id, ledgr_walk_forward_session_meta(row))
      TRUE
    }, ledgr_walk_forward_invalid_session = function(e) FALSE)
  }, logical(1))
  header <- function(x) {
    x <- as.character(x)
    x[!valid] <- NA_character_
    x
  }
  out <- tibble::tibble(
    session_id = as.character(rows$session_id),
    snapshot_hash = as.character(rows$snapshot_hash),
    status = header(rows$status),
    opening_state_policy = header(rows$opening_state_policy),
    selection_metric = header(rows$selection_metric),
    created_at_utc = .POSIXct(as.numeric(rows$created_at_utc), tz = "UTC"),
    n_folds = as.integer(rows$n_folds),
    invalid_evidence = !valid
  )
  class(out) <- c("ledgr_walk_forward_sessions", class(out))
  out
}
