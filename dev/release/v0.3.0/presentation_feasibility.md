# Console presentation refinement: feasibility

Role: record (release lead). Status: assessment only. Authority: the
maintainer's "Console presentation refinement" decision of 2026-12-29
(`dev/release/v0.3.0/maintainer_decisions_2026-12-29.md`). No production
code was changed, no cut is allocated and no qualification was started.
WS12 owns the visual direction and the before-and-after gallery; this
records what implementing changes would take.

Source: `integration/v0.3.0` at `b5f06b03`. Its `R/`, `tests/` and
`vignettes/` are identical to the q1 candidate (`f1e4ee8a`) that the probe
build installs.

## Answer

- The single-decision explanation print can be fixed entirely inside
  `print.ledgr_run_explanation()`. Everything it needs to show requested
  against achieved holdings is already in the returned row. That covers the
  holding at the decision, the target before and after risk, the outcome and
  reason, and the resulting holding. The fix needs no new field, read,
  argument or dependency. The explanation history is the same method, and
  the same ticket should take it.
- The probes found two small defects outside the primary candidate. Both
  are material, and both can be fixed inside print code:
  - `summary(bt, what = "actions")` has no print method. It dumps the raw
    list, including `attr(,"class")`, in 89 to 123 lines. Every summary
    print tells the reader to call it.
  - The snapshot print shows its date range as epoch seconds
    (`1514764800 to 1666915200`).
- The `print(bt)` and summary layouts have real but modest problems:
  - they ignore the console width, with lines up to 149 characters;
  - their label columns do not line up;
  - they print long blocks of `NA` for sizing.

  Fixing these touches five files that M1, WS127 and correctness B also
  edit, and many wordings that the contracts pin. Leave them out unless
  WS12's gallery shows a material gain.
- The pulse-context print needs only minor wording fixes (`Daxis:`,
  `1 columns`), and no shipped render prints it. Leave it out.
- The sweep and walk-forward prints are already width-aware and
  consistent: count lead, compact table, routes in the footer. Use them as
  the reference style and do not touch them.

## 1. Where the prints live

| Surface | Method (file:line) | Reads the store? | Shared helpers |
| --- | --- | --- | --- |
| `print(bt)` | `R/backtest-results.R:651` | Yes, by design (headline SQL, metric context, actions, valuation, sizing, completion, schedule) | `ledgr_print_cash_refusals` (`R/availability-results.R:238`), `ledgr_print_corporate_action_headline` (`R/corporate-action-results.R:599`), `ledgr_valuation_headline` / `ledgr_print_result_assumption_warning` (`R/valuation-summary.R:483`), `ledgr_print_sizing_summary` (`R/sizing-evidence.R:225`), `ledgr_print_run_schedule_evidence` (`R/backtest-results.R:599`) |
| Explanation, single and history (one method) | `print.ledgr_run_explanation`, `R/availability-results.R:929-1034`; schema constant at 919 | No (offline) | `ledgr_display_width`, `ledgr_clip_text`, `ledgr_wrap_text`, `ledgr_pad_text`/`ledgr_pad_left`, `ledgr_settings_text` (`R/display-text.R`) |
| `summary(bt)` overview | `print.ledgr_backtest_summary`, `R/backtest-results.R:1112`; lead `ledgr_summary_lead_lines` at 1078 | No | `ledgr_print_valuation_summary` (`R/valuation-summary.R:382`), `ledgr_print_completion_info` (`R/availability-results.R:281`), `ledgr_print_corporate_action_summary_compact` (`R/corporate-action-results.R:713`), `ledgr_print_warmup_diagnostics` (`R/backtest-results.R:1352`) |
| `summary(bt, what = "completion")` | `print.ledgr_run_completion`, `R/availability-results.R:249` | No | as above |
| `summary(bt, what = "valuation")` | `print.ledgr_valuation_summary`, `R/valuation-summary.R:372` | No | as above |
| `summary(bt, what = "sizing")` | `print.ledgr_sizing_summary`, `R/sizing-evidence.R:216` | No | as above |
| `summary(bt, what = "actions")` | **none**: falls back to `print.default` on the list | No | unused full printer `ledgr_print_corporate_action_summary` (`R/corporate-action-results.R:614`) |
| Snapshot | `print.ledgr_snapshot`, `R/snapshot.R:261` (calls `ledgr_snapshot_info()`) | Yes (info) | none |
| Pulse context | `print.ledgr_pulse_context`, `R/pulse-snapshot.R:277` | No | none |
| Sweep, candidate, review | `R/sweep.R:969`, `R/sweep.R:937`, `R/sweep-review.R:117` | No | `ledgr_print_curated_tibble` (`R/run-store.R:509`), `ledgr_print_view`, `ledgr_param_columns`, `ledgr_format_metric` (`R/display-text.R`) |
| Walk-forward | `R/walk-forward.R:362`, fold lines at 414 | No | `ledgr_wrap_text`, `ledgr_clip_middle` |

