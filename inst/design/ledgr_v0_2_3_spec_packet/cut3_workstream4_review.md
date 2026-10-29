# Cut 3 workstream 4 independent Type 1 close review

Verdict: **CHANGES_REQUIRED**. Reviewer: independent Codex `/root/ws4_review`,
2026-10-29; candidate `ac323b9f`, measurement source `bbfdba14`, installed
product `891c23c8`. Scope: LDG-3139--3143. This is invocation 1, before any
correction round. Accepted direction and the suitability of its inputs were
reviewed independently; no design change is requested and no NEEDS_TYPE_2
concern was identified. No implementation, oracle or fixture was edited.

## Findings

1. **High - native rerun can abort at an exact-second launch.**
   `suite/run_suite.ps1` formats epoch milliseconds divided by1000 using
   `ToString('R',InvariantCulture)`. PowerShell returns an integer when the
   division is exact; integer round-trip formatting throws. The requested
   fresh nine-workflow checker actually failed at this statement after six
   workflows completed, before bt launch. Deterministic independent repro:
   `(1700000000000/1000).ToString('R',[Globalization.CultureInfo]::InvariantCulture)`.
   Cast the epoch seconds to double before formatting and rerun the complete
   scratch diff/guts in new directories. Authority: LDG-3142/3143 and D7.

2. **High - the R lock is asserted, not provisioned in isolation.**
   `suite/setup.R` installs current PMwR and three pinned GitHub archives,
   retaining ambient `.libPaths()`; it never installs the19 locked transitive
   versions. In the actual peer library only PMwR/FinancialInstrument/blotter/
   quantstrat are isolated; quantmod, xts, zoo, PerformanceAnalytics and
   jsonlite resolve from the user's win-library/4.6. Independent R --vanilla
   execution with `.libPaths(c(peerlib,.Library))` makes
   `loadNamespace('FinancialInstrument')` fail: `there is no package called
   'xts'`. `repos=NULL` source installs do not resolve that dependency. Restore
   all exact dependency versions into a new library without ambient user/site
   resolution and verify imports from that clean result. Authority: D5 and
   LDG-3140 reproducible provisioning acceptance.

3. **High - throwing host checks can lose invalid/remaining slots.**
   `suite/run_suite.ps1` invokes throwing `Assert-Host` before an attempt and
   again after completion, before `attempts.Add` and JSON persistence. A
   persistent foreign R process at either point exits the script before the
   current host_invalid and remaining unrun slots are retained. The sampled
   violation path does not prevent this: its following postcheck can throw.
   Convert these conditions into the same persisted stopped-window path;
   exercise both preflight and postflight rejection without headline clocks.
   Authority: D7/D9; cut3 clocks_memory_limits preservation/host-stop rules.

4. **High - report validation permits a two-repeat ratio.**
   On the committed stopped record, changing only
   `comparisons$ratio_eligible` for quantstrat/500x1260 to TRUE passes
   `suite_validate`. Each engine has only two completed repeats, yet the Qmd
   would then render its ratio. The collector computes eligibility correctly;
   the evidence-reading boundary trusts the stored flag. Independently
   rederive/check five complete valid paired repeats for both peer and durable
   ledgr, matched full outputs and qualified lifecycle. Extend the existing
   D2 false-equivalence gut with this exact corruption. Authority: D7/D10,
   LDG-3142 and3143; no new detector is needed.

5. **Medium - headline Zipline explanation omits its execution difference.**
   `peer_suite.qmd` names only daily precision in its prose, although the
   native recipe also executes at next close. Independent keyed input join:
   all109 qualification fills are within0.000500001 of that execution
   session's CLOSE (max0.00049018), and zero are near OPEN (max3.04025593).
   `suite/native_findings.md` already records next-close execution. Carry
   this material distinction into the report alongside precision; retain
   residual classification. Authority: D3/D6/D10, LDG-3141.

## Measurement evidence and limits

The current compact record independently contains18 complete pairs, one
host_invalid and26 explicit unrun_after_host_invalid slots;36 clocks and no
eligible ratio. All nine workflows and six peers have informative native
qualifications, and the full/reduced output separation is appropriate.
These support native qualification and preliminary reporting criteria. They
preserve an honestly bounded stopped window; they do not complete the planned
five-repeat headline measurement. Do not close that measurement as complete,
combine prior clocks, retry automatically or relax five repeats. Maintainer
disposition of the remaining host window is pending; this is missing
measurement evidence, separate from the implementation defects above.

## Independent verification

