# Cut 72 WS135 implementation

Base `9b6cd5c2`. Authority is the accepted Cut 72 proposal and review at
`700f15ad`, the maintainer's 2026-12-29 decision, and the WS12 editorial
evidence at `1f54caea`.

## Changes by file

| File | Proposal requirement implemented |
| --- | --- |
| `R/availability-results.R` | LDG-3465 recognizes the exact ordered schema and prints records, histories, selections and empty results. Records show saved decisions, attempts, targets, positions and applicable notes. Histories keep the whole-result tally, the eight-row preview, row attribution and the conversion route. Selections preserve column order and names, including user-added and packed columns. The print and return help are the only hunks in the file. |
| `R/display-text.R` | The shared helpers format UTC instants and quantities, wrap identifiers intact and lay out label-value entries. They reuse the existing width, padding, wrapping and midnight helpers. |
| `R/snapshot.R` | LDG-3466 formats typed bounds and metadata counts, keeps the full ID and shows the database path, connection and process-local hash proof. The existing info call and error fallback still own the read. |
| `R/pulse-snapshot.R` | LDG-3466 displays the UTC instant to seconds, universe and counts, state, exact cash and equity, and nonzero holdings. |
| `tests/testthat/test-result-reads-and-explanations.R` | LDG-3465 semantic witnesses, including unchanged values and class, invisible return, received codes and row roles, and the mocked opener with its `summary(bt)` control. |
| `tests/testthat/test-snapshot-identity-and-verification.R`, `test-snapshot-point-in-time-facts.R`, `test-context-inspection.R` | LDG-3466 witnesses for dates, intraday seconds, exact ID, open and closed handles, process-local verification, quarantine count and the pulse's declared close and fractional cash. The existing unverified assertion remains in place. |
| `man/ledgr_run_explain.Rd` | Regenerated with roxygen2 8.1.1. The return section describes the four forms, offline printing, `tibble::as_tibble(x)` and `names(x)`. |
| `inst/design/contracts.md`, `NEWS.md` | The single explanation print sentence in `#contract-result-read-surfaces` and three NEWS source lines. |
| `dev/audit/cut58/ws119/gallery_replay.R` | The 20-line replay binds explanation evidence to each role's actual header, outcome cells or tally. The owner is LDG-3465. |
| `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` | The three requested status changes to `in_progress`. |

The explanation renderer projects at most eight rows. Counting and the
single- versus mixed-instrument check use the whole result with `table()`
and `unique()`. Iteration in the renderer is over preview rows, selected
columns and display blocks. The contract, reader and snapshot proof scopes
remain those of the existing entry points.

## Verification

Windows x64, R 4.6.1 and DuckDB 2.0.1. `LEDGR_INTERNAL_DEBUG=1` was set before
loading ledgr. `TMPDIR`, `TEMP` and `TMP` were under `E:/ledgr-tmp/ws135`.
The four topic files in the table passed with debug on. The explanation
topic was rerun after the packed-column witness. The snapshot and pulse
topics were rerun after adding singular counts to the snapshot line.

The following faults were planted one at a time in the installed candidate
namespace in scratch R processes. Each run used the corresponding ordinary
topic assertion. Every red result was an assertion failure, with zero
uncaught errors. Restoring the original binding passed the same witness.

| Fault | Discriminating witness | Red failures | Green assertions passed |
| --- | --- | ---: | ---: |
| LDG-3465.1 Recognize names as a set | Reordered full schema retains its names, order and selection header | 6 | 103 |
| LDG-3465.2 Print only the post-risk target | Real 100/30 cap and distinct missing-target evidence | 8 | 71 |
| LDG-3465.3 Map known codes with unknown passthrough | Exact `filled`, `no_fill` and `no_action` in the record header | 4 | 71 |
| LDG-3465.4 Drop the run note | Saved `INCOMPLETE` and incomplete performance | 1 | 14 |
| LDG-3465.5 Compact intraday times to minutes | `21:00:00` decision and `14:30:05` attempt | 2 | 71 |
| LDG-3465.6 Clip the header ID | Reconstructed long instrument ID at all three widths | 3 | 71 |
| LDG-3465.7 Tally only the preview | Day-10 refusal appears in the tally outside the eight shown rows | 3 | 92 |
| LDG-3465.8 Lose row attribution | Continuation assigns `insufficient_cash` to row 2 | 1 | 92 |
| LDG-3465.9 Add a caught read attempt | Three value prints increase the mocked opener counter. The green control still calls it once. | 2 | 86 |
| LDG-3466.1 Print the raw start instant | Both date and intraday range checks reject epoch digits | 12 | 70 |
| LDG-3466.2 Restore the 32-character ID clip | The 40-character snapshot ID reconstructs exactly | 6 | 70 |
| LDG-3466.3 Truncate the cash balance | `1,234,567.5` remains fractional at all three widths | 3 | 43 |