`R/display-text.R` (Cut 58 WS117) holds the shared display-only helpers.
None of them reads a store. There is no cli, crayon or ANSI code in `R/`.

## 2. Current behaviour by probe

`presentation_feasibility/probe.R` calls only public functions on small
synthetic runs. It renders each surface at widths 60, 80 and 120 on the
installed q1 build, with debug on and TMPDIR on E:. Run it as
`Rscript dev/release/v0.3.0/presentation_feasibility/probe.R <out> <work> <lib>`.
Its outputs are in `presentation_feasibility/out/`:
- `explain.txt`, `backtest.txt`, `summary.txt`, `snapshot-pulse.txt` and
  `sweep-wf.txt`;
- `stats.csv` (lines, widest line, lines over the width);
- `ansi.csv`;
- `meta.txt`.

The probe uses these cases:
- the WS12 Quickstart journey: demo bars, `above_trend`, 16 cash refusals,
  and the WS12 `buy` and `miss` decisions;
- an intraday hourly run;
- an `INCOMPLETE` stopped run with cash refusals, from the Cut 58
  first-screen fixture;
- a frozen holding that is then written off;
- a risk-capped target, where 100 requested becomes 30 after
  `ledgr_risk_max_weight(0.3)`;
- a halted instrument;
- a 3-candidate sweep with its review and candidate;
- a 3-fold walk-forward.

| Surface (Quickstart unless noted) | Lines at 80 | Widest at 60 / 80 / 120 | Width-aware | Finding |
| --- | --- | --- | --- | --- |
| Explanation, single | 4 | 56-77, never over the width | Yes | See below |
| Explanation, history | 12 | 60 / 71 / 71 | Yes | Tally first, then 8 rows. For DEMO_01 all 8 are `no_action` (1,110 of 1,260 decisions), so the first screen shows no trade |
| `print(bt)` | 22 (26 incomplete, 29 frozen) | 105 at every width (125 incomplete, 142 frozen, 149 halted) | No | Same text at 60 and 120. Labels sit in a 34-character column, but several disclosure lines ignore it. `$10000.00` has no separator. The frozen-warning details and the `History policy:` and `Metric Calendar:` lines run past 100 characters |
| `summary(bt)` | 64 (84 incomplete, 125 frozen) | 85 (87, 142) | Lead only | The Cut 58 lead (8 lines, at most 80 characters) holds. Section values are misaligned (for example `Execution Clock:` against `Fill Timing:`, and `Last Fully Valued:`). On raw-quantity strategies the sizing section prints 4 `NA` lines and 3 `N/A` lines. A run whose actions were modeled prints a 40-line corporate-action block |
| `what = "completion"` | 14 | 78 | Fixed layout | Fine |
| `what = "valuation"` | 18 (incomplete) | 140 | No | One unwrapped headline |
| `what = "sizing"` | 18 | 85 | No | Starts with a blank line |
| `what = "actions"` | 98 | 69 / 79 / 119 | n/a | **Raw list dump** with `$selected_identities`, a 0-row tibble, `<0 rows>` and `attr(,"class")` |
| Snapshot | 9 | 44 | n/a | **`Date Range: 1514764800 to 1666915200`**: `cat()` drops the POSIXct class. `Connection:` and `Fact families:` are off the label column |
| Pulse context | 9 | 31 | n/a | `Daxis: 2 instruments` (jargon), `1 columns`, unformatted cash |
| Sweep, review, walk-forward | 36 / 21 / 19 | at most the width | Yes | Reference style. The candidate print reaches 82 (full hashes) |

