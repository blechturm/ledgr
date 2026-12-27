PASS_WITH_PATCHES

**Cut 58 WS114 focused Type 1 re-review 2.** Reviewed `848fc333` on `cut58/track1` against `7f979fb7`, the Cut 58 entry and the maintainer's Inside completion disposition. The remaining corrections are documentation-only and go to the maintainer under the third-correction rule. The verdict is provisional until the maintainer rereads the brief.

| Finding | Disposition and detecting witness |
| --- | --- |
| F4 · Medium · LDG-3428.1, .4, .6–7 | **Closed.** `R/snapshot-source.R:138–142` already selects the persisted status. `R/backtest-handle.R:215–227` carries it on the scoped connection and `R/availability-results.R:175–190` uses it only on unavailable evidence with typed missing fields. `R/backtest-results.R:730–742,1018–1035` reads that component and restores the overview layout. Removing the assignment turned the damaged-row topic red (3 failed expectations, 0 errors). A reopened probe also checks both displays and the focused value. The fresh traces reproduce both committed CSVs and all 16 paired statement counts agree. `7f979fb7` adds one query on every row. The strict oracle is byte-identical to `29152b8c` and passes on fresh installed-base and candidate controls. |
| F6 · Low · LDG-3429.3 / Cut 58 scope | **Patch required.** The README splice and the summary, print and caller migrations are scoped. One unrelated `run_inventory` output line still moves in `vignettes/survivorship-bias.md:787–794` versus `d22beb29`. Re-rendering can carry this ordering into the inventory example even though WS114 only retargeted the help prose for that producer (`R/run-store.R:799–805`). The baseline diff exposes it and the first hunk restores the exact order. |
| F8 · Medium · LDG-3428.6 / `contract-result-read-surfaces` | **Closed.** `R/backtest-results.R:1090,1115–1129` clips the lead header to the 80-column budget and prints the full ID below. The 64-character ID in `test-completion-and-valuation-disclosure.R:233–244` detects the overflow, missing ellipsis and missing full ID when clipping is disabled (3 failed expectations, 0 errors). |
| F9 · Low · optimization shape 5 / `contract-result-read-surfaces` | **Closed.** `R/valuation-summary.R:425–474` builds the warnings and details together. `R/backtest-results.R:1113–1128` consumes the single report. The frozen public-run probe observes one detail construction here and two at `7f979fb7`. The earlier implementation fails the same one-construction assertion. |
| F10 · Low · LDG-3429 / focused display documentation | **Closed.** `dev/audit/cut58/ws114/README.md:91–95` agrees with both retained focused prints. The stopped public run produced a valuation headline with the reason and completion lines for `Status: INCOMPLETE` and `Stop Reason: valuation_horizon_exhausted` (`R/availability-results.R:249–258,303–307`). The same agreement check fails against the old claim about the status line. |

**F11 · Low · LDG-3427/3429 evidence provenance.** `dev/audit/cut58/ws114/README.md:144–156,173–177` describes the F6 reversal as unapplied and attributes the corrected captures and controls to the retirement commit. A reader reproducing the current bundle from `29152b8c` gets earlier output. The live diff from `29152b8c` shows the replacements, and 64/64 bundled text captures match the fresh `848fc333` run. The audit hunks correct the record.

```diff
diff --git a/vignettes/survivorship-bias.md b/vignettes/survivorship-bias.md
--- a/vignettes/survivorship-bias.md
+++ b/vignettes/survivorship-bias.md
@@ -788,6 +788,6 @@
 #>
 #> # i 2 runs attempted: 2 done, 0 incomplete, 0 failed.
-#> # i INCOMPLETE metrics describe the achieved prefix only.
-#> # i Of the done runs, 1 froze a holding and 0 used an assumed terminal outcome; see valuation_state and assumed_terminal_outcomes.
+#> # i Of the done runs, 1 froze a holding and 0 used an assumed terminal outcome; see valuation_state and assumed_terminal_outcomes.
+#> # i INCOMPLETE metrics describe the achieved prefix only.
 #> # i Full identity and telemetry columns remain available on this tibble.
 #> # i Inspect one run with ledgr_run_info(snapshot, run_id).
diff --git a/dev/audit/cut58/ws114/README.md b/dev/audit/cut58/ws114/README.md
--- a/dev/audit/cut58/ws114/README.md
+++ b/dev/audit/cut58/ws114/README.md
@@ -142,17 +142,15 @@
   `oracle-rr1.csv` is the strict checker restored to the ticket's component
   list.
-- F6 is not applied: the reviewer's reverse patch does not apply to this
-  worktree (`git apply --check` reports 11 vignette files that do not
-  apply). The working
-  files carry CRLF line endings and the patch LF.
+- F6: the orchestrator restored the unrelated vignette output by exact
+  block matching after a line-ending mismatch prevented direct application
+  of the reverse patch.
 
 ## LDG-3429 retirement
 
-`oracle-ldg3429.csv` repeats the oracle on the retirement commit's tree (525
-checks, none failed). `candidate/` holds that tree's controls, in the same
-layout as `base/`: the new `summary(bt)` and `print(bt)` text at 80 and 120
-columns, the damaged-copy outcomes and the read counts. The overview's read
-counts equal the base `summary(bt)` on every fixture; reprinting a saved value
-records no open, read, bind, proof, rehash or decode.
+`oracle-ldg3429.csv` records the retirement commit's oracle run (525 checks,
+none failed). `candidate/` records the corrected WS114 controls, including
+the 80- and 120-column captures, damaged-copy outcomes and read counts. The
+overview's read counts equal the base `summary(bt)` on every fixture;
+reprinting a saved value records no open, read, bind, proof, rehash or decode.
 
 Dispositions of the frozen list in `callers.md`:
@@ -171,9 +169,7 @@
   public-name topic (`test-export-and-family-name-shapes.R`) asserts the three
   names are not exported, as the orchestrator directed.
-- Vignettes: the 15 `.qmd` lines and the two passages that promised an
-  invisible handle are corrected. The committed `.md` renderings were edited on
-  the same lines (code, prose and the printed `Full policy record` pointer)
-  rather than re-rendered; their other printed output predates the new first
-  screen.
+- Vignettes: the 15 `.qmd` lines and the two passages that promised an
+  invisible handle are corrected. The committed `.md` files include those
+  migrations and the updated WS114 captures.
 - `dev/`: the shared timing workload now checks completion through
   `ledgr_run_info()`, which both builds export; `round3/capture.R` records the
```

