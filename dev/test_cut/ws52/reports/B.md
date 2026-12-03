Bundle B / WS52 / LDG-3297, review round 1 fix pass.

All B1-B11 findings are fixed. The product and old tests are unchanged;
no commit was made. This pass does not authorize retirement of old blocks.

| File | Blocks / claims | Lines | Fast debug 0 | Fast debug 1 |
| --- | --- | ---: | ---: | ---: |
| test-fold-preparation.R | 0653-0655; 3 fast | 48 | 0.16 s | 0.17 s |
| test-fold-context.R | 0660-0671; 6 fast, 6 review | 239 | 0.39 s | 0.36 s |

Times use fresh installed-build processes, serially, with the control-plane
profile selector. Context review takes 12.97 s (debug 0) and 13.66 s
(debug 1). Preparation has no review blocks. All 15 blocks pass without
skips in both debug modes. Both files meet the 1 s fast aim.

The duplicate-axis witness now calls the fold validator form and is anchored
to strategy outputs. A predicate-acceptance probe produces two assertion
failures in that block. Alias binding and input-mutation witnesses defer
first reads until after the competing binding/input edit.

Surface reference, feature projection, invariant and lookahead duplication
is removed (0650-0652 and all three B selections): A's exact full intents
already include every projected feature cell. A owns that reference and its
placement. B owns context_retained and the two non-fill scenarios. Every
shared invariant rule, including opening and disposition lots, runs on each
B reference scenario. Each has one shared lookahead block in review. The
closure-built non-fill definitions run uncached, with their own bars/facts;
no file-local frame cache bypasses the self-contained-reference gate.

Seven preparation and three context refusal cases were executed on the
installed pin outside the worktree. Their capture sources and digest
manifests, verified selectors, two refusals.csv files and provenance are
deliverables. All ten pin cases refuse, and the candidate matches every
literal message and class chain. No accepted difference or class-only
fallback is needed. The existing duplicate-axis pin record stays unchanged.
Preparation now has one frozen CSV; context has nine. The shared helper is
unchanged. Claims 0650-0652 are removed; 0654/0655/0669-0671 are added. There
are 15 B claims, and the claims-index generator passes.

The final fault preview ran five clean debug/bound combinations first,
then all 39 registered conditions (36 fault names, including both controls),
on these two files alone. Every harness install succeeds. There are 22
attributable detected conditions in the union. Preparation's relevant preview
credits 18 of 27 conditions; context's credits 16 of 25. Both missed faults
remain detected by assertions (0668 for move growth; 0663 for non-fill
history at bounds 1 and 65536). Both negative controls get no detection
credit. Generic errors and reach alone get no credit. Preview and mapping
credits now point to this pass's final raw outputs.

All 99 original rows remain mapped. The two exact primitive replacements
(0666/0667) are unchanged; 97 old scopes remain retained. Each retain's
specific distinguishing assertion, input, oracle and gap is recorded in
[preparation mapping](../mapping/preparation.csv) and
[context mapping](../mapping/context.csv); those rows remain the per-block
retention inventory. Reclassification of the 97 retains is:

| Retain reason | Preparation | Context |
| --- | ---: | ---: |
| Convertible negative witness, deferred to in-place conversion | 17 | 11 |
| Reference/refusal extension deferred to in-place conversion | 16 | 14 |
| Fold-core inspection / price-independent buyability gap | 1 | 1 |
| Existing non-fold owner | 7 | 30 |

Every former missing-record reason was rescanned (33 preparation, 25 context).
Ownership/count/order witnesses need conversion, not a pin record. In
particular preparation-site counts, lazy-column force/enumeration counts and
single hold ownership remain convertible negative witnesses. Inspection's
P1/P2-only probe and no-write rule and LR-06 buyability are fold-core retains.

Decisions: no pin/product difference was exposed. Retirement of the 97
complete old scopes stays with LDG-3298; the cross-route, history and worker
matrices need broader coverage than these small selected cases. Deferred
negative conversions are explicitly identified rather than blocked on
nonexistent pin counts. All scratch, raw fault outputs, timing/probe scripts
and results are under C:/Users/maxth/ledgr-wt/ws52-out/b/fix1; only pin refusal
records are in the designated refusal directory.
