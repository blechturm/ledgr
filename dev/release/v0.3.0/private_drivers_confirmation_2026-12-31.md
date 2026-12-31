# Independent confirmation of the private measurement drivers (option B)

Subject: `2ff9c5a20` on `audit/ws3-ws9-campaign` (`night/measure_private/`,
`night/prepare_private.R`), one correction round after `6e6f9ed68`.
Checker: Codex Sol, medium, clean context; synthetic inputs only.
Commissioned by the release lead, 2026-12-31.

**Outcome: CONFIRMED WITH NOTES.** The first answer was NOT CONFIRMED on one
finding. The release lead sent evidence against its consequence; the checker
tested it itself and withdrew the finding. No code changed in between. Both
answers follow verbatim.

## First answer

NOT CONFIRMED

1. **Port findings**
   - `c2a996ea5` — Effective. All nine required grid metadata omissions refused, and an existing result path refused reuse. The report correctly records coordinated evidence replay as a hand-edit limit.
   - `5ab286e6b` — Effective for private phases. Clean scheduled evidence passed and a 2 µs creation-time shift refused. The separate V2 opening book and its hand-edited negative-wall case are correctly inapplicable.
   - `6873bf9f4` — Effective. The fee-bearing reconstruction passed. A stopped descriptor kept both control clocks despite a conflicting answer-sidecar tag. Failed readback and rename left no final result. The callback and SQL hand-edit limits were correctly recorded.
   - `8edc50d14` — Partially ported. Footer-truncated results refused in all four checks, and descriptor and CSV warning controls refused. Timed ingestion is correctly inapplicable to the presealed workflow. The external experiment factory still accepts a read warning.
   - `0a28bd0df` — Effective. All four clean result checks passed and refused an appended byte. Scheduled reads and counts refused missing digests, and walk-forward schedule-check and aggregation refused a changed result. The separate V2 inventory is correctly inapplicable.

2. **Confirmed behavior.** Default measurement consoles kept fixed labels. Across grid, startup, profiling and walk-forward, 24 probes refused reordered or subset instruments, a removed rule, another scope, and missing or unknown references before the first observation clock or profiler. Synthetic grid work and candidate results matched `6e6f9ed68`, as did walk-forward trade, held-out and promotion economics.

3. **Clocks.** No boundary moved. Lifecycle preparation gained work inside its existing descriptor read. It now probes gzip magic, reads through the footer and refuses warnings. The verified store copy stayed inside the same interval. The supervisor wall also includes the added qualification and child publication work. I did not quantify either overhead.

4. **Instrument-list comparison.** The ordered descriptor-to-factory comparison is correct and silent on the tested private routes. Grid, startup and profile run it before their observation clocks or sampling, and walk-forward already checks it during untimed qualification. The enclosing supervisor wall has already started. Synthetic descriptors without a reference retain the baseline qualification skip.

5. **Fee arithmetic.** The $0.02 reconstruction matched independently calculated gross P&L per fill and net accumulated P&L after each fee. Negative, infinite and missing fee values refused. Walk-forward still refused nonzero fees during qualification. I found no wrongly accepted fee case.

6. **Execution and console scan.** Ran preparation, grid, startup, profile, reads, lifecycle, counts, both reconstruction workflows, walk-forward and aggregation, with refusals for each. Scanned 78 verification console pairs and 42 setup-attempt pairs. No planted instrument, path or row value reached an outer console. Five matches stayed in designated diagnostic logs.

**Blocking finding**

- `grids.R:122,133` — An incomplete copy of the experiment factory RDS can warn during deserialization and still yield a callable factory. Removing its eight-byte gzip footer produced two read warnings, yet direct grid run, schedule, schedule-check and aggregation all printed `PASS`. The binding hashes the damaged file without rejecting it. Validate the factory with `measure_read_rds()` during untimed input binding so the timed factory read stays in place. The shared reader refused the same file.

**Notes.** The preparation script’s reuse refusal emitted its fixed error text. Preparation consumes no operator descriptor.

**Not checked.** Operator-held inputs, full-size or booked timing, the package suite, and the full legacy grid dispatch and fault matrix.

## Second answer, on the blocking finding

CONFIRMED WITH NOTES

I withdraw the blocking finding. Across 14,945 byte-prefix truncations, every factory that loaded had identical serialized content to its intact counterpart, including captured data. The tests covered a 185-byte function-only file, factories produced by the drivers, and gzip, bzip2, xz, zstd and uncompressed RDS.

The grid driver accepted the readable truncations I submitted and produced the same candidate results and work evidence as the intact controls. The recorded factory hashes matched the bytes used. A deeper gzip cut and a factory left by killing a live `saveRDS()` writer both produced `REFUSE driver_error`.

The gzip warning-refusal gap remains a note at `grids.R:122,133`. The baseline behaves the same way, and I found no interrupted write or incomplete copy that loaded different factory content and reached an accepted result.
