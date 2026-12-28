# Display-only text helpers for bounded prints (Cut 58 WS117). They format
# values already in memory; they never read a store or change a value.
# Widths are display columns (wide characters count twice).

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

# The last characters of each string that fit in `width` display columns.
ledgr_text_tail <- function(x, width) {
  vapply(x, function(s) {
    chars <- strsplit(s, "", fixed = TRUE)[[1L]]
    keep <- rev(cumsum(rev(ledgr_text_width(chars))) <= width)
    paste(chars[keep], collapse = "")
  }, character(1), USE.NAMES = FALSE)
}

# Keep the start and end of a long identifier within `width` display
# columns, joined by "...".
ledgr_clip_middle <- function(x, width) {
  x <- as.character(x)
  width <- max(7L, as.integer(width))
  long <- !is.na(x) & ledgr_text_width(x) > width
  if (any(long)) {
    head <- (width - 3L) %/% 2L
    tail <- width - 3L - head
    x[long] <- paste0(strtrim(x[long], head), "...", ledgr_text_tail(x[long], tail))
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

# Metric values for display, in the units the sweep print uses: returns,
# drawdown, volatility, win rate and time in market as percentages (returns
# signed), other metrics with three significant digits. Missing is "-".
.ledgr_percent_metrics <- c("total_return", "annualized_return", "max_drawdown", "volatility",
                            "win_rate", "time_in_market")
.ledgr_signed_metrics <- c("total_return", "annualized_return")

ledgr_format_metric <- function(value, metric) {
  value <- as.numeric(value)
  metric <- if (length(metric) == 1L && !is.na(metric)) metric else ""
  out <- if (metric %in% .ledgr_percent_metrics) {
    ledgr_format_percent(value, signed = metric %in% .ledgr_signed_metrics)
  } else {
    format(value, digits = 3L, trim = TRUE)
  }
  out[is.na(value)] <- "-"
  out
}

# The one compact settings renderer, for prints that cannot show one column
# per parameter (walk-forward grid, promotion context, sweep candidate).
# Display only. Fields follow record order until the next would pass `width`,
# then ", ...". Strings are quoted once and a long string is shortened
# inside its quotes; dates print as dates, instants in UTC, missing values
# as NA, NULL as NULL and any other value that is not a plain scalar as
# <class[length]>.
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
  keys <- encodeString(names(record) %||% rep("", length(record)))
  out <- "{"
  # Each field is formatted only when it is reached.
  for (i in seq_along(record)) {
    value <- ledgr_settings_value_text(record[i])
    field <- paste0(keys[[i]], "=", value)
    candidate <- paste0(out, if (i > 1L) ", ", field)
    closing <- if (i < length(record)) ", ...}" else "}"
    if (ledgr_text_width(paste0(candidate, closing)) > width) {
      if (i > 1L) return(paste0(out, ", ...}"))
      quoted <- is.character(record[[i]]) && length(record[[i]]) == 1L && !is.na(record[[i]]) &&
        !is.object(record[[i]])
      head <- paste0("{", keys[[i]], "=")
      room <- width - ledgr_text_width(head) - 6L
      if (quoted && room >= 1L) {
        inner <- substr(value, 2L, nchar(value) - 1L)
        return(paste0(head, "\"", strtrim(inner, room), "...\"}"))
      }
      return(paste0(ledgr_clip_text(candidate, width - 1L), "}"))
    }
    out <- candidate
  }
  paste0(out, "}")
}

# Print-time projection of strategy and feature records into one column per
# parameter (contract sweep printing). Display only; the returned rows keep
# their record columns. A name used by both roles, equal to a result column
# in `reserved`, or one a tibble cannot hold ("", "...", "..1") is prefixed
# by its role. A parameter absent from a candidate is missing. A column
# holding any value that is not a plain scalar of one type falls back to the
# compact renderer's text. Positions are grouped by key once per role.
ledgr_param_columns <- function(params, feature_params = NULL, reserved = character()) {
  n <- length(params)
  roles <- list(strategy = params, feature = feature_params %||% rep(list(list()), n))
  if (!all(vapply(roles, function(records) all(vapply(records, is.list, logical(1))), logical(1)))) {
    return(list())
  }
  prepared <- lapply(roles, function(records) {
    lens <- lengths(records)
    nm <- unlist(lapply(records, names), use.names = FALSE)
    if (length(nm) != sum(lens)) {
      nm <- unlist(lapply(records, function(record) names(record) %||% rep("", length(record))), use.names = FALSE)
    }
    values <- do.call(c, unname(records))
    keys <- unique(nm)
    list(keys = keys, owner = rep.int(seq_len(n), lens), values = values,
         groups = split(seq_along(nm), factor(nm, levels = keys)),
         lens = lengths(values),
         types = vapply(values, typeof, character(1), USE.NAMES = FALSE),
         objects = vapply(values, is.object, logical(1), USE.NAMES = FALSE))
  })
  overlap <- intersect(prepared$strategy$keys, prepared$feature$keys)
  unholdable <- function(key) !nzchar(key) | grepl("^\\.\\.(\\.|[0-9]+)$", key)
  columns <- list()
  labels <- character()
  for (role in names(prepared)) {
    p <- prepared[[role]]
    for (key in p$keys) {
      at <- p$groups[[key]]
      columns[[length(columns) + 1L]] <- ledgr_param_column(p$values[at], p$owner[at], n,
                                                            p$lens[at], p$types[at], p$objects[at])
      prefix <- key %in% overlap || key %in% reserved || unholdable(key)
      labels <- c(labels, if (prefix) paste0(role, "_", key) else key)
    }
  }
  names(columns) <- utils::tail(make.unique(c(reserved, labels), sep = "_"), length(labels))
  columns
}

ledgr_param_column <- function(cells, rows, n, lens, types, objects) {
  kinds <- unique(types)
  plain <- all(lens == 1L) && !any(objects) &&
    (all(kinds %in% c("integer", "double")) || identical(kinds, "character") || identical(kinds, "logical"))
  if (length(cells) && plain) {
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
