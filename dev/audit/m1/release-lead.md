# M1 handoff to the release lead

Role: record
Status: draft
Authority: Coordination only. The release lead owns integration, scheduling,
allocation and coordination. M1 retains implementation, qualification and
independent review of Cuts 61–65. The [packet](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
alone sequences registered work. No release merge or production scope change.

## Branches and evidence

Use plan/m1-v0.3.0 and the two implementation descendants of its registration.
Do not cherry-pick only the product files. Preserve the history and packet.

| Pin | Purpose |
|---|---|
| release/v0.3.0 at 4168ab82 | Cut 58 e062efe0 plus planning through revision 66. Schema 136. Check current tip again at integration. |
| integration/m1-v0.3.0 at 346216d7 | Accepted [combined baseline and probe results](integration.md). Includes audit/m1-v0.3.0 a6da27b7, fix/m1-direct-source 37ec38dd including fix/m1-research-evidence d0534fba, fix/m1-incomplete-reopen 52456ee4 and rfc/m1-performance-eligibility 70ff12a2. These are ancestors. No second application. |
| plan/m1-v0.3.0 | Reconciled revision 66 at 28cdebaf. [Cut 61](cut61.md) and [Cut 62](cut62.md) registered at 4d2089b1. [Shared ownership](ws11b-handoff.md) at 096da92d. [Windows finding](reopen/windows-source.md) at e43e51a6. |
| fix/m1-ws122 at 8237bf58 | LDG-3443 safe retry. Accepted technical review. Compare five publication tables plus native grid owners and nodes, full rollback, later folds and original exceptions. [Evidence](https://github.com/blechturm/ledgr/blob/8237bf58/dev/audit/m1/reopen/admission-verification.md). |
| fix/m1-ws124 at 61ce108a | LDG-3445–3446 admission, population validation and original-axis contiguous subgrid. Accepted technical review including corrections. [Evidence](https://github.com/blechturm/ledgr/blob/61ce108a/dev/audit/m1/research/admission-verification.md). |

The last two pins identify the source under qualification. Do not schedule
dependent implementation on technical review alone. M1 serializes the
installed full debug runs, debug comparison, production controls, build
and check, WS122 first. Reserve separate heavy host windows for WS11b
and WS3/WS9. CI workflow completion lifted the push hold only.

## Integration order and acceptance

1. Reconcile plan with the latest release. Preserve both inspection and
   performance decisions, revision 66, the accepted recovery rules, the
   RFC pipeline and all ticket links. Recheck cut, workstream and ticket
   uniqueness and dependency resolution after every planning merge.
2. Integrate approved M1 work on an isolated candidate. WS122 and WS124
   are independent from 4d2089b1. Resolve tickets.yml and contracts.md
   by workstream. Preserve both sides of test-native-selection.R and
   test-walk-forward-fold-lifecycle.R, including the WS122 helper.
   Repeat installed controls for retry, cross-build audit equality,
   selection and direct provenance. Test both successful and conflicting
   repeats against genuine schema 136 evidence before a format change.
3. WS123 requires independent WS122 closure and formal maintainer
   acceptance. Keep [verified reopening](reopen/implementation.md)
   separate. The Windows finding also affects DONE and unfinished retry.
   Seek a distinct disposition before adding any scope. Keep original
   exception assertions. Never retry affected original research stores.
4. [Remaining M1 proposals](remaining-proposals.md) are reservations.
   WS125 follows accepted Q1. WS126 coordinates semantics and format.
   WS127 depends on Q1 and needs reader reconciliation. Independent close
   per workstream. No new registration implied.
5. Keep Cuts 66–68, WS128–130 and LDG-3452–3455 clear. WS11b P2 owns
   display. P1 follows integrated Cut 62 and owns scoped lookup. P5
   follows integrated Cut 61 and owns exposed fold alignment. Follow
   the [per-file controls](ws11b-handoff.md#shared-surfaces) on integration
   and repeat after Cuts 64–65. Preserve P3 independence, P4 with WS12
   and C10. Complete WS11b before product freeze. Preserve WS12 teaching,
   README rechecks and WS13 certification downstream.

## Cut 64 format coordination request to release lead and WS3/WS9

The [membership investigation](https://github.com/blechturm/ledgr/blob/173cff96/dev/audit/ws3_ws9/correctness_a_membership.md)
distinguishes declaration precedence from proving reconstructed decisions
match the actual strategy universe. A same-width substitution can evade a
width check. The focused Type 2 RFC is authorized. Its mechanism remains
open. A compact per-epoch commitment is one possibility.

- **Before finalizing Cut 64**, exchange the accepted membership disposition,
  integrated schema and reader baseline, affected tables and fields,
  version map, canonical fingerprint inputs, identity predictions and
  independent failure witnesses. Release lead to confirm owners and the
  integration window, including schema files, fixtures and old-store checks.
- **If durable membership evidence is accepted and ready together**, prefer
  one coordinated format boundary. One owner applies the integrated version
  and fingerprint update. Stage both producer/reader pairs and verify them
  separately and together before publishing that format. Never expose
  two incompatible stores under one marker. No specific number chosen.
- **If no durable delta is required**, WS126 still needs its Q3/Q5 transition.
  If timing or semantics prevent a shared transition, return the actual
  tradeoff to the lead and maintainer. Do not assume compatibility, add a
  migration or block unrelated M1 work.
- **Independent proofs.** WS3/WS9 owns membership, collations, equal-width
  substitution, commit and read validation, including full and point reads
  and copied stores as applicable to the accepted RFC. M1 owns performance
  projection, promotion, scoring and stale-rate refusals. Check that either
  kind of damage still refuses with the other evidence intact. Reconfirm
  verified opening, recovery, copies, economic identity and bounded costs
  jointly. Do not infer identity stability from unchanged schema layout.

[WS3 and WS9a referrals](followup/referrals.md) remain open to measurement.
No cache, engine change or publication extraction. Linked investigative
reproduction remains a bounded v0.3.1 design spike.
