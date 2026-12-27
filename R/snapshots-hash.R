ledgr_snapshot_content_hash_rule_version <- 6L
ledgr_snapshot_hash_block_rows <- 10000L

ledgr_snapshot_hash_u32_le <- function(x) {
  if (length(x) != 1L || is.na(x) || !is.finite(x) || x < 0 ||
      x > 2^32 - 1 || x != floor(x)) {
    rlang::abort(
      "Snapshot hashing received an invalid uint32 value.",
      class = c("ledgr_snapshot_hash_encoding_invalid", "ledgr_invalid_state")
    )
  }
  as.raw(vapply(0:3, function(k) floor(x / 256^k) %% 256, numeric(1)))
}

ledgr_snapshot_hash_sha256 <- function(bytes) {
  digest::digest(bytes, algo = "sha256", serialize = FALSE, raw = TRUE)
}

ledgr_snapshot_hash_hex <- function(bytes) {
  paste(sprintf("%02x", as.integer(bytes)), collapse = "")
}

ledgr_snapshot_hash_order_abort <- function(message) {
  rlang::abort(
    message,
    class = c("ledgr_snapshot_hash_order_invalid", "ledgr_invalid_state")
  )
}

ledgr_snapshot_hash <- function(con, snapshot_id, chunk_size = 10000L,
                                catalog = NULL, batch_rows = 400000L) {
  if (!DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection.", class = "ledgr_invalid_con")
  }
  if (!is.character(snapshot_id) || length(snapshot_id) != 1L ||
      is.na(snapshot_id) || !nzchar(snapshot_id)) {
    rlang::abort("`snapshot_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  if (!is.numeric(chunk_size) || length(chunk_size) != 1L || !is.finite(chunk_size) ||
      chunk_size < 1L || chunk_size > .Machine$integer.max) {
    rlang::abort("`chunk_size` must be a positive numeric scalar in integer range.", class = "ledgr_invalid_args")
  }
  if (!is.numeric(batch_rows) || length(batch_rows) != 1L || !is.finite(batch_rows) ||
      batch_rows < ledgr_snapshot_hash_block_rows || batch_rows > 400000 ||
      batch_rows %% ledgr_snapshot_hash_block_rows != 0) {
    rlang::abort("Hash batches must contain whole logical blocks and at most 400,000 rows.",
                 class = "ledgr_invalid_args")
  }

  source <- ledgr_r5_store(con, catalog)
  marker <- ledgr_r5_query(con, paste(
    "SELECT hash_rule_version FROM", source$relation[["snapshots"]], "WHERE", ledgr_r5_snapshot_filter
  ), list(snapshot_id))
  if (nrow(marker) != 1L) {
    rlang::abort(sprintf("Snapshot not found: %s", snapshot_id), class = "LEDGR_SNAPSHOT_NOT_FOUND")
  }
  ledgr_snapshot_require_current_hash_rule(marker$hash_rule_version[[1L]])
  ledgr_r5_require_engine(con)
  key_proven <- ledgr_r5_catalogue(con, source)
  counts <- ledgr_r5_counts(con, source, snapshot_id, key_proven)
  sections <- ledgr_r5_sections(con, source, snapshot_id, counts, batch_rows)

  sections[["snapshot_instruments"]] <- ledgr_instrument_section(con, source, snapshot_id,
    counts$n[["snapshot_instruments"]], min(as.integer(chunk_size), ledgr_snapshot_hash_block_rows))
  sections[["snapshot_observation_quarantine"]] <- ledgr_observation_section(
    con, source, snapshot_id, counts$n[["snapshot_observation_quarantine"]] > 0L, batch_rows
  )
  sections <- sections[order(names(sections), method = "radix")]
  manifest <- paste(paste(names(sections), sections, sep = ":"), collapse = ":")
  ledgr_snapshot_hash_hex(ledgr_snapshot_hash_sha256(c(
    charToRaw("LEDGR-SNAPSHOT"), ledgr_snapshot_hash_u32_le(ledgr_snapshot_content_hash_rule_version),
    charToRaw(manifest)
  )))
}

# The sealed hash as stored, without recomputing it.
ledgr_snapshot_stored_hash <- function(snapshot) {
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  stored <- DBI::dbGetQuery(
    get_connection(snapshot),
    ledgr_sql(get_connection(snapshot), "SELECT snapshot_hash FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot$snapshot_id)
  )$snapshot_hash
  if (length(stored) != 1L || is.na(stored) || !nzchar(stored)) {
    rlang::abort(
      "Snapshot hash missing; snapshot may not be sealed.",
      class = "ledgr_invalid_snapshot"
    )
  }
  stored
}

ledgr_snapshot_validate <- function(snapshot) {
  ledgr_snapshot_ensure_handle(
    snapshot,
    force = TRUE,
    corruption_class = "ledgr_invalid_snapshot",
    corruption_message = "Snapshot hash mismatch; snapshot may be corrupted."
  )
  invisible(TRUE)
}
