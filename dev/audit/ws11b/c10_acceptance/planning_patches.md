# C10 acceptance · Proposed planning patches

These are drafts for the planning owner to integrate. Nothing here has been
applied. The old text is quoted from `origin/release/v0.3.0` at `4168ab82`.
Line numbers are for orientation only. Links assume the operative record
lands at `inst/design/rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md`
and the article at `inst/design/manual/core_boundary.qmd`, with its rendered
`core_boundary.md` sibling.

**Destination of the operative record.**
`inst/design/rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md`.
`rfc_cycle.md` (File naming conventions) names operative maintainer
acceptances `rfc_<topic>_<window>_maintainer_decisions.md` in `rfc/`.
`decisions.md` already cites such records by section, for example
documentation roles M1–M7 and inspection D2–D3. The window is `v0_3_0`
because the release was renamed (Cut 47).

Recording the acceptance as a macro-plan revision, as revision 59 did for
R2, is the planning owner's choice. These patches do not depend on it.

## 1. decisions.md: new row

Insert this row directly after the last row of the main table, the row that
begins:

```text
| <a id="portfolio-construction"></a>Optional selective-adjustment sizing basis |
```

New row:

```text
| <a id="core-boundary"></a>Core boundary and companion packages (C10) | [Core-boundary decision items 1–11](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md#decision), [retained decisions A1–A9](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md#retained) and [boundaries](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md#boundaries), accepted 2026-12-28. The [manual article](manual/core_boundary.md) explains it and does not bind. | WS12 delivers the item 5 NEWS line and playbook rule (P4). Companion owners apply items 4–8: `ledgr.crypto2` after v0.3.0, the private Sharadar adapter at its post-release reassessment, `ledgr.ml` from v0.3.4. v0.3.1 indicator work owns the item 9 follow-ups. Item 11 applies before `source_metadata` is widened. Export tiering (C9) follows. | None. No shipped contract changes, and no code moves. | [Pipeline](rfc/README.md#core-boundary) |
```

The row leaves under the bridge's existing exit rule. A reasonable trigger is
P4 having landed in the playbook, with the pipeline row (patch 4) carrying
the standing companion criteria. That exit is the planning owner's call.

## 2. ledgr_roadmap.md

### 2a. `#companion-boundary`, lines 418–420

Old:

```text
  - Then decide in one core-boundary ADR: the core list, the seams, the
    one-way rule that sister packages use only public API, versioning and
    graduation criteria.
  - The decision precedes export tiering and moves no code by itself.
```

New:

```text
  - The [accepted core-boundary decision](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md)
    (maintainer, 2026-12-28) settles the core list, the seams, the
    one-way rule that sister packages use only public API, versioning and
    graduation criteria.
  - The decision precedes export tiering and moves no code by itself.
```

### 2b. Companion guidance, lines 425–426

Old:

```text
    functions in `ledgr-research`. In the ADR, weigh independent demand,
    dependency cost and maintenance against keeping a worked example.
```

New:

```text
    functions in `ledgr-research`. Under the
    [graduation criteria](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md#item-6),
    weigh independent demand, dependency cost and maintenance against
    keeping a worked example.
```

### 2c. `#c10-indicators`, lines 435–441

Old:

```text
  - <a id="c10-indicators"></a>**C10 case study, 2026-12-22.** Keep the
    verified TTR and talib adapters in ledgr core. Both backends remain
    optional. Record this placement in the boundary ADR using the
    [feature-engine case study](rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators).
    Measure the public surface, private coupling and maintenance cost against
    a companion using only public functions. C10 records the decision in
    v0.3.0. Adapter expansion belongs to [v0.3.1](#indicator-coverage).
```

New:

```text
  - <a id="c10-indicators"></a>**C10 case study, 2026-12-22.** Keep the
    verified TTR and talib adapters in ledgr core. Both backends remain
    optional. The [accepted core-boundary decision, item 9](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md#item-9)
    records this placement from the
    [feature-engine case study](rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators).
    WS11b measured the public surface, private coupling and maintenance cost
    against a companion using only public functions. C10 recorded the
    decision in v0.3.0 on 2026-12-28. Adapter expansion belongs to
    [v0.3.1](#indicator-coverage).
```

