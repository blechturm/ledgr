# Handoff to the release lead: WS3, WS9, C3 and the two correctness investigations

From: the WS3/WS9 preparation agent. To: the release lead (WS11b agent,
appointed by the maintainer on 2026-12-29). Based on
`audit/ws3-ws9-v0.3.0` at `173cff96`, plus the commits after it on the same
branch. Product baseline for every observation: `4bbd890d`, equal in `R`,
`src` and `tests` to `release/v0.3.0` at `4168ab82`.

**What moves to you:** release-level integration, scheduling, identifier
allocation and cross-agent coordination. **What stays here:** technical
ownership of WS3 and WS9, of the C3 placement RFC through its stages, and of
both correctness investigations.

Nothing on this branch changes production code, tests, contracts, plans,
tickets, the timing harness or another repository. No production
implementation is authorized for any item below.

## 1. State in one table

| Line | State | Next step | Waiting on |
| --- | --- | --- | --- |
| C3 placement RFC | All nine stages' artifacts exist except routing. [Synthesis](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_synthesis.md) by Codex; [final review](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_final_review.md) PASS_AFTER_PATCHES, all patches applied. Both provisional: their briefs were agent-drafted. | Maintainer accepts the framing and the synthesis; then obligation routing | The maintainer; then you for the routing edits to the pipeline, `decisions.md` and, at transfer, `tickets.yml` |
| Correctness A: membership precedence and decision evidence | Investigation done. Maintainer supports the order-independent ambiguity rule and authorized a focused Type 2 RFC. [Seed v1](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md) written. | Independent Type 2 response | **A response brief written by the maintainer** (the seed author may not write it) |
| Correctness B: shared DuckDB settings | Investigation done, including caller-supplied connections. Maintainer prefers the session-local settings approach. | Maintainer's five decisions, then an implementation proposal for review | The maintainer |
| WS3/WS9 measurement | Matrix, campaign revision 2, runner readiness done. A [draft protocol](protocol_draft/README.md) for the matched v0.2.2 comparison exists and its workloads produce identical fills and final equity on both builds. No authoritative record exists. | Maintainer review of the draft; runner ports; short-book profile scripts | Nothing for the drafts; integration and a machine window for the records |
| Parity anchors | Reproduction rule decided by the maintainer. None of the three runners works on the current product. | Port dense lane, pin runner, private worker; attach observed differences to the accepted list | A working private adapter on schema 136 (your finding E3); M1 integration for the final list |
| PMwR slice | Amendment drafted, not applied. | Maintainer review; then a dated amendment to revision 35 | The maintainer; a push of the bench repository's eight local commits |
| WS13 items | Handed off in writing. | WS13 owner | - |

## 2. Decisions outstanding

