CHANGES_REQUIRED

Type 1, WS117 part 1, `cut58/track1` at `d43a1a71` (`417cf121..d43a1a71`). Third correction goes to the maintainer. Provisional until the maintainer rereads the brief. WS114's two held patches are outside scope.

| Finding | Disposition and witness |
| --- | --- |
| F1 | Closed. Duplicate ID pairing and repaired headings remain pinned (`test-candidate-evidence.R:187–205`), with the prior red witnesses. |
| F2 | Closed for the reported strings. `test-candidate-evidence.R:216–264` pins wide cells, headings and retained full text. All three `R2-F2` faults were red. F14 is a new failure on a factor column. |
| F3 | Closed. Prior red physical-line and identifier faults still map to `test-promotion-commit-and-audit.R:81–100`. |
| F4 | Closed. Typed note/date/quantity/feature preview, three issue causes, reopen and full-record routes are pinned (`test-selection-status-and-eligibility.R:100–186`). All three `R2-F4` faults were red. |
| F5 | Closed for the crowded first screen. The 16-setting and last-row-warning cases retain metrics, counts, order and issue pointer (`test-selection-status-and-eligibility.R:188–236`). All three `R2-F5` faults were red. F17 covers the separate parameter-column requirement. |
| F6 | Closed. Prior red unit and held-out-role witnesses still bind fold, review and promotion prints (`test-walk-forward-fold-lifecycle.R:626–670`, `test-candidate-evidence.R:169–171`). |
| F7 | Closed. The scope line and unchanged default and fractional values are pinned (`test-plan-and-result-disclosure.R:25–47`). The prior changed-return fault was red. |
| F8 | Closed. Positional groups and preallocated columns and labels replace the repeated scans and growth (`R/display-text.R:146–180`). F11 supplies the red lookup regression. |
| F9 | Closed for the original cases. Prior red quote/list witnesses remain (`test-candidate-evidence.R:275–315`, `test-result-reads-and-explanations.R:194–202`). |
| F10 | Closed. The reviewed fold hash and sweep locator are unchanged in this diff (`vignettes/walk-forward.md:100`, `vignettes/sweeps.md:380`). |
| F11 | Closed. The compatible table shows unnamed `7` under `strategy_` (`test-candidate-evidence.R:207–213`). The named lookup mutation failed one expectation. |
| F12 | Closed. Grid output retains both quote delimiters and discards the partial escape (`test-candidate-evidence.R:304–311`). The dangling escape mutation failed one expectation. |
| F13 | Closed for the exact four-column selection. The schema and eight selected rows are asserted (`test-result-reads-and-explanations.R:203–212`). The partial-schema fault failed two expectations. F16 covers other selections. |
| NEWS | Closed. `NEWS.md:76–79` now says first ten previews and counts the rest, consistent with help and the independent 13-issue fixture. |
| F14 | Open, high, `contract-promotion-candidate-evidence`. A compatible review with `candidate_id = factor(strrep("界", 60))` prints on the base but errors at width 80 on this revision (`R/display-text.R:247–249,267–278`). The single-column format returns only metadata and `lines[[1L]]` fails. Convert factor cells in the display copy and treat columns with no measured body as too wide. |
| F15 | Open, medium, LDG-3434 scope and `contract-persistence-run-discovery`. The unconditional fitter changes comparison, saved-sweep list and degradation prints (`R/run-store.R:539`, `R/sweep-persistence.R:256`, `R/walk-forward-inspection.R:796`). Three comparison captures demonstrate changed labels, including `Base~` becoming `Ba...`. Restore the existing shared print path for callers without `keep` and restore those capture lines. |
| F16 | Open, medium, LDG-3434 and `contract-result-read-surfaces`. `print(why["instrument_id"])` shows no rows for an ordinary single-instrument run. `print(why["run_id"])` errors for a valid 100-character run ID after dropping its only column (`R/availability-results.R:940–947,997–1018`, `man/ledgr_run_explain.Rd:50–54`). Both paths were already present in round one. Keep and clip the last selected column and show explicit instrument selections in the rows. |
| F17 | Open, `NEEDS_TYPE_2`, LDG-3435.1 (`tickets.yml:29104–29109`). At 80 columns, a live three-setting sweep (`a`, `b`, `c`) shows `a` and moves `b` and `c` to the overflow list. The correction prioritizes every standard metric while the accepted line requires the settings as columns. The maintainer needs to resolve that display priority. |

