# Qualification of the short-book protocol before its first registration, 2027-01-01

Role: record. Two fresh Codex sessions reviewed `ws3-short-split-1`.

| Commit | Content | Result |
| --- | --- | --- |
| `57a724d84` | Release candidate as qualified build, 16 threads, files named by slot number | NOT QUALIFIED (Codex Astra): the final check needs store files that the harness has deleted |
| `57a533221` | That one test moves into the live process | QUALIFIED (Codex Sol) |

The protocol had three correction rounds on 2026-12-30 and 31. This correction
was made under the fifty-second message, item 1, which names short-book protocol
corrections; the maintainer was told of the earlier rounds.

**What is still not shown.** The 16 paired slots have never run from the real
paired runner in its exclusive state, chained into the final check. The review
used two real clock records, repeated to fill 16 slots, and four real 100-book
resets. Only an exclusive period can show the rest.

## First review, on `57a724d84`

NOT QUALIFIED

### Blocking finding

**F1 — The final checker requires stores that the paired runner deletes.**

- **Files:** `ws3-short-split-1/workloads.R:64–68,125,177,223–224,242–243`, `dev/bench/timing/runner.R:211–234`, `dev/bench/timing/protocol.R:141–147`, `short-book-audit.R:13–25`.
- **Route:** Each paired process creates `store.duckdb` inside its temporary slot directory. The live `short_check()` passes and the RDS survives in `WS3_SIDECAR`. The runner then removes the slot directory through `timing_with_slot_dir()`. The final companion check calls `short_check()` again and requires `file_test("-f", s[["path"]])`.
- **Consequence:** Even with 16 successful slots, a passing shared checker and four successful resets, command 8 exits 1. No combined summary is produced. Reproduced on both builds with the actual slot cleanup helper.
- **Remedy:** Move the regular-file existence test to the live writer before its validation returns. Retain the recorded path, freshness, zero-run, distinct-store and persisted-row checks on replay. A scratch-only implementation passed both cleaned real observations and the 20-observation fixture while still refusing unequal work.

### Notes

**Command chain — `night2.csv:2`.** All eight tokenized invocations resolve correctly with the supplied settings. Let `D` be `dev/audit/ws3_ws9/protocol_draft/ws3-short-split-1`, `S` be `<report>/short_book_split`, `O` be `S/observations`, and `A` be `S/paired/attempt-1`.

1. `runner.R` receives `--protocol=D`, the full `7539be452…` base, `<candidate>=ebc9cb24a…`, `--label=short-split-26` and `--out=S/paired`. It provisions its own stamped libraries. The matrix supplies `short_books`, `series`, `shape=12x90;n=100`, eight pairs. Odd pairs start with base, even pairs with candidate.
2. `check.R` receives `--protocol=D --record=A`. The explicit output directory determines the attempt location. The fresh first-attempt assumption is consistent.
3. Commands 3–6 invoke `short-book-audit.R --mode=reset`, using `<short-base-library>` twice and `<candidate-library>` twice, their respective full commits, `--pin=<duckdb-2.0.0-lib>`, `--out=O` and labels `reset-base-1`, `reset-base-2`, `reset-candidate-1`, `reset-candidate-2`. Defaults give 100 ordinary books.
4. Command 7 invokes `night_wiring_inputs.R short-manifest A/raw.csv S/expected.csv <base SHA> <candidate SHA>`. It generates 16 slot entries and four reset entries.
5. Command 8 invokes `short-book-audit.R --mode=check --out=O --expected=S/expected.csv --label=checked`. F1 prevents `checked_summary.csv` in ordinary operation.

`night.R:281–295,310–343` creates the observation and temporary directories, supplies `WS3_SIDECAR`, prepends the DuckDB library and stops the chain on failure. All eight commands use the specified R executable. Counts and profiles are separate observations outside this row.

**Economic work.** `workloads.R:93–107,154–175` records ordered run IDs and per-run SQL counts. Lines 54–73 require exactly the intended runs and counts matching public results. Both builds produced **1/90/109** runs/equity rows/ledger events per book.

The pinned integrated helper at `workloads.R:196–221` validates and hashes the complete ordered equity, cash and positions series and the six economic fill columns. The series label combines book count, fill count, both digests, persisted counts and input digest. `short_books()` returns it through `measure.R:60–72` into `raw.csv`. `check.R:273–280` rejects differing strings across the cell. The companion independently compares ordinary and reset series at `short-book-audit.R:21–23`.

**Clock.** `workloads.R:143–165,174` sums individual elapsed intervals around `ws3_book`, including book 1. The integrated helper at lines 139–174 includes experiment and SMA feature construction, build-specific strategy adapters, run, both result reads and `on.exit(close(bt))`. Snapshot preparation, persisted-row queries, final snapshot closure and validation are outside. Reset closure and fresh verified opening have a separate clock. Both builds follow this route.

