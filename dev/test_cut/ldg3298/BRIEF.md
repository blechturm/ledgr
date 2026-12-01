# LDG-3298: authoring brief for pruning and converting the rest of the suite

You own one bundle of ledgr's test-suite rework. ledgr is an R backtesting
package. The product is frozen in this cut: nothing under `R/`, `src/`,
`vignettes/`, `DESCRIPTION` or `NAMESPACE` changes.

The goal, in the maintainer's words: a test suite that is self-documenting,
reasonably fast, not bloated and free of AI slop. Every block that survives
states one claim, says which contract rule it protects, and earns its place.

## What has been decided (binding)

- `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`, the Cut 29 entry:
  decisions (4) the form, (5) the fold core's three layers, (6) fixtures,
  (8) proof before retirement, (9) pruning, (10) speed, (11) budgets; and
  LDG-3298's acceptance.
- `inst/design/ledgr_v0_2_3_spec_packet/suite_disposition_29.md`: the
  disposition table is accepted. Each block's decision (keep, merge, move to
  review, delete) and its reason are in your work file. Apply them as
  written. A decision you cannot apply as written: stop that row and report
  it; don't improvise.
- Maintainer, 2026-11-30 (option A): every file this ticket touches converts
  to the declared form.
- Maintainer, 2026-12-01: the 317 old fold-core blocks that LDG-3297 kept
  ("retained", each with a stated gap) are rewritten compactly into their
  topic file `tests/testthat/test-fold-<topic>.R`. Where a pin record exists
  (the retains marked "convertible negative witness" or "reference/refusal
  extension deferred"), they take the pin form. The others keep their own
  independent oracle. Both kinds use the shared fixtures, and blocks that
  the disposition merges are consolidated into their targets.
- Maintainer, 2026-11-30: refusal messages are recorded from the pin engine
  (see "Refusals" below).

## Read first

- The accepted form, by example: `tests/testthat/test-fold-accounting.R`,
  `test-fold-entry.R`, `test-fold-carrier.R`. Header, block titles,
  `ledgr_test_claim(...)` first lines, the "Not tested here" list.
- `tests/testthat/helper-shared-fixtures.R`: fixtures, reference scenarios,
  `ledgr_test_frozen()`, `ledgr_test_frozen_rows()`,
  `ledgr_test_expect_refusal()`, the invariant and lookahead checkers.
- `tests/test-control-plane.R`, lines 200-320: what a converted file must
  satisfy (the claims view refuses anything else).
- `tests/README.md`; `dev/test_cut/evidence/ldg3297/README.md`;
  `dev/test_cut/ws52/BRIEF.md` and `FIX_BRIEF_1.md` (how the fold topic files
  were built: pin values, PROVENANCE, recorded refusals). Those rules bind
  any pin-form block you write.

## Your inputs

- `dev/test_cut/ldg3298/owners.csv`: every test file and the bundle that
  owns it. `none` marks the seven untouched files; nobody edits them.
- `dev/test_cut/ldg3298/work/<bundle>.csv`: every old block you remove,
  convert or write. Line numbers are at the base commit `cdf04d56`. Read any
  block's base text with
  `git -C <worktree> show cdf04d56:tests/testthat/<file>`. Columns:
  - `role`:
    - `convert`: the block stays in a file you own. Convert it in place
      (or move it into another file you own).
    - `remove`: the block leaves a file you own. Delete it, and any file
      helper only it used. Its new home, if any, is written by another
      bundle (`dest_owner`).
    - `write`: a block from another bundle's file whose destination you own.
      Write it there (a merge or a fold retain); its owner deletes it.
    - `remove+write`: both of the above are yours.
    - `leave`: an untouched file; ignore.
  - `fate`:
    - `keep`, `move` (the disposition's "review": convert and mark
      `# ledgr-test-profile: review`);
    - `merge_away`: consolidate its distinguishing assertions into
      `final_target` (the end of the merge chain), which lives in
      `dest_file`. Discard repeated setup and assertions the target already
      makes. If `final_target`'s block is itself being rewritten (a fold
      retain), merge into the rewritten block. If it was retired by
      LDG-3297, `dest_file` names the replacing topic file: merge into the
      replacing block if the assertion fits its oracle, otherwise write it
      as its own block there.
    - `delete`: remove.
    - `fold_retire`: an old fold-core block replaced by LDG-3297's topic
      files (`replaced_by`). Remove it.
    - `fold_retain`: kept by LDG-3297 with the gap in `retain`. With a
      `dest_file` it is rewritten into that topic file. Without one (the gap
      says "not fold core", or the topic is `other`), it is converted like a
      `keep`.
  - `reason` (the disposition's), `retain` (LDG-3297's gap),
    `replaced_by`, `claims` (the block's registered claims), `faults` (what
    the block detected in run 1, corrected), `profile`, `fast_seconds`, `n`
    (lines).
