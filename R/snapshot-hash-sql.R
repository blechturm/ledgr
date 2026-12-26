# Physical row order. Rule 6 retains the rule 5 scalar grammar and bar domain.
ledgr_snapshot_layout <- list(
  snapshot_bars = c(instrument_id = "s", ts_utc = "t", open = "n", high = "n", low = "n", close =
    "n", volume = "n"),
  snapshot_instruments = c(instrument_id = "s", symbol = "s", currency = "s", asset_class = "s",
    multiplier = "n", tick_size = "n", provider = "s", exchange_short_name = "s",
    instrument_id_policy = "s", source_priority = "s", source_text = "s"),
  snapshot_fact_families = c(family = "s", scope_id = "s", family_schema_version = "i", knowledge
    = "s", knowledge_assumption = "s", shape = "s", contract = "s", snapshot_bound = "l",
    upstream_vintage_bound = "l", calendar_id = "s", timezone = "s", coverage_start = "d",
    coverage_end = "d", schedule_basis = "s", provider = "s", provider_version = "s",
    calendar_name = "s", adapter_normalization_version = "i", declared_session_open = "s",
    declared_session_close = "s", schedule_source = "s", schedule_source_text = "s",
    schedule_source_metadata_id = "s", disposition = "s", invalid_observations = "s", acknowledged
    = "l", row_count = "i"),
  snapshot_source_metadata = c(family = "s", scope_id = "s", source_metadata_id = "s",
    canonical_build_id = "s", adapter_policy_version = "s", translation_policy_version = "s",
    source_membership_policy_version = "s", source_lifecycle_policy_version = "s",
    source_lineage_hash = "s", knowledge_policy = "s", representation_limit = "s",
    availability_lag_days = "i"),
  snapshot_session_overrides = c(venue_id = "s", session_date = "d", status = "s", session_open =
    "s", session_close = "s", knowledge_time = "t", source = "s", source_text = "s",
    source_metadata_id = "s"),
  snapshot_membership_sets = c(universe_id = "s", set_id = "s", effective_from = "t",
    knowledge_time = "t", complete = "l", effective_from_civil_date = "d",
    effective_from_calendar_id = "s", effective_from_timezone = "s", effective_from_venue_id =
    "s", knowledge_time_civil_date = "d", knowledge_time_calendar_id = "s",
    knowledge_time_timezone = "s", knowledge_time_venue_id = "s", source = "s", knowledge = "s",
    knowledge_reason = "s", source_text = "s", source_metadata_id = "s"),
  snapshot_membership = c(fact_id = "s", instrument_id = "s", universe_id = "s", set_id = "s",
    effective_from = "t", effective_to = "t", knowledge_time = "t", member = "l",
    effective_from_civil_date = "d", effective_from_calendar_id = "s", effective_from_timezone =
    "s", effective_from_venue_id = "s", effective_to_civil_date = "d", effective_to_calendar_id =
    "s", effective_to_timezone = "s", effective_to_venue_id = "s", knowledge_time_civil_date =
    "d", knowledge_time_calendar_id = "s", knowledge_time_timezone = "s", knowledge_time_venue_id
    = "s", source = "s", knowledge = "s", knowledge_reason = "s", source_text = "s",
    source_metadata_id = "s"),
  snapshot_trading_status = c(fact_id = "s", instrument_id = "s", effective_from = "t",
    effective_to = "t", knowledge_time = "t", status = "s", source = "s", precedence = "i",
    revision_id = "s", supersedes_fact_id = "s", effective_from_civil_date = "d",
    effective_from_calendar_id = "s", effective_from_timezone = "s", effective_from_venue_id =
    "s", effective_to_civil_date = "d", effective_to_calendar_id = "s", effective_to_timezone =
    "s", effective_to_venue_id = "s", knowledge_time_civil_date = "d", knowledge_time_calendar_id
    = "s", knowledge_time_timezone = "s", knowledge_time_venue_id = "s", knowledge = "s",
    knowledge_reason = "s", source_text = "s", source_metadata_id = "s"),
  snapshot_lifetime = c(fact_id = "s", instrument_id = "s", effective_from = "t", effective_to =
    "t", knowledge_time = "t", assertion = "s", terminal_event = "s", effective_from_civil_date =
    "d", effective_from_calendar_id = "s", effective_from_timezone = "s", effective_from_venue_id
    = "s", effective_to_civil_date = "d", effective_to_calendar_id = "s", effective_to_timezone =
    "s", effective_to_venue_id = "s", knowledge_time_civil_date = "d", knowledge_time_calendar_id
    = "s", knowledge_time_timezone = "s", knowledge_time_venue_id = "s", source = "s", knowledge =
    "s", knowledge_reason = "s", source_text = "s", source_metadata_id = "s"),
  snapshot_equity_corporate_actions = c(fact_id = "s", subtype = "s", parent_instrument_id = "s",
    entitlement_time = "t", effective_time = "t", knowledge_time = "t", payment_time = "t",
    complete = "l", refusal_reason = "s", provenance_tier = "s", upstream_build_id = "s",
    bar_vintage_id = "s", gross_cash_per_parent_unit = "n", gross_cash_validated = "l",
    recipient_instrument_id = "s", recipient_identity_validated = "l",
    recipient_quantity_per_parent_unit = "n", recipient_quantity_validated = "l",
    entitlement_time_civil_date = "d", entitlement_time_calendar_id = "s",
    entitlement_time_timezone = "s", entitlement_time_venue_id = "s", effective_time_civil_date =
    "d", effective_time_calendar_id = "s", effective_time_timezone = "s", effective_time_venue_id
    = "s", knowledge_time_civil_date = "d", knowledge_time_calendar_id = "s",
    knowledge_time_timezone = "s", knowledge_time_venue_id = "s", payment_time_civil_date = "d",
    payment_time_calendar_id = "s", payment_time_timezone = "s", payment_time_venue_id = "s",
    source = "s", knowledge = "s", knowledge_reason = "s", source_text = "s", source_metadata_id =
    "s"),
  snapshot_sessions = c(venue_id = "s", session_date = "d", effective_from = "t", effective_to =
    "t", knowledge_time = "t", status = "s", session_open = "t", session_close = "t", source =
    "s", knowledge = "s", knowledge_reason = "s", source_text = "s", source_metadata_id = "s"),
  snapshot_observation_quarantine = c(quarantine_id = "s", supplied_instrument_id = "s",
    supplied_ts_utc = "t", reason = "s", source = "s", disposition = "s"),
  snapshot_observation_fields = c(quarantine_id = "s", field_name = "s", ordinal = "i", kind =
    "s", state = "s", text = "s", integer_value = "i", number = "n", flag = "l", zone = "s",
    backing = "s"),
  snapshot_observation_levels = c(field_name = "s", level_index = "i", label = "s")
)

