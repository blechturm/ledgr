# Cut 43 (LDG-3340): canonical records of a run's trace and reads.
#
# A record is a named list of data frames, one per public read. Each is
# written as text in which a double is its 64 bits, so a changed last bit or
# zero sign is a changed character. Row order is kept as the reader returned
# it: order is part of what is frozen. run.R writes records, check.R diffs a
# build's records against the frozen ones.

c43_arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(trailingOnly = TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}

c43_dir <- function() {
  file_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
  normalizePath(dirname(sub("^--file=", "", file_arg[[1L]])), winslash = "/")
}

# The 64 bits of each double, as 16 hex digits.
c43_bits <- function(x) {
  if (length(x) == 0L) return(character())
  m <- matrix(as.character(writeBin(as.double(x), raw(), size = 8L, endian = "big")), nrow = 8L)
  do.call(paste0, lapply(1:8, function(i) m[i, ]))
}

# One column as text plus a one-letter type. Text: backslash, tab, newline
# and carriage return are escaped and a missing string is \N, so no value can
# be mistaken for another. A list column is the digest of each element.
c43_column <- function(x) {
  if (is.factor(x)) x <- as.character(x)
  if (inherits(x, "POSIXct")) return(list(type = "t", text = c43_bits(as.numeric(x))))
  if (inherits(x, "Date")) return(list(type = "D", text = c43_bits(as.numeric(x))))
  if (is.double(x)) return(list(type = "d", text = c43_bits(x)))
  if (is.integer(x)) return(list(type = "i", text = ifelse(is.na(x), "NA", sprintf("%d", x))))
  if (is.logical(x)) return(list(type = "l", text = ifelse(is.na(x), "NA", ifelse(x, "T", "F"))))
  if (is.character(x)) {
    o <- gsub("\\", "\\\\", enc2utf8(x), fixed = TRUE)
    o <- gsub("\t", "\\t", gsub("\r", "\\r", gsub("\n", "\\n", o, fixed = TRUE), fixed = TRUE), fixed = TRUE)
    o[is.na(x)] <- "\\N"
    return(list(type = "c", text = o))
  }
  if (is.list(x)) {
    return(list(type = "L", text = vapply(x, function(e) digest::digest(e, algo = "sha256"), character(1L))))
  }
  stop(sprintf("no canonical form for class %s", paste(class(x), collapse = "/")), call. = FALSE)
}

# A table as text: `header` holds name:type per column, `text` one character
# vector per column. Lines are the header and the rows, tab-separated.
c43_text <- function(df) {
  df <- as.data.frame(df, stringsAsFactors = FALSE)
  cols <- lapply(df, c43_column)
  list(header = sprintf("%s:%s", names(df), vapply(cols, `[[`, "", "type")), text = unname(lapply(cols, `[[`, "text")))
}
c43_text_lines <- function(x) {
  header <- paste(x$header, collapse = "\t")
  if (!length(x$text) || !length(x$text[[1L]])) return(header)
  c(header, do.call(paste, c(x$text, sep = "\t")))
}
c43_lines <- function(df) c43_text_lines(c43_text(df))
# The text form read back from written lines (gut.R alters records this way).
c43_parse_lines <- function(lines) {
  cells <- strsplit(lines, "\t", fixed = TRUE)
  header <- cells[[1L]]
  body <- cells[-1L]
  list(header = header, text = lapply(seq_along(header), function(j) {
    vapply(body, function(row) if (j <= length(row)) row[[j]] else "", "")
  }))
}

c43_sha <- function(lines) digest::digest(paste(lines, collapse = "\n"), algo = "sha256", serialize = FALSE)

# One table's manifest row: row count, digest of all lines, and one digest
# per column, so a difference names its column even where no file is kept.
c43_manifest_row <- function(family, table, x, kept) {
  rows <- if (length(x$text)) length(x$text[[1L]]) else 0L
  data.frame(
    family = family, table = table, rows = rows, kept = kept, sha256 = c43_sha(c43_text_lines(x)),
    columns = paste(sprintf("%s=%s", x$header, vapply(x$text, function(col) substr(c43_sha(col), 1L, 16L), "")), collapse = " "),
    stringsAsFactors = FALSE
  )
}