- The mapping rows for fold retains: `dev/test_cut/ws52/mapping/<topic>.csv`
  (`mtopic` names it).

## The form (decision 4)

- **File names.** One file per contracts.md rule group, named after its
  anchor without `contract-`. For example
  `contract-snapshot-identity-and-verification` becomes
  `test-snapshot-identity.R` (you may drop trailing words). No ticket,
  workstream, cut, version or `v0` in a file name or block title.
  - Fold topic files keep their names `test-fold-<topic>.R`.
  - You create files only for the anchor families of your bundle (table at
    the end), so no two bundles create the same file.
  - Combine your files that cover the same rule group. A block whose rule
    group belongs to another bundle's family stays in one of your files and
    declares that rule; the file header lists every anchor it covers.
- **Header.** As in the fold topic files: the contract anchors covered, the
  oracle kinds used, and a "Not tested here" list naming where the
  neighbouring rules are tested.
- **Title.** States the block's claim as one sentence. No `[LTB-]` prefix,
  no "AT3:", no ticket words.
- **First line.** `ledgr_test_claim("LCL-nnnn", block = "LTB-nnnn",
  rule = "contract-...", kind = "reference" | "invariant" | "negative",
  faults = c(...), defect = "...")`, literal arguments only.
  - `block`: the block's existing LTB ID if it has one (IDs are immutable);
    otherwise a new one from your range.
  - `kind`: `reference`, a comparison with an independently stated expected
    value (a literal, hand arithmetic, a recorded fixture or a contract
    text); `invariant`, a property checked over a run or input (conservation,
    round trip, idempotence, ordering); `negative`, a refusal or a witness
    that a forbidden behaviour does not happen.
  - `faults`: the registered faults the block is expected to catch (from
    `faults`, adjusted after your preview).
  - `defect`: one line, only where the block guards a past defect.
- A failing assertion says which rule broke (an `info =` or a message where
  the expectation's own output wouldn't).

## What not to change

- A kept block's setup, fixture and oracle do not change to make it pass.
  Conversion changes the title, the declaration, comments, history words,
  and setup only where decision 6 allows a shared fixture with the same
  input. If a block fails on the frozen product, report it; don't fix it.
- Don't edit `tests/test-control-plane.R`, `test-test-control-plane.R`'s
  synthetic cases, any `helper-*.R` other than your section at the end of
  `helper-shared-fixtures.R`, other bundles' files, or the `none` files.
- Old helpers (`helper-*.R`) stay as they are; you may call them. The
  integrator removes helpers nobody calls after the merge.
- The pin records are read only. Don't touch `E:`, `ledgr-research` or vendor
  data. UTF-8 or ASCII only.

## Fold retains (bundles F1 to F5)

- Write each into `dest_file`, after the existing blocks, under a comment
  heading that says these blocks keep an independent oracle where the pin
  has no record. Update the file header and its "Not tested here" list.
- Pin form where a pin record exists: reference values via
  `tools/pin-reference/<topic>.R` and the extractor; refusals recorded (see
  below). Otherwise keep the old block's independent oracle exactly (its
  expected values and what they're compared with), on the smallest input
  that carries the rule: a shared fixture, a reference scenario's cached
  tables, or a few rows built in the block.
- Consolidate: blocks the disposition merges become assertions of their
  target; blocks that build the same run read one cached run.
- Update the mapping row (`dev/test_cut/ws52/mapping/<topic>.csv`): set
  `new_file` and `new_block_id`, clear the retain, keep `assertion`,
  `input` and `oracle` true for the new block.

## Refusals

A negative block asserts the refusal's class and its literal message. The
message comes from contracts.md or from the pin's recorded condition, never
copied from source:

- add a case to `dev/test_cut/pin_refusals/<topic>.R` (create it for a new
  topic) and record it on the installed pin (from a directory outside your
  worktree):
  `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla <worktree>/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=<worktree> --topic=<topic> --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals`;
- then extract it with `tools/extract-pin-reference.R` into
  `fixtures/<topic>/refusals.csv` and assert it with
  `ledgr_test_expect_refusal()`.
- A refusal newer than the pin (the pin records `none`): assert the class
  only and keep the old literal assertion as it is. A recorded refusal that
  differs from the current product: report both texts; don't edit either.
- A kept non-fold block that already asserts a literal message keeps it;
  you don't have to re-record it.

## Claims

