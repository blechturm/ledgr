# DRAFT: short-book split, preparation 26, campaign C

Preparation only. No registration, timing result, speed gate or night approval.
Read `night/codex_task_prep_26.md` Part 26 and the revision-4 maintainer record.
Base `7539be452ad15f5ee39e408d14c25f83aa58389b`; candidate
`ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`; pinned DuckDB 2.0.0,
TTR 0.24.4; DuckDB's default thread count under the registered affinity, 16;
debug off before loading; five numeric-library thread variables 1.

One cell: eight alternating cross-build pairs, 16 fresh processes, unchanged
`dev/bench/timing/runner.R` and `check.R`. Bound 1000 is a validity sentinel.
No A/A noise margin or quantitative performance acceptance is invented here.
Two reset series per build are four additional, independently launched
observations through `short-book-audit.R --mode=reset`, not eight-pair cells.
No power or affinity change is part of preparation. Formal host prerequisites
and registration remain owed; nothing invokes the paired runner in rehearsal.

The 12 x 90 recipe, opening cash 1e7, zero costs, no risk and SMA 5/10
crossing strategy reuse the corrected revision-3 campaign helpers unchanged.
Every intended trading book must fill. Each call to `ws3_book` includes
`ledgr_experiment`, feature construction, `ledgr_run`, `ledgr_results` for
fills/equity, and `close`. Cash and aggregate position value are equity columns.
The first call can include lazy TTR loading; API adapter costs remain included.
Snapshot creation/sealing/verified opening and final snapshot close are outside
the series clock. The clock sums 100 individually timed books, including book 1.
Reset closes the first store and creates/seals/verifies a fresh store at book 51;
its separately recorded overhead is outside the per-book sum. Run IDs are distinct.

`WS3_SIDECAR` must name an existing directory. Each process writes a uniquely
labelled RDS with all books and per-book clocks, plus a book CSV. A paired slot
names its record by the harness slot number, `slot_<n>.rds` (the process id
only when there is no slot number), and refuses an existing file. Checks follow
all clocks: complete ordered equity axis, finite terminal equity, positive fills,
lossless economic fill digest and equal work across all books and arms. Series
and reset work strings must agree. Early 1-10 and late 91-100 summaries retain
median/min/max/IQR/SD in ms/book; reset effects have only within-series meaning.
Outside each book clock, retain before/after run IDs and canonical persisted
counts for runs, equity_curve and ledger_events; exactly the intended run must
appear, with rows matching its public equity/fills. Counts join the work string.
Before books 1 and 51, retain the intended/actual store path, absence before
creation and zero-run state. Reset requires a distinct, newly created file.

The companion takes library/commit/pin/output/label arguments. Counts and profiles
are separate fresh processes with no book clocks; audit SQL is SELECT/PRAGMA only.
Counts retain every DBI layer and owner; never sum nested layers as operations.
Storage probes are labelled and excluded from product counts. Physical table rows
by category, file/WAL bytes and used/free blocks are read at 0/10/50/100 without
forcing a checkpoint. Reset series record the currently active store at each point.
Commit inventories keep explicit SQL commits and SQL autocommit writes separately.
No fault injection: every boundary states whether public interruption is reachable.
Separate Rprof passes give samples, not additive exclusive phase wall times.
Use ordinary and flat prices; the flat control deliberately has zero fills.

`--mode=check --expected=<csv>` requires cell,repetition,file,mode,build,n,reset,flat,exit_status;
every RDS in the output directory must be listed. Keep defect copies elsewhere.
Mode is clock/reset/counts/profile, independently specified by the manifest.
Untimed records must have only NA clocks. Counts/profile require their regular,
nonempty companion artifacts; counts reconcile every group against raw calls.
`--mode=negative --input=<rds>` retains mutations and the actual refusals.
The companion is invoked serially from the shell: common.R's build/scratch and
completeness helpers are reused; its R guard/supervisor would violate one-own-R.

The frozen workload pins the helper's SHA-256. It reads raw bytes once, refuses
any digest difference, and parses/evaluates those same bytes. WS3_HELPERS may
select a byte-identical copy only. The pin is the digest of the helper's bytes
as this repository checks it out on Windows, with CRLF line endings; from a
checkout with LF files the protocol refuses. A shared-helper merge requires a reviewed pin
update and requalification. Actual held-connection threads/private runtime debug
remain undisclosed. Commit interruption and exclusive phase/transaction/checkpoint
experiments are proposed for deferral; no further observation pass is prepared.
