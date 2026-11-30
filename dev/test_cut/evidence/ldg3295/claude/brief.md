You are the claude reviewer. The commit you are given is c5472752 (C:/Users/maxth/ledgr-wt/cut29-review is detached there). Write your output to C:/Users/maxth/ledgr-wt/cut29-review-out/suite_claude/.

Mode: Type 2 suite review for ledgr, an R backtesting package: Cut 29,
LDG-3295. Two independent reviewers (one Claude, one Codex) get this same
brief and the same records. You are a fresh session, and you have not seen
the other reviewer's work.

Goal (the maintainer's words): the test suite should be "self documenting and
reasonably fast and not bloated and full of ai slop". This review decides
which blocks stay. Nothing is deleted or rewritten here. Your output feeds
the maintainer's disposition table, and workstream 52 then applies it.

The suite today (release head 126e4196): 236 test files, 1,369 blocks, 97,912
maintained test lines against 66,661 lines under R/. The fast lane takes
417 s on GitHub against a 112 s target. The cut requires the maintained suite
to end smaller than R/.

Read first:
- inst/design/ledgr_v0_2_3_spec_packet/tickets.yml, Cut 29 (search
  "  - id: 29" under cuts): decisions 3 to 11, and LDG-3295's acceptance.
- macro_plan.md WS14a, "Test suite" and "Fold-core tests are rebuilt, not
  pruned" (the keep rule and the suspects list).
- The records in dev/test_cut/evidence/ldg3294/ (README.md first):
  - inventory.csv: one row per block, with its lines, profile, seconds,
    claims, topic, class (fold_core, fold_reaching, other), the scope
    functions it entered, and its direct references;
  - block_by_fault.csv and fault_outcomes.csv: run 1, recording which blocks
    catch which registered faults, and which faults are missed or unreached;
  - counts.csv: the frozen baselines.
- tests/claims.yml and inst/design/contracts.md (by topic).
- The test files themselves, under tests/testthat/.

For every block of every test file, decide one of:
- keep: it detects a registered claim or a registered fault that no other
  kept block detects;
- merge: it duplicates another block's protection, so it goes into that
  block (name the target);
- move to review: it is needed, but its cost does not belong in the fast
  lane (real data, parallel workers, long durable runs);
- delete: it protects nothing that another kept block, an executed vignette
  or the type system does not already protect.

Rules:
- For every keep or merge, name:
  - the contract rule or accepted defect it protects (a contracts.md
    rule-group address or the defect);
  - its independent assertion or oracle;
  - the behaviour no other surviving block detects.
  Separate registrations of the same behaviour do not make a block unique.
  A claim ID alone is not a reason to keep.
- Fold-core blocks (class fold_core) are rebuilt in workstream 52 in three
  layers: reference runs, invariants and negative witnesses. For them, say
  which layer the protection belongs to and which existing block is the
  smallest one carrying it. You don't need to design the new files.
- Look in particular at:
  - tests of the build process: the governance report, ticket evidence,
    review records, project metadata, release-claim checks;
  - tests that read source text where a behaviour test or an executed
    article covers the rule;
  - documentation-text checks that executed articles already gate;
  - tests that count internal calls or check helper shapes where a
    behaviour test can see the rule;
  - files named after a ticket, workstream or version (ws4a, workstream8,
    acceptance-v0.1.x, ws16, ws17, ws18).
  Each build-process or governance check gets an explicit retain, retire or
  external-owner disposition.
- Speed. For every fast-lane block above 2 s, say whether its cost is
  eliminated, shared (one fixture or one reference run, decision 6) or moved
  to review. Give an estimate of where the reduction towards 112 s comes
  from, without treating local and hosted clocks as the same.
- Anchors. Record what still protects the recorded pin outcomes (pin
  7f65733f), the v0.2.2 private real-data reference and the dense oracle (its
  repair stays with WS3). A0 is retired as an anchor; account for any
  unrelated negative proofs that depended on it.
- A missed or unreached fault in run 1 is a finding about the current suite.
  Say whether the rebuild should cover it, and where.

Output, both in C:/Users/maxth/ledgr-wt/cut29-review-out/suite_<you>/ (you is
claude or codex):
1. dispositions.csv, one row per block, with columns: file, line, title,
   block_id, class, decision (keep | merge | review | delete), target (for
   merge), protects (rule address or defect), oracle, unique_behaviour,
   layer (reference | invariant | negative | n/a), reason.
   Every block of inventory.csv appears exactly once.
2. findings.md: the pattern-level findings, the build-process dispositions,
   the speed account, the anchors, the missed faults, and anything the
   maintainer must decide, stated plainly with your recommendation.

Work read-only in C:/Users/maxth/ledgr-wt/cut29-review (detached at the
commit you are given). Edit no tracked file. Do not commit. No R is needed;
if you run any, launch it from your output directory, one literal script per
call, and never pkgload::load_all a source tree. Use absolute paths and
`git -C`. Do not touch E:, ledgr-research or vendor data.

Write plainly.
