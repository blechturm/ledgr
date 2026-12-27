# M1 independent review and correction record · 2026-12-27

Historical evidence stays at 00c8afd0. These reviews used Windows x64,
R 4.6.1 and the private installed d22beb29 archive with debug off. Its
package tree matches e2caaa78. The project library alone had an older
ledgr. Use an isolated install ahead of dependencies and the commands in
[the audit](../README.md). No integrated Cut 58 claim.

## Audit · Type 2 · audit_review

Agent-drafted brief accepted with response by maintainer. How well do
the findings, evidence and recommended dispositions hold up against
supported use and the contracts? Rerun relevant probes, challenge assumptions
and identify needed changes. Exclude the terminal spike.

**REVISE.** The independent reviewer verified installed sources and reran
the six non-spike probes, including both rotation fixtures and red witnesses.
The original D1 assessment understated a normal workflow failure. A2 also
has a second detectable contradiction. Both are added below. B, C, D2,
D3 and F stand subject to their existing limits. Acceptance of REVISE
does not amount to approval of repairs or closure of M1.

* **D1, high, ordinary calls.** [Retry fixture](https://github.com/blechturm/ledgr/blob/b4f814c5/dev/audit/m1/reopen/retry.R).
  Run `Rscript --vanilla dev/audit/m1/reopen/retry.R` at b4f814c5 on
  disposable stores only. Six bars, a three-day train and three-day test,
  a single selection and a fully funded rotation at 50.01 and 150.01.
  The same public request, seed and recorded selection should retain the
  achieved result. Instead, PARTIAL session and fold with 9 train and 9
  test scores become FAILED with 9 train and **zero test scores**.
  The INCOMPLETE run still exists. DONE retry retains all scores.
  Independently reproduced by the author. R/walk-forward.R:746-770 reuses
  through R/run-store.R:1189-1215. The reader error enters failure publication
  at R/walk-forward.R:278-310,1172-1219. See
  [restart](../../../../inst/design/contracts.md#contract-execution-walk-forward-folds).
  Include identical retry and score preservation in the reopening RFC.
  On an affected build avoid retrying such sessions against original stores.
  This is more consequential than inability to inspect one run.
* **A2, high conditional impact, edited object.** [Two-family fixture](https://github.com/blechturm/ledgr/blob/a9f7ab51/dev/audit/m1/research/probe.R).
  Run `Rscript --vanilla dev/audit/m1/research/probe.R` at a9f7ab51.
  Replacing every negative-panel summary hash with the positive panel's
  leaves the original nested hash. Both candidates lose eligibility in
  each numeric family. R/business-objective.R:691-718 keeps only the
  summary source. Independently reproduced by the author. An all-row
  equality check cannot reject uniform relabeling. A separate bounded
  RFC is authorized for the extra evidence requirement. No native mixing
  observed. Neither this proposal nor the accepted checks authenticate
  coordinated alterations of scores and every identity copy.
* **A1** also requires contradictory input. It misreports identity/order,
  without a witnessed numeric reassignment. **C** add removal of the unused
  ctx_pos read in the P4 header at R/fold-loop.R:593 to the [comment-only
  list](../ownership.md). No runtime change or new workstream.
* The independent calendar investigation (calendar_review, provisional
  Type 2) asked how to establish authoritative clocks and achieved evidence
  across configurations. It reproduced P3 and day-one/day-three P1 stops,
  confirmed reconstruction with holdings on both clocks and identified
  the differing lifecycle qualifiers. The maintainer approved RFC initiation.
  [Seed](https://github.com/blechturm/ledgr/blob/b4f814c5/inst/design/rfc/rfc_incomplete_reopen_v0_3_0_seed.md).

## Terminal publication · Type 2 · spike_review

Agent-drafted brief accepted with response by maintainer. Assess
[terminal_publication](../../../spikes/terminal_publication/closeout.md)
against the protocol and Stage D. Rerun, gut one path and diff. What do
parity and existing timings justify and where does the comparison fall short?

**Inconclusive, retain.** Independent rerun from repository root with
`Rscript --vanilla dev/spikes/terminal_publication/` followed by each of
probe.R, check.R, check.R --gut and summarize.R (existing CSV only).
Unchanged package, empty parity diff, checker exit 0. Gut exited 1 on DONE
versus terminal status. An independent one-unit mutation of a rejected
target in just the extracted arm also failed live equality on both stored
and public values despite equal counts. Eight cases matched on compared
surfaces. Six aliases held on 90 pulses, both sinks. Wide appends were
65,278 and 514. Second-append failure left zero events, equity and completion
rows, plus one separate diagnostic. Both arms share the P3 reopen defect.
The limited memory case exercises the handler directly, sweeps request Inf.

The 37-field view narrows access but duplicates an inventory. Aliases do
not prove lifetime or absence of later copies. Full values compare live
between arms. The summary diff cannot exclude common regressions. Commit
ec0c92f6 bundles charter, probe, fork and evidence without a named reviewer.
A later independent check cannot establish original execution order or a
pre-frozen oracle. Treat this as limited evidence under spike protocol §3.

Four warm 8 × 257 pairs give median durable publication +1.0 ms and total
+49.8 ms (total range −56.6 to +89.9 ms), within observed A/A variation
from two pairs. All four warm sweeps favored extraction. A single small
shape, shared host, cumulative peaks, two allocation pairs and allocation
attribution excluding handoff cannot establish neutrality. No new timing
campaign. Close the experiment with the current publisher in place.
