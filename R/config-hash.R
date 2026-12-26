config_hash <- function(config) {
  ledgr_record_hash("ledgr.execution", config_hash_payload(config), ledgr_identity_rule_version)
}

config_hash_payload <- function(config) {
  if (!identical(config[["identity_rule_version"]], ledgr_identity_rule_version)) {
    rlang::abort(
      sprintf("Config identity_rule_version must equal %d.", ledgr_identity_rule_version),
      class = "ledgr_invalid_config"
    )
  }
  snapshot_hash <- config$data$snapshot_hash
  if (!is.character(snapshot_hash) || length(snapshot_hash) != 1L ||
      is.na(snapshot_hash) || !nzchar(snapshot_hash)) {
    rlang::abort(
      "Config field data.snapshot_hash must be a non-empty character scalar.",
      class = "ledgr_invalid_config"
    )
  }
  if (!is.list(config$risk_chain) ||
      is.null(config$risk_chain$risk_chain_hash) ||
      is.null(config$risk_chain$risk_plan)) {
    rlang::abort(
      "Config field risk_chain must contain current risk identity.",
      class = "ledgr_invalid_config"
    )
  }
  payload <- ledgr_parameter_residual(config)
  payload$db_path <- NULL
  payload$run_id <- NULL
  payload$alias_map_order <- NULL
  payload$sweep_retention <- NULL
  if (is.list(payload$data)) {
    payload$data$snapshot_db_path <- NULL
    # Rule 9 retains content-based snapshot identity
    # from rule 4 and the unified canonical execution semantics of rule 5,
    # without the retired execution-mode and checkpoint fields (LR-12, LR-20).
    payload$data$snapshot_id <- NULL
  }
  if (is.list(payload$sweep)) {
    payload$sweep$sweep_retention <- NULL
    payload$sweep$retention <- NULL
    if (length(payload$sweep) == 0L) {
      payload$sweep <- NULL
    }
  }
  if (is.list(payload$features)) {
    payload$features$feature_set_hash <- NULL
  }
  if (is.list(payload$features) && is.list(payload$features$defs) && length(payload$features$defs) > 0L) {
    # Dense preparation now records the field vector for verification.
    # Its historical identity binds the base fingerprint only.
    if (!isTRUE(payload$availability$active)) {
      payload$features$defs <- lapply(payload$features$defs, function(def) {
        def$required_fields <- NULL
        def
      })
    }
    feature_ids <- vapply(payload$features$defs, function(def) {
      if (is.list(def) && is.character(def$id) && length(def$id) == 1L && !is.na(def$id)) {
        return(def$id)
      }
      NA_character_
    }, character(1))
    if (all(!is.na(feature_ids))) {
      payload$features$defs <- payload$features$defs[order(feature_ids, method = "radix")]
    }
  }
  payload
}

# Rule 9 binds constructed strategy, feature and definition fingerprints.
# Exact-price execution, snapshot content and the exclusions above remain.
ledgr_identity_rule_version <- 9L
