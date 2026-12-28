args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L, args %in% c("help", "sweep", "rebalance", "indicators"))
scratch <- "E:/ledgr-tmp/ws11b/analysis"
Sys.setenv(TMPDIR = file.path(scratch, "tmp"))
stopifnot(startsWith(normalizePath(tempdir(), winslash = "/"), Sys.getenv("TMPDIR")))
.libPaths(c("E:/ledgr-tmp/ws11b/lib", Sys.getenv("WS11B_R_USER_LIBRARY")))
library(ledgr)
stopifnot(packageVersion("ledgr") == "0.3.0",
          normalizePath(find.package("ledgr"), winslash = "/") == "E:/ledgr-tmp/ws11b/lib/ledgr")
options(width = 110, pillar.width = 110)
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
area <- dirname(script)
work <- tempfile(paste0(args, "-"), tmpdir = scratch)
dir.create(work)
out <- file.path(area, paste0(args, ".txt"))

if (args == "help") {
  topics <- c("ledgr_sweep", "ledgr_sweep_review", "ledgr_sweep_save", "ledgr_grid_named",
              "ledgr_run_explain", "ledgr_results", "summary.ledgr_backtest",
              "ledgr_target_rebalance", "ledgr_risk_max_weight", "ledgr_run_info", "ledgr_pulse_snapshot",
              "ledgr_indicator_list", "ledgr_ind_ttr_outputs", "ledgr_ind_ttr_warmup_rules",
              "ledgr_history_frame", "ledgr_history_info", "ledgr_pulse_features",
              "ledgr_pulse_wide", "ledgr_run_preparation")
  rd <- tools::Rd_db("ledgr")
  aliases <- lapply(rd, function(page) {
    is_alias <- vapply(page, function(node) identical(attr(node, "Rd_tag"), "\\alias"), logical(1))
    vapply(page[is_alias], function(node) node[[1L]], character(1))
  })
  pages <- lapply(topics, function(topic) {
    matching <- vapply(aliases, function(x) topic %in% x, logical(1))
    stopifnot(length(help(topic, package = "ledgr")) == 1L, sum(matching) == 1L)
    capture.output(tools::Rd2txt(rd[[which(matching)]], options = list(underline_titles = FALSE)))
  })
  names(pages) <- topics
  for (topic in topics) cat(paste0("\n==== ", topic, " ====\n"), pages[[topic]], sep = "\n")
} else {
  output <- capture.output(sys.source(file.path(area, paste0(args, ".R")), envir = environment()))
  writeLines(enc2utf8(output), out, useBytes = TRUE)
  cat(output, sep = "\n")
}
