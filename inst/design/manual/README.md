# ledgr Maintainer Manual


**Status:** Internal maintainer manual.

**Audience:** maintainers and coding agents.

**Authority:** Start with the [design
index](../README.md#what-can-bind-work). The
[contracts](../contracts.md) govern current behavior. Use the
[decision index](../decisions.md) for accepted changes awaiting
implementation or consolidation. Older packets and implementation
traces explain earlier versions.

For v0.3.0, use the [native representation
contract](../contracts.md#contract-json-durable-bytes). Cuts 54, 55
and 57 replaced JSON in the product. Older traces of fields, helper
functions and hash inputs describe the versions they examined.
Benchmark output files have their own formats.

## Article Order

The v0.1.8.11 manual foundation follows the priority order recorded in
`../ledgr_v0_1_8_11_spec_packet/v0_1_8_11_tickets.md`:

1.  execution / fold core;
2.  observability / determinism;
3.  snapshots/data;
4.  sweep;
5.  features;
6.  performance arc;
7.  benchmark methodology;
8.  identity contract;
9.  cost resolver;
10. target risk layer;
11. walk-forward machinery.

## Articles

| Article | Source | Status | Scope |
|----|----|----|----|
| [`execution_fold_core.md`](execution_fold_core.md) | `execution_fold_core.qmd` | Updated through v0.2.0.0 | Shared fold core, pulse lifecycle, availability economics, output handlers, trust boundary, and B2 guard. |
| [`observability_determinism.md`](observability_determinism.md) | `observability_determinism.qmd` | Reviewable LDG-2540 batch | Fingerprints, closure captures, preflight/RNG determinism, telemetry, replay, and event evidence. |
| [`snapshots_data.md`](snapshots_data.md) | `snapshots_data.qmd` | Updated through v0.2.0.0 | Snapshot sealing, availability facts and quarantine, split stores, fold-entry guards, and data provenance. |
| [`sweep.md`](sweep.md) | `sweep.qmd` | Reviewable LDG-2542 batch | Sweep candidate identity, parallel dispatch, memory output handler, B2 scope guard, and promotion. |
| [`features.md`](features.md) | `features.qmd` | Updated through v0.2.0.0 | Feature maps, aliases, strict availability gaps, cache/projection path, adapters, and runtime lookup. |
| [`performance_arc_v0_1_8_x.md`](performance_arc_v0_1_8_x.md) | `performance_arc_v0_1_8_x.qmd` | Reviewable LDG-2534 batch | v0.1.8.7 to v0.1.8.10 performance arc, benchmark evidence map, peer caveats, and public-claim boundaries. |
| [`benchmark_methodology.md`](benchmark_methodology.md) | `benchmark_methodology.qmd` | Maintained; four-phase peer clock updated in LDG-2732 | Local benchmark record generation, cold/warm phase separation, repeatability expectations, release-gate checks, and public-claim boundaries. |
| [`identity_contract.md`](identity_contract.md) | `identity_contract.qmd` | Updated through v0.2.0.0 | Config, snapshot, availability, feature, alias, cost, risk, and walk-forward identity fields. |
| [`cost_resolver.md`](cost_resolver.md) | `cost_resolver.qmd` | Reviewable v0.1.9.5 LDG-2638 batch | Public cost-model plans, resolver reconstruction, cost identity, and fold integration boundaries. |
| [`target_risk_layer.md`](target_risk_layer.md) | `target_risk_layer.qmd` | Reviewable v0.1.9.5 LDG-2638 batch | Classed risk steps, risk-chain identity, worker-safe plans, and target-risk layer boundaries. |
| [`walk_forward_machinery.md`](walk_forward_machinery.md) | `walk_forward_machinery.qmd` | Updated through v0.2.0.0 | Walk-forward orchestration, availability carry state, locator verification, persistence, and inspection. |
| [`optimization_coding_style.md`](optimization_coding_style.md) | `optimization_coding_style.qmd` | Maintained; production anchors updated in LDG-2732 | Coding style distilled from the optimization arc: the recurring per-element shapes, their replacements, prepare-before-the-loop, boundary-only frames, typed buffer writes, cursors, identity and measurement discipline. |

## Rendered Output

Manual articles use Quarto source and render to sibling GitHub-flavored
Markdown. Commit both forms so maintainers and coding agents can read
the same content in plain text, while GitHub can render `README.md` as
the browsable directory landing page.

Run this after changing any manual `.qmd` source:

``` powershell
& "C:\Program Files\R\R-4.5.2\bin\x64\Rscript.exe" tools/render-maintainer-manual.R
```

The render helper updates article siblings, renders `README.qmd`
explicitly as the GitHub directory landing page, and normalizes Mermaid
fences for GitHub.

## Source Map

Start with these binding or source-of-truth documents before revising
manual articles:

- `../contracts.md`
- `../rfc/README.md`
- `../horizon.md` (2026-06-02 `[architecture]` B2 spot-FIFO accelerator
  scope guard)
- `../rfc/rfc_compiled_hot_frame_b2_v0_1_9_x_maintainer_decisions.md`
  (Decision 2 narrowing)
- `execution_fold_core.qmd` (`## Implementation Trace`)
- `features.qmd` (`## Implementation Trace`)
- `sweep.qmd` (`## Implementation Trace`)
- `benchmark_methodology.qmd` (`## Implementation Trace`)
- `cost_resolver.qmd` (`## Implementation Trace`)
- `target_risk_layer.qmd` (`## Implementation Trace`)
- `walk_forward_machinery.qmd` (`## Implementation Trace`)
- `../ledgr_v0_1_8_7_spec_packet/benchmark_attribution_closeout.md`
- `../ledgr_v0_1_8_8_spec_packet/peer_benchmark_parity_closeout.md`
- `../ledgr_v0_1_8_9_spec_packet/v0_1_8_9_release_closeout.md`
- `../ledgr_v0_1_8_10_spec_packet/v0_1_8_10_spec.md`
- `../ledgr_v0_1_8_10_spec_packet/v0_1_8_10_release_closeout.md`
- `../ledgr_v0_1_8_11_spec_packet/v0_1_8_11_spec.md`
- `../ledgr_v0_1_9_1_spec_packet/v0_1_9_1_spec.md`
- `../ledgr_v0_1_9_3_spec_packet/v0_1_9_3_spec.md`
- `../ledgr_v0_1_9_4_spec_packet/v0_1_9_4_spec.md`
- `../rfc/rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md`
- `../rfc/rfc_chainable_risk_oms_policy_boundary_synthesis.md`
- `../rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md`
- `../rfc/rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md`
- `../rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md`
- `../ledgr_v0_2_0_0_spec_packet/v0_2_0_0_spec.md`
