# Cut 72 proposal · console presentation refinement

Role: record
Status: draft, for independent coverage and grouping review, then
maintainer approval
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

**Shape.** One cut, two workstreams and one integrated qualification.
- **WS135 (explanation and context)** has no M1 overlap. It can start now.
- **WS136 (run presentation)** shares `R/backtest-results.R`, the summary
  lead and the completion helpers with Cut 64. It starts once Cut 64 has
  integrated.

## Rules for every ticket

- **Print code only.** No new export, argument, class, column, value, read,
  S3 registration, dependency, rendering framework, colour, Unicode or
  interactivity. No change to execution, statistics, persistence, identity,
  format or lifecycle. Every print returns its input invisibly and leaves it
  unchanged. Output is plain ASCII through `cat()`, identical in
  interactive, batch and redirected sessions.
- **Exact machine values.** Show outcome, reason, restriction, mark, stop
  and status codes exactly as stored. Use no translation table, because an
  unknown code must print as itself. Remove the prototype's fixture wording:
  "No fill", "Insufficient cash", "Target unchanged", "Final pulse, no
  execution", "freeze completed with assumptions", "Check frozen marks
  before interpreting", and the reworded "Distributions could be counted
  twice". Existing disclosure text keeps its current words.
- **Never inferred.** Show no price, fill size, fee, cash, shortfall or
  affordability. A missing attempt time is never presented as a refusal. A
  missing value prints as missing (`unavailable` in record layouts, `NA` in
  tables) and never as zero.
- **Times.** Use one display rule. When every shown instant is at UTC
  midnight, print dates; otherwise print date and time to the second. State
  UTC once. This drops today's minute-only form
  (`R/availability-results.R:961-967`, `R/backtest-results.R:1045-1049`).
- **Numbers.** Quantities and targets go through one formatter: thousands
  separator, no forced decimals, enough significant digits that 0.83333333
  and 12,345,678.5 print intact, and a nonzero value never prints as 0.
  Money keeps the current `$` and two decimals and gains the thousands
  separator.
- **Width.** Use `ledgr_display_width()`. A long identifier wraps intact,
  with every character kept. A call wraps only between arguments and never
  inside a quoted value; a single argument wider than the line stays whole.
- **Shared helpers.** Add them to `R/display-text.R` only: the time rule,
  the quantity formatter, the identifier wrap and a label-value line. Reuse
  `ledgr_wrap_text`, `ledgr_pad_*`, `ledgr_clip_middle` and
  `ledgr_ts_utc_all_midnight` (`R/result-table.R:26`).
- **No R iteration over histories.** The prints touch at most eight shown
  rows. Counts stay vectorised (`table()`).

## WS135 · LDG-3465 · explanation displays

**The problem for the researcher** (WS12, feasibility §2). The single
decision shows object structure (`23 columns`) and only one target.
- A risk cap from 100 to 30 reads `filled - 30 30`.
- At 48 to 60 columns the target and position, which answer "requested
  against achieved", are dropped first.
- The restriction, the mark state and the run's completion are in the row
  but never printed.
- Selections relabel the real field names (`ts_utc` prints as
  `decision time`).

**Scope.** Rewrite `print.ledgr_run_explanation()`
(`R/availability-results.R:929-1034`) and dispatch on the value.
- **Recognition is unchanged.** Only a value whose names are identical to
  `.ledgr_run_explanation_columns` (`:919-926`, `:940`) is a decision.
  - A full schema with one row prints as a record.
  - A full schema with more rows prints as a history.
  - Any value with zero rows prints the empty form.
  - Everything else, including the full column set in another order, is a
    selection.