What the single-decision print shows and hides (`explain.txt`):

- It shows a one-row table with these columns:
  `decision time | attempt time | outcome | reason | target | position`.
  A header names the object's structure (`23 columns`), and the footer is
  `All rows and columns: tibble::as_tibble(x).`
- It hides the holding at the decision (`quantity`) and the requested target
  (`target_before_risk`). In the risk-capped case the print reads
  `filled - 30 30`. Nothing shows that the strategy asked for 100.
- At narrow widths, `target` and `position` are the first columns
  dropped. Those two columns answer "requested against achieved". At 60
  columns the Quickstart refusal shows only times, `no_fill` and
  `insufficient_cash`.
- It hides several disclosures that the row holds:
  - the restriction (`target_restricted`, `target_restriction_reason`). The
    halted case prints `no_action no_target_change 0 0`, but the row holds
    `TRUE` and `trading_halted`;
  - the mark state. The frozen case's rows hold `frozen_close` and then
    `expired_close`, but the print shows `no_action` with the holding
    falling from 2 to 0 and no cause;
  - the run's completion (`INCOMPLETE`, with incomplete performance), on
    every row of the stopped run.
- The empty reason of a fill prints as `-`.

Unusual outcomes:
- **Insufficient cash:** reached. The decision comes back as `no_fill` and
  `insufficient_cash`.
- **Partial fill:** does not exist. Fills are all-or-nothing, and the only
  outcomes are `filled`, `no_fill` and the explain-time `no_action`.
