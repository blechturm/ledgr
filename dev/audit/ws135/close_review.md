# WS135 close review (Cut 72, LDG-3465 and LDG-3466)

Role: independent Type 1 technical close review
Reviewed: `fix/ws135-explanation-presentation` at `aa3b8d16`, against
integration `9b6cd5c2`
Authority: Cut 72 proposal and review at `700f15ad`; the register at
`9b6cd5c2` (Cut 72, WS135, LDG-3465, LDG-3466); the maintainer's decisions
of 2026-12-29 (console presentation sections); WS12's gallery at `1f54caea`,
used only as an editorial reference.

## Verdict: PASS_AFTER_PATCHES

The production code meets LDG-3465 and LDG-3466 on arbitrary inputs. It
recognises the schema exactly as before. It shows both targets when they
differ and prints missing values as `unavailable`. It keeps a missing attempt
(`none recorded`) separate from the explain-time `no_action` default, which
has no attempt line. Codes print as stored, with no table. One time rule
covers all shown instants. Histories carry the whole-result tally, the
eight-row preview, the omitted count, row attribution and one route.
Selections keep exact names, order and every column across continuation
blocks. The snapshot and pulse prints show readable UTC, the full ID, proof
scope and connection state, and no `Daxis`. The prints add no read, return
their input invisibly and unchanged, and add no export, argument, class,
S3 registration or dependency. No overview, summary or completion print
changed. I found no fixture-specific wording or mapping carried over from the
prototypes. The findings below are all Low. Patches 1 to 3 are required;
patch 4 is optional.

## Findings

1. **Low: the NEWS wording does not match the print.**
   `NEWS.md:45` says "both rule and post-risk targets". The record labels them
   `Strategy target` and `After risk checks`
   (`R/availability-results.R:988-990`), and nothing in the package calls the
   first one a "rule" target. Patch: "Single-decision explanations show both
   the strategy target and the post-risk target when they differ."

2. **Low: one pulse label is out of alignment.**
   `R/pulse-snapshot.R:279` pads labels to 16 columns, but
   `Nonzero holdings:` is 17 wide. Its value starts one column to the right of
   the others at every width (`output/pulse-48.txt:10`, `-80`, `-120`).
   Patch: `label_width = 17L`.

3. **Low: the Cut 58 replay cannot read mixed-instrument rows, and its owner
   map leaves out LDG-3466.**
   - `dev/audit/cut58/ws119/gallery_replay.R:185-189` recognises only a
     header that starts with `row`, `instrument_id` or `decision`, and only
     rows that start with a date or a row number. A mixed-instrument history
     that fits without continuation has the header ` instrument decision ...`
     and rows like ` AAA  2020-...`, so the replay finds no outcome cells. With
     eight rows or fewer there is no tally to fall back on, and the gate
     FAILs. None of the five current cases is mixed, so this cannot cause a
     false PASS today. A candidate record whose instrument ID wraps fails the
     same way, because the header check at `:167` reads only `text[1]`.
   - The owner map at `:337-351` has no LDG-3466 entry. The implementation
     record (`implementation.md:92-97`) says four context rows show as
     unexplained and four are credited to LDG-3428. The proposal requires
     every changed display to be dispositioned against LDG-3465 to LDG-3468
     (item 6). The prose in `implementation.md` does that, but the harness
     output does not.
   - Patch:
     - Add `instrument +` to the header pattern at `:187`.
     - Treat every indented nonblank line after a recognised header as a row,
       until the next blank line, in place of the date-or-number test at
       `:185`.
     - Add
       `"LDG-3466 snapshot and pulse context" = "^(snapshot|pulse|snapshot-summary|after-summary)$"`
       before the LDG-3428 summary rule.
   - The 20-line rule (`limit = 20L`) and the negative valuation-warning check
     (`shown == wanted`, `:238-241`) are unchanged, and both red
     demonstrations are recorded. The role-aware rule otherwise follows
     proposal item 6 and the round-3 F5 carry for the base tally.

