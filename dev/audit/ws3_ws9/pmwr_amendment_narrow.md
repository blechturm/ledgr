# Release-side contribution: a narrow amendment for the four PMwR rows

Role: draft, WS3/WS9, 2026-12-29, for the release coordinator to consolidate.
**Not applied.** It edits no planning authority. Until an amendment is
accepted, revision 35's clauses stay operative as written, and a record made
by the bench method does not satisfy its clock and order clauses.

Scope: the four external PMwR rows only (10 x 7200, 1166 x 252, 20 x 23400,
12 x 90 x N100). It replaces the timing clauses of
[the earlier broad draft](pmwr_amendment_draft.md). Bench facts are from
local bench `main` `06fb7c9`, whose plan differs from the public one
([handover, section 3](pmwr_prerequisites.md)).

## What does not change

- **The internal v0.2.2 comparison** stays in ledgr, on the shared timing
  harness, matched and counterbalanced: alternating fresh-process pairs,
  tag `7539be45` against the retained candidate, the same R, DuckDB and
  dependency library in both arms, High performance plan and P-core
  affinity. Nothing here relaxes it. The bench's own v0.2.2 row is an
  independent public version comparison and is never pooled with it.
- The four rows are recorded, not gating. No peer speed threshold.
- The release does not depend on the wider peer campaign, and nothing
  outward is published without the maintainer.

## Proposed text

For the four PMwR rows, the release adopts the bench's method as the bench's
operative plan states it:

1. **Order.** Each engine is timed in its own block: one priming process,
   reported apart, then five fresh timed processes; peers first, then
   ledgr. The order is not counterbalanced. *Stated loss:* an effect of
   order or of slow drift between the PMwR block and the ledgr block is not
   averaged out by design. It is bounded only by the controls in items 2
   and 3.
2. **Compute once.** PMwR's qualified results and its timing for a pinned
   version are computed once and reused. ledgr's own timing is never
   reused: it is measured on the frozen build.
3. **Session drift.** A stored PMwR timing and a ledgr timing from another
   session are different sessions. A ratio between them is stated only when
   both sessions carry their date, host identity, the machine-free statement
   and the host load. Otherwise the row gives absolute clocks side by side
   and says why there is no ratio.
4. **Invalidation.** A stored PMwR result or timing is used only while the
   bench's own identity holds: engine and version, image, input hash,
   launch settings, CPU model and flags, the files that run that engine,
   and for a timing also the host fields, the repetition count and the
   collection and record code. A changed identity recomputes; the row then
   says so. An edit to the ledgr adapter voids the bench's ledgr, sweep and
   v0.2.2 rows and returns to the maintainer.
5. **Ratio admissibility.** A ratio needs all of: the label "same trades and
   balances" on that workload at the measured ledgr commit; both arms
   materializing fills, cash, holdings and equity inside the clock; nonzero
   fills where the workload trades; and item 3. The release does not
   promote a ratio only because a bench record permits one.
6. **Environment.** The rows are measured in the bench's reference
   container. They are never compared with, or pooled into, ledgr's
   Windows-native records.
7. **Pre-release evidence and publication are different things.** An
   untimed qualification or a development timing on an integration build is
   pre-release evidence: it shows the method works on v0.3.0 and is cited by
   record ID and label. The release row is the bench's release run on the
   frozen commit. Neither is a public performance claim.

## Still incompatible, and needing the maintainer

| # | Operative requirement | What the bench does | The decision |
| --- | --- | --- | --- |
| 1 | Revision 35 and D7: counterbalanced engine order | Blocked, with PMwR reused from 2026-12-23 | Accept item 1's stated loss, or require a fresh same-session PMwR block for the release row. The second re-times a stored block, which the bench allows only as a recorded correction |
| 2 | D8: one outside sampler over the child tree, Windows working set and private bytes | In-process Linux resident and high-water size, one process | Accept the bench metric for these rows as a different metric, or drop memory from the PMwR rows |
| 3 | High performance plan and P-core affinity | Container on WSL 2; the power plan is a launcher declaration, not enforced | Accept a declared plan, or require the launcher to set and record it |
| 4 | "The existing qualification pin is 1.3-0"; decision-only, no ratio | 1.3-1; same trades and balances | Record the pin change in ledgr's text. ledgr's documents never did |
| 5 | "Preserve the input content hashes" | The October hashes were never recorded; same recipe and seed, new hashes | Replace the clause with what exists |
| 6 | Evidence at a public commit | The bench's operative plan, adapters, current records and stored timings exist only in eight unpushed commits | The amendment would adopt a method that is not public. Publishing the bench commits is the maintainer's |
| 7 | A timing window the maintainer confirms | The local plan says 600 minutes; the public plan says 180 | Confirm the window before a release run |

Items 1 and 6 decide whether a ratio can appear in the release row at all.
Items 2, 3, 4 and 5 are wording that follows once the direction is accepted.

## What WS3 will check in the bench agent's result

- The four labels at the designated ledgr commit, and that fills are nonzero.
- That PMwR was reused, per manifest, or that a recomputation is stated.
- Every attempt, including failed or stopped ones.
- For a timing: the two sessions' statements under item 3 before any ratio.
- That nothing claims more than item 7 allows.
