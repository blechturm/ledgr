# Native representation · Stage 8 verification of synthesis revision 2

**REVISE before acceptance.** Type 1 · Codex · 2026-12-22. Separate
reviewer from the synthesis author. Codex drafted the framing for the
maintainer. The maintainer accepted the review framing and all four
findings on 2026-12-22 and requested revision 3 and a fresh verification.
The verdict below applies to revision 2. See the [accepted revision 4 confirmation](rfc_native_representation_v0_2_3_final_review_v3.md#focused-confirmation).
Verify D1–D15, the supporting evidence and affected code paths, including
whether they cover supported use. No new product choice identified.

Reviewed [revision 2](rfc_native_representation_v0_2_3_synthesis.md)
(SHA-256 `3fc28c3231e4795d65681a20179472e52d05f61fb93d603bcb122ed60ac5eaf9`)
on `release/v0.3.0` at `90fd1b91` plus working records. Unqualified lines
below refer to that revision. The [corrected seed](rfc_native_representation_v0_2_3_seed_v2.md)
and [decisions](rfc_native_representation_v0_2_3_maintainer_decisions.md)
are the comparison inputs. The findings leave the architecture intact.

## Findings

1. **Release blocker · the previous selection loses its feature settings.**
   Lines 142–144, 166 and 250–251 cover duplicate pairs and grid identity.
   They miss a different failure under [the default fallback](../contracts.md#L468-L484).
   Two candidates with identical strategy inputs and different SMA windows
   are legitimate. [Both hashes exist](../../../R/walk-forward.R#L495-L523).
   The [fold result](../../../R/walk-forward.R#L835-L841) and
   [session](../../../R/walk-forward.R#L237-L242) carry only the strategy
   hash. The [fallback](../../../R/walk-forward.R#L665-L708) takes the first
   matching row, then [executes its feature settings](../../../R/walk-forward.R#L717-L731).
   The [session grid hash](../../../R/walk-forward-identity.R#L170-L188) is
   insensitive to row order. The public probe below reproduced a trade
   difference under one session identity. Even perfect component hashes
   and duplicate rejection leave this case exposed.

   Bind the first repair to reusing the complete previous effective pair,
   locating its unique current-fold train row and using the current fold's
   test seed and calendar. Retain the existing source-fold and missing-score
   rules. Prove both grid orders, run selection and recovered candidate
   values. Keep both candidates admissible. This enforces the existing
   contract and belongs to [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1).

2. **Make the byte and replay checks unambiguous.** Lines 87 and 131
   require fixed arity with explicit NULLs yet describe fold and role only
   for walk-forward. Spell out the ordinary slots under the fixed rule
   before pinning examples. Line 250's claim that each coordinate moves
   the seed holds only for selected witnesses. The rule maps both 0 and
   2,147,483,647 to 1. Line 142 already allows collisions. Check independent
   vectors, distinct input envelopes and stochastic replay, including an
   actual draw. Reading a pulse seed alone cannot prove the last promise.
   Keep [pulse rule 2](../../../R/rng.R#L32-L45). The [session writer](../../../R/walk-forward.R#L1104-L1111)
   and [reader](../../../R/walk-forward-inspection.R#L468-L491) bind session
   and candidate schemas separately. Include both in Section 8's version
   map alongside the seed markers and both configuration identity changes
   at lines 166–172. The existing map names only the first identity bump.

3. **Check each parameter record at its actual consumer.** Line 249
   compares both records with what the strategy received. The [strategy
   call](../../../R/fold-loop.R#L444) receives only strategy parameters.
   Compare `feature_params` with the effective record and [resolved arguments](../../../R/feature-parameters.R#L180-L187),
   including D5 stripping at the owned use. Check [indicator delivery](../../../R/features-engine.R#L215-L221)
   separately. Lines 49 and 64 must distinguish provisional authoring
   labels from effective identity. [Labels exist at grid construction](../../../R/param-grid.R#L139-L149)
   before an experiment identifies the scalar consumers. They cannot
   supply evidence for equality or draw derivation.

4. **Close the source-trace questions and correct disclosures.** Lines
   287, 289 and 297 have answers at HEAD. Walk-forward extraction reads the
   [linked test run](../../../R/walk-forward-inspection.R#L193-L202),
   [decodes its config](../../../R/walk-forward-inspection.R#L507-L537)
   and [takes both records from it](../../../R/walk-forward-inspection.R#L294-L298).
   Cover that owner in the first repair. [Run](../../../R/backtest-runner.R#L620)
   and [sweep](../../../R/sweep.R#L1762) risk references use strategy inputs.
   [Quantity steps](../../../R/quantity-step.R#L29-L33) reject parameter references.
   [Run listing](../../../R/run-store.R#L903-L904) removes detail fields.
   Keep D15 scoped to genuinely exposed records. The remaining inventory
   still belongs at cut.

   Update line 11 for the applied seed corrections. Lines 312–317 should
   say affected hashes, generated IDs and draws *can* change. Narrow the
   scalar-name disclosure to D5. [Explicit NULL at run entry](../../../R/backtest.R#L125-L131)
   already refuses. Describe that as retained behavior. The [full CI
   matrix](../../../.github/workflows/R-CMD-check.yaml#L99) has the floor on
   Linux only and release on both platforms. Distinguish extra qualification
   at line 245 from what CI already supplies.

## Independent observations

Windows R 4.6.1, checked WS95 ledgr 0.3.0 build, UTC, debug on. The eight
relevant R sources for indicators, grids and walk-forward matched the
check source tree ignoring line endings. On this host set `R_LIBS` to the
WS95 `ledgr.Rcheck` library plus the user library. Run `Rscript --vanilla`
with each script's absolute path. No timing or product changes.

- [Decision probe](../../../dev/spikes/native_reuse/probe_decisions.R).
  Equal indicator fingerprints returned 50 versus 10 and 1 versus 0.
  Five prototype value and fingerprint round trips matched. The ordinary
  factor containing both missing cases retained `is.na() = c(TRUE, FALSE)`.
  D9–D15 appear in the revised operative text. The refusals in
  Section 6 are historical alternatives with express reversals.
- [Previous selection](../../../dev/spikes/parameter_identity/probe_previous.R).
  Two fresh synthetic stores, twelve daily bars, identical strategy, zero
  costs, four-day train and test windows, Sharpe selection, no seed. Both
  sessions had ID `05ef08af0bd2104a23a73590c15eb4b7c4f68b169f6653fc99b3e479d6eb6512`
  and sources `train, previous`. Grid `3, 2` ran SMA 2 then 3, ending at
  1,002.25. Grid `2, 3` ran 2 then 2, ending at 1,001.25. Reproduced on a
  second invocation. No stale file or cross-session reuse was necessary.
- In R with `digest` 0.6.39 the proposed call matched direct SHA-256 of
  `serialize(x, NULL, version = 2L, xdr = TRUE)` after the first 14 bytes
  for `x <- list("check", 1L, list(label = c(A = 1L, A = 2L), f = factor(c("A", NA), exclude = NULL)))`.
  The reduction at 0, 1, 2^31−2, 2^31−1, 2^31, 2^32−2 and 2^32−1
  yielded `1, 2, 2147483647, 1, 2, 1, 2` respectively. No complete
  seed derivation, general portability or integrated persistence proof.

No product-store layout, performance or release gate was qualified.
Recheck the corrections against the same decisions and witnesses before
acceptance. Leave Stage 9 routing and implementation pending.
