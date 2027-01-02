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
      p.identity_binding,
      p.strategy_source_capture_method,
      p.strategy_params_hash,
      p.schedule_type, p.schedule_version, p.schedule_day, p.schedule_text, p.schedule_dates,
      p.schedule_hash,
      p.reproducibility_level,
      p.ledgr_version,
      p.R_version,
      p.versions_binding,
      r.config_binding, r.config_hash, r.config_schedule_hash
    FROM {run}runs r
    LEFT JOIN {run}run_provenance p ON p.run_id = r.run_id
    WHERE %s
    ", format = TRUE),
    where
  )
  row <- DBI::dbGetQuery(con, sql, params = params)
  ledgr_run_attach_evidence(con, row)
}

ledgr_strategy_source_available <- function(source) {
  is.character(source) && length(source) == 1L && !is.na(source) && nzchar(source)
}

ledgr_strategy_extract_warnings <- function(level, source_available) {
  warnings <- character()

  if (!source_available) {
    warnings <- c(warnings, "No stored strategy source is available for this configured strategy.")
  }
  if (!is.na(level) && nzchar(level) && !identical(level, "tier_1")) {
    warnings <- c(
      warnings,
      sprintf(
        "Preflight reported %s. Recovered source may depend on external state or not be executable by itself.",
        level
      )
    )
  }
  warnings
}

