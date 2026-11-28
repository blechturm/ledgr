# LDG-3286 supplement: subjects the census3286.R patterns do not cover.
# Runs census3286.R's unit and transitive-helper logic with extra families:
# - runner_null: calls of the private runner wrappers (ledgr_run_config,
#   ledgr_run_fold) with no history_substrate argument (holistic A H4, B H7);
# - substrate_frame: direct calls of the substrate constructor with a bar
#   data frame (B H7: the replaced ledgr_history_substrate_bar_matrices takes
#   only hydrated bars);
# - lot_applied: mocks or calls of ledgr_lot_applied, whose kernel call
#   becomes debug-only (addendum 1 rule 8, the merged kernel);
# - spec_fields: the execution-spec fields A H6 drops.
#   Rscript gap_census.R <census3286.R> <tree> <evidence> <out dir>
a <- commandArgs(TRUE)
src <- readLines(a[[1L]])
tree <- a[[2L]]; ev <- a[[3L]]; out <- a[[4L]]
fam_start <- grep("^fam <- list\\(", src)
fam_end <- fam_start + which(src[(fam_start + 1L):length(src)] == ")")[[1L]]
extra <- c(
  "fam <- list(",
  "  runner_null = \"(?<![A-Za-z0-9_.])(ledgr_run_config|ledgr_run_fold)\\\\(\",",
  "  substrate_frame = \"(?<![A-Za-z0-9_.])ledgr_history_substrate\\\\(\",",
  "  lot_applied = \"ledgr_lot_applied\",",
  "  spec_fields = \"id_to_idx|start_idx|spec_version|decision_pulse_count|scheduled_skip_count|final_execution_posix|strategy_is_functional\"",
  ")")
src <- c(src[seq_len(fam_start - 1L)], extra, src[(fam_end + 1L):length(src)])
src <- sub("file.path(out, \"census.csv\")", "file.path(out, \"gap_census.csv\")", src, fixed = TRUE)
tmp <- file.path(out, "gap_census_run.R")
writeLines(src, tmp)
system2(file.path(R.home("bin"), "Rscript.exe"), c(shQuote(tmp), paste0("--tree=", tree), paste0("--evidence=", ev), paste0("--out=", out)))
