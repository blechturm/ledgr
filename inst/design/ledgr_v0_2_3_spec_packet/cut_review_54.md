# Cut 54 · Independent review of revision 1

**CHANGES_REQUIRED · Type 1 coverage and inputs, then Type 2 grouping and choices.**
Provisional under [Briefs](../rfc_cycle.md#briefs). Codex drafted the framing
for the maintainer, whose acceptance of the framing and response together is
pending. Independent Codex review on 2026-12-22 of release/v0.3.0 at
`c5914141` plus the working draft and `dev/spikes/native_layout`.
[Ticket authority](tickets.yml) SHA-256
`82484aaf086d417fde3d3f87d7c5e94079c1268ce46729e436ceecb0eeac1816`.
The questions were whether the accepted first boundary has the right owners
and detecting evidence, then whether WS98 and the storage choices can survive
real selection, recovery and handoffs. No implementation authority.

## F1 · High · Type 1 · Distinguish two different failures during feature resolution

LDG-3398's FAILED control fails **after** resolving features
(`tickets.yml:26224–26242`, `dev/spikes/native_layout/grid.R:10–22`).
With SMA windows 0, 1, 2 I got FAILED, DONE, DONE. The first pair was
admitted, but its resolution failed. Both the mapping and projected candidate
had a missing feature-set hash (`R/precompute-features.R:538–565`,
`R/sweep.R:1489–1511`, `R/sweep-persistence-schema.R:156`). Save aborted.
Inserting the projected rows directly isolated the NOT NULL constraint at
`R/db-schema-current.R:159`. With 1, 2, 0 and only rows 1 and 2 saved, the
failed third mapping survived reopen. The [register](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md)
at lines 100–101 and 154 requires that distinction.

Have LDG-3398 preserve unresolved status, error and both inputs on both routes,
including on a copied reopen. Distinguish an unavailable set from a resolved
empty set and keep refusing a missing hash for a resolved set
(`R/sweep-persistence.R:765–766`). Separately, a factory returning an indicator
with invalid params on just one row produced FAILED and DONE. The catch at
`R/precompute-features.R:545–554` absorbs every error, and
`R/walk-forward.R:608–650,280–295` can turn an admission error into a published
failed session. Give LDG-3397–3399 a mixed-grid check that new parameter and
capture refusals escape those catches before dispatch, execution or writes
([native §3.1](../rfc/rfc_native_representation_v0_2_3_synthesis.md#31-admission-and-construction--q1)).
Keep ordinary consumer failures as candidate failures.

## F2 · High · Type 1 · Bind both ordered memberships independently of surviving rows

LDG-3395–3396 protect a known member against missing nodes. LDG-3398 checks
links for surviving results (`tickets.yml:26094–26104,26129–26144,26224–26242`).
None explicitly checks loss of a **whole** trailing member. I saved rows
1 and 2 of three, deleted only result 2 on a closed copy and verified the
snapshot. Open returned 1 with all three mappings and the same feature union.
That is indistinguishable from a legitimate one-row save to a reader that
only joins surviving members. A failed or shared-feature mapping can also
disappear without changing the union (`R/sweep.R:2197–2203`,
`R/sweep-persistence.R:85–97,412,620–622`).

Require the parent to establish expected ordered membership of both the
complete map and saved view independently of the rows checked. Damage each
tail separately, swap two valid links and verify refusal. Keep one payload
per mapped candidate, with links for the saved view. This is a prerequisite
for losing the independent grid copy, without requiring any new public field.

## F3 · High · Type 1 · Carry evidence through detached selection before audit

The documented detached input needs only four columns. It can lack both
`candidate_row` and `feature_params` (`R/sweep.R:459–463,513–519,554–564`).
Current provenance carries neither input fingerprint (`R/sweep.R:2174–2194`).
On an unseeded reversed two-row table, omitting feature settings turned
both nonempty records into empty audit entries. With the same SMA 2 and
different unused fields I could remove just the alternative's field and
promote the intact selection. Its audit silently lost that field. Neither
the seed nor resolved feature hash proves the alternative's inputs.

LDG-3398 must carry both admitted fingerprints per row through every success
and failure route, independent of parent attributes. LDG-3400 must check
the selected object, its row and the ordered view against those bindings
before committing (`tickets.yml:26204–26206,26290–26306`,
`R/promotion-context.R:168–177,232–263`). Cover an intact detached view,
genuine empty settings, omitted nonempty settings and a changed alternative.
Keep a selection position separate from a recorded original ordinal when
the latter is absent. Reference the selected view member once. Preserve the
separate executed run and post-commit audit transaction, including rollback
of all audit members on a late failure (`contracts.md:1034–1046`).

## F4 · High · Type 2 · Set a reviewable WS98 boundary

The current sequence switches run storage and removes config inputs in
3397, then requires both scopes at every marker owner in 3398, before 3399
and 3400 own the walk-forward coordinates, extraction and audit
(`tickets.yml:11722–11730,13514–13527,26158–26167,26216–26223,26252–26259`).
The linked reader decodes that same config and defaults missing records to
empty (`R/walk-forward-inspection.R:268–271,296–297,507–531`). Train still
rehashes both records and supplies an override to the shared task builder
(`R/walk-forward.R:495–499,617–637`, `R/sweep.R:323–332,1295–1320`).
An old draw with a new marker or an apparently successful empty extraction
can evade a list of known failing tests.

Move the linked config read with its writer. Assign the shared override,
marker producers and consumers to a single switch, or explicitly defer
the affected scope's proof to WS99 while preventing a mixed result. Review
the live run, feature and recovery switch before dependent sweep persistence
removes the grid copy. The two claims can be checked separately. For the
sweep indicator owner, name the handoff from resolved definitions to a
saveable result. Only IDs and fingerprints survive in the mapping today
(`R/precompute-features.R:582–597,664–695`, `R/sweep.R:375–411`).
Verify two same-ID definitions with distinct params, shared aliases and
save after the factory is gone. Keep the existing single engine and one
format break.

## Other coverage and limits

Retain WS96 before WS97 and the integrated WS100 close. Native §7 proofs
1–5 and 7–8 have construction, writer and live owners, 6 and 9–14 have
storage, recovery, promotion and close owners subject to the findings.
Keep the D1–D15 choices, rule and version map, inspection F1 including
failed scoring versus failed invocation, and the handoffs in
`tickets.yml:11708–11721,11742–11755,26258–26281,26315–26353`.
Session grid publication and explicit inspection remain in native cut 2,
comparison in WS11a and D11 in native cut 3. No new layout is required
by this review.

On the checked WS95 build, Windows R 4.6.1, DuckDB 2.0.1, UTC, UTF-8,
internal debug on, I ran `Rscript --vanilla` with absolute paths to
`dev/spikes/parameter_identity/probe.R` and `dev/spikes/native_layout/`
scripts `baseline.R`, `grid.R`, `check.R` and `check.R gut`. Both conflicts
returned quantity 1 and equity 1,003 against fresh 2 and 1,006. Both
missing-metric audit writes warned and repeats refused. Distinct SMA
reversal and subset failed. The checker reproduced both CSVs, then reversed
doubles took both exact counts from 1,000 to zero in each scope and the
diff failed as intended. This prices a repeated template and isolated
limits, with synthetic audit rows. It cannot certify owner integration,
hostile reads, full memory bounds or writer portability.

Additional disposable checks used `tests/testthat/helper-data.R`,
`availability_snapshot` with AAA prices 10, 11, 12, 13, venue V and
2019-12-31 UTC knowledge, flat strategy, opening 1,000, zero cost and
no seed. For F2 use named feature rows `(n=2L,foo=1L)`, `(n=2L,foo=2L)`,
`(n=0L)` and delete `candidate_row=2` from `sweep_candidates` on the copy.
For F3 select position 2 after reversing the first two rows and removing
`foo` from the first view member. The four-column control used unused
`foo=1L,2L` without indicators. The factory control supplied an environment
in indicator params on one row. No private stores, implementation, full
suite or cross-platform qualification were part of this review.