ledgr_snapshot_keys <- list(
  snapshot_bars = c("instrument_id", "ts_utc"),
  snapshot_instruments = c("instrument_id"),
  snapshot_fact_families = c("family", "scope_id"),
  snapshot_source_metadata = c("family", "scope_id", "source_metadata_id"),
  snapshot_session_overrides = c("venue_id", "session_date"),
  snapshot_membership_sets = c("universe_id", "set_id"),
  snapshot_membership = c("fact_id"),
  snapshot_trading_status = c("fact_id"),
  snapshot_lifetime = c("fact_id"),
  snapshot_equity_corporate_actions = c("fact_id"),
  snapshot_sessions = c("venue_id", "session_date"),
  snapshot_observation_quarantine = c("quarantine_id"),
  snapshot_observation_fields = c("quarantine_id", "field_name"),
  snapshot_observation_levels = c("field_name", "level_index")
)

ledgr_r5_layout <- ledgr_snapshot_layout[!startsWith(names(ledgr_snapshot_layout), "snapshot_observation_") &
                                          names(ledgr_snapshot_layout) != "snapshot_instruments"]
ledgr_r5_keys <- ledgr_snapshot_keys[names(ledgr_r5_layout)]

ledgr_r5_identifier <- function(x) paste0('"', x, '"')

ledgr_r5_query <- function(con, sql, params = NULL) {
  if (is.null(params)) DBI::dbGetQuery(con, sql) else DBI::dbGetQuery(con, sql, params = params)
}