- **Record (vertical layout).** Follow the gallery's layout with these
  rules.
  - Line 1 is the instrument ID, then `|` and the exact
    `execution_outcome`.
  - `Reason` shows `execution_reason`. Omit it when the value is the empty
    string, as for a fill. When `execution_reasons` differs, add an
    `All reasons` line with the exact recorded value.
  - `Decision (UTC)` shows `ts_utc`. `Attempt (UTC)` shows
    `execution_ts_utc`. When that is missing it reads `none recorded`,
    except for the explain-time `no_action` default, which has no execution
    diagnostic; there the line is omitted.
  - `Position before` shows `quantity` and `Position after` shows
    `resulting_position`.
  - When both targets are present and equal, print one `Target position`
    line. Otherwise print `Strategy target` and `After risk checks`, with a
    missing one shown as `unavailable`.
  - Notes print only when they apply:
    - `Restricted`, with the exact reason or reasons, when
      `target_restricted` is TRUE;
    - `Mark`, with `mark_source` and `mark_age`, when the source is not
      `current_close`;
    - `Run`, with `completion_status` and the incomplete performance, when
      the status is not `DONE` or `complete_performance` is FALSE.
  - The record has no header, no column count and no conversion route.
- **History.**
  - Header: `<instrument> | <n> decisions (UTC)`. A mixed-instrument value
    states the instrument count and adds an instrument column (attribution).
  - Keep the whole-result outcome tally above eight rows, with exact codes.
  - Show the first eight rows with the columns decision, attempt, outcome,
    target (after risk), position (resulting) and reason. Add a strategy
    target column only when it differs on a shown row. Use `position`
    rather than the prototype's `Held`, which collides with the `held`
    field.
  - A missing attempt shows `-`.
  - When the table is too wide, the reason moves below it: one
    `Reason <code>` line when the shown rows share it, otherwise one
    `Row <i> <code>` line per row. If it is still too wide, the remaining
    columns continue in further blocks keyed by row number. No column is
    hidden.
  - Footer: `<k> more decisions` when rows are omitted, and the route to
    `tibble::as_tibble(x)` once.
- **Selection.**
  - Print the exact names in their order, every column, user-added columns
    included. List columns keep today's compact record text.
  - Show the first eight rows. Keep the tally when `execution_outcome` is
    selected and there are more than eight rows. When rows are omitted, add
    the omitted count and the route.
  - Columns that do not fit continue in further blocks. A single cell wider
    than the line keeps today's middle clip; the value stays exact in the
    object.
- **Empty.** `No decisions in this result.` and the route `names(x)`.
- **Help.** Rewrite the print sentences in `@return`
  (`R/availability-results.R:748-752`): the four forms, exact values, the
  offline print, and `tibble::as_tibble(x)` and `names(x)` for every field.
  Regenerate `man/ledgr_run_explain.Rd`.

**Witnesses.** Extend `tests/testthat/test-result-reads-and-explanations.R`.
Rework the cases at `:170-228` and `:757-788` in place from exact pins to
semantic assertions. Use small runs through the existing helpers. Use value
edits only for states that no public run produces.
- A risk-capped decision (100 requested, 30 after risk, 30 held) shows both
  targets. An equal-target fill shows one target line.
- A cash refusal shows equal positions before and after, with the exact
  reason.
- A final-pulse refusal shows `none recorded` and its exact reason.
  `no_action` shows no attempt line.
- An unknown outcome and reason (value edit) print verbatim. A missing
  reason or target prints `unavailable`, and both targets then show.
- Multiple reasons show the exact `execution_reasons`.
- A halted holding shows its restriction, a frozen or expired mark shows the
  mark, and an INCOMPLETE run shows the run note.
- Intraday times: a `14:30:05` attempt and a `21:00:00` decision both print
  with seconds. Daily values print as dates.
- An instrument ID longer than the width keeps every character across lines.
- Quantities: 0.83333333, 1e-8 (not 0) and 12,345,678.5.
- Widths 48, 80 and 120: no line exceeds the width, and the record carries
  the same content at every width. A 48-column history keeps its target and
  position columns.
- History: the tally covers all rows, eight rows show, and the omitted count
  and route appear once. A mixed-instrument `rbind` shows instruments. A
  shared reason moves below as one line; differing reasons move per row.
- Selections: exact names, a reordered full schema prints as a selection, a
  user-added column (as in `vignettes/point-in-time-inputs.md:346`) prints,
  and a long single cell keeps the middle clip (`:216-220`). Zero rows print
  the empty form.
