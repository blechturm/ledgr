# WS90 and Cut 52 final close review

Role: record, independent Type 1 review.
Status: accepted. The maintainer accepted the framing and R1–R4.
Authority: maintainer request after the WS12 teaching amendment.
Reviewer: fresh Claude CLI Fable 5.2, high effort, read-only. One invocation.
Range: `c6b0c8f3` plus the uncommitted WS90 evidence, reviewed before
the local evidence commit. No production change since `e4c46f11`.

## Brief

Mode: Type 1 independent final WS90 and Cut 52 close review. Codex drafted this provisional brief at the maintainer's request.
Can LDG-3384 and LDG-3385, WS90 and Cut 52 close on this evidence? Independently challenge the inputs and identify any supported workflow still at risk. Distinguish readiness for maintainer acceptance from later release obligations. The reviewer cannot waive a gate or accept the cut.
Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md (workstreams, evidence, Briefs), inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (Cut 52 near 10966, WS85–90 near 12940, LDG-3373–3385 near 24163), the applicable contracts and benchmark manual, macro plan and roadmap. Check the accepted helper synthesis v2 S18 and Section 11 as revised by reproducibility Sections 5, 8, 12 and 16. Apply all recorded amendments and product relevance. Do not reopen excluded R language cases.
Review the working tree at c6b0c8f3 including uncommitted evidence. Use dev/bench/v0_2_3_cut52_helpers/README.md (especially WS90 final candidate evidence), relevant probes, records, protocols and prior reviews in the packet. Baseline 19c05266, first candidate 22613550, corrected product e4c46f11. Check claims against source, tests, help, articles and records. Focus on prior close blockers, actual handoff and recovery, performance, correctness, evidence completeness and release routing. Report verification limits explicitly.
Give a concise PASS, REVISE or NEEDS_TYPE_2 and separate WS90 and cut recommendations. For each required finding give severity, file:line, workflow, consequence, promise and smallest resolution. Separate optional observations. Return Markdown via stdout only.
Fresh read-only session. Only Read, Grep and Glob in this ledgr repository on relevant files. No edits, shell, delegation, network, gate retries, .git, .tmp, installed libraries, credentials, private research or raw H1 data. H1 is aggregate only. No package or benchmark execution.

## Independent response

### Type 1 final review: WS90 and Cut 52 close at `c6b0c8f3` plus uncommitted evidence

**Verdict: REVISE**, for one release-note fix and three record items. No engine change, gate attempt or Type 2 question is needed. This review is provisional until the maintainer rereads brief and response together (`inst/design/rfc_cycle.md:356-360`). I ran nothing; see Limits.

- **WS90: REVISE.** LDG-3384 is ready once R1 lands. LDG-3385 is ready for maintainer acceptance once R2–R4 are recorded.
- **Cut 52: not closable today, close to it.** After R1–R4 it is ready for maintainer acceptance. `fold_schur` stays FAIL and stops blocking only through the maintainer's `schur_fold_exception`, which I neither endorse nor waive.

### Prior close blockers

| Blocker | State on this evidence |
| --- | --- |
| Direct-call regression (round 1 F1) | Corrected at `e4c46f11`. Compile follows identity and stored JSON (`R/strategy-identity.R:76,86,88-96`); `ex$strategy` is that callable (`R/experiment.R:362-363`); recovery does not compile (`R/strategy-identity.R:192-219`). |
| Timing gate | Attempt 2 has 624 `ok` slots: 24 TARGET, `repair_plain` INVESTIGATE, `fold_schur` FAIL. All 26 bounds equal the window-90 rows of `limits.csv`. |
| Schur miss | Scoped maintainer exception (`tickets.yml:11385-11397`). The accepted review correction R1 is in WS9b with three named arms (`macro_plan.md:902-912`). |
| WS86 wide fold | Did not persist: 0.998319, then 0.997546. Original failure retained. |
| H1 memory | Revision 3 passes all five limits on `e4c46f11`; ratios and both transport fractions recompute from the published bytes. The earlier FAIL is on a superseded build and protocol. |
| Transport ≥ 10%, audited repeat, cold read | Maintainer dispositions recorded; routed to WS9b, WS9a and WS12. |

### Required findings

**R1 (medium). NEWS names the wrong store version.**
- **Where:** `NEWS.md:37-39` says "Store schema 130 replaces schema 129". The product ships 131 and saved-sweep format 8 (`R/experiment-store-schema.R:1-2`, `tickets.yml:11212-11215`). NEWS mentions neither.
- **Workflow:** a user upgrades, an older store is refused, and they read the release notes.
- **Consequence:** the notes name a format this release does not ship.
- **Promise:** LDG-3384 scope ("NEWS in the same cut", `tickets.yml:24953-24954`) and Cut 52 `release_impact`.
- **Resolution:** amend that bullet to 131 and name saved-sweep 8. This changes the tarball but no installed R code, so timing and H1 records are unaffected.

