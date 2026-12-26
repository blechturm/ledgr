ledgr_observation_invalid <- function() {
  rlang::abort("Malformed retained observation or field evidence.",
               class = c("ledgr_snapshot_observation_invalid", "ledgr_invalid_state"))
}

ledgr_observation_keys <- c("instrument_id", "ts_utc", "open", "high", "low", "close", "volume")

# Expand by column, never by event. Retained originals are independent
# of the instrument, clock and prices that passed the bar parser.
ledgr_observation_fields <- function(df, index) {
  n <- length(index)
  columns <- enc2utf8(names(df))
  refuse <- function(key, kind) {
    rlang::abort(sprintf("Cannot retain observation field '%s' (%s). Supply a plain scalar column.", key, kind),
                 class = c("ledgr_invalid_observation_field", "ledgr_invalid_args"))
  }
  if (anyNA(columns) || any(!nzchar(columns)) || anyDuplicated(columns)) refuse("names", "ambiguous")
  fields <- ledgr_native_empty(ledgr_snapshot_layout$snapshot_observation_fields, n * length(columns))
  dictionary <- list(ledgr_native_empty(ledgr_snapshot_layout$snapshot_observation_levels))
  for (j in seq_along(columns)) {
    x <- df[[j]]
    key <- columns[j]
    cls <- attr(x, "class", exact = TRUE)
    kind <- if (is.null(cls)) typeof(x) else if (identical(cls, c("POSIXct", "POSIXt"))) "POSIXct" else
      if (identical(cls, "Date")) "Date" else if (identical(cls, "factor")) "factor" else
      if (identical(cls, c("ordered", "factor"))) "ordered" else refuse(key, paste(cls, collapse = "/"))
    factor <- kind %in% c("factor", "ordered")
    temporal <- kind %in% c("Date", "POSIXct")
    allowed <- c(if (factor) "levels", if (!is.null(cls)) "class", if (kind == "POSIXct") "tzone")
    if (any(!names(attributes(x)) %in% allowed) || isS4(x) ||
        (temporal && !typeof(x) %in% c("integer", "double")) ||
        (!temporal && !factor && !kind %in% c("logical", "integer", "double", "character"))) refuse(key, kind)
    at <- seq_len(n) + (j - 1L) * n
    fields$field_name[at] <- key
    fields$ordinal[at] <- j
    fields$kind[at] <- kind
    if (temporal) {
      fields$backing[at] <- typeof(x)
      zone <- attr(x, "tzone", exact = TRUE)
      if (!is.null(zone)) {
        if (!is.character(zone) || length(zone) != 1L || is.na(zone)) refuse(key, kind)
        fields$zone[at] <- zone
      }
    }
    if (factor) {
      labels <- levels(x)
      if (typeof(x) != "integer" || !is.character(labels) || anyDuplicated(labels)) refuse(key, kind)
      if (length(labels)) dictionary[[length(dictionary) + 1L]] <-
        data.frame(field_name = key, level_index = seq_along(labels), label = enc2utf8(labels))
    }
    attributes(x) <- NULL
    v <- x[index]
    state <- ifelse(is.na(v), "na", "value")
    if (kind == "double") {
      state[is.nan(v)] <- "nan"
      state[is.infinite(v) & v > 0] <- "pos_inf"
      state[is.infinite(v) & v < 0] <- "neg_inf"
      v[state != "value"] <- NA_real_
    }
    if (temporal && any(is.nan(v) | is.infinite(v))) refuse(key, kind)
    if (factor && any(v < 1L | v > length(labels), na.rm = TRUE)) refuse(key, kind)
    fields$state[at] <- state
    slot <- switch(kind, character = "text", integer = , factor = , ordered = "integer_value",
                   logical = "flag", "number")
    fields[[slot]][at] <- if (kind == "character") enc2utf8(v) else v
  }
  list(fields = fields, levels = do.call(rbind, dictionary))
}