- Every surviving block in a converted file declares exactly one claim; the
  control plane refuses a block linked both in claims.yml and in its
  declaration.
  - A block with registered claims declares the one it covers fully, in that
    claim's promised profile. Remove the block's LTB from every claim's
    `detecting_blocks` in `tests/claims.yml`.
  - A block without a fitting claim gets a new claim: append it to
    `tests/claims.yml` at the end, under a comment `# <bundle>`, with your
    ID range, `source: "contracts.md#<anchor>"` (the declared rule),
    `scope` (the claim, one sentence), `oracle_class`,
    `detecting_blocks: []`, `promised_profile`, `owner: "maintainer"`.
  - A claim's profile equals its detectors' profile. A block moved to
    review whose claim keeps fast detectors needs its own claim.
- Every old claim link you end needs an end state in your ledger (below):
  - `declared`: a surviving block declares it.
  - `absorbed`: a surviving claim now covers it (merges, rewrites); name
    that claim and the assertion that detects the old claim's smallest
    violating behaviour. If the absorbing claim's scope must grow to cover
    it, edit that scope; never narrow a claim.
  - `retired`: listed in `dev/test_cut/evidence/ldg3295/claims_disposition.csv`
    as retired (accepted already).
  - `kept`: another detector (in another bundle or an untouched file) still
    lists it in claims.yml.
  A claim that loses its last link (in your worktree's claims.yml) is
  removed from claims.yml only as `absorbed` or `retired`. The integrator
  checks every claim's end state across bundles; the review checks each
  `absorbed` argument.
- Check your claims with
  `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla tools/generate-claims-index.R`
  from the worktree. It must run clean (it rewrites `tests/claims-index.md`;
  the integrator regenerates it after merging).

## Fixtures (decision 6)

- Use the shared fixtures (`ledgr_test_fixture_copy()`, three_daily,
  witness_daily, tight_cash) and reference scenarios where the block's input
  is the same. A block built around one odd input builds its own data in
  the block.
- Bundles N1, N2, N4, N5 and N6 may each add at most one named fixture, at
  the end of `helper-shared-fixtures.R` in a section headed by the bundle,
  described where it is built. The suite's limit is eight.
- A store-tampering test copies a fixture fresh before any use
  (`ledgr_test_fixture_copy()`), never a used path.

## Speed and size (decisions 10 and 11)

The whole fast profile runs 306 s locally today; the target is about 70 s.
The old fold retains alone take 149 s. Your budget is the fast-lane time of
everything you own after your work (debug off, local):

| Bundle | Fast s today (what you write or convert) | Budget |
| --- | --- | --- |
| F1 | 66.1 | 5 |
| F2 | 18.1 | 2.5 |
| F3 | 36.9 | 3.5 |
| F4 | 10.6 | 1.5 |
| F5 | 22.4 | 2.5 |
| N1 | 23.0 | 14 |
| N2 | 7.9 | 5 |
| N3 | 10.5 | 7 |
| N4 | 11.3 | 7 |
| N5 | 2.7 | 3 |
| N6 | 5.1 | 3.5 |

- Pre-approved move to review: a block that starts workers, reads real data,
  or runs several durable runs. Put `# ledgr-test-profile: review` before it
  and a one-line reason above. Moving work to review is reported as moved,
  not saved.
- Share setup: one snapshot or one cached run per file where the inputs
  are the same.
- Lines: the fold layer (the fold topic files with your additions) aims at
  15,000 to 18,000 lines in all; rewritten retains should take well under
  half their old lines. Non-fold: a merge adds only what the target lacked.
- If you can't meet a budget without dropping a contract rule, stop at the
  budget you can meet and report why. Don't drop a rule silently.

## Verification in your worktree

- Run each file you changed or created, with debug off and on:

  ```
  .libPaths(c("C:/Users/maxth/ledgr-wt/cut29-lib", .libPaths()))
  testthat::test_file(<file>, package = "ledgr", load_package = "installed")
  ```

  with `LEDGR_INTERNAL_DEBUG` 0 and 1. Record each file's elapsed seconds.
  Never `pkgload::load_all` and never run the profile runner or the whole
  suite (parallel `load_all` corrupts the build).
- Fault preview: for each fault listed in `faults` of a row you write or
  rewrite (fold retains, merges), run the run-1 harness on the destination
  file. Use the fault's debug and bound from
  `C:/Users/maxth/ledgr-wt/cut29-scratch/faults/faults.csv`:

  ```
  LEDGR_INTERNAL_DEBUG=<d> "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <worktree>/dev/test_cut/fault_run.R
    --lib=C:/Users/maxth/ledgr-wt/cut29-lib --repo=<worktree> --commit=126e4196
    --tests=<worktree>/tests/testthat --files=<file listing your test file(s)>
    --sites=C:/Users/maxth/ledgr-wt/cut29-scratch/faults/sites.csv
    --fault=<fault or clean> --bound=<bound> --out=<your output dir>/<fault>_d<d>_b<bound>.csv
  ```

  Run the clean case first. A fault counts as detected when a block fails by
  assertion (or with the fault's registered signal) and the site was
  reached. A fault an old block detected and your files no longer detect
  needs the old block kept (as converted) or a stated reason. Run 2 is the
  real proof; this preview catches losses early.

## What you deliver, in your worktree only

1. The converted, merged, rewritten and pruned test files; emptied files
   deleted; claims.yml edits; your helper section; pin selections, fixtures,
   PROVENANCE and refusal cases where you used the pin form.
2. `dev/test_cut/ldg3298/ledger/<bundle>.csv`, one row per work-file row you
   handled (every role except `leave`): `old_file`, `old_line`,
   `old_block_id`, `old_title`, `fate`, `action` (converted, moved_to_review,
   merged, rewritten, deleted, retired, removed_for_merge,
   removed_for_rewrite), `new_file`, `new_block_id`, `new_title`,
   `declared_claim`, `claim_ends` (each old claim as `LCL-x:declared`,
   `LCL-x:absorbed>LCL-y`, `LCL-x:retired` or `LCL-x:kept`, separated by
   `;`), `assertion` (for merged and rewritten rows: what detects the old
   claim's smallest violating behaviour), `profile`, `faults_previewed`,
   `faults_detected`, `note`.
3. Fault preview outputs under `C:/Users/maxth/ledgr-wt/l98-out/<bundle>/`
   and a summary `dev/test_cut/ldg3298/preview/<bundle>.csv` (fault, debug,
   bound, detected, detecting block).
4. `dev/test_cut/ldg3298/reports/<bundle>.md`, plain and short: files before
   and after, blocks, claims (declared, new, absorbed), lines before and
   after, each file's fast seconds with debug off and on against your
   budget, the fault preview, every row you could not apply as written and
   why, and any decision you could not make within this brief.

## Rules

- Work only in your worktree, at the absolute path you were given. Use
  `git -C`; never `cd X && ...`. Don't commit; the integrator commits.
- Run R only as `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"`, one
  literal command per call, against the installed build
  `C:/Users/maxth/ledgr-wt/cut29-lib`.
- Never edit a script or test file while an Rscript you started is running
  it.
- A product defect a test exposes is reported, not fixed.
- Be plain. No narration in comments; a comment says what the reader needs
  (a rule, a reason, an input's shape). No "Cut", "WS", "LDG" or version
  words in comments either, unless naming an accepted record by its path.

## Bundles, file families and ID ranges

| Bundle | Author | Owns | Creates files for anchors | IDs (LCL and LTB) |
| --- | --- | --- | --- | --- |
| F1 | Claude | fold entry, execution timing, pulse seeds, sweeps and walk-forward | fold topic files only | 0900 to 0999 |
| F2 | Claude | fold carrier, publication, accounting replay, accounting | fold topic files only | 1000 to 1099 |
| F3 | Codex | fold context, preparation | fold topic files only | 1100 to 1199 |
| F4 | Codex | fold availability, corporate actions | fold topic files only | 1200 to 1299 |
| F5 | Claude | fold finalisation, risk, strategy outputs | fold topic files only | 1300 to 1399 |
| N1 | Codex | snapshots, point-in-time facts, JSON, timestamps, demo data, acceptance workflows | snapshot-*, json-* | 1400 to 1499 |
| N2 | Claude | persistence, run store and handles, config, experiment construction, history API, public API | persistence-*, config-*, public-*, execution-identity | 1500 to 1599 |
| N3 | Codex | result readers, metrics, validation metrics, scoring, documentation, build process | result-* (not fills-and-sweep-restoration), documentation-*, verification-* | 1600 to 1699 |
| N4 | Claude | features, indicators, TTR | context-*, strategy-feature-maps | 1700 to 1799 |
| N5 | Codex | sweeps, walk-forward, grids, promotion, sweep persistence, scoring, workers | promotion-*, result-fills-and-sweep-restoration, execution-walk-forward-folds, execution-event-staging, execution-window-start | 1800 to 1899 |
| N6 | Claude | strategy helpers, preflight, provenance, demo strategies, availability (non-fold) | strategy-* (not feature-maps), availability-*, execution-preflight, execution-target-risk | 1900 to 1999 |

The fold bundles may also keep a converted non-fold block (a `fold_retain`
without `dest_file`, or a `keep` in a file they own) in a file named after
its anchor, if no other bundle's family owns that anchor; otherwise they
convert it in place and name the file after the old file's main subject
without history words, and report it so the integrator can place it.

N4 also adds `testthat::skip_if_not_installed("TTR")` to the block at
`test-feature-adapters.R:52` (base line) if it survives: it builds TTR
indicators, and an isolated CRAN run without TTR fails there. This is a
stated setup change, not a change to make a product failure pass.
