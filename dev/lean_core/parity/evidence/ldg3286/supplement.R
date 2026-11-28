# LDG-3286: the supplemented inventory. Starts from the approved LDG-3280
# inventory (ldg3280/census/inventory.csv, left unchanged), applies the row
# reconciliation (reconcile/reconcile.csv), the maintainer's decisions of
# 2026-11-28 and the cross-links the census found, and appends the new rows
# (new/new_rows.csv). Writes inventory.csv here: the inventory Cut 28 applies.
#   Rscript supplement.R
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
rd <- function(p) utils::read.csv(p, stringsAsFactors = FALSE, colClasses = "character", na.strings = character(), encoding = "UTF-8")
inv <- rd(file.path(here, "..", "ldg3280", "census", "inventory.csv"))
rec <- rd(file.path(here, "reconcile", "reconcile.csv"))
new <- rd(file.path(here, "new", "new_rows.csv"))
stopifnot(identical(sort(rec$row_id), sort(inv$row_id)), !any(new$row_id %in% inv$row_id))
inv$ldg3286 <- ""
fields <- c("handling", "target_or_authority", "justification", "question")
for (k in which(rec$status == "corrected")) {
  i <- match(rec$row_id[k], inv$row_id)
  for (f in fields) if (nzchar(rec[[f]][k])) inv[[f]][i] <- rec[[f]][k]
  inv$ldg3286[i] <- paste("corrected:", rec$reason[k])
}
inv$ldg3286[inv$row_id %in% rec$row_id[rec$status == "confirmed"]] <- "confirmed against the final plan"
set <- function(id, field, value) { i <- match(id, inv$row_id); stopifnot(!is.na(i)); inv[[field]][i] <<- value }
add <- function(id, field, text) { i <- match(id, inv$row_id); stopifnot(!is.na(i)); inv[[field]][i] <<- trimws(paste(inv[[field]][i], text)) }
DEC <- "maintainer decision 2026-11-28 (WS48, 'agreed to both')"
CTX <- paste("The fold's context builder becomes an internal package function (ledgr_pulse_context_build, name map) that the envelope and",
  "the rebuilt ledgr_pulse_context() both call; it takes an optional feature projection (projection, pulse index, feature ids, active alias map),",
  "so direct tests keep their fixtures. The ledgr_invalid_alias_map refusal keeps its witness at that builder's entry.")
# The maintainer's decisions.
for (id in c("R035", "R107")) {
  k <- match(id, rec$row_id)
  set(id, "target_or_authority", sub("pending the maintainer's answer\\.?", paste0("the direct half calls ledgr_pulse_context_build() with the same inputs and oracle (", DEC, "). ", CTX), rec$target_or_authority[k]))
  set(id, "question", ""); set(id, "ldg3286", paste("decided:", DEC))
}
k <- match("R043", rec$row_id)
set("R043", "handling", "c")
set("R043", "target_or_authority", paste(rec$target_or_authority[k], "Decided (", DEC, "): the whole block retires, the stop-result half too; R172 witnesses that each stop applies once, and the rebuilt LTB-0279 (R044) guards the stages' state. The claims-registry entry LCL-0276 retires with its only detecting block (registry_rewrites.R)."))
set("R043", "question", ""); set("R043", "ldg3286", paste("decided:", DEC))
k <- match("R172", rec$row_id)
set("R172", "target_or_authority", paste(rec$target_or_authority[k], "Settled by the seam seed's review (S9): exact counts, clean (2,2,2) and the processed-increment mutant (2,2,4), a separate duplicated-stopped-row control, and the caller scan replaced by the rebuilt stage ownership check."))
set("R172", "question", ""); set("R172", "ldg3286", "settled by the seam seed review S9")
k <- match("R168", rec$row_id)
set("R168", "target_or_authority", paste(rec$target_or_authority[k],
  "Decided (maintainer 2026-11-28, 'agreed'; pulse plumbing amendment 'the order inside P4'): R9 is amended so P4 writes the leg columns with the compact rows before the sequence advances; no code change. The block checks book and rows with legs, sequence, positions, cash through actual state observations, keeps the early sequence and early positions controls (including an early positions write that leaves the later assignment intact), adds moved-statement controls, and rebuilds the swapped-pair comparator for the final field set (seam seed v2 Section 7, R168)."))