**R2 (medium). First signal construction is a reproduced slower observation with no disposition.**
- **Where:** 80/100 ms against base 50/50 (`dev/spikes/strategy_bytecode/README.md:72`); the spike reviewer got 55 against 85 and asked to track it (`dev/spikes/strategy_bytecode/review.md:22-24`). The admission review left it open (`ws90_admission_review.md:41,70`). The final evidence and LDG-3385 never mention it.
- **Why the window cannot see it:** experiments are built before the clock (`workloads.R:175`) and `construct` is plain-only (`workloads.R:226`).
- **Workflow:** `ledgr_experiment()` with `ledgr_signal_strategy()` in a fresh session.
- **Consequence:** about 30 ms more, once per process. Warm repeats were faster (53.3 to 49 ms).
- **Promise:** M1 covers setup (`tickets.yml:11280-11287`); `slowdown_review` requires a disposition of each slower observation before close (`tickets.yml:11319-11330`).
- **Resolution:** one recorded maintainer disposition, for example as first-use cost of the LDG-3376 inner inspection, or routed to WS9a. Text only.

**R3 (low). Composed construction cost was not reported on the final installed build.**
- **Where:** `timing_admission` requires it against the inline reference (`tickets.yml:11364-11366`), and the evidence README repeats the instruction (`dev/bench/v0_2_3_cut52_helpers/README.md:1947-1948`). The last `helper-cost.R` run predates the compile (`README.md:1490-1494`).
- **What exists:** fork figures only, two pairs at one-tick resolution, in a spike that calls itself inconclusive on this point (`dev/spikes/strategy_bytecode/README.md:4-5,64`).
- **Workflow:** `ledgr_experiment(..., helpers = )`.
- **Consequence:** unknown; the fork figures put it within about 1–7% of inline (1–4 ms).
- **Promise:** "Rerun affected evidence after any later correction" and "No close on missing evidence" (`tickets.yml:25011,25046`).
- **Resolution:** either rerun the existing `helper-cost.R base|candidate` on the installed arms as attribution, or record that the fork figures stand because the product diff is the same patch.

**R4 (low). Named evidence is not in Git.**
- **Where:** the attempt 2 record, both new probes, `profiles-90-admission.csv`, `admission-observations.txt` and `ws90_timing_attribution_review.md` are untracked. Records are committed when a cut names them (`inst/design/manual/benchmark_methodology.qmd:368-371`).
- **Resolution:** commit byte-for-byte with the exception. At close, also record:
  - this review's result;
  - the review ratio (`tickets.yml:25045`);
  - corrected status headers: `ws90_admission_review.md:4` reads "under review" while `tickets.yml:13141` records acceptance.

### Workflows still at risk after acceptance

These are release obligations, not close blockers.

- **Small sourced strategies.** No release duty reruns `call-probe.R script verify`; the macro plan and roadmap never name it. The suite cannot see a dropped compile (`ws90_admission_review.md:32-36`). WS9b's Schur arms will not catch it, because that rule compiles on both builds anyway.
- **Strategies on the history and rebalance exports.** These carry a probable 0.7% fold cost of unknown cause until WS9b's three arms report.
- **Same-ID DONE promotion and two-worker staging.** WS9a and WS9b respectively.
- **Site.** The build still stops at `_pkgdown.yml:157`, so Cut 52's help and articles are unverified in pkgdown until WS12.
- **Independent second host and terminal check.** WS13.

### Optional observations

- **O1. Small-rule cells are no longer like-for-like.** In the harness scope, plain and transition stayed interpreted on base (`README.md:1896-1898`), while the candidate now compiles at admission. A top-level-script user's base strategy would be compiled too. My estimate, not a measurement or rescore: about 1 µs per call, roughly 8 ms over `sweep2_plain`'s 8,064 calls. That cell met target by 2.4 ms (0.99944, 7 of 12 pairs slower, recomputed from `raw.csv`). The admission review raised this (`ws90_admission_review.md:48`) and it never reached the final evidence.
- **O2. H1 revision 3 has no independent review that I could find.** The gate's peak definitions (`inst/design/contracts.md:3994-4003`) changed between the FAIL and the PASS by direct maintainer decision. I applied it as a recorded amendment.
- **O3. H1 ran the ordinary strategy.** `resource_gate` says "including composition" (`tickets.yml:11452`); the Schur payload delta is about 23 KB.
- **O4. The late-run footprint has no named follow-up** (`README.md:1572`, `memory-phases.md:112-116`); WS9b's phase peaks cover it only generically.
- **O5. The suites differ by one expectation across platforms** (10,793 Windows, 10,792 WSL) with no stated reason.
- **O6. Tier 2 wording.** `vignettes/reproducibility.qmd:425` says Tier 2 is allowed for "sequential sweeps"; workers accept Tier 2 as well (`R/parallel-workers.R:97`). A WS12 editorial item.

