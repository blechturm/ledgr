args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 1L)

scratch <- tempfile("r2-response-", tmpdir = "E:/ledgr-tmp/r2-docs/codex")
dir.create(scratch, recursive = TRUE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch)
stopifnot(!file.exists(file.path(dirname(scratch), "DESCRIPTION")))
setwd(scratch)

archive <- "E:/ledgr-tmp/r2-docs/run1/archive/lib"
novig <- "E:/ledgr-tmp/r2-docs/run1/novig/lib"
deps <- "C:/Users/maxth/AppData/Local/R/win-library/4.6"
.libPaths(c(if (args[[1]] == "novig") novig else archive, deps), include.site = FALSE)
library(ledgr)
stopifnot(normalizePath(find.package("ledgr")) ==
  normalizePath(file.path(.libPaths()[1], "ledgr")))

if (args[[1]] == "receive") {
  received <- args[[2]]
  stopifnot(!file.exists(args[[3]]))
  before <- tools::md5sum(received)
  snap <- ledgr_snapshot_open(received, verify = TRUE)
  bt <- ledgr_run_open(snap, "rotation")
  why <- ledgr_run_explain(bt, "BBB", ledgr_utc("2025-01-06"))
  fills <- ledgr_results(bt, "fills")
  cat("requested_target", why$target_before_risk, "\n")
  cat("explanation_quantity", why$quantity, "\n")
  cat("resulting_position", why$resulting_position, "\n")
  cat("completion_status", why$completion_status, "\n")
  cat("received_fill", fills$instrument_id, fills$side, fills$qty, fills$price, "\n")
  report <- capture.output(saved <- summary(bt))
  cat("assignment_prints", length(report) > 0L, "\n")
  cat("summary_has_what", "what" %in% names(formals(getS3method("summary", "ledgr_backtest"))), "\n")
  claim <- function(reason, fill_qty) {
    nrow(why) == 1L && identical(why$execution_reason, reason) &&
      nrow(fills) == 1L && fills$instrument_id == "AAA" && fills$side == "SELL" &&
      fills$qty == fill_qty && fills$price == 10
  }
  cat("received_claim", claim("insufficient_cash", 10), "\n")
  cat("wrong_reason", claim("no_price", 10), "\n")
  cat("wrong_fill", claim("insufficient_cash", 9), "\n")
  close(bt)
  ledgr_snapshot_close(snap)
  cat("received_bytes_unchanged", identical(before, tools::md5sum(received)), "\n")
} else if (args[[1]] %in% c("archive", "novig")) {
  cat("installed_version", as.character(packageVersion("ledgr")), "\n")
  guides <- utils::vignette(package = "ledgr")$results
  cat("installed_guides", nrow(guides), "\n")
  for (topic in c("quickstart", "strategy-authoring-tools", "indicators", "ttr-indicators", "walk-forward")) {
    listed <- topic %in% guides[, "Item"]
    html <- nzchar(system.file("doc", paste0(topic, ".html"), package = "ledgr"))
    cat(topic, listed, html, "\n")
  }
  rd <- tools::Rd_db("ledgr")
  package_help <- paste(as.character(rd[["ledgr-package.Rd"]]), collapse = "")
  cat("package_help_build_directions", grepl("build_vignettes|--build-vignettes", package_help), "\n")
  arm <- if (args[[1]] == "novig") novig else archive
  tarball <- file.path(dirname(arm), "ledgr_0.3.0.tar.gz")
  contents <- utils::untar(tarball, list = TRUE, tar = "internal")
  cat("tarball_site_only_source",
      "ledgr/vignettes/articles/who-ledgr-is-for.qmd" %in% contents, "\n")
} else if (args[[1]] == "readme") {
  repo <- args[[2]]
  stopifnot(file.copy(file.path(repo, "README.Rmd"), "README.Rmd"))
  knitr::knit("README.Rmd", output = "README.md", quiet = TRUE, envir = new.env())
  discovery <- 'system.file("doc", package = "ledgr")'
  cat("knit_has_discovery", any(grepl(discovery, readLines("README.md"), fixed = TRUE)), "\n")
  cat("tracked_render_has_discovery",
      any(grepl(discovery, readLines(file.path(repo, "README.md")), fixed = TRUE)), "\n")
} else if (args[[1]] == "handoff") {
  seed_probe <- file.path(args[[2]], "dev/spikes/documentation_roles/probe.R")
  fixture <- new.env()
  # Reuse the published synthetic authoring inputs and public calls only.
  eval(parse(text = readLines(seed_probe)[111:130]), envir = fixture)
  original <- file.path(scratch, "original.duckdb")
  authored <- fixture$make_run(original)
  close(authored$bt)
  ledgr_snapshot_close(authored$s)
  received <- file.path(scratch, "received.duckdb")
  stopifnot(file.copy(original, received), unlink(original) == 0L)
  cat("closed_store_bytes", file.size(received), "\n")
  cat("readonly_attribute_set", Sys.chmod(received, "0444"), "\n")
  result <- tryCatch(ledgr_snapshot_open(received, verify = TRUE), error = identity)
  cat("readonly_open_class", class(result)[1], "\n")
  if (!inherits(result, "error")) ledgr_snapshot_close(result)
  stopifnot(Sys.chmod(received, "0666"))
  script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
  rscript <- file.path(R.home("bin"), "Rscript.exe")
  status <- system2(rscript, c("--vanilla", shQuote(c(script, "receive", received, original), type = "cmd")))
  if (status != 0L) quit(status = status)
} else {
  stop("Unknown probe mode")
}