# Validation is data, never exception text. The counts pass checks before
# converting any timestamp, including boundary keys. Driver errors propagate.
ledgr_snapshot_invalid_sql <- function(fields, bars) {
  cols <- ledgr_r5_identifier(names(fields))
  time <- cols[fields == "t"]
  day <- cols[fields == "d"]
  num <- cols[fields == "n"]
  any_bad <- function(terms) {
    if (!length(terms)) return("FALSE")
    paste0("coalesce(system.main.bool_or(", paste(terms, collapse = " OR "), "), FALSE)")
  }
  c(any_bad(c(if (length(time)) sprintf(
    '(NOT system.main.isfinite(%1$s) OR system.main."%%"(system.main.epoch_us(%1$s), 1000000) <> 0)', time),
    if (length(day)) sprintf("NOT system.main.isfinite(%s)", day))),
    any_bad(if (length(num)) sprintf(if (bars) "NOT system.main.isfinite(%s)" else "system.main.isinf(%s)", num)))
}

ledgr_r5_row <- function(fields, bars = FALSE) {
  cols <- ledgr_r5_identifier(names(fields))
  args <- vapply(seq_along(cols), function(i) {
    x <- cols[[i]]
    switch(fields[[i]],
      s = x, i = x, l = x,
      t = sprintf('system.main."//"(system.main.epoch_us(%s), 1000000)', x),
      d = sprintf("system.main.date_diff('day', DATE '1970-01-01', %s)", x),
      n = if (bars) x else sprintf("CASE WHEN system.main.isnan(%1$s) THEN NULL ELSE %1$s END", x)
    )
  }, "")
  numbers <- cols[fields == "n"]
  if (length(numbers)) {
    masks <- sprintf("CASE WHEN system.main.signbit(%s) AND %s = 0::DOUBLE THEN %d ELSE 0 END",
                     numbers, numbers, 2^(seq_along(numbers) - 1L))
    mask <- Reduce(function(a, b) paste0('system.main."+"(', a, ', ', b, ')'), masks)
    args <- c(args, paste0("(", mask, ")::TINYINT"))
  }
  paste0("system.main.row(", paste(args, collapse = ", "), ")")
}

ledgr_r5_bytes <- function(order = "rn ASC NULLS LAST", row = "content") {
  paste0("system.main.create_sort_key(system.main.list(", row, " ORDER BY ", order, "), ",
         "'ASC NULLS LAST')")
}

.ledgr_r5_engine <- new.env(parent = emptyenv())

ledgr_r5_engine_read <- function(con) {
  columns <- c(s = "s", i = "i", b = "l", t = "t", d = "d", n = "n")
  ledgr_r5_query(con, paste0(
    "WITH witness(rn, s, i, b, t, d, n) AS (VALUES ",
    "(1, system.main.concat('B\u00dc\u00e9', system.main.repeat('x', 257)), '-17'::INTEGER, TRUE, ",
    "TIMESTAMP '1969-12-31 23:59:59', DATE '1969-12-30', '-0.0'::DOUBLE), ",
    "(2, '', 3::INTEGER, FALSE, TIMESTAMP '1970-01-01', DATE '1970-01-02', '-1.5'::DOUBLE), ",
    "(3, NULL, NULL, NULL, NULL, NULL, NULL)), ",
    "numbered AS (SELECT rn, ", ledgr_r5_row(columns), " AS content FROM witness), ",
    "bytes AS (SELECT ", ledgr_r5_bytes(), " AS b FROM numbered) ",
    "SELECT system.main.hex(b) AS bytes, system.main.sha256(b) AS digest FROM bytes"
  ))
}

