# Read-only census of feature_union_hash in the recorded pin outcomes: every
# sweep attribute of that name, by workload, with whether it is the pin's
# hash of an empty union and whether the identity inventory holds the
# workload. Loads no ledgr namespace and writes one csv.
#
# Usage: Rscript pin_union_census.R <recorded outcomes dir (gate)> <identity_checks.csv> <out csv>
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L)
files <- list.files(a[[1L]], pattern = "[.]rds$", full.names = TRUE)
found <- list()
walk <- function(x, workload, where, depth = 0L) {
  if (depth > 12L) stop("recorded outcome nested deeper than expected: ", workload)
  if (is.data.frame(x) && all(c("attribute", "value") %in% names(x))) {
    for (i in which(as.character(x$attribute) == "feature_union_hash")) {
      found[[length(found) + 1L]] <<- data.frame(workload, path = where, value = as.character(x$value[[i]]), stringsAsFactors = FALSE)
    }
    return(invisible())
  }
  if (is.list(x) && !is.data.frame(x)) {
    nm <- names(x)
    for (i in seq_along(x)) walk(x[[i]], workload, paste0(where, if (nzchar(where)) "/", if (is.null(nm)) i else nm[[i]]), depth + 1L)
  }
  invisible()
}
for (f in files) walk(readRDS(f), sub("[.]rds$", "", basename(f)), "")
all <- do.call(rbind, found)
hash <- regmatches(all$value, regexpr("[0-9a-f]{64}", all$value))
stopifnot(length(hash) == nrow(all))
all$value <- hash
ids <- utils::read.csv(a[[2L]], stringsAsFactors = FALSE, colClasses = "character")
ids <- ids[ids$field == "feature_union_hash", ]
empty <- unique(gsub("\"", "", ids$recorded[ids$workload == "s2_sizing_sweep"]))   # an empty union in the inventory
stopifnot(length(empty) == 1L)
all$empty_union <- all$value == empty
all$in_identity_inventory <- all$workload %in% ids$workload
all$path <- sub("/sweep_attrs$", "", all$path)
utils::write.csv(all, a[[3L]], row.names = FALSE)
cat("recorded files", length(files), "| occurrences", nrow(all), "in", length(unique(all$workload)), "workloads | identity inventory",
    nrow(ids), "in", length(unique(ids$workload)), "workloads\n")
print(table(empty_union = all$empty_union, in_identity_inventory = all$in_identity_inventory))
cat("non-empty unions outside the inventory:", paste(unique(all$workload[!all$empty_union & !all$in_identity_inventory]), collapse = ", "), "\n")
