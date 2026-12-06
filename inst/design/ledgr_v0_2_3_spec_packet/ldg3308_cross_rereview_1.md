# LDG-3308 — cross-review re-review 1

Reviewer: Claude, Type 1. This review covers only `git diff f14e8aee bccc3b3e`
on `cut30-ldg3308`. Nothing in the worktree was edited. The probes ran in a
scratch copy, `ldg3308_review/ldg3308_rr1`, taken with
`git archive bccc3b3e tests`, using my round-1 probe helper unchanged.

## Verdict: PASS

All round-1 findings are fixed as written. Nothing else changed, and the
changes introduce nothing new that is wrong.

## Probes (all 12 bundle files, debug 0)

Each of the seven round-1 counterexamples now fails exactly one test, with no
errors:

| Probe | Failing test |
| --- | --- |
| kratio | validation-diagnostics: Kestner 2013 K-Ratio ... |
| dsrdefault | validation-diagnostics: DSR deflates observed Sharpe ... |
| headline | corporate-actions: absent unheld and represented facts ... |
| terminalchoice | corporate-actions: terminal fields after a hundred cash events ... |
| runinfo | completion: comparison excludes unfinished runs ... |
| valfields | corporate-actions: frozen valuation discloses ... |
| refusalprint | corporate-actions: held refused facts count as unsupported ... |

## Findings checked

- **Patches 1-7 and the summary-order fix (finding 9).** The text matches the
  round-1 patches exactly.
- **Writer (finding 8).** A child-process writer now runs before `close(bt)`,
  and the same-process writer is gone.
- **Elapsed precision (finding 10).** Added as written.
- **Tolerances (finding 11).** Every listed site now has a reason comment
  beside it: validation-diagnostics lines 15, 35-38, 81-85, 120 and 133;
  business-objectives line 38; trade-statistics line 39; corporate-actions
  lines 109-110 (and the new `max_frozen_equity_weight` line); standard-metrics
  lines 13 and 102.
- **Routing (finding 12).** An evidence bullet routes LTB-0557, LTB-0558 and
  LTB-0560 to LDG-3309 under contract-persistence-fold-evidence, and states the
  fault-detection note.
- **Availability-disclosure case (finding 14).** The test is removed, which
  also removes its print-text pin. It is routed to LDG-3306, with the useful
  input described for that owner.
- **Evidence (finding 13 and the counts).** The recording order is now stated
  plainly. The assertion-sanity line explains the 56/527 count as a partial
  run capped by the reporter. The new counts are true: 1,410 lines, 60 tests
  and 562 expectations (the per-file sum matches), 6 tests in result-reads and
  8 in corporate-actions.
- **New test: a DONE run reopens with hash-rule marker 99 (from LDG-3305).**
  It is sound and able to fail:
  - It shows the marker is in effect, because `verify = TRUE` refuses with
    `ledgr_snapshot_hash_rule_unsupported` after the proof is reset.
  - It then shows that `ledgr_run_open()` still returns the original equity
    and fills exactly. This is the durable-result-only class of
    contract-snapshot-identity-and-verification.
  - It edits only a temporary store at the storage boundary, and every handle
    is closed with `on.exit`.
  - The evidence limits the claim properly: it does not cover INCOMPLETE or
    snapshot-dependent reads.
- **Nothing else changed.** No file under R, src, DESCRIPTION, NAMESPACE,
  tools, vignettes or either helper differs. The worktree is clean at
  bccc3b3e.

## Bundle runs (installed product, Windows R 4.6.1)

All 12 files pass with debug 0 and debug 1: 60 tests, 562 expectations,
0 failures, 0 errors, 0 skips. Total elapsed is 48.2 s with debug 0 and 48.4 s
with debug 1. Per file (debug 0 / debug 1, seconds):

| File | debug 0 | debug 1 |
| --- | --- | --- |
| result-reads | 8.1 | 7.8 |
| completion | 5.8 | 5.9 |
| corporate-actions | 11.9 | 12.2 |
| state-reconstruction | 4.1 | 4.1 |
| fills | 3.4 | 3.4 |
| standard-metrics | 6.3 | 6.1 |
| return-panels | 2.1 | 2.1 |
| validation-diagnostics | 0.5 | 0.6 |
| business-objectives | 0.9 | 1.0 |
| trade-statistics | 4.1 | 4.1 |
| export-names | 0.1 | 0.1 |
| diagnostic-input-gates | 0.9 | 1.0 |
