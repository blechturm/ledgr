# Rscript --vanilla check.R [gut]. Compare only against generated CSVs.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
repo <- normalizePath(file.path(here, "../../.."))
scope <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(args) {
    ans <- system2("git", c("-C", shQuote(repo), "-c", "core.safecrlf=false", args, "--", paths),
                   stdout = TRUE)
    stopifnot(is.null(attr(ans, "status")))
    ans
  }
  files <- git(c("ls-files", "--others", "--exclude-standard"))
  list(git(c("diff", "--no-ext-diff", "--binary", "HEAD")),
       git(c("diff", "--cached", "--no-ext-diff", "--binary")),
       setNames(lapply(files, function(p) {
         path <- file.path(repo, p)
         readBin(path, "raw", file.size(path))
       }), files))
}
check <- function() {
  before <- scope()
  on.exit({
    if (!identical(scope(), before)) stop("Package scope changed")
    message("Package scope unchanged")
  })
  out <- tempfile("inspection-replay-")
  stopifnot(dir.create(out))
  gut <- "gut" %in% commandArgs(TRUE)
  rc <- system2(file.path(R.home("bin"), "Rscript"),
                c("--vanilla", shQuote(file.path(here, "runner.R")), shQuote(out), if (gut) "gut"))
  if (rc != 0L) stop("Run failed before comparison")
  recorded <- file.path(here, "evidence")
  csv <- function(path) list.files(path, pattern = "[.]csv$")
  files <- csv(recorded)
  stopifnot(length(files) > 0L, identical(files, csv(out)))
  changed <- character()
  for (file in files) {
    a <- readLines(file.path(recorded, file))
    b <- readLines(file.path(out, file))
    if (identical(a, b)) next
    i <- seq_len(max(length(a), length(b)))
    for (j in i[is.na(a[i]) | is.na(b[i]) | a[i] != b[i]]) {
      message(file, " at line ", j, "\nrecorded ", a[j], "\nobserved ", b[j])
    }
    changed <- c(changed, file)
  }
  if (length(changed)) stop("Evidence differs in ", paste(changed, collapse = ", "))
  if (gut) stop("Reversed reconciliation keys went undetected")
  message("Reproduced ", paste(files, collapse = ", "))
}
check()
