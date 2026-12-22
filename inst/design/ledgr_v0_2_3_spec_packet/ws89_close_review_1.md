# Workstream 89 close review, round 1

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent full workstream close review. Codex drafted this brief at the maintainer's request under delegation. Review framing is provisional.
Can Cut 52 WS89 (LDG-3382 and LDG-3383) close at e2ef7c3b against 46a3c374? Verify acceptance inputs and code. Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml at WS89, LDG-3382/3383 and Cut 52 including the product boundary and 2026-12-22 measurement amendment. Check contracts.md strategy reproducibility and provenance, helper bundles synthesis v2 S7-S11 and S18 as revised by strategy reproducibility synthesis SR3-S9 and Sections 8 and 16. Focus on realistic supported research workflows. Preflight is not a sandbox. No transitive freshness, dispatch discovery, adversarial R or compatibility paths. Full timing, H1, teaching and release handoff are WS90. Check intermediate evidence, seven shapes and rule 17.
Review R/strategy-composition.R, strategy-identity.R, strategy-scope.R, strategy-definition.R, strategy-bindings.R, strategy-preflight.R, experiment.R, condition-reference.R and callers, tests/testthat/test-strategy-composition.R, generated help and dev/bench/v0_2_3_cut52_helpers/README.md WS89 with composition.R, expressions.R and helper-*.R. Independently challenge original scopes, fallback, cross-scope conflicts including unused entries, free values, defaults and expression controls, recovery, effective identity, public economics and worker evidence. Author ran installed suite (10764 passed), then added six focused assertions and reran all 62 composition checks plus the installed corpus, expression and two-process economics probes. Debug comparison, versions, counts and Cut 51 controls passed. Author owns execution and Git verification.
Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo. Return a concise disposition PASS, REVISE or NEEDS_TYPE_2. Number findings with severity, file:line, supported consequence and required correction. Keep observations and verification limits separate.

## Independent response

**Disposition: REVISE** (evidence and tests only; correction round 1 for WS89). I found no product defect in supported use and no design concern, so this is not NEEDS_TYPE_2. Nothing was executed; this is a read-only review of the working tree, which I took to be e2ef7c3b.

## Findings

**1. Medium. No suite witness takes a composed strategy through a store, and the malformed-evidence refusal has no witness anywhere.**
- Where: `tests/testthat/test-strategy-composition.R:166` covers only in-memory re-admission of the admitted function. No test mentions `composed_helpers`, and no other topic file passes `helpers =`.
- Unexercised by the suite: the composed branch of trusted recovery (`R/strategy-identity.R:199-202`) and the kind and capture pairing (`R/strategy-identity.R:173-174`).
- Unexercised by anything I found: the shape refusals in `R/strategy-composition.R:167-182`. The probe `dev/bench/v0_2_3_cut52_helpers/composition.R:33-51` covers the positive path only.
- Consequence: a moved file's composed run or sweep is recovered and re-admitted on code CI never exercises. S11's "refuse inconsistent recovery evidence rather than silently treating composed text as an ordinary function" and `inst/design/contracts.md:2709-2713` are unproven by execution.
- Correction: add a small topic case that runs a composed experiment, inspects it (kind, no function), recovers with trust, re-admits alone with the same digest and calls it. Add a refusal case for composed-kind evidence whose text is not the S10 shape; a direct producer call is enough.

**2. Medium. The re-source and comment-only witness cannot fail on the rule it guards.**
- Where: `tests/testthat/test-strategy-composition.R:128-139` uses an unbraced one-liner. Its formals and body carry no source references, so the comparison passes with or without `utils::removeSource()` at `R/strategy-composition.R:19,38`. SR7 item 3 was established on a braced helper.
- Partial cover: `composition.R:54-57,100-102` does discriminate, because braced `author` helpers with source references are compared against `work` copies without them. It has no re-sourced, shifted or comment-edited case.
- Open risk: I could not establish by reading whether `removeSource()` on a definition call strips references inside formal defaults. If it does not, a helper with a function-literal or braced default, sourced with retention on, would fail the S5 round trip at `R/strategy-definition.R:113-114` and conflict falsely after re-sourcing. That is an ordinary RStudio workflow.
- Correction: make the witness a braced multi-line helper, re-sourced at a shifted position with an inner comment edit. Include one helper with a nested function literal and one with a function-literal default. If either refuses, report it as a product defect rather than adjusting the case.

