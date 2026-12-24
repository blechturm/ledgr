# Which indicator did I trade? · Synthesis, revision 3

Role: record, RFC stage 7 for v0.3.0 in the retained v0.2.3 packet.
Status: accepted 2026-12-22.
Authority: D1 to D6, P1 to P3 and N1 to N2 bind this record (Sections
2 and 14). Sections 4 to 10 bind their stated pending scope. Section 12
records supersessions and Section 16 routes the
[open obligations](README.md#external-indicator-obligations).

Revision 3 replaces [revision 1](rfc_external_indicator_contract_v0_2_3_synthesis.md)
and [revision 2](rfc_external_indicator_contract_v0_2_3_synthesis_v2.md)
which remain available as historical drafts. The maintainer accepted the
focused recheck framing and patched revision 3 after the independent
[Stage 8 pass](rfc_external_indicator_contract_v0_2_3_final_review_v3.md#focused-stage-8-recheck--2026-12-22).
Codex drafted the briefs. The cycle is closed. This status entry follows
the reviewed text identified by SHA-256 in the recheck.

**Stage 8 correction, 2026-12-22.** The maintainer accepted the
[review framing and four findings](rfc_external_indicator_contract_v0_2_3_final_review_v3.md)
and confirmed N1 and N2 in Section 14. Codex patched the admission and
minimum-period instructions (F1), bundle costs (F2), the raw provider
comparison (F3) and history and repeat-read claims (F4). The review
identifies the original text by hash. Earlier drafts remain unchanged.

Author: Claude Fable 5.2 in a fresh session. The same model wrote
revisions 1 and 2 and the first focused review in other sessions. Codex
wrote [seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md), the
Stage 8 reports and the [focused WMA response](rfc_external_indicator_contract_v0_2_3_response_v3.md).
Weigh the rotation accordingly.
Reviewed range: `24299fa7` on `release/v0.3.0` with the uncommitted cycle
files, the spike folders under `dev/spikes/` and the working-tree
[tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml) holding draft
Cut 53. The macro plan in that checkout runs through revision 54, dated
2026-12-23. Claude used repository reads only. Section 17 distinguishes
that reading from the reviewers' execution evidence.
[Contracts](../contracts.md#contract-context-indicator-computation)
describe shipped behaviour until Cut 53 implements. Cut 53 stays a draft.
Cycle: stages 2 to 8 ran. A focused Type 2 review, D3 and D4, revision 2,
the confirmation of P1 to P3, a second Stage 8 pass that stopped on one
finding, a second focused response and D5 and D6 followed. The spikes
and the [Stage 4 probe](../../../dev/spikes/external_indicator_contract/probe_findings.md)
stood in for stage 1.

## 1. Decision

Ship three promises and record which one applied to each feature of a
committed run.

| Kind | What ledgr promises | Who owns the arithmetic | Test reference |
| --- | --- | --- | --- |
| Native | The documented calculation on the admitted window, exact on the running platform | ledgr | Canonical scalar R on the window |
| Verified adapter | The requested provider call, at a recorded version equal to the installed one, on the eligible history, with the right inputs, arguments, output, readiness, history class, causal delivery and identity | The provider. ledgr owns named derivations such as the MACD histogram | A direct provider call on the same history shape |
| Custom | The declared input and execution contract with the existing preflight checks | The author | None beyond the existing sampled checks |

A verified adapter has two history shapes. A **bounded** row depends only
on its last `requires_bars` expected sessions, in value and in validity,
and must pass an exact older-data comparison. A **provider series** row
uses `history_dependent`. The provider receives the whole eligible
segment since the last start or restart, and any session in that segment
may affect a value or its validity. A single result need not depend on
every earlier price.

Of the 32 bounded TTR rows, 14 become provider series, 17 keep the
bounded claim with a recorded basis and WMA splits by period. One-period
WMA becomes a provider series. WMA with a period of two or more stays
bounded. No TTR row is repaired, withheld, masked or clipped. Native RSI,
EMA and SMA are corrected. MACD readiness is corrected. The adapter
refuses TTR DPO, SAR and ZigZag. A fresh calculation refuses when the
installed provider differs from the recorded version. Each committed run
keeps a small feature record that a colleague can read without the
provider or the strategy. The shared offline checks exercise the minimum
admitted period beside an ordinary one.

## 2. Received decisions

| Decision | Source | Substance | Applied in |
| --- | --- | --- | --- |
| D1 | [Stage 6](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md) | Keep literal provider series beside native calls. The provider owns its arithmetic. Keep two history classes and exact window independence for every retained bounded claim. Correct integration errors such as MACD readiness. Never substitute native arithmetic, round signals or change strategy predicates | 5, 6, 7 |
| D2 | Stage 6 | Retain coverage and complete bundles. Withdraw local repairs and restrictions. Accept that a finite, misleading provider value can change a trade. Keep generic validation. Teach numerical ownership with version-dated examples. No routine warnings, defect registry, upstream monitoring, shadow calculators, production comparisons or per-window provider calls. Refuse known non-causal integrations, aliases and fallback included | 5, 6, 9, 10 |
| D3 | [Decisions after Stage 8](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md) | SMA-smoothed TTR RSI is a provider series. Record the basis for each retained bounded claim. A new counterexample needs evidence and an explicit disposition. No blanket authority | 5 |
| D4 | Same record | Lean feature provenance with each committed run, captured from preparation, outside economic identity, with the pre-CRAN format bump. Reopening works without the provider. WS11 owns the reader and WS12 the teaching | 8 |
| P1 | [Confirmation](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v3.md) | Refuse every adapter form of TTR DPO, SAR and ZigZag in Cut 53, in both constructors | 6 |
| P2 | Same record | A stale provider version refuses before strategy entry with a classed error naming the feature and both versions. No silent custom execution and no rewritten version | 6, 7 |
| P3 | Same record | Native RSI and EMA add an integer `calculation` revision to `params`. Native SMA changes through its series function. Returns stay unchanged. TTR rows carry no token | 7 |
| D5 | [WMA and minimum periods](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v4.md) | One-period TTR WMA is a provider series at concrete resolution, with its ID, one required close, default `stable_after = 1` and eligible carry. Direct and parameterized calls agree. Periods of two or more keep the bounded claim | 5, 7 |
| D6 | Same record | The shared offline checks include the minimum admitted period beside an ordinary one. No routine runtime check and no suite per indicator | 9 |
| N1 | [Section 14](#14-confirmed-interpretations) | Refuse a stale provider version at the first existing certification opportunity. Only a registered durable preparation failure leaves a failed run | 6, 8, 9, 13 |
| N2 | Same section | Check each period argument independently at its smallest constructor-admitted value, including all three MACD periods, in the shared offline cases | 9, 13 |

## 3. What revision 3 changes

The [second Stage 8 pass](rfc_external_indicator_contract_v0_2_3_final_review_v2.md)
returned `NEEDS_TYPE_2` on one blocking finding, added three wording
qualifications and stopped before finishing its remaining checks. The
focused response examined the finding. D5 and D6 dispose of it. This
revision applies both, corrects the qualifications and rechecks the
[first report's](rfc_external_indicator_contract_v0_2_3_final_review.md)
five findings against the code.

**Second Stage 8 report.**

| Item | Checked by reading | Disposition | Where |
| --- | --- | --- | --- |
| WMA(1) fails the retained bounded guarantee | The constructor admits `n = 1` with width 1 (R/indicator-ttr.R:726,746-750). The row is catalogued bounded (1073). The variant matcher drops required arguments, so a period cannot select a row today (366-377). The shared case uses `n = 10` only (tests/testthat/test-context-ttr-adapter.R:30, [bounded.csv](../../../dev/spikes/external_indicator_contract/bounded.csv):3). A post-warmup `NA` is accepted as ready and invalid (R/features-engine.R:244-256) | D5. The one-period form becomes a provider series. D6 adds minimum periods to the shared checks | 5, 7, 9, 13 |
| The version statement applies at concrete resolution | Parameterized constructors return unresolved declarations with no version (R/indicator-ttr.R:162-178, 503-534). Resolution calls the constructor for each candidate (R/feature-parameters.R:239-249, 275-281) | Corrected | 6 |
| Certification can precede registration | Declared-session experiment construction certifies each concrete indicator (R/experiment.R:368-372, R/availability-policy.R:274-280). Preparation certifies again after registration (R/backtest-runner.R:371,536, R/history-features.R:397) | The P2 refusal has an admission stage and a durable preparation stage | 6, N1 |
| `used_before_window` needs a valid or carried cell | R/history-frame.R:1268-1271 | Corrected | 5 |
| The histogram derivation is ledgr's | R/indicator-ttr.R:995-997 | Stated in the token reasoning | 7 |
| TTR exports DPO, SAR and ZigZag under those names only | The reviewer's executed check (final review v2:78-79). Name normalisation maps case variants to the export (R/indicator-ttr.R:640-650) | Lifts revision 2's alias limit | 6 |
| Follow-up: WMA periods 2 to 5 agreed on one fixture | The coordinating agent's executed check (final review v2:105-119) | WMA with two or more periods still rests on shared checks alone | 5 |

**First Stage 8 report.** Revision 2's dispositions stand and are restated
in the sections named.

| Finding | Disposition | Where |
| --- | --- | --- |
| F1. SMA-smoothed TTR RSI fails the bounded promise | D3. Provider series, a recorded basis for each retained bounded row, explicit disposition of any later counterexample | 5 |
| F2. The MACD handoff keeps a contradictory test | 34 bars is a readiness and input minimum. Each history is compared with its own provider call. The fill pair is an observation | 6, 13 |
| F3. The installed-version check disappeared | D4 restores the check and P2 makes a mismatch refuse | 6, 7, 9 |
| F4. Stored inspection promised facts absent from the record | D4. A lean record per committed run. Limits stated | 8, 10 |
| F5. Authority scope, integration checks, refusal evidence | The header and Section 12 state the binding scope. Integration checks stay. P1 decides the refusal scope beyond the explicit-default evidence | 9, 12 |

**New in revision 3 beyond the Stage 8 items.** The macro plan's release
definition still requires an invalid CMF cell, which D2 withdrew
(macro_plan.md:4138-4142). The contract sentence that keys the catalogue
by function, output and algorithm argument needs a period condition for
WMA (contracts.md:3094-3097, 3220-3223). Draft Cut 53's `release_impact`
excludes a new public surface while P1, P2 and D4 add two refusals and a
stored record (tickets.yml:11592-11599). Section 12 and Section 13 carry
all three.

## 4. Supported workflows

- **Strict crossover on a mean.** Both calls stay (D1).
  `ledgr_ind_sma(20)` gives the mean of the 20 stored closes.
  `ledgr_ind_ttr("SMA", input = "close", n = 20)` gives TTR's series value
  on the eligible history. On constant 100.10 the TTR series gave
  100.09999999999998 and two fills
  ([identity.csv](../../../dev/spikes/external_indicator_contract/identity.csv):2).
  That trade is accepted.
- **A colleague starts the data earlier.** A provider series can differ
  when the eligible history differs. Equal sealed data, resolved
  definition, provider version and runtime give equal values. Moving only
  the [scoring start](../contracts.md#contract-execution-window-start)
  keeps the feature prefix.
- **RSI threshold at 50.** With `maType = "SMA"`, one changed close before
  the 15-bar window moved bar 16 across 50 and the fills from zero to two
  (final review:37-55). The row now carries the history it uses (D3). A
  researcher who needs the 15-close window uses native `ledgr_ind_rsi(14)`
  once WS92 lands.
- **A period sweep that includes one.**
  `ledgr_ind_ttr("WMA", "close", n = ledgr_param("period"))` keeps one in
  the grid (D5). At TTR 0.24.4 the first observation of each provider call
  is `NA`. On closes `101:110`, dropping the preceding day changed two
  fills to none on the same decision day (final review v2:50-60). The
  candidate now carries the history it uses. The first session of a
  segment, including the first after a nonterminal lifetime-inactive
  interval, is ready and invalid. A researcher who needs the close on that
  bar reads the close.
- **Oscillators on thin or halted names.** A finite and misleading
  provider value can reach a strategy (D2). At TTR 0.24.4, CMF took either
  sign on twenty zero volumes and MFI gave 0 or 85.71 on zero directional
  flow ([probe.csv](../../../dev/spikes/indicator_numerics/probe.csv):2-3,21-22).
  A flat input stopped preparation for TTR RSI, CCI and percent B
  (probe.csv:5-15).
- **Names with lifetime gaps.** A moved row restarts and warms up after a
  nonterminal inactive interval. It can lose a signal the bounded label
  would have produced (D1, D3, D5).
- **Rerunning a saved or handed-over definition.** Today a definition
  saved under TTR 0.24.3 runs as custom under 0.24.4 while the stored
  config keeps 0.24.3 (final review:140-147). In v0.3.0 it refuses before
  any strategy call and names both versions (P2). Rebuilding the indicator
  records the installed version and gives a new identity. This matches the
  roadmap's rerun condition (ledgr_roadmap.md:119-120).
- **Requesting DPO, SAR or ZigZag through the adapter.** The constructor
  refuses and names the custom route (P1). An explicit `ledgr_indicator()`
  remains available under the sampled check, which proves nothing about
  causality (contracts.md:3267-3269).
- **Opening a colleague's file.** The reader can identify each prepared
  feature's kind, history rule, inputs, provider call and versions without
  TTR and without the strategy (D4). The file does not hold the feature
  value at a decision or show which feature the strategy consulted.

The promises at stake are no lookahead,
[exact bounded windows](../contracts.md#contract-context-strict-features),
versioned identity with run idempotence, one fold, one preparation path
and stored inspection that executes neither provider nor strategy.

## 5. TTR support in v0.3.0

The catalogue has 44 TTR rows, 32 bounded and 12 history dependent
(R/indicator-ttr.R:1055-1097). Every catalogue row is already computed by
one provider call per run of available rows (R/indicator-ttr.R:1152-1177,
R/history-features.R:314-322). No shipped check compares a catalogue cell
with its own window (R/history-features.R:651-656). Evidence is the Stage
4 comparison on one 900-bar history plus the named fixtures, on Windows
R 4.6.1 with TTR 0.24.4. It shows counterexamples. A clean row proves
little.

**Rows that become provider series.**

| Catalogue rows | Count | Evidence | Authority |
| --- | ---: | --- | --- |
| SMA and non-cumulative runMean | 2 | Deleting 41 older bars moved all 840 compared values (bounded.csv:2,9) | D1 |
| MACD `macd`, `signal`, `histogram` with `maType = "SMA"` | 3 | bounded.csv:31-33 | D1 |
| BBands `dn`, `mavg`, `up`, `pctB`, default centre | 4 | bounded.csv:16-19 | D1, D2 |
| CCI, default centre | 1 | bounded.csv:6 | D1, D2 |
| MFI and CMF | 2 | bounded.csv:7-8 | D1, D2 |
| ATR `atr` with `maType = "SMA"` | 1 | Clean on the Stage 4 history (bounded.csv:28). The tie fixture moved all 37 comparisons ([Spike 3 review](../../../dev/spikes/external_indicator_rolling/review.md):24-27) | D1, D2 |
| RSI with `maType = "SMA"` | 1 | Clean on the Stage 4 history (bounded.csv:26). The Stage 8 witness changed fills (final review:37-55) | D3 |
| WMA with `n = 1` | part of 1 | The first cell of each call is `NA`. The sealed pair changed validity and fills (final review v2:36-60) | D5 |

**Rows that keep the bounded claim, with their basis (D3).**

| Catalogue rows | Count | Reason across the family | Shared-check evidence |
| --- | ---: | --- | --- |
| ATR `tr`, `trueHigh`, `trueLow` in both variants | 6 | Each value uses the current bar and the previous close | bounded.csv:13-15,27,29-30 |
| ROC and momentum | 2 | Each value uses a fixed pair of closes | bounded.csv:4-5 |
| aroon `aroonUp`, `aroonDn`, `oscillator` | 3 | Each value is the position of a window extreme | bounded.csv:20-22 |
| DonchianChannel `high`, `mid`, `low` | 3 | Each value is a window extreme or their midpoint | bounded.csv:23-25 |
| runSD, runVar, runMAD | 3 | None established by reading | bounded.csv:10-12 |
| WMA with `n >= 2` | part of 1 | None established by reading | bounded.csv:3 at `n = 10`. Periods 2 to 5 agreed on one fixture (final review v2:105-119) |

Counted on today's rows, 14 move, 17 stay and one splits. If the cut
expresses the split as its own catalogue row, the catalogue holds 45
rows, 18 bounded and 27 history dependent, across the same 18 functions.
The 12 existing history-dependent rows are unchanged. They are default
RSI, both EMA forms, default ATR `atr`, default MACD, EMA-centred CCI and
EMA BBands.

The reasons come from the indicators' definitions. I did not read TTR
source. Cut 53 confirms each reason against the provider at the tested
version or records that the row rests on the shared checks alone. The
dispersion rows and WMA with two or more periods rest on checks alone
today. Section 9 widens the fixtures and adds minimum periods before
those labels are kept.

1. **Nothing is withdrawn (D2).** Constructors, generated IDs, bundles,
   carry families, widths and the count of 18 functions stay
   (R/indicator-ttr.R:14-20, ledgr_roadmap.md:639).
2. **What the label means (D1, D5).** `history_dependent` here says the
   provider received the whole eligible segment. It makes no claim that
   rounding residue is meaningful state or that every earlier price
   matters.
3. **Bounded stays exact (D1).** A retained bounded row keeps exact
   same-runtime independence from older inputs in value and validity.
   Declaring `history_class = "bounded"` on a moved row refuses through
   the existing contradiction rule (R/indicator-ttr.R:253-265).
4. **SMA RSI (D3).** The row keeps its ID, period, `n + 1` input
   requirement, readiness and `input_carry = "excluded"`. Both TTR RSI
   variants now use segment history. Native flat RSI returns 100
   (R/indicator-builtins.R:114) where TTR stops preparation
   (probe.csv:7-8). Native arithmetic is never substituted for TTR.
5. **One-period WMA (D5).** The form keeps the ID `ttr_wma_1`, one
   required close, default `stable_after = 1` and eligible input carry.
   The row is selected at concrete resolution inside the catalogue lookup
   that the constructor, parameter resolution and certification already
   share (R/indicator-ttr.R:252,390-410,1110-1126,
   R/feature-parameters.R:239-249). `n = 1` and `n = 1L` select the same
   row. The matcher compares with `identical()` today
   (R/indicator-ttr.R:380-383), so the cut compares the period by value.
   A width override or an unregistered argument still leaves the
   catalogue (R/indicator-ttr.R:397-403, contracts.md:3097-3099). The
   first cell stays the provider's `NA` under the ordinary validity rule.
   There is no local repair, warning, version branch or per-window call.
   A later provider fix changes that cell with no adapter change.
6. **Restart.** A nonterminal lifetime-inactive interval splits a provider
   series, which warms up again. A bounded window counts expected sessions
   across it (R/history-features.R:289-297). A missing required input and
   a terminal interval break runs in both classes
   (R/history-features.R:298-305).
7. **Literal bounded provider values.** Use `ledgr_indicator()` with a
   window-only `fn` that calls the provider. That is custom and the author
   owns it.
8. **Provider values pass through (D2).** Generic validation is unchanged.
   Post-warmup `NA_real_` is ready and invalid with
   `calculation_non_finite`. Post-warmup NaN and infinities refuse
   (R/features-engine.R:245-250). No special invalid cell, MFI convention,
   zero guarantee or range refusal is added.
9. **A new counterexample (D3).** If a shared check, the minimum-period
   cases included, moves a retained bounded row during Cut 53, the
   workstream stops and brings the witness to the maintainer for an
   explicit disposition. Nothing is reclassified automatically. After
   release such a counterexample is a correctness defect in supported use
   ([product relevance rule](../rfc_cycle.md#briefs)).

By reading, the class only selects which rows form a run
(R/history-features.R:289-297). Prepared values should therefore change
only where a nonterminal inactive interval splits a run. Cut 53 confirms
this by test. History evidence changes on both clocks because the reader
branches on the class (R/history-frame.R:490-506). For a moved row
`used_before_window` is TRUE when the returned window starts after the
data start and holds at least one valid or output-carried cell
(R/history-frame.R:1268-1271). Public `ledgr_history_frame()` selection
still reports required and carried input counts and the carried share
over the selected history for both classes
(R/history-frame.R:731-766,1118-1165,1331-1339). Only the separate
dependency-window counts in `ledgr_history_feature_planes()` are specific
to bounded rows (R/history-features.R:715-719,777-795).

## 6. Other changes that ship

1. **MACD readiness (D1).** Use `max(nFast, nSlow) + nSig - 1` for all
   outputs and both smoothings in the rule table, the resolver and the
   catalogue (R/indicator-ttr.R:28,739-741,1069-1070). Keep the period
   order as given. Periods (26, 12, 9) move from 20 bars to 34. The first
   Stage 8 reviewer saw the first finite signal at 34 for both smoothings
   (final review:126-128). For SMA MACD the 34 bars are a readiness and
   input minimum. The series may still depend on earlier bars.
2. **Native arithmetic (D1, D3, P3).** Keep WS92 as drafted. Compute
   native RSI from the window only. Make scalar and series EMA agree and
   preserve constants. Put the constructor's SMA series on the strict
   window mean (R/indicator-builtins.R:27-29, R/features-engine.R:272-286).
   Returns stay unchanged as a control. The reference is canonical scalar
   R (AGENTS.md:49).
3. **Ties.** Native SMA is `mean()` of the stored window on the running
   platform. The [stored doubles](../contracts.md#contract-snapshot-bar-validation)
   decide a strict comparison. Test that scalar, series and pulse agree
   and that the decision equals the scalar's decision. Keep the constant
   and integer-tie controls. Record the seed-37 trade as an observation
   with no portable fill pin.
4. **Provider version check (D4, P2, N1).** A concrete definition built by
   `ledgr_ind_ttr()` or `ledgr_ind_ttr_outputs()` records the TTR version
   when it is resolved (R/indicator-ttr.R:243-249, 592-598). A
   parameterized declaration holds no version until resolution. Before any
   fresh calculation ledgr compares the recorded version with the
   installed one. A mismatch raises a classed error naming the feature and
   both versions. It never proceeds as custom and never rewrites the
   recorded version. Refuse at the first existing certification opportunity.
   Declared-session experiment construction checks concrete definitions
   and skips unresolved declarations and factories. A refusal there
   creates no run (R/experiment.R:368-372, R/availability-policy.R:261-280).
   Fresh preparation checks the resolved definitions for run, sweep,
   explicit precompute and pulse inspection (R/history-features.R:397,
   R/backtest-runner.R:536, R/sweep.R:279-310, R/precompute-features.R:91,
   R/pulse-snapshot.R:403). This covers bar-native runs and later resolution
   as well as definitions that became stale after admission. A durable run
   that refuses during preparation records `FAILED` before any strategy
   call (contracts.md:3270-3273). Sweep and precompute refusals write
   nothing. Opening stored results needs no version check. Section 7
   distinguishes a repeat invocation. A hand-written `ledgr_indicator()`
   keeps its `params` as the author's claim and gets no provider check.
5. **Known non-causal provider functions (D2, P1).** The adapter refuses
   every argument form of TTR DPO, SAR and ZigZag. The refusal follows
   name normalisation and precedes the parameterized return and any
   provider call in both constructors (R/indicator-ttr.R:158-178,
   500-534). Normalisation maps case variants to the exported name
   (R/indicator-ttr.R:640-650), and the second Stage 8 reviewer found no
   other export of these functions. A saved adapter definition of these
   functions refuses in preparation and never reaches the custom
   fall-through (R/history-features.R:79-85, R/indicator-ttr.R:1110-1131).
   The evidence covers explicit defaults on two histories each
   ([sealed.csv](../../../dev/spikes/external_indicator_contract/sealed.csv):5-7).
   The wider scope is P1's decision. Arbitrary R inside
   `ledgr_indicator()` stays under the sampled check only.
6. **One path.** No new execution mode, history class, width field,
   dependency, public registration or per-bar callback (AGENTS.md:9-14).

## 7. Identity

- **Declared sessions.** The class enters the active fingerprint and the
  stored definition (R/features-engine.R:101-119,
  R/backtest-config.R:254-266). The fourteen moved rows and `ttr_wma_1`
  change fingerprint, feature set hash and config hash there. WMA with
  two or more periods keeps its identity.
- **Bar-native, class change alone.** Bar-native fingerprints omit the
  class by contract (contracts.md:3132-3139). The catalogue variant label
  enters no fingerprint (R/indicator.R:288-309). That clock declares no
  lifetime family (R/history-substrate.R:79-90), so both classes should
  select the same rows. This is an inference. Cut 53 shows equal values,
  fingerprints and config hashes for the fourteen rows with ordinary
  periods and for `ttr_wma_1`. A moved value stops the cut with
  `NEEDS_TYPE_2`.
- **MACD width change.** Reversed periods change `requires_bars` and
  `stable_after`, so the fingerprint changes on both clocks and in both
  smoothings (R/indicator.R:306-307). Test this apart from the class-only
  case.
- **Provider version.** `params$ttr_version` is part of the fingerprint
  (R/indicator-ttr.R:245, R/indicator.R:308). A definition rebuilt under
  another TTR version is a different identity. The check in Section 6
  keeps the stored version true to what computed.
- **Tokens (P3).** TTR rows carry no calculation token. The provider
  computes every TTR value. One ledgr derivation remains behind a TTR
  name, the MACD histogram as `macd` minus `signal`
  (R/indicator-ttr.R:995-997). Cut 53 leaves it unchanged, so nothing
  needs a label. A fingerprint covers a closure's body, formals and
  direct captures and misses a helper it calls
  (R/determinism.R:139,166-171). Stage 4 reproduced that gap
  (identity.csv:2-4). Native RSI and EMA therefore add an integer
  `calculation` revision to `params`. The cut checks the resulting
  fingerprint and config hash changes on both clocks and under aliases.
  Native SMA changes through its series function. Returns must keep its
  fingerprint.
- **Engine.** Expect a new feature-engine hash, since the catalogue rows
  and adapter helpers are bound (R/features-engine.R:84-94,
  R/indicator-ttr.R:1035-1046). An old precompute payload refuses with
  `ledgr_precomputed_engine_mismatch` before any candidate
  (R/precompute-features.R:213-221).
- **Store format (D4).** The feature record changes the stored format.
  The schema version rises from 131 (R/experiment-store-schema.R:1) and
  older stores refuse with `ledgr_store_rebuild_required`
  (contracts.md:1872-1879). Snapshot content and hashes are untouched.
  The change lands before the format freeze (ledgr_roadmap.md:111).
- **Idempotence.** Invoking `ledgr_run()` again can materialize a feature
  factory or resolve parameters before registration. A constructor can
  call the provider in that step (R/backtest.R:181-206,
  R/experiment.R:597-616, R/indicator-ttr.R:243-250). Once registration
  confirms an unchanged completed ID, the runner returns the stored
  result without preparing features again (R/backtest-runner.R:371-389).
  A changed definition under an existing run ID refuses with `ledgr_run_hash_mismatch`
  (R/run-registration.R:82-84). No migration, reader fallback or
  compatibility argument (AGENTS.md:21-25).

## 8. Run feature record (D4)

**Contents.** One entry per resolved feature of a committed run.

- The kind, native, verified adapter or custom, as preparation classified
  it (R/history-features.R:61-85).
- The effective history class, required fields and input-carry family as
  preparation used them, on both clocks. Today the stored definition
  carries these on declared sessions only (R/backtest-config.R:254-266).
  For `ttr_wma_1` the record reads verified adapter and history
  dependent.
- Existing records are reused: ID, `params`, `requires_bars`,
  `stable_after` and fingerprint (R/backtest-config.R:247-253), the
  history policy, and the installed versions written at registration
  (R/strategy-provenance.R:59-74).

**Capture.** Registration writes the config before preparation
(R/backtest-runner.R:371, R/run-registration.R:16,142-173). Certification
runs inside preparation (R/backtest-runner.R:536,
R/history-features.R:397). Preparation hands back the classification it
used and the run writes the record once, before the first pulse. No
second classification pass and no provider call serve the record.
A refusal at this post-registration step leaves the run `FAILED` with
no strategy call (contracts.md:3270-3273). The earlier admission check
in Section 6 has no run to mark failed.

**Identity and format.** The record stays outside `config_hash`. The
stored config is hashed whole apart from named exclusions
(R/config-hash.R:28-61), so the record needs a home outside `config_json`
or an explicit exclusion. Section 7 states the format bump.

**Reuse and reopening.** Reuse of a matching completed ID preserves the
original record and skips feature preparation after registration.
Opening the stored record uses stored rows alone and needs neither the
provider nor the strategy. Section 7 covers work before registration.

**Attested and claimed.** For a native or verified adapter row ledgr
attests the calculation, because the package constructor's own functions
computed it (contracts.md:3186-3188). For a verified adapter it also
attests that the recorded provider version equalled the installed one at
preparation. For a custom row ledgr attests the kind, the fingerprint,
readiness and the history rule applied. A provider name, version or
argument in custom `params` is the author's claim, whatever the ID says.
The version at resolution and the installed versions at registration are
shown as two labelled facts.

**Limits.** The record stores no origin for individual declarations, no
explanatory text and no per-pulse feature values. Text is generated on
read. A list of prepared features cannot establish which signals a
strategy consulted at a pulse or why arbitrary code traded. A supplied
`intent_reason` is the strategy's own statement. Sweep candidates and
precompute payloads are not committed runs and keep their current
records.

**Owners.** Cut 53 owns capture, correctness and evidence. The
[WS11 audit](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
owns discovery and the reader. WS12 teaches capabilities and limits.

## 9. Verification and cost

Compare versions once per adapter-built definition at each existing
certification stage (N1). Capture adds one small write per run. There
is no standing scalar comparison, per-window provider call, shadow
calculator, defect registry or routine indicator warning (D2, D6).
The existing validation and
sampled prefix checks stay (R/history-features.R:621-650).

Extend the shared offline cases
(tests/testthat/test-context-ttr-adapter.R:27-53,143-178). A new row
should normally add call data to these checks.

1. **Provider agreement.** Compare each variant and output with a direct
   provider call on independently built, policy-correct inputs for the
   same eligible segment. Check the outcome under item 4, including any
   required refusal. Cover singles, bundles, cache hits, gaps and
   restarts. A wrong column or wrong history must fail. Today's parity
   test uses one unbroken history and the restart test covers EMA only
   (test lines 168-178, 195-221).
2. **History.** Append future bars and compare the whole common prefix
   for every row. Alter and delete older inputs for every bounded row,
   native and TTR. Use at least the Stage 4 history, the Spike 3 tie
   fixture, the Stage 8 RSI vector, a flat window after movement and an
   offset coprime to the width. For each provider series compare a restart
   with a fresh segment. Keep the counterexamples as witnesses that fail
   if a moved row is labelled bounded again.
3. **Minimum periods (D6, N2).** For each TTR catalogue function exercise
   each applicable period argument at its minimum beside the ordinary
   case. Vary one argument at a time as specified in Section 14.
   Check the first eligible observations, validity and a restart against
   each history's own provider call. The reference follows the promised
   class, the isolated window for a bounded row and the same eligible
   segment for a provider series. Include the WMA boundary: periods 1 and
   2, the first two positions of a segment, a real restart and a
   nonterminal inactive interval.
4. **Validity and recovery.** Check short inputs, first usable rows,
   gaps, carry evidence, recovery and the ready and valid planes for every
   adapter row. Preserve raw provider values before comparison. Apply
   warmup masking only before `stable_after`. From that position onward,
   ordinary `NA` is ready and calculation-invalid. NaN or either infinity
   requires `ledgr_invalid_feature_output` (contracts.md:3119-3123,
   R/features-engine.R:244-256). Keep the ordinary tests intact. The
   existing `ttr_direct()` converts NaN to NA, and the ordinary test
   expects a nonmissing first eligible cell. Neither assumption applies
   to the new minimum-period checks
   (tests/testthat/test-context-ttr-adapter.R:54-73,168-178). For example,
   the [review](rfc_external_indicator_contract_v0_2_3_final_review_v3.md)
   saw post-warmup NaN for CCI(1) and ordinary NA for runSD(1) and
   runVar(1) with TTR 0.24.4. Compare with the provider being tested.
   Flat and zero-volume inputs exercise the generic path only. No test
   expects a particular provider value in a degenerate window.
5. **Execution.** Take the sealed witnesses through run, sweep, explicit
   precompute, reuse and pulse inspection after reopening on both clocks.
   Values, validity, targets and fills agree across paths and with the
   direct provider value for that history on the running platform. Do not
   pin a residual or a fill count for a provider witness. The RSI pair,
   the WMA pair and the MACD pair (probe.csv:23-24) stay as dated
   observations.
6. **Version and record.** Show the N1 refusal before strategy entry
   separately at declared-session admission (no run) and in fresh
   preparation (a registered durable run records `FAILED`). Distinguish
   engine-only precompute refusal, reuse of a matching completed ID and
   opening the stored result without a provider. For the record,
   cover a custom lookalike with TTR-shaped `params`, a
   renamed feature, a bar-native run, `ttr_wma_1`, reopening without TTR
   installed, an unchanged record after a repeat, old-store refusal and a
   config hash that ignores the record.

The Stage 8 RSI vector and the WMA pair appear in the first two review
reports. A search of `tests/` found neither as a fixture. Cut 53 seals
both as named fixtures, including the RSI variant with high and low
offset from close.

Measure matched preparation, peak memory and one end-to-end control
against the unchanged base on both clocks. Include bundles and fragmented
histories. Count raw calls per compatible group in a shared segment
cache, separately from construction and causality checks. The key binds
parameters excluding output, required fields, carry family, history
class and segment endpoints (R/indicator-ttr.R:1137-1169). For complete
bundles on aligned segments, BBands keeps two groups because `mavg`
allows carried inputs and `dn`, `up` and `pctB` exclude them. Around gaps
the segments themselves can differ. SMA MACD keeps one group. SMA ATR
moves from one to two when `atr` changes class, matching default ATR
(R/indicator-ttr.R:1062-1070,1079-1083). No speed claim follows from
the spikes.

## 10. Disclosure and teaching

Bind the facts and their source. WS11 owns the surface.

- Kind. For a stored run it comes from the feature record. For a live
  definition it is known only after preparation.
- Provider function, output, arguments and version at resolution, read
  from `params`. Installed versions at registration, read from run
  provenance. Never merge the two.
- History in three separate statements. Period comes from the arguments.
  Readiness is `stable_after`. Effective history is either the last N
  expected sessions or the eligible segment since the last restart.
- Existing live disclosures stay, including where each declaration came
  from (R/indicator.R:251-282).

Stored display reads stored rows. It never loads the provider, calls it,
runs the strategy or repeats certification. Display wording stays out of
identity.

Cut 53 owns the [indicator teaching](../contracts.md#contract-documentation-indicators)
for the contract change. It gains a prominent account of numerical
ownership. It covers native SMA against TTR SMA, native RSI against both
TTR RSI variants, restart behaviour, why flat or zero-volume windows,
strict thresholds and minimum periods deserve attention, the version
refusal, the three refused functions and the custom window route. It uses
version-dated examples at TTR 0.24.4. A dated example claims nothing
about later versions. No routine warning or defect list is maintained
(D2, D5).

## 11. Rejected alternatives

| Alternative | Source | Reason |
| --- | --- | --- |
| ledgr arithmetic behind TTR names, including the `maType` seam | Seed v1 | D1. The name and recorded version would cover numbers TTR never computed |
| Three tiers with a provider call per window | Response F4 | D2 excludes per-window provider calls. Constants still traded |
| Remove certified TTR SMA and runMean | Response F5 | D1 keeps both calls. Each has its own reproducible answer |
| Withhold MFI, CMF, CCI, percent B and SMA ATR | Seed v2 question 2, yes | D2. It loses ordinary workflows and breaks complete bundles |
| Ship the invalid-cell, MFI 50 and zero guarantees | Seed v2 question 2, no | D2. Each needs a domain detector or shadow calculation tracked across provider releases |
| Standing production scalar comparison | Response F2 | D2. Four samples miss failures, as ATR, SMA RSI and WMA(1) showed |
| Keep SMA RSI or WMA(1) bounded with a recorded exception | Focused reviews | D3, D5. The label would misstate which sessions can influence the decision |
| Drop the SMA RSI catalogue variant | First focused review | D2 retains coverage. The form would take custom defaults and consume carried prices (R/indicator-history.R:138-140) |
| Refuse WMA(1) | WMA response | D5. The call is causal and can be represented faithfully. Removing it changes the research grid |
| Raise `stable_after` alone for WMA(1) | WMA response | D5. The isolated one-bar call still returns `NA`, so scalar and series still disagree |
| Declare a two-bar window for WMA(1) | WMA response | D5. It changes input, readiness, carry evidence and identity on both clocks and would hide a valid first result after a provider fix |
| Move every WMA period | WMA response | D5. It changes restart behaviour and declared-session identity for ordinary users with no evidence |
| Repair the first WMA cell, branch on provider version or warn | WMA response | D1, D2, D5 |
| A minimum-period suite per indicator or a runtime minimum-period check | Considered | D6 |
| Reclassify a later counterexample automatically | Revision 1 | D3. Each needs evidence and an explicit disposition |
| Reclassify the dispersion rows or WMA with two or more periods in advance | Considered | No counterexample exists and D3 grants no blanket authority |
| Keep the bounded label with a tolerance | Considered | A tolerance cannot keep a strict comparison on the same side |
| Rounding, epsilon, tick snapping, clipping or neutral values | Considered | D1 and D2. They change strategy economics or hide a provider result |
| Routine indicator warnings, a defect registry, upstream monitoring | Considered | D2. Continuing cost with no end |
| Calculation token on TTR rows | Seed v2 Section 6 | P3. The provider computes every value and the one ledgr derivation is unchanged |
| Portable fill pin on the seed-37 tie | Seed v1 | The margin is 0.55 of a double step and may flip on another runtime |
| Equality outside the corrected width for SMA MACD | Draft LDG-3389, revision 1 | A readiness limit does not bound a provider series (bounded.csv:31-33) |
| On a version mismatch, continue as custom or adopt the installed version | Today's behaviour, considered | P2. The first stores a version that did not compute. The second changes identity without the researcher |
| Narrow the stored-run promise to recorded fields | First focused review, option A | D4. A lookalike would read the same as a verified row |
| Recheck the kind at read time | Option B | It needs the provider, the same provider version and the same build |
| Store feature values or declaration origins | Option D and full option C | D4 keeps the record lean |
| Keep the feature record inside `config_json` | Considered | It would enter the config hash, and registration writes before preparation |
| Refuse only the default argument forms of DPO, SAR and ZigZag | Considered | P1. An argument-aware screen is v0.3.1 catalogue work |

## 12. Authority changes

The local TTR repairs are withdrawn. They are not deferred to a later cut
(Stage 6 handoff).

| Target artifact | Addressed section or group | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| [Macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45) | Revision 45, the four repairs for TTR RSI, CCI, percent B and CMF | superseded | Section 5 rule 8. The failing cases stay as dated witnesses. Identity record, preparation measurement, generic validator, strategy API and fold stay |
| [Macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46) | Revision 46 item 1, "Retain the four TTR repairs" and "Correct MFI" | superseded | Section 5. MACD period handling, all native work and the returns control stay under Section 6 |
| Macro plan | Revision 46 items 2 and 3 | unchanged | Section 5 is the reviewed disposition item 2 requires. Item 3's records stay due |
| [Macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#7-release-definition-of-done) | Release definition, "Indicator correctness" (4138-4142): the same invalid CMF cell and no fills in both sealed runs | superseded, new in revision 3 | Close with the reclassification witnesses, the native regressions, MACD readiness, the version refusal and the feature record. Paired histories are compared with their own provider calls |
| [Feature-engine synthesis](rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows) | "Repair the selected output" (461-490) and the invalid-cell and zero-fill expectation (447-453) | superseded | Section 5 rule 8. The reproduction stays as a dated witness under Section 9 |
| [Feature-engine synthesis](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics) | MFI 50 and its range test, equality outside the window for SMA MACD, TTR SMA and runMean equal to 100, zero for SMA ATR and SMA MACD, the choice among recalculation methods (544-560, 573-588) | superseded | Sections 5 and 6 |
| Feature-engine synthesis | Same amendment: the exact bounded comparison, native RSI and EMA cases, the native SMA tie, the MACD width case, parity corpus and engine identity, the bans on silent widening and rounding | unchanged | Retained. The comparison applies to bounded rows. Reclassification is the reviewed, disclosed and identity-bound resolution |
| [C10](rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators) | Upstream owns calculations, core owns eligibility, readiness, history, identity and replay | unchanged | Seed v1's exception is not adopted |
| [Compatibility screen](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen) | Item 1, v0.3.1 timing for the three TTR names (684-688) | amended (P1) | Section 6 item 5. talib forms and item 2 stay |
| Compatibility screen | Item 3, minimum callable lengths for new rows (692-697) | unchanged | D6 applies minimum periods to the existing rows in v0.3.0 |
| [v0.3.1 certification](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification) | Property table and debug comparisons (702-728) | amended for adapters | Table below and Section 16 |
| [Roadmap](../ledgr_roadmap.md#indicator-numerics) | Line 133 and bullets one and three (154-160) | amended | Built-ins are corrected. TTR rows are reclassified and disclosed. MACD inference, optional dependencies and the single fold stay |
| [Roadmap](../ledgr_roadmap.md#indicator-coverage) | Lines 639 and 643-650 | amended | The count of 18 stays. The retained regressions are the native cases, MACD readiness and the reclassification witnesses. Independence from older history applies to bounded rows. Valid domains and numerical conventions apply to built-ins |
| [Contracts](../contracts.md#contract-context-indicator-computation) | Indicator computation, TTR adapter, indicator teaching, current store format | unchanged until Cut 53 implements | Indicator computation states what tests verify per kind and what `requires_bars` means for a provider series (3090-3097). The catalogue key gains the one-period WMA condition (3094-3097, 3220-3223). [TTR adapter](../contracts.md#contract-context-ttr-adapter) gains the MACD rule, the reference per history shape (3226-3229), the version check and the three refusals. [Store format](../contracts.md#contract-persistence-current-format) gains the feature record |
| Contracts | [Strict features](../contracts.md#contract-context-strict-features), [feature path](../contracts.md#contract-context-feature-path), [execution identity](../contracts.md#contract-execution-identity) | unchanged | Their text stands |

For adapters the v0.3.1 property table (feature-engine synthesis:709-717)
reads as follows. Built-ins keep every row.

| Property | Adapter rows |
| --- | --- |
| Causality | Unchanged, every row |
| Bounded history | Bounded rows only, each with a recorded basis (D3) and its minimum period (D6) |
| Recursive history | Every history-dependent row, provider series included |
| Domain and recovery | First usable rows, short segments, gaps, carry evidence, recovery and the ready and valid planes stay. Expected provider values in degenerate windows go |
| Reference equivalence | An isolated backend call for bounded rows. A backend call on the same eligible segment for provider series. "Reviewed conventions" go |
| Mathematical properties | Superseded |
| Execution | Unchanged |

The per-form description (702-707) keeps inputs, arguments, outputs,
readiness, history shape, carry family and the reference call. It drops
domain, bounds and exceptional-case tables for provider arithmetic.

**Stage 9 routing, 2026-12-22.** [Macro revision 55](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-55)
and the [roadmap dispositions](../ledgr_roadmap.md#next-release-scope-dispositions)
apply this table. The feature-engine amendments carry dated notices.
[Pending contract groups](../decisions.md#external-indicator-contract)
remain linked until implementation. The [pipeline](README.md#external-indicator-contract)
records closure and the remaining triggers. Section 13 refers to the
original Cut 53 draft. Only the revised ticket card sequences the work.

## 13. Changes to draft Cut 53

Only [tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml) sequences
work. The cut writer reconciles the draft with this record before the cut
review.

- **Cut fields.** Retitle the cut and WS93, whose names promise a TTR
  repair (tickets.yml:11523, 13288). Add the four decision records and
  this synthesis to `authority` and remove "including its four TTR
  repairs" (11528-11533). Add the Stage 4 probe and both Stage 8
  witnesses to `evidence` (11534-11540). In `proposed_decisions` remove
  the local means, "TTR RSI can be undefined" and the SMA dependency
  width (11553-11562). In `comparison` scope the exact older-data test to
  bounded rows, add the provider-series comparison and replace the last
  sentence with Section 5 rule 9 (11571-11580). In `identity` replace "no
  store format change intended" with Section 7 (11581-11591). In
  `release_impact` name the two new refusals, the stored record and the
  format bump in place of "no public surface" (11592-11599).
- **LDG-3386.** Unchanged.
- **LDG-3387.** Unchanged in scope. Add the returns fingerprint control
  and the `calculation` revision (P3). It lands before any teaching
  points strict-window RSI users to the native form.
- **LDG-3388.** Replace (25413-25442). New scope is the reclassification
  of fourteen rows and one-period WMA, the class expectations (test lines
  143-157), the history, minimum-period and validity checks of Section 9,
  the basis record for seventeen rows and WMA with two or more periods,
  the sealed RSI and WMA fixtures and the evidence reader's class branch
  (R/history-frame.R:499). Every acceptance item on invalid cells, MFI 50
  and the range goes.
- **LDG-3389.** Keep the width correction in the rule table, resolver and
  catalogue. Rewrite the first acceptance item (25458-25464). Require 34
  bars of readiness for (26, 12, 9) in every output and both smoothings.
  Compare each history's values and decisions with its own provider call.
  Keep short, equal, ordinary and reversed periods, invalid and
  overflowing widths, both percent settings, explicit widths, bundles and
  resolved sweep parameters. Remove "window-local reductions", "prove
  equality outside the true width", the fixed fill pair and the second
  acceptance item.
- **LDG-3390.** Keep path agreement, engine-mismatch refusal and the cost
  report. Add the bar-native class-only check, the separate width-change
  check, the two N1 refusal outcomes, the N2 minimum-period evidence,
  the dated teaching examples and a disposition per form from Section 5. Drop
  every expectation of a corrected TTR value.
- **New work.** Add the provider version check (Section 6 item 4), the
  three refusals (item 5) and the feature record capture with its format
  bump (Section 8). I recommend the capture as its own workstream,
  because its claim is that the record equals what preparation used,
  which differs from WS93's claim
  ([workstream rule](../rfc_cycle.md#review-modes-workstreams-and-routes)).
  I also recommend running the minimum-period cases and the widened
  older-data fixtures first in WS93, so that any further counterexample
  reaches the maintainer in one batch before the reclassification lands.
  The cut writer and cut reviewer decide both.
- **Review.** WS93 changes public semantics for the moved rows under an
  accepted direction, so its close review stays Type 1. Rewrite its
  reason (13293). The evidence boundary for the feature record was chosen
  by the first focused review and D4.

## 14. Confirmed interpretations

On 2026-12-22 the maintainer accepted the
[Stage 8 review framing and findings](rfc_external_indicator_contract_v0_2_3_final_review_v3.md)
and confirmed both interpretations for the pending v0.3.0 scope.

- **N1. Refuse at the earliest existing validation opportunity.** Check
  a concrete adapter definition when certification first sees it.
  A stale definition caught during declared-session experiment construction
  leaves no run. A mismatch caught in durable feature preparation after
  registration leaves a `FAILED` run. Both stop before strategy entry.
  Retain the existing validation stages. No extra pass is required.
- **N2. Use the smallest constructor-admitted period.** For each applicable
  period argument, use the smallest value for which the public constructor
  returns a definition at the tested TTR version. Hold the other arguments
  at their ordinary case values. Exercise `nFast`, `nSlow` and `nSig`
  independently for MACD. Record the minima with the shared offline cases.
  Admission does not promise a finite result. Follow Section 9 for validity
  and refusal, and Section 5 rule 9 for a new bounded counterexample.

## 15. Open questions promoted to spec-cut

1. Home and shape of the feature record. Default: one entry per run and
   feature ID in a small table or one column outside `config_json`,
   written once after preparation.
2. A restarted unfinished run and a run that fails in preparation.
   Default: replace that attempt's record, write none for a refused
   preparation and never touch a `DONE` run.
3. How preparation recognises an adapter-built definition for the version
   check and the saved-definition refusal. Default: by the adapter's own
   functions in the candidate step that already rebuilds the row
   (R/indicator-ttr.R:1110-1126), never by the shape of `params`, with no
   added provider call. When TTR is absent the existing
   `ledgr_missing_optional_dependency` refusal stands.
4. Class and message of the version refusal. Default: a new class beside
   `ledgr_invalid_feature_def` naming the feature and both versions.
5. How the catalogue expresses the WMA split. Default: a second WMA row
   selected when the period equals one by value, inside the existing
   lookup, with no change for any other function.
6. Where the basis statements and minimum periods live. Default: beside
   the shared test cases and in the TTR reference help.
7. A definition object serialised under an older ledgr build. Default:
   show by test what the new catalogue does with it, add no compatibility
   handling and confirm the feature record labels what preparation used.
8. Flat native RSI. Default: keep 100 (R/indicator-builtins.R:114,
   R/features-engine.R:218, tickets.yml:11554).
9. The NaN refusal names only the feature (R/features-engine.R:248-250).
   Default: also name the instrument and first session where the segment
   is known, with no loop over cells. Drop it if it grows.
10. The constructor fails on an unregistered function with no optional
    arguments (R/indicator-ttr.R:224). Default: fix it in this cut.
11. Which dated examples enter the teaching. Default: constant 100.10
    SMA, the CMF zero-volume pair, the MFI zero-flow pair, the RSI pair
    and one sentence on the first WMA(1) observation.

## 16. Later obligations and handoffs

**Accepted obligations for the RFC pipeline.**

- v0.3.1 certification follows the Section 12 table. A new adapter row,
  TTR or talib, enters as a provider series unless it has a recorded
  basis and passes the shared bounded comparison at its ordinary and
  minimum periods. Catalogue consolidation preserves the WMA period
  split. Trigger: the v0.3.1 catalogue cut.
- Debug comparisons in v0.3.1 use the promised reference. Built-ins use
  the scalar oracle. Bounded adapter rows use the provider on the
  isolated window at the existing sampled positions. Provider series get
  none. Production comparisons stay off unless v0.3.1 measurement decides
  otherwise (feature-engine synthesis:723-728).
- Evidence on a second runtime and on real data before any cross-platform
  statement. Trigger: WS13 or the first CRAN preparation.

**Handoffs inside v0.3.0 (D4).** WS11 owns discovery and the reader for
the feature record. If that reader would change public semantics or
required disclosures beyond presenting the record, the
[inspection route](README.md#inspection-reporting-api) applies again.
WS12 teaches what the record can and cannot establish.

**Speculative.** Restoring a bounded class or lifting a refusal after an
upstream fix needs reviewed evidence on the actual version (D2). The
[MFI](../ledgr_v0_2_3_spec_packet/ttr_mfi_issue_draft.md) and
[CMF](../ledgr_v0_2_3_spec_packet/ttr_cmf_issue_draft.md) drafts are
unsubmitted and the record holds no WMA draft. Filing is the maintainer's
separate choice and does not gate acceptance.

## 17. Review trail and limits

**Trail.** Every earlier artifact stays as written.

| Stage | Artifact | Outcome |
| --- | --- | --- |
| 2 | [Seed v1](rfc_external_indicator_contract_v0_2_3_seed.md), Codex | Proposed ledgr arithmetic behind TTR names |
| 3 | [Type 2 response](rfc_external_indicator_contract_v0_2_3_response.md), Claude | Revise. Ten findings |
| 4 | [Response review](rfc_external_indicator_contract_v0_2_3_response_review.md), Codex | Kept certification work out of ordinary execution |
| 5 | [Seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md), Codex | Verified adapters, two product choices |
| 6 | [Decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md) | D1 and D2 |
| 7 | [Synthesis revision 1](rfc_external_indicator_contract_v0_2_3_synthesis.md), Claude | Historical draft |
| 8 | [Final review](rfc_external_indicator_contract_v0_2_3_final_review.md), Codex | `NEEDS_TYPE_2`, five findings |
| Focused | [Type 2 review of F1 and F4](rfc_external_indicator_contract_v0_2_3_response_v2.md), Claude | Revise before acceptance |
| Decisions | [Additional decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md) | D3 and D4 |
| 7, revision 2 | [Synthesis revision 2](rfc_external_indicator_contract_v0_2_3_synthesis_v2.md), Claude | Historical draft |
| Decisions | [Confirmation](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v3.md) | P1 to P3 |
| 8, second pass | [Verification of revision 2](rfc_external_indicator_contract_v0_2_3_final_review_v2.md), Codex | `NEEDS_TYPE_2` on WMA(1). Stopped with its remaining checks unfinished |
| Focused | [Type 2 response on WMA(1)](rfc_external_indicator_contract_v0_2_3_response_v3.md), Codex | Revise. Provider series for the one-period form only |
| Decisions | [WMA and minimum periods](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v4.md) | D5 and D6 |
| 7, revision 3 | This record, Claude | Accepted after Stage 8 corrections by Codex and independent confirmation |
| 8, third pass | [Verification of revision 3](rfc_external_indicator_contract_v0_2_3_final_review_v3.md), Codex | REVISE. Maintainer accepted the framing, findings and N1–N2 on 2026-12-22 |
| 8, focused recheck | [Independent verification](rfc_external_indicator_contract_v0_2_3_final_review_v3.md#focused-stage-8-recheck--2026-12-22) | PASS on F1–F4. Framing and patched revision 3 accepted 2026-12-22 |

**Limits.**

- Claude drafted the synthesis from repository reads. Execution evidence
  comes from the cited reviews, probes and focused response. The third
  review distinguishes independent verification from coordinating checks.
- I did not read TTR source. The reasons in Section 5 come from indicator
  definitions. The cause of the WMA first cell and the absence of other
  exports for DPO, SAR and ZigZag rest on the second Stage 8 report.
- The third review exercised minimum periods on the current build. Those
  fixtures cannot establish general independence. Cut 53 must still run
  the shared checks against its revised catalogue.
- Bar-native value invariance for a class change is an inference from the
  run-selection code. So is the claim that prepared values change only
  where an inactive interval splits a run.
- Certification has a further call site in the single-definition evidence
  read (R/history-features.R:732). A search of `R/` found no caller, and
  I did not trace it further. I did not trace promotion, walk-forward or
  saved-sweep writers, nor how a portable experiment stores its indicator
  objects.
- I did not read the vignettes, NEWS, help pages or the Spike 2 records.
  The teaching scope in Section 10 is stated from the contract group.
- Line citations refer to `24299fa7`, and to the uncommitted working tree
  for `tickets.yml`, `rfc/README.md` and the cycle files.
- The record date follows the brief. The macro plan read here includes
  revisions 47 to 54, dated after that day. None of them changes the
  indicator scope.
- The author is the same model as revisions 1 and 2 and the first focused
  review, in a different session. This weakens the rotation in the RFC
  cycle. The maintainer's brief assigned the stage.
- Independent review resumed the unfinished checks. The focused pass
  verified the corrections on the current build. Acceptance settles the
  pending design only. Cut 53 still needs review and acceptance. No
  implementation or upstream submission is authorized by this record.
