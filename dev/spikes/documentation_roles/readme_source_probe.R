# Which ledgr does a checkout render execute? Knit README.Rmd from the
# repository root, as tools/check-readme-example.R does, with an installed
# archive first on the library path, then report where ledgr was loaded from.
#   Rscript readme_source_probe.R <repo> <lib> <evidence>
args <- commandArgs(trailingOnly = TRUE)
repo <- args[[1]]; lib <- args[[2]]; evidence <- args[[3]]
.libPaths(c(lib, "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
setwd(repo)
out <- tempfile(fileext = ".md")
knitr::knit("README.Rmd", output = out, quiet = TRUE, envir = new.env())
rendered <- readLines(out, warn = FALSE)
res <- data.frame(
  check = c("pkgload installed", "ledgr is a pkgload development package after knitting",
            "ledgr namespace path", "installed archive path",
            "fresh README.Rmd render contains system.file(\"doc\", package = \"ledgr\")",
            "committed README.md contains it"),
  value = c(requireNamespace("pkgload", quietly = TRUE),
            pkgload::is_dev_package("ledgr"),
            normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"),
            normalizePath(file.path(lib, "ledgr"), winslash = "/"),
            any(grepl('system.file("doc", package = "ledgr")', rendered, fixed = TRUE)),
            any(grepl('system.file("doc", package = "ledgr")', readLines("README.md", warn = FALSE), fixed = TRUE))))
utils::write.csv(res, file.path(evidence, "readme_source.csv"), row.names = FALSE)
