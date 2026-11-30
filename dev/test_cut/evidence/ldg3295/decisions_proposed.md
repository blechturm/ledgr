# Cut 29, LDG-3295: proposed decisions for the maintainer

The two suite reviews (`claude/`, `codex/`) agree on 731 of 1,369 blocks.
`dispose.R` settles the rest by stated rules, an independent adjudication of
the 113 real conflicts (`adjudication/`), and one override
(`../../overrides.csv`). The result is `disposition_draft.csv`, one row per
block, with each reviewer's decision, the proposed decision and its basis.

The table checks mechanically against the combined run 1:

- every fault a block detects keeps a surviving detector;
- every merge ends at a surviving block.

The table is for reference; the decisions below are what needs your answer.

## 1. Accept the disposition table as a batch

| Proposed | Blocks | Lines | Fast-lane local s |
| --- | --- | --- | --- |
| keep | 530 | 34,246 | 118.5 |
| merge into a kept block | 537 | about 24,200 | 102.3 |
| move to the review lane | 64 | about 5,000 | 50.8 |
| delete | 238 | about 11,500 | 26.6 |

The rules, in order:

1. A block that is a fault's only detector stays.
2. If both reviewers agree, take their decision.
3. Lane only: keep or review is decided by the profile and a 1 s threshold.
4. Delete or keep against merge: merge, when the merge chain ends at a
   surviving block.
5. Keep against delete: the adjudicator, who sided with the Claude reviewer
   102 times and with Codex 10 times, checking the covering blocks in code.
6. Override: the suite-wide article lint stays, because an `eval: false`
   chunk never runs and so cannot fail.

Fold-core keeps are rebuilt in WS52, not kept as written.

Recommendation: accept.

## 2. Claims that lose every detector (`claims_disposition.csv`)

75 claims:

- 10 re-register to a named surviving block.
- 64 retire, by kind:
  - documentation text, 16;
  - performance or call-count shape, 16 (the timing harness owns these);
  - governance or build, 14 (owned by their tools);
  - tombstones, 7;
  - dead code, 3;
  - helper or sink shape, 3;
  - vignette example adapter, 3;
  - other, 2.
- 1, LCL-0014, is suspended until WS14 (inert selector).

Recommendation: accept.

## 3. Budgets for the rebuilt fold layer

At most 15,000 maintained lines, including its helpers and invariant checker,
and about 10 s of local fast-lane time. The old fold layer is 37,891 lines
and about 175 s.

With these budgets the estimate after the cut is about 50,000 to 57,000
maintained lines, against 66,661 in `R/`, and a fast lane of 60 to 75 s
locally (about 80 to 110 s hosted, against 112 s). The frozen baseline stays
as recorded. The budget is the binding limit, so whether the 74 blocks both
reviewers call misclassified leave the baseline no longer matters.

Recommendation: accept.

## 4. Fixtures and the review lane

- One shared, write-protected master per snapshot shape (decision 6); a block
  that builds its own states why.
- Pre-approved move to the review lane: any block that starts workers, reads
  real data, or runs several durable runs.

Recommendation: accept.

## 5. Test form from the first file

The seven rules routed to governance (macro plan WS14a, 2026-11-30) apply
from WS51's first file:

- topic files;
- a named rule per block;
- fixed oracle kinds;
- the not-tested list;
- shared fixtures;
- per-layer budgets;
- extend before adding.

Recommendation: accept.

## 6. First fold-core file

Fold accounting: Execution Contract > Cost Resolution And Accounting Events,
and > Fill And Lot Validity. It uses all three layers, its current carriers
are small, and it owns four missed faults:

- `cost_fees_presummed`;
- `cost_notional_reassociated`;
- `ordered_total_by_sum`;
- `ovf_earlier_rows_skipped`.

Recommendation: accept.

## 7. Missed faults go to the rebuild

The 31 missed and 3 unreached product faults are covered in WS52 at the
placements Codex's findings table names (section 4), from the pin workloads
O6 caught them on.

`commit_late` takes the pin's `witness_prefix_reads` case (Codex). The
alternative is the Claude reviewer's "reachable only through the defensive
stop" exception.

Recommendation: follow Codex.

## 8. Product findings, routed (the product stays frozen in this cut)

- **Dead code: the product cleanup cut.**
  - the dead feature accessors (delete them with their tests, or the helper
    gate flags them);
  - `ledgr_pulse_context()` and its fixture-only helpers;
  - the compiled FIFO run, pack and unpack, which have no `R/` caller (with
    WS14).
- **Legacy fallbacks against the pre-CRAN rule: their owner.** These change
  behaviour, so they need their own small cut.
  - the metric-context fallback;
  - the "DONE" fill-in of a missing retained status;
  - the NA `risk_chain` arm;
  - older sweep stores refused without `ledgr_sweep_schema_incompatible`;
  - LTB-0202's unclassed error.

Recommendation: route as listed.

## 9. Process exceptions

- **The inventory commit.** The inventory was written before run 1 but
  committed after it, unchanged (md5 sums and write times in the LDG-3294
  README).
- **The tracer fault.** It was found by the Claude reviewer and repaired by
  the supplemental run. Both are recorded there.

Recommendation: accept both as recorded.
