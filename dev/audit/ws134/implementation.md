# WS134 implementation: LDG-3461 and LDG-3462 (Cut 71)

Role: record. Branch `fix/ws134-ws13-prep` from `integration/v0.3.0` at
`192d5511`. Uncommitted. Authority: the accepted Cut 71 proposal
(`4696b4f1:dev/release/v0.3.0/cut71_proposal.md`) and its review. LDG-3463 is
not touched. This change creates no transition record and does not change
`expected.json`. No product R code, contracts or planning files changed.

Environment for every witness: Windows 11, R 4.6.1. `LEDGR_INTERNAL_DEBUG=1`,
`TMPDIR`, `TEMP` and `TMP` were set to `E:/ledgr-tmp/ws134/tmp` before R
started (`evidence/run_env.R`). ledgr was installed once from this worktree
with:

```
"C:/Program Files/R/R-4.6.1/bin/x64/R.exe" CMD INSTALL --preclean --library=E:/ledgr-tmp/ws134/lib <home>/ledgr-wt/ws134
```

(run through `evidence/run_env.R`; `* DONE (ledgr)`, exit 0). No witness used
`load_all`.

## Changes by ticket

### LDG-3461: native-record copy coverage without TTR

- `tests/testthat/test-native-run-record.R:55-61`. The copied-run case
  replaces `ledgr_ind_ttr("ATR", "hlc", n = 2, output = "atr")` with a
  TTR-free `ledgr_indicator("typical_price", ...)`. The new indicator reads
  `high`, `low` and `close` and declares
  `required_fields = c("high", "low", "close")` and
  `history_class = "bounded"`. The case stays unconditional. The SMA and
  every assertion are unchanged. That covers the copy, config and checksum
  stability, mocked payload, metric bindings, the
  `list("close", c("high", "low", "close"))` field order and the
  six-way refusal loop. The ID `typical_price` sorts after `sma_2`. The
  `ORDER BY feature_id` read and the `feature_id <> 'sma_2'` updates
  therefore address the same rows as before.
- ATR-specific coverage: I added no new case. The proposal allows existing
  guarded adapter coverage to supply that witness.
  `tests/testthat/test-context-ttr-adapter.R:124-139` starts with
  `skip_if_not_installed("TTR")` and asserts
  `ledgr_ind_ttr("ATR", "hlc", output = "atr", n = 5)$required_fields ==
  c("high", "low", "close")`. That is the only ATR-specific claim the old
  setup carried. Persisting and re-reading the ordered declaration is
  indicator-agnostic, and the unconditional case now witnesses it.

### LDG-3462: terminal fixture

All changes are in `dev/bench/v0_2_2_long_window_regression/terminal_release.R`:

- **Interruption (old line 111).** `:199` uses
  `!is.null(findRestart("ledgr.probe.interrupt"))` instead of
  `getOption()`. At `:264-265`, `withRestarts(tryCatch(retry(), interrupt =
  identity), ledgr.probe.interrupt = identity)` makes the restart available
  around the first attempt only. At `:287`, `restart <-
  capture_result(retry())` retries without the restart under the same ID and
  params. The interrupt pulse, the `FAILED` status, the error message, the
  unavailable completion evidence, the rollback checks and the identity
  checks are unchanged.
- **Removed readers (old lines 140-141).** `:228-229` use
  `summary(bt, what = "valuation")` and `summary(bt, what = "actions")`. The
  captures, warning and normalization are unchanged.
- **Equity `run_id` (old lines 185-190).** At `:293-301`, a new stage records
  `unique(equity$run_id)` on the straight, reopened and resumed arms and
  requires `terminal-straight`, `terminal-straight` and `terminal-resumed`.
  Only after that does `comparable()` drop the one additional column,
  `x$equity$run_id <- NULL` (`:305`). The exact raw straight-versus-reopened
  `stopifnot(identical(raw, again))` is unchanged.
