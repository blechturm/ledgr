# Native representation, section 3.1. Shared with the bounded reader.
.ledgr_parameter_depth <- 16L
.ledgr_parameter_nodes <- 65536L
.ledgr_parameter_elements <- 16777216L

ledgr_parameter_abort <- function(role, path, correction) {
  parent <- switch(role,
    strategy = "ledgr_invalid_strategy_params",
    feature = "ledgr_invalid_feature_params",
    capture = "ledgr_config_non_deterministic"
  )
  capture <- identical(role, "capture")
  if (capture) {
    correction <- paste(correction, "Pass small static settings through params.",
                        "Supply dated data through a causal input.")
  }
  rlang::abort(
    paste0(path, ": ", correction),
    class = c(if (capture) "ledgr_invalid_parameter_capture" else "ledgr_invalid_parameter_value",
              parent, "ledgr_invalid_args"),
    role = role, path = path, call = NULL
  )
}

ledgr_parameter_step <- function(keys, ambiguous, i) {
  if (is.null(keys) || ambiguous[[i]] || !nzchar(keys[[i]])) {
    return(paste0("[[", i, "]]"))
  }
  paste0("[[", encodeString(keys[[i]], quote = '"'), "]]")
}

# Validate before conversion. In particular enc2utf8() may silently substitute
# bytes in an unmarked string under a non-UTF-8 locale.
ledgr_parameter_text <- function(x, role, path) {
  if (typeof(x) != "character" || !is.null(attributes(x)) || isS4(x)) {
    ledgr_parameter_abort(role, path, "Use a plain character vector.")
  }
  enc <- Encoding(x)
  latin <- enc == "latin1"
  if (any(enc == "bytes") || !all(validUTF8(x[!latin])) ||
      (!l10n_info()[["UTF-8"]] &&
       any(grepl("[^\x01-\x7f]", x[enc == "unknown"], useBytes = TRUE)))) {
    ledgr_parameter_abort(role, path, "Supply valid, explicitly encoded UTF-8 or Latin-1 text.")
  }
  if (any(latin)) {
    # R reads marked Latin-1 as Windows-1252. Five undefined bytes map to
    # controls on Windows and substitutions on Linux. Reject before either
    # translation can turn them into a different valid setting.
    if (any(grepl("[\\x81\\x8d\\x8f\\x90\\x9d]", x[latin], perl = TRUE, useBytes = TRUE))) {
      ledgr_parameter_abort(role, path, "Convert ambiguous Latin-1 text to explicit UTF-8.")
    }
    # A closure still sees the original bytes. A conversion of non-ASCII
    # Latin-1 changes those bytes even when R's identical() reports equality.
    if (role == "capture" && any(grepl("[^\x01-\x7f]", x[latin], useBytes = TRUE))) {
      ledgr_parameter_abort(role, path, "Convert captured text to UTF-8 before capture.")
    }
  }
  out <- character(length(x))
  out[] <- enc2utf8(x)
  out
}

