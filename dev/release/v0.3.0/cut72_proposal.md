# Cut 72 proposal · console presentation refinement

Role: record
Status: draft, revised after the [independent coverage review](cut72_review.md)
(CHANGES_REQUIRED in round 1 and in the round 2 re-check; dispositions for
both rounds at the end). A third round goes to the maintainer. For
maintainer approval after re-check.
Authority: the maintainer's "Console presentation refinement" and "Visual
direction accepted; cut proposal authorized" decisions of 2026-12-29
([record](maintainer_decisions_2026-12-29.md)). This is a bounded
presentation exception to the scope freeze. Inputs: WS12's accepted
checkpoint at `1f54caea` (`dev/audit/ws12/presentation/gallery.md`,
`handoff.md`, `evidence.md`, `capture.R`, `render.R`), which are editorial
prototypes and not production code, and the
[feasibility assessment](presentation_feasibility.md). Identifiers are
collision-checked but not registered: Cut 72, WS135–WS136,
LDG-3465–LDG-3468. Only `tickets.yml` registers them, after acceptance.

Base: `integration/v0.3.0` at `a4813f38`. Its `R/`, `tests/`, `vignettes/`
and `contracts.md` match `b5f06b03` and the q1 candidate `f1e4ee8a`, so the
feasibility line numbers still hold.

**Shape.** One cut, two workstreams and one integrated qualification. Each
workstream has its own Type 1 claim and review point in `tickets.yml`.
- **WS135 (explanation and context)** has no known overlapping print hunk
  and no metric dependency. It starts after registration. It does share
  `R/availability-results.R` and its topic test with WS132 (Cut 64), which
  adds an R-view check in the explanation's read path. See item 5.
- **WS136 (run presentation)** shares `R/backtest-results.R`, the summary
  lead and the completion helpers with Cut 64 (WS126). It starts from the
  integrated Cut 64 semantics and reconciles on Cut 65's retained tree.

## Rules for every ticket

- **Print code only.** No new export, argument, class, column, value, read,
  S3 registration, dependency, rendering framework, colour, Unicode or
  interactivity. No change to execution, statistics, persistence, identity,
  format or lifecycle. Every print returns its input invisibly and leaves it
  unchanged.
- **Carried forward unchanged.** The read boundaries, including the proof
  and cleanup scopes of the reading prints, and the WS11a and WS11b
  decisions. Also the existing gates: the 20-line first screen, the
  read-boundary gates, the debug comparison and the release gates.
- **ASCII and lossless.** All layout text is ASCII through `cat()`, the same
  in interactive, batch and redirected sessions. Supplied identifiers and
  codes print losslessly. Where a display must shorten, the only shortening
  is the existing middle clip for an overlong selection cell and the
  contracted run-ID clip in the summary lead.
- **Exact machine values.** Show outcome, reason, restriction, mark, stop
  and status codes exactly as stored. Use no translation table: known codes
  print as themselves, and so do unknown codes.
  - Remove the prototype's fixture wording: "No fill", "Insufficient cash",
    "Target unchanged", "Final pulse, no execution", "freeze completed with
    assumptions", "Check frozen marks before interpreting", and the reworded
    "Distributions could be counted twice".
  - Existing disclosure text keeps its current words.
- **Never inferred.**
  - Show no price, fill size, fee, cash, shortfall or affordability.
  - A missing attempt time is never presented as a refusal.
  - A missing value prints as missing: `unavailable` in record layouts,
    `NA` in tables. It never prints as zero.
- **Times.** Use one display rule.
  - When every shown instant is at UTC midnight, print dates; otherwise
    print date and time to the second. State UTC once.
  - This retires the minute forms printed today. The explanation chooses
    minutes for all shown instants when every one is a whole minute
    (`R/availability-results.R:961-967`). The summary's time label chooses
    for each instant separately: a date at midnight, minutes when the
    seconds are zero, otherwise seconds (`R/backtest-results.R:1045-1049`).
- **Numbers.**
  - Quantities and targets go through one formatter: thousands separator,
    no forced decimals, and enough significant digits that 0.83333333 and
    12,345,678.5 print intact. A nonzero value never prints as 0.
  - Money keeps the current `$` and two decimals and gains the thousands
    separator.
- **Width.** Use `ledgr_display_width()`.
  - A long identifier wraps intact, with every character kept.
  - A call wraps only between arguments and never inside a quoted value; a
    single argument wider than the line stays whole.
  - Fixed disclosures that may exceed narrow widths are listed under D1.
- **Shared helpers.** Add them to `R/display-text.R` only: the time rule,
  the quantity formatter, the identifier wrap and a label-value line. Reuse
  `ledgr_wrap_text`, `ledgr_pad_*`, `ledgr_clip_middle` and
  `ledgr_ts_utc_all_midnight` (`R/result-table.R:26`).
- **No R iteration over histories.** The prints touch at most eight shown
  rows, and counts stay vectorised (`table()`).

## WS135 · LDG-3465 · explanation displays

**The problem for the researcher** (WS12, feasibility §2).
- The single decision shows object structure (`23 columns`) and only one
  target. A risk cap from 100 to 30 reads `filled - 30 30`.
- At 48 to 60 columns the target and position, which answer "requested
  against achieved", are dropped first.
- The restriction, mark state and run completion are in the row but never
  printed.
- Selections relabel the real field names (`ts_utc` prints as
  `decision time`).

**Scope.** Rewrite `print.ledgr_run_explanation()`
(`R/availability-results.R:929-1034`) and dispatch on the value.
- **Recognition is unchanged.** Only a value whose names are identical, in
  order, to `.ledgr_run_explanation_columns` (`:919-926`, `:940`) is a
  decision. A full schema with one row is a record. A full schema with more
  rows is a history. A value with zero rows takes the empty form.
  Everything else is a selection, including the full column set in another
  order.
- **Record (vertical layout).** Follow the gallery layout with these rules.
  - **Line 1:** the instrument ID, then `|` and the exact
    `execution_outcome`.
  - **`Reason`:** shows `execution_reason`. It is omitted when the value is
    the empty string, as for a fill. When `execution_reasons` differs, an
    `All reasons` line shows the exact recorded value.
  - **`Decision (UTC)` and `Attempt (UTC)`:** show `ts_utc` and
    `execution_ts_utc`. A missing attempt reads `none recorded`. The one
    exception is the explain-time `no_action` default, which has no
    execution diagnostic and omits the attempt line.
  - **Positions:** `Position before` shows `quantity` and `Position after`
    shows `resulting_position`.
  - **Targets:** when both are present and equal, one `Target position`
    line. Otherwise `Strategy target` and `After risk checks`, a missing
    one shown as `unavailable`.
  - **Notes, only when they apply:**
    - `Restricted`, with the exact reason or reasons, when
      `target_restricted` is TRUE.
    - `Mark`, with `mark_source` and `mark_age`, when the source is not
      `current_close`.
    - `Run`, with `completion_status` and incomplete performance, when the
      status is not `DONE` or `complete_performance` is FALSE. The note
      reads saved row fields only (`:867-873`, `:908-911`).
  - **No header and no route:** the record has no column count and no
    conversion route. Discovery moves as described below.