- Offline: the existing rename case, plus `saveRDS()`/`readRDS()`, prints
  identically after close. The print is invisible, returns the identical
  value and keeps the class.

**Planted faults.**
1. Recognise the schema by set instead of order: the reordered-selection
   witness fails.
2. Print only `target_after_risk`: the risk-capped witness fails.
3. Map codes through a label table: the unknown-code witness fails.
4. Drop the run note: the INCOMPLETE witness fails.
5. Compact intraday times to minutes: the seconds witness fails.
6. Clip the header ID: the long-ID witness fails.
7. Tally only the shown rows: the tally witness fails.

## WS135 · LDG-3466 · snapshot and pulse context

**The problem for the researcher.**
- The snapshot prints its date range as epoch seconds (`1514764800 to
  1666915200`) and clips the snapshot ID at 32 characters.
- The pulse print uses internal `Daxis:` and `1 columns`.

**Scope.**
- **Snapshot** (`R/snapshot.R:261-311`).
  - Header `<snapshot_id> | Snapshot`, with the full ID wrapped intact
    (today clipped at `:284`).
  - The date range from the typed metadata under the shared time rule.
  - The bar and instrument counts with separators.
  - The fact-family and quarantined counts when present (`:279-282`).
  - The hash rule with `verified in this process` or `not verified in this
    process`, the database path and the connection state.
  - Missing metadata prints `unknown`.
  - The `ledgr_snapshot_info()` call stays as it is. No read is added.
- **Pulse context, high priority** (`R/pulse-snapshot.R:277-288`).
  - Header `Pulse | <instant> UTC`, to the second.
  - The universe, wrapped to the width.
  - An instrument count in place of `Daxis:`.
  - A feature count with the correct singular or plural.
  - The state as none or declared.
  - Cash and equity as exact values with separators and no currency symbol.
  - The count of nonzero holdings.

**Witnesses.**
- Rework the spacing pin `tests/testthat/test-snapshot-point-in-time-facts.R:724`
  to the count. Keep `test-snapshot-identity-and-verification.R:511`.
- Add snapshot cases:
  - daily bars print ISO dates and intraday bars print seconds, never epoch
    digits;
  - a 40-character snapshot ID prints intact.
- Rework `tests/testthat/test-context-inspection.R:192`:
  - no `Daxis`;
  - the instrument count equals the universe length;
  - one feature prints singular;
  - a cash value of 1234567.5 prints exactly.

**Planted faults.**
- `cat()` of the raw `start_date`: the epoch witness fails.
- Restore the 32-character clip: the ID witness fails.

## WS136 · LDG-3467 · backtest overview

**The problem for the researcher.**
- `print(bt)` ignores the width. Its lines reach 105 to 149 characters, and
  the label column is 34 wide.
- `$10000.00` has no separator.
- The cash refusals sit between the metrics and the disclosures.

**Scope.** Rewrite the layout of `print.ledgr_backtest()`
(`R/backtest-results.R:651-722`). It keeps the same reads in the same order
(`:661-675`).
- **Lead.** The assumption warning comes first, with its text unchanged.
- **Header.** `<run_id> | <status> <period> UTC`. The status comes from
  `ledgr_backtest_status_label()`, so it keeps the stop reason and the
  unavailable-evidence wording. The period is the equity headline's own
  bounds, never the completion window.
- **Route.** For any status other than `DONE`, the next line names
  `summary(bt, what = "completion")`.
- **Cash refusals.** The count follows as one line, including zero and
  unavailable.
- **Economics group.** Opening cash, final equity, total return, max
  drawdown (keeping the `(achieved prefix)` labels) and closed trades.
- **First refusal.** The executable `ledgr_run_explain()` call and the
  diagnostics route.
- **Disclosures, in contracted order.** `Economic events: <STATE>` and
  `Price basis:` (labels unchanged), the valuation headline,
  `Point in time:` and `History policy:`.
- **Then:** the execution clock, the compact sizing lines with their
  wording unchanged, `Strategy schedule:` and `Decision pulses: <n>;
  scheduled skips: <n>` exactly, the metric calendar, and the route to
  `summary(bt)`.
