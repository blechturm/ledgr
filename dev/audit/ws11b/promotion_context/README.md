# Promotion-context reader: unknown runs read as "no audit"

**Classification:** confirmed correctness defect; candidate v0.3.0 repair
under the scope-freeze exception (maintainer decision, 2026-12-28).
**Owner:** WS11b proposal; M1 notified of the overlap in
`R/promotion-context.R` (no M1 branch changes that file at the time of
writing). **M1 status:** new; revalidate after M1 integration (Cut 62
preserves promotion audit equality and touches promotion admission).
No implementation is authorized.

Found independently by the navigation (C4-1) and surfaces (H1) agents;
reproduced here on the Cut 58 baseline with [probe.R](probe.R)
([probe.csv](probe.csv)).

## Five persisted states through the three public readers

| Case | `ledgr_promotion_context(bt)` | `ledgr_run_promotion_context(exp, id)` | `ledgr_run_info(snapshot, id)$promotion_context` |
| --- | --- | --- | --- |
| 1 Existing direct run | `NULL` | `NULL` | `NULL` |
| 2 Existing promoted run, audit stored | record | record | record |
| 3 Existing promoted run, audit write failed (`ledgr_promote()` warned `ledgr_promotion_context_write_failed`) | `NULL` | `NULL` | `NULL` |
| 4 Nonexistent run ID | (no handle) | **`NULL`** | `ledgr_run_not_found` |
| 5a Run of another snapshot in the same store file | (no handle) | **that run's record** | `ledgr_run_not_found` |
| 5b Audit row with a non-current version | `ledgr_invalid_store` | `ledgr_invalid_store` | `ledgr_invalid_store` |
| 5c Orphan audit row (no run row) | (no handle) | `ledgr_parameter_evidence_invalid` | `ledgr_run_not_found` |

Cases 1 and 3 leave no persisted difference: every `ledgr_run_info()` field
other than IDs, times and paths is identical. The contract permits case 3
(`contracts.md#contract-promotion-commit`: "If the promotion-context write
fails, ledgr warns and returns the committed run; it must not roll back a
successful run"; "Never backfill an audit after a failed write"), and the
accepted native-fields RFC says "No stored audit gives `NULL`". So `NULL`
can legitimately mean only **no stored promotion audit**: a direct run or a
promotion whose audit write failed. It cannot establish that a run was
direct.

## Defect

1. `ledgr_run_promotion_context(exp, id)` reads the audit table by run ID
   without first resolving the run (`R/promotion-context.R`,
   `ledgr_run_promotion_context()` → `ledgr_fetch_promotion_context()`).
   A mistyped or foreign ID returns `NULL` (case 4), which the help calls a
   direct run; the selection history is misstated silently. The two other
   readers cannot reach this state (the handle reader needs an existing run;
   `ledgr_run_info()` refuses first).
2. The same reader is not scoped to the experiment's snapshot: it returns
   the audit of a run that belongs to another snapshot in the same store
   file (case 5a), where `ledgr_run_info()` refuses. The experiment is used
   only as a locator of the store file.
3. All three help pages say "`NULL` for direct runs" (`R/promotion-context.R`
   `@return` twice; `ledgr_run_info` "`promotion_context` for runs created
   with `ledgr_promote()`"), which overclaims given case 3.

## Smallest consistent repair (proposal)

- In `ledgr_run_promotion_context()`, resolve the run in the experiment's
  snapshot with the existing run-store lookup that `ledgr_run_info()` uses
  (`ledgr_run_store_fetch(con, include_archived = TRUE, run_id = id,
  snapshot_id = <experiment snapshot id>)`) and refuse with the existing
  `ledgr_run_not_found` before reading the audit. No new condition class,
  persistence requirement or public function.
- Help, all three readers: "`NULL` when no promotion audit is stored: a
  direct run, or a promotion whose audit write failed (`ledgr_promote()`
  then warned with `ledgr_promotion_context_write_failed`)."
- Witness (topic file `test-promotion-commit-and-audit.R`): cases 4 and 5a
  refuse with `ledgr_run_not_found`; cases 1–3 unchanged; planted fault =
  remove the lookup.
- Affected contract: `contract-promotion-commit` gains one sentence on the
  by-ID reader's refusal and on what `NULL` means. Review: Type 1.

**Rejected alternatives.** A new "audit write failed" marker would add a
persistence requirement and contradict "never backfill" (rejected as
outside the freeze). Retiring `ledgr_run_promotion_context()` (the surfaces
agent's H1 recommendation; `ledgr_run_info(snapshot, id)$promotion_context`
is an equivalent, snapshot-scoped replacement) removes a public export
before CRAN under C9's export decision, not under the freeze; it stays a
v0.3.1/pre-CRAN option and does not replace the v0.3.0 repair.

## Revalidate after M1

After Cut 62 (promotion audit equality, stricter admission) and Cut 63
(`ledgr_candidate(review, which)`), rerun [probe.R](probe.R) on the
integrated tree: cases 1–5 must hold with the repair, and a promoted run
from a review extraction must read the same record through all three
readers.
