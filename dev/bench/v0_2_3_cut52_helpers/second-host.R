# Run at the repository root with the installed candidate on R_LIBS.
# Exercise the exact published chunks in separate processes on this host.
article <- readLines("vignettes/experiment-store.qmd", encoding = "UTF-8")
chunk <- function(label) {
  start <- which(article == paste("#| label:", label))
  stopifnot(length(start) == 1L)
  end <- min(which(seq_along(article) > start & article == "```"))
  article[seq.int(start + 1L, end - 1L)]
}
box <- tempfile()
stopifnot(dir.create(box))
execute <- function(code) {
  path <- tempfile(fileext = ".R")
  writeLines(code, path)
  processx::run(file.path(R.home("bin"), "Rscript"), c("--vanilla", path), wd = box)
}
execute(c("library(ledgr)", chunk("closed-file-handoff"),
          "stopifnot(file.copy(copy, 'shared.duckdb'))"))
stopifnot(identical(list.files(box), "shared.duckdb"))
execute(c(chunk("second-host"),
          "stopifnot(evidence$hash_verified, !evidence$trust)"))
cat("Published sender and recipient chunks passed in fresh local processes.\n")