**3. Low. The acceptance record is incomplete for the tree under review.**
- Where: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:13016,24697,24737,24741,24783` show WS89 and both tickets as planned with `evidence: []`. `tickets.yml:11407-11408` requires a result, command, source, environment and pointer per acceptance item.
- Gaps in `dev/bench/v0_2_3_cut52_helpers/README.md:1018-1112`:
  - No installed commit and no suite result are recorded.
  - Per your brief, the 10764 run predates the six added assertions; only the 62 composition checks and probes were rerun.
  - The cost table is from "the first installed WS89 build"; only the declaration check was remeasured on the final implementation.
- Correction: at close, record per-item pointers and the commit behind each result. Either run the full installed suite on the closing tree or state that only the test file changed after the full run. Carry the locale finding at `README.md:1066-1074` into the ticket record for maintainer disposition.

**4. Low. The seven-shape walk is not verbatim.**
- Where: `README.md:1114-1129` paraphrases the shape names, while `tickets.yml:11408` requires them verbatim, as WS85 (`README.md:167-178`) and WS88 (`README.md:906-922`) did. Rule 17 gets one sentence at `README.md:1106`.
- Substance: my own walk agrees. New ledgr code is admission-only and scales with author code. The only per-pulse change is the author's own S10 block creating helper closures, as in the pinned reference.
- Correction: restate under the seven names and give rule 17 its own line.

**5. Low. Several refusal witnesses assert less than the acceptance text.**
- `test-strategy-composition.R:19` expects an error with no class for the rejected partial name; it should be `ledgr_invalid_args`.
- `test-strategy-composition.R:102-106` and `expressions.R:52-55` assert only `!allowed`, so a refusal for the wrong reason passes.
- `function() captured` at line 102 refuses as an unresolved name. No suite case has a helper closing over an existing data binding; `expressions.R:46,50` reaches one only through interpolation.
- No case shows a listed S3 method reached only by dispatch reported as unused.
- Correction: add class or reason matches and those two small witnesses.

## Observations (no action required for close)

- **Code against the accepted rules.** I traced the following and they match SR7, SR4, S8, S10 and S11:
  - Declarations: every listed name is checked from each distinct scope; unsafe bindings are refused unread; a visible primitive conflicts with a closure.
  - Graph walk: the call fallback check against the composed scope, the value-position data check, cycles, and free `ctx` or `params`.
  - Composition: radix order, a separate root frame, and re-admission of the whole definition.
  - Admission and recovery: kind and digest, list diagnostics stripped from the sealed admission, shape and digest checks on re-admission.
- **Identity.** Unused entries contribute nothing to text, requirements or identity. No helper reached gives JSON identical to ordinary admission.
- **Probe coverage.** `composition.R` covers what LDG-3383 asks:
  - two callers per helper pair, with independently inlined comparators and trades in both directions;
  - later-data invariance on 140 rows, with a positive control for Schur;
  - fresh IDs, a DONE repeat and FAILED repair;
  - one and two workers, both promotions, saved selection and walk-forward;
  - recovery in a fresh session without author code.
- **Test count.** The topic file holds 62 expectations, matching your figure.
- **Help and contract.** Generated help for `ledgr_strategy_preflight` and `ledgr_experiment`, the condition reference and `contracts.md:2489-2501` agree with the code. NEWS has no helpers entry; LDG-3384 owns that.
- **Costs.** The larger pin-to-candidate differences are already present in the ordinary WS89 arm of the README table: the transition call goes from 5.5 to 7 us and the Schur payload from 17358 to 40580 bytes. WS89 adds 229 bytes and about 125 us of declaration checking. These are correctly carried to LDG-3385.
- **Default frame.** The outer function evaluates the root's `params` default in the helper frame. ledgr always supplies `params`, so only a direct `ex$strategy(pulse)` call could differ. I judged this artificial.
- **Recovered-code edits.** An in-place edit of a recovered composed function refuses with `ledgr_strategy_hash_mismatch`. The remedy is to paste the source into a script, which is teaching for WS90.

## Verification limits

- No shell and no Git: I could not diff e2ef7c3b against 46a3c374, so scope containment and the unchanged frozen protocol files are unverified.
- Suite, probe, corpus, debug-comparison, version and count results are the author's; I checked only that the scripts assert what the README claims.
- R's behaviour for `utils::removeSource()` on formal defaults is undetermined, as is whether `testthat` retains source references here.
- Full timing, H1, teaching and handoff were not reviewed, as they belong to WS90.

## Author verification and routing

Accepted all five findings. Correction 1 changes tests and evidence only.

1. Added public run inspection, trusted reconstruction and re-admission
   with the same digest, and independent wrong-shape and wrong-method
   controls. The installed writer and fresh reader also cover saved sweeps.
2. On R 4.6.1 the raw definitions differ with source references retained,
   and the normalized definitions compare equal. The new shifted braced
   script demonstrates differing references in both formals and body.
   Re-sourcing, nested functions and a function-valued default all pass.
3. Recorded the full installed result against the product commit, the
   strengthened topic separately, the two inventories and cost rerun,
   the locale finding and per-ticket evidence. Completion follows review.
4. Restored the seven literal shape names and explicit amended rule 17.
5. The partial name refuses as ledgr_invalid_args. Checked specific reasons
   on the intact refusal controls, bound captured data and verified an
   S3 method listed without a free reference remains unused.

The author verified the Git scope and execution independently. No production
change, new benchmark gate or broader preflight guarantee follows.
