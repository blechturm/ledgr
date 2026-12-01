F3 round 2: two smaller inputs and one shared inspection snapshot; no assertion, case, oracle, scope or profile dropped. New narrowings: none.

| Block | Before s | After s | Change or reason retained |
| --- | ---: | ---: | --- |
| LTB-0264 | 1.71 | 1.72 | Three bars become two: an unfinished one-pulse prefix and completion still exercise every stored-record assertion. The tampered store stays fresh. Direct config validation does not replace the stored-rerun and reader refusals, so those remain fast. |
| LTB-0094 | 1.44 | 1.26 | The supplied-position inspection reads the same three-pulse snapshot as the fold/inspection comparison; removes its second snapshot build. All four literal position/basis/anchor assertions remain. Runtime/inspection parity still needs its fast run. |
| LTB-1165 | 0.86 | 0.90 | Unchanged. The scheduled-gap witness uses eight venue pulses with membership, missing bars and inactive lifetime inputs. No matching snapshot or cached captured callback exists in this file; retain both calls, the second-pulse entry and absolute age 6. |
| LTB-1163 | 0.86 | 0.89 | Four pulses become two for the run and both candidates. All four preparation counters still expect one per run and two per sweep; two pulses detect repeated per-pulse preparation. No other fast block covers the candidate counters. |
| LTB-0100 | 0.94 | 0.93 | Unchanged. Its 20-bar two-instrument input supplies the literal series/window values, counted fn-only parity and optional TTR warmup. No matching run in the file; the fast claim requires the execution/inspection comparison. |
| LTB-1153 | 0.85 | 0.86 | Unchanged. All six pulses carry a distinct flat, entry, scale-up, scale-down, exit or re-entry observation. Its callback and opening differ from the other runs; retain all transitions and the fast detector. |
| LTB-0287 | 0.57 | 0.61 | Unchanged. It executes no durable run. The session/membership snapshot carries history-policy and assumed/declared price-basis identity inputs; no other block in the file uses that input. The tampered current-record store cannot be shared. |

Comparable owned-fast timing is **11.29 -> 11.23 s** with debug off; debug on is **11.24 s**. The 10 s target remains unmet. These are 44 selected fast blocks in fresh serial installed-library test_file processes on this shared host; the integrator must retime quietly. File and full-verification timings are in reports/F3.md; raw evidence is under C:/Users/maxth/ledgr-wt/l98-out/F3/fix2-*.

Round-1 closure: all recorded narrowings are now marked "accepted by the maintainer, 2026-12-02" in ledger/F3.csv. F3-10's stale current-only self-test assertion is corrected in the ledger and context mapping. F3-1 through F3-15 retain their fixed implementations. F3-16's speed/size stop remains: 4,988 retained fold lines against 9,805 input lines; no witness was removed to meet a budget. Cross-owner consolidations remain for their receiving owners; the original independent fast/profile witnesses stay in place as required.

Verification: all three changed files pass in full, debug 0 and 1 (46 blocks each; zero failures/errors/skips). All 44 owned fast blocks also pass both modes. Clean preview and six fault conditions refresh all 16 affected block/fault outcomes, retaining every detection; cumulative preview remains 36/38 with controls uncredited. Claims generation and whitespace/ownership checks pass. No commit.

For the integrator

Retain the accepted round-1 narrowing table; there is no new decision request. Preserve the existing cross-owner stops and the explicit round-1 runtime/reused_lookup loss record in reports/F3.md for run 2. Shared historical helper renaming is untouched. Regenerate tests/claims-index.md after integration. The remaining fast witnesses have no interchangeable cached runs or same-claim fast substitutes for their durable assertions; no part was moved to review this round.
