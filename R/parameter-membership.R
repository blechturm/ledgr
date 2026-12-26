# Freeze two independent ordered sets before projecting any value. The
# committed view can be smaller than the admitted map, and in another order.
ledgr_parameter_membership <- function(id, map, saved, declarations, refuse = ledgr_parameter_invalid) {
  invalid <- function() refuse("sweep", "Inconsistent sweep membership.")
  n <- nrow(map)
  k <- nrow(saved)
  at <- saved$map_position
  widths <- lengths(map$definition_links, use.names = FALSE)
  if (!n || !k || !identical(map$map_position, seq_len(n)) ||
      !identical(saved$saved_position, seq_len(k)) ||
      !is.integer(map$candidate_row) || anyNA(map$candidate_row) ||
      any(map$candidate_row < 1L) || anyDuplicated(map$candidate_row) ||
      anyNA(map$label) || any(!nzchar(map$label)) || anyDuplicated(map$label) ||
      !is.integer(at) || anyNA(at) || any(at < 1L | at > n) || anyDuplicated(at) ||
      !identical(map$candidate_row[at], saved$candidate_row) ||
      !identical(map$label[at], saved$candidate_id) ||
      !is.integer(saved$execution_seed) || any(saved$execution_seed < 1L, na.rm = TRUE) ||
      any(!map$resolution %in% c("resolved", "failed")) ||
      length(widths) != n || any(widths[map$resolution == "failed"] != 0L)) invalid()
  if (!identical(lengths(map$aliases), lengths(map$feature_ids)) ||
      !identical(lengths(map$aliases), lengths(map$identities))) invalid()
  # Lengths preserve each boundary, including failed and empty resolutions.
  links <- unlist(map$definition_links, use.names = FALSE)
  if (!all(vapply(map$definition_links, is.integer, TRUE)) ||
      anyNA(links) || any(links < 1L) ||
      any(vapply(map$definition_links, anyDuplicated, 0L) != 0L)) invalid()
  # Construct plain columns before XDR, independent of vector growth,
  # presentation attributes and encoding markers.
  digest <- function(domain, ...) {
    columns <- lapply(list(...), function(x) {
      value <- vector(typeof(x), length(x))
      value[] <- if (is.character(x)) enc2utf8(x) else x
      value
    })
    ledgr_parameter_hex(ledgr_identity_hash(c(list(domain, 1L, enc2utf8(unname(id))), columns)))
  }
  list(
    map_count = n,
    map_digest = digest("ledgr.sweep_map", map$map_position, map$candidate_row,
                        map$label, map$strategy_hash, map$feature_hash, map$resolution,
                        widths, links, declarations, map$feature_set_hash,
                        map$error_class, map$error_msg, lengths(map$aliases),
                        unlist(map$aliases, use.names = FALSE),
                        unlist(map$feature_ids, use.names = FALSE),
                        unlist(map$identities, use.names = FALSE),
                        map$alias_map_hash, map$alias_map_version),
    saved_count = k,
    saved_digest = digest("ledgr.sweep_saved", saved$saved_position, at, saved$candidate_id,
                          map$strategy_hash[at], map$feature_hash[at], saved$execution_seed)
  )
}

ledgr_parameter_sweep_write <- function(con, parent, map, saved, strategy, feature) {
  id <- parent$sweep_id
  if (!ledgr_binding_text(id) || !ledgr_diagnostic_explicit_transaction(con) ||
      !identical(saved$sweep_id, rep.int(id, nrow(saved))) ||
      length(strategy) != nrow(map) || length(feature) != nrow(map)) {
    ledgr_parameter_publication_error("sweep", "Incomplete sweep publication.")
  }
  map$sweep_id <- id
  map$map_position <- seq_len(nrow(map))
  saved$saved_position <- seq_len(nrow(saved))
  saved$map_position <- match(saved$candidate_row, map$candidate_row)
  commitments <- ledgr_parameter_membership(id, map, saved, parent$definitions_binding,
                                             ledgr_parameter_publication_error)
  parent[names(commitments)] <- commitments
  ledgr_store_append(con, "sweeps", parent)
  ledgr_store_append(con, "sweep_parameter_map", map)
  ledgr_store_append(con, "sweep_candidates", saved)
  ledgr_parameter_write(con, "sweep", id, rep(map$map_position, 2L),
                        rep(c("strategy", "feature"), each = nrow(map)),
                        c(map$strategy_hash, map$feature_hash), c(strategy, feature))
}

