ledgr_walk_forward_candidate_schema_version <- "v5"

ledgr_walk_forward_hash_scalar <- function(x, arg) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    rlang::abort(
      sprintf("%s must be a non-empty character scalar.", arg),
      class = c("ledgr_walk_forward_invalid_identity", "ledgr_invalid_args")
    )
  }
  x
}

ledgr_walk_forward_nullable_seed <- function(x, arg = "`execution_seed`") {
  if (is.null(x)) {
    return(NA_integer_)
  }
  if (length(x) != 1L || is.na(x)) {
    return(NA_integer_)
  }
  if (!is.numeric(x) || !is.finite(x) || x != as.integer(x)) {
    rlang::abort(
      sprintf("%s must be an integer scalar or NA.", arg),
      class = c("ledgr_walk_forward_invalid_identity", "ledgr_invalid_args")
    )
  }
  as.integer(x)
}

ledgr_walk_forward_candidate_payload <- function(params_hash,
                                                 feature_params_hash,
                                                 strategy_hash,
                                                 feature_set_hash,
                                                 alias_map_hash,
                                                 metric_context_hash,
                                                 cost_model_hash,
                                                 risk_chain_hash,
                                                 execution_seed = NA_integer_,
                                                 schedule_identity = NULL,
                                                 quantity_step = NULL) {
  out <- list(
    params_hash = ledgr_walk_forward_hash_scalar(params_hash, "`params_hash`"),
    feature_params_hash = ledgr_walk_forward_hash_scalar(feature_params_hash, "`feature_params_hash`"),
    strategy_hash = ledgr_walk_forward_hash_scalar(strategy_hash, "`strategy_hash`"),
    feature_set_hash = if (identical(feature_set_hash, NA_character_)) NULL else
      ledgr_walk_forward_hash_scalar(feature_set_hash, "`feature_set_hash`"),
    alias_map_hash = ledgr_walk_forward_hash_scalar(alias_map_hash, "`alias_map_hash`"),
    metric_context_hash = ledgr_walk_forward_hash_scalar(metric_context_hash, "`metric_context_hash`"),
    cost_model_hash = ledgr_walk_forward_hash_scalar(cost_model_hash, "`cost_model_hash`"),
    risk_chain_hash = ledgr_walk_forward_hash_scalar(risk_chain_hash, "`risk_chain_hash`"),
    execution_seed = ledgr_walk_forward_nullable_seed(execution_seed),
    candidate_schema_version = ledgr_walk_forward_candidate_schema_version
  )
  out["strategy_schedule"] <- list(schedule_identity)
  out["sizing"] <- list(NULL)
  # The quantity-step policy is bound by name and absent for whole units,
  # so a whole-unit candidate key is unchanged (quantity-step.R).
  if (!is.null(quantity_step)) {
    out$sizing <- list(quantity_step = ledgr_quantity_step_policy(quantity_step, "`quantity_step`"))
  }
  out
}

ledgr_walk_forward_candidate_key <- function(params_hash,
                                             feature_params_hash,
                                             strategy_hash,
                                             feature_set_hash,
                                             alias_map_hash,
                                             metric_context_hash,
                                             cost_model_hash,
                                             risk_chain_hash,
                                             execution_seed = NA_integer_,
                                             schedule_identity = NULL,
                                             quantity_step = NULL) {
  ledgr_record_hash("ledgr.walk_candidate", ledgr_walk_forward_candidate_payload(
    params_hash = params_hash,
    feature_params_hash = feature_params_hash,
    strategy_hash = strategy_hash,
    feature_set_hash = feature_set_hash,
    alias_map_hash = alias_map_hash,
    metric_context_hash = metric_context_hash,
    cost_model_hash = cost_model_hash,
    risk_chain_hash = risk_chain_hash,
    execution_seed = execution_seed,
    schedule_identity = schedule_identity,
    quantity_step = quantity_step
  ))
}

