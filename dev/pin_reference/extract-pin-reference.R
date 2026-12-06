# Extracts the fold-core reference values from the frozen records of the pin
# (7f65733f, the old engine) into <out>/<topic>/, a temporary directory the
# caller names. It loads no ledgr: the values are the pin's recorded outputs,
# never the code under test. It never writes into tests/: updating a fixture
# under tests/testthat/fixtures/ is a separate, reviewed value diff with its
# authority. Each topic's selection is dev/pin_reference/pin-reference/<topic>.R; it reads
# records only through the verified readers below, which check every source
# file and record against its committed digest. Every output of every
# selected topic is prepared before any is written, so a failing check
# writes nothing.
#
#   Rscript --vanilla dev/pin_reference/extract-pin-reference.R
#     --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live>
#     --out=<temporary directory> [--refusals=<pin-outcomes-7f65733f-refusals>] [--topic=<topic>]
#
# Selection, projection and canonical form: fixtures/<topic>/PROVENANCE.md.
args <- commandArgs(TRUE)
arg <- function(n, d = NULL) {
  v <- grep(paste0("^--", n, "="), args, value = TRUE)
  if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d
}
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
root <- dirname(dirname(dirname(script)))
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
base_out <- arg("out")
if (is.null(base_out) || !nzchar(base_out)) stop("--out=<temporary directory> is required", call. = FALSE)
if (path_is_under(base_out, file.path(root, "tests"))) {
  stop("--out must not be under tests/; a fixture update is a separate reviewed diff", call. = FALSE)
}
evidence <- file.path(root, "dev", "lean_core", "parity", "evidence")
records <- utils::read.csv(file.path(evidence, "ldg3282", "oracle_records.csv"), stringsAsFactors = FALSE)
tables <- utils::read.csv(file.path(evidence, "ldg3282", "oracle_tables.csv"), stringsAsFactors = FALSE)
sha <- function(x) digest::digest(x, algo = "sha256")
check <- function(ok, what) if (!isTRUE(ok)) stop("digest mismatch: ", what, call. = FALSE)
fmt <- function(x) ifelse(is.na(x), NA_character_, sprintf("%.17g", x))

# The verified readers. A gate table and a cut18 case are checked against
# oracle_tables.csv, their files against oracle_records.csv; the FIFO capture
# against the digest in evidence/ldg3292/README_o34.md.
read_pin <- local({
  cache <- list()
  function(rel) {
    if (is.null(cache[[rel]])) {
      f <- file.path(arg("pin"), rel)
      check(identical(digest::digest(file = f, algo = "sha256"), records$sha256[records$file == rel]), rel)
      cache[[rel]] <<- readRDS(f)
    }
    cache[[rel]]
  }
})
pin_gate_table <- function(workload, path, table, columns = NULL) {
  d <- read_pin(sprintf("gate/%s.rds", workload))[[path]][[table]]
  check(identical(sha(d), tables$sha256[tables$kind == "gate" & tables$key == workload & tables$path == path & tables$table == table]),
        paste(workload, path, table))
  if (!is.null(columns)) d <- d[, columns, drop = FALSE]
  attr(d, "a0_types") <- NULL
  d
}
pin_cut18_case <- function(key) {
  rec <- read_pin("cut18/cut18_pin.rds")[[key]]
  check(identical(sha(rec), tables$sha256[tables$kind == "cut18" & tables$path == key]), key)
  rec
}
pin_fifo <- local({
  fifo <- NULL
  function() {
    if (is.null(fifo)) {
      f <- file.path(arg("fifo"), "fifo_pin_live.rds")
      check(identical(digest::digest(file = f, algo = "sha256"),
                      "0ed2253bd3d9209fbcc8a180ab475d257597b991bb8e21fff9f87a5c0bcccf4b"), f)
      fifo <<- readRDS(f)
    }
    fifo
  }
})

# The pin's recorded refusals of a topic (dev/test_cut/pin_refusals/capture.R):
# the record file and the case file it ran (its text, line endings normalised)
# are checked against
# dev/test_cut/pin_refusals/<topic>.digest.csv.
pin_refusals <- function(topic) {
  here <- file.path(root, "dev", "test_cut", "pin_refusals")
  d <- utils::read.csv(file.path(here, paste0(topic, ".digest.csv")), stringsAsFactors = FALSE)
  f <- file.path(arg("refusals"), paste0(topic, ".rds"))
  check(identical(digest::digest(file = f, algo = "sha256"), d$rds_sha256), f)
  text <- sub("\r$", "", readLines(file.path(here, paste0(topic, ".R")), warn = FALSE, encoding = "UTF-8"))
  check(identical(digest::digest(paste(text, collapse = "\n"), algo = "sha256", serialize = FALSE), d$cases_sha256),
        paste0("dev/test_cut/pin_refusals/", topic, ".R (changed since its capture)"))
  rec <- readRDS(f)
  check(identical(rec$cases_sha256, d$cases_sha256) && identical(rec$topic, topic), f)
  rec$records
}

# Each topic file calls write(<data frame>, <file name>) for its outputs.
outputs <- list()
selections <- file.path(root, "dev", "pin_reference", "pin-reference")
topics <- sub("[.]R$", "", list.files(selections, "[.]R$"))
selected <- arg("topic", NULL)
if (!is.null(selected)) topics <- intersect(topics, selected)
if (!length(topics)) stop("no pin-reference topic selected", call. = FALSE)
for (topic in topics) {
  write <- function(d, name) outputs[[topic]][[name]] <<- d
  sys.source(file.path(selections, paste0(topic, ".R")), envir = environment())
}
# Reference text is UTF-8. A session that cannot represent it (a C locale)
# would write non-ASCII cells as <U+XXXX> escapes, so it writes nothing.
if (!isTRUE(l10n_info()[["UTF-8"]])) stop("the extractor needs a UTF-8 session; nothing was written", call. = FALSE)
for (topic in names(outputs)) {
  dir <- file.path(base_out, topic)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  for (name in names(outputs[[topic]])) utils::write.csv(outputs[[topic]][[name]], file.path(dir, name), row.names = FALSE, na = "NA", fileEncoding = "UTF-8")
  cat("wrote", length(outputs[[topic]]), "reference files to", dir, "\n")
}
