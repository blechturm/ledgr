# A damaged VARCHAR can be legal in DuckDB but unrepresentable in R.
# Keep the driver error as the cause of the owner's classed refusal.
ledgr_parameter_query <- function(con, kind, sql, params) {
  if (kind == "snapshot") sql <- gsub("{run}", "{source}", sql, fixed = TRUE)
  tryCatch(DBI::dbGetQuery(con, ledgr_sql(con, sql), params = params),
           duckdb_error = function(e) {
             # Only an unrepresentable stored string is evidence damage.
             # Resource, lock and query failures keep their driver diagnosis.
             if (!grepl("String contains null byte", conditionMessage(e), fixed = TRUE)) stop(e)
             ledgr_parameter_invalid(kind, "Cannot read stored evidence.", e)
           })
}

# Resolve only the requested keys in the connection's own run catalogue.
# The SQL pass returns counts and a validity bit, never any LIST. In
# particular length(), unlike list_count(), counts NULL elements.
ledgr_parameter_scan <- function(con, request, kind, id) {
  sql <- paste(
    "WITH shape AS (SELECT r.request_id, n.*,",
    "CASE WHEN kind IN ('Date','POSIXct') THEN backing",
    "WHEN kind='factor' THEN 'integer' ELSE kind END AS storage",
    "FROM {run}parameter_nodes n JOIN", request, "r USING(member,role)",
    "WHERE owner_kind=? AND system.main.encode(parent_id)=system.main.encode(?::VARCHAR)),",
    "summary AS (SELECT request_id, count(*) AS actual_nodes,",
    "sum(CASE WHEN kind='list' THEN 0 ELSE size END) AS actual_elements,",
    "sum(coalesce(length(levels),0)) AS level_count,",
    "sum(coalesce(length(labels),0)) AS label_count,",
    'sum(CASE WHEN kind=\'list\' THEN size ELSE 0 END) = system.main."-"(count(*), 1) AND',
    "bool_and(node > 0 AND parent_node >= 0 AND sibling > 0 AND size >= 0 AND kind IN",
    "('list','NULL','logical','integer','double','character','factor','Date','POSIXct')",
    "AND CASE WHEN kind IN ('Date','POSIXct') THEN",
    "backing IS NOT NULL AND backing IN ('integer','double') ELSE backing IS NULL END",
    "AND (kind <> 'NULL' OR (size=0 AND NOT named))",
    "AND (labels IS NOT NULL) = named AND (NOT named OR length(labels)=size)",
    "AND (levels IS NOT NULL) = (kind='factor')",
    "AND (flags IS NOT NULL) = (storage='logical') AND (flags IS NULL OR length(flags)=size)",
    "AND (ints IS NOT NULL) = (storage='integer') AND (ints IS NULL OR length(ints)=size)",
    "AND (doubles IS NOT NULL) = (storage='double') AND (doubles IS NULL OR length(doubles)=size)",
    "AND (strings IS NOT NULL) = (storage='character') AND (strings IS NULL OR length(strings)=size)",
    ") AS shape_ok FROM shape GROUP BY request_id)",
    "SELECT r.request_id, h.fingerprint, h.binding, h.node_count, h.element_count,",
    "s.actual_nodes, s.actual_elements, s.level_count, s.label_count, s.shape_ok",
    "FROM", request, "r LEFT JOIN {run}parameter_owners h",
    "ON h.owner_kind=? AND system.main.encode(h.parent_id)=system.main.encode(?::VARCHAR) AND r.member=h.member AND r.role=h.role",
    "LEFT JOIN summary s USING(request_id) ORDER BY r.request_id ASC"
  )
  ledgr_parameter_query(con, kind, sql, list(kind, id, kind, id))
}

# The R integer sentinel is a legal DuckDB INTEGER. Never silently turn it
# into a missing code. Reject NaN and infinity before DBI can normalize them.
ledgr_parameter_payload <- function(con, request, kind, id) {
  sql <- paste(
    "SELECT request_id, node, parent_node, sibling, kind, size, named, labels, levels,",
    "flags, ints, doubles, strings,",
    "coalesce(list_contains(ints, -2147483648), false) OR",
    "coalesce(NOT isfinite(list_min(doubles)), false) OR",
    "coalesce(NOT isfinite(list_max(doubles)), false) AS bad_number",
    "FROM {run}parameter_nodes JOIN", request, "USING(member,role)",
    "WHERE owner_kind=? AND system.main.encode(parent_id)=system.main.encode(?::VARCHAR) ORDER BY request_id ASC, node ASC"
  )
  ledgr_parameter_query(con, kind, sql, list(kind, id))
}

