# WS52 / LDG-3297: authoring brief for the fold-core topic files

You rebuild some fold-core contract topics of ledgr's test suite in the
accepted form. ledgr is an R backtesting package. The product is frozen in
this cut: nothing under `R/`, `src/`, `vignettes/`, `DESCRIPTION` or
`NAMESPACE` changes. Nothing old is deleted in this ticket.

## The accepted form: copy it

Read these first. They are the pattern every topic file copies:

- `tests/testthat/test-fold-accounting.R`: one file per contract topic,
  named after its contracts.md section. Each block's title states its claim
  as a sentence; its first line is `ledgr_test_claim(...)` with literal
  arguments; no ticket, workstream, cut, version or `[LTB-]` in a file name
  or title. The header names the contract anchors, the three layers and
  what is deliberately not tested.
- `tests/testthat/helper-shared-fixtures.R`: fixtures (at most eight in the
  whole suite), reference runs (`ledgr_test_reference()`, cached;
  `ledgr_test_scenario_run()`, uncached), `ledgr_test_canonical()`,
  `ledgr_test_frozen()`, the invariant checker
  (`ledgr_test_invariant_violations()`) and the lookahead checker.
- `tests/testthat/fixtures/fold-accounting/PROVENANCE.md`,
  `tools/extract-pin-reference.R` and `tools/pin-reference/fold-accounting.R`:
  how reference values come from the pin's frozen records.
- `tests/test-control-plane.R` (`ledgr_test_claim`, the claims view) and
  `dev/test_cut/evidence/ldg3296/README.md`.
- Accepted direction: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`,
  the Cut 29 entry's decisions (4) to (10), and LDG-3297's acceptance;
  `suite_disposition_29.md`; `suite_review_29_codex.md` sections 1, 4 and 5.

The three layers, and nothing else:

- **Reference.** Compare exactly (canonical text, no tolerance) with values
  extracted from the pin's frozen records, with provenance. Never compute an
  expected value with the code under test.
- **Invariant.** The shared checkers on every reference run of the file.
- **Negative.** A contracted refusal: assert its class and its literal
  message, taken from contracts.md or from the pin's recorded condition.
  Also cover negative witnesses of ownership, order and atomicity rules.

## Your inputs

- `dev/test_cut/ws52/topics/<topic>.csv`: every old fold-core block of your
  topic with decision keep, merge or review. Each row has its title, its
  registered claim(s) and scope, the disposition reason, and the faults it
  detected in run 1 (`detects`).
- `dev/test_cut/ws52/missed_faults.csv`: faults the old suite missed. The
  rows whose `group` is your topic are yours, with the reviewer's guidance
  and the pin case that catches them.
- The pin's records (read only):
  - the gate workloads: `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f/gate/<workload>.rds`;
  - the cut18 cases: `cut18/cut18_pin.rds`;
  - the FIFO capture: `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live/fifo_pin_live.rds`.

  Their manifests are in `dev/lean_core/parity/evidence/ldg3282/`, and the
  workload definitions in `dev/lean_core/parity/loop_workloads*.R`,
  `cut18_witness.R` and `fifo_streams.R`. The switch's accepted differences
  are in `dev/lean_core/parity/evidence/ldg3292/o1_final/accepted.csv` and
  `o4_final/accepted_cut18.csv`.

## What you deliver, in your worktree only

1. **One file per topic.** Name it `tests/testthat/test-fold-<topic>.R` (or
   after its contracts.md section) and copy the form. Only the fold-accounting
   topic (bundle F) extends `test-fold-accounting.R`.
2. **Claims.**
   - Declare an existing claim (the `claim` column) only when your block runs
     in that claim's promised profile and covers its scope. Otherwise define
     a new claim.
   - Append new claims to `tests/claims.yml`, below the "Converted claims"
     comment, with `detecting_blocks: []` and source
     `"contracts.md#<anchor>"`.
   - Use only the IDs of your range (below).
   - Run `Rscript --vanilla tools/generate-claims-index.R` to check that the
     view accepts your declarations. The integrator regenerates the index
     after merging.
3. **Fixtures and scenarios.**
   - Add a fixture or a reference scenario only by appending assignments at
     the end of `helper-shared-fixtures.R`, in a section headed by your
     bundle letter. Write them as `ledgr_test_fixtures$<name> <- list(...)`
     and `ledgr_test_references$<name> <- list(...)`, each described where it
     is built.
   - At most one new named fixture per bundle.
   - A test built around one odd input (most pin workloads are) builds its
     own data in the block and doesn't count as a fixture.
   - A reference scenario's experiment must be self-contained.
4. **Pin values.**
   - Add `tools/pin-reference/<topic>.R`, using only the core's verified
     readers: `pin_gate_table()`, `pin_cut18_case()`, `pin_fifo()`, `fmt()`
     and `write()`.
   - Add `tests/testthat/fixtures/<topic>/` with a `PROVENANCE.md` written
     like fold-accounting's. Name every selected output's accepted
     difference, if any, with its authority and exact transformation.
   - Select small. Don't import whole workloads where a prefix or a few
     tables carry the claim.
5. **Retirement mapping.** Write `dev/test_cut/ws52/mapping/<topic>.csv`,
   one row per row of your topic CSV, with these columns:
   - `old_file`, `old_line`, `old_block_id`, `old_title`, `decision`,
     `old_claims`;
   - `new_file` and `new_block_id`, or `retain` with its reason;
   - `assertion`: what in the new block detects the old claim's smallest
     violating behaviour;
   - `input` and `oracle`;
   - `old_faults` (from `detects`) and `new_faults_detected` (from your
     fault preview);
   - `note`.

   A block whose claim you cannot preserve is `retain` (it stays until the
   gap is settled), not silently dropped. Merges: the merged block's
   assertions live in your new block or in its stated target. An ID
   resolving and a block executing are not detection proof; the assertion
   is.
6. **Fault preview.** For every fault in your topic CSV's `detects` and
   every missed fault you own, run the run-1 harness on your new file(s)
   alone. Use the fault's registered debug and bound from
   `C:/Users/maxth/ledgr-wt/cut29-scratch/faults/faults.csv`:

   ```
   LEDGR_INTERNAL_DEBUG=<d> "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <worktree>/dev/test_cut/fault_run.R
     --lib=C:/Users/maxth/ledgr-wt/cut29-lib --repo=<worktree> --commit=126e4196
     --tests=<worktree>/tests/testthat --files=<file listing your test file(s)>
     --sites=C:/Users/maxth/ledgr-wt/cut29-scratch/faults/sites.csv
     --fault=<fault or clean> --bound=<bound> --out=<your output dir>/<fault>_d<d>_b<bound>.csv
   ```

   Run the clean case first. Record a fault as detected when its declared
   block fails by assertion (or with the fault's registered signal) and the
   site was reached. Write `dev/test_cut/ws52/preview/<topic>.csv`. A fault
   that your new file doesn't detect, while an old block did, needs a
   `retain` row or a note explaining why the rebuild still owes it.
7. **Report.** Write `dev/test_cut/ws52/reports/<bundle>.md`, plain and
   short:
   - files, blocks and claims;
   - lines;
   - the fast-lane time of each file, debug off and on;
   - the fault preview's outcome;
   - each `retain` row and why;
   - any decision you could not make within this brief.

## Budgets

- **Time.** The whole rebuilt fold layer has about 10 s of local fast-lane
  time, and fold accounting already takes 4.5 s. Aim for at most 1 s per
  topic file in the fast profile.
  - Share one reference run across a topic's blocks (they read the cached
    tables).
  - Prefer the smallest recorded workload, or a module-level recorded case,
    that carries the rule.
  - A block needing workers, real data or several durable runs goes to the
    review profile (`# ledgr-test-profile: review` before it) with the
    reason in a comment.
  - Measure and report; don't trade a contract rule for time silently.
