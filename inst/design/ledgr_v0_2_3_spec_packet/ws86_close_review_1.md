# Workstream 86 close review, round 1

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent full close review, Cut 52 WS86. Codex drafted this brief at the maintainer's request under delegation. Review framing is provisional.
Can WS86 close, and are its inputs and evidence sound? Assess the integrated change since 2740df26 (fe4716be, ec9d5919, 36d210b8), including the controls before and after the switch. Read AGENTS.md, tests/README.md and inst/design/rfc_cycle.md Briefs. In inst/design/ledgr_v0_2_3_spec_packet/tickets.yml read Cut 52 revision 4 defaults as amended (measurement_amendment and ws86_timing_disposition), WS86 and LDG-3376–3378. Use the accepted helper and reproducibility syntheses, the recorded maintainer decisions, contracts, implementation, affected tests and teaching. Distinguish later workstreams.
Review the seven shapes, rule 17 and speed independently, including the call counts and evidence record in dev/bench/v0_2_3_cut52_helpers/README.md. The maintainer preserved the failed timing attempt and moved the full timing and H1 gates to LDG-3385 at cut close. Full debug suite is also running, check recorded topic and probe results.
Give a concise PASS, CHANGES_REQUIRED or NEEDS_TYPE_2 and verification limits. For each finding cite file:line, a supported workflow, what fails and which promise is affected. Separate evidence gaps and plausible advanced use from out-of-contract observations. Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

**Verdict: CHANGES_REQUIRED** — narrow, with no design concern, so not NEEDS_TYPE_2. I found no correctness defect in supported use by reading. WS86 cannot close yet because three help and teaching texts contradict the switched behaviour, and part of the evidence is uncommitted or still pending. The review is provisional until the maintainer accepts the Codex-drafted framing; I could not write the review file under this brief.

## Required before close

1. **Promotion help contradicts itself.** `R/promotion-context.R:330-335` and `man/ledgr_promotion_context.Rd:32` say records are written as `ledgr_promotion_v4` but "must use the current `ledgr_promotion_v3` representation".
   - Workflow: reading a promotion audit.
   - What fails: the help names a version the reader refuses (`R/promotion-context.R:397`).
   - Promise: help is updated with each activation (`tickets.yml:11208-11209`).
   - Same family: `R/sweep.R:741-743` still describes "a sweep saved before these identities were recorded", which store 131 can no longer open.
2. **Leakage article says captures are not blocked.** `vignettes/leakage.qmd:260` ("noted by preflight, not blocked") and `:287` contradict `:219` and the product, which refuses captured user data (`R/strategy-bindings.R:152-154`).
   - Workflow: an author learning what ledgr enforces.
   - Promise: guidance on captured values is updated at activation (`tickets.yml:24397-24399`).
3. **A self-contained claim remains.** `vignettes/research-to-production.qmd:102-104` says self-contained strategies "get the strongest identity" and that tiers say what each "can reproduce".
   - Promise: "Remove self-contained claims" (`tickets.yml:24377`), and SR9's rule that no tier implies a matching rerun.
4. **Evidence exists only in the working tree.** The git status at session start shows the README WS86 section, the `tickets.yml` amendments and `DESCRIPTION` as modified, and `ws86-activation/attempt-1/` and `draws.R` as untracked.
   - LDG-3378 cites `draws.R` "at 36d210b8" (`tickets.yml:24472-24474`), where it does not exist.
   - Commit the preserved failed attempt and the probe.
   - Identify or revert the `DESCRIPTION` change; it is not part of the measured candidate.
5. **Full debug suite result is not recorded.** The README records 33 topics (5,106 expectations) and ten topics (2,054) after activation (`README.md:487-495`); the tree has 77 topic files. The switch changes admission for every strategy closure in the suite, so record expectations, failures and skips at 36d210b8.

## Evidence gap needing a run or an explicit carry

- **Call counts cover only part of the affected paths.** `entries.R:22-31,62-82` witnesses construction, serial sweeps at one and eight rows, a same-ID repeat, two workers and a changed worker. That satisfies LDG-3377's own count item.
- No candidate counterpart to `counts-base.csv` exists for walk-forward, promotion, save, reopen/select, inspect or trust. LDG-3375 owes matched counts on each of those paths (`tickets.yml:24222-24230`), and the measurement amendment keeps call counts at each workstream (`:11240-11241`).
- By reading, walk-forward runs one entry check plus two per fold (`R/walk-forward.R:129`, `R/sweep.R:193`, `R/backtest.R:155`). That is per entry, not per pulse, but it is unrecorded.

## What I confirmed by reading

