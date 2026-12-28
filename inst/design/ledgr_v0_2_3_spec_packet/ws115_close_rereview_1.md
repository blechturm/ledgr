PASS_WITH_PATCHES

# Cut 58 · WS115 close re-review 1

Independent Type 1 review of `6a9f6ccb` on `cut58/track3`, focused on `0edae0b7..6a9f6ccb`. Provisional until the maintainer rereads the briefs and this review together. Ticket references below are to `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`.

| Finding | Disposition | Evidence and failure scenario |
| --- | --- | --- |
| F1 · Medium · LDG-3430 print, 28900–28902 | Closed | The print shows separate train and test lines, preserving timed bounds and retaining compact dates for day-aligned folds (`R/walk-forward-comparison.R:186–200`). The lifecycle case at `tests/testthat/test-walk-forward-fold-lifecycle.R:932–955` checks all four intraday endpoints and width 80. The date-only mutation failed one expectation. Rule group `contracts.md#contract-execution-walk-forward-folds`. |
| F2 · Medium · LDG-3431 unreadable headers, 28923–28926 | Closed | Domain and identity checks now distinguish fields (`R/walk-forward-list.R:68–100`). The status-only, empty-criterion and identity-damage cases retain the other readable fields, keep neighbours and refuse strict open (`tests/testthat/test-persistence-current-format.R:231–259`). Restoring blanket masking failed three expectations. Rule group `contracts.md#contract-persistence-current-format`. |
| F3 · Medium · LDG-3430 association, 28876–28882 | Closed | The seeded case compares complete per-fold key multisets and independently checks two distinct strategy and two distinct feature fingerprints (`tests/testthat/test-native-selection.R:67–157`). Replacing an unselected row with another, swapping two feature fingerprints and changing a held-out score each failed two expectations. Rule group `contracts.md#contract-execution-walk-forward-folds`. |
| F4 · Medium · LDG-3430 schema and view qualifiers, 28869–28875 and 28893–28899 | Closed | The filtered and headed views have a literal ordered schema and column classes, an explicit list-column exclusion, four UTC bounds from the fold, and role-qualified flags from score evidence and typed absences (`tests/testthat/test-walk-forward-fold-lifecycle.R:844–880`). The combined reorder/payload, moved test bound, changed training flag and filled alternative test flag mutations failed 4, 3, 2 and 3 expectations respectively. Rule group `contracts.md#contract-execution-walk-forward-folds`. |
| F5 · Low · LDG-3431 scoped fold count, 28911–28922 | Closed | The count groups only the requested snapshot's session IDs and still left-joins zero-fold sessions (`R/walk-forward-list.R:57–64`). On independent replay of the DuckDB plan probe, both queries returned 0 and 10. The old aggregate took 19,990 rows into 1,999 groups, compared with 10 rows and one group after the fix. The synthetic folds scan still reads 19,990 rows. Rule group `contracts.md#contract-persistence-current-format`. |
| F6 · Low · LDG-3431 WS119 handoff, 28927–28929 | Open | The handoff identifies both payload queries but omits normal access and registration gates for both snapshot holds and the reads at connection access and snapshot-header entry (`dev/audit/cut58/ws115/README.md:66–82`, `R/snapshot.R:54–75,112–115,152–172`, `R/feature-inspection.R:163–165`, `R/snapshots-info.R:106–107`). A whole-call hook recording the documented sites would leave ordinary reads unexplained. I observed two payload and seven schema-marker reads with both warm and cold snapshots, plus DuckDB keyword and catalogue queries on the cold path. Rule group `contracts.md#contract-persistence-current-format`. |

For F2, masking `opening_state_policy` on experiment-hash damage satisfies “unreadable fields.” The header verifier takes the opening policy directly as an identity input. It reads neither the displayed status nor the criterion string into the digest (`R/walk-forward-identity.R:272–283`, `R/db-schema-current.R:246–261`). A separate probe changed the digest to a different well-formed value and got a missing policy, intact status and criterion, and a classed strict refusal. A contradictory cold-start flag produced the same field mask and a classed metadata refusal. This reading needs no change to the acceptance line.

**Exact F6 patch.** Replace `dev/audit/cut58/ws115/README.md:66–74` through the sentence ending “opener and gate.” with the following. Keep the validation paragraph starting “Each returned header” on its own line.

