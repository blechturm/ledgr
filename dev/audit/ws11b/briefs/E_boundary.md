# WS11b agent E: coupling map, companion boundaries, indicator case study

Agent-drafted by Claude from the maintainer's brief. Read
`E:/ledgr-tmp/ws11b/briefs/common.md` (binding) and the maintainer brief.

You own maintainer-brief **E2, E5 and E6**. Area folder:
`dev/audit/ws11b/boundary/`; scratch `E:/ledgr-tmp/ws11b/boundary/`.

- **E2:** for each plausible companion boundary (at least: indicator
  adapters (TTR), validation and diagnostics (PBO, DSR, effective trials,
  objectives), reporting and visualisation (prints, plot), research
  utilities (synthetic data, signal helpers, indicator development), the
  Sharadar and crypto adapter seams, ledgr.ml seams), measure production code
  size (lines in `R/` by logical responsibility, not file), public entry
  points, direct and indirect dependencies (DESCRIPTION Imports/Suggests and
  the call graph), internal helpers each needs, shared validation and
  identity rules, S3 classes and dispatch, test and documentation
  responsibilities, and maintenance cost. A static call graph is a lead: verify
  edges in source. Reconcile with revision 61 (`macro_plan.md#revision-61`)
  and the M1 ownership map / advisory comparison on `audit/m1-v0.3.0`
  (find them with `git -C <home>/Documents/GitHub/ledgr show
  a6da27b7 --stat` and `git ... ls-tree -r a6da27b7 --name-only`). A large
  module is not by itself an extraction candidate. No automated complexity
  check or enforcement. Write `coupling.R` (reproducible measurement) and
  `coupling.md`.
- **E5:** the seven candidate boundaries in the brief's table, each answered
  against the accepted direction the brief lists (do not reopen those without
  concrete contradictory evidence). Agent D audits the private adapters
  (E3); use its findings when available but do your own code-side analysis.
- **E6:** the mandatory indicator case study exactly as the brief lists:
  exported constructors and helpers counted separately from catalogue
  entries; adapter implementation, tests, docs and CI responsibilities;
  trace certification, binding, segment dispatch, inspection and dependency
  provenance; what an ordinary external `ledgr_indicator()` definition can
  reproduce (run an executed comparison of one TTR adapter output against an
  ordinary external definition); what would need internal knowledge or a new
  extension contract; identity implications of catalogue-only changes;
  record Cut 58's provider-attestation duplication referral
  (`dev/audit/cut58/closeout/referrals.md` section 2). Label every talib
  estimate as an estimate. No implementation or catalogue expansion.

Deliver `README.md` with findings first, then `coupling.md`, the E5 table and
the E6 case study, then the evidence index.
