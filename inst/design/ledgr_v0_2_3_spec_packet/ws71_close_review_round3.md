**Verdict: CHANGES_REQUIRED**

Focused Type 1 on the supplied files for `0ded9b8a` and the two installed builds. No product defect or Type 2 concern demonstrated. Provisional until the maintainer reads this report with its brief. Finding 1 blocks close; finding 2 is advisory. A third correction round belongs to the maintainer.

1. **Medium, blocking - the P2 risk-mark stop has no frozen signed-zero witness.** `dev/bench/v0_2_3_cut43_diagnostic_records/run.R:423`, `README.md:122,393`, and `tickets.yml:16634` still leave this part of decision (10) and synthesis Section 5's stop-phase/signed-zero inputs uncovered. `R/fold-loop.R:494` stores the whole decision segment before the risk chain, with missing post-risk targets. Neither the stale-mark family nor the reconciliation-stop family exercises it.

   `ws71r3_zero.R` reproduces it on both libraries, first read and after reopen. On day two, ZERO has `current_close`, target/before-risk bits `8000000000000000`, position bits `0000000000000000`, and a missing post-risk target. The negative zero is physically stored. The seven-row full traces have the same digest, `fc3531df51898c1636b3dd8ae78314a9afb5cdc3358877c30c8c4a689e42b0e3`; history, point explanation and physical rows also compare equal. This is missing evidence, not a zero-handling defect.

   Exact family to append and freeze from the retained base, preserving existing records:

   ```r
   signed_zero_risk_stop = function() run(ledgr::ledgr_experiment(
     env$availability_snapshot(list(AAA = rep(NA_real_, 4), ZERO = rep(10, 4))),
     function(ctx, params) {
       target <- ctx$hold()
       target[["ZERO"]] <- -0
       if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["AAA"]] <- 2
       target
     }, opening = ledgr::ledgr_opening(100),
     risk_chain = ledgr::ledgr_risk_max_weight(0.5), cost_model = zero),
     "signed-zero-risk-stop"),
   ```

   Pending that extraction and comparison, replace the README State's completion claim and LDG-3340's corresponding evidence claim with: "Items 2 to 5 are done and item 6's protocol is registered. Item 1 remains open for the P2 risk-mark-stop signed-zero record. The existing 49-family totals describe the recorded population. The base A/A window and entry measurements remain open." Append to README finding 5 and the workstream's `close_review`: "Round 3 found a third route: a risk-mark stop retains a current-close negative-zero target with positive-zero positions and missing post-risk target. Its frozen witness remains outstanding and blocks close." After extraction, recompute totals and record the additional lateness for the maintainer's disposition.

   **The search is bounded for this raw-target/positive-zero-position mechanism.** There are exactly three calls to `loop_add_decisions`: ordinary non-clean decisions at line 693 (the stale-mark witness), the P3 reconciliation stop at 573 (the new stopped witness), and the P2 risk-mark stop at 494 (missing). P1 stops invoke no strategy; P5 exceptions roll back the segment. This closes the control-flow inventory, not every possible combination of mark/reason/sizing values. There is no need to discover an unbounded sequence of stop branches.

2. **Low, advisory - name the small excluded publication prefix precisely.** `timing/marks.R:70` and `dev/bench/timing/protocols/cut43-diagnostic-records-1/protocol.md:77-83` begin at the helper inside the layout, not the layout's entry. Before it are the no-pulse check, `np <- n_done`, `p <- seq_len(np)` and `nrec <- as.integer(hd_has_recon[p])` (`R/fold-loop.R:838,910-917`). The last operation grows with pulses. The protocol discloses an excluded prefix, so this is not the previous undisclosed publication gap. A synthetic 7,213-pulse prefix averaged 36 microseconds over 10,000 repetitions on this busy host; it is negligible beside the sampler's millisecond instrumentation for the registered pulse count, not a performance-gate measurement.

   `ws71r3_endpoints.R` demonstrates the exact boundary: if that prefix took one second, complete publication exclusive would be 7 seconds and the current clock would print 6. Suggested exact replacement for the protocol's two sentences beginning "The few statements": "Before this mark, publication checks for no pulses and layout assigns np, constructs p, and extracts and converts hd_has_recon[p] to nrec. This pulse-sized setup is excluded; the clock starts at ledgr_marks_part_counts(), not at loop_layout() entry." No close block follows from this measured small omission.

Checked:

