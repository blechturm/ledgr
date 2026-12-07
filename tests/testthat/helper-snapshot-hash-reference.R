# Independent R reference for conformance fixtures only. The new SQL bytes,
# retained instrument bytes and root do not use production hash helpers.
# Counted quarantine reuses the established R projection bound by rule 5.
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
    } else raw()
    c(as.raw(1L), payload, mask)
  })
  c(as.raw(1L), do.call(c, rows), as.raw(0L))
}

r5_reference_sha <- function(bytes, raw = FALSE) {
  digest::digest(bytes, algo = "sha256", serialize = FALSE, raw = raw)
}

r5_reference_section <- function(frame, table) {
  n <- nrow(frame)
  blocks <- if (n == 0L) character() else vapply(seq_len(ceiling(n / 10000)) - 1L, function(i) {
    block <- frame[seq.int(i * 10000L + 1L, min(n, (i + 1L) * 10000L)), , drop = FALSE]
    header <- paste0("LEDGR-R5-BLOCK:", table, ":", i, ":", nrow(block), ":")
    r5_reference_sha(c(charToRaw(header), r5_reference_block(block, table != "snapshot_bars")))
  }, "")
  r5_reference_sha(charToRaw(paste0("LEDGR-R5-SECTION:", table, ":", n, ":", length(blocks), ":",
                                    paste(blocks, collapse = ""))))
}

r5_reference_instruments <- function(frame) {
  n <- nrow(frame)
  le <- function(x, width = 8L) r5_reference_integer(x, width, ascending = FALSE)
  field <- function(x) {
    present <- !is.na(x)
    if (is.character(x)) {
      text <- enc2utf8(x[present])
      width <- numeric(length(x))
      width[present] <- nchar(text, type = "bytes")
      return(c(as.raw(present), do.call(c, lapply(width, le)), charToRaw(paste0(text, collapse = ""))))
    }
    x <- round(as.numeric(x), 8)
    x[!present | x == 0] <- 0
    c(as.raw(present), writeBin(x, raw(), endian = "little"))
  }
  blocks <- lapply(seq_len(ceiling(n / 10000)) - 1L, function(i) {
    block <- frame[seq.int(i * 10000L + 1L, min(n, (i + 1L) * 10000L)), , drop = FALSE]
    payload <- do.call(c, lapply(block, field))
    r5_reference_sha(c(charToRaw("LEDGR-R4-BLOCK"), as.raw(1L), le(i), le(nrow(block)),
                       le(length(payload)), payload), raw = TRUE)
  })
  r5_reference_sha(c(charToRaw("LEDGR-R4-SECTION"), as.raw(1L), le(n), le(length(blocks)), do.call(c, blocks)))
}

r5_reference_root <- function(con, id) {
  keys <- list(snapshot_bars = c("instrument_id", "ts_utc"),
    snapshot_fact_families = c("family", "scope_id"),
    snapshot_membership_sets = c("universe_id", "set_id"), snapshot_membership = "fact_id",
    snapshot_trading_status = "fact_id", snapshot_lifetime = "fact_id",
    snapshot_equity_corporate_actions = "fact_id", snapshot_sessions = c("venue_id", "session_date"))
  get_rows <- function(table) DBI::dbGetQuery(con, paste("SELECT * EXCLUDE(snapshot_id) FROM", table,
                                                         "WHERE snapshot_id = ?"), params = list(id))
  sort_rows <- function(x, cols) x[do.call(order, c(unname(x[cols]), list(method = "radix"))), , drop = FALSE]
  sections <- vapply(names(keys), function(table) {
    r5_reference_section(sort_rows(get_rows(table), keys[[table]]), table)
  }, "")
  sections[["snapshot_instruments"]] <- r5_reference_instruments(sort_rows(get_rows("snapshot_instruments"), "instrument_id"))
  q <- get_rows("snapshot_observation_quarantine")
  q <- q[q$reason != "off_session_bar", setdiff(names(q), "quarantine_id"), drop = FALSE]
  if (nrow(q)) {
    # Rule 5 adopts the existing R JSON projection for counted quarantine.
    q$original_row_json <- ledgr:::ledgr_snapshot_quarantine_hashed_row(q$original_row_json)
    q <- sort_rows(q, c("supplied_instrument_id", "supplied_ts_utc", "reason", "original_row_json", "provenance_json"))
  }
  sections[["snapshot_observation_quarantine"]] <- r5_reference_sha(charToRaw(enc2utf8(
    paste0("LEDGR-R5-QUARANTINE:", ledgr:::ledgr_fact_frame_payload_json(q)))))
  sections <- sections[order(names(sections), method = "radix")]
  manifest <- paste(paste(names(sections), sections, sep = ":"), collapse = ":")
  r5_reference_sha(c(charToRaw("LEDGR-SNAPSHOT"), as.raw(c(5L, 0L, 0L, 0L)), charToRaw(manifest)))
}
