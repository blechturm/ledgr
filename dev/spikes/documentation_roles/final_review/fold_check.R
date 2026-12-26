# Stage 8 probe: does pkgdown + Quarto keep a code-fold setup chunk readable and executed (D4)?
# Run with no arguments. The parent sets TMPDIR on E: and renders in a child so that R's
# tempdir and the scratch site share a drive (Quarto rejects a cross-drive temp path).
args <- commandArgs(trailingOnly = TRUE)
lib <- "E:/ledgr-tmp/r2-docs/run1/archive/lib"
.libPaths(c(lib, "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
out <- "C:/Users/maxth/ledgr-wt/r2-docs/dev/spikes/documentation_roles/final_review/fold_check.txt"
if (!length(args)) {
  base <- file.path("E:/ledgr-tmp/r2-docs/final-review", format(Sys.time(), "fold-%Y%m%d-%H%M%S"))
  dir.create(base, recursive = TRUE)
  Sys.setenv(TMPDIR = base, TMP = base, TEMP = base)
  script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)))
  status <- system2(file.path(R.home("bin"), "Rscript.exe"),
    c("--vanilla", shQuote(c(script, "child", base), type = "cmd")))
  quit(status = status)
}
base <- args[[2]]
cat("child tempdir:", tempdir(), "\n")
Sys.setenv(
  QUARTO_PATH = "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe",
  RSTUDIO_PANDOC = "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools",
  R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
  R_USER_CACHE_DIR = dirname(dirname(tools::R_user_dir("pkgdown", "cache"))),
  LOCALAPPDATA = file.path(base, "localappdata")
)
rows <- list()
for (fold in c("true", "false")) {
  site <- file.path(base, paste0("site-", fold))
  dir.create(file.path(site, "vignettes"), recursive = TRUE)
  writeLines(c("Package: ledgr", "Title: ledgr", "Version: 0.3.0",
    "Description: Scratch article render.", "License: MIT", "Encoding: UTF-8",
    "Author: Probe Author", "Maintainer: Probe Author <probe@example.org>"),
    file.path(site, "DESCRIPTION"))
  writeLines("template: { bootstrap: 5 }", file.path(site, "_pkgdown.yml"))
  writeLines(c("---", "title: Folded Setup", "format: html", "---", "",
    "```{r}", paste0("#| code-fold: ", fold), "library(ledgr)",
    "folded_setup_marker <- nrow(ledgr_demo_bars)", "```", "",
    "```{r}", "stopifnot(folded_setup_marker > 0L)", "cat('SETUP EXECUTED')", "```"),
    file.path(site, "vignettes", "folded-setup.qmd"))
  options(sass.cache = FALSE)
  setwd(site)
  pkgdown::build_articles(pkg = ".", quiet = TRUE)
  html <- xml2::read_html(file.path(site, "docs", "articles", "folded-setup.html"))
  details <- xml2::xml_find_all(html, "//details[contains(@class,'code-fold')]")
  folded_code <- xml2::xml_text(xml2::xml_find_all(html, "//details[contains(@class,'code-fold')]//pre"))
  any_code <- xml2::xml_text(xml2::xml_find_all(html, "//pre"))
  rows[[fold]] <- data.frame(code_fold = fold,
    pkgdown = as.character(packageVersion("pkgdown")),
    quarto = as.character(quarto::quarto_version()),
    details_elements = length(details),
    setup_inside_details = any(grepl("folded_setup_marker <-", folded_code, fixed = TRUE)),
    setup_code_in_page = any(grepl("folded_setup_marker <-", any_code, fixed = TRUE)),
    setup_executed = any(grepl("SETUP EXECUTED", any_code, fixed = TRUE)))
}
result <- do.call(rbind, rows)
write.csv(result, out, row.names = FALSE)
print(result)