ledgr_cell_hashes <- function(fields, levels) {
  layout <- ledgr_snapshot_layout$snapshot_observation_fields[-(1:3)]
  suffix <- "''::BLOB"
  join <- ""
  con <- ledgr_admission_connection()
  if (nrow(levels)) {
    handle <- ledgr_diagnostic_register(con, "ledgr_levels_", levels)
    on.exit(handle$release())
    key <- ledgr_native_key(c(level_index = "i", label = "s"))
    join <- paste0(" LEFT JOIN (SELECT field_name, unhex(string_agg(hex(", key,
      "), '' ORDER BY level_index)) AS suffix FROM temp.main.", handle$relation,
      " GROUP BY field_name) d USING(field_name)")
    suffix <- "coalesce(suffix, ''::BLOB)"
  }
  sql <- paste0("SELECT sha256(encode('LEDGR-R6-CELL:') || ", ledgr_native_key(layout),
    " || ", suffix, ") AS h FROM @input", join, " ORDER BY input_index")
  ledgr_native_query(cbind(fields, input_index = seq_len(nrow(fields))), sql, con)$h
}

ledgr_observation_ids <- function(rows, fields, levels) {
  n <- nrow(rows)
  hashes <- ledgr_cell_hashes(fields, levels)
  # One expression per submitted field; all rows are digested in bulk.
  columns <- unique(fields$field_name)
  flat <- cbind(rows, input_index = seq_len(n))
  terms <- character(length(columns))
  for (i in seq_along(columns)) {
    k <- paste0("field", i)
    h <- paste0("hash", i)
    flat[[k]] <- columns[i]
    flat[[h]] <- hashes[(i - 1L) * n + seq_len(n)]
    terms[i] <- ledgr_native_key(stats::setNames(c("s", "s"), c(k, h)))
  }
  sql <- paste0("SELECT sha256(encode('LEDGR-R6-REJECT:') || ",
    ledgr_native_key(ledgr_snapshot_layout$snapshot_observation_quarantine[-1L]), " || ",
    paste(terms[order(columns, method = "radix")], collapse = " || "), ") AS h FROM @input ORDER BY input_index")
  paste0("quarantine_", substr(ledgr_native_query(flat, sql)$h, 1L, 32L))
}

ledgr_availability_evidence_rows <- function(df, index, instrument, time, reason, ids = NULL) {
  n <- length(index)
  rows <- data.frame(quarantine_id = character(n), supplied_instrument_id = instrument,
    supplied_ts_utc = time, reason = reason, source = rep("ledgr_snapshot_from_df", n),
    disposition = rep(if (is.null(ids)) "excluded" else "sealed_not_a_pulse", n))
  if (!n) return(rows)
  cells <- ledgr_observation_fields(df, index)
  if (is.null(ids)) ids <- ledgr_observation_ids(rows, cells$fields, cells$levels)
  if (anyDuplicated(ids)) {
    rlang::abort("Duplicate invalid observations cannot be quarantined ambiguously.",
                 class = c("ledgr_observation_quarantine_duplicate", "ledgr_invalid_args"))
  }
  rows$quarantine_id <- ids
  cells$fields$quarantine_id <- rep(ids, ncol(df))
  attr(rows, "fields") <- cells$fields
  attr(rows, "levels") <- cells$levels
  rows
}