ledgr_r5_require_engine <- function(con) {
  generation <- ledgr_snapshot_verified_generation()$nonce
  if (identical(.ledgr_r5_engine$generation, generation)) return(invisible(NULL))
  observed <- ledgr_r5_engine_read(con)
  # Independent R byte grammar: one long UTF-8 string, two signed numeric
  # cases, all other field types, and one all-missing row.
  pin <- paste0(
    "01010143C49DC4AA", strrep("79", 257L),
    "00017FFFFFEF0101017FFFFFFFFFFFFFFF017FFFFFFFFFFFFFFE0180000000000000000181",
    "01010001800000030100018000000000000000018000000000000001014007FFFFFFFFFFFF0180",
    "01020202020202018000"
  )
  if (!identical(observed$bytes, pin) ||
      !identical(observed$digest, "532f3c89d8ec370edf97f830fcb3746b1415eab7fd6d016312358549f30cece0")) {
    rlang::abort("DuckDB binary encoding does not match snapshot hash rule 6.",
                 class = c("ledgr_snapshot_hash_engine_incompatible", "ledgr_invalid_state"))
  }
  .ledgr_r5_engine$generation <- generation
  invisible(NULL)
}

ledgr_r5_store <- function(con, catalog) {
  if (is.null(catalog)) {
    catalog <- ledgr_source_database(con)$name
  }
  tables <- c(names(ledgr_snapshot_layout), "snapshots")
  # Only the catalogue is connection-dependent; schema and table names are
  # fixed, quoted package identifiers.
  prefix <- paste0(as.character(DBI::dbQuoteIdentifier(con, catalog)), '."main".')
  relation <- stats::setNames(paste0(prefix, ledgr_r5_identifier(tables)), tables)
  list(catalog = catalog, relation = relation)
}

ledgr_r5_catalogue <- function(con, source) {
  tables <- names(source$relation)
  filter_sql <- paste0(
    " WHERE system.main.encode(database_name) = system.main.encode(?::VARCHAR) ",
    "AND system.main.encode(schema_name) = 'main'::BLOB AND table_name IN (",
    paste0("'", tables, "'", collapse = ", "), ")"
  )
  # A valid format marker alone does not certify key uniqueness or bound types.
  # Both facts are read from the exact catalogue used for data, including ATTACH.
  meta <- ledgr_r5_query(con, paste0(
    "SELECT table_name, column_name, data_type, NULL::VARCHAR[] AS pk ",
    "FROM system.main.duckdb_columns()", filter_sql,
    " UNION ALL SELECT table_name, NULL, NULL, constraint_column_names ",
    "FROM system.main.duckdb_constraints()", filter_sql, " AND constraint_type = 'PRIMARY KEY'"
  ), list(source$catalog, source$catalog))
  type <- c(s = "VARCHAR", i = "INTEGER", l = "BOOLEAN", n = "DOUBLE", t = "TIMESTAMP", d = "DATE")
  vapply(names(ledgr_snapshot_layout), function(table) {
    section <- meta[meta$table_name == table, , drop = FALSE]
    fields <- c(snapshot_id = "s", ledgr_snapshot_layout[[table]])
    actual <- section$data_type[match(names(fields), section$column_name)]
    if (!identical(actual, unname(type[fields]))) {
      rlang::abort(sprintf("Invalid snapshot hash projection types for %s.", table),
                   class = c("ledgr_snapshot_hash_encoding_invalid", "ledgr_invalid_state"))
    }
    key <- c("snapshot_id", ledgr_snapshot_keys[[table]])
    any(vapply(section$pk, function(pk) {
      is.character(pk) &&
        identical(sort(pk, method = "radix"), sort(key, method = "radix"))
    }, FALSE))
  }, FALSE, USE.NAMES = TRUE)
}

ledgr_r5_snapshot_filter <- "system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"

ledgr_r5_key_expr <- function(keys, fields) {
  cols <- ledgr_r5_identifier(keys)
  text <- fields[keys] == "s"
  cols[text] <- paste0("system.main.encode(", cols[text], ")")
  cols
}

