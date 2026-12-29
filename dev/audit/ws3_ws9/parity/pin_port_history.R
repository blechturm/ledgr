# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_history.R <fresh-out> <capture-dir> [...]
# Replays K53 with the public TTR::SMA recipe; never loads ledgr internals.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 2L, !dir.exists(a[[1L]]))
dir.create(a[[1L]], recursive = TRUE)
ulp <- function(x) ifelse(x == 0, 2^-1074, 2^(floor(log2(abs(x))) - 52))
key <- function(d) paste(d$run_id, as.integer(d$diagnostic_seq))
rows <- list()
for (id in c("s3_hist_bar_native", "s3_hist_declared", "s3_hist_offset_bar", "s3_hist_offset_feature", "failures")) {
  files <- file.path(a[-1L], paste0(id, "_tables.rds")); files <- files[file.exists(files)]
  stopifnot(length(files) > 0L)
  d <- readRDS(tail(files, 1L)); old <- d$oracle$run$run_diagnostics; now <- d$now$run$run_diagnostics
  if (id == "failures") old <- old[!(old$run_id == "a0-failures-bad" & old$diagnostic_seq == "1"), ]
  matched <- match(key(old), key(now)); stopifnot(!anyNA(matched))
  now <- now[matched, ]
  bars <- if (length(d$bars)) d$bars[[1L]] else NULL
  for (j in seq_len(nrow(old))) {
    o <- old$reasons[[j]]; n <- now$reasons[[j]]
    equal <- identical(as.character(o), as.character(n)) || (is.na(o) && is.na(n))
    ok <- equal; elements <- 0L; largest <- 0; bound <- 0; formula <- "identical text or paired missing values"
    if (!equal) {
      v0 <- suppressWarnings(as.numeric(strsplit(o, ",", fixed = TRUE)[[1L]]))
      v1 <- suppressWarnings(as.numeric(strsplit(n, ",", fixed = TRUE)[[1L]]))
      cutoff <- substr(as.character(old$ts_utc[[j]]), 1L, 10L)
      ids <- sort(unique(bars$instrument_id)); e0 <- e1 <- numeric()
      for (instrument in ids) {
        b <- bars[bars$instrument_id == instrument, ]; b <- b[order(b$ts_utc), ]
        exact <- b$close; rounded <- round(exact, 8L)
        if (id == "s3_hist_offset_feature") {
          exact <- as.numeric(TTR::SMA(exact, 2L)); rounded <- as.numeric(TTR::SMA(rounded, 2L))
        }
        at <- tail(which(substr(as.character(b$ts_utc), 1L, 10L) <= cutoff), 3L)
        e0 <- c(e0, rounded[at]); e1 <- c(e1, exact[at])
      }
      if (length(e0) == length(v0) && length(e1) == length(v1)) {
        allowance <- 4 * ulp(pmax(abs(e0), abs(e1), na.rm = TRUE))
        same_missing <- is.na(v0) & is.na(v1) & is.na(e0) & is.na(e1)
        endpoint <- same_missing | (abs(v0-e0) <= allowance & abs(v1-e1) <= allowance)
        bounds <- abs(e1-e0) + allowance
        ok <- all(endpoint & (same_missing | abs(v1-v0) <= bounds), na.rm = FALSE)
        if (is.na(ok)) ok <- FALSE
        elements <- length(v0); largest <- max(abs(v1-v0), na.rm = TRUE); bound <- max(bounds, na.rm = TRUE)
      } else { ok <- FALSE; bound <- NA_real_ }
      formula <- if (id == "s3_hist_offset_feature") "H own TTR::SMA(exact close,2)-TTR::SMA(rounded close,2), 4 ULP; every endpoint checked" else
        "H own exact close - rounded close; 4 ULP; every endpoint checked"
    }
    rows[[length(rows) + 1L]] <- data.frame(workload = id, key = key(old)[[j]], elements = elements,
      recorded = o, current = n, largest_difference = largest, largest_element_bound = bound,
      classification = if (ok) "inside" else "outside", formula = formula)
  }
}
result <- do.call(rbind, rows)
for (n in names(result)) if (is.numeric(result[[n]])) result[[n]] <- sprintf("%.17g", result[[n]])
write.csv(result, file.path(a[[1L]], "history_rows.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(table(result$classification))
cat(sum(as.numeric(result$elements)), "numeric history elements checked; TTR", as.character(utils::packageVersion("TTR")), "\n")
