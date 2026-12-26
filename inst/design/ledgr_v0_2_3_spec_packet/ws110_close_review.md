# WS110 · Independent close review

Role: record, Type 1
Status: accepted. The maintainer accepted both the framing and focused PASS.
Authority: [WS110 and LDG-3417/3418](tickets.yml) and [briefs](../rfc_cycle.md#briefs).

Codex drafted the brief for the maintainer. Does WS110 meet the two
tickets, and are the inputs independently right? Check the accepted
[design review](ws110_design_review.md) patches, working evidence,
[manifest](../../../dev/bench/cut57/manifest.md) and base code.
Distinguish successor work and return design concerns for Type 2.
Fresh Claude Code Opus 5.5 at high effort after Fable reached its limit.
Read-only review of public files at be7c1d87 plus the working tree.
The reviewer hand-checked bytes and source references. Codex ran the
probes and comparisons. No private inputs shared.

## Round 1 · CHANGES_REQUIRED

The reviewer found all sixteen replacements covered, verified the bar,
header, lifetime, signed-zero and action-mask examples by hand and
confirmed the raw fixture and three envelope controls. Two evidence
gaps remain before WS111. Neither requires reopening the design.

1. Extend [the checker](../../../dev/bench/cut57/check.R) to compare
   ties.csv, extras.csv and envelope.csv, including the identity columns,
   and record reproduction on the pinned base. Separate shell comparisons
   are insufficient as a reproducible checker.
2. Add handwritten membership assertion, trading status with supersession
   and session override predictions to [the oracle](../../../dev/bench/cut57/oracle.R).
   Independently verify before adopting. No candidate-derived bytes.

Optional observations concern an encoder-drift control, instrument rounding
and explicit UTC examples, conditional extra-field conversion teaching,
the default W1 saving and Section 15 wording at cut close. The maintainer
accepted this framing and authorized the third correction for both gaps.

## Focused re-review · PASS

Type 1 brief drafted by Codex for the maintainer. Do both corrections
satisfy the original findings, and did either introduce a defect?
Verify the reproducible comparisons, identity sensitivity and all three
layouts against the accepted manifest. No design change or product edits.

1. [Reproduction](../../../dev/bench/cut57/README.md#execution) matched
   11 CSVs on a fresh rerun of the pinned install. Each of six faults
   failed at the expected columns, including an ID-only change.
2. [Hand framing](../../../dev/bench/cut57/README.md#hand-framing-checks)
   adds three independently calculated standalone rows. All 37 earlier
   lines remain intact. The R oracle matched all 40. Changing the
   supersession target in scratch failed at trading_status alone.

Fresh Claude Code Opus 5.5, high effort, read-only. Both gaps closed.
No new defect or design question. The reviewer traced the file routing
and full comparisons, checked the ID rules and hand-decoded all three
layouts against the manifest. Codex ran the probes and digest checks.
The reviewer did not execute code or recompute SHA-256. The original
37 lines retain their pre-correction SHA-256
`ec6de697155d67ad0cd06acd450d8baa5a95287fa5c581596a257c24d80e20e3`.

The status example encodes one row only. Admission still needs its target
in the fact collection. The supersession mutation was a scratch check.
WS111 owns production comparison and WS113 installed verification.
