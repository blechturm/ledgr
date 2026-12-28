CHANGES_REQUIRED

# Cut 58 WS119 focused re-review

Type 1, provisional pending the maintainer's reread. Reviewed `bfe10c00..6cdecdb0` on `cut58/integration`. The acceptance inputs remain sound. F5 and F6 require a second correction round.

| Finding | Disposition |
| --- | --- |
| F1 | Closed. With an error, the missing criterion is `failed` live and reopened, with `PARTIAL` session and `INCOMPLETE` evaluation status preserved. Genuine withholding remains `withheld` and retains prefix total return 0. Removing the error rule gave six assertion failures. `R/walk-forward-comparison.R:20-23,99-114`, `test-walk-forward-fold-lifecycle.R:751-753,785-823`. |
| F2 | Closed for the comparison printer. The original assumption-backed CCC row displays the warning by line 10 at width 80, live and reopened. Filtered and three-row displays count the full input view, and excluding CCC clears the warning. Removing the warning, counting visible rows, and losing the prefixes gave 4, 2 and 4 failures respectively. `R/walk-forward-comparison.R:210-222`, `test-walk-forward-fold-lifecycle.R:1025-1060`. F5 repairs the witness and F6 covers the gallery defect. |
| F3 | Closed as a qualification-record item. `dev/audit/cut58/ws119/README.md:177-195` records the same downlit/pak homepage failure on base and candidate and the unchanged install block. The staged part builds on `ce98be23` contain 164 reference pages, all 28 article pages and news. This supports the local toolchain disposition. Linux remains due before push. |
| F4 | Closed for this cut, nit. The README capture drift stays with M1/WS12 as recorded in `ws119_close_review.md`. |

## New findings

**F5 (high). The valuation-warning witness exhausts memory on ordinary R heaps.** LDG-3439.6. `test-walk-forward-fold-lifecycle.R:1037` matches a small flag column against `seq_len(.Machine$integer.max)`. The unmodified topic errors at a 2 GB vector-heap limit. The unrestricted fault worker reached roughly 32 GiB resident during its first mutant, so I stopped it. A positive integer comparison with missing flags excluded measures the same count. The full topic passed with this patch in scratch under the same cap.

```diff
--- a/tests/testthat/test-walk-forward-fold-lifecycle.R
+++ b/tests/testthat/test-walk-forward-fold-lifecycle.R
@@ -1034,7 +1034,7 @@
   warning_for <- function(x, prefix, noun) {
     done <- x[[paste0(prefix, "status")]] %in% "DONE"
     frozen <- sum(done & x[[paste0(prefix, "valuation_state")]] %in% "frozen")
-    assumed <- sum(done & x[[paste0(prefix, "assumed_terminal_outcomes")]] %in% seq_len(.Machine$integer.max))
+    assumed <- sum(done & x[[paste0(prefix, "assumed_terminal_outcomes")]] > 0L, na.rm = TRUE)
     if (!frozen && !assumed) return(character())
     sprintf("Of the done %s, %d froze a holding and %d used an assumed terminal outcome; see %svaluation_state and %sassumed_terminal_outcomes.",
             noun, frozen, assumed, prefix, prefix)
```

**F6 (medium). The gallery gate misjudges two material-warning paths.** LDG-3439.6. `dev/audit/cut58/ws119/gallery_replay.R:113-123` asks for the sweep issue route only for `FAILED` and expects no review valuation warning. An all-DONE sweep with a candidate warning passes after deleting its issue route. A review of a DONE candidate with an assumed terminal outcome fails with its warning intact and passes after deleting it. The patch passes both intact screens, rejects both deletions, and accepts the recorded mixed and truncated sweep screens.

```diff
--- a/dev/audit/cut58/ws119/gallery_replay.R
+++ b/dev/audit/cut58/ws119/gallery_replay.R
@@ -112,14 +112,19 @@
     },
     sweep = {
       status <- as.character(value$status)
+      warning_rows <- value[["warnings"]]
+      warned <- is.list(warning_rows) && any(lengths(warning_rows) > 0L)
       list(status = attempted(status, "candidates"), outcome = as.character(value$candidate_id[[1L]]),
-           warnings = c(if (any(status %in% "FAILED")) "Failures and warnings:",
+           warnings = c(if (any(!status %in% "DONE") || warned)
+                          "Failures and warnings: ledgr_sweep_review(x, rank_by = ...)$issues.",
                         flagged(status, value[["valuation_state"]], value[["assumed_terminal_outcomes"]], "candidates")))
     },
     review = {
-      status <- as.character(get("sweep", envir = frame)$status)
+      sweep <- get("sweep", envir = frame)
+      status <- as.character(sweep$status)
       list(status = attempted(status, "candidates"), outcome = as.character(value$top$candidate_id[[1L]]),
-           warnings = character())
+           warnings = flagged(status, sweep[["valuation_state"]], sweep[["assumed_terminal_outcomes"]],
+                              "candidates"))
     },
     "walk-forward" = {
       source <- as.character(value$folds$selection_source)
```

