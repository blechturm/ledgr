# Close-review finding 5 witness, directory-only. Takes the `root <-`
# assignment from run_floor_checks.R (patched worktree and branch HEAD),
# evaluates it with a relative --root, then repeats the runner's directory
# changes: setwd(root) once before the steps, then setwd(root) again around
# each step. No step runs.
#
# Usage: Rscript close_review_floor_root.R <worktree> <relative root> <start directory>
# The relative root is read from the start directory, as a caller's shell
# would.

args <- commandArgs(TRUE)
repo <- normalizePath(args[[1L]], winslash = "/")
relative <- args[[2L]]
start <- normalizePath(args[[3L]], winslash = "/", mustWork = TRUE)
runner <- "dev/bench/v0_2_3_install_floor/run_floor_checks.R"
root_expr <- function(exprs) {
  hit <- Filter(function(e) is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("root")),
                as.list(exprs))
  stopifnot(length(hit) == 1L)
  hit[[1L]]
}
probe <- function(label, exprs) {
  setwd(start)
  env <- new.env()
  env$here <- file.path(repo, "dev/bench/v0_2_3_install_floor")
  env$value_arg <- function(name, default = NULL) if (identical(name, "root")) relative else default
  result <- tryCatch({
    eval(root_expr(exprs), env)
    setwd(env$root)
    first <- normalizePath(getwd(), winslash = "/")
    setwd(env$root)
    second <- normalizePath(getwd(), winslash = "/")
    sprintf("root = %s; after first setwd %s; after second setwd %s; both equal the checkout: %s",
            env$root, first, second, identical(first, repo) && identical(second, repo))
  }, error = function(e) paste("error:", conditionMessage(e)))
  setwd(start)
  cat(label, ": ", result, "\n", sep = "")
  result
}
cat("start directory: ", normalizePath(start, winslash = "/"), "; --root=", relative, "\n", sep = "")
old <- probe("HEAD", parse(text = system2("git", c("-C", repo, "show", paste0("HEAD:", runner)), stdout = TRUE)))
new <- probe("patched", parse(file.path(repo, runner)))
ok <- grepl("both equal the checkout: TRUE", new, fixed = TRUE)
cat(if (ok) "FLOOR_ROOT_OK" else "FLOOR_ROOT_FAIL", "\n")
quit(save = "no", status = if (ok) 0L else 1L)
