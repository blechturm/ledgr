VERDICT: CHANGES_REQUIRED

C1. C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-accounting-replay.R:64 sorts the actual reader output, hiding reversed CLOSE/OPEN legs. This loses the order assertions of C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-accounting-consistency.R:50 (mapping/accounting-replay.csv:2). An in-memory mock reversing legs within each event left all three new blocks passing; the old reversal block failed six assertions. Compare the reader's original order with the recorded projection.

C2. C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/accounting-replay.csv:3 does not preserve the reader/fold fee-convergence witness. LTB-0721 checks stored-reader legs only. The shared fee_legs checker sums reader fees against ledger fees; it never observes the memory fold's legs. A memory-only fee projection error therefore escapes. Retain C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-accounting-consistency.R:110 until both projections are checked against the frozen fees.

C3. C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-publication.R:9 explicitly exempts its reference run from the invariant layer. LTB-0718 and carrier LTB-0707/0708/0709/0712 compare selected pin columns without running the shared checkers on those runs. LTB-0713 checks a separate ordinary tight-cash run, not the other scenarios or the changed publication-bound execution. This leaves fee/lot/cash relationships outside the selected columns unchecked and breaks decision (5)'s every-reference-run requirement. Collect the required tables and apply the shared accounting and applicable lookahead checks to these reference scenarios.

C4. The new refusal layer does not meet the class-and-literal requirement:

- C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-carrier.R:114: three imported-book refusals assert class only.
- C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-accounting-replay.R:101: six malformed-row refusals assert class only.
- C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-publication.R:136: duplicate publication accepts any error, with neither class nor message.

Wrong-message refusals pass the first two; an unrelated append failure passes the third. No matching literal was found in the contracts or supplied frozen captures for these cases; these are unresolved oracle gaps, not missed recorded literals. Keep the corresponding old refusal witnesses retained until an accepted literal source exists, or supply that source and assert the exact condition. Do not copy current product messages.

C5. C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/carrier.csv overstates replacement coverage in the following rows. Old line numbers below refer to C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-ws4a-carrier.R. Each listed behavior could change while the named replacement still passes. Smallest immediate fix: retain the uncovered old block, or identify/add the distinguishing assertion before marking it replaced.

| Mapping line; old line | Uncarried behavior |
| --- | --- |
| 12; 148 | Reject malformed book storage types, lengths, bounds and overlapping segments. LTB-0701 injects only three other corruptions. Imported-book shape validation remains a production entry check; LR-13 does not retire it. |
| 15; 291 | Preserve imported cash, construct an empty book without lot_state, and truncate an extended book whose extra instrument is flat. Opening-constructor records do not exercise those importer branches. |
| 17; 705 | Input immutability outside the fill operation. LTB-0702 copies/checks fill inputs only; a by-reference write in an opening or disposition kernel remains invisible to it. Add the same ownership check around the recorded stream operations. |
| 18; 729 | Opening replay leaves cash unchanged. Returning no cash field does not detect replay charging an opening's notional, or internal cash computation discarded before return. |
| 20; 949 | Stored block replay's cash scan, including a corporate cash row, and its final positions/book. LTB-0703 calls kernel operations directly; LTB-0721 reads legs and never checks replay cash. |
| 21; 1030 | Reject non-scalar/wrong-type totals; preserve typed empty opening and disposition results. Canonical strings discard numeric storage types, and the empty single-fill case covers only fill. |
| 22; 1062 | Refuse corrupted opening reductions, accept the cancellation-drifted fill book under the accepted validation limit, and preserve that book through compiled unpack. Neither a normal frozen opening nor the small fill-reached book tests these controls. |
| 23; 1112 | Sell 2 against opposing signed opening lots +2/-1: close 2, open 0, finish at -1. LTB-0702 has no such starting book. The accepted retirement of debug self-checks does not remove this arithmetic literal. |
| 24; 1155 | Earlier witness error versus later malformed DISPOSITION quantity, including the reversed ordering. The note admits dropping this case for lack of a recorded message; that requires retain. |
| 27; 1839 | Planner mapping on a shuffled context axis, membership-change information and early execution-bar rejection ahead of later rejections. W4 tests only affordability; tight_cash has complete bars and fixed membership. |
| 32; 3004 | The first failing fill's row returned by ledgr_lot_first_failure(). LTB-0703 compares raw kernel conditions, without calling/asserting that bisection result. Returning the wrong row with the same condition passes. |
| 33; 3054 | Separate overflows of closing basis, position, fee-net realization and running totals. The selected overflow streams do not cover all seven old field-specific witnesses; generic overflow detection is not their preservation proof. |
| 34; 3204 | Canonical sweep refusals and fact-free fixed-basket valuation overflow. LTB-0711 runs declared-session durable runs only; the retained spot_fifo block is a different path. |

C6. C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/publication.csv also has uncarried replacement rows:

- Line 3, old same file:75: invalid chunk_rows controls are dropped. The disposition says they *could become* debug-only, not that they are retired. Accepting zero/fractional chunk sizes would pass LTB-0714.
- Line 4, old same file:124: release-after-drain behavior is absent; the replacement never calls release().
- Line 7, old C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fills-streaming.R:46: borrowed-connection extraction is explicitly not carried. LTB-0723 also compares two current schemas, so both can lose a column together.
- Line 10, old C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-ledger-writer.R:390: pending_event_count() is not checked by LTB-0715; a wrong counter with correct eventual rows passes.
- Line 12, old same file:477: the old growth witness uses write_fill_events()/flush_pulse_events(); LTB-0715 uses buffer_event() exclusively. Dropping columns in the pending-fill growth path goes unseen.
- Line 13, old same file:561: the ledgr_memory_events class assertion is absent; a plain frame with identical columns passes.

Retain each uncovered block or carry its missing assertion/path. A note acknowledging a gap is not a retain disposition.

C7. C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/accounting-replay.csv:4 replaces the kernel's deep-lot and fractional opposing-lot arithmetic witness with three reader streams. LTB-0721 never inspects the final live lot arrays, and the cited LTB-0703/0575 selections do not reach the 512-lot growth/consumption case. A damaged FIFO tail or depth-boundary transition can pass the replacement. Retain C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-accounting-core-consolidation.R:35 pending a recorded kernel witness carrying that scope.

C8. Deferred merge destinations are not assertion-level retirement proof in the merged tree:

- C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/carrier.csv:13 and :19: the destination resolves to LTB-0870, which tests four invalid fills, not opening-side/quantity, disposition-fee rules or duplicate positions. The pin's omitted refuse_input stream does contain recorded literals for several of these economic refusals.
- Same mapping:26: LTB-0860/0861 call the target validator directly. They do not detect the fold bypassing it or zero-filling an incomplete strategy return, as the old public-run witness does.
- C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/publication.csv:19: test-sweep-parity.R:203 compares summaries and reconstructed projections, not the candidate's actual native memory events. A memory-event-only defect can escape.
- C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/other.csv:2: the finalisation replacements cover error/interrupt restart, not restart after a successful max_pulses prefix.
- Same mapping:4: retained LTB-0292 does not carry the feature-preparation witness that avoids full carry manifestation and preserves SMA/return disclosure.
- Same mapping:5: retained LTB-0052 does not carry the formatter's pre-epoch scales, empty/invalid-time controls or one-vector-call obligation.

Mark these seven source rows retain with their own gaps until the destinations actually carry them; replace vague owner references with concrete surviving blocks and assertions.

C9. minor - C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/carrier.csv:3 repeats essentially the same retain explanation for seven different probe blocks. Name each block's trust obligation (specification rejection, equivalence, hook reach, frozen observations, unwind, cache invalidation, function marks). At :37, source-text census also omits the retained runtime exactly-once publication controls. These explanations are too generic for the maintainer's block-specific reason requirement. At :14, credit LTB-0703 for the opening applied-row literals; the named LTB-0702 calls fills only.

C10. minor - C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/publication.csv:17 retains the entire memory-summary/diagnostic-growth block without explaining why the cheap 70-chunk identity witness cannot join LTB-0714's negative layer. C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/carrier.csv:38 likewise retains seven expected-cash domain controls without a conversion obstacle. Carry those inexpensive negative witnesses or record the specific blocker; neither needs a new economic oracle.

C11. minor - C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/reports/C.md:155 calls retained LTB-0556 a result-reader decoder. Its block at C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-diagnostic-decoder.R:242 actually tests ledgr_marks_clean() and certification after P2/before expansion: fold-core production behavior (LR-23). Correct that routing/reason. Its small missing/near-zero mark controls can also join the negative layer cheaply; retain them explicitly if conversion remains deferred.

Checked and sound:

- Read all 24 new blocks; examined all 67 mapping rows, including the 35 rows naming new blocks and seven deferred merges; sampled 17 of 26 retains. Read the old blocks and merge destinations relevant to those checks.
- All 23 frozen CSVs match fresh in-memory extraction through the digest-verified readers. Provenance identifies sources, projections and accepted-difference exclusions; no current ledgr computation supplies their reference values.
- All three topic files pass against the installed build with debug off and on. Fast-block elapsed totals, seconds (off/on): carrier 1.96/1.97; publication 1.04/0.96; accounting-replay 0.75/0.80. Measured from test_file results, excluding helper/startup time, with a working Windows UTF-8 locale. Carrier exceeds the one-second aim as its author report already records.
- All 22 new claims and two reused declarations resolve, anchors exist, and promised profiles match. Titles, topic headers, helper use and the 970 topic-file lines otherwise follow the form.
- Declared bound-one expansion/append, P1-stop, P5-commit, capacity and handler-rollback preview detections fit the assertions. record_lost_at_growth uses the registered error signal, not a row assertion; the report says so. Undetected named faults have retained owners or explicit routing to accounting. Retirement still needs run 2.
