# Build the pkgdown reference, articles and news of an already staged tree,
# without the home page (whose README install line trips downlit's pak link
# in this environment, also on the base tree). Usage:
#   Rscript site_parts.R <staged package dir>
stage <- commandArgs(TRUE)[[1]]
tmp <- file.path(dirname(stage), "parts-tmp")
dir.create(tmp, showWarnings = FALSE)
Sys.setenv(TMPDIR = tmp, TMP = tmp, TEMP = tmp,
           QUARTO_PATH = "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe",
           RSTUDIO_PANDOC = "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools",
           # The installed integration tree, for the reference pages and the
           # Quarto renders (separate R processes).
           R_LIBS = "E:/ledgr-tmp/c58/integration/lib;C:/Users/maxth/AppData/Local/R/win-library/4.6")
.libPaths(c("E:/ledgr-tmp/c58/integration/lib", "C:/Users/maxth/AppData/Local/R/win-library/4.6", .libPaths()))
unlink(file.path(stage, "src", c("*.o", "*.dll")))
run <- function(label, expr) {
  res <- tryCatch({ force(expr); "ok" }, error = function(e) paste("error:", conditionMessage(e)))
  cat(sprintf("PART %s: %s\n", label, res))
  res
}
pkg <- stage
run("init", pkgdown::init_site(pkg))
run("reference", pkgdown::build_reference(pkg, preview = FALSE, devel = FALSE))
run("articles", pkgdown::build_articles(pkg, preview = FALSE, quiet = FALSE))
run("news", pkgdown::build_news(pkg, preview = FALSE))
