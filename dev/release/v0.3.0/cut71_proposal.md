# Cut 71 proposal · WS13 preparation: dependency-free test, terminal fixture, floor runner

Role: record
Status: draft
Authority: The maintainer authorized preparation through the ticket process
on 2026-12-28. Identifiers proposed: Cut 71, WS134, LDG-3461–3463. Only
tickets.yml registers. Source:
[WS13 readiness](https://github.com/blechturm/ledgr/blob/e82fd43e/dev/audit/ws13_prep/readiness.md).

Base: integration/v0.3.0. None of these tickets changes the product. They
are test, release-script and evidence work, so they run in parallel with M1
and WS11b. One exception is LDG-3463's acceptance, which needs the
integrated product.

## LDG-3461 · keep native-record coverage without TTR

The researcher-facing effect: the no-Suggests CI job is red on a valid
product, so dependency-free qualification cannot pass.
`tests/testthat/test-native-run-record.R:56` builds an ATR feature with
`ledgr_ind_ttr()` and has no guard.

- **Coverage:** keep the native-record claims covered without TTR. Use a
  native indicator in the setup and keep a guarded TTR case, or guard the
  whole test only if its claim is TTR-specific. The test owner decides by
  reading the claim.
- **Unchanged:** do not change any other expectation.
- **Witnesses:**
  - the file passes with TTR absent (`R_LIBS` without TTR) and with TTR
    present;
  - the minimal CI job passes on a dedicated-branch dispatch.

## LDG-3462 · migrate the terminal fixture and the floor runner; one diagnostic run

**Terminal fixture.** The release claim "terminal fixture on the committed
candidate" cannot be checked today. `terminal_release.R` fails at three
points, and `run_floor_checks.R:44-47` calls `tools/run-test-profile.R`,
which Cut 30 deleted.

| Line | Break | Migration |
| --- | --- | --- |
| 111 | Strategy reads `getOption()`, which strategy admission refuses (WS85) | The interruption mechanism the suite's own interruption tests use (`withRestarts`/`findRestart`) |
| 140–141 | Readers removed in Cut 58 | `summary(bt, what = "valuation")`, `summary(bt, what = "actions")`, which are value-identical on straight, reopened and resumed runs |
| 190 | `equity` gained `run_id` (LDG-3436) | Drop `run_id` in `comparable()` |

The floor runner calls the plain-suite command that replaced
`run-test-profile.R`.

**Diagnostic run.** Run the full fixture once on integration/v0.3.0 from a
clean install, in a machine-queue slot, **without `--accept`**. Record every
difference against `evidence/terminal_release/expected.json`:
- strategy identity and configuration identity, expected in all four
  identity arms;
- economic assertions;
- snapshot evidence;
- straight versus resumed comparisons;
- output schemas.

**Rules.**
- The original reference and its provenance stay untouched.
- An unexpected economic, snapshot or output difference is a finding for
  separate disposition, never absorbed.

**Witnesses.**
- The migrated fixture runs to its comparison step.
- A positive control shows the comparison still fails on a planted economic
  change.

## LDG-3463 · terminal identity transition (pending integrated product)

A dedicated, maintainer-authorized replacement of the identity values that
LDG-3462's strategy migration unavoidably changes (`strategy_source_hash`,
`config_hash`). The existing `--accept` path is hard-wired to LDG-3363 and
refuses.

- **Mechanism:** add a dated transition record beside the original. Do not
  overwrite.
- **Dependencies:** runs only on the integrated product, after Cuts 61–70.
  Final acceptance of the new values needs the full comparison evidence.

## Verification and boundary

- **Evidence:** test-only and release-script changes. Run the affected
  topic file, the dedicated-branch CI dispatch and the diagnostic fixture
  run. No product, contract, identity or format change.
- **Machine:** the diagnostic run is heavy and takes a queue slot.
- **Close review:** one independent Type 1 close after LDG-3462. LDG-3463
  closes separately at its acceptance.
- **Lint cleanup:** not in this cut. It follows integration of the affected
  surfaces as its own isolated, independently verified cut, kept blocking
  with no suppressions.
