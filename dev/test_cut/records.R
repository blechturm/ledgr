# Cut 29, LDG-3294: the remaining committed records.
#   snapshot_census.csv  per test file: textual mentions, call sites (parsed
#                        calls) and observed calls (trace.R) of the snapshot
#                        builders; the exact commands are in snapshot_census.txt
#   file_times.csv       per file: local fast-lane seconds and blocks (the
#                        fast census), local complete-suite seconds and blocks
#   fast_population.csv  every fast-lane block with its local seconds, largest first
#   full_ranking.csv     every block with its local complete-suite seconds, largest first
#   suite_totals.csv     files, blocks and expectations (complete suite)
#   Rscript records.R --repo=<worktree> --trace=<trace dir> --times=<local_times out dir> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
repo <- arg("repo"); out <- arg("out"); dir.create(out, recursive = TRUE, showWarnings = FALSE)
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
tdir <- file.path(repo, "tests", "testthat")
builders <- c("ledgr_snapshot_from_df", "ledgr_snapshot_from_csv", "ledgr_snapshot_from_yahoo", "ledgr_snapshot_create", "ledgr_snapshot_seal")
rx <- paste0("\\b(", paste(builders, collapse = "|"), ")\\b")

files <- sort(list.files(tdir, "[.][rR]$"))
mentions <- vapply(files, function(f) sum(lengths(regmatches(l <- readLines(file.path(tdir, f), warn = FALSE), gregexpr(rx, l, perl = TRUE)))), 1L)
calls <- t(vapply(files, function(f) {
  pd <- utils::getParseData(parse(file.path(tdir, f), keep.source = TRUE))
  tok <- pd$text[pd$token == "SYMBOL_FUNCTION_CALL"]
  vapply(builders, function(b) sum(tok == b), 1L)
}, integer(length(builders))))
hits <- rd(file.path(arg("trace"), "trace_hits.csv"))
obs <- function(fn) { v <- tapply(hits$calls[hits$fn == fn], hits$file[hits$fn == fn], sum); x <- as.integer(v[files]); x[is.na(x)] <- 0L; x }
census <- data.frame(file = files, mentions = unname(mentions), call_sites = unname(rowSums(calls)),
  call_sites_from_df = unname(calls[, "ledgr_snapshot_from_df"]), call_sites_seal = unname(calls[, "ledgr_snapshot_seal"]),
  observed_from_df = obs("ledgr_snapshot_from_df"), observed_seal = obs("ledgr_snapshot_seal"))
utils::write.csv(census, file.path(out, "snapshot_census.csv"), row.names = FALSE)
writeLines(c(
  "Snapshot census of tests/testthat (records.R), release head 126e4196.",
  sprintf("Builders: %s.", paste(builders, collapse = ", ")),
  sprintf("Textual mentions: every match of the regex %s in every line of tests/testthat/*.R (comments and strings included).", rx),
  "Call sites: SYMBOL_FUNCTION_CALL tokens naming a builder in utils::getParseData(parse(file, keep.source = TRUE)).",
  "Observed calls: trace.R's traced suite run (installed build, debug off): calls of ledgr_snapshot_from_df and of ledgr_snapshot_seal, per file, setup included.",
  "  ledgr_snapshot_from_df calls ledgr_snapshot_seal (R/snapshot_adapters.R), so observed_seal counts every sealed build once",
  "  (plus idempotent re-seals of sealed handles); from_csv, from_yahoo and create were not traced and are seen only through seal.",
  "  The inventory's snapshot_builds column sums both functions, so it counts a from_df build twice.",
  sprintf("Totals: %d mentions in %d files; %d call sites in %d files (%d from_df, %d seal); observed %d from_df calls and %d seal calls in %d files.",
    sum(census$mentions), sum(census$mentions > 0), sum(census$call_sites), sum(census$call_sites > 0), sum(census$call_sites_from_df),
    sum(census$call_sites_seal), sum(census$observed_from_df), sum(census$observed_seal), sum(census$observed_seal > 0)),
  "No suite-time saving is inferred from these counts (Cut 29 measured_input (b))."), file.path(out, "snapshot_census.txt"))

tm <- arg("times")
fast <- rd(file.path(tm, "fast_census.csv")); full <- rd(file.path(tm, "full_blocks.csv"))
fast <- fast[order(-fast$seconds), c("file", "line", "title", "block_id", "profile", "status", "seconds", "assertions")]
fast$cumulative_share <- cumsum(fast$seconds) / sum(fast$seconds)
utils::write.csv(fast, file.path(out, "fast_population.csv"), row.names = FALSE)
full <- full[order(-full$real), ]
utils::write.csv(full, file.path(out, "full_ranking.csv"), row.names = FALSE)
ft <- merge(aggregate(cbind(fast_seconds = seconds, fast_blocks = 1) ~ file, fast, sum),
            aggregate(cbind(full_seconds = real, full_blocks = 1) ~ file, full, sum), by = "file", all = TRUE)
ft$fast_seconds[is.na(ft$fast_seconds)] <- 0; ft$fast_blocks[is.na(ft$fast_blocks)] <- 0
utils::write.csv(ft[order(-ft$fast_seconds, -ft$full_seconds), ], file.path(out, "file_times.csv"), row.names = FALSE)
tot <- data.frame(measure = c("test files executed", "blocks executed", "expectations", "fast-lane blocks", "fast-lane assertions"),
                  value = c(length(unique(full$file)), nrow(full), sum(full$nb), nrow(fast), sum(fast$assertions, na.rm = TRUE)))
utils::write.csv(tot, file.path(out, "suite_totals.csv"), row.names = FALSE)
print(tot, row.names = FALSE)
cat(readLines(file.path(out, "snapshot_census.txt"))[9], "\n")
