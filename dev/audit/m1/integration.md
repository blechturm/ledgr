# M1 on the Cut 58 integration

2026-12-28 · Integration evidence and proposal for maintainer approval.
No reservation, registration, implementation approval or release qualification.

## Combined source

The installed merge `e4bcaa6fbc6aa55f2217fc160d12ca4bfb0bf121` starts
at `e062efe0` (Cut 58, revision 65, schema 136). It includes these histories.

| Tip | Contribution |
|---|---|
| `a6da27b7` | [Original audit](README.md), accepted review dispositions, ownership and performance referrals. Earlier branch status and pending-work descriptions remain historical. |
| `37ec38dd` including `d0534fba` | Closed Cuts 59 and 60, WS120–121, LDG-3440–3442. |
| `52456ee4` | [Recovery design](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md) and [accepted staged proposal](reopen/implementation_review.md), pending implementation. |
| `70ff12a2` | [Performance RFC](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md) and six open routes, pending implementation. |

Only the two completed research cuts change package files relative to
Cut 58. Their two R sources, two topic files and one help file match
`37ec38dd` exactly. The new diagnostic constructor rule adds eleven lines
to the existing contracts. No change to Cut 58's readers, schema, execution,
exports or review evidence. Its own qualification covers its recorded tree.

The register conflicted at the WS119 and LDG-3439 boundaries. Keep the
published close review and populated evidence. Discard the older empty
evidence placeholder. The parsed [register](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
equals the entire Cut 58 register plus the exact two cut, two workstream
and three ticket records from the closed research branch. All 222 added
lines match. IDs are unique. Cuts 58–60 are closed and their children complete.

The release already reconciled the inspection row in
[decisions](../../../inst/design/decisions.md#inspection-reporting-api).
Preserve that row verbatim, including the amended ownership handoff and
contract links. Retain the [revision 65](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65)
inspection and R2 amendments. Mark the existing [recovery route](../../../inst/design/rfc/README.md#incomplete-reopen)
with the required trigger and route labels. All six performance entries
remain open. No route moves to a ticket yet.

## Installed evidence

Windows 11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DBI 1.3.0, DuckDB 2.0.1.
Install a git archive of the merge with `R CMD INSTALL --no-multiarch --no-docs`
to a disposable first library. Use fresh `Rscript --vanilla` processes
from the repository root with `LEDGR_INTERNAL_DEBUG` set before load.
[verify()](common.R) matched installed function bodies and formals. Checked
schema 136. Synthetic local stores only. Never run these retries on a study.

**Cuts 59–60.** Follow [Cut 59](research/verification.md) and
[Cut 60](research/direct_verification.md) probe commands in modes 0 and 1.
For `direct_controls.R`, record on the prior isolated Cut 60 installation
(package source `e3a31fe5`) and compare on this merge, using fresh stores
on each. Do not copy a database across formats.

- `research.R --require-refusal`, `research/conditions.R`,
  `research/direct.R --require-refusal` and the comparison including
  `research/probe.R` passed. Output matched across modes. Five diagnostics
  refused swapped IDs. Reordering and subsetting worked. Both DSR and
  MinTRL refused mixed rows and uniform relabelling. All 108 direct-source
  mutations produced both required classes. Subordinate-only changes preserved
  the objective. A coherent foreign diagnostic still reached and failed
  the independent sweep-source check.
- All 12 valid controls matched exactly, including snapshots, hashes,
  values and eligibility for live, reopened and independent panels. The
  named fixture retained panel hash
  `03295424b1eaca79f0e0bdb5f946552d2b36690cebb9e586bb91f4a3b116d049`.
  This comparison covers those controls only. Cut 58 generated IDs differ
  from older labels.
- Installed `testthat::test_dir` on `tests/testthat` with package `ledgr`,
  `load_package="installed"`, filter
  `^(return-panels-and-retained-evidence|business-objectives)$` passed in
  each mode. Fourteen tests, 145 expectations, no failures, skips or warnings.

**Still open.** Use mode 0. Preserve the historical files. In temporary
copies of [execution.R](execution.R), [reopen.R](reopen.R),
[reopen/probe.R](reopen/probe.R) and the performance probe `investigate.R`,
replace each `ledgr_run_completion(x)` call with
`summary(x, what = "completion")` for the same handle. No assertion changed.

- [retry.R](reopen/retry.R) with `--inject` showed loss of all nine test
  scores on alternate-ID DONE and PARTIAL refusals, injected DONE refusal
  and ordinary bar PARTIAL retry. The run stayed terminal. The session
  became FAILED. [later.R](reopen/later.R) preserved all five tables on
  last-append rollback and resumed an interruption to 36 scores, but
  second-test refusal left only 9 of 18 test scores. Repeating with
  `--require-admission` on retry and `--require-preservation` on later
  failed as expected.
- `reopen/probe.R` failed its `--require-reopen` witness as expected.
  Copied P1 bar stops with zero and two valuations refused. Declared clocks
  opened, corrupt controls refused, reconstruction and recovery worked.
  `reopen.R --ordinary` again reproduced valid P3 rotation refusal.
- Ran all ten [performance probes](../../spikes/performance_admissibility/probe_findings.md)
  including [review.R](../../spikes/performance_admissibility/review.R).
  `controls.R --parallel` matched serial fields, scores and selections with
  two workers. An intact stopped row lost to an eligible candidate.
  Projecting away status admitted its 19.43737 partial Sharpe for promotion,
  including from a detached saved projection. Source status was absent.
  Moving the same ID back to its original grid still caused the expected
  retry conflict when the reviewed population changed.
  Mixed default wide output exposed 13 and 4 returns. The sole exported win
  came from the stopped row. Explicit stopped requests refused.
- In `probe.R` compare `w$candidate_comparison` to the reopened session's
  table before closing. They matched. The finite stopped training score was
  labelled incomplete, unselected, with no test. A separate stopped test
  withheld Sharpe. In `scoring.R`, inspect the reopened comparison for each
  stored session ID beside the by-ID scores. Both injected faults displayed
  failed, including the PARTIAL fold, with live and reopened PARTIAL
  comparisons identical. [Cut 58](../../../R/walk-forward-comparison.R#L90-L115)
  already handles error precedence at `42c77b97`. The RFC's observation of
  missing error input describes an earlier tree. Preserve this repair.
  Training still needs uniform withholding and classification.
- All six README cases matched the [proposed correction](followup/README.md).
  The obsolete distinction remains in README.Rmd. Coordinate the correction
  and render separately with WS12. The [lifecycle trace](lifecycle.R)
  reproduced 18/4/18/19/20 marker checks for fresh/repeat/restart/recover/sweep
  and two fresh initializations. Preserve [WS3 and WS9a](followup/referrals.md)
  and the [revision 61 definitions and limits](followup/revision61.md).
  No cost inference or maintainability recount. The fold loop is unchanged
  from Cut 57. Retain the frame, stages and publisher. The publication
  experiment remains inconclusive.

## Proposed allocation only

Check the register and planner again at approval. These numbers represent
a possible sequence, with no assignment in the packet. Start safe retry and
Q1 on separate tracks from this integrated baseline. Coordinate shared files
and close reviews before depending on another track's work.

| Cut | Workstream and tickets | Scope and dependency |
|---|---|---|
| 61 | WS122 · LDG-3443 | Safe retry first. Separate admission refusal from execution failure in [walk-forward](../../../R/walk-forward.R#L814-L843). Preserve the original condition, handle cleanup, snapshot binding, prior publication and genuine fresh failure handling. Verify both terminal states and later refusal before WS123. |
| 61 | WS123 · LDG-3444 | After WS122 close, reuse the proven stored calendar in [open](../../../R/run-store.R#L1208-L1234) and [reconstruction](../../../R/derived-state.R#L50-L68). No broader proof or schema change. Verify both clocks, corruption, split sources, copies, no callbacks or writes and all retry controls. |
| 62 | WS124 · LDG-3445–3446 | Q1 independently of Cut 61. First validate all supplied members at extraction and promotion including repeats. Then cover review, objective and panel populations and the verified walk-forward row. Preserve failed diagnosis and legitimate full detached views. No mutation on refusal. |
| 63 | WS125 · LDG-3447 | Q6 after WS124 close. Delegate explicit position or unique ID from the full ranking. Require preview consistency and exact ranked-view audit equivalence. Preserve conflicts and warned DONE selection. No implicit winner. |
| 64 | WS126 · LDG-3448–3449 | Q3/Q5 after integrated reader and admission reconciliation. First coordinate a single atomic producer, persistence, reader and format change. Then verify stale evidence refusal, identity deltas, all four projections, scoring and audit retries. Choose the actual format at cut review. No intervening mixed-format release. |
| 65 | WS127 · LDG-3450–3451 | Q4 separate. Reuse Q1 membership proof. Refuse ambiguous wide defaults with IDs and guidance. Then default to completed trades with disclosure and allow named qualified stopped trades. Check zero, unretained, ownership, reopening and objective boundaries. |

The corrective [recovery sequence](reopen/implementation.md) stands.
Q4 does not depend on Q6. Align its readers with Q3/Q5 before integration.
Recheck both tracks against the combined reader
surface and keep the performance changes at a single format boundary. Reconcile integrated inputs before
registration. For each new cut obtain independent coverage and grouping review
and maintainer acceptance. Plan a separate independent Type 1 close per
workstream with the [RFC witnesses](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#8-independently-reviewable-obligations-for-v030).
Escalate unresolved design through Type 2. Existing full verification applies
at implementation. This integration ran no qualification campaign.

WS11b checks the six public workflows before product freeze. WS12 teaches
the verified calls and WS13 repeats integrated checks downstream. Keep linked
investigation as a bounded v0.3.1 design spike. M1 remains open.
