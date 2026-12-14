**Verdict: CHANGES_REQUIRED**

Focused Type 1 against the files supplied for `181cd798` and the two installed libraries. No product defect or Type 2 concern demonstrated. Provisional until the maintainer reads this report with its brief.

1. **Medium - F3 still supplies a proxy for terminal build/write.** `dev/bench/v0_2_3_cut43_diagnostic_records/timing/marks.R:60-69,210` labels writer-construction-to-fold-return, less summary/validation, as terminal build/write. `R/fold-loop.R:847-851,910-950` computes the publication layout first: counts, sequence bases, offsets and cumulative sums are omitted. The interval includes ledger/completion publication and commit, but also post-commit telemetry, equity-vector extraction and returned-state construction (`R/fold-loop.R:1139-1155`). Those are not just a constant-cost tail: equity extraction grows with pulses. Separate equity finalization outside the fold is also outside this clock. Thus the endpoints do not isolate decision (9)'s terminal build/write record. Protocol lines 77-82 accurately disclose the chosen interval, but disclosure does not complete that record. The summary/decode subtractions themselves work.

   Failing case: `ws71r2_endpoint.R` supplies layout at seconds 8-10, writer construction at 10, summary at 14-18 enclosing validation, commit ending at 19, and post-commit equity work at 19-20. Publication through commit exclusive of summary/validation is 7 seconds; the sampler prints 6. Its existing arithmetic probes pass because they test the proxy's subtraction, not its endpoints.

   Replace the protocol's terminal-clock bullet with:

   > **Terminal build/write remains incomplete.** The current transfer clock starts at diagnostic-writer construction and ends at fold return. It omits `loop_layout()` and includes post-commit equity/state materialization. It is a proxy, not the complete publication clock of decision (9). Before entry measurements, mark publication before layout construction through transaction commit, subtract nested summary and validation once, and report post-commit materialization separately. Retain the inclusive intervals and probe these endpoints.

   Replace the readiness claim in the README timing section, LDG-3340 registration evidence and workstream `close_review` with: "Summary and decode exclusive clocks are implemented; the terminal publication clock remains incomplete as described in the protocol. LDG-3340 item 6 remains open for its corrected endpoints and entry measurements."

2. **Medium - a current-close signed-zero residual remains unwitnessed.** `dev/bench/v0_2_3_cut43_diagnostic_records/run.R:412-419` fixes the requested stale-mark family exactly. It does not witness the other physical route at `R/fold-loop.R:571-574`: a reconciliation stop retains the entire decision segment, including a current-close negative-zero target beside a positive-zero holding. Every negative-zero cell in the kept frozen files belongs to the new stale-mark family. This leaves the current-close stopped-prefix combination outside the frozen exactness oracle of decision (10).

   `ws71r2_zero_stopped_availability.R` reproduces this on both libraries, first read and after reopen. `ZERO` has target bits `8000000000000000` and before/after bits `0000000000000000`, with `current_close`; both full traces have digest `31925bb528162cb05efce56a0652600983e2ad7e4e8167ed41540dc8d6d2ff95`. The plain-bars version also confirms the row is physically stored. This is a missing witness, not a zero-handling defect.

   Append this family, freeze it from the pinned base without altering existing records, and compare its full/filtered explanations and reads on both builds and after reopen:

   ```r
   signed_zero_stopped = function() run(ledgr::ledgr_experiment(
     env$availability_snapshot(list(A = rep(1, 3), B = rep(1e16 - 2, 3), ZERO = rep(10, 3))),
     function(ctx, params) c(A = 0, B = 1, ZERO = -0),
     cost_model = zero,
     opening = ledgr::ledgr_opening(cash = 1e16, positions = c(A = 1), cost_basis = c(A = 1))),
     "signed-zero-stopped"),
   ```

   Append to README finding 5 pending extraction: "The stale-mark route is frozen. A reconciliation stop can also retain a current-close negative-zero target beside a positive-zero position; that route still lacks a frozen record." Record the additional late extraction and recompute totals when added.

