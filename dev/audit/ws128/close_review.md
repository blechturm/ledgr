# Cut 66 close review (WS128, LDG-3452 and LDG-3453)

Independent Type 1 close review of implementation commit `995b85bb` against
base `6ee0b7b0`. Authority: `43d4463b:dev/audit/ws11b/cuts/cut66.md`, its
coverage review findings 1, 2 and 5 and their dispositions, and maintainer
acceptance §1 P3/P2 and §5.

## Verdict

**PASS_AFTER_PATCHES.**

The production changes cover every bullet in both tickets. They stay within
scope and behave correctly on every edge case I probed. Every listed witness
is red on the base, and every planted fault the cut names turns the topics
red. Five small patches remain. One stale committed render would fail the
render-check release gate. One test assertion is vacuous. One new production
check survives a planted fault. Two bullets in the same release's NEWS now
contradict each other. One regression test lacks its defect line. None of
these needs a design decision, so none returns NEEDS_TYPE_2.

## Coverage

| Cut item | Where | Result |
| --- | --- | --- |
| P3: rich header only after `ledgr_history_require_consistent()`; otherwise a bounded table and a one-line note | `R/history-frame.R:1837-1848` | Done. `head(frame, 10L)`, then `# i This frame no longer matches its originating read.` |
| P3: cheap shape prechecks before the axis and key scan | `R/history-frame.R:1451-1471` | Done. Checks names, `nrow`, column types and source run before `match()`, and `||` short-circuits them |
| P3: header says it describes the originating read | `R/history-frame.R:1849` | Done. `ledgr_history (originating read)` |
| P3: exact names and types, never `$` partial matching | `R/history-frame.R:1431-1471`, `:1588` | Done. `[[` throughout, `anyDuplicated(names(x))`, POSIXct `ts_utc`, numeric columns without `dim` |
| P3: long layout requires a numeric `value` and checks `source` when present | `R/history-frame.R:1464-1471` | Done. Type, NA and agreement with `meta$source$label` |
| P3: refusals stay `ledgr_invalid_history_result`; `ledgr_history_require_result()` unchanged | `R/history-frame.R:1413-1424` | Done |
| P3: keep intact reads, valid long reordering and supported appended columns; header labels the originating read | Probe and control test | Done. See the replay table below |
| P3: explain the limits in help | `man/ledgr_history_frame.Rd` details | Done. Covers reordering, appended columns, numeric cell edits, same-shape mixtures and wide frames without a source column |
| P3: measure cost | `evidence/cost.csv`; my own measurement below | Done. The full check is cheap, so no trade-off needed |
| P3: no dplyr methods, reconstruction, dependency or S3 redesign | Diff | Confirmed. No NAMESPACE, DESCRIPTION or class change |
| P2: varying settings first, judged on the projected, clipped preview rows at the actual width | `R/display-text.R:238-244`, `:265-277` | Done. `unique(column[at])` runs after the cell clip, over the preview rows only |
| P2: stable order within each group; NA counts as variation; clipped ties count as constant; one row or below-preview variation keeps today's order | Same | Done. `c(settings[varying], settings[!varying])`. Each property is caught by a planted fault, listed below |
| P2: minimal call sites | `R/sweep.R:1037`, `R/sweep-review.R:133` | Done. One argument each |
| P2: no second full-population scan; budgets, clipping, order, IDs, ranking, values, return objects and determinism kept | Diff and tests | Confirmed |
| Contracts, help, NEWS (two lines) | `inst/design/contracts.md:1060-1064`, `:3279-3285`; four Rd files; `NEWS.md:26,45` | Done. See finding 4 for the older NEWS bullet that now contradicts them |
| Identity | Diff | No change to snapshot, run configuration or store format |

## Findings

### 1. The committed causal-history render is now stale (required)

`vignettes/causal-history.md:96` shows the history print header as
`    ledgr_history`. The candidate prints `ledgr_history (originating read)`
(`R/history-frame.R:1849`). The release gate in
`inst/design/release_ci_playbook.md:97-99` runs
`Rscript tools/render-vignettes-gfm.R --check --all`, which "fails if a
committed `.md` render is stale".

The cut changes this user-visible output, so the committed render belongs
to the cut. I searched every committed render for prints that the cut
changes (`grep -rn "^    ledgr_history$\|# ledgr sweep --\|Top candidates:" vignettes/`).
Only this line is affected. The one rendered sweep print
(`vignettes/sweeps.md:380`) varies in all its settings, so its order is
unchanged.

Patch: re-render the article and keep only this hunk, as the WS114 re-review
did for unrelated render hunks.

```powershell
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" tools/render-vignettes-gfm.R vignettes/causal-history.qmd
```

Equivalent minimal edit, `vignettes/causal-history.md:96`:

```diff
-    ledgr_history
+    ledgr_history (originating read)
```

### 2. One "unchanged return object" assertion is vacuous (required)

`tests/testthat/test-selection-status-and-eligibility.R:368` reads
`shown <- capture.output(print(returned <- quiet_view))`. This binds
`returned` to the input before the print runs, so
`expect_identical(returned, quiet_view)` (`:376`) and the `params` and
`status` comparisons (`:378-379`) can never fail. The candidate-evidence
witness does it correctly (`returned <- print(x, width = width)`), so the
property is still witnessed there. This line, however, adds nothing.

Patch, `tests/testthat/test-selection-status-and-eligibility.R:368`:

```diff
-      shown <- capture.output(print(returned <- quiet_view))
+      shown <- capture.output(returned <- print(quiet_view))
```

Verified: the patched topic is green on the candidate (219 passed).

### 3. The wide-layout type checks have no witness (required)

The cut requires "exact column-name and type checks" (P3, second bullet),
and the contract amendment says "Frame checks use exact names and column
types". On the candidate, bypassing the wide numeric-column check
(`R/history-frame.R:1457`, fault `wide_type`) leaves `test-context-pulse-data.R`
fully green (258 passed, 0 failed).

The listed `select()` and `mutate()` witnesses never reach the structural
check. dplyr drops the `ledgr_history` attribute, so those cases fall back
because the metadata is missing. My probe printed
`select keeps class/attr: ledgr_history data.frame FALSE`, and in the
challenge replay the base print errors on `mutate` in both layouts for the
same reason. The POSIXct `ts_utc` check (fault `ts_type`) is caught only
through the long partial rename, where `ts_utc` is absent. A wide frame
whose timestamps turn numeric is not covered.

Patch, `tests/testthat/test-context-pulse-data.R:506-518`:

```diff
-test_that("history adapters require exact long value names, numeric values and agreeing source", {
+test_that("history adapters require exact names, column types and agreeing long source", {
@@
   typed$source <- factor(typed$source)
-  for (x in list(partial, renamed, text, other, typed)) {
+  wide <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf)
+  wide_text <- wide_time <- wide
+  wide_text$AAA <- as.character(wide_text$AAA)
+  wide_time$ts_utc <- as.numeric(wide_time$ts_utc)
+  for (x in list(partial, renamed, text, other, typed, wide_text, wide_time)) {
```

Verified on a scratch copy of the topic files:

- Candidate: green, 262 passed.
- Base: 4 more failures than before (14 in that test; on the base,
  `ledgr_history_matrix()` silently parses the character column through
  `unlist()`, and accepts numeric timestamps).
- `wide_type` fault: red (2 failures).
- `ts_type` fault: red (4 failures).

### 4. NEWS and two code comments contradict the new preview rule (patch)

`NEWS.md:129-130` is in the same unreleased `# ledgr 0.3.0` section as the
new line at `NEWS.md:26`. It still says "the first three parameters follow
as columns". Readers get two contradictory statements about the same print.
The comments at `R/display-text.R:234-235` and `R/sweep.R:1032-1034` also
still describe "the first three settings".

Patches:

```diff
NEWS.md:129-130
-  Sharpe ratio and total return stay on screen; the first three parameters
-  follow as columns, then drawdown and trade count where the width allows,
+  Sharpe ratio and total return stay on screen; three parameters follow as
+  columns, varying ones first, then drawdown and trade count where the width allows,
```

```diff
R/display-text.R:234-235
 # Sweep and review prints: identity, status and the two lead metrics always;
-# then the first three settings; then the other standard metrics.
+# then three settings, varying ones on the preview rows first; then the
+# other standard metrics.
```

```diff
R/sweep.R:1032-1034
-    # Identity, status and the two lead metrics stay on screen; the first
-    # three settings come next, then the other standard metrics; the
-    # overflow list names the rest.
+    # Identity, status and the two lead metrics stay on screen; three
+    # settings come next, varying ones first, then the other standard
+    # metrics; the overflow list names the rest.
```

Optional: the two new NEWS lines (`NEWS.md:26,45`) are single long lines,
while the surrounding bullets wrap at about 76 columns.

### 5. The new P2 regression test lacks its defect line (patch)

`tests/README.md` ("A short header", second sentence) requires "A
regression test carries a line on the defect it guards and its ticket,
beside the test". The other new tests carry one (`# LDG-3452: ...`,
`# LDG-3453: ...`). The test at
`tests/testthat/test-selection-status-and-eligibility.R:322` does not.

Patch, insert above `:322`:

```diff
+# LDG-3453: constant settings could take the preview slots of varying ones.
 test_that("preview preference follows rendered settings, preview row limits and stable ties", {
```

### Observations (no patch)

