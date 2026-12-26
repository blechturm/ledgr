# Stage 8 probe: installed-guide counts, help route and site-only sources (D1, M6).
.libPaths(c("E:/ledgr-tmp/r2-docs/run1/archive/lib", "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
scratch <- file.path("E:/ledgr-tmp/r2-docs/final-review", format(Sys.time(), "archive-%Y%m%d-%H%M%S"))
dir.create(scratch, recursive = TRUE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch)
out <- "C:/Users/maxth/ledgr-wt/r2-docs/dev/spikes/documentation_roles/final_review/archive_routes.txt"
sink(out, split = TRUE)
root <- "E:/ledgr-tmp/r2-docs/run1"
for (arm in c("archive", "novig")) {
  lib <- file.path(root, arm, "lib")
  cat("==", arm, "lib exists:", dir.exists(file.path(lib, "ledgr")), "\n")
  if (!dir.exists(file.path(lib, "ledgr"))) next
  docs <- list.files(file.path(lib, "ledgr", "doc"))
  html <- grep("[.]html$", docs, value = TRUE)
  cat("installed doc html:", length(html), "\n")
  cat("site-only in doc:", any(grepl("who-ledgr-is-for|why-r", docs)), "\n")
  idx <- file.path(lib, "ledgr", "Meta", "vignette.rds")
  cat("vignette index rows:", if (file.exists(idx)) nrow(readRDS(idx)) else 0L, "\n")
  tb <- list.files(file.path(root, arm), pattern = "[.]tar[.]gz$", full.names = TRUE)
  cat("tarballs:", paste(basename(tb), collapse = ", "), "\n")
  for (t in tb) {
    contents <- utils::untar(t, list = TRUE, tar = "internal")
    cat("  articles/ sources in", basename(t), ":",
      paste(grep("vignettes/articles/.*[.]qmd$", contents, value = TRUE), collapse = ", "), "\n")
    cat("  inst/doc entries for site-only:", any(grepl("inst/doc/.*(who-ledgr-is-for|why-r)", contents)), "\n")
  }
}
rd <- tools::Rd_db(lib.loc = file.path(root, "archive", "lib"), package = "ledgr")
help <- paste(as.character(rd[["ledgr-package.Rd"]]), collapse = "")
cat("package help mentions build_vignettes or --build-vignettes:", grepl("build_vignettes|--build-vignettes", help), "\n")
cat("package help mentions release archive/tarball:", grepl("tar[.]gz|release archive", help), "\n")
cat("src directory in archive tarball (compiled code):",
  any(grepl("^ledgr/src/.*[.]cpp$", utils::untar(list.files(file.path(root, "archive"),
    pattern = "[.]tar[.]gz$", full.names = TRUE)[[1]], list = TRUE, tar = "internal"))), "\n")
sink()
