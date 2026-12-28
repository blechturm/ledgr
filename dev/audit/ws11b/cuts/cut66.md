# Cut 66 proposal · honest history frames and informative sweep previews

Role: record
Status: draft
Authority: Proposal for maintainer approval. Identifiers proposed in the
[reservation handoff](reservation_handoff.md) (WS128, LDG-3452–3453); only
tickets.yml can register the cut. Accepted scope:
[maintainer acceptance](../maintainer_acceptance.md) §1 P3 and P2, from the
[implementation proposal](../implementation_proposal.md).

Base: release `4168ab82`. Prepare both tickets now in WS128. P3 has no
identified M1 production overlap. Coordinate P2's print hunks and shared
fixtures before implementation, and rebase on integrated Cut 62 if it lands
first. Cut 62 retains admission, population validation and promotion
evidence.

## LDG-3452 · P3 · history frames after ordinary transformations

Exceptions: material obstacle to research tasks 1–2; a stale header is a
misleading result. Today `select()`/`mutate()` break autoprint,
`filter()`/`head()`/`bind_rows()` keep a header that misdescribes the rows,
and a long `rename(value)` reaches [`ledgr_history_matrix_from_frame()`](../../../../R/history-frame.R#L1546)
as a raw `simpleError` ([prototype](../history_print/README.md),
[challenge](../challenge/history.csv)).

- [`print.ledgr_history()`](../../../../R/history-frame.R#L1812) prints
  the rich header only when the frame passes
  [`ledgr_history_require_consistent()`](../../../../R/history-frame.R#L1418).
  Otherwise it prints an ordinary bounded table, with a one-line note that
  the frame no longer matches its originating read. Run cheap shape
  prechecks before the axis and key scan. The rich header says it describes
  the originating read.
- The consistency check uses exact column-name and type checks and never
  `$` partial matching. The long layout requires a numeric `value` and
  checks `source` when present. Refusals stay `ledgr_invalid_history_result`.
  [`ledgr_history_require_result()`](../../../../R/history-frame.R#L1402)
  keeps strict metadata validation.
- Preserve intact reads and helper results, valid long reordering and
  supported appended long columns. For transformed frames the header labels
  the originating read. A same-shape mixture can pass when no row-level
  evidence distinguishes it, including wide frames without a source column.
  When long `source` is present, validate its type and agreement with the
  originating read. Structurally valid cell edits can retain the header.
  Explain those limits in help.
- Measure print and check cost on large representative frames (wide and
  long, many instruments by many bars). If the full axis scan is materially
  expensive, return the measured trade-off and the narrowest safe
  alternative. Never keep a misleading header to save print time.
- No dplyr methods, reconstruction, dependency or S3 redesign.

Witnesses: extend [test-context-pulse-data.R](../../../../tests/testthat/test-context-pulse-data.R),
which holds the history readers.
- **Print fallback.** Exercise `select()` and `mutate()` in both layouts,
  plus a metadata-retaining stale frame in each layout. Assert a bounded
  ordinary table without the rich header, and a classed refusal from strict
  helpers on invalid structure.
- **Controls.** Keep the intact, reordered long and appended long controls
  with the originating-read header and unchanged helper results.
- **Long-layout refusals.** Require `ledgr_invalid_history_result` on:
  - a long partial-match rename;
  - `rename(value)`;
  - non-numeric values;
  - an otherwise intact long frame with a changed source.
- **Planted faults.** The stale-frame case catches presence-only printing.
  The long malformed cases catch bypassing the exact-name, value and source
  checks.
- **Replay:** [prototype.R](../history_print/prototype.R) and
  [presentation.R](../challenge/presentation.R).

## LDG-3453 · P2 · varying settings first in bounded previews

Exception: material obstacle to task 5. At 80 columns a constant setting
can take a column while a varying one is hidden, so rows with different
returns look identical ([W8](../workflows/README.md), [challenge](../challenge/display.csv)).

- In [`ledgr_sweep_print_prefer()`](../../../../R/display-text.R#L238),
  use the setting columns already projected into the sweep display and the
  review's top display. Use the existing formatter's row selection and
  clipping at the actual print width. Keep changes minimal at the two call
  sites, [sweep](../../../../R/sweep.R#L1033) and
  [review](../../../../R/sweep-review.R#L132), and isolated to the
  presentation helpers.
  - Group order: varying settings first, then constant.
  - Within each group, keep the existing projection order.
  - Visible missingness counts as variation.
  - Settings that render identically after clipping count as constant.
  - Keep today's order when only one row prints, or when the variation lies
    entirely below the preview.
- No second full-population scan. Keep width and row budgets, clipping,
  candidate order, IDs, ranking, values, returned objects and determinism.
- Measure print cost on a large sweep.

Witnesses: extend [test-candidate-evidence.R](../../../../tests/testthat/test-candidate-evidence.R)
and [test-selection-status-and-eligibility.R](../../../../tests/testthat/test-selection-status-and-eligibility.R).
- **Hidden-setting case.** At 80 and 120 columns, exercise sweep and review
  with genuine terminal evidence. Use leading constants that hide a later
  varying setting at 80 columns, and assert visible preference or order at
  120.
- **Planted fault.** Revert preference to declaration order; the
  economic-grid assertions must then fail for both printers.
- **Setting patterns:**
  - multiple varying settings and distinct projection orders;
  - tied ranks;
  - visible missing versus present values;
  - raw strings that clip identically;
  - one printed row;
  - variation exclusively below the printed rows.
- **Value types:** numeric, character, Date and structured settings.
- **Preserved:** stable order within each group, unchanged return objects,
  and the existing budgets and disclosures.

## Verification and release boundary

- **Contracts:** narrow amendments of the history-frame presentation rule
  and the Cut 58 sweep printing sentence, plus help.
- **NEWS:** two lines.
- **Identity:** no change to snapshot, run configuration or store format.
- **Release impact:** history presentation, and classed refusals from
  history-frame helpers on invalid structure.
- **Close review:** one independent Type 1 close after both tickets.
- **Evidence:** installed red/green on the witnesses, targeted topics with
  debug on, and package build and check. The full debug suite and debug
  comparison run once in the final round
  ([suite rules](../../../../tests/README.md#running-the-suite)).
- **Escalation:** a design concern returns NEEDS_TYPE_2.
- **Revalidation:** repeat the P2 witnesses after Cut 62 and Cut 63 review
  changes ([m1_revalidation](../m1_revalidation.md)). Use
  `m1_revalidation.md` as the starting inventory. Repeat this cut's affected
  witnesses after Cut 64's format transition, Cut 65's export changes and
  final M1 integration. Record the integrated behavioural evidence before
  WS11b closure.
