CHANGES_REQUIRED

Type 1 focused re-review of WS117 part 1 at `417cf121` on `cut58/track1`, diff `3710783c..417cf121`. Provisional until the maintainer rereads the brief. WS114’s held patches are outside scope.

| Finding | Disposition and witness |
| --- | --- |
| F1 | **Closed.** `R/sweep-review.R:336–347` projects ranked rows by position. The duplicate-ID fixture checks both settings/return pairings, and the `...`/`..1` fixture checks the repaired headings (`test-candidate-evidence.R:184–203`). Both faults turned red. F11 covers a different key. |
| F2 | **Open · High · Cut 58 width.** The 45-wide-character grid and fold labels and the reopened 104-character sweep ID now fit, with full-value routes (`R/display-text.R:24–47`, `R/walk-forward-grid.R:119–140`, `R/walk-forward.R:432–456`, `R/sweep.R:998–1011`). Both named mutants turned red. The review’s default tibble row still reached 116 columns in a public plain-table probe at width 80. See (a). |
| F3 | **Closed.** Promotion splits physical note lines before applying the limit and abbreviates IDs at both ends (`R/promotion-context.R:319–364`). The 40-line note/long-ID fixture (`test-promotion-commit-and-audit.R:81–100`) failed under both reversions. |
| F4 | **Open · Medium · LDG-3434/3435, `contract-promotion-candidate-evidence`.** The failure keeps the class and actual message, and short settings appear for all three issue statuses (`R/sweep-review.R:134–225`, `test-selection-status-and-eligibility.R:100–159`). Message replacement, class masking and settings removal are red. For longer settings, the stored strategy preview can contain zero settings. See (b). |
| F5 | **Open · Medium · Revision 60.** Counts, warning pointer and row order precede the rows (`R/sweep.R:967–1013`, `R/run-store.R:535–541`). Removing the lead is red and the last-row warning fixture checks all three. Sixteen short parameter names in a public sweep push candidate status and every metric into pillar’s overflow list. `test-selection-status-and-eligibility.R:162–183` fits only four parameters and misses this case. |
| F6 | **Closed.** `R/display-text.R:59–75`, `R/walk-forward.R:412–422`, `R/promotion-context.R:341–383` and `R/sweep-review.R:327–333` use metric-specific units. The fold/promotion tests bind exact train and held-out percentages and the review fixture binds displayed returns. Bare fold, promotion and review units and held-out score replacement all turned red. These fold rows display scores by role. |
| F7 | **Closed.** The default quantity-step return is a scalar and the fractional return keeps its two description lines. The scope line follows each printed disclosure (`R/availability-policy.R:370,402`, `R/quantity-step.R:130–147`, `test-plan-and-result-disclosure.R:25–47`). The changed-return mutant is red and installed base parity includes the plan field. |
| F8 | **Open · Medium · Optimization shapes 2 and 5.** `R/display-text.R:145–173` groups cell positions once and prepares type metadata once. Named list lookup `p$groups[[key]]`, the repeated overlap lookup and growing `labels <- c(labels, ...)` still cause quadratic key work for sparse disjoint or overlapping settings. The three-key witness checks values, so it stays green with repeated scans. F11’s patch uses positional groups, bulk prefixes and preallocated output. |
| F9 | **Closed for the reported examples.** The long unescaped string retains its closing quote. The `feature_identity`-only and two-column excerpts render eight value rows. Both faults are red (`test-candidate-evidence.R:222–258`, `test-result-reads-and-explanations.R:194–203`). F12 and F13 show additional boundary cases. |
| F10 | **Closed.** `vignettes/walk-forward.md:100` agrees with the replayed fold hash `850ea2653627`. The sweep locator is restored to the pre-work value at `vignettes/sweeps.md:380`. `git diff --check 3710783c 417cf121` exits 0. See (c) for the narrative. |

## The three judgements

- **(a) Confirmed, and the width gap remains.** The grid, fold preview and saved sweep title now budget display columns. With 45 `界` characters in each of the candidate ID and a settings value, a public review had 80-column headings and a 116-column data row (`R/sweep-review.R:112`). A native sweep had a 103-column data row at width 80 (`R/sweep.R:1004–1028`, `R/run-store.R:538`). The table renderer explains the overflow. The Cut 58 first-screen target still covers the rendered table.
- **(b) Confirmed, and the long-setting gap remains.** The issue panel uses the returned `strategy_params` and `feature_params` strings (`R/sweep-review.R:143–152,294–321`). A failed row with a date, `qty=5` and a long note showed `<truncated; use ledgr_candidate()>` in the strategy position. The compact renderer showed `{start=2020-01-01, qty=5, ...}`. `$issues` must retain the legacy value. The panel’s claim to show settings needs a bounded preview from the available settings and an accurate route to the typed record.
- **(c) Confirmed and routed to WS12.** `vignettes/walk-forward.md:198–200,212–214` had the −4.47/3.64 narrative beside a −4.26/4.23 table before WS117. The corrected captures stay in scope and the teaching narrative stays with WS12.

