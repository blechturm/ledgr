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
- **Unchanged cases,** through the public readers: a direct run, a
  promoted run, and an audit-insert failure that warns with
  `ledgr_promotion_context_write_failed` and leaves a readable committed
  DONE run.
- **Newly refused:** require `ledgr_run_not_found` for unknown,
  foreign-snapshot and orphaned IDs. Check the foreign run from its owning
  snapshot.
- **Planted fault:** remove the scoped lookup; those assertions must then
  fail.
- **Existing refusals kept:** the valid-owner incompatible-version and
  malformed-binding refusal classes.
- **Selectivity:** in a disposable store with an intact audit and
  independently damaged full-run evidence, require the scoped reader to
  return the same audit while `ledgr_run_info()` refuses.
- **Replay:** the original and challenge scope probes,
  [probe.R](../promotion_context/probe.R) and
  [promotion-scope.R](../challenge/promotion-scope.R), as baseline controls.
- **Retry equality:**
  - Repeat Cut 62's cross-build retry on a copy of the closed schema 136
    store.
  - Compare the original full compact audit, first timestamp, native
    members, binding and key with the post-retry record.
  - Require no repeated economic execution, and agreement through all three
    readers.
  - Keep the changed-audit refusal and ordinary sweep promotion as controls.
  - Repeat applicable comparisons on new same-format pairs after the format
    transition.

## Verification and release boundary

- **Contract:** one sentence in [promotion commit](../../../../inst/design/contracts.md#contract-promotion-commit).
- **NEWS:** one line.
- **Identity:** no change to snapshot, run configuration or store format.
- **Release impact:** a new refusal for invalid IDs and help wording.
- **Close review:** one independent Type 1 close.
- **Evidence:** installed red/green, targeted topics with debug on, and the
  full debug suite and debug comparison in the final round. Record package
  build and check evidence for this cut's candidate under the existing
  verification rules.
- **Revalidation:** after Cut 63 and Cut 64
  ([m1_revalidation](../m1_revalidation.md)). Use `m1_revalidation.md` as
  the starting inventory. Repeat this cut's affected witnesses after
  Cut 64's format transition, Cut 65's export changes and final M1
  integration. Record the integrated behavioural evidence before WS11b
  closure.
