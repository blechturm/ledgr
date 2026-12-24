# WS91 · LDG-3386 · Before the indicator changes

The comparison inputs are synthetic. Product commits are `d5b3a151` (pin)
and `24299fa7` (base). Windows x64, R 4.6.1, TTR 0.24.4, DuckDB 2.0.1,
DBI 1.3.0, digest 0.6.39, debug off, one OpenBLAS and OMP thread.
See [the earlier measurements](../../../../inst/design/ledgr_v0_2_3_spec_packet/cut53_baseline.md)
for the warning inventory and the reason for the input control. The corpus
still emits warnings. This evidence makes no timing or memory claim.

## What to compare

| Arms | Result |
| --- | --- |
| Original observer at the pin vs new observer there, no declarations | Identical bytes, 694 cases, 11,791 rows, 99 refusing |
| Pin vs full base, historical declarations | Expected exit 1. Per clock five history, one precompute and three refusal digests differ. No other signals |
| Pin vs matched base, historical declarations | Pass. Only incoming open, high, low and close of the two end-to-end fixtures use eight decimals. All 52 declared cases also match the scalar twins |
| Full base vs independent full repeat | Identical bytes, 694 cases, 12,051 rows, 47 refusing. Passing the matched arm here refuses with exit 2 |

`observations.csv` and `provenance.csv` are the full base. Absolute repository
prefixes in provenance and fault metadata are shown as `<repo>`. The current
checker takes 208 structural keys for 52 cases from the frozen declarations.
Only 52 refusal classes and 48 routes change in the historical structure.
It then compares all cases without exceptions under the existing component
rules. No calculations, histories or digests are replaced. Keep and assess
any later intentional differences by case and component.

Local SHA-256 of runner output before any checkout newline conversion

```text
e20cb6d62c6e2841a10227c2859b7566ce6e29a2b94644b802e86303a41aa4c9  original and recovered pin
17d77119653d05b0fc8f833575776d4a1b6f725f59fd29375093644c2bb242f8  matched base
e68ead5bffbadcb0e28c09777e4e4e2bd8670028e79ce4d040346f9652902b2b  full base and repeat
```

## Reproduction

Use fresh `Rscript --vanilla` processes. Paths below are placeholders.
`F` is dev/feature_parity, `E` this directory, `S` new scratch space,
`P` and `B` separate libraries from [install_arm.R](../../install_arm.R)
at the pin and base. Use the runner and corpus **from 24299fa7** to
produce `S/original` on P. Use the WS91 harness for everything else.
Set R_LIBS to the arm's library, LEDGR_INTERNAL_DEBUG=0, OMP_NUM_THREADS=1
and OPENBLAS_NUM_THREADS=1. Each line starts with a script relative to F.

```text
runner.R --arm=pin --lib=P --out=S/pin --debug=0
runner.R --arm=matched --lib=B --out=S/matched --debug=0 --prices=legacy8
runner.R --arm=full --lib=B --out=S/full --debug=0
runner.R --arm=repeat --lib=B --out=S/repeat --debug=0
check.R --pin=S/original --candidate=S/pin --declared=none
check.R --pin=S/pin --candidate=S/full
check.R --pin=S/pin --candidate=S/matched
check.R --pair=current --pin=E --candidate=S/repeat
check.R --pair=current --pin=S/full --candidate=S/matched
evidence/ldg3386/current_controls.R
evidence/ldg3386/current_controls.R S/pin S/matched
evidence/ldg3386/refusals.R
faults.R --lib=B --pin=S/pin --declared=F/declared_expected.csv --prices=legacy8 --scratch=S/fault-work --evidence=S/faults
declared_controls.R --pin=S/pin --candidate=S/matched --scratch=S/decl-work --evidence=S/decl
declared_semantics.R --arm=pin_fn_twin --lib=P --out=S/sem
declared_semantics.R --arm=candidate --lib=B --out=S/sem
declared_semantics.R --compare --out=S/sem
census.R --lib=B --out=S/census --census=F/census.csv
counts.R --lib=B --out=S/counts
counts.R --lib=B --out=S/bad-counts --fault=count
rebuild_coverage.R --lib=B --out=S/rebuild
evidence/ldg3333/rebuild_assert37.R S/rebuild.log
```

