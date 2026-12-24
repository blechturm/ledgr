# Which indicator did I trade? · Synthesis

Role: RFC stage 7 for v0.3.0, retained v0.2.3 packet.
Status: synthesis v1, record date 2026-12-22. Provisional. Codex drafted
the brief for the maintainer. Nothing here binds until the maintainer
has reviewed the framing and the synthesis together.
Author: Claude Fable 5.2 in a fresh session with no part in the seeds,
the response, the spikes or the draft cut. Codex wrote
[seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md).
Reviewed range: `24299fa7` on `release/v0.3.0` with the uncommitted cycle
files, the spike folders under `dev/spikes/` and draft
[Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml). Repository reads only.
No code ran. Every code statement below comes from reading and carries
its citation.
Authority: [Stage 6](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md)
D1 and D2 bind this record, including the departure from seed v2
question 2. On acceptance, Sections 2 to 8 bind their stated pending
scope. [Contracts](../contracts.md#contract-context-indicator-computation)
describe shipped behaviour until Cut 53 implements. Cut 53 stays a
draft. Stage 8 verification follows.
Cycle: stages 2 to 7 ran. The spikes and the
[Stage 4 probe](../../../dev/spikes/external_indicator_contract/probe_findings.md)
stood in for stage 1.

## 1. Decision

Ship three promises and show the researcher which one applies.

| Kind | What ledgr promises | Who owns the arithmetic | Test reference |
| --- | --- | --- | --- |
| Native | The documented calculation on the admitted window, exact on the running platform | ledgr | Canonical scalar R on the window |
| Verified adapter | The requested provider call at the recorded version on the eligible history, with the right inputs, arguments, output, readiness, history class, causal delivery and identity | The provider. ledgr owns named derivations such as the MACD histogram | A direct provider call on the same eligible history |
| Custom | The declared input and execution contract with the existing preflight checks | The author | None beyond the existing sampled checks |

A verified adapter comes in two history shapes. A **bounded** row
depends only on its last `requires_bars` expected sessions and must pass
an exact older-data comparison. A **provider series** row uses
`history_dependent` and depends on every eligible session since the last
restart. Thirteen catalogue rows that fail the bounded comparison become
provider series (Section 4). No TTR row is repaired, withheld, masked or
clipped. Native RSI, EMA and SMA are corrected. MACD readiness is
corrected. Inspection and teaching state who calculated each number.

## 2. Workflows and promises

- **Strict crossover on a mean.** `ledgr_ind_sma(20)` answers "what is
  the mean of these 20 closes". `ledgr_ind_ttr("SMA", input = "close", n = 20)`
  answers "what did TTR compute on my history". On constant 100.10 the
  TTR series gave 100.09999999999998 and two fills
  ([identity.csv](../../../dev/spikes/external_indicator_contract/identity.csv):2).
  D1 accepts that trade. Both calls stay.
- **A colleague starts the data earlier.** A provider series can differ
  when the eligible history differs. The promise is equal values for the
  same sealed data, resolved definition, provider version and runtime.
  A colleague who reopens the same file sees the same record
  (ledgr_roadmap.md:113-120). Moving only the
  [scoring start](../contracts.md#contract-execution-window-start) keeps
  the feature prefix.
- **Oscillator thresholds on thin or halted names.** A finite and
  misleading provider value can reach a strategy. Examples at TTR 0.24.4
  are CMF of either sign on twenty zero volumes and MFI of 0 or 85.71
  on zero directional flow
  ([probe findings](../../../dev/spikes/indicator_numerics/probe_findings.md):11-18).
  A flat input can stop preparation for TTR RSI, CCI and percent B
  ([probe.csv](../../../dev/spikes/indicator_numerics/probe.csv):5-8).
  D2 accepts both outcomes.
- **Names with lifetime gaps.** A bounded window counts expected
  sessions across a nonterminal inactive interval. A provider series
  restarts and warms up again (R/history-features.R:291-297). A
  reclassified row can lose a signal after such an interval. D1 accepts
  this.
- **Explain a fill from the record.** The reader must learn the
  provider, version, call and history without running the provider or
  the strategy.

The promises at stake are no lookahead,
[exact bounded windows](../contracts.md#contract-context-strict-features),
versioned identity with run idempotence, one fold and one preparation
path.

## 3. Current behaviour, checked against the code

- A catalogue TTR row is computed by one provider call over each run of
  available rows (R/indicator-ttr.R:1152-1177, R/history-features.R:314-322).
  A row declared bounded therefore already receives the provider's
  running series from the start of the run.
- The runtime prefix check covers every definition. The scalar window
  comparison runs only for a custom bounded pair
  (R/history-features.R:634-656). No shipped check compares a catalogue
  bounded cell with its own window.
- Thirty-two TTR catalogue rows declare `bounded` and twelve declare
  `history_dependent` (R/indicator-ttr.R:1055-1097).
- The MACD width rule is `nSlow + nSig - 1` (R/indicator-ttr.R:28,739-741).
  Reversed periods (26, 12, 9) therefore declare 20 bars where the call
  needs 34.
- Native SMA prepares through a per-window `mean()`
  (R/indicator-builtins.R:251-255, R/features-engine.R:272-286). Its
  constructor `series_fn` still uses a cumulative sum
  (R/indicator-builtins.R:27-29, R/features-engine.R:173-182). Native
  EMA and RSI prepare through series helpers whose arithmetic differs
  from their scalar `fn` (R/indicator-builtins.R:61-74,106-122,
  R/features-engine.R:184-220).
- `print()` shows ID, widths, history class and its source, fields and
  carry. It shows neither provider nor version (R/indicator.R:251-282).
  `ledgr_feature_contracts()` shows source and widths only
  (R/feature-inspection.R:44-50).
- An unregistered TTR function with `requires_bars` becomes a custom
  definition (R/indicator-ttr.R:196-225). Default DPO, SAR and ZigZag
  are constructible that way. The sampled check refused all three on two
  sealed histories each
  ([sealed.csv](../../../dev/spikes/external_indicator_contract/sealed.csv):5-7).
  The [feature path contract](../contracts.md#contract-context-feature-path)
  says a passing sample proves nothing.

## 4. TTR support in v0.3.0

Evidence is the Stage 4 comparison on one 900-bar history
([bounded.csv](../../../dev/spikes/external_indicator_contract/bounded.csv))
plus the named fixtures. It ran on Windows R 4.6.1 with TTR 0.24.4. It
shows counterexamples. A clean row proves little.

| Catalogue rows | Today | v0.3.0 | Evidence |
| --- | --- | --- | --- |
| SMA and non-cumulative runMean | bounded | provider series | Deleting 41 older bars moved all 840 compared values (bounded.csv:2,9) |
| MACD `macd`, `signal`, `histogram` with `maType = "SMA"` | bounded | provider series | bounded.csv:31-33 |
| BBands `dn`, `mavg`, `up`, `pctB`, default centre | bounded | provider series | bounded.csv:16-19 |
| CCI, default centre | bounded | provider series | bounded.csv:6 |
| MFI and CMF | bounded | provider series | bounded.csv:7-8 |
| ATR `atr` with `maType = "SMA"` | bounded | provider series | Clean on the Stage 4 history (bounded.csv:28). The tie fixture moved all 37 comparisons ([Spike 3 review](../../../dev/spikes/external_indicator_rolling/review.md):24-27). A flat range gave residuals of either sign (probe.csv:33,37) |
| RSI with `maType = "SMA"` | bounded | bounded | No movement (bounded.csv:26, probe.csv:60-61). A flat window stops preparation (probe.csv:7-8) |
| ATR `tr`, `trueHigh`, `trueLow` in both variants, WMA, ROC, momentum, aroon, DonchianChannel, runSD, runVar, runMAD | bounded | bounded | No movement on one history (bounded.csv:3-5,10-15,20-25,27,29-30) |
| Default RSI, both EMA forms, default ATR `atr`, default MACD, EMA-centred CCI and BBands | history dependent | unchanged | Legitimate recursive state |

Thirteen rows move and nineteen keep the bounded claim.

1. **Nothing is withdrawn.** Constructors, generated IDs, bundles,
   carry families and the count of 18 functions stay
   (R/indicator-ttr.R:1079-1083, ledgr_roadmap.md:639).
2. **The class is the honest label.** `history_dependent` here means the
   provider received the whole eligible segment. It makes no claim that
   rounding residue is meaningful state.
3. **Bounded stays strong.** A retained bounded row keeps exact
   same-runtime independence from older inputs. Declaring
   `history_class = "bounded"` on a reclassified row refuses through the
   existing contradiction rule (R/indicator-ttr.R:253-265).
4. **Literal bounded provider values** use `ledgr_indicator()` with a
   window-only `fn` that calls the provider. That is custom and the
   author owns it.
5. **New counterexamples.** If the shared comparison in Section 7 moves
   a retained bounded row during Cut 53, reclassify it under D1 in that
   cut and record the witness. After release, a counterexample on a
   bounded row is a correctness defect in supported use and blocks the
   claim until disposed.
6. **Provider values pass through.** Generic validation is unchanged.
   Post-warmup `NA_real_` is ready and invalid with
   `calculation_non_finite`. Post-warmup NaN and infinities refuse
   (R/features-engine.R:245-250). No special invalid cell, MFI
   convention, zero guarantee or range refusal is added.

By reading, the class changes only which rows form a run
(R/history-features.R:291-297). Prepared doubles should therefore change
only where a nonterminal inactive interval splits a run. Cut 53 must
confirm this by test.

## 5. Other changes that ship

1. **MACD readiness.** Use `max(nFast, nSlow) + nSig - 1` for all
   outputs and both smoothings in the public rule table, the resolver
   and the catalogue (R/indicator-ttr.R:28,739-741,1069-1070). Keep the
   period order as given. This is an integration error and D1 names it.
2. **Native arithmetic.** Keep WS92 as drafted. Compute native RSI from
   the window only. Make scalar and series EMA agree and preserve
   constants. Put the constructor's SMA series on the strict window
   mean. Returns stay unchanged as a control. The reference is canonical
   scalar R (AGENTS.md:49).
3. **Ties.** Native SMA is `mean()` of the stored window on the running
   platform. The [stored doubles](../contracts.md#contract-snapshot-bar-validation)
   decide a strict comparison. Test that scalar, series and pulse agree
   and that the decision equals the scalar's decision. Keep the constant
   and integer-tie controls. Record the seed-37 trade as an observation
   without a portable fill pin. A researcher who wants a margin writes
   it in the strategy.
4. **Known non-causal provider functions.** `ledgr_ind_ttr()` refuses
   default DPO, SAR and ZigZag by function name before construction,
   including the unregistered route. D2 states this rule for the shipped
   contract. Section 13 flags the timing for confirmation. Arbitrary R
   inside `ledgr_indicator()` stays under the sampled check only.
5. **One path.** No new execution mode, history class, width field,
   dependency, public registration or per-bar callback.

## 6. Identity

- **TTR rows carry no calculation token.** Seed v2 Section 6 and
  response F7 proposed one for ledgr-supplied arithmetic. After D2 no
  such arithmetic sits behind a TTR name. `params` already bind the
  function, version, input, output and arguments
  (R/indicator-ttr.R:243-249, R/indicator.R:306-308).
- **Reclassification binds on declared sessions.** The class enters the
  active fingerprint and the stored definition
  (R/features-engine.R:101-119, R/backtest-config.R:254-266). All
  thirteen rows change fingerprint and config identity there.
- **Bar-native fingerprints omit the class by contract**
  (contracts.md:3132-3139). That clock declares no lifetime family
  (R/history-substrate.R:52-58), so both classes should select the same
  rows. This is an inference. Cut 53 must show equal values,
  fingerprints and config hashes for the thirteen rows on that clock.
  A moved value stops the cut with `NEEDS_TYPE_2`.
- **MACD.** The corrected width changes `requires_bars` and
  `stable_after` and so the fingerprint on both clocks, for reversed
  periods only (R/indicator.R:306-307).
- **Native corrections bind in `params`.** A fingerprint covers the
  closure body, formals and direct captures. It does not cover a helper
  the closure calls (R/determinism.R:139,166-171). Stage 4 reproduced
  that gap for a helper swap (identity.csv:2-4). Each native family
  whose prepared values change adds an integer `calculation` revision to
  its `params`. RSI and EMA need it. SMA changes through its
  consolidated series function. Returns must keep its fingerprint.
- **Engine and stores.** Expect a new feature-engine hash
  (R/features-engine.R:18-94). An old precompute payload refuses with
  `ledgr_precomputed_engine_mismatch` before any candidate
  (R/precompute-features.R:213-221). A completed run ID returns its
  stored result without preparing (R/backtest-runner.R:387-398). A
  changed definition under an existing run ID refuses with
  `ledgr_run_hash_mismatch` (R/run-registration.R:82-84). No migration,
  reader fallback or compatibility argument.

## 7. Verification and cost

Ordinary preparation gains no work. Add no standing scalar comparison,
per-window provider call, shadow calculator, defect registry or routine
indicator warning. Keep the existing validation and sampled prefix
checks.

Extend the shared offline cases
(tests/testthat/test-context-ttr-adapter.R:27-53,143-178). A new row
should normally add call data to these checks.

1. **Provider agreement.** Each variant and output equals a direct
   provider call on independently built, policy-correct inputs for the
   same eligible segment. Cover singles, bundles, cache hits, gaps and
   restarts. A wrong column or wrong history must fail.
2. **History.** Append future bars and compare the whole common prefix
   for every row. Alter and delete older inputs for every bounded row,
   native and TTR. Use at least the Stage 4 history, the Spike 3 tie
   fixture, a flat window after movement and an offset coprime to the
   width. For a series, compare a restart with a fresh segment.
3. **Execution.** Take the sealed witnesses through run, sweep, explicit
   precompute, reuse and inspection after reopening on both clocks.
   Values, validity, targets and fills agree across paths and with the
   direct provider value on the running platform. Do not pin a residual
   or a fill count for a provider witness.

Measure matched preparation, peak memory and one end-to-end control
against the unchanged base on both clocks. Include bundles and
fragmented histories. The raw-call key includes the class
(R/indicator-ttr.R:1142-1148), so an SMA ATR bundle moves from one
provider call per segment to two, as the default ATR bundle makes today.
No speed claim follows from the spikes. Calling the provider per window
took 48.82 ms against 0.34 ms on 252 rows in the harness
([Spike 2 review](../../../dev/spikes/external_indicator_execution/review.md):21).

## 8. Disclosure and teaching

Bind the facts and their source. Section 12 leaves the surface to the
cut.

- Kind: native, verified adapter or custom.
- Provider, recorded version, function, output and arguments, read from
  `params`.
- History in three separate statements. Period comes from the
  arguments. Readiness is `stable_after`. Effective history is either
  the last N expected sessions or every eligible session since the last
  restart.
- Whether each declaration came from the catalogue, the author or a
  default.

Display reads resolved metadata or the stored definition. It never loads
the provider, calls it, runs the strategy or repeats certification.
Where confirming adapter status would need the provider, show the
recorded fields and say that status was not rechecked. Display wording
stays out of identity.

The [indicator teaching](../contracts.md#contract-documentation-indicators)
gains a prominent account of numerical ownership. It covers the choice
between native SMA and TTR SMA, restart behaviour, why flat or
zero-volume windows and strict thresholds deserve attention, and the
custom window route. It uses version-dated examples at TTR 0.24.4. A
dated example claims nothing about later versions.

## 9. Rejected alternatives

| Alternative | Source | Reason |
| --- | --- | --- |
| ledgr arithmetic behind TTR names, including the `maType` seam | Seed v1 | D1. The name and recorded version would cover numbers TTR never computed. Ownership grows with each defect and provider |
| Three tiers with a provider call per window | Response F4 | D2. The measured calculation cost rose by two orders of magnitude and constants still traded |
| Remove certified TTR SMA and runMean | Response F5 | D1 keeps both calls. Each has its own reproducible answer |
| Withhold MFI, CMF, CCI, percent B and SMA ATR | Seed v2 question 2, yes | D2. It loses ordinary workflows and breaks complete bundles |
| Ship the invalid-cell, MFI 50 and zero guarantees | Seed v2 question 2, no | D2. Each needs a domain detector or shadow calculation tracked across provider releases |
| Standing production scalar comparison | Response F2 | D2. Four samples miss failures, as ATR showed on the Stage 4 history |
| Keep the bounded label with a tolerance | Considered | A tolerance cannot keep a strict comparison on the same side |
| Rounding, epsilon, tick snapping, clipping or neutral values | Considered | They change strategy economics or hide a defect |
| Routine indicator warnings, a defect registry, upstream monitoring | Considered | D2. Continuing cost with no end |
| Calculation token on TTR rows | Seed v2 Section 6 | Section 6. Nothing local remains to label |
| Portable fill pin on the seed-37 tie | Seed v1 | The margin is 0.55 of a double step and may flip on another runtime |

## 10. What acceptance supersedes

The local repairs are withdrawn. They are not deferred to any later cut.

| Authority | Superseded | Retained |
| --- | --- | --- |
| [Revision 45](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45) | The four repairs for TTR RSI, CCI, percent B and CMF | The failing cases as witnesses, identity record, preparation measurement, generic validator, strategy API and fold |
| [Revision 46](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46) | "Retain the four TTR repairs" and "Correct MFI" in item 1 | MACD period handling, all native work, returns control, item 3. Section 4 is the reviewed disposition item 2 requires |
| [Undefined TTR calculations](rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows) | "Repair the selected output" in full, and the zero-fill expectation for the CMF pair | The reproduction as a dated witness under Section 7 |
| [Numerical amendment](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics) | MFI 50 and its range test, equality outside the window for SMA MACD, TTR SMA and runMean equal to 100, zero for SMA ATR and SMA MACD, the choice among recalculation methods | The exact bounded comparison for retained bounded rows, native RSI and EMA cases, the native SMA tie, the MACD width case, the parity corpus and engine identity, the bans on silent widening and rounding |
| [C10](rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators) | Nothing. Seed v1's exception is not adopted | Upstream owns calculations. Core owns eligibility, readiness, history, identity and replay |
| [v0.3.1 certification](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification) | For adapters: mathematical properties, domain tables and independent reference calculations | For adapters: causality, bounded history on bounded rows, recursive restart, provider agreement on the eligible history, execution. Built-ins keep every row |
| [Compatibility screen](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen) item 1 | Its v0.3.1 timing for the three TTR names | talib forms and all other items |
| [Roadmap](../ledgr_roadmap.md#indicator-numerics) | "Resolve numerical defects in TTR" at line 133 and bullets one and three | Native corrections, MACD inference, optional dependencies, single fold |

Contract rule groups change when Cut 53 implements, not on acceptance.
[Indicator computation](../contracts.md#contract-context-indicator-computation)
states what package tests verify for a catalogue row and what
`requires_bars` means for a provider series.
[TTR adapter](../contracts.md#contract-context-ttr-adapter) gains the
MACD rule, the reference per history shape and the three refusals.
[Indicator teaching](../contracts.md#contract-documentation-indicators)
gains Section 8. [Strict features](../contracts.md#contract-context-strict-features)
and [feature path](../contracts.md#contract-context-feature-path) keep
their text.

## 11. Changes to Cut 53 before acceptance

Only [tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml) sequences
work. The cut writer reconciles the draft with this record.

- **Cut fields.** Retitle the cut and WS93. Add Stage 6 and this record
  to `authority`. In `proposed_decisions` remove the local means and
  "TTR RSI can be undefined". Replace "block closure and return its
  certification to review" with Section 4 rule 5. Rewrite `identity` to
  Section 6.
- **LDG-3386.** Unchanged.
- **LDG-3387.** Unchanged in scope. Add the `calculation` revision and
  the returns fingerprint control.
- **LDG-3388.** Replace. New scope is the Section 4 reclassification,
  the class expectations (test-context-ttr-adapter.R:143-157), the
  history checks of Section 7 for all 32 bounded rows, the evidence
  reader's class branch (R/history-frame.R:499) and the three refusals.
- **LDG-3389.** Keep the MACD width correction and its first acceptance
  item, compared with direct TTR. Remove "window-local reductions" and
  the second acceptance item.
- **LDG-3390.** Keep. Add the bar-native identity check, the disclosure
  facts, the dated teaching examples and a disposition per form from
  Section 4. Drop every expectation of a corrected TTR value.
- **Review.** WS93 changes public semantics for thirteen rows. Its close
  review still verifies an accepted direction and stays Type 1.

## 12. Open questions promoted to spec-cut

1. Which reader shows the Section 8 facts for a stored run, and the
   exact wording. Default: `print()` and `ledgr_feature_contracts()` for
   definitions, and the existing run reader that lists stored feature
   definitions. Coordinate with the WS11 inspection audit.
2. Flat native RSI. Default: keep 100
   (R/indicator-builtins.R:114, R/features-engine.R:218).
3. The NaN refusal names only the feature
   (R/features-engine.R:248-250). Default: also name the instrument and
   first session where the segment is known, with no loop over cells.
4. The constructor fails on an unregistered function with no optional
   arguments (R/indicator-ttr.R:224). Default: fix it in this cut.
5. Which dated examples enter the teaching. Default: constant 100.10
   SMA, the CMF zero-volume pair and the MFI zero-flow pair.

## 13. Later obligations and maintainer confirmation

**Accepted obligations for the [RFC pipeline](README.md#rfc-pipeline).**

- v0.3.1 certification follows the Section 10 row. A new adapter row,
  TTR or talib, enters as a provider series unless it passes the shared
  bounded comparison. Trigger: the v0.3.1 catalogue cut.
- Debug comparisons in v0.3.1 use the promised reference. Built-ins use
  the scalar oracle. Bounded adapter rows use the provider on the
  isolated window at the existing sampled positions. Provider series get
  none. Production comparisons stay off unless v0.3.1 measurement
  decides otherwise.
- Evidence on a second runtime and on real data before any
  cross-platform statement. Trigger: WS13 or the first CRAN preparation.

**Speculative.** Restoring a bounded class or lifting a refusal after an
upstream fix needs reviewed evidence on the actual version. The
[MFI](../ledgr_v0_2_3_spec_packet/ttr_mfi_issue_draft.md) and
[CMF](../ledgr_v0_2_3_spec_packet/ttr_cmf_issue_draft.md) drafts are
unsubmitted. Filing is the maintainer's separate choice and does not
gate acceptance.

**For the maintainer.** No unresolved product choice blocks the cut.
Four choices were made in synthesis and need confirmation at framing
review.

1. D2's refusal of known non-causal integrations lands in Cut 53
   (Section 5 item 4). D2 speaks of "restoring support", which reads as
   removal now. No bypass was observed and the earlier stages kept this
   in v0.3.1. If v0.3.1 should keep it, strike the refusal and keep the
   sealed witnesses.
2. A retained bounded row that fails during Cut 53 is reclassified
   without another decision round (Section 4 rule 5). This extends D1's
   rule to rows D1 did not name, including SMA RSI.
3. TTR rows get no calculation token and changed native rows get a
   `params` revision (Section 6).
4. The roadmap and macro plan edits in Section 10 are the maintainer's
   to apply.