```markdown
A whole-call DBI hook also sees the ordinary store gates. The outer snapshot
hold and the hold in `ledgr_feature_snapshot_header()` each check the
connection and register it, with a marker read at each step
(`R/snapshot.R:54-75,112-115,152-159`). Connection access and snapshot-header
entry each check the marker again (`R/feature-inspection.R:163-165`,
`R/snapshots-info.R:106-107`). Finally, `ledgr_run_store_open()` checks the
marker on the borrowed connection (`R/run-store.R:18-25`). In the probe,
a `dbGetQuery()` trace recorded seven `ledgr_schema_metadata` reads per call
with either an open or closed snapshot (`R/store-gate.R:129-143`). The cold
path also made a DuckDB keyword query
and a catalogue query during connection setup (`R/store-gate.R:240-243`,
`R/snapshot-source.R:17-21`). A missing cached catalogue name can also cause
a lookup during SQL prefix expansion (`R/snapshot-source.R:40-42`).

```

## New finding

**F7 · Low · Regression test references.** `tests/README.md:36–39` requires a nearby defect and ticket line. The new timed print regression at `tests/testthat/test-walk-forward-fold-lifecycle.R:932` and the corrected damage checks at `tests/testthat/test-persistence-current-format.R:231` omit the ticket references. A later reviewer looking for the regression's ticket has to recover it from review history. Insert these exact lines immediately before the timed test and above the damaged-header comment, respectively.

```r
# Regression for LDG-3430. Candidate comparison print dropped intraday fold bounds.
# Regression for LDG-3431. Discovery cleared readable fields when a header was damaged.
```

## Acceptance witnesses

| Ticket lines | Witness |
| --- | --- |
| 28862–28867 · Eager grouped build after verification | The live and strict reopen calls use the rows already in memory (`R/walk-forward.R:299–343`, `R/walk-forward-inspection.R:59–87,412–477`). `R/walk-forward-comparison.R:6–109` indexes by key and assigns the five role flags with a fixed-width loop. The lifecycle states test asserts live/reopen equality. |
| 28869–28875 · Schema, order and no payload | “the candidate comparison keeps every score state, selection source and qualifier on live and reopened rows,” `test-walk-forward-fold-lifecycle.R:844–880`. F4 replay detects schema/payload damage. `test-native-selection.R:691–692` checks the empty projection. |
| 28876–28882 · Association and origin | “the candidate comparison pairs each fold's selected training row with that fold's test and linked run,” `test-native-selection.R:85–157`. The score and fold tables plus separately opened runs supply expectations. F3 replay detects duplicated alternatives and crossed feature fingerprints. |
| 28883–28887 · States and parity | Lifecycle states test at `test-walk-forward-fold-lifecycle.R:794–929` covers observed zero, undefined, incomplete, withheld and unknown, previous with missing selection score, none, unseeded and anchored. The incomplete-test case at line 634 also pins held-out withholding and parity. |
| 28887–28891 · Failures and strict reads | Failed invocation at `test-walk-forward-fold-lifecycle.R:250`, failed scoring at `test-native-selection.R:225`, and the 21-case strict-reader fixture and test at lines 161–223, including removed metric rows. The strict link and D4 checks precede the builder call by inspection. |
| 28893–28899 · No criterion, views and counts | Atomic publish/projection case at `test-native-selection.R:451–493` clears the criterion and retains every alternative. Lifecycle states test at `test-walk-forward-fold-lifecycle.R:844–903` checks filtered and headed view qualifiers and counts from all received rows before tibble display truncation. |
| 28900–28902 · Print fields and return base | Lifecycle states test pins the compact disclosure, including tie rule and per-window opening equity. The timed case at line 932 pins UTC instants and 80-column width. The printer reports scores already present in its input. |
| 28911–28922 · Discovery scope, order and counts | “the session list holds the snapshot's sessions newest first with exact fold counts and flags damaged headers,” `test-persistence-current-format.R:179–229`, pins typed empty output, snapshot isolation, order and counts including `0L`. The paired F5 plan identifies the otherwise invisible aggregate scope. |
| 28923–28926 · Damage isolation and strict refusal | Same case at `test-persistence-current-format.R:231–259`. F2 replay and the separate wrong-digest and cold-start probe distinguish readable and unreadable fields. |
| 28927–28929 · Read boundary and copied file | The copied-file test at `test-persistence-current-format.R:264–310` checks identical output in a fresh process without TTR and verifies the file digest. The independent DBI trace confirms the two payload queries on its fixture. F6 patches the handoff. The integrated forbidden-read proof is sequenced in LDG-3439. |

