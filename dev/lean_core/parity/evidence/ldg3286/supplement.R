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
# Review round 1 (supplement review F1-F3, F5-F12; reconcile/round1_README.md):
# the corrected rows replace their fields (an empty field leaves it), and the
# two CW-10 replacement witnesses R229 and R230 are appended. A field the
# LDG-3280 columns lack (an old row's demonstration) is appended to its target.
r1 <- rd(file.path(here, "reconcile", "round1.csv"))
n1 <- rd(file.path(here, "new", "new_rows_round1.csv"))
stopifnot(!any(n1$row_id %in% c(inv$row_id, new$row_id)), all(r1$row_id %in% c(inv$row_id, new$row_id)), !anyDuplicated(r1$row_id))
n1$ldg3286 <- "new row (review round 1)"
stopifnot(setequal(names(n1), names(new)))
new <- rbind(new, n1[, names(new)])
for (k in seq_len(nrow(r1))) {
  id <- r1$row_id[k]; old <- id %in% inv$row_id
  d <- if (old) inv else new
  i <- match(id, d$row_id)
  for (f in setdiff(names(r1), c("row_id", "status", "reason"))) {
    v <- r1[[f]][k]
    if (!nzchar(v)) next
    if (f %in% names(d)) d[[f]][i] <- v
    else d$target_or_authority[i] <- trimws(paste0(d$target_or_authority[i], " ", tools::toTitleCase(gsub("_", " ", f)), " (review round 1): ", v))
  }
  prev <- d$ldg3286[i]
  note <- paste("corrected in review round 1:", r1$reason[k])
  d$ldg3286[i] <- if (startsWith(prev, "decided") || startsWith(prev, "settled") || startsWith(prev, "restored")) paste0(prev, "; ", note) else note
  if (old) inv <- d else new <- d
}
# Seed v3 accepted by the maintainer on 2026-11-28 ('1: accepted').
SEED_OPEN <- "Seam rows bind only once the maintainer accepts seam seed v3 (LDG-3284)."
SEED_DONE <- "Seam seed v3 accepted by the maintainer on 2026-11-28 (LDG-3284)."
for (d in c("inv", "new")) {
  z <- get(d)
  for (f in names(z)) z[[f]] <- gsub(SEED_OPEN, SEED_DONE, z[[f]], fixed = TRUE)
  z$question <- trimws(gsub("Seam rows also await seed v3's acceptance.", "", z$question, fixed = TRUE))
  assign(d, z)
}
i <- match("R198", new$row_id); stopifnot(new$question[i] == "Accepted only with the seed; the helper's exact text is LDG-3291's.")
new$question[i] <- "The helper's exact text is LDG-3291's (seed v3 accepted 2026-11-28)."
# The maintainer's answers on review round 1 (2026-11-28: 'b' on R229, then
# 'yes to the others as well'; tickets.yml Cut 28 amendment_ws48 (6)).
DEC1 <- "maintainer decision 2026-11-28 (WS48 review round 1, 'yes to the others as well'; amendment_ws48 (6))"
for (id in c("R040", "R087", "R162", "R172")) {
  i <- match(id, inv$row_id); stopifnot(nzchar(inv$question[i]))
  inv$target_or_authority[i] <- paste0(inv$target_or_authority[i], " Approved (", DEC1, "): ",
    switch(id, R040 = "the companion run.", R087 = "the b companion fold.", R162 = "the added fl/nf premature-write control.",
      R172 = "the caller-scan half retires, replaced by the rebuilt ownership check."))
  inv$question[i] <- ""; inv$ldg3286[i] <- paste0(inv$ldg3286[i], "; decided: ", DEC1)
}
i <- match("R229", new$row_id); stopifnot(nzchar(new$question[i]))
new$handling[i] <- "c"
new$test[i] <- "[no block] the context read method's name guard on invalid names (CW-10 read_fast_path)"
new$target_or_authority[i] <- paste("Retired, no block written: maintainer decision 2026-11-28 (WS48 review round 1, option b; amendment_ws48 (6)).",
  "No public call can pass these names (a $ call cannot pass NA, an empty string, two names or a number), so the read_fast_path fault retires harness-only",
  "(ldg3285 dispositions.csv). The probe that found this stays as evidence: reconcile/probes/R229_R230/cw10_probe.csv.")