ledgr_observation_check <- function(rows, fields, levels) {
  bad <- ledgr_observation_invalid
  if (anyDuplicated(rows$quarantine_id) || anyNA(rows$quarantine_id) ||
      any(rows$source != "ledgr_snapshot_from_df") ||
      any(rows$disposition != ifelse(rows$reason == ledgr_off_session_reason, "sealed_not_a_pulse", "excluded"))) bad()
  if (!nrow(rows)) {
    if (nrow(fields) || nrow(levels)) bad()
    return(invisible(NULL))
  }
  keys <- unique(fields$field_name)
  n <- nrow(rows)
  if (!all(ledgr_observation_keys[1:6] %in% keys) || any(!nzchar(keys)) ||
      nrow(fields) != n * length(keys) || any(!fields$quarantine_id %in% rows$quarantine_id)) bad()
  if (anyDuplicated(ledgr_fact_scope_group(fields, c("quarantine_id", "field_name")))) bad()
  ref <- match(fields$field_name, fields$field_name)
  for (field in c("ordinal", "kind", "zone", "backing")) {
    if (!identical(fields[[field]], fields[[field]][ref])) bad()
  }
  if (!identical(sort(fields$ordinal[!duplicated(fields$field_name)]), seq_along(keys))) bad()
  k <- fields$kind
  factor <- k %in% c("ordered", "factor")
  temporal <- k %in% c("Date", "POSIXct")
  value <- fields$state == "value"
  if (any(!k %in% c("character", "integer", "double", "logical", "ordered", "factor", "Date", "POSIXct")) ||
      any(!value & fields$state != "na" & !(k == "double" & fields$state %in% c("nan", "pos_inf", "neg_inf"))) ||
      any(!is.na(fields$text) != (value & k == "character")) ||
      any(!is.na(fields$integer_value) != (value & (factor | k == "integer"))) ||
      any(!is.na(fields$flag) != (value & k == "logical")) ||
      any(!is.na(fields$number) != (value & (temporal | k == "double"))) ||
      any(is.nan(fields$number) | is.infinite(fields$number)) ||
      any(!is.na(fields$zone) & k != "POSIXct") ||
      any(temporal & !fields$backing %in% c("double", "integer")) ||
      any(!temporal & !is.na(fields$backing))) bad()
  int <- temporal & value & fields$backing == "integer"
  if (any(abs(fields$number[int]) > .Machine$integer.max | fields$number[int] != trunc(fields$number[int]))) bad()
  if (nrow(levels)) {
    if (any(!levels$field_name %in% fields$field_name[factor]) ||
        anyDuplicated(ledgr_fact_scope_group(levels, c("field_name", "label"))) ||
        !identical(levels$level_index, sequence(rle(levels$field_name)$lengths))) bad()
  }
  counts <- tabulate(match(levels$field_name, keys), length(keys))
  code <- fields$integer_value[factor & value]
  if (any(code < 1L | code > counts[match(fields$field_name[factor & value], keys)])) bad()
  invisible(TRUE)
}

ledgr_observation_read <- function(con, source, id) {
  read <- function(name, order) {
    ledgr_r5_query(con, paste("SELECT * EXCLUDE(snapshot_id) FROM", source$relation[[name]],
      "WHERE", ledgr_r5_snapshot_filter, "ORDER BY", order), list(id))
  }
  rows <- read("snapshot_observation_quarantine", "system.main.encode(quarantine_id) ASC")
  fields <- read("snapshot_observation_fields", "ordinal ASC, system.main.encode(quarantine_id) ASC")
  levels <- read("snapshot_observation_levels", "system.main.encode(field_name) ASC, level_index ASC")
  ledgr_observation_check(rows, fields, levels)
  list(rows = rows, fields = fields, levels = levels)
}

