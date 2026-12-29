# One logical diagnostic read boundary under codec rule 4. Stored rows
# (physical residuals and certified clean-fill pairs) are unioned with the
# clean holds generated from pulse headers, the resolved decision axis and
# position anchors; no consumer may infer omitted rows.
ledgr_diagnostic_add_in <- function(where, params, column, values) {
  if (is.null(values)) return(list(where = where, params = params))
  values <- as.character(values)
  if (length(values) == 0L) return(list(where = c(where, "FALSE"), params = params))
  list(
    where = c(where, sprintf("%s IN (%s)", column, paste(rep("?", length(values)), collapse = ", "))),
    params = c(params, as.list(values))
  )
}

# The stored logical rows: every physical row, and each clean-fill pair as
# its decision row and its execution row.
ledgr_diagnostic_logical_sql <- function(con) {
  paste(
    ledgr_sql(con, paste(
      'SELECT run_id, diagnostic_seq, ts_utc, instrument_id, stage, outcome, reason_code, reasons, "target",',
      "quantity, price, mark_source, mark_age, decision_ts_utc, execution_ts_utc, event_seq,",
      "target_before_risk, target_after_risk, position_before, position_after,",
      "feature_set_hash IS NOT NULL AS recorded_feature FROM {run}run_diagnostics")),
    "UNION ALL BY NAME SELECT run_id, decision_seq AS diagnostic_seq, ts_utc,",
    "instrument_id, 'decision' AS stage, 'recorded' AS outcome,",
    "'decision_recorded' AS reason_code, 'decision_recorded' AS reasons,",
    '"target", position_before AS quantity, decision_price AS price,',
    "decision_mark_source AS mark_source, decision_mark_age AS mark_age,",
    "ts_utc AS decision_ts_utc, NULL::TIMESTAMP AS execution_ts_utc,",
    "NULL::INTEGER AS event_seq, \"target\" AS target_before_risk,",
    '"target" AS target_after_risk, position_before,',
    ledgr_sql(con, "position_before AS position_after FROM {run}run_diagnostic_implicit"),
    "UNION ALL BY NAME SELECT run_id, execution_seq AS diagnostic_seq, ts_utc,",
    "instrument_id, 'execution' AS stage, 'filled' AS outcome,",
    "'' AS reason_code, '' AS reasons, \"target\",",
    "fill_quantity AS quantity, fill_price AS price, '' AS mark_source,",
    "NULL::INTEGER AS mark_age, ts_utc AS decision_ts_utc, execution_ts_utc,",
    "event_seq, \"target\" AS target_before_risk, \"target\" AS target_after_risk,",
    ledgr_sql(con, "position_before, position_after FROM {run}run_diagnostic_implicit")
  )
}

# The integrity query must not mutate a caller-owned DuckDB setting. DuckDB
# reports memory_limit in a rounded display form, so SET/restore cannot recover
# an arbitrary custom value losslessly. Keep the vectorized SQL plan and turn
# a resource refusal into a stable ledgr condition instead.
ledgr_diagnostic_query <- function(code) {
  tryCatch(
    force(code),
    error = function(cnd) {
      message <- conditionMessage(cnd)
      if (grepl(
        "out of memory|failed to pin block|could not allocate",
        message,
        ignore.case = TRUE
      )) {
        rlang::abort(
          paste(
            "Diagnostic integrity validation exhausted DuckDB's available",
            "memory."
          ),
          class = "ledgr_diagnostic_resource_exhausted",
          parent = cnd
        )
      }
      stop(cnd)
    }
  )
}

# Every DuckDB statement on the logical diagnostic read/validation path passes
# this boundary.  This keeps backend resource failures classed without
# changing the caller-owned memory limit or masking ordinary query errors.
ledgr_diagnostic_db_get_query <- function(con, statement, ...) {
  ledgr_diagnostic_query(DBI::dbGetQuery(con, statement, ...))
}

# DuckDB allocates one transaction id per statement outside an explicit
# transaction and reuses the id inside one. A cache hit therefore needs only
# this constant-size probe to refuse reuse while uncommitted state could be
# visible on the connection.
ledgr_diagnostic_transaction_id <- function(con) {
  ledgr_diagnostic_db_get_query(
    con,
    "SELECT current_transaction_id() AS transaction_id"
  )$transaction_id[[1L]]
}

ledgr_diagnostic_explicit_transaction <- function(con) {
  identical(ledgr_diagnostic_transaction_id(con), ledgr_diagnostic_transaction_id(con))
}

ledgr_diagnostic_persisted_state <- function(con, coverage, summaries) {
  # Only the two resolved catalogues can contribute rows. Ignore caller
  # attachments and transient aliases, and never cache unresolved inputs.
  run <- ledgr_run_database(con)$key
  source <- ledgr_source_database(con)$key
  if (is.null(run) || is.null(source)) return(NULL)
  db_paths <- unique(c(run, source))
  if (!all(file.exists(db_paths))) return(NULL)
  record <- attr(con, "ledgr_source_record", exact = TRUE)
  store_paths <- unique(c(db_paths, paste0(db_paths, ".wal")))
  store_info <- file.info(store_paths)
  list(
    process = ledgr_snapshot_verified_generation()$nonce,
    run = run, source = source,
    snapshot_id = record$id, root = record$root,
    coverage = coverage[
      order(as.character(coverage$run_id), method = "radix"),
      c("run_id", "logical_count", "codec_rule_version"),
      drop = FALSE
    ],
    summary = summaries[
      order(as.character(summaries$run_id), method = "radix"),
      c("run_id", "summary_hash"),
      drop = FALSE
    ],
    stores = data.frame(
      path = store_paths,
      exists = !is.na(store_info$size),
      size = as.numeric(store_info$size),
      mtime = as.numeric(store_info$mtime),
      stringsAsFactors = FALSE
    )
  )
}

# --- the resolved decision axis ----------------------------------------------

# One run's authoritative axis inputs, read once per validation or decode:
# its snapshot, its configured instrument axis and universe rule, and its
# configured opening positions. NULL when the run has no row.
ledgr_diagnostic_run_axis <- function(con, run_id) {
  row <- ledgr_diagnostic_db_get_query(
    con,
    ledgr_sql(con, "SELECT run_id, snapshot_id, config_binding FROM {run}runs WHERE run_id COLLATE C = ?"),
    params = list(run_id)
  )
  if (nrow(row) != 1L) return(NULL)
  config <- ledgr_run_config_read(con, run_id, row)
  axis <- as.character(config$universe$instrument_ids)
  rule <- config$availability$universe_rule %||% NULL
  opening <- ledgr_config_opening_positions(config)
  list(
    run_id = as.character(row$run_id[[1L]]),
    snapshot_id = as.character(row$snapshot_id[[1L]]),
    universe_id = if (is.null(rule)) NA_character_ else as.character(rule$universe_id),
    axis = data.frame(instrument_id = axis, axis_pos = seq_along(axis), stringsAsFactors = FALSE),
    opening = data.frame(instrument_id = as.character(names(opening)), net = as.numeric(opening),
                         stringsAsFactors = FALSE)
  )
}

# Registers a data frame under a fresh name for one statement batch; the
# returned function removes it.
ledgr_diagnostic_register <- function(con, prefix, rows) {
  name <- basename(tempfile(pattern = prefix))
  duckdb::duckdb_register(con, name, rows)
  list(
    relation = as.character(DBI::dbQuoteIdentifier(con, name)),
    release = function() try(duckdb::duckdb_unregister(con, name), silent = TRUE)
  )
}

# The decision axis of every header pulse of one run, as common table
# expressions shared by the validation and the decoder. It is the provider's
# axis: the members at the pulse in instrument order (the configured order on
# a fixed universe), then the held nonmembers in instrument order, held
# meaning a nonzero decision-time net: the latest anchor of the opening, of a
# P1 through the pulse or of a P4 before it.
#
# Membership is resolved as the provider resolves it. A set becomes eligible
# at the later of its effective and knowledge times, in the order (effective,
# knowledge, set); an instrument is a set member while the latest eligible set
# naming it is not older than the latest eligible complete set. An interval
# fact applicable at a time (the latest by effective, knowledge and fact)
# overrides the sets for its instrument. Both are reduced to membership spans
# per instrument; the distinct span ends are the epochs at which any
# membership changes, and `dict` holds one ordered member list per epoch a
# header pulse falls in. No relation here has one row per decision cell.
#
#   mspans instrument_id, lo, hi: the spans of time an instrument is a member
#   hx     one row per header: ts_utc, base_seq, cells, holds, ep (its epoch),
#          member_n and slot (its decision-time anchor slot)
#   dict   ep, instrument_id, axis_pos, ordinal: the members of each used epoch
#   extras ts_utc, base_seq, instrument_id, axis_pos, ordinal: held nonmembers
#   aslot  the run's anchors with their time slot `lo`
# `header_ts` limits the headers to one pulse (a point read).
#
# `hx` also carries each header's stored `member_digest` and `axis_digest`,
# the digest of the member list resolved here for its epoch, in ordinal
# order. The two differ where this statement does not reconstruct the list
# the strategy was handed.
#
# Text keys are compared by their bytes whatever the session's collation:
# an identifier read from a table or bound as a literal is typed `COLLATE C`
# where it enters, and the relations built from it keep that type. Every sort
# names its direction.
ledgr_diagnostic_key <- function(con, x) paste(as.character(DBI::dbQuoteString(con, x)), "COLLATE C")