| # | Decision | Who | Where it is laid out |
| --- | --- | --- | --- |
| 1 | Accept the C3 synthesis after final verification | Maintainer | The synthesis, when returned |
| 2 | Brief for the Type 2 response on the membership RFC | Maintainer | [Seed](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md), section 9 lists its six questions |
| 3 | Membership: attribution for agreeing declarations; refuse at construction or at first affected pulse; stored commitment or commit-time comparison only; ride Cut 64 | Maintainer, after the response | Same seed |
| 4 | Shared settings: session pin as the primary repair; refusal or a derived pinned connection for caller-supplied connections; scope of statement rewrites; route | Maintainer | [Investigation B](correctness_b_shared_settings.md), sections 7a and 8 |
| 5 | PMwR amendment; whether to verify the 1.3-1 qualification by rerun | Maintainer | [Draft](pmwr_amendment_draft.md) |
| 6 | Apply the dated correction to the mislabelled timing record and the session-identity wording | Maintainer | [Parity readiness, section 3](parity_readiness.md#3-corrections-the-dispositions-call-for-proposed-text) |
| 7 | Machine windows: when, and what to drop first | You, with the maintainer | [Campaign](campaign.md), sections 3 and 4 |
| 8 | Identifier allocation for the pieces in section 4 below | You | - |

## 3. Dependencies between the three tracks

| This work needs | From | For |
| --- | --- | --- |
| Cuts 59 and 60 on the release branch | M1 | Defining "the retained product" |
| Cut 61 integrated | M1 | Any repeated or resumed walk-forward cell, reads on stopped runs. Until then: disposable stores only; a repeated `ledgr_walk_forward()` on a store that holds the session can replace it |
| Cut 62 integrated | M1 | Candidate extraction, promotion and review cells; grids with a failed interior level refuse under revision 66 |
| Cut 64's format decision | M1 (WS126) | Every persisted measurement; possibly the membership commitment ([note](ws126_format_note.md)) |
| Cuts 66 to 68 integrated | You (WS11b) | History-frame and sweep print reads; the snapshot-scoped promotion reader; fold-aligned `wf$test_runs`. Eight recorded benchmark scripts assume a compact `test_runs` or close every element ([list](parity_readiness.md#1-which-existing-workloads-still-run)); they stay as recorded and the new protocol folder carries the tolerant form |
| A working private adapter on schema 136, and the cause of the changed snapshot hash | You (E3) | Every private-data cell and the private parity gate |
| The accepted C10 boundary | You | Taken as given. Nothing here moves code across it |

| Others need from this work | For |
| --- | --- |
| Read cost per reader (cold, repeated, rows decoded against used, peak) | Your reader dispositions, where material |
| Elapsed time and materiality of the 18 marker reads and the second diagnostic initialization | M1's lifecycle referral. Measurement targets; their removal is not pre-approved |
| The membership tie rule and the settings repair before the freeze | Both are release-blocking by the maintainer's classification |
| Whether repeated validation is material | M1's H110 trigger |

Order that follows from this:

1. M1 Cuts 59 to 62 and WS11b Cuts 66 to 68 integrate.
2. The two correctness repairs are designed, reviewed, implemented and
   verified. They touch `availability-*`, `fold-loop`, `diagnostic-decoder`,
   the store gate and the connection opener: check for file overlap with
   Cuts 61, 62 and 66 to 68 before grouping.
3. Cut 64 (format) lands, carrying the membership commitment if accepted.
4. Parity rehearsal on the combined product; unexplained differences
   resolved before any authoritative timing.
5. The measurement campaign on the retained product.
6. Freeze, one lake rebuild, frozen-build reruns, PMwR rows, WS13.

## 4. Allocation needs (nothing reserved)

Held by others: M1 Cuts 59 to 65, WS120 to 127, LDG-3440 to 3451; WS11b
Cuts 66 to 68, WS128 to 130, LDG-3452 to 3455. This work has used and
proposes no identifier. A sizing for your allocation, not a reservation:

| Proposed piece | Kind | Likely size |
| --- | --- | --- |
| Membership tie semantics (refusal, byte order for attribution, contract text) | product, correctness | one workstream, 2 to 3 tickets |
| Membership evidence correspondence (commitment or commit-time comparison) | product, correctness; format if the commitment | one workstream, 2 to 3 tickets; joins or follows Cut 64 |
| Session pin at the connection opener; caller-supplied connections; short list of statement rewrites | product, correctness | one workstream, 3 tickets |
| Integrated timing protocol, A/A record, economic-work check | evidence and scripts | one workstream, 2 tickets |
| Parity ports and the accepted-differences list | evidence and scripts | one workstream, 3 tickets |
| Grid, walk-forward, read, snapshot and resource records | evidence | one or two workstreams |
| Findings and dispositions under rule 16 | review record | one ticket |
| Record corrections (mislabelled baseline; identity wording) | documentation | one ticket each, or one chore |

Two or three cuts would hold these: one correctness cut per defect (or one
for both if file overlap allows), and one measurement cut. Whether the two
correctness repairs share a cut is yours and the maintainer's to decide.

## 5. Format implications

| Change | Format |
| --- | --- |
| Membership tie refusal; byte-order attribution | None |
| Membership evidence, stored commitment | **Bump.** Proposed to ride Cut 64. See the [note for WS126](ws126_format_note.md) |
| Membership evidence, commit-time comparison only | None |
| Session pin; caller-connection handling; statement rewrites | None |
| Everything in the measurement campaign | None. But Cut 64 voids every persisted measurement taken before it |

## 6. The measurement campaign

[Campaign, revision 2](campaign.md). 862 processes, 14.0 hours of exclusive
machine time in four sittings (3.3, 3.0, 3.3 and 4.3 hours), all estimates.
The maintainer reserved 12 to 15 hours in principle, after integration and
after the correctness repairs. Drop order to reach 12.0 hours is stated there.

What a sitting needs from you: no other R session on the host, the High
performance power plan with affinity `0xFFFF` (the shared runner refuses
otherwise; Balanced is restored afterwards), and for the third sitting the
other agents' large runs stopped. Per-attempt maintainer approval for H1.

What can proceed now without a window: runner ports, the protocol draft, the
short-book profile scripts, the parity ports, the bounded-grid calibration
design, the H1 registration draft.

## 7. Things to know before scheduling anything on this machine

- Three agents shared one host during this work; about 28 of 63.7 GiB were
  free. Each worker process starts DuckDB with 24 threads.
- A v0.2.2 arm needs the pinned DuckDB 2.0.0 library
  ([procedure](tools/install_duckdb_pin.R)); v0.2.2 has no workaround for the
  DuckDB 2.0.1 fault and one failed slot invalidates a harness window.
- A matched timing cell must show the intended economic work ran. A v0.2.2
  arm that traded nothing once produced plausible timings here.
- Installed builds for experiments live outside the repository under
  `ws3-ws9-env` (release baseline, v0.2.2, pinned DuckDB 2.0.0).

## 8. Where everything is

Start at [README.md](README.md), whose update section lists every artifact.
The RFC files are under `inst/design/rfc/` with the prefixes
`rfc_persisted_data_execution_placement_v0_2_3_` and
`rfc_membership_authority_evidence_correspondence_v0_3_0_`. Probes and their
observations are under `dev/spikes/persisted_data_placement/`,
`dev/spikes/membership_axis/` and `dev/spikes/shared_settings/`.