set("R168", "question", "")
set("R168", "ldg3286", "decided: the maintainer's R9 amendment (2026-11-28)")
# R081 (supplement review F4): the approved LR-18 disposition stands. The
# reconciliation had followed the refusal census's first version, which kept
# the payload checks in production by default; the census now follows LR-18
# (ldg3285 placement_check.R, call_placements.csv).
k <- match("R081", rec$row_id); i <- match("R081", inv$row_id)
a0 <- rd(file.path(here, "..", "ldg3280", "census", "inventory.csv"))
j <- match("R081", a0$row_id)
set("R081", "handling", a0$handling[j]); set("R081", "target_or_authority", paste(a0$target_or_authority[j],
  "Confirmed by the supplement review (F4): the refusal census places R/backtest-runner.R::ledgr_fill_event_payload#1 and R/ledger-writer.R::ledgr_fill_input_check#1 in debug under LR-18 and pulse plumbing Section 4 (Publication and append)."))
set("R081", "justification", a0$justification[j])
set("R081", "ldg3286", "restored to its approved LR-18 disposition (supplement review F4)")
# Cross-links the census found.
for (id in c("R022", "R078", "R079")) {
  add(id, "target_or_authority", "Also (LDG-3286 census): the block calls the private runner without a prepared substrate, so it uses R202's helper (holistic A H4, B H7).")
  inv$ldg3286[match(id, inv$row_id)] <- "corrected: needs R202's prepared-substrate helper"
}
for (id in c("R182", "R186")) {
  add(id, "target_or_authority", "Also (LDG-3286 census): its substrate constructor call takes hydrated bars (R205's edit, holistic B H7).")
  inv$ldg3286[match(id, inv$row_id)] <- paste(inv$ldg3286[match(id, inv$row_id)], "; needs R205's call-site edit")
}
# The new rows, with the decisions that settle their questions.
new$ldg3286 <- "new row"
decide <- function(id, text) { i <- match(id, new$row_id); stopifnot(!is.na(i)); new$question[i] <<- ""; new$target_or_authority[i] <<- trimws(paste(new$target_or_authority[i], text)) }
for (id in c("R222", "R223", "R224", "R225")) decide(id, paste0("Decided (", DEC, "): ", CTX))
decide("R202", "Decided (LDG-3286): a test helper prepares the substrate through the one preparation function; blocks keep their configs. LTB-0564's 'validated once' is checked on the run the block measures, not on the helper's setup; the Type 1 review confirms each affected block.")
decide("R205", "Decided (LDG-3286): in-memory fixtures use the test-side hydrated-bars builder (demonstrated); no data-frame branch in the product. Class names with a lean_ prefix take the ledgr_ prefix with the functions (name map rule).")
for (id in c("R216", "R217", "R218")) decide(id, "Authority: pulse plumbing Section 4, row Lot input/book/applied ('applied-row self-consistency ... debug-only'); the merged kernel calls ledgr_lot_applied() in debug only, and the function itself is unchanged.")
decide("R226", "Decided (LDG-3286): the retired-key refusal raises class c('ledgr_retired_control', 'ledgr_invalid_args'), naming the key and its retirement, from ledgr_experiment(), ledgr_config() and the run and sweep entries; an argument passed through ... is checked by name, so no retired key is silently swallowed.")
decide("R199", "Decided (LDG-3286): the observed-mode proof runs a pass-through S1 mock of ledgr_carrier_plan() (a class (a) debug check on the plan): it is called with debug on and not with debug off.")
cols <- c(names(inv))
for (c in setdiff(cols, names(new))) new[[c]] <- ""
out <- rbind(inv[, cols], new[, cols])
extra <- new[, c("row_id", setdiff(names(new), cols))]
utils::write.csv(out, file.path(here, "inventory.csv"), row.names = FALSE, fileEncoding = "UTF-8")
utils::write.csv(extra, file.path(here, "new_rows_blocks.csv"), row.names = FALSE, fileEncoding = "UTF-8")
letters_n <- table(unlist(strsplit(out$handling, ",")))
cat("rows", nrow(out), "; letters:", paste(names(letters_n), letters_n, collapse = ", "), "\n")
cat("open questions:", paste(out$row_id[nzchar(out$question)], collapse = " "), "\n")
print(table(sub(":.*", "", out$ldg3286)))
