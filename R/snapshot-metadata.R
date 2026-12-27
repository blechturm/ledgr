ledgr_metadata_fields <- c(created_at = "t", start_date = "t", end_date = "t",
  n_bars = "i", n_instruments = "i", fact_family_count = "i", quarantined_observation_count = "i",
  price_basis = "s", snapshot_hash_rule_version = "i")

ledgr_metadata_invalid <- function(detail) {
  rlang::abort(paste("Invalid snapshot metadata.", detail),
               class = c("ledgr_invalid_snapshot_metadata", "ledgr_invalid_args"))
}

ledgr_metadata_pack <- function(meta) {
  # Validate the entire record before inspecting individual fields.
  meta <- tryCatch(ledgr_parameter_value(meta, "indicator"),
    ledgr_invalid_parameter_value = function(e) {
      ledgr_metadata_invalid(sub("indicator params", "metadata", conditionMessage(e), fixed = TRUE))
    })
  if (!is.list(meta) || (length(meta) && (is.null(names(meta)) || any(!nzchar(trimws(names(meta))))))) {
    ledgr_metadata_invalid("Use a named list with nonblank keys.")
  }
  fields <- ledgr_metadata_fields
  present <- names(fields) %in% names(meta)
  row <- ledgr_native_empty(fields, 1L)
  for (key in names(fields)[present]) {
    x <- meta[[key]]
    if (!length(x) || (length(x) == 1L && is.atomic(x) && (is.na(x) || identical(x, "")))) next
    ok <- length(x) == 1L && switch(fields[[key]],
      t = inherits(x, "POSIXct"),
      i = !is.object(x) && is.numeric(x) && x == trunc(x) && abs(x) <= .Machine$integer.max,
      s = is.character(x) && x %in% c("split_adjusted", "distribution_adjusted"))
    if (!ok) ledgr_metadata_invalid(paste("Wrong type or value for", key))
    row[[key]] <- if (fields[[key]] == "i") as.integer(x) else unname(x)
  }
  user <- meta[setdiff(names(meta), names(fields))]
  if (!length(user)) user <- list()
  row$metadata_mask <- as.integer(sum(present * 2^(seq_along(fields) - 1L)))
  row$user_fingerprint <- ledgr_run_record_hash(user, "metadata")
  list(row = row, user = user)
}

ledgr_metadata_update <- function(con, id, metadata) {
  row <- ledgr_metadata_pack(metadata)$row
  keys <- setdiff(names(row), "user_fingerprint")
  DBI::dbExecute(con, ledgr_sql(con, paste("UPDATE {source}snapshots SET",
    paste(keys, "= ?", collapse = ", "), "WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR) AND status = 'CREATED'")),
    params = c(unname(as.list(row[keys])), list(id)))
}

ledgr_metadata_read <- function(con, row) {
  fields <- names(ledgr_metadata_fields)
  mask <- row$metadata_mask[[1L]]
  present <- as.logical(intToBits(mask)[seq_along(fields)])
  if (is.na(mask) || mask < 0L || mask >= 2^length(fields) || any(!is.na(row[fields[!present]]))) {
    ledgr_parameter_invalid("snapshot", "Invalid metadata presence flags.")
  }
  user <- ledgr_metadata_user(con, row$snapshot_id[[1L]], row$user_fingerprint[[1L]])
  if (any(names(user) %in% fields)) ledgr_parameter_invalid("snapshot", "Overlapping metadata owners.")
  out <- c(as.list(row[fields[present]]), user)
  ledgr_metadata_pack(out)
  out
}

ledgr_metadata_user <- function(con, id, fingerprint) {
  if (!identical(fingerprint, ledgr_run_record_hash(list(), "metadata"))) {
    return(ledgr_parameter_read(con, "snapshot", id, 0L, "metadata", fingerprint)[[1L]])
  }

  # The empty record has exactly one possible descriptor and tree. Prove
  # both in one statement, without materialising any stored list payload.
  ledgr_parameter_keys("snapshot", id, 0L, "metadata", fingerprint)
  key <- paste("WHERE system.main.encode(owner_kind) = 'snapshot'::BLOB",
               "AND system.main.encode(parent_id) = system.main.encode(?::VARCHAR)",
               "AND member = 0 AND system.main.encode(role) = 'metadata'::BLOB")
  sql <- paste(
    "SELECT fingerprint, binding, node_count, element_count, valid FROM",
    "(SELECT fingerprint, binding, node_count, element_count FROM {source}parameter_owners", key, ") h",
    "CROSS JOIN (SELECT system.main.count(*) = 1 AND system.main.bool_and(",
    "node = 1 AND parent_node = 0 AND sibling = 1 AND system.main.encode(kind) = 'list'::BLOB",
    "AND backing IS NULL AND size = 0 AND NOT named AND labels IS NULL AND levels IS NULL",
    "AND flags IS NULL AND ints IS NULL AND doubles IS NULL AND strings IS NULL",
    ") AS valid FROM {source}parameter_nodes", key, ") n LIMIT 2"
  )
  h <- ledgr_parameter_query(con, "snapshot", sql, list(id, id))
  if (nrow(h) != 1L || !isTRUE(h$valid) || !identical(h$node_count, 1L) ||
      !identical(h$element_count, 0L) || !identical(h$fingerprint, fingerprint) ||
      !identical(h$binding, ledgr_parameter_bindings("snapshot", id, 0L, "metadata", fingerprint, 1L, 0L))) {
    ledgr_parameter_invalid("snapshot", "Missing, oversized or inconsistent owner or payload.")
  }
  list()
}
