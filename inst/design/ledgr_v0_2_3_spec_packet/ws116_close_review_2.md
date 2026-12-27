PASS_WITH_PATCHES

# WS116 second close review (LDG-3433), reviewer track r2b

Type 1. Worktree `C:/Users/maxth/ledgr-wt/c58-t2`, branch `cut58/track2`,
reviewed `git diff bede14a4 f02379e6` (clean tree, HEAD f02379e6). Independent
clean-context Claude reviewer; the implementer's report was not taken as
evidence. Scratch and logs under `E:/ledgr-tmp/c58/r2b/`.

## Findings

**F1. Low. Acceptance line 3, witness "a retry after failure (record
retained ...)".** `tests/testthat/test-context-feature-path.R:512-554` registers
the run and retries it in one session with one TTR version. That makes the
"retained on retry" assertion (`:547`, `identical(... dependency_versions,
versions)`) unable to fail. A planted fault that rewrote the versions record on
retry from the retrying session would write the same values and stay green. The
behaviour is correct today (`R/run-registration.R:154-158` writes provenance
only when `!is_resume`). I confirmed it by running
`dev/audit/cut58/ws116/provider-versions.R make` myself in a fresh process:
registration kept the simulated 999.0.0 and the retry prepared under 0.24.4.
But that check sits outside the suite. Patch: register under a simulated
provider version so that the retained record differs from the retry session.
That also gives the "failed preparation" witness through the real
certification refusal. Replace `:525-537` (from `exp <-` through the
`definition_ids` expectation, including the
`ledgr_history_compute_feature_series` mock) with:

```r
  exp <- path_attempt(snapshot, list(sma, dema))
  run <- function() ledgr::ledgr_run(exp, run_id = "adapters")
  version <- as.character(utils::packageVersion("TTR"))
  installed <- utils::packageVersion
  # Register under a simulated TTR so the retained record differs from the retry.
  testthat::with_mocked_bindings({
    expect_error(run(), class = "ledgr_indicator_provider_version_mismatch")
  }, packageVersion = function(pkg, ...) {
    if (identical(pkg, "TTR")) return(package_version("999.0.0"))
    installed(pkg, ...)
  }, .package = "utils")
  prior <- ledgr::ledgr_run_info(snapshot, "adapters")
  expect_identical(prior$status, "FAILED")
  versions <- prior$dependency_versions
  expect_identical(names(versions$providers), "TTR")
  expect_identical(versions$providers$TTR$version, "999.0.0")
  expect_setequal(versions$providers$TTR$definition_ids, c(sma$id, dema$id))
```

Keep the existing imports block, the `ledgr_run_preparation_unavailable`
expectation and everything after `close(run())` unchanged. The existing
`provider_version == rep(version, 2L)` expectation then also shows that the rows
come from the retry session. I ran this flow against the worktree
(`E:/ledgr-tmp/c58/r2b/scratch/patched_retry_test.R`): 8 expectations, all pass.

**F2. Low, no patch required. Acceptance line 1, "by the same closure test
certification uses".** `ledgr_ttr_attests_provider()` (`R/indicator-ttr.R:344-353`)
copies the parameter guard and the closure comparison from
`ledgr_feature_adapter_ttr_candidates()` (`:1170-1179`). It does not share
them. `ledgr_dependency_versions()` (`R/strategy-provenance.R:45-47`) is also
wired to TTR only (`ledgr_feature_adapters()$TTR$package`), where the base
iterated every adapter. Today the two predicates agree token for token, and
TTR is the only adapter, so the behaviour is correct and the ticket's demand
for an unchanged certification body explains the copy. Risk: a second adapter,
or a later change to the certification closure test, would silently stop
provider recording from matching certification. This is worth noting for
whoever adds the next adapter. It is not a defect in this ticket.

**F3. Info. Rendered vignette output.** `vignettes/reproducibility.md:226-227`
still prints the old flat names (`collapse DBI digest duckdb ledgr R tibble TTR`).
The new record yields `engine ledgr providers R`. The `.qmd` source
(`:198-200`) still runs and its prose still holds. The repository's
render-freshness gate is already open, with refresh routed to WS12
(tickets.yml workstream 84 documentation_checks). There is no new obligation
for this ticket.

