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

ledgr_dependency_versions <- function() {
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

  versions
}

ledgr_write_strategy_provenance <- function(con, run_id, cfg, context, created_at_utc) {
  p <- cfg$strategy$provenance
  admission <- if (identical(p$strategy_type, "functional")) {
    ledgr_get_strategy_admission(cfg$strategy$params$strategy_key)
  }
  versions <- ledgr_dependency_versions()
  bindings <- ledgr_run_record_write(con, run_id, cfg, context, admission$evidence, versions)
  row <- c(list(run_id = run_id, strategy_type = p$strategy_type,
    strategy_source = admission$source %||% NA_character_,
    strategy_source_hash = p$strategy_source_hash,
    identity_binding = bindings$identity %||% NA_character_,
    strategy_source_capture_method = p$strategy_source_capture_method,
    strategy_params_hash = cfg$strategy_params_hash),
    ledgr_run_schedule_columns(cfg$strategy_schedule),
    list(reproducibility_level = p$reproducibility_level, ledgr_version = versions$ledgr,
         R_version = versions$R, versions_binding = bindings$versions,
         created_at_utc = created_at_utc))
  ledgr_store_append(con, "run_provenance", tibble::as_tibble(row))
  bindings
}