ledgr_diagnostic_axis_cte <- function(con, meta, axis_relation, header_ts = NULL) {
  q <- function(x) as.character(DBI::dbQuoteString(con, x))
  run <- ledgr_diagnostic_key(con, meta$run_id)
  snapshot <- ledgr_diagnostic_key(con, meta$snapshot_id)
  slot <- "3 * epoch(ts_utc) + CASE phase WHEN 0 THEN 0 WHEN 1 THEN 1 ELSE 2 END"
  head <- paste0(
    # `irank` is the instrument order by bytes as an integer, for the sorts below.
    "ax AS MATERIALIZED (SELECT instrument_id COLLATE C AS instrument_id, CAST(axis_pos AS BIGINT) AS axis_pos, ",
    "ROW_NUMBER() OVER (ORDER BY instrument_id COLLATE C ASC) AS irank FROM ", axis_relation, "), ",
    ledgr_sql(con, "hdr AS MATERIALIZED (SELECT ts_utc, base_seq, cells, holds, member_digest FROM {run}run_diagnostic_pulses WHERE run_id = "), run,
    if (is.null(header_ts)) "" else paste0(" AND ts_utc = ", q(format(as.POSIXct(header_ts, tz = "UTC"),
      "%Y-%m-%d %H:%M:%S", tz = "UTC")), "::TIMESTAMP"),
    "), ",
    "aslot AS MATERIALIZED (SELECT instrument_id COLLATE C AS instrument_id, net, ", slot, " AS lo ",
    ledgr_sql(con, "FROM {run}run_diagnostic_anchors WHERE run_id = "), run, "), ",
    "arange AS (SELECT instrument_id, net, lo, ",
    "LEAD(lo, 1, 'infinity'::DOUBLE) OVER (PARTITION BY instrument_id ORDER BY lo ASC) AS hi FROM aslot), "
  )
  if (is.na(meta$universe_id)) {
    # A fixed universe: every axis instrument on every pulse, in axis order.
    return(paste0(
      head,
      "mspans AS MATERIALIZED (SELECT instrument_id, '-infinity'::TIMESTAMP AS lo, ",
      "'infinity'::TIMESTAMP AS hi FROM ax), ",
      "dict AS MATERIALIZED (SELECT TIMESTAMP '1970-01-01 00:00:00' AS ep, instrument_id, axis_pos, ",
      "axis_pos AS ordinal FROM ax), ",
      "hx AS MATERIALIZED (SELECT ts_utc, base_seq, cells, holds, member_digest, TIMESTAMP '1970-01-01 00:00:00' AS ep, ",
      # The digest is of the dictionary the holds are generated from, in its
      # own ordinal order.
      "(SELECT COUNT(*) FROM dict) AS member_n, (SELECT ", ledgr_member_digest_sql("instrument_id", "ordinal"),
      " FROM dict) AS axis_digest, 3 * epoch(ts_utc) + 1 AS slot FROM hdr), ",
      "extras AS MATERIALIZED (SELECT ts_utc, base_seq, instrument_id, axis_pos, ordinal ",
      "FROM (SELECT h.ts_utc, h.base_seq, a.instrument_id, a.axis_pos, a.axis_pos AS ordinal ",
      "FROM hdr h, ax a WHERE FALSE) none)"
    ))
  }
  universe <- ledgr_diagnostic_key(con, meta$universe_id)
  inf <- "'infinity'::TIMESTAMP"
  paste0(
    head,
    "sets AS (SELECT set_id COLLATE C AS set_id, complete, effective_from, knowledge_time, ",
    "ROW_NUMBER() OVER (ORDER BY effective_from ASC NULLS LAST, knowledge_time ASC NULLS LAST, set_id COLLATE C ASC) AS rk ",
    ledgr_sql(con, "FROM {source}snapshot_membership_sets WHERE snapshot_id = "), snapshot, " AND universe_id = ", universe, "), ",
    "elig AS (SELECT set_id, complete, rk, GREATEST(effective_from, knowledge_time) AS t0 ",
    "FROM sets WHERE knowledge_time IS NOT NULL), ",
    ledgr_sql(con, "mpoints AS (SELECT a.irank, e.t0, MAX(e.rk) AS rk FROM elig e JOIN {source}snapshot_membership m "),
    "ON m.snapshot_id = ", snapshot, " AND m.universe_id = ", universe, " AND m.set_id = e.set_id ",
    "JOIN ax a ON a.instrument_id = m.instrument_id GROUP BY a.irank, e.t0), ",
    "mstate AS (SELECT irank, t0, ",
    "MAX(rk) OVER (PARTITION BY irank ORDER BY t0 ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rk, ",
    "LEAD(t0, 1, ", inf, ") OVER (PARTITION BY irank ORDER BY t0 ASC) AS nxt FROM mpoints), ",
    "cstate AS (SELECT t0, MAX(rk) OVER (ORDER BY t0 ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rk ",
    "FROM (SELECT t0, MAX(rk) AS rk FROM elig WHERE complete GROUP BY t0) c), ",
    # The time the latest complete set first outranks a member's set: the
    # complete rank only rises, so it is the first time of the next rank above.
    "cfirst AS (SELECT rk, MIN(t0) AS t0 FROM cstate GROUP BY rk), ",
    # One cut time per set rank, so the member states join it by equality.
    "cut AS (SELECT s.rk, c.t0 FROM sets s ASOF LEFT JOIN cfirst c ON c.rk > s.rk), ",
    "sraw AS (SELECT irank, lo, hi FROM (SELECT m.irank, m.t0 AS lo, ",
    "LEAST(m.nxt, COALESCE(c.t0, ", inf, ")) AS hi FROM mstate m LEFT JOIN cut c ON c.rk = m.rk) s ",
    "WHERE lo < hi), ",
    # Consecutive sets that keep an instrument make one span, not one per
    # set: an instrument's intervals are disjoint and rise, so a span opens
    # where an interval does not start at the end of the one before, and
    # closes where the next does not start at its end.
    "sedge AS (SELECT irank, lo, hi, lo IS DISTINCT FROM LAG(hi) OVER w AS opens, ",
    "hi IS DISTINCT FROM LEAD(lo) OVER w AS closes FROM sraw ",
    "WINDOW w AS (PARTITION BY irank ORDER BY lo ASC)), ",
    "sspans AS (SELECT a.instrument_id, e.span_lo AS lo, e.hi FROM (SELECT irank, hi, closes, ",
    "MAX(CASE WHEN opens THEN lo END) OVER (PARTITION BY irank ORDER BY lo ASC ",
    "ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS span_lo FROM sedge WHERE opens OR closes) e ",
    "JOIN ax a ON a.irank = e.irank WHERE e.closes), ",
    "iv AS (SELECT a.instrument_id, GREATEST(m.effective_from, m.knowledge_time) AS lo, ",
    "COALESCE(m.effective_to, ", inf, ") AS hi, COALESCE(m.member, FALSE) AS member, ",
    ledgr_sql(con, "m.effective_from, m.knowledge_time, m.fact_id COLLATE C AS fact_id FROM {source}snapshot_membership m "),
    "JOIN ax a ON a.instrument_id = m.instrument_id WHERE m.snapshot_id = ", snapshot,
    " AND m.universe_id = ", universe, " AND m.set_id IS NULL AND m.effective_from IS NOT NULL ",
    "AND m.knowledge_time IS NOT NULL), ",
    "bounds AS (SELECT instrument_id, lo AS b FROM sspans UNION SELECT instrument_id, hi FROM sspans ",
    "UNION SELECT instrument_id, lo FROM iv UNION SELECT instrument_id, hi FROM iv), ",
    "segs AS (SELECT instrument_id, b AS lo, ",
    "LEAD(b, 1, ", inf, ") OVER (PARTITION BY instrument_id ORDER BY b ASC) AS hi FROM bounds), ",
    "seg_iv AS (SELECT g.instrument_id, g.lo, f.member FROM segs g JOIN iv f ",
    "ON f.instrument_id = g.instrument_id AND f.lo <= g.lo AND g.lo < f.hi ",
    "QUALIFY ROW_NUMBER() OVER (PARTITION BY g.instrument_id, g.lo ORDER BY ",
    "f.effective_from DESC NULLS LAST, f.knowledge_time DESC NULLS LAST, f.fact_id DESC NULLS LAST) = 1), ",
    "mspans AS MATERIALIZED (SELECT g.instrument_id, g.lo, g.hi FROM segs g ",
    "LEFT JOIN sspans s ON s.instrument_id = g.instrument_id AND s.lo <= g.lo AND g.lo < s.hi ",
    "LEFT JOIN seg_iv v ON v.instrument_id = g.instrument_id AND v.lo = g.lo ",
    "WHERE g.lo < ", inf, " AND COALESCE(v.member, s.instrument_id IS NOT NULL)), ",
    "cps AS (SELECT lo AS t0 FROM mspans UNION SELECT hi FROM mspans WHERE hi < ", inf, "), ",
    "hep AS MATERIALIZED (SELECT h.ts_utc, h.base_seq, h.cells, h.holds, h.member_digest, c.t0 AS ep ",
    "FROM hdr h ASOF LEFT JOIN cps c ON c.t0 <= h.ts_utc), ",
    "dict AS MATERIALIZED (SELECT e.ep, s.instrument_id, a.axis_pos, ",
    "ROW_NUMBER() OVER (PARTITION BY e.ep ORDER BY a.irank ASC) AS ordinal ",
    "FROM (SELECT DISTINCT ep FROM hep WHERE ep IS NOT NULL) e ",
    "JOIN mspans s ON s.lo <= e.ep AND e.ep < s.hi JOIN ax a ON a.instrument_id = s.instrument_id), ",
    # A header whose epoch has no member compares against the empty list.
    "hx AS MATERIALIZED (SELECT h.ts_utc, h.base_seq, h.cells, h.holds, h.member_digest, h.ep, ",
    "COALESCE(m.member_n, 0) AS member_n, COALESCE(m.axis_digest, '", ledgr_member_digest_empty, "') AS axis_digest, ",
    "3 * epoch(h.ts_utc) + 1 AS slot FROM hep h ",
    "LEFT JOIN (SELECT ep, COUNT(*) AS member_n, ", ledgr_member_digest_sql("instrument_id", "ordinal"),
    " AS axis_digest FROM dict GROUP BY ep) m ON m.ep = h.ep), ",
    # A held interval inside one member span has no nonmember pulse; only the
    # others are matched against the pulses.
    "mslot AS (SELECT instrument_id, 3 * epoch(lo) + 1 AS lo, CASE WHEN hi = ", inf,
    " THEN 'infinity'::DOUBLE ELSE 3 * epoch(hi) + 1 END AS hi FROM mspans), ",
    "loose AS (SELECT r.instrument_id, r.lo, r.hi FROM arange r WHERE r.net <> 0 AND NOT EXISTS (",
    "SELECT 1 FROM mslot s WHERE s.instrument_id = r.instrument_id AND s.lo <= r.lo AND r.hi <= s.hi)), ",
    "extras AS MATERIALIZED (SELECT h.ts_utc, h.base_seq, r.instrument_id, a.axis_pos, ",
    "h.member_n + ROW_NUMBER() OVER (PARTITION BY h.ts_utc ORDER BY a.irank ASC) AS ordinal ",
    "FROM loose r JOIN hx h ON h.slot >= r.lo AND h.slot < r.hi ",
    "JOIN ax a ON a.instrument_id = r.instrument_id WHERE NOT EXISTS (SELECT 1 FROM mspans s ",
    "WHERE s.instrument_id = r.instrument_id AND s.lo <= h.ts_utc AND h.ts_utc < s.hi))"
  )
}

