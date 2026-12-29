# Draft amendment: revision 35 and the qualified bench method

> **Superseded for the timing clauses, 2026-12-29.** The release-side
> contribution is now [pmwr_amendment_narrow.md](pmwr_amendment_narrow.md),
> limited to the four PMwR rows. Operational ownership of the PMwR
> prerequisites moved to the ledgr-bench agent
> ([handover](pmwr_prerequisites.md)). This file is kept as the first draft;
> its clause table remains a correct list of what differs.

Role: draft for maintainer review, 2026-12-29. Reconciles
[revision 35](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35)
with what `blechturm/ledgr-bench` actually qualified. **Not applied.** It
edits no planning authority; until it is accepted, revision 35's
comparability restrictions stay operative as written. Facts are from the
[baseline record, part B](baseline_and_pmwr.md#b-pmwr-and-ledgr-bench),
which read the bench repository at local `main` `06fb7c9`. I did not rerun
any bench record.

## What stays

- Four required rows: 10 x 7200, 1166 x 252, 20 x 23400, 12 x 90 x N100.
  Recorded, not gating. No peer speed threshold.
- The record is validated on the frozen build, or its reuse is justified,
  under WS13.
- The broader peer study, its other peers, its report and any public claim
  stay outside the release.
- The full external campaign is not restarted and the release's peer
  requirement is not widened.

## Proposed changes to revision 35

| Clause in revision 35 | Proposed text | Why |
| --- | --- | --- |
| "The existing qualification pin is 1.3-0" | The qualification pin is PMwR 1.3-1 (bench lock file; pinned since 2026-12-22), freshly qualified on every workload against ledgr `f40f158e`. Nothing is inherited from 1.3-0. | The bench repository made the change "at the maintainer's direction and before any release timing". ledgr's documents never recorded it. **To verify before acceptance:** rerun the bench's untimed qualification for the four rows and confirm the recorded labels. |
| Host: High performance plan and inherited P-core affinity | The peer rows are measured in the bench's reference container (Docker on WSL 2, R 4.6.1, DuckDB 2.0.0, collapse 2.1.8, the pinned lock file). CPUs, limits, kernel, filesystem and the declared power plan are recorded per record. Windows-native affinity does not apply inside the container. | The container is the only environment the bench supports. |
| Clocks under D7 | Cold: from process launch through import, input reading, preparation and the run, required outputs in memory, after one priming process per engine reported apart. Warm: another run in the same process on the prepared input, new experiment, new run ID, strategy-dependent preparation recomputed. Five fresh processes; median, minimum and maximum. | The definitions agree with the spike protocol and D7. The priming process is the bench's addition. |
| "Counterbalanced engine order" | Each engine is timed in its own block. A peer's stored timing is reused only while engine, version, image, input, settings, host identity and the files that run that engine are unchanged. | Stricter and mechanical; replaces counterbalancing as the drift control. State the loss: order effects between engines are not averaged out. |
| Memory under D8: one outside sampler over the child tree, Windows working set and private bytes | In-process reads of the Linux kernel's resident and high-water resident size per phase, one process; a live child at a phase boundary refuses the run. | Different metric. Do not compare it with Windows H1 figures. |
| "Preserve the seed ... and input content hashes" | The inputs are regenerated from the unchanged geometry recipe and seed 20260530 by ledgr `a25ec6f2`; their hashes are in the bench's `inputs/SHA256SUMS`. The October files' hashes were never recorded and cannot be recovered. | Says what exists. |
| Peer and workload inventory | The release cites the PMwR rows and, as independent corroboration only, the bench's ledgr v0.2.2 row. The bench's other peers and its added workloads (500 x 1260, the equity-only N100) are outside the release requirement. | Keeps the slice at four rows. |

## Comparability, kept apart

A row states each of these separately. A ratio is admissible only when all
hold, and the release does not promote a ratio merely because a bench record
permits one.

| Level | Meaning |
| --- | --- |
| Same decisions | Decision intent agrees through the penultimate pulse |
| Same trades | Native fill order, quantities, prices and fees agree |
| Same balances | Final native holdings and balances agree |
| Comparable requested outputs | Both arms materialize fills, cash, holdings and equity inside the clock |
| Comparable execution work | Both arms did the intended economic work: fills are nonzero where the workload trades |
| Ratio admissible | All of the above, same environment, same record |

Bench labels at `f40f158e`: PMwR 1.3-1 "same trades and balances" on all four
rows; under 1.3-0 the journal reported the close where the fill happened at
the open, and the row was decision-only.

## What this draft does not settle

- **The within-ledgr v0.2.2 comparison.** By the maintainer's decision it is
  the native Windows shared harness, tag `7539be45` against the retained
  candidate, on matched DuckDB 2.0.0. The bench's v0.2.2 row is
  corroboration. The two are never pooled.
- **A public commit.** The bench's local `main` is eight commits ahead of its
  origin, so the current records are not yet at a public commit. A push is
  the maintainer's.
- **The frozen build on the image.** Whether the frozen ledgr seals on the
  image's DuckDB 2.0.0 is unrecorded. If it needs a new image, every stored
  peer timing is void by the bench's own rule. Probe early with an untimed
  qualification.
- **Requalification.** Every bench record predates Cuts 52 to 58. The ledgr
  and sweep rows are rerun on the frozen build; PMwR's stored timings are
  reusable only if image, host identity and adapter are unchanged.

## Where it would land if accepted

A dated amendment to revision 35 in the macro plan, a matching note in the
peer synthesis for D5, D7, D8 and D10, and the benchmark manual's peer
section. All three are binding planning authorities; this branch changes
none of them.
