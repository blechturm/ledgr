# Pilot fault check (LDG-3302): the product faults whose run-2 detectors were
# in the three old pilot files, each run against the new pilot files under
# the conditions run 2 used for it (fault_outcomes.csv: debug, bound), one
# fresh R process per fault and condition, plus the clean runs for those
# conditions. Writes the per-run CSVs and a summary under <out>.
#
#   Rscript pilot_faults.R <out dir>
repo <- "C:/Users/maxth/ledgr-wt/cut30-rebuild"
lib <- "C:/Users/maxth/ledgr-wt/run2-lib"
out <- commandArgs(TRUE)[[1L]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
old_files <- c("test-config-construction.R", "test-fold-accounting.R", "test-json-durable-bytes.R")
bbf <- read.csv(file.path(repo, "dev/test_cut/evidence/ldg3298/run2/block_by_fault.csv"), stringsAsFactors = FALSE)
faults <- sort(unique(unlist(strsplit(bbf$fault[bbf$file %in% old_files], ";", fixed = TRUE))))
oc <- read.csv(file.path(repo, "dev/test_cut/evidence/ldg3298/run2/fault_outcomes.csv"), stringsAsFactors = FALSE)
oc <- oc[oc$fault %in% faults, c("fault", "debug", "bound", "outcome", "kind")]
files <- file.path(out, "files.txt")
writeLines(old_files, files)  # the new files keep the old topic names
rscript <- file.path(R.home("bin"), "Rscript.exe")
run_one <- function(fault, debug, bound) {
  csv <- file.path(out, sprintf("%s_d%d_b%d.csv", fault, debug, bound))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = as.character(debug))
  log <- system2(rscript, c("--vanilla", shQuote(file.path(repo, "dev/test_cut/fault_run.R")),
    shQuote(paste0("--lib=", lib)), shQuote(paste0("--repo=", repo)), "--commit=063cc915",
    shQuote(paste0("--tests=", file.path(repo, "tests/testthat"))), shQuote(paste0("--files=", files)),
    shQuote(paste0("--sites=", file.path(repo, "dev/test_cut/evidence/ldg3294/sites.csv"))),
    paste0("--fault=", fault), paste0("--bound=", bound), shQuote(paste0("--out=", csv))), stdout = TRUE, stderr = TRUE)
  cat(tail(log, 1L), "\n")
  csv
}
conds <- unique(oc[c("debug", "bound")])
for (i in seq_len(nrow(conds))) run_one("clean", conds$debug[[i]], conds$bound[[i]])
for (i in seq_len(nrow(oc))) run_one(oc$fault[[i]], oc$debug[[i]], oc$bound[[i]])
rows <- list()
for (i in seq_len(nrow(oc))) {
  csv <- file.path(out, sprintf("%s_d%d_b%d.csv", oc$fault[[i]], oc$debug[[i]], oc$bound[[i]]))
  meta <- read.csv(sub("[.]csv$", "_meta.csv", csv), stringsAsFactors = FALSE)
  blk <- if (file.exists(csv)) read.csv(csv, stringsAsFactors = FALSE) else data.frame(status = character(), reached = logical(), kinds = character())
  failing <- blk[blk$status == "fail", , drop = FALSE]
  rows[[i]] <- data.frame(fault = oc$fault[[i]], kind = oc$kind[[i]], debug = oc$debug[[i]], bound = oc$bound[[i]],
    run2 = oc$outcome[[i]], status = meta$status, installed = meta$installed != "", reached = any(blk$reached | blk$setup_reached),
    failing_blocks = nrow(failing), assertion = any(grepl("assertion", failing$kinds)),
    first_failing = if (nrow(failing)) substr(paste(failing$title[[1L]], "|", failing$message[[1L]]), 1L, 220L) else "",
    stringsAsFactors = FALSE)
}
summary <- do.call(rbind, rows)
write.csv(summary, file.path(out, "summary.csv"), row.names = FALSE)
clean <- do.call(rbind, lapply(seq_len(nrow(conds)), function(i) {
  b <- read.csv(file.path(out, sprintf("clean_d%d_b%d.csv", conds$debug[[i]], conds$bound[[i]])), stringsAsFactors = FALSE)
  data.frame(debug = conds$debug[[i]], bound = conds$bound[[i]], blocks = nrow(b), failing = sum(b$status == "fail"),
             failing_titles = paste(b$title[b$status == "fail"], collapse = " / "))
}))
write.csv(clean, file.path(out, "clean.csv"), row.names = FALSE)
print(clean)
print(table(summary$kind, summary$failing_blocks > 0))
print(summary[summary$failing_blocks == 0, c("fault", "kind", "debug", "bound", "reached")])
