# Isolated CRAN and immutable upstream source installation; never a user-library write.
args <- commandArgs(TRUE)
lib <- normalizePath(args[1L], winslash = "/", mustWork = FALSE)
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
options(repos = c(CRAN = "https://cloud.r-project.org"))
install.packages("PMwR", lib = lib, type = "binary")
stopifnot(as.character(packageVersion("PMwR")) == "1.3.0")
pins <- c(FinancialInstrument = "98bcf09fc80e25611897404dcd59321ef67850ac",
  blotter = "dddb448f7a5d6eb63dfbe421ba80779e820a3601",
  quantstrat = "1114e4a1a8a3b68d2fb7a62b52d743cbc5e4b39f")
for (name in names(pins)) {
  url <- paste0("https://codeload.github.com/braverock/", name, "/tar.gz/", pins[[name]])
  archive <- tempfile(fileext = ".tar.gz")
  download.file(url, archive, mode = "wb", quiet = TRUE)
  install.packages(archive, lib = lib, repos = NULL, type = "source", INSTALL_opts = "--preclean")
  stopifnot(requireNamespace(name, quietly = TRUE))
}
file <- sub("^--file=","",grep("^--file=",commandArgs(FALSE),value=TRUE)[1L])
lock <- read.csv(file.path(dirname(normalizePath(file)),"r_requirements.csv"))
actual <- installed.packages()[lock$package,"Version"]
stopifnot(identical(unname(actual),lock$version))
write.csv(installed.packages(lib.loc = .libPaths())[, c("Package", "Version", "LibPath")],
  file.path(lib, "environment.csv"), row.names = FALSE)
writeLines(capture.output(sessionInfo()), file.path(lib, "session.txt"))
