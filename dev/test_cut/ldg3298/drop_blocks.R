# Remove whole test_that() blocks, identified by the block ID in their declaration, from test files.
#   Rscript drop_blocks.R <tests dir> <LTB-a,LTB-b,...> <file1,file2,...>
a <- commandArgs(TRUE); dir <- a[[1L]]; ids <- strsplit(a[[2L]], ",")[[1L]]; files <- strsplit(a[[3L]], ",")[[1L]]
for (f in files) {
  p <- file.path(dir, f); x <- readLines(p, warn = FALSE, encoding = "UTF-8")
  ex <- parse(p, keep.source = TRUE, encoding = "UTF-8"); sr <- attr(ex, "srcref")
  drop <- integer()
  for (k in seq_along(ex)) {
    s <- sr[[k]][1L]; e <- sr[[k]][3L]; txt <- x[s:e]
    hit <- ids[vapply(ids, function(id) any(grepl(sprintf('block = "%s"', id), txt, fixed = TRUE)), logical(1L))]
    if (!length(hit)) next
    # Take the comment lines and profile marker directly above the block with it.
    while (s > 1L && grepl("^\\s*#", x[[s - 1L]])) s <- s - 1L
    if (e < length(x) && !nzchar(trimws(x[[e + 1L]]))) e <- e + 1L
    drop <- c(drop, s:e); cat(f, ": dropped", hit, "lines", s, "-", e, "\n")
  }
  if (length(drop)) writeBin(charToRaw(enc2utf8(paste0(paste(x[-drop], collapse = "\n"), "\n"))), p)
}
