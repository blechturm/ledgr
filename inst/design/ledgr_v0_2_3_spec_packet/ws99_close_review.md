# WS99 independent close review

Type 1, two fresh Claude CLI Fable sessions at high effort, read only.
Codex drafted the briefs for the maintainer. The maintainer accepted the review framing.
Codex ran the [installed checks](../../../dev/identity/sweep.md).
The [cut](tickets.yml) owns sequencing and the accepted same-ID rule.

## Round 1, NEEDS_TYPE_2 if retaining the expansion

**F1. Restore the accepted projection boundary.** The first implementation
used fingerprint keys on collisions and selected each candidate's matrices
at setup. That let different definitions sharing a concrete feature ID run
within one sweep. It changed a public refusal and exposed different names
on precomputed projections. The accepted Cut 54 focused review requires
the same-ID control across separate sweeps. The new behavior would require
Type 2 and a maintainer decision. Rejected it and took the reviewer's
first option, restoring the accepted behavior.

The reviewer found no other blocker after tracing admission, the two
draw scopes, worker tasks, marker checks, unresolved rows and independent
membership checks. The review was by inspection and sampled the wider
code and tests. The full final installed suite remained due.

## Round 2, focused PASS

A fresh reviewer confirmed F1 resolved with no design change.
R/sweep.R:290-300 and R/precompute-features.R:103-109 pass the actual
unique definitions to R/runtime-projection.R:118-135. The duplicate ID
refusal and shared projection remain intact. Removed the key substitution,
local slice and both extra engine bindings. The [factory test](../../../tests/testthat/test-native-sweep-inputs.R)
checks both refusals, different settings under one ID across separate
sweeps in a copied file, and the original hand-calculated equity on valid
inputs. The single-definition alias case remains separate.

Followed up the three nonblocking notes.

1. Refreshed stale source locations in the [census](../../../dev/feature_parity/census.csv).
2. Rechecked the installed engine against it. All 340 reachable helpers
   were classified, including 174 engine bindings and no unreachable ones.
3. Replayed the colliding factory under walk-forward. It raised
   `ledgr_invalid_runtime_projection` and retained a FAILED training fold.
   Preserved ordinary projection failure handling. Parameter, capture and
   duplicate-pair admission refusals still precede publication.

Codex completed the outstanding installed debug run on the corrected
build. All [13,911 checks across 82 files](../../../dev/identity/sweep_tests.csv)
passed without warnings or skips. Debug off and on matched on all 57
outputs across 12 workloads.

The review leaves the [two WS100 controls](../../../dev/identity/sweep.md#remaining-controls)
open. The maintainer accepted the correction and closed WS99.