# Verify descriptor structure, including the unhashed records. A complete
# off-session descriptor is optional for identity, but if present must
# describe a sealed bar outside the declared open-session closes.
ledgr_observation_partition <- function(con, source, id) {
  relation <- function(name) paste("(SELECT * FROM", source$relation[[paste0("snapshot_", name)]],
                                   "WHERE", ledgr_r5_snapshot_filter, ")")
  sql <- paste(
    "WITH q AS", relation("observation_quarantine"), ", bars AS", relation("bars"),
    ", sessions AS", relation("sessions"), ", f AS", relation("observation_fields"),
    ", l AS", relation("observation_levels"),
    ", header AS (SELECT *, system.main.encode(reason) = 'off_session_bar'::BLOB AS off_bar,",
    "system.main.encode(quarantine_id) AS qid FROM q),",
    "cells AS (SELECT *, system.main.encode(quarantine_id) AS qid, system.main.encode(field_name) AS col,",
    "system.main.encode(kind) AS k, system.main.encode(state) AS st FROM f),",
    "labels AS (SELECT system.main.encode(field_name) AS col, system.main.count(*) AS n,",
    "system.main.min(level_index) = 1 AND system.main.max(level_index) = n AND",
    "system.main.count(DISTINCT level_index) = n AND",
    "system.main.count(DISTINCT system.main.row(system.main.encode(label))) = n AS ok FROM l GROUP BY col),",
    "cols AS (SELECT col, system.main.min(ordinal) AS pos, system.main.count(*) AS n,",
    "system.main.min(k) IN ('ordered','factor') AS fac,",
    "system.main.count(DISTINCT system.main.row(ordinal,k,system.main.encode(zone),system.main.encode(backing))) = 1",
    "AND system.main.count(DISTINCT qid) = n AS ok FROM cells GROUP BY col)",
    "SELECT (SELECT system.main.count(*) FROM header WHERE NOT off_bar) AS counted,",
    "(SELECT system.main.count(*) FROM header WHERE off_bar) AS outside,",
    "EXISTS (SELECT 1 FROM header h LEFT JOIN bars b ON",
    "system.main.encode(b.instrument_id) = system.main.encode(h.supplied_instrument_id)",
    "AND b.ts_utc = h.supplied_ts_utc WHERE",
    "system.main.encode(h.source) <> 'ledgr_snapshot_from_df'::BLOB OR",
    "(h.supplied_ts_utc IS NOT NULL AND (NOT system.main.isfinite(h.supplied_ts_utc) OR",
    'system.main."%"(system.main.epoch_us(h.supplied_ts_utc), 1000000) <> 0)) OR',
    "CASE WHEN off_bar THEN b.instrument_id IS NULL OR",
    "system.main.encode(h.disposition) <> 'sealed_not_a_pulse'::BLOB OR",
    "qid <> system.main.encode(system.main.concat('off_session_',h.supplied_instrument_id,'@',",
    "system.main.strftime(h.supplied_ts_utc,'%Y-%m-%dT%H:%M:%SZ'))) OR NOT EXISTS (SELECT 1 FROM sessions)",
    "OR h.supplied_ts_utc IN (SELECT session_close FROM sessions WHERE system.main.encode(status)='open'::BLOB)",
    "ELSE b.instrument_id IS NOT NULL OR system.main.encode(h.disposition) <> 'excluded'::BLOB OR",
    "system.main.encode(h.reason) NOT IN ('instrument_id_invalid','instrument_unknown','timestamp_invalid',",
    "'ohlc_non_finite','volume_non_finite','ohlc_non_positive','ohlc_invalid') END) OR",
    "EXISTS (SELECT 1 FROM cols FULL JOIN labels USING(col) WHERE NOT cols.ok OR cols.ok IS NULL OR",
    "cols.n <> (SELECT system.main.count(*) FROM header) OR col=''::BLOB OR",
    "(labels.n IS NOT NULL AND (NOT labels.ok OR NOT cols.fac))) OR",
    "(SELECT system.main.count(*) <> system.main.count(DISTINCT pos) OR system.main.min(pos) <> 1 OR",
    "system.main.max(pos) <> system.main.count(*) FROM cols) OR",
    "(EXISTS (SELECT 1 FROM header) AND (SELECT system.main.count(*) FROM cols",
    "WHERE col IN ('instrument_id','ts_utc','open','high','low','close')) <> 6) OR",
    "EXISTS (SELECT 1 FROM cells c LEFT JOIN header h USING(qid) LEFT JOIN labels USING(col) WHERE h.qid IS NULL OR",
    "k NOT IN ('character','integer','logical','double','factor','ordered','Date','POSIXct') OR",
    "(st NOT IN ('value','na') AND (k <> 'double'::BLOB OR st NOT IN ('nan','pos_inf','neg_inf'))) OR",
    "(c.text IS NOT NULL) <> (st='value'::BLOB AND k='character'::BLOB) OR",
    "(integer_value IS NOT NULL) <> (st='value'::BLOB AND k IN ('integer','factor','ordered')) OR",
    "(flag IS NOT NULL) <> (st='value'::BLOB AND k='logical'::BLOB) OR",
    "(number IS NOT NULL) <> (st='value'::BLOB AND k IN ('double','Date','POSIXct')) OR",
    "NOT system.main.isfinite(number) OR integer_value = '-2147483648'::INTEGER OR",
    "(k IN ('ordered','factor') AND (integer_value < 1 OR integer_value > coalesce(labels.n,0))) OR",
    "(zone IS NOT NULL AND k <> 'POSIXct'::BLOB) OR",
    "(backing IS NOT NULL) <> (k IN ('Date','POSIXct')) OR system.main.encode(backing) NOT IN ('integer','double') OR",
    "(system.main.encode(backing)='integer'::BLOB AND",
    "(system.main.abs(number) > 2147483647 OR system.main.trunc(number) <> number))) AS bad")
  counts <- ledgr_r5_query(con, sql, rep(list(id), 5L))
  if (isTRUE(counts$bad)) ledgr_observation_invalid()
  as.numeric(counts$counted)
}