- **Halted instrument:** a strategy that targets a change on a halted
  instrument stops the run ("Restricted targets must hold the current
  quantity"). A strategy that holds the instrument gives a restricted
  `no_action` row instead.
- **Interrupted or failed run:** `ledgr_run_open()` refuses it, so there is
  no handle to print. The `INCOMPLETE` stopped run stands in for an
  incomplete run.
- **Intraday times:** compacted to minutes in the explanation
  (`2020-01-02 09:30`). `print(bt)` uses full ISO instants for the period,
  and the summary lead compacts them. Readable, though the forms differ.

Interactive against non-interactive output, and Quarto:
- Every ledgr-owned print is `cat()`. Forcing colour
  (`cli.num_colors = 256`, `crayon.enabled = TRUE`) adds no escape
  sequence to `print(bt)`, the summary, the explanation or the snapshot
  (`ansi.csv`).
- Only tibble-backed prints, such as the sweep, emit ANSI in a colour
  console (5 lines). knitr turns colour off, so Quarto output is plain.
- The pillar footer uses non-ASCII glyphs (`ℹ`, `×`) beside ledgr's ASCII
  `# i`. This is harmless on UTF-8 R and pre-existing.
- knitr keeps `getOption("width")` at 80. The width-aware prints therefore
  render within 80 characters in Quarto. In the committed renders,
  `print(bt)` lines of 105 to 149 characters scroll sideways on the site.
  The `#>` prefix adds 3 characters to every line.

## 3. Feasibility per surface

| Surface | Change stays in print code and display helpers? | Data the print already holds | Needs a field outside the object? | Verdict |
| --- | --- | --- | --- | --- |
| Explanation single | Yes: a branch for a full-schema single row in `print.ledgr_run_explanation`. Selections keep today's column print | All 23 columns: `quantity` (holding at the decision), `target_before_risk`, `target_after_risk`, `execution_*`, `resulting_position`, `target_restricted*`, `mark_source`, `mark_age`, `completion_status`, `complete_performance`, `intent_reason` | **No** for requested against achieved. **Yes** (out of bounds) for the fill price, quantity filled, fee, cash before and shortfall. Those need the fills or reconciliation reads, and WS12's samples get them by explicit joins | **Feasible** |
| Explanation history | Yes, the same method. Options: add the holding-before and requested columns; show the restriction, mark or completion state in the tally or a note; choose which 8 rows to show | Same | No | **Feasible.** Row choice changes the `@return` prose at `R/availability-results.R:748-752` |
| `summary(bt, what = "actions")` | Yes: `print.ledgr_corporate_action_summary` calling the existing `ledgr_print_corporate_action_summary()`. This adds a NAMESPACE `S3method` line, which the contract treats as dispatch naming, not a helper export (`contracts.md#contract-public-name-shapes`) | The whole value | No | **Feasible.** The maintainer should confirm that an S3 registration on an existing class is not a "new export" |
| Snapshot | Yes: format `start_date` and `end_date` in `print.ledgr_snapshot`, and align two labels | `x$metadata` | No | **Feasible**, defect |
| `print(bt)` | Mostly yes, as wrapping and alignment of values already read. Showing the opening equity would mean returning `initial_equity`, which `ledgr_backtest_headline_metrics()` already selects (`R/backtest-results.R:536`) but drops, so it adds no read | Headline, completion, valuation, actions, sizing, schedule, metric context | No | Feasible but **not recommended now** (sections 4 and 5) |
| Summary sections | Yes, in the print helpers of 4 files | The `ledgr_backtest_summary` value | No | Feasible but **not recommended now** |
| Pulse context | Yes | The context environment | No | Feasible, low value |
| Sweep, walk-forward | n/a | n/a | n/a | No change (reference style) |

No surface needs a new export, argument, class, column, value, read,
dependency or framework. The explanation print stays offline.

## 4. Contracts and tests a change touches

Contract anchors (`inst/design/contracts.md`):

| Anchor | Rule a change must keep |
| --- | --- |
| `#contract-result-read-surfaces` (3830-3849) | The explanation "prints offline". The fields are exposed directly. `no_action` and `no_target_change` are explain-time values. No layout is pinned |
| `#contract-result-read-surfaces` (3728-3768) | The summary print does no I/O. Its lead (Cut 58 WS117 first screen) is at most eight lines of at most 80 characters with nothing blank, and the contracted lines appear once, never omitted or repeated. `print(bt)` states every status, names the completion route under a non-`DONE` status, and orders the economic-event, valuation and point-in-time headlines before sizing, schedule and calendar |
| `#contract-result-completion-and-valuation` (3871-3876) | `print(bt)`, `summary(bt)` and the completion print disclose the cash-refusal count once, with the executable `ledgr_run_explain()` hint |
| `#contract-result-corporate-actions` (3926-3930, 3957, 3980-3997) | `Economic events:` labels. Both refusal counts are shown. One valuation headline, with the stop reason once. One assumption warning before any metric |
| `#contract-availability-disclosure` (1608-1659) | Exact `Strategy schedule:` and `Decision pulses: <n>; scheduled skips: <n>` lines. One `Point in time:` line. `valuation stale-mark horizon N sessions`. `History policy:` in `print()` and `History Policy` in `summary()` |
| `#contract-promotion-candidate-evidence` (1055-1084) | Sweep and review print rules (Cut 58 F17 column priority: candidate ID, status, Sharpe and total return, then three settings, then drawdown and trades) |
| `#contract-public-name-shapes` (40-43) | S3 method registrations are dispatch naming |

Tests that assert on these prints (`tests/testthat/`). "Exact" means the
test compares a whole line or an anchored pattern. "Content" means it
checks that a substring is present or absent.

| Print | Exact | Content |
| --- | --- | --- |
| Explanation | `test-result-reads-and-explanations.R:184` (header), `:186` (tally), `:187` (label row), `:189` (footer), `:193` (anchored single row), `:197`, `:211`, `:214` (selections), `:226-227` (width 50 and the hidden note) | `:183`, `:191`, `:225` (width bound); `:776-777` (offline after the file is renamed: under 20 lines, header word) |
| `print(bt)` | `test-completion-and-valuation-disclosure.R:222-228` (status value, route line evaluated), `:263-264`, `:288-292`; `test-result-reads-and-explanations.R:263-265` (`Period:`, `Closed Trades:` values); `test-plan-and-result-disclosure.R:97` (whole `Point in time:` line) | `test-completion-and-valuation-disclosure.R:230-234`, `:265-266` (order); `test-corporate-actions-and-valuation.R:123`, `:137`, `:167-170`, `:186-188`; `test-units-price-basis-and-universe.R:54-55`; `test-strategy-outputs.R:198-199`; `test-standard-metrics.R:98-104` |
| `summary(bt)` | `test-completion-and-valuation-disclosure.R:193-205`, `:211`, `:249`, `:254`; `:98-102` (`^Fill Timing:`, `^Timing Version:` anchored) | `:206-220`, `:255-258`; `test-corporate-actions-and-valuation.R:89-93`, `:306-337`, `:370`; `test-persistence-run-discovery.R:208-213`; `test-strategy-outputs.R:194-196`; `test-snapshot-off-session-bars.R:61`, `:80`; `test-result-reads-and-explanations.R:425`, `:462`, `:564-575` (offline reprint identical) |
| Focused prints | none | `test-result-reads-and-explanations.R:128` (stored rows unchanged); no test prints `what = "actions"` |
| Snapshot | `test-snapshot-point-in-time-facts.R:724` (`"Quarantined:  2"`, including the double space) | `test-snapshot-identity-and-verification.R:511` |
| Pulse context | none | `test-context-inspection.R:192` |

The repository has no `expect_snapshot()` or `_snaps/` files.

Dev harnesses that read these prints:
- `dev/audit/cut58/ws119/gallery_replay.R:108-111`. Its 20-line
  first-screen gate expects `"<n> decision(s)"` and the outcome text in
  the explanation.
- The `print(bt)` gate (`:95-101`) expects `Status: ...` and
  `Total Return: ...` text.

A redesign keeps those strings or updates the harness expectation, which
is dev-only.

## 5. Coordination

**Renders.**
- No committed render (`vignettes/*.md`) shows the full curated
  single-decision print today. The seven explanation captures are all
  column selections, which keep their current print:
  - `experiment-store.md:625`;
  - `missing-data-and-sessions.md:454`, `:571`, `:615`, `:642`;
  - `point-in-time-inputs.md:346`;
  - `survivorship-bias.md:1205`.
- No render prints `what = "actions"` or a snapshot.
- So the explanation, actions and snapshot changes need **no interim
  re-render**.
- WS12's accepted samples print the full single decision six times
  (`dd246512`): `buy` and `miss` in `quickstart.qmd`; `miss` in
  `metrics-and-accounting.qmd`; `miss`, `buy` and `again` in
  `experiment-store.qmd`. Those renders come only from WS12's
  frozen-product re-render.
- Land the print change before freeze, and let WS12's single re-render
  capture it.
- WS12's `miss |> as_tibble() |> select(quantity, target_before_risk,
  target_after_risk, resulting_position)` step may become unnecessary.
  That is WS12's call.
- `print(bt)` and summary changes would alter about 16 committed blocks:
  - `print(bt)` in `causal-history.md`, `custom-indicators.md`,
    `minimum-variance.md`, `missing-data-and-sessions.md`, `quickstart.md`,
    `research-workflow.md`, `survivorship-bias.md`, `sweeps.md` and
    `walk-forward.md`;
  - the summary in `corporate-action-cash.md`, `experiment-store.md`,
    `metric-contexts-and-conventions.md`, `strategy-authoring-tools.md`,
    `strategy-development.md` and `sweeps.md`.

  They would also have to ride the WS12 re-render.

**M1 open cuts.**

| Cut | Overlap |
| --- | --- |
| 63 (WS125, review candidate method) | `R/sweep-review.R` and review print limits. None if the review print is untouched |
| 64 (WS126, format and withheld metrics) | Withholds annualized return, volatility and Sharpe on committed, sweep, training and held-out results. This changes values and "withheld" text in the summary, sweep and walk-forward prints. It shares the standard-metrics and completion contract groups, and it edits `R/backtest-results.R`. The explanation print is unaffected (no metrics). A summary or `print(bt)` restyle would collide |
| 65 (WS127, exports) | Edits `R/backtest-results.R` result readers and ordering, shared with correctness B's time order (`dev/release/v0.3.0/README.md:248-252`). Again a reason to leave `print(bt)` and the summary alone |
| 69 and 70 (A, B) | B rewrites statements in `R/backtest-results.R`. The explanation print sits at `R/availability-results.R:929-1034`, away from the read path (758-915) that the C3 boundary map covers. Hunk-level only |

**WS11b Cut 68.**
- `wf$test_runs` has no print method. `print.ledgr_walk_forward_results`
  never prints it, so there is no print overlap.
- The walk-forward print shares `R/walk-forward.R` with WS122, WS123 and
  Cut 68. That is one more reason not to touch it.

**Campaign.** A print-only change does not alter timed paths, but it is a
product change. Land it before the definitive WS3/WS9 sittings, or have
WS3/WS9 confirm under their invalidation rules that it voids nothing.

## 6. Smallest viable grouping

One workstream with two tickets. Allocation is the maintainer's.

| Ticket | Scope | Production footprint | Tests |
| --- | --- | --- | --- |
| A. Explanation single and history | Single row: a short record layout (label and value lines, robust at 60 columns). It reads from left to right: holding before, requested, after risk, the attempt (time, outcome, reason) and the holding after. It notes the restriction, mark and completion state only when they are notable. History: the holding-before and requested columns, the same notable-state notes, and a decision on which eight rows lead. Drop the `23 columns` header and the structure-first footer wording, keeping one route to `tibble::as_tibble(x)`. Selections unchanged | `R/availability-results.R`, print method and `@return` prose. Net +40 to +70 lines on 106. Optionally one record-line helper in `R/display-text.R` (10-15 lines). `man/ledgr_run_explain.Rd` regenerated | Rework the exact pins at `test-result-reads-and-explanations.R:184-193` and `:221-227` in place. Add witnesses in the same topic case: risk-capped 100 to 30 to 30; a refusal with the holding unchanged; a restricted row; a frozen or expired mark; `INCOMPLETE` completion; 60 columns keeping requested and achieved; intraday times. About 40-60 test lines. Keep `:775-777` (offline) |
| B. Two print defects | `print.ledgr_corporate_action_summary` (focused actions) through the existing full printer. Snapshot date range formatted as dates or instants, and the two labels aligned | `R/corporate-action-results.R` (+5 to 8 with roxygen), `NAMESPACE` (+1), `R/snapshot.R` (+3 to 5). Man pages regenerated | `test-corporate-actions-and-valuation.R`: the focused print shows the section, never a list dump, returns invisibly and reads nothing. `test-snapshot-identity-and-verification.R`: the date text. Keep the spacing pin at `test-snapshot-point-in-time-facts.R:724` or update it deliberately. About 10-20 lines |

Not proposed:
- `print(bt)` and summary width, alignment and sizing-`NA` cleanup. Bring
  it in only if WS12's rendered gallery shows a material gain, and then as
  a separate ticket after Cuts 64 and 65 land. Its estimate is 80-150
  lines across 5 files, plus 8 test files with exact pins.
- Pulse-context wording.
- Any sweep or walk-forward change.
- Harmonizing number formats between the sweep (`+87.6%`) and
  `print(bt)` (`87.65%`). Both are settled Cut 58 behaviour.

Machinery to reuse, with nothing new built:
- **Rendered evidence:** this probe (`presentation_feasibility/probe.R`)
  as the before capture, rerun on the candidate library for the after
  capture. It is also an input to WS12's gallery.
- **Changed-display dispositions and the 20-line first-screen gate:**
  `dev/audit/cut58/ws119/gallery_replay.R` with
  `dev/audit/ws11a/round3/capture.R`. Update the explanation expectation
  if the header changes.
- **No extra reads:** `dev/audit/cut58/ws119/read_boundary.R` for
  `print(bt)` and the focused reads, plus the existing offline witnesses
  (`test-result-reads-and-explanations.R:564-575`, `:775-777`).
- **Values unchanged:** the `dev/audit/cut58/ws117/values_check.R`
  pattern.
- **Qualification:**
  - topic files with debug on while editing;
  - the whole suite once at close;
  - `R CMD check`, because man pages and NAMESPACE change;
  - `tools/debug-comparison.R`. It is not strictly required for
    print-only code, but it is cheap in the closing round.
