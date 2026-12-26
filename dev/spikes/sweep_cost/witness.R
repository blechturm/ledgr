# Rebuild the deterministic comparison in an isolated candidate installation.
library(ledgr)
argv <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
repo <- normalizePath(file.path(here, "../../.."))
source(file.path(here, "probe.R"))
stopifnot(!ledgr:::.ledgr_debug, ledgr:::ledgr_experiment_store_schema_version == 134L)
arm <- "C"
mode <- if ("gut" %in% argv) "gut" else "verify"
out <- argv[1]
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
dest <- function(tag) file.path(out, paste0(kind, "-", tag, ".csv"))
source(file.path(here, "counterfactual.R"))
mixed <- function() {
  tests <- file.path(repo, "tests/testthat")
  source(file.path(tests, "helper-data.R"), local = TRUE)
  lines <- readLines(file.path(tests, "test-event-staging-and-parallel-sweeps.R"))
  eval(parse(text = lines[366:382]))
  ledgr_sweep(exp, grid, seed = 5L, retain = retain)
}
for (kind in c("sweep", "mixed", "walk")) {
  if (kind == "mixed") {
    v <- mixed()
  } else {
    s <- setup(kind)
    v <- work(s, kind, 20L)
    ledgr_snapshot_close(s)
  }
  if (kind != "walk") {
    write.csv(as.data.frame(v[,c("candidate_row","status","completion_evidence_available",
      "final_equity","stop_reason","requested_start_utc","achieved_end_utc")]),
      dest("facts"), row.names = FALSE)
  } else {
    z <- v$wf$scores
    z <- z[z$window == "train" & z$metric_name == "final_equity", ]
    write.csv(as.data.frame(z[order(z$fold_seq,z$candidate_label),
      c("fold_seq","candidate_label","status","metric_value")]), dest("facts"), row.names = FALSE)
  }
}
