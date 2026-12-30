# Provisioning only: Rscript --vanilla cut56_manifest.R <library> <commit> <output.csv>
# Run against the trusted pinned install, before handing it to a workload.
# Keep the output outside the library, immutable with the provisioning record.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L, grepl("^[0-9a-f]{40}$", a[[2L]]), !file.exists(a[[3L]]))
package <- file.path(a[[1L]], "ledgr")
files <- sort(list.files(package, recursive = TRUE, all.files = TRUE), method = "radix")
files <- files[!dir.exists(file.path(package, files))]
stopifnot(all(c("R/ledgr", "R/ledgr.rdb", "R/ledgr.rdx") %in% files),
  any(grepl("[.]dll$", files)))
hash <- vapply(file.path(package, files), digest::digest, "", algo = "sha256", file = TRUE)
utils::write.csv(data.frame(build = a[[2L]], file = files, sha256 = unname(hash)),
  a[[3L]], row.names = FALSE)
