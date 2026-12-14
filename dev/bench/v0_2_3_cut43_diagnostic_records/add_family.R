# Cut 43 (LDG-3340): adds families recorded later to the frozen records
# without touching the records already frozen. Refuses a family the frozen
# records already hold. Run report.R afterwards.
#
#   Rscript add_family.R --from=<record dir written by run.R --families=...>

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
frozen <- file.path(here, "records")
from <- c43_arg("from")
old <- c43_read_manifest(frozen)
new <- c43_read_manifest(from)
families <- unique(new$family)
if (any(families %in% old$family) || any(file.exists(file.path(frozen, paste0(families, ".tsv"))))) {
  stop("the frozen records already hold: ", paste(intersect(families, old$family), collapse = ", "))
}
stopifnot(all(file.copy(file.path(from, paste0(families, ".tsv")), frozen)))
c43_write_manifest(rbind(old, new), frozen)
cat(sprintf("ADDED %s: %d tables; the frozen records now hold %d families\n", paste(families, collapse = ", "), nrow(new),
  length(unique(c(old$family, families)))))
