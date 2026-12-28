# WS11b reservation handoff (for M1 and WS3/WS9)

Role: record
Status: proposed by the maintainer 2026-12-28; collision check below.
Reservations do not register work. Only tickets.yml sequences a cut.

| Cut | Workstream | Ticket | Responsibility | Dependency |
| --- | --- | --- | --- | --- |
| 66 | WS128 | LDG-3452 | P3 history-frame integrity and presentation | None |
| 66 | WS128 | LDG-3453 | P2 bounded sweep and review presentation | Coordinate `R/sweep.R`, `R/sweep-review.R` with Cut 62 |
| 67 | WS129 | LDG-3454 | P1 scoped promotion-context reader | After integrated Cut 62 |
| 68 | WS130 | LDG-3455 | P5 fold-aligned walk-forward result and reader validation | After integrated Cut 61 |

P4 stays with WS12. Cuts 67 and 68 stay independently reviewable.
Cut numbers impose no execution dependency between independently prepared
work.

## Collision check (2026-12-28 live GitHub heads)

No live branch hash or active packet register holds a competing reservation
or registration for Cuts 66–68, WS128–130 or LDG-3452–3455.
[Reservation evidence](review_evidence/reservations.txt).

| Ref | Tip | Registers through | Notes |
| --- | --- | --- | --- |
| Release | `4168ab82` | Cut 58 | — |
| M1 planning | `096da92d` | Cut 62, WS124, LDG-3446 | Acknowledges these WS11b reservations |
| Integration and the Cut 61/62 proposal refs | `346216d7`, `f9aa2f1e`, `fc668128` | Cut 60 | — |
| WS3/WS9 | `173cff96` | — | Acknowledges the reservations; keeps its work outside the range |
| WS11b | `07836003` | — | Carries the proposal |

Recheck before registration, and keep M1's range through Cut 65, WS127 and
LDG-3451.

M1 keeps Cuts 61–65, WS122–127 and LDG-3443–3451
([M1 handoff](https://github.com/blechturm/ledgr/blob/fc668128/dev/audit/m1/ws11b-handoff.md)).
Recheck both planning tips before registration.

## Shared surfaces

| File | WS11b | M1 |
| --- | --- | --- |
| `R/history-frame.R` | Cut 66 P3 | None |
| `R/display-text.R` | Cut 66 P2 | None identified |
| `R/sweep.R`, `R/sweep-review.R` | Cut 66 P2 call sites only | Cut 62 LDG-3445/3446 |
| `R/promotion-context.R`, `R/run-store.R` and generated help | P1 scoped reader and three help entries | Cut 62 owns admission and compact projection. Cut 61 WS123 owns verified run opening, in a different `R/run-store.R` hunk. |
| `R/walk-forward.R` | P5 exposed result assembly | Cut 61 WS122 owns admission, unwind and publication. |
| `R/walk-forward-inspection.R` | P5 reopened view and recorded-prefix validation | Cut 62 owns the single-test row and linked evidence handoff. Coordinate reader hunks with M1. |
| Candidate-evidence, selection-status, promotion, fold lifecycle, native selection and current-format tests, plus shared fixtures, help and contracts | P1/P2/P5 witnesses and affected callers | Coordinate actual WS122/WS123/WS124 hunks. Preserve terminal evidence in print fixtures and the existing M1 retry, reopen, publication and promotion checks. |
