ledgr_strategy_signature <- function(fn) {
  if (!is.function(fn)) {
    rlang::abort("`strategy` must be a function.", class = "ledgr_invalid_strategy_signature")
  }

  args <- names(formals(fn))
  if (is.null(args)) args <- character()

  if (identical(args, c("ctx", "params"))) {
    return("ctx_params")
  }

  rlang::abort(
    paste0(
      "Functional strategies must have signature function(ctx, params). ",
      "Use `params` as the second argument; `ctx$params` is not part of the strategy context. ",
      "Unsupported signature: function(",
      paste(args, collapse = ", "),
      ")."
    ),
    class = "ledgr_invalid_strategy_signature"
  )
}

ledgr_call_strategy_fn <- function(fn, ctx, params = list(), signature = NULL) {
  if (is.null(signature)) {
    signature <- ledgr_strategy_signature(fn)
  }
  if (identical(signature, "ctx_params")) {
    return(fn(ctx, params))
  }
  rlang::abort("Unknown functional strategy signature.", class = "ledgr_invalid_strategy_signature")
}

ledgr_strategy_params_info <- function(strategy_params = list()) {
  if (is.null(strategy_params)) strategy_params <- list()
  if (!is.list(strategy_params) || is.data.frame(strategy_params)) {
    rlang::abort("`strategy_params` must be a JSON-safe list.", class = "ledgr_invalid_strategy_params")
  }

  json <- tryCatch(
    canonical_json(strategy_params),
    error = function(e) {
      rlang::abort(
        "`strategy_params` must be canonical-JSON serializable. Use scalars, vectors, and lists; avoid functions, environments, connections, and non-finite numbers.",
        class = "ledgr_invalid_strategy_params",
        parent = e
      )
    }
  )

  list(
    value = strategy_params,
    json = unname(json),
    hash = digest::digest(unname(json), algo = "sha256")
  )
}

ledgr_dependency_versions_json <- function() {
  # The core dependencies, then each feature adapter's backend package.
  packages <- unique(c("ledgr", "collapse", "duckdb", "DBI", "digest", "yyjsonr", "tibble",
                       unname(vapply(ledgr_feature_adapters(), function(adapter) adapter$package, character(1)))))
  versions <- list(R = as.character(getRversion()))

  for (pkg in packages) {
    versions[[pkg]] <- if (requireNamespace(pkg, quietly = TRUE)) {
      as.character(utils::packageVersion(pkg))
    } else {
      NA_character_
    }
  }

  unname(canonical_json(versions))
}

ledgr_write_strategy_provenance <- function(con, run_id, cfg, created_at_utc = NULL) {
  provenance <- cfg$strategy$provenance
  admission <- if (identical(provenance$strategy_type, "functional")) {
    ledgr_get_strategy_admission(cfg$strategy$params$strategy_key)
  }
  params_json <- cfg$strategy_params_json
  params_hash <- cfg$strategy_params_hash
  schedule_json <- ledgr_strategy_schedule_json(cfg$strategy_schedule)
  schedule_hash <- ledgr_strategy_schedule_hash(cfg$strategy_schedule)
  if (!is.list(provenance)) {
    rlang::abort(
      "Config field strategy.provenance is required.",
      class = "ledgr_invalid_config"
    )
  }

  DBI::dbExecute(
    con,
    ledgr_sql(con, "
    INSERT INTO {run}run_provenance (
      run_id,
      strategy_type,
      strategy_source,
      strategy_source_hash,
      strategy_identity_json,
      strategy_source_capture_method,
      strategy_params_json,
      strategy_params_hash,
      schedule_json,
      schedule_hash,
      reproducibility_level,
      ledgr_version,
      R_version,
      dependency_versions_json,
      created_at_utc
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    "),
    params = list(
      run_id,
      provenance$strategy_type,
      admission$source %||% NA_character_,
      provenance$strategy_source_hash,
      admission$json %||% NA_character_,
      provenance$strategy_source_capture_method,
      params_json,
      params_hash,
      schedule_json %||% NA_character_,
      schedule_hash %||% NA_character_,
      provenance$reproducibility_level,
      as.character(utils::packageVersion("ledgr")),
      as.character(getRversion()),
      ledgr_dependency_versions_json(),
      created_at_utc %||% as.POSIXct(Sys.time(), tz = "UTC")
    )
  )

  invisible(TRUE)
}