ledgr_walk_forward_execution_seed <- function(master_seed,
                                              fold_seq,
                                              window,
                                              params_hash,
                                              feature_params_hash) {
  if (is.null(master_seed)) {
    return(NA_integer_)
  }
  if (length(master_seed) == 0L || (length(master_seed) == 1L && is.na(master_seed))) {
    return(NA_integer_)
  }
  master_seed <- ledgr_seed_normalize(master_seed)
  fold_seq <- ledgr_walk_forward_validate_positive_integer(fold_seq, "`fold_seq`")
  window <- match.arg(window, c("train", "test"))
  ledgr_candidate_seed(master_seed, ledgr_hash_bytes(params_hash),
                       ledgr_hash_bytes(feature_params_hash), fold_seq, window)
}

ledgr_walk_forward_candidate_identity <- function(params_hash,
                                                  feature_params_hash,
                                                  strategy_hash,
                                                  feature_set_hash,
                                                  alias_map_hash,
                                                  metric_context_hash,
                                                  cost_model_hash,
                                                  risk_chain_hash,
                                                  master_seed = NULL,
                                                  fold_seq,
                                                  window,
                                                  schedule_identity = NULL,
                                                  quantity_step = NULL) {
  unseeded_candidate_key <- ledgr_walk_forward_candidate_key(
    params_hash = params_hash,
    feature_params_hash = feature_params_hash,
    strategy_hash = strategy_hash,
    feature_set_hash = feature_set_hash,
    alias_map_hash = alias_map_hash,
    metric_context_hash = metric_context_hash,
    cost_model_hash = cost_model_hash,
    risk_chain_hash = risk_chain_hash,
    execution_seed = NA_integer_,
    schedule_identity = schedule_identity,
    quantity_step = quantity_step
  )
  execution_seed <- ledgr_walk_forward_execution_seed(
    master_seed = master_seed,
    fold_seq = fold_seq,
    window = window,
    params_hash = params_hash,
    feature_params_hash = feature_params_hash
  )
  candidate_key <- ledgr_walk_forward_candidate_key(
    params_hash = params_hash,
    feature_params_hash = feature_params_hash,
    strategy_hash = strategy_hash,
    feature_set_hash = feature_set_hash,
    alias_map_hash = alias_map_hash,
    metric_context_hash = metric_context_hash,
    cost_model_hash = cost_model_hash,
    risk_chain_hash = risk_chain_hash,
    execution_seed = execution_seed,
    schedule_identity = schedule_identity,
    quantity_step = quantity_step
  )
  list(
    candidate_key = candidate_key,
    unseeded_candidate_key = unseeded_candidate_key,
    execution_seed = execution_seed
  )
}

ledgr_walk_forward_param_grid_hash <- function(mapping) {
  # Fixed-width lower-case hex has the same radix order as its raw bytes.
  pairs <- sort(paste0(mapping$params_hash, mapping$feature_params_hash), method = "radix")
  ledgr_parameter_hex(ledgr_identity_hash(list("ledgr.grid", 2L, unname(pairs))))
}

ledgr_walk_forward_experiment_hash <- function(config) {
  if (!inherits(config, "ledgr_config")) {
    rlang::abort(
      "`config` must be a ledgr_config object.",
      class = c("ledgr_walk_forward_invalid_identity", "ledgr_invalid_args")
    )
  }
  payload <- config_hash_payload(config)
  payload <- ledgr_walk_forward_experiment_payload_drop_separate_identity(payload)
  ledgr_record_hash("ledgr.experiment", payload)
}

ledgr_walk_forward_experiment_payload_drop_separate_identity <- function(payload) {
  payload$cost_model <- NULL
  payload$risk_chain <- NULL
  payload$metric_context <- NULL
  payload$metric_context_hash <- NULL
  payload$metric_context_version <- NULL
  if (is.list(payload$engine)) {
    payload$engine$seed <- NULL
  }
  payload
}

