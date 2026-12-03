# RFC Seed: A Plain Test Suite

- Status: Seed v1. A Type 2 response (Codex) is next.
- Author: Claude
- Date: 2026-12-03
- Withdraws: the [test-lanes synthesis](rfc_test_lanes_v0_2_x_synthesis.md)
  (accepted 2026-12-02), by the maintainer's decision below. Its M1 lapses.
- Inputs: Cut 29's close (LDG-3299 evidence,
  `dev/test_cut/evidence/ldg3299/`); the CI runs of 2026-12-02 on
  `cut29-tests`; macro plan revision 20 (the second test cut).

## 1. Question

ledgr is the product. After Cut 29 the test suite carries about 23,700 lines
of machinery around its tests, and the machinery, not the product, caused
every CI failure of Cut 29's close. What is the simplest test design that
keeps the suite's real value (independent reference values, debug parity,
fault detection) and drops the rest?

## 2. Decided (maintainer, 2026-12-03)

- **No time gates.** Test times are recorded and read, never gated. The CRAN
  check time is checked before a CRAN submission.
- **ledgr is the product, not the test suite.** Test infrastructure that
  needs its own design, state or bugs is a smell: either the test is wrong or
  ledgr lacks a feature that belongs in `R/` with a contract.
- **Brittle patterns go** (Section 3.2).
- **Cut 29 closes as is.** Its measured times and budget overruns are
  recorded without any bound reset; the real debloat is a later cut.
- **The test-lanes synthesis is withdrawn.** It added lanes, ceilings and
  control-plane checks, the opposite direction.

## 3. Evidence

### 3.1 Machinery around the tests (cut29-tests, 2026-12-03)

| Part | Lines |
| --- | --- |
| Helpers, 22 files (largest: shared fixtures 976, fold probe 820, history-segment reference 610) | 5,669 |
| Claims registry `tests/claims.yml` | 6,847 |
| Generated claims index | 5,684 |
| Recorded refusal cases `dev/test_cut/pin_refusals/` | 3,334 |
| Control plane `tests/test-control-plane.R` | 846 |
| Pin extractor | 831 |
| Runner and gate tools | 530 |
| **Total** | **about 23,700** |

Test blocks are a further 54,121 lines; `R/` is 66,290.

### 3.2 What failed at Cut 29's close

| Failure | What the test checked | Product bug found |
| --- | --- | --- |
| fold-carrier on Linux | numbers as `%.17g` text (`2e-300`) | none |
| PIT data regeneration | md5 of an `.rda`, which records the writing R version | none |
| fold probes under covr 4.0 and 4.1 | statement layout of product functions | none |
| indicator registry replay | statement layout of `.onLoad` | none |
| certification fingerprints under covr | hashes of closure source | none |
| two CI steps | test file names hard-coded in the workflow | none |
| 1,704 lint findings | formatting of machine-written test files | none |

### 3.3 Why the machinery grew

The complete suite takes about 23 minutes locally and longer on CI, so it
was split into lanes (fast, review, heavy). The lanes needed limits; the
limits needed confirmation runs; the split needed a control plane, a claims
view and an index to prove nothing fell between lanes. Size caused the
machinery.

### 3.4 What a rebuild would have to carry over

- **Contracts:** 82 rule groups in `contracts.md`; 74 are named by at least
  one declared test block, 8 by none (unconverted blocks may still cover
  them through `claims.yml`).
- **Claims:** 811. 633 cite a contract section, 62 a design decision, 116 a
  past ticket (the likely regression tests; they need triage).
- **Named defect regressions:** 7 blocks (436 lines) record the defect they
  guard, for example "the literal NA ticker was read as a missing field".
- **Pin fixtures** under `tests/testthat/fixtures/` (1.16 MB): reference
  values recorded from the previous engine.
- **The fault set:** 123 registered product faults, all detected by the
  current suite in run 2.

## 4. Proposal

**P0. Rebuild, do not prune.** The second test cut writes a new suite
instead of pruning this one. Pruning Cut 29 cost more than writing: each
removal had to pass the machinery that protected it, and the cut built about
2,000 lines of one-off tooling to remove tests. The rebuild:

0. starts with a pilot of two or three contract topics, one easy and one
   hard (fold accounting), which the maintainer reads before anything else
   is written; the pilot sets the style and calibrates the line budget, and
   a bloated pilot stops the rebuild for a decision;
