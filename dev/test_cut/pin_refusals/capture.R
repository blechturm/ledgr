# Records the pin's refusals: runs each case of dev/test_cut/pin_refusals/<topic>.R
# on the installed pin engine (the old engine at 7f65733f) and saves its class
# chain (joined by "/") and message (session temporary directory replaced by
# <tmp>; class "none" and a missing message when the pin accepts the case) to
# <out>/<topic>.rds, and writes the record's and the case file's sha256 as a
# proposed <out>/<topic>.digest.csv. <out> is a temporary directory; nothing is
# written beside the tracked case file or under tests/. Adopting a new record
# means reviewing its values and replacing the tracked
# dev/test_cut/pin_refusals/<topic>.digest.csv by hand; the extractor
# (dev/pin_reference/extract-pin-reference.R, pin_refusals()) checks the
# tracked digest before it uses a record.
#
# A case file defines `cases`, a named list of functions of no arguments, each
# building its own input (temporary files under tempdir()) and calling the
# public API that refuses. A case the pin accepts is recorded as class
# "none": the pin gives no literal for it.
#
#   Rscript --vanilla capture.R --pin-lib=<pin-lib-7f65733f> --repo=<worktree> --topic=<topic> --out=<dir>
#   (from a directory outside the worktree)
args <- commandArgs(TRUE)
arg <- function(n) { v <- grep(paste0("^--", n, "="), args, value = TRUE); if (!length(v)) stop("--", n, " is required", call. = FALSE); sub(paste0("^--", n, "="), "", v[[1L]]) }
pin_lib <- normalizePath(arg("pin-lib"), winslash = "/"); repo <- normalizePath(arg("repo"), winslash = "/")
topic <- arg("topic"); out <- arg("out")
# An output directory must lie outside the protected trees. Paths are compared
# after resolving the longest existing ancestor (so relative and differently
# cased spellings of a directory agree) and, on Windows, case-insensitively.
canonical_path <- function(p) {
  repeat {
    p <- normalizePath(p, winslash = "/", mustWork = FALSE)
    rest <- character()
    while (!file.exists(p) && !identical(dirname(p), p)) {
      rest <- c(basename(p), rest)
      p <- dirname(p)
    }
    p <- sub("/+$", "", normalizePath(p, winslash = "/", mustWork = FALSE))
    rest <- rest[rest != "."]
    # A ".." in the missing part cancels the missing name before it (a missing
    # name is not a link), or climbs from the resolved existing ancestor; then
    # the path is resolved again.
    i <- match("..", rest)
    if (is.na(i)) break
    base <- if (i > 1L) p else dirname(p)
    p <- paste(c(base, rest[seq_len(max(i - 2L, 0L))], rest[-seq_len(i)]), collapse = "/")
  }
  out <- paste(c(p, rest), collapse = "/")
  if (identical(.Platform$OS.type, "windows")) tolower(out) else out
}
path_is_under <- function(path, dir) {
  a <- canonical_path(path)
  b <- canonical_path(dir)
  identical(a, b) || startsWith(a, paste0(b, "/"))
}
for (forbidden in file.path(repo, c("tests", "dev/test_cut/pin_refusals"))) {
  if (path_is_under(out, forbidden)) {
    stop("--out must be a temporary directory, not under ", forbidden, call. = FALSE)
  }
}
if (!isTRUE(l10n_info()[["UTF-8"]])) stop("the capture needs a UTF-8 session", call. = FALSE)
.libPaths(c(pin_lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns_path <- normalizePath(dirname(getNamespaceInfo("ledgr", "path")), winslash = "/")
if (!identical(ns_path, pin_lib)) stop("ledgr did not load from the pin library: ", ns_path, call. = FALSE)
built <- utils::packageDescription("ledgr", lib.loc = pin_lib)[["Built"]]

# The case file's digest is over its text with line endings normalised, so a
# checkout writing CRLF and one writing LF agree.
case_digest <- function(f) {
  text <- sub("\r$", "", readLines(f, warn = FALSE, encoding = "UTF-8"))
  digest::digest(paste(text, collapse = "\n"), algo = "sha256", serialize = FALSE)
}
# A refusal as recorded: the class chain and the message with the session's
# temporary directory masked, or class "none" when the call returns.
condition_record <- function(expr) {
  e <- tryCatch({
    force(expr)
    NULL
  }, error = identity)
  if (is.null(e)) return(c(class = "none", message = NA_character_))
  msg <- conditionMessage(e)
  for (t in unique(c(normalizePath(tempdir(), winslash = "/"), normalizePath(tempdir(), winslash = "\\"), tempdir()))) {
    msg <- gsub(t, "<tmp>", msg, fixed = TRUE)
  }
  c(class = paste(class(e), collapse = "/"), message = msg)
}
here <- file.path(repo, "dev", "test_cut", "pin_refusals")
cases_file <- file.path(here, paste0(topic, ".R"))
e <- new.env(parent = globalenv())
sys.source(cases_file, envir = e)
if (!is.list(e$cases) || is.null(names(e$cases)) || anyDuplicated(names(e$cases)) || !all(vapply(e$cases, is.function, logical(1)))) {
  stop(cases_file, " must define `cases`, a list of uniquely named functions", call. = FALSE)
}
rows <- lapply(names(e$cases), function(id) {
  r <- condition_record(e$cases[[id]]())
  data.frame(id = id, class = r[["class"]], message = r[["message"]], stringsAsFactors = FALSE)
})
record <- list(pin = "7f65733f", built = built, topic = topic,
               cases_sha256 = case_digest(cases_file),
               records = do.call(rbind, rows))
dir.create(out, recursive = TRUE, showWarnings = FALSE)
rds <- file.path(out, paste0(topic, ".rds"))
saveRDS(record, rds)
utils::write.csv(data.frame(topic = topic, rds_sha256 = digest::digest(file = rds, algo = "sha256"),
                            cases_sha256 = record$cases_sha256),
                 file.path(out, paste0(topic, ".digest.csv")), row.names = FALSE)
print(record$records, right = FALSE)
cat(sprintf("recorded %d refusals of %s from the pin (%d accepted, class none) to %s\n",
            nrow(record$records), topic, sum(record$records$class == "none"), rds))
