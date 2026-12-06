# Workstream 57 close review

**PASS_AFTER_PATCHES**, independent clean-context Claude CLI, Type 1, high
effort, `e3c48034..07f8e18d` (2026-12-06). Source-only review: reviewer R
execution needed permission and did not run. No product-behavior regression
found. WS58 and WS59 were not reviewed.

| Finding | Severity | Required disposition |
| --- | --- | --- |
| F1: active peer internal oracle still invokes both former projection helpers | Medium | Adapt the single caller to direct projection; its fixture's pulse and substrate axes must agree. Keep broader peer repair out of WS57. |
| F2: terminal debug append checks no longer validate across blocks | Low | Keep one sequence/time boundary for debug publication, seeded from existing durable opening evidence; do not restore the production copy. |
| F3: explicit precompute holds the source matrices, dimnamed projection copies and the public payload together | Low | Keep the plane records, discard the unnormalized matrices before making the payload, and preserve the original unnamed row values. |
| F4: contract describes an implicit payload that no longer exists | Low | Route descriptive wording only to LDG-3325; keep the GC-before-worker-staging rule. |
| F5: production-to-debug change wasn't recorded plainly | Record | Fresh completion is validated in debug; recovery's validation of stored input remains in production. |

Clean on source: concrete-ID and plane order, empty and duplicate refusal;
header-only ordering, mixed rank and knowledge precedence and interval
coverage; score-row shape and order; last-decision carry and timestamp
formatting; risk refusal predicates; one-block drains, capacity condition,
rollback, recovery and stored-prefix checks; unchanged test/fixture/oracle
files. The per-fact mixed membership loop has a genuine sequential
dependency. Reviewer agreed the intended feature-engine digest change
does not move the store-format fence.

Outside scope: closed timing protocols still refer to the former helpers;
leave those historical inputs alone. The separate per-row timestamp work
in `R/derived-state.R` was not part of this subtraction.