The anchors `#companion-boundary` and `#c10-indicators` are kept. Their
inbound links (roadmap lines 836, 1023, 1047 and 1149, `horizon.md` lines
478 and 494, and the `rfc/README.md` spot-crypto row) need no change. The
other roadmap mentions of C10 name no ADR.

## 3. ledgr_v0_2_3_spec_packet/macro_plan.md

### 3a. Dependency table, line 508

Old:

```text
| H4 -> C10 ADR -> C9 | binding order, with C9 deferred to a CRAN release |
```

New:

```text
| H4 -> C10 core-boundary decision -> C9 | binding order, with C9 deferred to a CRAN release; C10 accepted 2026-12-28 ([decision](../rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md)) |
```

### 3b. WS11b, lines 1718–1722

Old:

```text
- **WS11b.** Use H4 to settle the core and sister-package boundary (C10)
  and cut only export repairs (H1) justified under the scope freeze.
  Keep the one-way public API boundary for private adapters. Include
  [companion compatibility and discovery](../ledgr_roadmap.md#companion-boundary)
  in the same ADR. The decision moves no code and requires no package launch.
```

New:

```text
- **WS11b.** Use H4 to settle the core and sister-package boundary (C10)
  and cut only export repairs (H1) justified under the scope freeze.
  Keep the one-way public API boundary for private adapters. The
  [accepted core-boundary decision](../rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md)
  (2026-12-28) includes
  [companion compatibility and discovery](../ledgr_roadmap.md#companion-boundary).
  The decision moves no code and requires no package launch.
```