- **Lines.** The whole rebuilt fold layer is at most 15,000 lines with its
  helper. Your topic files are not a place to keep old blocks verbatim.

## Rules

- Work only in your worktree, at the absolute path you were given. Use
  `git -C`; never `cd X && ...`. Don't commit; the integrator commits.
- Run R only as `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"`, one
  literal command per call, against the installed build
  `C:/Users/maxth/ledgr-wt/cut29-lib`. For example:

  ```
  .libPaths(c("C:/Users/maxth/ledgr-wt/cut29-lib", .libPaths()))
  testthat::test_file(<file>, package = "ledgr", load_package = "installed")
  ```

  Do this with `LEDGR_INTERNAL_DEBUG` 0 and 1. Never `pkgload::load_all`;
  don't run the whole suite.
- Don't edit `tests/test-control-plane.R`, `test-test-control-plane.R`, other
  bundles' topic files, or any old test file. Don't delete anything.
- The pin records are read only. Don't touch `E:`, `ledgr-research` or
  vendor data. Use UTF-8 or ASCII only.
- A product defect a test exposes is reported, not fixed. The block that
  shows it stays failing only if the contract says so; otherwise report and
  stop that case.

## Bundles, topics and ID ranges

| Bundle | Author | Topics | Claim IDs | Block IDs |
| --- | --- | --- | --- | --- |
| A | Claude | entry, execution-timing, pulse-seeds, sweeps-and-walk-forward | LCL-0600 to 0649 | LTB-0600 to 0649 |
| B | Codex | preparation, context | LCL-0650 to 0699 | LTB-0650 to 0699 |
| C | Claude | carrier, publication, accounting-replay, other | LCL-0700 to 0749 | LTB-0700 to 0749 |
| D | Codex | availability | LCL-0750 to 0799 | LTB-0750 to 0799 |
| E | Claude | finalisation, corporate-actions | LCL-0800 to 0849 | LTB-0800 to 0849 |
| F | Codex | risk, strategy-outputs, accounting (extends test-fold-accounting.R) | LCL-0850 to 0899 | LTB-0850 to 0899 |