ledgr_r5_counts <- function(con, source, id, key_proven) {
  ordinary <- names(ledgr_r5_layout)
  selections <- vapply(ordinary, function(table) {
    keys <- ledgr_r5_keys[[table]]
    expr <- ledgr_r5_key_expr(keys, ledgr_r5_layout[[table]])
    valid <- "TRUE"
    if (!key_proven[[table]]) {
      valid <- paste0(
        "system.main.count(*) = system.main.count(DISTINCT system.main.row(",
        paste(expr, collapse = ", "), ")) AND system.main.count(*) = system.main.count(*) FILTER (WHERE ",
        paste(ledgr_r5_identifier(keys), "IS NOT NULL", collapse = " AND "), ")"
      )
    }
    bad <- ledgr_snapshot_invalid_sql(ledgr_r5_layout[[table]], table == "snapshot_bars")
    paste0("SELECT '", table, "' AS section, ", bad[1], " AS bad_time, ", bad[2],
           " AS bad_number, system.main.count(*) AS n, ", valid,
           " AS key_valid FROM ", source$relation[[table]], " WHERE ", ledgr_r5_snapshot_filter)
  }, "")
  ins <- paste0("SELECT 'snapshot_instruments', FALSE, FALSE, system.main.count(*), TRUE FROM ",
                source$relation[["snapshot_instruments"]], " WHERE ", ledgr_r5_snapshot_filter)
  evidence <- c("snapshot_observation_quarantine", "snapshot_observation_fields", "snapshot_observation_levels")
  presence <- paste0("EXISTS (SELECT 1 FROM ", source$relation[evidence], " WHERE ",
                     ledgr_r5_snapshot_filter, ")", collapse = " OR ")
  q <- paste0("SELECT 'snapshot_observation_quarantine', FALSE, FALSE, CAST(",
              presence, " AS BIGINT), TRUE")
  # Include fixed empty-section digests in this round trip. They cover only
  # an empty framing string, never inferred absence from the fact headers.
  result <- ledgr_r5_query(con, paste0(
    "SELECT *, CASE WHEN n = 0 THEN system.main.sha256(",
    "system.main.concat(CASE WHEN section = 'snapshot_bars' THEN 'LEDGR-R5-SECTION:' ELSE 'LEDGR-R6-SECTION:' END, section, ':0:0:')) END AS empty_digest FROM (",
    paste(c(selections, ins, q), collapse = " UNION ALL "), ") AS counted"
  ), rep(list(id), length(selections) + 1L + length(evidence)))
  if (any(result$bad_time)) {
    rlang::abort("Snapshot timestamps and dates must be finite whole values.",
                 class = c("ledgr_snapshot_hash_invalid_timestamp", "ledgr_invalid_state"))
  }
  if (any(result$bad_number)) {
    rlang::abort("Non-finite numeric encountered while hashing snapshot.",
                 class = c("ledgr_snapshot_hash_encoding_invalid", "ledgr_invalid_state"))
  }
  if (!all(result$key_valid)) {
    ledgr_snapshot_hash_order_abort("Snapshot hash identity keys must be nonmissing and unique.")
  }
  list(n = stats::setNames(as.numeric(result$n), result$section),
       empty_digest = stats::setNames(result$empty_digest, result$section))
}

ledgr_snapshot_domain <- function(table) {
  if (identical(table, "snapshot_bars")) "LEDGR-R5-" else "LEDGR-R6-"
}

ledgr_r5_block_sql <- function(table, row, order, from, offset = 0) {
  paste0('WITH numbered AS (SELECT system.main."+"(', format(offset, scientific = FALSE, trim = TRUE),
         ", system.main.row_number() OVER (ORDER BY ", order, ")) AS rn, ", row, " AS content FROM ", from,
         ') SELECT system.main."//"(system.main."-"(rn, 1), ', ledgr_snapshot_hash_block_rows,
         ' ) AS block_no, system.main.count(*) AS n, system.main.sha256(system.main."||"(',
         "system.main.encode(system.main.concat('", ledgr_snapshot_domain(table), "BLOCK:", table, ":', block_no, ':', n, ':')), ",
         ledgr_r5_bytes(), ")) AS digest FROM numbered GROUP BY block_no")
}

ledgr_r5_single_block_sql <- function(table, row, order, from) {
  # One logical block needs no window numbering or GROUP BY. Keep the same
  # ordered list and block number; the caller checks the returned row count.
  paste0("SELECT 0::BIGINT AS block_no, system.main.count(*) AS n, system.main.sha256(system.main.\"||\"(",
         "system.main.encode(system.main.concat('", ledgr_snapshot_domain(table), "BLOCK:", table, ":0:', n, ':')), ",
         ledgr_r5_bytes(order, row), ")) AS digest FROM ", from)
}

