# WS98 · Independent close review

Type 1, fresh Claude CLI Fable, high effort. Brief drafted by Codex
for the maintainer, provisional. Review by inspection. Codex executed
the checks separately. Scope is [LDG-3397](tickets.yml) and the
[WS97 driver follow-up](ws97_close_review.md).

## Round 1 · CHANGES_REQUIRED

No product defect or design escalation. The reviewer traced both roots,
indicator identities, source and context checks, repeat before mutation,
attempt cleanup, copied linked tests, operational errors and optimization
shapes. Two evidence requests.

1. **F1, record the test outcomes and remaining cross-owner failures.**
   The ticket evidence and debug comparison landed during review. Added
   the exact topic filter, final counts and disposition of three freshly
   reproduced [outstanding controls](../../../dev/identity/run.md#installed-tests-and-outstanding-controls).
   Keep PARAM-1 open. No package test was skipped.
2. **F2, demonstrate the owned scalar equivalence.** The original test
   replaced the named window with a plain integer before repeating.
   Made the two inputs explicit, compared the effective hashes and
   derived IDs, and made strategy dispatch fatal on repeat on both
   clocks. Also checked derived IDs and fills separately for type,
   zero sign, class and name. The [revised topic](../../../tests/testthat/test-native-run-parameters.R)
   passed 182 checks.

Other observations retained. Changing an indicator object by hand after
construction is outside the authoring path. Only read value fields after
hydration because R can partially match a fingerprint. A change to DuckDB's
null-byte message could surface the raw driver error, still a refusal.
Explicit state reconstruction verifies the inputs even for a terminal
run since it can replace derived projections. Ordinary result reads and
run lists remain independent of parameter payloads.

## Round 2 · Focused CHANGES_REQUIRED

Fresh high-effort Fable passed F2. F1 still needed the other 32 test
files, especially pulse inspection and sweep callers. Ran the complement,
corrected the scratch installation and exercised the classed schedule
refusal alongside the original mixed-cadence behavior. All 81 files now
have [installed outcomes](../../../dev/identity/run.md#installed-tests-and-outstanding-controls).
The three separate controls remain assigned. The native run test also
links to the contract by rule group.

One identity consequence for acceptance. The existing walk-forward draw
formula (R/walk-forward-identity.R:106–114) now receives typed role
fingerprints (R/walk-forward.R:497). The seeded control moved from
945,691,603 and 1,249,728,895 to 1,771,731,514 and 252,305,061. Selection
and execution agree. The coordinated seed and marker change remains in
LDG-3398. No new product or design finding.

## Round 3 · Focused PASS

Fresh high-effort Fable verified F1 by inspection. The file set, totals,
reruns and receiving tickets reconcile. The revised schedule case preserves
the due-query and display checks. No unresolved blocker or design concern.
The reviewer did not execute the suite. Codex separately compared the 154
R source files in both scratch trees with the working tree (only comments
differed) and reran the four initial documentation topics after the help
edit (556 checks, unchanged). The maintainer accepted WS98 and the draw change.
