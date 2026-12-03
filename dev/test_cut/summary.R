# Cut 29, LDG-3294 / LDG-3298: classifies every block of every fault run
# against the clean run of the same execution condition.
#   detected        the block passes clean, reached the fault (in the block
#                   or anywhere in its file's own code before it) and fails
#                   with an assertion, or with an error matching the fault's
#                   registered signal;
#   wrong_signal    reached and failing, but only with errors that do not
#                   match the registered signal (not counted);
#   unrelated       failing without having reached the fault, or failing in
#                   the clean run too (not counted);
#   harness         the run failed to install, aborted, lacks an expected
#                   block, or its metadata or rows carry another fault,
#                   debug or bound than its selection row; nothing of such
#                   a run is credited.
# Per fault: detected (at least one detection), missed (reached, none),
# unreached (never reached), harness. The value fault has no marker; its
# failing blocks count when they pass clean.
#
# Fails closed (nonzero exit, no output): a clean run that did not run "ok",
# whose metadata names another condition than its record, or whose rows are
# not its metadata's count; a selection row without its clean condition. Failing clean blocks are gated by
# check_clean.R against clean_exclusions.csv; their fault-run failures class as unrelated.
#
# Setup reach is the file's own code before the block. fault_run.R records it
# for the whole file from 2026-11-30; earlier records kept it only for the
# first block after the setup code, so it is rebuilt here as the running OR
# within each run and file (exact for both kinds of record).
#
#   Rscript summary.R --runs=<runs dir> --faults=<faults dir> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
runs <- arg("runs"); out <- arg("out")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
faults <- rd(file.path(arg("faults"), "faults.csv"))
# A fault registered in two registries (fill_price_ulp) is one fault: one row, registries joined.
reg <- tapply(faults$registry, faults$fault, function(z) paste(unique(z), collapse = ";"))
faults <- faults[!duplicated(faults$fault), ]; faults$registry <- unname(reg[faults$fault])
sel <- rd(file.path(runs, "selection.csv"))
setup_running <- function(r) {
  if (!nrow(r)) return(r)
  r$setup_reached <- as.logical(r$setup_reached)
  g <- paste(r$fault, r$file)
  r$setup_reached <- as.logical(stats::ave(as.integer(r$setup_reached), g, FUN = cummax))
  r
}
clean <- list()
for (f in list.files(runs, "^clean_d[01]_b[0-9]+[.]csv$", full.names = TRUE)) {
  n <- sub("[.]csv$", "", basename(f)); m <- rd(file.path(runs, paste0(n, "_meta.csv")))
  if (any(m$status != "ok")) stop(n, ": the clean run did not run ok (", paste(m$status, collapse = ", "), ")", call. = FALSE)
  if (any(m$fault != "clean" | sprintf("clean_d%d_b%d", as.integer(m$debug), as.integer(m$bound)) != n))
    stop(n, ": metadata condition ", paste(unique(paste(m$fault, m$debug, m$bound)), collapse = ", "), " is not this record's", call. = FALSE)
  clean[[n]] <- rd(f)  # failing clean blocks are gated by check_clean.R (listed exclusions) and class as unrelated here
  if (any(clean[[n]]$fault != "clean")) stop(n, ": block rows of a fault run in the clean record", call. = FALSE)
  if (nrow(clean[[n]]) != sum(m$blocks)) stop(n, ": ", nrow(clean[[n]]), " block rows but its metadata reports ", sum(m$blocks), call. = FALSE)
}
need <- unique(sprintf("clean_d%d_b%d", sel$debug, sel$bound))
if (length(setdiff(need, names(clean)))) stop("no clean run for: ", paste(setdiff(need, names(clean)), collapse = ", "), call. = FALSE)
# The clean reference must cover every file each fault of its condition selects.
for (k in seq_len(nrow(sel))) {
  cn <- sprintf("clean_d%d_b%d", sel$debug[[k]], sel$bound[[k]])
  gap <- setdiff(strsplit(sel$files[[k]], ";")[[1L]], clean[[cn]]$file)
  if (length(gap)) stop(cn, " lacks files ", sel$fault[[k]], " selects: ", paste(gap, collapse = ", "), call. = FALSE)
}
rows <- list(); per <- list()
for (k in seq_len(nrow(sel))) {
  s <- sel[k, ]
  base <- sprintf("fault_%s_d%d_b%d", s$fault, s$debug, s$bound)
  meta_f <- file.path(runs, paste0(base, "_meta.csv"))
  cl <- clean[[sprintf("clean_d%d_b%d", s$debug, s$bound)]]
  files <- strsplit(s$files, ";")[[1L]]
  expect <- cl[cl$file %in% files, ]
  key_e <- unique(paste(expect$file, expect$title, sep = "\t"))
  if (!file.exists(meta_f)) { per[[k]] <- data.frame(fault = s$fault, debug = s$debug, bound = s$bound, outcome = "harness", note = "no run record",
    detections = 0L, wrong_signal = 0L, unrelated = 0L, reached_blocks = 0L, blocks = 0L); next }
  meta <- rd(meta_f)
  r <- if (file.exists(file.path(runs, paste0(base, ".csv")))) setup_running(rd(file.path(runs, paste0(base, ".csv")))) else data.frame()
  missing <- if (nrow(r)) sum(!key_e %in% paste(r$file, r$title, sep = "\t")) else length(key_e)
  # A record whose metadata or rows carry another condition than its selection row earns nothing.
  mismatch <- any(meta$fault != s$fault | as.integer(meta$debug) != s$debug | as.integer(meta$bound) != s$bound) ||
    (nrow(r) > 0L && any(r$fault != s$fault))
  if (mismatch) meta$note <- paste0("condition mismatch: ", paste(unique(paste(meta$fault, meta$debug, meta$bound)), collapse = ", "))
  harness <- any(meta$status != "ok") || missing > 0L || nrow(r) != sum(meta$blocks) || mismatch
  signal <- faults$signal[faults$fault == s$fault]; signal <- if (length(signal) && !is.na(signal)) signal else ""
  valuef <- identical(s$fault, "reason_levels_swapped")
  if (nrow(r)) {
    key_r <- paste(r$file, r$title, sep = "\t")
    cs <- expect$status[match(key_r, paste(expect$file, expect$title, sep = "\t"))]
    reached <- as.logical(r$reached) | r$setup_reached
    if (valuef) reached <- rep(TRUE, nrow(r))
    err_ok <- if (identical(signal, ".")) rep(TRUE, nrow(r)) else if (nzchar(signal)) grepl(signal, r$message, perl = TRUE) else rep(FALSE, nrow(r))
    cls <- ifelse(r$status != "fail", r$status,
           ifelse(is.na(cs) | cs != "pass", "unrelated",
           ifelse(!reached, "unrelated",
           ifelse(grepl("assertion", r$kinds) | err_ok, "detected", "wrong_signal"))))
    if (harness) cls[cls %in% c("detected", "wrong_signal", "unrelated")] <- "harness"
    r$class <- cls; r$clean_status <- cs
    rows[[k]] <- cbind(debug = s$debug, bound = s$bound, r[, c("fault", "file", "title", "status", "clean_status", "reached", "setup_reached", "kinds", "class", "message")])
  }
  nd <- if (nrow(r)) sum(r$class == "detected") else 0L
  anyreach <- if (nrow(r)) any(as.logical(r$reached) | r$setup_reached) else FALSE
  outcome <- if (harness) "harness" else if (nd > 0L) "detected" else if (valuef || anyreach) "missed" else "unreached"
  per[[k]] <- data.frame(fault = s$fault, debug = s$debug, bound = s$bound, outcome = outcome,
    note = paste0(paste(unique(meta$status), collapse = ","), if (!is.na(meta$note[[1L]]) && nzchar(meta$note[[1L]])) paste0(": ", meta$note[[1L]]) else "",
                  if (missing) paste0("; ", missing, " expected blocks missing") else ""),
    detections = nd, wrong_signal = if (nrow(r)) sum(r$class == "wrong_signal") else 0L, unrelated = if (nrow(r)) sum(r$class == "unrelated") else 0L,
    reached_blocks = if (nrow(r)) sum(as.logical(r$reached)) else 0L, blocks = nrow(r))
}
dir.create(out, recursive = TRUE, showWarnings = FALSE)
per <- do.call(rbind, per)
per <- merge(per, faults[, c("fault", "registry", "kind", "signal")], by = "fault", all.x = TRUE)
blocks <- do.call(rbind, rows[!vapply(rows, is.null, logical(1L))])
# Error-sensitive blocks: they fail by assertion when an unrelated error is raised inside the fold
# (the two error controls; a sweep turns the error into a FAILED candidate). Their detections stay
# counted, but a fault whose every detection is error-sensitive without a signal match is flagged
# (weak_only) for a reading of the messages, and run 2 must re-detect it with the same symptom.
bkey <- paste(blocks$file, blocks$title, sep = "\t")
sens <- unique(bkey[blocks$fault %in% c("control_unrelated", "control_simple_unrelated_error") & blocks$class == "detected"])
blocks$error_sensitive <- bkey %in% sens
sg <- faults$signal[match(blocks$fault, faults$fault)]; sg[is.na(sg)] <- ""
blocks$signal_match <- nzchar(sg) & (sg == "." | mapply(function(s, m) nzchar(s) && grepl(s, m, perl = TRUE), sg, blocks$message))
strong <- blocks$class == "detected" & (!blocks$error_sensitive | blocks$signal_match)
per$weak_only <- per$outcome == "detected" & !paste(per$fault, per$debug, per$bound) %in%
  paste(blocks$fault, blocks$debug, blocks$bound)[strong]
