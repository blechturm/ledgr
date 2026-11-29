# Stage attribution of the item-9 profiles. Rprof on Windows samples at the
# system timer (about 15.6 ms), not the requested 2 ms, so stages are reported
# as sample fractions scaled to the profiled wall time (sum of the measured
# phase clocks). Rprof overhead inflates the wall time; fractions are the result.
# Usage: Rscript attribute.R <profile dir>
dir <- commandArgs(trailingOnly = TRUE)[[1]]
db_re <- "^(db[A-Z]|duckdb|rapi_)"
feat_re <- "feature|^SMA$|^runMean$|^runSum$|TTR|indicator|history_substrate|projection"
pstage <- c(p1_value = "fold: P1", p2_decide = "fold: P2 (incl. strategy)", p3_plan = "fold: P3",
  p4_apply = "fold: P4", p5_commit = "fold: P5", e_advance = "fold: E")
classify <- function(s, phase) {
  k <- which(grepl("^ledgr_", s))[1L]
  db <- !is.na(k) && k > 1L && any(grepl(db_re, s[seq_len(k - 1L)]))
  has <- function(x) any(s %in% x)
  if (has("ledgr_snapshot_from_df")) return("snapshot create and seal")
  if (has("ledgr_snapshot_open")) return("snapshot open and verify")
  if (has("ledgr_experiment")) return("experiment")
  if (has("ledgr_results")) return("result reading")
  if (!has("ledgr_run")) return("outside ledgr calls")
  if (phase == "fold") {
    if (has("loop_publish")) return(if (db) "store writes (fold, post-loop)" else "fold: post-loop record expansion")
    hit <- intersect(s, names(pstage))
    if (length(hit)) return(pstage[[hit[[1L]]]])
    if (db) return("store writes (fold)")
    if (any(grepl(feat_re, s))) return("features and history (fold)")
    return("fold: other")
  }
  if (db) return(paste0("store writes (", phase, ")"))
  if (any(grepl(feat_re, s))) return(paste0("features (", phase, ")"))
  paste0(phase, " (other)")
}
rows <- list()
for (f in list.files(dir, pattern = "^rprof_.*[.]out$", full.names = TRUE)) {
  tag <- sub("^rprof_(.*)[.]out$", "\\1", basename(f))
  arm <- sub("_.*", "", tag); shape <- sub("^[^_]*_", "", tag)
  wall <- utils::read.csv(file.path(dir, sprintf("profile_%s.csv", tag)), stringsAsFactors = FALSE)
  work <- wall$work[[1L]]
  wc <- wall[wall$kind == "wall_clock", ]
  total <- sum(wc$seconds[wc$name %in% c("snapshot_create", "snapshot_open_verify", "experiment", "run", "results")])
  lines <- readLines(f)
  lines <- lines[!grepl("^sample.interval=", lines)]
  st <- lapply(strsplit(lines, " ", fixed = TRUE), function(s) gsub('"', "", s))
  st <- st[lengths(st) > 0L & !vapply(st, function(s) identical(s, "Rprof"), NA)]
  in_fold <- vapply(st, function(s) "ledgr_fold_envelope" %in% s, NA)
  idx <- seq_along(st)
  ff <- if (any(in_fold)) min(idx[in_fold]) else Inf
  phase <- ifelse(in_fold, "fold", ifelse(idx < ff, "setup", "finalisation"))
  stage <- vapply(idx, function(i) classify(st[[i]], phase[[i]]), "")
  tab <- table(stage)
  rows[[tag]] <- rbind(
    data.frame(arm = arm, shape = shape, kind = "stage_share", name = names(tab),
      samples = as.integer(tab), seconds = round(as.numeric(tab) / length(stage) * total, 3), stringsAsFactors = FALSE),
    data.frame(arm = arm, shape = shape, kind = "wall_clock", name = wc$name, samples = NA_integer_,
      seconds = round(wc$seconds, 3)),
    data.frame(arm = arm, shape = shape, kind = "ledgr_backtest_bench_mean",
      name = wall$name[wall$kind == "ledgr_backtest_bench_mean"], samples = NA_integer_,
      seconds = round(wall$seconds[wall$kind == "ledgr_backtest_bench_mean"], 3)))
  rows[[tag]]$work <- work
}
out <- do.call(rbind, rows); rownames(out) <- NULL
utils::write.csv(out, file.path(dir, "profile.csv"), row.names = FALSE)
for (tag in names(rows)) {
  r <- rows[[tag]]
  cat("\n==", tag, r$work[[1L]], "\n")
  print(r[r$kind != "ledgr_backtest_bench_mean" | TRUE, c("kind", "name", "samples", "seconds")], row.names = FALSE)
}