Lines 459 ("Decide the core boundary") and 5145 ("Record C3 placement and
C10 boundary decisions") name no ADR and need no change. The order before C9
and every existing schedule are unchanged.

## 4. Contract and RFC records

**contracts.md: none.** C10 changes no shipped behaviour, and no contract
rule names the ADR. The TTR adapter, feature path and indicator teaching
rules stand as written.

### 4a. rfc/README.md: new pipeline row

This row is the route target for the decisions.md row. Insert it directly
after the row that begins:

```text
| <a id="complexity-containment"></a>Complexity containment across extensions |
```

New row:

```text
| <a id="core-boundary"></a>Core boundary and companion packages (C10) | **Obligations open** | [Core-boundary decision](rfc_core_boundary_v0_3_0_maintainer_decisions.md) (maintainer, 2026-12-28), from the WS11b audit and its independent Type 2 challenge; [manual article](../manual/core_boundary.md) | **Trigger:** WS12 (P4), each companion's publication or integration review, any widening of `source_metadata`, v0.3.1 indicator work. **Route:** WS12 delivers the item 5 playbook rule. Companion owners apply items 4–8: `ledgr.crypto2` after v0.3.0, Sharadar at its post-release reassessment, `ledgr.ml` from v0.3.4. Item 11 tests a second provider before widening. Export tiering (C9) follows at the CRAN decision. No code moves. |
```

### 4b. rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md, line 649

This is an in-place citation fix in an accepted synthesis, which
`rfc_cycle.md` permits.

Old:

```text
Record the following comparison in the C10 boundary ADR.
```

New:

```text
WS11b recorded the following comparison for the
[accepted core-boundary decision, item 9](rfc_core_boundary_v0_3_0_maintainer_decisions.md#item-9)
(2026-12-28).
```

### 4c. Optional citation fixes in non-binding redirects

`horizon.md` line 5886. Old:

```text
Promoted: [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) owns the four core-boundary measurements and the ADR (inventory C10). [Historical body](horizon_archive.md#v023-h080).
```

New:

```text
Promoted: [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) owns the four core-boundary measurements and the [core-boundary decision](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md) (inventory C10, accepted 2026-12-28). [Historical body](horizon_archive.md#v023-h080).
```

`ledgr_v0_2_3_spec_packet/horizon_open_classification.md` line 135. Old:

```text
| H080 | 2026-10-26 [architecture] Core boundary and incubated sister packages | promoted | WS11 retains the four measurements and the core-boundary ADR for v0.3.0. | [WS11](macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) |
```

New:

```text
| H080 | 2026-10-26 [architecture] Core boundary and incubated sister packages | promoted | WS11 retains the four measurements and the core-boundary decision for v0.3.0 (accepted 2026-12-28). | [WS11](macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) |
```

Leave these alone: the historical seeds and response of the core extension
architecture cycle, `horizon_archive.md`, `ws11_surface_audit.md` and older
packets. They are history.

## 5. release_ci_playbook.md: cross-reference line

WS12 writes P4's standing rule in "GitHub Release Entry". Add this line
directly after WS12's P4 paragraph. If WS12 has not landed yet, add it after
the paragraph that begins "Prefer curated release notes over dumping the
whole `NEWS.md` file."

```text
Companion packages rely on this rule: the [core-boundary decision, item 5](rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md#item-5) asks each companion to state the ledgr versions it has tested.
```

## 6. Item 9 reconciliation

The proposal's item 9 said both that "parameter binding, shared segment
dispatch ... stay core responsibilities that a public definition cannot
claim" and that "custom definitions already share parameter binding and
segment dispatch". The operative record and the article now say:

- custom definitions already take part in supported parameter binding and
  in the shared segment dispatch;
- certified provider integration also owns certification and attestation.

The production code at the `audit/ws11b-v0.3.0` worktree supports that
statement with one qualification, set out below.

**Parameter binding: custom definitions take part.**
- `R/indicator.R:4-12` and `:129`: `fn` and `series_fn` receive the
  definition's own `params` record.
- `R/history-features.R:247`, `:252` and `:261`: the shared calculation
  passes `def$params` to the custom callbacks.
- `R/experiment.R:559-568` and `:604-607`: a `function(params)` feature
  factory is admitted and materialized per parameter set.
- That materializer is called for a run at `R/backtest.R:195`, for each
  sweep candidate at `R/precompute-features.R:658-663`
  (`ledgr_resolve_candidate_features()`), and for pulse inspection at
  `R/pulse-snapshot.R:355`.
- `R/experiment.R:650-664` allows factories in sweep and walk-forward grids
  that carry strategy parameters.

**Segment dispatch: shared.**
- `R/history-features.R:398` certifies every definition.
- `R/history-features.R:420-432` loops all certified and custom definitions
  over the same ranges, treated inputs and preparation cache.
- `R/history-features.R:271` onward applies the same readiness and carry
  planes.
- `R/history-features.R:234-238` dispatches a certified definition to its
  adapter's `segment` callback. Otherwise it calls
  `ledgr_history_feature_segment_general()` (`:243-266`).

**Certification and attestation: certified integrations only.**
- `R/history-features.R:21-86`: only a fingerprint match against the
  package adapter list yields a certification. Everything else is
  `"custom"` (`:79-85`).
- `R/indicator-ttr.R:1168-1194`: the TTR candidate checks closure
  identity and the installed provider version.
- `R/indicator-ttr.R:344-353` and `R/strategy-provenance.R:44-61`:
  attestation records the provider version against definition IDs.
- `R/run-preparation.R:111-115`: the receipt exposes this as
  `provider_attested`.
- `R/feature-adapters.R:20-26` and `R/indicator-ttr.R:1097`: a matched
  certification also supplies the adapter's segment calculation, which
  shares one raw call per segment.

**The qualification: `ledgr_param()` placeholders are package-only.**
- `R/feature-parameters.R:7-11` and `:308-322`: the placeholder registry is
  the adapters' `constructors` list. That list holds the built-ins at
  `R/indicator-builtins.R:192-197` and TTR at `R/indicator-ttr.R:1091-1094`.
- `R/indicator.R:102-110`: `ledgr_indicator()` refuses a placeholder with
  `ledgr_unsupported_param_placement`.

The maintainer's statement holds for the feature-factory and own-`params`
routes, but not for the placeholder route. The record and article name this
as a package-owned convenience beside certification. They do not fold it
into the shared binding. If the maintainer prefers the clarification without
the qualifier, delete the "Two conveniences" sentence and the bullet after it
in item 9.

Item 10 needed no indicator change. It now states its requirements: keep
evidence-bearing validation in core, keep the delegation-is-not-evidence
distinction, keep DSR and MinTRL as the typed hand-off, and change nothing
about promotion-audit recording. The article's alternatives row for an
indicator companion now names what extraction would lose: certification,
attestation, the shared raw call and placeholders. Before, it said
"parameter binding, segment sharing".
