# WS13: parallel execution plan, forecast and recurring workload

Role: planning record. Release lead, 2026-12-30, 11:04. Answers
`maintainer_instruction_ws13_parallel.md`. For WS13 it supersedes sections
2, 6 and 7 of `forecast_2026-12-30.md`. Nothing here is authorized by being
listed. All figures are planning estimates.

## Answer

1. **Earliest technically credible tooling readiness: January 4.**
2. **Expected under the parallel arrangement: January 6 to 7,** at the
   freeze.
3. **What prevents earlier:** two of your decisions in sequence (the cut
   for parts B and C; the disposable repository), the identity record
   LDG-3463 for one adapter, about 20 hosted runs of an hour each, and
   review rounds. Not agent capacity.
4. **Delay WS13 adds to publication after freeze: none to one day,** if the
   tooling is ready by January 8. The four to five days between freeze and
   publication belong to frozen-build evidence, documentation and your
   cold read.
5. **Publication: January 11 to 12 is reachable again. I expect January 12
   to 13.**
6. **A routine later release:** about half a day of release engineering
   after the candidate is ready, with 45 to 90 minutes of your attended
   time, against 123 to 216 hours once in v0.3.0.

One structural fact drives the plan: **the tooling has to be in the frozen
candidate.** The certification workflow, the publication workflow and the
publication script are certified and published from the candidate's own
copies. Tooling that lands after the freeze changes the candidate commit.
So "ready at freeze" is the right target and nearly a requirement.

## 1. Four parallel sessions

Temporary assignments inside the release lead's workstream. Each session
is one bounded Codex run with its own branch and worktree, from
`integration/v0.3.0`. No session edits another's files.

| Session | Owns (and nothing else) | Can start | Needs from others |
| --- | --- | --- | --- |
| **A, floor** | `dev/bench/v0_2_3_install_floor/`, `DESCRIPTION` | Now, through Part A's own process | Nothing |
| **B1, workflows** | `.github/workflows/R-CMD-check.yaml`, new `.github/workflows/certify.yaml`, a shared site-build step under `.github/actions/`, `tools/check-readme-example.R` | After the cut for B and C is registered | A's restore command; B2's record call |
| **B2, evidence and certificate** | New `tools/gate-record.R`, `tools/release-certificate.R`, `tools/release-records.R`, the gate list, fixtures under `dev/release_tooling/`, the census inventory | Same | LDG-3463's record format, provisional until accepted |
| **C, publication** | New `tools/publish.sh`, `.github/workflows/publish.yaml`, `.github/workflows/pkgdown.yaml`, the rehearsal material | Same | B2's certificate fields; B1's artifact names |
| Documents | Contract, playbook, register convention | At the close, by the release lead with one short Codex run | All four |

**Interface contract, written and frozen before the sessions start**
(`ws13_interfaces.md`, one page, mine to write after the third review):

- artifact names and hash files for the tarball, the site bundle and the
  evidence pack;
- the fields of a per-job record and of `certificate.json`;
- the floor's restore and verify commands and their exit codes, with
  "unavailable" distinct from "wrong version";
- the gate list (ID, class, owner, conditional or not);
- the publication record's fields.

**Integration.** I merge the four branches into one tooling branch, run
the hosted scratch runs from it, and bring it to `integration/v0.3.0` only
after its reviews. None of these files is touched by Cut 65, WS136 or the
lint cut, except `DESCRIPTION`, which only session A changes.

**Capacity.** Four sessions beside M1, WS12, the bench specialist and
WS3/WS9's two delegated runs would be about eight to ten Codex sessions at
once. Six ran today without trouble. I do not know your Codex allowance
before its reset on January 5; if it is tight, B2 and C can share one
session, at a cost of about half a day.

## 2. What can be built before the candidate exists

| Component | In advance | With what | Still needs the real candidate |
| --- | --- | --- | --- |
| Shared checks and certification workflow | All of it | Hosted scratch runs on today's integration tree | One green run on the frozen candidate; G1 needs the lint cut, G7 needs WS12 |
| Artifact transfer and identity checks | All of it | The same runs; an altered byte as the control | — |
| Per-job records, certificate, failure classes | All of it | Synthetic records: complete, missing field, lost job, skipped conditional gate with and without reason, second attempt | — |
| Registered-record adapter | Most | The committed records as they are today | The records of the frozen build |
| Terminal-evidence adapter | The transport and its refusals | The existing diagnostic run's output as a provisional record | LDG-3463's accepted record and constructor |
| Publication script: verification, provenance, refusals | All of it | Dry-run against scratch certification runs; a changed script and a changed workflow as controls | — |
| Publication: real writes, recovery, site transfer | Only on the disposable repository | Your separate authorization | First real use at release |
| Floor | All of it | The Cut 64 candidate | One confirmation on the integrated candidate |
| Census, contract and playbook text | Drafts | The current workflows and documents | Final comparison at the cut |
| Configuration inventory of production | Read-only now | GitHub's API | — |