**Judgements.** (a) The two changed 80-column header assertions weaken the setting-visibility expectation and expose F17. The namespaces order assertion at 120 independently checks role order. The new overflow, width and metric checks stay useful. (b) The attribute holds at most ten ordered pairs of typed records, bounded by rows. A 13-issue fixture retained rows 1–10 and printed three remaining. `$top`, `$issues`, `$counts` and `ranked` matched the base separately. (c) The README's structural evidence is adequate for F8. The per-key operation now indexes prebuilt groups and writes preallocated slots. (d) Fresh installed-base and candidate captures both have two candidate lines of width 82 at width 80. The overflow predates this cut.

| Acceptance | Witness or gap |
| --- | --- |
| LDG-3434.1 | Outcome, reason, both times, width and tally (`test-result-reads-and-explanations.R:170–219`). Selected-column gap F16. |
| LDG-3434.2 | Promotion fields, long note and IDs, provenance and score roles (`test-promotion-commit-and-audit.R:44–63,81–100`, `test-native-selection.R:200–209`). |
| LDG-3434.3 | Fresh Round 3 replay at width 80 puts status at 4, counts by 9 and warning at 11. `test-walk-forward-fold-lifecycle.R:626–670` also pins selection and scores. |
| LDG-3434.4 | `test-selection-status-and-eligibility.R:100–236`, F4/F5 faults and installed issue parity bind causes, routes and wrapping. F14 covers the print crash. |
| LDG-3434.5 | `test-native-selection.R:482–503` and prior character-count fault. Fresh grid is 73 columns at width 80. |
| LDG-3435.1 | Overlap, reserved names, absence and fallback (`test-candidate-evidence.R:136–213`). Visibility requires F17. |
| LDG-3435.2 | Installed `values_check.R`, 10/10 identical with its specified run-to-run exclusions. |
| LDG-3435.3 | All 13 renderer fixtures and escaped-quote case (`test-candidate-evidence.R:275–315`). |
| LDG-3435.4 | Sizing scope and preserved values (`test-plan-and-result-disclosure.R:25–47`), both reconciliation joins (`test-result-reads-and-explanations.R:828–844`, `man/ledgr_results.Rd:68–76`). |
| LDG-3436.1 | Both APIs, live and reopen, typed empty IDs and binding (`test-result-reads-and-explanations.R:43–82`). Prior `purrr::list_rbind` and equal DB counts apply to the unchanged boundary (`R/backtest-results.R:1474–1512,1628–1640`). |

Execution identity, stored format, dependencies, reader queries and cut sequencing match the reviewed pin. Owned NEWS, help and contract entries cover the display work subject to F16/F17. Existing registration, pkgdown and condition entries cover this scope. Audit capture padding flagged by `git diff --check` is a nit.

**Seven shapes.** 1. **One-row frame per element, bound at the end.** Absent. 2. **Full-table subset inside a loop over ids.** Groups prepared once and read by position. 3. **Per-element parsing or formatting where a vectorised call exists.** Types and widths prepared by column. Heterogeneous formatting and the short issue/explanation previews have no common vector formatter. 4. **Per-row JSON on repetitive strings.** Absent. 5. **Work computed and discarded, or recomputed on every call.** The grouping and labels stop rescanning, and table measurement uses shown rows. 6. **Quadratic validators.** Absent. 7. **Scalar writes into an environment-held vector.** Absent. Grouped outputs use local indexed buffers.

**Verification.** Install exit 0 (`E:/ledgr-tmp/c58/r1/lib/install-20261228-032902.log`). The installer staged under `r1` to keep scratch writes in the reviewer area. Debug-on UTF-8 topic wrapper reported `SUITE files=9 tests=2402 failed=0 errors=0 skipped=0 warnings=0` (`E:/ledgr-tmp/c58/r1/logs/suite-20261228-033227-candidate_evidence_fold_core_native_selection_plan_and_result_disclosure_promotion_commit_and_audit_result_reads_and_explanations_scoring_and_feature_start_selection_status_and_eligibility_walk_forward_fold_lifecycle.log`). The whole-suite wrapper on fresh scratch source reported `SUITE files=85 tests=15944 failed=0 errors=0 skipped=1 warnings=0` (`E:/ledgr-tmp/c58/r1/logs/suite-20261228-033014.log`). The existing installed-parent sweep test was skipped.
`E:/ledgr-tmp/c58/r1/ws117a-rr2-independent/` holds `faults.csv` (12/12 red), `values.csv` (10/10), `values-with-ranked.csv` (13/13, including live/reopened ranking and reopened counts), both `screen-*.csv` captures and probes. The independent `!tiers` deletion turned the `width = Inf` two-tier witness red. Zero-row, zero-column, `n = 0`, ordinary narrow and numeric/date routes rendered. Tiny widths inherit pillar footer wrapping limits. The mixed-type crash is F14.

