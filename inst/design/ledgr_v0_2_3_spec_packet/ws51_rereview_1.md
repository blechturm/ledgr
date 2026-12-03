Verdict: CHANGES_REQUIRED

Mode: Type 1 focused re-review of LDG-3296, Cut 29, workstream 51, re-review 1.
Independent fresh session; author of neither the work nor the earlier review.
Reviewed HEAD: 5cd5039b13450763474a78da6b05130815161b01.
Correction range: 2d53e44b..5cd5039b (856f66f4 and 5cd5039b).

Findings 2, 5, 6 and 7 are resolved. Findings 1, 3 and 4 remain incomplete.
The correction to finding 3 also introduced the legless-event escape described
below. These are implementation and evidence issues under the accepted direction.

All repository paths below are relative to
C:/Users/maxth/ledgr-wt/cut29-review.

1. Reference cache: not resolved in full.

   Place: tests/testthat/helper-shared-fixtures.R:175-180 and 185-193.
   The new key includes "deparse(def$experiment)", seed, run ID, fixture
   input, debug state and namespace function bodies. The master key at
   lines 87-89 includes the snapshot ID and actual bars. The lifecycle
   demonstration's seed, debug, rebound-function and changed-bars cases
   reproduce as recorded.

   However, deparsed source does not identify a strategy's captured
   configuration. I replaced the same named reference's experiment with
   two closures made by this factory, first with qty = 1, then qty = 2:

   ```r
   factory <- function(qty) {
     force(qty)
     function(snapshot) {
       strategy <- function(ctx, params) {
         x <- ctx$flat()
         x[["A"]] <- qty
         x
       }
       ledgr_experiment(snapshot, strategy,
         opening = ledgr_opening(cash = 5000),
         cost_model = ledgr_cost_zero())
     }
   }
   ```

   With the helper sourced into an environment whose parent is the
   installed ledgr namespace, I assigned factory(1) to
   h$ledgr_test_references$costed_run$experiment, requested the reference,
   recorded the issued-path count, assigned factory(2), and requested it
   again. The keys were identical; no new path was issued; both cached
   first-fill quantities were 1. Calling ledgr_test_scenario_run() on
   the second definition produced first-fill quantity 2.

   This still violates decision 6, tickets.yml:5406-5408:
   "changed inputs, strategy/configuration, fault or debug mode execute
   afresh." The README's "reference frames are reused for the unchanged
   scenario only" (dev/test_cut/evidence/ldg3296/README.md:116) and its
   closure of finding 1 at lines 153-155 are too broad.

   Correction: include the immutable values configuring a captured
   strategy in the scenario identity; execute afresh when that identity
   cannot be established. Deparsed source alone is insufficient. Keep
   mutable helper caches out of that identity. Extend lifecycle_demo.R
   and its recorded output with this captured-quantity transition, and
   retain evidence that an unchanged request reuses frames. Correct the
   completion statements after the case passes.

   I found no spurious invalidation in six repeated unchanged key
   computations or after an unrelated ledgr_sim_bars() call.

2. Earlier decisions in the lookahead checker: resolved.

   Place: tests/testthat/helper-shared-fixtures.R:140-152 materializes
   "diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))"
   before the registered handle cleanup. Lines 287-295 select decisions
   by decision_ts_utc through the cutoff and compare them, excluding
   "price", "detail_json", "execution_ts_utc", "event_seq" and
   "position_after", matching O7's decided_by() exclusions.

   dev/test_cut/checker_validation.R:77-97 includes the weight-cap-masked
   peek and requires exactly "lookahead_decisions". The rerun detected
   that rule alone. The ordinary peeking control detected decisions,
   fills, ledger and equity; the clean scenario detected none.

   Every named claim location was updated: tests/claims.yml:5070,
   tests/testthat/test-fold-accounting.R:117, and
   tests/claims-index.md:3068-3071. The scope now says "no decision made
   up to it (its execution fields aside)". The claims view resolves
   LCL-0556 to LTB-0574 in fast, and the generated-index check passes.

3. Per-event positions: not resolved in full; new escape in the correction.

   Place: tests/testthat/helper-shared-fixtures.R:253-261.
   Comparing cumulative positions per instrument fixes the original
   cancelling-fill-deltas example. Sorting fill legs by event_seq and
   action at line 268 puts CLOSE before OPEN. I checked a reversal:
   buy/open 5, then sell/close 5 and sell/open 3 in one event.
   Both lots_position and lots_close pass the clean transition to -3.

   But line 259 copies an event's tested ledger position_delta into
   its expected lot movement when it has no legs and is not FILL:

   ```r
   moved[is.na(moved)] <- ifelse(
     r$ev$event_type[is.na(moved)] == "FILL", NA,
     r$ev$position_delta[is.na(moved)])
   ```

   That cannot detect a position error on such an event. It also
   contradicts line 256: "an event without legs moves no lot."

   Independent control: on the clean reference frames I doubled all
   ledger/fill event_seq values, inserted a CASHFLOW row immediately
   after the first fill, with the same instrument/time, cash_delta = 0
   and position_delta = 1, and left the fills and equity unchanged.
   The full invariant checker returned character(0). The inserted
   position has no lot. The previous aggregate comparison would have
   detected this unmatched +1, so this is also a correction regression.

   The reversal example above also passes lots_position
   if a legless CASHFLOW with position_delta = 1 is inserted between
   the opening and reversal: ledger positions are 5, 6, -2, while
   lot positions are 5, 5, -3.

   Correction: derive expected position movement independently of the
   ledger delta being checked. A legless cashflow contributes zero.
   Keep missing FILL legs a failure. For any supported non-fill event
   that legitimately changes lots, use independent lot/opening evidence;
   refuse unsupported cases rather than copying the asserted value.
   Add the legless-position control to the one-off validation and require
   lots_position, while retaining the cancelling-delta control and demonstrating a clean
   close-before-open reversal. Update the evidence and README's
   "after every event" completion statement at lines 159-160.

   This implements decision 5's positions-equal-lots requirement and
   contracts.md#contract-execution-accounting-events; it requires no
   product change or expansion of this file's corporate-action scope.

