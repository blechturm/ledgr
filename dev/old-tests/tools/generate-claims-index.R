# Writes tests/claims-index.md, the generated claims index, from
# tests/claims.yml and the in-file claim declarations. Every test run refuses
# a stale index (ledgr_test_claims_index_stale); rerun this after changing a
# claim, a declaration, or the title or file of a claimed block.
#   Rscript --vanilla tools/generate-claims-index.R
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
root <- dirname(dirname(script))
source(file.path(root, "tests", "test-control-plane.R"), local = TRUE)
cat("wrote", ledgr_test_claims_index_write(root), "\n")