ledgr_observation_section <- function(con, source, id, present, batch_rows = 400000L) {
  table <- "snapshot_observation_quarantine"
  n <- if (present) ledgr_observation_partition(con, source, id) else 0
  if (!n) return(ledgr_section_finish(table, 0, character()))
  # Validate all slots first. Then project exactly the seven bar fields,
  # ordered by content alone. No extra column reaches the ordered batches.
  fields <- ledgr_snapshot_layout$snapshot_observation_fields[-(1:3)]
  layout <- c(ledgr_snapshot_layout[[table]][-1L], stats::setNames(rep("s", 7L), ledgr_observation_keys))
  ordering <- paste0("system.main.encode(supplied_instrument_id) ASC NULLS LAST, ",
    "supplied_ts_utc ASC NULLS LAST, system.main.encode(reason) ASC NULLS LAST, ",
    ledgr_native_key(layout), " ASC NULLS LAST")
  key <- ledgr_native_key(c(level_index = "i", label = "s"))
  projection <- sprintf("system.main.max(digest) FILTER (WHERE col='%s'::BLOB) AS %s",
                         ledgr_observation_keys, ledgr_r5_identifier(ledgr_observation_keys))
  sql <- paste(
    "WITH levels AS (SELECT system.main.encode(field_name) AS col,",
    "system.main.unhex(system.main.string_agg(system.main.hex(", key, "), '' ORDER BY level_index ASC)) AS suffix",
    "FROM", source$relation[["snapshot_observation_levels"]], "WHERE", ledgr_r5_snapshot_filter, "GROUP BY col),",
    "cells AS (SELECT *, system.main.encode(field_name) AS col FROM", source$relation[["snapshot_observation_fields"]],
    "WHERE", ledgr_r5_snapshot_filter, "AND system.main.encode(field_name) IN",
    "('instrument_id','ts_utc','open','high','low','close','volume')),",
    "hashes AS (SELECT system.main.encode(quarantine_id) AS id, col,",
    'system.main.sha256(system.main."||"(system.main.encode(\'LEDGR-R6-CELL:\'),system.main."||"(',
    ledgr_native_key(fields), ",coalesce(suffix,''::BLOB)))) AS digest FROM cells LEFT JOIN levels USING(col)),",
    "projected AS (SELECT id,", paste(projection, collapse = ", "), "FROM hashes GROUP BY id)",
    "SELECT q.* EXCLUDE(snapshot_id,quarantine_id), p.* EXCLUDE(id) FROM",
    source$relation[[table]], "q LEFT JOIN projected p ON system.main.encode(q.quarantine_id)=p.id",
    "WHERE", ledgr_r5_snapshot_filter, "AND system.main.encode(reason)<>'off_session_bar'::BLOB ORDER BY", ordering)
  result <- DBI::dbSendQuery(con, sql, params = rep(list(id), 3L))
  on.exit(DBI::dbClearResult(result))
  digests <- character(ceiling(n / ledgr_snapshot_hash_block_rows))
  for (start in seq.int(1L, n, by = batch_rows)) {
    size <- min(n - start + 1, batch_rows)
    batch <- DBI::dbFetch(result, n = size)
    if (nrow(batch) != size) ledgr_observation_invalid()
    block <- ledgr_native_query(batch, ledgr_r5_block_sql(table, ledgr_r5_row(layout), ordering,
                                                          "@input", start - 1))
    digests[as.numeric(block$block_no) + 1L] <- block$digest
  }
  if (nrow(DBI::dbFetch(result, n = 1L))) ledgr_observation_invalid()
  ledgr_section_finish(table, n, digests)
}
