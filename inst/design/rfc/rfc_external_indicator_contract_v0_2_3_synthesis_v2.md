# Which indicator did I trade? · Synthesis, revision 2

Role: RFC stage 7 for v0.3.0, retained v0.2.3 packet. Revision 2 is a
complete replacement. [Revision 1](rfc_external_indicator_contract_v0_2_3_synthesis.md)
stays in place as a historical draft.
Status: synthesis revision 2, record date 2026-12-22. Provisional. Codex
drafted the brief for the maintainer. Nothing here binds until the
maintainer has reviewed the framing and this record together and an
independent verification has run.
Author: Claude Fable 5.2 in a fresh session. The same model wrote
revision 1 and the focused Type 2 review in other sessions. Codex wrote
[seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md) and the
Stage 8 review. Weigh the rotation accordingly.
Reviewed range: `24299fa7` on `release/v0.3.0` with the uncommitted cycle
files, the spike folders under `dev/spikes/` and the working-tree
[tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml) holding draft
Cut 53. Repository reads only. No code ran. Section 16 states the limits.
Authority: D1 to D4 bind this record. [Stage 6](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md)
gives D1 and D2. The [additional decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md)
give D3 and D4. On acceptance, Sections 3 to 9 bind their stated pending
scope, the table in Section 11 takes effect and Section 15's obligations
enter the [RFC pipeline](README.md#external-indicator-contract). P1 to P3
in Section 13 bind only as the maintainer confirms each one.
[Contracts](../contracts.md#contract-context-indicator-computation)
describe shipped behaviour until Cut 53 implements. Cut 53 stays a draft.
Cycle: stages 2 to 8 ran, followed by a focused Type 2 review and a
second decision record. The spikes and the
[Stage 4 probe](../../../dev/spikes/external_indicator_contract/probe_findings.md)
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
on its last `requires_bars` expected sessions and must pass an exact
older-data comparison. A **provider series** row uses `history_dependent`
and depends on every eligible session since the last restart.

Fourteen of the 32 bounded TTR rows become provider series. Eighteen keep
the bounded claim with a recorded basis (Section 4). No TTR row is
repaired, withheld, masked or clipped. Native RSI, EMA and SMA are
corrected. MACD readiness is corrected. A fresh calculation checks the
installed provider against the recorded version. Each committed run keeps
a small feature record that a colleague can read without the provider or
the strategy.

## 2. What revision 2 changes

The [Stage 8 review](rfc_external_indicator_contract_v0_2_3_final_review.md)
returned `NEEDS_TYPE_2` with five findings. The
[focused Type 2 review](rfc_external_indicator_contract_v0_2_3_response_v2.md)
examined F1 and F4. D3 and D4 dispose of those two. This revision
disposes of F2, F3 and F5 and rechecks all five against the code.

| Finding | Checked by reading | Disposition | Where |
| --- | --- | --- | --- |
| F1. SMA-smoothed TTR RSI fails the bounded promise | The row is catalogued bounded (R/indicator-ttr.R:1057). Every catalogue row is one provider call per run of rows (R/indicator-ttr.R:1152-1177, R/history-features.R:314-322). No check compares a catalogue cell with its own window (R/history-features.R:634-656). The adapter test asserts the label only (tests/testthat/test-context-ttr-adapter.R:143-157) | D3. The row becomes a provider series. Each retained bounded row records its basis. A later counterexample needs evidence and an explicit disposition | 4, 6, 12 |
| F2. The MACD handoff keeps a contradictory test | LDG-3389 asks for equality outside the corrected width and a fixed fill pair (tickets.yml:25458-25464). All three SMA MACD rows moved ([bounded.csv](../../../dev/spikes/external_indicator_contract/bounded.csv):31-33) | 34 bars is a readiness and input minimum. Each history is compared with its own provider call. The fill pair stays as an observation. Class-only and width changes are tested apart | 5, 6, 12 |
| F3. The installed-version check disappeared | Construction records the TTR version (R/indicator-ttr.R:243-249, 592-598). Certification rebuilds the row under the installed version, and an unmatched definition runs as custom (R/indicator-ttr.R:1103-1131, R/history-features.R:61-85). The raw call resolves the installed function (R/indicator-ttr.R:855-865) | The check is restored (D4). A mismatch refuses before strategy entry (P2) | 5, 6, 8 |
| F4. Stored inspection promised facts absent from the record | A stored definition holds no kind and, on bar-native, no class, fields or carry (R/backtest-config.R:244-267). No reader lists stored definitions (R/run-store.R:604-634, 1086, R/feature-inspection.R:34-50). The kind cannot be recovered at read time without the provider (R/indicator-ttr.R:151-156, 1103-1131) | D4. A lean record per committed run, captured from preparation. WS11 owns the reader. Limits are stated | 7, 9 |
| F5. Authority and evidence handoff | Revision 1 bound Sections 2 to 8 while later sections superseded authority. Both constructors normalise the name and return parameterized forms early (R/indicator-ttr.R:158-178, 500-534). The three refusals were seen with explicit defaults only ([sealed.csv](../../../dev/spikes/external_indicator_contract/sealed.csv):2-7) | The header and Section 11 restate the binding scope. Integration checks stay. Proposals sit apart in Section 13 | 8, 11, 13 |

Three further changes follow. Revision 1's automatic reclassification of
later counterexamples is withdrawn under D3. Draft Cut 53 no longer
leaves the store format unchanged, because D4 adds a stored record.
Declaration origins leave the stored-run promise.

## 3. Supported workflows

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
- **Oscillators on thin or halted names.** A finite and misleading
  provider value can reach a strategy (D2). At TTR 0.24.4, CMF took either
  sign on twenty zero volumes and MFI gave 0 or 85.71 on zero directional
  flow ([probe.csv](../../../dev/spikes/indicator_numerics/probe.csv):2-3,21-22).
  A flat input stopped preparation for TTR RSI, CCI and percent B
  (probe.csv:5-15).
- **Names with lifetime gaps.** A moved row restarts and warms up after a
  nonterminal inactive interval. It can lose a signal the bounded label
  would have produced (D1, D3).
- **Rerunning a saved or handed-over definition.** Today a definition
  saved under TTR 0.24.3 runs as custom under 0.24.4 while the stored
  config keeps 0.24.3 (final review:140-147). In v0.3.0 it refuses before
  strategy entry and names both versions (P2). Rebuilding the indicator
  records the installed version and gives a new identity. This matches the
  roadmap's rerun condition (ledgr_roadmap.md:119-120).
- **Opening a colleague's file.** The reader can identify each prepared
  feature's kind, history rule, inputs, provider call and versions without
  TTR and without the strategy (D4). The file does not hold the feature
  value at a decision or show which feature the strategy consulted.

The promises at stake are no lookahead,
[exact bounded windows](../contracts.md#contract-context-strict-features),
versioned identity with run idempotence, one fold, one preparation path
and stored inspection that executes neither provider nor strategy.

## 4. TTR support in v0.3.0

The catalogue has 44 TTR rows, 32 bounded and 12 history dependent
(R/indicator-ttr.R:1055-1097). Evidence is the Stage 4 comparison on one
900-bar history plus the named fixtures, on Windows R 4.6.1 with TTR
0.24.4. It shows counterexamples. A clean row proves little.

**Rows that become provider series (14).**

| Catalogue rows | Count | Evidence | Authority |
| --- | ---: | --- | --- |
| SMA and non-cumulative runMean | 2 | Deleting 41 older bars moved all 840 compared values (bounded.csv:2,9) | D1 |
| MACD `macd`, `signal`, `histogram` with `maType = "SMA"` | 3 | bounded.csv:31-33 | D1 |
| BBands `dn`, `mavg`, `up`, `pctB`, default centre | 4 | bounded.csv:16-19 | D1, D2 |
| CCI, default centre | 1 | bounded.csv:6 | D1, D2 |
| MFI and CMF | 2 | bounded.csv:7-8 | D1, D2 |
| ATR `atr` with `maType = "SMA"` | 1 | Clean on the Stage 4 history (bounded.csv:28). The tie fixture moved all 37 comparisons ([Spike 3 review](../../../dev/spikes/external_indicator_rolling/review.md):24-27) | D1, D2 |
| RSI with `maType = "SMA"` | 1 | Clean on the Stage 4 history (bounded.csv:26). The Stage 8 witness changed fills (final review:37-55) | D3 |

**Rows that keep the bounded claim (18), with their basis (D3).**

| Catalogue rows | Count | Reason across the family | Shared-check evidence |
| --- | ---: | --- | --- |
| ATR `tr`, `trueHigh`, `trueLow` in both variants | 6 | Each value uses the current bar and the previous close | bounded.csv:13-15,27,29-30 |
| ROC and momentum | 2 | Each value uses a fixed pair of closes | bounded.csv:4-5 |
| aroon `aroonUp`, `aroonDn`, `oscillator` | 3 | Each value is the position of a window extreme | bounded.csv:20-22 |
| DonchianChannel `high`, `mid`, `low` | 3 | Each value is a window extreme or their midpoint | bounded.csv:23-25 |
| WMA | 1 | None established by reading | bounded.csv:3 |
| runSD, runVar, runMAD | 3 | None established by reading | bounded.csv:10-12 |

The reasons come from the indicators' definitions. I did not read TTR
source. Cut 53 confirms each reason against the provider at the tested
version or records that the row rests on the shared checks alone. The
last four rows rest on checks alone today. One clean history is too
little for them, so Section 8 widens the fixtures before the label is
kept.

The 12 history-dependent rows are unchanged. They are default RSI, both
EMA forms, default ATR `atr`, default MACD, EMA-centred CCI and EMA
BBands.

1. **Nothing is withdrawn (D2).** Constructors, generated IDs, bundles,
   carry families, widths and the count of 18 functions stay
   (R/indicator-ttr.R:14-20, ledgr_roadmap.md:639).
2. **What the label means (D1).** `history_dependent` here says the
   provider received the whole eligible segment. It makes no claim that
   rounding residue is meaningful state.
3. **Bounded stays exact (D1).** A retained bounded row keeps exact
   same-runtime independence from older inputs. Declaring
   `history_class = "bounded"` on a moved row refuses through the existing
   contradiction rule (R/indicator-ttr.R:253-265).
4. **SMA RSI (D3).** The row keeps its ID, period, `n + 1` input
   requirement, readiness and `input_carry = "excluded"`. Both TTR RSI
   variants now use segment history. Native flat RSI returns 100
   (R/indicator-builtins.R:114) where TTR stops preparation
   (probe.csv:7-8). Native arithmetic is never substituted for TTR.
5. **Restart.** A nonterminal lifetime-inactive interval splits a provider
   series, which warms up again. A bounded window counts expected sessions
   across it (R/history-features.R:291-297). A missing required input and
   a terminal interval break runs in both classes
   (R/history-features.R:298-305).
6. **Literal bounded provider values.** Use `ledgr_indicator()` with a
   window-only `fn` that calls the provider. That is custom and the author
   owns it.
7. **Provider values pass through (D2).** Generic validation is unchanged.
   Post-warmup `NA_real_` is ready and invalid with
   `calculation_non_finite`. Post-warmup NaN and infinities refuse
   (R/features-engine.R:245-250). No special invalid cell, MFI convention,
   zero guarantee or range refusal is added.
8. **A new counterexample (D3).** If the shared comparison moves a
   retained bounded row during Cut 53, the workstream stops and brings the
   witness to the maintainer for an explicit disposition. Nothing is
   reclassified automatically. After release such a counterexample is a
   correctness defect in supported use (rfc_cycle.md:377).

By reading, the class only selects which rows form a run
(R/history-features.R:291-297). Prepared values should therefore change
only where a nonterminal inactive interval splits a run. Cut 53 confirms
this by test. History evidence changes on both clocks because the reader
branches on the class (R/history-frame.R:490-506). For a moved row
`used_before_window` is TRUE whenever the returned window starts after
the data start (R/history-frame.R:1268-1271), and the bounded carry
counts are no longer reported (R/history-features.R:777-795).

## 5. Other changes that ship

1. **MACD readiness (D1).** Use `max(nFast, nSlow) + nSig - 1` for all
   outputs and both smoothings in the rule table, the resolver and the
   catalogue (R/indicator-ttr.R:28,739-741,1069-1070). Keep the period
   order as given. Periods (26, 12, 9) move from 20 bars to 34. The Stage
   8 reviewer saw the first finite signal at 34 for both smoothings (final
   review:126-128). For SMA MACD the 34 bars are a readiness and input
   minimum. The series may still depend on earlier bars (F2).
2. **Native arithmetic (D1 to D3).** Keep WS92 as drafted. Compute native
   RSI from the window only. Make scalar and series EMA agree and preserve
   constants. Put the constructor's SMA series on the strict window mean
   (R/indicator-builtins.R:27-29, R/features-engine.R:272-286). Returns
   stay unchanged as a control. The reference is canonical scalar R
   (AGENTS.md:49).
3. **Ties.** Native SMA is `mean()` of the stored window on the running
   platform. The [stored doubles](../contracts.md#contract-snapshot-bar-validation)
   decide a strict comparison. Test that scalar, series and pulse agree
   and that the decision equals the scalar's decision. Keep the constant
   and integer-tie controls. Record the seed-37 trade as an observation
   with no portable fill pin.
4. **Provider version check (D4, F3).** Every definition built by
   `ledgr_ind_ttr()` or `ledgr_ind_ttr_outputs()` records the TTR version
   at construction. Before any fresh calculation ledgr compares that
   version with the installed one. A mismatch never proceeds as custom and
   never rewrites the recorded version. P2 proposes a classed refusal. The
   check sits in certification, which run, sweep, explicit precompute and
   pulse inspection all reach (R/history-features.R:397,
   R/backtest-runner.R:536, R/sweep.R:283, R/precompute-features.R:91,
   R/pulse-snapshot.R:403). A completed-ID read calculates nothing and
   needs no check. A hand-written `ledgr_indicator()` keeps its `params`
   as the author's claim and gets no check.
5. **Known non-causal provider functions (D2 for the rule, P1 for the
   timing).** The adapter refuses TTR DPO, SAR and ZigZag. The refusal
   follows name normalisation and precedes the parameterized return and
   any provider call in both constructors (R/indicator-ttr.R:158-178,
   500-534, 599). A stored definition of those functions must not reach
   the custom fall-through either (R/history-features.R:79-85). Arbitrary
   R inside `ledgr_indicator()` stays under the sampled check only.
6. **One path.** No new execution mode, history class, width field,
   dependency, public registration or per-bar callback (AGENTS.md:9-14).

## 6. Identity

- **Declared sessions.** The class enters the active fingerprint and the
  stored definition (R/features-engine.R:101-119,
  R/backtest-config.R:254-266). All fourteen moved rows change
  fingerprint, feature set hash and config hash there.
- **Bar-native, class change alone.** Bar-native fingerprints omit the
  class by contract (contracts.md:3132-3139). That clock declares no
  lifetime family (R/history-substrate.R:79-90), so both classes should
  select the same rows. This is an inference. Cut 53 shows equal values,
  fingerprints and config hashes for the fourteen rows with ordinary
  periods (D3). A moved value stops the cut with `NEEDS_TYPE_2`.
- **MACD width change.** Reversed periods change `requires_bars` and
  `stable_after`, so the fingerprint changes on both clocks and in both
  smoothings (R/indicator.R:306-307). Test this apart from the class-only
  case (F2).
- **Provider version.** `params$ttr_version` is part of the fingerprint
  (R/indicator-ttr.R:245, R/indicator.R:308). A definition rebuilt under
  another TTR version is a different identity. The check in Section 5
  keeps the stored version true to what computed.
- **Tokens (P3).** TTR rows carry no calculation token. After D2 no ledgr
  arithmetic sits behind a TTR name. A fingerprint covers a closure's
  body, formals and direct captures and misses a helper it calls
  (R/determinism.R:139,166-171). Stage 4 reproduced that gap
  (identity.csv:2-4). Native RSI and EMA therefore add an integer
  `calculation` revision to `params`. SMA changes through its series
  function. Returns must keep its fingerprint.
- **Engine.** Expect a new feature-engine hash, since the catalogue rows
  and adapter helpers are bound (R/features-engine.R:84-94,
  R/indicator-ttr.R:1035-1046). An old precompute payload refuses with
  `ledgr_precomputed_engine_mismatch` before any candidate
  (R/precompute-features.R:213-221).
- **Store format (D4).** The feature record changes the stored format.
  The schema version rises from 131 (R/experiment-store-schema.R:1) and
  older stores refuse with `ledgr_store_rebuild_required`
  (contracts.md:1872-1879). Snapshot content and hashes are untouched.
- **Idempotence.** A completed run ID returns its stored result without
  preparing (R/backtest-runner.R:387-389). A changed definition under an
  existing run ID refuses with `ledgr_run_hash_mismatch`
  (R/run-registration.R:82-84). No migration, reader fallback or
  compatibility argument (AGENTS.md:21-25).

## 7. Run feature record (D4)

**Contents.** One entry per resolved feature of a committed run.

- The kind, native, verified adapter or custom, as preparation classified
  it (R/history-features.R:61-85).
- The effective history class, required fields and input-carry family as
  preparation used them, on both clocks. Today the stored definition
  carries these on declared sessions only (R/backtest-config.R:254-266).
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
Certification stays after registration, so a refused definition still
leaves the run `FAILED` with no strategy call (contracts.md:3270-3273).
Registration has one caller (R/backtest-runner.R:371), so every committed
run passes this point.

**Identity and format.** The record stays outside `config_hash`. The
stored config is hashed whole apart from named exclusions
(R/config-hash.R:28-61), so the record needs a home outside `config_json`
or an explicit exclusion. Section 6 states the format bump.

**Reuse and reopening.** A completed-ID repeat returns before preparation
and leaves the original record untouched. Reading the record uses stored
rows only and needs neither the provider nor the strategy.

**Attested and claimed.** For a native or verified adapter row ledgr
attests the calculation, because the package constructor's own functions
computed it (contracts.md:3186-3188). For a verified adapter it also
attests that the recorded provider version equalled the installed one at
preparation. For a custom row ledgr attests the kind, the fingerprint,
readiness and the history rule applied. A provider name, version or
argument in custom `params` is the author's claim, whatever the ID says.
The version at construction and the installed versions at registration
are shown as two labelled facts.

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

## 8. Verification and cost

Ordinary preparation gains one version comparison per adapter-built
definition and one small write per run. It gains no standing scalar
comparison, per-window provider call, shadow calculator, defect registry
or routine indicator warning (D2). The existing validation and sampled
prefix checks stay (R/history-features.R:621-650).

Extend the shared offline cases
(tests/testthat/test-context-ttr-adapter.R:27-53,143-178). A new row
should normally add call data to these checks.

1. **Provider agreement.** Each variant and output equals a direct
   provider call on independently built, policy-correct inputs for the
   same eligible segment. Cover singles, bundles, cache hits, gaps and
   restarts. A wrong column or wrong history must fail. Today's parity
   test uses one unbroken history and the restart test covers EMA only
   (test lines 168-178, 195-221).
2. **History.** Append future bars and compare the whole common prefix
   for every row. Alter and delete older inputs for every bounded row,
   native and TTR. Use at least the Stage 4 history, the Spike 3 tie
   fixture, the Stage 8 RSI vector, a flat window after movement and an
   offset coprime to the width. For each provider series compare a restart
   with a fresh segment. Keep the fourteen counterexamples as witnesses
   that fail if a moved row is labelled bounded again.
3. **Validity and recovery (F5).** Check short inputs, first usable rows,
   gaps, carry evidence, recovery and the ready and valid planes for every
   adapter row. Flat and zero-volume inputs exercise the generic path
   only. No test expects a particular provider value in a degenerate
   window.
4. **Execution.** Take the sealed witnesses through run, sweep, explicit
   precompute, reuse and pulse inspection after reopening on both clocks.
   Values, validity, targets and fills agree across paths and with the
   direct provider value for that history on the running platform. Do not
   pin a residual or a fill count for a provider witness. The RSI pair and
   the MACD pair (probe.csv:23-24) stay as dated observations.
5. **Version and record.** A stale definition refuses before any strategy
   call in each preparation path. Show this apart from engine-only
   precompute refusal and apart from a completed-ID read. For the record,
   cover a custom lookalike with TTR-shaped `params`, a renamed feature, a
   bar-native run, reopening without TTR installed, an unchanged record
   after a repeat, old-store refusal and a config hash that ignores the
   record.

The Stage 8 RSI vector exists only as prose in the final review. A search
of `dev/` and `tests/` found no other copy. Cut 53 seals it as a named
fixture, including the variant with high and low offset from close.

Measure matched preparation, peak memory and one end-to-end control
against the unchanged base on both clocks. Include bundles and fragmented
histories. The raw-call key includes the class
(R/indicator-ttr.R:1142-1148), so an SMA ATR bundle moves from one
provider call per segment to two, as the default ATR bundle makes today.
No speed claim follows from the spikes.

## 9. Disclosure and teaching

Bind the facts and their source. WS11 owns the surface.

- Kind. For a stored run it comes from the feature record. For a live
  definition it is known only after preparation.
- Provider function, output, arguments and version at construction, read
  from `params`. Installed versions at registration, read from run
  provenance. Never merge the two.
- History in three separate statements. Period comes from the arguments.
  Readiness is `stable_after`. Effective history is either the last N
  expected sessions or every eligible session since the last restart.
- Existing live disclosures stay, including where each declaration came
  from (R/indicator.R:251-282).

Stored display reads stored rows. It never loads the provider, calls it,
runs the strategy or repeats certification. Display wording stays out of
identity.

Cut 53 owns the [indicator teaching](../contracts.md#contract-documentation-indicators)
for the contract change (macro_plan.md:427). It gains a prominent account
of numerical ownership. It covers native SMA against TTR SMA, native RSI
against both TTR RSI variants, restart behaviour, why flat or zero-volume
windows and strict thresholds deserve attention, the version refusal and
the custom window route. It uses version-dated examples at TTR 0.24.4. A
dated example claims nothing about later versions. No routine warning or
defect list is maintained (D2).

## 10. Rejected alternatives

| Alternative | Source | Reason |
| --- | --- | --- |
| ledgr arithmetic behind TTR names, including the `maType` seam | Seed v1 | D1. The name and recorded version would cover numbers TTR never computed |
| Three tiers with a provider call per window | Response F4 | D2 excludes per-window provider calls. Constants still traded |
| Remove certified TTR SMA and runMean | Response F5 | D1 keeps both calls. Each has its own reproducible answer |
| Withhold MFI, CMF, CCI, percent B and SMA ATR | Seed v2 question 2, yes | D2. It loses ordinary workflows and breaks complete bundles |
| Ship the invalid-cell, MFI 50 and zero guarantees | Seed v2 question 2, no | D2. Each needs a domain detector or shadow calculation tracked across provider releases |
| Standing production scalar comparison | Response F2 | D2. Four samples miss failures, as ATR and SMA RSI showed on the Stage 4 history |
| Keep SMA RSI bounded with a recorded exception | Focused review | D3. The label would misstate which prices can influence the decision |
| Drop the SMA RSI catalogue variant | Focused review | D2 retains coverage. The form would take custom defaults and consume carried prices (R/indicator-history.R:138-140) |
| Reclassify a later counterexample automatically | Revision 1, Section 4 rule 5 | D3. Each needs evidence and an explicit disposition |
| Reclassify WMA and the dispersion rows in advance | Considered | No counterexample exists and D3 grants no blanket authority. A series label costs a gap restart and an identity change |
| Keep the bounded label with a tolerance | Considered | A tolerance cannot keep a strict comparison on the same side |
| Rounding, epsilon, tick snapping, clipping or neutral values | Considered | D1 and D2. They change strategy economics or hide a provider result |
| Routine indicator warnings, a defect registry, upstream monitoring | Considered | D2. Continuing cost with no end |
| Calculation token on TTR rows | Seed v2 Section 6 | Nothing local remains to label |
| Portable fill pin on the seed-37 tie | Seed v1 | The margin is 0.55 of a double step and may flip on another runtime |
| Equality outside the corrected width for SMA MACD | Draft LDG-3389, revision 1 | A readiness limit does not bound a provider series (bounded.csv:31-33) |
| On a version mismatch, continue as custom or adopt the installed version | Today's behaviour, considered | The first stores a version that did not compute. The second changes identity without the researcher |
| Narrow the stored-run promise to recorded fields | Focused review, option A | D4. A lookalike would read the same as a verified row |
| Recheck the kind at read time | Option B | It needs the provider, the same provider version and the same build |
| Store feature values or declaration origins | Option D and full option C | D4 keeps the record lean |
| Keep the feature record inside `config_json` | Considered | It would enter the config hash, and registration writes before preparation |
| Refuse only the default argument forms of DPO, SAR and ZigZag | Considered | It needs an argument-aware screen, which is v0.3.1 catalogue work |

## 11. Authority changes

The local TTR repairs are withdrawn. They are not deferred to a later cut
(Stage 6 handoff).

| Target artifact | Addressed section or group | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| [Macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45) | Revision 45, the four repairs for TTR RSI, CCI, percent B and CMF | superseded | Section 4 rule 7. The failing cases stay as dated witnesses. Identity record, preparation measurement, generic validator, strategy API and fold stay |
| [Macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46) | Revision 46 item 1, "Retain the four TTR repairs" and "Correct MFI" | superseded | Section 4. MACD period handling, all native work and the returns control stay under Section 5 |
| Macro plan | Revision 46 items 2 and 3 | unchanged | Section 4 is the reviewed disposition item 2 requires. Item 3's records stay due |
| [Feature-engine synthesis](rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows) | "Repair the selected output" (461-490) and the invalid-cell and zero-fill expectation (447-453) | superseded | Section 4 rule 7. The reproduction stays as a dated witness under Section 8 |
| [Feature-engine synthesis](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics) | MFI 50 and its range test, equality outside the window for SMA MACD, TTR SMA and runMean equal to 100, zero for SMA ATR and SMA MACD, the choice among recalculation methods (544-560, 573-588) | superseded | Sections 4 and 5 |
| Feature-engine synthesis | Same amendment: the exact bounded comparison, native RSI and EMA cases, the native SMA tie, the MACD width case, parity corpus and engine identity, the bans on silent widening and rounding | unchanged | Retained. The comparison applies to bounded rows. Reclassification is the reviewed, disclosed and identity-bound resolution |
| [C10](rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators) | Upstream owns calculations, core owns eligibility, readiness, history, identity and replay | unchanged | Seed v1's exception is not adopted |
| [Compatibility screen](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen) | Item 1, v0.3.1 timing for the three TTR names (684-688) | amended if P1 is confirmed | Section 5 item 5. talib forms and items 2 and 3 stay |
| [v0.3.1 certification](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification) | Property table and debug comparisons (702-728) | amended for adapters | Table below and Section 15 |
| [Roadmap](../ledgr_roadmap.md#indicator-numerics) | Line 133 and bullets one and three (154-160) | amended | Built-ins are corrected. TTR rows are reclassified and disclosed. MACD inference, optional dependencies and the single fold stay |
| [Roadmap](../ledgr_roadmap.md#indicator-coverage) | Lines 639 and 643-650 | amended | The count of 18 stays. The retained regressions are the native cases, MACD readiness and the reclassification witnesses. Independence from older history applies to bounded rows. Valid domains and numerical conventions apply to built-ins |
| [Contracts](../contracts.md#contract-context-indicator-computation) | Indicator computation, TTR adapter, indicator teaching, current store format | unchanged until Cut 53 implements | Indicator computation states what tests verify per kind and what `requires_bars` means for a provider series (3090-3097). [TTR adapter](../contracts.md#contract-context-ttr-adapter) gains the MACD rule, the reference per history shape (3226-3229), the version check and any confirmed refusal. [Store format](../contracts.md#contract-persistence-current-format) gains the feature record |
| Contracts | [Strict features](../contracts.md#contract-context-strict-features), [feature path](../contracts.md#contract-context-feature-path), [execution identity](../contracts.md#contract-execution-identity) | unchanged | Their text stands |

For adapters the v0.3.1 property table (synthesis:709-717) reads as
follows. Built-ins keep every row.

| Property | Adapter rows |
| --- | --- |
| Causality | Unchanged, every row |
| Bounded history | Bounded rows only, each with a recorded basis (D3) |
| Recursive history | Every history-dependent row, provider series included |
| Domain and recovery | First usable rows, short segments, gaps, carry evidence, recovery and the ready and valid planes stay. Expected provider values in degenerate windows go |
| Reference equivalence | An isolated backend call for bounded rows. A backend call on the same eligible segment for provider series. "Reviewed conventions" go |
| Mathematical properties | Superseded |
| Execution | Unchanged |

The per-form description (702-707) keeps inputs, arguments, outputs,
readiness, history shape, carry family and the reference call. It drops
domain, bounds and exceptional-case tables for provider arithmetic.

**Acceptance actions for the maintainer.** Record a macro plan revision
and a row in the roadmap dispositions (ledgr_roadmap.md:455-472). Place
dated notices at the affected feature-engine headings and `Accepted
change pending` back-links at the affected contract groups. Update
[decisions.md](../decisions.md) and the pipeline row. This record edits
none of them.

## 12. Changes to draft Cut 53

Only [tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml) sequences
work. The cut writer reconciles the draft with this record before the cut
review.

- **Cut fields.** Retitle the cut and WS93, whose names promise a TTR
  repair (tickets.yml:11523, 13288). Add both decision records and this
  synthesis to `authority` and remove "including its four TTR repairs"
  (11528-11533). In `proposed_decisions` remove the local means, "TTR RSI
  can be undefined" and the SMA dependency width (11553-11562). In
  `comparison` scope the exact older-data test to bounded rows, add the
  provider-series comparison and replace the last sentence with Section 4
  rule 8 (11571-11580). In `identity` replace "no store format change
  intended" with Section 6 (11581-11591).
- **LDG-3386.** Unchanged.
- **LDG-3387.** Unchanged in scope. Add the returns fingerprint control
  and, if P3 is confirmed, the `calculation` revision. It lands before any
  teaching points strict-window RSI users to the native form.
- **LDG-3388.** Replace (25413-25442). New scope is the reclassification
  of fourteen rows, the class expectations (test lines 143-157), the
  history and validity checks of Section 8, the basis record for eighteen
  rows, the sealed RSI fixture and the evidence reader's class branch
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
  check, the stale-version evidence, the dated teaching examples and a
  disposition per form from Section 4. Drop every expectation of a
  corrected TTR value.
- **New work.** Add the provider version check (Section 5 item 4), the
  feature record capture with its format bump (Section 7) and, if P1 is
  confirmed, the three refusals. I recommend the capture as its own
  workstream, because its claim is that the record equals what
  preparation used, which differs from WS93's claim (rfc_cycle.md:284-287).
  The cut writer and cut reviewer decide the grouping.
- **Review.** WS93 changes public semantics for fourteen rows under an
  accepted direction, so its close review stays Type 1. Rewrite its reason
  (13293). The evidence boundary for the feature record was chosen by the
  focused Type 2 review and D4.

## 13. Proposals awaiting confirmation

Sections 3 to 9 otherwise follow from D1 to D4 or restate draft Cut 53.
Three choices go beyond the received decisions. D4 left such proposals
for separate review.

- **P1. The non-causal refusal lands in Cut 53 and covers every argument
  form of TTR DPO, SAR and ZigZag.** D2 states the rule for the shipped
  contract and speaks of "restoring support". Earlier stages kept this in
  v0.3.1. No bypass was observed, so the scope-freeze correctness
  exception alone would not admit it, and D2's wording is the authority.
  The evidence covers explicit defaults on two histories each. A causal
  variant, if one exists, stays available as an explicit custom
  definition. If declined, keep item 1 of the compatibility screen in
  v0.3.1, keep the sealed witnesses and teach that the sampled check is
  the only guard.
- **P2. A provider version mismatch refuses before strategy entry.** D4
  requires the check. The refusal is my reading of seed v2 Section 6. It
  is a new public refusal in a rerun workflow. A durable run that refuses
  in preparation is recorded `FAILED` with no strategy call
  (contracts.md:3270-3273). I see no consistent fallback, since both
  alternatives in Section 10 break versioned identity.
- **P3. TTR rows carry no calculation token, and native RSI and EMA add
  an integer `calculation` revision to `params`.** The format bump under
  D4 already stops an older store from returning old fills under an equal
  config hash. The revision still makes the fingerprint and config hash
  change with the arithmetic on both clocks and under any alias. If
  declined, Cut 53 shows by test which native corrections change a
  fingerprint through the emitted function and records any correction
  that leaves config identity equal.

## 14. Open questions promoted to spec-cut

1. Home and shape of the feature record. Default: one entry per run and
   feature ID in a small table or one column outside `config_json`,
   written once after preparation.
2. A restarted unfinished run. Default: replace that attempt's record and
   never touch a `DONE` run.
3. How preparation recognises an adapter-built definition for the version
   check and the refusal. Default: in the candidate step that already
   rebuilds the row (R/indicator-ttr.R:1110-1126), with no added provider
   call.
4. Class and message of the version refusal. Default: a new class beside
   `ledgr_invalid_feature_def` naming the feature and both versions.
5. Where the basis statements live. Default: beside the shared test cases
   and in the TTR reference help.
6. Flat native RSI. Default: keep 100 (R/indicator-builtins.R:114,
   R/features-engine.R:218, tickets.yml:11554).
7. The NaN refusal names only the feature (R/features-engine.R:248-250).
   Default: also name the instrument and first session where the segment
   is known, with no loop over cells. Drop it if it grows.
8. The constructor fails on an unregistered function with no optional
   arguments (R/indicator-ttr.R:224). Default: fix it in this cut.
9. Which dated examples enter the teaching. Default: constant 100.10 SMA,
   the CMF zero-volume pair, the MFI zero-flow pair and the RSI pair.

## 15. Later obligations and handoffs

**Accepted obligations for the RFC pipeline.**

- v0.3.1 certification follows the Section 11 table. A new adapter row,
  TTR or talib, enters as a provider series unless it has a recorded basis
  and passes the shared bounded comparison. Trigger: the v0.3.1 catalogue
  cut.
- Debug comparisons in v0.3.1 use the promised reference. Built-ins use
  the scalar oracle. Bounded adapter rows use the provider on the isolated
  window at the existing sampled positions. Provider series get none.
  Production comparisons stay off unless v0.3.1 measurement decides
  otherwise (synthesis:723-728).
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
unsubmitted. Filing is the maintainer's separate choice and does not gate
acceptance.

## 16. Review trail and limits

**Trail.** Every earlier artifact stays as written.

| Stage | Artifact | Outcome |
| --- | --- | --- |
| 2 | [Seed v1](rfc_external_indicator_contract_v0_2_3_seed.md), Codex | Proposed ledgr arithmetic behind TTR names |
| 3 | [Type 2 response](rfc_external_indicator_contract_v0_2_3_response.md), Claude | Revise. Ten findings |
| 4 | [Response review](rfc_external_indicator_contract_v0_2_3_response_review.md), Codex | Kept certification work out of ordinary execution |
| 5 | [Seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md), Codex | Verified adapters, two product choices |
| 6 | [Decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md) | D1 and D2 |
| 7 | [Synthesis revision 1](rfc_external_indicator_contract_v0_2_3_synthesis.md), Claude | Provisional, now a historical draft |
| 8 | [Final review](rfc_external_indicator_contract_v0_2_3_final_review.md), Codex | `NEEDS_TYPE_2`, five findings |
| Focused | [Type 2 review of F1 and F4](rfc_external_indicator_contract_v0_2_3_response_v2.md), Claude | Revise before acceptance |
| Decisions | [Additional decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md) | D3 and D4 |
| 7, revision 2 | This record | Provisional |

**Limits.**

- Repository reads only. No probe, test or package code ran. The witness
  numbers are the Stage 8 reviewer's and the coordinating agent's executed
  results as recorded in the final review. I reproduced none of them.
- I did not read TTR source or its export list. The reasons in Section 4
  come from indicator definitions, and whether TTR exports a second name
  for DPO, SAR or ZigZag is unverified.
- Bar-native value invariance for the class change is an inference from
  the run-selection code. So is the claim that prepared values change only
  where an inactive interval splits a run.
- I confirmed that registration has one caller and that feature
  preparation has four call sites. I did not trace promotion, walk-forward
  or saved-sweep writers, nor how a portable experiment stores its
  indicator objects.
- I did not read the vignettes, NEWS, help pages or the Spike 2 records.
  The teaching scope in Section 9 is stated from the contract group.
- Line citations refer to `24299fa7`, and to the uncommitted working tree
  for `tickets.yml` and the cycle files.
- The author is the same model as revision 1 and the focused review, in a
  different session. This weakens the rotation in the RFC cycle. The
  maintainer's brief assigned the stage.
- This record performs no Stage 8 verification. The additional decisions
  require independent verification before acceptance. It changes no
  ticket, contract, roadmap text or shipped rule, and it authorizes no
  implementation, upstream submission or cut acceptance.