#' Inspect or recover a strategy from a run or saved sweep
#'
#' By default both readers verify the source hash and identity as data.
#' Printing shows the stored code with terminal controls escaped. Inspecting
#' never parses or runs that code, reads a script or loads research packages.
#' A matching hash does not make code safe. Review private code, settings and
#' literals before sharing a file or pasting the printed result.
#'
#' Only request `trust = TRUE` for a store and dependencies you trust.
#' Recovery verifies exact direct package versions and providers before
#' parsing a single function definition. Loading packages can run hooks.
#' Recovery never calls the strategy. Preflight checks for common mistakes.
#' R code is not sandboxed.
#'
#' For a `composed_helpers` record the text includes the reachable helpers
#' in a single function. Use the recovered function directly. The original
#' script and the author's list are unnecessary.
#'
#' A sweep needs no committed run. Its strategy and schedule are shared.
#' Get the parameters and execution seed for a specific row with
#' `ledgr_candidate(ledgr_sweep_open(snapshot, sweep_id), 1L)` using the
#' desired row number. [ledgr_promote()] uses your supplied experiment
#' and does not require trusted recovery.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_id Run identifier.
#' @param sweep_id Saved sweep identifier.
#' @param trust Logical scalar. If `FALSE`, return source text and metadata
#'   only. If `TRUE`, verify the stored source hash before parsing/evaluating
#'   the source into a function object. Hash verification proves stored-text
#'   identity, not safety. Stored source hash mismatches abort even when
#'   `trust = FALSE`.
#'
#' @return A `ledgr_extracted_strategy` object. Only run records include
#' `strategy_params`, `strategy_params_hash`, `R_version` and
#' `dependency_versions`. Both readers report direct research requirements
#' in `strategy_record$requirements`. The fields are described below.
#' \describe{
#'   \item{run_id, sweep_id}{The requested identifier, named for its store record.}
#'   \item{strategy_source_text}{Stored strategy source text, or `NA` if no
#'   source is available.}
#'   \item{strategy_source_hash}{Stored source hash, or `NA` if unavailable.}
#'   \item{strategy_identity}{Digest of the effective strategy.}
#'   \item{strategy_components}{Hashes of its individual components.}
#'   \item{strategy_record}{Kind, text hash, bindings, direct package
#'     requirements, rule versions and any signal quantities.}
#'   \item{strategy_params}{Decoded run parameters. Sweep parameters belong to each candidate.}
#'   \item{strategy_params_hash}{Stored run parameter hash.}
#'   \item{strategy_schedule}{Verified canonical schedule declaration, or
#'   `NULL` for an unscheduled run. To rebuild the run, pass this field to
#'   [ledgr_experiment()] as `schedule = strategy_schedule`.}
#'   \item{reproducibility_level}{Stored reproducibility tier.}
#'   \item{strategy_type}{Stored strategy type.}
#'   \item{strategy_source_capture_method}{How source was captured.}
#'   \item{R_version}{R version recorded with the run.}
#'   \item{ledgr_version}{ledgr version recorded with the run or sweep.}
#'   \item{dependency_versions}{Registering session's `R` and `ledgr` versions,
#'     computing imports under `engine`, and attested adapter packages under
#'     `providers`. Each provider supplies its version, direct import versions
#'     in `imports` and its `definition_ids`. Retries retain this record.
#'     See [ledgr_run_preparation()] for the exposed attempt.}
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
  ledgr_strategy_check_trust(trust)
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

  cfg <- ledgr_run_config_read(opened$con, run_id, row)
  ledgr_run_config_check(cfg, row$config_hash)
  source <- row$strategy_source[[1L]]
  hash <- row$strategy_source_hash[[1L]]
  if (ledgr_strategy_source_available(source) && ledgr_strategy_scalar(hash) &&
      !identical(digest::digest(source, algo = "sha256"), hash)) {
    rlang::abort(sprintf("Stored strategy source hash mismatch for run '%s'.", run_id),
                 class = "ledgr_strategy_hash_mismatch")
  }
  evidence <- NULL
  if (identical(cfg$strategy$id, "functional") || identical(row$strategy_type[[1L]], "functional")) {
    if (!ledgr_strategy_scalar(hash)) {
      rlang::abort("The stored strategy has no source hash.", class = "ledgr_strategy_hash_unverified")
    }
    evidence <- ledgr_strategy_run_evidence(row, cfg)
    if (!identical(row$strategy_params_hash[[1L]], cfg$strategy_params_hash)) ledgr_strategy_mismatch()
  }
  schedule <- ledgr_strategy_schedule_from_record(row, cfg)
  out <- list(
    run_id = run_id,
    strategy_params = ledgr_parameter_read(opened$con, "run", run_id, 1L, "strategy",
                                           cfg[["strategy_params_hash"]])[[1L]],
    strategy_params_hash = row$strategy_params_hash[[1L]],
    R_version = row$R_version[[1L]],
    ledgr_version = row$ledgr_version[[1L]],
    dependency_versions = ledgr_run_versions(opened$con, row)
  )
  if (is.null(evidence)) {
    evidence <- list(source = source, record = list(text_hash = hash), tier = row$reproducibility_level[[1L]],
                     capture_method = row$strategy_source_capture_method[[1L]])
  }
  ledgr_strategy_extract(out, evidence, schedule, trust, row$strategy_type[[1L]])
}

#' @rdname ledgr_run_strategy
#' @export
ledgr_sweep_strategy <- function(snapshot, sweep_id, trust = FALSE) {
  ledgr_strategy_check_trust(trust)
  sweep_id <- ledgr_sweep_normalize_id(sweep_id)
  opened <- ledgr_run_store_open(ledgr_run_store_snapshot_path(snapshot))
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  parent <- ledgr_sweep_read_parent(opened$con, snapshot, sweep_id)
  record <- ledgr_sweep_strategy_record(ledgr_sweep_bound_records(opened$con, parent, strategy_only = TRUE))
  out <- list(sweep_id = sweep_id, ledgr_version = parent$engine_version[[1L]])
  ledgr_strategy_extract(out, record$evidence, record$schedule, trust)
}

