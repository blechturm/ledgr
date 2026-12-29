# WS132 (LDG-3458): independent Type 1 close review

**PASS_AFTER_PATCHES.** Reviewed by an independent clean-context Claude reviewer, Type 1 close, at `7bdc7dc8` (joint Cut 64 candidate) against `c9ee62fb`. The two required patches are test only and text only. Nothing under `R/` or `src/` has to change for this workstream to close. One advisory (finding 3) is a two-line product change that I put to the maintainer.

Runs were on a scratch copy of `7bdc7dc8` (E:/…/ws132-close/), DuckDB 2.0.1, debug on. Nothing was loaded or built in the review checkout.

## Findings

### 1. Blocks close · test only · changes product code: no

**Three contracted refusals have no witness that fails when the check is removed.**

| Check | Code | Rule |
| --- | --- | --- |
| The read counts its own held nonmembers: `cells = members + held nonmembers` | R/diagnostic-decoder.R:755 | MA3 held suffix, at the SQL read |
| A pulse with a decoded instrument decision must have a header at the view's lookup | R/availability-results.R:550–551 | contracts.md:3945–3946 |
| The bar-native view's configured vector fills the header's cells | R/availability-results.R:750 | contracts.md:3943–3945 |

Evidence. I removed all three in a scratch copy. The fold-evidence topic stayed at 594 of 594 and the result-reads topic at 846 of 846. Each check is needed:

- With the first removed and a reused validation proof: delete the anchors of the held nonmember `AAA`. The diagnostics read returns 16 rows where the reference has 21. The first pulse shows `BBB, CCC` and no `AAA`. The pin refuses at that pulse.
- With the second removed and a reused proof: delete one header of a run whose strategy changes a target. Availability and the point explanation both publish. The pin refuses both.
- With the third removed: set `cells = 3` on one header of a bar-native run. Availability publishes, also with the store token working, because that read runs no whole-trace validation. The pin refuses.

Patch: one case in `tests/testthat/test-persistence-fold-evidence.R`, after "a view read publishes the state it started on…". It passed 11 of 11 on the pin and failed 8 expectations on the copy without the three checks.

```r
test_that("a reused validation proof stands for no held-suffix count, missing header or bar-native header cells", {
  refused <- function(read, at) {
    e <- expect_error(read(), "decision-axis evidence", class = "ledgr_diagnostic_corrupt")
    expect_identical(as.numeric(e$ts_utc), as.numeric(at))
  }
  # The read counts its own held nonmembers: cells = members + held nonmembers.
  f <- member_record_fixture()
  testthat::with_mocked_bindings({
    expect_no_error(ledgr::ledgr_results(f$bt, "diagnostics"))
    DBI::dbExecute(f$con, "DELETE FROM run_diagnostic_anchors WHERE instrument_id = 'AAA'")
    refused(function() ledgr::ledgr_results(f$bt, "diagnostics"), f$first)
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"), .package = "ledgr")
  # A pulse with a decoded instrument decision must have a header at the view's lookup.
  g <- member_record_fixture(function(ctx, params) {
    x <- ctx$hold(); x[["CCC"]] <- 2; x
  })
  testthat::with_mocked_bindings({
    expect_no_error(ledgr::ledgr_results(g$bt, "availability"))
    DBI::dbExecute(g$con, "DELETE FROM run_diagnostic_pulses WHERE ts_utc = ?", params = list(g$first))
    refused(function() ledgr::ledgr_results(g$bt, "availability"), g$first)
    refused(function() ledgr::ledgr_run_explain(g$bt, "CCC", g$first), g$first)
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"), .package = "ledgr")
  # The bar-native view's configured vector fills each committed header's cells.
  h <- member_record_fixture(dynamic = FALSE, sessions = FALSE)
  expect_no_error(ledgr::ledgr_results(h$bt, "availability"))
  DBI::dbExecute(h$con, "UPDATE run_diagnostic_pulses SET cells = 3 WHERE ts_utc = ?", params = list(h$first))
  refused(function() ledgr::ledgr_results(h$bt, "availability"), h$first)
})
```

Round 3's A1 is still open and belongs in the same test commit: add the faults `count` (`v$member[["AAA"]] <- TRUE`) and `held_names` (swap the names `BBB` and `AAA` on `v$held`) to the list at test-persistence-fold-evidence.R:724. I did not re-run those two; round 3 did.

### 2. Blocks close · text only · changes product code: no

**NEWS and the contract say a little more than the code does, in four places.** This finding carries my recommendation on A2 and the patches for A3 and A4.

