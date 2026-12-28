# C3 · Historical evidence on R versus DuckDB placement

Role: record, read-only reconciliation of earlier experiments. Input to the C3 RFC.
Status: working. No policy is proposed here. Nothing was executed.
Scope: [C3 pipeline entry](../../../inst/design/rfc/README.md#persisted-data-execution-placement) (README line 207).
Tree read: `release/v0.3.0` at `4bbd890d`. "Today" means native typed storage (Cuts 54-57), schema 136, snapshot hash rule 6, `duckdb (>= 2.0.0)` in `DESCRIPTION` line 26.

## How to read this file

- Numbers are quoted with file and line. "L" means line in the linked file.
- "Derived" marks arithmetic done here. It is not in the record.
- "Code reading" marks a statement taken from `R/` and not executed.
- Where two records disagree, both are shown.

**What was read in full.** Closeout, charter, inventory and probe findings of the three
`inst/design/spikes` records. `spike_runner.R`, `spike_checker.R` and `probe.R` (L90-213) of the
membership spike. `run_performance.R`, both `summary.md` files and the README of the rule-3 bench.
The Cut 57 README and manifest. Both WS113 documents. The READMEs and probe findings of
`verification_setup`, `verification_batches`, `verification_order`, `tiny_open`, `write_mode`,
`append_validator`, `inspection_cost` (with `observations/notes.md`) and `sweep_cost`. The Cut 33,
Cut 34 and Cut 42 evidence READMEs. `R/snapshots-hash.R`, `R/snapshot-hash-sql.R`,
`R/snapshot-native.R` and `R/availability-provider.R` L1-300.

**What was only skimmed or searched.** `contracts.md` (search plus the ranges cited in section 5).
The rule-5 amendment (L1-300 of 429). The Cut 43 README (L1-12, L528-580, L790-800, L866-878).
The rule-3 spike runner (L528-561, L585-655, L985-1061). `tickets.yml` (matched lines only).
Cut 57 `costs.R` (L40-102). Not opened: the fact-integrity runner and checker, `run_conformance.R`,
the scripts of the `verification_*`, `inspection_cost` and `sweep_cost` spikes, and the large
Cut 57 CSVs (`installed-observations.csv`, both calibration files, `focus-*.csv`).
For Cut 33, Cut 34, Cut 42 and the Cut 57 installed table the README figures were not
recomputed from raw rows.

**The first thing to know.** The C3 entry says the RFC is due "before any broad migration of
hashing, fact resolution, validation, data preparation or result projection into DuckDB".
Since that text was written, three of those moved by focused decisions:

- Bar and fact hashing runs inside DuckDB since rule 5 (Cut 33, 2026-12-08) and rule 6 (Cut 57).
  See [rule-5 amendment](../../../inst/design/rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md) L27-32
  and [R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L289-296, L418-456.
- Fact-family and bundle hashes of in-memory R objects run through a private DuckDB connection.
  See [R/snapshot-native.R](../../../R/snapshot-native.R) L5-19, L137-154.
- Diagnostic trace validation runs as SQL before commit (Cut 43).
  See [Cut 43 record](../../bench/v0_2_3_cut43_diagnostic_records/README.md) L557-558, L870-875.

So two of the three inputs named in the C3 entry describe code that no longer exists.

## 1. Experiments

| Experiment | Operation and placement tested | Build and DuckDB | Workload | Result (exact numbers) | What it established | What it did NOT establish | Still applicable today? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **E1** [Exact fact-integrity spike](../../../inst/design/spikes/fact_integrity_verification_spike/closeout.md), 2026-10-04 | R only. Both arms build the canonical JSON fact payload in R and hash in R. The candidate formats each distinct timestamp once. No DuckDB arm: "No cache, schema column, registry, alternate serializer or DuckDB hash path was added" ([inventory](../../spikes/fact_integrity_verification/spike_inventory.md) L12-13). | `a3f54cc`, R 4.6.1, duckdb 1.5.6.9000, yyjsonr 0.1.22 (closeout L6) | Membership bundles of 6,000, 30,000 and 300,000 rows. One sealed rule-2 snapshot with 300,000 fact rows and 500 bars. Three alternating pairs. | 0.06 -> 0.02 s, 0.30 -> 0.04 s, 3.06 -> 0.58 s (5.28x), sealed 3.25 -> 0.73 s (4.45x) (closeout L16-21). Matches the medians of [timings.csv](../../spikes/fact_integrity_verification/evidence/timings.csv). Low-repetition bundle 0.34 vs 0.38 s, no gain (closeout L40-43). Hashes identical ([cases.csv](../../spikes/fact_integrity_verification/evidence/cases.csv)). | The cost was repeated POSIXct formatting in R, "not SHA-256" (closeout L30-31). Removing repeated R work kept every byte. | Nothing about DuckDB placement. No gain on low-repetition shapes. No result for other fact families (closeout L57-59). | **No, as measured.** The JSON payload and R hash are gone ([contracts.md](../../../inst/design/contracts.md) L2530-2533; family hash now in [R/snapshot-native.R](../../../R/snapshot-native.R) L137-145). The distinct-value helper survives only for bar timestamps at ingest ([R/availability-facts.R](../../../R/availability-facts.R) L1459-1465, [R/availability-ingest.R](../../../R/availability-ingest.R) L125). History only. |
| **E2** [DuckDB membership-resolution spike](../../../inst/design/spikes/duckdb_membership_resolution_spike/closeout.md), 2026-10-04 | DuckDB selects which membership rows cross into R (last complete set and later, plus set-less rows). The retained R resolver then runs unchanged. Full snapshot-hash verification in both arms. | `a3f54cc`, R 4.6.1, duckdb 1.5.6.9000 (closeout L8) | 6,000, 30,000 and 300,000 set rows, 500 rows per set, complete set every 100th. Explicit instruments and full universe. Plus a two-row tied case. | Closeout table (L19-23): 300,000 rows 6.36 -> 3.84 s explicit, 6.33 -> 3.89 s full, "1.66x and 1.63x" (L25). Committed CSV after correction: medians 6.33 -> 3.86 s and 6.27 -> 3.89 s, speedups 1.640 and 1.612 ([summary.csv](../../spikes/duckdb_membership_resolution/evidence/summary.csv) L2; closeout L54-56 says "1.64x explicit and 1.61x"). Transfer 50,000 of 300,000 rows (0.1667). At 30,000 rows 0.67 vs 0.64 and 0.65 vs 0.65 s (L22). | Pruning helps only when a late complete set makes history irrelevant. Timing gate passed. Exactness failed on one input (section 3, H1). Status RED (closeout L3-6). | Not a general SQL speedup. Not exact under ties. The corrected harness was never rerun after the verification work: closeout L47-52 requires it, and no rerun is recorded (searched "pushdown" in both macro plans, roadmap, horizon, decisions and the v0.2.2 tickets). | **Only after two checks.** (a) Tie ordering: today's resolver still uses default `order()` on `set_id` ([R/availability-provider.R](../../../R/availability-provider.R) L79-83) while the SQL read orders bytewise (L21-29). (b) Remeasure: membership rows grew from 10 to 25 typed fields ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L30-37), DuckDB moved from 1.5.6 to 2.0.x, and the verification clock inside both arms changed. Current path still reads whole tables ([R/availability-provider.R](../../../R/availability-provider.R) L34-58). |
| **E3** [Rule-3 conformance spike](../../../inst/design/spikes/snapshot_hash_rule_3_conformance_spike/closeout.md), 2026-10-12 | R owns every identity byte. DuckDB is used only as an ordered row source in the ten cases. The cost and memory arms use no DuckDB at all: blocks are generated in R ([spike_runner.R](../../spikes/snapshot_hash_rule_3_conformance/spike_runner.R) L528-561, L1042-1047). | Standalone harness, Windows and Ubuntu. DuckDB version not stated. `DESCRIPTION` floor then `>= 1.5.6` (commit `bb337793`). | Encoder ladder 0.5, 1, 2, 5 M rows. 5 M-bar stream. 300,000-row fact projection. | 5 M encoder median 0.676 us/bar Windows, 0.999 Ubuntu (closeout L33-36). Peak 149 MB and 130 MB for 5 M bars (L38-39; [memory.csv](../../spikes/snapshot_hash_rule_3_conformance/evidence/windows/memory.csv) 148,746,240 bytes). Fact projection 65.7 MB JSON, peak 418/474 MB (L40-41). Ten case roots identical on both systems. | An R encoder with fixed 10,000-row blocks is block-bounded and near-linear. Insertion order, fetch size (10000/1, 4096/7777) and threads (1/2) do not move the root ([cases.csv](../../spikes/snapshot_hash_rule_3_conformance/evidence/windows/cases.csv) L3-4). A hostile order is refused by an R-side assertion (L11). | Nothing about DuckDB retrieval memory or time. The 149 MB figure contains no database work. | **No.** Rule 3 is not executable. Rule 6 is the only rule ([contracts.md](../../../inst/design/contracts.md) L1246-1260). The invariance cases were re-established for rule 5/6 separately (E6, E10). |
| **E4** [Rule-3 production record LDG-3019](../../bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3019/summary.md), 2026-10-12, with the "125 MB per million bars" finding | DuckDB orders and streams bars. R encodes and hashes fixed blocks. | Registered Windows host. `SET threads = 1` for the timing arm ([run_performance.R](../../bench/v0_2_2_snapshot_hash_rule3/run_performance.R) L20). DuckDB version not stated. Commit `d4d3c06b` per the [LDG-3020 summary](../../bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3020/summary.md) L32-33. | One instrument, one-second bars, inserted in key order (L30-40). 0.5, 1, 2, 5 M bars, three replicates. One fresh child at 5 M for peak RSS. | Complete verification 0.940, 0.940, 1.000, 0.972 us/bar, exponent 1.014 (summary L4-6; agrees with [cost.csv](../../bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3019/cost.csv)). Encoder only 0.820, 0.780, 0.775, 0.778 (L9-10). Peak 1,072,869,376 bytes at 5 M (L14-15; [memory.csv](../../bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3019/memory.csv)). "about 125 MB of additional whole-process peak per million bars ... attributed that growth to DuckDB retrieval, not to the fixed 10,000-row R encoder" (L17-19). | One committed RSS point shows that a 5 M-bar verification through DuckDB peaks near 1.07 GB while the same encoder without DuckDB peaks near 149 MB (E3). Derived difference: 924 MB. | The slope is not reproducible from the repository. Only the 5 M point is committed. The "size walk" is cited from the close review (v0.2.2 `tickets.yml` L204, finding F6) and its rows are not in the tree. The attribution to "retrieval" is by exclusion. It does not separate the sort for `ORDER BY`, the result held by the driver, and loaded packages. The memory child opens with `ledgr_db_init()` and sets no thread count (script L134-158), so the thread setting of the RSS point is not shown. The fixture is one presorted instrument. The "encoder only" clock re-encodes one identical block (L64-96). Derived: 125 MB x 5 M leaves about 448 MB unexplained intercept. | **No, as measured.** No bar row crosses into R for hashing today ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L434-455). Readers that still fetch bars into R exist (for example [R/precompute-features.R](../../../R/precompute-features.R) L498, [R/backtest-runner.R](../../../R/backtest-runner.R) L323 and L774; search only, not read). The finding applies to them **only after** a fresh slope measurement on 2.0.x. |
| **E5** [LDG-3020 process-local reuse](../../bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3020/summary.md) | Neither side changes. A completed proof is reused within the process. | `d4d3c06b` vs `40df12d0` | 50 instruments, 1,260 sessions, 30 candidates | Median candidate/baseline ratios 0.901 to 1.009 cold, 0.910 to 0.961 warm (L32-36). | Removing repeated verification beat tuning it. | Nothing about placement. | **Yes, as design history.** The verified entry is contract ([contracts.md](../../../inst/design/contracts.md) L1268-1275). |
| **E6** [Rule-5 amendment prototypes](../../../inst/design/rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md), 2026-12-06 | Arm A: R hybrid with a native packer and `digest`. Arm B: DuckDB encodes (`create_sort_key`) and hashes (`sha256`) bounded blocks. R assembles the manifest. | Installed `71d2684c`, Windows R 4.6.1, DuckDB 2.0.1 (L48-49) | Sharadar store, 5,481,906 bars. Three paired fresh processes per thread setting. | Threads 1: 7.41 s / 1,321 MiB (R) vs 12.24 s / 1,056 MiB (DuckDB). Threads 4: 6.91 / 1,331 vs 5.78 / 1,077. Unset (16): 6.85 / 1,359 vs 3.70 / 1,137 (L54-58). "46% less time and 222 MiB less RSS at default threads, and 65% longer at one thread" (L60-61). 590 block digests agree on Windows and Ubuntu (L68-70). | The winner depends on thread count. In-engine hashing used less memory in every thread setting. Bytes match an independent R encoder on the tested DuckDB 2.0.0 and 2.0.1. | "not a DuckDB promise about the bytes of its sort keys on future versions" (L78-79). Neither arm is a shipped verifier (L61-62). No macOS or arm64 (L74-75). A "fast single-query prototype peaked at 7,462 MiB" ([WS113 review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_native_optimization_review.md) L46), so in-engine does not imply low memory. | **Yes.** This is the design now running. The maintainer decision to "Reassess the dependency on DuckDB's encoder before the first CRAN release" (L41-42) is still open. |
| **E7** [Cut 33 installed rule 5 vs rule 4](../../bench/v0_2_3_cut33_snapshot/evidence/README.md), 2026-12-07/08 | Rule 4: R encodes fetched rows. Rule 5: DuckDB encodes and hashes. Installed, paired, fresh processes. | `71d2684c` vs `41e0dccf`, Windows R 4.6.1, DuckDB 2.0.1 (L5-7, L114-115). Pins also on 2.0.0 (L55-56). | Sharadar at default (16) and one thread. Tiny bars, tiny facts. Synthetic growth 0.5-5 M. | Default: 6.200 s saving, noise 39.859 ms, peak 1393.68 -> 1301.46 MiB (L123-124). One thread: 4.254 s saving, peak 1379.92 -> 1119.23 MiB (L125-126). Tiny bars: 14.534 ms slower, noise 2.663 ms (L128-131). 5 M date-major one thread: 5.1988 s / 841.5 MiB -> 4.1400 s / 387.9 MiB (L108-109). First attempt: default peak rose 76.896 MiB (L27-28) "during the key-only window sort of the full bar axis" (L78-79). | Moving hashing into DuckDB saved seconds and memory at scale against shipped rule 4, at both thread settings. It cost a fixed amount on tiny stores. Memory depended on the query shape, not only on placement. | No result on the Cut 57 typed layout. The tiny exception is "specific to `41e0dccf`" ([Cut 57 README](../../bench/cut57/README.md) L500-501). | **Yes for direction, no for magnitudes.** Rule 6 widened fact rows (E10). |
| **E8** [Cut 34 one append per batch](../../bench/v0_2_3_cut34_publication/evidence/README.md), 2026-12-08 | Both arms write through `DBI::dbAppendTable()`. The candidate stages rows in R and appends once per 65,536-row batch. | `5f90ad6a` vs `46cd0745`, Windows R 4.6.1, DuckDB 2.0.1 (L3-4) | Five protocol workloads, twelve pairs each | Appends 11 -> 1 for 12 rows (L24-28). `run_sharadar_long` 25.61 s, change -6,035.6 ms, 23.57% (L54). Publication bucket 7.26 s (467 samples) -> 0.51 s (33 samples) (L90). Short-window peak 1,542 -> 1,700 MiB, "outside the R heap; its cause was not established" (L68-79). | The cost was the number of append calls, not the rows. | The cause of the peak rise. A per-call cost under a controlled ladder. | **Yes.** Every append still goes through one helper around `dbAppendTable()` ([R/rng.R](../../../R/rng.R) L225-242). |
| **E9** [Cut 42 Roaring stopgap](../../bench/v0_2_3_cut42_roaring_stopgap/README.md), 2026-12-12 | DuckDB storage setting. No R logic. | Windows R 4.6.1, duckdb R package 2.0.1, DBI 1.3.0 (L3) | Unscheduled full-history run, 200 fresh processes per arm | Base 5 of 200 runs failed with the Roaring error, candidate 0 of 200 (L123-125, L171-176). File +2.5 MiB, 0.3% (L89-90). "If the setting did nothing ... 200 clean runs would occur about 0.6% of the time" (L184-187). | DuckDB 2.0.1 can write a validity segment it later rejects. ledgr's read-back before commit caught the observed cases. | "Not proof that the DuckDB fault is gone" (L112). Existing segments are not rewritten. A connection the caller opened without ledgr is not covered (L256-261). No upstream report filed. | **Yes.** The setting is applied at every store open ([R/store-gate.R](../../../R/store-gate.R) L254-255; [contracts.md](../../../inst/design/contracts.md) L1963-1967). |
| **E10** [Cut 43 diagnostic validation](../../bench/v0_2_3_cut43_diagnostic_records/README.md) and its [seed-v2 probe](../../spikes/diagnostic_records/seed_v2_probe/check_results.txt), 2026-12-13/17 | Validation of the stored trace runs entirely as DuckDB SQL. "The validation builds nothing in R" (README L874). | Probe: `131f0c71`, R 4.6.1, DuckDB 2.0.1, 24 logical processors (probe L1-3). | Full-history Sharadar, scheduled and unscheduled | Base: validation before commit "2.77 s and lifts the process by 3,986 MiB; it sets that run's peak" (README L557-558). Probe: run peak 5777 MiB, R heap max 1123 MiB, one query +3068 MiB in 2.32 s. Memory limit 953.6 MiB -> working set 1939 MiB, passes. 488.2 MiB refuses. Threads 24 / 4 / 1: 3.02 s / 5297 MiB, 4.16 s / 3546 MiB, 12.96 s / 3408 MiB. Eight pulse ranges: 8.05 s, 1612 MiB. After redesign: 2.69 -> 0.32 s, 4,536 -> 1,227 MiB (README L796-798); run 31.27 -> 23.33 s, 5,532 -> 1,405 MiB (L832). | A single SQL statement set the peak of a whole run, outside the R heap. DuckDB's memory limit did not bound the process. Thread count traded time for peak. The fix was storing less and a different query, not a move back to R. | "DuckDB's own memory was not read apart from the process working set" (README L875). No R-side validator was built at equal semantics for comparison. | **Yes.** Current validator is SQL ([R/diagnostic-decoder.R](../../../R/diagnostic-decoder.R) L43-69, L157-164). |
| **E11** [Cut 57 installed qualification](../../bench/cut57/README.md), 2026-12-22 onward | Rule 5 (JSON text columns hashed as text) vs rule 6 (typed columns), both hashed in DuckDB. | Base `be7c1d87`, candidate `e9b46a70`, later setup fix `5359b7d3`. Windows x64, i9-12900K, R 4.6.1, DuckDB 2.0.1 (L10-13). Pins on 2.0.0 and Ubuntu (L323-327). | Eleven cells, twelve pairs. W1 = Sharadar, 5,481,906 bars. Growth 0.5-5 M bars and 100-800 k facts at one thread. | Tiny bars +45.1 ms (noise 24.3), tiny facts +64.5 (11.3), W1 default +54.0 (15.6), W1 one thread +56.8, 800 k lifetime +508.2 ms with peak 378 -> 570 MiB (L505-517). Growth exponents 0.896, 0.846, 0.758, "All eleven candidate medians were slower, including the 800k fact case by 759 ms" (L440-442). Construction plus create 31.67 -> 13.53 s and 42.93 -> 13.94 s (L470-471; equals `construct + create` in [costs.csv](../../bench/cut57/evidence/costs.csv)). H1 peak ratios 0.900 to 1.028 (L403-409). | Typed columns removed R-side construction cost. They widened the rows DuckDB must order and encode: one 400 k batch .327 -> .670 s for 9 vs 24 fields, while seven shared fields cost .263 / .258 s (L532-537). Much of the tiny loss "looks fixed" (L545-546). | The corrected build has "**no full installed comparison**" ([ws113_optimization.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md) L166). The fixture biases against the new layout (README L537-539). Calibration noise stayed unexplained. | **Yes, with the stated limits.** This is the retained build. WS3 and WS9a own the realistic comparison ([macro plan](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md) L1003-1014). |
| **E12** Cut 57 [second calibration](../../bench/cut57/README.md#second-calibration) | Same build on both arms. | `be7c1d87` twice | 264 slots, 42 min 8 s | Tiny bars 13.217 ms (10/12 pairs above 5 ms), tiny facts 26.845 ms (9/12). MISS (L690-696). Earlier: Cut 33 2.66 and 2.32 ms, Cut 57 first window 24.34 and 11.35 ms ([verification_setup](../../spikes/verification_setup/README.md) L19-25). | The host could not resolve a 5 ms difference on a 110 ms operation in two of three windows. | The cause. Order, preceding workload and machine state are confounded (verification_setup L27-36). | **Yes.** It bounds what any small-operation placement claim can show on this host. |
| **E13** Cut 57 [thread checks](../../bench/cut57/thread-check.R) | Does ledgr's SQL verification change the caller's DuckDB thread setting? | Installed candidate, DuckDB 2.0.1 and 2.0.0 | Caller sets `threads=2`, then seal, verified open, split proof | Caller and sibling stay at 2 at all five stages ([threads.csv](../../bench/cut57/evidence/threads.csv)). Workers: 24 DuckDB threads, OMP 1, BLAS 1, zero proofs ([workers-135.csv](../../bench/cut57/evidence/workers-135.csv)). | Verification leaves caller threads alone. Each worker process gets the DuckDB default (24 here). | Any timing or memory effect of several processes each using 24 threads. | **Yes.** Contract: "Verification never changes caller threads" ([contracts.md](../../../inst/design/contracts.md) L1252). The private admission connection is fixed at one thread ([R/snapshot-native.R](../../../R/snapshot-native.R) L8). |
| **E14** Cut 57 [mixed-store read and allocation](../../bench/cut57/mixed-cost.R) and [no-codec](../../bench/cut57/no-codec.R) | JSON payload decoded in R vs typed child rows read and validated through SQL. | Schema 134 vs 135, DuckDB 2.0.1 | 8,000 quarantine rows | 8,000 descriptions became 64,000 typed child rows ([storage CSVs](../../bench/cut57/evidence/mixed-candidate-storage.csv)). Four held calls: 44-72 ms metadata, 80-113 ms evidence ([read CSV](../../bench/cut57/evidence/mixed-candidate-read.csv)). File 10,498,048 -> 18,100,224 bytes (costs.csv). "the per-table block counts do not fully explain the 7.6 MB file growth" (README L556-558). Moved read .045 -> .204 s, narrow read 84 -> 32 ms (L476-478). No-codec: 46 tables, 737 columns, no yyjsonr (L289-290). | Typed storage needs no JSON codec. Reads that need the whole record got slower. Narrow reads on the mixed store got faster. | Where the extra file bytes go. "The optimization plan retains this unresolved cost" (L558-559). | **Yes.** Open under WS9a. |
| **E15** [verification_setup](../../spikes/verification_setup/README.md) | Fixed work per open. R grouping vs SQL for small lookups. Driver construction. | Base `be7c1d87` and `5359b7d3`, Windows R 4.6.1, DuckDB 2.0.1 (L45, L58) | Tiny fixtures, 12-24 fresh processes. 278-row catalogue. 50 k status IDs. | See section 4. Grouped lookup on captured columns 1.65 -> 0.86 ms (base R) / 0.83 ms (collapse); "With SQL, 7.96 -> 8.06 / 7.40 ms" (L80-82). Status conflicts on 50 k singleton IDs 13,140 -> 6.15 / 2.96 ms (L83-84). Direct driver 55.21 -> 41.35 ms but [refused a shared writable instance](../../spikes/verification_setup/evidence/driver_cases.csv) (L65-74). | For a 278-row lookup the round trip dominates and R wins. The 13 s status cost is an R algorithm (a full scan per ID), fixed in R. A cheaper driver changed a refusal. | "Do not sum nested clocks" (L63). No verified open was timed. | **Yes.** Driver work routed to WS9a ([macro plan](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md) L1015-1025). Status grouping not yet in product ([R/availability-facts.R](../../../R/availability-facts.R), cited at L2334-2372 by the WS113 review L134; not re-read). |
| **E16** [verification_batches](../../spikes/verification_batches/README.md) | Two SQL rearrangements inside DuckDB: fused numeric check, and key-only window then join. | `5359b7d3`, DuckDB 2.0.1 | W1 bars, 800 k lifetime | W1 default 4.248 -> 4.267 s; one thread 5.920 -> 5.898 s. Lifetime file default 1.259 -> 1.253 s, peak 592 -> 474 MiB (L20-23). The 400 k window shrank 127.5 -> 9.2 MiB but "The join restored the width" (L36-38). The gut "returned hashes for first-block infinity and last-block NaN where ledgr refused" (L50-52). | Query shape moves memory inside DuckDB. It did not move time. A fused check can silently drop a refusal. | No paired gate or noise estimate (L16). | **Yes** for the installed 400 k / 10 k structure ([R/snapshots-hash.R](../../../R/snapshots-hash.R) L2, L43-48; [R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L289-296). Both forks stay out. |
| **E17** [verification_order](../../spikes/verification_order/README.md) | Two other ordering strategies inside DuckDB. | `5359b7d3`, DuckDB 2.0.1, "Default used 24 threads" (L39) | W1 bars, 5,481,906 rows | Installed 4.110 / 5.388 s, peak 538 / 557 MiB. Order then slice 9.251 / 9.582 s, 1,943 / 1,909 MiB. Logical boundaries 4.711 / 5.733 s, 925 / 688 MiB (L34-36). | The installed ordering is the best of three. A plausible SQL rewrite doubled time and tripled peak. | "No extrapolation to other DuckDB builds or wider evidence" (L48-49). | **Yes.** |
| **E18** [tiny_open](../../spikes/tiny_open/README.md) | First and repeated verified opens of a 128-bar store. | `be7c1d87`, `e9b46a70`, `5359b7d3`, DuckDB 2.0.1 (L42-46) | 72 processes, 1,512 opens | First open 101.0 / 153.6 / 109.0 ms (bars), 105.0 / 159.6 / 116.1 ms (sessions). Repeated 66.1 / 94.6 / 80.7 and 73.7 / 102.9 / 85.5 ms (L23-26). Corrected minus baseline +12.6, +13.9, +15.3, +11.6 ms. | A verified open of 128 bars costs about 100 ms first and 66-85 ms repeated. Nearly all of it is fixed. The typed layout added 12-15 ms per forced open. | "This exercise cannot adjudicate a cold gate" (L11). No large store. | **Yes.** |
| **E19** [inspection_cost](../../spikes/inspection_cost/observations/notes.md) | Read projections: wide typed columns built in R, nested records in R, or a separate keyed table read through SQL. | `df69f65b` (Cut 54), R 4.6.1, DuckDB 2.0.1 (L3) | 200 x 1,000, 1,000 x 1,000, 1 x 10,000 runs. 1,000 candidates, two folds. | Retained R memory at 1,000 x 1,000: 164.38 MB today, 220.26 wide, 164.94 nested, 0.08 separate table (L124-128). Separate read 42 / 32 / 37 ms on repeat (L138). Full trace 1,001,168 rows: 1,022 / 835 ms (L88). Grid publication: bulk append 0.14 / 0.15 s plus checkpoint 0.03 / 0.02 s (L32-34). Store gate bindings query 2.2 ms current vs 3.8 ms typed temporary table (L111-113). | A keyed read of the needed rows avoided building a million-row R object. Checked readers cost far more than raw SQL: "The 6.5 ms metrics-only SQL query and raw cash query bypass checks. Neither is a safe reader benchmark" (L102-103). | "These clocks do not measure a final native implementation" (L141-142). No cache flush, no pairs (L5). | **Only after a recheck on installed surfaces.** The RFC pipeline says "Recheck the gallery and parity on the installed native surfaces" ([rfc/README.md](../../../inst/design/rfc/README.md) L221). Measurements routed to WS9. |
| **E20** [sweep_cost](../../spikes/sweep_cost/README.md) | R only: how 1,000 one-row results are bound. | B `df69f65b`, C `8a458b40`, R 4.6.1, DuckDB 2.0.1 (L15-16) | 1,000 candidates, five bars | Peak working set 239 -> 485 MB from B to C; with bulk bind 240 MB (L31-33). `rbind` of 1,000 rows with POSIXct columns +281 MB; bulk +0.42 MB ([bind.csv](../../spikes/sweep_cost/observations/bind.csv) L2-3). | A 250 MB peak that looked like a store regression was `rbind.data.frame` in R. "No store, identity, strategy or engine change is indicated" (L11). | Nothing about DuckDB. | **No.** Fixed in R: [R/sweep.R](../../../R/sweep.R) L2020-2030 uses `collapse::rowbind`. Kept as a warning against blaming the database first. |
| **E21** [write_mode](../../spikes/write_mode/README.md), 2026-11-06 | Buffer events in R and write at the end, vs one DuckDB insert per fill. | Pinned `d5b3a151`. DuckDB version not stated. | Momentum and fill-heavy (67,725 fills) | Fill-heavy 9.4 s vs 195.4 s. "`db_live` costs about 2.7 ms per fill" (L50). Saves "about 34 MB less R heap and 85 MB less working set" (L55). Stores identical ([parity.csv](../../spikes/write_mode/evidence/parity.csv)). | Per-row database writes are about 2.7 ms each and buy nothing a reader can see inside one transaction. | Failure paths, checkpoints, external readers (L62-64). | **No.** The mode is removed: "There is no execution mode, live per-fill insert or checkpoint flush" ([contracts.md](../../../inst/design/contracts.md) L627-628). The per-insert cost remains a valid fixed-cost datum. |
| **E22** [append_validator](../../spikes/append_validator/README.md) | R vs restructured R vs C++. No DuckDB. | `d5b3a151` | Fill blocks of 1-500 rows | 243 -> 63 us (R) -> 40 us (C++) at 54 rows (L51-57). | Structure, not language, was the cost. | Nothing about DuckDB placement. | **Not relevant to C3.** Listed because it was on the reading list. |
| **E23** [DuckDB equity round-trip](../../spikes/spike-duckdb-equity-roundtrip.md), 2026-05-31 | Doubles written by R, read back; `SUM() OVER` in DuckDB vs `cumsum()` in R. | R 4.5.2, duckdb version not stated (L3-4) | 100 doubles with edge cases | Round trip identical. `SUM() OVER` identical to `cumsum()` (L46-69). | DOUBLE survives the DBI round trip bit for bit. | It used 100 values in one in-memory table. That is too small to exercise parallel or reordered aggregation. The spike's sentence "aggregation order doesn't matter when summing the same elements" (L80-81) is not a general property of binary64 addition and is not shown by this test. | **Round trip: yes** (rule 5 relies on exact stored doubles, amendment L18-20). **Aggregation parity: not established** for 2.0.x, large inputs or more than one thread. |
| **E24** v0.2.2 [macro-plan profile note](../../../inst/design/ledgr_v0_2_2_spec_packet/macro_plan.md), 2026-10-21 | Where a changing-membership run spends time. | `e4d23bc5` | 36.3 of 56.6 s sampled | "substrate build including the DuckDB fetch 1.1 s" (L595-596). "DuckDB pushdown would address only the 1.1 s substrate fetch" (L603-604). | On that run the database read was about 3% of sampled time. | Anything about memory. The fold has since been replaced (Cut 28). | **Only after a new profile.** Proportions changed with the lean core. |

## 2. Contradictory implications

Each item gives the two readings, the competing explanations and one small probe.
All probes use made-up data, run in seconds and stay below 1 GB.

### C-1. "Memory grows at DuckDB retrieval" versus "more work in DuckDB lowered the peak"

- E4: peak grows about 125 MB per million bars with DuckDB feeding an R encoder, and the R encoder alone stays near 149 MB (E3).
- E6 and E7: moving the encoding into DuckDB lowered the peak (1,359 -> 1,137 MiB; 841.5 -> 387.9 MiB at 5 M one thread).
- E10 and the 7,462 MiB prototype: other in-engine statements produced multi-GiB peaks.

Competing explanations:

1. The growth in E4 was the ordered result held for transfer to R. It vanishes when no row crosses.
2. The growth was DuckDB's sort for `ORDER BY`. It is still paid in-engine but in bounded 400 k batches.
3. The E4 number mixes thread settings and one presorted instrument, so the slope is not a property of retrieval at all.

Probe P1. Build made-up bar stores of 1, 2 and 4 M rows with several instruments in shuffled order.
In a fresh process per cell record peak working set for: (a) `SELECT count(*)`; (b) ordered fetch in
10,000-row chunks, each chunk discarded; (c) the same fetch without `ORDER BY`; (d) an in-engine
ordered digest returning one row. Run each at one thread and at default. The slope of (b) minus (c)
prices the sort. The slope of (c) minus (a) prices transfer. (d) against (b) reproduces or refutes
explanation 1.

### C-2. Timing pass versus exactness fail

- E2 passed its only timing gate and all six recorded parity cases. A two-row input then failed.
- E16: a fused numeric check gave identical roots and blocks on valid data, yet its gut "returned hashes ... where ledgr refused".
- E15: a faster driver changed a refusal.

Competing explanations:

1. The failures are confined to ties and refusals, which ordinary fixtures do not contain.
2. SQL and R differ wherever text is compared, and ties are only where it shows first.

Probe P2. One tiny fixture: two complete membership sets with equal effective and knowledge times,
different `source`, set IDs `set_a` and `Set_B`. Build it through the public constructor. Under
`LC_COLLATE` C and one non-C locale, record which set wins in the inspection resolver, the prepared
provider, the history substrate and the SQL diagnostic validation. Four orderers, two locales, one table.
This also settles whether H1 below is reachable today.

### C-3. DuckDB loses at one thread, DuckDB wins at one thread

- E6: at one thread the DuckDB arm took 12.24 s against 7.41 s for the R hybrid.
- E7: at one thread installed rule 5 saved 4.254 s against installed rule 4.
- E13: every worker process gets 24 DuckDB threads by default.

Competing explanations:

1. The comparators differ. The R hybrid prototype was faster than shipped rule 4, so both statements hold.
2. DuckDB's advantage is parallelism. With several workers the cores are shared and the advantage shrinks toward the one-thread result.

Probe P3. One made-up 2 M-bar store. Time the installed section hash at 1, 2, 4 and default threads
in a fresh process each. Then run two such processes at once at default threads. If two concurrent
processes each take about the one-process time, explanation 2 is weak on this host. If they approach
the 4-thread or 2-thread time, worker budgets and placement are coupled.

### C-4. Large savings at scale, losses on small operations

- E7: 6.2 s saved on W1, 14.5 ms lost on a tiny store.
- E11 and E18: 12-65 ms lost per tiny open, mostly fixed.
- E15: for 278 rows R grouping took 0.86 ms and the SQL route 8.06 ms. Yet "Count first" saved 3.77 ms on tiny bars and lost 5.90 ms on W1.
- E19: a 6.5 ms raw query against 300-800 ms checked readers.

Competing explanations:

1. A fixed cost per statement (section 4: about 5-9 ms per DBI round trip) times the number of statements.
2. First-use costs in the driver and catalogue that later calls do not pay.
3. Host noise of 13-27 ms on these cells (E12), so small differences are not resolved.

Probe P4. In one fresh process on a held connection: time 200 repetitions of `SELECT 1`, of a 278-row
catalogue query and of a 10,000-row filtered read, keeping first and later calls apart. Do the same
grouping in R on a frame fetched once. Report the row count at which the SQL route breaks even.
Repeat the whole process five times to see the spread before reading any difference.

### C-5. Fewer database calls versus memory

- E8: one append per batch saved 6.0 s, and one cell's peak rose by about 100-160 MiB outside the R heap, cause not established.
- E21: per-fill inserts cost 2.7 ms each and saved 85 MB of working set.
- E10: slicing one query into eight ranges cut the peak from 5,207 to 1,612 MiB and raised time from 2.94 to 8.05 s.

Competing explanations:

1. Batching holds rows twice for a moment, once in R and once in DuckDB's append buffer.
2. The rise in E8 is unrelated allocator or checkpoint behaviour that happened to differ between arms.

Probe P5. Append the same 60,000 made-up `ledger_events`-shaped rows inside one transaction as
1, 10, 100 and 469 calls. Record wall time and peak working set per cell in fresh processes, three
times each. A monotone time curve with a flat peak supports explanation 2.

### C-6. Bounding memory versus leaving caller settings alone

- E10: thread count changed the peak (5297 MiB at 24 threads, 3408 MiB at one). A 953.6 MiB memory limit still gave a 1939 MiB working set.
- Contract and E13: verification never changes caller threads, and the validator "must not mutate a caller-owned DuckDB setting" ([R/diagnostic-decoder.R](../../../R/diagnostic-decoder.R) L43-46).

Competing explanations:

1. DuckDB's limit covers its buffer pool only, and the rest is outside it.
2. The limit works but the statement's operators were not spillable in that plan.

Probe P6. One window-sort query over 2 M made-up rows at memory limit unset, 512 MB and 256 MB,
at one thread and default. Record peak working set, temporary directory bytes and success.
This shows whether any setting ledgr is allowed to leave untouched can bound a placed operation.

## 3. Ordering and exactness hazards actually observed

"Observed" means an experiment or review produced the difference. "At risk" means the record or
the code shows the exposure and no experiment has shown the difference.

| # | Kind | Status | What differed or could differ | Where documented |
| --- | --- | --- | --- | --- |
| H1 | String collation, ties | Observed | Membership headers with equal `effective_from` and `knowledge_time`. Fixture: two complete sets `set_a` and `Set_B`, both at 2000-01-01, instruments A and B ([spike_runner.R](../../spikes/duckdb_membership_resolution/spike_runner.R) L132-166). The SQL `ORDER BY effective_from, knowledge_time, set_id` sorts bytes (`Set_B` first). R's default `order()` uses the session locale (`set_a` first). The candidate took the last complete set from SQL order ([probe.R](../../spikes/duckdb_membership_resolution/probe.R) L92-105), so it "chose a different complete-set boundary" (closeout L3-6). Caught by independent review after the gate had passed. The original gut "tested mutated data rather than the dangerous too-late boundary" (closeout L39-41). The uncorrected runner is not in history (one commit, `a9cd0a9f`); `probe.R` keeps its shape. | [closeout](../../../inst/design/spikes/duckdb_membership_resolution_spike/closeout.md), [inventory](../../spikes/duckdb_membership_resolution/spike_inventory.md) L25-28, v0.2.2 `tickets.yml` L36 and L40 decision (6) |
| H2 | String collation, ties | At risk today (code reading, not executed) | The same tie is ordered four ways in the current tree. Locale order: inspection resolver ([R/availability-provider.R](../../../R/availability-provider.R) L79-83) and the fold's prepared provider ([R/availability-provider-prepared.R](../../../R/availability-provider-prepared.R) L59). Radix order: history substrate ([R/history-substrate.R](../../../R/history-substrate.R) L861-867) and family construction ([R/availability-facts.R](../../../R/availability-facts.R) L1177-1183). Bytes through `encode()`: the SQL read ([R/availability-provider.R](../../../R/availability-provider.R) L21-29). Connection default collation: the SQL validator ([R/diagnostic-decoder.R](../../../R/diagnostic-decoder.R) L228). Sets are grouped by clocks and `source` ([R/availability-facts.R](../../../R/availability-facts.R) L213-247), so two user-named sets with equal clocks and different sources appear admissible. | This file. Probe P2. |
| H3 | String collation | Observed | Old identity rule: "default R collation can order mixed-case quarantine content differently across hosts" ([seed v2](../../../inst/design/rfc/rfc_snapshot_verification_policy_v0_2_2_seed_v2.md) L40-42). "The probe reproduced a different mixed-case order under the session collation than under radix, C locale and DuckDB" ([response review](../../../inst/design/rfc/rfc_snapshot_verification_policy_v0_2_2_response_review.md) L101-105). | Same files |
| H4 | DuckDB collation becomes identity | At risk, then guarded | "DuckDB's default collation is bytewise today (Probe A), but nothing in R checks it ... the root moves with no R-side signal" ([seed v2 review](../../../inst/design/rfc/rfc_snapshot_verification_policy_v0_2_2_seed_v2_review.md) L117-124). Rule 3 answered with an R-side order assertion (case `wrong_order_refused`). Rules 5 and 6 answer with `encode()` on text keys, `ASC NULLS LAST` on every term and `COLLATE "binary"` ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L231-236, L374). | Same files |
| H5 | Caller collation on other reads | At risk (code reading) | Reads outside the hash path use bare `ORDER BY <text column>`, for example the snapshot universe ([R/experiment.R](../../../R/experiment.R) L500). No code sets or checks `default_collation` (search of `R/`). The rule-5 text "never inherit caller order, collation or NULL defaults" (amendment L113-115) binds hashing only. | This file |
| H6 | Group order by locale | Observed | "Base `split()` orders groups by the session's `LC_COLLATE`. On an English locale it orders `aaa|b_1|B2|BBB`; under C collation it orders `B2|BBB|aaa|b_1`" so payload order "depends on the machine" ([horizon archive](../../../inst/design/horizon_archive.md) L861-865). | Same file; [identity order census](../../bench/v0_2_2_pre_cran_removal/identity_order_census.md) L27-29 |
| H7 | Signed zero | Observed | "Radix sorting alone ties both zeros" ([manifest](../../bench/cut57/manifest.md) L322-323). "The signed-zero case must reverse +0 then -0. Generate signs at runtime with division by infinity, because the initial literal pair was pooled by R" ([Cut 57 README](../../bench/cut57/README.md) L189-191). Rule 4 folded zero; rule 5 keeps both through a mask byte (amendment L155-164). | Same files |
| H8 | NaN, NA and NULL | At risk, guarded | R `NA_real_` arrives as SQL NULL; NaN arrives as a DOUBLE. The fact projection maps NaN to NULL explicitly ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L130). "Bar NaN and infinity refuse before encoding; admitted fact NaN remains missing and fact infinities refuse" (amendment L165-167). | Same files |
| H9 | A refusal lost in a rewrite | Observed | Removing the numeric flag in a fused SQL check "returned hashes for first-block infinity and last-block NaN where ledgr refused" ([verification_batches](../../spikes/verification_batches/README.md) L50-52). Refusal precedence between time and number faults is pinned in [cases.csv](../../spikes/verification_batches/evidence/cases.csv) L8-15. | Same files |
| H10 | Timestamps | At risk, guarded | Range endpoints are bound "as exact microsecond integers, not R doubles" ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L423). A nonzero microsecond remainder refuses (L116-118). Two labels for one DST instant must give one root (rule-3 case `dst_same_instant`). | Same files |
| H11 | Row order without `ORDER BY` | At risk, guarded | "Never use a SQL plan's incidental order" (amendment L110). Fact IDs computed in SQL are matched back by an input index, not by result position ([R/snapshot-native.R](../../../R/snapshot-native.R) L126-127). | Same files |
| H12 | Thread-dependent results | Not observed | Roots equal at threads 1 and 2 (rule-3 cases L3-4). Rule 6 pins equal on Windows and Ubuntu at default threads. No record shows a value that changed with thread count. Peak memory and time did change (E6, E10). | E3, E10, E11 |
| H13 | Float aggregation order | Not established either way | E23 compared 100 values. No record compares a DuckDB aggregate with the R reduction on large inputs or with parallel execution. Stored position anchors are "trusted and checked for consistency with the ledger, not recomputed" ([RFC row](../../../inst/design/rfc/README.md) L235), so that comparison uses a rounding bound and is not an equality test. | E23 |
| H14 | Engine byte drift | At risk, guarded | The hash depends on DuckDB's `create_sort_key` bytes. A process-local witness compares them with literal pins and refuses with `ledgr_snapshot_hash_engine_incompatible` ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L150-183). Tested on 2.0.0 and 2.0.1 only. | Amendment L271-285 |
| H15 | Version-specific SQL | Observed | "Tuple range comparison is not portable to DuckDB 2.0.0" ([R/snapshot-hash-sql.R](../../../R/snapshot-hash-sql.R) L365). "In DuckDB 2.0.1 `string_agg(BLOB, BLOB)` refused and the text separator escaped bytes" ([WS113 review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_native_optimization_review.md) L78). | Same files |
| H16 | Storage fault | Observed | DuckDB 2.0.1 wrote Roaring validity segments that later failed with a corruption error: 5 of 200 control runs (E9). | [Cut 42 record](../../bench/v0_2_3_cut42_roaring_stopgap/README.md) |
| H17 | Hidden RNG use | Observed | "duckdb's `dbAppendTable` calls `sample(letters, 10)`. Inside a seeded fold, ambient-RNG strategies therefore diverge between `ledgr_run` and sweep" ([RNG baseline](../../bench/v0_2_3_rng_baseline/findings.md) L45-48). Now wrapped ([R/rng.R](../../../R/rng.R) L225-242; [contracts.md](../../../inst/design/contracts.md) L3000-3004). | Same files |
| H18 | Masked first error | Observed | After a constraint error, "DuckDB's `dbAppendTable` cleanup (`rapi_unregister_df`) raises \"Current transaction is aborted\", and that replaces the error the user should see" ([routed.md](../../lean_core/parity/evidence/ldg3293/routed.md) L12-20). v0.2.3 `tickets.yml` L19863 records a first-error latch; not re-read in code. | Same files |
| H19 | Errors recognised by message text | At risk (code reading) | Resource exhaustion is recognised by a substring match on DuckDB's message ([R/diagnostic-decoder.R](../../../R/diagnostic-decoder.R) L47-68). Joining an open instance parses the refusal text ([R/public-api.R](../../../R/public-api.R) L64-83). The manifest forbids an "error-text decoder" for hashing only (L266). | This file |
| H20 | Different predicates for one question | At risk | The marker is read with ordinary equality in one place and with encoded bytes in another. "The predicates differ ... Do not merge blindly" ([WS113 review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_native_optimization_review.md) L101-103). | Same file |