**F4. Info. Brief point 1 (FALSE for rows without provider parameters).**
FALSE is right and does not need a design choice. The column answers "did a
provider attest this row". For a native or plain custom row, the answer is
known and is no, so NA would wrongly suggest unknown. The two FALSE cases stay
separable through `provider_version`: unverified provider parameters carry a
recorded `ttr_version`, while rows without provider parameters have
`NA_character_`. The help (`R/run-preparation.R:22-25`) and the contract
(`contracts.md:1953-1958`) state both FALSE cases explicitly. No NEEDS_TYPE_2.

**F5. Info. "ledgr_run_info() and ledgr_run_strategy() show the groups".**
I read this as the returned values. Both carry `dependency_versions` with
`R`, `ledgr`, `engine` and `providers`, documented in `man/ledgr_run_info.Rd`
and `man/ledgr_run_strategy.Rd`. Neither print method showed dependency
versions before or after, and print layout belongs to other Cut 58 tickets. If
the maintainer meant the printed output, that would be a scope question, not
a defect here.

## Brief points

1. Attested vs claimed: providers are recorded only for adapter closures
   (`R/strategy-provenance.R:45-62`). A custom definition with TTR parameters
   gets no provider entry and `provider_attested = FALSE` (test "claim",
   `test-context-feature-path.R:519-523`). FALSE for rows without provider
   parameters is correct (F4).
2. No-load promise: `find.package()`, `packageVersion()` and
   `packageDescription()` replace `requireNamespace()`, so registration
   loads nothing. The diff to `R/indicator-ttr.R` only adds
   `ledgr_ttr_attests_provider()`; the certification body (`:1168-1209`) is
   byte-identical. The attestation helper builds closures through
   `ledgr_ttr_functions()`, which does not evaluate the provider. I reran the
   fresh-process audit myself (make, strategy, and read with a library I built
   without TTR at `E:/ledgr-tmp/c58/r2b/nottr-lib`). TTR was never loaded for
   a run without adapters. A strategy-only requirement was listed under
   strategy requirements with empty providers. The copied store read the
   groups and preparation with TTR absent and its md5 unchanged.
3. Attempt boundary: no runner change was needed or made. The three early
   returns (`R/backtest-runner.R:387-389`, `:394-398`, `:462-467`) come before
   preparation (`:534-545`), and provenance is written only on the first
   registration. Witness: `test-persistence-completion-evidence.R:156-195`.
   With TTR mocked to 999.0.0, the completed return, the committed-fold
   recovery (DONE forced to FAILED with committed evidence) and the INCOMPLETE
   return all succeed, while a fresh ID refuses with
   `ledgr_indicator_provider_version_mismatch` and ends FAILED. The fresh ID
   is the positive control that shows the mock is active. Retention: F1.
4. Schema 136: the constant (`R/experiment-store-schema.R:1`), the marker
   gate test, the typed-binding gate (`test-verification-store-and-codebase-gates.R:10`),
   the open-and-trust loop, the rebuild-error expectation, contracts and NEWS
   are all updated. I checked by script that the golden catalogue changes only
   the version column: all 5,054 rows of `schema-current-golden-rows.csv` and
   all 4 rows of `schema-current-golden.csv` are identical once a leading 135
   becomes 136, and their counts are unchanged. No `135` pin remains in `R/`.
   An actual schema-135 store, made with the base bede14a4 installed at
   `E:/ledgr-tmp/c58/r2b/lib135`, refuses under the candidate with
   `ledgr_store_rebuild_required/ledgr_invalid_store`, cause `older`,
   recorded_version 135. There is no migration or old reader in the diff.
5. Identity and economics: matched runs on base (lib135) and candidate
   (r2b/lib) with fixed inputs: 16 bars, a TTR SMA(3) strategy with 5 fills,
   and a native strategy with 1 fill, both seeded at 41. Run ID, snapshot
   hash, config hash, feature-set hash, strategy source and params hashes,
   and the fills, equity and ledger tables are all `identical()`. Only the
   versions record differs, as intended. Script:
   `E:/ledgr-tmp/c58/r2b/scratch/identity.R`. The full identity matrix stays
   with LDG-3439.

## Per-line witness table

