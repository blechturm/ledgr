# LDG-3328 independent Type 1 code review

Claude CLI, clean context, initial review of 93c82563.

**Verdict: PASS_AFTER_PATCHES.** The candidate does not pass as it stands. All findings below can be fixed without a design change, except one conditional case: if the operator-binding witness (F2) shows that DuckDB lets a caller's macro replace an operator and no qualified built-in form exists, return NEEDS_TYPE_2 as the amendment's §3 requires.

**Scope.** This is a source-only Type 1 review of `93c82563` against base `43f0753a`, done with file reads only. Nothing was run. The installed binding clocks, the floor DuckDB 2.0.0 and Ubuntu pin runs, the full suite, debug parity, R CMD check, the private rebuild and the worker witness are still being gathered. **This review does not pass any of them.** LDG-3329 was not reviewed.

## What holds up in the source

- **Byte grammar.** I checked the engine pin (`R/snapshot-hash-sql.R:121-128`) and both block literals (`tests/testthat/test-snapshot-hash-rule5.R:9-13`) by hand against amendment §2. Markers, the +1 text bytes and terminator, sign-flipped big-endian integers, whole-second timestamps, day-count dates, the double transform, folding −0 to +0, and the negative-zero mask byte all match. Block, section and root framing match §2 (`R/snapshot-hash-sql.R:215-230, 328-330`; `R/snapshots-hash.R:389-394`).
- **Ordering and source binding.** Every ordering term says `ASC NULLS LAST` explicitly. Text keys are compared as `encode()` BLOBs. Tables are read through a qualified `catalog.main` name, with ATTACH honoured (`R/snapshot-verification.R:182-185`). Types and primary keys are checked on the actual catalogue. If a primary key is not proven, the counts query checks that keys are present and unique.
- **Batching.** Key ranges are disjoint and half-open, the three branches stay portable on floor DuckDB, and boundary row positions plus per-block counts are re-checked (`R/snapshot-hash-sql.R:232-331`). Tests cover the case where the first key changes inside a batch (`test-snapshot-hash-rule5.R:121-136`) and the case where both boundaries fall in the same instrument (`test-snapshot-identity-and-verification.R:132-134`).
- **Trust and errors.** If the engine check fails, the seal leaves the snapshot CREATED with no root and removes the proof (`R/snapshots-seal.R:170-179`). Any hash error removes the proof (`R/snapshot-verification.R:179-191`). The engine result is cached only on success, per PID nonce (`R/snapshot-hash-sql.R:115-134`). There is no `threads` anywhere in `R/`. Quarantine `reason` is NOT NULL, so the `<>` filter cannot silently drop rows (`R/db-schema-current.R:303`).

## Findings

**F1 — High (the suite fails).** `tests/testthat/test-snapshot-open-and-trust.R:46` still expects `hash_rule_version` to be `4L` for a CREATED snapshot. `R/snapshots-create.R:87` now writes 5, so this test must fail. That means a clean full-suite run on this candidate is not possible.
- *Fix:* expect `5L`.
- *Related, Low:* `tests/testthat/fixtures/snapshot-validation/refusals.csv:16` (`hash_timestamp_string`) carries the rule-4 message and nothing uses it any more. Delete it.

**F2 — High (trust boundary, not proven).** §3 and §4.2 ask for proof that a caller's functions cannot replace the encoding or the digest, including when the engine check is already warm.
- Named functions are all qualified with `system.main`. Operators are not: `||` (`R/snapshot-hash-sql.R:220, 226-228`), `-` and `//` (`:218`), `+` (`:216, 305`) and `%` (`:72, 244`).
- The only hostile-binding test replaces `sha256` (`test-snapshot-hash-rule5.R:82`).
- **Concrete risk:** DuckDB may resolve operator functions through the search path (temp, then main, then system). If it does, a macro such as `CREATE TEMP MACRO "||"(a,b)` on a later connection would change block and section framing. The cached check (`:117`) would never re-run to catch it.
- *Fix:* add a warm-process test that defines temp and main macros for `||`, `+`, `-`, `//` and `%` before seal and before verify.
  - If any of them takes effect, rewrite those spots with qualified built-ins and re-pin on 2.0.0.
  - If no qualified form exists, fail closed and return NEEDS_TYPE_2.