ledgr_r5_section_sql <- function(table, query) {
  paste0("SELECT '", table, "' AS section, COALESCE(system.main.sum(n), 0)::BIGINT AS n, ",
         "system.main.count(*) AS blocks, system.main.sha256(system.main.concat('", ledgr_snapshot_domain(table), "SECTION:", table, ":', ",
         "COALESCE(system.main.sum(n), 0), ':', system.main.count(*), ':', ",
         "COALESCE(system.main.string_agg(digest, '' ORDER BY block_no ASC NULLS LAST), ''))) AS digest ",
         "FROM (", query, ") AS blocks")
}

ledgr_r5_composite_boundary_sql <- function(from, keys, fields, columns, batch_rows) {
  # Count first-key groups before ordering their rows. Only the groups
  # containing a physical boundary need to sort on the second key.
  expr <- ledgr_r5_key_expr(keys, fields)
  paste0(
    "WITH key_counts AS (SELECT ", expr[[1L]], " AS key_prefix, system.main.count(*) AS n FROM ", from,
    " GROUP BY key_prefix), indexed AS (SELECT key_prefix, n, system.main.\"-\"(",
    "system.main.sum(n) OVER (ORDER BY key_prefix ASC NULLS LAST ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)::BIGINT, n)",
    " AS offset_rows FROM key_counts), needed AS (SELECT key_prefix, offset_rows FROM indexed WHERE offset_rows = 0 OR ",
    'system.main."//"(system.main."-"(system.main."+"(offset_rows, n), 1), ', batch_rows,
    ') > system.main."//"(system.main."-"(offset_rows, 1), ', batch_rows, ")), source_rows AS (SELECT ",
    paste(columns, collapse = ", "), " FROM ", from, ") ",
    'SELECT system.main."+"(offset_rows, system.main.row_number() OVER (PARTITION BY key_prefix ORDER BY ',
    expr[[2L]], " ASC NULLS LAST)) AS rn, ", paste(columns, collapse = ", "),
    " FROM source_rows JOIN needed ON ", expr[[1L]], " = needed.key_prefix"
  )
}

ledgr_r5_batch_ranges <- function(con, from, id, keys, fields, order, n, batch_rows) {
  type <- unname(fields[keys])
  columns <- ledgr_r5_identifier(keys)
  boundary_value <- mapply(function(col, kind) {
    switch(kind,
      s = col,
      t = sprintf("CASE WHEN system.main.isfinite(%1$s) THEN system.main.epoch_us(%1$s)::VARCHAR END AS %1$s", col),
      d = sprintf(paste0("CASE WHEN system.main.isfinite(%1$s) THEN ",
        "system.main.date_diff('day', DATE '1970-01-01', %1$s)::VARCHAR END AS %1$s"), col)
    )
  }, columns, type, USE.NAMES = FALSE)
  composite <- length(keys) == 2L
  rows <- if (composite) ledgr_r5_composite_boundary_sql(from, keys, fields, columns, batch_rows) else paste0(
    "SELECT system.main.row_number() OVER (ORDER BY ", order, ") AS rn, ",
    paste(columns, collapse = ", "), " FROM ", from
  )
  sql <- paste0(
    "SELECT rn, ", paste(boundary_value, collapse = ", "),
    " FROM (", rows, ") AS ordered ",
    'WHERE system.main."%"(system.main."-"(rn, 1), ', batch_rows, ") = 0 ORDER BY rn ASC NULLS LAST"
  )
  plan <- ledgr_r5_query(con, sql, rep(list(id), if (composite) 2L else 1L))
  if (!identical(as.numeric(plan$rn), as.numeric(seq.int(1, n, by = batch_rows)))) {
    ledgr_snapshot_hash_order_abort("Snapshot hash batch boundary positions changed during verification.")
  }
  if (anyNA(plan[keys])) {
    rlang::abort("Snapshot hash batch boundary has an invalid timestamp or date.",
                 class = c("ledgr_snapshot_hash_invalid_timestamp", "ledgr_invalid_state"))
  }
  plan
}

