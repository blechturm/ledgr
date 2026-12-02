# R6 re-review: bundles N1 and N3, integrated state b4d4a680

Verdict: CHANGES_REQUIRED

What I checked:
- The answers in `reviews/N1-response-1.md`, `-2.md`, `N3-response-1.md` and `-2.md`, against
  `FIX_BRIEF_1.md`, `FIX_BRIEF_2.md` and the diffs `3f9082e1..b4d4a680` and `fc67264a..ebc0a931`.
- Every N1 and N3 ledger row that is merged, absorbed or narrowed, by script: 85 rows in N1 and 53
  in N3. Every assertion the ledger writes as code exists in its target block. Every claim end
  agrees with `tests/claims.yml` and with the in-file declarations.
- The headers' anchors, pointers and blocks all exist. No helper is dead.
- Debug 0 against `cut29-lib`, one R process: `test-snapshot-bar-validation.R`,
  `-point-in-time-facts.R`, `-off-session-bars.R`, `-open-and-trust.R`,
  `test-verification-store-and-codebase-gates.R`, `test-documentation-example-style.R` and
  `test-result-standard-metrics.R` all pass with no skips.
- I did not run `test-snapshot-identity.R` or `test-json-durable-bytes.R`. Their child probes run
  `pkgload::load_all`, which the brief forbids.

## Earlier findings

