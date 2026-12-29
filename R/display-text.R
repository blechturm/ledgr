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
        # A cut inside an escape would leave a dangling backslash.
        clipped <- sub("\\\\+$", "", strtrim(inner, room))
        return(paste0(head, "\"", clipped, "...\"}"))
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
  count <- sum(lengths(lapply(prepared, `[[`, "keys")))
  columns <- vector("list", count)
  labels <- character(count)
  offset <- 0L
  for (role in names(prepared)) {
    p <- prepared[[role]]
    prefix <- p$keys %in% overlap | p$keys %in% reserved | unholdable(p$keys)
    role_labels <- p$keys
    role_labels[prefix] <- paste0(role, "_", p$keys[prefix], recycle0 = TRUE)
    labels[offset + seq_along(role_labels)] <- role_labels
    # Groups are read by position: a name lookup would rescan the keys.
    for (j in seq_along(p$keys)) {
      at <- p$groups[[j]]
      columns[[offset + j]] <- ledgr_param_column(p$values[at], p$owner[at], n,
                                                  p$lens[at], p$types[at], p$objects[at])
    }
    offset <- offset + length(role_labels)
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

# Table prints (contract sweep printing). The tibble printer shortens wide
# characters by count, so a row can pass the display width. ledgr prints a
# display copy instead and does the shortening itself, by display width:
# character cells and column names on the printed rows are first shortened
# to `.ledgr_cell_width` columns, and the printer's own shortening is off.
# Then, like the printer, columns are taken in order at their narrowest (a
# text column down to its name, at least 5 columns), the rest move to the
# printer's overflow list, and the room left widens the shortened columns
# again. Columns named in `keep` are taken first, so they stay on screen.
# Columns named in `prefer` come next, in that order; the other columns
# before the last kept or preferred one use the width left after them.
.ledgr_cell_width <- 30L
# Sweep and review prints: identity, status and the two lead metrics always;
# then three settings, varying ones on the preview rows first; then the
# other standard metrics.
.ledgr_sweep_print_keep <- c("candidate_id", "status", "sharpe_ratio", "total_return")
.ledgr_sweep_print_later <- c("max_drawdown", "n_trades")
ledgr_sweep_print_prefer <- function(view, settings, at) {
  if (length(at) < 2L) return(settings)
  varying <- vapply(view[settings], function(column) {
    length(unique(column[at])) > 1L
  }, logical(1))
  c(settings[varying], settings[!varying])
}

ledgr_print_view <- function(view, keep = character(), ..., prefer = character(), settings = NULL) {
  args <- list(...)
  width <- args$width
  width <- if (is.numeric(width) && length(width) == 1L && is.finite(width)) as.integer(width) else ledgr_display_width()
  old <- options(pillar.min_chars = Inf)
  on.exit(options(old), add = TRUE)
  rows <- ledgr_view_rows(nrow(view), args$n)
  cell <- max(10L, min(.ledgr_cell_width, width - 8L))
  shown <- names(view)
  names(view) <- make.unique(ledgr_clip_middle(shown, cell), sep = "_")
  keep <- names(view)[shown %in% keep]
  prefer <- setdiff(names(view)[stats::na.omit(match(prefer, shown))], keep)
  at <- seq_len(rows)
  for (name in names(view)[vapply(view, is.factor, logical(1))]) {
    view[[name]] <- as.character(view[[name]])
  }
  for (name in names(view)[vapply(view, is.character, logical(1))]) {
    view[[name]][at] <- ledgr_clip_middle(view[[name]][at], cell)
  }
  if (!missing(settings)) {
    # Use the projected cells after the formatter's width-dependent clip.
    # The fit below further narrows text to pack columns onto the screen.
    cols <- names(view)
    positions <- match(settings, shown, nomatch = 0L)
    ordered <- ledgr_sweep_print_prefer(view, cols[positions], at)
    later <- cols[match(.ledgr_sweep_print_later, shown, nomatch = 0L)]
    if (!identical(ordered, cols[positions])) {
      cols[positions] <- ordered
      view <- view[cols]
    }
    prefer <- c(utils::head(ordered, 3L), later)
  }
  # A width past the display width asks the printer for several tiers of
  # columns; each tier then fits the display width on its own.
  tiers <- is.numeric(args$width) && length(args$width) == 1L && !is.na(args$width) &&
    args$width > ledgr_display_width()
  if (rows > 0L && ncol(view) > 0L && !tiers) view <- ledgr_view_fit(view, keep, width, rows, prefer)
  print(view, ...)
}

# The rows the tibble printer shows for `n`.
ledgr_view_rows <- function(n_rows, n) {
  if (is.numeric(n) && length(n) == 1L && !is.na(n)) return(as.integer(min(n_rows, n)))
  most <- getOption("pillar.print_max", getOption("tibble.print_max", 20L))
  if (n_rows > most) min(n_rows, getOption("pillar.print_min", getOption("tibble.print_min", 10L))) else n_rows
}

# The printed width of one column and of its title, measured by the tibble
# printer itself.
ledgr_view_column_width <- function(column, rows) {
  lines <- format(column, width = Inf, n = rows)
  lines <- lines[!startsWith(lines, "#")]
  if (!length(lines)) return(c(Inf, Inf))
  prefix <- nchar(as.character(rows)) + 1L
  c(max(ledgr_text_width(lines)) - prefix, ledgr_text_width(trimws(lines[[1L]])))
}

ledgr_view_fit <- function(view, keep, width, rows, prefer = character()) {
  cols <- names(view)
  anchors <- c(keep, prefer)
  last <- if (length(anchors)) max(match(anchors, cols)) else length(cols)
  region <- cols[seq_len(last)]
  measured <- vapply(region, function(name) ledgr_view_column_width(view[name], rows), numeric(2))
  widths <- measured[1L, ]
  chars <- vapply(view[region], is.character, logical(1))
  floors <- widths
  floors[chars] <- pmin(widths[chars], pmax(5, measured[2L, chars]))
  others <- c(prefer, setdiff(region, c(keep, prefer)))
  # Kept columns at their narrowest, then the preferred and other columns in
  # that order at their narrowest up to the first that does not fit, as the
  # printer does.
  budget <- width - nchar(as.character(rows)) - sum(floors[keep] + 1)
  stays <- cumsum(floors[others] + 1) <= budget
  budget <- budget - sum(floors[others][stays] + 1)
  # The room left widens shortened text columns, kept ones first.
  at <- seq_len(rows)
  for (name in c(keep, others[stays])) {
    if (widths[[name]] <= floors[[name]]) next
    target <- floors[[name]] + max(0, min(budget, widths[[name]] - floors[[name]]))
    budget <- budget - (target - floors[[name]])
    if (target < widths[[name]]) view[[name]][at] <- ledgr_view_clip(view[[name]][at], target)
  }
  # Moved columns follow the fitted ones, ahead of the columns past the
  # region, so the printer's overflow list starts with them.
  moved <- others[!stays]
  view[c(setdiff(region, moved), moved, setdiff(cols, region))]
}

# Below seven columns there is no room for both ends of a value.
ledgr_view_clip <- function(x, width) {
  if (width >= 7) ledgr_clip_middle(x, width) else ledgr_clip_text(x, width)
}

ledgr_display_time <- function(x, seconds = !ledgr_ts_utc_all_midnight(x)) {
  format(x, if (seconds) "%Y-%m-%d %H:%M:%S" else "%Y-%m-%d", tz = "UTC")
}

ledgr_display_quantity <- function(x) {
  vapply(x, function(value) {
    if (is.na(value)) return(NA_character_)
    if (!is.finite(value)) return(as.character(value))
    out <- format(value, digits = 15L, trim = TRUE, scientific = FALSE, decimal.mark = ".")
    if (as.numeric(out) != value) {
      out <- format(value, digits = 17L, trim = TRUE, scientific = FALSE, decimal.mark = ".")
    }
    prettyNum(out, big.mark = ",", decimal.mark = ".")
  }, character(1), USE.NAMES = FALSE)
}

ledgr_wrap_identifier <- function(id, suffix = "", width = ledgr_display_width()) {
  chunks <- character()
  while (ledgr_text_width(id) > width) {
    chunk <- strtrim(id, width)
    chunks <- c(chunks, chunk)
    id <- substring(id, nchar(chunk) + 1L)
  }
  if (!nzchar(suffix)) return(c(chunks, id))
  line <- paste(id, suffix)
  if (ledgr_text_width(line) <= width) c(chunks, line) else
    c(chunks, id, ledgr_wrap_text(suffix, width = width))
}

ledgr_display_entry <- function(label, value, width = ledgr_display_width(),
                                label_width = 0L, indent = "  ", wrap = TRUE) {
  prefix <- paste0(indent, ledgr_pad_text(label, label_width), " ")
  line <- paste0(prefix, value)
  if (ledgr_text_width(line) <= width) return(line)
  line <- paste0(indent, label, " ", value)
  if (ledgr_text_width(line) <= width) return(line)
  if (!wrap) return(c(paste0(indent, label), if (ledgr_text_width(value) <= width - 2L) paste0("  ", value) else value))
  lines <- ledgr_wrap_text(value, prefix = prefix, indent = paste0(indent, "  "), width = width)
  if (all(ledgr_text_width(lines) <= width)) return(lines)
  c(paste0(indent, label), ledgr_wrap_text(value, width = width))
}
