args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 1L)
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)))
rscript <- file.path(R.home("bin"), "Rscript.exe")
scratch <- tempfile("synthesis-", tmpdir = "E:/ledgr-tmp/r2-docs/codex-synth")
dir.create(scratch, recursive = TRUE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch)
setwd(scratch)

root <- "E:/ledgr-tmp/r2-docs/run1"
library_path <- file.path(root, "archive/lib")
deps <- "C:/Users/maxth/AppData/Local/R/win-library/4.6"
if (args[[1]] == "novig") library_path <- file.path(root, "novig/lib")
.libPaths(c(library_path, deps), include.site = FALSE)
library(ledgr)
stopifnot(normalizePath(find.package("ledgr")) ==
  normalizePath(file.path(library_path, "ledgr")))

if (args[[1]] == "receive") {
  received <- args[[2]]
  stopifnot(!file.exists(args[[3]]))
  read_bytes <- function(path) readBin(path, "raw", n = file.size(path))
  before <- read_bytes(received)
  snapshot <- ledgr_snapshot_open(received, verify = TRUE)
  bt <- ledgr_run_open(snapshot, "first_run")
  missed <- ledgr_run_explain(bt, "DEMO_01", ledgr_utc("2021-12-14"))
  decision <- ledgr_run_explain(bt, "DEMO_02", ledgr_utc("2018-01-26"))
  fills <- ledgr_results(bt, "fills")
  completion <- ledgr_run_completion(bt)
  fill_dates <- format(fills$ts_utc, "%Y-%m-%d", tz = "UTC")
  buy <- fills[fills$instrument_id == "DEMO_02" & fill_dates == "2018-01-29", ]
  close(bt)
  ledgr_snapshot_close(snapshot)
  result <- data.frame(
    fill_rows = nrow(fills), cash_refusals = completion$insufficient_cash_count,
    bought = buy$instrument_id,
    buy_decision = format(decision$ts_utc, "%Y-%m-%d", tz = "UTC"),
    buy_outcome = decision$execution_outcome,
    buy_time = format(buy$ts_utc, "%Y-%m-%d", tz = "UTC"),
    buy_side = buy$side, buy_quantity = buy$qty, buy_price = buy$price,
    missed = missed$instrument_id, missed_decision = format(missed$ts_utc, "%Y-%m-%d", tz = "UTC"),
    missed_target = missed$target_before_risk, missed_quantity = missed$quantity,
    missed_outcome = missed$execution_outcome, missed_reason = missed$execution_reason,
    missed_position = missed$resulting_position, completion = missed$completion_status,
    bytes_unchanged = identical(before, read_bytes(received))
  )
  write.csv(result, args[[4]], row.names = FALSE)
} else if (args[[1]] == "demo") {
  original <- file.path(scratch, "original.duckdb")
  snapshot <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = original)
  above_trend <- function(ctx, params) {
    trend <- ctx$sma_20
    if (!ledgr_passed_warmup(trend)) return(ctx$flat())
    targets <- ctx$flat()
    targets[ctx$close > trend] <- params$qty
    targets
  }
  experiment <- ledgr_experiment(snapshot, above_trend,
    features = list(ledgr_ind_sma(20)), opening = ledgr_opening(cash = 10000),
    cost_model = ledgr_cost_zero())
  bt <- ledgr_run(experiment, params = list(qty = 10), run_id = "first_run")
  close(bt)
  ledgr_snapshot_close(snapshot)
  received <- file.path(scratch, "received.duckdb")
  stopifnot(file.copy(original, received), unlink(original) == 0L)
  quit(status = system2(rscript, c("--vanilla",
    shQuote(c(script, "receive", received, original, args[[2]]), type = "cmd"))))
} else if (args[[1]] %in% c("archive", "novig")) {
  guides <- utils::vignette(package = "ledgr")$results
  paths <- vapply(c("quickstart", "experiment-store", "indicators", "ttr-indicators"),
    function(article) nzchar(system.file("doc", paste0(article, ".html"), package = "ledgr")),
    logical(1))
  rd <- tools::Rd_db("ledgr")
  help <- paste(as.character(rd[["ledgr-package.Rd"]]), collapse = "")
  tarball <- file.path(dirname(library_path), "ledgr_0.3.0.tar.gz")
  contents <- utils::untar(tarball, list = TRUE, tar = "internal")
  result <- data.frame(install = args[[1]], guides = nrow(guides), as.list(paths),
    help_archive_route = grepl("build_vignettes|--build-vignettes", help),
    site_source_in_tarball = "ledgr/vignettes/articles/who-ledgr-is-for.qmd" %in% contents)
  write.csv(result, args[[2]], row.names = FALSE)
} else if (args[[1]] == "quarto") {
  quit(status = system2(rscript,
    c("--vanilla", shQuote(c(script, "quarto-render", args[-1L]), type = "cmd"))))
} else if (args[[1]] == "quarto-render") {
  Sys.setenv(
    QUARTO_PATH = "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe",
    RSTUDIO_PANDOC = "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools",
    R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
    R_USER_CACHE_DIR = dirname(dirname(tools::R_user_dir("pkgdown", "cache"))),
    LOCALAPPDATA = file.path(scratch, "localappdata")
  )
  dir.create("vignettes")
  writeLines(c("Package: ledgr", "Title: ledgr", "Version: 0.3.0",
    "Description: Scratch article render.", "License: MIT", "Encoding: UTF-8",
    "Author: Probe Author", "Maintainer: Probe Author <probe@example.org>"),
    "DESCRIPTION")
  writeLines("template: { bootstrap: 5 }", "_pkgdown.yml")
  fold <- if (length(args) == 3L && args[[3]] == "gut") "#| code-fold: false" else "#| code-fold: true"
  writeLines(c("---", "title: Folded Setup", "format: html", "---", "",
    "```{r}", fold, "library(ledgr)",
    "stopifnot(normalizePath(find.package('ledgr')) ==",
    sprintf("  normalizePath('%s'))", file.path(library_path, "ledgr")),
    "folded_setup_marker <- nrow(ledgr_demo_bars)", "```", "",
    "```{r}", "stopifnot(folded_setup_marker > 0L)",
    "cat('SETUP EXECUTED')", "```"), "vignettes/folded-setup.qmd")
  options(sass.cache = FALSE)
  pkgdown::build_articles(pkg = ".")
  html <- xml2::read_html("docs/articles/folded-setup.html")
  folded_code <- xml2::xml_find_first(html, "//details[@class='code-fold']//pre")
  result <- data.frame(
    pkgdown = as.character(packageVersion("pkgdown")),
    quarto = as.character(quarto::quarto_version()),
    setup_folded = isTRUE(grepl("folded_setup_marker <-", xml2::xml_text(folded_code), fixed = TRUE)),
    setup_executed = "SETUP EXECUTED" %in% xml2::xml_text(xml2::xml_find_all(html, "//pre/code"))
  )
  write.csv(result, args[[2]], row.names = FALSE)
}