- **History.**
  - **Header:** `<instrument> | <n> decisions (UTC)`. A mixed-instrument
    value states its instrument count and adds an instrument column for
    attribution.
  - **Tally:** the whole-result outcome tally above eight rows, with exact
    codes.
  - **Rows and columns:** the first eight rows, with the columns decision,
    attempt, outcome, target (after risk), position (resulting) and reason.
    A strategy-target column is added when it differs on a shown row. The
    column is `position`, not the prototype's `Held`, which collides with
    the `held` field. A missing attempt shows `-`.
  - **Too wide:** the reason moves below the table, as one `Reason <code>`
    line when the shown rows share it, otherwise one `Row <i> <code>` line
    per row. If the table is still too wide, the remaining columns continue
    in further blocks keyed by row number. Every block shows its exact
    column labels, and no column is hidden.
  - **Footer:** `<k> more decisions` when rows are omitted, and the route
    to `tibble::as_tibble(x)` once.
- **Selection.**
  - **Columns:** the exact names in their order, in every continuation
    block. Every column prints, user-added columns included. List columns
    keep today's compact record text.
  - **Rows:** the first eight rows, and a row-count line. The tally shows
    when `execution_outcome` is selected and there are more than eight
    rows. When rows are omitted, the omitted count and the route print once.
  - **Clipping:** only a single cell wider than the line uses the existing
    middle clip. The value stays exact in the object.
- **Empty.** `No decisions in this result.` and the route `names(x)`.
- **Discovery.** WS12's accepted gallery supports moving single-record
  discovery out of the print. It has two owners, and the close review
  checks both routes.
  - **Help, owned by LDG-3465:** rewrite the print sentences in `@return`
    (`R/availability-results.R:748-752`). They describe the four forms,
    exact values, the offline print, and `tibble::as_tibble(x)` and
    `names(x)` for every field. Regenerate `man/ledgr_run_explain.Rd`.
  - **First-use article, owned by WS12:** Quickstart and Reading a Run
    teach the route.
  - **Checked before close:** the close review checks the draft article
    route in WS12's pre-close scratch render on the Cut 72 candidate (item
    6), with the editorial substitution disabled. The frozen-product
    re-render stays the single production render.

**Witnesses.** Extend `tests/testthat/test-result-reads-and-explanations.R`.
Rework the cases at `:170-228` and `:757-788` in place, from exact pins to
semantic assertions. The offline bound of under 20 lines at `:775-777` is
kept. Use small runs through the existing helpers, and value edits only
for states no public run produces. Each case keeps the value, class and
invisibility checks, with no golden output.
- **Exact codes, known and unknown.**
  - Known: `filled`, `no_fill`, `insufficient_cash`, `no_action`,
    `no_target_change` and `final_pulse_no_execution` appear verbatim.
  - Unknown: an outcome and a reason set by value edit appear verbatim.
    So does a label map with unknown passthrough.
- **Targets.**
  - A risk-capped decision (100 requested, 30 after risk, 30 held) shows
    both targets with their values.
  - An equal-target fill shows one target line.
  - A missing reason or target prints `unavailable`, and both targets then
    show.
- **Attempts.**
  - A cash refusal shows equal positions before and after.
  - A final-pulse refusal shows `none recorded`.
  - `no_action` shows no attempt line.
- **Multiple reasons, notes.**
  - The exact `execution_reasons` shows.
  - A halted holding shows its restriction.
  - A frozen or expired mark shows the mark.
  - An INCOMPLETE run shows the run note.
- **Times.** A `14:30:05` attempt and a `21:00:00` decision both print with
  seconds. Daily values print as dates.
- **Long ID.** The wrapped header lines, joined, equal the exact
  instrument ID.
- **Quantities.** 0.83333333, 1e-8 (not 0) and 12,345,678.5.
- **Widths 48, 80 and 120.**
  - No line exceeds the width, except an indivisible token.
  - The record carries the same content at every width.
  - A 48-column history keeps its target and position columns.
- **History tally.** A distinct outcome placed after row eight (the
  existing day-10 refusal) appears in the tally while absent from the shown
  rows. The omitted count and the route appear once.
- **History reasons.** One case has a shared reason and one has differing
  reasons, and both force continuation. Each `Row <i>` line names that
  row's actual reason.
- **Mixed instruments.** A mixed-instrument `rbind` shows the instrument of
  every row.
- **Selections.**
  - A reordered full schema prints as a selection, with its names in that
    order.
  - A user-added column prints. The `moment` mutation is constructed in
    `vignettes/point-in-time-inputs.md:321-343`, and its print starts at
    `:346`.
  - A long single cell keeps the middle clip (`:216-220`).
  - Continuation blocks repeat exact names.
  - The row-count line is present.
- **Empty.** Zero rows print the empty form and `names(x)`.
- **Offline.** Record, history and selection each print identically after
  close, after a file rename and after `saveRDS()` and `readRDS()`.
  - The opener is `ledgr_backtest_read_connection()`
    (`R/backtest-handle.R:186`). Under `testthat::with_mocked_bindings()` it
    is replaced by a stub that increments a counter and then raises a
    test-local condition of class `forbidden_read`. Each print leaves the
    counter at 0.
  - Forbidden-read control: under the same stub, `summary(bt)`, which
    opens through it (`R/backtest-results.R:993`), raises exactly
    `forbidden_read`, and the counter reads 1. A stub that is never reached
    therefore cannot pass the control.

**Planted faults** (each named input discriminates):
1. **Recognise the schema by set, not order.** The reordered-selection
   names-and-order assertion fails.
2. **Print only `target_after_risk`.** The 100/30 risk-capped values fail.
3. **Map codes through a label table, even with unknown passthrough.** The
   known-code assertions fail.
4. **Drop the run note.** The INCOMPLETE witness fails.
5. **Compact intraday times to minutes.** The `14:30:05` witness fails.
6. **Clip the header ID.** The joined-ID equality fails.
7. **Tally only the shown rows.** The after-row-eight outcome is missing.
8. **Lose row attribution under continuation.** The `Row <i>` reason
   check fails.
9. **Add a read to a print.** The mocked opener counts a call.

## WS135 · LDG-3466 · snapshot and pulse context

**The problem for the researcher.**
- The snapshot prints its date range as epoch seconds (`1514764800 to
  1666915200`) and clips the snapshot ID at 32 characters.
- The pulse print uses the internal `Daxis:` and `1 columns`.

**Scope.**
- **Snapshot** (`R/snapshot.R:261-311`).
  - Header `<snapshot_id> | Snapshot`, with the full ID wrapped intact.
    Today it is clipped at `:284`.
  - The date range from the typed metadata, under the shared time rule.
  - The bar and instrument counts, with separators.
  - The fact-family and quarantined counts, when present (`:279-282`).
  - The hash rule, with `verified in this process` or `not verified in this
    process`.
  - The database path, and the connection state: open, or closed and
    opening on demand.
  - Missing metadata prints `unknown`.
  - The existing `ledgr_snapshot_info()` call and its error fallback stay
    as they are (`:264-267`, `R/snapshots-info.R:57-84`), and no read is
    added.
- **Pulse context, high priority** (`R/pulse-snapshot.R:277-288`).
  - Header `Pulse | <instant> UTC`, to the second.
  - The universe, wrapped to the width.
  - An instrument count in place of `Daxis:`.
  - A feature count, singular or plural.
  - The state, none or declared.
  - Cash and equity as exact values with separators and no currency symbol.
  - The count of nonzero holdings.

