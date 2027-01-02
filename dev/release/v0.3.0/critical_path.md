# Critical path from freeze to publication, v0.3.0 (2027-01-02)

Role: planning record of the release lead. Authorizes nothing. Replaces the schedule parts of
`forecast_2026-12-30.md`. Product: [product_freeze.md](product_freeze.md).

## Answer

**Documentation is the longest chain, and the rest joins it at two points.** The publication
rehearsal needs one fully green certification run, and that run needs the final rendered guides.
The commit that is published must contain both the documentation and the Cut 74 tooling.

The last forecast, January 15 to 17, is neither confirmed nor replaced. A date follows when WS12
has listed its tasks; no measured basis for the documentation work exists today.

## The chain that decides the date

| # | Step | Waits for | Who |
| --- | --- | --- | --- |
| 1 | Revise the documentation proposal: tasks, dependencies, sessions | Memory window closed | WS12, one Codex session |
| 2 | Accept the documentation cut | 1 | **Maintainer** |
| 3 | Write articles, help, shared pages and design records | 2. Articles and help preparation can run side by side; shared pages go one after the other | WS12 |
| 4 | Approve the plots the guides need | Before they are drawn | **Maintainer** |
| 5 | Render once on the frozen product; check links, archive, site and the replaced tests | 3, 4 | WS12 |
| 6 | Cold read | 5 | **Maintainer** |
| 7 | Green certification run, then the publication rehearsal in a disposable repository | 5 and chain A | Release lead; **maintainer** approves each step |
| 8 | Final commit; two terminal clones; certification of that commit | 6, 7, chain B | Release lead |
| 9 | Publish: release, then website | 8 | **Maintainer** approves twice |

## Chains beside it

| Chain | Steps | Needs |
| --- | --- | --- |
| **A. Cut 74 tooling** | Publisher and certification checks built and reviewed, last correction running (update 148); then playbook, census and a hosted trial run | Codex only; does not wait for documentation |
| **A2. Rehearsal target** | Disposable repository, its settings, its public markings | **Maintainer's** separate approval. Useful once A is reviewed |
| **B1. Worker memory** | Done on 2027-01-02 at the second attempt (update 147) | Nothing |
| **B2. H1** | Scripts found, reuse confirmed; shared-mode preparation runs (update 148); then one window | The two-line worker change and the window need the **maintainer** |
| **B3. Sealed store** | Done on 2027-01-02 on the frozen build (update 148) | Nothing |
| **B4. PMwR comparison** | Four rows timed on the frozen build and one control run of about 25 minutes | A short quiet slot on the machine; ledgr-bench. Acceptance of the amendment follows its prerequisites |
| **B5. Remaining records** | Which earlier records hold for the frozen build; v0.2.2 and parity are settled | Reading only |
| **C. Second machine** | The handoff example on a machine with none of the sender's paths | Step 5; which machine is not settled |

B2 and B4 use the same machine and cannot overlap a window. Chain A and the writing in step 3 can
not run beside a window of B2 or B4.

## What is known about duration

| Item | Figure | Basis |
| --- | --- | --- |
| Certification run on GitHub | 55 to 72 min | Three incomplete runs; a green one has not been timed |
| H1 window | 45 min, more with a rehearsal before it | WS3/WS9's assessment; final figure to come |
| Cut 74, remaining agent work | 7 to 11 h | A guess of 2026-12-31 |
| Rehearsal | one day; 6 starts, 3 approvals, 1 rejection | Approved reassessment of Cut 74 |
| Documentation, PMwR slot | not known | To come from WS12 and ledgr-bench |

## Codex

Points left by day: January 2 nine, January 3 eight, January 4 and 5 seven each. At most three
sessions at once. Order of use: WS12's revision, chain A, then the accepted documentation tasks.
If they compete, documentation goes first, because it decides the date; chain A must be reviewed
before step 5 ends.

## Risks to the date

1. The documentation cut is larger than one or two days of Codex budget.
2. The reused H1 scripts fail on the frozen build. Then they need a correction and a new review.
3. H1 or worker memory finds something that needs a product change. That reopens the freeze.
4. The first green certification run or the rehearsal shows a GitHub behaviour the plan assumes
   but has not seen (section 9 of the Cut 74 reassessment).