4. **Low, optional: numbers in the tables are now left-aligned.**
   `R/availability-results.R:1110` pads every cell on the left side only. The
   old print right-aligned numeric columns, and so does WS12's accepted
   gallery (`1f54caea:dev/audit/ws12/presentation/gallery.md:307-309`,
   `416-424`). A history whose positions run from `30` to `12,345,678.5` is
   harder to scan. The proposal does not set an alignment, so this is not a
   requirement. Patch, if wanted: give `ledgr_print_explanation_table` a
   logical `right` argument and use `ledgr_pad_left` (keeping the last
   column's width) for numeric columns. The history passes `target`,
   `position` and `strategy target`; the selection passes the columns it
   formats with `ledgr_display_quantity`. This costs about 5 lines.

Observations, no patch:
- At 48 columns, record entries whose value is too long for the padded column
  fall back to `label value` without padding. Examples are `Run`,
  `All reasons` and `Restricted` (`output/explanation-48.txt:10, 227, 284`).
  The content is unchanged, and the "same content at every width" witness
  holds.
- In a history, the post-risk column is labelled `target` while the record
  calls it `After risk checks`. The proposal names it "target (after risk)".
  A first-time reader may not see at once which target the column shows.
- When the reason moves below a table that fits without continuation, the
  `Row <i>` lines refer to rows that carry no number. Readers have to count
  at most eight rows.
- The selection's continuation key is named `row`, which a user-added column
  could also be called.
- The quantity formatter falls back to 17 significant digits, so a computed
  value can print as, for example, `0.30000000000000004`. That is exact,
  which is what the rule asks for.

## Checks

- **Requirements and principles (check 1).** All met, as summarised in the
  verdict.
  - The `no_action` default is detected from the returned value alone
    (`:977-978`), matching the explain-time defaults in
    `contracts.md:3848-3851`.
  - The run note reads only `completion_status` and `complete_performance`.
  - Mark, restriction and run notes appear only when they apply.
  - Long identifiers wrap with every character kept: the record header, the
    history header, a wide instrument column through `Row <i>` blocks, the
    snapshot ID and the database path.
  - The only shortening is the existing middle clip on an overlong selection
    cell.
- **Scope and boundaries (check 2).** Production changes are limited to the
  explanation print and its `@return`, four helpers appended to
  `R/display-text.R`, and the snapshot and pulse prints. NAMESPACE is
  unchanged. Every print still ends in `invisible(x)`. The snapshot keeps its
  `ledgr_snapshot_info()` call, the `tryCatch` fallback and
  `snapshot_state()`.
- **Witnesses and planted faults (check 3).**
  - Every witness and all twelve faults listed in the proposal are present.
    Each fault names an input that tells it apart, and its red and green runs
    are recorded (`implementation.md:41-54`).
  - The tests are semantic: they anchor on labels and values, not on spacing.
    They extend the topic files and check value, class and invisibility on
    every print.
  - The mocked opener has its `summary(bt)` control (`forbidden_read`, count
    1). The offline bound of under 20 lines and the middle-clip check are
    kept. `test-snapshot-identity-and-verification.R:511` is untouched.
  - No test was weakened. The removed pins (old header, hidden-column note,
    `Pulse Snapshot`, the `Quarantined:  2` spacing) are the reworks the
    proposal's test table schedules.
- **Contract, help, NEWS (check 4).**
  - The contract sentence at `contracts.md:3833-3835` is accurate and minimal.
  - The `@return` text and `man/ledgr_run_explain.Rd` describe the four forms,
    exact codes, offline printing, `tibble::as_tibble(x)` and `names(x)`.
  - NEWS: see finding 1.
- **Captured outputs (check 5).**
  - At 48, 80 and 120 columns they show what the proposal promises: both
    targets on the 100/30 cap, `none recorded`, no attempt line on
    `no_action`, seconds on `21:00:00` and `14:30:05`, dates on daily data,
    the whole-result tally, `Row <i>` attribution, continuation blocks with
    exact names, epoch-free snapshot dates, the full 40-character ID, and
    `1,234,567.5`.
  - No line passes its width except indivisible tokens.
  - The section title "shared reason at 48 columns" also appears in the 80-
    and 120-column files. That is a label in the capture harness, not output.
- **Footprint (check 7).**
  - Net +133 is inside +103 to +173.
  - Gross 389 is 44 lines over 345. The overage is in
    `R/availability-results.R` (271 against 180 to 220): the old
    column-dropping formatter had to be deleted whole (94 lines), because
    continuation replaces hiding columns.
  - The extra lines are justified for arbitrary inputs:
    - packed-column handling, 4 lines;
    - the wide-column `Row <i>` path, which keeps long instrument IDs intact;
    - the pulse's long-universe branch.
  - Nothing material can be removed without losing a requirement.
- **Seven shapes (check 8).** Pass.
  - The prints project at most eight rows once (`x[shown, , drop = FALSE]`).
  - Whole-result work is vectorised `table()` and `unique()`.
  - Iteration covers only preview rows (at most eight), selected columns and
    display blocks.
  - No frames are built per element, no subset runs in a loop over IDs,
    there is no quadratic check and no scalar write into an environment.
  - `ledgr_display_quantity()` formats one value at a time on purpose, so
    each value keeps its own precision. It is bounded here. If WS136 reuses
    it on a collection that grows with rows, that would be shape 3 and would
    need a stated reason.

## Point 6 ruling: exact codes

- **The code and the proposal agree.** The proposal's "Exact machine values"
  rule requires codes exactly as stored, with no translation table. It names
  "No fill" and "Insufficient cash" among the prototype wording to remove,
  and item 8 excludes the glossary. The code prints `execution_outcome`,
  `execution_reason`, `execution_reasons` and the restriction and mark codes
  verbatim (`R/availability-results.R:980-982, 993-1001`, history cells at
  `:1016-1025`). Planted fault 3 shows that a label table with unknown
  passthrough fails the witnesses.
- **It departs from the gallery, not from the maintainer's decision.** The
  gallery the maintainer reviewed shows "No fill" and "Insufficient cash"
  (`gallery.md:25-26`). His binding principles ask that unknown codes stay
  intelligible and that exact machine values stay in the returned objects.
  Humanised print labels would have been compatible with those principles.
  The proposal chose exact codes, and the maintainer approved that proposal
  as written on 2026-12-29.
- **It was never put to him as a separate question.** The approval question
  named only D1 and D2. The release lead should therefore state this
  difference from the gallery plainly in the next checkpoint report. This
  review does not change it.

## Carried to the formal close (not findings against this branch)

- WS12's pre-close scratch render must still confirm the first-use article's
  discovery route (proposal, LDG-3465 "Discovery" and item 6).
- The explanation read and print evidence must be repeated after Cut 64
  (WS132's R-view check).
- The integrated qualification is still owed: full debug suite,
  `tools/debug-comparison.R`, build and check, and the read-boundary rerun.
- The branch is reported as available only as a bundle, not pushed
  (`implementation.md:129-137`).

## Focused re-check

**Verdict** `CHANGES_REQUIRED`

1. NEWS uses “strategy target” and “post-risk target,” as requested.
2. Pulse uses `label_width = 17L`. The witness checks that the cash, equity and holdings values start in the same column at all three widths.
3. Cut 58 recognizes mixed rows, passes the wrapped-record witness and assigns all eight context displays to LDG-3466. The 20-line limit and negative warning check are unchanged. The wrapped-header check has one remaining defect below.
4. Histories and selections right-align quantity columns, including a final numeric column. Both witnesses compare the right edges of specific values.

`quick-why-mixed` is sound. Running the capture expression confirmed that `rbind` preserves the explanation class and exact ordered schema, and the print identifies two instruments. The new case is confined to the dev capture and replay.

Both table callers supply `right`. Each supplies one nonmissing flag per cell column. Empty selections return before indexing, and each packed matrix or data-frame column contributes one `FALSE` flag and one cell per row.

The alignment witnesses failed on the pre-patch build and passed on the patched build. The mixed and wrapped replay probes failed against the old gate, and the late tally, reason-only outcome and extra warning still failed against the patched gate. The witnesses check values, roles or relative alignment. No existing test was weakened. Both topic files passed with debug on. All nine captures matched fresh output at 48, 80 and 120 columns after removing the capture harness’s final blank separator.

**Remaining item, patch 3.** `dev/audit/cut58/ws119/gallery_replay.R:168` stops at the first suffix match. A real record whose 80-column instrument chunk ends in ` | no_action` fails even when the next line completes the correct header. The check also accepts `AAA`, a blank line and `| no_fill` as a header. Search suffix candidates within the opening contiguous block and accept the first whose reconstructed ID matches the saved instrument. Add both cases to the replay probe.

## Confirmation of the replay-gate fix

**Verdict** `PASS`

1. The gate checks suffix candidates up to the first blank line and accepts the first whose reconstructed ID exactly matches the saved instrument.
2. R probes confirmed that the 80-column chunk ending in ` | no_action` passed when line 2 completed the header. `AAA`, a blank line, then `| no_fill` failed. A header with no blank line passed, and a blank first line and a block with no suffix candidate both failed.
3. The commit changes only the wrapped-header check. R probes confirmed that line 20 passed, line 21 failed, and an unexpected valuation warning failed the gate.

## Review of the reason-combination correction

**Verdict** `CHANGES_REQUIRED`

1. The tally uses the whole result, prints exact codes, keeps plain fills and default no-action rows bare, and counts partial coverage explicitly. Missing values, unknown codes and an outcome-only selection behave sensibly. Reason ties use radix order. Long codes wrap intact in the tally but overflow history continuations. The single-decision view is unchanged.
2. Primary comes first. The rejection planner takes the segment's first token and the decoder starts the joined text with it. The fold writes both values. Fills use the same decoder, and the no-attempt default sets both fields to `no_target_change`.
3. Rows are masked and split once. The tally loop visits distinct outcomes with visible reasons. Formatting visits tally text, and history row formatting is limited to the eight-row preview.
4. The assertions check tally contents and row attribution. The byte-order witness distinguishes radix from the default order under English collation. The debug-on topic ran once with zero failures and seven native-encoding warnings in the existing reconciliation case. One negative assertion lost coverage of the heading.
5. The Cut 58 gate accepts line 20 and rejects line 21, a reason-only outcome, and an unexpected valuation warning. The product uses the current display width.
6. Help and the result-read contract sentence remain accurate. The 80-column claim in NEWS.md:121 fails for an overlong combination in a history continuation.
7. Both changed history blocks match fresh renders at 48, 80 and 120 columns.

- **Medium**, `R/availability-results.R:1065` and `R/availability-results.R:1068`. A 144-column combination prints as one line in both shared and per-row continuations. Keep the current layout when the code fits. For an over-width code, print the label and split the exact value with `ledgr_wrap_identifier()`. Assert the width and reconstruct the original code in both layouts.
- **Low**, `R/availability-results.R:964` (predates this commit). Outcome ties follow locale collation. Equal counts for `Z_future` and `a_future` reverse between C and English collation. Use `order(-tally, names(tally), method = "radix")`.
- **Low**, `R/availability-results.R:964`. The extracted tally errors on a zero-row input because `names(tally)` is `NULL`. The public printer already handles empty results. Return `character()` before sorting an empty tally.
- **Low**, `tests/testthat/test-result-reads-and-explanations.R:204`. The negative check now excludes the heading as well as the tally. Use `printed[-tally_lines]` so a late refusal or date in the heading still fails.

## Confirmation of the four review fixes

**Verdict** `PASS`

1. Shared `Reason` and per-row `Row N` continuations wrap over-width codes intact at 48, 80 and 120 columns and retain the earlier short-code layout. At width 80, a 78-character code after either label moves to a separate 80-column line with two spaces of indentation through `ledgr_display_entry()` (`R/availability-results.R:1068`, `R/display-text.R:376`).
2. Outcome ties use `method = "radix"`. The witness distinguishes C from English collation through the default sort, and the tally prints `Z_future` before `a_future` under both.
3. The zero-row tally returns `character()`. Public empty output still prints `No decisions in this result.` and `Fields: names(x)`.
4. `printed[-tally_lines]` includes the heading. The negative assertion passed on the actual print and failed with each of `no_fill insufficient_cash`, `2020-01-09` and `2020-01-10` planted in the heading.

The change in `NEWS.md:120` matches the history behavior, which uses the active display width. The commit is confined to the four fixes, their witnesses and audit evidence, and the NEWS correction. The affected topic ran once with debug on and had zero failures and seven native-encoding warnings in the existing reconciliation case.