a. **A2. NEWS.md:49–50, "one committed state of the store from start to end".** Before `BEGIN` the read runs the store gate and the run-row read (R/backtest-handle.R:215–219), then the source binding and the snapshot's seal check, which on a cold process includes the whole snapshot hash (R/availability-results.R:780, :885; R/snapshot-verification.R:125–166).

  - *Are these contributing reads?* No. None of their values is published. The explanation's status is read again inside the transaction (R/availability-results.R:11–15). They only decide whether the read may proceed. Condition 2 lists diagnostic evidence, membership, positions, marks, header verification and the projection. All of those are inside. The contract's sentence (contracts.md:3948–3950) claims the same list and is accurate.
  - *What can an overlapping read publish that no single committed state gives?* Only this: a second connection rewrites the snapshot's seal row, or the run's binding columns, between the gate and `BEGIN`. The read then publishes the projection of the later state, which that state's own gate would refuse. If the commit changed nothing else, the values equal the earlier state's. If it also changed sealed rows, the values are the later rows under the earlier seal. ledgr itself never rewrites a sealed snapshot's row. The later state's membership proof and a cold validation still run, because the token changed. The content hash is a process-level proof by design and was never per read.
  - *Recommendation: narrow the wording, leave the code.* Moving the seal check inside buys protection against a raw rewrite of the seal row timed into a gap of milliseconds, at the price of a product change.

  Patch, NEWS.md:49–51: replace "now read one committed state of the store from start to end. A change committed on another connection during the read is not mixed into it;" with "now take the decision trace, membership, positions, marks and decision headers from one committed state of the store. The checks that open the store and confirm the snapshot's seal come first. A change committed on another connection after them is not mixed into the read;".

  Patch, contracts.md:3950, after "to the published projection.": add "The store gate, the run's source binding and the snapshot's seal check come before that state."

b. **A4. contracts.md:3955–3956 omits the store condition** (R/diagnostic-decoder.R:659–665). Patch: after "it is stored only by validation outside a transaction, before the read," add "and only when the store token is the same before and after that validation,".

c. **A3. contracts.md:3956–3957, "read after the transaction's snapshot is fixed", holds for the run store only.** A separately attached snapshot file gets its snapshot at its first read, which comes after the file look. Patch: write "after the transaction's snapshot of the run store is fixed" and add "A separately attached snapshot file is read-only on the connection, and its snapshot is fixed at its first read." Reach: round 3 found no way to commit to that file on Windows while it is attached. POSIX is unchecked.

d. **contracts.md:2218–2221, "each read of the decision trace in its own statement … and a read whose filters select no row".** A read whose filters exclude holds (for example the stop rows, R/availability-results.R:23) rebuilds no axis and proves none (R/diagnostic-decoder.R:894–895). The result-reads group already says "a read that generates holds". Patch: "each read that generates holds, in its own statement: a full or filtered history, a point read also when a stored decision answers it, and such a read whose filters select no row".

Optional, same commit: contracts.md:3958–3961 says "a commit that left both unchanged". Write "a change that left both unchanged (a commit inside one file-time tick, or a file replaced by one of the same size and time)". The token has no file identity.

### 3. Advisory, for the maintainer · changes product code: yes (two lines)

**The read's refusal assumes that no stored row sorts before its proof row.** The proof row has sequence 0 and the R side looks only at the first row (R/diagnostic-decoder.R:868–870). Stored sequences are positive only because whole-trace validation says so. The table has no such constraint (R/db-schema-current.R:453–468).

Input, run on the pin: reuse the validation proof (token made blind, as the suite does). On a second connection set one header's digest to the empty-list digest and insert one `run_diagnostics` row at sequence −1. `ledgr_results(bt, "diagnostics")` returns 23 rows with sequences −1, 0, 1, 2 and no refusal. The proof row comes back as a data row. With the digest change alone the read refuses. With the token working, validation refuses ("coverage").

Why advisory: it needs a second, separate damage to the trace, and validation refuses it whenever it runs. The contract's proof boundary assumes intact producer evidence. Read strictly, the maintainer's sentence "without relying on an earlier verification or a cache hit as proof" covers it, so the call is his.

Patch (R/diagnostic-decoder.R:868–870). In a scratch copy it refuses the input above and keeps the fold-evidence topic at 594 of 594:

```r
    if (with_holds && nrow(answer) > 0L && answer$diagnostic_seq[[1L]] <= 0L) {
      # A stored sequence is positive: a row before the proof's row is corrupt.
      if (answer$diagnostic_seq[[1L]] < 0L) ledgr_diagnostic_abort_corrupt("coverage", ids)
      ledgr_diagnostic_require_axis(answer$ts_utc[[1L]], ids)
    }
```

