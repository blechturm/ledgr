# Sweep 9. The complete mapping owns every input once. Only the residual
# feature declarations and resolution diagnostics use the record codec.
ledgr_sweep_declarations <- function(sweep) {
  m <- attr(sweep, "candidate_features", exact = TRUE)
  defs <- attr(sweep, "sweep_definitions", exact = TRUE)
  ledgr_sweep_storage_json(list(
    definitions = lapply(defs, function(d) d[c("id", "fingerprint", "params_hash")]),
    members = lapply(seq_len(nrow(m)), function(i) {
      list(feature_set_hash = m$feature_set_hash[[i]],
           error_class = m$error_class[[i]], error_msg = m$error_msg[[i]],
           alias_order = as.list(names(m$alias_map[[i]])),
           alias_map_json = m$alias_map_json[[i]], alias_map_hash = m$alias_map_hash[[i]],
           alias_map_version = m$alias_map_version[[i]])
    })
  ))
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
             "feature_set_hash", "definition_links", "alias_map", "alias_map_json", "alias_map_hash",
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
        !identical(p$feature_set_hash, m$feature_set_hash[[j]])) invalid()
  }
  list(mapping = m, definitions = defs)
}

ledgr_save_sweep_inputs <- function(con, parent, candidates, inputs) {
  m <- inputs$mapping
  defs <- inputs$definitions
  map <- tibble::tibble(
    candidate_row = m$candidate_row, label = m$candidate_label,
    strategy_hash = m$params_hash, feature_hash = m$feature_params_hash,
    resolution = ifelse(m$status == "ok", "resolved", "failed"),
    definition_links = m$definition_links
  )
  ledgr_parameter_sweep_write(con, parent, map, candidates, m$params, m$feature_params)
  if (length(defs)) {
    ledgr_parameter_write(con, "sweep_indicator", parent$sweep_id, seq_along(defs),
                          rep.int("indicator", length(defs)), vapply(defs, `[[`, "", "params_hash"),
                          lapply(defs, `[[`, "params"))
  }
}

ledgr_read_sweep_inputs <- function(con, parent) {
  evidence <- ledgr_parameter_sweep_read(con, parent$sweep_id)
  map <- evidence$map
  declared <- ledgr_json_read_config(parent$candidate_features_json)
  defs <- declared$definitions
  rows <- declared$members
  if (length(rows) != nrow(map) || length(defs) != evidence$definitions) {
    ledgr_parameter_invalid("sweep", "Missing mapping or definition.")
  }
  if (length(defs)) {
    values <- ledgr_parameter_read(con, "sweep_indicator", parent$sweep_id, seq_along(defs),
                                   rep.int("indicator", length(defs)), vapply(defs, `[[`, "", "params_hash"))
    defs <- Map(function(d, params) {
      list(id = d$id, fingerprint = d$fingerprint, params_hash = d$params_hash, params = params)
    }, defs, values)
  }
  field <- function(key, missing = NA_character_) {
    vapply(rows, function(row) row[[key]] %||% missing, missing)
  }
  ids <- vapply(defs, `[[`, "", "id")
  prints <- vapply(defs, `[[`, "", "fingerprint")
  links <- map$definition_links
  mapping <- tibble::tibble(
    definition_links = links, candidate_label = map$label, candidate_row = map$candidate_row,
    params_hash = map$strategy_hash, feature_params_hash = map$feature_hash,
    status = ifelse(map$resolution == "resolved", "ok", "failed"),
    error_class = field("error_class"), error_msg = field("error_msg"),
    feature_params = map$feature, params = map$strategy,
    feature_ids = lapply(links, function(x) ids[x]),
    feature_fingerprints = lapply(links, function(x) prints[x]),
    feature_set_hash = field("feature_set_hash"),
    alias_map = lapply(rows, function(row) ledgr_alias_map_from_json(row$alias_map_json, row$alias_order)),
    alias_map_json = field("alias_map_json"), alias_map_hash = field("alias_map_hash"),
    alias_map_version = field("alias_map_version", NA_integer_)
  )
  list(mapping = mapping, definitions = defs)
}
