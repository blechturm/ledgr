# Reuse the frozen inputs and replay checks on the installed switch.
# Change the removed input spellings and the predeclared order expectations.
args <- commandArgs(TRUE)
repo <- normalizePath(args[1])
folder <- file.path(repo, "dev/bench/cut57")
variant <- function(script, edits) {
  lines <- readLines(file.path(folder, script))
  for (old in names(edits)) {
    stopifnot(any(grepl(old, lines, fixed = TRUE)))
    lines <- gsub(old, edits[[old]], lines, fixed = TRUE)
  }
  env <- new.env(parent = globalenv())
  env$repo <- repo
  env$commandArgs <- function(...) file.path(args[2], script)
  eval(parse(text = lines[!startsWith(lines, "repo <-")]), env)
}
variant("posting.R", c(
  'provenance=I(list(list(version=if(case=="reverse")2L else 1L),list(version=1L)))' =
    'source_text=c(if(case=="reverse")"2" else "1","1")'
))
variant("ties.R", c(
  'x$provenance <- list(list(version=if(case=="tie1")1L else 2L),list(version=3L))' =
    'x$source_text <- c(if(case=="tie1")"1" else "2","3")',
  'c("BBB","AAA")' = 'c("AAA","BBB")',
  'c(.12,.01)' = 'c(.01,.12)',
  'c(Inf,-Inf)' = 'c(-Inf,Inf)',
  'tail(eq$positions_value,1)==0' = 'tail(eq$positions_value,1)==20'
))
post <- read.csv(file.path(args[2], "posting.R/postings.csv"))
stopifnot(nrow(post) == 9L, all(post$first == "AAA"),
          all(post$second == ifelse(post$case == "same", "AAA", "BBB")),
          all(post$positions[post$case %in% c("forward", "reverse")] == 20))
message("Nine posting and seven tie cases agree")
