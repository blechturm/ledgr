# Combined qualifications q5 and q6 (2026-12-29): one failure

Role: record. Release lead. **Neither run qualifies anything yet.**

Both runs fail one existing test, on Windows and on Linux, and pass
everything else. The failure is the first execution of Cut 70 against the
whole suite.

## The failure

`tests/testthat/test-snapshot-identity-and-verification.R:702-724`,
"borrowed and attached verification keep canonical order and the actual
thread setting" (from Cut 57). On a caller's connection it sets
`default_order = 'DESC'`, `default_null_order = 'NULLS_FIRST'` and
`default_collation = 'NOCASE'`, shadows `sha256` with a macro, and expects
`ledgr_snapshot_seal(con, id)` to return the baseline root. Cut 70 refuses
at the store gate with `ledgr_duckdb_setting_unsupported`. The error ends
the test, so its remaining expectations and its second block do not run.

Cut 70's own topic runs and its close review did not include this file.
WS3/WS9's analysis: the Cut 57 contract promises that the snapshot hash is
immune to caller settings, not that the public seal succeeds under them,
and Cut 70's accepted design refuses a supplied connection with unsafe
settings before any effect. Changing the existing test needs the
maintainer's disposition; it is with him.

## q5

Candidate `candidate/v0.3.0-q5` at `ec547564`: the q4 candidate plus Cut 70
at `9011e79d` and WS135 at `1bb5565c`. Tarball SHA-256
`b4e7bca71b69e753e7716249674295e7587835795c766213d868a2c4908110f9`.

| Step | Started | Result |
| --- | --- | --- |
| Build | 15:35 | exit 0 |
| Windows check, whole suite, debug on | 15:45 | 1 ERROR: 17,915 pass, 1 fail |
| Debug comparison | 16:27 | exit 0 |
| WSL check | 16:30 | 1 ERROR: 17,890 pass, 1 fail |

## q6

Candidate: the Cut 64 baseline `baseline/cut64-v0.3.0` at `d9bb1705`
(integration `8a23c32d`, WS123, Cut 70 with its close-review patches, WS135
at `1bb5565c`). Tarball SHA-256
`2add7b290f4cf28ec8dc7f5f3447d36ccd60385c3da801abf83d671d63aa1adc`.

| Step | Started | Result |
| --- | --- | --- |
| Build | 16:02 | exit 0 |
| Windows check, whole suite, debug on | 16:12 | 1 ERROR: 17,918 pass, 1 fail |
| WSL check, started beside the Windows check | 16:12 | 1 ERROR: 17,893 pass, 1 fail |
| Debug comparison | 16:55 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |

**Parallel checks within one job (trial).** The WSL check ran beside the
Windows check of the same job, while q5 was also running. The whole run
took 55 minutes (16:02 to 16:57): Windows check 42.7 minutes, WSL check
36.4 minutes. Both checks reported the same single failure, so attribution
stayed clear. The driver becomes standard after its first fully clean run.

Logs are under `E:/ledgr-tmp/q5` and `E:/ledgr-tmp/q6`, outside the
repository.
