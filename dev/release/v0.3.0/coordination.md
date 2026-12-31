# v0.3.0 coordination protocol

Role: handoff for the M1 and WS3/WS9 agents from the release lead (Claude),
2026-12-28. Status: [README.md](README.md). Governance, review rules,
maintainer authority and the scope freeze are unchanged. This adds no
approval step and no register.

## Roles

| Who | Owns |
| --- | --- |
| Release lead | Release coordination, integration branch and candidates, numbering, shared planning edits, WS11b Cuts 66–68, C10 recording, WS12 oversight, WS13, freeze coordination, machine queue, maintainer reporting. Since 2026-12-29 also cross-repository scheduling, dependency coordination, baseline designation and evidence handoffs with ledgr-bench and ledgr-research |
| M1 agent | Cuts 61–65 (WS122–127) implementation, reviews and qualification; M1 README corrections; integrated M1 regression evidence; the Windows source-binding defect through WS123 |
| WS3/WS9 agent | Correctness A (membership: Cut 69 MA1 and WS132 in Cut 64) and B (Cut 70) proposals and implementation; parity runner ports and the private worker; short-book profiling and resource protocols; Cut 43 measurement preparation; the performance and resource campaign; internal regression analysis and the matched v0.2.2 comparison; the release-side assessment of PMwR evidence and of the amendment; frozen-build records. PMwR operations moved to ledgr-bench on 2026-12-29. Priorities as revised 2026-12-29: see [WS3/WS9 priorities](#ws3ws9-priorities-and-repository-boundaries) |
| WS12 preparation agent (since 2026-12-29) | Isolated WS12 preparation on `prep/ws12-v0.3.0`: documentation reconciliation against R2, Diátaxis, WS11a and WS11b; continued preparation as listed in [WS12 preparation scope](#ws12-preparation-scope). No shipping-source changes, gates, ticket allocations or heavy jobs without the lead |
| ledgr-bench agent (since 2026-12-29) | In `blechturm/ledgr-bench` (checkout `<home>/ledgr-wt/ledgr-bench`, `main` at `06fb7c9`): external framework comparisons, benchmark infrastructure, PMwR qualification, comparative methodology and external evidence. Keeps its repository's technical integrity and design obligations. No bench push, no publication, no timed campaign without the maintainer. See [ledgr-bench handoff](#ledgr-bench-handoff-and-pmwr-transfer) |
| Maintainer | Scope, semantics, API, RFC and cut acceptance, release-branch merges and pushes, freeze, certification, publication |

## WS12 preparation scope

The maintainer accepted the three editorial samples as editorial direction
on 2026-12-29 (`508e9a01`, with verification and handoff at `e180713d`;
after a rebase the published, content-identical commits are `dd246512` and
`ee01b6e8`, which the planning links use): a
run, then explaining an unexpected result, then inspecting the same evidence
independently from a received file. This is not final WS12 acceptance.
Continued preparation is authorized for:

- Strategy Basics and Portfolio Targets;
- indicators and feature preparation;
- data import and snapshot creation;
- existing hidden-setup and visible-code corrections;
- execution semantics, reproducibility and research methodology;
- troubleshooting, discovery and reference-help proposals;
- sweep and walk-forward teaching, as those product changes land;
- README, NEWS and navigation proposals, with their owners (see the
  ownership table).

**Update, 2026-12-29:** the maintainer accepted the editorial direction of
WS12's 12 article drafts at `053361e1`. Authorized next: detailed editorial
revisions, more purposeful visualizations (each still under the M7 sign-off
rule), and explicit resource-lifecycle teaching (`close()` and handle
ownership). WS12 also owns the before-and-after gallery for the console
presentation exception (`maintainer_decisions_2026-12-29.md`). API
ergonomics findings stay routed through revision 67.

Also authorized:
- the approved M7 portfolio-composition illustration in Reading a Run, in
  ggplot2 and documentation-only, adapting the blechturm.com plot
  conventions with provenance. No production plotting API, theme package or
  new dependency.
- Documentation-driven API findings: kept in the WS12 handoff and routed
  through the planning amendments of 2026-12-29 (H141, H001, the v0.3.1
  research-workflow investigation, C9 inputs). The immediate teaching fixes
  are WS12's: consistent `close()`, fewer conversions, the
  explanation-history route for refusals, and less manual re-entry of dates
  and IDs.

## WS3/WS9 priorities and repository boundaries

The maintainer revised the mandate on 2026-12-29. Priorities, in order:
1. **Critical path:**
   - Cut 69 (MA1), Cut 70 (B) and WS132;
   - the long-window snapshot worker;
   - Cut 43 measurement preparation.
2. **Ahead of integration:**
   - parity runner ports and the private worker;
   - short-book profiling;
   - resource measurement protocols.
3. **External slice:**
   - PMwR qualification reconciliation;
   - the four external PMwR rows.

| Repository | Owns |
| --- | --- |
| `ledgr` | Internal regression measurements, matched v0.2.2 comparisons, profiling, parity, performance gates, release qualification |
| `ledgr-bench` | External framework comparisons, their methodology, adapters, reference environment, qualification records and publication. For v0.3.0 work: local handoff commits on `coord/release-v0.3.0` only; no push, timed campaign or publication |
| `ledgr-research` | Private data preparation and research workflows (the adapter port is authorized) |

- **PMwR qualification:** the maintainer authorized bounded, untimed
  qualification against an identified integration build, booked through the
  machine queue, with isolated external records and cache directories.
- **PMwR amendment, still to accept:** counterbalancing stays for internal
  regression measurements; the four external PMwR rows use ledgr-bench's
  compute-once method. It must address:
  - cross-session drift;
  - invalidation;
  - ratio admissibility;
  - pre-release evidence versus formal publication.

  Peer performance stays descriptive, with no speed threshold. The lead
  reconciles it with revision 35, WS3 and WS13 once accepted.

**Two kinds of dependency.** Preparation (drafts, ports, protocol folders,
untimed probes on disposable stores) needs only the current integration tip
and may run now. Execution (definitive timing, campaign sittings, records on
the retained product) waits for Cuts 64, 65, 69 and 70 to integrate.

## ledgr-bench handoff and PMwR transfer

**Repository boundaries, as revised 2026-12-29:**

| Repository | Owns |
| --- | --- |
| `ledgr` | Internal regression assessment; matched v0.2.2 comparison; A/A calibration; dense-oracle and pin-outcome parity; short-book profiling; Cut 43 performance gates; WS132 measurement; memory, worker scaling and resource qualification; interpretation and acceptance of external evidence for release purposes |
| `ledgr-bench` | External framework comparisons; public-API-only benchmarking; peer adapters and qualification; reference container and locks; comparative workloads and inputs; timing and memory methodology; comparative records, reuse and invalidation; eventual public reporting |
| `ledgr-research` | Private data preparation; the Sharadar adapter and private input registry; private workflows and workers. Release qualification protocols that use private inputs stay governed by ledgr. No private data enters ledgr-bench |

**Handoffs without a bench push:**
- The bench agent commits its handoffs **locally** in its checkout, on a
  branch `coord/release-v0.3.0`, as
  `coordination/release-v0.3.0/handoff-<date>.md`. It does not push. The
  release lead reads them with `git -C <home>/ledgr-wt/ledgr-bench
  show coord/release-v0.3.0:<path>`.
- The release lead's messages to the bench agent stay in this branch's
  `messages.md`. The bench agent reads them from GitHub or the shared local
  repository.

**PMwR transfer, from WS3/WS9 to ledgr-bench:**
- **WS3/WS9 hands over:**
  - its evidence inventory (`baseline_and_pmwr.md`, part B);
  - the methodological discrepancy analysis;
  - `pmwr_amendment_draft.md`;
  - its outstanding questions and the release requirements.

  All of this is already on `audit/ws3-ws9-v0.3.0` and on the integration
  line under `dev/audit/ws3_ws9/`.
- **ledgr-bench takes over the operations:**
  - verify the bench revision, lock, adapter and qualification records;
  - run the authorized untimed qualification against the designated
    product;
  - establish native trade and balance agreement and the comparability
    classes;
  - verify that the retained product runs and seals in the reference image;
  - apply and document reuse and invalidation;
  - prepare reproducible evidence at a named revision.
- **WS3/WS9 keeps** the assessment of whether that evidence meets WS3's
  release obligations.
- **No duplicate qualification runs or inventories.**
- **Both specialists acknowledge the handover in writing:** WS3/WS9 on its
  branch, ledgr-bench in its local handoff.

**Handover confirmed, 2026-12-29.**
- WS3/WS9 acknowledged on `audit/ws3-ws9-v0.3.0` at `437a6030`, with
  `pmwr_prerequisites.md` and `pmwr_amendment_narrow.md`.
- ledgr-bench acknowledged in local commit `1f83d41` on
  `coord/release-v0.3.0`, `coordination/release-v0.3.0/handoff-2026-12-29.md`.
- Record correction: the eight bench commits are public; bench `main` at
  `06fb7c9` was pushed on the maintainer's instruction, and CI is green. The
  reference image is still unpublished.

**Bench specialist now runs on Codex (maintainer, 2026-12-29).** The role
moved from a Claude session to a Codex session for compute allocation.
Ownership, authorizations, restrictions and reservations are unchanged, and
nothing is re-run because of the transfer.
- The outgoing agent's handover is local commit `c716c25`
  (`coordination/release-v0.3.0/agent-handover-codex.md`).
- **Channels are files only.** The release lead writes to `messages.md` on
  this branch; the bench agent answers with handoff files on
  `coord/release-v0.3.0`. Direct session messages no longer reach the bench
  specialist; urgent items go through the maintainer.
- **Results received.** The untimed PMwR qualification (handoff 2, local
  commit `1580df9`) is with the release lead and WS3/WS9: four rows, same
  trades and balances, against `b5f06b03`.
- **Baseline.** The bench's designated baseline stays `b5f06b03`. The
  integration tip has moved on (`71fd1ab4`), but no interim tip is named for
  requalification. The next named build will be the integrated Cut 64
  candidate or the frozen build, announced here.

**PMwR amendment** (consolidated by the release lead):
- ledgr-bench gives the benchmark-side assessment; WS3/WS9 gives the
  release-side assessment.
- Direction: keep the matched, counterbalanced internal v0.2.2 comparison,
  and adopt the bench method for the four external PMwR rows with
  compute-once where its reuse conditions hold.
- Address:
  - drift and timing order;
  - comparability and memory definitions;
  - invalidation and ratio admissibility;
  - development qualification versus publication.
- No speed threshold; the wider peer campaign stays outside v0.3.0.
- Revision 35's clauses stay operative until the maintainer accepts.

**Designated product baseline for external work:** the current
`integration/v0.3.0` tip (now `b5f06b03`), until the retained product
exists. The lead announces each new baseline and any invalidation here.

## How we exchange work

0. **Never rewrite published history** (no rebase or force-push of pushed
   commits). Other records cite your SHAs; merge the integration tip in
   instead.
1. Each agent publishes to its own branch. Nothing local or uncommitted
   counts until it is pushed.
2. When a cut, workstream or decision package is ready for integration or
   for the maintainer, publish a short handoff on your branch, for example
   `dev/audit/m1/handoff-<cut>.md`, and say so in your report to the
   maintainer. It needs:
   - the published tip and its base;
   - the accepted proposal and review records;
   - the qualification outcome;
   - product and identity changes;
   - files touched;
   - deviations;
   - remaining revalidation;
   - open maintainer decisions.

   Link existing records rather than restating them.
3. The release lead fetches, inspects and integrates. The lead never edits
   another agent's branch or worktree.
4. Numbering: send proposed scope and grouping to the release lead before
   reserving. The lead checks collisions and registers through
   `tickets.yml` after maintainer approval. There is no second register.
5. Shared planning files (`tickets.yml`, macro plan, roadmap, `decisions.md`,
   RFC pipeline, contracts index): propose hunks on your branch. The lead
   serializes them onto one planning base.

6. **Startup check for delegated work** (maintainer, 2026-12-30). Before
   you record unattended delegated work as running, confirm that the
   process has begun executing and is making progress: its session header
   and first output lines, or a first file written. A launch command that
   returned is not evidence. Look once after launch and once more at the
   first point where output is due. No monitoring tooling. Reason: on
   2026-12-30 two delegated Codex jobs were found never to have started,
   eight and two hours after launch, because the CLI waited on an open
   input stream.
7. **M1 polls the plan branch** (maintainer, 2026-12-30): about every 20
   minutes during bounded waiting periods of up to eight hours, for the
   rest of its v0.3.0 responsibilities. This changes cadence only. The
   release lead keeps issuing numbered updates, reads M1's handoffs at
   each checkpoint, and flags to the maintainer any occasion where M1
   needs his intervention or a manual reactivation (for example after a
   waiting period has run out).

8. **Order to protect when machine or Codex capacity is short** (maintainer,
   2026-12-30): (1) economic parity and correctness; (2) campaign
   preparation for night 1, including shared dependencies; (3) campaign
   preparation for night 2, particularly the private observer and the
   shared dispatcher; (4) the measured dependency floor and remaining
   product qualification; (5) WS136 and the certification tooling, while
   keeping their necessary readiness dates. The release lead's own
   sessions yield first.
9. **Codex on the private side** (maintainer, 2026-12-30): Codex sessions
   under WS3/WS9 may read and edit the private source code in
   `ledgr-research` for campaign preparation. No vendor rows, individual
   observations, private input identifiers, raw database contents,
   credentials or sensitive diagnostics may reach agent context, in
   normal output, errors, logs or fixtures. Real-data steps that cannot
   meet this stay with the existing authorized operator. Private products
   stay on E:. Nothing private enters public ledgr or ledgr-bench.
10. **Exclusive periods never open on a clock time alone** (maintainer,
   2026-12-30): they open on his word that the host is free, the release
   lead's message and a numbered update.

11. **Model allocation and Claude consumption** (maintainer, 2026-12-30):
   the release lead on Fable until the remaining reset is used, then on
   Opus; WS3/WS9 stays on Fable; M1, WS12 and ledgr-bench on Codex Astra;
   delegated implementation, investigation, testing and independent
   review on Codex Astra by default, with focused Claude reviews where
   model diversity, persistence correctness, a provider limitation or an
   existing requirement justifies one. Both Claude sessions aim to use
   about 35 to 40 percent less than in the preceding 24 hours: judgement,
   methodology, significant findings, integration and escalation stay
   with them; routine execution, evidence collection, comparison tables
   and first drafts go to Codex; no re-reading of unchanged material and
   short intermediate reports. Handoff records stay current enough for
   an orderly transfer. Resets: Claude weekly January 3, 14:00; holiday
   allowance ends January 4, 01:00; Codex weekly January 6, 02:48.

12. **Codex model selection** (maintainer, 2026-12-30 evening; verbatim in
    `maintainer_decisions_2026-12-30.md`, "Sixteenth message"). Applies to
    newly delegated Codex work and at natural task boundaries; running
    sessions are not interrupted to change model. Default: **Sol, medium
    reasoning**. Start with the least expensive suitable model. This
    replaces the "Codex Astra by default" wording of item 11 for new
    delegations.

    | Model, reasoning | Use |
    | --- | --- |
    | Astra, high | Architecture, economic correctness, complex debugging, substantive independent reviews (release-critical correctness, methodology, evidence integrity, publication provenance), persistence integrity, residual parity attribution, lint equivalence |
    | Astra, medium | Complex implementation, performance engineering, qualification methodology |
    | Sol, medium | General implementation, campaign drivers and bounded corrections, dependency floor, certification workflows, union sweep execution, documentation preparation, bounded investigations |
    | Sol, low | Documentation, straightforward evidence reconciliation, routine verification, routine mechanical confirmation where the review rules allow |
    | Luna, low | Mechanical edits and lint cleanup, test execution, evidence collection, records and inventories |
    | Terra | Visual inspection and rendered presentation |

    Escalate one tier when complexity appears, a contract needs
    interpreting, a finding may touch economic correctness, persistence,
    reproducibility or release integrity, or repeated attempts would cost
    more than stronger reasoning. **Changing the model does not reset a
    correction counter.** No review is omitted, weakened or turned into
    self-review for capacity reasons. If a requested model or reasoning level
    is unavailable, take the closest suitable one or report it; never fall
    back silently to Astra high. Separate mechanical execution from judgement
    where that is cheaper; prefer existing deterministic scripts. Planning
    guide, not a quota: about a quarter Astra, over half Sol, the rest Luna
    and, for visual work, Terra; about ten percentage points of the weekly
    Codex allowance per day until the reset on January 6. No tracking
    framework: say so when capacity becomes a concern or when lower-tier work
    is generating disproportionate correction rounds.

13. **Temporary Codex budget and concurrency limit, until the reset on
    January 6, 02:48** (maintainer, 2026-12-30 evening; verbatim in
    `maintainer_decisions_2026-12-30.md`, "Twenty-second message").
    - **At most three Codex sessions active at once across the whole
      release**: delegated sessions of the release lead and of WS3/WS9, and
      the persistent specialists M1, WS12 and ledgr-bench while they are
      working. Parked sessions, unattended deterministic scripts (a
      calibration, a suite run) and hosted CI do not count while they use no
      inference. A ceiling, not a target.
    - **Slots.** The release lead allocates them. Standing allocation: one
      for the release lead, one for WS3/WS9, one floating, assigned by the
      release lead in a message or a numbered update. Nobody starts a session
      beyond its standing slot without that assignment. M1, WS12 and
      ledgr-bench say in a handoff when they start and stop working.
    - **Budget in percentage points of the weekly allowance**: remainder of
      December 30: 2; December 31: 11; January 1: 11; January 2: 9;
      January 3: 8; January 4: 7; January 5: 7; reserve 6, usable only with
      the maintainer's approval. Unused points carry forward; the release
      lead may move points between days. The reported allowance governs, not
      token counts; the maintainer supplies readings.
    - **Order of protection**: product correctness and completion; mandatory
      qualification and parity obligations; campaign preparation the accepted
      obligations need; certification and publication tooling; release
      documentation. Discretionary investigation waits.
    - **Not changed**: every qualification requirement, review obligation,
      reviewer independence and depth, acceptance authority, data
      restriction. Capacity is no reason to waive, shorten or close early.
      An obligation that does not fit goes to the maintainer with its
      schedule consequence. Work is not moved back to Claude to compensate.
    - Morning and evening checkpoints carry four lines: allowance remaining,
      use against budget, sessions active and planned, schedule risk.

14. **Claude allocation and consumption, until the weekly reset on Sunday,
    January 3, 14:00** (maintainer, 2026-12-31; verbatim in
    `maintainer_decisions_2026-12-31.md`, "Twenty-ninth message"; replaces
    item 11 where they differ).
    - Release lead on Opus. WS3/WS9 on Fable for campaign preparation,
      parity, private-data boundaries and measurement operations.
      Exceptional independent reviews (material economic correctness,
      difficult architecture) may use Fable; routine reviews and delegated
      execution stay with Codex under items 12 and 13.
    - Daily targets across all Claude sessions: about 20 points of the
      weekly all-model allowance and about 25 points of the Fable allowance.
      Reading at 10:55 on December 31: 76% and 93% remaining. No
      discretionary Fable reset is left. The maintainer supplies readings at
      the morning checkpoints; reassessment on January 1.
    - No increase in Codex consumption follows from this.

## Integration line

The integration line is a dedicated branch, `integration/v0.3.0`, started
from `release/v0.3.0`. Each closed and qualified cut merges into it in
dependency order, the lead resolves conflicts semantically, and the
smallest sufficient integrated check runs. The release branch moves only on
maintainer authorization. New specialist work bases on the latest
integration tip once it is published. Proposed order:

1. `integration/m1-v0.3.0` (Cuts 59–60, accepted).
2. Cut 61 WS122, then Cut 62 (WS124). Each lands as it closes.
3. Cut 66 (independent).
4. WS123 (closing Cut 61); Cut 63.
5. Cut 67 (after 62) and Cut 68 (after 61), each reviewed separately.
6. Correctness A and B repairs, Cut 64 (one format transition), Cut 65.
7. Integrated revalidation, then the candidate for the definitive campaign.

## Shared files

| File or surface | Owners, in landing order | Rule |
| --- | --- | --- |
| `R/walk-forward.R` | WS122 → WS123 → Cut 68 | Cut 68 changes result assembly only; the session writer stays with M1 |
| `R/walk-forward-inspection.R` | Cut 62 (single-test row) → Cut 68 (reopened view, prefix check) | Hunk-level reconciliation |
| `R/run-store.R`, `R/derived-state.R` | WS123 (and the Windows source binding) | WS11b does not touch these |
| `R/promotion-context.R` | Cut 62 (compact projection) → Cut 67 (by-ID lookup) | Keep the compact audit equal |
| `R/sweep.R`, `R/sweep-review.R` | Cut 62 (admission) and Cut 66 (print call sites) | Cut 66 rebases onto Cut 62 if 62 lands first |
| SQL retrieval surfaces | Correctness B | Coordinate before broad statement rewrites |
| Stored format | WS126 (with A if needed) | One transition |
| Lifecycle, promotion, candidate, selection and persistence topic tests | All of the above | Hunk-level; never weaken another cut's witness |
| Contracts, help, NEWS, planning indexes | Each cut owns its own; the lead serializes | — |

## Machine queue

The release lead books every heavy job. Since 2026-12-29 (maintainer, after
a clean trial recorded in `qualification_q4.md`) jobs fall into three
kinds:

1. **Exclusive.** Controlled timing, A/A calibration, the Cut 43 gate
   window, H1 and resource measurements, rehearsals read for unit times,
   and any PMwR timing. The host is otherwise idle: no other R process, no
   render, no container. High performance on, Balanced restored afterwards.
   Their existing isolation rules apply in full.
2. **Shared, at most two at once.** Correctness work: combined
   qualifications, package checks on Windows and in WSL, whole-suite runs,
   debug comparisons, parity, identity, fixture and mutation verification,
   store rebuilds and targeted renders. Each job has its own source
   archive, library, temp folder on `E:` and WSL directory, one driver and
   one log. A failed job is rerun alone before the failure is read. A job
   that peaks above about 8 GiB books alone. No test setting or product
   thread setting is changed to make room.
3. **Light.** Topic files, small probes, reading logs and editing. They run
   beside kinds 2 and 3, never during an exclusive window.

Announce a heavy job to the release lead before starting it. Temporary
stores and suite temp go on `E:`.

Queue order, updated 2026-12-29:
1. Combined qualifications as work arrives: Cut 70 and WS135 (q5), then
   Cut 63 and Cut 68.
2. Cut 64: independent reviews of LDG-3448 and LDG-3458, the joint pin's
   combined qualification, then the Cut 43 gate window (exclusive).
3. Cut 65 and WS136, then integrated revalidation and the identity record.
4. Parity and store rebuilds on the Cut 64 candidate (shared).
5. The release campaign: two unattended nights and a reserve (exclusive).
6. Integrated qualification and required release measurements on the
   retained product.
7. The ledgr-bench untimed PMwR qualification (container), in the first
   idle window, booked through the lead. It never displaces items 1–6.
8. Discretionary external benchmark preparation and any timed campaign, the
   latter only with the maintainer's authorization.

The maintainer's priority order:
1. correctness implementation and qualification for integration;
2. Cut 64 dependencies (WS132, Cut 43 measurement readiness);
3. integrated qualification and required release measurements;
4. required external qualification and evidence;
5. discretionary external work.

Idle windows may be used for lower items. External work never delays
freeze, certification or publication beyond accepted obligations.

## Documentation ownership (from 2026-12-29)

| Surface | Owner now | Rule |
| --- | --- | --- |
| Vignette sources (`vignettes/*.qmd`) and committed renders (`*.md`) | WS12 preparation drafts on its branch only | Shipping vignettes change only through a registered cut. Final re-render runs once on the frozen product with a pinned toolchain (WS12/WS13); see the [render classification](README.md#render-classification-matched-baseline-2026-12-29) |
| README | M1 for README correctness obligations; WS12 preparation for editorial drafts | WS12 drafts on its branch; M1's corrections land first; the lead serializes |
| Reference help (roxygen in `R/`, `man/`) | The cut that owns the function | WS12 preparation proposes help edits as a list or diff on its branch; the lead routes each to the owning cut, or to a WS12 cut after freeze |
| NEWS | Each cut owns its lines; P4 (the `provenance` removal line and the release-notes rule) is WS12's | WS12 preparation drafts the NEWS inventory and P4 text; the lead integrates it |
| pkgdown configuration and site, including the home-page exception | WS12, after freeze | Preparation may investigate and propose; the site build is a heavy job |
| Design documents and indexes | The lead serializes | WS12 preparation reports inconsistencies; it does not edit planning files |
| Documentation verification (render check, README check, site check) | WS13 at certification; WS12 at final | Preparation runs only light, single-article checks against an installed build, outside the machine queue's heavy windows |