## 4. Fixed costs observed

All on the maintainer's Windows host. None is a gate. Nested clocks must not be summed.

| Interaction | Number | Build and DuckDB | File |
| --- | --- | --- | --- |
| Connection opener | "about 53 ms in both arms" | rule 4 `71d2684c` and rule 5, 2.0.1 | [Cut 33](../../bench/v0_2_3_cut33_snapshot/evidence/README.md) L72-73 |
| Connection with admission | 10th-90th percentile 55.05-61.15 ms; median 67.64 ms on the focused build | `be7c1d87`; `5359b7d3`, 24 threads, 2.0.1 | [verification_setup](../../spikes/verification_setup/README.md) L47-49, L58-60 |
| Temporary driver inside that | 29.87 ms | `5359b7d3` | same, L60 |
| First connection, seed driver vs direct file driver | 55.21 vs 41.35 ms; the direct driver refused a shared writable instance | `5359b7d3` | same, L65-68 |
| Private admission connection | 16.8 ms; 22.1, 19.1, 26.0 and 21.0 ms before the setup fix, absent after for one-block inputs | `e9b46a70` -> `5359b7d3` | [Cut 57](../../bench/cut57/README.md) L525-526, L595-602 |
| Count and validation query | 4.89-19.19 ms (10th-90th percentile); 5 -> 17 ms from rule 5 to rule 6; 34.8 ms on W1 default vs 11.8 base | `be7c1d87`, `e9b46a70` | verification_setup L47-48; Cut 57 L525, L623-624 |
| One small DBI query on a held connection | median 5.40 ms immediately, 8.36 ms after 50 ms idle (one thread); 5.40 / 9.03 ms (16 threads) | `be7c1d87` | verification_setup L51-52 |
| Catalogue and schema discovery | 8 to 9 ms catalogue checks, about 4 ms qualified names, 4 ms counting, 7 ms sections on tiny bars | rule 5 candidate | Cut 33 L73-75 |
| Catalogue lookup, SQL route vs R on captured columns | 7.96 ms vs 1.65 ms (0.86 ms grouped) | `5359b7d3` | verification_setup L80-82 |
| Second store check; repeated marker query | 1.75 ms; 1.33 ms | `5359b7d3` | same, L60-61 |
| Typed metadata read at open | 25.5 ms for the new parameter owner; first header and metadata 20 -> 49 ms | `e9b46a70` | Cut 57 L523-524 |
| First hash of a tiny store | 11 to 12 ms (rule 4), 30 to 32 ms (rule 5), 35 -> 70 ms (rule 5 -> rule 6) | as named | Cut 33 L70-72; Cut 57 L524 |
| Whole verified open, 128 bars | first 101.0 ms base, 109.0 ms corrected; repeated 66.1 and 80.7 ms | `be7c1d87`, `5359b7d3` | [tiny_open](../../spikes/tiny_open/README.md) L23-25 |
| `dbAppendTable()` per call | "about 6,000" us for 54 or 500 rows; one-row parameterised insert 884 us | not stated | [optimization manual](../../../inst/design/manual/optimization_coding_style.qmd) L549-550 |
| `dbAppendTable()` in a real run | 7.26 s in 467 samples before, 0.51 s in 33 samples after one append per batch | `e9baeb53` -> `46cd0745`, 2.0.1 | [Cut 34](../../bench/v0_2_3_cut34_publication/evidence/README.md) L90 |
| The same, maintainer's local note | about 21 ms per call for a handful of rows, about 20 ms for 4,009 rows in one call, about 14.6 ms per append under Rprof, 469 appends for 4,009 rows. Not in the repository. | 2026-12-08, installed duckdb | `reference_dbappendtable_fixed_cost.md` in the maintainer's local notes |
| Per-fill insert | "about 2.7 ms per fill" | `d5b3a151` | [write_mode](../../spikes/write_mode/README.md) L50 |
| Bulk append in its own transaction plus checkpoint | 0.14 / 0.15 s plus 0.03 / 0.02 s for 2,000 records and 4,000 nodes | `df69f65b`, 2.0.1 | [inspection_cost notes](../../spikes/inspection_cost/observations/notes.md) L32-34 |
| Typed temporary table vs current bindings query | 3.8 ms vs 2.2 ms (medians over 20) | `df69f65b` | same, L111-113 |
| Range planning for a batched section | 31 ms default, 117 ms one thread on 5,481,906 bars; 0.0498 s after prefix planning, 1.1452 s before | `5359b7d3`; Cut 33 | Cut 57 L620-621; Cut 33 L109-110 |
| Slicing one query by pulse range | 2.94 s in one range, 8.05 s in eight; each call re-reads the run's configuration | `131f0c71`, 2.0.1 | [seed-v2 probe](../../spikes/diagnostic_records/seed_v2_probe/check_results.txt) |
| Snapshot verification, memory floor | "about 1,100 MiB in every process" on the Sharadar store | Cut 43 builds | [Cut 43](../../bench/v0_2_3_cut43_diagnostic_records/README.md) L575-576, L870 |