for (f in c("asserts", "after_block", "replacement_detector", "registered_witness", "demonstration")) new[[f]][i] <- "(none: retired)"
new$question[i] <- ""; new$ldg3286[i] <- paste0(new$ldg3286[i], "; decided: retired harness-only (option b)")
# The census's round 2 (new/census_round1_README.md): the plan=change subjects,
# value and string spellings and top-level scan constants the first census
# missed. 711 units decided (new/census_round1_dispositions.csv); three new
# rows. Their two questions are settled by the rule that no detector is
# weakened (AGENTS.md): each alternative would narrow an existing scan.
n2 <- rd(file.path(here, "new", "new_rows_round2.csv"))
stopifnot(identical(n2$row_id, c("R231", "R232", "R233")), !any(n2$row_id %in% c(inv$row_id, new$row_id)))
n2$ldg3286 <- "new row (census round 2)"
stopifnot(setequal(names(n2), names(new)))
new <- rbind(new, n2[, names(new)])
settle2 <- function(id, text) { i <- match(id, new$row_id); stopifnot(nzchar(new$question[i])); new$question[i] <<- ""
  new$target_or_authority[i] <<- paste(new$target_or_authority[i], text); new$ldg3286[i] <<- paste0(new$ldg3286[i], "; settled: no detector weakened") }
settle2("R231", paste("Settled (LDG-3286): D9 extends to the terminal transfer as R158 extends D1, under R158's approved rule; keeping D9 on its five",
  "functions would drop its publication claim without authority. The eight batch-level list sites found on the candidate today",
  "(new/probes_round2/ws4a_rows_probe.txt) are judged on LDG-3290's final terminal code: each kept one stays per batch of at most 'bound'",
  "rows, never per fill, and any new one goes to the maintainer. The split by contiguous event runs in ledgr_facts_emit is checked there",
  "for a fill population whose events interleave with other kinds, where runs could shrink toward one fill."))
# Supplement re-review 1, N1: LR-18 moves only the installer's shape
# assertion; the installation, its coercion and its three position sources
# stay in production (ldg3285 call_placements.csv checks both).
i <- match("R232", new$row_id)
new$after_block[i] <- paste("The same three entries, all kept: LR-18 wraps only the shape assertion in debug; the installation, the as.numeric() coercion and",
  "the positions assignment stay in production. Any other representation change needs its own authority. Plus",
  "testthat::expect_gt(length(ws4a_d11_hits(list(ledgr_carrier_settlement_install = ws4a_inject(fns$ledgr_carrier_settlement_install, \"fold_state$positions <- planned\")))), 0L)")
new$target_or_authority[i] <- paste(sub("Re-derive the three settlement_install entries on the switched function, by the rule R133 applies to the rejection source: an entry whose statement leaves with the debug-only check leaves the list with that reason; an entry that stays stays; a new positions write that does not read net_by_inst goes to the maintainer.",
  "Keep the three settlement_install entries: LR-18 moves only the shape assertion into debug, and no source statement leaves with it (supplement re-review 1, N1); a new positions write that does not read net_by_inst goes to the maintainer.",
  new$target_or_authority[i], fixed = TRUE), "The production call of the installer and the debug placement of its assertion are checked by ldg3285 call_placements.csv (switch_check.R).")
stopifnot(grepl("supplement re-review 1, N1", new$target_or_authority[i], fixed = TRUE))
new$ldg3286[i] <- paste0(new$ldg3286[i], "; corrected in re-review 1 (N1)")
settle2("R233",paste("Settled (LDG-3286): R170's retarget adds the lean functions and keeps the three kept members; dropping them would narrow the scan",
  "without authority."))
# The question column of an LDG-3280 row keeps the question its recorded
# decision answered (the decision is in target_or_authority), and a new row's
# question can be a condition LDG-3291 checks. These rows wait on the maintainer.
AWAITING <- character()
cols <- c(names(inv))
for (c in setdiff(cols, names(new))) new[[c]] <- ""
out <- rbind(inv[, cols], new[, cols])
extra <- new[, c("row_id", setdiff(names(new), cols))]
utils::write.csv(out, file.path(here, "inventory.csv"), row.names = FALSE, fileEncoding = "UTF-8")
utils::write.csv(extra, file.path(here, "new_rows_blocks.csv"), row.names = FALSE, fileEncoding = "UTF-8")
letters_n <- table(unlist(strsplit(out$handling, ",")))
cat("rows", nrow(out), "; letters:", paste(names(letters_n), letters_n, collapse = ", "), "\n")
stopifnot(all(nzchar(out$question[match(AWAITING, out$row_id)])))
cat("awaiting the maintainer:", if (length(AWAITING)) paste(AWAITING, collapse = " ") else "none", "\n")
cat("question text kept (answered decisions or LDG-3291 conditions):", paste(setdiff(out$row_id[nzchar(out$question)], AWAITING), collapse = " "), "\n")
print(table(sub(":.*", "", out$ldg3286)))