- **Field-level diagnostic report.**
  - **Mechanism.** The report helpers are at `:29-104`. Stage marks run
    through the script, from `report_stage("build_provenance")` at `:108`
    to `report_stage("oracle_comparison")` at `:493`. The script rewrites
    `<out>/terminal_diagnostic.json` at every stage. A stopped run leaves
    its stage `entered` and later stages `unreached`. The early integrity
    refusals (`stopifnot` and `stop`) are kept.
  - **Contents:**
    - the pin blob at start and end;
    - R, the platform and every loaded namespace version;
    - the sealed snapshot ID, hash and status;
    - each arm's native identity;
    - raw column order and types for the ledger, equity, diagnostics and
      outcomes, and the valuation field types. The pin side is marked
      unavailable: expected.json records only normalized outputs;
    - reopen and straight/retry parity, with the differing components;
    - the interrupted-attempt status and rollback row counts;
    - every economic assertion as label to TRUE or FALSE (`check()` at
      `:362`).
  - **Oracle comparison.** In the non-accept branch (`:493-512`), before the
    final `stop`, the script adds:
    - the old and observed `strategy_source_hash` and `config_hash` for
      the four arms;
    - the snapshot root in the pin, in the record and in each arm;
    - the normalized-schema comparison against the pin;
    - the full field-level diff as JSON-pointer paths, also written to
      `<out>/terminal_diff.csv` in `rebaseline.csv`'s path format.
- **Unchanged:** the sealed-snapshot path, the scenarios, the oracle,
  `check_terminal_record.R`, `run_release.R`, the pin and the `--accept`
  branch.
- `dev/bench/v0_2_2_long_window_regression/README.md:71-77` gets one
  paragraph that describes the two new output files.

### LDG-3462: floor runner

In `dev/bench/v0_2_3_install_floor/run_floor_checks.R`:

- `:53-55`: step `2_r_cmd_check` replaces the retired step
  `2_fast_profile_ordinary`. It runs
  `R CMD check --no-manual --no-build-vignettes <tarball>` under the same
  isolated `R_LIBS`, `R_LIBS_USER` and `R_LIBS_SITE`. It runs from `--out`,
  so `ledgr.Rcheck` stays out of the checkout (`:78-80`).
- The `--records=` option and the `run-1-summary.csv` copy into
  `fast_profile_summary.csv` are removed.
- New required `--tarball=` and `--out=` options (`:28-35`). `--out` must be
  fresh. The header records the tarball path, size and SHA-256 (`:68-69`).
  Each step also writes `<out>/<step>.log` (`:98`).
- Unchanged: the step-0 library-path check, the `R CMD INSTALL` step, the
  README cold-start step, the early break after a failure in step 0 or 1,
  `FLOOR_CHECKS_FAIL` and `FLOOR_CHECKS_OK`, and exit status 1.

## Witnesses

### LDG-3461: test file with and without TTR

Script: `evidence/ldg3461_test_file.R`. It sets `.libPaths()`, prints
`requireNamespace("TTR", quietly = TRUE)`, then runs
`testthat::test_file(..., load_package = "installed")` and prints
testthat's per-test result table.

- **TTR not visible.** The library path list is `E:/ledgr-tmp/ws134/lib`,
  then `E:/ledgr-tmp/ws134/lib-nottr`, then R's base library.
  `evidence/make_nottr_lib.R` built `lib-nottr` from 173 directory junctions
  to the user library, excluding TTR and ledgr. That script printed
  `173 junctions; TTR present: FALSE`.

