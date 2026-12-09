# Cut 37 (LDG-3333) scratch: the corpus conversion fx_prepared() against the
# product and against literal expectations. Exits nonzero on any difference.
#   Rscript conversion_check37.R <library> <dev/feature_parity dir> <scratch dir> [none|duplicate|fetched]
# The optional fault wraps the conversion: `duplicate` forces the duplicate
# flag to FALSE, `fetched` counts only the rows that fill a cell. Each must
# make this check fail.
a <- commandArgs(TRUE)
fault <- if (length(a) >= 4L) a[[4L]] else "none"
suppressPackageStartupMessages(library(ledgr, lib.loc = normalizePath(a[[1L]], winslash = "/")))
ns <- asNamespace("ledgr")
e <- new.env(parent = globalenv())
e$ns <- ns
sys.source(file.path(a[[2L]], "corpus.R"), e)
dir.create(a[[3L]], recursive = TRUE, showWarnings = FALSE)
convert <- function(bars, ids, axis) {
  x <- e$fx_prepared(bars, ids, axis)
  if (fault == "duplicate") x$duplicate <- FALSE
  if (fault == "fetched") {
    x$fetched <- sum(!is.na(match(as.character(bars$instrument_id), ids)) &
                       !is.na(match(as.numeric(bars$ts_utc), as.numeric(axis))))
  }
  x
}
bad <- 0L
expect <- function(what, got, want) {
  ok <- identical(got, want)
  cat(if (ok) "ok  " else "DIFF", what, "\n")
  if (!ok) bad <<- bad + 1L
}

# ---- against ledgr_hydrate() on the two end-to-end fixture snapshots ----------
for (clock in c("bar_native", "declared")) {
  db <- file.path(a[[3L]], paste0("conversion_", clock, "_", fault, ".duckdb"))
  unlink(db)
  fx <- e[[paste0("fx_", clock)]](db, function(ctx, params) ctx$hold(), e$fx_e2e_features())
  meta <- ns$ledgr_precompute_snapshot_meta(fx$snapshot)
  bars <- ns$ledgr_precompute_fetch_bars_frame(fx$snapshot, fx$exp$universe, meta$start, meta$end)
  hydrated <- ns$ledgr_hydrate(fx$snapshot, fx$exp$universe, meta$start, meta$end, fx$axis)
  expect(sprintf("%s: equals ledgr_hydrate() (%d rows fetched, %d cells observed, duplicate %s)", clock,
                 hydrated$fetched, sum(hydrated$planes$observed), hydrated$duplicate),
         convert(bars, fx$exp$universe, fx$axis), hydrated)
  ledgr::ledgr_snapshot_close(fx$snapshot)
}

# ---- literal expectations on the shapes no fixture holds ----------------------
axis <- as.POSIXct("2021-01-04 21:00:00", tz = "UTC") + 0:2 * 86400
r <- 1:5
bars <- data.frame(
  instrument_id = c("A", "A", "A", "A", "X"),                          # X is outside the universe
  ts_utc = c(axis[[1L]], axis[[1L]], axis[[2L]] + 3600, axis[[3L]], axis[[2L]]),  # rows 1-2 duplicate; row 3 off the axis
  open = 10 * r, high = 10 * r + 1, low = 10 * r - 1, close = 10 * r + 0.5, volume = 100 * r,
  stringsAsFactors = FALSE)
ids <- c("A", "B")                                                      # B has no bar
plane <- function(first, third) matrix(c(first, NA, NA, NA, third, NA), nrow = 2L, ncol = 3L)
want <- structure(list(
  planes = list(open = plane(20, 40), high = plane(21, 41), low = plane(19, 39), close = plane(20.5, 40.5),
                volume = plane(200, 400),
                observed = matrix(c(TRUE, FALSE, FALSE, FALSE, TRUE, FALSE), nrow = 2L, ncol = 3L)),
  duplicate = TRUE, fetched = 4L), class = "ledgr_bars")
expect("literal: duplicate rows keep the last, the off-axis bar is fetched and fills no cell, the foreign row is neither",
       convert(bars, ids, axis), want)
empty <- structure(list(
  planes = c(stats::setNames(rep(list(matrix(NA_real_, 2L, 3L)), 5L), c("open", "high", "low", "close", "volume")),
             list(observed = matrix(FALSE, 2L, 3L))),
  duplicate = FALSE, fetched = 0L), class = "ledgr_bars")
expect("literal: empty input", convert(bars[0L, ], ids, axis), empty)
no_dup <- want
no_dup$planes[c("open", "high", "low", "close", "volume")] <- list(
  plane(10, 40), plane(11, 41), plane(9, 39), plane(10.5, 40.5), plane(100, 400))
no_dup$duplicate <- FALSE
no_dup$fetched <- 3L
expect("literal: the same rows without the duplicate", convert(bars[-2L, ], ids, axis), no_dup)

if (bad > 0L) {
  cat("CONVERSION CHECK FAIL:", bad, "\n")
  quit(save = "no", status = 1L)
}
cat("CONVERSION CHECK PASS\n")