The offline witness compares the record, history and selection live,
closed, after renaming the database and after an RDS round trip. The mock
observes zero reads from the three prints. `summary(bt)` signals exactly
`forbidden_read` and brings the counter to one. The existing explanation
and stored-state assertions also passed in the topic file.

## Captured output

These are installed S3 prints. Each file groups the actual output by case.
Snapshot database locators are redacted as `<temporary file>`.

| Print | 48 columns | 80 columns | 120 columns |
| --- | --- | --- | --- |
| Explanation records, histories, selections and empty results | [48](output/explanation-48.txt) | [80](output/explanation-80.txt) | [120](output/explanation-120.txt) |
| Snapshot daily and intraday bounds, counts, proof and connection | [48](output/snapshot-48.txt) | [80](output/snapshot-80.txt) | [120](output/snapshot-120.txt) |
| Pulse seconds, balances, universe and context counts | [48](output/pulse-48.txt) | [80](output/pulse-80.txt) | [120](output/pulse-120.txt) |

The accepted feasibility probe also ran on the installed candidate at 60,
80 and 120 columns. Its forced-colour check found zero escape-code lines in
the single explanation, history and snapshot prints. The probe reported
three existing intraday metric-calendar warnings in its separate metric
cases.

## Cut 58 replay

The replay used installed builds of `9b6cd5c2` and WS135. A scratch copy set
debug on in the replay's child processes. Both roles passed all five
explanation first-screen cases. The original gate passed all 26 base cases
that exist and all 29 candidate cases at 80 columns. The three base-absent
cases are the existing candidate comparison supplement.

| Candidate scratch capture | Original | Planted edit | Result |
| --- | --- | --- | --- |
| `quick-why-all` | Required tally outcome ends at line 2 | Move the tally to line 21 | FAIL, outcome ends at 21 |
| `one-decision` | `AAA \| no_fill` on line 1 | Replace the header outcome and put `no_fill` under `Reason` | FAIL, header evidence is absent |

The comparison reported 38 changed case-widths. Twenty are LDG-3465
explanation rows. Eight are LDG-3466 context rows (`snapshot`,
`snapshot-summary`, `after-summary` and `pulse` at both widths). The
historical owner map still reports four of those context rows as unexplained
and assigns the other four to the previous summary ticket. Four differences
are elapsed seconds in run metadata, and six are candidate-only comparison
supplement rows. The explanation code was final on this replay. The later
singular snapshot count wording is in the delivered captures and the final
snapshot topic rerun.

## Production line counts

Gross is added plus deleted source lines. Net is added minus deleted. The
roxygen return paragraph is excluded with the generated help, tests, replay,
contract, NEWS and evidence.

| Production file | Added | Deleted | Net | Gross | Proposal net | Proposal gross |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `R/availability-results.R` | 177 | 94 | +83 | 271 | +60 to +100 | 180 to 220 |
| `R/display-text.R` | 42 | 0 | +42 | 42 | +35 to +50 | 35 to 50 |
| `R/snapshot.R` | 24 | 25 | -1 | 49 | +5 to +15 | 40 to 55 |
| `R/pulse-snapshot.R` | 18 | 9 | +9 | 27 | +3 to +8 | 12 to 20 |
| WS135 total | 261 | 128 | +133 | 389 | +103 to +173 | 267 to 345 |

The explanation replaces the old dropping-table formatter with a record and
shared continuation blocks. That replacement accounts for the explanation's
gross overage. The pulse overage includes rendering the long universe,
keeping the existing context counts and preserving precision.