| Finding | Status | Where / reason |
| --- | --- | --- |
| N1-1 | fixed | `test-snapshot-bar-validation.R:858` is LTB-1447 (fast; the seven seal cases with their original inputs restored). `:926` is LTB-0222 (review, durable ingest only). The LCL-0220 split was accepted by the maintainer on 2026-12-02. The hash merges stay fast in LTB-1448 (`test-snapshot-identity.R:2233`). The CSV merges stay fast. |
| N1-2 | fixed | No N1 merged or absorbed row has an empty `assertion`, and every code assertion exists in its target. LCL-0035's counts are restored (LTB-0042), and so is LCL-0224's single NDJSON write (LTB-0226). LCL-1420's scope is restored. The LCL-0023 narrowing was accepted by decision. One stale end remains: new finding N1-N3. |
| N1-3 | fixed | Every review marker has its own reason, and the reasons I read are true. |
| N1-4 | stopped; the reason holds | LTB-0245 is still at `test-snapshot-open-and-trust.R:405`. The work input names no receiving owner, and the target is F5's file. Neither fix brief assigns it, so it is still open for the integrator. |
| N1-5 | partly fixed | The dead PIT helpers are gone, and `pit_consistency_days` and `make_snapshot_with_data_seal` are shared. Identical duplicate definitions remain: new finding N1-N2. |
| N1-6 | fixed | The headers list only the anchors their blocks declare. Every pointer names a file and block that exist. |
| N1-7 | fixed | The ZZZ bar is appended and the BBB low > high case is back. `skip_if_not_installed("pkgload")` is back at `test-snapshot-identity.R:1606` and `test-json-durable-bytes.R:220`. LTB-0256's invocation is the original one, without `--vanilla`. |
| N1-8 | fixed | LCL-0025 and LCL-0247 are plain sentences with no ticket words or references to removed claims. |
| N1-9 | fixed | The preview credits only current N1 blocks. `reports/N1.md` names the four faults with no N1 detector and `reused_lookup` (now detected by N3's LTB-0196). |
| N1-10 | mostly fixed | The five refusal blocks now declare `negative`, and the history-word comments and helper names are gone. Acceptance-test labels remain in run and snapshot IDs: new finding N1-N4. |
| N3-1 | fixed in N3's ledger; open for the integrator | N3 and N1 both record `LCL-0547:absorbed>LCL-0252`, and LCL-0252's scope (`claims.yml:1375`) holds the handle-validation clauses. `ledger/integrator.csv:6` still records `absorbed>LCL-1604;LCL-1605`. |
| N3-2 | fixed | `fixtures/schema-version-literal-census.csv` is byte-identical to the base. LTB-0270 is back to the full per-line `grep` and the `file:line` comparison (`test-verification-store-and-codebase-gates.R:41-56`). |
| N3-3 | accepted by decision; anchor stopped, and the reason holds | Maintainer decision 1 (2026-12-02) set the four-article population, and the block passes. The contracts.md anchor for the lint rules still does not exist; adding it is the integrator's work. |
| N3-4 | fixed | LCL-0543 and LCL-0545 are recorded `kept`. The same mislabel appears on two other rows: new finding N3-N2. |
| N3-5 | fixed | The pointers name `test-persistence-current-format.R` LTB-0263, `test-snapshot-identity.R` LTB-0254 and `test-result-fills-and-sweep-restoration.R` LTB-1844, which all exist. |
| N3-6 | fixed | The claim scopes and the PBO title are clean. |
| N3-7 | fixed | LTB-0485 is fast and declares LCL-0475 (`test-result-standard-metrics.R:1030`). The two moves from review to heavy are recorded and were accepted by decision. |
| N3-8 | fixed | `reports/N3.md` names `write_in_loop` as lost. |
| N3-9 | open for the maintainer | Fast time is 6.96 s against the 7 s target. LTB-0331's move to review is still undecided. |

## New findings

**N1-N1 (major)** `test-snapshot-identity.R:113-117`. Round 2 changed the shared helper
`rule4_test_snapshot` to open `":memory:"` instead of a `tempfile` DuckDB store. N1's answer
describes this as LTB-1448's speed change ("pure root comparisons use separate in-memory stores").
- The same helper also builds every case of LTB-0249, the review-profile production rule-4
  conformance corpus (`:795-999`): baseline, insertion order, the threads = 2 and block-boundary
  cases, Unicode, numeric, facts and mutation.
- At the base (`test-snapshot-hash-rule4.R:37`) the corpus ran on a file-backed store, which is
  what production uses.
- So the setup of a kept review block changed with no reason given, and neither the report nor the
  response discloses it.
- Fix: give LTB-1448 its own in-memory helper, or add a `path` argument. LTB-0249 should keep
  `tempfile()`.

**N1-N2 (minor)** Duplicate helper definitions remain in N1's own files.
`availability_test_bars`, `availability_test_sessions`, `equity_corporate_action_bars` and
`equity_corporate_action_rows` are each defined identically in both `test-snapshot-identity.R` and
`test-snapshot-point-in-time-facts.R`. `availability_test_bars` and `availability_test_sessions`
also have a third copy in `test-availability-facts.R`. Round-1 decision 8 says to remove duplicate
definitions. Fix: define each once, in N1's helper section.

**N1-N3 (minor)** `ledger/N1.csv`, the row for `test-pit-consistency.R:1098`, still says
`LCL-0234:kept`. LCL-0234 is no longer in `claims.yml`: the integrator recorded it as
`absorbed>LCL-0262`. Fix: record the same end in N1's ledger.

**N1-N4 (minor)** `test-snapshot-open-and-trust.R:38,40,63` use the old acceptance-test label in
IDs: `"at8_snapshot"`, `"at8-run-1"` and `"at8_snapshot_clean"`. Decision 8 rules out ticket words
in run and snapshot IDs, and the block compares these runs only with each other, so nothing frozen
depends on the strings. Fix: rename them, for example `restart_snapshot` and `restart-run-1`.

**N3-N1 (minor)** `test-verification-release-gates.R:26` (LTB-0513, review). Three fast blocks from
`test-release-coverage-branches.R` were merged into this review target:
- `:26`: the default retry budget is 1 and the collector succeeds on its third attempt.
- `:67`: an exhausted budget propagates the failure.
- `:79`: ordinary coverage clears and restores the CRAN environment variables.

Each took about 0.01 s and needs no workers, real data or durable runs. They left the fast lane by
merging, which round-1 decision 4 forbids. Fix: put them back in a fast block. Only the
child-process trace isolation stays in review.

**N3-N2 (minor)** `ledger/N3.csv` records `LCL-0134:absorbed>LCL-1522` (`test-run-compare.R:437`)
and `LCL-0474:absorbed>LCL-1726` (`test-setwise-scale-repairs.R:55`). Both claims still exist and are
declared by surviving blocks (`test-persistence-run-lifecycle.R:383` LTB-0134 and
`test-context-feature-path.R:368` LTB-0484). Under decision 5 their end state is `kept`. Fix: record
`kept`.

**Notes for the integrator (not findings against N1 or N3):**
- `ledger/integrator.csv:6` still names LCL-1604 and LCL-1605 for LCL-0547; it should name LCL-0252.
- LTB-0245 has no assigned receiver.
- The activation half of LCL-0023 is detected only by N6's heavy-protocol LTB-1913, which takes it
  out of both ordinary lanes.
- N1's fast time is 16.1 s against its 12 s target, with nothing left that can move. It needs the
  quiet-host re-time.
