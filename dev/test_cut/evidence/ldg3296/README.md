# LDG-3296: the first fold-core file, the shared fixtures and the claims view

Cut 29 decisions 4 to 7. Everything here ran on the installed release head
(`C:/Users/maxth/ledgr-wt/cut29-lib`, built from `126e4196`; the product is
frozen, so its `R/` is the worktree's) from a neutral working directory.

## What changed

| Part | Files |
| --- | --- |
| The first file: fold accounting, decision 5's three layers | `tests/testthat/test-fold-accounting.R` (149 lines, 7 blocks, about 4 s) |
| Shared fixtures, reference runs, invariant and lookahead checkers | `tests/testthat/helper-shared-fixtures.R` (332 lines; one fixture) |
| Frozen pin values and their provenance | `tests/testthat/fixtures/fold-accounting/` (six CSV files, 59,908 bytes; `PROVENANCE.md`) |
| Their extraction command | `tools/extract-pin-reference.R` |
| In-file declarations, the claims view, the generated index | `tests/test-control-plane.R`, `tools/generate-claims-index.R`, `tests/claims-index.md` (generated, 3,093 lines) |
| Seven claims for the file | `tests/claims.yml`, `LCL-0553` to `LCL-0559` (blocks `LTB-0571` to `LTB-0577`) |
| Demonstrations of the view's refusals | `tests/testthat/test-test-control-plane.R`, "the claims view joins declarations with the registry and refuses every inconsistency" |

## The claims view (decision 4)

- **Declaration.** A converted block's first statement is
  `ledgr_test_claim(claim, block, rule, kind, faults, defect)` with literal
  arguments:
  - `claim` and `block` are IDs;
  - `rule` is a `contracts.md` anchor;
  - `kind` is reference, invariant or negative.

  At run time it does nothing; the control plane reads it statically. A file
  is converted once any block in it declares. Then:
  - every block must declare;
  - no title carries an `[LTB-]` prefix;
  - no file name or title names a ticket, workstream, cut or version.
- **Where each field resolves.**
  - `claims.yml` defines every claim once: scope, source, oracle class,
    promised profile and owner. It also lists the claim's unconverted
    detecting blocks.
  - A converted block links itself.
  - The view's `detecting_blocks` are both. Its `declared_blocks` are the
    converted ones.
  - A block ID is the title prefix of an unconverted block and the
    declaration's `block` for a converted one, so an LTB ID survives
    conversion, renaming and moves.
  - A declared rule must match a `contracts.md#` source and be an anchor in
    `contracts.md`.
- **Consumers.** The existing control plane (`ledgr_test_claims_read`,
  `ledgr_test_claims_check`, the profile runner, `tools/check-heavy-protocol.R`)
  consumes the view unchanged.
- **The index.** `tests/claims-index.md` is generated from the view. Every
  run refuses a missing or stale index (`ledgr_test_claims_index_stale`).
- **Refusals** demonstrated by the new control-plane block, each by its
  class:
  - a stale index;
  - a duplicate claim, a block linked in both places, a declared rule
    against its claim's source, a duplicate declared block ID, a title
    prefix in a converted file;
  - an undeclared block in a converted file, an undefined claim, a claim
    with no detector, an unknown rule anchor, a non-literal or misplaced
    declaration;
  - a profile mismatch;
  - a claim whose only detector is skipped.
- **Valid cases** in the same block:
  - a mixed claim with one untouched and one converted detector;
  - a move of the converted block to another file, which the reporter
    reconciles after the index is regenerated.
- **Stated test change.** `LTB-0082`'s probe package now writes its claims
  index before running the real runner, because the runner refuses a
  missing index before it reports blocks. Its assertions are unchanged.

## The first file (decisions 5 and 6)

| Block | Layer | Claim | Expected faults |
| --- | --- | --- | --- |
| a cost chain resolves each fill's price and fee as the pin recorded them | reference | LCL-0553 | cost_fees_presummed, cost_notional_reassociated |
| a costed run publishes the fills, ledger and equity the pin recorded | reference | LCL-0554 | |
| a costed run conserves cash, reconciles its fees and keeps positions equal to their lots | invariant | LCL-0555 | |
| halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it | invariant | LCL-0556 | |
| the lot kernel replays the pin's recorded streams row for row | reference | LCL-0557 | ordered_total_by_sum |
| an earlier fill's non-finite cash delta refuses before a later fill's lot overflow | negative | LCL-0558 | ovf_earlier_rows_skipped |
| a fill whose lot accounting overflows refuses as invalid fill input before any later delta check | negative | LCL-0559 | |

**Preview of the expected faults.** `fault_run.R`, the run-1 harness, ran on
this file alone, debug off, at the default bound (`faults_preview.csv`). The
clean run passes all 7 blocks. Each of the four faults that the disposition
gives this file (missed by the old suite in run 1) fails exactly its
declared block, by assertion, with its site reached. This is a one-off
preview, not run 2, which records detection on the final selection.

## Demonstrations

- **Measured input (c), re-recorded** (`fixture_probe.txt`, from
  `../../fixture_probe.R`):
  - a copy keeps the snapshot ID and hash;
  - two copies give identical runs;
  - runs are written into the snapshot's own file;
  - results stay readable after a handle is closed;
  - a fresh tampered copy refuses (`LEDGR_SNAPSHOT_CORRUPTED`);
  - a copy run once and then tampered, the master sealed in-process and then
    tampered, and a fresh copy at a previously verified path all run (not
    rehashed);
  - a write-protected master refuses to open;
  - only `copy.mode = FALSE` gives a writable copy.

  Every fact matches the 2026-11-29 probe.
- **The helper's lifecycle** (`lifecycle_demo.txt`, from
  `../../lifecycle_demo.R`):
  - the master is write-protected and a copy is writable;
  - a fresh-path tamper refuses;
  - a copy is deleted when its frame exits;
  - the counterexample: the master copied again to a used path, tampered,
    runs unrefused;
  - the helper refuses that path;
  - after a failing run its copy is gone;
  - a two-worker sweep on a helper copy on Windows completes (DONE, DONE)
    and its copy is deleted;
  - a child process's fixture directory is gone after it exits;
  - reference frames are reused for the unchanged scenario only:
    - a changed seed, debug mode or rebound ledgr function (as a fault binds
      one) runs afresh on a new copy;
    - changed fixture bars build a new master;
    - a named reference scenario must be self-contained: every name its
      experiment uses resolves to base R or a package. Its source is then its
      whole configuration. The three configurations the reviews found
      (a captured value, an environment inside a captured list, a value four
      closures deep) are refused by `ledgr_test_reference()`, issue no
      reference copy, and run uncached through `ledgr_test_scenario_run()`
      with their own values.

    The cache key is the experiment's source, the scenario's run ID and seed,
    its fixture's input, the debug mode and the body of every ledgr
    function;
  - a master whose write protection fails is not published and gives no
    copy.
