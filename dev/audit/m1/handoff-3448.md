# Cut 64 · WS126 technical review of LDG-3448

Role: record
Status: draft
Authority: Provisional subject to maintainer acceptance of the
agent-drafted brief and response together. Neither a workstream close
nor permission to use this partial build with real stores.

[Accepted proposal and review](https://github.com/blechturm/ledgr/blob/80151a712/dev/audit/m1/cut64.md).
Registration at 8a23c32d. The performance delta on fix/m1-ws126 is
0d02fec7..a9e5856aa, unchanged at d9bb1705..c965788e4 after lead
update 44. Merge 841543561 adds only 3f1916446's WS133 review entry. No membership, codec, fold, schema, selection, metric formula,
ranking, print layout or recovery changes. No new query or extra
evaluation pass in R. No existing research store used.

## Operative brief and disposition

Type 1 — Does LDG-3448 implement its accepted Cut 64 obligations and
preserve existing guarantees? Independently challenge inputs, economy
of design and evidence. Cite concrete evidence. Return NEEDS_TYPE_2
for a design decision.

Independent review3448, provisional **PASS** on both pins. Verified
identical patches and installed source. A reversed grid independently
gave return 0.014 and exposure 0.8 on the stopped prefix with all three
rates missing, completed volatility 0.24774 selected, equal reopened
comparison and unchanged audit. Verified 45 classed refusals at save,
extraction and retry including NaN and both infinities. Reviewed the
Cut 58 scoring precedence, raw checks and matched identity comparison.
No material finding. Retain the completed and stopped trade witness
in test-return-panels-and-retained-evidence.R when WS127 changes the
default by explicitly requesting both IDs and testing the default
separately. No export change in this ticket.

## Installed evidence

Windows 11 x64, UCRT R 4.6.1, ledgr 0.3.0, DBI 1.3.0, duckdb 2.0.1.
Private libraries first, debug set before load. Rebuild each pin with
R CMD INSTALL under its own library and run verify() in
dev/audit/m1/common.R there. Local logs and disposable stores under
E:/ledgr-tmp/M1-WS126. baseline-lib is 0d02fec7, green2-lib a9e5856aa,
green3-lib c965788e4. Only independent scratch stores used on this branch.

- Debug on, selected red cases against the predecessor. Five sweep and
  promotion cases had 54 failures and 224 passes, six walk-forward cases
  37 failures and 299 passes. They exposed stopped rates on ordinary
  evaluations, stale supplied and stored rates and misclassified training
  scores. The earlier implementation admitted stale alternatives on new
  promotion IDs and raised selection conflict on invalid retries. Both
  scoring faults were classified correctly before and after the change.
- Separate save probe found an ambiguous duplicate volatility column
  silently persisted the first value, and an omitted column gave a
  generic error. Require one supplied column of each rate on save and
  one of each registered metric at full split. Omission remains legitimate
  on detached views and partial joins. The intermediate green library
  lacked the full split check and failed the new missing-field assertion.
  The corresponding final production save probe refused all three of
  duplicate, missing and integer NA as ledgr_sweep_invalid_completion.
- Debug off, [matched witnesses](https://github.com/blechturm/ledgr/blob/a30036f9/dev/audit/m1/handoff-63.md)
  with the Q1 adaptations. On green select the stopped row by status
  and change its total return by 0.001 for the legitimate audit conflict
  in repeat.R. Training Sharpe 19.43736764 now withheld. Final equity
  1004, total return 0.004, drawdown zero and time in market 0.8 remain.
  Completed Sharpe 1.026789 wins. Stopped test remains PARTIAL. Both
  scoring-error fixtures still report failed. Changed alternative keeps
  panel and winner key intact and raises ledgr_selection_conflict.
  Original retry returns its exact audit. Narrow views still refuse.

The green3 debug-on installed rerun, final-topics.log, passed all 2986
expectations with no failures, errors, warnings or skips. Run testthat
test_dir with package ledgr, load_package = "installed", edition 3,
on tests/testthat with the following topic names.

| Topic | Passed |
| --- | ---: |
| completion-and-valuation-disclosure | 534 |
| event-staging-and-parallel-sweeps | 207 |
| native-selection | 830 |
| persistence-completion-evidence | 150 |
| promotion-commit-and-audit | 229 |
| return-panels-and-retained-evidence | 83 |
| selection-status-and-eligibility | 249 |
| standard-metrics | 90 |
| walk-forward-fold-lifecycle | 614 |

## Bounded identity witness

Run [rates.R](research/rates.R) from the respective worktree roots with the same
script and independent fresh stores. Supply record and a fresh RDS path
on baseline-lib, then compare and that path on green3-lib. Debug off.
An initial comparison with automatically generated snapshot IDs differed
on those IDs and save time. Supply the same explicit snapshot and saved
sweep IDs. Live sweep IDs are generated from process, time and counter.
The saved creation and promotion times necessarily differ across fresh
runs. Check the original audit, including timestamp, on same-store retry.

Passed seeded and unseeded. Verify both changed rates independently
before excluding them from exact cross-build comparison. Fresh closed
copies reopened with equal saved sweeps and candidate comparisons.
Snapshot roots, configs, runs, session and evaluation keys, scores,
equity, saved membership, ordering, draws, panel hash, metric context,
winner reproduction key and compact audit otherwise agreed. This small
control does not establish integrated identity. The later joint pin
still needs both clocks, whole-format refusal, independent component
and catalogue checks, integrated qualification and both close reviews.
Only the joint candidate receives the one provisional marker before
timing. Retain all eight gates before freeze.

## Transition handoff

The installed predecessor declarations on green3 still have 46 unique
keys with one typed value each. Store marker 136, diagnostic codec 3,
metric context 1, promotion v6, sweep 10, candidate v5, session v4.
The frozen schema has 46 table, 4422 column, 532 constraint and 54 index
properties. The existing holds column has catalogue position 123, ordinal
5. The proposed new column follows it. Verify the independent catalogue
delta against the actual WS132 reviewed implementation before changing
either golden fixture. Do not generate reference rows from the candidate.

The local three-way preview with ea8bb6e66 found shared hunks in R/sweep.R,
contracts.md and test-selection-status-and-eligibility.R without conflict
markers. Repeat the Q6 and promotion witnesses after the actual merge.
The lead owns joint qualification and the Cut 43 measurement booking.