## Qualification handoff

The integrated full suite, debug comparison, package build and checks, and
post-Cut-64 read-boundary qualification belong to the release lead's booked
qualification. WS132's reader changes require the explanation evidence to be
repeated on that integrated tree. WS12 owns the draft-article discovery check,
interactive and rendered evidence, and production re-render.

## Branch delivery

The checkout's shared Git index could not be written. The three commits were
made on `fix/ws135-explanation-presentation` in a scratch repository rooted
at the same base. Direct `git push` could not connect to GitHub over HTTPS.
The GitHub connector also required approval, which this session cannot grant.
The remote branch remains unpublished. The verified bundle is available at
`E:/ledgr-tmp/ws135/ws135.bundle` and names the requested branch with
`9b6cd5c2` as its prerequisite.

## Close-review patches

Both affected topics, `test-context-inspection.R` and
`test-result-reads-and-explanations.R`, passed with `LEDGR_INTERNAL_DEBUG=1`
and temporary files in the WS135 scratch directory.

1. **NEWS wording.** The entry now says "the strategy target and the
   post-risk target". The wording matches the separate `Strategy target`
   and `After risk checks` fields in the recaptured 100/30 risk-cap record.
2. **Pulse label alignment.** A 17-column label field aligns `Nonzero
   holdings:` with the other values. Before the patch, the topic witness
   found cash and equity starting at column 20 and holdings at column 21
   at each of 48, 80 and 120 columns. All three comparisons passed after
   the patch, and all three pulse captures were refreshed.
3. **Cut 58 replay.** The gate recognizes `instrument` headers and
   indented rows through the next blank line. It reconstructs a wrapped
   record's instrument ID through the line ending in its outcome. The
   owner map assigns the snapshot and pulse context cases to LDG-3466.
   The new `quick-why-mixed` case uses two instruments from the existing
   quickstart run. The old gate missed the mixed history's outcome cells
   and the wrapped record's header. The patched gate found the mixed
   outcomes by line 4 on both roles and the wrapped header on line 3.
   With debug on, all 27 present base cases and all 30 candidate cases
   passed the 80-column gate. All eight changed context case-widths were
   assigned to LDG-3466, with zero unexplained displays across the replay.
   The earlier faults still failed. Moving the `quick-why-all` tally to
   line 21 put its outcome evidence beyond the 20-line limit. Moving
   `no_fill` from the `one-decision` header into `Reason` left no header
   evidence. An unexpected valuation warning also failed the gate.
4. **Numeric alignment.** The history passes `target`, `position` and
   `strategy target` to the table's `right` argument. Selections pass
   the columns formatted as quantities. The renderer uses `ledgr_pad_left`
   and retains the width of a final numeric column. Before the patch, the
   history witness found different right edges for all three numeric
   columns across its two rows. The selection witness found right edges at
   columns 15 and 25 for `30` and `12,345,678.5`. Both witnesses passed after
   the patch, and the 48-, 80- and 120-column explanation captures were
   refreshed.

**Correction round 2.** The record gate stops at the first blank line and
checks suffix candidates in order until the reconstructed ID matches the
saved instrument. The saved replay and the fresh replay with debug on
produced the same 80-column gate report as round 1. All 27 present base
cases and all 30 candidate cases passed. The mixed and wrapped record
controls also passed.

| Replay probe | Before correction | After correction |
| --- | --- | --- |
| Saved ID whose first 80 columns end in ` \| no_action` | FAIL | PASS, matching header ends at line 2 |
| `AAA`, blank line, then `\| no_fill` | PASS, suffix found on line 3 | FAIL, header evidence is absent |

The tally moved to line 21 and the reason-only `no_fill` still failed. The
unexpected valuation warning also still failed.

## Reason combinations (maintainer, 2026-12-29)