Commands:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws134/evidence/run_env.R dev/audit/ws134/evidence/ldg3461_with_ttr.log Rscript dev/audit/ws134/evidence/ldg3461_test_file.R with <home>/ledgr-wt/ws134
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws134/evidence/run_env.R dev/audit/ws134/evidence/ldg3461_without_ttr.log Rscript dev/audit/ws134/evidence/ldg3461_test_file.R without <home>/ledgr-wt/ws134
```

Observed output (full logs: `evidence/ldg3461_with_ttr.log`,
`evidence/ldg3461_without_ttr.log`):

| | with TTR | without TTR |
| --- | --- | --- |
| `.libPaths()` | `E:/ledgr-tmp/ws134/lib`, user library, R library | `E:/ledgr-tmp/ws134/lib`, `E:/ledgr-tmp/ws134/lib-nottr`, R library |
| `LEDGR_INTERNAL_DEBUG` | 1 | 1 |
| `requireNamespace("TTR", quietly = TRUE)` | TRUE | FALSE |
| ledgr namespace path | `E:/ledgr-tmp/ws134/lib/ledgr` (0.3.0) | `E:/ledgr-tmp/ws134/lib/ledgr` (0.3.0) |
| copied-run case: nb / failed / skipped / error / passed | 28 / 0 / FALSE / FALSE / 28 | 28 / 0 / FALSE / FALSE / 28 |
| envelope case | 22 expectations, 0 failed, not skipped | same |
| result | `LDG3461_COPY_CASE_EXECUTED_AND_PASSED`, exit 0 | `LDG3461_COPY_CASE_EXECUTED_AND_PASSED`, exit 0 |

The witness script exits 1 when the copy case is missing, skipped, errored,
failed or ran no expectation. A skipped copy case therefore cannot pass it.

Still due under LDG-3461 and not done here: the dedicated-branch dispatch of
the minimal CI job, recording its run ID, head SHA and green result. That
step needs a commit and a push, which this brief did not authorize.

Lint: `lintr::lint()` with the project `.lintr` reports 14 `commas_linter`
findings in the test file. All are at the pre-existing lines 25 and 32. None
is in the edited lines. The proposal defers them to the scheduled mechanical
layout cleanup.

### Positive control (LDG-3462)

Script: `evidence/positive_control.R`. It sources the production
`terminal_build.R` and `check_terminal_record.R` and calls `check_terminal()`
on in-memory copies of `expected.json`. Nothing is built or run.

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws134/evidence/run_env.R dev/audit/ws134/evidence/positive_control.log Rscript dev/audit/ws134/evidence/positive_control.R <home>/ledgr-wt/ws134
```

Observed (`evidence/positive_control.log`):

```
pin blob (HEAD): f2563a8c7822d37390eaf62149a9eda002f3ed49
pin blob (working file, before): f2563a8c7822d37390eaf62149a9eda002f3ed49
(a) matching copy: 0 errors
(b) events[[404]] DISPOSITION|T10|NA|1999-01-29T21:00:00Z|778|0 -> DISPOSITION|T10|NA|1999-01-29T21:00:00Z|778|1
(b) changed event positions: 404; all other payload parts identical: TRUE
(b) T10 price mutation: 1 errors: Terminal record differs from its oracle
(a) field-level diff rows: 0
(b) field-level diff rows: 1      path /outputs/events/404, pin ...|778|0, observed ...|778|1
normalized schema identical on (b): TRUE
identity fields table on (b): 8 rows, all equal: TRUE
legacy --accept target: refused: --accept requires the original LDG-3363 pin
pin blob (working file, after): f2563a8c7822d37390eaf62149a9eda002f3ed49
POSITIVE_CONTROL_OK          (exit 0)
```

Outcome (a): zero errors. Outcome (b): exactly the oracle-mismatch message.
The fixture's new diff, taken verbatim from `terminal_release.R`, names only
`/outputs/events/404`. The legacy `--accept` target construction still
refuses on this pin.

### Migrated-fixture smoke test

`terminal_release.R` has no small mode. It hard-codes 504 sessions and 30
instruments and refuses an uncommitted build. `evidence/smoke_migrated_fixture.R`
therefore follows the readiness probe: it builds the probe's scaled data (8
instruments, 60 sessions, the same gap, terminal and freeze pattern), then
evaluates the fixture's own code taken verbatim from `terminal_release.R`:

- the report helpers and the `strategy`, `exp`, `num`, `capture_result` and
  `expected_record` definitions, picked by name;
