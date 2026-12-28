# Evidence boundaries on the installed candidate

Run from the root with the private install first on R_LIBS. See README for the build.
The probes source only data builders from tests. The default research run observes
the defects. Its --require-refusal option is a deliberately red regression witness
for a future cut. No product tests changed here.

## A1 · Ordered identity

Rscript --vanilla dev/audit/m1/research.R

Contracts [return panels](../../../inst/design/contracts.md#contract-result-return-panels)
and [diagnostics](../../../inst/design/contracts.md#contract-result-validation-diagnostics).
Nine A bars, zero costs, 1,000 cash, literal quantities 1 and 40, retained
completed returns. Eight aligned observations. Reverse only p$candidate_ids.
Expect refusal before subsetting or computation. All five exported diagnostics
accept and repeat heavy/light in metadata under the original 03295424... hash.

| Reader | What actually moved |
| --- | --- |
| DSR, minimum track record, K-ratio | No summary change. Rows still light/heavy. |
| Effective trials | Summary ID vector reversed. Cluster membership uses matrix names. |
| PBO with S = 4 | Summary ID vector reversed. Cases identical, including winners. |

The supported constructors produced consistent evidence. Explicit reversed
selection via candidates rebuilt the hash and order. The heavy-only minimum
track record subset worked. A metadata-driven positional join could mislabel
statistics. **No built-in candidate score swap demonstrated.** The contradictory
provenance itself violates the ordered evidence promise at public input.

R/sweep-retention.R:842-875,900-961 makes column names authoritative. Validation
checks the matrix and rehashes its names, never comparing the duplicated field.
The shared resolver at 553-570 runs before subsetting. See R/validation-dsr.R:27-67,
161-197,245, validation-min-track-record.R:31-78, validation-k-ratio.R:33-78,
validation-pbo.R:59-117,293-295. Require exact ordered character IDs matching
the columns there in the validator (ignore incidental names on the vectors).
Keep completed/excluded populations separate. Extend test-return-panels-and-retained-evidence.R:20-27,66
(hash/order controls) with this mutation, same-length duplicates, one legitimate
reordered subset and a refusal even with explicit selection.

## A2 · Diagnostic threshold provenance

Same script. Compare p with a valid second panel q constructed on -p$matrix
(e0f5d3ec...). Explicit two trials for DSR. The [objective contract](../../../inst/design/contracts.md#contract-result-business-objectives)
requires a snapshot of one diagnostic with its source. The diagnostic itself
does no selection. A separate business filter evaluates this evidence.

| Input to threshold | Both constructors | Filter against original sweep |
| --- | --- | --- |
| Unchanged p | p | accepts |
| Unchanged q or both hashes changed to q | q | ledgr_sweep_filter_diagnostic_source_mismatch |
| Only second hash q, NA or empty | p | accepts |
| First NA or both empty | NA or empty | mismatch |
| No hash column | ledgr_invalid_diagnostic_threshold | never reached |
| Entire second row from q | p | accepts changed eligibility |

The full-row substitution turns heavy from eligible to ineligible twice.
DSR falls from 0.9401962 to 0.05616789 at 0.5. Required track length rises
from 8.662864 to Inf at 10. Changing the hash alone misstates provenance
without changing scores. This requires an edited, combined or corrupted
classed result. No spontaneous mixing by native producers observed.
The consequence is a false screen in research, not automatic promotion.

R/business-objective.R:222-227,670-720 checks column presence and candidate
uniqueness, then takes the first distinct hash and signs the reduced records.
Before taking records require a nonempty summary and one nonmissing, nonblank
character panel identity across all rows. Reject with ledgr_invalid_diagnostic_threshold.
Keep R/sweep-filter.R:205-231 intact. It compares with the sweep independently
and cannot recover discarded row provenance. Extend test-business-objectives.R:110-149,183-189
(snapshot mutation, missing scores and foreign source) with both diagnostic
families, malformed first and later identities, blank, absent, spliced and
single-source controls. This check cannot authenticate arbitrary rewritten
values or uniform forged labels. No new identity or recomputation proposed.

## B · Execution

Rscript --vanilla dev/audit/m1/execution.R

[Targets](../../../inst/design/contracts.md#contract-availability-targets),
[fold](../../../inst/design/contracts.md#contract-execution-fold-core),
[completion](../../../inst/design/contracts.md#contract-result-completion-and-valuation).
Two UTC bars, A at 10, flat, cash 1,000, no risk steps, zero costs. Both
fixtures call ledgr_snapshot_from_df via tests/testthat/helper-data.R:44-57.
Decision on 2020-01-01 at 16:00. The next open price is applied on Jan 2,
stamped 16:00 on the bar axis or 09:30 with declared sessions. Both record
the fill at the Jan 2 16:00 pulse. The rejection names the same opportunity.

| Literal | Both calendars, including reopen |
| --- | --- |
| A = 2 | DONE, one buy of 2 at 10, cash 980, value 20, equity 1,000, zero cash refusals |
| A = -1 | ledgr_short_exposure_unsupported at first decision before fills, FAILED and error_msg via run_info. run_open raises ledgr_run_not_complete. No public terminal balances, timestamps, fill table or completed explanation to report. |
| A = 101 | DONE, no fills, no_fill / insufficient_cash, zero held, cash and equity 1,000. Repeated final target has final_pulse_no_execution. Count exactly one. |

A read-only check on each failed disposable store found one risk/error row at the first decision with reason short_exposure_unsupported, zero ledger events, zero valuations and zero completion rows (R/fold-loop.R:512-517,1155-1164 and R/availability-economics.R:283-294). Both calls retained the same error text.

After close and run_open the equity, ledger, fills, diagnostics, explanation
and completion objects agreed exactly for both successes on both axes.
See tests/testthat/test-fold-core.R:83,151-158, test-fold-accounting.R:531
and test-completion-and-valuation-disclosure.R:199-224. No execution change.
Cut 58 LDG-3428/3429 moves the reader to summary(bt, what = "completion").
Rerun against that reader and review the stale “Availability-aware” short
condition wording with WS11a. Keep its class.

Proposed replacement for README.Rmd:66-72, regenerate only in the reviewed cut:

> ledgr supports long-only portfolios. On both bar and declared-session
> calendars, a target that would open or increase a short after risk checks
> fails the run before any fill on that pulse. An unaffordable purchase
> receives no fill. The run can continue, and completion reports the number
> of purchases rejected for insufficient cash. Use `ledgr_risk_long_only()`
> to remove short targets before execution and size purchases to available cash.
