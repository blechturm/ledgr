# LDG-3306 "Topics: availability": re-review 1

Reviewer: Claude, the same reviewer as round 1. Scope: `git diff 205c2491 830ebf67` on
`cut30-ldg3306`, checked against the findings in `ldg3306_review_round1.md`. I
worked read-only on the worktree; scratch work was in
`scratchpad/ldg3306_rr1`.

## Verdict: PASS

All six probes from round 1 now fail a test. Every requested patch is applied
exactly as written. Nothing else changed, and the changes introduce nothing new
that is wrong.

## What changed

The commit touches five files: four test files and `tickets.yml`. There are no
helper, product, fixture or tool changes, and `git diff --check` is clean.

| File | Change | Matches round 1? |
| --- | --- | --- |
| `test-activation-and-session-calendar.R` | Activation by each runtime family and by a declared policy alone; plan states `disabled` and `declared`; Date boundary with no session refuses with `ledgr_session_boundary_unresolved` and `match_count == 0L` | Patches 1 and 2, verbatim |
| `test-plan-and-result-disclosure.R` | A two-session horizon is marked `declared` in the plan, the summary and the print | Patch 2, verbatim |
| `test-affordability-and-reason-codes.R` | Scenario Bbuy, Zsell, Abuy with a nonzero net cash change | Patch 3, verbatim |
| `test-fact-inspection-and-calendar-adapters.R` | Checks of the qlcal `fact_hash` after regeneration and after a provenance change | Patch 5. Only change: braces around `regenerate()` for the linter. Same inputs and assertions. |
| `tickets.yml` (LDG-3306 evidence) | The P3 stop sentence is appended to the reported-gap bullet. Counts updated. A round-1 summary bullet is added. | Patch 6 |

**Evidence counts:** all true.

- Test lines are 124 + 94 + 167 + 91 in the changed files, 1,156 in total, and 1,194 including the helper. The fact-inspection file is 167 lines rather than the 165 I predicted, because of the two brace lines.
- The bundle has 50 tests and 376 expectations.
- The four changed files have 20 tests and 155 expectations.

I did not rerun the whole-suite figure (77 tests, 582 expectations), but it is
consistent: 570 + 12 new expectations.

## Probes rerun

I copied `tests/` at 830ebf67 into the scratch directory and planted one fault
at a time with `assignInNamespace`. I ran the activation, disclosure and
affordability files with debug 0.

| Probe | Fault | Test that now fails |
| --- | --- | --- |
| A | A declared policy no longer activates the clock | "availability requires declared sessions ..." |
| B | The `max_sessions` default marker is always TRUE | "results disclose assumed session knowledge and mark defaults by value" |
| C | Fills are emitted in stable-ID order | "accepted fills keep decision order ..." |
| D | `cash_before` is set to the recorded final cash | "accepted fills keep decision order ..." |
| E | Membership-only or lifetime-only snapshots do not activate the clock | "availability requires declared sessions ..." |
| F | Plan states `declared` and `disabled` collapse to `omitted` | "fact-free experiments keep their bar-native clock ..." |

In every probe, the other two files stay green.

## Bundle files at 830ebf67, frozen lib (shared machine)

All 50 tests and 376 expectations pass in both modes, with no failures, errors
or skips.

| File | debug 0 | debug 1 |
| --- | --- | --- |
| activation-and-session-calendar | 7.8 s | 8.6 s |
| affordability-and-reason-codes | 1.4 s | 1.6 s |
| context-planes-and-strategy-state | 6.1 s | 7.0 s |
| execution-and-target-semantics | 2.7 s | 2.6 s |
| fact-inspection-and-calendar-adapters | 4.0 s | 3.6 s |
| plan-and-result-disclosure | 6.7 s | 7.0 s |
| provider-knowledge-and-timing | 13.5 s | 14.0 s |
| units-price-basis-and-universe | 3.2 s | 3.6 s |
| valuation-and-terminal-outcomes | 16.2 s | 16.0 s |

The accept-as-is items from round 1 are unchanged. The reported P3 and P5
reconciliation gaps still go to LDG-3303.
