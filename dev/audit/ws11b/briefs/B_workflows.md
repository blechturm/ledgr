# WS11b agent B: the six research workflows

Agent-drafted by Claude from the maintainer's brief. Read
`E:/ledgr-tmp/ws11b/briefs/common.md` (binding) and the maintainer brief.

You own maintainer-brief **Section 6 (Investigation B)**, including the four
WS11a research questions (aligned indicator histories, actual indicator
inputs, held-out candidate evaluation, parameter sensitivity) and the
explicit revision 65 lens. Area folder: `dev/audit/ws11b/workflows/`;
scratch `E:/ledgr-tmp/ws11b/workflows/`.

Start from `inst/design/ledgr_v0_2_3_spec_packet/ws11_research_exercise.md`,
`ws11_surface_audit.md`, `dev/spikes/research_ux/` and `dev/audit/ws11a/`
(including `round3/`). Reuse their fixtures. Read revision 65 in
`inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md` (`#revision-65`) and the
inspection RFC amendment (`#public-workflow-audit` in
`inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md`).

For each of the six tasks, write and run against the installed package one
probe script (`task1.R` ... `task6.R`) that does the task the shortest correct
way through public help and documented operations, recording its output.
Then answer every question the brief's Section 6 lists for that task, and
mark each step that needed internals (the brief's list: nested records,
private attributes, handle ownership, list positions, manual identity
transfer, console parsing, reconstructing a known association, undocumented
tables, internal parameter/evidence representation).

Other agents own detail you should only touch at the task level, not repeat:
walk-forward navigation, resource ownership and promotion provenance (agent
C1); programmatic sweep analysis, multi-instrument decision explanation and
indicator discovery (agent C2). Note where a task depends on them.

Task 5 touches the M1-owned Q6 operation
(`ledgr_sweep_review(...) |> ledgr_candidate(1)`): record what the Cut 58
baseline does today and mark it `pending-M1`; read M1's accepted decision
from `rfc/m1-performance-eligibility` and `audit/m1-v0.3.0`.

Deliver `README.md` with the six-workflow findings table first (task, shortest
example, prerequisites, next-question operations, manual reconstruction,
information lost, live vs reopened, ordinary-R usability, fact vs inference,
limitations, classification, M1 status), then the four WS11a questions, then
the revision 65 assessment, then the evidence index. Include, per task, the
verified shortest public example for the WS12 handoff.
