# Run from the repository root with this checkout of ledgr installed.
persona_names <- c("analyst", "indicator", "portfolio", "handoff", "selection", "technical")

run_personas <- function(output_dir, script_dir = "dev/spikes/research_ux") {
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  for (persona in persona_names) {
    session <- new.env(parent = globalenv())
    session$output_dir <- normalizePath(output_dir, mustWork = TRUE)
    sys.source(file.path(script_dir, paste0(persona, ".R")), envir = session)
  }
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 1L) stop("Supply an output directory for the evidence.")
  run_personas(args[[1L]])
}
