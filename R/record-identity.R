# Only ledgr-owned mappings enter here. User records have already been
# replaced by fingerprints. Preserve unnamed sequence order, including
# explicit NULLs. Rebuild leaves independently of ALTREP and growable bits.
ledgr_record_projection <- function(x) {
  if (is.null(x)) return(NULL)
  keys <- names(x)
  if (is.list(x)) {
    y <- lapply(seq_along(x), function(i) ledgr_record_projection(x[[i]]))
  } else {
    y <- vector(typeof(x), length(x))
    y[] <- if (is.character(x)) enc2utf8(x) else x
    if (is.double(y) && anyNA(y)) y[is.na(y) & !is.nan(y)] <- NA_real_
    if (inherits(x, "Date")) class(y) <- "Date"
    if (inherits(x, "POSIXct")) y <- structure(y, class = c("POSIXct", "POSIXt"), tzone = "UTC")
  }
  if (length(keys)) {
    keys <- enc2utf8(keys)
    i <- order(keys, method = "radix")
    y <- y[i]
    names(y) <- keys[i]
  }
  y
}

# One data field per domain. For fixed records with optional slots,
# construct those explicitly at the owner before handing over the record.
ledgr_record_hash <- function(domain, value, version = 1L) {
  ledgr_parameter_hex(ledgr_identity_hash(list(domain, version, ledgr_record_projection(value))))
}
