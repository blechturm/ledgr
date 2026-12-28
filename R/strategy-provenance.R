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

ledgr_dependency_versions <- function(definitions) {
  installed_version <- function(package) {
    if (!length(find.package(package, quiet = TRUE))) return(NA_character_)
    as.character(utils::packageVersion(package))
  }
  package_versions <- function(packages) {
    stats::setNames(lapply(packages, installed_version), packages)
  }

  providers <- list()
  attested <- vapply(definitions, ledgr_ttr_attests_provider, logical(1))
  if (any(attested)) {
    package <- ledgr_feature_adapters()$TTR$package
    version <- installed_version(package)
    imports <- character()
    if (!is.na(version)) {
      field <- utils::packageDescription(package, fields = "Imports")
      if (!is.na(field)) {
        entries <- strsplit(field, ",", fixed = TRUE)[[1L]]
        imports <- trimws(sub("\\(.*", "", entries))
      }
    }
    providers[[package]] <- list(
      version = version,
      imports = package_versions(imports),
      definition_ids = vapply(unname(definitions[attested]), `[[`, "", "id")
    )
  }

  list(R = as.character(getRversion()), ledgr = installed_version("ledgr"),
       engine = package_versions(c("collapse", "duckdb", "DBI", "digest", "tibble")),
       providers = providers)
}

ledgr_write_strategy_provenance <- function(con, run_id, cfg, context, created_at_utc) {
  p <- cfg$strategy$provenance
  admission <- if (identical(p$strategy_type, "functional")) {
    ledgr_get_strategy_admission(cfg$strategy$params$strategy_key)
  }
  definitions <- attr(cfg, "ledgr_feature_indicators", exact = TRUE)
  versions <- ledgr_dependency_versions(definitions)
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
