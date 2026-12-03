# Cut 29, LDG-3295: the draft disposition table from the two suite reviews and run 1
# (combined with its supplemental run). One row per block: both reviewers' decisions,
# targets and reasons, the proposed decision and its basis. The maintainer decides.
#   agree        both reviewers chose the same decision (merge: the Claude target, else Codex's)
#   sole         the block is the only run-1 detector of a fault and a reviewer would delete it
#                -> keep (a merge moves the detecting assertion and stays a merge)
#   merge        one merges, the other deletes or keeps -> merge into the named target, when that
#                target is itself proposed keep or review (the assertion survives)
#   review_rule  one reviewer proposes the review lane and the block starts workers or reads
#                real data (proposed decision: review)
#   conflict     anything else; decided by the maintainer from both reasons
# Fails closed (nonzero exit, nothing written): an undecided conflict, a merge that does not end
# at a kept or review block (missing target, dangling or cyclic chain), or a fault of run 1 that
# loses every detector. Survivors are keep and review blocks, and merges ending at one.
#
# The accepted table (2026-11-30) is reproduced by:
#   Rscript dispose.R --inventory=evidence/ldg3294/inventory.csv
#     --corrected=evidence/ldg3294/inventory_trace_corrected.csv
#     --claude=evidence/ldg3295/claude/dispositions.csv --codex=evidence/ldg3295/codex/dispositions.csv
#     --detect=evidence/ldg3294/run1_combined/block_by_fault.csv
#     --adjudication=evidence/ldg3295/adjudication/adjudication.csv --overrides=overrides.csv --out=<dir>
# --corrected overlays the corrected trace columns (scope_fns_entered, envelope_calls,
# worker_starts) on the frozen inventory by (file, line); every other column stays frozen.
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
out <- arg("out")
inv <- rd(arg("inventory")); a <- rd(arg("claude")); b <- rd(arg("codex")); bf <- rd(arg("detect"))
if (length(grep("^--corrected=", argv))) {
  cor <- rd(arg("corrected")); j <- match(paste(cor$file, cor$line), paste(inv$file, inv$line))
  if (anyNA(j) || anyDuplicated(j) || any(cor$title != inv$title[j])) stop("--corrected keys do not match the inventory", call. = FALSE)
  inv$scope_fns_entered[j] <- cor$scope_fns_entered; inv$envelope_calls[j] <- cor$envelope_calls; inv$worker_starts[j] <- cor$worker_starts
}
k <- function(x) paste(x$file, x$line)
ia <- match(k(inv), k(a)); ib <- match(k(inv), k(b))
stopifnot(!anyNA(ia), !anyNA(ib))
t <- data.frame(file = inv$file, line = inv$line, title = inv$title, block_id = inv$block_id, class = inv$class,
  lines = inv$lines, seconds = inv$seconds, profile = inv$profile,
  claude = a$decision[ia], claude_target = a$target[ia], codex = b$decision[ib], codex_target = b$target[ib])
# Sole detectors after the combined run 1 (error-sensitive detections included; see the summary).
det <- do.call(rbind, lapply(seq_len(nrow(bf)), function(r) data.frame(file = bf$file[[r]], title = bf$title[[r]],
  fault = strsplit(bf$fault[[r]], ";", fixed = TRUE)[[1L]])))
