VERDICT: PASS

Re-review of bundle D at `C:/Users/maxth/ledgr-wt/cut29-review`, commit 1a1d756c.

## Round-1 findings

- D1: resolved. LTB-0751, LCL-0751 and `availability/affordability.csv` are gone, along with their selection. Mapping row 18 (economics:686) now points to C's LTB-0705, which replays all ten W4 cases. I read that block's accepted, insufficient and final-cash assertions. `afford_generators_last` is no longer claimed in D (preview row: no credit, no failing block); C's preview credits LTB-0705.
- D2: resolved. Each block now declares only faults its preview credits:
  - LTB-0750 (`test-fold-availability.R:174-176`): 7 declared, all credited.
  - LTB-0755 (`:220-223`): 16 declared, all credited.
  - LTB-0756 (`:234-237`): 15 declared, all credited.
  - LTB-0754 and LTB-0757: unchanged, credited.
  - LTB-0758 is deleted.
  - LTB-0761 and LTB-0762 declare no faults.
- D3: resolved. LTB-0758, 0759 and 0760, their claims, and the `tight_cash-*` CSVs are gone. Nothing in `tests/` or the mapping still names them. C owns the tight_cash invariant and lookahead blocks (`test-fold-carrier.R:227`, `:544`, `:554`).
- D4: resolved. `test-fold-availability.R:186` now accepts the restricted hold (B = 4) and the nonmember hold (A = 10).
- D5: resolved. Mapping row 7 is retained only for the ordered `trading_halted|insufficient_cash` reason arm, and that arm is not carried elsewhere.
- D6: resolved. LCL-0757 is now anchored at `contract-context-inspection`, and `:244` separates the pin-recorded cleanup order from the contracted rollback. The new lookahead claim, LCL-0762, uses `contract-execution-decision-and-fill-contexts`, as the accepted pattern does.
- D7: resolved. D no longer extracts its own copy of the `s3_stop_refuse` equity and completion; `availability_expect_record` reads them from `fold-carrier` (`:24-28`). Carrier's projection omits `complete_performance` and `affected_exposure_basis`, so mapping row 15 (economics:584) is `retain` and names exactly those two fields. LCL-0756's INCOMPLETE and gross-basis scope is still carried by the full `s3_risk_mark_never` completion.

Decision 2 in the response (the economics:584 retain): accepted, under integrator decision 4.
Decision 1 in the response (no lookahead for s4_state_context): settled by the integrator. A run with no exposure gets no lookahead check, because halving prices cannot change an all-cash equity path. I accept it.

## New findings

DR1 (minor). `tests/testthat/test-fold-availability.R:308-310` and `fixtures/availability/PROVENANCE.md` (last paragraph).
- Defect: both still say the s4_state_context lookahead limitation "awaits disposition" in `D-response-1.md`. The integrator has now settled it.
- Consequence: the test file and PROVENANCE point at a working document for a decision that is already made. Nothing goes undetected.
- Smallest fix: replace the pointer with one sentence: an all-cash run has no exposure, so the lookahead checker cannot show that the halved bars reached it, and the run gets no lookahead check.

## Checked

- **Full file run.** The brief's `test_file` command on the installed cut29-lib: 8 blocks, 69 expectations, 0 failures, 38.4 s in total. Fast profile: 2 blocks, about 0.1 s. LTB-0750 compares all 5 tables, including completion, so `availability_reference_run` captures completion before the snapshot closes.
- **Recorded refusals.** No new capture was needed, and no `pin_refusals/availability.R` exists. All three negative blocks compare the full class chain and the literal message from pin records already verified by the extractor:
  - `run/condition` for the nonmember and restricted refusals;
  - `R1|short_refused_after_risk`;
  - `run/error_boundary` for the cleanup refusal.
  The test inputs use the recorded IDs (A, B, CCC). The post-risk refusal has no record, so its old block (economics:234) stays retained.
- **New invariant and lookahead blocks.**
  - LTB-0761 runs all shared rules on each of the 7 pin-anchored runs D owns, with opening cash 10000.
  - LTB-0762 runs the lookahead checker on the 6 runs with exposure, with facts kept. The cutoff of 2020-01-02 16:00 falls before both stops, and every pair reaches the halved bars, since the fills at the day-3 open change.
  - The only run left without a lookahead check is the negative cleanup run, which has a stated reason.
  - Both blocks are in `review`, with reasons.
  - LCL-0761 is anchored at `contract-execution-accounting-events`, matching LCL-0555.
- **Scenario inputs.** `availability_scenario()` builds the same inputs, run IDs and seeds as round 1's blocks. All reference comparisons still pass against the unchanged frozen files.
- **No regression.**
  - LTB-0750, 0752, 0754, 0755, 0756 and 0757 still make round 1's assertions, or stronger ones.
  - The invariant checks moved from inline calls to LTB-0761 and now cover all 7 runs.
  - None of the fixed blocks had a frozen table or assertion weakened. The two dropped completion fields are retained under row 15.
- **Mapping.** 54 rows: 5 replacements, all re-read (rows 10, 18, 21, 49, 51), and 49 retains. Rows 7 and 15 were re-read.
- **Fault preview.** 41 conditions. Every block's declared faults match its credits. Faults D no longer detects still have retained old carriers or C's carrier.
