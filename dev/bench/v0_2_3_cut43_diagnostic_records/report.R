# Cut 43 (LDG-3340): one line per family from a record directory: the size of
# its trace and ledger, the counts of the boundary witness (boundary.R), what
# reopening the run does, and, where run.R ran with --base-form, the field
# map's counts (fieldmap.R). Writes <dir>/aggregates.csv and prints totals.
#
#   Rscript report.R --dir=<record dir>

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
dir <- c43_arg("dir", file.path(here, "records"))
manifest <- c43_read_manifest(dir)
rows_of <- function(family, table) {
  n <- manifest$rows[manifest$family == family & manifest$table == table]
  if (length(n)) n else NA_integer_
}
boundary_names <- c("boundaries", "shown", "openings", "p1", "p4", "several_events_p1", "several_events_p4",
  "unexplained_changes", "shown_differs_from_kernel",
  "opening_differs_from_configuration", "rule_refusals")
field_names <- c("blocks", "cells", "holds", "all_hold_blocks", "no_hold_blocks", "noncontiguous_blocks",
  "ordinal_mismatches", "unequal_fields", "not_current_close", "price_not_sealed_close", "negative_zero")
# The first row of a one-row table as named text values.
first_row <- function(lines) {
  if (is.null(lines) || length(lines) != 2L) return(character())
  x <- c43_parse_lines(lines)
  stats::setNames(vapply(x$text, `[[`, "", 1L), sub(":.*$", "", x$header))
}
counts <- function(got, wanted) {
  values <- stats::setNames(rep(NA_integer_, length(wanted)), wanted)
  hit <- intersect(wanted, names(got))
  values[hit] <- suppressWarnings(as.integer(got[hit]))
  as.list(values)
}
out <- do.call(rbind, lapply(unique(manifest$family), function(family) {
  tables <- c43_read_family(dir, family)
  reopen <- first_row(tables[["reopen"]])
  data.frame(family = family, trace_rows = rows_of(family, "diagnostics"), ledger_rows = rows_of(family, "ledger"),
    file_bytes = file.size(file.path(dir, paste0(family, ".tsv"))),
    reopen = if (length(reopen)) sub("/.*$", "", reopen[["refusal"]]) else NA_character_,
    counts(first_row(tables[["boundary_checks"]]), boundary_names),
    counts(first_row(tables[["fieldmap_checks"]]), field_names), stringsAsFactors = FALSE)
}))
utils::write.csv(out, file.path(dir, "aggregates.csv"), row.names = FALSE)
total <- function(name) sum(out[[name]], na.rm = TRUE)
line <- function(names) paste(sprintf("%s %d", names, vapply(names, total, 0)), collapse = ", ")
cat(sprintf("%d families, %d tables, %d bytes of kept records, %d trace rows\n", nrow(out), nrow(manifest),
  total("file_bytes"), total("trace_rows")))
cat("boundary witness:", line(boundary_names), "\n")
if (any(!is.na(out$blocks))) cat("field map:", line(field_names), "\n")
cat("reopen:", paste(sprintf("%s %d", names(table(out$reopen, useNA = "ifany")), as.integer(table(out$reopen, useNA = "ifany"))),
  collapse = ", "), "\n")
flagged <- out$family[rowSums(out[c("unexplained_changes", "shown_differs_from_kernel", "opening_differs_from_configuration",
  "rule_refusals", "noncontiguous_blocks", "ordinal_mismatches", "unequal_fields", "not_current_close",
  "price_not_sealed_close")], na.rm = TRUE) > 0]
cat("families with a witness count above zero:", if (length(flagged)) paste(flagged, collapse = ", ") else "none", "\n")
refused <- out$family[!is.na(out$reopen) & out$reopen != "none"]
cat("families the store refuses to reopen:", if (length(refused)) paste(refused, collapse = ", ") else "none", "\n")