**F3 — Medium (§4.1 and §4.2 pins incomplete).** The literal pins (`test-snapshot-identity-and-verification.R:103-256`, `test-snapshot-hash-rule5.R:3-33`) are missing several required cases:
- subnormals and adjacent doubles;
- UTC timestamp endpoints;
- text containing the `:` delimiter;
- +0 and −0 together in one pinned row;
- the exact instrument section at a rounding half-step;
- a root that contains both a counted and a derived `off_session_bar` quarantine row;
- a refusal for an infinite **TIMESTAMP** (only infinite DATE is tested, at `test-snapshot-hash-rule5.R:105-110`).

*Fix:* add these as literals written independently of the SQL producer. Do not re-pin to match DuckDB output.

**F4 — Medium (§4.2/§4.5 witnesses missing from the candidate).**
- There is no worker witness: one parent verification, no worker open or proof, unchanged worker settings.
- In split mode only the run-store connection's thread setting is checked (`test-snapshot-hash-rule5.R:88-95`); its sibling is not.
- There is no scratch-copy failure-sensitivity record: removing an `ASC`, the BLOB key compare or the key check, or planting a `SET threads`, should each make a test fail.
- A cold-open clock mutation outside the scored window is not shown explicitly.

*Fix:* add these tests and the record, or list them as evidence still pending at the gate.

**F5 — Medium (benchmark protocol does not cover §4.3).**
- `protocol.md:17-24` describes the growth lane, but `matrix.csv` has no growth cells, and no committed script computes the 1.10 exponent.
- `workloads.R` records only cold wall time and peak memory. There is nothing for **planner time** or **spill**, both of which §4.3 requires.

*Fix, before any growth record:*
- register the growth cells, or document a driver leg, with one thread and three observations;
- add the exponent calculation to `check-pairs.R` or a sibling script;
- record planner time (candidate arm) and spill, for example temp-file bytes before close.

*Smaller points, Low:*
- `check-pairs.R:62` exits 0 when a result is NA. Treat NA as a miss.
- Nothing checks that both arms observed the same default thread count.
- Confirm that `ledgr_open_duckdb_with_retry` and `ledgr_run_store_close` exist under those names in `71d2684c`. `workloads.R:29,39` traces both in both arms.

**F6 — Medium (risk of a new scaling shape; the growth gate decides).** Each batch filters with `encode(col)` predicates (`R/snapshot-hash-sql.R:257-295`), which cannot use zone maps. The extra `COLLATE "binary"` predicate prunes only if it is pushed down, and in date-major physical order it cannot prune at all. Each of the n/400k batches can then scan the whole table, so total scan work grows as O(n²/400k).
- The date-major growth series is the deciding witness. If it misses, the fix probably changes the design: NEEDS_TYPE_2.
- *Related, Low:* the R loop over batches at `:311` grows with bar count and has no stated reason, which AGENTS.md requires.

**F7 — Low (engine witness blind to case folding).** The witness text, é plus 257 × "x" (`R/snapshot-hash-sql.R:105`), contains no uppercase letters. If a later DuckDB build applied a caller's `default_collation='NOCASE'` inside `create_sort_key`, the cached check would not notice.
- *Fix:* add an uppercase ASCII letter and an uppercase non-ASCII letter to the witness, and re-pin from the R oracle.

**F8 — Low (refusal classes depend on caller settings).**
- Error translation matches the first line of the message exactly (`R/snapshot-hash-sql.R:51-60`). On a borrowed connection with `errors_as_json=true`, the classed refusals become raw `duckdb_error`. It still fails closed.
- Boundary endpoints call `epoch_us`/`date_diff` without a finiteness guard (`:237-238`). An infinite key exactly on a boundary row could raise an unclassed error.
- *Fix:* a test, or a guarded `CASE` in the plan projection.

**F9 — Low (reference helper comment overclaims).** `tests/testthat/helper-snapshot-hash-reference.R:1-2` says no production helper determines its bytes. Lines 101 and 105 call `ledgr_snapshot_quarantine_hashed_row` and `ledgr_fact_frame_payload_json`. The amendment allows this, but the comment should say so.

## Gate status

- **Pending, not passed:**
  - installed tiny and Sharadar clocks at default, one and four threads, with A/A noise and peak memory;
  - one-thread disposition;
  - growth and large-facts results;
  - floor 2.0.0 and Ubuntu pins;
  - full suite, debug parity, build, R CMD check;
  - private same-source rebuild and economic equivalence.
- **Cannot pass until fixed:** F1, F2 and F5.
- **No fresh private inputs** were used.
