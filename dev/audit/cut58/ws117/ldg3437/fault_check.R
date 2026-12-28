# Cut 58 WS117 LDG-3437 (stable short labels): plants one fault per new
# witness in a scratch copy of the tree and records whether its topic test
# turns red.
#
#   Rscript fault_check.R <tree> <scratch dir> <report.csv> [floor library] [ids]
#
# Each fault is one literal replacement in one R file of a fresh copy; the
# copy's topic file runs in its own process with debug on. The tree itself is
# never edited. ids (comma separated) restricts the run to those faults.
args <- commandArgs(TRUE)
tree <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
scratch <- args[[2]]
report <- args[[3]]
floor_lib <- if (length(args) >= 4L) args[[4]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
unlink(scratch, recursive = TRUE)
dir.create(scratch, recursive = TRUE)

fault <- function(id, witness, file, from, to) {
  list(id = id, witness = witness, file = file, from = from, to = to)
}
labels <- "test-native-sweep-inputs.R"
faults <- list(
  # Label rule: base width, growth, authored names, the pair and the marks.
  fault("base-eight-digits", labels, "R/param-grid.R",
        "    labels[generated] <- paste0(\"c\", substr(hex, 1L, width))\n",
        "    labels[generated] <- paste0(\"c\", substr(hex, 1L, width + 1L))\n"),
  fault("no-growth", labels, "R/param-grid.R",
        "    clash <- base %in% base[duplicated(base)] | paste0(\"c\", base) %in% authored\n",
        "    clash <- rep(FALSE, length(hex))\n"),
  fault("authored-names-ignored", labels, "R/param-grid.R",
        "    clash <- base %in% base[duplicated(base)] | paste0(\"c\", base) %in% authored\n",
        "    clash <- base %in% base[duplicated(base)]\n"),
  fault("growth-grows-every-label", labels, "R/param-grid.R",
        "    for (i in which(clash)) {\n",
        "    for (i in if (any(clash)) seq_along(hex) else integer()) {\n"),
  fault("growth-not-shortest", labels, "R/param-grid.R",
        "      for (n in 8:64) {\n", "      for (n in 10:64) {\n"),
  fault("pair-ignores-feature", labels, "R/param-grid.R",
        "      ledgr_grid_candidate_strategy_params(pair), ledgr_grid_candidate_feature_params(pair)\n",
        "      ledgr_grid_candidate_strategy_params(pair), list()\n"),
  fault("baseline-forgets-generated", labels, "R/param-grid.R",
        "    generated = c(grid$generated, additions$generated)\n",
        "    generated = c(rep(FALSE, length(grid$labels)), additions$generated)\n"),
  # Stored labels and their bindings.
  fault("map-digest-without-labels", labels, "R/parameter-membership.R",
        "                        map$label, map$strategy_hash, map$feature_hash, map$resolution,\n",
        "                        map$strategy_hash, map$feature_hash, map$resolution,\n"),
  fault("walk-grid-binding-without-labels", labels, "R/walk-forward-grid.R",
        "    \"ledgr.walk_grid\", 1L, id, session$strategy_hash, n, enc2utf8(members$candidate_label),\n",
        "    \"ledgr.walk_grid\", 1L, id, session$strategy_hash, n,\n"),
  fault("promotion-context-other-id", labels, "R/promotion-context.R",
        "    candidate_id = field(\"candidate_id\"),\n",
        "    candidate_id = toupper(field(\"candidate_id\")),\n"),
  # ctx$run_id in sweeps and walk-forward training.
  fault("run-id-not-the-label", "test-candidate-evidence.R", "R/sweep.R",
        "      run_id = label,\n", "      run_id = paste0(label, \"0\"),\n")
)
if (length(args) >= 5L) {
  faults <- Filter(function(f) f$id %in% strsplit(args[[5]], ",", fixed = TRUE)[[1]], faults)
}

copy_tree <- function(dest) {
  keep <- c("R", "src", "inst", "tests", "data", "man")
  files <- list.files(file.path(tree, keep[dir.exists(file.path(tree, keep))]), recursive = TRUE,
                      full.names = TRUE, all.files = TRUE)
  files <- c(file.path(tree, c("DESCRIPTION", "NAMESPACE")), files)
  rel <- substring(files, nchar(tree) + 2L)
  for (d in unique(dirname(rel))) dir.create(file.path(dest, d), recursive = TRUE, showWarnings = FALSE)
  stopifnot(all(file.copy(files, file.path(dest, rel), overwrite = TRUE)))
}

rows <- list()
rs <- file.path(R.home("bin"), "Rscript.exe")
for (f in faults) {
  dest <- file.path(scratch, f$id)
  copy_tree(dest)
  target <- file.path(dest, f$file)
  text <- paste0(paste(readLines(target, warn = FALSE), collapse = "\n"), "\n")
  hits <- lengths(regmatches(text, gregexpr(f$from, text, fixed = TRUE)))
  if (hits != 1L) stop(sprintf("fault %s: %d matches", f$id, hits))
  writeLines(sub(f$from, f$to, text, fixed = TRUE), target, sep = "")
  out <- file.path(dest, "result.rds")
  tmp <- file.path(dest, "tmp")
  dir.create(tmp)
  child <- file.path(dest, "child.R")
  writeLines(c(
    sprintf(".libPaths(c(%s, .libPaths()))", deparse(floor_lib)),
    sprintf("Sys.setenv(TMPDIR = %s, TZ = 'UTC')", deparse(tmp)),
    sprintf("pkgload::load_all(%s, compile = FALSE, quiet = TRUE)", deparse(dest)),
    sprintf("res <- as.data.frame(testthat::test_file(%s, reporter = 'silent', load_package = 'none', stop_on_failure = FALSE))",
            deparse(file.path(dest, "tests", "testthat", f$witness))),
    "bad <- res$test[res$failed > 0 | res$error]",
    sprintf("saveRDS(list(tests = sum(res$nb), failed = sum(res$failed), errors = sum(res$error), red = bad), %s)", deparse(out))
  ), child)
  old <- Sys.getenv("LEDGR_INTERNAL_DEBUG")
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
  system2(rs, shQuote(child, type = "cmd"), stdout = file.path(dest, "child.log"),
          stderr = file.path(dest, "child.log"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = old)
  counts <- if (file.exists(out)) readRDS(out) else list(tests = NA, failed = NA, errors = NA, red = character())
  rows[[length(rows) + 1L]] <- data.frame(fault = f$id, witness = f$witness, file = f$file,
    tests = counts$tests, failed = counts$failed, errors = counts$errors,
    red = isTRUE(counts$failed + counts$errors > 0), red_tests = paste(counts$red, collapse = " | "),
    stringsAsFactors = FALSE)
  cat(f$id, ": failed", counts$failed, "errors", counts$errors, "\n")
}
write.csv(do.call(rbind, rows), report, row.names = FALSE)
