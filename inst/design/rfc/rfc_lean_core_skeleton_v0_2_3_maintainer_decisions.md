# RFC: Lean Core Skeleton (v0.2.3), Maintainer Decisions

- Amended by the maintainer on 2026-12-22 for [PIT scheduling](#pit-scheduling)
  in D1's fifth scenario only.
- Stage: maintainer decisions (stage 6), 2026-11-04. Input to the synthesis.
- Amended 2026-11-04: D1 is narrowed by the accepted
  [core extension architecture synthesis](rfc_core_extension_architecture_v0_2_3_synthesis.md) Section 6; see the
  [amendment](#amendment-maintainer-2026-11-04-core-extension-architecture) below.
- Drafted by Claude from the maintainer's statement below. The maintainer
  kept D1 as the skeleton's minimal guard on 2026-11-04 and moved the full
  extension design into its own cycle (D2).

> Observable-data amendment (2026-11-04): the addressed passages below are
> amended by the accepted
> [lean core observable data synthesis](rfc_lean_core_observable_data_v0_2_3_synthesis.md#4-exact-amendments-for-acceptance);
> see the [amendment](#amendment-2026-11-04-observable-data) in this record
> for the exact replacement scope. Other accepted rules remain in force.

## D1. Built for what comes next, without building it

> [2026-12-22 amendment](#pit-scheduling). The fifth scenario's CRAN timing is superseded.

**Amended 2026-11-04:** the locality claim and the Check below are replaced
by the [amendment](#amendment-maintainer-2026-11-04-core-extension-architecture); the statement and the table remain.

> Observable-data amendment (2026-11-04): the addressed passages below are
> amended by the accepted
> [lean core observable data synthesis](rfc_lean_core_observable_data_v0_2_3_synthesis.md#4-exact-amendments-for-acceptance);
> see the [amendment](#amendment-2026-11-04-observable-data) in this record
> for the exact replacement scope. Other accepted rules remain in force.

Maintainer statement: "we have to rewrite the core with a future OMS in mind
and it needs to be extensible for future order types, short selling, etc and
asset classes."

The lean core does not implement any of these now: principle 0 holds, and no
unused code path, generic metadata field or plugin layer is added. It must
not foreclose them either. Each of the four below must be addable later by
changing the stages and structures named for it, without reshaping the
others:

| Future capability | Existing authority | What the lean core keeps open |
| --- | --- | --- |
| OMS (order intent, lifecycle, outstanding orders) | [OMS synthesis](rfc_ledgr_oms_seed_synthesis.md) Sections 3 and 6: an internal layer between target deltas and ledger writing; `order_events` as a second append-only stream; outstanding-order accounting for paper and live | The plan-to-apply handoff is an order-shaped record (instrument position, side, quantity, order type, timing); today the only type is the market next-open order, filled in the same pulse. Order state that outlives a pulse can be added to fold state without changing P2 or the lot kernel. |
| Order types beyond market next-open (limit, stop and similar) | OMS synthesis Sections 5 and 6.3 | Fill resolution is one stage reading prepared bar planes by index, so a type that needs high, low or a later session reads the same tiles. |
| Short selling and leverage | [Shorting and leverage contract](README.md#shorting-leverage-contract) obligation; `contracts.md` short-exposure rule (new or enlarged short exposure refused; existing short holdable and coverable) | Quantities, lots and openings stay signed as the current lot input already allows (`contracts.md`, lot input row); short refusal stays a rule in target validation, not a property of the data shape. Borrow and financing arrive as typed accounting events. |
| Other asset classes (futures, FX, crypto, others) | [Cross-asset accounting events](README.md#cross-asset-accounting-events) and [asset precision and tradability](README.md#asset-precision-tradability) rows | Per-instrument terms that valuation, costs and sizing would need (for example multiplier, currency, quantity precision) are typed per-instrument columns of the prepared run, read by index, if and when a contract adds them; nothing assumes a term is absent by inlining a constant across stages. New accounting-critical events follow the cross-asset route: typed fields, vocabulary entries, schema reset. |

**Check.** The synthesis, and every family close after it, answers for each
of the four rows: which stage and which structure would change, and confirms
that no other stage would. An answer that needs a second engine, a mode
branch, or a rewrite of P2 or the lot kernel is a finding.

## D2. The extension design gets its own cycle, and gates skeleton code

Maintainer statement: "the goal here is to be able to extend the core easily
and cleanly in the future to approach feature completeness for a
backtesting/trading framework. it needs to be clean and maintainable, so we
need to plan how to extend the core as well."

- How the core is extended (extension points, how a new order type, position
  rule, asset class or accounting event is added, and what feature
  completeness means for ledgr) is decided by a separate RFC, the
  [core extension architecture](README.md#core-extension-architecture)
  cycle, seeded from ledgr's own corpus without an external research stage.
- This skeleton RFC keeps D1 as its minimal guard and does not grow into that
  design.
- No lean-core code is written until the extension RFC is accepted. If its
  synthesis changes a structure this RFC binds, this RFC's synthesis is
  amended before coding.
- Stage parity before end-to-end parity, and the stage recorder in the first
  checkpoint, are routed in macro plan WS16 (2026-11-04) and bind this RFC's
  first checkpoint.

## Amendment (maintainer, 2026-11-04): core extension architecture

> Observable-data amendment (2026-11-04): the addressed passages below are
> amended by the accepted
> [lean core observable data synthesis](rfc_lean_core_observable_data_v0_2_3_synthesis.md#4-exact-amendments-for-acceptance);
> see the [amendment](#amendment-2026-11-04-observable-data) in this record
> for the exact replacement scope. Other accepted rules remain in force.

The maintainer accepted the [core extension architecture synthesis](rfc_core_extension_architecture_v0_2_3_synthesis.md)
Section 6 on 2026-11-04. It replaces two passages of D1; the maintainer
statement, the four-row table and D2 are unchanged.

| Addressed passage | Disposition | Replacement |
| --- | --- | --- |
| D1 locality claim, from "It must not foreclose them either" to "without reshaping the others" | Amended | It must not foreclose these capabilities. For each, name the smallest coherent set of affected stages and structures and preserve the fixed semantic boundaries of the core extension architecture synthesis Section 2. |
| D1 Check | Superseded | The synthesis and every family close answer the four scenarios with a complete affected-owner map, including scheduling, publication, reconstruction, identity and failure ordering. A second engine, an execution-mode branch or a duplicated kernel is a finding. Reuse shared primitives wherever their arithmetic applies. A proposed strategy-boundary or lot-kernel change needs its own contract, explicit disposition of any conflicting accepted boundary and parity for unchanged behavior; it is never made silently. |

## Amendment (2026-11-04): observable data

> [2026-12-22 amendment](#pit-scheduling). The fifth scenario's CRAN timing is superseded.

The maintainer accepted the
[lean core observable data synthesis](rfc_lean_core_observable_data_v0_2_3_synthesis.md)
on 2026-11-04, after its independent Type 1 final review
(ACCEPT_AFTER_PATCHES, patches applied). Its Section 4.1 amends D1 as
follows; the supersession table is in that synthesis's Section 4.

Add the following fifth row to D1's scenario table. Its four existing rows
remain subject to the core-extension amendment and are unchanged here.

| Future capability | Existing authority | What the lean core keeps open |
| --- | --- | --- |
| New observable data kinds: filed values, market-level series, coded categories and sparse dated events | [Observable-data synthesis](rfc_lean_core_observable_data_v0_2_3_synthesis.md) Sections 1-3; [External Data And Point-In-Time Regressors route](README.md#instrument-master-data), after CRAN | Preparation, P1's cutoff-bound read service and P2's adapter remain the access owners. Assess further consumers by intended use under that synthesis's Section 3. Preserve its Section 4.2 guard; implement no future-data mechanism now. |

Replace the operative D1 Check with:

The synthesis and every family close answer the five scenarios with a
complete affected-owner map, including scheduling, publication,
reconstruction, identity and failure ordering. For new observable data
kinds apply the observable-data synthesis Sections 2-3. A second engine,
an execution-mode branch or a duplicated kernel is a finding. Reuse shared
primitives wherever their arithmetic applies. A proposed strategy-boundary
or lot-kernel change needs its own contract, explicit disposition of any
conflicting accepted boundary and parity for unchanged behavior; it is
never made silently. D2 and the other D1 constraints are unchanged.

<a id="pit-scheduling"></a>

## Amendment · PIT scheduling, 2026-12-22

The maintainer accepted the [observable-data scheduling amendment](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-scheduling)
and its supersession table on 2026-12-22. In the fifth D1 row above,
the External Data And Point-In-Time Regressors RFC follows the
[v0.3.1 roadmap](../ledgr_roadmap.md#pit-inputs) independently of CRAN.
The access owners, five-scenario check, remaining D1 rules and D2 stand.
