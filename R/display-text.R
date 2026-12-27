# Display-only text helpers for bounded prints (Cut 58 WS117). They format
# values already in memory; they never read a store or change a value.

ledgr_display_width <- function() {
  width <- getOption("width", 80L)
  if (!is.numeric(width) || length(width) != 1L || is.na(width) || width < 20L) 80L else as.integer(width)
}

ledgr_text_width <- function(x) {
  nchar(x, type = "width", allowNA = TRUE, keepNA = FALSE)
}

# Shorten each string to `width` display columns, ending a shortened one
# with "...". Vectorised over `x`.
ledgr_clip_text <- function(x, width) {
  x <- as.character(x)
  width <- max(4L, as.integer(width))
  long <- !is.na(x) & ledgr_text_width(x) > width
  if (any(long)) {
    x[long] <- paste0(strtrim(x[long], width - 3L), "...")
  }
  x
}

# Keep the start and end of a long identifier.
ledgr_clip_middle <- function(x, width) {
  x <- as.character(x)
  width <- max(7L, as.integer(width))
  long <- !is.na(x) & nchar(x) > width
  if (any(long)) {
    head <- (width - 3L) %/% 2L
    tail <- width - 3L - head
    n <- nchar(x[long])
    x[long] <- paste0(substr(x[long], 1L, head), "...", substring(x[long], n - tail + 1L))
  }
  x
}

ledgr_pad_text <- function(x, width) {
  x <- as.character(x)
  paste0(x, strrep(" ", pmax(0L, width - ledgr_text_width(x))))
}

ledgr_pad_left <- function(x, width) {
  x <- as.character(x)
  paste0(strrep(" ", pmax(0L, width - ledgr_text_width(x))), x)
}

# The one compact settings renderer, for prints that cannot show one column
# per parameter (walk-forward grid, promotion context, sweep candidate).
# Display only. Fields follow record order until the next would pass `width`,
# then ", ...". Strings are quoted once, dates print as dates, instants in
# UTC, missing values as NA, NULL as NULL and any other value that is not a
# plain scalar as <class[length]>.
.ledgr_settings_width <- 30L

ledgr_settings_value_text <- function(values) {
  vapply(values, function(value) {
    if (is.null(value)) return("NULL")
    if (length(value) == 1L && inherits(value, c("Date", "POSIXct"))) {
      if (is.na(value)) return("NA")
      return(if (inherits(value, "Date")) format(value) else format(value, "%Y-%m-%d %H:%M:%S UTC", tz = "UTC"))
    }
    if (!is.atomic(value) || length(value) != 1L || is.object(value)) {
      return(sprintf("<%s[%d]>", class(value)[[1L]], length(value)))
    }
    if (is.na(value)) return("NA")
    if (is.character(value)) return(encodeString(value, quote = "\""))
    as.character(value)
  }, character(1), USE.NAMES = FALSE)
}

ledgr_settings_text <- function(record, width = .ledgr_settings_width) {
  if (!is.list(record) || is.data.frame(record)) return("<invalid>")
  if (!length(record)) return("{}")
  keys <- names(record) %||% rep("", length(record))
  fields <- paste0(encodeString(keys), "=", ledgr_settings_value_text(record))
  out <- "{"
  for (i in seq_along(fields)) {
    candidate <- paste0(out, if (i > 1L) ", ", fields[[i]])
    closing <- if (i < length(fields)) ", ...}" else "}"
    if (ledgr_text_width(paste0(candidate, closing)) > width) {
      if (i == 1L) return(paste0(ledgr_clip_text(candidate, width - 1L), "}"))
      return(paste0(out, ", ...}"))
    }
    out <- candidate
  }
  paste0(out, "}")
}

# Print-time projection of strategy and feature records into one column per
# parameter (contract sweep printing). Display only; the returned rows keep
# their record columns. A name used by both roles, or equal to a result
# column in `reserved`, is prefixed by its role. A parameter absent from a
# candidate is missing. A column holding any value that is not a plain
# scalar of one type falls back to the compact renderer's text.
ledgr_param_columns <- function(params, feature_params = NULL, reserved = character()) {
  n <- length(params)
  roles <- list(strategy = params, feature = feature_params %||% rep(list(list()), n))
  if (!all(vapply(roles, function(records) all(vapply(records, is.list, logical(1))), logical(1)))) {
    return(list())
  }
  names_of <- lapply(roles, function(records) {
    lapply(records, function(record) names(record) %||% rep("", length(record)))
  })
  keys <- lapply(names_of, function(nm) unique(unlist(nm, use.names = FALSE)))
  overlap <- intersect(keys$strategy, keys$feature)
  columns <- list()
  labels <- character()
  for (role in names(roles)) {
    if (!length(keys[[role]])) next
    flat_names <- unlist(names_of[[role]], use.names = FALSE)
    owner <- rep.int(seq_len(n), lengths(roles[[role]]))
    flat_values <- do.call(c, unname(roles[[role]]))
    for (key in keys[[role]]) {
      at <- which(flat_names == key)
      columns[[length(columns) + 1L]] <- ledgr_param_column(flat_values[at], owner[at], n)
      labels <- c(labels, if (key %in% overlap || key %in% reserved) paste0(role, "_", key) else key)
    }
  }
  names(columns) <- utils::tail(make.unique(c(reserved, labels), sep = "_"), length(labels))
  columns
}

ledgr_param_column <- function(cells, rows, n) {
  plain <- vapply(cells, function(value) is.atomic(value) && length(value) == 1L && !is.object(value), logical(1))
  types <- unique(vapply(cells, typeof, character(1)))
  if (length(cells) && all(plain) &&
      (all(types %in% c("integer", "double")) || identical(types, "character") || identical(types, "logical"))) {
    values <- unlist(cells, use.names = FALSE)
    out <- rep(values[NA_integer_], n)
  } else {
    values <- ledgr_settings_value_text(cells)
    out <- rep(NA_character_, n)
  }
  out[rows] <- values
  out
}

# Wrap each line at spaces to the display width; continuation lines take
# `indent`. A single word longer than the width keeps its own line. Unlike
# strwrap() it keeps the original spacing between words.
ledgr_wrap_text <- function(lines, prefix = "", indent = prefix, width = ledgr_display_width()) {
  unlist(lapply(lines, function(line) {
    words <- strsplit(line, " ", fixed = TRUE)[[1L]]
    out <- character()
    current <- prefix
    filled <- FALSE
    for (word in words) {
      candidate <- if (filled) paste(current, word) else paste0(current, word)
      if (filled && ledgr_text_width(candidate) > width) {
        out <- c(out, current)
        current <- paste0(indent, word)
      } else {
        current <- candidate
      }
      filled <- TRUE
    }
    c(out, current)
  }), use.names = FALSE)
}
