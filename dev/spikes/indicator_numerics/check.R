# Rscript --vanilla check.R [gut]  (gut must fail the evidence diff)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
repo <- normalizePath(file.path(here, "../../.."))
scope <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
git <- function(args) {
  lines <- system2("git", c("-C", shQuote(repo), args, "--", scope), stdout = TRUE)
  stopifnot(is.null(attr(lines, "status")))
  lines
}
state <- function() {
  paths <- git(c("ls-files", "-o", "--exclude-standard"))
  list(git(c("diff", "--binary", "HEAD")), git(c("diff", "--cached", "--binary")),
       setNames(lapply(file.path(repo, paths), function(p) readBin(p, "raw", file.size(p))), paths))
}
check <- function() {
  before <- state()
  on.exit(stopifnot(identical(state(), before)))
  scratch <- tempfile()
  args <- commandArgs(TRUE)
  run <- function(script, out, extra = character())
    stopifnot(system2(file.path(R.home("bin"), "Rscript"),
                      c("--vanilla", shQuote(file.path(here, script)), shQuote(out), extra)) == 0L)
  gut <- "gut" %in% args
  if (!gut) run("probe.R", file.path(tempdir(), "probe.csv"))
  run("runner.R", scratch, args)
  changed <- FALSE
  for (f in c(if (!gut) "probe.csv", "windows.csv", "runs.csv")) {
    a <- readLines(file.path(here, f))
    b <- readLines(file.path(if (f == "probe.csv") tempdir() else scratch, f))
    if (!identical(a, b)) {
      changed <- TRUE
      first <- which(a[seq_len(max(length(a), length(b)))] != b[seq_len(max(length(a), length(b)))])[1]
      message(f, " lines ", length(a), "/", length(b), " first difference ", first,
              "\nrecorded ", a[first], "\nobserved ", b[first])
    }
  }
  if (changed) stop("evidence differs")
  if (gut) stop("gut escaped detection")
  w <- read.csv(file.path(scratch, "windows.csv"), colClasses = "character")
  d <- subset(w, method == "local")
  r <- subset(read.csv(file.path(scratch, "runs.csv")), method == "local")
  stopifnot(nrow(d) > 0, nrow(r) > 0, all(d$prefix_ok == "TRUE"), all(d$deletion_ok == "TRUE"),
            all(d$future_ok == "TRUE"), all(d$scalar_ok == "TRUE"), all(r$status == "ran"), all(r$fills == 0))
}
check()
message("Reproduced observations and unchanged package scope.")