| Acceptance | Witness |
| --- | --- |
| 3427.1 | Fresh base values and attributes, eight fixtures and 64/64 live/reopened prints at 80 and 120 columns match the pin. |
| 3427.2 | All five producer-boundary damage outcomes match the pin. |
| 3427.3 | All eight counter hooks fire once. All 240 paired inspection rows match, with a maximum decode of 15,340 rows and zero strategy calls. |
| 3427.4 | `d3435580:dev/audit/cut58/ws114/callers.md` freezes the invocation sites and print assertions before migration. |
| 3428.1 | Strict oracle checks exact names, live/reopened focused equality, overview fields, and metric arguments and attributes. F4 checks the permitted damaged-row value. |
| 3428.2 | `test-result-reads-and-explanations.R` exercises named and invalid selectors, forwarded defaults and refusal with the store moved. The named-selector fault fails. |
| 3428.3 | The strict oracle checks owning refusal, intact focused value and overview refusal on every damaged copy. |
| 3428.4 | `test-result-reads-and-explanations.R` checks visibility, invisible print return and identical output after serialization and store rename. All 16 offline prints have zero counters. |
| 3428.5 | `test-completion-and-valuation-disclosure.R` checks first refusal by time and sequence, zero and secondary-only. Reopened F4 checks typed missing fields. Oracle checks sizing class. |
| 3428.6 | The disclosure topic and fresh traces cover DONE, stopped, frozen, withheld and unavailable. F8 catches an oversized lead and the F1/F2 faults catch warning, spacing and duplication regressions. |
| 3428.7 | The disclosure topic checks one count for absent, zero and positive cases and executes the point hint live and reopened. |
| 3429.1 | `R/backtest-results.R:665–669,999–1004` uses the scoped producers. Captures check the actions pointer and the damage controls check producer boundaries. |
| 3429.2 | Re-review 1 verified 70 migrations in 18 files, with explicit disclosure prints and both supplied-connection control routes. This correction preserves that coverage. |
| 3429.3 | S3 and help registrations, pkgdown, condition class/index, NEWS and contract agree. `test-export-and-family-name-shapes.R` checks the retired exports. Documented vignettes and maintained dev callers are migrated. See F6 and F11 for the remaining text patches. |

**Seven shapes**

- **One-row frame per element, bound at the end.** The read exposes one existing scalar and print builds a fixed-size list. **Full-table subset inside a loop over ids.** The single assumed-outcomes mask serves the entire print. **Per-element parsing or formatting where a vectorised call exists.** Outcome details use vector formatting and the header uses scalar string operations. **Per-row JSON on repetitive strings.** The correction consumes existing typed values.
- **Work computed and discarded, or recomputed on every call.** The existing run row supplies status and one assumption report serves both display sites. **Quadratic validators.** Existing proof and validation paths are retained. **Scalar writes into an environment-held vector.** Header clipping updates one element of a local vector.

**Verification.** Product changes are confined to inspection. Cut 58 execution identity and the stored format match the opening revision by source inspection. The worktree was clean before and after the review.

- Reinstall into `E:/ledgr-tmp/c58/r1/lib` succeeded (`install-20261227-221319.log`). Both suites used the UTF-8 wrapper with debug on and a fresh source copy under `r1/rereview2/`.
- Five topics. `SUITE files=5 tests=1341 failed=0 errors=0 skipped=0 warnings=0`. `E:/ledgr-tmp/c58/r1/logs/suite-20261227-221415-completion_and_valuation_disclosure_result_reads_and_explanations_corporate_actions_and_valuation_plan_and_result_disclosure_valuation_and_terminal_outcomes.log`.
- Whole suite. `SUITE files=85 tests=15700 failed=0 errors=0 skipped=1 warnings=0`. `E:/ledgr-tmp/c58/r1/logs/suite-20261227-221337.log`. The installed-parent sweep regression is reserved for R CMD check (`test-event-staging-and-parallel-sweeps.R:188`).
- Independent evidence under `E:/ledgr-tmp/c58/r1/rereview2/`. `oracle.csv` (525 checks, 0 failed), `statement-comparison.log`, `controls_crosscheck.log`, `reopened-completion.log`, `targeted-candidate.log`, `targeted-prior.log` and `faults.csv`. All eight planted faults turned red. The unified diff passed a dry run on the review copy. R CMD build/check is assigned to WS119.
