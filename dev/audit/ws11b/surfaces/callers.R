# WS11b surfaces: caller census for the H4 and H1 surfaces.
#
#   Rscript callers.R <ledgr-worktree> <private-research-root> <out.csv>
#
# Counts lines calling each name (name followed by "(", or passed as a bare
# function value) in articles (vignettes/*.qmd, README.Rmd), other help
# pages (man/*.Rd other than the name's own topic), tests, production R
# outside its definition, and private research R files (counts only; no
# private paths or code in the output). Counts are a cost-of-change signal,
# never a verdict.
args <- commandArgs(TRUE)
stopifnot(length(args) == 3L)
wt <- normalizePath(args[[1]], winslash = "/")
priv <- normalizePath(args[[2]], winslash = "/")
names_h <- c(
  # H4-1 validation toolkit
  "ledgr_pbo", "ledgr_dsr", "ledgr_min_track_record", "ledgr_k_ratio", "ledgr_effective_trials", "ledgr_return_panel",
  # H4-2 business objectives
  "ledgr_business_objective", "ledgr_objective_even_trades", "ledgr_objective_even_profit",
  "ledgr_objective_stable_region", "ledgr_objective_max_drawdown", "ledgr_objective_stable_runs",
  "ledgr_objective_min_trades", "ledgr_objective_positive_trajectory", "ledgr_objective_diagnostic_threshold",
  # H4-3 sweep filtering, review, retention projections
  "ledgr_sweep_filter", "ledgr_sweep_review", "ledgr_sweep_retention", "ledgr_sweep_returns", "ledgr_sweep_trades",
  "ledgr_sweep_returns_wide", "ledgr_sweep_returns_panel", "ledgr_sweep_returns_matrix",
  "ledgr_sweep_returns_data_frame", "ledgr_sweep_returns_xts",
  # H4-4 synthetic PIT inputs
  "ledgr_sim_pit_inputs", "ledgr_sim_bars",
  # H4-5 indicator development
  "ledgr_indicator_dev", "ledgr_indicator", "ledgr_indicator_register", "ledgr_indicator_get",
  "ledgr_indicator_list", "ledgr_indicator_remove", "ledgr_feature_contract_check",
  # H4-6 signal helpers
  "ledgr_signal_strategy", "ledgr_signal", "ledgr_signal_return",
  # H4-7 walk-forward inspection
  "ledgr_walk_forward_open", "ledgr_walk_forward_scores", "ledgr_walk_forward_folds",
  "ledgr_walk_forward_grid", "ledgr_walk_forward_list",
  # H1
  "ledgr_pulse_features", "ledgr_pulse_wide", "ledgr_promotion_context", "ledgr_run_promotion_context",
  "ledgr_run_fills", "ledgr_opening_from_broker", "ledgr_run_strategy", "ledgr_sweep_strategy"
)
read_lines <- function(files) {
  if (!length(files)) return(data.frame(file = character(), line = character()))
  do.call(rbind, lapply(files, function(f) data.frame(file = f, line = readLines(f, warn = FALSE, encoding = "UTF-8"))))
}
arts <- read_lines(c(list.files(file.path(wt, "vignettes"), "\\.qmd$", recursive = TRUE, full.names = TRUE),
                     file.path(wt, "README.Rmd")))
man <- read_lines(list.files(file.path(wt, "man"), "\\.Rd$", full.names = TRUE))
tests <- read_lines(list.files(file.path(wt, "tests", "testthat"), "\\.R$", full.names = TRUE))
rsrc <- read_lines(list.files(file.path(wt, "R"), "\\.R$", full.names = TRUE))
rsrc <- rsrc[!grepl("^\\s*#'", rsrc$line), ]
pfiles <- list.files(priv, "\\.[Rr]$", recursive = TRUE, full.names = TRUE)
pfiles <- pfiles[!grepl("/(\\.scratch|\\.worktrees|\\.tmp[^/]*|[^/]*\\.Rcheck)/", pfiles)]
prv <- read_lines(pfiles)
pkgdown <- paste(readLines(file.path(wt, "_pkgdown.yml"), warn = FALSE), collapse = "\n")

count <- function(tab, nm, exclude_file = NULL) {
  re <- paste0("(?<![A-Za-z0-9_.])", gsub(".", "\\.", nm, fixed = TRUE), "(?![A-Za-z0-9_.])")
  hit <- grepl(re, tab$line, perl = TRUE)
  if (!is.null(exclude_file)) hit <- hit & !grepl(exclude_file, tab$file, fixed = TRUE)
  sum(hit)
}
topic_of <- function(nm) {
  rd <- list.files(file.path(wt, "man"), "\\.Rd$", full.names = TRUE)
  hit <- rd[vapply(rd, function(f) any(grepl(paste0("\\\\alias\\{", nm, "\\}"), readLines(f, warn = FALSE), fixed = FALSE)), TRUE)]
  if (length(hit)) basename(hit[[1]]) else NA_character_
}
rows <- lapply(names_h, function(nm) {
  topic <- topic_of(nm)
  def_re <- paste0("^\\s*", nm, "\\s*<-\\s*function")
  def_file <- rsrc$file[grepl(def_re, rsrc$line)]
  data.frame(
    name = nm, topic = topic,
    articles = count(arts, nm),
    other_help = count(man, nm, exclude_file = if (is.na(topic)) NULL else topic),
    tests = count(tests, nm),
    production_r = count(rsrc, nm) - length(def_file),
    pkgdown_listed = grepl(nm, pkgdown, fixed = TRUE) || (!is.na(topic) && grepl(sub("\\.Rd$", "", topic), pkgdown, fixed = TRUE)),
    private_research = count(prv, nm)
  )
})
out <- do.call(rbind, rows)
utils::write.csv(out, args[[3]], row.names = FALSE)
print(out, row.names = FALSE)
