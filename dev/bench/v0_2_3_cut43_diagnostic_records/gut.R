# Cut 43 (LDG-3340): shows that the comparison of check.R can fail. It copies
# one frozen table, alters the copy in one way at a time and asks c43_diff()
# for the differences: a changed last bit of one value, a changed zero sign,
# two rows swapped, one sequence number shifted. Each must be reported, both
# with the table's file present and from the manifest's digests alone; the
# unaltered copy must report nothing. Exits 1 otherwise.
#
#   Rscript gut.R --scratch=<new dir> [--frozen=<record dir>]

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
frozen <- c43_arg("frozen", file.path(here, "records"))
scratch <- c43_arg("scratch")
if (is.null(scratch) || file.exists(scratch)) stop("--scratch must name a directory that does not exist yet")
family <- "fractional"
table <- "diagnostics"
manifest <- c43_read_manifest(frozen)
frozen_tables <- c43_read_family(frozen, family)
original <- c43_parse_lines(frozen_tables[[table]])
col <- function(x, name) which(sub(":.*$", "", x$header) == name)

alterations <- list(
  unaltered = function(x) x,
  last_bit = function(x) {
    j <- col(x, "position_after")
    i <- which(!x$text[[j]] %in% c("0000000000000000", "7ff00000000007a2"))[[1L]]
    v <- x$text[[j]][[i]]
    x$text[[j]][[i]] <- paste0(substr(v, 1L, 15L), if (substr(v, 16L, 16L) == "0") "1" else "0")
    x
  },
  zero_sign = function(x) {
    j <- col(x, "position_before")
    i <- which(x$text[[j]] == "0000000000000000")[[1L]]
    x$text[[j]][[i]] <- "8000000000000000"
    x
  },
  swapped_rows = function(x) {
    x$text <- lapply(x$text, function(v) v[c(1L, 3L, 2L, seq_along(v)[-(1:3)])])
    x
  },
  shifted_sequence = function(x) {
    j <- col(x, "diagnostic_seq")
    x$text[[j]][[5L]] <- as.character(as.integer(x$text[[j]][[5L]]) + 1L)
    x
  }
)

results <- NULL
for (name in names(alterations)) {
  for (with_file in c(TRUE, FALSE)) {
    dir <- file.path(scratch, paste0(name, if (with_file) "-file" else "-digest"))
    dir.create(dir, recursive = TRUE)
    x <- alterations[[name]](original)
    altered <- frozen_tables
    altered[[table]] <- if (with_file) c43_text_lines(x) else NULL
    c43_write_family(altered, family, dir)
    m <- manifest[manifest$family == family, , drop = FALSE]
    m[m$table == table, ] <- c43_manifest_row(family, table, x, kept = TRUE)
    c43_write_manifest(m, dir)
    found <- c43_diff(frozen, dir, families = family)
    results <- rbind(results, data.frame(alteration = name, compared = if (with_file) "file" else "digests",
      differences = length(found), first = if (length(found)) found[[1L]] else "", stringsAsFactors = FALSE))
  }
}
print(results, row.names = FALSE, right = FALSE)
ok <- all(results$differences[results$alteration == "unaltered"] == 0L) &&
  all(results$differences[results$alteration != "unaltered"] > 0L)
cat(if (ok) "GUT PASS: every alteration is reported and the unaltered copy is equal\n" else "GUT FAIL\n")
if (!ok) quit(status = 1L)