Not found in the record: a clock for `CHECKPOINT` alone as the store grows, for `BEGIN`/`COMMIT`
alone, or for `duckdb_register()` alone. The macro plan asks WS9a for exactly these
([macro plan](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md) L982-987).

## 5. Contract rules that constrain placement

From [contracts.md](../../../inst/design/contracts.md). Found by search, then read in the cited ranges. The file was not read end to end.

| Anchor | Lines | Rule, in short |
| --- | --- | --- |
| `contract-execution-fold-core` | 116-126 | Run and sweep share one fold. Sweep may "skip DuckDB persistence". A stored ledger and an in-memory event stream must be semantically equivalent. |
| `contract-execution-event-staging` | 615-628, 636-640 | Committed records are transferred once after the loop, in event-sequence order, in batches of at most 65,536 rows, inside one transaction. No live per-fill insert. Workers write nothing durable. |
| `contract-execution-compiled-accounting` | 754-757 | `NULL` means "the canonical R fold path and remains the default". |
| `contract-execution-identity` | 944 | Instruments in ID byte order in identity fields. |
| `contract-promotion-candidate-evidence` | 1039 | "Row order is execution order; row names are not identity." |
| `contract-promotion-commit` | 1149 | Metrics are stored as native numeric columns; missing, NaN and infinite stay distinct. |
| `contract-snapshot-identity-and-verification` | 1246-1260 | Rule 6 is the sole identity rule. "Physical order, batches, thread settings, snapshot IDs and descriptive metadata cannot change it. Verification never changes caller threads." A process-local check compares DuckDB's binary encoding with literal pins; drift refuses, "never a fallback". |
| `contract-snapshot-identity-and-verification` | 1261-1275 | Three read classes. Every snapshot-dependent read needs a current-process verified entry before row values affect anything. |
| `contract-snapshot-point-in-time-facts` | 1343-1348 | Interval, correction and family row order are checked on resolved instants. Membership headers are ordered by resolved effective and knowledge times. No tie-break is stated. |
| `economic-posting-order` (inside the same group) | 1368-1373 | The full ascending economic key binds within each due stage and pulse. Ties break by fact ID only after all economic terms. Apply sequentially in ledger order. |
| `contract-availability-fact-inspection` | 1630-1638 | Fact inspection verifies first, performs no persistent write, and returns explicit IDs in request order. |
| `contract-availability-provider-and-timing` | 1665-1667 | Membership-rule universes order members by C-locale stable ID. |
| `contract-availability-affordability` | 1900-1903 | Cash-consuming fills are evaluated in C-locale stable-ID order against a fixed `1e-8` tolerance. |
| `contract-persistence-connections` | 1958-1974 | Session-local extension and secret storage. Roaring disabled on every store open, not restored at close. `CHECKPOINT` before disconnect. Cross-connection read-back is part of the contract. |
| `contract-persistence-fold-evidence` | 2083 | Whole-trace production validation before fold commit and before diagnostic reads (line found by search; surrounding text not read). |
| `contract-persistence-durability` | 2201-2221 | Constraint metadata is an introspection contract. Public mutations need strict checkpointing. |
| `contract-native-parameter-identity` | 2404-2410 | Root keys sort by unsigned UTF-8 bytes. Keep nested order, type, names and signed zero. |
| `contract-native-sweep-inputs` | 2479-2489 | Equal values include signed zero. Grid identity hashes radix-sorted pairs. Row order stays outside draw identity. |
| `contract-json-durable-bytes` | 2530-2533 | "No JSON field, codec, marker, dependency or extension is required or permitted in the product." |
| `contract-strategy-outputs`, `contract-strategy-decision-axis` | 2608-2610, 2696-2698 | Selection helpers break ties by instrument-ID C-locale (radix) order. |
| `contract-strategy-reproducibility` | 3000-3004 | Every store write that can consume R's RNG goes through one helper that restores `.Random.seed`. A fold writes nothing until its pulse loop ends. |
| `contract-strategy-provenance` | 3086-3087 | Strategy text is marked UTF-8 before hashing so the text read back from DuckDB has the same representation. |
| `contract-context-inspection` | 3368-3370 | Feature rows and instrument blocks use radix order when unmapped. |
| `contract-context-indicator-computation` | 3466-3470 | Warmup NaN is normalised to `NA_real_`. Infinite values and post-warmup NaN are invalid. |
| `contract-result-read-surfaces` | 3749-3756 | One decoder owns diagnostic reads. It preserves row order and `diagnostic_seq`, executes no callback and writes nothing. |
| `contract-verification-terminal-and-snapshot-gates` | 4507-4517 | The sealed-snapshot guard belongs at entry, "not inside per-cell, per-feature, or per-pulse hot loops". The rule-6 encoder must reproduce independent pins on Windows and Ubuntu. Report every installed one-thread loss. |
| `contract-verification-store-and-codebase-gates` | 4522-4543 | Qualify every read against the selected source catalogue. Recheck the format fingerprint on every entry, "independent of row order, locale and caller catalogue". Propagate unrelated DuckDB errors. |

