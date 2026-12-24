# Cut 53 verification · WS95 · 2026-12-22

Windows x64, R 4.6.1, TTR 0.24.4, DuckDB 2.0.1. Synthetic data, one
runtime. [Source hashes](provenance.csv) describe the installed WS94
candidate used for the comparisons. WS95 changed its help comments only
in package R files. The tarball build includes the revised documentation.
Use [verify.R](verify.R) with no arguments to audit the retained records.

## What changed in the oracle

[WS91](../ldg3386/COMMANDS.md) keeps the historical comparison and original
prices. Against its full-price base, `check.R --pair=current` still exits 1.
[Delta](delta.csv) gives every differing family, case and component, with
base, WS92, independent expectation, observed result and cause. They account
for 319 of 12,051 rows. The remaining 11,732 match byte for byte by key.
There are still 694 cases and 47 refusals.

- **Native** covers 165 changes, exactly the [WS92 scalar-backed delta](../ldg3387/delta.csv).
  Strict means account for the added RSI calls. EMA rounding changed
  values, projections, reads and history. Both precomputes reflect native
  calculations and identity. [WS92](../ldg3387/README.md) records the
  full-vector window comparisons and individual route counts.
- **Segment** covers 207 additional changes, 55 overlapping native keys.
  [Reference](reference.R) applies the 14 specified class changes to
  the WS92 catalogue in a disposable process. The original implementation
  then supplies the segment calculations, input policy, counts and probe
  ordering. It never reads candidate output. The two hostile carry cases
  account for all 26 changes each to calculation counts and causality,
  four hand-off counts, 24 planes and 22 missingness digests. A restart
  changes the eligible cells, which changes the samples. Values, projections
  and reads follow. Both parameterized BBands panel read digests change
  only in the three bounded-window input disclosures, verified separately
  by [cutoffs.R](cutoffs.R). The declared precompute also binds class.
  Of 32 changed provider routes, 26 are on those hostile cases. Six
  catalogue routes on the two panels and empty fixture reflect the
  separate SMA ATR call group. See the cache controls below.
- **Location** covers two `panel_carry5` custom OHLC refusal digests.
  Direct Garman-Klass volatility supplies the offending row on each start.
  The new message adds instrument and UTC time. Refusal classes agree.
- The [385 count rows](counts.csv) include exactly four changes. In both
  hostile carry cases, at each day's own knowledge cutoff, TTR SMA(3) is
  valid on AAA days 3, 4, 5 and 10 (formerly six cells), and CCC days 3
  and 10 (formerly three). The late facts leave earlier decisions intact.
  [cutoffs.R](cutoffs.R) checked these dates individually. Native SMA
  retains the old counts. An injected count error still fails.
- [Observations](observations.csv), the independent reference and a second
  full candidate run had identical local SHA-256 before checkout conversion,
  `0992bf7cece8c61f37fa8cc841e49808444c0ae25f327aef6eeaac35aa4e987d`.
  `--pair=cut53` adjusts only the 57 structural route keys after checking
  their prior values. All observation comparisons remain exact. The 52
  historical declared cases also matched the pin's scalar twins.
  [Fault results](faults.csv) distinguish all eight applicable injected
  faults, three missing inputs, two lost field observations and shared
  observer loss. Five retired direct-path faults have no target. The
  runner still emits the historical provider warnings.

## Forms, decisions and stored evidence

[Before](oldforms.csv) and [after](forms.csv) cover 54 aliased definitions
on each clock. [forms.R](forms.R) compares the actual registration config,
stored hash, every strategy value, concrete ID and alias. It reads the
candidate's prepared record. Snapshot hashes agree. [segments.R](segments.R)
compares the [old](base-gap.csv) and [new](candidate-gap.csv) calculations
on inactive rows 40–42 to direct calls on independently selected spans.

| Forms | Disposition and control |
| --- | --- |
| SMA, runMean, CCI, CMF, MFI, default BBands (4), SMA MACD (3), SMA RSI, SMA ATR `atr` | Eligible segment. Restart at 43 and warm up again. Exact bar-native values, fingerprints, set and config hashes unchanged. All three identities change on declared sessions. |
| WMA(1) | Same identity split. Ready at 43, ordinary NA there, first valid at 44. |
| WMA(2) and WMA(10) | Bounded. No identity or gap change. Periods 2–5 also checked against isolated windows. |
| ATR `tr`, `trueHigh` and `trueLow` in either variant, ROC, momentum, aroon, DonchianChannel | Bounded. Previous close, fixed endpoints or window extrema. |
| runSD, runVar, runMAD | Bounded on empirical isolated-window evidence, as for WMA from two. |
| EMA variants, default RSI and MACD, EMA BBands and CCI, default ATR `atr` | Retain provider series. All 33 unchanged rows per clock retain values and identity. |
| Reversed MACD (3 outputs × 2 smoothings) | 20 to 34 rows, both clocks. All three hashes change. Old `macd` selection failed on each smoothing and clock. All six now complete on both clocks. |
| Native SMA, EMA, RSI, returns, custom EMA lookalike | [Alias control](aliases.csv) against [base](../ldg3387/base.csv). Only the first three change both fingerprints and config, on both clocks. |