**Witnesses.**
- Rework the spacing pin `tests/testthat/test-snapshot-point-in-time-facts.R:724`
  to the count. `test-snapshot-identity-and-verification.R:511` (not
  verified) is kept.
- Add snapshot cases.
  - Daily bars print ISO dates, and intraday bars with seconds print
    seconds. Neither prints epoch digits.
  - A 40-character snapshot ID prints intact.
  - The verified state is shown after a verified open.
  - The connection state reads open while the connection is held and
    closed after `ledgr_snapshot_close()`.
- Rework `tests/testthat/test-context-inspection.R:192`.
  - Build the pulse from an experiment with `ledgr_opening(1234567.5)` and
    a declared session close at `21:00:05`. Assert `1,234,567.5` and
    `21:00:05`.
  - There is no `Daxis`, and the instrument count equals the universe
    length.
  - One feature prints singular.

**Planted faults.**
- `cat()` of the raw `start_date` makes the epoch witness fail.
- Restoring the 32-character clip makes the ID witness fail.
- Truncating the cash value makes the `1,234,567.5` witness fail.

## WS136 · LDG-3467 · backtest overview

**The problem for the researcher.**
- `print(bt)` ignores the width. Its lines reach 105 to 149 characters, and
  the label column is 34 wide.
- `$10000.00` has no separator.
- The cash refusals sit between the metrics and the disclosures.

**Scope.** Rewrite the layout of `print.ledgr_backtest()`
(`R/backtest-results.R:651-722`). The validation scope and its release
(`:655-656`), the connection and cleanup (`:661-664`) and the same reads in
the same order (`:665-675`) are preserved.

The layout, from the top:
1. **Assumption warning.** It comes first when it applies, with its text
   and every declaring argument verbatim.
2. **Long run ID.** A run ID that does not fit beside the status takes its
   own wrapped line or block first.
3. **Status line.** The complete status line follows:
   `<run_id> | <status> <period> UTC`, or the status and period alone after
   an ID block.
   - The status comes from `ledgr_backtest_status_label()`, so the stop
     reason appears once, there, and the unavailable-evidence wording is
     kept.
   - The period is the equity headline's own bounds, never a completion
     window. It keeps `no valued pulse` (`:749-759`).
   - The header is composed by a small internal helper from values already
     read, so its period source can be tested directly.
4. **Completion route.** For any status other than `DONE`, the line
   immediately after the status line names
   `summary(bt, what = "completion")`.
5. **Cash count.** The count follows, once, including zero and unavailable.
6. **Economics group.** Opening cash, final equity, total return, max
   drawdown and closed trades.
   - The `(achieved prefix)` labels under Cut 64's metric basis are kept.
   - The label `Closed Trades` keeps its wording
     (`#contract-persistence-run-discovery`, `contracts.md:2358-2360`).
7. **First refusal.** For a positive count only, the executable
   `ledgr_run_explain()` call and the diagnostics route.
8. **Disclosures, in contracted order.**
   - `Economic events: <STATE>` and `Price basis:`, with their labels
     unchanged.
   - The valuation headline, with STOPPED keeping its stop pulse and
     holdings.
   - `Point in time:`. Its wrapping is decision D1.
   - `History policy:`, only where it applies today.
9. **Then:**
   - the execution clock;
   - the compact sizing lines, with their wording unchanged;
   - `Strategy schedule:` and `Decision pulses: <n>; scheduled skips: <n>`
     exactly, and omitted for unscheduled runs;
   - the metric calendar;
   - the route to `summary(bt)`.

Shared helpers and help:
- **Cash helpers.** `ledgr_cash_refusal_line()` and
  `ledgr_cash_refusal_hint()` (`R/availability-results.R:220-243`) take the
  count-first form that all three run prints use. The hint stays executable
  across line breaks.
- **Help.** `@details` (`R/backtest-results.R:617-629`) is updated.

**Routed out, not fixed here.** The overview's economic-event headline
prints neither corporate-action refusal count
(`R/backtest-results.R:704-717`, `R/corporate-action-results.R:599-607`).
The full summary prints both (`R/corporate-action-results.R:651-675`). The
contract requires both in `print()` and `summary()`
(`contracts.md:3953-3959`). This discrepancy predates Cut 72 and goes to
the maintainer for disposition. Cut 72 does not widen its styling ticket to
cover it.

**Witnesses.** The first-screen case
`tests/testthat/test-completion-and-valuation-disclosure.R:176-267` is
reworked semantically. Each item below names a discriminating input.
- **Status and route.**
  - `DONE` prints its status on the status line.
  - INCOMPLETE prints its stop reason once.
  - The completion route is the line immediately after the complete status
    line, and it evaluates to the completion value.
  - A 64-character run ID prints first, in its own block. The status line
    still follows directly, and the route follows that.
- **Period source: requested window.** This reuses the existing
  first-pulse fixture, `no-valued-pulse`
  (`tests/testthat/test-persistence-completion-evidence.R:197-213`). The
  run has empty equity and a missing achieved end, while its requested
  window is known; finalisation requires exactly this
  (`R/run-finalize.R:59-77, 106-123`).
  - The witness first asserts that equity is empty and the requested
    window is present.
  - It then asserts that the header reads `no valued pulse` and contains
    neither requested endpoint.
- **Period source: achieved window.** Finalisation makes the equity bounds
  equal the achieved prefix on every real run, so no run fixture can tell
  the two apart. The header is therefore composed by an internal helper
  from values already read: the headline bounds and the completion value.
  - The witness calls that helper directly (`tests/README.md` permits
    calling internal producers), with headline bounds deliberately
    different from the completion value's achieved and requested bounds.
  - It asserts that the header prints the headline bounds only.
- **Intraday.** The intraday case at
  `test-result-reads-and-explanations.R:251-266` keeps its seconds check.
- **Cash and routes, in all three prints.** This reworks `:337-356` of the
  same file.
  - The count appears once.
  - For a positive count, the complete emitted call, which may span lines,
    is joined, parsed and evaluated. The result is compared with the first
    refusal selected independently from `ledgr_results(bt, "diagnostics")`.
  - The instrument ID contains a space and a quote.
  - The diagnostics route is present.
  - Zero and unavailable counts print no route.
- **Disclosures.**
  - The contracted lines appear once and in order.
  - The STOPPED headline keeps `2020-01-03T16:00:00Z (AAA)` on the joined
    entry.
  - The schedule lines are exact for a scheduled run and absent otherwise.
  - The history policy shows only on declared-session runs.
- **Warnings.**
  - One warning appears before any metric when both assumption kinds apply
    (the frozen-and-assumed-terminal fixture at `:237-258`), naming every
    declaring argument.
  - No warning appears on a clean run.
- **Width.** No line exceeds 48, 80 or 120 columns, except:
  - an indivisible call argument;
  - the exact schedule lines;
  - the verbatim warning details;
  - under D1(b), the `Point in time:` line.

**Planted faults.**
- Move the route below the status line: the adjacency witness fails, for
  the long-ID case too.
- Print the count twice: the once-witness fails.
- Wrap inside the quoted ID: the parse-and-compare witness fails.
- Put sizing before `Economic events:`: the order witness fails.
- Take the period from the requested window: the `no-valued-pulse` witness
  fails.
- Take the period from the achieved window: the seam witness, with
  deliberately different bounds, fails.