4. Required execution evidence: not resolved in full.

   The added records do establish the real runner and first-file CRAN
   execution. Each census has unique keys and exactly matches its
   current static profile selection. Counts agree with README:177-186
   and all four ordinary summaries:

   | Record | Rows | Passed | Skipped | Error |
   | --- | ---: | ---: | ---: | ---: |
   | fast_d0 | 655 | 655 | 0 | 0 |
   | fast_d1 | 655 | 655 | 0 | 0 |
   | review_d0 | 540 | 537 | 3 | 0 |
   | review_d1 | 540 | 539 | 1 | 0 |
   | cran | 655 | 652 | 2 | 1 |

   All seven accounting blocks and the claims-view block pass in
   fast_d0, fast_d1 and cran. The listed review skips match the records.

   The full-suite assertion is still unsupported. Static preflight at
   5cd5039b finds 1,377 blocks: 655 fast, 540 review and 182
   heavy_protocol. The ordinary records cover 1,195 blocks in each debug
   mode. None of those 182 heavy blocks appears in verify/. For example,
   test-accounting-core-consolidation.R's LTB-0021, "chunked reader is
   identical across its fetch boundary", is absent.

   Thus README:145-146's "full suite with debug off and on" and
   lines 161-162's "full-suite records ... are recorded below" are false
   completion statements. tests/README.md:36 explicitly says heavy tests
   are outside ordinary membership. LDG-3296 acceptance at
   tickets.yml:10669 and round-1 finding 4 require the full suite.

   Correction: supply the missing heavy-profile execution evidence in
   both debug modes at the corrected revision, or complete full-suite
   records covering those blocks. Reconcile selection and outcomes,
   record revision/environment and reproduction commands, and update
   the README/ticket evidence to the actual verified scope. Fast plus
   review alone cannot close this acceptance item.

   The isolated CRAN error is correctly attributed to older work.
   cran_census.csv identifies test-feature-adapters.R:52, with error
   before any assertion. The block calls cut24_certification_witnesses()
   without a TTR skip; helper-cut24-certification.R:34-35 constructs
   TTR indicators. Git blame attributes the entire block to 9ac80163d
   (LDG-3259, 2026-11-25), unchanged by these corrections. The missing-TTR
   skip elsewhere in the CRAN census supports the stated environment.
   Routing this setup issue to LDG-3298 is appropriate; it is not a new
   defect in LDG-3296 and does not invalidate the passing first-file rows.

5. Named conservation controls: resolved.

   Place: dev/test_cut/checker_validation.R:18-22 now requires
   "setequal(names(broken), expected)". Controls at lines 33-43 name
   their expected rule IDs. Lines 47-53 remove each rule and require
   every affected control to fail validation. All five removal cases
   reproduced successfully. These checks now fail when their required
   rule disappears; an unrelated violation cannot stand in for it.
   The committed checker_validation.txt and README:123-135 agree.

6. Failed write protection: resolved.

   Place: tests/testthat/helper-shared-fixtures.R:99-104 checks both
   "isTRUE(Sys.chmod(master, "0444"))" and actual write access,
   restores permissions and unlinks on refusal, and only then publishes
   state$masters[[key]]. lifecycle_demo.R:98-106 injects protection
   failure. The rerun refused with "could not be write-protected",
   published no probe master and issued no copy. Normal master
   protection and writable copying also reproduced.

7. Extractor writes after all checks: resolved.

   Place: tools/extract-pin-reference.R:27-29 changes write() into
   in-memory accumulation: "outputs[[name]] <<- d". The cost, gate and
   FIFO checks and all six projections precede dir.create() and the
   sole write.csv loop at lines 113-114.

   dev/test_cut/checker_validation.R:110-122 provides a bad final FIFO
   source after seeding the destination with the existing CSVs. The
   rerun reported the FIFO digest mismatch and an unchanged destination
   digest list. This matches the committed log, README:141-142, and
   fixtures/fold-accounting/PROVENANCE.md:12-13's "Before writing
   anything" promise.

Verification performed for this review:

Both named demonstrations ran from
C:/Users/maxth/ledgr-wt/cut29-review-out/ws51_rereview1 using
C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe, the installed build
C:/Users/maxth/ledgr-wt/cut29-lib, --repo pointing to this worktree, and
--pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f for checker_validation.R.
The lifecycle outputs reproduced; checker_validation.R reported
"17 of 17 checks as expected".

testthat::test_file() ran test-fold-accounting.R against the installed
package with debug off and on; all seven blocks (13 expectations)
passed in both modes. The additional cache and invariant controls above
ran against that installed namespace with the helper sourced separately.
Static preflight, census reconciliation and claims-index validation ran
without executing the suite.

R/ and src/ have no diff from installed-build source 126e4196 through
5cd5039b. No tracked file or pin record was changed. This review ran
neither the whole suite nor the fault harness. No unrelated finding is
raised. The three remaining corrections above go to the next re-review;
a third correction round requires maintainer disposition.