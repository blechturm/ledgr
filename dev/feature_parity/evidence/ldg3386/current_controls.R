# Exercise the exact pair, or supply historical pin and matched directories.
local({
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
  checker <- file.path(here, "../..", "check.R")
  arm <- tempfile()
  stopifnot(dir.create(arm))
  on.exit(unlink(arm, recursive = TRUE))
  args <- commandArgs(TRUE)
  stopifnot(length(args) %in% c(0L, 2L))
  current <- !length(args)
  pin <- if (current) here else args[[1L]]
  candidate <- if (current) here else args[[2L]]
  base <- read.csv(file.path(candidate, "observations.csv"), colClasses = "character", na.strings = character())
  compare <- function(rows, code, signal = NULL) {
    write.csv(rows, file.path(arm, "observations.csv"), row.names = FALSE)
    result <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                      c("--vanilla", shQuote(checker), if (current) "--pair=current", shQuote(paste0("--pin=", pin)),
                        shQuote(paste0("--candidate=", arm))), stdout = TRUE, stderr = TRUE))
    result <- gsub(" +", " ", result)
    status <- attr(result, "status")
    if (is.null(status)) status <- 0L
    if (status != code || (!is.null(signal) && !any(grepl(signal, result, fixed = TRUE)))) {
      stop(paste(result, collapse = "\n"))
    }
    cat("exit", status, signal, "\n")
  }
  if (current) compare(base, 2L, "missing provenance")
  stopifnot(file.copy(file.path(candidate, "provenance.csv"), arm))
  compare(base, 0L, "CHECK PASS")
  for (component in c("history", "precompute", "refusal", "refusal_class", "store",
                      "values", "calculated_count", "handoffs")) {
    case <- switch(component, history = "bar_native|run", precompute = "declared_sessions|precompute",
                   refusal = , refusal_class = , store = "bar_native|refuse_run",
                   "hostile_carry2|data_start|custom_volume_strict")
    at <- which(base$case == case & base$component == component)
    stopifnot(length(at) == 1L)
    compare(base[-at, ], 2L, paste("lacks component(s)", component))
    changed <- base
    changed$value[at] <- if (component == "handoffs") {
      sub("prep_seen=7", "prep_seen=6", changed$value[at], fixed = TRUE)
    } else {
      paste0(changed$value[at], "_fault")
    }
    compare(changed, 1L, paste("SIGNAL", component, "1 "))
  }
})
