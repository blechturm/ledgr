# Cut 43 (LDG-3342): what a run stores under codec rule 2, counted on its
# store, and its anchors against the boundary map (boundary.R). Sourced by
# run.R and used only with --rule2; its table is not part of the frozen
# records, because the base form has no headers or anchors to count.
#
# One row per run:
#   stored_rows, stored_decisions   rows of run_diagnostics, and its
#                                   instrument decisions
#   pairs, stored_holds             rows of run_diagnostic_implicit, and those
#                                   without an execution (a stored hold)
#   headers, cells, rebuilt_holds   rows of run_diagnostic_pulses, their
#                                   decision cells and the holds a read rebuilds
#   logical_rows, unaccounted_rows  the coverage count, and what is left of it
#                                   after stored rows, two per pair and the
#                                   rebuilt holds
#   anchors_opening, anchors_p1, anchors_p4
#   anchor_without_boundary, boundary_without_anchor
#                                   keys (instrument, time, phase, last ledger
#                                   event) on one side only
#   opening_anchor_differs          opening anchors that are not the configured
#                                   position bit for bit
#   later_anchor_differs            P1 and P4 anchors that are not the lot
#                                   kernel's replayed net bit for bit

c43_stored_form <- function(bt, store_rows, boundaries) {
  id <- bt$run_id
  one <- function(sql) store_rows(bt$db_path, sql, list(id))[[1L]]
  count <- function(table, where = "") one(sprintf("SELECT COUNT(*) FROM %s WHERE run_id = ?%s", table, where))
  out <- data.frame(
    stored_rows = count("run_diagnostics"),
    stored_decisions = count("run_diagnostics", " AND stage = 'decision' AND instrument_id <> ''"),
    pairs = count("run_diagnostic_implicit"),
    stored_holds = count("run_diagnostic_implicit", " AND execution_seq IS NULL"),
    headers = count("run_diagnostic_pulses"),
    cells = one("SELECT COALESCE(SUM(cells), 0) FROM run_diagnostic_pulses WHERE run_id = ?"),
    rebuilt_holds = one("SELECT COALESCE(SUM(holds), 0) FROM run_diagnostic_pulses WHERE run_id = ?"),
    logical_rows = one("SELECT COALESCE(SUM(logical_count), 0) FROM run_diagnostic_coverage WHERE run_id = ?"),
    anchors_opening = count("run_diagnostic_anchors", " AND phase = 0"),
    anchors_p1 = count("run_diagnostic_anchors", " AND phase = 1"),
    anchors_p4 = count("run_diagnostic_anchors", " AND phase = 4"))
  out$unaccounted_rows <- out$logical_rows - out$stored_rows - 2 * out$pairs - out$rebuilt_holds
  anchors <- store_rows(bt$db_path,
    "SELECT instrument_id, ts_utc, phase, net, event_seq FROM run_diagnostic_anchors WHERE run_id = ?", list(id))
  if (!"kernel_net" %in% names(boundaries)) stop("no boundary map for this run")
  key <- function(instrument, ts, phase, event) {
    paste(instrument, format(ts, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), phase, event)
  }
  ka <- key(anchors$instrument_id, anchors$ts_utc, anchors$phase, anchors$event_seq)
  kb <- key(boundaries$instrument_id, boundaries$pulse_ts_utc, boundaries$phase, boundaries$last_event_seq)
  m <- match(kb, ka)
  net <- anchors$net[m]
  opening <- boundaries$phase == 0L
  configured <- as.numeric(unlist(bt$config$opening$positions)[boundaries$instrument_id])
  out$anchor_without_boundary <- sum(!ka %in% kb)
  out$boundary_without_anchor <- sum(is.na(m))
  out$opening_anchor_differs <- sum(opening & !is.na(m) & (is.na(configured) | c43_bits(net) != c43_bits(configured)))
  out$later_anchor_differs <- sum(!opening & !is.na(m) & c43_bits(net) != c43_bits(boundaries$kernel_net))
  out[] <- lapply(out, as.integer)
  out
}
