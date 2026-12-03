CHANGES_REQUIRED

| Earlier finding | Status | Where / reason |
| --- | --- | --- |
| R1-1 | fixed | LTB-0551 restores the reader census in test-fold-accounting-replay.R:144; LTB-0209 and LTB-0216 restore fast replay counters in test-fold-sweeps-and-walk-forward.R:562 and :626. |
| R1-2 | fixed | test-fold-entry.R:972 restores 80/160 rows and exactly two preparation calls; :978 checks causality calls. |
| R1-3 | fixed | test-fold-accounting-replay.R:402 and :406 assert tbl_df for fills and ledger in LTB-1042. |
| R1-4 | fixed | dev/test_cut/ws52/mapping/sweeps-and-walk-forward.csv:16 and :18 name LTB-0006 and LTB-0015, their assertions, inputs and oracles; retains cleared. |
| R1-5 | fixed | reports/F1.md:84 and reports/F2.md:77 report full owned totals; both route measured exceptions. |
| R1-6 | not fixed | test-fold-pulse-seeds.R:586 still moves LTB-0945 solely for budget. The request is now recorded, but no supplied maintainer decision approves it. The round-2 speed target does not override decision 4; restore fast pending a decision. |
| R1-7 | fixed | Surviving neighbouring files replace all three dead header pointers. |
| Earlier narrowing table: LCL-0022, LCL-0054, LCL-0182, LCL-0543 | accepted by decision | FIX_BRIEF_2.md decision 1, maintainer 2026-12-02; both ledgers record acceptance. Other losses in that table are covered by the fixes above. |

Table paths are under C:/Users/maxth/ledgr-wt/l98-rev/ (test filenames under tests/testthat/; report filenames under dev/test_cut/ldg3298/).

1. R1-N1 (major) C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-accounting.R:243. LTB-1078 moved to review on the claim that fast LTB-0572 detects the same violation. LCL-1078 also promises all five projected bar fields (contracts.md#contract-execution-decision-and-fill-contexts). LTB-0572 compares economic outputs and misses a wrong projected volume. Verified on the installed build, debug on: insert `bars$volume <- bars$volume + 1` immediately after `bars <- substrate$bars` in the in-memory envelope body, recompiling its seat. LTB-0572 passes; LTB-1078 fails both its bar projection and volume assertions. Restore LTB-1078 to fast, or provide equivalent fast coverage of every promised field; registered price/fee faults alone do not justify the move.

2. R1-N2 (minor) C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-pulse-seeds.R:1092. Decision 4 remains unapplied to the formerly fast user-S3-method RNG witness (old test-rng-isolation.R:726). It now runs only inside review LTB-0956, after its worker scenario and mirai skip. This assertion uses a fabricated sweep and needs no workers or durable run; no fast block checks this method's restoration (contracts.md#contract-strategy-reproducibility). Split it into a fast block with its own claim, preserving the caller-state cases.

Verification: b4d4a680, compared with 3f9082e1 and the relevant 4024bbc0 originals. Seven complete files passed with debug off and on: fold entry, execution timing, sweeps/walk-forward, accounting replay, accounting, publication and execution cost model. Used serial testthat::test_file(..., load_package = "installed") against cut29-lib, from outside the worktree. No F1/F2 oracle or ledger case was dropped in these rounds. The round-2 shared store is block-local with separate run IDs; the dense witness gets a fresh fixture copy. Other absorption assertions checked exist. Repository unchanged.
