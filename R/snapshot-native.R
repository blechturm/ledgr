# Admission uses a private, process-local connection. Verification can
# register a bounded block on the source once its cursor has closed.
.ledgr_admission <- new.env(parent = emptyenv())

ledgr_admission_connection <- function() {
  cache <- .ledgr_admission
  if (!identical(cache$pid, Sys.getpid()) || !DBI::dbIsValid(cache$con)) {
    cache$con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), config = list(threads = "1"))
    cache$pid <- Sys.getpid()
  }
  ledgr_r5_require_engine(cache$con)
  cache$con
}

ledgr_native_query <- function(frame, sql, con = ledgr_admission_connection()) {
  handle <- ledgr_diagnostic_register(con, "ledgr_input_", frame)
  on.exit(handle$release())
  DBI::dbGetQuery(con, sub("@input", paste0("temp.main.", handle$relation), sql, fixed = TRUE))
}

ledgr_native_key <- function(fields) {
  paste0("system.main.create_sort_key(", ledgr_r5_row(fields), ", 'ASC NULLS LAST')")
}

ledgr_native_empty <- function(layout, n = 0L) {
  values <- lapply(layout, function(type) {
    rep(switch(type, s = NA_character_, i = NA_integer_,
      d = as.Date(NA_character_), n = NA_real_, l = NA,
      t = as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")), n)
  })
  list2DF(values)
}

ledgr_frame_section <- function(table, frame, layout = ledgr_snapshot_layout[[table]],
                                keys = ledgr_snapshot_keys[[table]], con = NULL, order = NULL) {
  n <- nrow(frame)
  if (is.null(order)) {
    order <- paste(ledgr_r5_key_expr(keys, layout), "ASC NULLS LAST", collapse = ", ")
  }
  row <- ledgr_r5_row(layout)
  if (is.null(con) && n) con <- ledgr_admission_connection()
  if (n && n <= 400000L) {
    sql <- if (n <= ledgr_snapshot_hash_block_rows) ledgr_r5_single_block_sql else ledgr_r5_block_sql
    return(ledgr_native_query(frame, ledgr_r5_section_sql(table, sql(table, row, order, "@input")), con)$digest)
  }
  digests <- character(ceiling(n / ledgr_snapshot_hash_block_rows))
  if (n) {
    # Establish one global permutation, then encode whole blocks in bounded batches.
    ix <- ledgr_native_query(cbind(frame, input_index = seq_len(n)),
      paste("SELECT input_index FROM @input ORDER BY", order), con)$input_index
    for (start in seq.int(1L, n, by = 400000L)) {
      batch <- frame[ix[start:min(n, start + 399999L)], , drop = FALSE]
      block <- ledgr_native_query(batch, ledgr_r5_block_sql(table, row, order, "@input", start - 1), con)
      digests[as.numeric(block$block_no) + 1L] <- block$digest
    }
  }
  ledgr_section_finish(table, n, digests)
}

ledgr_section_finish <- function(table, n, digests) {
  payload <- paste0(ledgr_snapshot_domain(table), "SECTION:", table, ":",
    format(n, scientific = FALSE, trim = TRUE), ":", length(digests), ":", paste0(digests, collapse = ""))
  digest::digest(payload, algo = "sha256", serialize = FALSE)
}

ledgr_instrument_section <- function(con, source, id, n, fetch) {
  table <- "snapshot_instruments"
  fields <- ledgr_snapshot_layout[[table]]
  digests <- character(ceiling(n / ledgr_snapshot_hash_block_rows))
  if (n) {
    sql <- paste("SELECT", paste(ledgr_r5_identifier(names(fields)), collapse = ", "),
      "FROM", source$relation[[table]], "WHERE", ledgr_r5_snapshot_filter,
      "ORDER BY system.main.encode(instrument_id) ASC NULLS LAST")
    result <- DBI::dbSendQuery(con, sql, params = list(id))
    on.exit(if (!is.null(result)) DBI::dbClearResult(result))
    previous <- NULL
    for (i in seq_along(digests)) {
      size <- min(ledgr_snapshot_hash_block_rows, n - (i - 1) * ledgr_snapshot_hash_block_rows)
      if (fetch >= size) {
        block <- DBI::dbFetch(result, n = size)
      } else {
        parts <- lapply(seq.int(1L, size, by = fetch), function(start) {
          DBI::dbFetch(result, n = min(fetch, size - start + 1L))
        })
        block <- do.call(rbind, parts)
      }
      ids <- c(previous, block$instrument_id)
      if (nrow(block) != size || anyNA(ids) || anyDuplicated(ids)) {
        ledgr_snapshot_hash_order_abort("Invalid instrument key or unexpected row count.")
      }
      previous <- ids[[length(ids)]]
      for (key in c("multiplier", "tick_size")) {
        value <- block[[key]]
        if (any(is.nan(value) | is.infinite(value))) {
          rlang::abort("Non-finite instrument term.", class = c("ledgr_snapshot_hash_encoding_invalid", "ledgr_invalid_state"))
        }
        value <- round(value, 8L)
        value[!is.na(value) & value == 0] <- 0
        block[[key]] <- value
      }
      # A query on the same connection invalidates a streaming result.
      # Prove exhaustion before encoding the final block. A single block
      # then needs no private engine, even with a small fetch size.
      if (i == length(digests)) {
        if (nrow(DBI::dbFetch(result, n = 1L))) ledgr_snapshot_hash_order_abort("Unexpected instrument row.")
        DBI::dbClearResult(result)
        result <- NULL
      }
      encoder <- if (length(digests) == 1L) con else ledgr_admission_connection()
      digests[i] <- ledgr_native_query(block, ledgr_r5_block_sql(table, ledgr_r5_row(fields),
        "system.main.encode(instrument_id) ASC NULLS LAST", "@input", (i - 1) * ledgr_snapshot_hash_block_rows),
        encoder)$digest
    }
  }
  ledgr_section_finish(table, n, digests)
}

ledgr_fact_ids <- function(family, rows, supplied_id) {
  if (!nrow(rows)) return(character())
  fields <- ledgr_snapshot_layout[[paste0("snapshot_", family)]][-1L]
  scope <- switch(family, membership = rows$universe_id, equity_corporate_actions = "equity", "instrument")
  frame <- cbind(rows[names(fields)], family = family, scope_id = scope, supplied_id = supplied_id,
                 input_index = seq_len(nrow(rows)))
  sql <- paste0("SELECT input_index, CASE WHEN supplied_id IS NOT NULL THEN ",
    "sha256(encode('LEDGR-R6-SUPPLIED:') || ", ledgr_native_key(c(family = "s", source = "s", supplied_id = "s")),
    ") ELSE sha256(encode('LEDGR-R6-ASSERTION:') || ", ledgr_native_key(c(family = "s", scope_id = "s")),
    " || ", ledgr_native_key(fields), ") END AS h FROM @input")
  hashes <- ledgr_native_query(frame, sql)
  paste0("fact_", substr(hashes$h[match(frame$input_index, hashes$input_index)], 1L, 32L))
}

ledgr_set_ids <- function(rows) {
  key <- ledgr_native_key(c(effective_from = "t", knowledge_time = "t", source = "s"))
  hashes <- ledgr_native_query(cbind(rows, input_index = seq_len(nrow(rows))),
    paste0("SELECT sha256(encode('LEDGR-R6-SET:') || ", key, ") AS h FROM @input ORDER BY input_index"))
  paste0("set_", substr(hashes$h, 1L, 24L))
}

ledgr_fact_family_hash <- function(family, scope_id, rows, headers, metadata) {
  tables <- ledgr_family_tables(family, scope_id, rows, headers, metadata)
  names_sorted <- sort(names(tables), method = "radix")
  hashes <- vapply(names_sorted, function(name) ledgr_frame_section(name, tables[[name]]), "")
  manifest <- paste(names_sorted, hashes, sep = ":", collapse = ":")
  prefix <- ledgr_native_key(c(version = "i", family = "s", scope_id = "s"))
  ledgr_native_query(data.frame(version = ledgr_fact_schema_version, family, scope_id, manifest),
    paste0("SELECT sha256(encode('LEDGR-R6-FAMILY:') || ", prefix, " || encode(manifest)) AS h FROM @input"))$h
}

ledgr_bundle_hash <- function(families) {
  frame <- data.frame(version = ledgr_fact_schema_version,
    family = vapply(families, `[[`, "", "family"), scope_id = vapply(families, `[[`, "", "scope_id"),
    fact_hash = vapply(families, `[[`, "", "fact_hash"))
  row <- ledgr_r5_row(c(version = "i", family = "s", scope_id = "s", fact_hash = "s"))
  ledgr_native_query(frame, paste0("SELECT sha256(encode('LEDGR-R6-BUNDLE:') || ",
    ledgr_r5_bytes("encode(family), encode(scope_id)", row), ") AS h FROM @input"))$h
}
