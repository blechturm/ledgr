# LDG-3309 re-review 1

Scope: `git diff 95d6a792 bf9d3ca5` on cut30-ldg3309, read against the round-1
findings 1 to 10, maintainer dispositions 2 and 3, and the LTB-0557/0558/0560
coverage routed from LDG-3308. The worktree was read-only. Probes ran on scratch
copies in `scratchpad/review-ldg3309-r1a`, `-r1b` and `-r1c`, built by
`scratchpad/review-ldg3309/rereview1.R`, against the frozen library in
`cut30-shared/lib`.

## Verdict: PASS_WITH_PATCHES

There is one patch, a text pin that no contract requires (P1 below). Everything
else is accepted as-is.

### P1. The auto-checkpoint message is pinned word for word

test-persistence-durability.R, the added block at lines 47-48, pins
`"ledgr auto-checkpointed durable run 'second'"`. No contract requires this
wording; `contract-persistence-durability` only reserves best-effort
checkpointing for cleanup paths. Keep the check that the message names the run.

Replacement for those two lines:

    expect_message(ledgr:::ledgr_backtest_auto_checkpoint_state(second$.state),
      "'second'", fixed = TRUE)

## Round-1 findings: each planted fault now fails a test

| # | Planted fault or check | Result |
| --- | --- | --- |
| 1 | Scratch root with no README.Rmd (as in R CMD check) | example-style passes: 2 tests, 238 expectations, 0 errors |
| 2 | `summary.ledgr_backtest` prints only "Closed Trades" | fails "an incomplete drawdown retains prefix metrics ..." |
| 2 | `print.ledgr_run_info` prints the record with its fields reversed | fails the same test (status-before-identity check) |
| 2 | `ledgr_compute_metrics` also sets total_return and max_drawdown to NA when withheld | fails the same test |
| 3 | `ledgr_schema_validation_signature` returns a constant | fails "validation detects a changed catalogue ..." (public reopen refusal) |
| 4 | `#| eval: false` under causal-history `portfolio` and minimum-variance `strategy` | fails "contracted teaching articles keep their examples enabled ..." |
| 4 | `#| eval: false` under strategy-development `flat-strategy` | fails the same test |
| 5 | Refusal messages now matched, NOT NULL drop added | verified by reading; messages equal the product's (checked in round 1) |
| 6 | Snapshot info, both summaries, state reconstruct, tag, archive, sweep and the held store | all added to the existing refusal case, which passes; no extra run |
| 7 | Checkpoint no-op | still passes, as expected. The evidence now records it as an untested gap, and the new durability comment says the same |
| 8 | The sweep print text pin | removed |
| 9 | Fixtures | moved with `git mv` to `fixtures/persistence-current-format/`; blobs unchanged |
| 10 | Mined list and evidence | seven owners for seven regressions; heavy block :97 now tested; the warmup-summary cases and `ledgr_run_compare` without execution mode routed to LDG-3308; LDG-2993 routed to LDG-3306; the NEWS check limited to the 0.2.2 section |

A correction to round 1: the author is right that my round-1 S3 probes did not
change dispatch. testthat's test environment keeps its own copies of the methods,
so replacing them in the namespace and registering them was not enough. The two
gaps were real from reading the tests, but the round-1 "passes" result for the
print and summary probes was not valid evidence. In this round I also assigned the
replacement in the helper's environment, and confirmed with a debug test that the
replaced print is the one dispatched.

## Maintainer dispositions as applied

- **Item 2 (TTR article).** test-documentation-indicators.R now checks three
  things. indicators.qmd is the installed "Indicators And Features" article.
  ttr-indicators.qmd is the installed "TTR Indicators And Bundles" article.
  `ttr-and-adapter-indicators` appears nowhere in README.md, any `man/*.Rd`, or
  any vignette `.qmd`/`.md`. Outside `_pkgdown.yml`, a repository grep finds the
  slug only in NEWS.md:944, the changelog line recording the rename. The test
  does not scan NEWS, which I accept as a historical record. The disposition is
  quoted in the evidence.
