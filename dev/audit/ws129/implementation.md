# Cut 67 · WS129 · LDG-3454

Implemented on `65ac3a8d` with Cut 62 integrated. The independent Type 1
close review returned `PASS_AFTER_PATCHES`. Maintainer acceptance is pending.

## Changes and files touched

| File | Change |
| --- | --- |
| `R/promotion-context.R:433` | Normalize the run ID as in run info, then resolve one run row using the ID and experiment snapshot ID, including archived rows. Raise `ledgr_run_not_found` before the existing selective audit fetch for an unknown, foreign-snapshot or orphaned ID. |
| `R/promotion-context.R:270`, `R/promotion-context.R:410`, `R/run-store.R:958` | Describe `NULL` as the absence of a stored promotion audit, including both direct runs and promotions whose audit insert failed. |
| `man/ledgr_promotion_context.Rd:19`, `man/ledgr_run_promotion_context.Rd:14`, `man/ledgr_run_info.Rd:16` | Regenerated help for the three affected readers. |
| `inst/design/contracts.md:1185` | Add one sentence to [Promotion Commit And Audit](../../../inst/design/contracts.md#contract-promotion-commit). |
| `NEWS.md:44` | Add the by-ID reader refusal. |
| `tests/testthat/test-promotion-commit-and-audit.R:83` | Add three regression and preservation blocks and extend the existing direct-run and audit-write-failure cases at lines 43–46 and 281–284. |
| `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:14605`, `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:29889` | Record WS129 and LDG-3454 as in progress pending independent review. |
| `dev/audit/ws129/implementation.md`, `dev/audit/ws129/evidence/` | Record the implementation, replay CSVs, test and retry evidence, and their runners. |

The production change adds one filtered run-store query at the reader boundary.
Snapshot identity, run configuration identity, schema and compact audit encoding
are preserved.

## Installed witnesses

R 4.6.1 on Windows with `LEDGR_INTERNAL_DEBUG=1` set before loading ledgr.
Each build used `R CMD INSTALL --preclean --library=$lib $worktree` with
`TMPDIR`, `TEMP` and `TMP` under the cut's scratch directory. The witnesses
ran on the installed baseline before changing production source. From the
repository root, with the selected installed library first in `R_LIBS`, run
`Rscript --vanilla dev/audit/ws129/evidence/topic.R`.

| Witness in `tests/testthat/test-promotion-commit-and-audit.R` | Installed baseline | Installed candidate |
| --- | --- | --- |
| Unknown ID at line 110 | Red. Returned `NULL`. | Green. `ledgr_run_not_found`. |
| Foreign-snapshot ID in the same store at line 111 | Red. Returned the other snapshot's audit. | Green. `ledgr_run_not_found`. |
| Orphan audit row at line 112 | Red. Raised `ledgr_parameter_evidence_invalid`. | Green. `ledgr_run_not_found`. |
| Valid owner and archive at lines 100–105 | Green. Three readers agreed on the promoted audit. The by-ID reader still returned it from the owner's snapshot after archival. | Green. Same assertions passed. |
| Direct and failed audit insert at lines 41–46 and 248–287 | Green. All three readers returned `NULL` for both runs. The failed insert warned with `ledgr_promotion_context_write_failed` and left a readable DONE run with equity 1002. | Green. Same behavior observed. |
| Valid-owner malformed audit at lines 116–138 | Green. All three readers raised `ledgr_invalid_store` for the incompatible version and `ledgr_parameter_evidence_invalid` for the malformed current-version source binding. | Green. Same assertions passed. |
| Selective read at lines 141–157 | Green. With only the run's stored feature-set hash damaged, the by-ID reader returned the original full audit and run info raised `ledgr_invalid_run`. | Green. Same assertions passed. |

Before the close-review patches, the candidate passed all 199 expectations
across 14 blocks with zero warnings or skips. The table points to the current
witnesses. [Installed topic evidence](evidence/topics.txt)

## Planted fault

Temporarily removed the `row <- ledgr_run_store_fetch(...)` assignment and its
`nrow(row) != 1L` refusal from `R/promotion-context.R:436`. With the fault
installed, the test command returned exit 1 and failed exactly the three
newly refused cases now at lines 110–112. The other 196 expectations passed
before the close-review patches.
Restored the original candidate source bytes and installed candidate library.
A fresh run of the same topic then passed all 199 expectations.

```text
R CMD INSTALL --preclean --library=$lib $worktree
Rscript --vanilla dev/audit/ws129/evidence/topic.R
```

[Fault output](evidence/topics.txt)

## Cross-build schema 136 retry

The [retry runner](evidence/retry136.R) adapts the integrated
[Cut 62 runner](../m1/research/retry136.R) and adds an ordinary saved-sweep
promotion and agreement through run info. Run from the repository root with
the baseline library for `create` and the candidate library for `retry`,
using the same new scratch directory for both commands.

```text
Rscript --vanilla dev/audit/ws129/evidence/retry136.R create $retry_dir
Rscript --vanilla dev/audit/ws129/evidence/retry136.R retry $retry_dir
```

For seed `8L` and for `NULL`, the baseline created and closed a schema 136
store. The candidate reopened a verified copy of each. Both promotion types
executed one fold on creation and zero on retry, counted at
`ledgr_fold_envelope()`. All three readers agreed in each build. Exact
cross-build equality covered the full compact audits, first promotion
timestamps, native members and bindings, walk-forward reproduction key, and
the selected native tables for runs, ledger events, audit and parameters.
A changed note raised `ledgr_selection_conflict` on both promotion types.
The late walk-forward input raised `ledgr_invalid_sweep_candidate_input`.
The refusal controls left the compared tables and fold count equal to their
pre-refusal values. [Retry output](evidence/retry136.txt)

## Scope probe replay

Extracted `dev/audit/ws11b/promotion_context/probe.R` and
`dev/audit/ws11b/challenge/promotion-scope.R` from `43d4463b`. Ran the
original probe on both installations and the challenge on a disposable copy
of the original baseline store. The challenge used the selected baseline
library through `R_LIBS` in place of its hard-coded library path. The baseline
challenge reproduced the retained refusals and the selective-read control.
The only differences between the original probe's baseline and candidate
outputs were the three new `ledgr_run_not_found` results.
[Original baseline](evidence/scope-baseline.csv) ·
[Baseline challenge](evidence/scope-challenge-baseline.csv) ·
[Original candidate](evidence/scope-candidate.csv)

## Verification scope

Generated the three affected help pages in one roxygen2 8.1.1 process using
the installed namespace and the `rd` roclet in scratch. Carried over the
three pages and removed the extra trailing blank lines in two of them.
The baseline detected a Windows startup locale warning with the inherited
locale setting. Subsequent Rscript runs used a Windows UTF-8 locale.

`R CMD build --no-build-vignettes $worktree` exited 0 and produced
`ledgr_0.3.0.tar.gz` in scratch. Package check, the full debug suite and debug
comparison were deferred per the implementation brief during shared
qualification. For later revalidation
after Cuts 63–65 and final M1 integration, the starting inventory is
`43d4463b:dev/audit/ws11b/m1_revalidation.md`. Retry equality after the format
transition requires new same-format store pairs.

## Close-review patches

- Finding 1 removed the duplicate `NULL` block and moved its three assertions
  into the existing direct-run and audit-write-failure cases at lines 43–46
  and 281–284 of `tests/testthat/test-promotion-commit-and-audit.R`.
- Finding 2 added “`NULL` alone does not establish a direct run.” to all
  three readers. Roxygen2 8.1.1 regenerated their Rd pages in one process
  using the installed namespace. Trimmed the generated trailing blank line
  in each promotion-context Rd page. [Close review](close_review.md)

Reinstalled with R 4.6.1 using `R CMD INSTALL --preclean` into
`E:/ledgr-tmp/ws129/lib`. The installed topic run exited 0 with 191 passing
expectations across 13 blocks and zero failures, errors, warnings or skips.
Both topic runs used `LEDGR_INTERNAL_DEBUG=1` and `TMPDIR` under
`E:/ledgr-tmp/ws129/tmp`.

Fault A removed the scoped lookup and refusal at `R/promotion-context.R:436`
in a scratch copy. The installed fault run exited 1 with 188 passing
expectations, two assertion failures for the unknown and foreign-snapshot IDs
at lines 110–111, and `ledgr_parameter_evidence_invalid` for the orphan at
line 112. Restored the scratch source byte for byte and removed its separate
fault library.