Outside `contracts.md`, the project instructions state: "canonical R is the normative executable
oracle for optimized or compiled paths; runtime default is separate and divergence fails closed
pending RFC" (`AGENTS.md`, Core Rules). The rule-5 amendment keeps "the independent R encoder for
these bytes" as the reference (L136-137) while forbidding an R fallback at run time (L283-284).

## 6. Open questions the evidence cannot answer

1. **Is H2 reachable, and does it change results?** No experiment has run a tied, mixed-case membership case under two locales on the current tree. If it is reachable, the question is no longer SQL against R. It is which of four orderings in one build is the intended one.
2. **What is the retrieval slope today?** The only slope on record (125 MB per million bars) has one committed point, an unknown thread setting and a retired code path. No measurement exists for the readers that still fetch bars into R.
3. **Which part of DuckDB memory is it?** Every peak in the record is the process working set. No record reads DuckDB's own memory, its temporary files during a statement, or the driver's result buffer separately (Cut 43 README L875; Cut 57 README L443-444 "which does not rule out earlier spill").
4. **Can a placed operation be bounded without touching caller settings?** E10 shows the memory limit did not bound the process and thread count moved the peak. The contract forbids changing caller threads. No record tests a private connection, a private thread count or a spill directory as the bound.
5. **What happens with several processes?** Every worker gets 24 DuckDB threads (E13). No record measures in-engine work under concurrent workers. H1 revision 3 measured peaks with two workers, not placement.
6. **Is aggregate arithmetic in DuckDB equal to the R reduction?** E23 is 100 values on an old build. No record covers sums over large inputs, parallel plans or window frames on 2.0.x.
7. **How far does the engine witness reach?** The pins cover the tested field types on DuckDB 2.0.0 and 2.0.1, x86-64, Windows and Ubuntu. No macOS, no arm64, no later DuckDB. The decision to reassess the dependency before a first CRAN release is open.
8. **Does a caller's `default_collation` reach ledgr reads?** No experiment sets it. The hash path is guarded. Other reads were not examined beyond a search.
9. **Where do the mixed-store bytes go?** 7.6 MB of file growth is unexplained (E14).
10. **Why is same-build timing noisy on tiny opens?** 2.3 ms in one window and 13-27 ms in two others (E12). Until this is known, placement claims below about 30 ms cannot be shown on this host.
11. **What do `CHECKPOINT`, transactions and registration cost alone, and how do they grow with the store?** Not in the record (section 4).
12. **Would the membership pruning still pay?** E2's gain came from rows not transferred. Rows are now 25 typed fields, the verification clock in both arms is different, and the corrected harness was never rerun.
13. **Was the Roaring fault specific to 2.0.1?** The repository record covers 2.0.1 only. The maintainer's local note reports no failure on 2.0.0 side by side; that comparison is not committed.
14. **What did the rule-3 close review's size walk contain?** Its rows, sizes and thread setting are not in the tree. The review file for that workstream is not in the packet (close reviews start at 30).
