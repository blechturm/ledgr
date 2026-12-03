# A plain test suite: Type 1 final review

Reviewer: clean-context Claude agent (independent; wrote none of the
documents). Mode: Type 1 final review of the decision synthesis, read-only
at `plan-rev21` (2026-12-03).
Verdict: PASS_WITH_PATCHES. The synthesis holds to binding inputs 1-5 and
the README decision; it argues no settled decision back in and adds no
registry, ID scheme, lane, gate or threshold. Finding 1 adds a third
maintainer decision; findings 2-12 are text patches (10-12 in the macro
plan). All patches were applied in the same commit as this record.

## Findings

1. **Section 8: an accepted-RFC obligation is silently retired.**
   `tools/check-fold-phase-contract.R` parses product source to enforce fold
   stage ownership ("LTB-0279; lean fold core synthesis Q3: stage ownership
   and P2 isolation are binding"); `tests/testthat/test-fold-carrier.R:642`
   and `:1011` call it. The pulse-plumbing synthesis keeps the "five-scenario
   ownership check, one causal owner, P1/P2 isolation" (line 374). Section 2's
   ban on parsing product source removes it. Added as decision 3.
2. **Section 8 routing: factual error and no owning cut.** `contracts.md`
   has no "profile" references. The block-level references are in
   `contract-verification-terminal-and-snapshot-gates` (the terminal-outcomes
   registry mapped to block IDs in `terminal_outcomes_reconciliation.md`)
   and `contract-verification-store-and-codebase-gates` (LTB-0293/0294, "fast
   boundary block", "test lane"). The rebuild deletes those blocks, so it
   owns the rewording.
3. **Section 3: "Retain standalone heavy protocols" rests on a false
   premise.** `tests/heavy-protocols.yml` holds one protocol, `full-heavy`,
   which runs the 66 heavy_protocol blocks; they are old tests to mine.
   `dev/bench` protocols stay where they are.
4. **Section 3: archive or delete?** "Move old tests/" conflicts with
   "Remove the control plane, claims ..."; Section 5's triage needs
   `tests/claims.yml`; Section 6's "in that directory" is ambiguous after the
   move. The machinery moves into `dev/old-tests/` and is deleted with it.
5. **Section 4: two CI points open.** (a) Where the debug comparison runs
   and on what workload; (b) whether the workflow's event tiering stays (a
   CI-cost question the maintainer did not decide).
6. **Section 1 vs Section 2.** Product code is frozen, yet Section 2 allowed
   "separately justified product work"; routed to the product cleanup cut.
7. **Section 7: rerunning corrected misses unspecified.**
8. **Section 5: the mined list could drift into a record format**; and the
   triage of the 7 named regressions and 116 ticket-sourced entries is never
   required to finish.
9. **Section 4: `tools/check-coverage.R` not addressed** (it enforces
   `LEDGR_COVERAGE_THRESHOLD`, default 80, and sets `LEDGR_TEST_PROFILES`).
10. **Section 8: decisions lacked an example or a consequence per option**;
    and `contract-documentation-terminal-disclosure` requires a
    documentation-contract text pin, which Section 2's brittle classes could
    be read to ban.
11. **Macro plan Section 7 contradicts the synthesis**: "or each miss
    explained" is weaker than "correct it before acceptance".
12. **Macro plan WS14a and Section 6: claims-era bullets still live and
    unmarked** ("Fold-core tests are rebuilt", "Self-documenting", "Proof
    before retirement", the "Order" evidence, "Test rules in governance,
    2026-11-30"); and `tests/README.md` had two owners.

## Checked and correct

- `.Rbuildignore` has `^dev(/|$)`; the lint config excludes `dev`.
- `DESCRIPTION` has `R (>= 4.6.0)`; `contracts.md` has 82 `contract-`
  anchors; the 80 % clause and threshold enforcement exist; the
  store-and-codebase clauses match decision 2's list.
- `fault_run.R`: workers run the unmutated build. LDG-3298 run 2: 123/123
  detected with clean gate, debug 0/1, bounds 1/8/65536 and controls; the
  LDG-3299 close names five review-only faults.
- The named tools, the three pilot files (251/472/282 lines),
  `helper-fold-probe.R`, `test-gates.yml` and `heavy-protocols.yml` exist;
  config tests cover the next-open default, omitted-universe expansion and
  no run-row write; the fold-core contract requires `LEDGR_INTERNAL_DEBUG`
  and `ledgr_internal_debug_mismatch`.
- Macro plan revision 21's order, pilot and acceptance otherwise match the
  synthesis.