det <- det[!grepl("^control_", det$fault), ]
n_by_fault <- table(det$fault)
sole <- det[det$fault %in% names(n_by_fault)[n_by_fault == 1L], ]
t$sole_faults <- vapply(paste(t$file, t$title), function(x) paste(sole$fault[paste(sole$file, sole$title) == x], collapse = ";"), "")
t$detects <- vapply(paste(t$file, t$title), function(x) sum(paste(det$file, det$title) == x), 1L)
heavy <- inv$worker_starts > 0L | grepl("sharadar|real.data|yahoo", inv$title, ignore.case = TRUE)
t$proposed <- NA_character_; t$basis <- NA_character_; t$target <- ""
set <- function(i, d, why, tg = "") { t$proposed[i] <<- d; t$basis[i] <<- why; t$target[i] <<- tg }
for (i in seq_len(nrow(t))) {
  ca <- t$claude[[i]]; cb <- t$codex[[i]]
  if (nzchar(t$sole_faults[[i]]) && "delete" %in% c(ca, cb)) set(i, "keep", "sole")
  else if (ca == cb) set(i, ca, "agree", if (ca == "merge") (if (nzchar(t$claude_target[[i]])) t$claude_target[[i]] else t$codex_target[[i]]) else "")
  else if ("review" %in% c(ca, cb) && heavy[[i]]) set(i, "review", "review_rule")
  # Keep against review is a lane question only: outside the fast lane the two agree; in it,
  # a block of 1 s or more goes to review (the speed budget), a cheaper one stays.
  else if (setequal(c(ca, cb), c("keep", "review")))
    set(i, if (t$profile[[i]] != "fast" || isTRUE(t$seconds[[i]] >= 1)) "review" else "keep", "lane")
  else if (setequal(c(ca, cb), c("merge", "review"))) set(i, "merge", "merge", if (ca == "merge") t$claude_target[[i]] else t$codex_target[[i]])
  else if ("merge" %in% c(ca, cb) && all(c(ca, cb) %in% c("merge", "delete", "keep"))) set(i, "merge", "merge", if (ca == "merge") t$claude_target[[i]] else t$codex_target[[i]])
  else set(i, "conflict", "conflict")
}
# Conflicts take the adjudicator's decision when one is given (--adjudication=<csv: file, line,
# decision, target, reason>).
adj_f <- grep("^--adjudication=", argv, value = TRUE)
if (length(adj_f)) {
  adj <- rd(sub("^--adjudication=", "", adj_f[[1L]])); j <- match(k(t), k(adj))
  w <- which(t$proposed == "conflict" & !is.na(j))
  t$proposed[w] <- adj$decision[j[w]]; t$target[w] <- adj$target[j[w]]; t$basis[w] <- "adjudicated"
  t$adjudication_reason <- ""; t$adjudication_reason[w] <- adj$reason[j[w]]
}
# Overrides with a stated reason (--overrides=<csv: file, line, decision, target, reason>) win last.
ov_f <- grep("^--overrides=", argv, value = TRUE)
if (length(ov_f)) {
  ov <- rd(sub("^--overrides=", "", ov_f[[1L]])); j <- match(k(ov), k(t)); stopifnot(!anyNA(j))
  t$proposed[j] <- ov$decision; t$target[j] <- ov$target; t$basis[j] <- "override"
  if (is.null(t$adjudication_reason)) t$adjudication_reason <- ""
  t$adjudication_reason[j] <- ov$reason
}
# A merge must end at a block that survives. Repeated until stable: a merge whose target does
# not survive becomes keep when one reviewer kept the block (mirrored pairs: A into B, B into A);
# otherwise it follows its target's own merge (a chain); with neither it is a conflict.
addr <- paste0(t$file, ":", t$line)
tg <- function() sub(" \\[.*$", "", t$target)
steps <- 0L
repeat {
  alive <- addr[t$proposed %in% c("keep", "review", "conflict")]
  bad <- which(t$proposed == "merge" & !tg() %in% alive)
  if (!length(bad)) break
  steps <- steps + 1L
  if (steps > 10L * nrow(t)) stop("merge chains do not settle (a cycle): ", paste(addr[bad], collapse = ", "), call. = FALSE)
  i <- bad[[1L]]
  j <- match(tg()[[i]], addr)
  if ("keep" %in% c(t$claude[[i]], t$codex[[i]])) { t$proposed[i] <- "keep"; t$basis[i] <- "merge_target_gone_kept"; t$target[i] <- "" }
  else if (!is.na(j) && t$proposed[[j]] == "merge" && !identical(t$target[[j]], t$target[[i]]) && tg()[[j]] != addr[[i]]) {
    t$target[i] <- t$target[[j]]; t$basis[i] <- "merge_chain"
  } else if (!is.na(j) && t$proposed[[j]] == "delete") {
    # The target was deleted as covered or unneeded; the source goes with it (the fault check
    # below confirms nothing it detects loses its last detector).
    t$proposed[i] <- "delete"; t$basis[i] <- "merge_target_deleted"; t$target[i] <- ""
  } else { t$proposed[i] <- "conflict"; t$basis[i] <- "merge_target_not_kept" }
}
# Safety checks before anything is written, independent of who decided.
kept_addr <- addr[t$proposed %in% c("keep", "review")]
merge_ok <- t$proposed == "merge" & tg() %in% kept_addr
surv <- paste(t$file, t$title)[t$proposed %in% c("keep", "review") | merge_ok]
lost <- setdiff(unique(det$fault), unique(det$fault[paste(det$file, det$title) %in% surv]))
dangling <- addr[t$proposed == "merge" & !merge_ok]
undecided <- addr[!t$proposed %in% c("keep", "review", "merge", "delete")]
cat(sprintf("check: faults losing every detector: %d; merges not ending at a kept or review block: %d; undecided: %d\n",
            length(lost), length(dangling), length(undecided)))
