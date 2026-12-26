args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 1L, !length(args) || args[[1]] == "record")
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)))
folder <- dirname(script)
repo <- normalizePath(file.path(folder, "../../../.."))
worktree_git <- file.path(repo, ".git")
git_dir <- if (dir.exists(worktree_git)) worktree_git else
  sub("^gitdir: ", "", readLines(worktree_git, n = 1L))
scratch <- tempfile("synthesis-check-", tmpdir = "E:/ledgr-tmp/r2-docs/codex-synth")
dir.create(scratch, recursive = TRUE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch, LC_ALL = "C")
setwd(scratch)

package_status <- function() {
  result <- system2("git", c("--no-optional-locks",
    shQuote(c(paste0("--git-dir=", git_dir), paste0("--work-tree=", repo)), type = "cmd"),
    "status", "--porcelain", "--untracked-files=all", "--",
    "R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design"), stdout = TRUE)
  stopifnot(is.null(attr(result, "status")))
  result
}

run <- function(mode, variant = "") {
  name <- if (nzchar(variant)) paste(mode, variant, sep = "-") else mode
  output <- file.path(scratch, paste0(name, ".csv"))
  log <- file.path(scratch, paste0(name, ".log"))
  rscript <- file.path(R.home("bin"), "Rscript.exe")
  status <- system2(rscript,
    c("--vanilla", shQuote(c(file.path(folder, "probe.R"), mode, output, variant), type = "cmd")),
    stdout = log, stderr = log)
  if (status != 0L) stop(paste(readLines(log, warn = FALSE), collapse = "\n"))
  row <- read.csv(output, colClasses = "character", check.names = FALSE)
  stopifnot(nrow(row) == 1L)
  data.frame(probe = name, check = names(row), value = unlist(row, use.names = FALSE))
}

before <- package_status()
actual <- rbind(run("demo"), run("archive"), run("novig"), run("quarto"), run("quarto", "gut"))
stopifnot(identical(before, package_status()))
evidence <- file.path(folder, "evidence.csv")
if (length(args) && !file.exists(evidence)) {
  write.csv(actual, evidence, row.names = FALSE)
} else {
  expected <- read.csv(evidence, colClasses = "character")
  comparison <- all.equal(expected, actual)
  if (!isTRUE(comparison)) {
    diff <- merge(expected, actual, by = c("probe", "check"), all = TRUE,
      suffixes = c("_recorded", "_rerun"))
    print(diff[is.na(diff$value_recorded) | is.na(diff$value_rerun) |
      diff$value_recorded != diff$value_rerun, ])
    stop(paste(comparison, collapse = "\n"))
  }
  cat("Installed-package evidence matches.\n")
}
