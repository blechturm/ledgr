# Terminal evidence and residual checks

## Durable bar-native P3 stop · confirmed reader gap

Run `Rscript --vanilla dev/audit/m1/reopen.R --ordinary`. Omit --ordinary
for the exact arithmetic shape in tests/testthat/test-fold-core.R:422-438.
Add --require-reopen for the failing witness. Both use literal quantities,
three identical daily observations per instrument and zero costs.

Sell 1,000,001 A at 50.01 and buy 1,000,000 B at 150.01 with 99,999,949.99
cash. The math balances. In binary floating point the priority scan ends
at zero and cash plus the summed effects gives -1.490116e-08. The original
extreme case yields 2 and 4 respectively. Both exceed the comparison
tolerance. R/fold-loop.R:571-584 returns the contracted normal P3 stop,
one valued pulse, no accepted trade. Live completion is INCOMPLETE with
affordability_reconciliation_failed. Same-ID invocation matches after
close. Opening the verified store and calling ledgr_run_open fails with
ledgr_run_terminal_evidence_invalid even though run_info still reports
INCOMPLETE. The spike matched this on a copied database too. P1 and P2
declared-session controls reopened.

R/run-store.R:1083-1096 advertises terminal runs and a verified calendar.
At 1189-1199 it rejects inactive availability before proving the source,
then assumes a declared-session calendar. R/availability-provider.R:5-7
reads a declaration flag. A bar-native P3 stop remains possible.
[Fold evidence](../../../inst/design/contracts.md#contract-persistence-fold-evidence)
and [fold counting](../../../inst/design/contracts.md#contract-execution-fold-core)
recognize this stop. [Run lifecycle](../../../inst/design/contracts.md#contract-persistence-run-lifecycle)
requires exact INCOMPLETE repeat and reopen validation but retains the
availability qualifier at lines 2286-2293, also see 2084-2093. This is a
real handoff failure with conflicting scope language. It neither loses
the stored prefix nor silently produces different economics.

**Decision needed.** Confirm all legitimate stopped prefixes are readable.
Use the full RFC route to reconcile the public evidence boundary. Reuse
the bound calendar construction in R/derived-state.R:56-68, including final
execution, and retain source proof and completion/finalized checks in
run-store.R:1195-1215. Merely deleting the refusal still assumes sessions.
Keep one fold. Extend test-persistence-completion-evidence.R:60-88 with the
bar-native case, copied store, missing stop, wrong pulse, bad prefix and
source tampering. Require read-only operation and no callback. Repeat on
a split store and through WS11a completion. Preserve P1/P2 and zero-valued
prefix behavior. The existing arithmetic witness inspects live output only.

## Tolerances, retries and complexity

Run `Rscript --vanilla dev/audit/m1/defensive.R`.

* [Affordability](../../../inst/design/contracts.md#contract-availability-affordability)
  uses R/availability-economics.R:1 and fold-plan.R:67-96 for the absolute
  1e-8 admission floor. P3 and P5 compare recorded to planned cash via
  fold-loop.R:19-36,573,729 using the scalar all.equal rule with that
  tolerance, relative away from zero. All 88 finite edge comparisons
  agreed with canonical R. P3 normal stop and P5 exception are different
  refusals (test-fold-core.R:422-455). No reason to widen the tolerance.
  Action detection at 225,549 uses sqrt(machine epsilon) in quantity units.
  [Lots](../../../inst/design/contracts.md#contract-execution-fills-and-lots)
  use scale-dependent epsilon and an accumulation bound
  (R/lot-accounting.R:288,424-438). A global tolerance would conflate
  different units and change behavior. No general numerical proof claimed.
* [Store connections](../../../inst/design/contracts.md#contract-persistence-connections)
  and [format](../../../inst/design/contracts.md#contract-persistence-current-format).
  R/public-api.R:10-40,64-83 retries connection failure only, cleans failed
  drivers and limits the join fallback to named settings. One injected
  failure succeeded on attempt two. Persistent injected failure returned
  the third error at a three-attempt cap. A markerless real DuckDB file
  refused with ledgr_store_rebuild_required. R/store-gate.R:230-266 puts
  missing-path refusal before connect and marker validation after it.
  The default 50 attempts each collect garbage and sleep 50 ms on failure,
  including the final one. Up to 2.5 seconds of requested sleep plus GC and
  driver time. No such sleep on first success. No lock contention or field
  frequency measured. Retain ownership, joins, compression and checkpoint
  rules. If WS9a sees material failed-open cost, isolate permanent driver
  errors and final sleep with lock recovery, caller-driver and malformed
  store controls before changing policy. No fallback reader.
* The large envelope makes effects hard to review, witnessed by missing
  header entries and the unused commitment counter in [ownership](ownership.md).
  The large registration/attempt function separates failure windows, not
  just setup. Removing its second transaction risks orphan opening anchors.
  The concrete simplification candidates are in [lifecycle](lifecycle.md).
  The [seven shapes](../../../inst/design/manual/optimization_coding_style.qmd)
  point to repeated setup and expansion before filtering. The sequential
  cash scan depends on the preceding acceptance. Typed records and batching
  already address per-row frames and repeated scans. No evidence that
  splitting functions or changing the state carrier helps.
* Credit the accepted [plain suite](../../../inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md)
  and WS14a subtraction (macro_plan.md:2956-2982,4808). The 257-by-257
  staging test earns its size by actually crossing the batch boundary.
  The arithmetic test earns its neighboring refusal cases. Keep both.
  The actionable coverage gap is live-only P3 versus reopen, not test length.
  Extend the existing topic cases instead of copying this development
  harness into tests. No new fault campaign, skips or suite policy.
