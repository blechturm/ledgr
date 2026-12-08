**Verdict: PASS_AFTER_PATCHES**

All the patches below change records only, so the sequencing rule's rerun clause doesn't apply. I found no product defect in e9baeb53. Two LDG-3329 record obligations are missing, and three small record fixes are needed. I did not reopen the 2026-12-08 dispositions: keeping e9baeb53, the separately accepted registered warm Sharadar miss, the 5% maintainability exception and the no-rerun instruction.

## Findings

**F1 — Medium: remaining options and the WS14 decision are not recorded.**
- **Where:** `dev/bench/v0_2_3_cut33_snapshot/evidence/final-reprofile.md` (the whole record; stage data at lines 57–93), and the LDG-3329 evidence in `tickets.yml` around lines 12655–12682.
- **What's missing:** LDG-3329's third acceptance item asks the record to "Record remaining options and disposition, not a second-pass cut". `macro_plan.md:1796-1801` makes a second bounded pass depend on a named remaining bottleneck brought to the maintainer, or on a recorded disposition followed by release rehearsal. The reprofile has the stage costs: full-history valuation/settlement 8.37 s, publication 7.26 s, features about 4.6–4.85 s, history/facts about 3 s, and Sharadar two-worker setup. It never ties them to the unticketed follow-ups at `macro_plan.md:1803-1829` (publication, seal-metadata scalars, hydration sort, ingest), or to bounded history and sweep reuse. It also doesn't say who decides next.
- **Failure scenario:** WS61 closes with WS14's next step implicit. A second pass could start without the required named-bottleneck input, or rehearsal could start without a recorded disposition.
- **Remedy:** add a short "Remaining options and disposition" section built from the existing reprofile numbers. List each named residual with its route, and say the choice between a second pass and rehearsal goes back to the maintainer (or record their choice). No new measurement is needed.

**F2 — Medium: LDG-3328's identity deltas are not listed.**
- **Where:** `evidence/README.md:161-197`, `admission-parity.csv`, `NEWS.md:9-10`.
- **What's missing:** LDG-3329's third acceptance item says "record accepted identity deltas from LDG-3328 alone". LDG-3328's fifth item allows only "named root, marker, fingerprint and dependent identity fields" to differ. The cut's `identity_and_release_impact` asks for the run, configuration, feature/reuse and session differences that consume the root. The committed record only says "138 match directly; 30 checked after validating and normalizing generated IDs". It never names which fields differed between the rule-4 and rule-5 arms. Those would be: snapshot root, `hash_rule_version`, schema 127→128, format fingerprint, `config_hash`, default run IDs, walk-forward `experiment_hash`/`session_id`, and any feature/reuse keys. NEWS says only "identities that depend on them change", where the rule-6 bullet at `NEWS.md:30-33` names its fields.
- **Failure scenario:** at WS3 peer reruns or the lake rebuild, nobody can tell expected identity drift from unexpected drift. An unexpected change could also be hiding among the 30 normalized surfaces.
- **Remedy:** list the differing fields from the comparator output you already have, with no rerun, and state that nothing else differed. Optionally name the same fields in the NEWS bullet.

**F3 — Low: garbled characters in the final record.**
- **Where:** `final-reprofile.md:84,86,88`.
- **What's wrong:** six table cells contain double-encoded `â€”` where `—` was meant. The file is still valid UTF-8, but the text is corrupted.
- **Remedy:** replace those cells with `—` or `n/a`.

**F4 — Low: the tiny-bars exception isn't explicitly carried to e9baeb53.**
- **Where:** `tickets.yml:6029-6040`; the cold open goes through `R/snapshots-list.R:220` → `ledgr_snapshot_info` → the new `ledgr_snapshot_read_header`.
- **What's missing:** the exception names exact 41e0dccf, and the record says the brace-only change carries it to 6f8e7012. Nothing says the same for e9baeb53, whose cold open now reaches the refactored reader. The SQL there is byte-identical and one duplicated `dbIsValid` is gone, so a timing change is implausible.
- **Remedy:** add one sentence saying the disposition carries to e9baeb53 because the cold-path SQL and the rule-5 code are unchanged.

**F5 — Low: no formatting-lint result recorded for e9baeb53.**
- **What's missing:** the blocking hosted lint job already failed once in this cut, on c291456d. I read the touched R and test lines against `.lintr` and found no likely brace or spacing finding, but nothing is recorded.
- **Remedy:** record a local `tools/run-advisory-lint.R` pass, or make integration conditional on a green hosted full tier, as was done for 6f8e7012.

