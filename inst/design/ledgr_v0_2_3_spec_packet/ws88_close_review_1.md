# Workstream 88 close review, round 1

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent full workstream close review. Codex drafted this brief at the maintainer's request under delegation. Review framing is provisional.
Can Cut 52 WS88, LDG-3381 close as implemented at fe318121 against fc18de5c? Verify the acceptance inputs as well as the implementation. Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml at WS88, LDG-3381 and Cut 52 including the product boundary and 2026-12-22 measurement amendment. Read contracts.md (state reconstruction, terminal evidence, identity and execution), helper bundles synthesis v2 S15/D6/U1 and relevant strategy reproducibility synthesis limits. No sandbox or hostile R remit. No new compatibility paths. Full timing and H1 are reserved to LDG-3385. Verify the per-workstream economics, counts, seven shapes and rule 17.
Review R/backtest-runner.R, derived-state.R, public-api.R, run-finalize.R, snapshot-source.R, condition-reference.R and strategy-bindings.R and their callers. Inspect tests/testthat/test-state-reconstruction.R, test-persistence-completion-evidence.R, telemetry and recovery cases, generated help, vignettes/experiment-store and dev/bench/v0_2_3_cut52_helpers/README.md WS88 with handoff.R. Independently challenge realistic supported cases, including no research code or packages on store-only publication, identity and status controls, lock/staleness, exact terminal proof and state, one transaction and rollback, repeat repair and Cut 51. Cite concrete evidence. The author observed 541 focused checks passing, installed handoff, debug comparison, economic and adversarial controls passed, check --no-tests --no-manual --no-build-vignettes --ignore-vignettes OK. Full installed debug suite running separately. Author owns execution and Git verification.
Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo. Return a concise disposition PASS, REVISE or NEEDS_TYPE_2. Number findings with severity, file:line, supported consequence and required correction. Keep observations and verification limits separate.

## Independent response

**Disposition: REVISE.** One finding needs an executed answer before close and one piece of evidence is missing. Everything else I traced in the implementation and acceptance inputs holds by reading; I ran nothing, so finding 1 is traced from the code, not reproduced.

## Findings

**1. Medium. The stored-config proof falsely refuses a valid committed fold when the config holds a mixed integer/double list outside the two parameter blocks.**
- **Where:** `R/derived-state.R:38-57`, reached from `R/derived-state.R:94-96` and `R/backtest-runner.R:394-398`.
- **Mechanism:** publication requires the nested-read config to rewrite to the exact stored bytes (`derived-state.R:53`). The comment at `derived-state.R:38-40` records that `[1,2.5]` reads back as a double vector and rewrites as `[1.0,2.5]`. The fix substitutes verbatim JSON only for `strategy_params` and `feature_params` (`:49-50`).
- **Uncovered input:** indicator `params` enter the config unchanged (`R/backtest-config.R:249`), and `ledgr_are_params_deterministic()` admits nested lists (`R/determinism.R:34-46`). So `ledgr_indicator(..., params = list(levels = list(1L, 2.5)))` is a supported config that cannot round-trip.
- **Consequence:** after a crash between fold commit and publication, both `ledgr_state_reconstruct()` and `ledgr_run()` raise `ledgr_run_hash_mismatch` on an untampered store. Because `ledgr_run()` routes every FAILED or RUNNING row with a completion row into this routine, the run ID can be neither finished nor restarted. Nothing is corrupted, but the message implies tampering.
- **Promise at stake:** S15 and `contracts.md:1970-1973` (valid committed completion finalizes).
- **Test gap:** the witnesses use list parameters only in strategy params (`test-state-reconstruction.R:415`), and the README's two-feature run uses built-ins.
- **Required correction:** reproduce with a user indicator carrying such params through both entry points. Then either make the proof independent of array simplification for the whole config, or bring the limit to the maintainer with an accurate refusal message and remedy. Add the case as a witness.

**2. Low. Call counts are recorded only for the store-only entry.**
- **Where:** `dev/bench/v0_2_3_cut52_helpers/handoff.R:54-88`; `counts.R:41-62` has no publication operation.
- **Gap:** the `ledgr_run()` terminal branch is the one WS88 path with a base comparator. It now runs a forced root recomputation (`derived-state.R:32`) after registration's own proof (`R/run-registration.R:136`), plus the config proof and replay. The measurement amendment keeps call counts at each affected workstream.
- **Required correction:** record matched counts for `ledgr_run()` on a FAILED row with committed completion on both arms, and carry any added work to LDG-3385.

## Verified by reading

