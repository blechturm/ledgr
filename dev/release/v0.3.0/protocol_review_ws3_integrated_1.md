# Independent review: the version-comparison protocol `ws3-integrated-1` (2026-12-29)

Role: record. Commissioned by the release lead from an independent Codex
session, on `dev/audit/ws3_ws9/protocol_draft/` at `d6fae5c7` on
`audit/ws3-ws9-v0.3.0`. This is the review the maintainer made a condition
of accepting the eight-cell comparison and its three-cell calibration
subset (`maintainer_decisions_campaign_revision4.md`). Nothing was timed.
The session's answer follows verbatim.

**Release lead's reading.** Sound after corrections. The design is right:
same synthetic experiment on both arms, fresh process per slot, alternating
arms, no retry. Four groups of corrections are required before
registration:
1. **Work checks.** Pin the simulator's random-number kind and compare a
   digest of the generated bars; require the complete equity axis; hash
   fill values without lossy formatting; in the sweep cells reject missing
   statuses, require one row per call and the exact submitted rows, and
   compare trade counts with the reference book.
2. **Environment.** Freeze and record the effective DuckDB and TTR
   versions, thread settings and debug off per slot; state the manual idle
   check.
3. **Clock descriptions.** Say what each clock contains (the API adapters,
   the backtest close, a possible lazy dependency load, where "cold"
   begins).
4. **Calibration.** Make the three-cell command executable, and predeclare
   a meaningful noise margin. All eight thresholds are the validity
   sentinel 1000, so a pass shows a valid record and judges no ratio, and
   "within margin" in the calibration means nothing until a margin is
   named. Naming that margin sets a rule a result is judged by, so it is
   the maintainer's decision.
The registration waits for these corrections and a qualification of the
corrected procedure on the retained build.

---

SOUND AFTER CORRECTIONS — strengthen the work checks, pin and verify the execution environment, reconcile the clocks with their descriptions, and make the approved A/A procedure executable.

Draft references are under `dev/audit/ws3_ws9/protocol_draft/`. Harness references are under `dev/bench/timing/`. Both the checkout and the audit ref have `runner.R` and lack the named `run.R` and harness `README.md`. The harness rules are in `benchmark_methodology.qmd:250–389`.

**1. Same work**

- All eight cells request the same synthetic full universe, split-adjusted bars, deterministic TTR SMA 5/10 crossing rule, one-share target, 1e7 cash, zero costs and no risk step. The two strategy bodies adapt the state and feature APIs. Eight-decimal inputs and a strategy that ignores RNG and run IDs make exact projected parity a sound target. The fixture still calls each arm’s own simulator. v0.2.2 uses the session RNG kind, while v0.3.0 pins it. The draft checks outcomes but never fingerprints the generated inputs. `workloads.R:59–116,157–160`; `7539be45:R/sim-bars.R:33–45`; `R/rng.R:145–153`.
- `run_10x7200`, `run_1166x252`, `run_500x1260`, `run_20x23400` and `book_12x90_cold` check both durable books per slot. `books_12x90_n100` checks all 100. The checks cover fill count, final equity and six fill columns. They could accept a shortened equity history with the same final value. The fill hash also formats numeric fields with `as.character()`, which can hide small differences. `matrix.csv:2–7`; `workloads.R:119–135,165–186`.
- `sweeps_12x90_n100` checks 100 rows in aggregate across 100 calls. `grid_12x90_n100` checks 100 rows from one call. Both require matching final equity against an untimed book and a consistent positive trade count, but never compare that count with the book’s. `which()` silently drops a missing status when the other checks pass. Separate calls could return zero and two rows and still total 100. The grid could return repeated copies of one result because the strategy ignores `candidate`. `workloads.R:50–51,71–96,192–221`.
- Each process checks work **after** reading its clocks and before reporting success. The checker then requires the same work string across both arms and all slots in a cell. An untimed qualification on the actual two builds should establish parity before the window. Keep per-slot checks after the clocks to preserve first-use measurements. `protocol.md:82–102`; `measure.R:60–75`; `check.R:273–287`.

**2. Clocks**

- The four `run_*` rows time the second complete durable book. `books_12x90_n100` times books 2–100, so divide by 99. Each includes rebuilding the experiment and indicators, product preparation and store access, execution and publication, fills and equity reads, and backtest close, including any checkpoint. Explicit snapshot creation and verified opening precede these clocks. `workloads.R:101–125,157–186`.
- `book_12x90_cold` starts after bar generation and includes snapshot creation, sealing, closing the creation handle, verified reopening and the first complete book. Book 2 is outside that clock. `sweeps_12x90_n100` times calls 2–100 after the first call. `grid_12x90_n100` times the first batch immediately after verified opening. Both sweep clocks include experiment and grid construction, sweep execution and result-frame conversion. `workloads.R:157–221`.
- Process startup, initial ledgr load, final snapshot close, sidecar collection and economic checks are outside the reported clocks. First-use clocks can include lazy TTR loading. The timed strategy adapters differ in state access, coercion and return construction, so the ratio includes those caller costs. The other wrapper work is shared. `measure.R:30–60`; `workloads.R:71–125,170–185,197–220`; `R/indicator-ttr.R:170–175`.

**3. Process discipline**