- **Tampered metadata.** If `attr(x, "ledgr_history")$source` is replaced
  by an atomic value, print and the helpers raise a raw
  `subscriptOutOfBoundsError` from `meta[["source"]][["label"]]`
  (`R/history-frame.R:1471`). The base already raised a raw
  `$ operator is invalid for atomic vectors` in print, and the cut keeps
  `ledgr_history_require_result()` unchanged. Not in scope.
- **One-row guard.** `if (length(at) < 2L) return(settings)`
  (`R/display-text.R:239`) gives the same result as the general path: one
  row never counts as varying. Removing the guard leaves every topic green,
  which is expected rather than a gap in the tests.
- **Numeric display rounding.** Numeric settings that differ below pillar's
  significant digits count as varying, because only text is clipped. This
  matches the contract wording ("after the cell clip").
- **Missing replay record.** The report records the authority replays only
  on the base. I replayed the history part of `challenge/presentation.R`
  on the candidate; see below. Its display part cannot run on the candidate
  because it mocks the old one-argument `ledgr_sweep_print_prefer()`. The
  topic witnesses cover that part.

## Re-run evidence

Environment: Windows, R 4.6.1, `LEDGR_INTERNAL_DEBUG=1`, with `TMPDIR`,
`TEMP` and `TMP` under `E:/ledgr-tmp/ws128-review/tmp`. I used separate
detached worktrees for the base (`6ee0b7b0`) and the candidate (`995b85bb`),
each installed with `R CMD INSTALL --preclean` into its own library under
`E:/ledgr-tmp/ws128-review/`. I never used `load_all`, and ran one R process
at a time. The runner sources the topic helpers and calls
`testthat::test_file()` on the candidate's topic files. For a fault, it
`sys.source`s one edited binding from a scratch copy and calls
`assignInNamespace`. I wrote it independently of the implementer's
`plant-fault.R`.

### Topics

| Library | context-pulse-data | candidate-evidence | selection-status-and-eligibility |
| --- | --- | --- | --- |
| Candidate | 258 passed, 0 failed | 408 passed, 0 failed | 219 passed, 0 failed |
| Base | 22 failed (8 fallback, 4 control label, 10 long refusals) | 4 failed (economic grid) | 9 failed (3 budget order, 6 preference) |

These match the implementer's totals and red/green table.

### Planted faults (candidate library)

| Fault | Edit | Result |
| --- | --- | --- |
| `presence` | print checks only `ledgr_history_require_result()` | Red, 4 (stale frames) |
| `exact_ts` | `ts <- x$ts_utc` | Red, 2 (partial rename) |
| `value` | skip the numeric `value` check | Red, 4 |
| `source_type` | skip the source type check | Red, 2 (factor source) |
| `source_agree` | skip source agreement | Red, 2 (changed source) |
| `no_note` | drop the fallback note | Red, 12 |
| `ts_type` | skip the POSIXct check | Red, 2 (long partial rename only) |
| `wide_type` | skip the wide numeric-column check | **Green**. See finding 3; red (2) with the patch |
| `instrument_type` | skip the character `instrument_id` check | Green. A strictness check; `match()` handles factors equivalently |
| `declaration` | preference returns projection order | Red: candidate-evidence 4 (both printers, both widths); selection 9 |
| `all_rows` | variation judged on all rows, not the preview | Red: selection 6 |
| `na_constant` | NA does not count as variation | Red: candidate-evidence 4, selection 4 |
| `unstable` | reverse the order within groups | Red: selection 16 and more |
| `raw_clip` | variation judged on unclipped values | Red: selection 8 |
| `one_row` | remove the one-row guard | Green. An equivalent mutant; see the observations |

### Edge probes (candidate library)

All produced the expected outcome:

- Single-instrument wide and long reads: rich header, helpers work.
- First-pulse one-session reads in both layouts: rich header, matrix 1x3.
- `long[0, ]`: fallback.
- Wide numeric cell edit and long without `source`: rich header.
- Long NA source, factor `instrument_id`, `rename(value_new = value)`, and
  a wide character column: classed refusals.
- Metadata stripped, `bind_rows`, `filter` and `head`: bounded fallback
  with the note.
- Stale `[rep(...), ]` keeps the metadata in both layouts, so it exercises
  the structural check.

### Challenge replay, history part, on the candidate

All 26 verb-by-layout rows now print as the model predicts. Rich prints
remain only for identity, long arrange, numeric edits and wide
same-shape mixture. Long mixed source is now refused. Long rename now
gives `ledgr_invalid_history_result` instead of `simpleError`.

### Cost

My own fixture: 300 instruments by 1,500 sessions, width 80, median of
five batches.