- Required checker command used current check.R, the headline record and
  normalized inputs, with new TEMP/ledgr-peer-ws4-independent-review-scratch
  and TEMP/ledgr-peer-ws4-independent-review-guts. It failed as F1 records;
  exact full scratch diff and economic/lifecycle guts were not reached.
  Completed native captures and launcher logs remain in that fresh scratch.
- The actual128MiB descendant witness passed in
  TEMP/ledgr-peer-ws4-independent-review-witness: lost-child attribution and
  changed-affinity detection both execute successfully.
- Independent Quarto render from the source directory completed with the
  explicit20261029-ws4-headline selector and no resource-fetch warning.
  TEMP/ledgr-peer-ws4-independent-review.html and committed HTML each have
  zero remote script/image/link resource tags and one embedded PNG. The
  committed PNG was independently inspected: all workflow/value/n=2 labels
  are readable. A wrong-working-directory trial is retained separately and
  not treated as an artifact defect. Source rendering reads evidence only.
- Native adapters, exact/calendar/intent classifications, cold/warm scope,
  reduced sweep scope, child-tree sampler and host guard were inspected.
  Independent source counts:1460 R file lines +38 executable Qmd =1498;
  Python346; PowerShell437. The accepted494 future allocation plus8 session
  forecast reaches2000 exactly; no reserve remains for these corrections.
  Corrections must rebalance existing source or stop for budget disposition.
- `git diff 765c4e31 -- R src tests NAMESPACE DESCRIPTION man
  dev/bench/peer_benchmark/dense
  dev/bench/peer_benchmark/records/20261028-pre-c1` is empty.
  Frozen oracle/baseline and product paths were not altered for this review.
  No product tests or headline timing rerun was warranted or performed.

Focused correction review must independently complete a new nine-workflow
scratch diff/gut run, clean-library restoration/imports, both host-stop
persistence paths, exact-second formatting and two-repeat ratio corruption,
then rerender the explanatory correction. It must keep missing five-repeat
evidence visible until separately disposed.

## Focused correction review - invocation2, correction round1

2026-10-29, independent Codex `/root/ws4_review`; implementation reviewed at
`48e34b92`, final documentation at `302fb2a7`. **PASS for F1--F5 and the
implementation/preliminary-report acceptance of LDG-3139--3142.** No remaining
implementation finding or Type2 concern was found. This is not an overall
workstream close PASS: **LDG-3143 and WS4 remain open** because the five-repeat
headline measurement is incomplete, pending maintainer host-window disposition.
No headline retry, requirement relaxation or prior-clock mixture was performed.

Independent execution, all under C:/Users/maxth/AppData/Local/Temp:

- Exact-second double-cast reproduction returns1700000000 without exception.
- `ledgr-peer-ws4-independent-correction1-r-library`: current setup.R restored
  all19 locked dependencies from scratch; all19 namespaces import with only
  that library and base R available. Stored versions and physical package
  paths match the lock, recorded in independent_import_check.csv. An initial
  reviewer assertion using packageVersion normalized hyphens into dots;
  checking actual stored Version fields corrected that assertion, with no
  product/provisioner change or altered pins.
- `ledgr-peer-ws4-independent-correction1-scratch` and matching `-guts`:
  current checker completes all nine cold/warm workflows, exact native diff
  is empty, and changed-fill/same-equity, false-equivalence, record selector,
  omitted peer, coherent two-repeat ratio, prior-cash and completed-run reuse
  guts all pass. The original flag-only quantstrat/500x1260 corruption against
  the actual stopped record is independently rejected too.
- `ledgr-peer-ws4-independent-correction1-host-guts`: actual foreign R at both
  preflight and postflight yields one host_invalid and four explicit unrun
  slots, stopped session metadata and nonzero controller exit, as required.
  Postflight uses the reviewer's newly restored clean peer library.
- `ledgr-peer-ws4-independent-correction1-review.html`: explicit-record Quarto
  render succeeds without resource-fetch warnings. It and committed HTML
  have no remote script/image/link resource tags and both disclose Zipline
  next-session close execution plus daily precision/decision changes.
- Current counts independently remain1498 R including38 executable Qmd,
  Python346 and PS520; future494+8 still reaches the2000 R cap exactly.
  Product/dense/frozen pre-C1 diff against765c4e31 remains empty.

The manual-only follow-through at302fb2a7 satisfies synthesis Section6(5):
its new fresh-peer section documents the disjoint labels, full versus reduced
outputs, independent-book endpoints, five-pair eligibility, sampler and explicit
record/report limitations while preserving the cut2 baseline. Existing first-
round failed scratch and all historical measurement records remain evidence.
The current record still has18 completed pairs, one invalid and26 unrun slots;
no eligible ratio or complete measurement claim is accepted.