ledgr_strategy_check_trust <- function(trust) {
  if (!is.logical(trust) || length(trust) != 1L || is.na(trust)) {
    rlang::abort("`trust` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }
}

# Both callers have checked the stored text and identity against their owner.
ledgr_strategy_extract <- function(out, evidence, schedule, trust, type = "functional") {
  source <- evidence$source
  hash <- evidence$record$text_hash
  tier <- evidence$tier
  available <- ledgr_strategy_source_available(source)
  verified <- available && ledgr_strategy_scalar(hash)
  warnings <- ledgr_strategy_extract_warnings(tier, available)
  if (available && !verified) {
    warnings <- c(warnings, "Stored strategy source has no hash; source identity cannot be verified.")
  }
  out <- c(out, list(
    strategy_identity = evidence$identity$digest,
    strategy_components = evidence$identity$components,
    strategy_record = evidence$record,
    strategy_source_text = if (available) source else NA_character_,
    strategy_source_hash = if (verified) hash else NA_character_,
    strategy_schedule = schedule,
    reproducibility_level = tier,
    strategy_type = type,
    strategy_source_capture_method = evidence$capture_method,
    trust = isTRUE(trust),
    hash_verified = verified,
    warnings = warnings
  ))
  if (isTRUE(trust)) {
    if (!available) {
      rlang::abort("No stored strategy source to recover.", class = "ledgr_strategy_source_unavailable")
    }
    if (!verified || is.null(evidence$identity)) {
      rlang::abort("Stored strategy identity could not be verified.", class = "ledgr_strategy_hash_unverified")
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
  evidence <- ledgr_strategy_verify_record(row$strategy_source[[1L]], row$evidence[[1L]],
                                      cfg$strategy$params$strategy_key)
  if (!identical(evidence$capture_method, p$strategy_source_capture_method) ||
      !identical(evidence$record$text_hash, p$strategy_source_hash) ||
      !identical(evidence$tier, p$reproducibility_level)) ledgr_strategy_mismatch()
  evidence
}

# Keep line breaks and literal R escapes readable. Display all other
# control characters as escapes without changing the returned source.
ledgr_strategy_display_source <- function(text) {
  controls <- gregexpr("[\\x01-\\x09\\x0b-\\x1f\\x7f-\\x{9f}]", text, perl = TRUE)
  chars <- regmatches(text, controls)[[1L]]
  if (length(chars)) regmatches(text, controls) <- list(sprintf("\\x%02x", utf8ToInt(paste0(chars, collapse = ""))))
  text
}

#' Print extracted strategy metadata and source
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
    cat(sprintf("%-21s%s\n", paste0(label, ":"), field))
  }
  cat("ledgr Extracted Strategy\n")
  cat("========================\n\n")
  if (is.null(x$sweep_id)) line("Run ID", value("run_id")) else line("Sweep ID", value("sweep_id"))
  record <- x$strategy_record
  line("Kind", encodeString(record$kind %||% value("strategy_type")))
  if (identical(record$kind, "signal")) {
    line("Signal function", "Receives ctx only")
    line("Ineligible holdings", "Keep their current quantity")
    line("Signal quantities", sprintf("long %.17g, flat %.17g, short %.17g",
                                      record$long_qty, record$flat_qty, record$short_qty))
  }
  line("Preflight tier", value("reproducibility_level"))
  line("Source Hash", value("strategy_source_hash"))
  line("Strategy identity", value("strategy_identity"))
  providers <- record$providers
  line("Providers", if (length(providers)) {
    encodeString(paste0(unlist(providers), "::", names(providers), collapse = ", "))
  } else {
    "no additional bindings"
  })
  requirements <- record$requirements
  line("Direct packages", if (length(requirements)) {
    encodeString(paste(names(requirements), unlist(requirements), collapse = ", "))
  } else {
    "none"
  })
  if (is.null(x$sweep_id)) line("Params Hash", value("strategy_params_hash"))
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
  if (ledgr_strategy_source_available(x$strategy_source_text)) {
    cat("\nStored source:\n", ledgr_strategy_display_source(x$strategy_source_text), "\n", sep = "")
  }
  invisible(x)
}