- **Long lines.** Lines that this print composes wrap at the width with a
  hanging indent (subject to [D1](#d1)). A long run ID wraps intact.
- **Shared helpers.** `ledgr_cash_refusal_line()` and
  `ledgr_cash_refusal_hint()` (`R/availability-results.R:220-243`) take the
  count-first form, which all three run prints use.
- **Help.** Update `@details` (`R/backtest-results.R:617-629`).

**Witnesses.**
- Rework the first-screen case
  `tests/testthat/test-completion-and-valuation-disclosure.R:176-295`
  semantically:
  - the status is on the first line for `DONE` and for INCOMPLETE with its
    stop reason once;
  - the route is on the next line and evaluates to the completion value;
  - the cash count appears once, including the zero and unavailable cases;
  - the contracted lines appear once and in order;
  - the warning comes before any metric.
- Rework the intraday period case
  `tests/testthat/test-result-reads-and-explanations.R:251-266` to the
  header, with seconds.
- `test-plan-and-result-disclosure.R:93-97` matches the joined
  `Point in time:` entry.
- Add cases:
  - the hint parsed and evaluated equals `ledgr_run_explain()` for an ID
    containing a space and for a long ID;
  - no composed line exceeds the width at 48, 80 and 120.
- The content tests listed under item 3 stay unchanged.

**Planted faults.**
- Move the route below line 2: the route witness fails.
- Print the count twice: the once-witness fails.
- Wrap inside a quoted ID: the parse witness fails.
- Put sizing before `Economic events:`: the order witness fails.
- Take the period from the completion window: the period witness fails.

## WS136 · LDG-3468 · summary opening and focused completion

**The problem for the researcher.**
- The summary opening and the overview have different shapes.
- The focused completion read prints its requested and achieved windows as
  unaligned ISO strings.

**Scope.**
- **Summary opening** (`ledgr_summary_lead_lines()` and the lead block,
  `R/backtest-results.R:1078-1135`).
  - The contract is unchanged:
    - at most eight lines of at most 80 characters, none blank, each item
      once;
    - the first-refusal call and the assumption details follow the lead;
    - a long run ID is clipped in the lead and printed in full after it.
  - Align the opening with the overview: `<run_id> | <status>`, then the
    window line (achieved against requested, under the shared time rule),
    the assumption line, the return with its basis, the withheld metrics in
    Cut 64's form, the cash count and the `Economic events:` line.
  - The sections below the opening are unchanged.
- **Focused completion** (`print.ledgr_run_completion()` and
  `ledgr_print_completion_info()`, `R/availability-results.R:249-324`).
  - A header with the status and the complete or incomplete performance,
    then the cash count.
  - An aligned From/Through table for the requested and achieved windows.
  - Last fully valued and last executed on separate lines.
  - The stop reason, affected IDs, affected exposure and exposure basis.
  - Unknown prints `unknown`, distinct from zero.
  - The first-refusal call and the diagnostics route.
  - The summary's Completion Evidence section uses the same helper
    ([D2](#d2)).

**Witnesses.**
- Rework the `lead_of()` helper
  (`test-completion-and-valuation-disclosure.R:190-200`) to the contract's
  terms: line count, width, no blank line, items once, hint after the lead.
- The unavailable case at `:269-295` keeps its semantics.
- The offline reprint at `test-result-reads-and-explanations.R:564-578`
  stays unchanged.
- Add a focused-completion case:
  - a stopped run, with requested end different from achieved end and last
    executed `unknown`;
  - unavailable evidence;
  - zero refusals against unavailable.

**Planted faults.**
- Insert a blank line or the hint into the lead: `lead_of()` fails.
- Print last valued in place of last executed: the stopped-run witness
  fails.

## Verification and release boundary

- **Contracts.** Narrow amendments only.
  - One sentence for the explanation print in
    `#contract-result-read-surfaces`: the four forms, exact values, offline.
  - If D1 is accepted, one sentence that a labelled disclosure may continue
    on indented lines. The summary lead rule is unchanged.
- **NEWS.** Three lines.
- **Identity.** No change to snapshot, run configuration, store format,
  values, classes or columns.
- **Release impact.** The printed text of six surfaces and the help prose
  of two pages.
- **Close review.** One independent Type 1 close per workstream. Run
  WS135's technical review when it is ready. Both formal closes follow the
  one integrated qualification.
- **Evidence.**
  - Installed red and green on the witnesses, and the planted faults.
  - Topic files run with debug on while editing.
  - Once, in the final round: the full debug suite, `tools/debug-comparison.R`,
    and build and check, because the man pages change.
  - Reruns of the Cut 58 harnesses, described under item 6.
- **Escalation.** A design concern returns NEEDS_TYPE_2.
- **Revalidation.**
  - Repeat WS135's run-note witness after Cut 64.
  - Repeat WS136's witnesses after Cut 65 and the Cut 70 hunks if those land
    later.

## Sequencing

| Step | Depends on | Files | Machine |
| --- | --- | --- | --- |
| WS135 LDG-3465, LDG-3466 | registration | `R/availability-results.R:748-752, 917-1034`; `R/display-text.R` (append); `R/snapshot.R:261-311`; `R/pulse-snapshot.R:277-288`; 4 test files; 1 man page | light |
| WS135 technical review | WS135 | none | none |
| Cut 64 integrates (M1) | as planned | `R/backtest-results.R` and others | M1 |
| WS136 LDG-3467, LDG-3468 | Cut 64 integrated; WS135 helpers | `R/backtest-results.R:612-722, 1043-1135`; `R/availability-results.R:220-324`; 3–4 test files; 1–2 man pages | light; in parallel with Cut 65 |
| Cut 72 integrated qualification | WS136, Cut 65 where possible | none | one slot, shared with the integrated candidate's checks |
| WS12 single re-render, README, WS13 | freeze | renders and README only | WS12 |

The hunk-level neighbours, coordinated through the lead:
- **Cut 69 and Cut 70** in the read path at `R/availability-results.R:758-915`;
- **Cut 70** in the statements of `R/backtest-results.R` and in snapshot
  connection handling (the snapshot print only reads the connection state);
- **Cut 65** in the readers of `R/backtest-results.R`.

There is no overlap with Cut 63 (`R/sweep-review.R`), Cuts 66–68 or Cut 71.
The planned mechanical lint cut recounts after Cut 72.

## The eight checkpoint items

### 1. Allocation and grouping

One cut with two workstreams, not three.
- **Context goes into WS135 as LDG-3466.** It is about 40 lines, uses the
  same new helpers, is ready at the same time and shares the same
  qualification. A third workstream would add a separate close for very
  little.
- **WS135 proceeds before Cut 64.** Its prints read no metric. Cut 64 may
  change how `complete_performance` is derived, but the print only shows
  the value.
- **WS136 waits for Cut 64.** Cut 64 changes the withheld metrics, the
  return basis and the incomplete-performance rule that the summary lead
  and the prefix labels show, and it edits `R/backtest-results.R`.
  Restyling first would make M1 rebase a correctness change onto a
  presentation change.

### 2. Smallest footprint

| Item | Disposition | Files | Net production lines |
| --- | --- | --- | --- |
| Record, history, selection, empty (LDG-3465) | fixed | `R/availability-results.R` | +50 to +90 (about 106 lines rewritten) |
| Shared display helpers | fixed | `R/display-text.R` | +30 to +40 |
| Snapshot (LDG-3466) | fixed | `R/snapshot.R` | +5 to +15 |
| Backtest overview (LDG-3467) | fixed | `R/backtest-results.R`, `R/availability-results.R` (cash helpers) | +30 to +60 |
| Pulse context (LDG-3466) | high | `R/pulse-snapshot.R` | +3 to +8 |
| Summary opening (LDG-3468) | high | `R/backtest-results.R` | +5 to +20 |
| Focused completion (LDG-3468) | high | `R/availability-results.R` | +0 to +20 |
| Valuation opening | conditional; exclude (item 8) | `R/valuation-summary.R` | +15 to +30, plus contract |

- **Fixed:** about 115 to 205 lines in 4 files.
- **High:** about 10 to 50 more lines.
- **Tests:** about 150 to 250 lines of rework and witnesses in about 7
  files.
- **Other:** two or three man pages and three NEWS lines.
- **Unchanged:** NAMESPACE.

### 3. Methods, contracts and tests

**Methods.**
- `print.ledgr_run_explanation`: `R/availability-results.R:929-1034`, with
  the schema at `:919` and `@return` at `:748-752`.
- `print.ledgr_snapshot`: `R/snapshot.R:261`.
- `print.ledgr_pulse_context`: `R/pulse-snapshot.R:277`.
- `print.ledgr_backtest`: `R/backtest-results.R:651`.
- `print.ledgr_backtest_summary`: `R/backtest-results.R:1112`, with its lead
  at `:1078`.
- `print.ledgr_run_completion`: `R/availability-results.R:249`, with
  `ledgr_print_completion_info` at `:281` and the cash helpers at `:220-243`.
- Unchanged:
  - `ledgr_print_valuation_summary` (`R/valuation-summary.R:382`);
  - `ledgr_print_sizing_summary` (`R/sizing-evidence.R:225`);
  - `ledgr_print_corporate_action_headline` and its summary print
    (`R/corporate-action-results.R:599`, `:713`);
  - the sweep, review and walk-forward prints.

**Contracts** (`inst/design/contracts.md`).
- `#contract-result-read-surfaces`: the explanation prints offline, with
  explain-time `no_action` (3830-3849); the summary lead and the
  `print(bt)` status, route, order and stop reason (3728-3768).
- `#contract-result-completion-and-valuation`: the cash count, disclosed
  once with the executable hint (3871-3876); timestamp display is
  print-only (3897-3899).
- `#contract-result-corporate-actions`: the `Economic events:` labels
  (3926-3930); one valuation headline and one warning before any metric
  (3980-3997).
- `#contract-availability-disclosure`: the exact schedule lines, one
  `Point in time:` line, the horizon wording and `History policy:`
  (1608-1659).
- `#contract-availability-units-and-universe`: the price basis is labelled
  declared or assumed (1569-1573).
- The inspection synthesis §3.2: a short display may reorder but never omit
  a qualifier. This is the basis for the run note.

**Tests that pin exact text** (reworked to semantic assertions under
`tests/README.md`, "Text pins only where a contract requires them"):

| File | Lines | Disposition |
| --- | --- | --- |
| `test-result-reads-and-explanations.R` | 184, 186, 187, 189, 193, 197, 211, 214, 226-227, 777 | rework |
| `test-result-reads-and-explanations.R` | 216-220 (middle clip) | keep |
| `test-result-reads-and-explanations.R` | 263-265 (`Period:`, `Closed Trades:`) | rework |
| `test-completion-and-valuation-disclosure.R` | 193-205, 211, 222-229, 248-254, 263, 288-292 | rework |
| `test-plan-and-result-disclosure.R` | 93-97 (whole `Point in time:` line) | rework (D1) |
| `test-standard-metrics.R` | 100-104 (`Metric Calendar:` marker) | rework the label case only |
| `test-snapshot-point-in-time-facts.R` | 724 | rework |
| `test-completion-and-valuation-disclosure.R` | 98-102 (summary sections) | unchanged |
| `test-units-price-basis-and-universe.R` | 54 | unchanged; the prefix is kept |

**Content tests, unchanged:**
- `test-completion-and-valuation-disclosure.R:206-220, 230-234, 255-258,
  264-266`;
- `test-corporate-actions-and-valuation.R:89-93, 123, 136-137, 167-170,
  186-188`;
- `test-strategy-outputs.R:194-199`;
- `test-plan-and-result-disclosure.R:63-67, 142-145`;
- `test-persistence-run-discovery.R:208-213`;
- `test-snapshot-off-session-bars.R:61, 80`;
- `test-snapshot-identity-and-verification.R:511`;
- `test-result-reads-and-explanations.R:128, 564-578`.

`test-context-inspection.R:192` matches `Pulse Snapshot` and is reworked.

### 4. Guarantees that constrain layout

| Guarantee | Resolution |
| --- | --- |
| Mandatory hints: the completion route on the line after a non-`DONE` status, and the executable first-refusal call with the diagnostics route | Kept. The prototype put the route at the end of a block; it moves back to line 2. Calls wrap only between arguments |
| Warning placement: one assumption warning before any metric, a one-line lead, and details after the lead | Kept verbatim and first. The prototype's added advice is dropped |
| Selected-column behaviour | Exact names and order and every column. Continuation replaces hiding columns. The relabelling is removed, as the maintainer directed |
| Disclosure order: economic events, valuation and point in time before sizing, schedule and calendar; the stop reason once | Kept. The contracted labels keep their words (the prototype's `Economic events NOT SUPPLIED` keeps its colon) |
| Full-schema recognition | Unchanged (`identical()` on order) |
| Offline printing of saved objects | Explanation, summary and completion values read nothing. Witnesses cover rename and `readRDS()` |
| Summary lead: eight lines, 80 characters, none blank | Kept. The prototype's blank line and hint inside the opening move after the lead |
| Conversion route | Dropped from single records as directed. Kept once on histories, on selections with omitted rows and as `names(x)` on empty values. Help documents it. `#contract-documentation-example-style` puts full-column access in explicit examples |
| 20-line first screen (`dev/audit/cut58/ws119/gallery_replay.R:95-112`) | The rule is kept: status, outcome and warnings by line 20. The expectation is restated as values (status value, return value, instrument ID for a single record), because the labels `Status:`, `Total Return:` and `1 decision` disappear. This is a dated dev-only edit; the Cut 58 outputs stay historical |

<a id="d1"></a>**D1, for the maintainer: wrapping single-line
disclosures.** The contract says `print()` shows "one `Point in time:`
line". The valuation headline, `History policy:` and the warning details
are also single lines, today of 105 to 149 characters, and two tests match
them whole. The gallery wraps at 48 columns but keeps the frozen warning
verbatim.
- **Option a (recommended).** Wrap these lines at the width with a hanging
  indent and the label at the start. Add one sentence to the contract
  saying that a labelled entry may continue on indented lines. Tests match
  the joined entry. Cost: about 10 lines and one contract sentence.
- **Option b.** Leave the contracted lines unwrapped and wrap only the
  lines Cut 72 composes. `print(bt)` then still scrolls in Quarto for
  declared-session runs.

<a id="d2"></a>**D2, for the maintainer: the summary's completion
section.** The gallery says the summary sections stay verbatim below the
opening. But the focused completion read and that section share
`ledgr_print_completion_info()`.
- **Option a (recommended).** One helper. The summary section takes the
  same aligned table and keeps every field. No test pins its labels.
- **Option b.** Keep the section verbatim and give the focused read its own
  layout. This adds about 25 duplicated lines.

Everything else in this section is an ordinary inconsistency, resolved
above. Two more such resolutions:
- `Held` is renamed `position`.
- Each print keeps its own period source: equity bounds in the overview,
  the completion window in the summary.

### 5. Ownership and sequencing against M1 and WS12

- **M1.**
  - Cut 63 has no overlap.
  - Cut 64 goes first for every run surface, and WS136 builds on its
    integrated tree.
  - Cut 65 shares `R/backtest-results.R` at hunk level. WS136 runs in
    parallel and rebases on whichever lands first.
  - Cuts 69 and 70 are hunk-level neighbours (sequencing table).
  - M1 keeps its own fixtures. Cut 72 touches no store, format or metric
    code.
- **WS12.**
  - WS12 owns the accepted examples, the article inventory, the
    installed-output verification, the final renders, the README and the
    homepage.
  - Cut 72 renders nothing and edits no vignette, README or site file.
  - Its outputs change about 34 committed blocks in 16 rendered articles:
    the `print(bt)` and summary blocks from the feasibility list, and the
    seven explanation selections (`experiment-store.md:625`,
    `missing-data-and-sessions.md:454, 571, 615, 642`,
    `point-in-time-inputs.md:346`, `survivorship-bias.md:1205`).
  - They also change the README print at `README.md:137-157` and its prose
    ("The last two lines concern dividends").
  - All of these ride WS12's single frozen-product re-render. There is no
    interim render and no duplicate site build.
  - WS12 decides whether its `select(quantity, target_before_risk, ...)`
    step remains useful.
- **WS3/WS9.** Print code is off the timed paths. Land WS136 in the
  integrated candidate before the definitive sittings, or have WS3/WS9
  confirm under their invalidation rules that it voids nothing.

### 6. Verification, reused and incremental

Most of the checks below are cheap and run with each ticket. The heavy ones
run once.

| Concern | Evidence |
| --- | --- |
| 48, 80, 120 columns | Topic witnesses at all three widths. The [feasibility probe](presentation_feasibility/probe.R) is rerun on the candidate (60, 80, 120) as the after capture against its committed `out/` |
| Interactive, batch, redirected | All output is `cat()` with no `interactive()` branch. WS12's `capture.R` runs in both modes on the candidate, including after close. The probe's `ansi.csv` shows no escape codes |
| Quarto and pkgdown | One targeted WS12 render of its three scratch copies (`render.R`) on the candidate. Build and check renders the vignettes into the tarball. No site build |
| Long identifiers; intraday seconds; fractional and large quantities | LDG-3465 to LDG-3467 witnesses |
| Unknown or missing evidence; multiple reasons | LDG-3465 value-edit witnesses; LDG-3468 unavailable completion |
| Empty and mixed-instrument histories; explicit and reordered selections | LDG-3465 witnesses |
| Values, classes and economics unchanged | Every witness asserts an identical value, the class and an invisible return. Full debug suite and debug comparison, once |
| Identities, persistence and refusals | No code on those paths. The existing refusal tests (for example `test-result-reads-and-explanations.R:748-749`) run in the suite |
| Warnings | The first-screen and corporate-action content tests |
| Read boundary | `dev/audit/cut58/ws119/read_boundary.R`, unchanged, with base = the pre-cut integration tip and candidate = Cut 72. The candidate-against-base gates must pass. A gate tied to Cut 58's base is recorded as not applicable, not edited |
| Offline; no live handle | Rename and `readRDS()` witnesses. The read-boundary offline reprint gate |
| Changed displays and the 20-line gate | `gallery_replay.R` with the expectation edit (item 4). Every changed display is dispositioned against LDG-3465 to LDG-3468 in Cut 72's evidence |

There is no new golden-output, snapshot-test or rendering infrastructure.
`compare_installs.R` is not reused: its intended-difference block is
specific to Cut 58.

### 7. The release critical path

- **WS135 is off the path.** It runs now, in parallel with A, B and M1.
- **WS136 sits after Cut 64, beside Cut 65.**
  - If both finish together, its qualification rides the integrated
    candidate's checks and costs no extra machine slot.
  - If it lags Cut 65, it adds about half a day to a day before the
    candidate.
  - Landing it after the campaign but before freeze instead costs one
    separate 3–5 hour qualification slot and WS3/WS9's confirmation.
- **Fallback.** If Cut 64 slips past the candidate date, the maintainer may
  defer WS136. WS135 stands alone, and the overview keeps its current
  print.

### 8. Conditional items recommended for exclusion

- **The valuation opening.** It is not local. `ledgr_print_valuation_summary()`
  also renders the summary section. The headline is contracted (one
  `Valuation:` headline, `STOPPED` wording) and tested. The proposed
  opening would repeat numbers the headline already states.
- **Out of scope by decision:**
  - a `summary(bt, what = "actions")` print method;
  - the sizing section and its `NA` grouping;
  - the sweep, review, walk-forward and target prints.

  A residual follows from the first: the new prints still point to the
  actions read, which prints a raw list (feasibility §2). That is not a
  conflict. It is left for a later decision.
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