- **One routine, one transaction owner:** both entries call `ledgr_recover_run()` (`public-api.R:232`, `backtest-runner.R:396`). Source re-read, forced proof, rebuild and writes sit inside `ledgr_store_transaction` (`derived-state.R:24-36`); attach and detach stay outside.
- **Refusals leave status and error intact:** the `ledgr_run()` branch returns before the exit guard is registered (`backtest-runner.R:394-401`).
- **Terminal proof:** status and completion agreement (`derived-state.R:82-92`), stop stage, reason and pulse (`run-finalize.R:129-146`), last fill (`derived-state.R:197-201`), and DONE against a recorded stop (`:107-111`). All three fold stop sites match the stage mapping (`fold-loop.R:362-369`, `493-503`, `573-581`; `fold-marks.R:280-291`).
- **Uncommitted attempts:** a `max_pulses` partial writes no completion (`fold-loop.R:897-905`), so it refuses with the `ledgr_run()` pointer.
- **Empty prefix (U1):** opening book and typed zero-row tables (`derived-state.R:142-151`); empty DONE still refuses (`run-finalize.R:94-98`).
- **Schedule counts:** recovery and the fold read the same `snapshot_sessions` table (`availability-provider.R:45`, `:347`). Telemetry upsert preserves clocks and adds none (`derived-state.R:125-139`).
- **No research code:** the publish branch uses only inert evidence checks (`strategy-identity.R:127-155`).
- **Acceptance items:** each maps to a test in `test-state-reconstruction.R:403-572` and `test-persistence-completion-evidence.R:166-172`; Cut 51 controls are retained at `:225-399`.
- **Counts and shapes:** `counts-87.csv` has 816 rows. The README walks all seven shapes under the manual's headings. I saw no change reaching a per-pulse or per-fill function, so rule 17 holds by reading.
- **Help and article:** the Rd, roxygen source and both renderings of the experiment-store article agree with the contract text at `contracts.md:3463-3498`.

## Observations (not blocking)

- `strategy-bindings.R:93-96` appends the "use `ledgr_state_reconstruct()`" hint to every version mismatch, including first admission and sweep recovery where no run exists.
- A CREATED row with a completion row makes `ledgr_run()` raise "Use ledgr_run()" (`derived-state.R:82-85`). This is only reachable on a contradictory store.
- Publication with an external snapshot source is untested; only split repair is (`test-state-reconstruction.R:314-399`).
- The WS88 tests exercise only the valuation arm of the stop check. I did not confirm that existing topics reopen risk or affordability stops.
- `tickets.yml` still shows LDG-3381 and WS88 as planned with empty evidence. The close commit must add result, command, source, environment and pointer per item, and the README section should name the candidate commit.

## Verification limits

- **No Git access:** I could not isolate the diff between fe318121 and fc18de5c. I reviewed the current tree, so "no identity, format, dependency or execution change" is unverified.
- **Nothing executed:** the 541 expectations, handoff, economics, version, debug-comparison, count and package-check results are the author's. The yyjsonr behaviour in finding 1 rests on the author's own comment.
- **Full suite outstanding:** the full installed debug suite was still running; close should wait for it.
- **Reserved:** timing and H1 belong to LDG-3385 and were not assessed.

## Author verification and routing

**Supersession, 2026-12-22.** The split-source disposition below describes
8f0055a0. The suite exposed a conflict with LDG-3368. At d89ef2a2 a failed
live source check again records FAILED before publication. Store-only
refusal and refusal inside publication still leave every row unchanged.
See [correction 2](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws88-correction-2)
and the [final review](ws88_close_review_3.md). F1 and F2 stand.

- F1 reproduced on fe318121 through both entries with an admitted custom
  indicator. Both falsely refused an unchanged config. The ordinary nested
  reader stays in place. If the stored bytes do not round-trip, preserve
  arrays as lists for identity only. Require byte equality before applying
  the existing config_hash(). No extra identity scheme or migration.
  A type-only edit still refuses. No DuckDB JSON extension is required.
- F2 accepted. See retry-counts.R and the matched table in the WS88
  correction in dev/bench/v0_2_3_cut52_helpers/README.md. LDG-3385 now
  names the live retry separately.
- Author finding. The earlier guard in run-registration.R could still
  mark RUNNING as FAILED on a missing external source before entering the
  shared routine. Reproduced by moving the source away. Determine whether
  completion exists before binding. Keep the existing guard for a fresh
  attempt. The split test now asserts unchanged rows on refusal and DONE
  after restoring the source. It retains all previous controls.
- A CREATED row with committed evidence now gets a contradiction message.
  The conditional version remedy explicitly applies only if the fold
  already committed. Keep that hint available on a live retry.
  Stage checks share the existing risk and affordability mappings.
- Verified the initial diff and ran the full installed debug suite
  (10,693 passed) and package check separately. See the close ticket for
  verification after correction. The close review precedes the status edit.