if (length(lost) || length(dangling) || length(undecided))
  stop("refused: ", paste(c(if (length(lost)) paste("lost:", paste(lost, collapse = ", ")),
    if (length(dangling)) paste("dangling:", paste(dangling, collapse = ", ")),
    if (length(undecided)) paste("undecided:", paste(undecided, collapse = ", "))), collapse = "; "), call. = FALSE)
dir.create(out, recursive = TRUE, showWarnings = FALSE)
utils::write.csv(t, file.path(out, "disposition_draft.csv"), row.names = FALSE)
# The table in the acceptance's form: block, file, decision, reason, merge target; the reason is
# the adjudicator's or the override's, else the reason of the reviewer whose decision it is,
# else the rule that settled it.
ra <- a$reason[ia]; rb <- b$reason[ib]
rule_text <- c(lane = "Lane only: outside the fast lane review and keep agree; in it, 1 s or more goes to review.",
  merge = "One reviewer merges; the merge preserves the assertion in a surviving block.",
  merge_chain = "Merge chain followed to the surviving block at its end.",
  merge_target_gone_kept = "One reviewer keeps it and its merge target does not survive.",
  merge_target_deleted = "Its merge target was deleted as covered or unneeded; nothing it detects loses its last detector.",
  review_rule = "Starts workers or reads real data: review lane (maintainer rule).",
  sole = "Only detector of a registered fault in run 1.")
reason <- ifelse(nzchar(t$adjudication_reason %||% ""), t$adjudication_reason,
          ifelse(t$basis %in% names(rule_text), unname(rule_text[t$basis]), ""))
own <- ifelse(t$proposed == t$claude, ra, ifelse(t$proposed == t$codex, rb, ""))
reason <- ifelse(t$basis == "agree" | (!nzchar(reason) & nzchar(own)), own, ifelse(nzchar(own), paste(reason, own), reason))
utils::write.csv(data.frame(block_id = t$block_id, file = t$file, line = t$line, title = t$title, class = t$class,
  decision = t$proposed, target = ifelse(t$proposed == "merge", t$target, ""), reason = reason,
  claude = t$claude, codex = t$codex, basis = t$basis), file.path(out, "disposition.csv"), row.names = FALSE)
cat("proposed:\n"); print(table(t$basis, t$proposed))
cat("\nlines by proposed:\n"); print(tapply(t$lines, t$proposed, sum))
cat("\nfast seconds by proposed:\n"); print(round(tapply(ifelse(t$profile == "fast", t$seconds, 0), t$proposed, sum, na.rm = TRUE), 1))