# One bounded traversal of the supplied value tree. List children can have
# unrelated shapes. Atomic vectors, names and levels are handled in bulk.
ledgr_parameter_value <- function(x = list(), role = "strategy", capture_name = NULL) {
  capture <- identical(role, "capture")
  root <- switch(role, strategy = "params", feature = "feature_params",
                 indicator = "indicator params", capture = paste0("capture ", capture_name),
                 stop("Unknown parameter role."))
  nodes <- elements <- level_count <- 0L
  build <- function(value, depth, path) {
    nodes <<- nodes + 1L
    if (nodes > .ledgr_parameter_nodes) {
      ledgr_parameter_abort(role, path, "Use at most 65,536 nodes per record.")
    }
    record <- depth == 0L && !capture
    kind <- typeof(value)
    if (isS4(value) || (record && kind != "list")) {
      ledgr_parameter_abort(role, path, "Use a plain named list, or list() for no settings.")
    }
    if (is.null(value)) return(NULL)
    meta <- attributes(value)
    cls <- meta[["class"]]
    date <- identical(cls, "Date")
    time <- identical(cls, c("POSIXct", "POSIXt"))
    factor <- identical(cls, "factor")
    allowed <- "names"
    if (date) allowed <- c("class", "names")
    if (time) allowed <- c("class", "tzone", "names")
    if (factor) allowed <- c("levels", "class", "names")
    if (!kind %in% c("list", "integer", "double", "logical", "character") ||
        any(!names(meta) %in% allowed) || (factor && kind != "integer") ||
        ((date || time) && !kind %in% c("integer", "double"))) {
      ledgr_parameter_abort(role, path, paste(
        "Use plain lists or logical, integer, double or text vectors, ordinary factors,",
        "whole-day Date or whole-second UTC POSIXct without extra attributes."
      ))
    }
    if (time && !identical(meta[["tzone"]], "UTC")) {
      ledgr_parameter_abort(role, path, "Set POSIXct tzone explicitly to UTC.")
    }
    # Strip validated metadata before any length, subsetting or arithmetic.
    if (!is.null(meta)) attributes(value) <- NULL
    n <- length(value)
    if (kind == "list") {
      if (depth > .ledgr_parameter_depth || n > .ledgr_parameter_nodes - nodes) {
        ledgr_parameter_abort(role, path, "Use at most 16 nested lists and 65,536 nodes per record.")
      }
    } else {
      if (n > .ledgr_parameter_elements - elements) {
        ledgr_parameter_abort(role, path, "Use at most 16,777,216 atomic elements per record.")
      }
      elements <<- elements + n
    }
    keys <- meta[["names"]]
    if (!is.null(keys)) {
      keys <- ledgr_parameter_text(keys, role, path)
      if (anyNA(keys) || length(keys) != n) {
        ledgr_parameter_abort(role, path, "Use one nonmissing name per element.")
      }
    }
    if (record) {
      if (!n) return(list())
      if (is.null(keys) || any(grepl("^[ \t\r\n]*$", keys, useBytes = TRUE)) || anyDuplicated(keys)) {
        ledgr_parameter_abort(role, path, "Give each argument a unique, nonblank name.")
      }
      index <- order(keys, method = "radix")
      keys <- keys[index]
      value <- value[index]
    }

    if (kind == "list") {
      ambiguous <- duplicated(keys) | duplicated(keys, fromLast = TRUE)
      out <- lapply(seq_len(n), function(i) {
        build(value[[i]], depth + 1L, paste0(path, ledgr_parameter_step(keys, ambiguous, i)))
      })
    } else if (kind == "character") {
      out <- ledgr_parameter_text(value, role, path)
    } else {
      # Rebuild even an unclassed leaf to fix its construction independently
      # of allocation history. Arithmetic can quiet the R NA payload.
      out <- vector(kind, n)
      out[] <- value
      if (kind == "double") {
        if (any(is.nan(out)) || any(is.infinite(out))) {
          ledgr_parameter_abort(role, path, "Use finite numbers or typed NA.")
        }
        if (anyNA(out)) out[is.na(out)] <- NA_real_
        if ((date || time) && any(out != trunc(out), na.rm = TRUE)) {
          ledgr_parameter_abort(role, path, "Use whole Date days or whole UTC POSIXct seconds.")
        }
      }
      if (factor) {
        dictionary <- meta[["levels"]]
        if (typeof(dictionary) != "character" || !is.null(attributes(dictionary)) ||
            isS4(dictionary) || length(dictionary) > .ledgr_parameter_elements - level_count) {
          ledgr_parameter_abort(role, path, "Use at most 16,777,216 plain factor levels per record.")
        }
        level_count <<- level_count + length(dictionary)
        levels <- ledgr_parameter_text(dictionary, role, path)
        if (anyDuplicated(levels) || any(out < 1L | out > length(levels), na.rm = TRUE)) {
          ledgr_parameter_abort(role, path, "Use unique factor levels and valid integer codes or NA.")
        }
        attr(out, "levels") <- levels
        attr(out, "class") <- "factor"
      }
      if (date) attr(out, "class") <- "Date"
      if (time) {
        attr(out, "class") <- c("POSIXct", "POSIXt")
        attr(out, "tzone") <- "UTC"
      }
    }
    if (!is.null(keys)) attr(out, "names") <- keys
    out
  }
  result <- build(x, 0L, root)
  # Text bytes checked above. Compare finite bits including signed zero,
  # missingness (not NA payload), nested names, classes, levels and zone.
  if (capture && !identical(x, result, num.eq = FALSE, single.NA = TRUE, attrib.as.set = TRUE)) {
    ledgr_parameter_abort(role, root, "Capture the constructed value directly.")
  }
  result
}