## Scope and witnesses

M1 parity against the previous integration install, whose package sources match `bfe10c00`, was exact for live and reopened session/fold status, joined metric values and errors, and selections in the normal, scoring-error and mixed fixtures. Training `failed`, `unknown` and `undefined` states and `previous` selection provenance still agree. The product diff changes comparison score projection and print formatting. Run list, run comparison and sweep review prints were identical including positive valuation counts. The sweep print matched after accounting for its generated sweep ID. Both comparison roles printed correct counts in filtered and truncated views with both flags planted. The NEWS, help and [Walk-Forward Fold Lifecycle](../c58-int/inst/design/contracts.md#contract-execution-walk-forward-folds) agree with the code. The exports, pkgdown index, condition reference and schema bindings have no correction-round diffs.

| Acceptance | Witness or disposition |
| --- | --- |
| LDG-3437.1 | Prior close review's shortest collision growth and authored-label witness in `test-native-sweep-inputs.R`. |
| LDG-3437.2 | Prior `test-candidate-evidence.R` witness and dual-install label-driven winner flip. |
| LDG-3437.3 | Prior storage/binding topic witness and 21/21 `ws119-identity-compare.csv` checks. |
| LDG-3439.1 | Prior `final/compare-installs.csv` and independent mapping/selection checks, with correction-round M1 parity above. |
| LDG-3439.2 | Prior `final/read-boundary-gates.csv` and planted controls. The new comparison logic reads the evaluation rows already held. |
| LDG-3439.3 | Prior `final/read-boundary-costs.csv` and `read-boundary-comparison-cost.csv`, with WS3/WS9 referrals. |
| LDG-3439.4 | Prior `final/copy-without-ttr.csv`, 9/9 and file unchanged. |
| LDG-3439.5 | `round1/revision60.csv`, 46 PASS and 2 INFO including unchanged units and routes. |
| LDG-3439.6 | Recorded gallery replay covers 143 changed case-widths, all attributed. Independent first-screen recheck confirms the comparison fixes and exposes F6. |
| LDG-3439.7 | Prior debug suite plus isolated runner retry, debug comparison, Windows check and governance evidence, with the F3 disposition above. |

### The Seven Shapes And Their Replacements

| Shape | Outcome on the correction |
| --- | --- |
| One-row frame per element, bound at the end. | The score classifier adds vector masks to the existing single projection. |
| Full-table subset inside a loop over ids. | No lookup or row scan loop added. The existing full-key match is unchanged. |
| Per-element parsing or formatting where a vectorised call exists. | Masks are vectorised and formatting is over two role totals. |
| Per-row JSON on repetitive strings. | The view projects typed evidence already in memory. |
| Work computed and discarded, or recomputed on every call. | The reader consumes held error fields once. The print reuses shared counts for its two input roles and drops the attempted-count line. |
| Quadratic validators. | Classification uses vector masks over the input rows. |
| Scalar writes into an environment-held vector. | Classification writes local vectors. |

## Verification

- Reinstalled `6cdecdb0` into `r1/lib` using the provided installer with reviewer staging. The original probes passed as described in F1-F2 (`ws119-rr1-error.log`, `ws119-rr1-normal.log`, `ws119-rr1-assumed.log` under `E:/ledgr-tmp/c58/r1/`). Before/after public values and prints are in `ws119-rr1-parity.log` and the paired RDS files.
- `walk-forward-fold-lifecycle`, debug on against the installed package and scratch tests. Unmodified `TOPICS files=1 tests=430 failed=0 errors=1 skipped=0 warnings=0`. With F5 `TOPICS files=1 tests=465 failed=0 errors=0 skipped=0 warnings=0`. Logs `ws119-rr1-topic-original.log` and `ws119-rr1-topic-fixed.log`.
- Replayed all five exact product mutations from `round1/fault_check.R` with its three topic cases in scratch after F5. The control passed 164 assertions, and the mutations failed 6, 9, 4, 2 and 4 assertions in harness order with zero errors. The mutate-to-any-absence fault catches changes to training, unknown and genuine withheld states. `ws119-rr1-targeted-faults.csv` and `.log`.
- Independent gallery gate on recorded captures passed base sweep/review (2/26) and candidate (29/29). Missing cash-refusal and comparison valuation warnings, the count prefix, lateness, wrong train/test tallies and an unexpected warning failed. `ws119-rr1-gate.log` and `ws119-rr1-gate-fixed.log` show the two F6 regressions and their corrected results. Both diffs pass `git apply --check` against scratch copies.
- The whole suite, build/check and pkgdown were not rerun per the brief. The worktree was clean before and after the review.
