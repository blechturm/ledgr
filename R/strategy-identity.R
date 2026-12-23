# Effective strategy identity (S3, S6). Only the parent stores readable
# evidence. The nine fixed components travel with a selectable candidate.
ledgr_strategy_identity_rule_version <- 1L
ledgr_strategy_binding_rule_version <- 1L
ledgr_signal_mapping_rule_version <- 1L

ledgr_strategy_mismatch <- function() {
  rlang::abort("Missing, stale or inconsistent strategy evidence. Rebuild the experiment from trusted code.",
               class = "ledgr_strategy_hash_mismatch")
}

ledgr_strategy_prepare <- function(strategy, helpers = list()) {
  fn <- ledgr_strategy_schedule_inner(strategy)
  ledgr_strategy_signature(fn)
  if (!is.list(helpers) || is.object(helpers) || is.null(helpers)) {
    rlang::abort("Supply helpers as a named list of plain R functions.", class = "ledgr_invalid_args")
  }
  signal <- !is.null(attr(fn, "ledgr_signal_strategy_wrapper", exact = TRUE))
  if (length(helpers)) {
    if (signal) rlang::abort("Signal wrappers do not accept helpers.", class = "ledgr_invalid_args")
    return(ledgr_strategy_compose(fn, helpers))
  }
  if (signal) {
    ledgr_strategy_prepare_signal(fn)
  } else {
    prior <- attr(environment(fn), "ledgr_composition", exact = TRUE)
    if (is.null(prior)) return(ledgr_strategy_prepare_definition(fn))
    if (!is.list(prior) || !is.character(prior$names) || !length(prior$names) ||
        !ledgr_strategy_scalar(prior$digest)) ledgr_strategy_mismatch()
    if (!identical(ledgr_composed_names(ledgr_strategy_definition(fn)), prior$names)) ledgr_strategy_mismatch()
    prepared <- ledgr_strategy_prepare_definition(fn, composed = prior$names)
    prepared$composed <- prior$names
    prepared$expected <- prior$digest
    prepared
  }
}

# The component names and the two map key sets are in radix order.
# Write this fixed shape directly with the canonical writer.
ledgr_strategy_component <- function(value) {
  digest::digest(ledgr_json_write_canonical_v2(list(
    value = value, version = ledgr_strategy_identity_rule_version
  )), algo = "sha256", serialize = FALSE)
}

ledgr_strategy_digest <- function(components) {
  digest::digest(ledgr_json_write_canonical_v2(list(
    components = components, version = ledgr_strategy_identity_rule_version
  )), algo = "sha256", serialize = FALSE)
}

ledgr_strategy_identity <- function(record) {
  components <- lapply(record, ledgr_strategy_component)
  list(components = components, digest = ledgr_strategy_digest(components),
       version = ledgr_strategy_identity_rule_version)
}

ledgr_strategy_admit <- function(strategy, helpers = list()) {
  prepared <- ledgr_strategy_prepare(strategy, helpers)
  if (!prepared$preflight$allowed) ledgr_abort_strategy_preflight(prepared$preflight)
  # DuckDB returns non-ASCII text marked UTF-8. Match that representation
  # before hashing, even when deparse returned unmarked native UTF-8.
  prepared$source <- enc2utf8(prepared$source)
  qty <- prepared$quantities
  record <- list(
    binding_rule = ledgr_strategy_binding_rule_version,
    flat_qty = qty$flat_qty,
    kind = if (length(prepared$composed)) "composed_helpers" else if (is.null(qty)) "function" else "signal",
    long_qty = qty$long_qty,
    mapping_rule = if (!is.null(qty)) ledgr_signal_mapping_rule_version,
    providers = prepared$providers,
    requirements = prepared$requirements,
    short_qty = qty$short_qty,
    text_hash = digest::digest(prepared$source, algo = "sha256")
  )
  identity <- ledgr_strategy_identity(record)
  if (length(prepared$composed)) {
    if (!is.null(prepared$expected) && !identical(prepared$expected, identity$digest)) ledgr_strategy_mismatch()
    attr(environment(prepared$fn), "ledgr_composition") <- list(names = prepared$composed, digest = identity$digest)
  }
  if (length(helpers)) {
    # List diagnostics belong only to author preflight, never worker transport.
    prepared$preflight[c("reachable", "unused", "problems", "helper_call")] <- NULL
  }
  method <- switch(record$kind, signal = "signal_strategy", composed_helpers = "composed_helpers", "deparse_function")
  json <- ledgr_json_write_canonical_v2(list(capture_method = method,
    identity = identity, record = record, tier = prepared$preflight$tier))
  # Private rebuilding loses the bytecode of small sourced rules. Compile
  # only the executable, once, after recording its readable definition.
  if (record$kind == "signal") {
    settings <- ledgr_signal_settings(prepared$fn)
    prepared$fn <- ledgr_signal_strategy(compiler::cmpfun(settings$fn), settings$long_qty,
                                        settings$flat_qty, settings$short_qty)
  } else {
    prepared$fn <- compiler::cmpfun(prepared$fn)
  }
  seal <- list2env(list(fn = prepared$fn, source = prepared$source, preflight = prepared$preflight,
                       record = record, identity = identity, method = method, json = json), parent = emptyenv())
  lockEnvironment(seal, bindings = TRUE)
  seal
}