### 4. Advisory · changes product code: yes, if taken · not recommended now

**A2 and A3, the product alternative.** `ledgr_prove_source(con)` as the first statement of the two declared read callbacks (R/availability-results.R:783, :887) would put the seal row inside the snapshot. Its read of the source catalogue would also fix an attached file's snapshot before the file look. I did not run it. Take it only if POSIX reach for A3 is shown, or with another product change.

### 5. Advisory · changes product code: yes, if taken · no action needed

**The rollback is not shielded as the `BEGIN` is** (R/diagnostic-decoder.R:686–690). A second interrupt during the exit handler, or a rollback that fails after an error (it is swallowed), leaves the connection inside a transaction. Where the handle keeps that connection, later reads take it for a caller's: cold validation, one old snapshot, never ended. I have no input that produces it; this is from reading. Patch if wanted: wrap the handler's body in `suspendInterrupts()`.

### 6. Advisory · text only · changes product code: no, except the two comment items

- **A5.** handoff.md:160–161, "no baseline test was changed", is true of round 2 only. Add: "the workstream's one baseline amendment is the recovery test, under the maintainer's disposition (below)".
- The validator's header comment (R/diagnostic-decoder.R:356–374) lists four checks and not the digest comparison. Add a clause to item 4 when the file is next touched. This is a comment in a product file.
- The help text (R/condition-reference.R:1047–1049) names only a member-list difference. The same refusal is raised for a held-nonmember count, a lost close and a missing header. Roxygen in a product file; same timing.

### 7. Advisory · decoder maintainability · no change asked

See check 5. Nothing there needs a patch.

## The checks

**1. The proof, end to end.** Read, then run. Capture is at R/fold-loop.R:449–458: the context's own `members`, after the context is built and before the callback, one integer per pulse, one digest per run of identical lists. A header without a digest index is an internal error (:1096). R and SQL frame the same bytes: decimal byte length, colon, UTF-8 bytes, no separator, an empty group giving the empty digest (R/diagnostic-codec.R:13–29). I ran one extra vector, an identifier of 100,000 bytes, equal in both. The commit comparison is one column of the existing axis statement (R/diagnostic-decoder.R:549) and is raised first (:551). Every read that generates holds carries the `unproved` relation (:752–755) and its branch outside the filters (:863); the stored-point pre-read is gone, so a stored point takes the same statement (:896–900). The views check at committed headers (R/availability-results.R:587–606, :746–752). Recovery validates cold inside its transaction before replay or any write, for both terminal states (R/derived-state.R:102–106). An equal-width substitute is refused at each of these; the suite shows it and I re-ran the topic. Paths without the proof: reads whose filters exclude holds, which rebuild no axis (finding 2d); discovery counts; and the input of finding 3.

**2. Held suffix.** Read. SQL: `extras` (R/diagnostic-decoder.R:310–314) has one row per header and held nonmember, excludes members, takes "held" from the anchors, and numbers after the prefix by byte rank. The count is checked at :509 and :755; a held cell without a stored decision or finite close refuses (:749–755). R: unique axis, byte-ordered suffix, all held, positions agree, axis fills the cells (R/availability-results.R:561–606). Which instrument is held rests on the anchors, and only whole-trace validation checks those against the ledger. That is the synthesis's "verified position evidence". Finding 1 covers the count's missing witness.

**3. One consistent read and the cache.** Read; the three clauses of finding 1 and the input of finding 3 were run with a blind token. The token holds the process nonce, both store paths, the snapshot id and root, the coverage rows and summary hashes just read, and existence, size and modification time of each store file and its WAL (R/diagnostic-decoder.R:93–126). Inside ledgr's transaction the order is coverage read, id read, summary read, file look (:591–619). The argument needs only that the run store's snapshot is fixed no later than the file look; the coverage read guarantees that whatever the id read does. Used and never stored inside: :627, :652, :664. Outside a transaction a proof is stored only when the token is the same before and after validation and no transaction is open (:659–665). The coverage and summary rows in a stored token may be older than its file look. That is safe: a later hit reads them again and requires equality. A caller's transaction returns at :682, validates cold, and nothing is begun or ended. The exit handler is registered before `BEGIN` (:686–698); see finding 5.

