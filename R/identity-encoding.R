# Schema 133 binds the parameter relation, its writer and both draw rules.
ledgr_parameter_value_rule_version <- 1L
ledgr_identity_encoding_rule_version <- 1L
ledgr_candidate_seed_rule_version <- 1L
.ledgr_identity_check <- new.env(parent = emptyenv())

ledgr_parameter_envelope <- function(value, role) {
  list("ledgr.parameter", ledgr_parameter_value_rule_version, role, value)
}

ledgr_candidate_envelope <- function(master_seed, strategy, feature, fold = NULL, window = NULL) {
  scope <- if (is.null(fold)) "sweep" else "walk_forward"
  list("ledgr.candidate_seed", ledgr_candidate_seed_rule_version, scope,
       master_seed, fold, window, strategy, feature)
}

# XDR v2, body only. The same call produces the engine probes and user hashes.
ledgr_identity_body_hash <- function(envelope) {
  digest::digest(envelope, algo = "sha256", serialize = TRUE,
                 serializeVersion = 2L, skip = "auto", raw = TRUE)
}

ledgr_identity_check_writer <- function() {
  supported <- tryCatch({
    required <- c("algo", "serialize", "serializeVersion", "skip", "raw")
    mixed <- list(
      a = list(TRUE, NA_integer_, -0, NA_real_, NULL, character(), intToUtf8(233L)),
      b = structure(c(NA_integer_, 2L), levels = c("u", NA_character_), class = "factor"),
      c = structure(-1L, class = "Date"),
      d = structure(1, class = c("POSIXct", "POSIXt"), tzone = "UTC")
    )
    pins <- list(
      ledgr_parameter_envelope(ledgr_parameter_value(mixed, "indicator"), "indicator"),
      ledgr_candidate_envelope(42L, as.raw(0:31), as.raw(32:63)),
      ledgr_candidate_envelope(42L, as.raw(0:31), as.raw(32:63), 3L, "train")
    )
    expected <- c(
      "8c50f8833f585f245a00b6dd7e1e20285e2284a8c6507eeb9e75e87b9a7f11fb",
      "889514273f8072cb51ebdcb01c5c7b88f26fa143e8d9667ade4ef77fae3f7f8e",
      "9ae68d9cf72cb5f04034c934a198bbeff42404c0715a7fcbe55e0ac7a90e2196"
    )
    all(required %in% names(formals(digest::digest))) &&
      identical(vapply(pins, function(x) {
        paste(as.character(ledgr_identity_body_hash(x)), collapse = "")
      }, character(1)), expected)
  }, error = function(e) FALSE)
  if (!supported) {
    rlang::abort("This R and digest installation cannot reproduce ledgr's identity bytes. Use a qualified installation.",
                 class = "ledgr_identity_encoding_unsupported")
  }
  invisible(TRUE)
}

ledgr_identity_hash <- function(envelope) {
  pid <- Sys.getpid()
  if (!identical(.ledgr_identity_check$pid, pid)) {
    ledgr_identity_check_writer()
    .ledgr_identity_check$pid <- pid
  }
  ledgr_identity_body_hash(envelope)
}

# Internal handoff. The value is already constructed and any owned scalar
# bindings have been resolved. Keep the 32 bytes raw until a text interface.
ledgr_parameter_fingerprint <- function(value, role) {
  ledgr_identity_hash(ledgr_parameter_envelope(value, role))
}

ledgr_seed_from_hash <- function(hash) {
  leading <- sum(as.integer(hash[1:4]) * c(16777216, 65536, 256, 1))
  as.integer(leading %% 2147483647 + 1)
}

# Called in the parent with the normalized integer master seed and the
# admitted pair. Ordinary sweeps retain both NULL slots. Pulse rule unchanged.
ledgr_candidate_seed <- function(master_seed, strategy, feature, fold = NULL, window = NULL) {
  if (is.null(master_seed)) return(NA_integer_)
  envelope <- ledgr_candidate_envelope(master_seed, strategy, feature, fold, window)
  ledgr_seed_from_hash(ledgr_identity_hash(envelope))
}