[Screen](screen.csv) has 694 complete comparisons over 109 IDs, including
ordinary calls, one minimum period at a time and the WMA boundary. All
shared prefixes and adapter outputs agree. All 264 bounded comparisons
also agree after alteration, deletion and isolation. No provider error
was skipped in this run. The [21 earlier short failures](../ldg3388/short.txt)
remain recorded. Ineligible shortened MACD calls are outside the corrected
width. The [adapter tests](../../../../tests/testthat/test-context-ttr-adapter.R)
also check early rows, raw NA versus NaN, gaps, carried inputs, recovery,
output carry and bundles. WMA(1) is additional to the 694 historical
parity cases and covered by the screen, segments, paths and package tests.

[Paths](paths.csv) covers 42 sealed histories and 2,598 cells. [paths.R](paths.R)
uses isolated native scalar windows or direct TTR calls. After verified
reopening it checks each pulse's value and target in a run, fresh sweep
and validated reuse, explicit precompute values and segment bounds, long
history readiness and validity, exact run fills, one closed trade per
buy/sell pair, repeated DONE with no strategy entry and stored run and
sweep reads after a second reopen. Seed 37 traded on this runtime. Both
RSI spreads straddled 50. WMA deletion changed validity. CMF, MFI, SMA
and reversed MACD produced different decisions within their pairs.
Provider residuals and fill counts are observations, never portable pins.

[Identity record](identities.csv) compared with the historical emitted pin
exits 1 for exactly 17 of 134 entries. [emitted.R](emitted.R) applies only
the [12 reviewed native changes](../ldg3387/emitted.csv) and derives
the active fingerprint and declarations for SMA ATR and MFI and the active
fingerprint for parameterized SMA from WS92. The resulting check passes.
All five edits to that check fail. The same-engine stored identity check
and all identity controls passed. [Binding proof](census_proof.csv) covers
163 engine helpers and 166 exclusions. The rebuild assertion passed.

- [Returns](returns.csv) against the [unchanged inputs](../ldg3386/returns.csv)
  matches every column except engine (16dd14da to 9f37ab94). Fresh seals
  and reused results agree, with 30 and 24 strategy entries. Both old
  payloads refuse with `ledgr_precomputed_engine_mismatch`. Changing only
  period to two gives `ledgr_precomputed_feature_mismatch`. Both enter
  strategy zero times. Separately, the actual closed 131 file refused
  with `ledgr_store_rebuild_required` and retained its SHA-256.
- Version-only substitution in each config changes identity. N1's
  [stale-version cases](../../../../tests/testthat/test-context-feature-path.R)
  are separate from cache checks. Concrete declared admission creates
  no run. Fresh durable preparation records FAILED before strategy or
  opening events. The [WS93 saved-definition checks](../ldg3388/README.md)
  passed again, including conflicting definitions and absent TTR.
- **WS11 and WS12** use [the portable copy evidence](../ldg3392/README.md).
  Read kind, class, required fields and carry from `run_features` by run
  and concrete feature ID. Join the stored definition for arguments,
  output, period, readiness and resolution version. Registration versions
  come from provenance. Provider claims in custom params are unverified.
  Preparation establishes neither which feature a strategy consulted
  nor why it traded. Read without TTR, strategy or reclassification.
  [Dated examples](../../../../vignettes/ttr-indicators.qmd) teach the
  numerical consequences. WS13 owns second-runtime and real-data evidence.

## Diagnostic costs

