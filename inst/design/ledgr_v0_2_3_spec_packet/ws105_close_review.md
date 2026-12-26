# WS105 independent close review

Role: record, non-binding.
Status: accepted under delegated intermediate acceptance.
Authority: [Cut 55 and LDG-3408](tickets.yml) govern.
Codex used the delegated Type 1 brief with fresh Claude CLI Fable at
high effort. Distinguish lawful absence from corruption on every
evaluation route and check cardinality before downstream reconstruction.
Read only against 2d08ee69 plus the working tree. Codex ran the probes.

## Round 1 · NEEDS_TYPE_2

- F1 confirmed. A sweep marked DONE with evidence availability set to
  false and a training evaluation with a contradictory terminal status
  both refused. Replacing just ledgr_check_evaluation_completion with
  a no-op in a disposable installed namespace let both through. Added
  [sweep](../../../tests/testthat/test-persistence-completion-evidence.R)
  and [training](../../../tests/testthat/test-native-selection.R)
  witnesses for the two classed refusals.
- F2 confirmed. The writer emits nine score rows per evaluation,
  including undefined values. Deleting the criterion row and then
  all metric rows left extraction available. See the Type 2 review below.
- F3 confirmed. The reader published a list containing a null ID
  for a present record. A producer with completion inspected its stops.
  Require known IDs in that case, preserving known empty and the
  unavailable sentinel for absent evidence.
- F4 confirmed. A test evaluation with a substituted stopped ID could
  contradict its committed run. Compare ordered IDs, availability of
  assumptions and all five valuation flags on strict reads. Reuse
  grouped stop evidence and summaries, including stops before the
  first decision. See the [linked-run mutations](../../../tests/testthat/test-selection-status-and-eligibility.R).

The reviewer accepted the key checks, typed projection, rollback,
fold states and natural-key measurement. The pre-existing per-candidate
save loop belongs to WS106. The cost of the distinct seed checks is
recorded in the [baseline](cut55_baseline.md#ws105-evaluation-layout).

## Focused Type 2 · F2

Fresh Claude CLI Fable at high effort challenged which missing scores
are lawful on a shared file, from inspection through promotion. It
recommended exactly one row for each of the nine metrics per recorded
evaluation. Uniqueness, domain and full-key membership already hold,
so one total count comparison suffices. A missing evaluation on a fold
that never returned a test and an undefined value in an existing row
remain distinct. A missing selection criterion in session metadata is a
separate question from deletion of a score row.

Codex reproduced the consequence on Windows R 4.6.1, installed debug
build over 2d08ee69 after the F1, F3 and F4 repairs. Use selection_walk
and selection_copy in the native selection test. On the verified copy,
open and extract fold 1. Delete the two training sharpe_ratio rows
for fold 1. Extract again from the existing and a fresh locator and
promote the latter as missing. Both returned NA instead of 9.165151
(printed). The committed promotion context recorded train, sharpe_ratio
and NA. This is a structural completeness check only. It cannot detect
an edit that substitutes another valid score.

The installed rerun passed native selection, completion evidence, fold
evidence, selection status and walk-forward lifecycle. With debug off,
all 27 retained columns again matched the 450 reference rows, including
the order, with identical score tables on reopen, by ID and repeat.

For a nonzero test-side control, use the selection-status valuation
fixture with eleven sessions, eight initial prints at 100 then three
missing, an order before January 8 and the test ending on January 11.
The test reported two frozen sessions, maximum weight 0.1 and final
value 100. Its scores matched exactly after verified copy and reopen.

The maintainer accepted [D4](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d4-complete-walk-forward-metrics).
Removed the unscored print path and required the registry count after
independent run verification. Kept the separate criterion metadata
rule in LDG-3411. The absence of a criterion in today's public writer
does not authorize retiring that explicit requirement.

## Renewed Type 1 · PASS

Fresh Fable at high effort accepted F1–F4 subject to the installed
nine-topic run. It passed, including the missing-row mutations on
intact and failed-scoring sessions. The two-row deletion above now
refuses on both by-ID readers, open and the original locator.

O1 confirmed with selection_walk on the same installed build. Without
availability rules, training reports an extension (current), the test
reports none (NA). Keep the recorded distinction from the existing
producers. WS11a should disclose availability per role when presenting
comparisons. O2 stays with LDG-3411 as above. O3 records that the
order of checks is established by inspection. Both faults refuse with
the same class. Codex accepted the framing, findings and WS105.
