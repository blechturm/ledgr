# WS123 · Verified reopening and missing external locators

Role: record
Status: draft
Authority: Technical evidence awaiting qualification and formal closure.
[Cut 61](../cut61.md), [review](../../../../inst/design/ledgr_v0_2_3_spec_packet/cut_review_61.md),
[registered amendment](https://github.com/blechturm/ledgr/commit/7e4f1d81),
[recovery decision](../../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md).

## Installed comparisons

Base 53b96529 includes formally closed WS122. It matched the qualified
8237bf58 installation across package inputs. LDG-3444 at 1305acea,
LDG-3464 at cc97ced8. Windows 11 x64, R 4.6.1 UCRT, ledgr 0.3.0,
DuckDB 2.0.1, DBI 1.3.0, testthat 3.3.2. Installed R functions checked
against each source with [verify](../common.R). Use fresh processes from
the checkout, the isolated library first in R_LIBS and LEDGR_INTERNAL_DEBUG
set before loading. All probes use disposable stores.

For the first two historical scripts follow the [Cut 58 substitution](../integration.md)
in temporary copies. Replace ledgr_run_completion(x) with
summary(x, what = "completion") for the same handle. Debug off.

```
Rscript --vanilla TEMP/probe.R --require-reopen
Rscript --vanilla TEMP/reopen.R --ordinary --require-reopen
Rscript --vanilla dev/audit/m1/reopen/retry.R --inject --require-preservation
Rscript --vanilla dev/audit/m1/reopen/later.R --require-preservation
Rscript --vanilla dev/audit/m1/reopen/clock.R
Rscript --vanilla dev/audit/m1/reopen/split.R
Rscript --vanilla dev/audit/m1/reopen/missing-locator.R ALIASED_PARENT
```

| Witness | Observation |
|---|---|
| [P1](probe.R) | Baseline rejected both valid bar copies with zero and two valuations. Declared controls passed. LDG-3444 opened all four with exact evidence. Missing equity, inconsistent bounds or status and absent stop refused. Four interrupted publications recovered without replay. |
| [P3](../reopen.R) | Baseline repeated the rotation but rejected reopening. LDG-3444 matched live completion on both. The new intraday topic failed on the baseline after two valuations. On the repair, shifting the first equity timestamp by one second still refused without repair. |
| [Retry](retry.R) and [later refusal](later.R) | Baseline WS122 protected PARTIAL but could not reopen the same bar test. LDG-3444 rescored the original DONE and PARTIAL tests without execution. Four refusals preserved prior publication. Restart returned 36 scores, final append rolled back, second refusal preserved all 18 test scores and the native grid. |
| [Clock](clock.R) | Prepared and stored calendars identical for intraday bars and declared sessions with a missing observation and pre-window mark. Both valued three pulses. The next open extended only execution. Reconstruction agreed. |
| [Split P3 and declared P2](split.R) | Copied positions and cash agreed with the two valued pulses. Repeat, open and recovery agreed. A missing external file refused even on a split intraday continuation. Restoration recovered the same result. |
| [Missing locator](missing-locator.R) | Use an existing Windows parent with a distinct short spelling. The probe plants only the missing locator in its private run header. Before LDG-3464 a short parent gave a binding mismatch and mixed spellings an invalid config. All four matching pairs now give ledgr_snapshot_source_unavailable. A different leaf still conflicts. Mismatched declarations refuse. Read-only reconstruction and conflict leave rows identical. Only a matching unfinished live retry records FAILED. |

This last fixture keeps all stores on E:, which lacked short aliases.
It cannot establish the full existing-to-missing-to-restored alias sequence.
Keep [the original path controls](windows-source.md) and dedicated Windows
CI as separate obligations. Neither of the two artificial proof cases in
[RFC Section 3](../../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md#limits)
changed. They remain outside scope.

Installed debug topics at LDG-3444 passed 127 completion and 214 valuation
checks. The focused activation case passed ten checks. LDG-3464 passed
131 lifecycle and 495 state reconstruction checks. The two original CI
assertions remain unchanged. The new live regression uses a short alias
where available. Only the two relevant Rd files from isolated roxygen2
8.1.1 generation were taken.

## Boundaries and costs

- [Opening](../../../../R/run-store.R) binds and proves before deriving the
  [same stored clock](../../../../R/derived-state.R) used by reconstruction.
  One existing aggregate over sealed timestamps checks complete bar coverage.
  It runs on the previously refused path. Declared source, DONE and forced
  transaction-local recovery proof retain their ownership.
- [Split declaration](../../../../R/snapshot-source.R) compares a proven
  parent with literal leaf on missing Windows files. All other database
  keys retain their existing rules. No alternate source search, change
  to config binding, proof order, run identity, publication or schema.
- The [seven shapes](../../../../inst/design/manual/optimization_coding_style.qmd#the-seven-shapes-and-their-replacements)
  review found no new row loop, pairwise validation, scalar data parsing,
  event buffer write or repeated fold work. Path resolution is bounded
  per external invocation. No timing, memory or certification claim.

## Independent Type 1 technical review

Agent-drafted brief pending joint maintainer acceptance. Does the
implementation preserve the accepted reopening, source-binding and
recovery guarantees? Are its inputs and evidence sufficient and correct?
Return NEEDS_TYPE_2 for a design issue.

**Provisional PASS**, review123 on 53b96529..cc97ced8. No material
product finding or design question. The reviewer independently checked
installed functions, two-ID P2 and intraday P3 across live, repeat, open
and copied evidence. Split P3 refused an absent source and unfinished
open and recovered without fold replay with six native tables unchanged.
A separate missing locator under long and short parent spellings kept DONE
and recorded failure for matching unfinished attempts. Contradictions,
leaf case changes, unresolved parents, unknown short leaves and read-only
refusal preserved eight tables. Qualification and CI remain pending.
