# Run from the repository root. --record DIR writes the facilitator's evidence.
source("dev/spikes/research_ux/paired/start.R")
args <- commandArgs(trailingOnly = TRUE)

check_routes <- function(trial, gut) {
  recipe <- new.env()
  recipe$trial <- trial
  sys.source(file.path(study_dir, "current.R"), recipe)
  alternative <- new.env()
  alternative$trial <- trial
  impl <- readLines(file.path(study_dir, "prototype.R"))
  if (gut) {
    # Simulate the inspection failure where a missing session disappears.
    impl <- sub("rows$session >= from", "rows$observed & rows$session >= from",
                impl, fixed = TRUE)
  }
  eval(parse(text = impl), envir = alternative)
  sys.source(file.path(study_dir, "alternative.R"), alternative)
  for (table in c("series", "decisions")) {
    if (!identical(as.list(recipe[[table]]), as.list(alternative[[table]]))) {
      stop("Readers differ on ", trial$instrument, " ", table, ".")
    }
  }
  series <- recipe$series
  decisions <- recipe$decisions
  gap <- which(!series$observed)
  stopifnot(length(gap) == 1L)
  ready <- which(series$session > series$session[gap] & is.finite(series$trend))[1L]
  buy <- which(as.Date(decisions$decision, tz = "UTC") > series$session[gap] &
                 decisions$target > 0)[1L]
  data.frame(instrument = trial$instrument, gap = series$session[gap],
             first_valid = series$session[ready], average = series$trend[ready],
             decision_utc = format(decisions$decision[buy], tz = "UTC", usetz = TRUE),
             target = decisions$target[buy],
             execution_utc = format(decisions$execution[buy], tz = "UTC", usetz = TRUE),
             price = decisions$price[buy], outcome = decisions$outcome[buy],
             execution_reason = decisions$reason[buy], position = decisions$position[buy])
}

run_case <- function(name) {
  trial <- make_case(name)
  on.exit(trial$finish())
  check_routes(trial, "--gut" %in% args)
}
evidence <- do.call(rbind, lapply(c("Elm", "Ash"), run_case))
output <- tempfile(fileext = ".csv")
write.csv(evidence, output, row.names = FALSE)
if (length(args) == 2L && args[1L] == "--record") {
  dir.create(args[2L], recursive = TRUE, showWarnings = FALSE)
  stopifnot(file.copy(output, file.path(args[2L], "reference.csv"), overwrite = TRUE))
} else {
  saved <- file.path(study_dir, "facilitator", "reference.csv")
  stopifnot(identical(readLines(output), readLines(saved)))
  message("Both public recipes and prototype readers match on both cases.")
}
