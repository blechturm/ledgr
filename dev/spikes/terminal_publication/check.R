# Rscript --vanilla dev/spikes/terminal_publication/check.R [--gut]
here <- "dev/spikes/terminal_publication"
guard <- function() {
  paths <- c("R","src","tests","NAMESPACE","DESCRIPTION","man","inst/design")
  stopifnot(system2("git", c("diff","--exit-code","d22beb29","--", paths)) == 0L,
    !length(system2("git", c("ls-files","--others","--exclude-standard","--",paths),stdout=TRUE)))
}
check <- function() {
  guard()
  on.exit(guard())
  tmp <- tempfile()
  code <- system2(file.path(R.home("bin"),"Rscript.exe"),
    c("--vanilla", file.path(here,"run.R"), shQuote(tmp),commandArgs(TRUE)))
  if (code != 0L) stop("Runner failed before evidence could match")
  status <- system2("git", c("diff","--no-index","--ignore-space-at-eol","--",
    file.path(here,"evidence/parity.csv"),shQuote(file.path(tmp,"parity.csv"))))
  if (status != 0L) stop("Publication comparison changed")
}
check()