# One check on entry, including each worker, never per pulse or grid row.
ledgr_strategy_check <- function(exp) {
  seal <- exp$strategy_admission
  fn <- ledgr_strategy_schedule_inner(exp$strategy)
  if (!is.environment(seal) || !environmentIsLocked(seal) || !identical(fn, seal$fn) ||
      !identical(seal$identity$version, ledgr_strategy_identity_rule_version) ||
      !identical(seal$record$binding_rule, ledgr_strategy_binding_rule_version)) ledgr_strategy_mismatch()
  record <- seal$record
  if (identical(record$kind, "signal")) {
    settings <- ledgr_signal_settings(fn)
    if (!identical(record$mapping_rule, ledgr_signal_mapping_rule_version) ||
        !identical(settings[-1L], record[names(settings)[-1L]], num.eq = FALSE)) ledgr_strategy_mismatch()
    fn <- settings$fn
  }
  ledgr_strategy_requirements(names(record$requirements), record$requirements)
  ledgr_strategy_verify_providers(record$providers, environment(fn))
  seal
}

ledgr_strategy_component_names <- c(
  "binding_rule", "flat_qty", "kind", "long_qty", "mapping_rule",
  "providers", "requirements", "short_qty", "text_hash"
)

ledgr_strategy_scalar <- function(x) is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)

ledgr_strategy_map <- function(x) {
  is.list(x) && (!length(x) || (!is.null(names(x)) && all(nzchar(names(x))) &&
    !anyDuplicated(names(x)) && identical(sort(names(x), method = "radix"), names(x)) &&
    all(vapply(x, ledgr_strategy_scalar, logical(1)))))
}

ledgr_strategy_validate_identity <- function(identity, key) {
  if (!is.list(identity) || !identical(names(identity), c("components", "digest", "version")) ||
      !identical(identity$version, ledgr_strategy_identity_rule_version) ||
      !identical(identity$digest, key)) ledgr_strategy_mismatch()
  parts <- identity$components
  if (!is.list(parts) || !identical(names(parts), ledgr_strategy_component_names) ||
      !all(vapply(parts, ledgr_strategy_scalar, logical(1))) ||
      !all(grepl("^[0-9a-f]{64}$", unlist(parts))) ||
      !identical(key, ledgr_strategy_digest(parts)) ||
      !identical(parts$binding_rule, ledgr_strategy_component(ledgr_strategy_binding_rule_version))) {
    ledgr_strategy_mismatch()
  }
  empty <- ledgr_strategy_component(NULL)
  signal <- identical(parts$kind, ledgr_strategy_component("signal"))
  expected <- if (signal) ledgr_strategy_component(ledgr_signal_mapping_rule_version) else empty
  if ((!signal && !identical(parts$kind, ledgr_strategy_component("function")) &&
       !identical(parts$kind, ledgr_strategy_component("composed_helpers"))) ||
      !identical(parts$mapping_rule, expected) ||
      any((unlist(parts[c("flat_qty", "long_qty", "short_qty")]) == empty) == signal)) {
    ledgr_strategy_mismatch()
  }
  invisible(identity)
}

