# Cut 44, LDG-3345: installs one comparison arm of a source tree into a new
# library. The arms are scratch substitutions of the base for attribution
# only; they are not product code.
#
#   Rscript build_arm.R <source tree> <new library dir> <arm>
#
# Arms:
#   baseline  the tree as it is
#   import    the eight-decimal round of imported open/high/low/close removed
#             on both import lanes (volume keeps its round)
#   fill      the final round of the resolved execution price removed
#   both      import and fill
#
# The tree is copied first, so no build artifact lands in it. A substitution
# whose text is not found exactly once stops the build.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L, a[[3L]] %in% c("baseline", "import", "fill", "both"))
src <- normalizePath(a[[1L]], winslash = "/")
lib <- a[[2L]]
arm <- a[[3L]]
stopifnot(!file.exists(lib))
dir.create(lib, recursive = TRUE)
stage <- file.path(lib, "_src", "ledgr")
dir.create(stage, recursive = TRUE)
keep <- c("R", "src", "inst", "man", "data", "DESCRIPTION", "NAMESPACE", "LICENSE", "LICENSE.md")
keep <- keep[file.exists(file.path(src, keep))]
stopifnot(all(file.copy(file.path(src, keep), stage, recursive = TRUE)))
unlink(list.files(file.path(stage, "src"), pattern = "[.](o|dll|so)$", full.names = TRUE))

substitute_once <- function(file, old, new) {
  path <- file.path(stage, "R", file)
  text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  hits <- gregexpr(old, text, fixed = TRUE)[[1L]]
  if (length(hits) != 1L || hits[[1L]] < 0L) {
    stop(sprintf("%s: expected one occurrence of the text to replace, found %d", file, sum(hits > 0L)))
  }
  writeLines(sub(old, new, text, fixed = TRUE), path, useBytes = TRUE)
}

if (arm %in% c("import", "both")) {
  substitute_once("snapshot_adapters.R", paste(
    "  open <- round(open, digits = 8L)",
    "  high <- round(high, digits = 8L)",
    "  low <- round(low, digits = 8L)",
    "  close <- round(close, digits = 8L)",
    "  volume <- round(volume, digits = 8L)", sep = "\n"),
    "  volume <- round(volume, digits = 8L)")
  substitute_once("availability-ingest.R", "function(x) round(x, 8L) <= 0", "function(x) x <= 0")
  for (field in c("open", "high", "low", "close")) {
    substitute_once("availability-ingest.R",
      sprintf("    %s = round(numeric_values$%s[keep], 8L),", field, field),
      sprintf("    %s = numeric_values$%s[keep],", field, field))
  }
}
if (arm %in% c("fill", "both")) {
  substitute_once("cost-model.R",
    "  price <- round(price, digits = as.integer(price_round_digits))\n", "")
}

log <- file.path(lib, "install.log")
status <- system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", "--no-docs", "--no-html", "--no-test-load",
  paste0("--library=", shQuote(normalizePath(lib, winslash = "/"))), shQuote(stage)), stdout = log, stderr = log)
writeLines(arm, file.path(lib, "arm.txt"))
cat("INSTALL arm", arm, "status", status, "\n")
if (!identical(as.integer(status), 0L)) {
  writeLines(utils::tail(readLines(log), 20L))
  quit(status = 1L)
}
