# P3 · Bounded print fallback for history frames (prototype)

Maintainer disposition (2026-12-28): provisionally accept a bounded
presentation repair; investigate the smallest reliable fallback; keep strict
metadata-helper validation; include the raw error after renaming `value`.
Investigated by the orchestrator (Claude) as a local-function prototype
against the installed Cut 58 baseline; no product change.
[prototype.R](prototype.R) · [prototype.csv](prototype.csv) ·
[sample prints](prototype-prints.txt) · baseline matrix in
[workflows/evidence/history_verbs.csv](../workflows/evidence/history_verbs.csv).

## Cause

`print.ledgr_history()` checks only class and metadata presence
(`ledgr_history_require_result()`). dplyr `select()` and `mutate()` keep the
class but drop the `ledgr_history` attribute, so autoprint errors.
`head()`, `filter()`, `arrange()` (wide), `bind_rows()`, base `[` and
`rename()` (wide) keep the attribute, so print shows a header (instruments,
sessions, layout) that no longer describes the rows or columns.
Separately, the long-layout consistency check
(`ledgr_history_require_consistent()`) verifies timestamps and instruments
but not the `value` column, so after `rename(close = value)` the frame
passes and `ledgr_history_matrix()` fails with a raw `simpleError` when it
reads `x$value`.

## Proposal (two changes in `R/history-frame.R`)

1. `print.ledgr_history()`: print the rich header only when the frame passes
   the existing consistency check; otherwise print the frame as an ordinary
   table (first ten rows) with a two-line note that the result changed since
   it was read and that history metadata describes the original read. It
   never errors.
2. `ledgr_history_require_consistent()`: for the long layout, also require a
   numeric `value` column, refusing with the existing
   `ledgr_invalid_history_result`.

No new export, class, condition, dependency or dplyr method; metadata
helpers keep their strict refusals.

## Prototype result (20 layout × verb cases)

| Behaviour | Current | Proposed |
| --- | --- | --- |
| Print errors (`select`, `mutate`, both layouts) | 4 | 0 |
| Rich header over changed rows or columns (stale) | 12 | 0 |
| Rich header on frames still consistent (identity both layouts; long `arrange`, `left_join`) | 4 | 4 |
| Ordinary table with note | 0 | 16 |
| `ledgr_history_matrix()` raw `simpleError` (long `rename(value)`) | 1 | 0 (classed `ledgr_invalid_history_result`) |
| Other helper outcomes | — | unchanged |

**Limits.** Consistency is structural: a base assignment that changes cell
values in place keeps the rich header, as the help already states (the
metadata is provenance, not authentication). The consistency check is O(rows)
and runs only on print. Witnesses: extend the history topic file with the
four failing verbs, one stale-header verb per layout, an intact frame, and
the long `rename(value)` matrix refusal; planted faults restore the
presence-only print check and remove the `value` requirement.
Review: Type 1. WS12 teaches `as_tibble()` first regardless.