Synthetic records are development fixtures only. Every binding record is
produced on the integrated or frozen candidate.

## 3. Decisions that would let work start earlier

| # | Decision | Why it gains time | Recommendation |
| --- | --- | --- | --- |
| 1 | Part A's proposal, as soon as it has its independent cut review (today) | Session A can then implement tonight | Decide it the day it arrives |
| 2 | One cut for parts B and C with three workstreams (B1, B2, C), proposal and briefs tonight or tomorrow morning | One acceptance instead of three | Yes |
| 3 | **Scaffolding before registration:** after a third review without design defects, may B1, B2 and C start on scratch branches with synthetic fixtures while the cut proposal is reviewed and registered, nothing merged before registration? | About half a day to a day | Yes for all three; it departs from "cut, review, then implement", so it is yours to grant |
| 4 | **Hosted scratch runs** in the production repository: pushes to `cert/scratch-*` and `evidence/scratch-*` branches that trigger the new certification workflow. No dispatch, no environment, no deployment, no setting | Without it nothing in B1 can be exercised | Yes |
| 5 | The disposable repository: who creates it, under which account and name, after the bounded plan (tomorrow) | The publication's real writes and D11's six outcomes wait for it | Decide when the plan arrives; creation is yours |
| 6 | Your Codex allowance until January 5 | Sets three or four sessions | Information only |

## 4. Resource-based forecast for the tooling

Calibration from this release: a Codex implementation of an ordinary cut
takes 0.5 to 3 hours of running time (Cut 65 today: both tickets in about
30 minutes; Cut 68 and WS135: 6 to 8 hours to close including reviews and
qualification); a read-only Codex check 5 to 45 minutes; a combined local
qualification 50 to 60 minutes; your decisions minutes to an hour by day
and none at night; first independent checks of new material fail about
half the time. The hour figures of the estimate are sizes, not durations.

| Kind of resource | Part A | B1 | B2 | C | Note |
| --- | --- | --- | --- | --- | --- |
| Agent effort (size, h) | 10–18 | 25–42 | 19–33 | 26–46 | 80–139 in all |
| Independent review (size, h) | 4.5–8.5 | 10–17 | 9–15 | 11–19 | 34.5–59.5 |
| Productive running time of the session | 3–5 h | 10–16 h | 5–9 h | 6–10 h, plus 4–6 h rehearsal | Parallel |
| Local machine, shared | 2–3 runs of 35–60 min, one under WSL | — | Minutes (terminal clones) | — | Not beside a window or a night |
| Local machine, exclusive | None | None | None | None | |
| Hosted runs | 0 | 10–14 runs of 45–70 min | 3–5 | 4–6, plus the rehearsal's | About 20 to 25 run-hours, in parallel, queue of minutes |
| Your attended time | 1–2 h | 0.5 h | 2–4 h | 5–10 h | 8.75–17 h |
| Hand-offs | Proposal, close | Cut, close | Cut, close | Cut, repository, rehearsal approvals, settings, close | Each waits for you once |

**Critical path of the tooling** (dates are the expected case; no
contingency inside the steps):

| Step | Day | Waits for |
| --- | --- | --- |
| Third review; Part A proposal and its cut review | Dec 30 | Gate session over |
| Interface contract; proposal and briefs for B and C; their cut review | Dec 30–31 | Review sound |
| Acceptance, registration; sessions start | Dec 31 | You |
| Implementation with hosted scratch runs | Dec 31–Jan 2 | Hosted run cycles |
| Implementation reviews and one correction round | Jan 2–3 | Reviewers |
| Disposable repository created; rehearsal | Jan 3–5 | Your authorization; your approvals during it |
| Terminal adapter finished on LDG-3463's record | Jan 3–4 | LDG-3463 accepted |
| Close reviews; tooling merged into integration | Jan 5–6 | You (closes) |
| **Tooling ready** | **Jan 6–7** | |
| Production settings and bootstrap on `main` | Jan 7–9 | Your separate authorization |
| Evidence clones, certification run, publication | Jan 10–13 | Frozen-build evidence, documentation, cold read |