ledgr_parameter_restore <- function(rows, counts, kind, role, fingerprint) {
  invalid <- function() ledgr_parameter_invalid(kind, "Malformed node tree or value.")
  roots <- cumsum(counts) - counts + 1L
  root <- rows$node == 1L
  if (!identical(rows$node, sequence(counts)) ||
      !identical(rows$request_id, rep.int(seq_along(counts), counts)) ||
      any(rows$bad_number) || any(rows$kind[root] != "list") ||
      any(rows$parent_node[root] != 0L | rows$sibling[root] != 1L) ||
      any(rows$parent_node[!root] < 1L | rows$parent_node[!root] >= rows$node[!root])) invalid()

  # Translate relative ordinals once. Sort children by sibling, independent
  # of node order. Repeated parent lookups follow at most 17 links.
  child <- which(!root)
  parent <- rows$parent_node + roots[rows$request_id] - 1L
  lists <- rows$kind == "list"
  sizes <- tabulate(parent[child], nrow(rows))
  if (any(sizes[lists] != rows$size[lists]) || any(sizes[!lists] != 0L)) invalid()
  child <- child[order(parent[child], rows$sibling[child], method = "radix")]
  if (!identical(rows$sibling[child], sequence(sizes))) invalid()
  frontier <- which(lists & !root)
  for (depth in seq_len(.ledgr_parameter_depth)) {
    if (!length(frontier)) break
    frontier <- parent[frontier]
    frontier <- frontier[!root[frontier]]
  }
  if (length(frontier)) invalid()
  first <- cumsum(sizes) - sizes
  children <- function(i) child[first[[i]] + seq_len(sizes[[i]])]

  # Check the stored order before construction could silently sort it.
  for (i in roots) {
    keys <- rows$labels[[i]]
    if (!sizes[[i]]) {
      if (!is.null(keys)) invalid()
    } else {
      if (is.null(keys) || anyNA(keys) || anyDuplicated(keys) ||
          any(grepl("^[ \t\r\n]*$", keys, useBytes = TRUE)) ||
          !identical(order(keys, method = "radix"), seq_along(keys))) invalid()
    }
  }
  if (anyNA(rows$labels, recursive = TRUE)) invalid()
  for (i in which(rows$kind == "factor")) {
    codes <- rows$ints[[i]]
    levels <- rows$levels[[i]]
    if (anyDuplicated(levels) || any(codes < 1L | codes > length(levels), na.rm = TRUE)) invalid()
  }
  times <- unlist(rows$doubles[rows$kind %in% c("Date", "POSIXct")], use.names = FALSE)
  if (length(times) && any(times != trunc(times), na.rm = TRUE)) invalid()
  # Only the closed set of storage types checked by SQL can be installed.
  # Build bottom up in one buffer, including NULL slots, without recursion
  # over an untrusted tree.
  values <- vector("list", nrow(rows))
  for (i in rev(seq_len(nrow(rows)))) {
    type <- rows$kind[[i]]
    if (type == "NULL") next
    value <- switch(type,
      list = values[children(i)], logical = rows$flags[[i]], integer = rows$ints[[i]],
      double = rows$doubles[[i]], character = rows$strings[[i]],
      factor = structure(rows$ints[[i]], levels = rows$levels[[i]], class = "factor"),
      Date = , POSIXct = {
        x <- rows$ints[[i]] %||% rows$doubles[[i]]
        if (type == "Date") structure(x, class = "Date") else
          structure(x, class = c("POSIXct", "POSIXt"), tzone = "UTC")
      },
      invalid()
    )
    if (rows$named[[i]]) attr(value, "names") <- rows$labels[[i]]
    values[[i]] <- value
  }
  tryCatch(lapply(seq_along(roots), function(j) {
    record <- kind %in% c("snapshot", "run_record", "sweep_record", "promotion_record")
    value <- ledgr_parameter_value(values[[roots[[j]]]], if (record) "indicator" else role[[j]])
    hash <- if (record) ledgr_run_record_hash(value, role[[j]]) else
      ledgr_parameter_hex(ledgr_parameter_fingerprint(value, role[[j]]))
    if (!identical(hash, fingerprint[[j]])) invalid()
    value
  }), ledgr_invalid_parameter_value = function(e) invalid())
}

# Parent fingerprints are mandatory. Supplying no optional owner is the
# caller's decision, never inferred from missing rows. Join any encompassing
# recovery transaction so the bounds and payload see exactly one snapshot.
ledgr_parameter_read <- function(con, kind, id, member, role, fingerprint) {
  ledgr_parameter_keys(kind, id, member, role, fingerprint)
  read <- function() {
    keys <- data.frame(request_id = seq_along(member), member = member, role = role)
    registered <- ledgr_diagnostic_register(con, "ledgr_keys_", keys)
    on.exit(registered$release(), add = TRUE)
    request <- paste0("temp.main.", registered$relation)
    h <- ledgr_parameter_scan(con, request, kind, id)
    if (!identical(h$request_id, keys$request_id) || anyNA(h) ||
        !all(h$shape_ok) || any(h$node_count < 1L | h$node_count > .ledgr_parameter_nodes) ||
        any(h$element_count < 0L | h$element_count > .ledgr_parameter_elements) ||
        any(h$level_count > .ledgr_parameter_elements) ||
        any(h$label_count > h$actual_elements + h$actual_nodes - 1) ||
        any(h$actual_nodes != h$node_count | h$actual_elements != h$element_count) ||
        !identical(h$fingerprint, unname(fingerprint)) ||
        !identical(h$binding, ledgr_parameter_bindings(
          kind, id, member, role, fingerprint, h$node_count, h$element_count))) {
      ledgr_parameter_invalid(kind, "Missing, oversized or inconsistent owner or payload.")
    }
    rows <- ledgr_parameter_payload(con, request, kind, id)
    ledgr_parameter_restore(rows, h$node_count, kind, role, fingerprint)
  }
  if (ledgr_diagnostic_explicit_transaction(con)) read() else ledgr_store_transaction(con, read)
}
