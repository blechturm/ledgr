# From the repository root, with the same ledgr build available to R.
study_dir <- "dev/spikes/research_ux"
source(file.path(study_dir, "probe.R"))

package_status <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  result <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", paths),
                    stdout = TRUE)
  if (!is.null(attr(result, "status"))) stop("Could not check the package worktree.")
  result
}

check <- function(gut = FALSE) {
  before <- package_status()
  on.exit(stopifnot(identical(before, package_status())))
  scripts <- study_dir
  if (gut) {
    # Make the two leaver policies identical in a scratch copy of the experiment.
    scripts <- tempfile("persona-scripts-")
    dir.create(scripts)
    stopifnot(all(file.copy(file.path(study_dir, paste0(persona_names, ".R")),
                            scripts)))
    portfolio <- file.path(scripts, "portfolio.R")
    code <- readLines(portfolio, warn = FALSE)
    setting <- "index_leavers = params$leavers"
    stopifnot(sum(grepl(setting, code, fixed = TRUE)) == 1L)
    writeLines(sub(setting, 'index_leavers = "sell"', code, fixed = TRUE), portfolio)
  }
  output <- tempfile("persona-evidence-")
  run_personas(output, scripts)
  for (name in paste0(persona_names, ".csv")) {
    expected <- readLines(file.path(study_dir, "evidence", name))
    actual <- readLines(file.path(output, name))
    if (!identical(actual, expected)) {
      extra <- setdiff(actual, expected)
      stop("Evidence differs in ", name, "\n", paste(head(extra, 2L), collapse = "\n"))
    }
  }
  if (gut) stop("Gutted policy unexpectedly reproduced original evidence.")
  message("All ", length(persona_names), " persona CSVs match.")
}

check("--gut" %in% commandArgs(trailingOnly = TRUE))
