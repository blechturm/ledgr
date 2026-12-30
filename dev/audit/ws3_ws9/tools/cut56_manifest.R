# Rscript --vanilla cut56_manifest.R <git-dir> <commit> <new-library> <new-record-dir> <protocol>
# Resolve, archive and install here: never attest an existing library with an asserted commit.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, !file.exists(a[[3L]]), !file.exists(a[[4L]]))
git <- function(...) {
  x <- system2("git", c(shQuote(paste0("--git-dir=", a[[1L]])), ...), stdout = TRUE)
  stopifnot(is.null(attr(x, "status")))
  x
}
build <- git("rev-parse", "--verify", shQuote(paste0(a[[2L]], "^{commit}")))[[1L]]
trees <- setNames(vapply(c("R", "src", "DESCRIPTION", "NAMESPACE"), function(p)
  git("rev-parse", shQuote(paste0(build, ":", p)))[[1L]], ""), c("R", "src", "DESCRIPTION", "NAMESPACE"))
dir.create(a[[4L]], recursive = TRUE)
archive <- file.path(a[[4L]], "source.zip")
git("archive", "--format=zip", "-o", shQuote(archive), build)
source <- file.path(a[[4L]], "source")
utils::unzip(archive, exdir = source)
dir.create(a[[3L]], recursive = TRUE)
status <- system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", "--no-docs", "--no-html",
  shQuote(paste0("--library=", a[[3L]])), shQuote(source)), timeout = 900L,
  stdout = file.path(a[[4L]], "install.out"), stderr = file.path(a[[4L]], "install.err"))
if (status != 0L) stop("Fresh installation failed or exceeded fifteen minutes; no manifest issued")
writeLines(build, file.path(a[[3L]], "SOURCE_COMMIT.txt"))
e <- new.env(); sys.source(file.path(a[[5L]], "workloads.R"), e)
manifest <- e$assembly_manifest(a[[3L]])
record <- data.frame(build = build, root = e$assembly_hash(unname(as.list(manifest))),
  format = "cut56-provision-v1", archive = digest::digest(archive, algo = "sha256", file = TRUE),
  R = trees[["R"]], src = trees[["src"]], DESCRIPTION = trees[["DESCRIPTION"]], NAMESPACE = trees[["NAMESPACE"]])
utils::write.csv(manifest, file.path(a[[4L]], "manifest.csv"), row.names = FALSE)
utils::write.csv(record, file.path(a[[4L]], "provision.csv"), row.names = FALSE)
cat("PROVISIONED", build, record$root, "\n")
