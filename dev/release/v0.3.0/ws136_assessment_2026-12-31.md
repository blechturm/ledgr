# WS136 console displays: assessment of packages A, B and C

Release lead, 2026-12-31. Answers the maintainer's thirty-fifth message.
Read against `qual/c65-ws136` at `bc6e57f19` (WS136 at `4582198da`).
Nothing is implemented. WS12's wording is still to come (section 6).

## 1. Recommendation

Implement **A, B and C1 in v0.3.0, as one change with one review and one
qualification**. Leave C2, the new focused view, to v0.3.1.

- Almost everything asked for is already computed. No metric, admissibility
  rule, stored record or fold code changes.
- The cost is mostly tests: they compare whole printed blocks, on purpose.
  Doing A alone and C later would rewrite the same blocks twice.
- Expected delay to the final candidate: about one day (section 5).

## 2. What each package needs

| | A. Presentation, focused completion | B. Overview | C1. Summary restructured | C2. New focused view |
| --- | --- | --- | --- | --- |
| Presentation only | All, except the run ID | Grouping, wording, moved lines | Grouping, moved sections | |
| New data | The completion value gains `run_id`; today it does not know its own run | `initial_equity`: the overview's query already reads it and drops it. Annualized return and Sharpe: one read of the run's equity rows through the existing kernels | The summary value gains one component: opening cash, initial equity, final equity | `summary(bt, what = "execution")`: clock, fill timing, quantity step, schedule, calendar. All already sit in `summary(bt)` |
| Public interface | One added field | None | One added component | **New selector value** |
| Cost at run time | None | About 0.07 s on a 0.45 s print (5,000 pulses, 20 instruments, 9,997 fills; shared host, planning figure). Dropping the sizing, schedule and calendar lines also drops reads; not measured | One small read | None |
| Production lines | 60 to 90 | 40 to 60 | 80 to 130 | 40 to 60 |

The line counts are my estimates.

## 3. Facts that shape the design

1. **Initial equity.** Total return is final equity divided by equity at the
   first valued pulse, minus one. That first value is the right "Initial
   Equity". In the confusing capture it is $120: $100 cash and $20 of
   securities. Show `Opening Cash` as an extra line only where it differs
   from initial equity, so the usual case stays short and nothing is lost.
2. **`Valued` is accurate in every case.** The recorded achieved window
   runs from the first pulse to the last fully valued pulse by construction.
   If nothing was valued both ends are missing; the display then says "No
   portfolio valuation was possible." instead of a table row.
3. **"Valuation stopped" is not true for every stop.** A run also stops for
   a missing risk mark, a refused corporate action or a failed
   affordability reconciliation. The line must depend on the reason code,
   with a neutral "Stopped" as the fallback. The stop time is already
   recorded for valuation and risk stops. For the reconciliation stop the
   completion record has none, and the display must say so.
4. **Without completion evidence**, today's summary still shows annualized
   figures, because only an explicitly incomplete run withholds them. The
   overview would show the same under that rule. It prints "Coverage of the
   requested period cannot be verified." above them. I propose no rule change.
5. **Some lines leaving the overview are contracted disclosures.** The
   mockup drops the valuation state and the `Point in time` entry. I would
   move the routine cases (`CURRENT`, declared horizons, no assumed facts)
   and keep one warning line each for `STALE` or `FROZEN` marks and for
   facts whose knowledge time was assumed. Those are material limits.
6. **An inconsistent calendar** raises a warning in `summary(bt)`. If the
   overview shows Sharpe, it must raise the same warning.
7. The one-line assumption warning stays ahead of any return.

## 4. Where displaced details go

| Leaves the summary | Existing route | Complete there today? |
| --- | --- | --- |
| Completion evidence | `summary(bt, what = "completion")` | Yes |
| Valuation, history policy | `what = "valuation"` | Yes, same function |
| Corporate-action record | `what = "actions"` | Yes, same function. When facts were refused, both counts also stay visible in the overview and summary |
| Sizing evidence | `what = "sizing"` | Yes, same function |
| Fill timing, timing version, schedule | `ledgr_run_info()` | Yes |
| Execution clock, quantity-step policy | only as fields of `summary(bt)` | **No printed route: the C2 gap** |
| Warmup, off-session bars | stay as warnings when present | |

C1 therefore keeps a two-line `Execution` block in the summary (clock,
quantity steps) until C2 exists. The run-info print does not change.

## 5. Contracts, tests, evidence, time

**Contracts to amend** (exact text comes with the change):
- the summary's lead rule of at most eight lines, and its order (C1);
- what `print(bt)` shows: valuation, point-in-time and refusal-count lines (B);
- "disclose the count once when available, including zero" for cash
  refusals. Zero becomes silent; unavailable stays explicit (A, B, C1);
- the field lists of the completion and summary values (A, C1);
- the "stop reason appears once, in the status line" rule (A, B, C1).

**Test expectations to approve.** All are printed text; no economic
assertion changes.
- `test-completion-and-valuation-disclosure.R`: eight tests that compare
  overview, summary or focused completion (lines 176, 475, 759, 770, 793,
  987, 1027, 1213).
- `test-plan-and-result-disclosure.R`: three groups (137, 232, 261).
- `test-result-reads-and-explanations.R`: one overview block (513).
- `test-persistence-completion-evidence.R`: one line pair (108).
- `test-standard-metrics.R`: the calendar label (100).
- The Cut 72 acceptance line that kept the summary's completion section
  verbatim (decision D2, option b) is superseded for the summary only.

New witnesses: initial equity with an opening position; a stop of each
kind; no valuation; zero against unavailable; the two new overview figures
equal to `ledgr_compute_metrics()`; everything at 48, 80 and 120 columns,
live and reopened, offline.

**Earlier evidence.** q12 stays valid for Cut 65, which is merged without
WS136. For WS136 a new combined qualification is needed. The fold is not
touched, so no calibration or gate record is affected. The campaign's
summary reads run after this change, on the final candidate.

**Effort and path.** The first WS136 round took 6.5 hours from commit to
final pass, with three correction rounds. My estimate now:

| Step | A + B | A + B + C1 |
| --- | --- | --- |
| Implementation and tests (Codex Sol) | 2 to 3 h | 3 to 5 h |
| Independent review, one correction round | 2 to 3 h | 2 to 4 h |
| Render and visual acceptance | 1 h plus your time | 1 h plus your time |
| Combined qualification, both platforms | about 2 h, unattended | the same |

The lint cleanup touches the same files and waits for WS136 anyway; both
share the one qualification.

| Forecast | Before | With A + B + C1, decided today |
| --- | --- | --- |
| Final candidate fixed | Jan 1 | Jan 2 |
| Night 1 / night 2 / reserve | Jan 3 / 4 / 5 | Jan 4 / 5 / 6; Jan 3 only if everything passes first time |
| Freeze, expected | Jan 7 to 8 | Jan 8 to 9 |
| Publication, expected | Jan 14 to 16 | Jan 15 to 17 |

**Alternative that keeps January 3.** Night 1 times no console display.
It could run on a candidate without WS136, and the maintainer would decide
afterwards whether its records apply to the tree with the new displays.
That spares a day but adds one applicability decision per record. Keep it
as the fallback if this change slips past January 2.

## 6. Open, and who settles it

- WS12: wording per stop reason and evidence state, and whether the routes
  in section 4 are where a reader would look.
- Maintainer: the scope (A, B, C1), C2, and the test changes in section 5.
  The exact before-and-after texts come with the review, before merge.