| Operation | Base ms | Candidate ms |
| --- | ---: | ---: |
| Wide check | 0 | 0.2 |
| Wide print | 17 | 15 |
| Long check, 450,000 rows | 10 | 10 |
| Long print | 0 | 14 |
| Long `ledgr_history_matrix()` | 12 | 14 |
| Sweep print, 20,000 rows | 157 | 163 |
| Review print, 100 top rows | 76 | 80 |

This agrees with the report (long print about 1 → 14 ms; sweep and review
within a few percent). The consistency check is vectorized: `match()`,
`anyDuplicated()` and one vectorized source comparison. The only `vapply`
runs over wide columns (instruments). The preview preference loops over
setting columns and reads only the preview rows, so it adds no
per-candidate or per-bar R loop. In the candidate run, the 20,000-row sweep
header changed from `k1 k2 k3` to `m q k1`.

### M1 overlap

`git diff 61ce108a 995b85bb -- R/sweep.R R/sweep-review.R tests/testthat/test-candidate-evidence.R tests/testthat/test-selection-status-and-eligibility.R`
shows WS124's admission and evidence hunks and this cut's call-site and
test blocks. They don't overlap. I did a scratch
`git merge --no-commit --no-ff 61ce108a` into `995b85bb`, in a throwaway
worktree under `E:/ledgr-tmp/ws128-review/`, since removed. Every code, test,
contract and help file auto-merged.

The only conflict is `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`.
This cut does not touch that file; the conflict is between M1's register
and the Cut 66-68 registration in `6ee0b7b0`. The merged tree installed
and ran green with debug on:

- candidate-evidence: 457 passed.
- selection-status-and-eligibility: 225 passed.
- context-pulse-data: 258 passed.

The later revalidation after integrated Cut 62/63/64/65 still belongs to
the cut's revalidation bullet.

### Not run

Per the brief, I did not run the whole suite, the debug comparison,
`R CMD check` or the vignette render check. The release lead runs these in
the final round. The base and candidate worktrees and libraries remain
under `E:/ledgr-tmp/ws128-review/` for reuse.

## Focused re-check

**Verdict: PASS.**

Scope: `git log --oneline e10472b9..HEAD` lists one commit, `4e21bad7`
("Cut 66: apply the five close-review patches"). I checked
`git diff e10472b9 4e21bad7`. `git diff --check` is clean, and the diff
adds no carriage returns.

| Finding | Change in `4e21bad7` | Result |
| --- | --- | --- |
| 1. Stale render | `vignettes/causal-history.md:96` now reads `    ledgr_history (originating read)` | Matches the proposed edit |
| 2. Vacuous assertion | `test-selection-status-and-eligibility.R:369` now reads `shown <- capture.output(returned <- print(quiet_view))` | Matches exactly |
| 3. Wide type witness | `test-context-pulse-data.R:506` is renamed. Lines 518-522 add `wide_text` (character `AAA`) and `wide_time` (numeric `ts_utc`) to the refusal loop | Matches exactly |
| 4. NEWS and comments | `NEWS.md:129-130`, `R/display-text.R:235-236` and `R/sweep.R:1033-1035` | Text matches the proposed patches |
| 5. Defect line | `# LDG-3453: constant settings could take the preview slots of varying ones.` sits above `test-selection-status-and-eligibility.R:323` | Matches exactly |

Nothing else changed, apart from a "Close-review patches" section appended
to `dev/audit/ws128/implementation.md`, which is evidence only. The R
changes in this commit touch comments only. Production code is identical
to `995b85bb`.

Re-run: a fresh detached worktree at `4e21bad7`
(`E:/ledgr-tmp/ws128-review/recheck`), installed with
`R CMD INSTALL --preclean` into `E:/ledgr-tmp/ws128-review/lib-recheck`.
Debug was on (`LEDGR_INTERNAL_DEBUG=1`), with `TMPDIR`, `TEMP` and `TMP`
under `E:/ledgr-tmp/ws128-review/tmp`. I did not use `load_all`. The runner
is the same as in the first review, with the topic files and the fault
source taken from the fresh worktree.

| Run | Result |
| --- | --- |
| `test-context-pulse-data.R` | 262 passed, 0 failed, 0 errors, 0 warnings, 0 skips |
| `test-candidate-evidence.R` | 408 passed, 0 failed, 0 errors, 0 warnings, 0 skips |
| `test-selection-status-and-eligibility.R` | 219 passed, 0 failed, 0 errors, 0 warnings, 0 skips |
| `wide_type` fault (wide numeric-column check bypassed) on `test-context-pulse-data.R` | Red: 260 passed, 2 failed, in "history adapters require exact names, column types and agreeing long source" |

Not run, per the brief: the whole suite, the debug comparison, `R CMD check`
and the vignette render check. The release lead runs these in the final
round.
