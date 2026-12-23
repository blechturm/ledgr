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
sender <- execute(c("library(ledgr)", chunk("closed-file-handoff"),
          "stopifnot(dir.exists(folder))",
          "stopifnot(file.copy(copy, 'shared.duckdb'))",
          "cat('SENDER_DIR=', normalizePath(folder, winslash = '/'), sep = '')"))
path <- sub(".*SENDER_DIR=", "", sender$stdout)
stopifnot(grepl("SENDER_DIR=", sender$stdout), nzchar(path), !dir.exists(path))
stopifnot(identical(list.files(box), "shared.duckdb"))
recipient <- chunk("second-host")
end <- which(recipient == "close(original)")
stopifnot(length(end) == 1L)
execute(append(recipient, c(
  "fills <- ledgr_run_fills(original)",
  "why <- ledgr_run_explain(original, 'AAA')",
  "stopifnot(nrow(fills) == 1L, fills$price == 11,",
  "          'insufficient_cash' %in% why$execution_reason,",
  "          evidence$hash_verified, !evidence$trust)"
), after = end - 1L))
cat("Published sender and recipient chunks passed in fresh local processes.\n")
