**Verdict: PASS_AFTER_PATCHES**

Focused Type 1, Cut 41 / WS69 / LDG-3337. Two wording patches remain. No Type 2 issue identified. Locations below refer to [tickets.yml](C:/Users/maxth/ledgr-wt/cut41-removals/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).

P1 (low), decision (3), lines 7432-7440, and sequencing, lines 7558-7560: stale debug-check instructions.

Decision (3) still starts “Four items rest on an invariant or rewrite a comparison” and names A-15, then says “The A-15 check is omitted with that dropped item.” The omission resolves A-15 operationally, but the opening count/list no longer describes the required checks. Sequencing independently says “implement the items file by file with the four debug checks”. An implementer following that instruction could omit A-16 or C-18. Scope, acceptance and WS69's review instruction already use the corrected decision (3) reference.

Replace the opening of decision (3), from “(3) Four items” through “The existing form is the canonical one.”, with:

> (3) The retained A-02, A-13, A-16, A-20 and C-18 edits receive the debug comparisons specified here. Each comparison uses the existing form as its canonical oracle and raises ledgr_internal_error on a difference. A-02 compares the scalar cash test against all.equal() on every evaluation that reaches the tolerance test; A-13 compares the carried key positions against match(); A-20 compares a skipped cursor seek against the full scan.

Leave the following applied F7, F4 and F5 text in place; it specifies A-16, C-18, C-07 and the comparison details. Replace the sequencing phrase:

> implement the items file by file with the debug checks required by decision (3)

P2 (low), out_of_scope, lines 7574-7586: blanket exclusions also exclude listed edits.

The exclusions “the order of a stage's steps” and “publication below the fold” are unqualified. A-07 expressly moves preparation below the skip return; A-06 changes the order of the NULL and inherits checks. C-18 expressly edits the publication constructor ledgr_fill_event_payload(), and C-15 edits the durable sink's publication capability. These are already retained items, not requests to widen the cut. The boundary needs to distinguish their named preparation changes from economic ordering and other publication work.

Replace:

> Any change to stored outputs, carrier schemas, refusals or the order of a stage's steps;

with:

> Any change to stored outputs, carrier schemas or refusals (including their order), or to economic ordering within and between stages; preparation may move or be skipped only as the retained items and decisions (2) to (4) specify;

Replace:

> publication below the fold;

with:

> publication below the fold except the retained C-15 and C-18 edits under decisions (1) and (2);

Checked and found clean:

- Compared all thirteen prescribed blockquote passages in [round 1](C:/Users/maxth/ledgr-wt/quiet-shared/reviews/cut_review_41.md) against their named destinations, normalizing whitespace only. There is no wording deviation: F1 and F2 are in decision (2); F3 is in decision (4), with scope/acceptance qualified; F4 is in decision (3); both F5 passages are in decisions (2)/(3); F6 is in decision (2); F7's replacement paragraph is in decision (3), its exact scope sentence is in LDG-3337, and acceptance/WS69 use the required decision reference; F8 is in decisions (5), (6), (8); F9 replaces decision (10). P1's sequencing phrase was not among round 1's named replacement locations.
- Section 1 has 36 candidates. LDG-3337's per-file retained scope contains 32 distinct IDs, omitting exactly dropped A-15/C-03 and returned A-12/C-01. Their affected files and reasons remain recorded. Decision (1) expressly defers to the drops in (2) and returns in (4); acceptance requires all 36 to be accounted for, not implemented. Decision (11)'s stopping criterion inherits those exceptions. The 36/27/9 figures in measured_inputs describe the original reading list, not the retained implementation count.
- The cut_review summary's 22 holds, ten conditional holds, two wrong and two not-plain verdicts match the round-1 table. Its findings summary preserves the consequential reasons. The worktree copy of the round-1 report is text-identical to the requested shared report.
- Apart from P1/P2, the scope, acceptance, decisions and WS69 review instruction agree. The complete context, boundary index spaces, valuation checks/counters, lot input, memory filtering, feature identity, and sections 2/3 remain protected.

Decisions (5), (6), (7) and (8) can be implemented in one frozen cut-specific script using the existing shared harness. [Cut 40's script](C:/Users/maxth/ledgr-wt/cut41-removals/dev/bench/v0_2_3_cut40_removals/check-pairs.R) already delegates record validation to timing_check(), joins peak sidecars by slot and forms per-cell pairs. The Cut 41 script must add the six-cell completeness checks, unscheduled-cell/count predicate, and foreign_r checks; copying Cut 40 unchanged would not satisfy the draft.

The existing [protocol fields/reader](C:/Users/maxth/ledgr-wt/cut41-removals/dev/bench/timing/protocol.R) and [host annotation](C:/Users/maxth/ledgr-wt/cut41-removals/dev/bench/timing/host.R) provide the required evidence. The [shared checker](C:/Users/maxth/ledgr-wt/cut41-removals/dev/bench/timing/check.R) validates snapshot coverage but deliberately does not reject foreign R. Cut 41 explicitly adds that rejection for both windows. The sixth workload can reuse Cut 40's lifecycle and inputs with schedule = NULL and a distinct work descriptor. There is no intrinsic 41-second slot timeout in the synchronous runner.

Each decision predicate has an independent failure witness. These are arithmetic examples, not executions of a candidate checker. Let elapsed A/A noise be 1 ms in every cell, and use an otherwise passing comparison (twelve -2 ms differences in the main cell, zero elsewhere, no peak rise or foreign R):

| Isolated change | Required outcome |
| --- | --- |
| Regression cell: twelve +2 ms differences | Reject: median 2 > 1 |
| Main cell: twelve -1 ms differences | Reject: saving equals noise |
| Main cell: six -10 ms and six +2 ms differences | Reject: median -4 exceeds noise as a saving, but only six pairs are faster |
| Peak median rise 2 MiB, peak A/A noise 1 MiB | Return before KEEP, even though elapsed rules pass |
| Nonempty foreign_r in one raw row or host snapshot in either window | Return before KEEP |
| Missing required host snapshot | Refuse, even though elapsed rules pass |

An unchanged regression cell and a slowdown exactly equal to noise pass that bound; a zero main-cell saving fails. Thus the corrected tie language is consistent. Host reservation remains an operational requirement; the draft states the sampling limit and does not claim endpoint samples prove continuous absence.

Read the affected contract groups, [AGENTS.md](C:/Users/maxth/ledgr-wt/cut41-removals/AGENTS.md), [tests/README.md](C:/Users/maxth/ledgr-wt/cut41-removals/tests/README.md), the macro-plan authority and RFC record rule against the applied remedies. No new conflict found: contracted production refusals remain, debug comparisons do not authorize economic changes, C-07 uses its local debug argument, provider operations retain their boundary behavior, and no execution-mode branch or test weakening is authorized. Dev checker probes and exact equivalence probes are compatible with the plain-suite rules. The 36-item review is not reopened.

Limits: Git refused status/branch/HEAD queries for ownership; configuration was not changed. The branch and head 90928bf3 therefore remain brief-supplied identities, not independently verified Git results. This reviewed draft wording and harness capability, not a candidate implementation or frozen Cut 41 checker. No timing job, R probe, suite, package check, installation, power-plan operation or private-store access ran. The worktree was read-only; only this report under quiet-shared was written.
