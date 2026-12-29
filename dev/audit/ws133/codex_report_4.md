# Codex task 4 report

## Scope and test diff

Applied the maintainer's disposition of 2026-12-29 for Cut 70 LDG-3459
in the first block of the existing test named "borrowed and attached
verification keep canonical order and the actual thread setting".

The setup is unchanged: both connections, two threads, the three hostile
settings, the sha256 macro and all operator shadows remain. The test now:

1. Reads every column of the candidate's snapshot row, expects the public
   seal to refuse with `ledgr_duckdb_setting_unsupported`, reads every column
   again and compares the rows identically. It also checks `CREATED`, a
   missing stored root and the still-missing stored hash-rule marker.
2. Calls `ledgr:::ledgr_snapshot_hash(con, candidate$snapshot_id)` under
   the unchanged hostile setup and expects the baseline root. The existing
   independent `r5_reference_root()` expectation remains.
3. Uses `SET SESSION` to select `ASC`, `NULLS_LAST` and empty collation,
   then expects the public seal to return the baseline root. Both thread
   expectations remain after the seal. Macros, operator shadows and
   instance-wide settings are left in place.

The adjacent comment names Cut 70 LDG-3459 and the dated disposition.
The test name and the entire attached-source block beginning at
`run_path <- tempfile(...)` are unchanged. No assertion was weakened.

## Required runs

Each command was invoked separately, without pipes or environment prefixes,
with internal debug enabled by the existing audit runtime. R processes ran
serially. The alternate DuckDB library was supplied only on the command line;
its path is not stored here.

| DuckDB | Whole topic file | Tests | Failures | Errors | Skips | Exit |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 2.0.1 | snapshot-identity-and-verification | 20 | 0 | 0 | 0 | 0 |
| 2.0.1 | persistence-connections | 14 | 0 | 0 | 0 | 0 |
| 2.0.0 | snapshot-identity-and-verification | 20 | 0 | 0 | 0 | 0 |

Both whole files pass. The unchanged attached-source block ran and passed
on both DuckDB versions.

The three runner summaries, in command order, were:

```text
RESULT tests 20 failed 0 errors 0 skipped 0
RESULT tests 14 failed 0 errors 0 skipped 0
RESULT tests 20 failed 0 errors 0 skipped 0
```

Each process printed the four startup locale warnings reproduced below.

## Final scope check

The test diff is one hunk confined to the first block: 17 added lines and
one removed line. The only other delivered files are the one-off controls
script and this report. Generated `R/cpp11.R` and `src/cpp11.cpp` were
restored using `git checkout --` as instructed. No changes remain under
`R/`, `src/`, `man/`, `inst/` or in `NEWS.md` or `DESCRIPTION`.
No commit, push or Git configuration change was made.

## One-off controls

`seal_test_controls.R` is outside the suite. It uses the same hostile setup,
checks the hash against both the baseline and the independent reference,
and confirms that omitting `SET SESSION` retains the typed seal refusal.
It then replaces only `ledgr_store_settings_refuse` in the loaded namespace
with an invisible no-op. Both new assertions produce actual
`expectation_failure` conditions: the seal no longer refuses and the full
snapshot row changes. The original binding is restored, including on error.

Command: `Rscript dev/audit/ws133/seal_test_controls.R . 2.0.1`.
Exit status: 0. Output follows (trailing spaces omitted):

```text
During startup - Warning messages:
1: Setting LC_COLLATE=C.UTF-8 failed
2: Setting LC_CTYPE=C.UTF-8 failed
3: Setting LC_MONETARY=C.UTF-8 failed
4: Setting LC_TIME=C.UTF-8 failed
duckdb 2.0.1
Hostile settings: DESC NULLS_FIRST NOCASE
Unqualified sha256('x'): wrong
ORDER BY n (no direction): 3, 2, 1
Assertion 3 hash and independent reference equal baseline: 71c21af2ed771045ffd115d6a0b304f1a77ea40b72f4f35f627aa0d770dfe99d
Assertion 4 without SET SESSION: ledgr_duckdb_setting_unsupported
Unmodified refusal leaves every snapshot column identical: TRUE
Refusal disabled; assertion 1: expectation_failure
Expected `ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id)` to throw a error with class <ledgr_duckdb_setting_unsupported>.
Refusal disabled; assertion 2: expectation_failure
Expected `after` to be identical to `before`.
Differences:
actual vs expected
                 status       sealed_at_utc                                                    snapshot_hash start_date   end_date n_bars n_instruments snapshot_hash_rule_version metadata_mask
- actual[1, ]   SEALED  2026-12-29 16:25:50 71c21af2ed771045ffd115d6a0b304f1a77ea40b72f4f35f627aa0d770dfe99d 2020-01-01 2020-01-03      9             3                          6           286
+ expected[1, ] CREATED                  NA NA                                                                       NA         NA     NA            NA                         NA             0

`actual$status`:   "SEALED"
`expected$status`: "CREATED"

`actual$sealed_at_utc`:   "2026-12-29 16:25:50"
`expected$sealed_at_utc`: NA

actual$snapshot_hash vs expected$snapshot_hash
- "71c21af2ed771045ffd115d6a0b304f1a77ea40b72f4f35f627aa0d770dfe99d"
+ NA

`actual$start_date`:   "2020-01-01"
`expected$start_date`: NA

`actual$end_date`:   "2020-01-03"
`expected$end_date`: NA

  `actual$n_bars`:  9
`expected$n_bars`: NA

  `actual$n_instruments`:  3
`expected$n_instruments`: NA

  `actual$snapshot_hash_rule_version`:  6
`expected$snapshot_hash_rule_version`: NA

  `actual$metadata_mask`: 286
`expected$metadata_mask`:   0

Snapshot columns changed: status, sealed_at_utc, snapshot_hash, start_date, end_date, n_bars, n_instruments, snapshot_hash_rule_version, metadata_mask
Status: CREATED -> SEALED
Stored root: NA -> 71c21af2ed771045ffd115d6a0b304f1a77ea40b72f4f35f627aa0d770dfe99d
All one-off controls passed.
```