ledgr_parameter_sweep_read <- function(con, id) {
  query <- function(...) ledgr_parameter_query(con, "sweep", paste(...), list(id))
  invalid <- function() ledgr_parameter_invalid("sweep", "Incomplete or changed sweep membership.")
  read <- function() {
    h <- query(
      "WITH target AS (SELECT * FROM {run}sweeps WHERE sweep_id=?)",
      "SELECT map_count, map_digest, saved_count, saved_digest, definitions_binding,",
      "(SELECT count(*) FROM {run}sweep_parameter_map m WHERE m.sweep_id=t.sweep_id) AS mapped,",
      "(SELECT count(*) FROM {run}sweep_candidates c WHERE c.sweep_id=t.sweep_id) AS saved,",
      "(SELECT max(length(definition_links)) FROM {run}sweep_parameter_map m",
      "WHERE m.sweep_id=t.sweep_id) AS longest,",
      "(SELECT coalesce(max(member),0) FROM {run}parameter_owners o",
      "WHERE o.owner_kind='sweep_indicator' AND o.parent_id=t.sweep_id) AS last_definition,",
      "(SELECT count(*) FROM {run}parameter_owners o WHERE o.owner_kind='sweep_indicator'",
      "AND o.parent_id=t.sweep_id AND o.role='indicator' AND o.member>0) AS definitions,",
      "(SELECT count(*) FROM {run}parameter_owners o",
      "WHERE o.owner_kind='sweep' AND o.parent_id=t.sweep_id) AS owners",
      "FROM target t"
    )
    if (nrow(h) != 1L || anyNA(h) || h$map_count < 1L || h$saved_count < 1L ||
        h$mapped != h$map_count || h$saved != h$saved_count ||
        h$owners != 2 * h$mapped || h$saved > h$mapped || h$longest > h$definitions ||
        h$last_definition != h$definitions) invalid()
    map <- query(
      "SELECT map_position, candidate_row, label, strategy_hash, feature_hash,",
      "resolution, definition_links, feature_set_hash, error_class, error_msg,",
      "aliases, feature_ids, identities, alias_map_hash, alias_map_version FROM {run}sweep_parameter_map",
      "WHERE sweep_id=? ORDER BY map_position"
    )
    saved <- query(
      "SELECT saved_position, map_position, candidate_row, candidate_id, execution_seed,",
      "execution_seed IS NULL AS unseeded FROM {run}sweep_candidates",
      "WHERE sweep_id=? ORDER BY saved_position"
    )
    if (!identical(is.na(saved$execution_seed), saved$unseeded)) invalid()
    saved$unseeded <- NULL
    expected <- ledgr_parameter_membership(id, map, saved, h$definitions_binding)
    if (!identical(as.list(h[names(expected)]), expected) ||
        any(unlist(map$definition_links, use.names = FALSE) > h$definitions)) invalid()
    values <- ledgr_parameter_read(con, "sweep", id, rep(map$map_position, 2L),
                                    rep(c("strategy", "feature"), each = nrow(map)),
                                    c(map$strategy_hash, map$feature_hash))
    map$strategy <- values[map$map_position]
    map$feature <- values[nrow(map) + map$map_position]
    list(map = map, saved = saved, definitions = as.integer(h$definitions))
  }
  if (ledgr_diagnostic_explicit_transaction(con)) read() else ledgr_store_transaction(con, read)
}