- Print the route for a zero count: the zero witness fails.

## WS136 · LDG-3468 · summary opening and focused completion

**The problem for the researcher.**
- The summary opening and the overview have different shapes.
- The focused completion read prints its requested and achieved windows as
  unaligned ISO strings.

**Scope.**
- **Summary opening** (`ledgr_summary_lead_lines()` and the lead block,
  `R/backtest-results.R:1078-1135`). The contract is unchanged:
  - at most eight nonblank lines of at most 80 characters;
  - each item once;
  - the warning line before the return;
  - the first-refusal call and every declaring argument after the lead and
    before the metric sections.
- **Opening layout.** The opening is aligned with the overview.
  - **Status line:** `<run_id> | <status>`. When this line would pass 80
    characters, only the ID is shortened, never the status or stop reason.
    The full ID is then restored after the lead, as today.
  - **Then:** the window line (achieved against requested, under the shared
    time rule), the assumption line, the return with its basis, the
    withheld metrics in Cut 64's form, the cash count, and the
    `Economic events:` line.
  - **Other long lead lines** keep the contracted shortening: "a lead line
    that would pass 80 characters is shortened; its detail stays in its
    section" (`contracts.md:3755-3756`).
    - The window line falls back to its compact form, `requested window
      differs` (`R/backtest-results.R:1063-1066`). This happens, for
      example, for an empty or partial achieved prefix with intraday
      requested endpoints to the second.
    - The withheld line drops its reason, which the metric sections state
      (`:1088-1092`).
    - Full detail stays in the Completion Evidence and metric sections.
  - The sections below the opening are unchanged.
- **Focused completion** (`print.ledgr_run_completion()`,
  `R/availability-results.R:249-272`). It gets its own layout, as a new
  renderer.
  - **Header:** the status, and complete, incomplete or unavailable
    performance, then the cash count.
  - **Windows:** an aligned From/Through table for the requested and
    achieved windows, each endpoint from its own field.
  - **Last instants:** last fully valued and last executed on separate
    lines.
  - **Evidence:** the stop reason, affected IDs, affected exposure and
    exposure basis, keeping the focused print's exposure fields.
  - **Unknown values:** they print `unknown`, distinct from zero.
  - **Routes:** the first-refusal call and the diagnostics route, for a
    positive count only.
- **`ledgr_print_completion_info()`** (`:281-324`) has three callers:
  - the focused print, which moves to the new renderer;
  - the summary's Completion Evidence section
    (`R/backtest-results.R:1207-1208`), which calls it with the stop reason
    suppressed because the status line already shows it;
  - the run-info print (`R/run-store.R:1051-1054`), whose obligation
    (`contracts.md:2354-2356`) is to show status and completion evidence
    before identity fields.

  The run-info output is preserved unchanged. Whether the summary section
  may change is decision D2.

**Witnesses.**
- **Lead.** The `lead_of()` helper
  (`test-completion-and-valuation-disclosure.R:190-200`) is reworked to the
  contract's terms: line count, width, no blank line, each item once, and
  the hint and details after the lead.
  - A 64-character ID shortens only the ID. Status and stop reason stay
    whole on the line, and the full ID follows the lead.
  - Long window line: an intraday stopped run whose achieved window
    differs from its requested window at both ends, and whose window line
    would pass 80 characters. The lead shows `requested window differs`
    within 80 characters, and the Completion Evidence section holds both
    windows in full.
  - Long withheld line: a withheld line forced past 80 characters keeps the
    metric names in the lead, and the metric sections keep the reason.
- **Unavailable evidence.** The case at `:269-295` keeps its semantics,
  with the new wording.
- **Offline reprint.** The case at `test-result-reads-and-explanations.R:564-578`
  is unchanged. It is extended with the mocked read-connection opener and
  its `summary(bt)` control, for the summary and focused completion values.
- **Focused completion.**
  - A held-only stopped run, which never fills, has a known last fully
    valued instant and a last executed instant that is `unknown`.
  - Each requested and achieved endpoint is checked against its own field.
    The requested end differs from the achieved end.
  - With unavailable evidence, performance prints `unavailable`, never
    `incomplete`.
  - Zero refusals are distinct from unavailable refusals.
- **Run info.** The output is byte-identical before and after the cut on a
  stopped run: the summary section under D2(b), and the run-info print
  always.

**Planted faults.**
- Insert a blank line or the hint into the lead: `lead_of()` fails.
- Clip the combined line rather than the ID: the long-ID lead witness
  fails.
- Clip the long window line instead of falling back: the long-window
  witness fails, because the line loses its `UTC` end or the requested
  window disappears from the section.
- Print last valued in place of last executed: the held-only stopped
  witness fails.
- Swap the requested and achieved end: the per-field endpoint check fails.
- Map NA performance to `incomplete`: the unavailable witness fails.

## Verification and release boundary

- **Contracts.** Narrow amendments only.
  - One sentence for the explanation print in
    `#contract-result-read-surfaces`: the four forms, exact values, offline.
  - Under D1(a), one sentence in `#contract-availability-disclosure`, scoped
    to the overview's single `Point in time:` entry.
  - The summary lead rule is unchanged.
- **NEWS.** Three lines.
- **Identity.** No change to snapshot, run configuration, store format,
  values, classes or columns.
- **Release impact.** The printed text of six print methods, covering the
  eight approved surfaces.
  - The methods are `print.ledgr_run_explanation`, `print.ledgr_snapshot`,
    `print.ledgr_pulse_context`, `print.ledgr_backtest`,
    `print.ledgr_backtest_summary` and `print.ledgr_run_completion`.
  - The surfaces are the single decision, decision histories, explicit
    selections (with empty results), the backtest overview, the snapshot,
    the pulse context, the full summary opening and the focused completion
    summary.
  - The help prose of two pages also changes (`ledgr_run_explain`,
    `print.ledgr_backtest`).
- **Close review.** One independent Type 1 close per workstream.
  - WS135's technical review is accepted before WS136 relies on its helpers.
  - Both formal closes follow the one integrated qualification, and both
    are accepted before freeze.
- **Evidence.**
  - Installed red and green on the witnesses and planted faults.
  - Topic files with debug on while editing.
  - Once in the final round: the full debug suite, `tools/debug-comparison.R`,
    and build and check, because the man pages change.
  - The replay and read-boundary reruns under item 6.
- **Escalation.** A design concern returns NEEDS_TYPE_2.
- **Revalidation.**
  - Repeat WS135's explanation read and print evidence after Cut 64, which
    includes WS132's R-view check.
  - Reconcile and revalidate WS136 on Cut 65's retained tree, and after the
    Cut 70 hunks if those land later.

## Sequencing

| Step | Depends on | Files | Machine |
| --- | --- | --- | --- |
| WS135 LDG-3465, LDG-3466 | registration | `R/availability-results.R:748-752, 917-1034`; `R/display-text.R` (append); `R/snapshot.R:261-311`; `R/pulse-snapshot.R:277-288`; 3–4 test files; 1 man page | light |
| WS135 technical review (its own review point) | WS135 | none | none |
| Cut 64 integrates (M1 WS126, WS132) | as planned | `R/backtest-results.R`; WS132's R-view check in `R/availability-results.R` read path and its result-read tests | M1, WS3/WS9 |
| WS136 LDG-3467, LDG-3468 (its own review point) | integrated Cut 64 semantics; accepted WS135 helpers | `R/backtest-results.R:612-722, 1043-1135`; `R/availability-results.R:220-272` (new focused renderer); 3–4 test files; 1 man page; `dev/audit/cut58/ws119/gallery_replay.R` (dated edit) | light; in parallel with Cut 65 |
| Reconcile on Cut 65's retained tree | Cut 65 | `R/backtest-results.R` hunks | light |
| Cut 72 integrated qualification | WS136; both workstreams ready | none | one slot, shared with the integrated candidate's checks only if both are ready together |
| WS12 single re-render, README, WS13 | freeze | renders and README only | WS12 |

