# Independent R reference for conformance fixtures only. The new SQL bytes,
# native instrument bytes and root do not use production hash helpers.
# Rebuild the counted projection independently of the SQL and product code.
r5_reference_integer <- function(x, width, ascending = TRUE) {
  b <- as.integer(floor(as.numeric(x) / 256^seq.int(0L, width - 1L)) %% 256)
  if (!ascending) return(as.raw(b))
  b[[width]] <- bitwXor(b[[width]], 128L)
  as.raw(rev(b))
}

r5_reference_block <- function(frame, fact = TRUE) {
  scalar <- function(x) {
    if (is.double(x) && !fact && is.nan(x)) stop("invalid bar NaN")
    if (is.na(x)) return(as.raw(2L))
    p <- if (is.character(x)) {
      c(as.raw(as.integer(charToRaw(enc2utf8(x))) + 1L), as.raw(0L))
    } else if (is.logical(x)) {
      as.raw(as.integer(x))
    } else if (inherits(x, c("Date", "POSIXct"))) {
      r5_reference_integer(x, 8L)
    } else if (is.integer(x)) {
      r5_reference_integer(x, 4L)
    } else {
      stopifnot(is.double(x), is.finite(x))
      bytes <- as.integer(writeBin(if (x == 0) 0 else x, raw(), endian = "big"))
      if (bytes[[1L]] >= 128L) bytes <- bitwXor(bytes, 255L) else
        bytes[[1L]] <- bitwXor(bytes[[1L]], 128L)
      as.raw(bytes)
    }
    c(as.raw(1L), p)
  }
  is_double <- vapply(frame, function(x) is.double(x) && !inherits(x, c("Date", "POSIXct")), FALSE)
  rows <- lapply(seq_len(nrow(frame)), function(i) {
    vals <- lapply(frame, `[`, i)
    payload <- unlist(lapply(vals, scalar), use.names = FALSE)
    numbers <- unlist(vals[is_double], use.names = FALSE)
    mask <- if (length(numbers)) {
      neg_zero <- !is.na(numbers) & numbers == 0 & (1 / numbers == -Inf)
      c(as.raw(1L), r5_reference_integer(sum(neg_zero * 2^(seq_along(numbers) - 1L)), 1L))
    } else {
      raw()
    }
    c(as.raw(1L), payload, mask)
  })
  c(as.raw(1L), do.call(c, rows), as.raw(0L))
}

r5_reference_sha <- function(bytes, raw = FALSE) {
  digest::digest(bytes, algo = "sha256", serialize = FALSE, raw = raw)
}

r5_reference_section <- function(frame, table) {
  domain <- if (table == "snapshot_bars") "LEDGR-R5-" else "LEDGR-R6-"
  n <- nrow(frame)
  blocks <- if (n == 0L) character() else vapply(seq_len(ceiling(n / 10000)) - 1L, function(i) {
    block <- frame[seq.int(i * 10000L + 1L, min(n, (i + 1L) * 10000L)), , drop = FALSE]
    header <- paste0(domain, "BLOCK:", table, ":", i, ":", nrow(block), ":")
    r5_reference_sha(c(charToRaw(header), r5_reference_block(block, table != "snapshot_bars")))
  }, "")
  r5_reference_sha(charToRaw(paste0(domain, "SECTION:", table, ":", n, ":", length(blocks), ":",
                                    paste(blocks, collapse = ""))))
}

r5_reference_instruments <- function(frame) {
  for (key in c("multiplier", "tick_size")) {
    v <- round(frame[[key]], 8L)
    v[!is.na(v) & v == 0] <- 0
    frame[[key]] <- v
  }
  r5_reference_section(frame, "snapshot_instruments")
}

r5_reference_root <- function(con, id) {
  keys <- list(snapshot_source_metadata = c("family", "scope_id", "source_metadata_id"),
    snapshot_session_overrides = c("venue_id", "session_date"), snapshot_bars = c("instrument_id", "ts_utc"),
    snapshot_fact_families = c("family", "scope_id"),
    snapshot_membership_sets = c("universe_id", "set_id"), snapshot_membership = "fact_id",
    snapshot_trading_status = "fact_id", snapshot_lifetime = "fact_id",
    snapshot_equity_corporate_actions = "fact_id", snapshot_sessions = c("venue_id", "session_date"))
  get_rows <- function(table) {
    DBI::dbGetQuery(con, paste("SELECT * EXCLUDE(snapshot_id) FROM", table,
                               "WHERE snapshot_id = ?"), params = list(id))
  }
  sort_rows <- function(x, cols) x[do.call(order, c(unname(x[cols]), list(method = "radix"))), , drop = FALSE]
  sections <- vapply(names(keys), function(table) {
    r5_reference_section(sort_rows(get_rows(table), keys[[table]]), table)
  }, "")
  sections[["snapshot_instruments"]] <- r5_reference_instruments(sort_rows(get_rows("snapshot_instruments"), "instrument_id"))
  q <- get_rows("snapshot_observation_quarantine")
  q <- q[q$reason != "off_session_bar", , drop = FALSE]
  if (nrow(q)) {
    fields <- get_rows("snapshot_observation_fields")
    levels <- get_rows("snapshot_observation_levels")
    single <- function(frame) {
      bytes <- r5_reference_block(frame)
      bytes[-c(1L, length(bytes))]
    }
    for (name in c("instrument_id", "ts_utc", "open", "high", "low", "close", "volume")) {
      q[[name]] <- vapply(q$quarantine_id, function(id) {
        cell <- fields[fields$quarantine_id == id & fields$field_name == name, -(1:3), drop = FALSE]
        if (!nrow(cell) && name == "volume") return(NA_character_)
        stopifnot(nrow(cell) == 1L)
        dictionary <- levels[levels$field_name == name, c("level_index", "label"), drop = FALSE]
        dictionary <- dictionary[order(dictionary$level_index), , drop = FALSE]
        suffix <- if (nrow(dictionary)) single(dictionary) else raw()
        r5_reference_sha(c(charToRaw("LEDGR-R6-CELL:"), single(cell), suffix))
      }, "")
    }
    q$quarantine_id <- NULL
    encoded <- vapply(seq_len(nrow(q)), function(i) paste(as.character(single(q[i, ])), collapse = ""), "")
    q <- q[order(q$supplied_instrument_id, q$supplied_ts_utc, q$reason, encoded, method = "radix"), ]
  }
  sections[["snapshot_observation_quarantine"]] <- r5_reference_section(q, "snapshot_observation_quarantine")
  sections <- sections[order(names(sections), method = "radix")]
  manifest <- paste(paste(names(sections), sections, sep = ":"), collapse = ":")
  r5_reference_sha(c(charToRaw("LEDGR-SNAPSHOT"), as.raw(c(6L, 0L, 0L, 0L)), charToRaw(manifest)))
}