3. **Low - README statements still describe the earlier population/state.** `dev/bench/v0_2_3_cut43_diagnostic_records/README.md:65-67` contradicts its late-extraction disclosure; lines 115-116 say the private family is open despite the results below. Lines 215-220 describe the original field-map counts as all families, and line 276 still says 46 traced families. The added family's `--base-form` result is 3 blocks, 6 cells, 5 holds and 2 all-hold blocks, with zero violations; the existing totals therefore cannot describe all 48.

   Exact replacements:

   - Lines 65-67: "The original 47 families were extracted through the pinned base build's readers before product edits. `signed_zero_residual` was extracted later from the retained base library, as recorded below. The comparison reads these files; no build reads the other stored form."
   - "(7), the two private runs, is open." -> "(7), the two private runs, is recorded outside the repository; counts and reported comparisons follow below."
   - "Counted on the base stores of all families" -> "Counted on the base stores of the original 47 families"; qualify LDG-3340's corresponding field-map counts the same way, and finding 5's 51,100 holds as that original population.
   - "Witness over the 46 families with a trace" -> "Witness over the 47 families with a public trace". The added family has no boundary, so 3,007 remains correct.

Checked clean:

- `check.R --families=signed_zero_residual`, on base and candidate, each first read and `--reopen`: all four runs pass, 20 tables each. The frozen diagnostics and three explanation tables retain the negative-zero target beside positive-zero positions: four record lines, as finding 5 states. Its late extraction is explicitly disclosed. `add_family.R` copies only new family files and appends the manifest. `ws71r2_audit.R` confirms the original 47 files are byte-identical to retained round-1 candidate records and all 927 original manifest rows are identical; git chronology remains unverified.
- Frozen totals recompute to 48 families, 947 tables and 58,247 trace rows. The retained made-up stored comparisons (`stored-base-1`/`stored-cand-1`, plus `stored-zero-base`/`stored-zero-cand`) compare equal: 1,229 tables, including 282 stored tables. These stated totals in README/ticket evidence are correct.
- `timing/gates.R --probe`: `CUT43_PROBES_PASS`. Ingestion initializes absent sidecar measures to NA, then checks every durable slot before either A/A or gate success can be emitted. Invalid calls and negative/zero/missing validation/read measures refuse; sweeps are exempt appropriately. Byte-to-MiB conversion by positive `2^20` loses no relevant validity check. Removing only the gate-statistic positivity guard, or bypassing ingestion validation, makes the probe suite exit 1 with WRONG results (`ws71r2_gates_gut_*.R/.txt`).
- `timing/marks.R --probe`: `MARKS_PROBES_PASS`. Both run and read modes execute on both libraries using only the supplied small made-up store. Each cold read returns 12,999 rows; decode exclusive of validation is reported. Nested validation is subtracted once. The candidate summary's lazy row argument is reduced inside the traced write call. These are sampler smoke runs, not gate measurements.

Limits: git refused ownership; no configuration change or commit-range diff was made. File/line comparison against round 1 and retained made-up records was used instead. No E: store/private record was opened, and private equality claims remain limited to README counts. No timing window, package check, suite, full-history run or network access occurred. Writes are confined to this report and `reviews/ws71r2_*` scratch paths; the worktree was not changed.

The findings do not depend on LDG-3340's outstanding base A/A or registered-input entry measurements. Those measurements, including sampler and scale shapes, remain for the maintainer's release of the host. This report passes no performance gate and does not close either that item or the late-extraction/sequencing dispositions. Review corrected endpoints and the resulting entry records before WS72 starts.

---

**Installation note (Claude, 2026-12-14).** The report above is Codex's text,
unchanged. The brief was drafted by Claude under the maintainer's
instruction to iterate the review. The scratch scripts it names
(`ws71r2_*`) are on the maintainer's machine and not in the repository.
What was done with the findings:

1. Fixed instead of recorded as a limit, as in round 1. The sampler's
   terminal clock now runs from the entry of the row layout
   (`ledgr_marks_part_counts()`, called once, by `loop_layout()`) to the
   return of the fold's commit (`DBI::dbCommit`), less the summary and the
   validation inside it, each once; the work after the commit is reported
   apart. A fold without a layout mark or without a commit has no
   publication clock and none is estimated. `marks.R --probe` holds the
   report's failing case (7 seconds). What is still outside the clock is
   stated in the protocol: the statements of the publication before the
   layout's first function call.
2. Applied. The family `signed_zero_stopped` is added as the report writes
   it and frozen from the pinned base build; the 48 earlier records are
   untouched. It is the second late extraction.
3. Applied, with one difference: the field map's counts were taken again on
   all 49 families (`run.R --base-form`) and the README now states those
   totals, in place of qualifying the earlier ones as the original 47.
