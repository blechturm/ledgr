# Cut 67 proposal · scope the by-ID promotion reader to its experiment

Role: record
Status: draft
Authority: Proposal for maintainer approval. Identifiers proposed in the
[reservation handoff](reservation_handoff.md) (WS129, LDG-3454); only
tickets.yml can register the cut. Accepted scope:
[maintainer acceptance](../maintainer_acceptance.md) §1 P1.

Prepared now; implementation follows integrated Cut 62. Cut 62 LDG-3445
changes the [compact projection](../../../../R/promotion-context.R#L226-L247)
in the same file. Build on its accepted integration and keep its compact
record. Independently reviewable from Cut 68.

## LDG-3454 · P1 · resolve the run before reading its audit

Exception: correctness. [`ledgr_run_promotion_context()`](../../../../R/promotion-context.R#L416)
calls [`ledgr_fetch_promotion_context()`](../../../../R/promotion-context.R#L428)
with no run lookup. An unknown ID returns `NULL`, the same as a direct run,
and an ID from another snapshot in the same store file returns that run's
audit ([five-case table](../promotion_context/README.md),
[challenge control](../challenge/promotion-scope.csv)).

- Before reading the audit, resolve the run in the experiment's snapshot
  with the existing run-store row lookup, archived runs included. Refuse
  unknown, foreign-snapshot and orphaned IDs with `ledgr_run_not_found`.
  Keep the selective audit read; no full run verification.
- Keep existing malformed and incompatible audit refusals for valid owners.
  Keep committed runs after a failed audit write, with no backfill or
  marker. Keep compact audit encoding, retry equality and identity
  semantics.
- Correct the meaning of `NULL` in the help of all three readers:
  - `ledgr_promotion_context()`
  - `ledgr_run_promotion_context()`
  - `ledgr_run_info()$promotion_context`

  The new text: `NULL` means no promotion audit is stored. It cannot
  establish a direct run, because a failed audit write also leaves `NULL`.

Witnesses: extend [test-promotion-commit-and-audit.R](../../../../tests/testthat/test-promotion-commit-and-audit.R).
- **Unchanged cases:** direct run; promoted; audit write failed.
- **Newly refused:** unknown, foreign-snapshot and orphaned IDs.
- **Existing refusals kept:** malformed and incompatible audits for a valid owner.
- **Planted fault:** remove the scoped lookup.
- **Replay:** [probe.R](../promotion_context/probe.R) and
  [promotion-scope.R](../challenge/promotion-scope.R).
- **Retry equality:** repeat the cross-build and retry equality checks of
  Cut 62 on the same promotion. The audit and its first timestamp must stay
  equal through all three readers.

## Verification and release boundary

- **Contract:** one sentence in [promotion commit](../../../../inst/design/contracts.md#contract-promotion-commit).
- **NEWS:** one line.
- **Identity:** no change to snapshot, run configuration or store format.
- **Release impact:** a new refusal for invalid IDs and help wording.
- **Close review:** one independent Type 1 close.
- **Evidence:** installed red/green, targeted topics with debug on, and the
  full debug suite and debug comparison in the final round.
- **Revalidation:** after Cut 63 and Cut 64
  ([m1_revalidation](../m1_revalidation.md)).