History rows and their continuations print `execution_reasons` verbatim. The
whole-result tally groups the stored combinations by outcome, orders them by
descending count, and uses radix order for ties. Plain fills and default
`no_action` rows contribute only to their outcome totals. A sole combination
that accounts for the entire outcome prints without a separate count.
[Result Read Surfaces](../../../inst/design/contracts.md#contract-result-read-surfaces)

The line-20 notice was removed because the brief placed the observation in
this implementation record. The history prints its heading, tally, preview
and footer directly at every width. In the crowded topic witness at 80
columns, the tally spans lines 2–16, the preview spans lines 17–25, and the
footer spans lines 26–27.

**Primary first.** The stored rejection combination starts with the primary
reason. `R/fold-plan.R:51` takes the first code of the rejection's segment as
`primary`, and `R/fold-carrier.R:659–670` starts the joined text with that same
code. `R/fold-loop.R:676–687` assigns both values and `R/fold-loop.R:1009–1010`
writes them to the execution diagnostic. Fills use the same decoder at
`R/fold-loop.R:616,658–659,1019`. The renderer preserves the stored order.

The explanation topic used R 4.6.1 with `LEDGR_INTERNAL_DEBUG=1` set before
load and temporary files in the WS135 scratch directory. Before this
follow-up, the topic produced 12 failures and 820 passes on `6f8376c3`,
including one failure from the former notice assertion. The revised test
checks that the crowded tally starts on line 2, directly below the heading.
The debug-on rerun under the native UTF-8 locale passed all 832 assertions
with zero failures, errors or warnings.

| Witness | Failed on `6f8376c3` | Passed on corrected tree |
| --- | ---: | ---: |
| A refusal past the eight-row preview appears in the tally at 48, 80 and 120 columns | 3 | 3 |
| Whole-result combination counts, including a reason-bearing fill and unknown codes | 1 | 1 |
| Plain fill and default no-action counts stay bare alongside a reason-bearing refusal | 1 | 1 |
| Equal counts sort by byte order | 1 | 1 |
| Full multi-reason row, narrow per-row continuation and narrow shared continuation | 3 | 3 |
| Unknown combination and missing combination marker in history rows | 2 | 2 |

After the notice was removed, the debug-on Cut 58 replay passed all 27
present base cases and all 30 candidate cases at 80 columns, with zero
unexplained display changes. Every explanation case supplied its required
items by line 4 on both roles. The combination-aware gate found
`2 no_fill (insufficient_cash)` on line 2 of the 13-line `quick-why-all`
candidate display. Moving the tally to line 20 passed and moving it to line
21 failed. A reason named `no_fill` did not satisfy the outcome check, and
an unexpected valuation warning failed the gate.

The three explanation captures were regenerated from the installed candidate
at 48, 80 and 120 columns. Their contents matched the prior captures.

| Captured history | 48 columns | 80 columns | 120 columns |
| --- | ---: | ---: | ---: |
| Refusal past the preview | 15 lines | 13 lines | 13 lines |
| Multi-reason no-fill | 17 lines | 11 lines | 7 lines |

The correction adds 36 and removes 7 production lines in
`R/availability-results.R` (net +29, gross 43).

## Review items on the reason correction

| Witness | Before | After |
| --- | --- | --- |
| Width and exact reconstruction in shared and per-row history continuations at 48, 80 and 120 columns | All 12 assertions failed. Each continuation printed the 134-column code on one line. | All 12 passed. Each label precedes the split code, and joining its pieces recovers the original value. |
| Equal counts for `Z_future` and `a_future` | C and English collation gave opposite tally orders. | The tally uses byte order under both collations. |
| Direct zero-row tally | The call errored in `order()` because the empty table had no names. | The call returns `character()`. |
| Late refusal and dates outside the tally | The old assertion passed with `no_fill insufficient_cash`, `2020-01-09` or `2020-01-10` planted in the heading. | The corrected assertion failed for all three planted headings and passed on the actual print with the refusal confined to the tally. |

The affected topic ran once on the corrected build with R 4.6.1 and
`LEDGR_INTERNAL_DEBUG=1` set before load. All 846 assertions passed, with
zero failures, errors or warnings.

At width 80 the longest history line was 80 columns. The same code in a
single-decision record still printed a 134-column line, so NEWS now states
the width behavior for history continuations. The prior explanation
captures matched fresh renders. The 48-, 80- and 120-column captures each
add the history with an over-width combination on row 1.

The debug-on Cut 58 replay passed the 80-column first-screen gate for all
27 present base cases and all 30 candidate cases. It compared 366
case-widths, with 38 changed displays and zero unexplained changes.
