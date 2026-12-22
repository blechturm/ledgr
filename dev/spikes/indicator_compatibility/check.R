# Run from the repository root. Compare measured columns only, by backend and name.
scope <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(args) {
    result <- system2("git", c(args, "--", paths), stdout = TRUE)
    if (!is.null(attr(result, "status"))) stop("Cannot check package scope")
    result
  }
  list(git(c("diff", "--no-ext-diff", "--binary", "HEAD")),
       git(c("ls-files", "--others", "--exclude-standard")))
}

read_rows <- function(path) {
  read.csv(path, colClasses = "character", na.strings = character(), check.names = FALSE)
}

check <- function() {
  topic <- normalizePath("dev/spikes/indicator_compatibility", mustWork = TRUE)
  before <- scope()
  root <- getwd()
  tmp <- tempfile("indicator-probe-")
  dir.create(tmp)
  on.exit({
    setwd(root)
    unlink(tmp, recursive = TRUE)
    if (!identical(scope(), before)) stop("Package scope changed during the probe")
  })
  setwd(tmp)
  run <- function(pkg) {
    status <- system2(file.path(R.home("bin"), "Rscript"),
                      c("--vanilla", shQuote(file.path(topic, "probe.R")), pkg))
    if (status != 0L) stop("Probe failed for ", pkg)
    read_rows(paste0(pkg, ".csv"))
  }
  observed <- rbind(run("TTR"), run("talib"))
  expected <- read_rows(file.path(topic, "inventory.csv"))
  expected <- expected[, !names(expected) %in% c("disposition", "note")]
  key <- function(x) paste(x$package, x$fn, sep = "::")
  stopifnot(identical(names(expected), names(observed)),
            !anyDuplicated(key(expected)), !anyDuplicated(key(observed)))
  if (!setequal(key(expected), key(observed))) {
    stop("Missing: ", paste(setdiff(key(expected), key(observed)), collapse = ", "),
         "\nAdded: ", paste(setdiff(key(observed), key(expected)), collapse = ", "))
  }
  observed <- observed[match(key(expected), key(observed)), ]
  delta <- which(as.matrix(expected) != as.matrix(observed), arr.ind = TRUE)
  if (nrow(delta)) {
    for (i in seq_len(min(20L, nrow(delta)))) {
      r <- delta[i, 1]
      j <- delta[i, 2]
      message(key(expected)[r], " / ", names(expected)[j], " | ",
              expected[r, j], " -> ", observed[r, j])
    }
    stop(nrow(delta), " upstream observations changed")
  }
  message("All measured fields match for ", nrow(observed), " rows")
}

check()