# Writes one family's record as `out/<family>.tsv`: each kept table's lines
# under a line "@@table <name>". A table with more than `max_rows` rows is
# not written; its row count and per-column digests in the manifest are its
# record. A table with more than `big_rows` rows is digested one column at a
# time and its `sha256` is the digest of its header and column digests, not
# of its lines, so its text is never held whole (the private runs). Returns
# the family's manifest rows.
c43_write <- function(tables, family, out, max_rows = 500L, big_rows = 200000L) {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  kept <- list()
  manifest <- vector("list", length(tables))
  for (i in seq_along(tables)) {
    name <- names(tables)[[i]]
    df <- as.data.frame(tables[[i]], stringsAsFactors = FALSE)
    if (nrow(df) > big_rows) {
      header <- digests <- character(length(df))
      for (j in seq_along(df)) {
        col <- c43_column(df[[j]])
        header[[j]] <- sprintf("%s:%s", names(df)[[j]], col$type)
        digests[[j]] <- substr(c43_sha(col$text), 1L, 16L)
      }
      manifest[[i]] <- data.frame(family = family, table = name, rows = nrow(df), kept = FALSE,
        sha256 = c43_sha(c(header, digests)), columns = paste(sprintf("%s=%s", header, digests), collapse = " "),
        stringsAsFactors = FALSE)
    } else {
      x <- c43_text(df)
      if (nrow(df) <= max_rows) kept[[name]] <- c43_text_lines(x)
      manifest[[i]] <- c43_manifest_row(family, name, x, nrow(df) <= max_rows)
    }
  }
  c43_write_family(kept, family, out)
  do.call(rbind, manifest)
}
c43_write_family <- function(lines_by_table, family, out) {
  writeLines(as.character(unlist(lapply(names(lines_by_table), function(name) c(paste("@@table", name), lines_by_table[[name]])),
    use.names = FALSE)), file.path(out, paste0(family, ".tsv")), useBytes = TRUE)
}
# The kept tables of one family as a named list of line vectors.
c43_read_family <- function(dir, family) {
  path <- file.path(dir, paste0(family, ".tsv"))
  if (!file.exists(path)) return(list())
  lines <- readLines(path, warn = FALSE)
  start <- which(startsWith(lines, "@@table "))
  end <- c(start[-1L] - 1L, length(lines))
  stats::setNames(lapply(seq_along(start), function(i) if (end[[i]] > start[[i]]) lines[(start[[i]] + 1L):end[[i]]] else character()),
    sub("^@@table ", "", lines[start]))
}

c43_write_manifest <- function(manifest, out) {
  utils::write.csv(manifest, file.path(out, "manifest.csv"), row.names = FALSE, quote = TRUE)
}

c43_read_manifest <- function(dir) {
  utils::read.csv(file.path(dir, "manifest.csv"), stringsAsFactors = FALSE,
    colClasses = c("character", "character", "integer", "logical", "character", "character"))
}

# Differences between a frozen record directory and a new one, one line each.
# A kept table is compared line by line; an unkept one by its column digests.
c43_diff <- function(frozen, new, families = NULL) {
  a <- c43_read_manifest(frozen)
  b <- c43_read_manifest(new)
  if (!is.null(families)) a <- a[a$family %in% families, , drop = FALSE]
  key <- function(m) paste(m$family, m$table, sep = "/")
  out <- character()
  for (k in setdiff(key(a), key(b))) out <- c(out, sprintf("%s: missing in the new record", k))
  for (k in setdiff(key(b), key(a))) out <- c(out, sprintf("%s: not in the frozen record", k))
  for (k in intersect(key(a), key(b))) {
    ra <- a[key(a) == k, ]
    rb <- b[key(b) == k, ]
    if (identical(ra$sha256, rb$sha256) && identical(ra$rows, rb$rows)) next
    if (ra$rows != rb$rows) out <- c(out, sprintf("%s: %d rows, frozen %d", k, rb$rows, ra$rows))
    ca <- strsplit(ra$columns, " ", fixed = TRUE)[[1L]]
    cb <- strsplit(rb$columns, " ", fixed = TRUE)[[1L]]
    changed <- setdiff(cb, ca)
    if (!identical(sub("=.*$", "", ca), sub("=.*$", "", cb))) {
      out <- c(out, sprintf("%s: columns or types differ", k))
    } else if (length(changed)) {
      out <- c(out, sprintf("%s: column %s differs", k, paste(sub(":.*$", "", changed), collapse = ", ")))
    }
    la <- c43_read_family(frozen, ra$family)[[ra$table]]
    lb <- c43_read_family(new, rb$family)[[rb$table]]
    if (!is.null(la) && !is.null(lb)) {
      n <- min(length(la), length(lb))
      first <- which(la[seq_len(n)] != lb[seq_len(n)])[1L]
      if (!is.na(first)) out <- c(out, sprintf("%s: first differing line %d (data row %d)", k, first, first - 1L))
    }
  }
  out
}
