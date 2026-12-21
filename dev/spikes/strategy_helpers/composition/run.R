# From repository root with installed ledgr on R_LIBS. All databases live under tempdir().
args <- commandArgs(TRUE)
stopifnot(length(args) %in% 1:2, !file.exists(args[1]), dir.create(args[1]))
out <- normalizePath(args[1], winslash = "/")
root <- normalizePath("dev/spikes/strategy_helpers/composition", winslash = "/")
work <- tempfile("composition-")
stopifnot(dir.create(work))
empty <- file.path(work, "empty")
stopifnot(file.create(empty))
Sys.setenv(R_PROFILE_USER = empty, R_ENVIRON_USER = empty,
           R_PROFILE = empty, R_ENVIRON = empty)
for (who in c("author", "reader")) {
  here <- file.path(work, who)
  stopifnot(dir.create(here), file.copy(file.path(root, "session.R"), here))
  if (who == "author") {
    stopifnot(all(file.copy(file.path(root, c("inputs.R", "compose.R", "../research.R")), here)))
  } else {
    stopifnot(file.copy(file.path(work, "author", "study.duckdb"), file.path(here, "recipient.duckdb")))
  }
  wd <- setwd(here)
  rc <- system2(file.path(R.home("bin"), "Rscript"),
                c("--vanilla", "session.R", who, shQuote(out), if ("--gut" %in% args) "--gut"))
  setwd(wd)
  stopifnot(rc == 0L)
}
load_stage <- function(stage, suffix = "") readRDS(file.path(work, stage, paste0(stage, suffix, ".rds")))
a <- load_stage("author")
b <- load_stage("reader")
write.csv(rbind(load_stage("author", "-env"), load_stage("reader", "-env")),
          file.path(out, "environment.csv"), row.names = FALSE)
display <- do.call(rbind, a$texts)
# Only the display copy loses trailing spaces. Comparisons use untouched text.
display$text <- gsub(" +\n", "\n", display$text)
write.csv(display, file.path(out, "source.csv"), row.names = FALSE)
source(file.path(root, "compare.R"))
