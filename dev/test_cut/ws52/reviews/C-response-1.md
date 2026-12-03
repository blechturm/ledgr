# Bundle C, response to review round 1

Applied in `ws52-c` (branch `ws52-c-fix1`), nothing committed, product unchanged.
Paths below are inside the worktree; line numbers are the fixed files'.

## Findings

- **C1** fixed. LTB-0721 compares the reader's output in its own order, with no sort: events in sequence, a reversal's CLOSE leg before its OPEN leg (`tests/testthat/test-fold-accounting-replay.R:65`). Mapping row `accounting-replay.csv` :50 says so.
- **C2** retained. `mapping/accounting-replay.csv`, test-accounting-consistency.R:110: the memory fold's own leg projection is never compared with the frozen fees; retained until both projections are.
- **C3** fixed. Every completed run compared with the pin is checked by both shared checkers:
  - invariant, inline, on the run itself: LTB-0707 bound-one tight_cash (`test-fold-carrier.R:385`), LTB-0708 bound-one s4_dividend_mixed (:422), LTB-0709 s3_stop_refuse and s4_terminal_refuse (:437), LTB-0712 sell_buy (:521), LTB-0718 s3_many_gaps (`test-fold-publication.R:268`); LTB-0713 stays the cached tight_cash_run invariant block;
  - lookahead, in two new review blocks: LTB-0724 (`test-fold-carrier.R:540`, LCL-0724) on tight_cash_run (plain and at bound one), s4_dividend_mixed at bound one, s3_stop_refuse, s4_terminal_refuse and sell_buy; LTB-0725 (`test-fold-publication.R:279`, LCL-0725) on s3_many_gaps;
  - the refused runs (LTB-0710, LTB-0711) and the refused sweep candidates (LTB-0719) return no backtest; a comment says so at each.
  - To do this, the runs became scenarios of the shared helper's form (own bars, facts and snapshot arguments) and `carrier_run()` moved to the bundle-C helper section as `ledgr_test_store_run()` (`helper-shared-fixtures.R:489`), which also returns the fills, ledger and equity. Strategies carry their schedules as literals: the strategy preflight refuses a captured plan (tier 3).
- **C4** fixed, with pin records (integrator decision 1):
  - LTB-0701's three corrupt books: `dev/test_cut/pin_refusals/fold-carrier.R`, asserted at `test-fold-carrier.R:111-115`;
  - LTB-0722's six malformed rows: `dev/test_cut/pin_refusals/fold-accounting-replay.R`, asserted at `test-fold-accounting-replay.R:102-107`;
  - LTB-0716: two cases, the same event again (`repeated_event`, the primary-key refusal) and a new event repeating event_seq 1 (`repeated_event_seq`, the unique (run_id, event_seq) refusal), asserted at `test-fold-publication.R:230-231`, plus the stored event IDs.
  - Every recorded class chain and message equals the current product's. `refusals.csv` in each fixtures directory; PROVENANCE.md updated.
- **C5** retained, every listed row of `mapping/carrier.csv` (old :148, :291, :705, :729, :949, :1030, :1062, :1112, :1155, :1839, :3004, :3054, :3204), each with its own gap; the partial coverage moved to the note.
- **C6** mostly fixed, publication mapping:
  - :75 fixed: the eight invalid `chunk_rows` values refuse with the pin's recorded condition (`test-fold-publication.R:148-155`);
  - :124 fixed: release after drain leaves nothing (:137-138);
  - fills-streaming :46 retained (borrowed connection; both schemas current);
  - :390 fixed: `pending_event_count()` before and after the flush (:183, :185);
  - :477 fixed: five fills through `write_fill_events()`/`flush_pulse_events()` grow the buffer twice; the store holds every column of every block (:189-209);
  - :561 fixed: `ledgr_memory_events` class (:176).
