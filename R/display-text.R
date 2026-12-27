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
