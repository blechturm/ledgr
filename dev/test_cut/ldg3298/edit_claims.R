# Integrator's claims.yml reconciliation after composing the bundles (LDG-3298).
#   Rscript edit_claims.R <claims.yml>
p <- commandArgs(TRUE)[[1L]]
x <- readLines(p, warn = FALSE, encoding = "UTF-8")
start <- grep("^  - id: ", x); ends <- c(start[-1L] - 1L, length(x))
id_at <- sub('^  - id: "([^"]+)".*$', "\\1", x[start])
span <- function(id) { k <- match(id, id_at); if (is.na(k)) stop("no claim ", id); s <- start[[k]]; e <- ends[[k]]
  while (e > s && grepl("^\\s*#", x[[e]])) e <- e - 1L; s:e }
drop <- c("LCL-1441", "LCL-1442", "LCL-1443", "LCL-1444", "LCL-1445", "LCL-1446",  # N1 placeholders of dropped duplicate transfers
          "LCL-0014",                                                              # suspended until WS14 (LDG-3295 claims disposition)
          "LCL-0027", "LCL-0215", "LCL-0547",                                      # absorbed (ledgers F5, F5, N3)
          "LCL-0043", "LCL-0051", "LCL-0044", "LCL-0058",                          # re-registered to LTB-0169 / LTB-0137: absorbed into LCL-0169 / LCL-0278
          "LCL-0072", "LCL-0234")                                                  # absorbed into LCL-1311 / LCL-0262
grow <- list(
  "LCL-0169" = ", including a durable interruption after a DISPOSITION, which resumes exactly once and reopens with the uninterrupted evidence",
  "LCL-0278" = ", including a memory candidate failing after a DISPOSITION, which retains no result artifact and does not harm its sibling",
  "LCL-1311" = "; this low-level reconstruction rebuilds the persisted derived artifacts")
for (id in names(grow)) {
  i <- span(id); j <- i[grepl("^    scope: ", x[i])]
  x[j] <- sub('"$', paste0(grow[[id]], '"'), x[j])
}
rm_lines <- unlist(lapply(drop, span))
x <- x[-rm_lines]
writeBin(charToRaw(enc2utf8(paste0(paste(x, collapse = "\n"), "\n"))), p)
cat("dropped", length(drop), "claims; grew", length(grow), "scopes\n")