- every statement from `params <- list(...)` to
  `resumed_identity <- restart$identity` (lines 243-354);
- the `else` branch of the final `if (accept)`.

It skips only the 504-session economic assertions, whose session indices do
not exist at 60 sessions.

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws134/evidence/run_env.R dev/audit/ws134/evidence/smoke_migrated_fixture.log Rscript dev/audit/ws134/evidence/smoke_migrated_fixture.R <home>/ledgr-wt/ws134 E:/ledgr-tmp/ws134/smoke-out-3
```

Observed (`evidence/smoke_migrated_fixture.log`; report files in
`E:/ledgr-tmp/ws134/smoke-out-3/`):

- strategy admission: the migrated strategy is admitted (`ledgr_experiment`);
- interruption: `Interrupt at 1998-02-06T21:00:00Z FAILED Run interrupted
  before completion. No partial output.`; `completion_evidence_available`
  false; rollback rows 0, 0 and 0;
- parity: `Exact reopen and restart: 50 events, 60 equity rows, 692
  diagnostics.`; reopen parity and straight/retry parity both `identical:
  true`;
- equity run IDs: straight and reopened `terminal-straight`, resumed
  `terminal-resumed`;
- raw equity schema: `run_id` character, `ts_utc` POSIXct/POSIXt, `equity`,
  `cash`, `positions_value`, `running_max` and `drawdown` numeric;
- oracle comparison reached: `refused: Terminal record differs from its
  oracle`. `completed` is true, and every stage from `snapshot` to
  `oracle_comparison` is `completed`. The three build stages are `unreached`
  by design, because they need a committed build. The report has the
  identity table for all eight paths, the arm roots (all equal to the
  observed root) and 1231 diff rows. `terminal_diff.csv` has 1231 rows;
- result: `SMOKE_REACHED_ORACLE_COMPARISON`, exit 0.

The scaled data differs from the pin everywhere, so the diff count and the
hash values are smoke artefacts, not diagnostic findings.

### Floor runner

`parse()` succeeds for both edited scripts. Running the runner without its
new required options refuses before doing anything:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/bench/v0_2_3_install_floor/run_floor_checks.R --lib=E:/ledgr-tmp/ws134/lib
Error: --tarball= and --out= are required.     (exit 1)
```

As instructed, I did not run its `R CMD check`.

## Queued commands for the release lead

Both runs need WS134 committed. `<SHA>` is the recorded integration commit
that contains it. Use PowerShell. Parents of output directories must exist
and lie outside the checkout.

### Diagnostic run (one queue slot; do not pass --accept)

```powershell
$sha  = "<SHA>"
$base = "E:/ledgr-tmp/ws134-diag"
$repo = "$base/ledgr"
$out  = "$base/out"
$d    = "$repo/dev/bench/v0_2_2_long_window_regression"
$pin  = "$d/evidence/terminal_release/expected.json"
New-Item -ItemType Directory -Force "$base/tmp"
git clone --no-local <home>/Documents/GitHub/ledgr $repo
git -C $repo checkout --detach $sha
git -C $repo rev-parse HEAD
git -C $repo hash-object $pin                       # pin blob before; expect f2563a8c7822d37390eaf62149a9eda002f3ed49
$env:LEDGR_INTERNAL_DEBUG = "1"
$env:TMPDIR = "$base/tmp"; $env:TEMP = "$base/tmp"; $env:TMP = "$base/tmp"
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" --vanilla "$d/run_release.R" --release terminal "$repo" "$out" *> "$base/run.log"
"exit $LASTEXITCODE" | Tee-Object -Append "$base/run.log"
git -C $repo hash-object $pin                       # pin blob after; must equal the before value
git -C $repo status --porcelain
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" -e "sessionInfo()" *> "$base/environment.log"
```

Keep `$base/run.log`, `$base/environment.log`, `$out/build.log`,
`$out/build.json`, `$out/terminal_release.json` (if produced),
`$out/terminal_diagnostic.json` and `$out/terminal_diff.csv`.