[Raw trials](cost.csv) follow the [baseline protocol](../../../../inst/design/ledgr_v0_2_3_spec_packet/cut53_baseline.md#diagnostic-costs).
Each row below is one fresh process per arm, alternating first arm between
rows. Median elapsed seconds and maximum R heap high-water estimate in
MiB over three calls after warmup. Each pair reads base to candidate.

| Clock and input | Prepare s | Prepare MiB | Run s | Run MiB |
| --- | --- | --- | --- | --- |
| Bar-native ordinary | 0.29 → 0.27 | 128.57 → 130.78 | 0.61 → 0.59 | 126.48 → 131.71 |
| Sessions ordinary | 0.36 → 0.31 | 133.55 → 135.84 | 0.63 → 0.66 | 135.42 → 137.94 |
| Bar-native flat | 0.23 → 0.27 | 122.94 → 122.90 | 0.50 → 0.57 | 120.43 → 125.70 |
| Sessions flat | 0.27 → 0.28 | 129.57 → 132.02 | 0.58 → 0.56 | 128.87 → 133.25 |
| Sessions gaps | 0.30 → 0.33 | 134.24 → 136.49 | 0.77 → 0.78 | 129.52 → 132.46 |

Both bar-native gap attempts refused at rectangular coverage. Every
successful timed run returned 480 equity rows. The package build was
active. These short observations establish neither a speed claim nor a
confirmed regression. Native EMA now follows scalar operation order,
and a run writes the prepared record once. [Base](base-groups.csv) and
[candidate](candidate-groups.csv) raw calls after certification show
SMA ATR splitting from one to two groups because `atr` now restarts.
Default ATR and both BBands keep two, SMA MACD one. Repeated reads add
zero calls. Shifting the start repeats the original counts. Separate
caches agree. These observations do not apportion elapsed time to each change. WS3 should remeasure flat and fragmented workloads. WS9 should check
the higher run peaks including native and worker memory, excluded here.

## Integrated checks

R CMD build succeeded. R CMD check with `--no-manual --no-build-vignettes`
returned OK. Examples and vignette code ran. The installed suite with
`LEDGR_INTERNAL_DEBUG=1` passed 13,030 checks with zero failures, warnings
or skips. Debug off versus on matched 57 outputs across 12 workloads.
An earlier source run lacked an installed child library and saw a worker
build mismatch during edits. With the candidate library the four affected
topics passed 1,389 checks with one installed-only skip. The installed
suite exercised that case. The final prose distinguishing resolution from
registration was added after the build and rendered separately with Quarto
against the checked installation.

The report-only governance scan on the working manifest found 1,667
findings across 673 sources. Reconciliation removed all six ticket
evidence findings. The rerun retained 1,661 repository findings, including
earlier RFC metadata. The separate review record and final ticket text
are covered by the focused link, header, mapping, state and evidence
checks. No historical RFC or governance baseline was rewritten.

## Reproduction

Use fresh `Rscript --vanilla` processes and the libraries in the
[WS91 instructions](../ldg3386/COMMANDS.md), [WS92 build](../ldg3387/README.md)
and [WS94 build](../ldg3392/README.md). F denotes dev/feature_parity, E this
directory, S fresh scratch, R the source root, C the installed candidate.
Use one OMP and OpenBLAS thread. Keep debug off for the parity harness,
identity, rebuild, census and cost, on for the other checks.

1. Run F/runner.R with `--arm=candidate --lib=C --out=S/full --debug=0`,
   repeat in S/repeat and run each applicable fault in S/faults/NAME
   with `--fault=NAME`. For S/ref copy runner.R and corpus.R to scratch.
   Insert `source("E/reference.R", local = TRUE)` immediately before the
   calculated-count matrix comment. Use the WS92 library and arm reference.
2. Run F/check.R with `--pair=cut53 --pin=S/ref --candidate=S/full` and
   again with S/repeat. Run `E/verify.R S/full S/ref`. Use F/faults.R with
   `--cut53=S --lib=C --pin=S/ref --scratch=S/observer --evidence=S/results`.
   Use F/counts.R with `--lib=C --cut=53 --out=S/counts` then a fresh
   directory and `--fault=count`. Repeat the WS91 scalar twin, census,
   rebuild, same-engine and identity controls with C and prefix 9f37ab94.
   Run `E/emitted.R F S/predicted` with WS92, then its copied controls on
   the candidate identity record. Run F/returns_reuse.R with
   `--lib=C --old=F/evidence/ldg3386 --out=S/returns`.
3. Put the decompressed WS91 store at S/legacy.duckdb. Run `E/paths.R R S`,
   `E/forms.R R S/oldforms.csv` on base then `E/forms.R R S/forms.csv S/oldforms.csv`
   on C. Run `E/segments.R R ARM S` with base then candidate. Run
   `E/cutoffs.R F S ARM` with WS92 then candidate. Repeat WS93's screen
   on C with its engine prefix changed to 9f37ab94 in a scratch copy.
   Assert `identical(def$history_class == "bounded", keep)` before the
   fixture loop. Check the log for errors as well as the CSV.
4. Set ROOT to R and R_LIBS to the selected library. Run `E/cost.R CLOCK SHAPE`
   with native and sessions, each ordinary, flat and gaps. Use the package
   build and check commands in [AGENTS.md](../../../../AGENTS.md).