# The stored instrument decisions of one run: physical rows and pair
# decisions. `ord` is a pair's stored decision order; `fin` says whether a
# pair's sealed close is finite (its decision price, which the association
# check has compared with the bar) and is missing for a physical row.
ledgr_diagnostic_stored_decisions_sql <- function(con, run) {
  paste0(
    "SELECT ts_utc, instrument_id COLLATE C AS instrument_id, diagnostic_seq AS seq, NULL::BIGINT AS ord, NULL::BOOLEAN AS fin ",
    ledgr_sql(con, "FROM {run}run_diagnostics WHERE run_id = "), run, " AND stage = 'decision' AND instrument_id COLLATE C <> '' UNION ALL ",
    "SELECT ts_utc, instrument_id COLLATE C, decision_seq, decision_order, COALESCE(isfinite(decision_price), FALSE) ",
    ledgr_sql(con, "FROM {run}run_diagnostic_implicit WHERE run_id = "), run
  )
}

# --- validation ---------------------------------------------------------------

ledgr_diagnostic_abort_corrupt <- function(what, run_id) {
  rlang::abort(
    sprintf("Diagnostic codec %s is corrupt for run `%s`.", what, run_id),
    class = "ledgr_diagnostic_corrupt"
  )
}

# `ts_utc` is the first header pulse at which the decision axis rebuilt from
# the store is not the one the strategy was handed: its member digest is
# missing or differs, or its held nonmembers do not fill its cells. Missing
# when every header in scope is proved.
ledgr_diagnostic_require_axis <- function(ts_utc, run_id) {
  if (length(ts_utc) != 1L || is.na(ts_utc)) return(invisible(TRUE))
  ts_utc <- as.POSIXct(ts_utc, tz = "UTC")
  rlang::abort(
    sprintf(
      "Diagnostic codec decision-axis evidence is corrupt for run `%s` at pulse %s: the stored decision axis is not the one the strategy was handed.",
      run_id, format(ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    ),
    class = "ledgr_diagnostic_corrupt", run_id = run_id, ts_utc = ts_utc
  )
}

# The persisted evidence of one run under codec rule 4 (the diagnostic-records
# amendment, Section 2.2). Grouped DuckDB work only: no hold row is built, no
# user code runs, no lot is replayed and no anchor is recomputed.
#   1. the header intervals and the single sequences of every other stored
#      row partition [1, logical_count]; recording times never fall along the
#      sequence, a header carries the time of the stored row after its block
#      and a physical row's recording time is its decision time;
#   2. stored pairs keep their association, price and execution-order checks,
#      and a stored fill row names its own ledger fill;
#   3. anchor keys equal the position-affecting ledger boundaries in both
#      directions with each boundary's last event; an opening anchor equals
#      the configured opening position; later anchors agree with the ledger
#      deltas within the rounding rule of the cut's derivation;
#   4. on the axis resolved with those anchors each header's member list has
#      the header's digest, its extent is its
#      members and held nonmembers, each stored decision sits at its base
#      plus its ordinal (a pair also at its stored decision order), stored
#      decisions and omitted holds make the extent, and the omitted cells
#      have exactly as many finite sealed closes as the header certifies
#      holds.
ledgr_diagnostic_validate_run <- function(con, run_id, logical_count) {
  run <- ledgr_diagnostic_key(con, run_id)
  get <- function(sql) ledgr_diagnostic_db_get_query(con, sql)
  # Chronology, on the same sequence order: a recording time never falls from
  # one stored item to the next, and a header carries the time of the stored
  # row that follows its block. Every pulse with instrument decisions ends in
  # a reconciliation or a stop row, so that row is the header pulse's own and
  # a header cannot be moved to another time (two headers of one time are
  # refused by the table's key). A physical row is recorded on its pulse: its
  # recording time is its decision time, which the fold and the exception
  # writer set from the one pulse.
  intervals <- get(paste0(
    "WITH iv AS (SELECT base_seq + 1 AS lo, base_seq + cells AS hi, ts_utc, TRUE AS header ",
    ledgr_sql(con, "FROM {run}run_diagnostic_pulses WHERE run_id = "), run,
    ledgr_sql(con, " UNION ALL SELECT diagnostic_seq, diagnostic_seq, ts_utc, FALSE FROM {run}run_diagnostics WHERE run_id = "), run,
    " AND NOT (stage = 'decision' AND instrument_id COLLATE C <> '') UNION ALL ",
    ledgr_sql(con, "SELECT execution_seq, execution_seq, ts_utc, FALSE FROM {run}run_diagnostic_implicit WHERE run_id = "), run, "), ",
    "n AS (SELECT lo, hi, ts_utc, header, LAG(hi, 1, 0) OVER w AS prev, LAG(ts_utc) OVER w AS prior, ",
    "LEAD(ts_utc) OVER w AS next_ts, LEAD(header) OVER w AS next_header FROM iv WINDOW w AS (ORDER BY lo ASC, hi ASC)) ",
    "SELECT (SELECT COUNT(*) FROM n WHERE lo <> prev + 1 OR hi < lo) AS bad, ",
    "(SELECT COALESCE(MAX(hi), 0) FROM n) AS total, ",
    "(SELECT COUNT(*) FROM n WHERE header AND ",
    "(next_header IS DISTINCT FROM FALSE OR next_ts IS DISTINCT FROM ts_utc)) AS disorder, ",
    ledgr_sql(con, "(SELECT COUNT(*) FROM n WHERE ts_utc < prior) + (SELECT COUNT(*) FROM {run}run_diagnostics WHERE run_id = "), run,
    " AND ts_utc IS DISTINCT FROM decision_ts_utc) AS misplaced"
  ))
  if (intervals$bad[[1L]] != 0 || intervals$total[[1L]] != logical_count) {
    ledgr_diagnostic_abort_corrupt("coverage", run_id)
  }
  if (intervals$disorder[[1L]] != 0) ledgr_diagnostic_abort_corrupt("header evidence", run_id)
  if (intervals$misplaced[[1L]] != 0) ledgr_diagnostic_abort_corrupt("sequence evidence", run_id)

  association <- get(paste0(
    ledgr_sql(con, "SELECT (SELECT COUNT(*) FROM {run}run_diagnostic_implicit i "),
    ledgr_sql(con, "JOIN {run}runs r ON r.run_id = i.run_id COLLATE C "),
    ledgr_sql(con, "LEFT JOIN {source}snapshot_bars b ON b.snapshot_id = r.snapshot_id COLLATE C "),
    "AND b.instrument_id = i.instrument_id COLLATE C AND b.ts_utc = i.ts_utc ",
    ledgr_sql(con, "LEFT JOIN {run}ledger_events e ON e.run_id = i.run_id COLLATE C AND e.event_seq = i.event_seq "),
    "WHERE i.run_id = ", run, " AND (",
    "i.decision_mark_source <> 'current_close' OR i.decision_mark_age <> 0 OR ",
    "b.ts_utc IS NULL OR b.close IS DISTINCT FROM i.decision_price OR ",
    "e.event_seq IS NULL OR e.event_type <> 'FILL' OR ",
    "e.instrument_id IS DISTINCT FROM i.instrument_id COLLATE C OR ",
    "e.ts_utc IS DISTINCT FROM i.execution_ts_utc OR ",
    "e.qty IS DISTINCT FROM i.fill_quantity OR ",
    "e.price IS DISTINCT FROM i.fill_price OR ",
    "i.position_after IS DISTINCT FROM (i.position_before + e.position_delta) OR ",
    "i.target IS DISTINCT FROM i.position_after OR ",
    "i.decision_seq >= i.execution_seq)) AS pairs, ",
    # A stored fill row places its ledger fill on a pulse, which the anchor
    # keys below rest on.
    ledgr_sql(con, "(SELECT COUNT(*) FROM {run}run_diagnostics d "),
    ledgr_sql(con, "LEFT JOIN {run}ledger_events e ON e.run_id = d.run_id COLLATE C AND e.event_seq = d.event_seq "),
    "WHERE d.run_id = ", run, " AND d.stage = 'execution' AND d.outcome = 'filled' AND (",
    "e.event_seq IS NULL OR e.event_type <> 'FILL' OR ",
    "e.instrument_id IS DISTINCT FROM d.instrument_id COLLATE C OR ",
    "e.ts_utc IS DISTINCT FROM d.execution_ts_utc)) AS fills"
  ))
  if (association$pairs[[1L]] != 0 || association$fills[[1L]] != 0) {
    ledgr_diagnostic_abort_corrupt("association evidence", run_id)
  }

  order_bad <- get(paste0(
    "SELECT COUNT(*) AS bad FROM (",
    "SELECT seq, ord, LAG(seq) OVER (PARTITION BY ts_utc ORDER BY ord ASC) AS prior_seq, ",
    "COUNT(*) OVER (PARTITION BY ts_utc, ord) AS ord_n FROM (",
    "SELECT ts_utc, execution_seq AS seq, event_seq AS ord ",
    ledgr_sql(con, "FROM {run}run_diagnostic_implicit WHERE run_id = "), run,
    ") evidence) x WHERE ord IS NULL OR ord <= 0 OR ord_n <> 1 OR ",
    "(prior_seq IS NOT NULL AND seq <= prior_seq)"
  ))
  if (order_bad$bad[[1L]] != 0) ledgr_diagnostic_abort_corrupt("sequence evidence", run_id)

  meta <- ledgr_diagnostic_run_axis(con, run_id)
  if (is.null(meta)) ledgr_diagnostic_abort_corrupt("decision-order evidence", run_id)
  axis <- ledgr_diagnostic_register(con, "ledgr_diagnostic_axis_", meta$axis)
  on.exit(axis$release(), add = TRUE)
  opening <- ledgr_diagnostic_register(con, "ledgr_diagnostic_opening_", meta$opening)
  on.exit(opening$release(), add = TRUE)
  snapshot <- ledgr_diagnostic_key(con, meta$snapshot_id)
  axis_size <- nrow(meta$axis)
  # The anchors first: the axis below reads them for its held nonmembers, so
  # a damaged anchor is named as such and not by the axis it would distort.
  slot <- "3 * epoch(ts_utc) + CASE phase WHEN 0 THEN 0 WHEN 1 THEN 1 ELSE 2 END"
  anchors <- get(paste0(
    ledgr_sql(con, "WITH exec AS (SELECT event_seq, ts_utc FROM {run}run_diagnostic_implicit WHERE run_id = "), run,
    ledgr_sql(con, " UNION ALL SELECT event_seq, ts_utc FROM {run}run_diagnostics WHERE run_id = "), run,
    " AND stage = 'execution' AND outcome = 'filled'), ",
    # The position-affecting ledger events on their recording boundary: a
    # fill on the pulse that decided it, an opening posting and a
    # disposition on their own time.
    "changes AS (SELECT e.instrument_id COLLATE C AS instrument_id, e.event_seq, e.position_delta AS delta, ",
    "CASE WHEN e.event_type = 'FILL' THEN 4 WHEN e.source = 'opening_position' THEN 0 ELSE 1 END AS phase, ",
    "CASE WHEN e.event_type = 'FILL' THEN x.ts_utc ELSE e.ts_utc END AS ts_utc ",
    ledgr_sql(con, "FROM {run}ledger_events e LEFT JOIN exec x ON e.event_type = 'FILL' AND x.event_seq = e.event_seq "),
    "WHERE e.run_id = ", run, " AND e.instrument_id COLLATE C <> '' AND ",
    "(e.position_delta <> 0 OR e.event_type = 'DISPOSITION')), ",
    "keys AS (SELECT instrument_id, ts_utc, phase, MAX(event_seq) AS last_seq FROM changes ",
    "GROUP BY instrument_id, ts_utc, phase), ",
    ledgr_sql(con, "anc AS (SELECT instrument_id COLLATE C AS instrument_id, ts_utc, phase, net, event_seq FROM {run}run_diagnostic_anchors WHERE run_id = "), run, "), ",
    "keybad AS (SELECT COUNT(*) AS bad FROM anc a FULL JOIN keys k ",
    "ON k.instrument_id = a.instrument_id AND k.ts_utc = a.ts_utc AND k.phase = a.phase ",
    "WHERE a.event_seq IS NULL OR k.last_seq IS NULL OR a.event_seq <> k.last_seq OR NOT isfinite(a.net)), ",
    "openbad AS (SELECT COUNT(*) AS bad FROM anc a LEFT JOIN ", opening$relation, " o ",
    "ON o.instrument_id = a.instrument_id WHERE a.phase = 0 AND a.net IS DISTINCT FROM o.net), ",
    # The chain of the derivation: the boundaries after the opening, the
    # opening postings counted with the first of them, from a start of zero.
    "ev AS (SELECT instrument_id, delta, phase, ", slot, " AS slot FROM changes), ",
    "ev2 AS (SELECT instrument_id, delta, CASE WHEN phase = 0 THEN ",
    "MIN(CASE WHEN phase <> 0 THEN slot END) OVER (PARTITION BY instrument_id) ELSE slot END AS cb FROM ev), ",
    "grp AS (SELECT instrument_id, cb, SUM(delta) AS d, SUM(ABS(delta)) AS t, COUNT(*) AS n ",
    "FROM ev2 WHERE cb IS NOT NULL GROUP BY instrument_id, cb), ",
    "w AS (SELECT a.net, g.d, LAG(a.net, 1, 0.0) OVER o AS prev, ",
    "SUM(g.n) OVER (o ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS h, ",
    "MAX(GREATEST(1.0, ABS(a.net), g.t)) OVER (o ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS s ",
    "FROM grp g JOIN (SELECT instrument_id, net, ", slot, " AS slot FROM anc WHERE phase <> 0) a ",
    "ON a.instrument_id = g.instrument_id AND a.slot = g.cb ",
    "WINDOW o AS (PARTITION BY g.instrument_id ORDER BY g.cb ASC)), ",
    "b AS (SELECT ABS(net - (prev + d)) AS err, 8.0 * (h + 1) * 2.220446049250313e-16 AS k, s FROM w), ",
    "chainbad AS (SELECT COUNT(*) AS bad FROM b WHERE NOT isfinite(err) OR k > 0.001953125 OR ",
    "NOT isfinite(k / (1 - k) * s) OR err > k / (1 - k) * s) ",
    "SELECT (SELECT bad FROM keybad) AS keys, (SELECT bad FROM openbad) AS opening, ",
    "(SELECT bad FROM chainbad) AS chain"
  ))
  if (anchors$keys[[1L]] != 0 || anchors$opening[[1L]] != 0 || anchors$chain[[1L]] != 0) {
    ledgr_diagnostic_abort_corrupt("anchor evidence", run_id)
  }

  axis_bad <- get(paste0(
    "WITH ", ledgr_diagnostic_axis_cte(con, meta, axis$relation), ", ",
    "stored AS MATERIALIZED (", ledgr_diagnostic_stored_decisions_sql(con, run), "), ",
    "scount AS (SELECT ts_utc, COUNT(*) AS n, COUNT(DISTINCT instrument_id) AS uniq FROM stored GROUP BY ts_utc), ",
    "xcount AS (SELECT ts_utc, COUNT(*) AS n FROM extras GROUP BY ts_utc), ",
    "extent AS (SELECT COUNT(*) AS bad FROM hx h LEFT JOIN scount s ON s.ts_utc = h.ts_utc ",
    "LEFT JOIN xcount x ON x.ts_utc = h.ts_utc WHERE h.cells <> h.member_n + COALESCE(x.n, 0) OR ",
    "COALESCE(s.n, 0) + h.holds <> h.cells OR COALESCE(s.n, 0) <> COALESCE(s.uniq, 0)), ",
    "orphan AS (SELECT COUNT(*) AS bad FROM scount s LEFT JOIN hdr h ON h.ts_utc = s.ts_utc WHERE h.ts_utc IS NULL), ",
    "placed AS (SELECT s.seq, s.ord, h.base_seq, COALESCE(d.ordinal, x.ordinal) AS ordinal, ",
    "COALESCE(d.axis_pos, x.axis_pos) AS axis_pos FROM stored s JOIN hx h ON h.ts_utc = s.ts_utc ",
    "LEFT JOIN dict d ON d.ep = h.ep AND d.instrument_id = s.instrument_id ",
    "LEFT JOIN extras x ON x.ts_utc = s.ts_utc AND x.instrument_id = s.instrument_id), ",
    # A decision off the resolved axis, or a pair whose stored decision order
    # is not its axis place, is an order fault; a decision on the axis at
    # another sequence than its base plus its ordinal is a sequence fault.
    "ordering AS (SELECT COUNT(*) FILTER (WHERE ordinal IS NULL OR ",
    "(ord IS NOT NULL AND ord <> (ordinal - 1) * ", axis_size, " + axis_pos)) AS bad, ",
    "COUNT(*) FILTER (WHERE seq <> base_seq + ordinal) AS shifted FROM placed), ",
    # Finite sealed closes of the omitted cells of each header: those of its
    # members and held nonmembers less those of its stored decisions, which
    # the checks before this one place on that axis once each. The members'
    # closes are counted from the bars against the membership spans, so no
    # relation has a row per decision cell.
    ledgr_sql(con, "mclose AS (SELECT b.ts_utc, COUNT(*) AS n FROM {source}snapshot_bars b JOIN mspans s "),
    "ON s.instrument_id = b.instrument_id AND s.lo <= b.ts_utc AND b.ts_utc < s.hi ",
    "WHERE b.snapshot_id = ", snapshot, " AND isfinite(b.close) GROUP BY b.ts_utc), ",
    # The bars of the held nonmembers and of the physical decisions are few:
    # the bars are filtered by those keys, never joined or grouped whole.
    "need AS (SELECT ts_utc, instrument_id FROM extras UNION ",
    "SELECT ts_utc, instrument_id FROM stored WHERE fin IS NULL), ",
    ledgr_sql(con, "fbar AS MATERIALIZED (SELECT b.ts_utc, b.instrument_id FROM {source}snapshot_bars b "),
    "WHERE b.snapshot_id = ", snapshot, " AND isfinite(b.close) AND ",
    "(b.instrument_id, b.ts_utc) IN (SELECT instrument_id, ts_utc FROM need)), ",
    "xclose AS (SELECT x.ts_utc, COUNT(*) AS n FROM extras x JOIN fbar f ",
    "ON f.ts_utc = x.ts_utc AND f.instrument_id = x.instrument_id GROUP BY x.ts_utc), ",
    "sclose AS (SELECT ts_utc, COUNT(*) AS n FROM (SELECT ts_utc FROM stored WHERE fin UNION ALL ",
    "SELECT s.ts_utc FROM stored s JOIN fbar f ON f.ts_utc = s.ts_utc AND f.instrument_id = s.instrument_id ",
    "WHERE s.fin IS NULL) c GROUP BY ts_utc), ",
    "closes AS (SELECT COUNT(*) AS bad FROM hx h LEFT JOIN mclose m ON m.ts_utc = h.ts_utc ",
    "LEFT JOIN xclose x ON x.ts_utc = h.ts_utc LEFT JOIN sclose s ON s.ts_utc = h.ts_utc ",
    "WHERE h.holds > 0 AND h.holds <> COALESCE(m.n, 0) + COALESCE(x.n, 0) - COALESCE(s.n, 0)) ",
    "SELECT (SELECT bad FROM extent) AS extent, (SELECT bad FROM orphan) AS orphan, ",
    "(SELECT bad FROM ordering) AS ordering, (SELECT shifted FROM ordering) AS shifted, ",
    "(SELECT bad FROM closes) AS closes, ",
    # The member list resolved here against the one the strategy was handed.
    "(SELECT MIN(ts_utc) FROM hx WHERE member_digest COLLATE C IS DISTINCT FROM axis_digest) AS unproved"
  ))
  ledgr_diagnostic_require_axis(axis_bad$unproved[[1L]], run_id)
  if (axis_bad$ordering[[1L]] != 0) ledgr_diagnostic_abort_corrupt("decision-order evidence", run_id)
  if (axis_bad$shifted[[1L]] != 0) ledgr_diagnostic_abort_corrupt("sequence evidence", run_id)
  if (axis_bad$orphan[[1L]] != 0 || axis_bad$extent[[1L]] != 0) {
    ledgr_diagnostic_abort_corrupt("header evidence", run_id)
  }
  if (axis_bad$closes[[1L]] != 0) ledgr_diagnostic_abort_corrupt("hold evidence", run_id)
  invisible(TRUE)
}

ledgr_diagnostic_coverage_read <- function(con, run_ids) {
  marks <- paste(rep("?", length(run_ids)), collapse = ", ")
  coverage <- ledgr_diagnostic_db_get_query(
    con,
    paste0(ledgr_sql(con, "SELECT run_id, logical_count, codec_rule_version FROM {run}run_diagnostic_coverage WHERE run_id COLLATE C IN ("), marks, ")"),
    params = as.list(run_ids)
  )
  missing <- setdiff(run_ids, as.character(coverage$run_id))
  if (length(missing) > 0L ||
      any(coverage$codec_rule_version != ledgr_diagnostic_codec_rule_version)) {
    affected <- if (length(missing) > 0L) {
      missing[[1L]]
    } else {
      as.character(coverage$run_id[
        coverage$codec_rule_version != ledgr_diagnostic_codec_rule_version
      ][[1L]])
    }
    rlang::abort(
      sprintf(
        "Diagnostic codec coverage is missing or uses an unsupported rule for run `%s`.",
        affected
      ),
      class = "ledgr_diagnostic_corrupt"
    )
  }
  coverage
}

ledgr_diagnostic_require_coverage <- function(con, run_ids, reconciliation = FALSE) {
  if (length(run_ids) == 0L) return(invisible(TRUE))
  coverage <- ledgr_diagnostic_coverage_read(con, run_ids)
  state <- attr(con, "ledgr_diagnostic_validation_state", exact = TRUE)
  cache <- if (is.environment(state) &&
      as.integer(state$diagnostic_validation_depth %||% 0L) > 0L &&
      is.environment(state$diagnostic_validation_cache)) {
    state$diagnostic_validation_cache
  } else {
    NULL
  }
  cache_key <- paste(sort(unique(as.character(run_ids)), method = "radix"), collapse = "\r")
  # TRUE only on the connection and inside the read transaction that ledgr
  # itself opened while it was idle (ledgr_diagnostic_consistent_read()).
  own <- if (is.environment(state)) state$diagnostic_read_transaction
  own <- !is.null(own) && identical(own, ledgr_diagnostic_transaction_id(con))
  validation_state <- NULL
  # Each run's summary exists once and carries its own hash: checked on every
  # call, with or without a read cache, so the validation before commit
  # checks it too. The cached proof below is keyed on these rows.
  summaries <- ledgr_diagnostic_summary_read(con, run_ids)
  if (!is.null(cache)) {
    # Order matters inside ledgr's own read transaction: its snapshot was
    # fixed when the transaction was opened, before this look at the store
    # files. A token equal to a stored one then means the files show no
    # commit between the stored validation and that snapshot. The files are
    # supporting evidence: a commit that left their size and time unchanged
    # would not be seen, which is why each read statement proves its own axis.
    validation_state <- ledgr_diagnostic_persisted_state(
      con, coverage, summaries
    )
    if (is.null(validation_state)) {
      # A missing main path, missing store stat, or in-memory database exposes
      # no independent persisted-state token. Correctness wins over reuse.
      cache <- NULL
    } else {
      if (exists(cache_key, envir = cache, inherits = FALSE) &&
          identical(get(cache_key, envir = cache, inherits = FALSE), validation_state)) {
        if (own || !ledgr_diagnostic_explicit_transaction(con)) {
          if (reconciliation) return(ledgr_reconciliation_read(con, run_ids, summaries))
          return(invisible(TRUE))
        }
        # A caller's transaction: an uncommitted change can be visible only
        # to this connection. Drop the persisted-state proof and validate the
        # transaction cold.
        rm(list = cache_key, envir = cache)
      }
    }
  }
  # One run at a time: each run has its own snapshot, axis and universe, the
  # runs of one call are the caller's handful, and the axis joins are ranges
  # over one run's pulses and anchors.
  covered <- unique(as.character(run_ids))
  for (run_id in covered) {
    ledgr_diagnostic_validate_run(
      con, run_id,
      as.integer(coverage$logical_count[[match(run_id, as.character(coverage$run_id))]])
    )
  }
  cash <- ledgr_reconciliation_read(con, covered, summaries)
  # A proof is stored only outside a transaction. Inside ledgr's own read
  # transaction the validation above proved the snapshot, while the files may
  # already describe a later commit: a stored proof is used there, never made.
  if (!is.null(cache) && !own) {
    # Validation registers and removes temporary relations. Capture the
    # store token after that work so the proof describes the persisted state
    # that later public reads will observe. Outside a transaction each
    # statement above saw the latest commit: the proof is stored only when
    # the token is still the one taken before them, so that the files show
    # no commit during the validation.
    before <- validation_state
    validation_state <- ledgr_diagnostic_persisted_state(
      con, coverage, summaries
    )
    if (!is.null(validation_state) && identical(validation_state, before) &&
        !ledgr_diagnostic_explicit_transaction(con)) {
      assign(cache_key, validation_state, envir = cache)
    }
  }
  if (reconciliation) return(cash)
  invisible(TRUE)
}

# One availability or explanation read sees one committed state of the store,
# from the decision trace to the published projection. On an idle connection
# ledgr opens its own read transaction and rolls it back on every exit. A
# caller's active transaction is borrowed and left exactly as found: nothing
# is begun or ended, and validation inside it stays cold. With `validate`,
# the read decodes the trace: its whole-trace proof is established here,
# before the transaction, which is the only place a proof is stored. Inside,
# a stored proof is used while the store token still matches; otherwise the
# snapshot itself is validated and nothing is stored.
ledgr_diagnostic_consistent_read <- function(con, run_id, validate, read) {
  if (ledgr_diagnostic_explicit_transaction(con)) return(read())
  if (validate) ledgr_diagnostic_require_coverage(con, run_id)
  state <- attr(con, "ledgr_diagnostic_validation_state", exact = TRUE)
  begun <- finished <- FALSE
  on.exit({
    if (is.environment(state)) state$diagnostic_read_transaction <- NULL
    # After an error the cause stays the error, not a failed rollback.
    if (finished) DBI::dbRollback(con) else if (begun) try(DBI::dbRollback(con), silent = TRUE)
  }, add = TRUE)
  suspendInterrupts({
    DBI::dbBegin(con)
    begun <- TRUE
    # Reading the transaction id fixes the snapshot (BEGIN alone does not),
    # and names this transaction on this connection as ledgr's own.
    id <- ledgr_diagnostic_transaction_id(con)
    if (is.environment(state)) state$diagnostic_read_transaction <- id
  })
  value <- read()
  finished <- TRUE
  value
}

# --- the decoder ---------------------------------------------------------------

# The clean holds of one run as logical rows, generated from the headers, the
# resolved axis and the anchors: every cell of a header's extent that is not
# a stored decision. Its position is the latest anchor of the opening, of a
# P1 through the pulse or of a P4 before it, and positive zero where the
# anchors (validated complete against the ledger) show none; its price is the
# sealed close. `instrument_id` and `header_ts` limit the cells generated,
# after the axis is resolved, so a filter never moves an ordinal.
#
# The member cells are read from the bars: the validation has shown that every
# omitted cell has a sealed bar, so a member's bar at a header pulse is its
# cell, its ordinal is the dictionary's, and its close comes with it. The
# position comes from the held intervals laid on the pulses (`hnet`), which
# has one row per held cell; no relation is joined once per cell to the
# anchors or to the whole bar table.
#
# `unproved` is the proof of this reconstruction, on the very `hx`, `dict`
# and held-nonmember cells the holds are generated from and before any
# instrument filter: the first header in scope whose resolved member list is
# not the one the strategy was handed, whose held nonmembers do not fill its
# cells, or one of whose held nonmembers has neither a stored decision nor a
# finite sealed close to generate its hold from. `suffix` holds those cells
# once: the proof counts them and the holds read them.
#
# A read of one cell whose decision is stored generates no hold: `point`
# closes the hold relations for it. The proof does not depend on `point`.
ledgr_diagnostic_holds_cte <- function(con, meta, axis_relation, instrument_id = NULL, header_ts = NULL) {
  run <- ledgr_diagnostic_key(con, meta$run_id)
  snapshot <- ledgr_diagnostic_key(con, meta$snapshot_id)
  wanted <- function(alias = "") {
    if (is.null(instrument_id)) "" else paste0(" AND ", alias, "instrument_id = ", ledgr_diagnostic_key(con, instrument_id))
  }
  one_cell <- !is.null(instrument_id) && !is.null(header_ts)
  open <- if (one_cell) " AND (SELECT open FROM point)" else ""
  suffix_keys <- "(instrument_id, ts_utc) IN (SELECT instrument_id, ts_utc FROM extras)"
  paste0(
    ledgr_diagnostic_axis_cte(con, meta, axis_relation, header_ts = header_ts), ", ",
    ledgr_sql(con, "xbar AS (SELECT ts_utc, instrument_id, close FROM {source}snapshot_bars WHERE snapshot_id = "), snapshot,
    " AND ", suffix_keys, "), ",
    ledgr_sql(con, "xstored AS (SELECT ts_utc, instrument_id COLLATE C AS instrument_id FROM {run}run_diagnostics WHERE run_id = "), run,
    " AND stage = 'decision' AND ", suffix_keys,
    ledgr_sql(con, " UNION ALL SELECT ts_utc, instrument_id COLLATE C FROM {run}run_diagnostic_implicit WHERE run_id = "), run,
    " AND ", suffix_keys, "), ",
    "suffix AS MATERIALIZED (SELECT x.ts_utc, x.base_seq, x.instrument_id, x.ordinal, b.close, b.ts_utc IS NOT NULL AS sealed, ",
    "NOT COALESCE(isfinite(b.close), FALSE) AND NOT EXISTS (SELECT 1 FROM xstored s ",
    "WHERE s.ts_utc = x.ts_utc AND s.instrument_id = x.instrument_id) AS lost FROM extras x ",
    "LEFT JOIN xbar b ON b.ts_utc = x.ts_utc AND b.instrument_id = x.instrument_id), ",
    "unproved AS (SELECT MIN(h.ts_utc) AS ts_utc FROM hx h ",
    "LEFT JOIN (SELECT ts_utc, COUNT(*) AS n, COUNT(*) FILTER (WHERE lost) AS lost FROM suffix GROUP BY ts_utc) x ",
    "ON x.ts_utc = h.ts_utc WHERE h.member_digest COLLATE C IS DISTINCT FROM h.axis_digest OR ",
    "h.cells <> h.member_n + COALESCE(x.n, 0) OR COALESCE(x.lost, 0) <> 0), ",
    ledgr_sql(con, "stored AS MATERIALIZED (SELECT ts_utc, instrument_id FROM {run}run_diagnostics "),
    "WHERE run_id = ", run, " AND stage = 'decision' AND instrument_id COLLATE C <> ''", wanted(),
    ledgr_sql(con, " UNION ALL SELECT ts_utc, instrument_id FROM {run}run_diagnostic_implicit WHERE run_id = "), run, wanted(), "), ",
    # `hdr` holds the one requested pulse.
    if (one_cell) "point AS MATERIALIZED (SELECT COUNT(*) = 0 AS open FROM stored WHERE ts_utc IN (SELECT ts_utc FROM hdr)), ",
    # A held interval is an anchor of a net other than positive zero, up to
    # the instrument's next anchor. Its pulses are a run of pulse numbers:
    # from the pulse after the last one before it to the last one before its
    # end.
    "hpos AS MATERIALIZED (SELECT ts_utc, slot, ROW_NUMBER() OVER (ORDER BY slot ASC) AS pidx FROM hx), ",
    "hrun AS (SELECT r.instrument_id, r.net, COALESCE(a.pidx, 0) + 1 AS i0, COALESCE(b.pidx, 0) AS i1 ",
    "FROM (SELECT instrument_id, net, lo, hi FROM arange WHERE (net <> 0 OR signbit(net))", wanted(), ") r ",
    "ASOF LEFT JOIN hpos a ON a.slot < r.lo ASOF LEFT JOIN hpos b ON b.slot < r.hi), ",
    "hnet AS MATERIALIZED (SELECT p.ts_utc, e.instrument_id, e.net FROM (SELECT instrument_id, net, ",
    "UNNEST(range(i0, i1 + 1)) AS pidx FROM hrun WHERE i1 >= i0) e JOIN hpos p ON p.pidx = e.pidx), ",
    ledgr_sql(con, "cells AS (SELECT h.ts_utc, h.base_seq, d.instrument_id, d.ordinal, b.close FROM {source}snapshot_bars b "),
    "JOIN (SELECT * FROM mspans WHERE TRUE", wanted(), ") s ",
    "ON s.instrument_id = b.instrument_id AND s.lo <= b.ts_utc AND b.ts_utc < s.hi ",
    "JOIN hx h ON h.ts_utc = b.ts_utc ",
    "JOIN (SELECT * FROM dict WHERE TRUE", wanted(), ") d ON d.ep = h.ep AND d.instrument_id = b.instrument_id ",
    "WHERE b.snapshot_id = ", snapshot, wanted("b."), " AND h.holds > 0", open, " UNION ALL ",
    "SELECT x.ts_utc, x.base_seq, x.instrument_id, x.ordinal, x.close FROM suffix x WHERE x.sealed", wanted("x."), open, "), ",
    "gaps AS (SELECT c.* FROM cells c WHERE NOT EXISTS (SELECT 1 FROM stored s ",
    "WHERE s.ts_utc = c.ts_utc AND s.instrument_id = c.instrument_id)), ",
    "held AS (SELECT g.ts_utc, g.base_seq, g.instrument_id, g.ordinal, g.close, COALESCE((SELECT n.net ",
    "FROM hnet n WHERE n.ts_utc = g.ts_utc AND n.instrument_id = g.instrument_id), 0.0) AS net FROM gaps g), ",
    "holds AS (SELECT ", run, " AS run_id, CAST(h.base_seq + h.ordinal AS INTEGER) AS diagnostic_seq, h.ts_utc, ",
    "h.instrument_id, 'decision' AS stage, 'recorded' AS outcome, 'decision_recorded' AS reason_code, ",
    "'decision_recorded' AS reasons, h.net AS \"target\", h.net AS quantity, h.close AS price, ",
    "'current_close' AS mark_source, 0::INTEGER AS mark_age, h.ts_utc AS decision_ts_utc, ",
    "NULL::TIMESTAMP AS execution_ts_utc, NULL::INTEGER AS event_seq, h.net AS target_before_risk, ",
    "h.net AS target_after_risk, h.net AS position_before, h.net AS position_after FROM held h)"
  )
}

ledgr_diagnostic_decode <- function(con, run_ids, stage = NULL, outcome = NULL,
                                    reason_code = NULL, mark_source = NULL,
                                    instrument_id = NULL, explain_ts_utc = NULL,
                                    include_strategy_intent = FALSE) {
  run_ids <- unique(as.character(run_ids))
  ledgr_diagnostic_require_coverage(
    con,
    run_ids
  )
  if (!is.null(instrument_id) && (length(instrument_id) != 1L || is.na(instrument_id))) {
    rlang::abort("`instrument_id` must be one non-missing value.", class = "ledgr_internal_error")
  }
  if (!is.null(explain_ts_utc) && (length(explain_ts_utc) != 1L || is.na(explain_ts_utc))) {
    rlang::abort("`explain_ts_utc` must be one non-missing time.", class = "ledgr_internal_error")
  }
  # A clean hold is a recorded decision at the current close; a filter that
  # excludes those constants asks for no hold, and none is generated.
  has <- function(values, constant) is.null(values) || constant %in% as.character(values)
  holds <- has(stage, "decision") && has(outcome, "recorded") &&
    has(reason_code, "decision_recorded") && has(mark_source, "current_close")
  read <- function(ids, with_holds) {
    where <- character()
    params <- list()
    add <- function(column, values) {
      result <- ledgr_diagnostic_add_in(where, params, column, values)
      where <<- result$where
      params <<- result$params
    }
    add("run_id COLLATE C", ids)
    add("stage", stage)
    add("outcome", outcome)
    add("reason_code", reason_code)
    add("mark_source", mark_source)
    if (!is.null(instrument_id)) {
      if (isTRUE(include_strategy_intent)) {
        where <- c(where, paste(
          "((instrument_id COLLATE C = ? AND stage IN ('decision', 'execution'))",
          "OR (instrument_id COLLATE C = '' AND stage = 'decision'",
          "AND reason_code = 'strategy_intent'))"
        ))
      } else {
        where <- c(where, "instrument_id COLLATE C = ?", "stage IN ('decision', 'execution')")
      }
      params <- c(params, list(as.character(instrument_id)))
    }
    if (!is.null(explain_ts_utc)) {
      where <- c(where, "((stage = 'decision' AND ts_utc = ?) OR (stage = 'execution' AND decision_ts_utc = ?))")
      time <- as.POSIXct(explain_ts_utc, tz = "UTC")
      params <- c(params, list(time, time))
    }
    prefix <- ""
    union <- ""
    if (with_holds) {
      meta <- ledgr_diagnostic_run_axis(con, ids)
      if (is.null(meta)) ledgr_diagnostic_abort_corrupt("decision-order evidence", ids)
      axis <- ledgr_diagnostic_register(con, "ledgr_diagnostic_axis_", meta$axis)
      on.exit(axis$release(), add = TRUE)
      prefix <- paste0("WITH ", ledgr_diagnostic_holds_cte(
        con, meta, axis$relation,
        instrument_id = if (is.null(instrument_id)) NULL else as.character(instrument_id),
        header_ts = explain_ts_utc
      ), " ")
      union <- " UNION ALL BY NAME SELECT * FROM holds"
    }
    order <- if (length(ids) > 1L) "run_id COLLATE C ASC, diagnostic_seq ASC" else "diagnostic_seq ASC"
    answer <- ledgr_diagnostic_db_get_query(
      con,
      paste0(
        prefix, "SELECT * FROM (", ledgr_diagnostic_logical_sql(con), union, ") logical ",
        if (length(where) > 0L) paste("WHERE", paste(where, collapse = " AND ")) else "",
        # The proof's branch: no row when the reconstruction is proved, and
        # one row at sequence zero, whatever the filters select, when not.
        if (with_holds) " UNION ALL BY NAME SELECT 0::INTEGER AS diagnostic_seq, ts_utc FROM unproved WHERE ts_utc IS NOT NULL" else "",
        " ORDER BY ", order
      ),
      params = params
    )
    if (with_holds && nrow(answer) > 0L && answer$diagnostic_seq[[1L]] <= 0L) {
      # A stored sequence is positive: a row before the proof's row is corrupt.
      if (answer$diagnostic_seq[[1L]] < 0L) ledgr_diagnostic_abort_corrupt("coverage", ids)
      ledgr_diagnostic_require_axis(answer$ts_utc[[1L]], ids)
    }
    # Avoid a vector per exceptional field on a million implicit holds.
    # Both reads have the same predicate and total order. Only physical
    # rows can have a payload, so the second read needs no hold CTE.
    at <- which(answer$outcome %in% c("stopped", "error") | answer$recorded_feature)
    answer$recorded_feature <- NULL
    answer$feature_identity <- vector("list", nrow(answer))
    answer$detail <- rep(list(list()), nrow(answer))
    answer$detail[answer$stage == "reconciliation"] <- list(NULL)
    if (length(at)) {
      where <- c(where, "(outcome IN ('stopped', 'error') OR feature_set_hash IS NOT NULL)")
      special <- ledgr_diagnostic_db_get_query(con, paste(
        ledgr_sql(con, "SELECT * FROM {run}run_diagnostics WHERE"),
        paste(where, collapse = " AND "), "ORDER BY", order), params = params)
      if (!identical(special$run_id, answer$run_id[at]) ||
          !identical(special$diagnostic_seq, answer$diagnostic_seq[at])) {
        ledgr_diagnostic_abort_corrupt("residual association", ids[[1L]])
      }
      records <- ledgr_diagnostic_records(special)
      answer$feature_identity[at] <- records$feature_identity
      answer$detail[at] <- records$detail
    }
    answer
  }
  rows <- if (!holds || length(run_ids) == 0L) {
    read(run_ids, FALSE)
  } else if (length(run_ids) == 1L) {
    # A cell has one decision. Where the one cell asked for has a stored
    # decision, that row is the answer and no hold is generated; its header's
    # member list is proved in the same statement either way.
    read(run_ids, TRUE)
  } else {
    # Holds are generated on one run's axis; several runs are read in run
    # order, as the stored rows are ordered.
    do.call(rbind, lapply(sort(run_ids, method = "radix"), read, with_holds = TRUE))
  }
  absent_sizing_reason <- rows$stage == "sizing" & !nzchar(rows$reasons)
  rows$reasons[absent_sizing_reason] <- NA_character_
  tibble::as_tibble(rows)
}

# The next sequence after everything the run has stored: physical rows, pair
# rows and the tails of the header intervals, whose holds are not stored.
ledgr_diagnostic_next_seq <- function(con, run_id) {
  row <- ledgr_diagnostic_db_get_query(
    con,
    paste0(
      "SELECT GREATEST(",
      ledgr_sql(con, "COALESCE((SELECT MAX(diagnostic_seq) FROM {run}run_diagnostics WHERE run_id = ?), 0), "),
      ledgr_sql(con, "COALESCE((SELECT MAX(decision_seq) FROM {run}run_diagnostic_implicit WHERE run_id = ?), 0), "),
      ledgr_sql(con, "COALESCE((SELECT MAX(execution_seq) FROM {run}run_diagnostic_implicit WHERE run_id = ?), 0), "),
      ledgr_sql(con, "COALESCE((SELECT MAX(base_seq + cells) FROM {run}run_diagnostic_pulses WHERE run_id = ?), 0)"),
      ") + 1 AS next_seq"
    ),
    params = list(run_id, run_id, run_id, run_id)
  )
  as.integer(row$next_seq[[1L]])
}

# Codec 4 contributes one row per residual, two per clean pair and
# one per omitted hold. Discovery checks the recorded extent and summary
# without resolving a market axis or certifying the logical trace.
ledgr_diagnostic_discovery_summary <- function(con, run_ids) {
  ids <- unique(as.character(run_ids))
  coverage <- ledgr_diagnostic_coverage_read(con, ids)
  summaries <- ledgr_diagnostic_summary_read(con, ids)
  marks <- paste(rep("?", length(ids)), collapse = ", ")
  counts <- ledgr_diagnostic_db_get_query(con, sprintf(ledgr_sql(con, paste(
    "WITH selected AS (SELECT run_id FROM {run}run_diagnostic_coverage WHERE run_id IN (%s)),",
    # Instrument decisions live inside the header's interval. Other stored
    # rows and the execution half of a clean pair each occupy a single slot.
    "items AS (SELECT run_id, diagnostic_seq AS lo, diagnostic_seq AS hi, 1 AS n,",
    "NOT (stage = 'decision' AND instrument_id COLLATE C <> '') AS slot FROM {run}run_diagnostics",
    "JOIN selected USING (run_id) UNION ALL",
    "SELECT run_id, execution_seq, execution_seq, 2, TRUE FROM {run}run_diagnostic_implicit",
    "JOIN selected USING (run_id) UNION ALL",
    "SELECT run_id, base_seq + 1, base_seq + cells, holds, TRUE FROM {run}run_diagnostic_pulses",
    "JOIN selected USING (run_id)),",
    "extent AS (SELECT run_id, sum(n) AS total FROM items GROUP BY run_id),",
    "slots AS (SELECT run_id, lo, hi, lag(hi, 1, 0) OVER",
    "(PARTITION BY run_id ORDER BY lo, hi) AS prev FROM items WHERE slot),",
    "span AS (SELECT run_id, max(hi) AS last_seq, bool_or(lo <> prev + 1 OR hi < lo) AS gap",
    "FROM slots GROUP BY run_id)",
    "SELECT run_id, coalesce(total, 0) AS total, coalesce(last_seq, 0) AS last_seq,",
    "coalesce(gap, FALSE) AS gap FROM selected LEFT JOIN extent USING (run_id)",
    "LEFT JOIN span USING (run_id)"
  ), format = TRUE), marks), params = as.list(ids))
  expected <- coverage$logical_count[match(counts$run_id, coverage$run_id)]
  bad <- counts$gap | counts$total != expected | counts$last_seq != expected
  if (any(bad)) ledgr_diagnostic_abort_corrupt("coverage", counts$run_id[which(bad)[1L]])
  summaries[c("run_id", "decisions", "stale", "frozen", "assumed")]
}

# Neither generated holds nor clean pairs can stop or freeze. Select the
# first stopped occurrence per instrument before ordering by sequence.
ledgr_diagnostic_stopped_ids <- function(con, run_ids) {
  ids <- unique(as.character(run_ids))
  rows <- ledgr_diagnostic_db_get_query(con, paste0(
    ledgr_sql(con, "SELECT run_id, instrument_id FROM {run}run_diagnostics WHERE run_id IN ("),
    paste(rep("?", length(ids)), collapse = ", "), ") AND outcome = 'stopped' AND instrument_id COLLATE C <> '' ",
    "GROUP BY run_id, instrument_id ORDER BY run_id, min(diagnostic_seq)"
  ), params = as.list(ids))
  split(as.character(rows$instrument_id), as.character(rows$run_id))
}

ledgr_diagnostic_frozen_marks <- function(con, run_ids) {
  ledgr_diagnostic_db_get_query(con, paste0(
    ledgr_sql(con, "SELECT run_id, ts_utc, instrument_id, quantity, price FROM {run}run_diagnostics "),
    "WHERE run_id IN (", paste(rep("?", length(run_ids)), collapse = ", "), ") ",
    "AND mark_source = 'frozen_close' AND quantity <> 0 AND NOT isnan(quantity) ",
    "AND (stage = 'decision' OR (stage = 'valuation' AND outcome = 'marked')) ",
    "ORDER BY run_id, instrument_id, ts_utc, diagnostic_seq"
  ), params = as.list(run_ids))
}
