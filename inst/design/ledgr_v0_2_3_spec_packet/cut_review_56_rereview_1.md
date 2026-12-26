# Cut 56 · Focused re-review of revision 2

Role: record, independent ticket-cut review for v0.3.0
Status: under review. Provisional pending maintainer acceptance of the framing and response together.
Authority: Codex drafted the brief under [Briefs](../rfc_cycle.md#briefs). Only [tickets.yml](tickets.yml) sequences work.

**PASS, provisional** under [Briefs](../rfc_cycle.md#briefs) pending
maintainer acceptance of the Codex-drafted framing and response together.
Independent Codex review, 2026-12-22, working draft at `ed259ed0`.
Scope limited to [F1 and F2](cut_review_56.md).

**F1 · Type 1 · Closed.** Base qualification precedes acceptance
(`tickets.yml:27595–27631`). Both installed 1,000-candidate checks passed
in fresh processes (`dev/bench/cut56/README.md:35–51`). Public calls check
the tied winner, previous pair, test scores and seeds outside the clock
(`dev/bench/timing/protocols/cut56-assembly/workloads.R:15–67,73–78`).
The native comparison includes reopened test economics
(`dev/bench/cut56/verify.R:47–86`). Replay requires all 46 fields and the
entire table, including at 1,000 rows (`dev/bench/cut56/rows.R:8–18`).

**F2 · Type 2 · Closed.** Bulk allocation from plain records before one
tibble decoration beat both alternatives on elapsed time at collapse
2.1.8 and 2.1.9. Explicit indexed writes allocated fewer bytes but added
an R pass over candidates for each field (`dev/bench/cut56/columns.R:42–79`,
`dev/bench/cut56/README.md:55–75`). The choice preserves the warning
update and covers both failure paths. The returned worker record changes
(`R/sweep.R:1534–1542,1606–1616`), so the separate H1 revision 3 gate
applies alongside the installed workflow gates
(`tickets.yml:11974–11984,27645–27668,27693–27715`).