# Inspection verifies data only. Do not parse R, look up providers or load
# the recorded packages until the caller explicitly requests recovery.
ledgr_strategy_evidence <- function(source, json, key) {
  if (!ledgr_strategy_scalar(source) || !ledgr_strategy_scalar(json)) ledgr_strategy_mismatch()
  data <- tryCatch(ledgr_json_read_config(json), error = function(e) ledgr_strategy_mismatch())
  if (!is.list(data) || !identical(names(data), c("capture_method", "identity", "record", "tier")) ||
      !is.list(data$identity) ||
      !ledgr_strategy_scalar(data$tier) || !data$tier %in% c("tier_1", "tier_2")) ledgr_strategy_mismatch()
  record <- data$record
  if (!is.list(record) || !identical(names(record), ledgr_strategy_component_names) ||
      !identical(record$text_hash, digest::digest(source, algo = "sha256")) ||
      !identical(record$binding_rule, ledgr_strategy_binding_rule_version) ||
      !ledgr_strategy_map(record$providers) || !ledgr_strategy_map(record$requirements)) {
    ledgr_strategy_mismatch()
  }
  qty <- record[c("flat_qty", "long_qty", "short_qty")]
  if (identical(record$kind, "signal")) {
    if (!identical(data$capture_method, "signal_strategy") ||
        !identical(record$mapping_rule, ledgr_signal_mapping_rule_version) ||
        !all(vapply(qty, function(x) is.numeric(x) && length(x) == 1L && is.finite(x), logical(1)))) {
      ledgr_strategy_mismatch()
    }
    record[names(qty)] <- lapply(qty, as.double)
  } else if (!((identical(data$capture_method, "deparse_function") && identical(record$kind, "function")) ||
               (identical(data$capture_method, "composed_helpers") && identical(record$kind, "composed_helpers"))) ||
             !is.null(record$mapping_rule) ||
             !all(vapply(qty, is.null, logical(1)))) ledgr_strategy_mismatch()
  if (!identical(data$identity$digest, key) ||
      !identical(data$identity, ledgr_strategy_identity(record))) ledgr_strategy_mismatch()
  list(identity = data$identity, record = record, source = source, tier = data$tier,
       capture_method = data$capture_method)
}

ledgr_strategy_recover <- function(evidence) {
  record <- evidence$record
  ledgr_strategy_requirements(names(record$requirements), record$requirements)
  bindings <- ledgr_strategy_verify_providers(record$providers)
  attr(bindings, "ledgr_providers") <- record$providers
  expr <- ledgr_strategy_parse_definition(evidence$source, "stored strategy")
  fn <- ledgr_strategy_build(expr, bindings)
  if (record$kind == "signal") {
    fn <- ledgr_signal_strategy(fn, record$long_qty, record$flat_qty, record$short_qty)
  }
  # The expression has already been parsed and the evidence checked.
  # Recheck dependencies against its executable scope without a second
  # round trip through source text or building another wrapper.
  inner <- if (record$kind == "signal") ledgr_signal_settings(fn)$fn else fn
  if (record$kind != "signal") ledgr_strategy_signature(fn)
  composed <- NULL
  if (record$kind == "composed_helpers") {
    composed <- ledgr_composed_names(expr)
    attr(environment(fn), "ledgr_composition") <- list(names = composed, digest = evidence$identity$digest)
  }
  prepared <- ledgr_strategy_prepare_definition(inner, recorded = record$providers, parsed = expr,
                                                 composed = composed)
  if (!prepared$preflight$allowed || !identical(prepared$preflight$tier, evidence$tier) ||
      !identical(prepared$requirements, record$requirements) ||
      !identical(prepared$providers, record$providers) ||
      !identical(ledgr_deparse_one(inner), evidence$source)) ledgr_strategy_mismatch()
  fn
}

ledgr_strategy_check_row <- function(provenance, identity) {
  if (!identical(provenance$provenance_version, ledgr_sweep_provenance_version) ||
      !identical(provenance$strategy_hash, identity$digest) ||
      !identical(provenance$strategy_identity, identity)) ledgr_strategy_mismatch()
}

ledgr_candidate_strategy_check <- function(candidate) {
  p <- candidate$provenance
  if (!is.list(p)) ledgr_strategy_mismatch()
  meta <- candidate$sweep_meta
  walk <- identical(p$evaluation_scope, "walk_forward")
  expected <- if (walk) paste0("ledgr_walk_forward_candidate_", ledgr_walk_forward_candidate_schema_version) else
    ledgr_sweep_provenance_version
  if (!identical(p$provenance_version, expected)) {
    rlang::abort("Candidate provenance version is not current.", class = "ledgr_sweep_schema_incompatible")
  }
  ledgr_strategy_validate_identity(p$strategy_identity, p$strategy_hash)
  if (!is.list(candidate$row$provenance) || length(candidate$row$provenance) != 1L) ledgr_strategy_mismatch()
  row <- candidate$row$provenance[[1L]]
  if (!is.list(row) || !identical(p$strategy_identity, row$strategy_identity) ||
      !identical(p$strategy_hash, row$strategy_hash) ||
      !identical(p$provenance_version, row$provenance_version)) ledgr_strategy_mismatch()
  if (!is.null(meta) && (!identical(meta$strategy_identity, p$strategy_identity) ||
      !identical(meta$strategy_hash, p$strategy_hash) ||
      (!walk && !identical(meta$execution_assumptions$promotion_identities$strategy_hash, p$strategy_hash)))) {
    ledgr_strategy_mismatch()
  }
  invisible(TRUE)
}
