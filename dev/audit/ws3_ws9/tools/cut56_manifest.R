# Rscript --vanilla cut56_manifest.R <git-dir> <commit> <new-library> <new-record-dir> <protocol>
# Resolve, archive and install here: never attest an existing library with an asserted commit.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, !file.exists(a[[3L]]), !file.exists(a[[4L]]))
git <- function(..., stdin = "") {
  x <- system2("git", c(shQuote(paste0("--git-dir=", a[[1L]])), ...), stdout = TRUE, stdin = stdin)
  stopifnot(is.null(attr(x, "status")))
  x
}
build <- git("rev-parse", "--verify", shQuote(paste0(a[[2L]], "^{commit}")))[[1L]]
trees <- setNames(vapply(c("R", "src", "DESCRIPTION", "NAMESPACE"), function(p)
  git("rev-parse", shQuote(paste0(build, ":", p)))[[1L]], ""), c("R", "src", "DESCRIPTION", "NAMESPACE"))
dir.create(a[[4L]], recursive = TRUE)
archive <- file.path(a[[4L]], "source.zip")
git("archive", "--format=zip", "-o", shQuote(archive), build)
expected <- git("ls-tree", "-r", "--name-only", build)
check_members <- function(files, stage) {
  missing <- setdiff(expected, files)
  added <- setdiff(files, expected)
  duplicate <- unique(files[duplicated(files)])
  problems <- c(paste0("missing: ", missing, recycle0 = TRUE),
    paste0("added: ", added, recycle0 = TRUE),
    paste0("duplicate: ", duplicate, recycle0 = TRUE))
  if (length(problems)) stop(stage, " differs from commit tree:\n",
    paste(problems, collapse = "\n"), call. = FALSE)
}
members <- utils::unzip(archive, list = TRUE)$Name
check_members(members[!endsWith(members, "/")], "archive")
source <- file.path(a[[4L]], "source")
utils::unzip(archive, exdir = source)
check_members(list.files(source, recursive = TRUE, all.files = TRUE), "extracted archive")

# Hash extracted bytes without Git filters, including same-length substitutions.
tree <- git("ls-tree", "-r", build)
stopifnot(identical(sub("^[^\t]*\t", "", tree), expected),
  all(grepl("^[0-7]+ blob [0-9a-f]+\t", tree)))
blobs <- sub("^[0-7]+ blob ([0-9a-f]+)\t.*$", "\\1", tree)
hash_files <- function(files) {
  paths <- tempfile("cut56-hash-paths-")
  on.exit(unlink(paths))
  writeLines(files, paths)
  hashes <- git("hash-object", "--no-filters", "--stdin-paths", stdin = paths)
  stopifnot(length(hashes) == length(files))
  hashes
}
files <- file.path(normalizePath(source, winslash = "/"), expected)
actual <- hash_files(files)
changed <- which(blobs != actual)
# Git can export CRLF on Windows. Test only that conversion on scratch copies.
if (length(changed)) {
  lf <- vapply(files[changed], function(path) {
    bytes <- readBin(path, "raw", n = file.size(path))
    crlf <- which(head(bytes, -1L) == as.raw(13L) & tail(bytes, -1L) == as.raw(10L))
    out <- tempfile("cut56-lf-")
    writeBin(if (length(crlf)) bytes[-crlf] else bytes, out)
    out
  }, "")
  actual[changed] <- hash_files(unname(lf))
  unlink(lf)
}
changed <- expected[blobs != actual]
if (length(changed)) stop("archive content differs from commit tree:\n",
  paste(changed, collapse = "\n"), call. = FALSE)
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
