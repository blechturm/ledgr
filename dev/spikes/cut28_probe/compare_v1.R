# Compares reachability_v2.csv with the switch probe's c_reachability.csv
# (which the LDG-3280 census used), and lists, for every function the switch
# deletes or that is reached only from debug, the test files that name it.
#   Rscript compare_v1.R --tree=<repository> --out=<dir>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
tree <- normalizePath(arg("tree"), winslash = "/", mustWork = TRUE)
out <- arg("out")
v1 <- read.csv(file.path(tree, "dev/spikes/switch_probe/c_reachability.csv"), stringsAsFactors = FALSE)
v2 <- read.csv(file.path(out, "reachability_v2.csv"), stringsAsFactors = FALSE)
m <- merge(v1[, c("fn", "status")], v2[, c("fn", "file", "lines", "status")], by = "fn", suffixes = c("_v1", "_v2"))
gone <- c("old fold only", "after the switch, reached only from lean debug sites")
m <- m[m$status_v2 %in% gone | m$status_v1 == "old fold only", ]
tests <- list.files(file.path(tree, "tests", "testthat"), pattern = "[.]R$", full.names = TRUE)
txt <- lapply(tests, function(f) paste(readLines(f, warn = FALSE), collapse = "\n"))
m$test_files <- vapply(m$fn, function(fn) {
  pat <- paste0("(^|[^A-Za-z0-9._])", gsub(".", "[.]", fn, fixed = TRUE), "([^A-Za-z0-9._]|$)")
  hit <- basename(tests)[vapply(txt, function(t) grepl(pat, t, perl = TRUE), logical(1))]
  paste(hit, collapse = " ")
}, "")
inv <- read.csv(file.path(tree, "dev/lean_core/parity/evidence/ldg3280/census/inventory.csv"), stringsAsFactors = FALSE)
m$named_in_inventory <- vapply(m$fn, function(fn) any(grepl(fn, paste(inv$depends_on, inv$target_or_authority, inv$asserts), fixed = TRUE)), logical(1))
m$changed <- m$status_v1 != m$status_v2
m <- m[order(!m$changed, m$status_v2, m$file, m$fn), ]
utils::write.csv(m, file.path(out, "compare_v1.csv"), row.names = FALSE)
cat("rows", nrow(m), "; status changed", sum(m$changed), "; with test callers", sum(nzchar(m$test_files)),
    "; with test callers but never named in the inventory", sum(nzchar(m$test_files) & !m$named_in_inventory), "\n")
print(m[m$changed, c("fn", "status_v1", "status_v2", "lines")], row.names = FALSE)
cat("\nTest callers, not named in the inventory:\n")
print(m[nzchar(m$test_files) & !m$named_in_inventory, c("fn", "status_v2", "test_files")], row.names = FALSE)
