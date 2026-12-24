# Cut 53 · independent review of revision 2

Role: record, independent ticket-cut review for v0.3.0
Status: accepted 2026-12-22
Authority: the maintainer accepted the Codex-drafted framing and F1–F3
together under [Briefs](../rfc_cycle.md#briefs). The [card](tickets.yml)
records the subsequent focused PASS and acceptance of revision 3.
Reviewer: fresh Codex session `cut53_review_r2`
Mode: Type 1
Verdict: CHANGES_REQUIRED

Reviewed release/v0.3.0 at 24299fa7 with uncommitted design work.
[Card](tickets.yml) SHA-256 before recording this verdict was
`a3f716d450d006fab0552621e0736a2562cd323a1b8df6bdc96385ef4850770a`.
Line references below use that draft. The Type 1 review asked whether
the inputs are right and every accepted requirement has an owner and
detecting evidence. The Type 2 review then asked whether the grouping,
dependencies, proposed choices and review points are sensible for
supported workflows. The verdict covers both parts of the cut review.

## F1 · High · Type 1 · A refused feature leaves opening events behind

A researcher starting with a position can encounter a stale definition
after registration. A preparation refusal must leave FAILED, zero
strategy calls, ledger events and equity (inst/design/contracts.md:737–741,
3276–3280, tickets.yml:25552–25558). The runner commits opening postings
and anchors before certification. Its exit guard updates only status and
message (R/backtest-runner.R:231–246,290–315,485–493,536–542,
R/run-resume.R:34–54). Both baseline fixtures and the existing refusal
test start entirely in cash (dev/feature_parity/corpus.R:350,391,
tests/testthat/test-context-feature-path.R:28–30,40–68).

The coordinating agent [reproduced the defect](cut53_baseline.md#opening-position-counterexample)
with a lookahead refusal on both clocks. Assign the correction and a
nonzero-opening regression to LDG-3391 before WS93 closes. Exercise
first refusal, retry and subsequent successful preparation. Preserve
atomic replacement and keep opening postings and anchors together.
Retain the cash controls. This is a defect against a standing rule.

## F2 · Medium · Type 1 · Preserve evidence on both recovery paths

LDG-3392 names DONE reuse and failure after a pulse (tickets.yml:25589–25598).
An INCOMPLETE repeat and a FAILED run with a committed fold both bypass
fresh preparation. Clearing their rows as obsolete would lose the only
record of the selected features (inst/design/contracts.md:1979–1989,
2129–2135, R/backtest-runner.R:390–398,462–467). Extend the existing
repeat and publication recovery cases with a resolved feature and
assert unchanged rows without re-preparation
(tests/testthat/test-persistence-completion-evidence.R:32–60,
tests/testthat/test-persistence-telemetry-and-recovery.R:38–79).
Require the closed-copy test at tickets.yml:25587–25588 to run with TTR
absent from the library, as required by the
[accepted synthesis](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md)
at lines 531–539.

## F3 · Medium · Type 2 · Separate identity checks before freezing WS91 evidence

The standing replay payload includes native SMA, whose fingerprint
will change. The same command then opens the old store. The changed-engine
checker requires all 155 other identities equal and the old store readable
(dev/feature_parity/identity.R:95–101,141–179,
dev/feature_parity/identity_check.R:63–77,108–114). The baseline isolates
an engine change within format 131 (cut53_baseline.md:105–111). That
comparison cannot establish both the candidate's unchanged-definition
refusal and format-132 refusal.

Have LDG-3386 save a separate precompute using only unchanged definitions,
such as returns, before WS92. Have LDG-3390 use that payload against a
freshly sealed matching fixture in the candidate format and verify the
actual old store refuses separately. Preserve the two existing checker
modes on compatible pairs and the independent per-component comparisons
(tickets.yml:11566–11575,25420–25425,25615–25630).

## Grouping and choices

Retain WS91 → WS92 → WS93 → WS94 → WS95. The shared provider claim,
minimum-period comparisons before reclassification, separate preparation
record and final cross-path review are appropriate
(tickets.yml:11576–11594,13299–13333). The proposed defaults fit accepted
Sections 14–15. No accepted design decision needs reopening. The
maintainer should confirm ownership of the opening-event correction
before freezing the cut. Weakening the refusal guarantee would require
separate design review.

## Verification limits

The reviewer traced code and tests, checked both baseline CSV hashes,
inspected fault and identity logs and sampled isolated versus full TTR
0.24.4 windows on uneven and flat data at periods 1, 2, 3, 5, 10 and 20.
No further retained bounded counterexample appeared in that sample.
The review sandbox prevented loading the installed ledgr build. The
live opening-position result is the coordinating agent's reproduction.
The reviewer did not rerun the complete harness, suite or timings.