- **Item 3 (run_list schedule count).** The run_list expectation has moved
  unchanged into its own test, "scheduled completed inventories refuse negative
  schedule counts", whose first line is `skip()` naming the defect and the
  product cleanup cut. The `ledgr_run_info()` refusal stays active in the original
  test, and the evidence quotes the disposition. It is the only skip in the bundle.

## Routed coverage: LTB-0557, LTB-0558 and LTB-0560

- **LTB-0557.** Production `ledgr_run_registration()` and
  `ledgr_run_restart_nonterminal()` are called on the existing run, with no direct
  call to the initializer. The test checks that the CREATED and RUNNING rows list
  with NA valuation, that run info shows their status, and that each decodes to a
  typed empty trace. This matches the archived intent.
- **LTB-0558 and LTB-0560.** One fixed run and one membership run. Their
  `decision_order` values come from independent arithmetic:
  (context rank - 1) * 2 + axis rank gives 1 and 4 for the fixed run and 2 and 3
  for the membership run. The decoder must refuse, with the class and the cause
  in the message, each of these:
  - missing coverage;
  - swapped sequence;
  - an altered axis half;
  - a coordinated rewrite of context and sequence;
  - a damaged fill association.

  The original rows are restored and decoded between cases, and the primary key
  rejects a duplicate sequence.
- The rejected parts (source scans, writer-call counts, all-explicit twins) carry
  reasons. I accept all of this.

## Nothing else changed

The diff touches only the ten test files, the fixture move and the LDG-3309
evidence in tickets.yml. There are no changes under R/, src/, man/, vignettes/,
DESCRIPTION, NAMESPACE or the helpers.

The evidence counts are correct: sixteen files, 1,628 physical lines, and 56
tests including the one skip.

Other new code I accept:
- The executed-article tests evaluate labelled chunks and check hand targets: the
  equal split of 50 each after reserving 20, the predicate refusal without a
  leaver decision, zero targets that keep OLD, the missing-input hold, and the
  trailing stop that enters and exits.
- The drawdown-prefix test uses the hand values 120 and 116 and states a reason
  for its tolerance.
- The store-gate additions.

Notes for the coordinator, not findings:
- The cross-bundle routes (warmup summary and `ledgr_run_compare` without
  execution mode to LDG-3308; restart entitlement, LDG-2993, to LDG-3306) need
  the receiving bundles to confirm them. Until then they are recorded here as
  unverified.
- Pinning the two VignetteIndexEntry titles is acceptable as the witness of each
  article's role that disposition 2 asks for.

## Runs (Windows, shared host)

Whole bundle, sixteen files: debug 0 and debug 1 both give 56 tests, 0 failures,
0 errors and 1 skip (disposition 3).

| File | debug 0 | debug 1 |
| --- | --- | --- |
| documentation-discovery | 0.2 s | 0.2 s |
| documentation-example-style | 0.9 s | 1.0 s |
| documentation-indicators | 0.8 s | 0.9 s |
| documentation-strategy-context | 8.1 s | 8.8 s |
| documentation-terminal-disclosure | 0.1 s | 0.1 s |
| persistence-completion-evidence | 4.7 s | 5.0 s |
| persistence-connections | 9.0 s | 8.8 s |
| persistence-current-format | 2.0 s | 2.1 s |
| persistence-durability | 2.0 s | 2.0 s |
| persistence-fold-evidence | 6.6 s | 6.8 s |
| persistence-run-discovery | 4.7 s | 5.0 s |
| persistence-run-lifecycle | 3.0 s | 2.9 s |
| persistence-snapshot-workflows | 1.3 s | 1.2 s |
| persistence-telemetry-and-recovery | 4.1 s | 4.2 s |
| verification-store-and-codebase-gates | 1.1 s | 1.1 s |
| verification-terminal-and-snapshot-gates | 16.4 s | 16.4 s |