- The matrix meets the layout and eight-pair rules. The runner installs separate libraries, launches a fresh process in an empty directory per slot and alternates adjacent arms by pair. The checker requires frozen inputs, complete planned slots, positive times, correct arm libraries and commits, process identity and creation order, host coverage and invariant work. Failure stops the attempt without retry. `protocol.R:48–120,139–147`; `runner.R:118–142,223–295`; `check.R:77–287`.
- High performance and `0xFFFF` are enforced. CPU activity and foreign R are annotations, so the no-other-R check is operational. `R_LIBS` is set in the sheet, but effective DuckDB and TTR, threads, startup settings and release debug are not verified per slot. The session dependency list comes from base Imports and omits TTR. `aa_run_sheet.md:13–32`; `host.R:73–98,115–123`; `runner.R:164–183,223–234`; `R/ledgr-package.R:71–75`.

**4. Thresholds**

- All eight rows use the same draft-registered sentinel, 1000, inherited from the Cut 57 validity convention. There is no evidence of fitting to exercise results. Exactly 1000 passes. Every real slowdown up to that ratio can pass, and ordinary noise is unlikely to fail it. A pass establishes record validity within the sentinel. Rule 16 still requires correction or explicit disposition of material misses. `thresholds.csv:2–9`; `protocol.md:9–11`; `check.R:273–297`; `macro_plan.md:391–401`.

**5. Three-cell A/A**

- The approved subset spans a warm shape, a short cold book and repeated sweeps. The shape exercise ratios of roughly 0.14–0.27 support the allocation for screening. They do not establish transferable noise limits. `check.R --aa` is validity-only, and with bound 1000 its “within margin” means a deviation of up to 999. `maintainer_decisions_campaign_revision4.md:47–53`; draft `README.md:59–68`; `check.R:287–319`.
- Three cells are enough for an initial screen once the acceptance margin is stated and reinstatement is applied. For each omitted cell, calibrate if the ratio is in [0.90, 1.10] or either arm’s `(max − min)/median` exceeds 5%. Low spread cannot detect a stable arm bias. The weakest omitted cell is `grid_12x90_n100`, the only first-use batched sweep, with identical candidate economics. `books_12x90_n100` is the priority regression to explain given the exercise’s roughly 1.49 ratio. Keep all other triggers, including the larger matched grid if either sweep ratio exceeds 1.0. `campaign_minimum.md:162–177`; draft `README.md:61–73`.

**6. Exercise records**

- The unpinned CSVs show four successes per build. The first pinned CSVs show seven per build with matching work strings and the earlier overlay setup. Pinned r2 shows eight matches, sidecars agree with the reported clocks, and both fault records reject the row-50 perturbation for all three tested cells. These are workload rehearsals. They provide no shared-runner, checker, or A/A record. CSV data rows start at line 2. Draft `README.md:11–52,79–96`; `run_workloads.R:39–48,63–82`.
- “Untimed” describes the evidence status. The driver records whole-workload seconds alongside the internal clocks. “Unpinned” in the sizing section should specify CPU affinity, since DuckDB was pinned. Grid `warm_units` is zero and its warm clock is missing. Draft `README.md:49–57`; r2 sidecars, line 9.

**7–8. Required before registration**

- `workloads.R:59–68,119–135` — Pin the simulator RNG kind and compare a common digest of canonical bars and universe outside the clocks. Require the complete expected equity axis and finite final equity. Hash the projected fill values without lossy numeric formatting.
- `workloads.R:197–221` — Reject missing statuses, require one row per separate call and the exact submitted parameter rows in the batch, and compare trade counts with the reference book. Qualify actual candidate execution counts untimed if claiming 100 evaluations. Otherwise label the result as one batch of 100 economically identical submissions.
- `protocol.md:15–28,46–74` and `aa_run_sheet.md:13–46` — Document the timed API adapters, backtest close, possible lazy dependency load and cold boundary. Correct “holdings” to aggregate position value. Freeze and record effective dependencies, thread settings and debug off, and specify the manual idle check. `R/backtest-results.R:1–9`; `R/ledgr-package.R:71–75`.
- `aa_run_sheet.md:28–36,55–88` — Add `--cells=run_10x7200,book_12x90_cold,sweeps_12x90_n100` to A/A only. State 48 A/A and 128 comparison slots. Predeclare a meaningful A/A noise margin, record both arm spreads, and specify what blocks reliance or reinstates calibration. Qualify the corrected procedure on the retained build before relying on a formal record.

**Advisories.** Show both medians and spreads beside each ratio. The `run_1166x252` candidate exercise was about 2.48 seconds, below the manual’s roughly three-second target, so examine its spread closely. Fix the DuckDB procedure link when moving `protocol.md:21–22` into the registration folder. `benchmark_methodology.qmd:315–320`.

**For the maintainer.** A valid post-correction record can support “On the registered Windows host with DuckDB 2.0.0, the retained v0.3.0 build’s median elapsed time was X times v0.2.2’s for [named synthetic workload and clock].” Specify the warm-up, 99 timed repetitions where applicable, and identical trading logic in the grid. “Cold” begins with snapshot creation in an already running R process. Limit the claim to the measured shapes, APIs and environment. Other machines, memory, peers and general parameter-search performance require their own evidence.