- **The shared checkers, validated once** (`checker_validation.txt`, from
  `../../checker_validation.R`). Each control must report exactly its
  expected rule IDs.
  - The costed run breaks no rule.
  - O7's corruptions:
    - cash_delta + 0.01 breaks `fee_cash` and `cash`;
    - fee + 0.01 breaks `fee_cash` and `fee_legs`;
    - a lot leg's quantity + 1 breaks `fee_legs` and `lots_position`.
  - Further corruptions:
    - cancelling position deltas (+1, then -1) break `lots_position`;
    - an opening leg relabelled CLOSE breaks `lots_close`;
    - a legless CASHFLOW moving a position by +1 breaks `lots_position`.
  - A clean reversal that closes before it opens (buy 5, then sell 8) breaks
    nothing. The same reversal with a legless +1 between breaks
    `lots_position`.
  - With any one rule removed, every control that expects it fails, so each
    rule is needed.
  - The lookahead check:
    - the costed run breaks nothing;
    - O7's peeking strategy breaks decisions, fills, ledger and equity;
    - a peek masked by a 25 percent weight cap breaks the decisions alone.
  - One frozen fee changed by one ulp fails the exact comparison.
  - The extractor, given a bad lot-stream record, refuses and leaves its
    output directory unchanged.

  No recurring fault exercise is added.
- **The real profile runner, the isolated CRAN mode and the full suite with
  debug off and on**: see "Verification" below.

## Review round 1 (Codex, `ws51_review_round1.md` in the packet)

CHANGES_REQUIRED, seven findings. Each was corrected in the helper, the
extractor or the one-off scripts, and demonstrated above:

1. **Reference cache key.** The frames were keyed by name alone. They are now
   keyed by the scenario and its execution context, and masters by their
   input.
2. **Lookahead checker.** It compared results only. It now also compares the
   decisions made up to the cutoff, with their execution fields aside, as
   O7 does. LCL-0556 and its block title say so.
3. **Position invariant.** It compared final totals only. Positions are now
   compared with the lots after every event.
4. **Execution evidence.** The real runner, CRAN mode and full-suite
   records were missing. They are recorded below.
5. **Checker validation.** It accepted any violation. Each control now names
   its rules, and every rule is shown to be needed.
6. **Write protection.** A failed protection published a writable master.
   It now refuses and removes the master.
7. **Extractor.** It wrote files before its later digest checks. It now
   writes only after every check passes.

## Re-review 1 (Codex, `ws51_rereview_1.md` in the packet)

CHANGES_REQUIRED. Findings 2, 5, 6 and 7 are resolved; findings 1, 3 and 4
were corrected again:

1. **Cache key.** Source text alone missed captured configuration. The
   cache key now includes the values the experiment captures. An experiment
   whose captures have no stable identity always runs.
2. **Position invariant (finding 3).** The per-event rule copied a legless
   event's own position delta into its expected lot movement. A legless
   event now moves no lot, so a position change on it fails.
3. **Full suite (finding 4).** The heavy-protocol profile, 182 blocks
   outside ordinary membership, had not run. Every profile now runs in both
   debug modes on the corrected revision.