- `run.R --base-form --stored` on base and the same with `--reopen` on candidate; `ws71r3_audit.R`, `report.R` on both outputs, and `compare.R`: all 967 frozen tables, kept lines and digests equal; 1,303 compared tables equal, including 288 stored tables. Totals reproduce: 49 families, 58,252 trace rows; field map 963 blocks, 54,114 cells, 51,105 holds, 672 all-hold and 169 no-hold blocks, all violation counts zero; 3,008 boundaries over 48 publicly traced families, all violation counts zero. Frozen files total 1,792,328 bytes, consistent with 1.79 MB. No further population/count discrepancy found in the README, ticket evidence or `close_review`.
- The earlier 48 files are byte-identical to retained round-1/round-2 outputs, with all 947 manifest rows identical. `signed_zero_stopped` matches round 2's code and retains the required negative zero in the full trace and three explanation records. The all-family runs plus `check.R --families=signed_zero_stopped` in the opposite read modes cover both builds first-read and reopened: 20 tables per targeted check.
- `gut.R`: all four alterations detected, with files and digests, controls equal. `timing/gates.R --probe`: `CUT43_PROBES_PASS`. `timing/marks.R --probe`: `MARKS_PROBES_PASS`, including round 2's 7-second case, which the old writer-to-fold-return endpoints would report as 6. Missing layout/commit produces no publication estimate; nested validation is subtracted once.
- Sampler run and read modes on both libraries, using only the supplied made-up store: both detect the fold commit and report `after the commit` separately (0.01 s). Each cold read returns 12,999 rows; decode exclusive of validation is reported. The chosen last commit is the transaction's commit on these builds; the handler wraps the fold in that transaction. Protocol endpoints otherwise describe the script. These are smoke runs, not gate records.
- One pass over WS71's `review`: reader/test inventories match searches; field derivations and boundary owners, keys, last-event selection and cutoffs agree with producers. Disposition removes the holding before the later lifetime scan; opening timestamps cannot be split by the public explanation cutoff. Summary arithmetic/order and writer collection remain as reviewed; public execution initializes an empty trace before the fold. `ldg3341_witness.R` on both builds gives identical normal/no-pulse/stopped/exception results, including corruption refusal and original-error precedence. Seven shapes: block columns/one terminal bind; no per-ID full-table scans; no per-element parsing; no new JSON; removed read-back with capability-guarded collection; no pairwise validator; scalar counts/block-list appends and existing typed chunk writes. The missing P2 witness above is the remaining input defect; no other unchecked semantic clause was found within the limits below.

Limits: git refused ownership; no configuration change or commit-range diff was made, so extraction chronology and the claimed unchanged product range are not independently certified. No E: store or private record was opened; private counts/equality remain reported evidence only. Topic-suite/debug-comparison results from earlier reviews were not rerun. No timing window, package check, whole suite, full-history run or network access occurred. Writes are confined to this report and `reviews/ws71r3_*` scratch paths; the worktree is unchanged.

LDG-3340's base A/A and entry measurements, both existing late extractions, and review-before-measurement sequencing remain for the maintainer. This report closes none of them and passes no performance gate. Finding 1 is independent of those measurements. Review its remedy and the eventual entry records before WS72 starts; repeat functional review only if product changes or unequal/new paths require it.

---

**Installation note (Claude, 2026-12-14).** The report above is Codex's text,
unchanged. The brief was drafted by Claude under the maintainer's
instruction to iterate the review. The scratch scripts it names
(`ws71r3_*`) are on the maintainer's machine and not in the repository.
Neither finding is applied: this would be the third correction round on
workstream 71, which stops for the maintainer's disposition. The README's
state and LDG-3340's evidence are changed only to say that item 1 is open
for the missing record.

**Applied (Claude, 2026-12-16).** The maintainer answered "yes" to adding
the third signed-zero case and the protocol sentence and to a fourth review
round. Finding 1: `signed_zero_risk_stop` is in `run.R` as written above and
frozen from the pinned base build (50 families, 987 tables, 58,259 trace
rows); it reproduces on the base and equals the candidate, on a first read
and after reopen, and in its stored tables (1,330 compared tables, 294 of
them stored). Field map on the 50 families: 965 blocks, 54,118 cells, 51,106
holds, 672 all-hold blocks, 170 with none, every violation count zero.
Finding 2: the protocol's two sentences are replaced with the report's text.
This is a third late extraction; the lateness stays for the maintainer's
disposition.
