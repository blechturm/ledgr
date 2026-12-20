# Source from the repository root in an R session.
study_dir <- "dev/spikes/research_ux/paired"
pkgload::load_all(".", export_all = FALSE, helpers = FALSE, quiet = TRUE)
source(file.path(study_dir, "fixture.R"))

start_trial <- function(participant = 1L, round = 1L, work_dir = ".tmp/ledgr-ux-study") {
  stopifnot(length(participant) == 1L, is.finite(participant), participant >= 1,
            participant == as.integer(participant), length(round) == 1L, round %in% 1:2)
  group <- ((participant - 1L) %% 4L) + 1L
  first_case <- c("Elm", "Elm", "Ash", "Ash")[group]
  case <- if (round == 1L) first_case else setdiff(c("Elm", "Ash"), first_case)
  current_first <- group %in% c(1L, 3L)
  arm <- if (current_first == (round == 1L)) "current" else "alternative"
  if (arm == "alternative") source(file.path(study_dir, "prototype.R"))
  trial <- make_case(case)
  folder <- file.path(work_dir, sprintf("participant-%02d", participant), paste0("round-", round))
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  trial$worksheet <- file.path(folder, "analysis.R")
  if (!file.exists(trial$worksheet)) {
    writeLines(c("# Run after starting this trial. Edit this copy for your handoff.",
                 readLines(file.path(study_dir, paste0(arm, ".R")))), trial$worksheet)
  }
  write.csv(trial$source_prices, file.path(folder, "reader-prices.csv"), row.names = FALSE)
  rules <- sprintf(
    paste0("%s starts flat with %s cash. At each close, target %s shares when the ",
           "three-session simple moving average is at least %s, otherwise zero. ",
           "Missing prices are not carried. Execution is at the next open with zero costs. ",
           "All rows are scheduled UTC sessions."),
    case, trial$opening_cash, trial$shares, trial$threshold)
  writeLines(rules, file.path(folder, "reader-rule.txt"))
  for (card in c("author.md", "reader.md")) {
    if (!file.exists(file.path(folder, card))) {
      stopifnot(file.copy(file.path(study_dir, card), folder))
    }
  }
  message(rules, "\nWorksheet and response cards: ", normalizePath(folder, winslash = "/"),
          "\nRun source(trial$worksheet, echo = TRUE) and inspect series and decisions.")
  trial
}
