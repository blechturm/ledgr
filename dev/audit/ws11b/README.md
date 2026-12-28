# WS11b · Public API and package boundary audit

**Status:** Type 2 audit, complete for maintainer review; provisional until
the [independent challenge](challenge_brief.md). Operative brief: the
[maintainer's WS11b brief](maintainer_brief.md) (2026-12-28). Investigation
briefs in [briefs/](briefs/) and this synthesis are agent-drafted by Claude.
Baseline: Cut 58 product `e062efe0` at `4bbd890d` ([baseline.md](baseline.md)).
Nothing here is implemented, numbered or accepted.

## Executive assessment

**The public API carries the six supported research workflows.** On the
installed Cut 58 baseline, every task completes through documented public
operations and ordinary R joins on documented keys, live, reopened and from
a copied store whose original was moved away (29/29 checks,
[workflows](workflows/README.md)). The Cut 58 deliveries worked as
documented. Where researchers lose their way it is mostly discoverability
and teaching: the held-out run route, history frames under dplyr, diagnostic
column meanings, cleanup of reopened walk-forward results. That work belongs
to WS12 ([handoff](ws12_handoff.md)).

**One correctness defect needs a v0.3.0 repair.**
`ledgr_run_promotion_context(exp, id)` returns `NULL` for a run that does
not exist and returns another snapshot's audit, while its help says `NULL`
means a direct run; a promotion whose audit write failed also reads `NULL`
and leaves no persisted difference from a direct run
([promotion_context](promotion_context/README.md), [scope P1](scope_proposal.md)).

**The public surface earns its place, with pre-CRAN pruning candidates.**
184 exports and 107 S3 registrations verified, every export documented,
dispatch and help consistent ([inventory](inventory/README.md)). H4 areas
are kept; H1 overlaps yield pre-CRAN retirement or consolidation candidates
(`ledgr_run_promotion_context()`, `ledgr_run_fills()`,
`ledgr_opening_from_broker()`, `ledgr_indicator_dev()`, the by-ID
walk-forward readers, return projections, the extracted `strategy_identity`
field name) under the C9 export decision, not the v0.3.0 freeze
([surfaces](surfaces/README.md)).

**The core boundary holds.** The private Sharadar adapter's production path
uses six exported functions and no internals; the crypto replay needs only
documented summary projections; an ordinary public indicator definition
reproduces TTR exactly; evidence-bearing validation depends intrinsically on
core evidence ([boundary](boundary/README.md), [E3](surfaces/README.md)).
The [proposed C10 decision](c10_decision_proposal.md) keeps the accepted
direction and adds one companion protection: NEWS names every removed public
input, because both private adapters broke silently on such changes.

## Material findings

| Task | Observed behaviour | Consequence | Classification | Owner | M1 status |
| --- | --- | --- | --- | --- | --- |
| 6, 5 | By-ID promotion reader returns `NULL` for unknown runs and another snapshot's audit; `NULL` overclaims "direct" | Typo or wrong store misstates selection history silently | Confirmed correctness defect | WS11b proposal P1 | new; revalidate after Cuts 62–63 |
| 5 | 80-column sweep/review print can show a constant setting and hide a varying one; rows look identical | Display suggests duplicate settings; values intact | Presentation defect from Cut 58 | Maintainer decision P2 | new |
| 1, 2 | `ledgr_history` frames: print fails after `select()`/`mutate()`, header stale after `filter()` | Error or stale header, never a wrong value | Teaching (+ optional v0.3.1 print fallback) | WS12, P3 | new |
| 5 | Held-out route (`folds$test_run_id` → `ledgr_run_open()`) not shown anywhere; `wf$test_runs[[k]]` is not fold k | Correct navigation undiscoverable; positional trap | Discoverability | WS12 | baseline |
| 5 | Reopened `wf$test_runs` are IDs; taught `lapply(..., close)` errors | Cleanup idiom fails after reopening | Teaching | WS12 | baseline |
| 5 | `ledgr_candidate(review, 1)` fails (no method) | Q6 not yet delivered | Existing accepted obligation | M1 Cut 63 | pending-M1 |
| 5 | Incomplete held-out run of a PARTIAL fold refuses `ledgr_run_open()` on the bar clock | Live handle is the only reader | Existing accepted obligation | M1 Cut 61 | pending-M1 |
| 2 | `ledgr_indicator_dev()` uses raw last-N bars, differs from the engine near gaps; help silent | Developer helper disagrees with the engine | Teaching now; retire pre-CRAN | WS12; C9 | new |
| 3 | Diagnostic stage and target/quantity meanings only in contracts | Rounding explanation needs the contract | Teaching | WS12 | new |
| — | Fact constructors' removed `provenance` argument not named in NEWS; both private adapters broke | Companions cannot see breaking inputs | Publication accuracy | WS12 NEWS; C10 item 5 | baseline |

Full tables: [workflows](workflows/README.md), [navigation](navigation/README.md),
[analysis](analysis/README.md), [surfaces](surfaces/README.md),
[boundary](boundary/README.md), [inventory](inventory/README.md).

## Strongest evidence against these recommendations

- **Against "teaching, not product" for walk-forward navigation:** three
  agents independently tripped on the same route; the positional trap
  returns another fold's run without error. A small public projection
  (names on `wf$test_runs`) might be cheaper than teaching it forever.
  Recommended deferral to v0.3.1 rests on the recipe working everywhere.
- **Against retaining validation in core:** `ledgr_pbo()` equals
  `pbo::pbo()` exactly with the same metric, and the two scalar objective
  criteria equal plain dplyr filters. The case for core is the evidence
  binding (panel hash, completion, retention, promotion), not the
  arithmetic.
- **Against keeping TTR in core:** the public seam reproduced TTR SMA
  exactly, and catalogue-label edits force full precompute rebuilds. Core
  keeps certification and attestation, which a public definition cannot
  claim; the rebuild cost is unmeasured on a real workload.
- **Against P1's scope:** the by-ID reader could be retired instead; that
  is an export decision (C9), so the v0.3.0 repair keeps the export and
  fixes the answer.

## Deliverables

1. Executive assessment: this file.
2. Export inventory: [inventory/exports.csv](inventory/exports.csv), [census](inventory/census.md).
3. Six-workflow findings: [workflows/README.md](workflows/README.md).
4. Executable probes: each area's scripts; [promotion_context/probe.R](promotion_context/probe.R).
5. H1/H4 dispositions: [surfaces/README.md](surfaces/README.md).
6. Coupling and ownership map: [boundary/coupling.md](boundary/coupling.md).
7. Private adapter and extension-point assessment: [surfaces E3](surfaces/README.md), [extension_points.md](inventory/extension_points.md).
8. Proposed C10 decision: [c10_decision_proposal.md](c10_decision_proposal.md).
9. WS12 handoff: [ws12_handoff.md](ws12_handoff.md).
10. Proposed implementation scope: [scope_proposal.md](scope_proposal.md).
11. M1 revalidation inventory: [m1_revalidation.md](m1_revalidation.md).
12. Independent challenge brief: [challenge_brief.md](challenge_brief.md).

## Decisions for the maintainer

1. Accept P1 for v0.3.0 and its sequencing against M1's Cut 62
   (`R/promotion-context.R`).
2. P2 (varying settings first in the 80-column print): small presentation
   repair in v0.3.0, or teach only.
3. P3 (history frames under dplyr): help sentence and teaching only, or a
   print fallback now.
4. C10: accept, revise or challenge first; choose its location (manual
   article plus `decisions.md` row, or a single ADR).
5. Whether the NEWS rule for removed public inputs becomes a documented
   obligation.
6. Who runs the independent challenge (Codex CLI recommended) and whether
   you replace the agent-drafted brief.
