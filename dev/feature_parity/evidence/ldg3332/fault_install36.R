# Cut 36 scratch faults (LDG-3332, acceptance 1): installs a scratch copy of
# the candidate with one wrong line, never committed.
#   Rscript fault_install36.R <repo> <commit> <library dir> <state|carry|carry_source|carry_neutral>
# state: the fact reader keeps the first-known segment at a cell where a
#        later-known one should overwrite it.
# carry: the last-barrier index ignores the terminal mask. This changes
#        direct-mask results; the tested real-caller outputs stay equal.
# carry_source: the source index is built from every expected cell, observed
#        or not, so a missing cell is its own source.
# carry_neutral: the source index is built from every observed cell. Tried
#        first as the carry fault; it is not one: an observed cell that is
#        not admissible is itself a barrier, so the crossed-barrier rule
#        clears the same sources either way. Kept as a negative result.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 4L, a[[4L]] %in% c("state", "carry", "carry_source", "carry_neutral"))
repo <- a[[1L]]; sha <- a[[2L]]; lib <- a[[3L]]; fault <- a[[4L]]
if (file.exists(file.path(lib, "ledgr"))) stop("library already holds ledgr: ", lib)
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
tmp <- tempfile("fault_")
dir.create(tmp)
zip <- file.path(tmp, "tree.zip")
stopifnot(system2("git", c("-C", shQuote(repo), "archive", "--format=zip", "-o", shQuote(zip), sha)) == 0L)
utils::unzip(zip, exdir = file.path(tmp, "src"))
edit <- function(file, old, new) {
  f <- file.path(tmp, "src", "R", file)
  x <- readLines(f)
  at <- which(x == old)
  stopifnot(length(at) == 1L)
  x[[at]] <- new
  writeLines(x, f)
}
if (fault == "state") {
  edit("history-substrate.R", "      state[j, hit] <- segments$state[[row]]",
       "      state[j, hit & is.na(state[j, ])] <- segments$state[[row]]")
} else if (fault == "carry") {
  edit("history-treatment.R",
       "    last_barrier <- as.integer(collapse::na_locf(replace(seq_len(n), !barrier, NA_integer_)))",
       "    last_barrier <- as.integer(collapse::na_locf(replace(seq_len(n), expected, NA_integer_)))")
} else if (fault == "carry_source") {
  edit("history-treatment.R",
       "    source <- as.integer(collapse::na_locf(replace(seq_len(n), !admissible_observation, NA_integer_)))",
       "    source <- as.integer(collapse::na_locf(replace(seq_len(n), !expected, NA_integer_)))")
} else {
  edit("history-treatment.R",
       "    source <- as.integer(collapse::na_locf(replace(seq_len(n), !admissible_observation, NA_integer_)))",
       "    source <- as.integer(collapse::na_locf(replace(seq_len(n), !observed, NA_integer_)))")
}
log <- file.path(lib, "install.log")
status <- system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", "--no-docs", "--no-html",
  paste0("--library=", shQuote(lib)), shQuote(file.path(tmp, "src"))), stdout = log, stderr = log)
if (!identical(as.integer(status), 0L)) stop("R CMD INSTALL failed; see ", log)
writeLines(paste(sha, "plus scratch fault", fault), file.path(lib, "timing_arm.txt"))
cat("FAULT_INSTALLED", fault, normalizePath(lib, winslash = "/"), "\n")
