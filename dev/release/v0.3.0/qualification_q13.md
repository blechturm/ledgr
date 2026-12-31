# Combined qualification q13 (2026-12-31): WS136 on integration (Cut 72)

Role: record. Release lead. Authorized by the maintainer's forty-third
message. Two runs: the first failed, the second passed.

## Run 1: failed

**Candidate.** `1f6825de9`, the merge of the accepted WS136 (`36e892cf4`) into
`integration/v0.3.0`. Archive SHA-256
`35145bff88a097686ea16e581384a186e645250253d9479efd911c60165ef129`.

| Step | Result |
| --- | --- |
| Build with vignettes, install | exit 0 |
| Debug off against on | DEBUG_COMPARISON_IDENTICAL: 12 workloads, 63 compared outputs |
| README example | passed |
| Linux package check | **Status: ERROR**, 9 failures, 19,555 passed |
| Windows package check | **Status: ERROR**, the same 9 failures, 19,580 passed |
| Whole suite from source | stopped by the release lead; it would have repeated the failures |

**Cause.** Five test lines in `test-persistence-run-discovery.R` and
`test-strategy-outputs.R` still expected output that WS136 had moved or
reworded with the maintainer's approval. The values were right and every
contracted disclosure was present. The review had covered nine topic files, not
these two, and the release lead merged without running the whole suite first.

**Correction.** Seven test lines (`0e2f0fe89`): the lines behind the failures,
and one check in `test-plan-and-result-disclosure.R` that could no longer fail.
No package code changed. An independent reviewer passed the first six lines and
proposed the seventh. The maintainer approved the changed expectations.

## Run 2: passed

**Candidate.** `a919d16d1`, the merge of the correction.

**Archive.** `ledgr_0.3.0.tar.gz`, built with vignettes, SHA-256
`cf390323477608a5b8b2bb266c1e43d57c0a42144ab1ab923f559ed6c46de240`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` with vignettes | 19:11 | exit 0 |
| Install into a fresh library | 19:19 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 19:19 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |
| README example against the installed package | 19:22 | passed |
| Windows `R CMD check --no-manual --no-build-vignettes`, R 4.6.1, debug on | 19:22 | **Status: OK**, no warnings or notes (39.3 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same archive, debug on | 19:22 | **Status: OK**, no warnings or notes (34.8 min) |
| Whole suite from source, debug on, Windows, candidate installed | 20:01 | exit 0, no failures (34.6 min) |

- **One skip in the source run,** by design: the installed-parent regression of
  parallel sweeps runs only inside a package check.
- **The driver exited with code 1** after its last step, because the console
  could not print a character of its own log. Every step had already exited 0.
- **The Linux log lost the first two characters** of the checksum line. The
  other 62 match, and Linux read the same file.
- The checkout was clean before and after. Integration has moved since by
  design records only (`053254c80`).

The two package checks ran side by side. Nothing here is timing evidence. Logs
are under `E:/ledgr-tmp/qual-c72` and `E:/ledgr-tmp/qual-c72b`, outside the
repository.

**What this qualifies.** WS136 and Cut 72 as integrated, and the integration
branch at `a919d16d1`. It is not the qualification of the release candidate.
