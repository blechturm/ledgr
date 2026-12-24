# External indicator contract · Stage 8 verification of revision 3

Role: record, independent Type 1 review and focused recheck.
Status: accepted 2026-12-22. The maintainer accepted the review framing,
F1–F4, N1 and N2, then the [focused pass](#focused-stage-8-recheck--2026-12-22)
and corrected synthesis. The two verdicts below describe their respective
reviewed versions.
Authority: review evidence only. The [accepted synthesis](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md)
binds the pending work.

**REVISE before acceptance.** Independent Type 1 review by a fresh Codex
agent, record date 2026-12-22. Codex drafted the brief for the maintainer.
The review remains provisional pending acceptance of the framing. D1–D6
and P1–P3 bind. N1 and N2 remain unconfirmed.

Reviewed `release/v0.3.0` at `24299fa7de9eb828d05b79db9b6ed278dcc67aed`
with the uncommitted cycle, spike evidence and draft
[Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml). Unqualified lines refer
to [revision 3](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md),
SHA-256 `1cdfd60c75e1f63485833e2d5431ccc66ac9f076378ae3f5cb77f8b79b22ba8e`.

The inputs support the chosen direction. I reproduced both prior stops,
found no further bounded counterexample in the checks below and found no
new design question. The remaining findings concern the verification
instructions and claims about existing code. Return corrections to the
maintainer under the [review process](../rfc_cycle.md#review-modes-workstreams-and-routes).

## Findings

### 1. Keep the two unconfirmed readings conditional throughout

Lines 22–26 and 682–702 reserve N1 and N2. Lines 314–325, 474–481,
494–496 and 664–665 already require the proposed admission refusal and
minimum-period scope. This matters when a researcher supplies a stale
concrete definition. Refusal at experiment construction leaves no run,
while refusal in durable preparation leaves a `FAILED` run. P2 requires
refusal before strategy entry and specifies the durable failure outcome.
It does not choose the extra admission gate.

The two opportunities exist (`R/experiment.R:368–372`,
`R/availability-policy.R:261–280`, `R/backtest-runner.R:371–389,536`,
`R/history-features.R:389–397`). A parameterized declaration resolves
later (`R/feature-parameters.R:239–249,275–281`). Make the dependent
acceptance instructions conditional on the maintainer’s answers. Preserve
D6’s minimum and ordinary periods where applicable regardless of the
answer on N2.

### 2. A complete Bollinger bundle already uses two raw-call keys

Lines 507–513 predict one call for BBands. In a full default bundle,
`mavg` allows carried prices while `dn`, `up` and `pctB` exclude them.
The key binds the carry family as well as history class and segment
endpoints (`R/indicator-ttr.R:1079–1083,1134–1176`). Changing all four
history classes together preserves **two** keys on aligned segments.
Around gaps the eligible histories can also differ. A one-call expectation
could reward sharing the wrong inputs or misstate the cost of the cut.

I counted distinct `ttr_call_key` values from
`ledgr:::ledgr_feature_certify()` on each output of
`ledgr_ind_ttr_outputs()`. BBands(20) had two, SMA ATR(20) one and SMA
MACD(12,26,9) one. The predicted SMA ATR split follows from the same
key. Count compatible groups per segment, excluding separate constructor
and causality checks.

### 3. Preserve the refusal distinction in the minimum-period comparison

Lines 457–486 extend the existing shared cases. Their `ttr_direct()`
helper converts every NaN to NA and the ordinary test expects a
nonmissing first eligible cell
(`tests/testthat/test-context-ttr-adapter.R:54–73,168–178`). Neither
expectation transfers unchanged to minimum periods.

On the test file’s `ttr_bars(80)`, default CCI(1) produced 14 NaNs.
The helper preserved none. The package normalizer raised
`ledgr_invalid_feature_output`. `runSD(1)` and `runVar(1)` each returned
80 ordinary NAs, accepted by the normalizer. These are different outcomes
under [indicator computation](../contracts.md#contract-context-indicator-computation)
(`contracts.md:3119–3123`, `R/features-engine.R:244–256`). Explicitly
preserve raw post-warmup NaN and infinity for refusal comparisons and
allow ready-invalid NA in the new cases. Keep the ordinary tests intact.
No provider repair or new minimum follows.

### 4. Qualify the history and repeat-read descriptions

Lines 279–284 cite the single-definition helper
`R/history-features.R:777–795` for vanishing bounded carry counts. I found
no production caller of that helper. Public history selection still
reports counts for both classes
(`R/history-frame.R:731–766,1118–1165,1331–1339`). On a sealed
`ttr_bars(80)` snapshot, wide and long `ledgr_history_frame()` reads at
the final pulse with lookback 10 showed required count 10, carried count
0 and share 0 for both TTR EMA(5) and SMA(5). Distinguish those public
counts from the helper’s dependency-window counts. The revised
`used_before_window` qualification is correct.

Lines 323–324 and 387–389 correctly describe the return after
registration. An invocation of `ledgr_run()` can still materialize a
feature factory or resolve parameters before that point
(`R/backtest.R:181–206`, `R/experiment.R:597–616`,
`R/indicator-ttr.R:243–250`). The provider-free promise applies to
opening stored results. An unchanged completed ID skips feature
preparation and preserves the record. Avoid promising that every repeat
invocation performs no provider work.

## Verification and reproduction

Windows x64, R 4.6.1, installed ledgr 0.3.0 with the matching commit
marker in `.tmp/indicator53-24299/lib-base`, TTR 0.24.4.
`LEDGR_INTERNAL_DEBUG=1` before loading ledgr, `Rscript --vanilla -` in
fresh processes.

- Repeated the sealed [RSI](rfc_external_indicator_contract_v0_2_3_final_review.md#f1-sma-smoothed-ttr-rsi-fails-the-bounded-promise)
  and [WMA](rfc_external_indicator_contract_v0_2_3_final_review_v2.md#independent-reproduction)
  recipes. RSI at bar 16 was `49.999999999999993` versus
  `50.000000000000007`, with zero versus two fills. WMA on January 2 was
  102 versus NA, with two versus zero fills. Direct and parameterized WMA
  fingerprints matched at 1, 2 and 10. D3 and D5 address the observed
  dependencies.
- Re-executed `screen()` from `dev/spikes/external_indicator_contract/probe.R`
  over `ttr_cases()`. All first seven CSV fields matched, including 12
  moved cases among 32. The live catalogue has 44 TTR rows across 18
  functions. Fourteen moves plus the WMA split give 18 bounded and 27
  history-dependent rows if represented separately. Repeating the Spike 3
  seed-2 tie with the first 23 bars removed changed all 37 SMA ATR
  comparisons. The three tick paths gave 115 cent ties, 14 exact in
  storage, 100 more rounded to equality and one purchase signal. Seed 37
  at bar 3316 had a −11-step sum and a mean one step below close.
- Used `ttr_cases()`, `ttr_indicator()` and `ttr_bars()` from
  `tests/testthat/test-context-ttr-adapter.R` without executing the tests.
  All listed cases constructed with their period arguments set to one.
  Compared the first complete prefix with the corresponding series cell.
  For the retained families compared isolated windows ending at
  `width + 1` through 60 in steps of three, at periods 1, 2, 3, 5 and
  the ordinary period, on the original series and with OHLC at rows
  21–50 set to 100.10. Only the already-disposed WMA(1) differed.
  Direct MACD signal readiness matched `max(nFast,nSlow) + nSig - 1`
  for ordinary, reversed, equal and one-period controls under both
  smoothings and both percent settings. The installed TTR namespace
  exposed no additional identical exports for DPO, SAR or ZigZag.
- Traced both constructors, candidate reconstruction, certification,
  configuration, register/repeat, preparation, precompute validation and
  reopening. The original MACD handoff contradiction is removed at lines
  653–661. The stale-definition and custom-lookalike distinction,
  preparation-derived record, store bump and authority changes address
  the first report’s F3–F5. Promotion reaches `ledgr_run()`
  (`R/sweep.R:860`), fresh walk-forward runs reach
  `ledgr_run_experiment()` and finished runs reopen
  (`R/walk-forward.R:1154–1182`, `R/walk-forward-folds.R:775–794`).
  Saved sweeps retain separate engine provenance
  (`R/sweep-persistence-schema.R:69–85`). Precomputed sweep reuse slices
  an existing projection after validation (`R/sweep.R:279–310`,
  `R/precompute-features.R:209–268`).

These are checks of the current build and draft requirements. I did not
implement the proposed catalogue, repeat the two-version installation
experiment, run a modified declared-session engine, verify future record
capture, run the full package suite or measure performance. No repository
edits by the independent reviewer, upstream submission or cut acceptance.

## Coordinating agent's separate evidence

Windows R 4.6.1, installed ledgr 0.3.0 marked `24299fa7`, TTR 0.24.4,
`LEDGR_INTERNAL_DEBUG=1`. The first `Rscript --vanilla dev/spikes/external_indicator_contract/probe.R <scratch>` invocation
stopped during sealed checks for an undetermined reason after reproducing
`bounded.csv`. A fresh invocation with full output reproduced all three
CSVs byte for byte, including `sealed.csv` and `identity.csv`.

For D6 I loaded only `ttr_bars` and `ttr_cases` from
`tests/testthat/test-context-ttr-adapter.R:15–53`. Using the default
80 bars, I set one period argument at a time to 1L and kept the others
at the fixture values. All 60 calls from the 46 cases constructed,
including each MACD period separately. Some returned no finite values,
including one-period sample variance and standard deviation. Constructor
admission does not establish a finite signal.

For the 18 cases corresponding to the retained bounded rows, I compared
periods 1, 2 and the fixture period. I deleted seven rows, compared the
full series and shortened series over the common suffix starting at the
first complete window, and checked that window with `fn`. Only WMA(1)
differed. Its full-series value was 110.7957 and both shorter calls
returned `NA`. This check uses the current build and one history. It
does not exercise the proposed classification or establish boundedness.

On one aligned segment of 80 complete bars, I also passed certified
bundle outputs through `ledgr:::ledgr_feature_adapter_ttr_segment()`
with a fresh cache per bundle. Default and EMA BBands(20) each populated
two keys. SMA MACD(12,26,9) populated one. Default ATR(20) populated
two and SMA ATR(20) one. These counts describe the current build only.

## Focused Stage 8 recheck · 2026-12-22

**PASS on F1–F4.** Independent Type 1 recheck by a fresh Codex agent.
Codex drafted the brief for the maintainer. This verdict remains
provisional pending acceptance of its framing. Synthesis acceptance is
separate.

I compared the reviewed revision 3 identified above with the patched
[synthesis](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md),
SHA-256 `b8697dd6486521bbf2332ff8ce42e3e6853df4a17287e2e7ad66a14ff12deb38`,
at `24299fa7` with the uncommitted cycle. The accepted decisions and
current code support all four corrections. I found no regression in the
patch.

- **F1.** Lines 318–337, 495–503, 527–535 and 728–740 apply confirmed
  N1 and N2. Admission skips factories and unresolved declarations.
  Durable preparation certifies after registration
  (`R/availability-policy.R:261–280`, `R/backtest-runner.R:371–389,536`,
  `R/history-features.R:389–397`). Setting one period to 1 at a time in
  `ttr_cases()` admitted all 60 calls across 46 cases, including each
  MACD period independently.
- **F2.** Lines 544–553 match the cache key and output policies
  (`R/indicator-ttr.R:1062–1083,1134–1176`). Passing certified complete
  bundles through `ledgr_feature_adapter_ttr_segment()` with a fresh cache
  per aligned segment gave two keys each for default and EMA BBands(20),
  one for SMA MACD(12,26,9), two for default ATR(20) and one for SMA
  ATR(20). The proposed SMA ATR split follows from the class component
  of the key.
- **F3.** Lines 504–519 preserve raw post-warmup outcomes. Direct CCI(1)
  produced 14 NaNs and `ledgr_normalize_feature_series_output()` refused
  with `ledgr_invalid_feature_output`. Direct runSD(1) and runVar(1)
  each produced 80 accepted ordinary NAs (`R/features-engine.R:244–256`,
  `contracts.md:3119–3123`).
- **F4.** Lines 290–295, 400–408 and 441–444 distinguish public selection
  counts from bounded dependency counts and stored reads from repeat
  invocation. On the sealed fixture’s final pulse, wide and long SMA(5)
  and EMA(5) reads with lookback 10 each reported 10 required, 0 carried
  and share 0 (`R/history-frame.R:753–766,1331–1339`,
  `R/history-features.R:777–795`). Factory execution and parameter
  resolution can precede the completed-ID return (`R/backtest.R:181–185`,
  `R/experiment.R:597–616`, `R/indicator-ttr.R:250,868–870`,
  `R/backtest-runner.R:387–389`).

I used Windows R 4.6.1, the commit-marked ledgr 0.3.0 build, TTR 0.24.4
and `LEDGR_INTERNAL_DEBUG=1` with `Rscript --vanilla -`. Inputs came
from `tests/testthat/test-context-ttr-adapter.R:16–78` and its
`ttr_bars(80)` fixture. These checks cover the corrections on the
current build. I did not implement the proposed changes, run the full
suite or measure performance.