ledgr_r5_select_range <- function(from, id, keys, cast, text_cols, lo, hi) {
  # Tuple range comparison is not portable to DuckDB 2.0.0. Disjoint
  # scalar branches also let the optimiser reason about the component keys
  # before numbering the rows. The tail has no upper endpoint.
  compare <- function(j, op, value) {
    sql <- paste(keys[[j]], op, cast[[j]])
    params <- list(value)
    if (!is.na(text_cols[[j]])) {
      # The additional explicit binary VARCHAR predicate allows row-group
      # pruning. The BLOB comparison remains the canonical predicate.
      sql <- paste(text_cols[[j]], 'COLLATE "binary"', op, "?::VARCHAR AND", sql)
      params <- rep(params, 2L)
    }
    list(sql = sql, params = params)
  }
  scan <- function(...) {
    bound <- list(...)
    list(sql = paste(from, "AND", paste(vapply(bound, `[[`, "", "sql"), collapse = " AND ")),
         params = c(list(id), unlist(lapply(bound, `[[`, "params"), recursive = FALSE)))
  }
  if (length(keys) > 2L) {
    # Text-only scope keys. Compare encoded components lexicographically.
    bound <- function(values, lower) {
      suffix <- compare(length(keys), if (lower) ">=" else "<", values[[length(keys)]])
      for (j in rev(seq_len(length(keys) - 1L))) {
        a <- compare(j, if (lower) ">" else "<", values[[j]])
        b <- compare(j, "=", values[[j]])
        suffix <- list(sql = paste0("(", a$sql, " OR (", b$sql, " AND ", suffix$sql, "))"),
                       params = c(a$params, b$params, suffix$params))
      }
      suffix
    }
    return(if (is.null(hi)) scan(bound(lo, TRUE)) else scan(bound(lo, TRUE), bound(hi, FALSE)))
  }
  if (length(keys) == 1L) {
    lower <- compare(1L, ">=", lo[[1L]])
    return(if (is.null(hi)) scan(lower) else scan(lower, compare(1L, "<", hi[[1L]])))
  }
  eq <- compare(1L, "=", lo[[1L]])
  lower <- compare(2L, ">=", lo[[2L]])
  between <- compare(1L, ">", lo[[1L]])
  if (!is.null(hi) && identical(lo[[1L]], hi[[1L]])) {
    return(scan(eq, lower, compare(2L, "<", hi[[2L]])))
  }
  first <- scan(eq, lower)
  parts <- if (is.null(hi)) list(first, scan(between)) else list(
    first,
    scan(between, compare(1L, "<", hi[[1L]])),
    scan(compare(1L, "=", hi[[1L]]), compare(2L, "<", hi[[2L]]))
  )
  list(sql = paste(vapply(parts, `[[`, "", "sql"), collapse = " UNION ALL "),
       params = unlist(lapply(parts, `[[`, "params"), recursive = FALSE))
}