ledgr_walk_forward_session_payload <- function(snapshot_hash,
                                               experiment_hash,
                                               param_grid_hash,
                                               fold_list_hash,
                                               selection_rule_hash,
                                               metric_context_hash,
                                               cost_model_hash,
                                               risk_chain_hash,
                                               master_seed = NULL,
                                               opening_state_policy = "carry_test_state",
                                               ledgr_version = as.character(utils::packageVersion("ledgr")),
                                               no_selection = "fail") {
  payload <- list(
    snapshot_hash = ledgr_walk_forward_hash_scalar(snapshot_hash, "`snapshot_hash`"),
    experiment_hash = ledgr_walk_forward_hash_scalar(experiment_hash, "`experiment_hash`"),
    param_grid_hash = ledgr_walk_forward_hash_scalar(param_grid_hash, "`param_grid_hash`"),
    fold_list_hash = ledgr_walk_forward_hash_scalar(fold_list_hash, "`fold_list_hash`"),
    selection_rule_hash = ledgr_walk_forward_hash_scalar(selection_rule_hash, "`selection_rule_hash`"),
    metric_context_hash = ledgr_walk_forward_hash_scalar(metric_context_hash, "`metric_context_hash`"),
    cost_model_hash = ledgr_walk_forward_hash_scalar(cost_model_hash, "`cost_model_hash`"),
    risk_chain_hash = ledgr_walk_forward_hash_scalar(risk_chain_hash, "`risk_chain_hash`"),
    master_seed = ledgr_seed_normalize(master_seed),
    opening_state_policy = ledgr_walk_forward_opening_state_policy(opening_state_policy),
    walk_forward_schema_version = ledgr_walk_forward_schema_version,
    ledgr_version = ledgr_walk_forward_hash_scalar(ledgr_version, "`ledgr_version`")
  )
  # "fail" is the pre-Cut-10 behavior and keeps its identity; any other
  # no-selection policy changes results and therefore the session ID.
  if (!identical(no_selection, "fail")) {
    payload$no_selection <- ledgr_walk_forward_hash_scalar(no_selection, "`no_selection`")
  }
  payload
}

ledgr_walk_forward_session_id <- function(snapshot_hash,
                                          experiment_hash,
                                          param_grid_hash,
                                          fold_list_hash,
                                          selection_rule_hash,
                                          metric_context_hash,
                                          cost_model_hash,
                                          risk_chain_hash,
                                          master_seed = NULL,
                                          opening_state_policy = "carry_test_state",
                                          ledgr_version = as.character(utils::packageVersion("ledgr")),
                                          no_selection = "fail") {
  payload <- ledgr_walk_forward_session_payload(
    snapshot_hash = snapshot_hash,
    experiment_hash = experiment_hash,
    param_grid_hash = param_grid_hash,
    fold_list_hash = fold_list_hash,
    selection_rule_hash = selection_rule_hash,
    metric_context_hash = metric_context_hash,
    cost_model_hash = cost_model_hash,
    risk_chain_hash = risk_chain_hash,
    master_seed = master_seed,
    opening_state_policy = opening_state_policy,
    ledgr_version = ledgr_version,
    no_selection = no_selection
  )
  payload["no_selection"] <- list(payload[["no_selection"]])
  ledgr_record_hash("ledgr.walk_session", payload)
}

ledgr_walk_forward_opening_state_policy <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    rlang::abort(
      "`opening_state_policy` must be a non-empty character scalar.",
      class = c("ledgr_walk_forward_invalid_identity", "ledgr_invalid_args")
    )
  }
  if (!x %in% c("carry_test_state", "flat_test_state")) {
    rlang::abort(
      "`opening_state_policy` must be \"carry_test_state\" or \"flat_test_state\" in v1.",
      class = c("ledgr_walk_forward_invalid_identity", "ledgr_invalid_args")
    )
  }
  x
}

# The header alone must bind the ID on read and before replacement. Reuse
# the writer projection, including the recorded package version and NULL seed.
ledgr_walk_forward_verify_header <- function(row, requested, meta) {
  invalid <- function() rlang::abort("Walk-forward session identity mismatch.",
                                     class = "ledgr_walk_forward_invalid_session")
  if (nrow(row) != 1L || !identical(row$session_id, requested) ||
      !isTRUE(meta$no_selection %in% c("previous", "fail"))) invalid()
  key <- tryCatch(ledgr_walk_forward_session_id(
    row$snapshot_hash, row$experiment_hash, row$param_grid_hash, row$fold_list_hash,
    row$selection_rule_hash, row$metric_context_hash, row$cost_model_hash, row$risk_chain_hash,
    if (!is.na(row$master_seed)) row$master_seed, row$opening_state_policy, row$ledgr_version,
    meta$no_selection
  ), ledgr_invalid_args = function(e) invalid())
  if (!identical(key, requested)) invalid()
  invisible(TRUE)
}