utils::write.csv(per[order(per$kind, per$fault), ], file.path(out, "fault_outcomes.csv"), row.names = FALSE)
utils::write.csv(blocks[blocks$status == "fail", ], file.path(out, "failing_blocks.csv"), row.names = FALSE)
det <- blocks[blocks$class == "detected", ]
bf <- if (nrow(det)) aggregate(fault ~ file + title, det, function(z) paste(sort(unique(z)), collapse = ";")) else
  data.frame(file = character(), title = character(), fault = character())
bf$n_faults <- lengths(strsplit(bf$fault, ";"))
bf$error_sensitive <- paste(bf$file, bf$title, sep = "\t") %in% sens
utils::write.csv(bf, file.path(out, "block_by_fault.csv"), row.names = FALSE)
cleanf <- do.call(rbind, lapply(names(clean), function(n) data.frame(run = n, blocks = nrow(clean[[n]]), failing = sum(clean[[n]]$status == "fail"))))
utils::write.csv(cleanf, file.path(out, "clean_runs.csv"), row.names = FALSE)
cat("clean runs:\n"); print(cleanf, row.names = FALSE)
cat("\nfault outcomes:\n"); print(table(per$kind, per$outcome))
# Sole detectors counted by distinct blocks across conditions.
n_blocks <- tapply(paste(det$file, det$title), det$fault, function(z) length(unique(z)))
cat(sprintf("\n%d detecting blocks (%d error-sensitive); %d faults detected by exactly one distinct block; weak_only: %s\n", nrow(bf),
            sum(bf$error_sensitive), sum(n_blocks == 1L), paste(unique(per$fault[per$weak_only]), collapse = ", ")))