**Contingency, counted once for the whole workstream:** one failed review
round on one part (half a day) and one GitHub behaviour that does not work
as assumed (one day). With both, readiness is January 8 and publication is
unaffected. With a second failed round or a design defect in the third
review, readiness passes January 8 and publication moves day for day.

**Earliest credible (January 4)** assumes scaffolding from today
(decision 3), acceptance of the cut on December 31 in the morning, the
repository authorized by January 1, and no correction round.

## 5. Remaining risks to publication on January 11 to 12

1. The freeze itself: the gate record today, LDG-3463's attribution, the
   campaign nights. A day later at freeze is a day later at publication.
2. The third review finding a design defect: a further round returns to
   you.
3. The site bundle's unchanged deployment. It is first exercised on the
   disposable repository, around January 4.
4. Your attended time between January 3 and 10: rehearsal approvals,
   settings, bootstrap, closes, the nights' go-aheads and the cold read
   fall together.
5. The tooling changing after the freeze. A defect found in the rehearsal
   after January 6 forces a new candidate commit.

## 6. Recurring workload from v0.3.1 on

Assumes the tooling is accepted and works as rehearsed. To be validated by
the v0.3.0 rehearsal and publication.

**What a routine release looks like.** The product work ends with an
integrated, qualified candidate, as today. Then: an agent runs the two
terminal clones and pushes the screened evidence (under an hour); pushes
the candidate to a `cert/` branch; one hosted run of about an hour builds
once and runs every gate; you read one status table; you dispatch the
publication, approve it once in the environment, and read the read-back.
Nothing is rebuilt, no tag is moved, and "is it green?" has one answer.

| | v0.3.0, once | Each later release | Only when triggered |
| --- | --- | --- | --- |
| Agent effort | 80–139 h | 3–6 h: evidence clones and screening, candidate push, closeout record | Floor refresh after a dependency change: 3–6 h. Publisher change: 2–4 h with a new bootstrap |
| Independent review | 34.5–59.5 h | 1–3 h: closeout and census difference | Review of a changed gate or publisher: 1–3 h |
| Local machine | A few shared hours | Under 1 h | Floor proof: 1–2 h |
| Hosted | 20–25 run-hours | 1–2 h | — |
| Your attended time | 8.75–17 h | 45–90 min: certificate, approval, read-back | Ruleset or environment change: 1–2 h with the six outcomes again |
| Elapsed, candidate to published | — | Half a day | — |
| Upkeep of the tooling | — | 4–10 agent hours per release cycle: action versions, runner images, R releases | A new gate: one job, one census row |

**Unchanged by WS13,** and still most of a release: cut reviews, combined
qualifications, timing gates and campaign nights, parity, identity
transitions, documentation, your cold read.

**Against the v0.2.2 procedure** (the playbook's release order; I have no
measured duration for that release day):

| Then | With WS13 |
| --- | --- |
| The same code checked in up to four sequential CI passes: branch, dispatched full tier, `main`, tag | One certification run |
| The package rebuilt in each pass; the site rebuilt on `main` | One build; the certified bytes are published |
| The tag moved by force-push to the green commit | The tag created once and protected |
| "Green" decided by reading several runs against a list | One certificate that refuses a missing result |
| The Release assembled by hand | Created by the publisher with verified assets |
| A retry by judgement | One recorded retry, bound in the certificate |

## 7. Estimated against actual

Kept here, beginning now. Running time, not size.

| Item | Estimated | Actual | Note |
| --- | --- | --- | --- |
| Read-only sizing of the tooling (Codex) | 30–45 min | 7 min | Dec 30 |
| Independent check of the alternative, twice (Codex) | 20–45 min each | 8 and 3 min | Both NOT SOUND |
| Union-hash repeat (Codex, with R) | up to 2 h | 10 min | |
| Cut 65 implementation, both tickets (M1, Codex) | 8 h | about 30 min to a reviewed local tip | Witnesses on the integrated tree still owed |
| Part A proposal draft | 30 min | | |
| Part A independent cut review | 45 min | | |
| Third review of the architecture | 30 min | | |
| Session A implementation | 3–5 h | | |