1. writes one plain file per contract topic from `contracts.md`, in a fresh
   directory, under hard limits set before writing (a line budget per topic,
   plain testthat, value comparisons only, no new helper without the
   maintainer's yes); it reads the pin fixtures and nothing else from the
   old suite;
2. carries over the 7 named defect regressions and those of the 116
   ticket-sourced claims that the triage keeps;
3. is accepted when it detects all 123 registered faults in one fault run,
   covers every contract rule group or names why not, and runs whole on CI
   in about 10 minutes; coverage is reported, not gated;
4. replaces the old suite and its machinery (helpers, control plane, claims
   machinery, gates, profiles) in one commit.

Review reads each new topic file once against its contract section. There is
no keep-list, no block-by-block disposition and no per-block review round.
The risk is rebuilding the machinery; the limits in step 1 exist for that.
P1 to P7 describe the result.

**P1. One suite, run whole.** Plain testthat. CI runs every ordinary test on
every push. The second test cut's goal is a suite small enough for that:
about 10 minutes on CI (a target for the cut, not a gate). Profiles, the
review lane and the nightly-only run retire once the target is met.

**P2. CRAN through `skip_on_cran()`.** Tests that are slow or need workers,
network or real data skip on CRAN; optional packages use
`skip_if_not_installed()`. One CI job runs `R CMD check --as-cran` without
Suggests installed. No separate CRAN list.

**P3. Times recorded, never gated.** CI prints the suite time. The release
checklist names the CRAN check time. `tests/test-gates.yml`, the
confirmation runs and the gate tools retire.

**P4. Compare values, not representations.** A test calls ledgr and compares
results as values. It does not read source text or statement layout, hash
code, compare file bytes or printed number text, or name test files in CI.
Each existing test doing so is rewritten to a value check or deleted in the
second test cut.

**P5. Reference values stay; their tooling is `dev/`.** The pin fixtures
under `tests/testthat/fixtures/` are the suite's independent oracle and stay,
compared as values. The extractor and the refusal recorders are run on
demand from `dev/`, not woven into tests.

**P6. Small helpers.** A helper builds data or a fixture. A helper with its
own cache, record format or reference implementation either becomes a
product feature in `R/` (with a contract) or goes.

**P7. Heavy work is scripts.** The heavy protocols and the fault runs are
scripts under `dev/` or `tools/`, run at release or on demand.

## 5. Open questions for the maintainer

- **Q1. Claims registry: proposed to drop.** The "claim" concept entered
  ledgr from a prompt written for a mathematical research repository, pasted
  into ledgr's agents by accident (maintainer, 2026-12-03); agents then
  elaborated it into `claims.yml`, claim IDs on every block, the claims view,
  the generated index and the "claim proof" before deletions. A test suite
  tests behaviour; it does not prove propositions. Proposed: the rebuilt
  suite has no claims. Each file header names its contract rule groups; one
  script lists rule groups no file names. Confirm or keep a slimmed registry.
- **Q2. Seeing inside the fold.** 39 probe calls in seven fold test files
  (29 in `test-fold-carrier.R`) rewrite the fold function at test time. Replace them with an explicit
  observation point in the product (a product change, extending the pulse
  plumbing seam), or with end-to-end value checks, or delete them?
- **Q3. Isolated CRAN library.** P2 drops it. It caught one real defect in
  Cut 29 (a TTR-dependent block without `skip_if_not_installed()`). Is
  `R CMD check` without Suggests enough?
- **Q4. Fault runs.** When does the suite's fault detection get re-measured:
  at each test cut, at each release, or on demand?
- **Q5. Rebuild or prune.** P0 rebuilds. The alternative is revision 20's
  keep-list over the current suite, with the rules of P4 and P6 applied
  file by file. Which, and with which limits? Proposed: about 20,000 lines
  of maintained test code in total (about a third of `R/`, against 72,334
  today), roughly 150 to 300 lines per contract rule group, the whole suite
  in about 10 minutes on CI; the pilot checks these numbers.

## 6. Consequences

- **Second test cut** (macro plan revision 20): becomes the rebuild of P0
  if Q5 chooses it, else a keep-list under P4 and P6; either way the goal is
  a suite run whole on every push.
- **Governance cut:** implements P2, P3, P5 and P7 and the answers to Q1 to
  Q4 instead of the test-lanes synthesis; it removes what they retire.
- **Macro plan:** needs a revision recording the withdrawal and the new
  goals of both cuts.
- **Unchanged:** product behaviour, contracts, snapshot and run identity,
  store format, the pin fixtures.
