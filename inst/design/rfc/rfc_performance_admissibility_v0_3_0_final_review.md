# Performance admissibility and candidate eligibility · final review

Role: record
Status: accepted
Authority: Independent review evidence. The accepted synthesis governs pending work.
2026-12-28. Maintainer-authored briefs. Stage 7 author performance_synthesis.
Stage 8 verifier performance_verify in a separate session. The seed author
recorded the verifier's findings and dispositions. No implementation review.

## First verification · CHANGES_REQUIRED

The independent verifier examined the draft on top of `be46d98b` (original
synthesis blob `ed8646c74f8336addbf0f2e616e80c7f8049aee5`). Three findings
within the [existing decisions](rfc_performance_admissibility_v0_3_0_maintainer_decisions.md)
required clarification. No new design decision.

| Finding | Required correction |
|---|---|
| A warning can put a DONE row in both tables. Ordinary alternatives may also include failures or stops. | Require every ranked member to be eligible DONE. Only the ranked view can authorize choice. Allow the warned row there, including outside the preview. Exercise that overlap. [Issue construction](../../../R/sweep-review.R#L146-L155) |
| The scoring failure wording could read as FAILED over either terminal state. | Distinguish FAILED over DONE from INCOMPLETE over INCOMPLETE with a scoring error and PARTIAL fold. Check error evidence before interpreting missing rates. [Scoring](../../../R/walk-forward.R#L964-L1004) and [fold handling](../../../R/walk-forward.R#L782-L832) |
| A suffix on a joined annotation does not erase source evidence. | Limit the refusal to loss or ambiguity of required fields. Contrast [lost exact status](../../../dev/spikes/performance_admissibility/views.R) with unrelated note.x and note.y. |

The seed author also corrected the Q3 historical citation in the decision
record. LDG-3202 froze sweep parity in Cut 11. LDG-3003 established the
committed withholding rule. The synthesis already distinguished them.

## Independent evidence

The verifier checked package-source equality from `37ec38dd` to `be46d98b`
and ran `verify()` from the [M1 installation check](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/common.R).
Windows x64, R 4.6.1, installed ledgr 0.3.0, DBI 1.3.0, DuckDB 2.0.1,
debug off before load. C locale after startup warnings. Serial, disposable
synthetic stores. From the branch root run
`Rscript --vanilla dev/spikes/performance_admissibility/<file>.R` with
the [probe setup](../../../dev/spikes/performance_admissibility/probe_findings.md).

All ten scripts exited successfully. The verifier recorded the following results.

- `probe`, `views`, `boundaries` and `controls` reproduced the admission
  bypass, prefix Sharpe 19.43737 and mixed wide observations (13 and 4).
  Confirmed saved and verified closed-copy evidence, previous and none.
- `review` and `repeat` confirmed both protected conflicts. `trades` returned
  the stopped candidate's sole +1 win. `scoring` reproduced both fault pairs.
- `windows` and `investigate` confirmed different requested windows and
  different outcomes under changed terminal policy.

Additional control with the package test helper
`availability_snapshot(list(A=c(100,100,103,101,105)))`, q from 0 to 2,
target `c(A=params$q)`, warn on 1, fail on 2, cash 1000, zero cost, seed 8.
Review with `rank_by=rep(z,length(candidate_id))` and `n=1`. The two reviews
for `z=NA_real_` and `z=3` were identical on live, reopened and plain input.
Row 2 ranked second and appeared in issues beside failed row 3. Extraction
from the ranked table by the warned ID succeeded. Merging on ID with another
note column preserved eligibility and explicit failed diagnosis.

Planning `95d0b4f4`, inspection `9088bbf4` and recovery `52456ee4` were
source checks only. The probes exercise the vulnerable package. No new
method, integrated build, worker rerun, suite or release certification.

## Correction verification · PASS

The independent verifier checked synthesis revision 1, blob
`4935b75ccdfd05a17310d98d465f4932f85b7171`. Sections 2–4 and the
verification cases in Section 8 resolve all three findings. The verifier
checked both historical ticket entries and the corrected Q3 citation.
Rerunning the warning and annotation-join control through `Rscript --vanilla -`
and the scoring probe confirmed warned selection beyond the preview, preserved
provenance and failed diagnosis, and both recorded error pairs. No open
correction or Type 2 referral.

## Revision 65 planning check · PASS

The same independent verifier checked the [final synthesis](rfc_performance_admissibility_v0_3_0_synthesis.md)
at normalized Git blob `1d59d333b0ac60cdefd08ed972b8f143b7f61e5b`.
Reversing only the planning note and Section 8 refresh in memory reproduced
the preceding passing blob. This was a planning update during review, with
no further correction.

- Section 8 matches [revision 65](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65).
  Q6 is separately verifiable after Q1. The [inspection amendment](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#public-workflow-audit)
  uses Q6 in the six-task public workflow audit. The [R2 amendment](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/rfc/rfc_documentation_roles_v0_2_3_synthesis.md#public-workflow-teaching)
  covers direct selectors, comparison population, display scope and statistical
  eligibility. Section 10 retains the bounded v0.3.1 design spike.
- Local Cut 58 `9088bbf4..ce98be23` adds completion and comparison print
  guidance and a leading run ID in the fills reader. The cited classifier
  and issue hint were unchanged. No conflict found by source inspection.

One independent Type 1 review, one focused correction verification and one
focused planning check. No open finding. The maintainer accepted
the [synthesis](rfc_performance_admissibility_v0_3_0_synthesis.md) and
this verification at abe45d0d on 2026-12-28, including all three resolutions.