A nonzero exit is expected when the only mismatch is the documented
strategy-driven identity delta. Read `terminal_diagnostic.json`:

- `stages` shows where the run stopped;
- `comparison.identity_fields` holds the eight old and observed values;
- `comparison.differences` and `terminal_diff.csv` hold every other
  difference;
- `assertions`, `reopen_parity` and `straight_retry_parity` hold the
  assertion and parity results.

### Floor witness (repair run: command wiring only; T6 owns qualification)

The M4 floor library (`<home>/ledgr-wt/m4-libs/lib-min`) no longer
exists on this machine. A provisional library must be rebuilt first, with
the manifest kept out of the historical evidence folder:

```powershell
$sha  = "<SHA>"
$base = "E:/ledgr-tmp/ws134-floor"
$repo = "$base/ledgr"
$f    = "$repo/dev/bench/v0_2_3_install_floor"
New-Item -ItemType Directory -Force "$base/build", "$base/libs", "$base/tmp"
git clone --no-local <home>/Documents/GitHub/ledgr $repo
git -C $repo checkout --detach $sha
$env:LEDGR_INTERNAL_DEBUG = "1"
$env:TMPDIR = "$base/tmp"; $env:TEMP = "$base/tmp"; $env:TMP = "$base/tmp"
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" --vanilla "$f/build_library.R" --snapshot=2026-10-24 --lib="$base/libs/lib-min" --root="$repo" --manifest="$base/manifest.csv"
Push-Location "$base/build"
& "C:\Program Files\R\R-4.6.1\bin\x64\R.exe" CMD build --no-build-vignettes --no-manual "$repo"
Pop-Location
Get-FileHash "$base/build/ledgr_*.tar.gz" -Algorithm SHA256
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" --vanilla "$f/run_floor_checks.R" --lib="$base/libs/lib-min" --tarball=(Resolve-Path "$base/build/ledgr_*.tar.gz").Path --out="$base/out" --root="$repo" *> "$base/floor.log"
"exit $LASTEXITCODE" | Tee-Object -Append "$base/floor.log"
```

Pass condition: all four steps exit 0 and `FLOOR_CHECKS_OK`. Keep
`$base/floor.log`, `$base/out/floor_checks.csv`, `floor_checks.log`, the four
`<step>.log` files, `$base/out/ledgr.Rcheck/00check.log`, `$base/manifest.csv`
and `coherence.csv`. The tarball identity, R version and resolved libraries
are in the `floor_checks.log` header and in `0_library_paths.log`. With
G0, pass the G0 tarball as `--tarball`.

## Deviations from the proposal and brief

1. **No new guarded ATR case.** The proposal allows existing guarded adapter
   coverage to supply the witness. `test-context-ttr-adapter.R:124-139`
   covers the ATR hlc declaration. This is a choice the proposal permits,
   not a departure from it.
2. **Floor runner `--out=` and `--tarball=`.** The proposal names a
   `<tarball>` but no argument. The old runner wrote `floor_checks.csv` and
   `floor_checks.log` next to itself, over the historical M4 records. The
   proposal says to retain those records with their original provenance.
   The runner therefore writes to a fresh `--out` and runs the check step
   from there, which keeps `ledgr.Rcheck` out of the checkout. The check
   command itself is exactly as specified.
3. **No small fixture configuration.** The script has none. The smoke test
   runs the fixture's own code, extracted verbatim, on the readiness probe's
   scaled data. It does not run the script end to end. The build-provenance,
   product-tree and loaded-build stages, and the 504-session economic
   assertions, run only in the queued diagnostic run.
4. **README paragraph.** I added one paragraph to the fixture README that
   documents the two new output files. The pass condition and the commands
   are unchanged.
5. **Not done here:** the LDG-3461 CI dispatch, the diagnostic run and the
   floor witness. They need a commit, a push or the machine queue.

## Files

- Edited: `tests/testthat/test-native-run-record.R`,
  `dev/bench/v0_2_2_long_window_regression/terminal_release.R`,
  `dev/bench/v0_2_2_long_window_regression/README.md`,
  `dev/bench/v0_2_3_install_floor/run_floor_checks.R`.
