# Reopening investigation · installed d22beb29

Windows x64, R 4.6.1, ledgr 0.3.0, DuckDB 2.0.1. Install the pinned
archive in an isolated library first. Set LEDGR_INTERNAL_DEBUG=0 before
loading. Run from this branch root, only against disposable stores.

```
Rscript --vanilla dev/audit/m1/reopen/probe.R
Rscript --vanilla dev/audit/m1/reopen/retry.R
```

Append --require-reopen to probe.R or --require-preservation to retry.R
for red regression witnesses. Optional --inject on retry.R substitutes
an open error on a separate completed case. Use the original audit
[rotation](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/reopen.R)
with --ordinary and [execution](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/execution.R)
on its branch for P3, DONE and FAILED controls. Preserve its historical
completion reader there. Rerun with the accepted reader after Cut 58.

## Where the paths split

1. R/backtest.R:155-200 holds the sealed snapshot. R/history-prepare.R:121-138,
   R/history-substrate.R:13-43 and R/backtest-runner.R:764-810 prepare a
   declared or complete bar axis. R/run-registration.R:53-183 binds
   configuration, identity and source. R/run-resume.R:23-58 starts the attempt.
2. In R/fold-loop.R a refused held dividend ends P1 before valuation.
   The ordinary fully funded rotation separately reaches P3, where fill
   arithmetic cannot reconcile within tolerance. Both are legitimate stops.
   Terminal publication writes the stopped reason, prefix and completion
   within the fold transaction. R/run-finalize.R:8-146 checks completion,
   ordered equity instants and decoded stop against the prepared clock.
   Same-ID reuse at R/backtest-runner.R:451-467 accepts this evidence.
3. R/run-store.R:1133-1217 checks registered ID, terminal status, config
   and provenance. The INCOMPLETE guard rejects bars before the bound
   source proof and assumes declared sessions below it. Removing just
   the guard cannot reconstruct the bar axis. No corresponding publisher
   defect found. R/derived-state.R:50-78 already builds both from a proven
   source. Reconstruction owns economic comparison and projection repair.
4. Results and completion for a live handle work. A copied, verified
   snapshot cannot supply a handle for these stopped bar runs. The selected
   test path in R/walk-forward.R:746-770,1197-1219 uses this same reader.
   Session inspection reads stored rows independently. Cut 58 track 3
   R/walk-forward-inspection.R:655-680 reads configuration and completion,
   not run_open. Candidate comparison consumes recorded scores. Track 1
   completion summary also needs an existing handle. Track 2 shares
   run-store and changes schema. Check all three on the actual integration.

## Observations

| Public operation | Result |
| --- | --- |
| Dividend with two AAA at 10 and cash 100, P1 on day one or three | 0 or 2 valued rows, cash 100 and equity 120 where valued. Repeat exact on each clock. Closed copy open matches on sessions, both bar cases raise ledgr_run_terminal_evidence_invalid. |
| Separate copies missing first equity, wrong achieved end, terminal status or missing stop | Sessions reject first three as terminal evidence, missing stop as ledgr_diagnostic_corrupt. Blanket bar refusal masks these checks. Compare runs, completion, ledger events, equity and diagnostics before and after each read. |
| Writable reconstruction and simulated RUNNING orphan with cleared equity | Both clocks rebuild 0 or 2 rows. Recovery agrees on completion, equity, ledger and diagnostics without fold replay. Separate from inspection. |
| Same snapshot, deterministic six-day retry | DONE retains all scores. PARTIAL becomes FAILED after ledgr_run_terminal_evidence_invalid, losing 9 of 9 test scores. |
| Identical bars under a second local ID in one store | DONE and PARTIAL both become FAILED after ledgr_run_not_found. Nine train scores remain, nine test scores disappear, the test run survives. Injected DONE open failure reproduces this independently of clock. |
| Declared day-one stop, deliberately altered DB copies | Execution at intended end after stop, or an invented matching reason in diagnostic and completion, both admitted. Current proof is limited. Neither is ordinary producer output. |

## Proposed cut after design acceptance

One coordinated reader change in R/derived-state.R and R/run-store.R,
then an independently testable admission change in R/walk-forward.R if
accepted. No parallel completion API. Reconcile contracts and help in the
owning cut. Include both clocks, first and later stops, P2, P3, split and
copied stores, intraday, continuation, failed admission with prior publication,
fresh failure and recovery. Extend persistence-completion-evidence and
walk-forward-fold-lifecycle topic tests. Verify no callbacks or writes on
read, intact corruption refusals, grid and score equality, identity,
transaction rollback, installed debug/off, full suite and package checks.
Independent Type 1 close after Type 2 design, cut review and registration.
No ticket allocation here. The copied local fixtures do not certify split
stores, later-fold cleanup, or any future integration.
