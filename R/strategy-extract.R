ledgr_strategy_extract_parse_json <- function(json, empty = list(), label = "JSON") {
  if (is.null(json) || length(json) != 1L || is.na(json) || !nzchar(json)) {
    return(empty)
  }
  tryCatch(
    ledgr_json_read_config(json),
    error = function(e) {
      rlang::abort(sprintf("Stored %s could not be parsed.", label), class = "ledgr_invalid_run", parent = e)
    }
  )
}

ledgr_strategy_extract_fetch <- function(con, run_id, snapshot_id = NULL) {
  # The owning store open or run registration has checked the store marker.
  where <- "r.run_id = ?"
  params <- list(run_id)
  if (!is.null(snapshot_id)) {
    where <- paste(where, "AND r.snapshot_id = ?")
    params <- c(params, list(snapshot_id))
  }

  sql <- sprintf(
    ledgr_sql(con, "
    SELECT
      r.run_id,
      r.status,
      p.strategy_type,
      p.strategy_source,
      p.strategy_source_hash,
      p.strategy_identity_json,
      p.strategy_source_capture_method,
      p.strategy_params_json,
      p.strategy_params_hash,
      p.schedule_json,
      p.schedule_hash,
      p.reproducibility_level,
      p.ledgr_version,
      p.R_version,
      p.dependency_versions_json,
      r.config_json
    FROM {run}runs r
    LEFT JOIN {run}run_provenance p ON p.run_id = r.run_id
    WHERE %s
    ", format = TRUE),
    where
  )
  DBI::dbGetQuery(con, sql, params = params)
}

ledgr_strategy_source_available <- function(source) {
  is.character(source) && length(source) == 1L && !is.na(source) && nzchar(source)
}

ledgr_strategy_extract_warnings <- function(row, source_available) {
  warnings <- character()
  level <- row$reproducibility_level[[1]]

  if (!isTRUE(source_available)) {
    warnings <- c(warnings, "No stored strategy source is available for this configured strategy.")
  }
  if (!is.na(level) && nzchar(level) && !identical(level, "tier_1")) {
    warnings <- c(
      warnings,
      sprintf(
        "This run is %s; recovered source may depend on external state or not be executable by itself.",
        level
      )
    )
  }
  warnings
}

#' Extract stored strategy source for a run
#'
#' Inspects strategy provenance stored in a ledgr experiment store. By default
#' this function returns source text and metadata only. It does not parse,
#' evaluate, or execute the stored source unless `trust = TRUE`. Stored source
#' hash mismatches abort in all modes because a mismatch means the stored
#' artifact is corrupt.
#'
#' `trust = FALSE` is the safe provenance-inspection path. It can tell you which
#' source text and parameter artifacts produced a completed run without running
#' that source. `trust = TRUE` is a recovery path for experiment stores you
#' already trust and intentionally want ledgr to parse/evaluate: it verifies
#' source identity before parsing/evaluating the stored text, but hash
#' verification proves identity only; it is not a code-safety guarantee.
#'
#' Recovery uses the recorded providers and checks direct package versions.
#' It can load namespaces and run package hooks. Review the text and
#' dependencies before you opt in. No strategy body runs during recovery.
#' A preflight tier describes detected dependencies. R code is not sandboxed.
#'
#' Every current run has a provenance row. Strategy types without capturable
#' source may still return `NA` for `strategy_source_text`.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_id Run identifier.
#' @param trust Logical scalar. If `FALSE`, return source text and metadata
#'   only. If `TRUE`, verify the stored source hash before parsing/evaluating
#'   the source into a function object. Hash verification proves stored-text
#'   identity, not safety. Stored source hash mismatches abort even when
#'   `trust = FALSE`.
#'
#' @return A `ledgr_extracted_strategy` object, a list with fields:
#' \describe{
#'   \item{run_id}{Run identifier.}
#'   \item{strategy_source_text}{Stored strategy source text, or `NA` if no
#'   source is available.}
#'   \item{strategy_source_hash}{Stored source hash, or `NA` if unavailable.}
#'   \item{strategy_identity}{Digest of the effective strategy.}
#'   \item{strategy_components}{Hashes of its individual components.}
#'   \item{strategy_record}{Kind, text hash, bindings, direct package
#'     requirements, rule versions and any signal quantities.}
#'   \item{strategy_params}{Decoded strategy parameter list.}
#'   \item{strategy_params_hash}{Stored strategy parameter hash.}
#'   \item{strategy_schedule}{Verified canonical schedule declaration, or
#'   `NULL` for an unscheduled run. To rebuild the run, pass this field to
#'   [ledgr_experiment()] as `schedule = strategy_schedule`.}
#'   \item{reproducibility_level}{Stored reproducibility tier.}
#'   \item{strategy_type}{Stored strategy type.}
#'   \item{strategy_source_capture_method}{How source was captured.}
#'   \item{R_version}{R version recorded with the run.}
#'   \item{ledgr_version}{ledgr version recorded with the run.}
#'   \item{dependency_versions}{Decoded dependency-version metadata.}
#'   \item{trust}{Whether trusted recovery was requested.}
#'   \item{hash_verified}{Whether stored source matched its stored hash.}
#'   \item{warnings}{Character vector of provenance warnings.}
#'   \item{strategy_function}{Recovered function object. Present only when
#'   `trust = TRUE` succeeds.}
#' }
#' @section Articles:
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' Reproducibility model:
#' `vignette("reproducibility", package = "ledgr")`
#' `system.file("doc", "reproducibility.html", package = "ledgr")`
#'
#' Strategy authoring:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#'
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 10))
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["DEMO_01"] <- params$qty
#'   targets
#' }
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt <- ledgr_run(exp, params = list(qty = 1), run_id = "qty-1")
#' ledgr_run_strategy(snapshot, bt$run_id, trust = FALSE)
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_strategy <- function(snapshot, run_id, trust = FALSE) {
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  if (!is.logical(trust) || length(trust) != 1L || is.na(trust)) {
    rlang::abort("`trust` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }

  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  row <- ledgr_strategy_extract_fetch(opened$con, run_id, snapshot_id = snapshot_id)
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Run not found: %s", run_id), class = "ledgr_run_not_found")
  }
  if (is.na(row$strategy_type[[1L]])) {
    rlang::abort(
      sprintf("Run '%s' has no strategy provenance record.", run_id),
      class = c("ledgr_strategy_provenance_missing", "ledgr_invalid_run")
    )
  }

  source <- row$strategy_source[[1]]
  source_available <- ledgr_strategy_source_available(source)
  stored_hash <- row$strategy_source_hash[[1]]
  hash_available <- is.character(stored_hash) && length(stored_hash) == 1L && !is.na(stored_hash) && nzchar(stored_hash)
  hash_verified <- FALSE
  if (source_available && hash_available) {
    computed_hash <- digest::digest(source, algo = "sha256")
    if (!identical(computed_hash, stored_hash)) {
      rlang::abort(
        sprintf("Stored strategy source hash mismatch for run '%s'.", run_id),
        class = "ledgr_strategy_hash_mismatch"
      )
    }
    hash_verified <- TRUE
  }

  evidence <- NULL
  cfg <- ledgr_json_read_config(row$config_json[[1L]])
  if (identical(cfg$strategy$id, "functional") || identical(row$strategy_type[[1L]], "functional")) {
    if (!hash_available) {
      rlang::abort("The stored strategy has no source hash.", class = "ledgr_strategy_hash_unverified")
    }
    evidence <- ledgr_strategy_run_evidence(row, cfg)
  }
  warnings <- ledgr_strategy_extract_warnings(row, source_available)
  if (source_available && !hash_available) {
    warnings <- c(warnings, "Stored strategy source has no hash; source identity cannot be verified.")
  }

  out <- list(
    run_id = run_id,
    strategy_identity = evidence$identity$digest,
    strategy_components = evidence$identity$components,
    strategy_record = evidence$record,
    strategy_source_text = if (source_available) source else NA_character_,
    strategy_source_hash = if (hash_available) stored_hash else NA_character_,
    strategy_params = ledgr_strategy_extract_parse_json(row$strategy_params_json[[1]], empty = list(), label = "strategy_params_json"),
    strategy_params_hash = row$strategy_params_hash[[1]],
    reproducibility_level = row$reproducibility_level[[1]],
    strategy_type = row$strategy_type[[1]],
    strategy_source_capture_method = row$strategy_source_capture_method[[1]],
    R_version = row$R_version[[1]],
    ledgr_version = row$ledgr_version[[1]],
    dependency_versions = ledgr_strategy_extract_parse_json(row$dependency_versions_json[[1]], empty = list(), label = "dependency_versions_json"),
    trust = isTRUE(trust),
    hash_verified = isTRUE(hash_verified),
    warnings = warnings
  )

  schedule <- ledgr_strategy_schedule_from_record(
    row$schedule_json[[1]],
    row$schedule_hash[[1]],
    cfg
  )
  out$strategy_schedule <- schedule

  if (isTRUE(trust)) {
    if (!source_available) {
      rlang::abort(
        sprintf("Run '%s' has no stored strategy source to recover.", run_id),
        class = "ledgr_strategy_source_unavailable"
      )
    }
    if (!isTRUE(hash_verified)) {
      rlang::abort(
        sprintf("Run '%s' strategy source could not be hash verified.", run_id),
        class = "ledgr_strategy_hash_unverified"
      )
    }
    out$strategy_function <- ledgr_strategy_recover(evidence)
  }

  structure(out, class = c("ledgr_extracted_strategy", "list"))
}

ledgr_strategy_run_evidence <- function(row, cfg) {
  p <- cfg$strategy$provenance
  if (!identical(cfg$strategy$id, "functional") || !identical(row$strategy_type[[1L]], "functional") ||
      !identical(row$strategy_source_hash[[1L]], p$strategy_source_hash) ||
      !is.list(p) || !identical(p$strategy_type, "functional") ||
      !identical(row$strategy_source_capture_method[[1L]], p$strategy_source_capture_method) ||
      !identical(row$reproducibility_level[[1L]], p$reproducibility_level) ||
      !isTRUE(p$reproducibility_level %in% c("tier_1", "tier_2"))) ledgr_strategy_mismatch()
  evidence <- ledgr_strategy_evidence(row$strategy_source[[1L]], row$strategy_identity_json[[1L]],
                                      cfg$strategy$params$strategy_key)
  if (!identical(evidence$capture_method, p$strategy_source_capture_method) ||
      !identical(evidence$record$text_hash, p$strategy_source_hash) ||
      !identical(evidence$tier, p$reproducibility_level)) ledgr_strategy_mismatch()
  evidence
}

#' Print extracted strategy metadata
#'
#' @param x A `ledgr_extracted_strategy` object.
#' @param ... Unused.
#' @return Invisibly returns `x`.
#' @export
print.ledgr_extracted_strategy <- function(x, ...) {
  value <- function(name, default = "NA") {
    val <- x[[name]]
    if (is.null(val) || length(val) == 0L || is.na(val[[1]])) return(default)
    encodeString(as.character(val[[1]]), quote = "")
  }
  line <- function(label, field) {
    cat(sprintf("%-18s%s\n", paste0(label, ":"), field))
  }
  cat("ledgr Extracted Strategy\n")
  cat("========================\n\n")
  line("Run ID", value("run_id"))
  line("Preflight tier", value("reproducibility_level"))
  line("Source Hash", value("strategy_source_hash"))
  line("Strategy identity", value("strategy_identity"))
  requirements <- x$strategy_record$requirements
  if (length(requirements)) {
    line("Direct packages", encodeString(paste(names(requirements), unlist(requirements), collapse = ", ")))
  }
  line("Params Hash", value("strategy_params_hash"))
  line("Hash Verified", value("hash_verified", "FALSE"))
  line("Trust", value("trust", "FALSE"))
  line(
    "Source Available",
    if (is.na(x$strategy_source_text[[1]])) "FALSE" else "TRUE"
  )
  if (!is.null(x$strategy_function)) {
    line("Function", "recovered")
  }
  if (length(x$warnings) > 0L) {
    cat("\nWarnings:\n")
    for (warning in x$warnings) cat("- ", encodeString(warning), "\n", sep = "")
  }
  invisible(x)
}