- Evidence: `dev/audit/ws134/evidence/` holds `run_env.R`,
  `make_nottr_lib.R`, `ldg3461_test_file.R`, `ldg3461_with_ttr.log`,
  `ldg3461_without_ttr.log`, `positive_control.R`, `positive_control.log`,
  `smoke_migrated_fixture.R` and `smoke_migrated_fixture.log`.
- Untouched: `expected.json` (blob `f2563a8c...` before and after),
  `rebaseline.csv`, `check_terminal_record.R`, `run_release.R`,
  `terminal_build.R`, `tickets.yml` and every product file under `R/`
  and `src/`.

## Close-review patches

[Close review](close_review.md) returned CHANGES_REQUIRED. As directed,
this section applies findings 4 and 5 exactly as the review specifies.
Findings 1-3 and 6 passed. The finding 3 evidence patch to the diagnostic
bundle was applied by the release lead in the same commit (`dc6c93a4`):
original files bundled, invocation recorded, README wording corrected. The pin,
`expected.json`, `check_terminal()` and LDG-3463 are untouched. Nothing is
committed. Verification used small serial runs only: no fixture run, no
`R CMD check`, no second floor witness.

### Finding 4: diagnostic detector (`terminal_release.R`)

- **`report_diff()`** (`:83-116`):
  - It returns early on `identical()`.
  - It recurses only when both sides are the same container kind, using
    `report_kind()` (`:70-75`): absent, null, object, array or the leaf's R
    type.
  - When the shared keys of two objects are in a different order, it first
    emits a row at the object's own path with both ordered key lists
    (`report_keys()`, `:82`), then walks the children.
  - Leaf values get a kind prefix when the kinds differ, for example
    `integer: 14433` against `character: 14433`. Arrays, objects, null and
    `<absent>` are therefore distinguishable.
  - Same-type values, such as the identity hashes, keep the old path and
    text. If two such values still render the same text, both fall back to
    an exact `deparse(..., control = "digits17")`.
- **`report_shape()`** (`:119-124`) is recursive. It records the container
  kind, the ordered keys (objects) or positions (arrays), and each leaf's
  type and length. The oracle comparison now compares the shapes of
  `terminal_payload(pin)` and `terminal_payload(saved)` (`:531-539`). The
  report key `comparison.payload_schema` holds `identical`, the shape
  differences and the observed shape. It replaces `normalized_schema`.
- **Stage and rollback.** `report_stage("build_provenance")` now comes
  immediately before the initial pin hash (`:138-139`), after
  `terminal_outside()`. In the rollback block (`:309-311`), the decoded
  trace count is assigned to `diagnostic_rows` and reported as
  `rollback_rows = list(diagnostics = diagnostic_rows)`, followed by
  `stopifnot(diagnostic_rows == 0L)`. The three table counts follow as
  before.
- The strict `check_terminal(saved, pin)` is unchanged. One README sentence
  now describes the recursive payload schema. The evidence scripts load
  the two new helpers, and the smoke test prints the new keys.