**Hunk-level neighbours, coordinated through the lead.**
- **WS132 (Cut 64):** the R-view check at the explanation read
  (`R/availability-results.R:758`) and the result-read and explanation
  witnesses in `test-result-reads-and-explanations.R`.
- **Cut 69 and Cut 70:** the read path at `R/availability-results.R:758-915`.
- **Cut 70:** the statements of `R/backtest-results.R`, and snapshot
  connection handling. The snapshot print only reads the connection state.
- **Cut 65:** the readers of `R/backtest-results.R`.

No overlap is known with Cut 63 (`R/sweep-review.R`), Cuts 66–68 or Cut 71.
The planned mechanical lint cut recounts after Cut 72.

## The eight checkpoint items

### 1. Allocation and grouping

One cut with two workstreams, not three. This fits the shared-claim rule
(`inst/design/rfc_cycle.md:284-295`) and the ticket convention.
- **Context joins WS135 as LDG-3466.** It is a small, local edit on the
  same new helpers, with the same readiness. A third workstream would add a
  separate close for little.
- **WS135 runs before Cut 64.** Its prints read no metric. The run note
  shows saved completion fields and does not derive them. The one shared
  file is coordinated with WS132's reader and test hunks, and the evidence
  is repeated after the transition.
- **WS136 waits for Cut 64.** Cut 64 changes the withheld metrics, the
  return basis and the incomplete-performance rule that the summary lead
  and the prefix labels show, and it edits `R/backtest-results.R`.

### 2. Smallest footprint

All figures are estimates, refreshed after round 1. Net production lines
come first, gross lines touched in brackets.

| Item | Disposition | Files | Net (gross) |
| --- | --- | --- | --- |
| Record, history, selection, empty, with continuation (LDG-3465) | fixed | `R/availability-results.R` | +60 to +100 (180–220) |
| Shared display helpers | fixed | `R/display-text.R` | +35 to +50 (35–50) |
| Snapshot (LDG-3466) | fixed | `R/snapshot.R` | +5 to +15 (40–55) |
| Backtest overview: long ID, callable hints, no-valued-pulse (LDG-3467) | fixed | `R/backtest-results.R`, `R/availability-results.R` (cash helpers) | +50 to +100 (100–150) |
| D1(a) `Point in time:` continuation | fixed if chosen | `R/backtest-results.R`, plus one sentence in `#contract-availability-disclosure` (`contracts.md:1642-1645`); joined-entry test updates at `test-plan-and-result-disclosure.R:64, 77, 93-94, 97` and `test-standard-metrics.R:100-104` if the calendar entry wraps | +5 to +10 |
| Pulse context (LDG-3466) | high | `R/pulse-snapshot.R` | +3 to +8 (12–20) |
| Summary opening, ID-only clipping (LDG-3468) | high | `R/backtest-results.R` | +10 to +25 (30–50) |
| Focused completion renderer (LDG-3468) | high | `R/availability-results.R` | +30 to +50 (35–55) |
| D2(a) summary evidence block reformatted | high if chosen | the summary caller at `R/backtest-results.R:1207-1208`; a section-only variant of the focused renderer in `R/availability-results.R`, without its cash routes or exposure lines | +10 to +20 |
| Valuation opening | conditional; excluded (item 8) | `R/valuation-summary.R` | +15 to +30, plus contract |

- **Fixed:** about 150 to 275 net lines in 4 files.
- **High:** about 45 to 90 more.
- **Gross, production only:** about 430 to 650 lines touched (the
  bracketed figures plus the D1 and D2 rows). It excludes the test,
  replay-harness, help and NEWS estimates below.
- **Tests:** about 300 to 450 lines of rework and witnesses, in about 7
  files.
- **Replay harness:** `gallery_replay.R`, about 40 to 80 lines (item 6).
- **Help:** two man pages regenerated (`ledgr_run_explain.Rd`,
  `print.ledgr_backtest.Rd`), plus three NEWS lines. NAMESPACE is
  unchanged.

### 3. Methods, contracts and tests

**Methods.**
- `print.ledgr_run_explanation`: `R/availability-results.R:929-1034`, with
  the schema at `:919` and `@return` at `:748-752`.
- `print.ledgr_snapshot`: `R/snapshot.R:261`.
- `print.ledgr_pulse_context`: `R/pulse-snapshot.R:277`.
- `print.ledgr_backtest`: `R/backtest-results.R:651`, with the validation
  scope at `:655-656` and the reads at `:661-675`.
- `print.ledgr_backtest_summary`: `R/backtest-results.R:1112`, with the
  lead at `:1078` and the completion section at `:1207-1208`.
- `print.ledgr_run_completion`: `R/availability-results.R:249`.
  - `ledgr_print_completion_info` is at `:281`, and its third caller is
    `print.ledgr_run_info` at `R/run-store.R:1051-1054`.
  - The cash helpers are at `:220-243`.
- Unchanged:
  - `ledgr_print_valuation_summary` (`R/valuation-summary.R:382`);
  - `ledgr_print_sizing_summary` (`R/sizing-evidence.R:225`);
  - `ledgr_print_corporate_action_headline` (`R/corporate-action-results.R:599`);
  - the sweep, review and walk-forward prints;
  - the run-info print.

**Contracts** (`inst/design/contracts.md`).
- **`#contract-result-read-surfaces`.**
  - The explanation prints offline, with direct field access and
    explain-time `no_action` (3830-3849).
  - The summary lead and the `print(bt)` status, route, order and stop
    reason (3750-3768).
- **`#contract-persistence-run-discovery`.** Achieved-prefix metrics,
  `Closed Trades` and the run-info completion obligation (2345-2360).
- **`#contract-result-completion-and-valuation`.** The cash count is
  disclosed once, with the executable hint (3871-3876). Timestamp display is
  print-only (3897-3899).
- **`#contract-result-corporate-actions`.**
  - The `Economic events:` labels (3926-3930).
  - Both refusal counts in `print()` and `summary()` (3953-3959), routed
    out above.
  - One valuation headline, with STOPPED keeping its pulse and holdings, and
    one warning before any metric (3980-3997).
- **`#contract-availability-disclosure`.** The exact schedule lines and the
  unscheduled omission, one `Point in time:` line, the horizon wording and
  `History policy:` (1608-1659).
- **`#contract-availability-units-and-universe`.** The price basis is
  labelled declared or assumed (1569-1573).
- **The inspection synthesis §3.2 (98-106).** It binds qualifiers as
  returned fields and the refusal hint. The record's run note is a display
  choice consistent with it, not mandated by it.

**Tests that pin exact text or layout** (reworked under `tests/README.md`,
"Text pins only where a contract requires them"):

