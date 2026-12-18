# Cut 44, decision (14): the records of two platforms, arm by arm.
#
#   Rscript platform_equal.R cases <dir a> <dir b>
#   Rscript platform_equal.R fixtures <root a> <root b>
#
# `cases`: the arm record tables of run_arms.R must be equal cell for cell.
# `fixtures`: every fixture file of fixture_arms.R must be equal byte for
# byte. Exits 1 on any difference.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L, a[[1L]] %in% c("cases", "fixtures"))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "compare_lib.R"))
arms <- c("baseline", "import", "fill", "both")
bad <- 0L
if (identical(a[[1L]], "cases")) {
  for (arm in arms) {
    cmp <- compare_records(read_records(file.path(a[[2L]], paste0(arm, ".csv"))),
      read_records(file.path(a[[3L]], paste0(arm, ".csv"))))
    n <- sum(cmp$differ) + sum(cmp$only_a) + sum(cmp$only_b)
    cat(sprintf("%-9s cells %d, differing or one-sided %d\n", arm, sum(cmp$cells), n))
    bad <- bad + n
  }
} else {
  files <- utils::read.csv(file.path(a[[2L]], "baseline", "summary.csv"), stringsAsFactors = FALSE)$fixture
  for (arm in arms) {
    same <- vapply(files, function(f) {
      pa <- file.path(a[[2L]], arm, f)
      pb <- file.path(a[[3L]], arm, f)
      identical(readBin(pa, "raw", file.info(pa)$size), readBin(pb, "raw", file.info(pb)$size))
    }, logical(1))
    cat(sprintf("%-9s fixture files %d, byte-equal %d\n", arm, length(files), sum(same)))
    bad <- bad + sum(!same)
  }
}
cat("PLATFORMS", if (bad == 0L) "EQUAL" else "DIFFER", "\n")
quit(status = if (bad == 0L) 0L else 1L)