**Night-only considerations.**

- `night2.csv:3,5` still contain `PENDING:` commands. `night.R:359–372` refuses the entire sheet before any row runs. Resolve those entries before launch. This is a separate sheet-readiness issue.
- `night_row_trial.R:1–5,22–29` omits night admission and guards. The ordinary driver checks foreign R processes, power, affinity, mains power, disk and memory floors, and the overnight cutoff. It enforces 60 cumulative minutes and 24 GiB for this row, including checker commands.
- The five thread settings and `LEDGR_INTERNAL_DEBUG=0` must be inherited explicitly. The CSV comment does not set them. The separate DuckDB probe reported 16 threads under `0xFFFF`. Actual held-connection threads and private runtime debug remain undisclosed as documented.
- A shared trial on Balanced cannot exercise the unchanged paired runner past its own host admission. A faithful complete trial reaching command 8 would expose F1.
- Bound 1000 is mechanically applied by the shared checker as a validity sentinel. No performance conclusion follows.

### Checks run

| Check | Result |
|---|---|
| Reviewed HEAD `57a724d84`, tracked review files and helper byte pin | PASS |
| Eight command vectors, including quoted paths containing spaces | PASS |
| Real two-book clocks, both builds, specified environment | PASS |
| Real 51-book resets, both builds, fresh second store | PASS |
| Companion check of four real observations | PASS |
| Slot-number naming and existing-slot refusal, both builds | PASS |
| Synthetic 16-slot shared record with repeated PID and distinct creation times | PASS |
| Generated manifest, 20 matching RDS files, 40 summary rows with stores retained | PASS |
| Missing slot 9 and extra slot 17 | Both refused |
| Persisted-count mismatch, unequal shared work and unequal reset economics | All refused |
| Real slot cleanup followed by unchanged companion checker | **FAIL — F1** |
| Synthetic 20-observation replay after slot-store removal | **FAIL — F1** |
| Scratch-only remedy against cleaned records and unequal-work control | PASS |

All test outputs are under `scratch/`. Tracked files remain unchanged. No power-plan change, full paired window or night execution was performed.

## Closing review, on `57a533221`

QUALIFIED

F1 is closed for the scheduled 100-book row. Commit `57a533221` moves only the regular-file test from replay to the live writer. Replay still checks that the recorded intended and actual paths match, each store was fresh and initially had zero runs, reset stores are distinct, persisted rows match public results, and economic work agrees.

The 16-slot shared record used one real clock run per build. Both stores were removed by the harness’s own slot cleanup helper. The fixture reused those observations for the other 14 slots and used synthetic host metadata. Commands 2–8 passed against that record with four independently run 100-book resets and wrote the 40-row combined summary.

**File reads after runner exit**

| Commands | Files read |
| --- | --- |
| 2 | Live `host.R` and `protocol.R`, the active four protocol files, retained `session.csv`, `plan.csv`, `raw.csv`, and `host.csv`, plus the four frozen protocol files and six frozen harness files against their Git blobs. Recorded library paths are compared as text, so the deleted temporary installs are safe. |
| 3–6 | `protocol.R`, `common.R`, the draft workload and its pinned helper, build stamps and packages from the supplied libraries, and each reset process’s own live `store.duckdb` and `reset.duckdb`. |
| 7 | Retained `raw.csv`. The two commit IDs come from arguments. |
| 8 | `protocol.R`, `common.R`, the draft workload and pinned helper, `expected.csv`, and the 20 retained observation RDS files. Clock and reset replay require no store files or book CSVs. |

**Notes**

- Command 7 writes `n=100` for every entry. Command 8 refused the four real 51-book resets on that count. Changing only those four counts in a scratch copy of the manifest produced a separate 40-row sizing summary. The clock and reset economics also matched on their first 51 books.
- The four byte-identical files load from a scratch copy of `dev/bench/timing/protocols/ws3-short-split-1/`. The shared runner requires that destination in its harness commit. Commands 1 and 2 of `night2.csv` still pass the short draft folder, and `short-book-audit.R:6` still sources it. Inside the four files, `workloads.R:3` still defaults to the integrated draft helper. `WS3_HELPERS` can point to a byte-identical copy.
- Two `PENDING:` entries elsewhere on the sheet still block a full night launch. The tracked diff is clean.

| Check | Result |
| --- | --- |
| Unequal work after cleanup | Refused by the shared checker and, in a separate test, by the companion |
| Missing slot 9 and extra slot 17 | Both refused |
| Repeated slot | Refused by the shared checker and manifest step |
| Unequal reset economics | Refused after recomputing the altered record’s work label |
| Store missing at its intended path in the live writer | Refused on both builds |
