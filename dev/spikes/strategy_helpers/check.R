# Run from the repository root. --gut removes the masking helper in scratch.
study <- "dev/spikes/strategy_helpers"
source(file.path(study, "probe.R"))
guard <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  state <- system2("git", c("-C", shQuote(getwd()), "status", "--porcelain",
                           "--untracked-files=all", "--", paths), stdout = TRUE)
  if (length(state) || !is.null(attr(state, "status"))) stop("Package scope not clean.")
}
check <- function(gut) {
  guard()
  on.exit(guard())
  scripts <- study
  if (gut) {
    scripts <- tempfile("unmasked-")
    dir.create(scripts)
    stopifnot(file.copy(file.path(study, "research.R"), scripts))
    lines <- readLines(file.path(study, "session.R"))
    remove <- grepl("  weights <- function(x) 2 * x$weights", lines, fixed = TRUE)
    stopifnot(sum(remove) == 1L)
    writeLines(lines[!remove], file.path(scripts, "session.R"))
  }
  out <- run_probe(tempfile("observed-"), scripts)
  expected <- file.path(study, "evidence")
  files <- list.files(expected, pattern = "[.]csv$")
  stopifnot(length(files) > 0L, identical(files, list.files(out)))
  changed <- character()
  for (name in files) {
    old <- readLines(file.path(expected, name))
    new <- readLines(file.path(out, name))
    if (!identical(old, new)) {
      changed <- c(changed, name)
      message(name, "\n- ", paste(setdiff(old, new), collapse = "\n- "),
              "\n+ ", paste(setdiff(new, old), collapse = "\n+ "))
    }
  }
  if (length(changed)) stop("Observed evidence differs: ", paste(changed, collapse = ", "))
  if (gut) stop("Removing the masking helper unexpectedly preserved all rows.")
  message("Reproduced all helper evidence.")
}
check("--gut" %in% commandArgs(TRUE))
