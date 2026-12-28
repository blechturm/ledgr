# WS11b agent D: H4 and H1 surface review, private adapter audit

Agent-drafted by Claude from the maintainer's brief. Read
`E:/ledgr-tmp/ws11b/briefs/common.md` (binding) and the maintainer brief.

You own maintainer-brief **Section 8 (Investigation D)** and **E3 (private
adapter audit)**. Area folder: `dev/audit/ws11b/surfaces/`; scratch
`E:/ledgr-tmp/ws11b/surfaces/`.

- **H4:** all seven areas the brief lists. Start from
  `inst/design/audits/v0_2_2_export_shape_audit.md` (the original H4/H1
  findings) and the macro plan's WS11b section. For each area: the real
  callers and research tasks, the public alternative, and a recommendation
  (Keep / Improve documentation / Simplify / Consolidate / Retire / Defer)
  with its reason and the rejected alternative. Use an actual private
  Sharadar sweep and promoted run where the area is a research workflow
  (validation, objectives, sweep filtering/review, walk-forward inspection);
  the private adapter and data live under `<private-research>` =
  `<home>/ledgr-research` (read its README and the
  `project_private_sharadar_runs` rule: aggregates only, outputs on E:). Use
  independent synthetic examples for teaching/developer helpers (synthetic
  PIT generation, indicator development, signal helpers).
- **H1:** the six overlap rows in the brief's table and the
  `strategy_identity` digest-vs-record naming question. For every proposed
  simplification or retirement, establish each item the brief lists (real
  caller, working replacement, semantic and class equivalence, source and
  validation differences, error and corruption behaviour, resource and read
  costs, effects on documented workflows and companion consumers) with an
  executed comparison. Two functions sharing a private helper is not
  redundancy. Note: Cut 58 made `ledgr_run_fills()` return the columns of
  `ledgr_results(bt, "fills")` with `run_id` first.
- **E3:** the private Sharadar adapter and the crypto adapter/spike
  (`dev/spikes/crypto-readiness/` and `<private-research>`): which public
  ledgr APIs they call (counts and names), any private `ledgr:::` or
  undocumented-structure use on current production paths versus historical
  probes, vendor concerns leaking into core, and the public capabilities they
  would need for independent maintenance. Run their current production entry
  points against the installed baseline where practical (aggregates only).

Deliver `README.md` with the H4 table and H1 table first (area, callers,
alternative tested, recommendation, reason, rejected alternative, M1 status),
then the E3 assessment, then the evidence index. Committed evidence: public
call shapes and aggregates only.
