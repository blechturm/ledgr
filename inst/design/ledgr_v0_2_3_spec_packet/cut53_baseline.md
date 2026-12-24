# Cut 53 · unchanged-base measurements

Role: record, macro rule 11 evidence for Cut 53 revisions 2 and 3
Status: working, measured on 24299fa7
Authority: evidence only. [The card](tickets.yml) owns the work.

## What the comparison can establish

The original [rolling study](../../../dev/spikes/indicator_numerics/review.md)
survived independent reproduction and a deliberately broken calculation.
Keep its counterexamples. Use the reference for each form in
[accepted revision 3](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md),
never the prototype's arithmetic or fixed fill totals.

With internal debug on, the three external-indicator spike checkers
reproduced their deterministic records. Each `check.R gut` exited 1
on the intended evidence difference. Behaviour lost SAR prefix changes
(TTR-future.csv:41). Execution changed direct history, endpoints and ticks
for both providers. That control excludes sealed runs. Rolling changed
25 window, three grid and eight run lines. The Stage 4 probe reproduced
bounded.csv, identity.csv and sealed.csv line for line. The first two
spikes also used the existing local talib 0.9-6 installation.

Windows R 4.6.1, TTR 0.24.4, installed builds d5b3a151 and 24299fa7.
Verified both commit markers, source manifests and all 135 and 148 R
files respectively against git after normalizing line endings. Used
fresh R processes, LEDGR_INTERNAL_DEBUG=0 before load for the parity
runs. The harness's "no flag" refers to its old local switch. The base
has its own load-time switch (R/internal-debug.R:1–17). The standing
CSV expectations predate this rerun. Both clock fixtures use fixed dates.

Follow [the standing commands](../../../dev/feature_parity/evidence/ldg3333/COMMANDS.md)
with the revisions above, fresh output directories and engine prefix
`16dd14da`. Script references below are under
[dev/feature_parity](../../../dev/feature_parity/README.md).
The unchanged runner and rebuild check refuse the spy's unforced
`seen` promise. Old-cache replay refuses the counter's `calls`
environment. All three exit 1 during strategy preflight. A clean
save succeeds. No product admission rule needs changing.

For diagnosis only, in scratch, signal the same history key and frame
from corpus.R:324–333 and collect them with a calling handler around
runner.R:584–647. Likewise signal entry and count outside the strategy
in identity.R:153–161. Run rebuild_coverage.R:41–54 with that same
spy. No product, checked-in harness or expected file was modified.

| Comparison | Result |
| --- | --- |
| Original pin vs pin with diagnostic observer, no declarations | Identical CSV bytes. 694 cases, 11,791 observations, 99 refusals. |
| Pin vs unchanged base, full prices, original 52 declarations | Exit 1. Five history, one precompute and three refusal digests differ per clock. |
| Pin vs base with only incoming OHLC rounded to eight decimals in corpus.R:336–394 | Pass. 694 cases, 12,051 observations, 47 refusals. |
| Full prices vs matched prices on the base | Same unique keys. Only those 18 values differed. No output rounding. |
| Two independent full-precision recordings on the base | Identical CSV bytes, including the 52 cases. |
| Declared cases vs pin scalar twins, declared_semantics.R | All 52 equal, including 2,055 finite cells. All 52 frozen value digests agree. |

The full-precision CSV SHA-256 was
`e68ead5bffbadcb0e28c09777e4e4e2bd8670028e79ce4d040346f9652902b2b`.
The historical input control gave
`17d77119653d05b0fc8f833575776d4a1b6f725f59fd29375093644c2bb242f8`.
These identify local observations. WS91 must preserve the evidence
and provenance before any product change. The matched log included
595 single-observation covariance warnings and two square-root NaN
warnings. Keep the provider outcome checks separate from digest parity.

