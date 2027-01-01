ledgr_run_registration <- function(con,
                                   cfg,
                                   run_id,
                                   seed,
                                   snapshot_id,
                                   metric_context,
                                   source = ledgr_declared_source(cfg, NULL),
                                   exit_state = NULL,
                                   preparation = NULL) {
  if (!identical(snapshot_id, source$id)) ledgr_snapshot_mismatch()
  cfg_hash <- config_hash(cfg)

  if (is.null(run_id)) {
    if (!is.null(cfg$run_id) && is.character(cfg$run_id) && length(cfg$run_id) == 1 && nzchar(cfg$run_id) && !is.na(cfg$run_id)) {
      run_id <- cfg$run_id
    } else {
      run_id <- paste0(
        "run_",
        substr(ledgr_record_hash("ledgr.run_id", list(cfg_hash, seed)), 1, 16)
      )
    }
  }

  if (!is.character(run_id) || length(run_id) != 1 || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }

  engine_version <- as.character(utils::packageVersion("ledgr"))
  metric_context <- ledgr_metric_context_resolve(metric_context)
  metric_context_storage <- ledgr_metric_context_storage(metric_context)

  run_row <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT run_id, status, config_hash, config_binding, snapshot_id, snapshot_hash,
            snapshot_source, snapshot_locator, metric_context_hash, metric_context_version,
            context_binding, feature_set_hash, config_schedule_hash, config_snapshot_id, config_snapshot_hash FROM {run}runs WHERE run_id = ?"),
    params = list(run_id)
  )
  if (nrow(run_row) > 0) {
    found_run_ids <- as.character(run_row$run_id)
    if (length(found_run_ids) != 1L || !identical(found_run_ids[[1]], run_id)) {
      rlang::abort(
        sprintf(
          "Run lookup returned unexpected run_id. Requested %s, got %s.",
          run_id,
          paste(found_run_ids, collapse = ", ")
        ),
        class = "ledgr_run_lookup_mismatch"
      )
    }
  }

  is_resume <- nrow(run_row) > 0

  if (is_resume) {
    stored_cfg <- ledgr_run_config_read(con, run_id, run_row)
    stored_snapshot_hash <- stored_cfg[["data"]][["snapshot_hash"]]
    if (!identical(
      stored_cfg[["identity_rule_version"]],
      ledgr_identity_rule_version
    ) || !is.character(stored_snapshot_hash) ||
        length(stored_snapshot_hash) != 1L ||
        is.na(stored_snapshot_hash) ||
        !nzchar(stored_snapshot_hash)) {
      rlang::abort(
        sprintf("Run '%s' has an invalid current identity record.", run_id),
        class = "ledgr_invalid_config"
      )
    }
    ledgr_policy_schema_require_current(stored_cfg, run_id = run_id)
    ledgr_execution_timing_require_current(stored_cfg)
    ledgr_history_identity_require_current(stored_cfg$history)
    record <- ledgr_recorded_source(run_row, stored_cfg)
    if (!identical(run_row$feature_set_hash, stored_cfg$features$feature_set_hash)) {
      rlang::abort("Stored feature set disagrees with configuration.", class = "ledgr_invalid_run")
    }
    stored_cfg_hash <- run_row$config_hash[[1]]
    ledgr_run_config_check(stored_cfg, stored_cfg_hash)
    stored_cfg <- ledgr_run_parameters(con, run_id, stored_cfg)
    if (run_row$status %in% c("DONE", "INCOMPLETE")) ledgr_run_check_fields(con, run_id, stored_cfg)
    if (!identical(stored_cfg_hash, cfg_hash)) ledgr_run_conflict(stored_cfg, cfg)
    # Config identity sorts definitions by ID. The stored table uses the
    # original ordinals, so compare bindings by ID after verifying each row.
    bindings <- function(x) {
      defs <- x$features$defs
      ids <- vapply(defs, function(d) d[["id"]], "")
      i <- order(ids, method = "radix")
      stats::setNames(vapply(defs, function(d) d[["params_hash"]], "")[i], ids[i])
    }
    if (!identical(bindings(stored_cfg), bindings(cfg)) ||
        !identical(stored_cfg$strategy_params_hash, cfg$strategy_params_hash) ||
        !identical(stored_cfg$feature_params_hash, cfg$feature_params_hash)) {
      ledgr_parameter_invalid("run", "Invocation disagrees with the stored bindings.")
    }
    if (identical(cfg$strategy$id, "functional")) {
      key <- cfg$strategy$params$strategy_key
      seal <- ledgr_get_strategy_admission(key)
      prior <- ledgr_strategy_extract_fetch(con, run_id)
      if (nrow(prior) != 1L || !identical(prior$strategy_type, "functional")) ledgr_strategy_mismatch()
      ledgr_strategy_schedule_from_record(prior, stored_cfg)
      ledgr_run_versions(con, prior)
      p <- stored_cfg$strategy$provenance
      if (nrow(prior) != 1L || !identical(stored_cfg$strategy$id, "functional") ||
          !identical(stored_cfg$strategy$params$strategy_key, key) ||
          !is.list(p) || !identical(p[names(cfg$strategy$provenance)], cfg$strategy$provenance) ||
          !identical(prior$strategy_params_hash[[1L]], cfg$strategy_params_hash) ||
          !identical(prior$strategy_source[[1L]], seal$source) ||
          !identical(prior$evidence[[1L]], seal$evidence) ||
          !identical(prior$strategy_source_hash[[1L]], seal$record$text_hash) ||
          !identical(prior$reproducibility_level[[1L]], seal$preflight$tier) ||
          !identical(prior$strategy_type[[1L]], "functional") ||
          !identical(prior$strategy_source_capture_method[[1L]], seal$method)) {
        ledgr_strategy_mismatch()
      }
    }
    stored_metric_context_hash <- run_row$metric_context_hash[[1]]
    # Metric context is not execution identity, but a repeated call that supplies a
    # conflicting context is ambiguous. Fail loudly rather than silently ignoring it.
    if (!identical(stored_metric_context_hash, metric_context_storage$hash)) {
      rlang::abort("Existing run metric_context_hash does not match this invocation.", class = "ledgr_run_hash_mismatch")
    }
    if (!identical(run_row$metric_context_version[[1L]], metric_context_storage$version) ||
        !ledgr_binding_text(run_row$context_binding[[1L]])) {
      rlang::abort("Existing run metric context is incomplete or invalid.", class = "ledgr_invalid_metric_context")
    }
    # Labels can differ without changing metric identity. Validate the
    # stored metric record against its own hash, not the invocation's label.
    ledgr_run_metric_context_from_row(con, run_row)
    if (!identical(record, source)) {
      rlang::abort("Existing run snapshot binding does not match this invocation.",
                   class = "ledgr_run_hash_mismatch")
    }
  }

  # Only an identified, matching unfinished attempt can acquire a failure.
  # Knowledge refusal is a precondition, even for an existing attempt.
  bound <- NULL
  admitted <- FALSE
  on.exit({
    if (!admitted) {
      if (is_resume && !is.null(exit_state) &&
          !inherits(exit_state$condition, "ledgr_fact_knowledge_missing")) {
        ledgr_run_fold_exit_guard(exit_state, con, run_id)
      }
      if (!is.null(bound)) bound$release()
    }
  }, add = TRUE)
  bound <- ledgr_bind_source(con, source)
  con <- bound$con
  ledgr_prove_source(con)
  ledgr_availability_require_fact_knowledge(con, snapshot_id)
  if (!is_resume || !identical(run_row$status[[1L]], "DONE")) force(preparation)

  if (!is_resume) {
    run_created_at_utc <- as.POSIXct(Sys.time(), tz = "UTC")
    DBI::dbWithTransaction(con, {
      bindings <- tryCatch(
        ledgr_write_strategy_provenance(con, run_id, cfg, metric_context, run_created_at_utc),
        error = function(e) {
          rlang::abort(conditionMessage(e),
            class = "ledgr_run_provenance_failed", parent = e)
        }
      )
      DBI::dbExecute(con, ledgr_sql(con, "
        INSERT INTO {run}runs (
          run_id, created_at_utc, engine_version, config_binding, config_hash,
          config_snapshot_id, config_snapshot_hash, config_schedule_hash,
          feature_set_hash, timing_type, availability_active, provider_version, execution_timing_version,
          snapshot_id, snapshot_hash, snapshot_source, snapshot_locator,
          context_binding, metric_context_hash, metric_context_version, status, error_msg
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'CREATED', NULL)"),
        params = list(run_id, run_created_at_utc, engine_version, bindings$config, cfg_hash,
          cfg$data$snapshot_id, cfg$data$snapshot_hash,
          ledgr_strategy_schedule_hash(cfg$strategy_schedule) %||% NA_character_,
          cfg$features$feature_set_hash, cfg$timing_model$type_id, isTRUE(cfg$availability$active),
          cfg$availability$provider_version %||% NA_character_,
          cfg$availability$execution_timing_version %||% NA_integer_,
          snapshot_id, source$root, source$kind, source$locator,
          bindings$context, metric_context_storage$hash, metric_context_storage$version))
      ledgr_run_parameter_write(con, run_id, cfg)
      ledgr_diagnostic_initialize_run(con, run_id)
      inserted_run <- DBI::dbGetQuery(
        con,
        ledgr_sql(con, "SELECT run_id FROM {run}runs WHERE run_id = ?"),
        params = list(run_id)
      )
      if (nrow(inserted_run) != 1L || !identical(as.character(inserted_run$run_id[[1]]), run_id)) {
        rlang::abort(
          sprintf("Run registration verification failed for run_id=%s.", run_id),
          class = "ledgr_run_registration_failed"
        )
      }
    })
  }
  admitted <- TRUE
  list(
    con = con, release = bound$release,
    run_id = run_id,
    is_resume = is_resume,
    is_done = is_resume && identical(run_row$status[[1]], "DONE"),
    status = if (is_resume) as.character(run_row$status[[1]]) else "CREATED",
    config_hash = cfg_hash,
    engine_version = engine_version,
    metric_context = metric_context,
    metric_context_storage = metric_context_storage
  )
}
