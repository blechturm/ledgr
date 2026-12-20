# Release-only provenance. The wrapper captures build.json before starting
# the child. Both the child and standalone checker validate it independently.
terminal_dir <- "dev/bench/v0_2_2_long_window_regression"
terminal_pin <- "evidence/terminal_release/expected.json"
terminal_sha <- function(path) digest::digest(file = path, algo = "sha256")
terminal_path <- function(path) normalizePath(path, winslash = "/", mustWork = TRUE)
terminal_git <- function(repo, ...) {
  value <- system2("git", c("-C", shQuote(repo), ...), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(value, "status"))) stop("Git check failed: ", paste(value, collapse = "\n"))
  value
}

terminal_inputs <- function(repo, script, built = FALSE) {
  if (!identical(script, file.path(repo, terminal_dir))) stop("Wrong terminal checkout")
  files <- c("run_release.R", "terminal_release.R", "helpers.R", "check_terminal_record.R",
             "terminal_build.R", terminal_pin)
  paths <- file.path(script, files)
  if (!identical(terminal_path(paths), paths)) stop("Unexpected terminal input path")
  inputs <- c(terminal_dir, "R", "src", "DESCRIPTION", "NAMESPACE")
  dirty <- terminal_git(repo, "status", "--porcelain", "-uno", "--", inputs)
  # No --exclude-standard: ignored binaries and coverage files count too.
  extras <- terminal_git(repo, "ls-files", "--others", "--", inputs)
  objects <- sub("[.]cpp$", ".o", terminal_git(repo, "ls-files", "--", shQuote("src/*.cpp")))
  dll <- paste0("src/ledgr", .Platform$dynlib.ext)
  allowed <- if (built) c(objects, dll) else character()
  if (length(dirty) || !setequal(extras, allowed)) {
    stop("Dirty or missing terminal inputs/build outputs: ",
         paste(c(dirty, setdiff(extras, allowed), setdiff(allowed, extras)), collapse = ", "))
  }
  list(repo = repo, commit = terminal_git(repo, "rev-parse", "HEAD"),
       version = read.dcf(file.path(repo, "DESCRIPTION"))[1L, "Version"][[1L]],
       library = file.path(repo, dll),
       outputs = setNames(lapply(file.path(repo, allowed), terminal_sha), allowed))
}

terminal_outside <- function(repo, path) {
  if (startsWith(tolower(paste0(path, "/")), tolower(paste0(repo, "/")))) {
    stop("Terminal output must be outside the checkout")
  }
}

terminal_build <- function(repo, script, out) {
  before <- terminal_inputs(repo, script)
  parent <- terminal_path(dirname(out))
  if (file.exists(out) || basename(out) %in% c("", ".", "..")) stop("Use a fresh output directory")
  terminal_outside(repo, parent)
  if (!dir.create(out)) stop("Cannot create output directory")
  lib <- tempfile("terminal-lib-")
  stopifnot(dir.create(lib))
  log <- file.path(out, "build.log")
  command <- c("CMD", "INSTALL", "--preclean", "-l", shQuote(lib), shQuote(repo))
  status <- system2(file.path(R.home("bin"), "R"), command, stdout = log, stderr = log)
  if (status != 0L) stop("Native build failed, see ", log)
  after <- terminal_inputs(repo, script, built = TRUE)
  stopifnot(identical(before$commit, after$commit))
  compiler <- grep("using C[+][+] compiler", readLines(log, warn = FALSE), value = TRUE)
  if (!length(compiler)) stop("Missing C++ compiler in build log")
  after$compiler <- compiler[[1L]]
  after$command <- paste(c("R", command), collapse = " ")
  jsonlite::write_json(after, file.path(out, "build.json"), auto_unbox = TRUE, pretty = TRUE)
}

terminal_verify_build <- function(repo, script, out) {
  terminal_outside(repo, terminal_path(out))
  current <- terminal_inputs(repo, script, built = TRUE)
  build <- jsonlite::read_json(file.path(out, "build.json"))
  if (!identical(build[names(current)], current) ||
      !is.character(build$compiler) || !is.character(build$command)) {
    stop("Checkout or native outputs differ from the build-time record")
  }
  build
}
