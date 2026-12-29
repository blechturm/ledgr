# C3 focused Type 2 review · proof reuse and correctness referrals

**Section 3.5 — REVISE_SEED.** Keep one operation as the default outer limit
for new local reuse. It cannot establish stability and it would revoke two
existing forms of qualified reuse if applied literally to every proof.

**Correctness referrals — REVISE_SEED.** Proceed with separate investigations
now. Close C3 design only with both pre-freeze obligations recorded. Stage 6
names the owner and blocks release, but leaves the handoff and evidence of
closure underspecified. Neither production defect is closed.

I reviewed [v2 lines 176–189](rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md)
and [Stage 6 Q2, Q3, Q7–Q9 and A/B](rfc_persisted_data_execution_placement_v0_2_3_maintainer_decisions.md)
at `39398338`. R lines match release `4bbd890d`. I ran the
[installed probe, diff and gut](../../../dev/spikes/persisted_data_placement/review_3_5/probe_findings.md).
M1 references use `origin/plan/m1-v0.3.0` at `4d2089b1`. Its
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:12375–12403,14493–14509,29682–29726`
registers both cuts as open with pending work, superseding the earlier dependency
summary's reservation status. I read those requirements and the accepted
syntheses. I did not run pending M1 code.

## P1 · Strongest counterexample · One read, one transaction, two books

**Ran** review `probe.R:12–80`, `transaction.csv` and `controls.csv`.
`ledgr_results(book, "equity")` admitted Alpha. I used a trace hook to
schedule a peer connection's `SET default_collation='nocase'` just before the
equity SELECT. Same borrowed connection, same transaction ID, no row write,
attachment, recovery or product callback. **18 rows came back labelled
Alpha. Nine exactly matched alpha's separate book by timestamp and equity.**
The byte-keyed control kept nine. Removing byte equality from that control
broke only the interleaved case. With nocase already set on entry the call
instead refused `ledgr_run_not_found`. Reset restored nine.

**Read** `R/backtest-handle.R:200–219`, `R/snapshot-source.R:138–143` and
`R/backtest-results.R:1–12,1472–1482,1513–1517`. The first predicate admits
one run. The later predicate can match two and the result assigns the
requested ID to every row. The harness supplied the held connection and
transaction and simulated the schedule serially. It demonstrates the gap
even with a transaction. It does not measure a naturally occurring race.

**Revise** “writable gap” to include opportunities for a relevant input or
interpretation to change through *any* connection. Even a fresh entry check
cannot certify subsequent equality. A consistent read view can protect the
rows it covers from other commits. It does not freeze settings, external R
values or the reader's own writes. Autocommit statements need no explicit
gap in package code to observe different states. Require Q3 invariance
through use or demonstrable stability for the whole interval and classed
refusal before effects when unsupported. Rechecking after publication is late.

## P2 · Admission, proof lifetime and proof strength differ

**Ran** review `probe.R:82–129`, `diagnostics.csv` and `controls.csv`.
**Read** [snapshot identity](../contracts.md#contract-snapshot-identity-and-verification),
[execution trust](../contracts.md#contract-execution-snapshot-trust),
[open](../contracts.md#contract-snapshot-open-and-trust) and
[result reads](../contracts.md#contract-result-read-surfaces).

- Five diagnostic reads each checked one envelope and computed zero roots.
  Explicit `verify = TRUE` checked one envelope and computed one root.
  Keep the private process proof across eligible calls and connections.
  Recheck actual source key, ID, SEALED header, current rule, stored and
  applicable expected root before reliance. Only committed seal or complete
  verification establishes the entry. No unresolved or memory-store hit.
  Failed verification invalidates that store/ID even if the header is restored.
  Preserve forced opens
  and recovery (`R/snapshot-verification.R:3–42,119–166`,
  `R/snapshots-list.R:188–205`). Metadata and local durable results incur
  only their own contracted checks. A header proves no market rows.
- The second diagnostic call on the same handle skipped whole-run validation.
  This is a separate persisted-state proof. Coverage and summary are checked
  again. Its comparison includes both stores, file/WAL stats, root and
  process, and explicit transactions prevent hits
  (`R/diagnostic-decoder.R:78–126,553–615`, `R/backtest-handle.R:252–272`).
  Preserve the contract's *validity condition*. The comparison omits query
  settings. Under nocase the same handle skipped validation and reported BBB
  for all nine AAA calls. A fresh handle ran validation and **also** reported
  nine BBBs. Invalidating more often alone cannot fix A or B.

**Revise** “every public entry ... proves again” to require independent
admission under the owning rule. An existing longer-lived proof may discharge
only its exact obligation after its eligibility checks. Never extend that
lifetime by analogy. A handle, successful detector or earlier returned result
alone confers no authority.

## P3 · Who owns the check

**Read** [store gates](../contracts.md#contract-verification-store-and-codebase-gates),
`R/store-gate.R:129–201`, `R/snapshot.R:54–81,110–124,152–167`,
`R/snapshot-source.R:161–207`, `R/backtest-handle.R:165–249`,
`R/backtest-results.R:988–1009` and `R/fold-loop.R:441–461`.

- Gate every open, acceptance, borrow and attachment against the actual
  qualified catalogue. Format proves neither content nor run binding.
  Adjacent hold/register checks are a measurement lead only. If registration
  independently accepts a connection, it still owes the gate. Only a
  private continuation of that same checked acquisition could avoid a
  repeat, with stability and refusal order established. Eighteen calls
  establish no saving.
- A held overview can pass the same bound source to nested producers while
  valid. A separate or reentrant public call on that handle owns fresh
  admission. Held state and stack depth establish neither provenance nor
  continuity. An owned connection can join a shared instance. Borrowers
  leave caller resources intact. Gate a temporary read-only source separately,
  verify its recorded binding and release only owned aliases on every exit.
  No caller alias or local substitute. Inspection remains read-only.
  Reattachment starts a new binding even under the same name.
- On return from user code, including reentrant calls, re-establish affected
  mutable premises before the next dependent read or effect. Frozen prepared
  primitives remain usable. Validate returned targets without adding a
  database round trip per pulse. Keep the distinction between private
  helpers and transfer of control to a user.

## P4 · M1 requires both sharing and separation

**Read** M1 `dev/audit/m1/cut62.md:15–71,74–105,146–153`, performance
admissibility synthesis §2, [candidate evidence](../contracts.md#contract-promotion-candidate-evidence)
and [promotion](../contracts.md#contract-promotion-commit).

- LDG-3446 requires mask reuse. Filtering calls a separately callable panel
  (`R/sweep-filter.R:165–182`, `R/sweep-retention.R:413–440`). A detached
  population may have **no connection**. Validate all members before
  exclusion. Pass the mask and original coordinates explicitly with that
  exact ordered view to a private consumer. Preserve panel alignment, source
  checks and original lattice adjacency. A direct panel request validates
  independently. Reorder, join or projection cannot inherit a positional
  proof merely by retaining a class. No second full traversal or hidden flag.
- LDG-3445 requires independent extraction and promotion even on equal
  retries. Between them an alternative's error or completion can disappear
  while the selected row stays identical. At each boundary check every
  supplied member's typed status, completion and errors, the selected
  position, row, candidate, pair and draw evidence. Only error-free complete
  DONE qualifies for promotion. A valid FAILED sweep row permits explicit
  diagnostic extraction only. Membership checks for review do not imply
  promotion's pair and draw checks. A verified
  walk-forward test still supplies its actual error fields to ordinary
  extraction. Refuse before registration, execution or audit mutation.
  See `R/sweep.R:518–566,828–881`, `R/promotion-members.R:14–54` and
  `R/walk-forward-inspection.R:301–341` for current seams.

**Read** M1 `dev/audit/m1/cut61.md:16–52,58–88`, incomplete reopen synthesis
§§1–2, [folds](../contracts.md#contract-execution-walk-forward-folds),
[lifecycle](../contracts.md#contract-persistence-run-lifecycle) and
[reconstruction](../contracts.md#contract-result-reconstruction).

- LDG-3443 keeps one status lookup for routing. DONE/INCOMPLETE still need
  terminal admission. Equal roots under different snapshot IDs cannot
  rebind. On lookup/open refusal propagate the original condition, release earlier handles,
  preserve all five session tables and native grid owners/nodes. No rerun or
  FAILED publication. Genuine fresh failure retains its own path
  (`R/walk-forward.R:814–840,1276–1309`). Close WS122 before WS123.
- LDG-3444 shares calendar derivation **after** each caller proves its own
  recorded source. Keep lightweight DONE. INCOMPLETE needs the full declared
  provider or sealed complete-universe bar clock, registered bounds and
  execution-only continuation, then exact completion, gapless prefix and
  stop checks, including zero valuations. Surviving equity cannot prove its
  own calendar. Open performs no repair or replay
  (`R/run-store.R:1130–1234`, `R/derived-state.R:49–90`).
- Interrupted publication has stronger authority requirements. Explicit
  reconstruction refuses an active or aborted caller transaction before
  markers. Preliminary binding outside the owned transaction and live retry
  routing cannot authorize writes. Inside, recheck stores, run/config and
  source, force the full root, verify committed evidence and rebuild before
  atomic repair/publication. Preserve rollback, refusal effects and no
  strategy replay (`R/public-api.R:220–236`, `R/backtest-runner.R:390–398`,
  `R/derived-state.R:22–46,69–117`). A live source refusal can mark a
  matching unfinished attempt FAILED. Refusal inside publication or
  store-only reconstruction writes nothing.

## Suggested replacement for §3.5

> One operation is a caller request and its private continuations through
> cleanup. Each independent entry owns its contracted admissions and refusals.
> Retain explicitly contracted proof lifetimes, eligibility checks,
> invalidation and forced verification. For any new reuse, pass validated
> inputs privately within one operation, only for the same property, exact
> subject, ordered scope and rule, while every dependency remains stable
> through use. For live store evidence require the same admitted connection,
> qualified binding and consistent view. Show why relevant writes or changes
> in visibility, settings or interpretation cannot affect the result.
>
> At a new entry or reentry, callback return, writable gap, transaction or
> connection change, attachment change, failure or recovery, discard affected
> local authority and meet the receiving boundary's checks before reliance.
> Preserve independent extraction, promotion, terminal admission and
> publication checks. Share immutable values and derivation code without
> transferring authority. If stability is unproved, retain the checks and
> refuse where consistency cannot be established. A failed proof ends the
> attempt under its own refusal rule. No retry by another route. Apply
> §3.4 to savings.

## R1 · Q2 and Q3 need a joint witness and one explicit disposition

**Read** Stage 3 F1/F2 and their review, Stage 6 lines 41–83 and 150–160,
[point-in-time facts](../contracts.md#contract-snapshot-point-in-time-facts),
[provider order](../contracts.md#contract-availability-provider-and-timing)
and [fold evidence](../contracts.md#contract-persistence-fold-evidence).
**Ran** P2. `R/availability-provider.R:73–85` and
`R/availability-provider-prepared.R:54–75` order declarations. The trace
check and hold producer share a rank (`R/diagnostic-decoder.R:227–244,470–487,634–645`,
`R/fold-loop.R:905–918`). Even perfect byte agreement could let renaming
two set IDs switch the economic winner. Preserve both clocks, complete
omission versus partial assertions, declared order and held nonmembers.
Prefer refusal on genuinely conflicting tied complete declarations. Require
the owner to distinguish equivalent declarations and preserve attribution.
Byte order can order admitted members. It supplies no vendor authority.

Keep Q2's independent qualification oracle and runtime correspondence
distinct. Require a runtime link from the actual ordered invoked axis to
persisted and decoded evidence, including omitted cells. A count, matching
root or second invocation of the resolver cannot supply it. Do not infer
historical inputs or require a second economic fold.

**Ran** `probe.R:38–44`, `join.csv`. Listing by path changed the peer's
`disabled_compression_methods` from empty to `Roaring`. **Read**
`R/store-gate.R:240–263`, [connections](../contracts.md#contract-persistence-connections)
and macro plan lines 3773–3782. Cut 42 requires this instance-wide safeguard
even before marker validation. Stage 6 B says never modify caller settings.
**Maintainer decision needed** on whether to name this narrow temporary
exception through its existing retirement trigger, or require B to replace
the joining policy safely before freeze. Prefer the explicit exception.
Do not silently remove the safeguard or generalize it to query settings.
No other new C3 product choice is needed.

## R2 · Make each referral survive C3 closure

**Read** Stage 6 Q8–Q9 and A/B, the production paths in P1 and R1,
`dev/audit/ws3_ws9/README.md:45–52`,
`inst/design/rfc/README.md:207`, [routing](../rfc_cycle.md#post-synthesis-horizon-entry-pattern)
and `macro_plan.md:433–460`. The current C3 pipeline entry covers placement.
An escalation, investigation or implementation proposal alone cannot block
the product freeze operationally. Add the following to synthesis and route
at acceptance, before marking C3 closed.

| Release obligation and accountable owner | Receiving route and minimum closure evidence |
| --- | --- |
| A · Membership precedence and committed decision evidence · WS3/WS9 preparation agent | Separate Type 2 RFC for domain authority, runtime correspondence and treatment of ambiguous prior evidence. Coordinate any format change with WS126 before its decision, version and refuse incompatible stores. Submit a dedicated implementation proposal. Prove ID renaming cannot choose authority, preserve temporal controls and compare invoked IDs, order, sequence and prices against live, reopened, full and filtered reads. Include equal-width substitution, unequal widths, run/sweep outcomes and a fault that breaks correspondence even with deterministic order. |
| B · Shared DuckDB settings · WS3/WS9 preparation agent | Separate investigation of affected operations and shared-instance ownership. Resolve R1 through the owning contract route. Submit a dedicated implementation proposal for invariant statements or classed refusal before effects. Prove unchanged answers and caller state subject to the explicit disposition, or refusal with no effects. Exercise DESC, nocase, case-distinct keys, P1 between statements, borrowed and owned connections, warm and cold reads, joins, windows and affected writes on floor and current DuckDB. |

For **each**, link its accepted section, owner, trigger **before v0.3.0
product/identity/format freeze**, receiving design and reproducer in the
existing RFC pipeline as an open obligation. Reflect pending decisions in
`decisions.md`. On transfer link the registered workstream and acceptance
items in `tickets.yml`, with a named receiving owner. Keep the freeze blocked
until both have installed baseline failure and corrected integrated-build
evidence, identity and refusal dispositions, affected checks rerun and
independent Type 1 acceptance linked to the source finding. Repeat P2 across
both repairs. If A rejects the tie before execution, retain an admitted
axis substitution control for A and P1's tie-free books for B. Escalate unresolved issues to
the maintainer. A timing result, M1 coordination or C3 acceptance closes
neither defect. No new register, placement migration or standalone gate.
