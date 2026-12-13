**Verdict: CHANGES_REQUIRED**

Type 1, WS69 / LDG-3337, HEAD `e72c9666`; reviewed product range
`0b2525b1..131f0c71`. Two implementation findings; no Type 2 concern.
Locations below are in `R/availability-provider-prepared.R`.

F1 (medium), A-21, `decision_view` (556-578) and `execution_view` (602-607):
the removed conversions are not identities for every accepted classed cutoff.
This violates decision (2)'s explicit all-caller condition and
`contract-availability-provider-and-timing`'s unchanged provider answers.

An independently constructed, deterministic `as.POSIXct.review69_outer()`
returns a POSIXct subclass at epoch 1; that subclass's conversion returns
epoch 6. With A's lifetime changing between those epochs, B's decision view
returns `quotation_only` / `known_inactive`; C returns `active` / `unknown`,
also with debug on. Separately, a cutoff method returning epoch 1 on its first
call and 6 on its second changes execution-view membership from TRUE on B to
FALSE on C. Both calls succeed on both builds. The existing provider probe
uses ordinary POSIXct values only and cannot establish the broader claim.
These are independent provider calls, not evidence that the ordinary fold
passes such objects.

Remedy: drop A-21 and restore the original conversion sequence, retaining
A-13's internal positions. Apply the view hunks below. Record A-21 as dropped
for this reason in the item table, remaining options and ticket evidence;
the totals become 30 done / 6 not done. Do not restrict accepted inputs to
make the optimization fit.

F2 (medium), A-20, `prepared_seek` (338-358): decision (3)'s prescribed
comparison from a copy of the pre-seek cursor is missing. The implementation
tests only whether the next boundary from the current cursor would advance;
it compares neither the resulting cursor nor readable codes with that oracle.

Scratch failure witness: one instrument, boundaries `c(-Inf, 5)`, codes
`c(1L, 2L)`, seek 1 then 3. Insert `cur <<- cur + 1L` at the start of the
debug skip branch. C accepts the skip and reads code 2 instead of 1: the
incorrect cursor is exhausted, so its next-boundary test passes. A full scan
from the saved pre-seek cursor catches it. The logged forced-skip fault does
fail, but does not demonstrate the required state comparison.

Remedy: apply the cursor hunks below; rerun the scratch witness and the
existing provider/debug probes, then correct the evidence table's description
of A-20. The current production cache invalidation itself checks out.

Exact proposed product patch; not applied:

```diff
--- a/R/availability-provider-prepared.R
+++ b/R/availability-provider-prepared.R
@@
-  # strictly below it moves no cursor, so its scan is skipped; with debug on
-  # the first step of that scan is evaluated and must advance nothing.
+  # strictly below it moves no cursor, so its scan is skipped; debug compares
+  # the cursor and readable codes with a full scan from the pre-seek cursor.
@@
   prepared_seek <- function(cutoff) {
+    if (.ledgr_debug) cur_before <- cur
@@
     } else if (.ledgr_debug && cutoff > last_cutoff) {
-      nxt <- cur + 1L
-      can <- nxt < limit
-      if (any(bound[nxt[can]] <= cutoff)) {
+      expected <- cur_before
+      repeat {
+        nxt <- expected + 1L
+        can <- nxt < limit
+        adv <- can
+        adv[can] <- bound[nxt[can]] <= cutoff
+        if (!any(adv)) break
+        expected[adv] <- nxt[adv]
+      }
+      if (!identical(cur, expected) ||
+          (length(cur) > 0L && !identical(codes[, cur, drop = FALSE], codes[, expected, drop = FALSE]))) {
         rlang::abort("A skipped cursor seek would have advanced a cursor.", class = "ledgr_internal_error")
@@
   decision_view <- function(cutoff, positions, held_only = FALSE) {
-    seconds <- as.numeric(as.POSIXct(cutoff, tz = "UTC"))
+    cutoff <- as.POSIXct(cutoff, tz = "UTC")
+    seconds <- as.numeric(cutoff)
@@
-      resolved <- facts_at(seconds, axis[held_k], axis_positions[held_k])
+      resolved <- facts_at(as.numeric(as.POSIXct(cutoff, tz = "UTC")), axis[held_k], axis_positions[held_k])
@@
-    resolved <- facts_at(seconds, axis, axis_positions)
+    resolved <- facts_at(as.numeric(as.POSIXct(cutoff, tz = "UTC")), axis, axis_positions)
@@
   execution_view <- function(cutoff, ids) {
-    cutoff <- as.POSIXct(cutoff, tz = "UTC")
-    seconds <- as.numeric(cutoff)
-    resolved <- c(facts_at(seconds, ids), list(cutoff = cutoff))
-    members <- members_at(seconds)
+    resolved <- prepared_facts(cutoff, ids)
+    members <- members_at(as.numeric(as.POSIXct(cutoff, tz = "UTC")))
```

Checked and found clean, apart from those findings:

