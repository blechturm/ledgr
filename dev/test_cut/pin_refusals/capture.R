# Records the pin's refusals: runs each case of dev/test_cut/pin_refusals/<topic>.R
# on the installed pin engine (the old engine at 7f65733f) and saves its class
# chain and message, as tests/testthat/helper-shared-fixtures.R's
# ledgr_test_condition() makes them, to <out>/<topic>.rds, and writes the
# record's and the case file's sha256 to <topic>.digest.csv beside the case file; the
# extractor (tools/extract-pin-reference.R, pin_refusals()) checks both
# before it writes fixtures/<topic>/refusals.csv.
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
h <- new.env(parent = globalenv())
sys.source(file.path(repo, "tests", "testthat", "helper-shared-fixtures.R"), envir = h)
here <- file.path(repo, "dev", "test_cut", "pin_refusals")
cases_file <- file.path(here, paste0(topic, ".R"))
e <- new.env(parent = globalenv())
sys.source(cases_file, envir = e)
if (!is.list(e$cases) || is.null(names(e$cases)) || anyDuplicated(names(e$cases)) || !all(vapply(e$cases, is.function, logical(1)))) {
  stop(cases_file, " must define `cases`, a list of uniquely named functions", call. = FALSE)
}
rows <- lapply(names(e$cases), function(id) {
  r <- h$ledgr_test_condition(e$cases[[id]]())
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
                 file.path(here, paste0(topic, ".digest.csv")), row.names = FALSE)
print(record$records, right = FALSE)
cat(sprintf("recorded %d refusals of %s from the pin (%d accepted, class none) to %s\n",
            nrow(record$records), topic, sum(record$records$class == "none"), rds))