| File | Lines | What it pins | Disposition |
| --- | --- | --- | --- |
| `test-result-reads-and-explanations.R` | 184, 186, 187, 189, 193, 197, 211, 214, 226-227 | explanation header, labels, footer, narrow drop | rework |
| `test-result-reads-and-explanations.R` | 775-777 | offline line bound and header word | keep the bound, rework the header |
| `test-result-reads-and-explanations.R` | 216-220 | middle clip of an overlong selection cell | keep |
| `test-result-reads-and-explanations.R` | 263-265 | `Period:`, `Closed Trades:` labels | rework |
| `test-completion-and-valuation-disclosure.R` | 193-205 | lead title, `Status:`, `Window:` lines | rework |
| `test-completion-and-valuation-disclosure.R` | 206-209 | `Total Return:`, withheld and cash wording in the lead | rework |
| `test-completion-and-valuation-disclosure.R` | 211 | hint line position and prefix | rework |
| `test-completion-and-valuation-disclosure.R` | 215-220, 230-234 | presence and count of contracted lines, including the stop pulse and holdings | rework the wording; keep the counts and `2020-01-03T16:00:00Z (AAA)` on joined entries |
| `test-completion-and-valuation-disclosure.R` | 222-229 | the old status and route layout | rework |
| `test-completion-and-valuation-disclosure.R` | 248-254 | run ID line, warning, details position | rework |
| `test-completion-and-valuation-disclosure.R` | 263-266 | `Status:` label, absence of the old route label, line-anchored order | rework |
| `test-completion-and-valuation-disclosure.R` | 288-292 | `Status:` label and the unavailable cash wording | rework |
| `test-completion-and-valuation-disclosure.R` | 337-356 | `diagnostics` on the count line; one-physical-line call parse | rework (multiline call, separate route) |
| `test-plan-and-result-disclosure.R` | 93-94, 97 | two different whole `Point in time:` entries (fixed, membership) | keep under D1(b); join each entry under D1(a) |
| `test-plan-and-result-disclosure.R` | 64, 77 | contiguous horizon phrases: `... 5 sessions (default)` and `... 2 sessions (declared)` | keep under D1(b); join under D1(a) |
| `test-standard-metrics.R` | 100-104 | `Metric Calendar:` marker and the explicit or default check | rework the label; keep the check on the joined entry if it wraps |
| `test-snapshot-point-in-time-facts.R` | 724 | `Quarantined:  2` spacing | rework |
| `test-context-inspection.R` | 192 | `Pulse Snapshot` | rework |

**Unchanged content tests.**
- `test-completion-and-valuation-disclosure.R:98-102, 255-258`;
- `test-corporate-actions-and-valuation.R:89-93, 123, 136-137, 167-170, 186-188`;
- `test-strategy-outputs.R:194-199`;
- `test-plan-and-result-disclosure.R:63, 65-67, 142-145` (exact schedule
  lines kept);
- `test-persistence-run-discovery.R:208-213`;
- `test-snapshot-off-session-bars.R:61, 80`;
- `test-snapshot-identity-and-verification.R:511`;
- `test-units-price-basis-and-universe.R:54`;
- `test-result-reads-and-explanations.R:124-131` (stored state unchanged
  across prints) and `:564-578`.

### 4. Guarantees that constrain layout

| Guarantee | Resolution |
| --- | --- |
| The completion route immediately after the complete status line for non-`DONE` runs; the stop reason once, in that line | Kept. Warning first, then any long-ID block, then the status line, then the route. The prototype put the route at the end of a block; it moves back |
| Executable first-refusal call and diagnostics route for positive counts, in all three run prints; the count once, including zero and unavailable | Kept. Calls wrap only between arguments. No route for zero or unavailable |
| Warning placement: one assumption warning before any metric; a one-line lead entry; every declaring argument after the lead | Kept verbatim. The prototype's added advice is dropped |
| Selected-column behaviour | Exact names and order in every continuation block, every column, and the row count. Middle clipping only for an overlong cell. Relabelling removed, as directed |
| Disclosure order: economic events, valuation and point in time before sizing, schedule and calendar; exact schedule lines and the unscheduled omission; history policy where applicable | Kept. Contracted labels keep their words, including the colon in `Economic events:` |
| Full-schema recognition | Unchanged (`identical()` on names in order) |
| Offline printing of saved objects; no live handle | Explanation, summary and completion values read nothing, shown by the mocked-opener witnesses and their control |
| Summary lead: eight nonblank lines of at most 80 characters; long lines shortened with detail kept in their sections | Kept. On the status line only the ID shortens, and the full ID follows the lead. The window and withheld lines keep their contracted compact fallbacks. The prototype's blank line and in-opening hint move after the lead |
| Conversion route | Removed from single records, with discovery moved to help (LDG-3465) and the first-use article (WS12), as WS12's accepted gallery supports. Kept once on histories and truncated selections, and as `names(x)` on empty values |
| 20-line first screen (`dev/audit/cut58/ws119/gallery_replay.R:95-112, 161-184`) | The rule is kept for every existing case, through role-aware expectations (item 6) |

<a id="d1"></a>**D1, for the maintainer: the overview's `Point in time:`
entry.** The contract says `print()` shows "one `Point in time:` line"
(`contracts.md:1642-1645`). Today that line runs past 100 characters on
declared-session runs. It is the only overview disclosure whose physical
form is contracted that the layout would wrap.
- **Option a (recommended).** Treat it as one labelled entry with indented
  continuation, in the overview only. Cost: about 5 to 10 lines and one
  contract sentence.
  - **The contract sentence**, in `#contract-availability-disclosure`
    (`contracts.md:1642-1645`), would change only the overview wording:
    "`print()` of a result shows one `Point in time:` entry, which may
    continue on indented lines at the console width, and `summary()` lists
    the same fields with the valuation evidence." The following sentence
    stays unchanged: a run whose applied facts are all evidenced shows no
    assumption label.
  - **Joined-entry checks** replace the physical-line matches:
    - `test-plan-and-result-disclosure.R:64` (the default-horizon phrase);
    - `:77` (the declared-horizon phrase
      `valuation stale-mark horizon 2 sessions (declared)`);
    - `:93-94` and `:97` (the fixed-basket and membership entries);
    - `test-standard-metrics.R:100-104`, which checks the default or
      explicit calendar marker on the joined entry if the calendar line
      wraps.
- **Option b.** The `Point in time:` line stays one physical line and keeps
  its tests. It may exceed narrow widths.
- **Under either option:**
  - These overview entries wrap with a hanging indent and the label at the
    start, as an ordinary layout edit: the valuation headline,
    `History policy:`, `Economic events:`, `Price basis:`, the
    first-refusal call (between arguments), the composed header and the
    economics lines.
  - These fixed disclosures stay as they are and may exceed narrow widths:
    the exact `Strategy schedule:` and `Decision pulses:` lines, and the
    assumption warning details, which stay verbatim.
  - The summary lead is untouched by D1.

<a id="d2"></a>**D2, for the maintainer: may the summary's Completion
Evidence section change?** The accepted gallery keeps the summary sections
verbatim below the opening (`1f54caea:dev/audit/ws12/presentation/gallery.md:453`).
Changing an accepted verbatim section needs the maintainer.
- **Option b (recommended).** The section stays verbatim on the existing
  `ledgr_print_completion_info()`. Only the focused read gets the new
  layout. This fits the gallery.
  - The summary and run-info prints keep sharing the helper. Each calls it
    with different arguments: the summary suppresses the stop reason and
    the trailing blank (`R/backtest-results.R:1207-1208`); run info uses the
    defaults (`R/run-store.R:1051-1054`).
  - Sharing supports this option but does not require it.
