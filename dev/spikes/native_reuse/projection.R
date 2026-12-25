# proto: only the normalized parameter pair, independent of seed and label.
fingerprint <- function(x) digest::digest(x, algo = "sha256", serializeVersion = 2L, skip = "auto")
same <- function(x, y) identical(x, y, num.eq = FALSE, single.NA = FALSE)
normalize <- function(x) {
  value <- function(v, path, depth = 0L) {
    bad <- function() stop("unsupported value at ", path)
    if (depth > 16L || isS4(v)) bad()
    if (is.null(v)) return(NULL)
    nm <- names(v)
    cls <- attr(v, "class", exact = TRUE)
    allowed <- "names"
    if (identical(cls, "factor")) {
      allowed <- c(allowed, "levels", "class")
      z <- structure(as.integer(v), levels = enc2utf8(levels(v)), class = "factor")
    } else if (identical(cls, "Date") || identical(cls, c("POSIXct", "POSIXt"))) {
      allowed <- c(allowed, "class")
      if (inherits(v, "POSIXct")) {
        allowed <- c(allowed, "tzone")
        if (!identical(attr(v, "tzone"), "UTC")) bad()
      }
      n <- as.numeric(v)
      if (any(is.nan(n) | is.infinite(n) | (!is.na(n) & n != trunc(n)))) bad()
      storage <- if (typeof(v) == "integer") as.integer(n) else n
      z <- if (inherits(v, "Date")) structure(storage, class = "Date") else
        structure(storage, class = c("POSIXct", "POSIXt"), tzone = "UTC")
    } else {
      if (!is.null(cls)) bad()
      z <- switch(typeof(v),
        list = lapply(seq_along(v), function(i) {
          field <- if (is.null(nm) || !nzchar(nm[i])) i else nm[i]
          value(v[[i]], paste0(path, "/", field), depth + 1L)
        }),
        double = { if (any(is.nan(v) | is.infinite(v))) bad() else v },
        logical = v, integer = v, character = enc2utf8(v), bad())
    }
    if (length(setdiff(names(attributes(v)), allowed))) bad()
    if (!is.null(nm)) names(z) <- enc2utf8(nm)
    z
  }
  record <- function(y, role) {
    z <- value(y, role)
    if (!length(z)) return(z)
    if (is.null(names(z)) || anyNA(names(z)) || any(!nzchar(names(z))) || anyDuplicated(names(z)))
      stop("invalid fields in ", role)
    z[order(names(z), method = "radix")]
  }
  list(strategy = record(x$strategy, "strategy"), feature = record(x$feature, "feature"))
}
flatten <- function(id, x, seed) {
  rows <- list()
  visit <- function(v, parent) {
    i <- length(rows) + 1L
    kind <- if (is.factor(v)) "factor" else if (inherits(v, "POSIXct")) "utc" else
      if (inherits(v, "Date")) "day" else typeof(v)
    row <- data.frame(id = id, node = i, parent = parent, kind = kind,
                      named = !is.null(names(v)), seed = seed, hash = NA_character_)
    row$labels <- list(names(v))
    row$dictionary <- list(if (is.factor(v)) levels(v))
    row$ints <- list(if (typeof(v) == "integer") as.integer(v))
    row$dbl <- list(if (is.double(v)) as.numeric(v))
    row$chars <- list(if (is.character(v)) unname(v))
    row$flags <- list(if (is.logical(v)) unname(v))
    rows[[i]] <<- row
    if (is.list(v)) for (child in v) visit(child, i)
  }
  visit(x, 0L)
  rows[[1]]$hash <- fingerprint(x)
  do.call(rbind, rows)
}
inflate <- function(rows, gut = FALSE) {
  get_node <- function(i) {
    temporal <- function() if (is.null(rows$ints[[i]])) rows$dbl[[i]] else rows$ints[[i]]
    z <- switch(rows$kind[i],
      "NULL" = NULL, list = lapply(which(rows$parent == i), get_node),
      double = rows$dbl[[i]], integer = rows$ints[[i]], logical = rows$flags[[i]],
      character = rows$chars[[i]],
      factor = structure(rows$ints[[i]], levels = rows$dictionary[[i]], class = "factor"),
      day = structure(temporal(), class = "Date"),
      utc = structure(temporal(), class = c("POSIXct", "POSIXt"), tzone = "UTC"),
      stop("unhandled kind"))
    if (gut && identical(rows$kind[i], "double") && length(z) > 1L) z <- rev(z)
    if (rows$named[i]) names(z) <- rows$labels[[i]]
    z
  }
  get_node(1L)
}
write_rows <- function(path, rows) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  DBI::dbWriteTable(con, "candidates", rows[rev(seq_len(nrow(rows))), , drop = FALSE])
}
read_rows <- function(path, id) {
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  DBI::dbGetQuery(con, "SELECT * FROM candidates WHERE id = ? ORDER BY node", params = list(id))
}
