# LDG-3292 item 6: workloads with no gate record, run on the pin in its own
# process (i6_pin_extra.R) and on the candidate (i6_bound.R), each with the
# definitions below. Sourced after the loop_workloads*.R files (it uses
# build, collect, s3_snapshot, s3_dates, s3_stale and the bench fixtures).
#
# - portable_500x1260, portable_500x2520, portable_500x5040: plan_parity.R's
#   portable shapes (the WS16 momentum snapshot, declared sessions, the
#   registered request set and monthly top-20 trading), the planner
#   witnesses' only workloads outside the gate.
# - i6_reject_heavy: the rejection-heavy growth witness for the typed
#   rejection record (rj / nrj / rcap, R/fold-loop.R; holistic A H9, B H4).
#   Eight instruments on 200 declared sessions; instrument G has no bar on
#   every fourth session (carried by a two-session stale mark). Each pulse
#   the strategy targets 1e6 of every instrument from 1e4 of cash, so each
#   pulse rejects: G for a missing execution bar (an early rejection) on the
#   session before each gap, the others for insufficient cash (affordability
#   rejections), and every target on the final pulse (no execution). About
#   1,600 rejections against an initial capacity of 64: five doublings.
i6_extra <- list(
  portable_500x1260 = NULL, portable_500x2520 = NULL, portable_500x5040 = NULL,
  i6_reject_heavy = function() {
    n_days <- 200L
    ids <- LETTERS[1:8]
    closes <- stats::setNames(lapply(seq_along(ids), function(j) round((20 + 5 * j) * (1 + 0.02 * sin(seq_len(n_days) + j)), 6L)), ids)
    closes$G[seq.int(4L, n_days, by = 4L)] <- NA
    db <- s3_snapshot("i6_reject_heavy", closes)
    strategy <- function(ctx, params) {
      t <- ctx$hold()
      t[] <- 1e6
      t
    }
    environment(strategy) <- ns
    collect(db, "i6_reject_heavy", "i6-reject-heavy", function(snapshot) ledgr::ledgr_experiment(snapshot, strategy,
      opening = ledgr::ledgr_opening(cash = 1e4, date = s3_dates(1L)[[1L]]), cost_model = ledgr::ledgr_cost_zero(),
      risk_chain = ledgr::ledgr_risk_none(), valuation_policy = s3_stale(2L, "freeze")), seed = 7L)
  })
i6_portable <- function(days) function() {
  name <- sprintf("portable_500x%d", days)
  db <- build(name, function(db) ws16_momentum_snapshot(500L, days, db, name))
  con <- DBI::dbConnect(duckdb::duckdb(), db, read_only = TRUE)
  first <- DBI::dbGetQuery(con, "SELECT min(instrument_id) AS id FROM snapshot_instruments WHERE snapshot_id = ?",
                           params = list(name))$id
  DBI::dbDisconnect(con, shutdown = TRUE)
  collect(db, name, "pp-portable", function(snapshot) lc_prep_shape_experiment(snapshot),
          params = lc_prep_shape_params(first), seed = 1L)
}
i6_extra$portable_500x1260 <- i6_portable(1260L)
i6_extra$portable_500x2520 <- i6_portable(2520L)
i6_extra$portable_500x5040 <- i6_portable(5040L)
