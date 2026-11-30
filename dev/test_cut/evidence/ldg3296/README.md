# LDG-3296: the first fold-core file, the shared fixtures and the claims view

Cut 29 decisions 4 to 7. Everything here ran on the installed release head
(`C:/Users/maxth/ledgr-wt/cut29-lib`, built from `126e4196`; the product is
frozen, so its `R/` is the worktree's) from a neutral working directory.

## What changed

| Part | Files |
| --- | --- |
| The first file: fold accounting, decision 5's three layers | `tests/testthat/test-fold-accounting.R` (149 lines, 7 blocks, about 4 s) |
| Shared fixtures, reference runs, invariant and lookahead checkers | `tests/testthat/helper-shared-fixtures.R` (257 lines; one fixture) |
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
| halving every bar after a cutoff changes no fill, ledger row or equity row up to it | invariant | LCL-0556 | |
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
  - a child process's fixture directory is gone after it exits.
- **The shared checkers, validated once with the O7 controls**
  (`checker_validation.txt`, from `../../checker_validation.R`):
  - the costed run breaks no rule;
  - O7's corruptions (cash_delta + 0.01, fee + 0.01, a lot leg's quantity
    + 1) each break the expected rules;
  - O7's peeking strategy breaks the lookahead check and the costed run does
    not;
  - one frozen fee changed by one ulp fails the exact comparison.

  No recurring fault exercise is added.
- **The real profile runner, the isolated CRAN mode and the full suite with
  debug off and on**: `verify/` (see "Verification" below).

## Commands

From a neutral working directory (`R` is `C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`,
`LIB` the installed build, `REPO` the worktree):

```sh
R --vanilla REPO/tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live>
R --vanilla REPO/tools/generate-claims-index.R
R REPO/dev/test_cut/fixture_probe.R --lib=LIB
R REPO/dev/test_cut/lifecycle_demo.R --lib=LIB --repo=REPO
R REPO/dev/test_cut/checker_validation.R --lib=LIB --repo=REPO
LEDGR_INTERNAL_DEBUG=0 R REPO/dev/test_cut/fault_run.R --lib=LIB --repo=REPO --commit=126e4196 --tests=REPO/tests/testthat --files=<file listing test-fold-accounting.R> --sites=<run-1 sites.csv> --fault=<fault or clean> --bound=65536 --out=<csv>
```
