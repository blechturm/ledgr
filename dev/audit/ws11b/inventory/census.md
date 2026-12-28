# E1 · Export census

The census assigns each of the 184 explicit exports one primary responsibility.
The workflow column identifies where that responsibility serves research. The
counts describe the current API and have no target or gate. Per-export
assignments, adjacent operations and caller leads are in [exports.csv](exports.csv).
The reproducible grouped counts are in [census.csv](census.csv).

| Responsibility | Explicit exports | Research tasks | Representative operations |
| --- | ---: | --- | --- |
| Fixtures and teaching | 4 | 1–6 | Synthetic bars and PIT inputs, sample strategy and disposable store |
| Recovery and low-level utilities | 8 | 3–6 | Schema validation, state reconstruction, telemetry and reproduction key |
| Data ingestion, calendars and sealing | 24 | 1–6 | Sealed bars, calendar and fact constructors, fact resolution and snapshot open |
| Experiment and execution policy | 20 | 1, 3–6 | Experiment, opening, cost, risk, timings, valuation and actions |
| Features and indicator authoring | 23 | 1–3, 6 | Indicator definitions and adapters, feature contracts, pulse inspection |
| Strategy authoring and causal context | 32 | 1–6 | Causal history, target and signal helpers, schedules, preflight and state |
| Strategy recovery | 2 | 1, 5, 6 | Run and saved-sweep strategy source and provenance |
| Committed run and store lifecycle | 10 | 1, 3–6 | Execute, find, compare, reopen and manage runs |
| Run inspection and metrics | 10 | 1–6 | Fills and ledger, explanation, recorded preparation and metric context |
| Walk-forward design and inspection | 11 | 5, 6 | Folds, selection rules, session execution, listing, grid and reopening |
| Validation and business objectives | 16 | 5, 6 | Retained return panels, diagnostics, objective criteria and screening |
| Sweep, retention and promotion | 24 | 5, 6 | Grid composition, sweep, review, selection, retained evidence and promotion |
| Total | **184** | | |

1. Implement an indicator strategy and explain its first trade.
2. Validate a custom indicator against an independent calculation.
3. Explain how a rebalance produced the resulting positions.
4. Explain why a requested trade did not execute.
5. Compare candidates and evaluate the selection out of sample.
6. Reopen a colleague's experiment and independently explain the same decision.

The task assignments include enabling operations and are a family-level
editorial map. For example, snapshot sealing enables all tasks, recovery is
mainly relevant to later inspection or handoff, and most sweep paper-trail
operations are specific to tasks 5 and 6. The actual research witnesses are
the [WS11 exercise](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws11_research_exercise.md),
the [six earlier experiments](../../../spikes/research_ux/design_inputs.md)
and the [WS11a probes](../../ws11a/round3/inventory.md). A reference in an
article, test or dev script is a lead to its use. The count alone cannot
establish research necessity, semantic equivalence, or a supported extension.

## What changed since the prior censuses

- The [v0.2.2 export-shape audit](../../../../inst/design/audits/v0_2_2_export_shape_audit.md)
  counted 179 exports and 93 registrations at `8a00a3be`. The current 184
  reflect 12 additions and seven removals. [agreement.txt](agreement.txt)
  names both sets. The scheduler family now appears in the reference index,
  the old `ledgr_backtest()` entry is retired, and the family-first naming
  contract now addresses the ordinary authoring helpers. The retained-return,
  pulse layout, promotion, fill and broker candidates still need their own
  disposition on demonstrated use. This census provides their surface and
  caller evidence.
- The [first WS11 pass](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws11_surface_audit.md)
  counted 182 documented exports at `cd056d51`. Comparing that NAMESPACE
  with the current one gives five additions (`ledgr_adjust_basis`,
  `ledgr_run_preparation`, `ledgr_sweep_strategy`, `ledgr_walk_forward_grid`,
  `ledgr_walk_forward_list`), three retired producers
  (`ledgr_run_completion`, `ledgr_valuation_summary`,
  `ledgr_corporate_action_summary`), and eight printing registrations added.
  The three retired producer names still identify documented result classes
  returned through focused `summary()` reads.
- The [WS11a display inventory](../../ws11a/round3/inventory.md) and
  [Cut 58 replay](../../cut58/ws119/README.md#gallery-replay) cover the comparison
  of printed output before and after the integration. This census adds
  installed dispatch and the concrete public values behind those displays.

E1 supports the existing C10 boundary question. The exports combine
constructors, evidence-bearing operations, fixtures, and projections. A
comparison of two projections needs the class, source, validation and
evidence checks in the H1 review. The family counts leave that decision open.
