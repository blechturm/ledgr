# Cut 37 (LDG-3333) scratch: asserts rebuild_coverage.R's transcript.
#   Rscript rebuild_assert37.R <transcript>
# Each clock: one rebuild on run and dated_run, rebuilding return_1 and
# sma_3; zero on sweep, precompute, precompute_reuse and inspect.
lines <- readLines(commandArgs(TRUE)[[1L]], warn = FALSE)
hit <- regmatches(lines, regexec("^(bar_native|declared_sessions) +([a-z_]+) +rebuild calls ([0-9]+)  built-in ids ?(.*)$", lines))
hit <- hit[lengths(hit) == 5L]
got <- data.frame(clock = vapply(hit, `[[`, "", 2L), entry = vapply(hit, `[[`, "", 3L),
                  calls = as.integer(vapply(hit, `[[`, "", 4L)), ids = trimws(vapply(hit, `[[`, "", 5L)))
want <- expand.grid(entry = c("run", "sweep", "precompute", "precompute_reuse", "inspect", "dated_run"),
                    clock = c("bar_native", "declared_sessions"), stringsAsFactors = FALSE)
rebuilds <- want$entry %in% c("run", "dated_run")
want$calls <- ifelse(rebuilds, 1L, 0L)
want$ids <- ifelse(rebuilds, "return_1,sma_3", "")
ok <- nrow(got) == nrow(want) && identical(got[c("clock", "entry", "calls", "ids")], want[c("clock", "entry", "calls", "ids")])
print(got, row.names = FALSE)
if (!ok) {
  cat("REBUILD ASSERT FAIL\n")
  quit(save = "no", status = 1L)
}
cat("REBUILD ASSERT PASS\n")