- All 36 items accounted for against the list, both cut reviews and the
  diff. A-12/C-01, C-03/A-15 and C-18 remain unimplemented with their recorded
  reasons. No wider product edit: 13 R files, +160/-122; no src/test change.
  The 21 changed top-level bindings intersect no bound census helper.
  HEAD's R/src/tests/tools equal C. The cash function's parsed expression
  equals `81dee06b` after single-expression brace normalization.
- A-01 retains numeric storage and axis names while stripping the same
  attributes as the old subset. A-02 preserves direction, missing/non-finite
  cases and both refusals' positions, classes and messages; 361 installed-C
  edge pairs match `all.equal()`. A-03 to A-07 preserve skip settlement,
  boundary binding, empty planning, reconciliation and state behavior.
  Searches found no maintained reader of A-09 to A-11's removed fields.
- A-13/A-14/A-16/A-17/A-22 preserve ordering, duplicate/unknown IDs, empty
  shapes and restrictions on their established primitive domains. The cursor
  recomputes its boundary on initialization, advances and rewinds, updates
  `last_cutoff` on skips, and scans at equality. Independent synthetic mixed
  provider calls, including duplicate fixed members, empty selections,
  repeated/descending cutoffs and classed standard times, give identical
  digests on B and debug-on C (64 cases). The custom-cutoff cases above add
  inputs absent from the author's probe.
- C-02/C-04/C-05 preserve helper outputs and refusal order; C-06 keeps the
  integer missing age; C-07 captures and reads its witness under the same
  local flag. C-08 to C-12 retain selected-column coercions, arithmetic and
  field operands; C-13/C-14 retain diagnostic schema order; C-15 preserves
  durable retention and the memory filter. C-21 keeps first/per-price checks
  and classed-operand checks; rerunning the 13-case risk probe on B and C
  gives equal digests and the same six refusals.
- Recomputed all six saved parity comparisons: 191/195 non-clock run
  columns and 32/34 sweep columns agree; the dense sweep's seven records
  agree on all non-clock columns. Read the six debug-cell, four scratch-fault,
  engine/census and 12-workload/57-output debug-comparison logs. C-18's absent
  comparison and its microprobe/drop are recorded correctly.
- Independently recomputed the successor windows from every private raw row
  and peak sidecar. Shared validation passes both; each has one attempt,
  144 distinct successful slots, 12 pairs per cell, 146 host snapshots and
  zero foreign-R annotations. Commits are B/C as registered, with matching
  work across windows. Published aggregates match. Host sampling cannot prove
  continuous absence between samples, as the protocol states.

| Cell | Paired change, ms | A/A noise, ms | Faster pairs | Timing |
| --- | ---: | ---: | ---: | --- |
| Scheduled full-history run | -349.207 | 75.322 | 12 | PASS |
| Short-window run | -29.616 | 40.040 | 9 | PASS |
| Dense run | -16.943 | 33.392 | 9 | PASS |
| Short-window sweep | -110.742 | 76.041 | 12 | PASS |
| Dense sweep | -92.456 | 17.689 | 12 | PASS |
| Unscheduled full-history run | -1336.172 | 108.458 | 12 | PASS |

- The frozen checker differs from its original only by the authorized
  protocol locator/comment; its synthetic probes pass. The five earlier
  windows have the stated failed slots/arms and matching DuckDB error; no
  timing from them enters this calculation.
- Peak returns reproduce: +163.326 MiB versus 8.525 noise, and +36.611 MiB
  versus 14.910. The other four cells do not return. The heap logs and
  same-day validation measurements support the limited descriptions given;
  neither establishes the B-to-C cause. The maintainer's keep disposition
  is recorded without converting exit 3 into `CUT41_KEEP`.
- Recounted all four private profiles: sample totals and the named
  all.equal/ifelse/cursor counts match. Their decomposition is not used as
  timing evidence. The seven-shape walk adds no production row/ID loop,
  frame, formatting, JSON, pairwise validation or environment-held vector
  write; the risk-step loop already existed.
- Suite logs support 631 tests, 8,222 expectations before Cut 42 and 8,224
  on C, both modes, no failures/skips. Build/check logs support exit 0 with
  the two disclosed vignette warnings; clean-HEAD blocking lint records
  229 files and zero findings. NEWS's approximately 4% and further 3% follow
  the paired percentages (4.073%, 2.725%); its unrestricted unchanged-results
  claim needs F1 resolved. WS69/LDG-3337 remain open and Cut 41 accepted,
  with close pending. WS3, the sweep RFC's eleven section-2 inputs, the
  separate DuckDB defect/WS17 handoff and remaining options are recorded.

Limits: no timing job, suite, package check, installation, power-plan change
or worktree edit ran. Private files were read only for aggregates; no private
store was opened. Only files under quiet-shared/reviews were written.
Git ownership refused implicit discovery; explicit read-only metadata paths
allowed verification without configuration changes. R emitted locale startup
warnings; probes completed. Reproducers: [provider/scalar/fault probe](close69_probe.R),
[records/profile checker](close69_records.R), [metadata checker](close69_metadata.R).
The proposed patches have not been applied or certified. Any R change invokes
decision (9): whether the existing timing record stands returns to the
maintainer before close. The memory keep disposition is not reopened.
