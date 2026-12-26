# Parameter storage is internal to the owner's transaction. The parent
# supplies the admitted fingerprints independently of the payload.
ledgr_parameter_invalid <- function(kind, reason, cause = NULL) {
  parent <- if (kind %in% c("sweep", "sweep_indicator", "sweep_record")) {
    "ledgr_sweep_schema_incompatible"
  } else if (kind %in% c("run", "run_indicator", "run_record")) {
    "ledgr_invalid_run"
  }
  rlang::abort(paste("Invalid stored parameter evidence.", reason),
               class = c("ledgr_parameter_evidence_invalid", parent, "ledgr_invalid_store"),
               parent = cause, call = NULL)
}

ledgr_parameter_hex <- function(x) paste(as.character(x), collapse = "")

# A binding cannot be moved between otherwise identical IDs or member slots.
ledgr_parameter_bindings <- function(kind, id, member, role, fingerprint, nodes, elements) {
  id <- enc2utf8(unname(id))
  vapply(seq_along(member), function(i) {
    ledgr_parameter_hex(ledgr_identity_hash(list(
      "ledgr.parameter_owner", 1L, kind, id, member[[i]], role[[i]],
      fingerprint[[i]], nodes[[i]], elements[[i]]
    )))
  }, character(1))
}

ledgr_parameter_publication_error <- function(kind, reason) {
  rlang::abort(paste("Cannot publish", kind, "parameters.", reason),
               class = "ledgr_internal_error", call = NULL)
}

ledgr_parameter_keys <- function(kind, id, member, role, fingerprint,
                                 refuse = ledgr_parameter_invalid) {
  allowed <- switch(kind, snapshot = "metadata", run_record = c("config", "context", "versions", "identity"),
                    sweep_record = c("parent", "strategy", "execution", "definitions"),
                    promotion_record = c("source", "summary"),
                    run = , sweep = , walk_grid = , promotion = c("strategy", "feature"),
                    run_indicator = , sweep_indicator = "indicator")
  if (is.null(allowed) || !ledgr_binding_text(id) || !length(member) || !is.integer(member) ||
      !is.character(role) || !is.character(fingerprint) ||
      anyNA(member) || (if (kind == "snapshot") any(member != 0L) else any(member < 1L)) || (kind == "run" && any(member != 1L)) ||
      length(role) != length(member) || any(!role %in% allowed) ||
      anyDuplicated(paste(member, role)) || length(fingerprint) != length(member) ||
      anyNA(fingerprint) || any(!grepl("^[0-9a-f]{64}$", fingerprint))) {
    refuse(kind, "Missing or ambiguous parent binding.")
  }
  invisible(TRUE)
}

# Traverse at most 17 list levels plus leaves across the whole batch. Work
# on unclassed node columns, never a data frame per member or per leaf.
ledgr_parameter_project <- function(values) {
  parts <- vector("list", .ledgr_parameter_depth + 2L)
  owner <- seq_along(values)
  parent <- integer(length(values))
  sibling <- rep.int(1L, length(values))
  level <- offset <- 0L
  while (length(values)) {
    level <- level + 1L
    type <- vapply(values, typeof, "")
    kind <- type
    cls <- lapply(values, attr, which = "class", exact = TRUE)
    tagged <- lengths(cls) > 0L
    kind[tagged] <- vapply(cls[tagged], `[[`, "", 1L)
    labels <- lapply(values, names)
    levels <- lapply(values, attr, which = "levels", exact = TRUE)
    size <- lengths(values, use.names = FALSE)
    lists <- type == "list"
    payload <- function(storage) {
      at <- which(type == storage)
      column <- vector("list", length(values))
      column[at] <- lapply(values[at], function(x) {
        attributes(x) <- NULL
        x
      })
      column
    }
    parts[[level]] <- list(
      owner = owner, parent = parent, sibling = sibling, kind = kind,
      backing = ifelse(kind %in% c("Date", "POSIXct"), type, NA_character_),
      size = size, named = !vapply(labels, is.null, TRUE), labels = labels,
      levels = levels, flags = payload("logical"), ints = payload("integer"),
      doubles = payload("double"), strings = payload("character")
    )
    if (!any(lists)) break
    parent <- rep.int(offset + which(lists), size[lists])
    sibling <- sequence(size[lists])
    owner <- rep.int(owner[lists], size[lists])
    offset <- offset + length(values)
    values <- unlist(values[lists], recursive = FALSE, use.names = FALSE)
  }
  parts <- parts[seq_len(level)]
  columns <- lapply(names(parts[[1L]]), function(name) {
    unlist(lapply(parts, `[[`, name), recursive = FALSE, use.names = FALSE)
  })
  names(columns) <- names(parts[[1L]])
  # Stable grouping makes earlier breadth-first parents precede children.
  index <- order(columns$owner, method = "radix")
  local <- integer(length(index))
  counts <- tabulate(columns$owner, length(parts[[1L]]$owner))
  local[index] <- sequence(counts)
  columns$parent <- c(0L, local)[columns$parent + 1L]
  rows <- lapply(columns, `[`, index)
  rows$node <- local[index]
  rows$parent_node <- rows$parent
  rows$parent <- NULL
  rows
}

ledgr_parameter_write <- function(con, kind, id, member, role, fingerprint, values) {
  ledgr_parameter_keys(kind, id, member, role, fingerprint, ledgr_parameter_publication_error)
  if (length(values) != length(member) || !ledgr_diagnostic_explicit_transaction(con)) {
    rlang::abort("Parameter publication requires all records in the owner's transaction.",
                 class = "ledgr_internal_error")
  }
  nodes <- ledgr_parameter_project(values)
  at <- nodes$owner
  counts <- tabulate(at, length(member))
  elements <- as.integer(rowsum(nodes$size * (!nodes$kind %in% c("list", "NULL")),
                                at, reorder = FALSE))
  headers <- data.frame(
    owner_kind = kind, parent_id = id, member = member, role = role, fingerprint = fingerprint,
    node_count = counts, element_count = elements,
    binding = ledgr_parameter_bindings(kind, id, member, role, fingerprint, counts, elements)
  )
  nodes$owner <- NULL
  nodes <- cbind(headers[at, 1:4], tibble::as_tibble(nodes))
  ledgr_store_append(con, "parameter_owners", headers)
  ledgr_store_append(con, "parameter_nodes", nodes)
  invisible(NULL)
}