**A second comparison needs different structural expectations.**
Passing the current build as both arms of check.R fails even with
identical bytes. The first arm is always checked against the historical
structure (check.R:185–221). It reports 52 refusal classes and 48
routes. With declarations disabled the second arm reports them too.
For the full-precision pair use `--declared=none --expected=<structure>`.
In a scratch copy of corpus_expected.csv keep all case markers and
replace only existing structural fields for the 52 declared keys by
their frozen declared_expected.csv entries, joined uniquely on family,
case and component. Those 100 fields alone changed. No value came from
the measured arms. Repeating passed. Editing one formerly declared
value, a history or a refusal signalled each separately. Dropping the
refusal exited 2. Retain the original pin and declarations unchanged
for the historical comparison. Adjudicate later intentional differences
by case and component, independently of this baseline.

## Sensitivity, refusal and identity

- The full faults.R campaign ran against the matched input control.
  The clean arm and pin self-check passed. All eight applicable faults
  exited 1 with distinct signal sets, including the expected component
  for value, NA position, plane reason, refusal class, callback width,
  causality order, route and field selection. Three missing-evidence
  cases refused and three field-observer losses signalled, including
  loss in both arms. Five direct-path faults were inapplicable because
  that path was dropped (feature_parity/README.md:164–171). The
  independent count mutation below still exercises the active path.
- The matched comparison rejected a missing value, refusal, refusal
  class or store observation (exit 2). Altered values, history, refusal,
  store and treated fields each signalled separately (exit 1).
  All ten declared_controls.R rows passed, including the unchanged
  candidate. The frozen file was unchanged.
- Both clocks refused the lookahead feature at run, sweep and precompute
  with `ledgr_feature_lookahead_detected`. A separate probe repeated
  runner.R:630–647 with a signal at strategy entry instead of counting
  history frames. These cash-only fixtures had zero entries. Without the bad
  feature the same strategy ran 30 and 24 times respectively. Both
  failed runs had FAILED status, no events and no equity. All 35 table
  names and content digests were unchanged across each refused sweep
  and precompute. Repeat this control for new refusal cases.
- Unchanged engine, 156/156 identities equal, 30 calls on reuse and
  identical fresh and reused tables. In a separate process replacing
  only the engine version with a digest of itself, 155/155 other
  identities equal, `ledgr_precomputed_engine_mismatch` before any call.
  Both read 30 stored equity rows and one stored sweep with the original
  engine. This isolates the engine change within format 131. It says
  nothing about reading a 131 store under 132.
- Both identity control sets passed. All 134 emitted identities matched
  and the emitted controls passed. Census matched 162 bound and 166
  excluded functions. All 385 calculated counts agreed, 296 positive.
  The count mutation failed. On both clocks the Cut 37 rebuild assertion
  found one rebuild of return_1 and sma_3 on run and dated run, zero on
  sweep, precompute, reuse and inspection. Editing counts failed.
- With debug on, six unchanged test files passed 1,168 expectations
  without warnings or skips. These covered context feature path,
  resolution, indicator computation, strict features, TTR adapter and
  indicator documentation. The full candidate suite remains with WS95.

## Opening position counterexample

The [independent review](cut_review_53.md) identified an uncovered case.
The coordinating agent repeated the entry-counter probe on 24299fa7
with the same feature set plus `fx_lookahead_feature()` and 1,000 cash,
adding one AAA share at basis 10 to each opening in corpus.R:350,391.
On both clocks the first attempt and the same-ID retry each refused
with `ledgr_feature_lookahead_detected` before strategy entry. Each left
FAILED, **one AAA CASHFLOW event, one AAA diagnostic anchor** and zero
equity rows. The retry did not duplicate them. The refused sweep and
precompute left all 35 tables unchanged. Removing the bad feature on
fresh controls gave 30 and 24 strategy entries.

This violates the zero-event rule (inst/design/contracts.md:3276–3280).
The run publishes the opening before feature preparation
(R/backtest-runner.R:485–493,536–542). This probe exercises today's
lookahead refusal. The proposed stale-version refusal is still pending.
Keep this case distinct from a later failure during fill publication,
which retains an opening for atomic replacement on retry
(tests/testthat/test-fold-accounting.R:532–568).