Capture the rebuild command's stdout in S/rebuild.log. Changing each
`rebuild calls 1` to `rebuild calls 2` in a copy fails the assertion.
The deliberate count fault also fails. See [checks.txt](checks.txt),
[faults.csv](faults.csv) and [declared_controls.csv](declared_controls.csv).
The five direct-path faults are inapplicable on this build. The separate
refusal probe checks each operation's entries and reads every table before
and after sweep and precompute. A failed run writes its status, with no
events or equity. The census walk and replacement proof are retained here.

## Identity and reuse

```text
identity.R --lib=B --out=S/save --save-store=1
identity.R --lib=B --out=S/reuse --old=S/save
identity_check.R --base=S/save --candidate=S/reuse --mode=unchanged-engine --engine-prefix=16dd14da
identity_controls.R --base=S/save --candidate=S/reuse --scratch=S/id-controls --engine-prefix=16dd14da
emitted_pin.R --record=S/save
emitted_pin_controls.R --record=S/save --scratch=S/emitted-controls
returns_reuse.R --lib=B --out=S/returns
```

`identities.csv` and `precompute.rds` are from S/save. The latter includes
SMA, RSI and ATR. For the version-only control copy corpus.R, identity.R
and returns_reuse.R to scratch. In both driver copies, immediately after
`ns <- asNamespace("ledgr")`, insert the following in that process only.

```r
orig <- ns$ledgr_feature_engine_version
assignInNamespace("ledgr_feature_engine_version",
                  function() digest::digest(orig(), algo = "sha256"), ns = "ledgr")
```

Run the copied identity driver with `--old=S/save --out=S/changed --lib=B`.
Run the two identity checks with candidate S/changed, a fresh scratch
directory for controls, `--mode=changed-engine` and no prefix. Run the
copied returns driver with `--old=E --out=S/version-only --lib=B`.
This tests an engine change **within format 131**. It cannot establish
the real cross-cut outcome.

## WS95 hand-off

- Use the unchanged [returns driver](../../returns_reuse.R) on the new
  library with `--old=E` and a new output directory. It seals fresh full
  price fixtures on both clocks with `ledgr_ind_returns(1L)` and
  `ledgr_grid_named(a = list(strategy = list(q = 1)))`. [returns.csv](returns.csv)
  records the ranges, policy, universe, clock, grid label and hashes.
  Check payloads and sweeps on matching fresh seals first. The saved
  returns inputs must still agree before testing the engine refusal.
  Changing only the period to 2 on the same engine tests the separate
  feature refusal. Both refusals require zero strategy entries.
- Gzip-decompress `store131.duckdb.gz` into a fresh private copy. The ID
  is `saved_sweep:snapshot_id` in identities.csv, run `identity`, sweep
  `identity_sweep`. On B the decompressed bytes passed the store version
  check and the identity reader reopened both. For that check put the
  copy at S/old/db/bar_native.duckdb alongside S/old/identities.csv and
  S/old/precompute.rds, and use `identity.R --old=S/old`. Test the new
  format's refusal separately. Never use the old store to exercise cache
  validation or require every old identity to agree across the cut.

```text
4db1b2abc772d8445643034e856ae8a485f80c3abdf4736acb0f4761e37a0bc2  decompressed store
70566fc00ddbcfa068761866ef51919a23014f84706989a43729f184a07bf8c4  precompute.rds
ebaf95912ff44e4dae9dc980392857606d5aeadf5a4519282bbffcf853146f56  bar_native.rds
592280d5428aba54572bd3c3efcc0af74f5dd040a2fc56a764c2d165e54dba0d  declared_sessions.rds
```
