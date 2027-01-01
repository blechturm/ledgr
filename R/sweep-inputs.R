# The ordered map owns resolution once, including rejected candidates.
ledgr_sweep_map <- function(m) {
  tibble::tibble(
    candidate_row = m$candidate_row, label = m$candidate_label,
    strategy_hash = m$params_hash, feature_hash = m$feature_params_hash,
    resolution = ifelse(m$status == "ok", "resolved", "failed"),
    definition_links = m$definition_links,
    feature_set_hash = m$feature_set_hash,
    error_class = m$error_class, error_msg = m$error_msg,
    aliases = lapply(m$alias_map, function(x) as.character(names(x))),
    feature_ids = lapply(m$alias_map, as.character),
    identities = lapply(m$alias_identity_map, as.character),
    alias_map_hash = m$alias_map_hash, alias_map_version = m$alias_map_version
  )
}

ledgr_sweep_input_mismatch <- function() {
  rlang::abort("Saved candidates must match their original grid rows, definitions and resolution evidence.",
               class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args"))
}

ledgr_sweep_inputs <- function(sweep, stored = FALSE) {
  invalid <- if (stored) function() ledgr_parameter_invalid("sweep", "Inconsistent grid evidence.") else
    ledgr_sweep_input_mismatch
  m <- attr(sweep, "candidate_features", exact = TRUE)
  defs <- attr(sweep, "sweep_definitions", exact = TRUE)
  seed <- attr(sweep, "master_seed", exact = TRUE)
  ledgr_check_seed_markers(attributes(sweep))
  if (!is.data.frame(m) || !nrow(m) || !is.list(defs) ||
      !all(c("candidate_label", "candidate_row", "params_hash", "feature_params_hash", "status",
             "error_class", "error_msg", "feature_params", "params", "feature_ids", "feature_fingerprints",
             "feature_set_hash", "definition_links", "alias_map", "alias_identity_map", "alias_map_hash",
             "alias_map_version") %in% names(m)) ||
      !identical(m$candidate_row, seq_len(nrow(m))) ||
      anyDuplicated(m$candidate_label) || anyDuplicated(sweep$candidate_row) ||
      !all(m$status %in% c("failed", "ok")) ||
      !identical(ledgr_feature_set_hash(ledgr_sweep_feature_union(m)),
                 attr(sweep, "feature_union_hash", exact = TRUE))) invalid()
  at <- match(sweep$candidate_row, m$candidate_row)
  if (anyNA(at) || !identical(sweep$candidate_id, m$candidate_label[at]) ||
      !identical(sweep$params, m$params[at], num.eq = FALSE) ||
      !identical(sweep$feature_params, m$feature_params[at], num.eq = FALSE) ||
      !identical(sweep$feature_fingerprints, m$feature_fingerprints[at])) invalid()
  failed <- m$status == "failed"
  if (anyDuplicated(paste0(m$params_hash, m$feature_params_hash)) ||
      !identical(is.na(m$feature_set_hash), failed) ||
      !identical(!is.na(m$error_class) & nzchar(m$error_class), failed) ||
      !identical(!is.na(m$error_msg), failed) ||
      any(lengths(m$definition_links)[failed] != 0L)) invalid()
  unresolved <- which(failed[at])
  if (!all(sweep$status[unresolved] %in% "FAILED") ||
      !identical(sweep$error_class[unresolved], m$error_class[at[unresolved]]) ||
      !identical(sweep$error_msg[unresolved], m$error_msg[at[unresolved]])) invalid()
  ids <- vapply(defs, `[[`, "", "id")
  fp <- vapply(defs, `[[`, "", "fingerprint")
  links <- m$definition_links
  if (anyDuplicated(fp) ||
      !identical(unique(as.integer(unlist(links, use.names = FALSE))), seq_along(defs)) ||
      !identical(m$feature_ids, lapply(links, function(x) ids[x])) ||
      !identical(m$feature_fingerprints, lapply(links, function(x) fp[x])) ||
      !identical(m$feature_set_hash[!failed],
                 vapply(m$feature_fingerprints[!failed], ledgr_feature_set_hash, ""))) invalid()
  # On read the grouped owner reader already checked actual values and hashes.
  if (!stored) {
    for (j in seq_len(nrow(m))) {
      aliases <- ledgr_alias_map_storage(m$alias_map[[j]], m$alias_identity_map[[j]])
      if (!identical(names(m$alias_map[[j]]), names(m$alias_identity_map[[j]])) ||
          !identical(aliases$alias_identity_map, m$alias_identity_map[[j]]) ||
          !identical(aliases$alias_map_hash, m$alias_map_hash[j]) ||
          !identical(aliases$alias_map_version, m$alias_map_version[j]) ||
          !all(aliases$alias_map %in% m$feature_ids[[j]])) invalid()
    }
    check <- function(values, hashes, role) {
      actual <- vapply(values, function(x) {
        value <- ledgr_parameter_value(x, role)
        if (!identical(value, x, num.eq = FALSE)) invalid()
        ledgr_parameter_hash(value, role)
      }, "")
      if (!identical(actual, hashes)) invalid()
    }
    check(m$params, m$params_hash, "strategy")
    check(m$feature_params, m$feature_params_hash, "feature")
    check(lapply(defs, `[[`, "params"), vapply(defs, `[[`, "", "params_hash"), "indicator")
  }
  if (!identical(sweep$execution_seed, ledgr_grid_seeds(seed, m)[at])) ledgr_seed_mismatch()
  # Each saved row carries its own heterogeneous provenance record. Check
  # it against the indexed map once at the boundary, with no row queries.
  for (i in seq_along(at)) {
    p <- sweep$provenance[[i]]
    ledgr_check_seed_markers(p)
    j <- at[[i]]
    if (!"master_seed" %in% names(p) || !identical(p$master_seed, seed)) ledgr_seed_mismatch()
    if (!identical(p$params_hash, m$params_hash[[j]]) ||
        !identical(p$feature_params_hash, m$feature_params_hash[[j]]) ||
        !identical(p$alias_map, m$alias_map[[j]]) ||
        !identical(p$alias_identity_map, m$alias_identity_map[[j]]) ||
        !identical(p$alias_map_hash, m$alias_map_hash[j]) ||
        !identical(p$alias_map_version, m$alias_map_version[j]) ||
        !identical(p$feature_set_hash, m$feature_set_hash[[j]])) invalid()
  }
  list(mapping = m, definitions = defs)
}

ledgr_save_sweep_inputs <- function(con, parent, candidates, inputs) {
  m <- inputs$mapping
  defs <- inputs$definitions
  map <- ledgr_sweep_map(m)
  records <- attr(parent, "records", exact = TRUE)
  attr(parent, "records") <- NULL
  ledgr_parameter_sweep_write(con, parent, map, candidates, m$params, m$feature_params)
  ledgr_parameter_write(con, "sweep_record", parent$sweep_id, rep.int(1L, length(records$values)),
                        names(records$values), unname(records$bindings), records$values)
  if (length(defs)) {
    ledgr_parameter_write(con, "sweep_indicator", parent$sweep_id, seq_along(defs),
                          rep.int("indicator", length(defs)), vapply(defs, `[[`, "", "params_hash"),
                          lapply(defs, `[[`, "params"))
  }
}

ledgr_read_sweep_inputs <- function(con, parent) {
  evidence <- ledgr_parameter_sweep_read(con, parent$sweep_id)
  map <- evidence$map
  declared <- parent$records$definitions
  if (any(lengths(declared) != evidence$definitions)) {
    ledgr_parameter_invalid("sweep", "Missing definition.")
  }
  defs <- Map(function(id, fingerprint, params_hash) {
    list(id = id, fingerprint = fingerprint, params_hash = params_hash)
  }, unname(as.list(declared$id)), unname(as.list(declared$fingerprint)),
     unname(as.list(declared$params_hash)))
  if (length(defs)) {
    values <- ledgr_parameter_read(con, "sweep_indicator", parent$sweep_id, seq_along(defs),
                                   rep.int("indicator", length(defs)), vapply(defs, `[[`, "", "params_hash"))
    defs <- Map(function(d, params) {
      list(id = d$id, fingerprint = d$fingerprint, params_hash = d$params_hash, params = params)
    }, defs, values)
  }
  aliases <- function(values) {
    Map(function(keys, x) {
      if (length(keys)) stats::setNames(x, keys)
    }, map$aliases, values)
  }
  ids <- vapply(defs, `[[`, "", "id")
  prints <- vapply(defs, `[[`, "", "fingerprint")
  links <- map$definition_links
  mapping <- tibble::tibble(
    definition_links = links, candidate_label = map$label, candidate_row = map$candidate_row,
    params_hash = map$strategy_hash, feature_params_hash = map$feature_hash,
    status = ifelse(map$resolution == "resolved", "ok", "failed"),
    error_class = map$error_class, error_msg = map$error_msg,
    feature_params = map$feature, params = map$strategy,
    feature_ids = lapply(links, function(x) ids[x]),
    feature_fingerprints = lapply(links, function(x) prints[x]),
    feature_set_hash = map$feature_set_hash,
    alias_map = aliases(map$feature_ids), alias_identity_map = aliases(map$identities),
    alias_map_hash = map$alias_map_hash, alias_map_version = map$alias_map_version
  )
  list(mapping = mapping, definitions = defs)
}