| Acceptance line | Witness | Would a planted fault fail it? |
| --- | --- | --- |
| R and ledgr kept and cross-checked | `test-strategy-provenance.R` "run readers refuse versions that disagree" (both columns, both readers) | yes |
| engine group | `test-strategy-provenance.R:185-195`, compared with `packageVersion` | yes |
| providers by closure test, version and direct imports | `test-context-feature-path.R:525-542`; imports checked against `tools::package_dependencies` | yes |
| unattested never a provider | the "claim" case, `:519-523` | yes |
| no load unless claimed; strategy requirement separate | dev audit `provider-versions.R` make and strategy (fresh process, rerun by me) | yes, outside the suite |
| record retained on retry | `:546-548` and the dev audit | suite: no (F1); audit: yes |
| per-provider definition IDs; `provider_attested` TRUE, including DEMA certified custom | `:534`, `:549-553`; `choices` test `:614-616` | yes |
| `provider_attested` FALSE for unverified parameters | "claim"; `test-persistence-current-format.R:445` | yes |
| fresh attempt refuses on version mismatch; three early returns skip the check | `test-persistence-completion-evidence.R:156-195`; the stale-adapter test `:490-497` | yes |
| failed preparation: provider recorded, preparation unavailable | `:531-544` and the stale-adapter test `:493-497` | yes |
| retry: rows attested, `provider_version` = installed | `:549-553` | yes |
| copy without TTR | dev audit, read mode (rerun by me) | yes, outside the suite |
| help states the boundary; `run_features` gains no version field | `man/ledgr_run_preparation.Rd`; catalogue unchanged | n/a |
| previous schema refuses | marker test `test-persistence-current-format.R:171-174`; actual 135 store (point 4) | yes |
| groups in `ledgr_run_info()` and `ledgr_run_strategy()` | `:547-548`; `test-strategy-provenance.R:185-186` | yes (F5) |
| identity and economics unchanged | point 5 (my run); LDG-3439 later | yes |

Scope: no new dependency, cache, execution branch, alias, migration or
compatibility path. Changes stay within the ticket: versions record, reader
column, schema pins, help, contracts and NEWS. The NEWS rewording of older
"schema 135" bullets keeps them true for the release. Test titles state rules,
the tests sit in existing topic files, mocks only provoke failures, and no
expectation was weakened (the old flat `$TTR` expectation is replaced by the
grouped one). No condition-reference or index entry is owned by this ticket.

## Seven shapes (result-reader change in `ledgr_run_preparation()`, `R/run-preparation.R:51-117`)

1. One-row frame per element: none. Columns are built once and the tibble is
   constructed once.
2. Full-table subset inside a loop over IDs: none. Attestation is one `%in%`
   over `feature_id`.
3. Per-element parsing or formatting: none. `lapply(versions$providers, ...)`
   iterates adapter packages (at most the adapter count), not a growing
   collection.
4. Per-row JSON on repetitive strings: none. One typed versions record is
   read per call, through a LEFT JOIN in the existing header query.
5. Work computed and discarded: the versions record is read only when
   definitions exist, and its result is used. No recomputation.
6. Quadratic validators: none.
7. Scalar writes into an environment-held vector: none.

Registration (`ledgr_dependency_versions()`) is not on a listed path. It runs
one `vapply` over the run's definitions and reads no DESCRIPTION for a run
without attested providers.

## Test results

- Whole suite, debug on, run from a `git archive f02379e6` source copy at
  `E:/ledgr-tmp/c58/r2b/src` with the commit installed into
  `E:/ledgr-tmp/c58/r2b/lib`:
  `SUITE files=85 tests=15556 failed=0 errors=0 skipped=1 warnings=0`.
  The one skip is the designed installed-parent regression
  (`test-event-staging-and-parallel-sweeps.R:188`), which runs only under
  R CMD check. Log: `E:/ledgr-tmp/c58/r2b/logs/suite-20261227-182134.log`.
  The topic files for the changed areas ran inside this run, all passing:
  context-feature-path, persistence-completion-evidence,
  persistence-current-format, strategy-provenance, snapshot-open-and-trust
  and verification-store-and-codebase-gates.
- Fresh-process audit `dev/audit/cut58/ws116/provider-versions.R`, rerun by
  me in make, strategy and read (no-TTR library) modes: all assertions held.
- Base against candidate identity and economics, and the actual schema-135
  refusal: `E:/ledgr-tmp/c58/r2b/scratch/identity.R` (point 5, point 4).
- Golden-catalogue check: `E:/ledgr-tmp/c58/r2b/scratch/golden_check.R`.
- F1 patch flow against the worktree:
  `E:/ledgr-tmp/c58/r2b/scratch/patched_retry_test.R`, 8 expectations, all
  pass.
