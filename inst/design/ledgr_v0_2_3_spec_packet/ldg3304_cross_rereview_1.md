# LDG-3304 re-review 1

Scope: `git diff 7a8e2354 6e4a44b4` against round-1 findings 1-7
(`ldg3304_review_round1.md`). The worktree was used read-only; scratch work is
in `scratchpad/review-ldg3304/`.

## Verdict: PASS_WITH_PATCHES

Findings 1-7 are fixed. Two small patches remain:

- The batch test's comment, and the matching evidence sentence, describe a
  batch split that this workload does not produce.
- Three new lines assert fixture contents against literals, so no product
  fault can make them fail.

Neither patch changes what the tests check.

## Round-1 findings

1. **Candidate key: fixed.** The patch was applied verbatim. Planted fault A
   (the payload ignores params, feature params, strategy, feature set, alias,
   metric-context and risk hashes) now fails 7 expectations at
   test-execution-and-feature-identity.R:125.
2. **Session id: fixed.** The patch was applied verbatim. Planted fault B (the
   payload pins the master seed and the opening-state policy) now fails 2
   expectations at :138.
3. **Event staging: fixed.** LDG-3304 now owns every bullet of the group.
   - **Cash rows and memory-sink room.** The new test (event staging :5) has
     hand arithmetic I checked: 1008 + n, `event_seq` 1..n+3, n cash rows of
     1, and the sweep refusing at n = 3 against a room of 4 rows (LR-19).
   - **Batch transfer.** The 65,792-fill test (:47) checks:
     - order, uniqueness and legs;
     - final equity 34,208 (100,000 less 128 round trips × 2 × 257);
     - that a sweep writes nothing;
     - an append guard that refuses any ledger batch over 65,536 rows;
     - rollback after a later batch fails, after the first batches reached
       the store.
     The rollback mock sets `reached`, which proves the guard sits on the
     real append path.
   - **Capacity witness.** It is added as proposed.
   - **Planted faults:**
     - E: the transfer bound raised to 200,000, so one 65,792-row batch,
       planted under debug 1 because debug 0 runs the precompiled fold. It is
       caught by the guard ("oversized event batch", :66).
     - F: `ledgr_facts_capacity` stops checking the room. The opaque witness
       catches it (:119-120). The public n = 3 sweep still refuses through
       another path, which is fine.
   - **Rejection.** Leaving the fill-only overflow untested is accepted:
     fills alone cannot exceed pulses × instruments.
4. **Risk fixture: fixed.**
   - LCL-0852 is kept: `costed_run()` decision rows are compared with
     risk-decisions.csv column by column, with explicit types. This is new
     data (pre- and post-risk targets), not a repeat of the pilot's fills,
     ledger and equity.
   - The reasons for leaving refusals.csv and the twelve unread risk-case
     rows unused are recorded.
   - Both stale PROVENANCE paths are corrected.
5. **Last-window terminal rule: fixed.** The patch was applied verbatim.
6. **Mined entries: fixed.**
   - Failed promotion, touching instants, no session write before the carry
     refusal, and the equal execution start were applied verbatim.
   - Of the three entries that needed new tests:
     - A restart with changed configuration now gives
       `ledgr_run_hash_mismatch`, through `ledgr_walk_forward_run_or_open` on
       the real FAILED run.
     - The previous-selection fold's stored train scores are fold 3's own:
       9 metrics, flat values (1000, zeros, NA Sharpe), DONE, 18 rows.
     - A new locator test: two stores with different paths and snapshot IDs
       and the same content give equal `config_hash`, `candidate_key` and
       `session_id`.
7. **Evidence: corrected.** It now states ownership, coverage and the two
   internal mocks.

Nothing outside the eight listed files changed. The ticket diff touches only
the LDG-3304 block, and the fixture CSVs are unchanged. The counts are true:
10 files, 1,288 lines, 48 tests, 470 expectations.

## Patches

**P1.** In test-event-staging-and-parallel-sweeps.R, the comment at :48-49 is
wrong. The ledger appends are 32,639 + 32,639 + 514 rows: 127 whole pulses per
batch, because the 65,536 bound counts all layout rows of a pulse range, not
fills alone. So no batch crosses 65,536 and no pulse is split. (Measured with
an append-recording mock: unchanged debug, and debug 1 with the bound
lowered.) Replace the comment with:

```r
  # 257 instruments trade on each of 256 executable pulses: 65,792 fills,
  # more than one 65,536-row batch can hold, so the transfer splits them.
```

In the evidence, replace "65,792 fills crossing the 65,536-row boundary" with
"65,792 fills, more than one 65,536-row batch holds".

**P2.** In the same file, :123-125 compare fixture text with literals, so
nothing the product does can make them fail. Delete:

```r
  at_room <- fixture_table("risk", "retaining-at-room.csv")
  expect_identical(at_room$error_class, "ledgr_strategy_error")
  expect_match(at_room$error_msg, "first strategy reached after the appends", fixed = TRUE)
```

The at-room behaviour is already asserted by
`expect_no_error(ledgr:::ledgr_facts_capacity(state, 0L, 3L))`. In the
evidence, replace "The opaque-handler witness reads retaining-entry.csv,
retaining-refusal.csv and retaining-at-room.csv" with:

> The opaque-handler witness reads retaining-entry.csv and
> retaining-refusal.csv; the at-room outcome (retaining-at-room.csv) is the
> accepted capacity call at room three, so that file is not read.

## Runs

The ten bundle files on the frozen lib (both modes: 48 tests, 470
expectations, 0 errors, 0 skips):

| Debug | Failed | Time |
| --- | --- | --- |
| 0 | 1, the known :24 | 74.2 s |
| 1 | 1, the known :24 | 87.8 s |

The setup and oracle of test-scoring-and-feature-start.R:24 are unchanged.

Elapsed time per file (debug 0, one file at a time, shared machine):

| File | Tests | Time |
| --- | --- | --- |
| walk-forward-fold-lifecycle | 9 | 30.1 s |
| execution-and-feature-identity | 7 | 12.2 s |
| scoring-and-feature-start | 4 | 11.7 s |
| event-staging-and-parallel-sweeps | 8 | 10.6 s |
| promotion-commit-and-audit | 3 | 7.0 s |
| target-risk-transformation | 7 | 6.7 s |
| strategy-preflight | 2 | 6.5 s |
| candidate-evidence | 5 | 4.3 s |
| selection-status-and-eligibility | 1 | 2.6 s |
| cost-model-identity-and-arithmetic | 2 | 2.0 s |

The 65,792-fill batch test takes 4.7 s on its own.
