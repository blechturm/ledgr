# LDG-3285 helper: the top-level functions of R/ that mention any of the given
# identifiers (as a symbol or a string), with file and code lines.
#   Rscript fn_index.R --tree=<repository> --pattern=<regex> [--out=<csv>]
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
tree <- normalizePath(arg("tree"), winslash = "/", mustWork = TRUE)
pat <- arg("pattern")
rows <- list()
for (f in list.files(file.path(tree, "R"), pattern = "[.]R$", full.names = TRUE)) {
  exprs <- parse(f, keep.source = TRUE)
  src <- attr(exprs, "srcref")
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (!(is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && length(e) == 3L &&
          is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function")))) next
    txt <- as.character(src[[i]])
    code <- txt[!grepl("^\\s*#", txt)]
    hits <- unique(unlist(regmatches(code, gregexpr(pat, code, perl = TRUE))))
    if (length(hits)) rows[[length(rows) + 1L]] <- data.frame(fn = paste(deparse(e[[2L]]), collapse = ""), file = basename(f),
      first_line = src[[i]][[1L]], lines = sum(nzchar(trimws(code))), hits = paste(sort(hits), collapse = " "), stringsAsFactors = FALSE)
  }
}
x <- do.call(rbind, rows)
if (!is.null(arg("out"))) utils::write.csv(x, arg("out"), row.names = FALSE)
print(x[order(x$file, x$first_line), ], row.names = FALSE)