- **C7** retained. `mapping/accounting-replay.csv`, test-accounting-core-consolidation.R:35, pending a recorded kernel witness reaching the 512-lot and fractional opposing-lot cases.
- **C8** retained, all seven rows with their own gaps: carrier :205, :761 (LTB-0870 lacks them), :1611 (LTB-0860/0861 call the validator directly); publication LTB-0520 (sweep-parity compares summaries); other AT8, LTB-0392, LTB-0487.
- **C9** fixed. The seven probe-helper rows name their trust obligation (specification rejection, equivalence, hook reach, frozen observations, unwind, cache invalidation, function marks); :3648 names its runtime exactly-once publication controls; :237 credits LTB-0703 for the opening applied rows.
- **C10** fixed / retained:
  - the 70-chunk retained-diagnostics witness joins LTB-0714 (`test-fold-publication.R:156-165`); LTB-0521 stays retained for the memory summary's equity prefix only;
  - carrier :3864 retained with its blocker: the controls exercise the plan carrier validator, an internal hand-off that production runs only in debug (LR-13); no contract literal or pin record exists, and a fast block could not reach it with debug off.
- **C11** fixed in routing. LTB-0556 is described as fold-core production behaviour (LR-23: `ledgr_marks_clean()` certification and its order after P2, before expansion), in `mapping/publication.csv` and `reports/C.md`; its mark controls are retained explicitly, not converted.

Integrator decisions:

- **Decision 2/5:** C writes the `tight_cash_run` lookahead block: LTB-0724 (LCL-0724, a new claim in C's range; D's LTB-0760 maps to it). LTB-0713 remains the one `tight_cash_run` invariant block.
- **Decision 4:** no copy of another owner's frozen table in bundle C's fixtures. D's `availability/tight_cash-*` and `s3_stop_refuse-equity_curve.csv` are byte-identical copies of fold-carrier's, which D drops.

## Fast-profile time (seconds, standalone process, `test_file`, block totals)

| File | Fast d0 | Fast d1 | Review d0 | Review d1 |
| --- | --- | --- | --- | --- |
| carrier | 2.06 | 2.06 | 26.8 | 26.5 |
| publication | 1.25 | 1.25 | 6.1 | 6.1 |
| accounting replay | 0.75 | 0.78 | - | - |

- Carrier's fast time is still mostly the cached `tight_cash_run` reference (LTB-0713, about 1.6 s with the process's first run). Its review time grew by the lookahead block LTB-0724 (about 20 s: one halved run of the cached reference, two fresh runs of each of the other five scenarios).
- Publication's fast time grew by about 0.25 s: the chunk-size refusals, the 70-chunk witness, the pending count and the five-fill path. All three files pass with `LEDGR_INTERNAL_DEBUG` 0 and 1.

## Fault preview

Rerun in full for the three files (`dev/test_cut/ws52/preview/*.csv`), clean first; the clean case passes at every condition used (carrier d0 b1, b8, b65536 and d1 b65536; publication and accounting replay d0 b8, b65536 and d1 b65536).

- Carrier and accounting replay: every fault has the same outcome as before the fixes.
- Publication: no outcome lost; four faults are now also detected, by the new invariant and lookahead checks on s3_many_gaps (LTB-0718, LTB-0725): `fill_price_ulp` d0 b8, `write_in_loop` d0 b8 and b65536, `zv_valued_prefix_reported` d0 b65536.
- Still not detected, each owned by a retained row as before: `capacity_late`, `live_positions`, `risk_short_check_skipped` (carrier), `ovf_earlier_rows_skipped` and `ordered_total_by_sum` (test-fold-accounting.R), and the publication and accounting-replay faults of retained LTB-0554, LTB-0556, LTB-0519, LTB-0107.

## Decisions

- None from the pin records: every recorded refusal equals the current product's class chain and message.
- The two duckdb constraint refusals (LTB-0716) carry cli bullets that rlang renders when the message is read. The case file records them as a test reads them (`cli.unicode` FALSE, testthat's reproducible output). If the maintainer would rather not assert a database engine's message, those two become class-only.