I found two sequences in which a proof is used for a state it was not computed on. First, a change the files do not show: a commit with checkpoint inside one file-time tick that keeps the size, or a file replaced by one of the same size and time. An ordinary copy does not do this: restoring a copy of the validated state is the validated state, and any other content has another time unless the time is set by hand or the filesystem's tick is coarse. Second, a commit to a separately attached snapshot file between the file look and that file's first read (finding 2c). Otherwise none: two handles have separate caches on the same file evidence; a reopened handle keeps a cache whose token carries the process and file state; a copy has another path; several runs change both the key and the token's rows; an in-memory store or a missing path gives no token and no cache. The contract's residual statement is accurate. It is complete once 2b and 2c are in.

**4. A2 and the other advisories.** Finding 2a. A1: open, test only (finding 1). A3: text patch 2c; product alternative in finding 4. A4: text patch 2b. A5: finding 6. A6: agreed, no change.

**5. Decoder complexity.** Read whole.

- One axis formulation: `ledgr_diagnostic_axis_cte()` (:201–316) is the only SQL membership resolution. The validator (:504) and the reads (:741) build on it. The digest expression exists once (R/diagnostic-codec.R:25–29).
- Stated twice: the comparison (:549, :754) and the cells count (:509, :755). Each consumer checks the relations it uses, as MA3 asks. A shared constant would not help a reader. Leave.
- Three spellings of "the stored instrument decisions": :322–329, `xstored` :744–747 (new), `stored` :756–758. `xstored` could be the helper under the suffix filter: three lines saved, an unmeasured plan change on gated reads. The handoff declined it with that reason. Leave.
- Removable without changing any result: the `point` guard (:737–738, :760, `open` at :776–777). `gaps` (:778–779) removes the same cell, and the handoff's re-measurement shows no saving. It is there because MA3 and the maintainer's decision say to keep the shortcut. Removing it saves four lines and a comment and is his call.
- `!own` at :652 repeats :664 for correctness and saves two id reads. Keep.
- `ledgr_member_digest_sql()` takes two arguments that both product call sites give the same values; only the vector test varies them. Fine.
- No dead branch, no new mechanism, no second decoder. `ledgr_diagnostic_consistent_read()` has two callers and one varying argument.
- Outside the axis and reconstructing statements, one `COLLATE C` each went into the discovery summary (:942) and the stopped IDs (:969), and six lines into `R/diagnostic-records.R`. Same defect class as round 1's finding 4. Those two functions are otherwise not byte-exact, so the hardening there is partial and harmless.
- The SQL is long `paste0` text, as before. The new relations are named and described in the two header comments (:190–198, :721–730).
- Size: +411 −131, net +280 lines in eight files; the decoder +204 −90. About 113 of the net are comments. The proposal estimated 200 to 260 in seven files with the decoder about half. It predates option C (+117 −41 by the handoff) and the review fixes. `R/availability-provider-prepared.R` was not needed; `R/diagnostic-records.R` was added.

**6. Optimization style.** Read. The fold adds, per deciding pulse, one field read, one `identical()` and one integer write; a digest only on a changed list. The digest vector grows by append, bounded by the number of list changes; each append already costs a digest. The view adds vectorized checks inside the existing per-pulse loop and no loop over instruments. The kept indexes are keyed on all four name lists (R/availability-results.R:563–564) and on member count and axis (:591); flag values are checked fresh every pulse (:604–605). That is correct. I see no smaller form that keeps the count in the key. `ledgr_availability_headers()` reads every header of the run for one explained decision: a few thousand short rows, no finding.

**7. Format step.** Read. Marker 137 (R/experiment-store-schema.R:1), codec 4 (R/diagnostic-codec.R:7), column and check (R/db-schema-current.R:487, :490). The golden rows carry both. The current-format test expects 136 to refuse as older. Coverage with any other codec rule refuses (R/diagnostic-decoder.R:569–584). No `136`, codec 3 or missing-digest fallback exists under `R/`. I did not run the current-format topic.

**8. Tests.** Read, then run. `git diff --numstat 078a685e 7bdc7dc8`: fold evidence +628 −0, state reconstruction +15 −2, result reads unchanged. The one changed baseline expectation is the approved recovery refusal (test-state-reconstruction.R:260–280), with the positive witness kept. The other test files in that diff are WS126's and Cut 68's. The new cases are named by rule. Two spot-checks in a scratch copy: without the DONE recovery validation (R/derived-state.R:104–106) the first case fails three expectations, the run published as `DONE`; without the lost-close clause (R/diagnostic-decoder.R:755) "a held nonmember needs a sealed close…" fails four and errors once. Finding 1 names the three checks that nothing fails for.

**9. Contract, NEWS, help.** Read. The three distinctions on ledger authority are stated (contracts.md:4187–4194). Stored points and empty results are stated in both groups. Findings 2 and 6 list the differences.

