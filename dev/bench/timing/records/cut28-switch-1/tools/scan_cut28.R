# LDG-3292 item 9 step 5: the hot-path scan on the switched R/ without --write.
# Pass 1: scan.R exactly as committed (its roots; roots missing from R/ drop out).
# Pass 2: the same walk with the switched fold's per-pulse closures added as roots
#         (ledgr_fold_envelope_plain/p1_value ... e_advance), since the old
#         ledgr_fold_stage_* roots no longer exist.
# Usage: Rscript scan_cut28.R <repo root> <out dir>
a <- commandArgs(trailingOnly = TRUE)
root <- normalizePath(a[[1]], winslash = "/"); out <- a[[2]]
e <- new.env()
sys.source(file.path(root, "dev/bench/v0_2_3_hot_path_scan/scan.R"), envir = e)
keys <- names(e$ledgr_hot_path_functions(root)$functions)
old_roots <- e$ledgr_hot_path_roots(keys)
cat("committed roots present:", sum(old_roots %in% keys), "of", length(old_roots), "\n")
cat("committed roots missing:", paste(setdiff(old_roots, keys), collapse = ", "), "\n")
s1 <- e$ledgr_hot_path_scan(root)
fold_roots <- paste0("ledgr_fold_envelope_plain/", c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance"))
cat("fold roots present:", paste(intersect(fold_roots, keys), collapse = ", "), "\n")
committed <- e$ledgr_hot_path_roots
e$ledgr_hot_path_roots <- function(keys) c(committed(keys), fold_roots)
s2 <- e$ledgr_hot_path_scan(root)
s1$pass <- "committed_roots"; s2$pass <- "with_fold_roots"
res <- rbind(s1, s2)
utils::write.csv(res, file.path(out, "scan_cut28.csv"), row.names = FALSE, fileEncoding = "UTF-8", eol = "\n")
base <- utils::read.csv(file.path(root, "dev/bench/v0_2_3_hot_path_scan/scan.csv"), stringsAsFactors = FALSE)
for (s in list(s1, s2)) {
  cat(sprintf("\n%s: %d rows, %d calls (baseline %d rows, %d calls)\n", s$pass[1], nrow(s), sum(s$count), nrow(base), sum(base$count)))
  d <- e$ledgr_hot_path_diff(s, base)
  cat(sprintf("  changed rows vs baseline: %d\n", length(d)))
}
cat("\nwith_fold_roots rows:\n")
print(s2[, c("node", "call", "count")], row.names = FALSE)
