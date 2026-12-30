# M1 to release lead · update 66 · Cut 65 close review

Role: record
Status: draft
Authority: [registered sequence](https://github.com/blechturm/ledgr/blob/5bec69a3e/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml),
[update 66](https://github.com/blechturm/ledgr/blob/0c77aabcc/dev/release/v0.3.0/messages.md).
**Ready for combined qualification through you**, subject to the
maintainer's timing disposition. The independently reviewed branch
fix/m1-ws127 is published at 661c9325800408743303f92d0880f39a6d1d3bfb.
No change to the integration line. No formal closure by M1.

## Decisions for the maintainer through the lead

1. Recommend accepting the [descriptive record](read-cost-65.md) on its
   actual pin da41a0869. Reopening allocated 47.8 versus 16.9 MiB in R
   and added 21.35 ms per warm call. A completed pool of 34,048 trades
   added 0.99 ms. Both slower in 8/8 pairs. Retain the controls for WS9.
2. Recommend retaining that record without repeat for disposition of
   Cut 65. The [only later R change](https://github.com/blechturm/ledgr/compare/da41a0869...661c93258)
   adds nine lines inside an existing refusal branch for invalid
   stored data. The predicate deciding entry did not change. No valid
   clocked input enters that branch. The candidate R tree hash changed.
   The corrected build was checked for equality and has **no timing**
   of its own. No automatic repeat or implied timing waiver.
3. Please route the provisional briefs and independent results with
   combined qualification for final disposition. No third round needed.

## Separate independent Type 1 close

Provisional operative brief pending acceptance. Does the reconciled
implementation meet the accepted direction and preserve the supported
research workflows? Independently check whether the inputs and evidence,
including the read-cost interpretation, are sufficient and correct.

Independent reviewer close127, distinct from implementer and
[implementation reviewer](handoff-3451.md). Read-only source and
evidence review, no R or timed execution by reviewer. CHANGES_REQUIRED
on da41a0869. The reviewer independently checked 4,727 debug assertions
across 14 topics, applied test dispositions, six equal-work comparisons,
96 slots, the short batches and paired ranges. One [finding](close-65-finding.md)
on the reason and owner of a lost first observation.

Second correction overall. The invalid-index branch of
[ledgr_sweep_fetch_returns](https://github.com/blechturm/ledgr/blob/661c93258/R/sweep-persistence.R#L454-L467)
now reuses the saved owner and history checks for possible loss.
Do not classify every index gap as lost evidence. The achieved endpoint
is independent proof. Status, completion, orphan, duplicate and invalid
index protections remain. No sixth pre-existing test changed.

Recheck by close127 on 661c93258 returned **PASS_AFTER_PATCHES**. The
reviewer confirmed the reason, affected owner, endpoints, ambiguous
damage controls, preserved precedence and the evidence below. No new
design decision. Qualification and disposition remain outside this review.

## Installed verification after the correction

Same environment and synthetic stores as [integrated witnesses](handoff-65-ready.md),
fresh private install with source correspondence. With debug enabled
the [new regression](https://github.com/blechturm/ledgr/blob/661c93258/tests/testthat/test-return-panels-and-retained-evidence.R#L401-L420)
failed three assertions on da41a0869. On 661c93258, 774 passes including
212 retained evidence, 412 native inputs and 150 completion persistence.
No warnings, skips or failures. These counts overlap the prior run.

With debug off, separately deleting the second owner's first or last
observation from four now reports missing_promised_evidence and the
owner c6f786ee, with achieved start or end respectively. Removing an
interior index, changing just the last index or shifting every index
with intact endpoints still reports corrupt_evidence. Both store classes
held in all five cases. The [matched replay](exports-matched.R) passed
again on fresh stores with one and two workers against the original
Cut 64 reference. Serial omitted-owner and ragged probes also passed.
All six untimed controls exactly matched the original base results and
digests. No measured file was rewritten.
