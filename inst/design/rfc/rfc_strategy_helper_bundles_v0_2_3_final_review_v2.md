# Strategy helper bundles | Stage 8 verification of revision 2

Role: record, independent Type 1 review by Codex, 2026-12-22.
Status: accepted 2026-12-22
Authority: independent review record. The maintainer accepted the Codex-drafted
[framing](../rfc_cycle.md#briefs) and corrected revision 2 after the
[focused recheck](#focused-type-1-recheck-2026-12-22) returned **PASS_AFTER_PATCHES**.
The [U1–U3 decisions](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md#helper-decisions-u1-u3)
close the remaining questions. The findings and verdicts below describe the
reviewed versions at the time of each check.

**Hold acceptance for bounded corrections.** [Revision 2](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md)
resolves the two earlier design escalations. [D1–D6](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md)
and [D7–D9](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions_v2.md)
already determine the corrections below. I found no further question that
requires `NEEDS_TYPE_2`. The maintainer still owns U1–U3 (lines 459–463).
Line numbers without a path refer to revision 2.

## Required corrections

1. **F3 still admits a change of target.** S2.2 (107–117) checks a formal
   against the *admitted* chain. A private function in the original enclosing
   environment need never appear in that chain. The original `min` example
   now refuses because base supplies a fallback. Change the name and the
   same defect survives. I ran this in R.

   ```r
   local({
     pick_qty <- function(...) 2
     h <- function(ctx, params) {
       g <- function(pick_qty) pick_qty(2, 1)
       c(AAA = tryCatch(g(0), error = function(e) 1))
     }
     print(h(NULL, NULL))
     print(codetools::findGlobals(h))
     environment(h) <- baseenv()
     print(h(NULL, NULL))
   })
   ```

   The targets were 2 and 1. The globals report contained only `<-`, `c`,
   `tryCatch` and `{` (today's analysis starts at `R/strategy-preflight.R:246-250`).
   Even without the error handler the original returns 2 and isolation fails.
   The [spike](../../../dev/spikes/strategy_helpers/composition/inputs.R)
   used base-parent definitions (34–60).

   **Disposition.** Require certainty against both the original lookup and
   the constructed one, including enclosing user and attached bindings.
   Refuse uncertainty before forcing a binding. Add this unbundled witness
   beside the existing formal, helper and positive controls (317–318).

2. **F4 has conflicting recovery expectations.** S3 (119–125) uses the
   recorded provider without searching. S18 (322) requires refusal even
   for a changed set of available providers. A recipient can gain mgcv
   while retaining the recorded nnet export. I confirmed the two `multinom`
   exports differ. Line 67 also misstates the search. It uses ledgr first,
   then a fixed default list and the remaining priority packages in radix
   order, independent of actual attachment order
   (`R/strategy-preflight.R:701-723,732-750,764-790`).

   **Disposition.** Distinguish a missing or unusable recorded provider
   from a changed search winner. Under S3 keep the available recorded
   provider through recovery and re-admission, or refuse a provider
   mismatch. Never substitute the new winner. Verify both directions.
   Include re-admission of recovered composed code. S6 distinguishes
   `composed_helpers` from `function` (149) but S7 treats omission of
   helpers as ordinary admission (165). The actual recipient passes only
   the recovered function back to construction
   (`dev/spikes/strategy_helpers/composition/session.R:80-90`). Require
   unchanged kind and digest on this round trip as for signals (203).

3. **D9 needs a terminal-proof case before promotion.** S14 (261–269)
   and Section 8 item 7 (479) leave a FAILED or RUNNING ID with committed
   completion and no audit between the restart and completed-run rules.
   Today's runner detects that evidence, skips restart and only publishes
   (`R/backtest-runner.R:461-488,505-517,605-632`). A promotion that then
   writes its first audit can claim an earlier direct fold or a different
   selection. Matching config cannot establish that selection
   (`R/run-registration.R:80-101`, `R/sweep.R:824-845`).

   **Disposition.** Exclude committed terminal evidence from the unaudited
   restart default. Preserve D6 publication without inferring selection.
   Require a fresh ID where original selection evidence is missing for a
   completed fold. Test both statuses with matching economics, and keep
   the separate genuinely fresh restart and failed audit-write cases.
   Fix the nonexistent “S20 Q6” reference (263) to Section 8 item 6.
   Preserve the [post-commit warning](../contracts.md#contract-promotion-commit)
   and insert-only equal-repeat behavior.

4. **F7 cannot explain a difference from the row digest alone.** S6 and
   S13 (158–162,243–251) keep only the strategy digest on each candidate
   and promise a list of differing components. Plain-table selection
   deliberately drops the parent (`R/sweep.R:513-558,1000-1004`). I
   confirmed a digest in row provenance survives with `sweep_meta = NULL`.
   The digest establishes inequality but cannot say whether the signal
   quantity, provider or version changed. The current comparator also
   skips absent or list-valued candidate fields (`R/promotion-context.R:31-47`).

   **Disposition.** Require enough compact evidence for the promised
   comparison on every supported selection path, including detached rows.
   Verify component explanations as well as both digests, in memory and
   reopened, without duplicating source or trusting A. Check a quantity-only
   difference with identical source. Keep invalid or inconsistent evidence
   out of execution as S6 requires.

5. **The walk-forward verification inputs are missing from the inventory.**
   Lines 80 and 159 mistake extraction for session verification.
   `R/walk-forward-inspection.R:223,838-844` reads a linked run's source
   for the candidate. The verifier (540–570) compares snapshot, cost,
   risk and metric. It has no strategy comparison to replace. The session
   carries an aggregate experiment hash, no separate strategy digest and
   no candidate-seed marker (`R/walk-forward.R:1078-1105`). Extraction
   writes the v1 string twice (inspection lines 240,304). Checking a new
   literal at those sites cannot detect a missing or stale input.

   **Disposition.** Correct the code claim. Bind the independent session
   evidence needed by S16 and account for the changed session record and
   its version gate in S17 (`R/walk-forward-folds.R:1`,
   `R/walk-forward-inspection.R:449-475`). Account also for S6's binding-rule
   version (152,305). Require a mismatched linked run and stale or missing
   candidate-seed evidence to fail on extraction, and independently on
   promotion for the seed marker. Keep the pulse marker separate for
   seeded and unseeded cases (`R/rng.R:128-139`,
   `tests/testthat/test-candidate-evidence.R:121-154`).

6. **Two earlier requirements dropped out.** S13 omits D5's disclosure
   that private source and literals travel with the file (original
   synthesis 157–160, [focused response](rfc_strategy_helper_bundles_v0_2_3_response_v3.md)
   47–54). S12 lists reconstruction, workers, restarts and completed IDs,
   but leaves fresh serial execution after construction implicit (231–240).
   S18 drops the original version-mismatch cases (original synthesis 216).
   The [retry](../../../dev/spikes/strategy_helpers/evidence/retry.csv)
   changed purchases from 2/2/1 to 1/1/1 under the old config.

   **Disposition.** Restore disclosure before saving or sharing and the
   D4 execution checks and witnesses, including a changed loaded namespace
   after construction, new serial IDs, workers, retries, repeats and trust.
   Refuse before evidence changes. Distinguish legitimate A/B version
   differences from a bad executing environment. Correct line 441 to allow
   promotion with B when only A's package is missing.

## Other checks and limits

- **F1 and F2.** I reproduced equal LONG/FLAT keys, lookup returning FLAT,
  and different quantity keys with equal text hashes. S6/S9 address both
  paths and retain `fn(ctx)`, eligibility and validation
  (`R/signal-strategy.R:59-100,130-165`, `R/determinism.R:137-171`,
  `R/strategy-fn.R:8-27`, `tests/testthat/test-strategy-supported-surface.R:27-53`).
  S11/S13 separate trusted reconstruction from running B. The current
  reader evaluates before shape validation (`R/strategy-extract.R:238-256,267-280`).
  The [saved fixture](../../../dev/spikes/strategy_helpers/response_evidence/saved.csv)
  has zero runs. Buying one or two at 11 and marking at 18 gives 1,007 or
  1,014 from 1,000. FLAT gives 1,000.
- **F5 and F6.** S15 covers the empty projection, diagnostic, proof, rollback
  and single transaction. U1 still needs a decision on the return value
  (`R/run-finalize.R:59-75,94-111,154-155,392,469-502`,
  `R/derived-state.R:41-52`, `R/public-api.R:219-260`). The sourced braced
  body compared unequal and then equal after source removal. For the
  [precise literal](../../../dev/spikes/strategy_helpers/response_evidence/literals.csv)
  the target changed from 2 to 1 and equality still failed, as S5 needs.
- **F7 and D3.** The current compact, saved, reproduction and promotion
  markers agree with S17 (`R/experiment-store-schema.R:1-4`,
  `R/promotion-context.R:1`). Today's walk-forward draw takes the unseeded
  key (`R/walk-forward-identity.R:128-159`). S16 separates it correctly
  pending U2. Ordinary sweep uses label and parameters (`R/sweep.R:1287-1293`).

Reviewed `release/v0.3.0` at `19c05266c99693b8524e58fd34af0d61e86d17bb`
plus the local RFC and spike records. Revision 2 SHA-256
`2953b2e2a51b13ca26ccf7fe2b4cfa92356c8abcdd4b5e9784227a3927d1b806`.
No changes in R, src or tests against the spike's `1ededc25`. Windows x64
R 4.6.1, locale C, codetools 0.2-20, tibble 3.3.1, yyjsonr 0.1.22.
I used `Rscript --vanilla -`, debug enabled, user library on path.
For the function checks, use the [first review's script](rfc_strategy_helper_bundles_v0_2_3_final_review.md#independent-checks-and-limits)
and the focused response's quantity check. Also source `R/sweep.R` and
call `ledgr_candidate_default_impl(p, 1L, FALSE)` on a one-row tibble
with `candidate_id="c"`, `params=list(list())`, `execution_seed=1L` and
`provenance=list(list(strategy_identity="D"))`. This is a synthetic field,
not a saved record. Package loading through pkgload could not verify
DESCRIPTION readability. I sourced checkout functions directly and ran
the binding example in base R. I did not run a fold, suite, full spike
or any proposed implementation.

## Focused Type 1 recheck, 2026-12-22

**PASS_AFTER_PATCHES.** All six corrections are closed in the
[patched synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md),
SHA-256 `3b491cbc2ddeec224c63cba5502e88bc4358cc7af4e91412348c1a09144ef295`.
The original verdict above applies to the earlier hash. I checked the
revised rules and required witnesses against the same source and evidence
at `19c05266`. Line numbers below refer to the patched text.

1. **Binding, closed** (109–119, 219, 319–326). The numeric argument in
   the `pick_qty` example fails the callable proof. Both lexical chains
   must be checked without forcing unknown bindings. A proven function
   argument remains a positive control.
2. **Providers and re-admission, closed** (69, 117–127, 167, 231, 327).
   An available recorded provider wins even when local search would differ.
   Missing or unusable providers refuse. Recovery preserves kind, providers
   and digest for all three kinds without the original script or list.
3. **Repeat promotion, closed** (264–285, 347–352, 484–485). Committed
   completion without an audit precludes promotion under that ID, including
   FAILED and RUNNING. Publication remains independent. An existing ID
   can earn its first audit only after a genuine restart. Equal repeats
   retain the timestamp.
4. **Detached comparisons, closed** (148–164, 246–255, 339–346).
   Digest-bound component hashes distinguish a quantity-only change on
   a plain row even without the parent. Selection grants no trust in A.
5. **Walk-forward, closed** (82, 290–312, 353). The session supplies the
   independent digest and candidate-seed rule. Linked runs, extraction and
   promotion have distinct checks. Session and binding-rule versions are
   accounted for, with pulse checks separate for both seed cases.
6. **Disclosure and versions, closed** (234–254, 328, 340–346, 447).
   Disclosure precedes saving or sharing. Fresh serial execution, workers,
   retries, repeats and trusted recovery require exact loaded versions.
   A missing A-only requirement leaves a valid B eligible.

I found no regression in this scope. U1–U3 (465–469) remain explicit
maintainer decisions on the empty-prefix result, draw coordinates and
sweep recovery surface. The framing and synthesis still require maintainer
acceptance. This recheck verified the design text only and reused the
original probes. Implementation and freeze evidence remain due.