## Re-review 2 and the maintainer's decision

Re-review 2 (Codex, `ws51_rereview_2.md` in the packet) returned
CHANGES_REQUIRED. Findings 3 and 4 are resolved. Finding 1's capture
analysis still missed two configurations: an environment inside a
captured list, and a value beyond its depth limit.

This was the third correction round, so it went to the maintainer.
2026-11-30: option B, and no further review rounds.

- A named reference scenario must be self-contained, so the cache never has
  to identify captured configuration.
- `ledgr_test_reference()` refuses any other scenario, which runs uncached
  through `ledgr_test_scenario_run()`.
- The capture analysis is removed.

Shown in `lifecycle_demo.txt`, section 13. The fold file passes in both
modes, and the fast profile reruns on the final revision (below).

## Verification (on 3e02448c)

All runs below ran on 2026-11-30, serially, on one revision (`verify/commit.txt`).
Only `R/cpp11.R` and `src/cpp11.cpp` differed in the worktree, by line
endings, which `load_all` regenerates. The tools were the real runners:
`tools/run-test-profile.R`, which `load_all`s the worktree, and, for the
heavy profile, `tools/run-heavy-protocol.R --protocol=full-heavy`, which
also runs its checker. They ran on the Balanced power plan, so the times are
not timing records. Records are in `verify/`: per run its summary and its
census, one row per block with its status.

| Run | Blocks | Failed | Skipped | Records |
| --- | --- | --- | --- | --- |
| fast, ordinary, debug off | 655 | 0 | 0 | `fast_d0_*` |
| fast, ordinary, debug on | 655 | 0 | 0 | `fast_d1_*` |
| review, ordinary, debug off | 540 | 0 | 3 (`ledgr_snapshot_from_yahoo` without quantmod; two debug-only `test-ws4a-carrier.R` blocks) | `review_d0_*` |
| review, ordinary, debug on | 540 | 0 | 1 (without quantmod) | `review_d1_*` |
| heavy_protocol, debug off (checker: `LEDGR_HEAVY_PROTOCOL_OK`) | 182 | 0 | 0 | `heavy_d0_*` |
| heavy_protocol, debug on (checker: `LEDGR_HEAVY_PROTOCOL_OK`) | 182 | 0 | 0 | `heavy_d1_*` |
| fast, isolated CRAN mode, debug off | 655 | 1 error | 2 (no TTR, no mirai) | `cran_census.csv` |

- **The full suite** is the three profiles: 1,377 blocks, all executed in
  each debug mode. The fast profile holds 647 earlier blocks, the 7 new
  fold-accounting blocks and the new claims-view block.
- **CRAN mode.** The isolated library was prepared by
  `tools/prepare-cran-test-library.R`, and the read-only working directory
  was R's own library. The runner found the claims index current, and the 7
  fold-accounting blocks and the claims-view block pass. The one error is
  older than this cut:
  - `test-feature-adapters.R:52`, "[Cut 24 adapters] certification outcomes
    equal the cut base on every witness" (LDG-3259, 2026-11-25), builds TTR
    indicators without skipping when TTR, a suggested package, is absent.
  - It fails in any isolated CRAN run.
  - Routed to LDG-3298, which converts or prunes that file: the block needs
    `testthat::skip_if_not_installed("TTR")`, a setup change with this
    stated reason.
- **The final revision** (`80ad9686`, `verify/final_commit.txt`) changes
  only the reference cache in `helper-shared-fixtures.R`. Its callers are
  the blocks of `test-fold-accounting.R` alone, and the fast profile, which
  holds them, reruns there through the real runner:
  `verify/final_fast_d0_*` and `final_fast_d1_*`, 655 blocks each with
  none failing or skipped.
- **The fault preview** (`faults_preview.csv`) ran on this revision. The
  clean run passes all 7 blocks, and each owned fault fails exactly its
  declared block.
- **Stale purpose text.** `tests/heavy-protocols.yml` still describes "all
  190 blocks"; the heavy profile now holds 182. The checker reconciles the
  census against the static selection, not against that text. The purpose
  line is left for LDG-3298, which changes the heavy profile's membership.

## Commands

From a neutral working directory (`R` is `C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`,
`LIB` the installed build, `REPO` the worktree):

```sh
R --vanilla REPO/tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live>
R --vanilla REPO/tools/generate-claims-index.R
R REPO/dev/test_cut/fixture_probe.R --lib=LIB
R REPO/dev/test_cut/lifecycle_demo.R --lib=LIB --repo=REPO
R REPO/dev/test_cut/checker_validation.R --lib=LIB --repo=REPO --pin=<pin-outcomes-7f65733f>
LEDGR_INTERNAL_DEBUG=0 R REPO/dev/test_cut/fault_run.R --lib=LIB --repo=REPO --commit=126e4196 --tests=REPO/tests/testthat --files=<file listing test-fold-accounting.R> --sites=<run-1 sites.csv> --fault=<fault or clean> --bound=65536 --out=<csv>
```
