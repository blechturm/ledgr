# proto: two reversible encodings for trusted, bounded experimental inputs.
base_write <- function(x) serialize(x, NULL, ascii = FALSE, xdr = TRUE, version = 2L)
u32 <- function(n) writeBin(as.integer(n), raw(), size = 4L, endian = "big")
string_bytes <- function(s) {
  if (is.na(s)) return(u32(-1L))
  b <- charToRaw(enc2utf8(s))
  c(u32(length(b)), b)
}
typed_write <- function(x) {
  if (is.null(x)) return(as.raw(0L))
  tag <- match(typeof(x), c("list", "double", "integer", "character", "logical"))
  allowed <- "names"
  if (identical(attr(x, "class"), "Date") && is.double(x)) {
    tag <- 6L
    allowed <- c(allowed, "class")
  } else if (identical(attr(x, "class"), "factor") && typeof(x) == "integer") {
    tag <- 7L
    allowed <- c(allowed, "class", "levels")
  }
  if (is.na(tag) || length(setdiff(names(attributes(x)), allowed))) stop("unsupported shape ",typeof(x), " ",paste(names(attributes(x)), collapse="/"), " ",paste(class(x),collapse="/"))
  nm <- names(x)
  data <- switch(tag,
    unlist(lapply(x, typed_write), use.names = FALSE),
    writeBin(as.double(x), raw(), size = 8L, endian = "big"),
    writeBin(as.integer(x), raw(), size = 4L, endian = "big"),
    unlist(lapply(x, string_bytes), use.names = FALSE),
    writeBin(as.integer(x), raw(), size = 4L, endian = "big"),
    writeBin(as.double(x), raw(), size = 8L, endian = "big"),
    c(typed_write(levels(x)), writeBin(as.integer(x), raw(), size = 4L, endian = "big")))
  c(as.raw(tag), u32(length(x)), as.raw(!is.null(nm)),
    unlist(lapply(nm, string_bytes), use.names = FALSE), data)
}
typed_read <- function(bytes) {
  con <- rawConnection(bytes)
  on.exit(close(con))
  int <- function(n = 1L) readBin(con, integer(), n, size = 4L, endian = "big")
  byte <- function() as.integer(readBin(con, raw(), 1L))
  strings <- function(n) vapply(seq_len(n), function(i) {
    k <- int()
    if (k == -1L) return(NA_character_)
    s <- rawToChar(readBin(con, raw(), k))
    Encoding(s) <- "UTF-8"
    s
  }, "")
  take <- function() {
    tag <- byte()
    if (tag == 0L) return(NULL)
    n <- int()
    nm <- if (byte()) strings(n)
    x <- switch(tag, lapply(seq_len(n), function(i) take()),
      readBin(con, double(), n, size = 8L, endian = "big"), int(n), strings(n), as.logical(int(n)),
      structure(readBin(con, double(), n, size = 8L, endian = "big"), class = "Date"),
      { lev <- take(); structure(int(n), levels = lev, class = "factor") })
    if (!is.null(nm)) names(x) <- nm
    x
  }
  x <- take()
  stopifnot(!length(readBin(con, raw(), 1L)))
  x
}
