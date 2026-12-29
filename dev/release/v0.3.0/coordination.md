# v0.3.0 coordination protocol

Role: handoff for the M1 and WS3/WS9 agents from the release lead (Claude),
2026-12-28. Status: [README.md](README.md). Governance, review rules,
maintainer authority and the scope freeze are unchanged. This adds no
approval step and no register.

## Roles

| Who | Owns |
| --- | --- |
| Release lead | Release coordination, integration branch and candidates, numbering, shared planning edits, WS11b Cuts 66–68, C10 recording, WS12, WS13, freeze coordination, machine queue, maintainer reporting |
| M1 agent | Cuts 61–65 (WS122–127) implementation, reviews and qualification; M1 README corrections; integrated M1 regression evidence; the Windows source-binding defect through WS123 |
| WS3/WS9 agent | Correctness A (membership: Cut 69 MA1 and WS132 in Cut 64) and B (Cut 70) proposals and implementation; parity runner ports and the private worker; short-book profiling and resource protocols; Cut 43 measurement preparation; the performance and resource campaign; PMwR qualification and amendment; frozen-build records. Priorities as revised 2026-12-29: see [WS3/WS9 priorities](#ws3ws9-priorities-and-repository-boundaries) |
| WS12 preparation agent (since 2026-12-29) | Isolated WS12 preparation on `prep/ws12-v0.3.0`: documentation reconciliation against R2, Diátaxis, WS11a and WS11b; continued preparation as listed in [WS12 preparation scope](#ws12-preparation-scope). No shipping-source changes, gates, ticket allocations or heavy jobs without the lead |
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
| `ledgr-bench` | External framework comparisons, their methodology, adapters, reference environment, qualification records and publication. Read-only for v0.3.0 work: no commit, push, timed campaign or publication |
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

There is one heavy job at a time on the shared host. Heavy jobs are:
- whole-suite runs, debug comparisons and package checks;
- large real-data workloads;
- timing-harness windows and H1 memory runs;
- large worker experiments.

Announce a heavy job on your branch handoff, or to the maintainer, before
starting it. Timing and memory windows need the host otherwise idle, High
performance on and Balanced restored afterwards. Light work runs any time.
Temporary stores and suite temp go on `E:`.

Queue order as of 2026-12-29:
1. Cut 71 floor-runner check.
2. M1 WS123 qualification.
3. The next combined integration qualification: Cut 67 and WS123, plus
   whatever else has closed.
4. WS3/WS9 untimed PMwR qualification (container; booked, so it doesn't
   overlap a qualification run).
5. Cuts 63, 68, 69 and 70 as they arrive.
6. Cut 64 and Cut 65.
7. Campaign sittings, only on the retained product after Cuts 64, 65, 69
   and 70.

Critical-path jobs take precedence over external benchmark preparation.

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