## Diagnostic costs

On the base, use two copies of `ttr_bars(480L)`
(tests/testthat/test-context-ttr-adapter.R:16–23), AAA and BBB at
21:00 UTC. Seal split-adjusted. Declare daily 14:30–21:00 sessions
and stale valuation 5 on the session clock only. The native clock
uses default valuation. Disable both carries. Use zero costs, cash
10,000, hold, native EMA(20), complete SMA MACD(12,26,9), SMA ATR(20)
and default BBands(20) bundles. For flat OHLC 100.10 omit BBands to
keep the cost control independent of the zero-width band outcome.
For gaps remove four BBB bars starting at 81, 161, 241, 321 and 401.
Bar-native precompute refused these gaps with LEDGR_SNAPSHOT_COVERAGE_ERROR
(R/history-substrate.R:94–111). Preserve that negative control.
Declared sessions exercise the six separate observed intervals.

One fresh process per row. First explicit two-row precompute (strategy
q = 1, 2), then fresh committed IDs with q = 1 and no supplied cache.
One warmup per phase, then three calls. Check 480 equity rows outside
each run timer. Seconds are elapsed for each call. Peak bytes are the
maximum summed R heap high-water estimates after resetting GC for
each call (indicator_numerics/cost.R:19–29), excluding process and
native allocations. Other parity work was active. Remeasure both arms
together at close. These observations establish feasibility only.

| Clock and input | Preparation seconds | Peak bytes | Run seconds | Peak bytes |
| --- | --- | ---: | --- | ---: |
| Bar-native ordinary | .31 .25 .39 | 134234856 | .67 .84 .67 | 130876416 |
| Bar-native flat | .22 .25 .21 | 126941256 | .56 .56 .51 | 126740264 |
| Sessions ordinary | .29 .33 .26 | 139388544 | .57 .58 .58 | 139816768 |
| Sessions flat | .23 .26 .27 | 135173328 | .54 .53 .51 | 132534504 |
| Sessions gaps | .33 .33 .32 | 140116992 | .75 .75 .83 | 134893528 |

On 80 ordinary bars, count calls to `ledgr_ttr_raw_call` only after
certification, passing each full bundle through the segment adapter
(R/indicator-ttr.R:1152–1176). One shared cache per bundle gave two
calls each for default and EMA BBands, one for SMA MACD, two for
default ATR and one for SMA ATR. Repeating added zero. Starting at
bar two added the same counts again. Independent caches per output
gave four, four, three, four and four with identical results. Verify
the expected SMA ATR split on the candidate. Keep milestone timing
and resource certification separate under macro rule 16.

## Revision 3 · isolating the precompute checks

The original payload includes SMA. Its identity will change, and the
old-store read in the same script cannot succeed across the schema bump
(dev/feature_parity/identity.R:95–101,141–179). Moreover, engine validation
precedes fingerprint validation (R/precompute-features.R:213–221,249–279).
Seeing the engine error alone cannot prove unchanged definitions.

In a disposable base process with debug off, use fx_bar_native and
fx_declared separately. On each, serialize and reload an explicit
precompute for ledgr_ind_returns(1L), one grid row a with strategy q = 1,
and a hold strategy signalling entry. Recreate the fixture independently.
Snapshot hashes and candidate feature tables matched. Reuse and fresh
sweeps agreed on candidate ID, status, stop reason, final equity and
trade count. Both entered the strategy 30 times on bar-native and 24 on
declared sessions. Changing just the definition to returns(2L) gave
ledgr_precomputed_feature_mismatch. Restoring returns(1L) and substituting
only the digest of the engine version gave ledgr_precomputed_engine_mismatch.
Both failures had zero entries on each clock. This verifies the controls
within format 131. WS91 still saves the fixtures before product changes.
WS95 checks the real engine change and old-store refusal separately.