- **Option a,** with explicit approval. Only the existing summary evidence
  block is reformatted, at its caller (`R/backtest-results.R:1207-1208`),
  into the aligned window table. The approval must cover all of these
  conditions:
  - It keeps its availability guard: no block when completion evidence is
    unavailable (`:1207`, `R/availability-results.R:282`).
  - It keeps the suppressed stop reason, because the summary states it once
    in the status line (`contracts.md:3750-3768`).
  - The focused renderer's cash count and routes stay out of the block,
    since the summary discloses the count once, in its lead
    (`contracts.md:3871-3876`). So do its exposure lines
    (`R/availability-results.R:259-270`).
  - The run-info print stays on the existing helper, unchanged
    (`contracts.md:2354-2356`).

Ordinary resolutions, not for decision:
- Each print keeps its own period source.
- `Held` becomes `position`.
- Schema recognition is exact.
- Continuation replaces hiding columns.

### 5. Ownership and sequencing against M1 and WS12

- **M1 and Cut 64.**
  - Cut 63 has no known overlap.
  - Cut 64 goes first for every run surface. WS136 starts from its
    integrated semantics.
  - WS132 inside Cut 64 adds an R-view check at the explanation read in
    `R/availability-results.R` and extends the result-read and explanation
    witnesses (`437a6030:dev/audit/ws3_ws9/cut64_ws132.md`, "Verified" item
    3 and "Witnesses"). WS135 coordinates those reader and test hunks
    through the lead and repeats its explanation read and print evidence
    after the transition.
  - Cut 65 is a known overlap with WS136 in `R/backtest-results.R`
    (`dev/audit/m1/remaining-proposals.md`, Cut 65). WS136 reconciles and
    revalidates on Cut 65's retained tree.
  - Cuts 69 and 70 are hunk-level neighbours (sequencing table).
  - Cut 72 touches no store, format or metric code.
- **WS12.**
  - WS12 owns the accepted examples, the article inventory, the
    installed-output verification, the first-use teaching of the discovery
    route, the final renders, the README and the homepage.
  - Cut 72 renders nothing and edits no vignette, README or site file.
  - Estimated output inventory: about 34 committed blocks in 16 rendered
    articles. That covers the `print(bt)` and summary blocks from the
    feasibility list and the seven explanation selections
    (`experiment-store.md:625`, `missing-data-and-sessions.md:454, 571, 615,
    642`, `point-in-time-inputs.md:346`, `survivorship-bias.md:1205`). It
    also covers the README print at `README.md:137-157` and its prose. WS12
    confirms the inventory at its re-render.
  - All of these ride WS12's single production re-render on the frozen
    product. There is no interim render and no duplicate site build.
- **WS3/WS9.** See item 7.

### 6. Verification, reused and incremental

Most checks are cheap and run with each ticket. The heavy ones run once.

| Concern | Evidence |
| --- | --- |
| 48, 80, 120 columns | Topic witnesses at all three widths, with the stated exceptions. The [feasibility probe](presentation_feasibility/probe.R) is rerun on the candidate (60, 80, 120) as the after capture against its committed `out/` |
| Interactive, batch, redirected | All output is ASCII through `cat()` with no `interactive()` branch. WS12's `capture.R` runs on the candidate in interactive Rterm and `Rscript`, and once with output redirected to a file, including after close. The probe's `ansi.csv` shows no escape codes |
| Quarto and pkgdown | WS12's pre-close scratch renders (`render.R`) on the candidate, with the editorial substitution disabled, so the rendered blocks are the candidate's own S3 output. The same renders let the close review check the draft first-use article's discovery route (LDG-3465). Build and check renders the vignettes into the tarball. No site build. The frozen-product re-render stays the single production render |
| Long identifiers; intraday seconds; fractional and large quantities | LDG-3465 to LDG-3467 witnesses, with discriminating inputs |
| Unknown or missing evidence; multiple reasons | LDG-3465 exact-code and value-edit witnesses; LDG-3468 unavailable performance |
| Empty and mixed-instrument histories; explicit and reordered selections | LDG-3465 witnesses |
| Values, classes and economics unchanged | Every witness asserts an identical value, the class and an invisible return; `:124-131` asserts stored state. The full debug suite and the debug comparison run once |
| Identities, persistence and refusals | No code on those paths. The existing refusal tests (for example `test-result-reads-and-explanations.R:748-749`) run in the suite |
| Warnings | One warning with both assumption kinds, none on a clean run (LDG-3467) |
| Read boundary | `dev/audit/cut58/ws119/read_boundary.R`, unchanged, including its planted-read controls (`:367-433`). Builds are compared on the same post-Cut-64 base: the integration tip just before Cut 72, against that tip with Cut 72. The candidate-against-base gates must pass, and the controls must be caught. A gate tied to Cut 58's base is recorded as not applicable, not edited |
| Offline; no live handle | Mocked-opener witnesses with their `summary(bt)` control; rename and `readRDS()` witnesses; the read-boundary offline reprint gate |
| Changed displays and the 20-line gate | `gallery_replay.R`, made role-aware with a dated edit (below). Every changed display is dispositioned against LDG-3465 to LDG-3468 in Cut 72's evidence |

**The replay edit** (`dev/audit/cut58/ws119/gallery_replay.R:63-192`).
- **Rule.** The 20-line rule applies at 80 columns to every existing case,
  base and candidate, as the gate does today (`:161-192`, `:426-459`).
- **Base expectations stay as they are today** (`:83-112`):
  - **Explanation:** the base prints a header with the decision count and
    puts the outcome in a table row (`R/availability-results.R:929-947,
    1014-1022`). The base expectation stays "count in the header, outcome
    in a row".
  - **Overview:** the base prints `Status:` and, for a complete run, a
    return with no explicit basis (`Total Return:`). It writes
    `Total Return (achieved prefix):` only under a prefix-only run
    (`R/backtest-results.R:676-702`). The base expectation keeps exactly
    that.
- **Candidate expectations,** each bound to its rendered entry, never
  searched as a bare string:
  - **Overview and summary:** the new header line holds the run, status and
    stop. Under a prefix-only run, the return and its applicable basis share
    one entry.
  - **Complete single record:** the instrument and the exact outcome on
    line 1.
  - **History:** the full count in the header, and the exact outcomes in
    the tally or rows.
- **Run-warning expectations,** both roles, are derived from recorded facts
  read through public calls, never from the print code:
  - the cash refusal count from the diagnostics, as today;
  - the assumption warning when the recorded valuation shows frozen
    instrument-sessions, or the recorded terminal outcomes include an
    assumed outcome.
- **Negative check.** The existing check for valuation warnings that should
  not appear is kept unchanged.
- **Red demonstrations,** recorded on scratch copies of candidate captures:
  - one with a required item delayed past line 20;
  - one with the right value in the wrong entry, such as a return under the
    status label.
  - Both must FAIL.
- **Owners.** An owner map names Cut 72's tickets for this run. Cut 58's
  committed outputs stay historical.