### Also checked, no finding

- **Contracts.** The strategy groups are consolidated with no pending notice (`contracts.md:2474-2603,2717-2762,4069-4075`), and the decision bridge row reads "Implemented in Cut 52".
- **Teaching.** The three articles cover LDG-3384's list, including the `ex$strategy` preview (`strategy-authoring-tools.qmd:821-832`) and the second-host steps (`experiment-store.qmd:492-520`).
- **Build scope.** `.Rbuildignore:4,15` excludes `dev` and `inst/design`, so the uncommitted edits do not change the package.

### Limits

- **No execution and no Git.** "Product unchanged since `e4c46f11`" and all diffs are taken from the record.
- **Results taken from prose.** Handoff, suite, package check, render and governance outcomes have no retained output.
- **Timing.** I recomputed one cell from raw seconds and relied on the earlier review for `fold_schur` and `repair_plain`. I did not recompute calibration limits or attempt hashes, byte-compare the archived harness copies, or read `host.csv` beyond its header.
- **H1 is aggregate only.** Registration, qualification and raw records are private and unseen.
- **Scripts.** `dev/bench/v0_2_3_cut52_helpers/handoff.R` was not read in full; its assertions rest on rounds 1 and 2.
- **R behaviour.** JIT and compiler behaviour is from memory.

## Executor assessment and referral

I recommend accepting the framing and the four findings. The
third-correction rule in `rfc_cycle.md:333-334` and Cut 52 sequencing
reserve further correction for the maintainer. The review does not
authorize a new performance gate, waive M1 or close either ticket.

1. **R1 confirmed.** [The format constants](../../../R/experiment-store-schema.R#L1-L4)
   specify store 131 and saved sweep 8. [NEWS](../../../NEWS.md) (lines 37–39)
   still describes Cut 51. Correct the release note and check the rebuilt
   archive. No change to a reader or to existing evidence is needed.
2. **R2 needs a maintainer decision.** The [first-use observation](../../../dev/spikes/strategy_bytecode/README.md) (line 72)
   also occurred on the pre-compile WS90 build. The independent [spike
   review](../../../dev/spikes/strategy_bytecode/review.md#L22-L24)
   reproduced the direction. The registered construction cell uses a
   plain strategy. Keep the inner signal checks. I recommend accepting
   the observed first-use cost explicitly for this cut and assigning
   measurement of that setup to WS9a. The cause and the magnitude on the
   installed candidate remain unproven. Warm results do not offset it.
3. **R3 confirmed.** The [spike patch](../../../dev/spikes/strategy_bytecode/admit.patch)
   and the production change to `R/strategy-identity.R` from `22613550`
   to `e4c46f11` have identical executable additions. The latter adds
   two comment lines. The spike measured transition construction only
   among the composed rules. Prefer the existing [component probe](../../../dev/bench/v0_2_3_cut52_helpers/helper-cost.R)
   for transition and Schur on both installed arms. Keep its results
   descriptive and separate from gate attempts.
4. **R4 concerns landing.** Include all named public evidence with the
   exception, the accepted admission review status and this review.
   Only the [published aggregates](../../../dev/bench/v0_2_3_cut52_helpers/README.md#h1-revision-3-attempt-1)
   belong here. Final accounting is due at cut close.

**Evidence limits.** The private H1 driver used an ordinary strategy.
The [five-shape worker checks](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws90-admission-correction)
and the public composed sweep cells exercise composition separately.
No composed H1 peak is claimed. The 23 KB observation compares the
older baseline to the pre-correction composed payload. Within that
candidate the ordinary and composed Schur payloads were 40,580 and
40,809 bytes. Treat these as separate measurements. The test suites
reported zero skips and the same one-expectation difference as before
the correction. Its specific cause has not been established.

## Maintainer disposition

The maintainer accepted the brief and response together, accepted all
four findings and authorized WS90 and Cut 52 closure after resolution.
The independent verdict remains **REVISE**. The corrections concern
release notes, measurement and evidence. No engine change or gate retry.

- **R1.** NEWS now names store 131 and saved-sweep format 8. The rebuilt
  archive passed the focused Windows check and the disclosure test.
- **R2.** Accept the observed first signal setup cost for this cut.
  Preserve the inner checks. [WS9a](macro_plan.md#cut-52-signal-setup)
  will measure first use independently of warm construction.
- **R3.** The [installed comparison](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws90-close-dispositions)
  covers transition and Schur on both builds, with identical strategy
  results for the inline and composed examples.
- **R4.** Commit `1b49b7b6` contains the evidence, corrected admission
  review status and independent review. [Cut 52](tickets.yml) records
  final review accounting. LDG-3384 and LDG-3385 are complete.