## New findings

- **F11 · Medium · LDG-3435 projection, `contract-result-read-surfaces`.** A compatible table with the unnamed setting `7` gets a `strategy_` column displaying `NA` (`R/display-text.R:149–171`). The empty-string group cannot be retrieved by its name. Indexing the already ordered groups by position preserves the value and removes the F8 name rescans.
- **F12 · Medium · LDG-3435 compact settings.** `R/display-text.R:119–125` can split an escape. `label = paste0(strrep("a", 16), '"', strrep("z", 50))` renders a dangling backslash before `...` in the grid and promotion helper. Trim the partial escape and keep the delimiters.
- **F13 · Medium · LDG-3434 and explanation help.** Selecting exactly `member`, `held`, `feature_identity`, `completion_status` gives two lines and no data, even with 23 real decisions (`R/availability-results.R:926–946`, `man/ledgr_run_explain.Rd:48–53`). Only the full schema should use the curated column set. The following patches restored the affected displays in scratch probes and passed a dry-run application against `417cf121`.

```diff
--- a/R/display-text.R
+++ b/R/display-text.R
@@ -120,5 +120,6 @@
       if (quoted && room >= 1L) {
         inner <- substr(value, 2L, nchar(value) - 1L)
-        return(paste0(head, "\"", strtrim(inner, room), "...\"}"))
+        clipped <- sub("\\\\+$", "", strtrim(inner, room))
+        return(paste0(head, "\"", clipped, "...\"}"))
       }
       return(paste0(ledgr_clip_text(candidate, width - 1L), "}"))
@@ -158,15 +159,20 @@
   overlap <- intersect(prepared$strategy$keys, prepared$feature$keys)
   unholdable <- function(key) !nzchar(key) | grepl("^\\.\\.(\\.|[0-9]+)$", key)
-  columns <- list()
-  labels <- character()
+  count <- sum(lengths(lapply(prepared, `[[`, "keys")))
+  columns <- vector("list", count)
+  labels <- character(count)
+  offset <- 0L
   for (role in names(prepared)) {
     p <- prepared[[role]]
-    for (key in p$keys) {
-      at <- p$groups[[key]]
-      columns[[length(columns) + 1L]] <- ledgr_param_column(p$values[at], p$owner[at], n,
-                                                            p$lens[at], p$types[at], p$objects[at])
-      prefix <- key %in% overlap || key %in% reserved || unholdable(key)
-      labels <- c(labels, if (prefix) paste0(role, "_", key) else key)
-    }
+    prefix <- p$keys %in% overlap | p$keys %in% reserved | unholdable(p$keys)
+    role_labels <- p$keys
+    role_labels[prefix] <- paste0(role, "_", p$keys[prefix], recycle0 = TRUE)
+    labels[offset + seq_along(role_labels)] <- role_labels
+    for (j in seq_along(p$keys)) {
+      at <- p$groups[[j]]
+      columns[[offset + j]] <- ledgr_param_column(p$values[at], p$owner[at], n,
+                                                  p$lens[at], p$types[at], p$objects[at])
+    }
+    offset <- offset + length(role_labels)
   }
   names(columns) <- utils::tail(make.unique(c(reserved, labels), sep = "_"), length(labels))
--- a/R/availability-results.R
+++ b/R/availability-results.R
@@ -927,5 +927,9 @@
   # shows every selected column in its own order, list columns (such as
   # feature_identity) as compact record text.
-  full <- all(c("member", "held", "feature_identity", "completion_status") %in% names(x))
+  full <- identical(names(x), c("run_id", "ts_utc", "instrument_id", "member", "held",
+    "target_restricted", "target_restriction_reason", "target_restriction_reasons", "feature_identity",
+    "feature_identity_source", "intent_reason", "quantity", "target_before_risk", "target_after_risk",
+    "execution_ts_utc", "execution_outcome", "execution_reason", "execution_reasons", "resulting_position",
+    "mark_source", "mark_age", "completion_status", "complete_performance"))
   keys <- if (full) intersect(names(spec), names(x)) else setdiff(names(x), if (length(instruments) == 1L) "instrument_id")
   if (full && length(instruments) > 1L) keys <- c("instrument_id", keys)
```

## Acceptance witnesses

| Ticket line | Witness or remaining gap |
| --- | --- |
| LDG-3434.1 | `test-result-reads-and-explanations.R:170–210` checks outcome, reason, both times, width and tally. F13 covers the selected-column help gap. |
| LDG-3434.2 | `test-promotion-commit-and-audit.R:44–63,81–100` and `test-native-selection.R:200–209` cover fields, long note and identifiers, provenance and score roles. F3 and F6 mutations are red. |
| LDG-3434.3 | Installed Round 3 many-fold replay at 80 columns puts status at 4, counts by 9 and the warning at 11. `test-walk-forward-fold-lifecycle.R:626–670` also checks selected label and scores. |
| LDG-3434.4 | `test-selection-status-and-eligibility.R:100–183`, F4/F5 mutations and installed `$issues` parity. The cause and pointer are covered. F4/F5 record the remaining presentation gaps. |
| LDG-3434.5 | `test-native-selection.R:482–503` checks the grid at 80 display columns. Character-count clipping turns it red. |
| LDG-3435.1 | `test-candidate-evidence.R:135–203` checks role overlap, reserved names, absence, fallback and four-column projection with overflow. F5/F8/F11 cover remaining cases. |
| LDG-3435.2 | Installed `values_check.R`, 10/10 identical after removing generated sweep IDs, save time and telemetry as specified. |
| LDG-3435.3 | `test-candidate-evidence.R:222–258` checks all 13 fixtures on the shared renderer. F12 extends quote handling to a clipped escape. |
| LDG-3435.4 | `test-plan-and-result-disclosure.R:25–47` checks value and displayed sizing scope. `test-result-reads-and-explanations.R:818–834` and `man/ledgr_results.Rd:68–76` bind the two reconciliation joins. |
| LDG-3436.1 | `test-result-reads-and-explanations.R:43–82` exercises the shared boundary, both APIs, live/reopen, binding and empty IDs. The previously reviewed `purrr::list_rbind` and equal DB query counts still apply to this unchanged reader boundary (`R/backtest-results.R:1474–1512,1628–1640`). |

The diff preserves execution identity, formats, readers’ queries, storage gates, dependencies, execution paths and cut sequencing. Topic tests retain their existing behavioral checks. The owned NEWS, contract and help changes describe the intended presentation, with gaps at F4/F13. `NEWS.md:76–77` still says “each issue” where the review help specifies the ten-row bound. Existing registration, pkgdown and condition-index entries cover the corrections.

## Seven shapes

1. **One-row frame per element, bound at the end.** Absent. Existing columns and typed projections meet at table boundaries.
2. **Full-table subset inside a loop over ids.** The flattened cell scan is gone. Per-key named group lookup still scans the group names (F8).
3. **Per-element parsing or formatting where a vectorised call exists.** Types and lengths are prepared once. Heterogeneous values dispatch per cell. Cause and explanation formatting iterate only over their ten- or eight-row previews.
4. **Per-row JSON on repetitive strings.** Absent. The views consume native records or existing strings.
5. **Work computed and discarded, or recomputed on every call.** The value renderer stops at the first overflowing field and top rows use a positional prefix. F8 still repeatedly copies earlier labels while appending keys.
6. **Quadratic validators.** No new validator. F8 concerns projection preparation.
7. **Scalar writes into an environment-held vector.** Absent. Writes are to local typed output vectors or bounded preview metadata.

## Test results

- Install exit 0. `E:/ledgr-tmp/c58/r1/lib/install-20261228-014701.log`.
- Topics, debug on, UTF-8. `SUITE files=9 tests=2348 failed=0 errors=0 skipped=0 warnings=0`. `E:/ledgr-tmp/c58/r1/logs/suite-20261228-014734-candidate_evidence_fold_core_native_selection_plan_and_result_disclosure_promotion_commit_and_audit_result_reads_and_explanations_scoring_and_feature_start_selection_status_and_eligibility_walk_forward_fold_lifecycle.log`.
- Whole suite, debug on, UTF-8, from a fresh source copy. `SUITE files=85 tests=15890 failed=0 errors=0 skipped=1 warnings=0`. The existing installed-parent sweep test was skipped. `E:/ledgr-tmp/c58/r1/logs/suite-20261228-014701.log`.
- `E:/ledgr-tmp/c58/r1/rr1-independent/` contains `fault-{a,b,c}.csv` (17/17 red, including failure-message replacement with 3 failures and held-out replacement with 8), `values.csv` (10/10), `first-screen.csv`, `first-screen.txt`, `vignette.log` and `probe.R`. The tracked worktree remained clean.
