# Cut 66 proposal · honest history frames and informative sweep previews

Role: record
Status: draft
Authority: Proposal for maintainer approval. Identifiers proposed in the
[reservation handoff](reservation_handoff.md) (WS128, LDG-3452–3453); only
tickets.yml can register the cut. Accepted scope:
[maintainer acceptance](../maintainer_acceptance.md) §1 P3 and P2, from the
[implementation proposal](../implementation_proposal.md).

Base: release `4168ab82` (product identical to Cut 58 `e062efe0`). One cut,
one workstream, two tickets. No dependency on M1. P3 touches no M1 file.
P2 shares `R/sweep.R` and `R/sweep-review.R` with Cut 62 (LDG-3445/3446),
in different functions. Coordinate with the M1 planning owner before
P2 implementation starts, and rebase onto Cut 62 if it lands first.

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
- Preserve intact-frame output, valid long reordering, supported appended
  columns and every non-print reader.
- Structural validity is the whole promise. A same-shape `bind_rows()` of
  two bar fields can pass, the wide layout has no row source, and in-place
  cell edits keep the header. Help says so.
- Measure print and check cost on large representative frames (wide and
  long, many instruments by many bars). If the full axis scan is materially
  expensive, return the measured trade-off and the narrowest safe
  alternative. Never keep a misleading header to save print time.
- No dplyr methods, reconstruction, dependency or S3 redesign.

Witnesses: extend [test-context-pulse-data.R](../../../../tests/testthat/test-context-pulse-data.R),
which holds the history readers.
- **The original defects:** the four failing verbs, one stale verb per
  layout, intact frames, valid long reorder, appended column, a
  partial-match base rename, non-numeric replacement, and the long
  `rename(value)` refusal.
- **Planted faults:** a presence-only print check; removing the value and
  exact-name checks.
- **Replay:** [prototype.R](../history_print/prototype.R) and
  [presentation.R](../challenge/presentation.R).

## LDG-3453 · P2 · varying settings first in bounded previews

Exception: material obstacle to task 5. At 80 columns a constant setting
can take a column while a varying one is hidden, so rows with different
returns look identical ([W8](../workflows/README.md), [challenge](../challenge/display.csv)).

- In [`ledgr_sweep_print_prefer()`](../../../../R/display-text.R#L238),
  judge variation on the printed preview rows of the already-projected
  values. Pass those values from the two call sites,
  [sweep](../../../../R/sweep.R#L1033) and [review](../../../../R/sweep-review.R#L132),
  with minimal call-site change.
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
- **Displays:** 80 and 120 columns, for both sweep and review.
- **Setting patterns:** constant only; several varying; missing values;
  ties; a truncated preview; different declared orders.
- **Value types:** numeric, character, date and structured settings.
- **Planted fault:** revert to declaration order.

## Verification and release boundary

- **Contracts:** narrow amendments of the history-frame presentation rule
  and the Cut 58 sweep printing sentence, plus help.
- **NEWS:** two lines.
- **Identity:** no change to snapshot, run configuration or store format.
- **Release impact:** console output only.
- **Close review:** one independent Type 1 close after both tickets.
- **Evidence:** installed red/green on the witnesses, targeted topics with
  debug on, and package build and check. The full debug suite and debug
  comparison run once in the final round
  ([suite rules](../../../../tests/README.md#running-the-suite)).
- **Escalation:** a design concern returns NEEDS_TYPE_2.
- **Revalidation:** repeat the P2 witnesses after Cut 62 and Cut 63 review
  changes ([m1_revalidation](../m1_revalidation.md)).
