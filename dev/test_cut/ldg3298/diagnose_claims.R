# Report every claims-view problem of a tree at once (the generator stops at the first).
#   Rscript diagnose_claims.R <root>
root <- commandArgs(TRUE)[[1L]]
env <- new.env()
sys.source(file.path(root, "tests", "test-control-plane.R"), envir = env)
files <- list.files(file.path(root, "tests", "testthat"), "^test.*[.][rR]$", full.names = TRUE)
scan <- list()
for (f in files) {
  r <- tryCatch(env$ledgr_test_scan_file(f), error = function(e) { cat("SCAN", basename(f), ":", conditionMessage(e), "\n"); NULL })
  if (!is.null(r) && nrow(r)) scan[[length(scan) + 1L]] <- r
}
pf <- do.call(rbind, scan)
d <- pf$block_id[!is.na(pf$block_id) & duplicated(pf$block_id)]
for (id in unique(d)) cat("DUPLICATE", id, ":", paste(pf$file[pf$block_id %in% id], collapse = ", "), "\n")
cl <- yaml::read_yaml(file.path(root, "tests", "claims.yml"))$claims
ids <- vapply(cl, `[[`, "", "id")
for (x in ids[duplicated(ids)]) cat("DUPLICATE CLAIM", x, "\n")
decl <- pf[!is.na(pf$claim), ]
for (k in which(!decl$claim %in% ids)) cat("UNDEFINED", decl$claim[[k]], "declared by", decl$block_id[[k]], "in", decl$file[[k]], "\n")
listed <- do.call(rbind, lapply(cl, function(z) { b <- unlist(z$detecting_blocks); if (length(b)) data.frame(id = z$id, b = b) else NULL }))
for (k in which(listed$b %in% decl$block_id)) cat("CONFLICT", listed$id[[k]], "lists", listed$b[[k]], "which declares", decl$claim[match(listed$b[[k]], decl$block_id)], "\n")
all_b <- pf$block_id[!is.na(pf$block_id)]
for (k in which(!listed$b %in% all_b)) cat("UNRESOLVED", listed$id[[k]], "lists missing", listed$b[[k]], "\n")
for (z in cl) {
  bl <- unique(c(unlist(z$detecting_blocks), decl$block_id[decl$claim == z$id]))
  if (!length(bl)) { cat("NO_DETECTOR", z$id, "\n"); next }
  pr <- unique(pf$profile[match(bl, pf$block_id)])
  pr <- pr[!is.na(pr)]
  if (length(pr) && !identical(pr, z$promised_profile)) cat("PROFILE", z$id, "promised", z$promised_profile, "blocks", paste(pr, collapse = "/"), "\n")
  src <- z$source
  if (startsWith(src, "contracts.md#")) {
    off <- decl$block_id[decl$claim == z$id & decl$rule != sub("^contracts[.]md#", "", src)]
    if (length(off)) cat("OFF_RULE", z$id, "source", src, "blocks", paste(off, collapse = ","), "\n")
  }
}
cat("blocks", nrow(pf), "declared", nrow(decl), "claims", length(cl), "\n")