- **Admission and entry checks.** One sealed admission at construction (`R/strategy-identity.R:42-65`, `R/experiment.R:352-353`). Serial entries check at `R/backtest.R:155` and `R/sweep.R:193`; each worker checks before any candidate (`R/history-substrate.R:180-181`). The fold runs only the sealed function (`R/backtest-config.R:38-39`, `R/backtest-runner.R:1034`).
- **Restart and repeat.** A reused ID is bound to the sealed evidence before reuse (`R/run-registration.R:85-100`).
- **Recovery and inspection.** Recovery checks shape before evaluation (`R/strategy-definition.R:43-47`, `R/strategy-identity.R:154-175`). Inspection reads data only (`R/strategy-identity.R:124-152`).
- **Promotion audit.** The audit is insert-only with a pre-run conflict guard (`R/promotion-context.R:58-90,123-136`), witnessed at `test-promotion-commit-and-audit.R:33-41`.
- **Draws.** The seed uses master seed, fold, role and the two parameter hashes only (`R/walk-forward-identity.R:92-115`). The test derives it from independent bytes (`test-candidate-evidence.R:5-35`). Session markers and linked-run checks are at `R/walk-forward-inspection.R:489-494,578-582,866-877`.
- **Converted controls.** The seven SR6 restart sites and the reasons marker keep their same-ID, status and comparison assertions.

## Seven shapes, rule 17 and speed

- **Shapes and rule 17.** I found no admission, parse, provider or JSON work on a pulse or fill path. No fold file references admission; the candidate path compares one digest string (`R/sweep.R:1482`) and uses a constant signature (`:1759-1760`). This agrees with the README.
- **Shape 4 wording.** Every candidate row's provenance JSON now repeats the ten identity hashes. S6 requires this for detached rows, but the README calls it "compact" and records no stored-bytes delta.
- **Per-row checks.** Identity checks run in existing per-candidate R loops on save and reopen (`R/sweep-persistence-schema.R:120`, `R/sweep-persistence.R:572-581`). They are linear, not pairwise.
- **Speed.** I recomputed all five ratios above one from `raw.csv`; they match the README (`README.md:613-623`), including the wide fold at 1.0234 with nine of twelve pairs slower. No exchange verdict exists in the record. The failure stands and LDG-3385 owns it; I make no speed finding for WS86.
- **One observation for attribution.** The excess is about 33 ms per execution at 500×1260 and about 13 ms at 10×7200. A per-pulse cost of calling the rebuilt closure would be larger on the 7,200-pulse book, so that explanation does not fit. An instrument-scaled or fixed cost inside the fold envelope is not excluded.
- **Recommendation to the maintainer.** An untimed profile of that cell on these two installs is cheapest before WS87 changes the same paths. This does not override the recorded disposition.

## Plausible advanced use, for maintainer choice

- **Reusing `ex$strategy` from a scheduled experiment.** The field carries the schedule attribute (`R/experiment.R:354-357`), so `ledgr_experiment(s, ex$strategy, schedule = ex$schedule)` refuses (`:338-344`). SR2 teaching (`vignettes/reproducibility.qmd:249-250`) makes this more likely. The behaviour appears to predate WS86.
- **Missing direct package at preflight.** The call aborts with "needs pkg <installed> ... inspect the stored text without trust" (`R/strategy-bindings.R:91-94`). The refusal is accepted; the remedy text does not fit an author.

## Out of contract, not pursued

- `findRestart()` is reachable inside admitted closures; the maintainer recorded it as a test control outside SR6.
- Editing the experiment list, unlocking the seal, or a tampered serialized experiment.

## Later workstreams, not findings

- NEWS still says store 130 (`NEWS.md:21`); LDG-3384 owns it.
- Sweep recovery and the selection workflow belong to LDG-3379 and LDG-3380, publication to LDG-3381, helpers to LDG-3382 and LDG-3383.
- Timing, H1 and contract consolidation belong to LDG-3385.

## Verification limits

- I executed nothing and reran no probe or test.
- Without git access I could not diff the three commits; "changed" is inferred from the current tree and the records.
- I sampled the SR6 control sites, not all 38 observer conversions.
- I recomputed eight of seventeen timing cells and did not check the host CPU figures.
- The git status is the session-start snapshot and may be stale.

## Author verification and routing

Confirmed findings 1–3. Updated the promotion help to describe v4, the
two strategies and schedule comparison. Removed the obsolete saved
format case. Corrected both leakage tables and taught the distinction
between a rebuild and a verified rerun. Roxygen output matches the
three help files and the three article renders pass the freshness check.

Finding 4 reflected the start of review. Commit 531afc75 preserves
the amendment, failed attempt and draws.R. The installed product pin
is 36d210b8. DESCRIPTION matched its Git blob byte for byte. Refreshing
the index cleared the status without a change.

For finding 5 see the WS86 full-suite record in
`dev/bench/v0_2_3_cut52_helpers/README.md`. The review overlapped the
first suite. The schema reference was corrected independently of
constructor output at 4d26fe83. The other two affected format controls
use the current versions and retain the invalid cases.

Closed the count gap with matched runs, explicit positive controls for
the switched paths and the eight-row byte projection. The candidate
fields cost 838 additional logical bytes per row and 1,186 per parent.
No timing retry. LDG-3385 retains the five observations above one,
the unresolved wide fold, the final matrix and the paired H1 gate.

For the two advisory observations, taught separate scheduled inputs
and how to address a missing direct package at preflight. The existing
constructor refusal and package error class stand. No new API or
behaviour. The stored-text remedy in the shared condition continues
to apply to recovery.