ledgr_r5_batched_section <- function(con, table, from, id, fields, keys, n, batch_rows) {
  expr <- ledgr_r5_key_expr(keys, fields)
  order <- paste(expr, "ASC NULLS LAST", collapse = ", ")
  plan <- ledgr_r5_batch_ranges(con, from, id, keys, fields, order, n, batch_rows)
  lo <- plan[keys]
  # Bind timestamp endpoints as exact microsecond integers, not R doubles.
  param <- vapply(unname(fields[keys]), function(kind) {
    switch(kind,
      s = "system.main.encode(?::VARCHAR)", t = "system.main.make_timestamp(?::BIGINT)",
      d = 'system.main."+"(DATE \'1970-01-01\', ?::INTEGER)'
    )
  }, "")
  text_cols <- ifelse(fields[keys] == "s", ledgr_r5_identifier(keys), NA_character_)
  blocks <- ceiling(n / ledgr_snapshot_hash_block_rows)
  digests <- character(blocks)
  row <- ledgr_r5_row(fields, bars = identical(table, "snapshot_bars"))
  # One query per bounded physical batch, not per row. Retain only the
  # compact block digests; a whole-table list aggregate defeats the cap.
  for (i in seq_len(nrow(lo))) {
    offset <- as.numeric(plan$rn[[i]]) - 1
    last <- i == nrow(lo)
    range <- ledgr_r5_select_range(paste("SELECT", paste(ledgr_r5_identifier(names(fields)), collapse = ", "),
                                         "FROM", from), id, expr, param, text_cols, as.list(lo[i, , drop = FALSE]),
                                   if (!last) as.list(lo[i + 1L, , drop = FALSE]))
    batch <- ledgr_r5_query(con, ledgr_r5_block_sql(table, row, order, paste0("(", range$sql, ") AS batch"), offset),
                            unname(range$params))
    at <- as.numeric(batch$block_no) + 1
    want <- seq.int(offset / ledgr_snapshot_hash_block_rows + 1,
                    min(blocks, (offset + batch_rows) / ledgr_snapshot_hash_block_rows))
    expected <- pmin(ledgr_snapshot_hash_block_rows, n - (at - 1) * ledgr_snapshot_hash_block_rows)
    if (!identical(sort(at), as.numeric(want)) || !identical(as.numeric(batch$n), expected)) {
      ledgr_snapshot_hash_order_abort("Snapshot hash range no longer matches its logical block positions.")
    }
    digests[at] <- batch$digest
  }
  payload <- paste0(ledgr_snapshot_domain(table), "SECTION:", table, ":", format(n, scientific = FALSE, trim = TRUE),
                    ":", format(blocks, scientific = FALSE, trim = TRUE), ":", paste(digests, collapse = ""))
  ledgr_r5_query(con, "SELECT system.main.sha256(?::VARCHAR) AS digest", list(payload))$digest[[1L]]
}

ledgr_r5_sections <- function(con, source, id, counts, batch_rows) {
  tables <- names(ledgr_r5_layout)
  sections <- stats::setNames(character(length(tables)), tables)
  # The count query already established emptiness for this snapshot. No SQL
  # UNION arm is needed to hash a fixed section framing string.
  empty <- tables[counts$n[tables] == 0]
  sections[empty] <- counts$empty_digest[empty]
  counts <- counts$n
  small <- tables[counts[tables] > 0 & counts[tables] <= batch_rows]
  query <- vapply(small, function(table) {
    fields <- ledgr_r5_layout[[table]]
    from <- paste(source$relation[[table]], "WHERE", ledgr_r5_snapshot_filter)
    row <- ledgr_r5_row(fields, bars = identical(table, "snapshot_bars"))
    order <- paste(ledgr_r5_key_expr(ledgr_r5_keys[[table]], fields), "ASC NULLS LAST", collapse = ", ")
    block <- if (counts[[table]] <= ledgr_snapshot_hash_block_rows) {
      ledgr_r5_single_block_sql(table, row, order, from)
    } else {
      ledgr_r5_block_sql(table, row, order, from)
    }
    ledgr_r5_section_sql(table, block)
  }, "")
  # Fuse tiny sections without making the query larger than one physical
  # batch. The loop is over the fixed set of projections, not stored rows.
  group <- integer(length(small))
  current <- total <- 0L
  for (i in seq_along(small)) {
    rows <- counts[[small[[i]]]]
    if (total + rows > batch_rows) {
      current <- current + 1L
      total <- 0L
    }
    group[[i]] <- current
    total <- total + rows
  }
  for (ix in split(seq_along(query), group)) {
    params <- rep(list(id), sum(counts[small[ix]] > 0))
    got <- ledgr_r5_query(con, paste(query[ix], collapse = " UNION ALL "), if (length(params)) params)
    n <- unname(counts[got$section])
    if (!identical(as.numeric(got$n), n) ||
        !identical(as.numeric(got$blocks), ceiling(n / ledgr_snapshot_hash_block_rows))) {
      ledgr_snapshot_hash_order_abort("Snapshot hash query row count changed during verification.")
    }
    sections[got$section] <- got$digest
  }
  for (table in tables[counts[tables] > batch_rows]) {
    from <- paste(source$relation[[table]], "WHERE", ledgr_r5_snapshot_filter)
    sections[[table]] <- ledgr_r5_batched_section(con, table, from, id, ledgr_r5_layout[[table]],
                                                 ledgr_r5_keys[[table]], counts[[table]], batch_rows)
  }
  sections
}