There is no new golden-output, snapshot-test or rendering infrastructure.
`compare_installs.R` is not reused, because its intended-difference block
is specific to Cut 58.

### 7. The release critical path

The figures here are estimates.
- **WS135** can overlap the correctness work (A, B) and M1. It sits off the
  path, apart from the WS132 coordination and the repeat after Cut 64.
- **WS136** starts after Cut 64 and can overlap Cut 65.
- **Machine cost.** Zero extra slots holds only if both workstreams are
  ready for the combined integrated check, which the queue runs before the
  release measurements (`coordination.md`, Machine queue items 5–6).
  Otherwise:
  - WS136 lagging Cut 65 adds about half a day to a day before the
    candidate.
  - Landing after the definitive sittings needs its own qualification
    (about 3 to 5 hours of machine time, for qualification alone), plus
    queue delay and any reruns that the affected-cell review requires,
    before freeze.
- **Affected-cell review.** Do this on the actual Cut 72 diff against the
  WS3/WS9 matrix (`dev/audit/ws3_ws9/measurement_matrix.md` §4.6 and §5).
  It includes R1, the summary and focused reads, wherever a cell renders a
  changed print, and any print-based or file-based invalidation that the
  matrix tracks. Land before the definitive sittings where possible.
- **Fallback.** Deferring WS136 and shipping WS135 alone needs an explicit
  maintainer reallocation. It leaves the existing Cut 64 campaign gate in
  place.

### 8. Conditional items recommended for exclusion

- **The valuation opening.** It adds little information at a shared layout
  cost.
  - The focused method has a local entry (`R/valuation-summary.R:372-419`),
    so a local shim is possible.
  - Its detail is shared with the full summary (`R/backtest-results.R:1198-1199`).
  - Its opening already gives the contracted state and stop evidence
    (`contracts.md:3980-3989`).
- **Out of scope by decision:**
  - a `summary(bt, what = "actions")` print method;
  - the sizing section and its `NA` grouping;
  - the sweep, review, walk-forward and target prints.

  A residual follows: the new prints still point to the actions read,
  which prints a raw list (feasibility §2). It is left for a later decision,
  as is the overview's missing refusal counts (routed under LDG-3467).
- **Prototype extras:**
  - the outcome and reason glossary;
  - the frozen-run advice line;
  - the intent note, feature identity and membership in the record (all
    reachable through `tibble::as_tibble(x)`).
- **Wider harmonisation:**
  - number formats between the sweep and `print(bt)`;
  - banners shared with the sweep and walk-forward prints;
  - thousands separators in the summary sections;
  - honouring `options(ledgr.print_ts_utc)` in these prints, which keeps
    today's behaviour.

## Round 1 dispositions

| Finding | Disposition | Where |
| --- | --- | --- |
| F1 discovery routes and owners | Applied | LDG-3465 "Discovery", selection row count, item 4; "Carried forward unchanged" in the rules |
| F2 run lead and disclosures | Applied. The corporate-action refusal-count discrepancy is routed to the maintainer, not fixed | LDG-3467 scope ordering, long-ID block, `no valued pulse`, "Routed out"; LDG-3468 ID-only clipping; item 4 |
| F3 D1, D2, third caller | Applied. D1 is narrowed to the overview's `Point in time:` entry, with wrapping and fixed lines listed. D2 is reframed; the recommendation moves to option b because run info keeps the existing helper either way. The run-info caller is preserved | Item 4 D1, D2; LDG-3468 callers; item 3 methods |
| F4 discriminating inputs | Applied | Witnesses and planted faults of all four tickets |
| F5 replay and rendered proof | Applied | Item 6 replay edit, read-boundary row, Quarto row, interactive row; rules (ASCII, lossless) |
| F6 locators and test ledger | Applied | Rules (conditional minute form), LDG-3467 scope (`:655-656`), item 3 contracts and test tables, LDG-3465 `moment` citation, item 4 replay lines |
| F7 overlap wording, WS132, review points | Applied | Shape; item 1; item 5; sequencing; verification "Close review" and "Revalidation" |
| F8 estimates, valuation | Applied. Valuation stays excluded; the help-page count is corrected to two | Item 2; item 8; verification "Release impact" |
| F9 critical path | Applied | Item 7 |

Nothing was declined.

## Round 2 dispositions

Each new citation was checked at `a4813f38`, or at the named commit for
WS12's gallery.

| Finding | Disposition | Where |
| --- | --- | --- |
| F1 draft article route before close | Applied. The close review checks the draft route in WS12's pre-close scratch render; the single production re-render is kept | LDG-3465 "Discovery"; item 6 Quarto row |
| F2 lead fallbacks | Applied. ID-only clipping applies to the status line only. The contracted compact window and withheld fallbacks stay, with full detail in their sections. New witnesses and a planted fault cover the long window line | LDG-3468 "Opening layout", witnesses, planted faults; item 4 table |
| F3 D2 | Applied. Option b stays recommended. Sharing supports it without requiring it, because the two callers use different arguments. Option a needs explicit approval and is limited to the existing summary block, with its guard and suppressed stop reason kept, and the cash routes and exposure lines kept out | Item 4 D2 |
| F4 discriminating inputs | Applied. The requested-window fault uses the existing `no-valued-pulse` fixture. The achieved-window substitution is caught by differing bounds at the header helper. The mocked-opener control raises the specific `forbidden_read` class and asserts a call count of 1 | LDG-3467 scope, witnesses, faults; LDG-3465 "Offline" |
| F5 role rules at 80 columns | Applied. The base keeps the outcome-in-a-row and no-explicit-basis expectations; the candidate requires the new header and the applicable basis. Run-warning expectations come from recorded facts, and the negative check is unchanged | Item 6 "The replay edit" |
| F6 minute form, horizon phrase | Applied | Rules "Times" (per-instant summary choice); item 3 test table and D1(a) (`test-plan-and-result-disclosure.R:77`) |
| F7 | Resolved in round 2 | — |
| F8 estimate labels and decision costs | Applied. The gross figure is labelled production-only. The D1(a) row lists its contract sentence and tests, and the D2(a) row lists the summary caller. The release impact now reads six methods across eight approved surfaces | Item 2; item 4 D1; verification "Release impact" |
| F9 | Resolved in round 2 | — |

Nothing was declined.

## Round 3 outcome and carried items

Round 3 re-check: **PASS_AFTER_PATCHES** (`cut72_review.md`). Registration
waits only for the maintainer's D1 and D2 choices. The D1(a) sentence above
now keeps the `summary()` clause and the no-assumption-label rule, as round 3
asked.

Carried to the implementation's close review (binding on WS136):

- **F2, intraday window fallback.** Apply the 80-character fallback to both
  empty and nonempty intraday achieved prefixes, and reconcile the general
  shortening rule with it. A nonempty prefix shares the requested start, and
  today's `requested to` branch can reach 88 characters before the fallback is
  checked (`R/run-finalize.R:51-69`, `R/backtest-results.R:1051-1066`).
- **F5, replay expectations.** In the base role, match outcomes in the tally
  for truncated histories (`quick-why-all` shows `filled` and `no_fill` only
  in its tally at 80 columns). In the candidate role, require the summary's
  return and its applicable basis together in the lead for every case, and
  keep the withheld check (`dev/audit/cut58/ws119/gallery_replay.R:102-112`,
  `inst/design/contracts.md:3750-3756`).