## Seven shapes

| Shape from the optimization coding style | Outcome |
| --- | --- |
| One-row frame per element, bound at the end. | Absent. The comparison and list each manifest one output tibble. The header slices feed scalar validation and are consumed individually. |
| Full-table subset inside a loop over ids. | Absent. The comparison uses vector matching. Discovery indexes one header per session after one grouped SQL count. |
| Per-element parsing or formatting where a vectorised call exists. | Absent. Bounds alignment in the print uses vectorised formatting, and the four extrema supply the displayed values. Header identity verification is once per distinct session. |
| Per-row JSON on repetitive strings. | Absent. Both projections use typed columns, including typed session metadata. |
| Work computed and discarded, or recomputed on every call. | F5 closes the unrelated fold aggregation. The plan still scans the folds input. Projections reuse loaded evidence. The list checks row-local header integrity on discovery. F6 records the pre-existing delegate gates. |
| Quadratic validators. | Absent. The comparison uses grouped matching and a cumulative origin pass. Discovery performs one pair of checks per header. |
| Scalar writes into an environment-held vector. | Absent. The comparison and discovery write local columns, masks and vectors. |

## Scope and records

- The corrections touch display, discovery, their owned test and help entries and review evidence. The execution, identity, persistence and existing strict-reader producers are the same in this diff. Cut 58 sequence and ownership at ticket lines 12178–12225 hold. WS115 sits ahead of WS119, and LDG-3433 owns the store schema bump. No dependency, execution branch, cache, alias or migration enters this diff.
- NEWS at lines 31–43, `NAMESPACE:43,287`, `_pkgdown.yml:139–146`, help and the two contract rule groups cover the workstream's public surface. Strict refusal uses the existing condition indexed at `R/condition-reference.R:474,680`. Tests use the existing topic files, with no changed expectation relaxing a contracted outcome. F7 concerns the references in test comments.
- `git diff --check 0edae0b7 6a9f6ccb` reports a trailing blank line in the captured plan at `dev/audit/cut58/ws115/fold_count_r1_output.txt:113`.

## Test results

- R 4.6.1 reinstall into `E:/ledgr-tmp/c58/r3/lib` completed with `exit=0`. Log `E:/ledgr-tmp/c58/r3/lib/install-20261227-182321.log`.
- Debug-on UTF-8 topic wrapper, track `r3`, from the separate `topic-6a9f6ccb` reviewer copy. `SUITE files=4 tests=1557 failed=0 errors=0 skipped=0 warnings=0`. Log `E:/ledgr-tmp/c58/r3/logs/suite-20261227-182619-native_selection_walk_forward_fold_lifecycle_persistence_current_format_export_and_family_name_shapes.log`.
- Debug-on UTF-8 full suite, track `r3`, from the fresh `E:/ledgr-tmp/c58/r3/scratch/source-6a9f6ccb` copy. `SUITE files=85 tests=15812 failed=0 errors=0 skipped=1 warnings=0`. Log `E:/ledgr-tmp/c58/r3/logs/suite-20261227-182359.log`. The installed-parent case at `test-event-staging-and-parallel-sweeps.R:188` runs under R CMD check and skips under the development loader.
- Replayed all four controls and nine planted faults in `plant_r1.R`. Every control passed and every planted fault failed its test at the expected assertions. Log `E:/ledgr-tmp/c58/r3/scratch/plant-r1-rereview.txt`. The independent fold-count replay is at `E:/ledgr-tmp/c58/r3/scratch/fold-count-r1-rereview.txt`. The independent header and DBI probe is at `E:/ledgr-tmp/c58/r3/scratch/probe-ws115-rereview.log`.
- The source worktree remained clean. Both wrappers ran on reviewer copies because the filtered development loader can regenerate native bindings.