**Patches for F14–F16.** `git apply --check` accepted the diff below. The two patched topic files passed with 818 expectations. The full scratch diff with regression assertions is `E:/ledgr-tmp/c58/r1/ws117a-rr2-independent/proposed.patch`.

```diff
--- a/R/display-text.R
+++ b/R/display-text.R
@@ -246,2 +246,5 @@
   at <- seq_len(rows)
+  for (name in names(view)[vapply(view, is.factor, logical(1))]) {
+    view[[name]] <- as.character(view[[name]])
+  }
   for (name in names(view)[vapply(view, is.character, logical(1))]) {
@@ -269,2 +272,3 @@
   lines <- lines[!startsWith(lines, "#")]
+  if (!length(lines)) return(c(Inf, Inf))
   prefix <- nchar(as.character(rows)) + 1L
--- a/R/run-store.R
+++ b/R/run-store.R
@@ -538,3 +538,3 @@
   if (length(lead)) cat(ledgr_wrap_text(lead, prefix = "# i ", indent = "#   "), sep = "\n")
-  ledgr_print_view(view, keep = keep, ...)
+  if (length(keep)) ledgr_print_view(view, keep = keep, ...) else print(view, ...)
   cat("\n")
--- a/vignettes/experiment-store.md
+++ b/vignettes/experiment-store.md
@@ -246,3 +246,3 @@
       <chr>        <chr>        <dbl> <chr>               <dbl> <chr>           <int> <chr>
-    1 trend_qty_5  Ba...       10042. +0.4%               0.838 -0.5%              12 25.0%
+    1 trend_qty_5  Base~       10042. +0.4%               0.838 -0.5%              12 25.0%
     2 trend_qty_15 <NA>        10125. +1.3%               0.851 -1.5%              12 25.0%
--- a/vignettes/research-workflow.md
+++ b/vignettes/research-workflow.md
@@ -223,4 +223,4 @@
       <chr>       <chr>         <dbl> <chr>               <dbl> <chr>           <int> <chr>
-    1 momentum_v1 20-...       10432. +4.3%               1.55  -1.7%              29 55.2%
-    2 momentum_v2 20-...       10250. +2.5%               0.983 -1.9%              27 48.1%
+    1 momentum_v1 20-ba~       10432. +4.3%               1.55  -1.7%              29 55.2%
+    2 momentum_v2 20-ba~       10250. +2.5%               0.983 -1.9%              27 48.1%
     # i 3 more variables: valuation_state <chr>, assumed_terminal_outcomes <int>,
--- a/vignettes/survivorship-bias.md
+++ b/vignettes/survivorship-bias.md
@@ -805,3 +805,3 @@
 #> 1 pit-universe   <NA>          8593 -14.1%            -4.6775 -18.9%              0 <NA>
-#> 2 survi...iverse <NA>         11425 +14.3%            22.602  0.0%                1 100.0%
+#> 2 survivor-univ~ <NA>         11425 +14.3%            22.602  0.0%                1 100.0%
 #> # i 3 more variables: valuation_state <chr>, assumed_terminal_outcomes <int>,
--- a/R/availability-results.R
+++ b/R/availability-results.R
@@ -940,3 +940,3 @@
   full <- identical(names(x), .ledgr_run_explanation_columns)
-  keys <- if (full) intersect(names(spec), names(x)) else setdiff(names(x), if (length(instruments) == 1L) "instrument_id")
+  keys <- if (full) names(spec) else names(x)
   if (full && length(instruments) > 1L) keys <- c("instrument_id", keys)
@@ -945,3 +945,3 @@
   head_line <- sprintf("Decision explanation | %s%d decision%s | %d columns",
-                       if (length(instruments) == 1L) paste0(instruments, " | ") else "",
+                       if (full && length(instruments) == 1L) paste0(instruments, " | ") else "",
                        nrow(x), if (nrow(x) == 1L) "" else "s", ncol(x))
@@ -997,3 +997,3 @@
       for (k in rev(intersect(keys, candidates))) {
-        if (total() <= width) break
+        if (total() <= width || (!full && length(keys) == 1L)) break
         dropped <<- c(labels[[k]], dropped)
@@ -1009,2 +1009,6 @@
     drop(setdiff(keys, protected))
+    if (!full && length(keys) == 1L && total() > width) {
+      widths[] <- width - 2L
+      cells[[keys]] <- ledgr_clip_middle(cells[[keys]], widths[[1L]])
+    }
     row_text <- function(values) {
```