**Witness:** `evidence/close_review_detector.R`, output in
`evidence/close_review_detector.log`. It reprocesses the retained full-run
record `E:/ledgr-tmp/ws134-diag/out/terminal_release.json` (commit
`f305e6fc`, sha256 `de114344...898c`) with the patched helpers, which it
takes verbatim from the worktree file. For contrast it also runs the
pre-patch helpers from the branch HEAD.

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws134/evidence/run_env.R dev/audit/ws134/evidence/close_review_detector.log Rscript dev/audit/ws134/evidence/close_review_detector.R <home>/ledgr-wt/ws134 E:/ledgr-tmp/ws134-diag/out/terminal_release.json <home>/ledgr-wt/ws134/dev/audit/ws134/diagnostic/terminal_diff.csv
```

| Input | Strict checker | Pre-patch diagnostic | Patched diagnostic |
| --- | --- | --- | --- |
| Real record against the pin | refuses | 25 rows | 25 rows, identical in path, old and new value to the committed `terminal_diff.csv`; payload shape identical to the pin |
| F1: field order reversed in the straight and reopened identities | refuses | 0 rows, shape unchanged | 2 rows at `/native_identities/straight` and `/native_identities/reopened`, each with both ordered key lists; payload shape differs; against the pin, 27 rows (the 25 identity rows plus these 2) |
| F2: first diagnostic count changed from integer to character | refuses | 1 row reading `14433` against `14433`, shape unchanged | 1 row `integer: 14433` against `character: 14433` at `/outputs/diagnostics/decision~1recorded~1decision_recorded`; payload shape differs; against the pin, 26 rows |
| T10 price 0 to 1 at `outputs.events[[404L]]` | refuses with exactly `Terminal record differs from its oracle` | 1 row | the single row `/outputs/events/404` with `...\|778\|0` against `...\|778\|1`; shape unchanged; against the pin, 26 rows (25 plus this one) |

Result: `DETECTOR_PATCH_OK`, exit 0. The strict checker ran each fault
against the unfaulted payload.

Reruns with the patched helpers:

- `evidence/positive_control.log`: `POSITIVE_CONTROL_OK`. The output is
  unchanged: 0 errors on the matching copy, the oracle-mismatch message
  and the single `/outputs/events/404` row on T10, `--accept` still
  refuses, and the pin blob is `f2563a8c` before and after.
- `evidence/smoke_migrated_fixture.log` (scaled data,
  `E:/ledgr-tmp/ws134/smoke-out-4`): `SMOKE_REACHED_ORACLE_COMPARISON`. It
  shows `rollback_rows` `{"diagnostics":0,"ledger_events":0,"equity_curve":0,"run_completion":0}`.
  `comparison.payload_schema` is present; it is not identical here only
  because the scaled data differs from the pin.

### Finding 5: floor runner (`run_floor_checks.R`)

- `:26-29` normalizes `root` exactly as the review gives, with
  `mustWork = TRUE` and before the first `setwd()`.
- `:33` adds `if (dir.exists(tarball)) stop("--tarball= must name a tarball file.")`
  after `normalizePath()` and before `--out` is created.

Witnesses:

- **Relative root.** `evidence/close_review_floor_root.R` (output in
  `evidence/close_review_floor_root.log`) is directory-only. It evaluates
  the `root <-` assignment from HEAD and from the worktree with
  `--root=ws134` read from `<home>/ledgr-wt`, then repeats the
  runner's two `setwd(root)` calls. HEAD gives
  `error: cannot change working directory`. The patched runner gives
  `root = <home>/ledgr-wt/ws134`, and both directory changes land
  in the checkout. Result: `FLOOR_ROOT_OK`.

  ```
  "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws134/evidence/run_env.R dev/audit/ws134/evidence/close_review_floor_root.log Rscript dev/audit/ws134/evidence/close_review_floor_root.R <home>/ledgr-wt/ws134 ws134 <home>/ledgr-wt
  ```

- **Directory as tarball.** The runner with
  `--tarball=E:/ledgr-tmp/ws134/tmp` exits 1 with
  `Error: --tarball= must name a tarball file.`, and
  `E:/ledgr-tmp/ws134/floor-arg-probe` (the `--out`) was not created. No
  step ran.

  ```
  "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/bench/v0_2_3_install_floor/run_floor_checks.R --lib=E:/ledgr-tmp/ws134/lib --tarball=E:/ledgr-tmp/ws134/tmp --out=E:/ledgr-tmp/ws134/floor-arg-probe
  ```

The separate floor witness (`E:/ledgr-tmp/ws134-floor/`) runs the clone's
own copy of the runner at `f305e6fc` and was not touched. It does not
include these two patches. Its step 2, README step and `FLOOR_CHECKS_OK`
are still to be recorded when it finishes, as finding 5 notes.
