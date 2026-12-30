# Aggregates the files of localize_driver.R: read times by build, the traced
# statements by build, read and class, the validation calls and the profile.
# Statement texts stay local; a statement is named here by the relations it
# reads and the ledgr function that sent it.
#
#   Rscript localize_summary.R <out dir> <target dir for the aggregate csv files>
a <- commandArgs(TRUE)
out <- a[[1L]]; to <- a[[2L]]
options(width = 240)
files <- function(suffix) {
  f <- list.files(out, pattern = paste0(suffix, "[.]csv$"), full.names = TRUE)
  f[!grepl("^localize_", basename(f))]
}
tag <- function(path) {
  p <- strsplit(sub("_(reads|validation|statements|profile)[.]csv$", "", basename(path)), "_", fixed = TRUE)[[1L]]
  data.frame(build = p[[1L]], kind = p[[2L]], mode = p[[3L]], process = paste(p[-(1:3)], collapse = "_"), stringsAsFactors = FALSE)
}
load <- function(suffix) {
  x <- do.call(rbind, lapply(files(paste0("_", suffix)), function(f) {
    x <- utils::read.csv(f, stringsAsFactors = FALSE)
    if (!nrow(x)) return(NULL)
    cbind(tag(f), x)
  }))
  if (is.null(x)) return(NULL)
  # One traced reader per build and kind: the latest.
  key <- paste(x$build, x$kind)
  newest <- tapply(x$process[x$mode == "trace"], key[x$mode == "trace"], max)
  x[x$mode != "trace" | x$process == newest[key], ]
}
reads <- load("reads")
reads$first <- ifelse(reads$read == 1L, reads$run_open_s + reads$seconds, NA_real_)
per_process <- do.call(rbind, lapply(split(reads, paste(reads$build, reads$kind, reads$mode, reads$process)), function(x) {
  data.frame(x[1L, c("build", "kind", "mode", "process")], first_s = x$first[[1L]], first_read_s = x$seconds[[1L]],
    later_s = stats::median(x$seconds[x$step == "later"]),
    other_s = if (any(x$step == "other")) stats::median(x$seconds[x$step == "other"]) else NA_real_,
    rows = paste(x$rows, collapse = " "), stringsAsFactors = FALSE)
}))
plain <- per_process[per_process$mode == "plain", ]
med <- stats::aggregate(cbind(first_s, first_read_s, later_s, other_s) ~ build + kind, data = plain, FUN = stats::median, na.action = stats::na.pass)
n <- stats::aggregate(first_s ~ build + kind, data = plain, FUN = length)
med$processes <- n$first_s[match(paste(med$build, med$kind), paste(n$build, n$kind))]
spread <- stats::aggregate(later_s ~ build + kind, data = plain, FUN = function(v) sprintf("%.3f to %.3f", min(v), max(v)))
med$later_range <- spread$later_s[match(paste(med$build, med$kind), paste(spread$build, spread$kind))]
cat("Read times, medians over plain reader processes (seconds):\n")
print(med[order(med$kind, med$build), ], row.names = FALSE, digits = 4)
cat("\nRows returned per read, by build and kind (first plain process):\n")
print(unique(plain[c("build", "kind", "rows")]), row.names = FALSE)
utils::write.csv(per_process, file.path(to, "localize_reads.csv"), row.names = FALSE)

valid <- load("validation")
if (!is.null(valid)) {
  valid <- valid[valid$mode == "trace", ]
  cat("\nValidation calls of the traced reader, by build, kind and read:\n")
  valid$from <- vapply(strsplit(valid$chain, " > ", fixed = TRUE), function(k) paste(utils::tail(k[k != "ledgr_diagnostic_require_coverage"], 2L), collapse = " > "), "")
  v <- stats::aggregate(seconds ~ build + kind + phase + from, data = valid, FUN = function(s) sprintf("%d call(s), %.3f s", length(s), sum(s)))
  v <- v[order(v$kind, v$build, v$phase), ]
  print(v[v$phase %in% c("01 first", "02 later"), ], row.names = FALSE)
  utils::write.csv(valid, file.path(to, "localize_validation.csv"), row.names = FALSE)
}

st <- load("statements")
if (!is.null(st)) {
  relations <- c("run_diagnostic_pulses", "run_diagnostic_cells", "run_diagnostic", "ledger_events", "membership", "universe",
    "snapshot_bars", "bars", "features", "run_summaries", "runs", "equity", "current_transaction_id", "unproved", "holds", "hx",
    "mspans", "extras", "arange", "duckdb_", "information_schema", "pragma")
  st$sql[is.na(st$sql)] <- ""
  st$class <- vapply(tolower(st$sql), function(s) {
    if (!nzchar(s)) return("")
    hit <- relations[vapply(relations, function(r) grepl(r, s, fixed = TRUE), NA)]
    paste0(sub("^\\s*(\\w+).*$", "\\1", s), " [", paste(hit, collapse = ","), "] ", nchar(s), " chars")
  }, "")
  st$sender <- sub("^.* > ", "", st$chain)
  by <- stats::aggregate(seconds ~ build + kind + phase + fn + sender + class, data = st,
    FUN = function(s) c(calls = length(s), total = sum(s)))
  by <- cbind(by[setdiff(names(by), "seconds")], calls = by$seconds[, "calls"], total_s = round(by$seconds[, "total"], 4))
  by <- by[order(by$kind, by$phase, by$build, -by$total_s), ]
  cat("\nTraced DBI calls of 5 ms or more in the first and the second read, by build and kind:\n")
  print(by[by$total_s >= 0.005 & by$phase %in% c("01 first", "02 later"), ], row.names = FALSE)
  tot <- stats::aggregate(seconds ~ build + kind + phase, data = st, FUN = function(s) c(calls = length(s), total = sum(s)))
  tot <- cbind(tot[c("build", "kind", "phase")], calls = tot$seconds[, "calls"], dbi_s = round(tot$seconds[, "total"], 4))
  r <- reads[reads$mode == "trace", ]
  r$phase <- sprintf("%02d %s", r$read, r$step)
  tot$read_s <- round(r$seconds[match(paste(tot$build, tot$kind, tot$phase), paste(r$build, r$kind, r$phase))], 4)
  tot$r_side_s <- tot$read_s - tot$dbi_s
  cat("\nTraced reader: each read split into time inside DBI calls and the rest (R side):\n")
  print(tot[order(tot$kind, tot$phase, tot$build), ], row.names = FALSE)
  utils::write.csv(by, file.path(to, "localize_statements.csv"), row.names = FALSE)
  utils::write.csv(tot, file.path(to, "localize_split.csv"), row.names = FALSE)
}

prof <- load("profile")
if (!is.null(prof)) {
  keep <- grepl("^\"?(ledgr_|dbGetQuery|dbExecute|dbSendQuery|dbFetch|duckdb_register|rapi_)", prof$function_name)
  cat("\nProfile of extra later reads (sampled seconds; total first), ledgr and DBI entries:\n")
  p <- prof[keep, c("build", "kind", "sampled_s", "function_name", "total.time", "self.time")]
  print(p[order(p$kind, p$build, -p$total.time), ], row.names = FALSE)
  utils::write.csv(prof, file.path(to, "localize_profile.csv"), row.names = FALSE)
}