## What I checked and found clean

**Scope of the patches**
- The final record patch touches only `evidence/README.md`, `final-reprofile.md` and `tickets.yml`. No product or test change follows e9baeb53, within the supplied diffs.
- The admitted-intermediate-to-candidate patch touches only the three metadata/feature R files and two test files, as claimed.

**Shared header reader**
- `ledgr_store_assert_current` checks `dbIsValid` first, with the same class and message (`R/store-gate.R:154`). Public info therefore keeps its order: invalid connection → current store → ID → not found.
- The public SQL is byte-identical, and the counts, types and off-session count are unchanged.
- The feature path's order is: invalid args → current store → ID → not found → SEALED → stored hash → start/end. A malformed or missing `meta_json` still ends in the `ledgr_invalid_snapshot` start/end refusal, because the parse is wrapped in `tryCatch` (`R/snapshots-info.R:159-168`).
- The new test pins classes, messages and order, including the stale store winning over a bad ID. The assertion count adds up: 8,084 + 13 + 1 = 8,098.
- Every caller inherits the change: run, sweep (2), history, walk-forward, folds, inspection (3), pulse and precompute (2). The independent entry check in `ledgr_feature_contract_check` is kept, and nested holds are safe.
- The dev witness, `check-warm-metadata.R`, counts are consistent: 1 read / 0 counts now, versus 2 / 4 before.

**Seven shapes**
- LDG-3329 does one one-row read and one scalar parse per preparation call, with no new loops. It removes duplicate work (shape 5). This is a code-quality gain, about 35→11 ms (dense) and 50→13 ms (Sharadar) per call. It is not a timing pass: end-to-end savings were ≤1.05%.
- Rule-5 R loops run over fixed projections, or over n/400k batches with a stated reason.
- Digests go into a local pre-sized vector (no shape 7).
- Key validation is setwise SQL (no shape 6).
- There are no per-row frames or per-row JSON. The instrument and counted-quarantine framing is retained as accepted.

**Rule 5**
- Pins: independent literals and an independent R reference helper.
- Hostile settings: temp and main operator-shadowing macros, `default_order`/`collation`, `errors_as_json`.
- The canary runs once per generation, and seal leaves the snapshot CREATED with no proof.
- Split mode binds the hash to the attached catalog, and a failed hash removes the proof.
- Thread policy: there is no `threads` anywhere in `R/`, sibling and split thread settings are witnessed, and `SET threads` exists only in the harness.
- Store schema 128 and rule 5 are in the fingerprint. Schema 127 refuses as `older` and marker 4 refuses. The contracts at `contracts.md:1030-1046`, `:1650` and `:3648` match.

**Evidence**
- I checked every median and percentage in the tables against the tickets entries.
- Reusing the A/A record is valid under `check-pairs.R`, which requires the same base commit and the same workload.
- The 96/96 and 24/24 slot counts and the 12-pair counts are consistent.
- Cold and warm, and run and sweep, are reported separately. Parent and workers are attributed separately, and cold verification is excluded from sweep wall.
- The exceptions and the disposition read the same in the cut decisions, the tickets evidence and `final-reprofile.md`. Neither diagnostic supersedes the registered record.

**Routing**
- WS3: `final-reprofile.md:139-142` and `macro_plan.md:1845`. It would help to echo this as a separate line in the close record.
- Lake rebuild: the cut's `identity_and_release_impact` and `macro_plan.md:149-154,319`.
- Rule-5 engine-dependency reassessment goes to WS13 (`macro_plan.md:898-901`).

## Observations (not findings)
- In the focused Sharadar confirmation, the median peak working set rose by 96.8 MiB (1,515.8 → 1,612.6). Other records show at most about 18 MiB. Memory isn't an LDG-3329 gate; consider a one-clause note.
- `decisions.md:26` and `:66` still say "Rule 4 remains current" / "Current rule-4 identity". The ticket moves these rows at cut close, so this is a reminder for close bookkeeping, not a defect.
- The README's H1, "LDG-3328: installed cold attempt 1", now heads the whole cut's evidence.

## Limits
This was a read-only review with no Git or tool runs. I took the three patches as the exact diffs you described. I didn't check hosted CI, the `.scratch` artifacts or the private comparator outputs.
