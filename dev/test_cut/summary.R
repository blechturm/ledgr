# Cut 29, LDG-3294 / LDG-3298: classifies every block of every fault run
# against the clean run of the same execution condition.
#   detected        the block passes clean, reached the fault (in the block
#                   or its file's setup) and fails with an assertion, or with
#                   an error matching the fault's registered signal;
#   wrong_signal    reached and failing, but only with errors that do not
#                   match the registered signal (not counted);
#   unrelated       failing without having reached the fault, or failing in
#                   the clean run too (not counted);
#   harness         the block is missing from the fault run, or the run
#                   failed to install or aborted (never counted).
# Per fault: detected (at least one detection), missed (reached, none),
# unreached (never reached), harness. The value fault has no marker; its
# failing blocks count when they pass clean.
#
#   Rscript summary.R --runs=<runs dir> --faults=<faults dir> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
runs <- arg("runs"); out <- arg("out"); dir.create(out, recursive = TRUE, showWarnings = FALSE)
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
faults <- rd(file.path(arg("faults"), "faults.csv"))
# A fault registered in two registries (fill_price_ulp) is one fault: one row, registries joined.
reg <- tapply(faults$registry, faults$fault, function(z) paste(unique(z), collapse = ";"))
faults <- faults[!duplicated(faults$fault), ]; faults$registry <- unname(reg[faults$fault])
sel <- rd(file.path(runs, "selection.csv"))
clean <- list()
for (f in list.files(runs, "^clean_d[01]_b[0-9]+[.]csv$", full.names = TRUE)) clean[[sub("[.]csv$", "", basename(f))]] <- rd(f)
rows <- list(); per <- list()
for (k in seq_len(nrow(sel))) {
  s <- sel[k, ]
  base <- sprintf("fault_%s_d%d_b%d", s$fault, s$debug, s$bound)
  meta_f <- file.path(runs, paste0(base, "_meta.csv"))
  cl <- clean[[sprintf("clean_d%d_b%d", s$debug, s$bound)]]
  files <- strsplit(s$files, ";")[[1L]]
  expect <- cl[cl$file %in% files, ]
  if (!file.exists(meta_f)) { per[[k]] <- data.frame(fault = s$fault, debug = s$debug, bound = s$bound, outcome = "harness", note = "no run record",
    detections = 0L, wrong_signal = 0L, unrelated = 0L, reached_blocks = 0L, blocks = 0L); next }
  meta <- rd(meta_f)
  r <- if (file.exists(file.path(runs, paste0(base, ".csv")))) rd(file.path(runs, paste0(base, ".csv"))) else data.frame()
  signal <- faults$signal[faults$fault == s$fault]; signal <- if (length(signal) && !is.na(signal)) signal else ""
  valuef <- identical(s$fault, "reason_levels_swapped")
  key_e <- paste(expect$file, expect$title, sep = "\t")
  if (nrow(r)) {
    key_r <- paste(r$file, r$title, sep = "\t")
    cs <- expect$status[match(key_r, key_e)]
    reached <- as.logical(r$reached) | as.logical(r$setup_reached)
    if (valuef) reached <- rep(TRUE, nrow(r))
    err_ok <- if (identical(signal, ".")) rep(TRUE, nrow(r)) else if (nzchar(signal)) grepl(signal, r$message, perl = TRUE) else rep(FALSE, nrow(r))
    cls <- ifelse(r$status != "fail", r$status,
           ifelse(is.na(cs) | cs != "pass", "unrelated",
           ifelse(!reached, "unrelated",
           ifelse(grepl("assertion", r$kinds) | err_ok, "detected", "wrong_signal"))))
    r$class <- cls; r$clean_status <- cs
    rows[[k]] <- cbind(debug = s$debug, bound = s$bound, r[, c("fault", "file", "title", "status", "clean_status", "reached", "setup_reached", "kinds", "class", "message")])
  }
  missing <- if (nrow(r)) sum(!key_e %in% paste(r$file, r$title, sep = "\t")) else nrow(expect)
  nd <- if (nrow(r)) sum(r$class == "detected") else 0L
  anyreach <- if (nrow(r)) any(as.logical(r$reached) | as.logical(r$setup_reached)) else FALSE
  outcome <- if (meta$status != "ok") "harness" else if (nd > 0L) "detected" else if (valuef || anyreach) "missed" else "unreached"
  per[[k]] <- data.frame(fault = s$fault, debug = s$debug, bound = s$bound, outcome = outcome,
    note = paste0(meta$status, if (!is.na(meta$note) && nzchar(meta$note)) paste0(": ", meta$note) else "", if (missing) paste0("; ", missing, " expected blocks missing") else ""),
    detections = nd, wrong_signal = if (nrow(r)) sum(r$class == "wrong_signal") else 0L, unrelated = if (nrow(r)) sum(r$class == "unrelated") else 0L,
    reached_blocks = if (nrow(r)) sum(as.logical(r$reached)) else 0L, blocks = nrow(r))
}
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
bf <- aggregate(fault ~ file + title, det, function(z) paste(sort(unique(z)), collapse = ";"))
bf$n_faults <- lengths(strsplit(bf$fault, ";"))
bf$error_sensitive <- paste(bf$file, bf$title, sep = "\t") %in% sens
utils::write.csv(bf, file.path(out, "block_by_fault.csv"), row.names = FALSE)
cleanf <- do.call(rbind, lapply(names(clean), function(n) data.frame(run = n, blocks = nrow(clean[[n]]), failing = sum(clean[[n]]$status == "fail"))))
utils::write.csv(cleanf, file.path(out, "clean_runs.csv"), row.names = FALSE)
cat("clean runs:\n"); print(cleanf, row.names = FALSE)
cat("\nfault outcomes:\n"); print(table(per$kind, per$outcome))
cat(sprintf("\n%d detecting blocks (%d error-sensitive); %d faults detected by exactly one block; weak_only: %s\n", nrow(bf),
            sum(bf$error_sensitive), sum(vapply(split(det$file, det$fault), function(z) length(z) == 1L, logical(1L))),
            paste(per$fault[per$weak_only], collapse = ", ")))