**10. Scope.** Read. No change to economics, identity code, binding keys beyond the store marker and codec rule, or fold semantics; `can_encode` is an existing condition, not a new mode. NAMESPACE is unchanged. One persisted column. The other nine `R/` files changed on the candidate are WS126's and the format step's and are not on WS132's paths.

## What I ran

- Fold evidence 594 of 594, state reconstruction 497 of 497, result reads 846 of 846, on the unmodified scratch copy.
- Two mutation copies and one patch-trial copy, with the results given above.
- Scratch probes with a blind token: the input of finding 3 and the three inputs of finding 1.
- Everything else is from reading. No timing, no whole suite, no package check.

No message about an exclusive timing window reached me. All R work had ended before this file was written.

## What I could not check

- DuckDB 2.0.0. All my runs were on 2.0.1.
- Debug off, the whole suite, the debug comparison, both package checks, and the eight other topics that read availability.
- Timing and the Cut 43 gates, and any cost of the patch in finding 3 (one integer comparison on the first row).
- The private long-window store and the removal-control scripts under `dev/audit/ws132/`; I read their records only.
- POSIX file locking for A3, and filesystems with coarse file times.
- An in-memory store. My probe's snapshot turned out to be a file.
- Identity: that run and snapshot identities are unchanged is from the diff, not from a comparison.
- The product alternative of finding 4 and the patch of finding 5 were not run.

## Confirmation of the close-review patches

**PASS** at `ab5e0794` against `3d9024dd` (`7a2f7006` the patches, `ab5e0794` the handoff and records). Same reviewer, a focused confirmation and not a new review. Nothing remains open from findings 1, 2, 3 and 6. Findings 4, 5 and 7 were not taken, as decided.

1. **Finding 3: confirmed.** The product change is my patch and nothing wider: one condition changed and two lines added at R/diagnostic-decoder.R:869–873. The only other changes under `R/` are the validator's header comment (:369–370) and the roxygen of `ledgr_diagnostic_corrupt`. `src/` is unchanged. The witness "a stored row before the proof row is refused under a reused validation proof" makes the store-file probe blind, so the validation proof is reused. On DuckDB 2.0.1 in my scratch copy it passes 6 of 6 with the correction and fails 1 of 6 with the two lines reverted. The checked-in 2.0.0 records say the same: 5 of 6 before, 6 of 6 after.
2. **Finding 1: confirmed.** My case is in as given and passes 11 of 11. The two fault arms `count` and `held_names` are added. Spot-checks in scratch copies, each against the patched tests:
   - without the read's cells clause (R/diagnostic-decoder.R:756) my case fails 2 of 11;
   - with the member count out of the key (R/availability-results.R:591) the projection case fails 2 of 32;
   - with the held names out of the key (:563–564) it fails 2 of 32.

   The failures are counted, not labelled by fault. Round 3 recorded that the six earlier faults stay green under those two key changes, so the failures are the new arms'.
3. **Finding 2: confirmed.** NEWS and the contract carry my wording: the gates before the one committed state, the store condition, the run store's snapshot and a separately attached snapshot file, the reads that generate holds, and a change the token cannot see. `R/availability-results.R` is unchanged, so every read of condition 2 is still inside the transaction: the decode, membership through the provider, positions, the header lookup, marks, terminal evidence and the projection all run in the callbacks at :782–784 and :886–888. One note on the NEWS sentence: a commit that lands after the opening checks and before the transaction begins is seen whole by that read. "Not mixed into the read" is accurate for it.
4. **Finding 6: confirmed.** The handoff names the amended recovery test (handoff.md:193–196). The validator's header comment lists the digest comparison. The help text names the held-nonmember count, the lost close and the missing header. The Rd text equals the roxygen text; I compared them by reading and did not run roxygen.
5. **Tests and scope: confirmed, with one precise note.** Only `tests/testthat/test-persistence-fold-evidence.R` changed under `tests/`: +60 −1. The one changed line is the fault list of the projection case, which gained the two arms. No setup or expectation was removed or weakened. The two commits touch twelve files: NEWS, the contract, two `R/` files, the Rd, one test file, the handoff and five witness files. Nothing else.

**Ran** (scratch copies of `ab5e0794` under E:/…/ws132-close/, DuckDB 2.0.1, debug on): the fold-evidence topic, 619 of 619 in 30 cases (594 before, plus 11, 6 and 8); the three witness cases on the pin and on two mutated copies, with the results above. **Read:** the diff of the two commits, the handoff's close-review section, the witness script and its four records. DuckDB 2.0.0 is from the records only. No whole suite, no package check, no timing. No message that the timing window was starting reached me; all R work has ended.
