# External indicator contract · Focused Type 2 review of F1 and F4

**REVISE before acceptance.** F1 has one answer consistent with D1 and D2 and needs the maintainer's confirmation for a row D1 did not name. F4 needs a product choice, because the synthesis promises facts the stored record does not hold.

Focused Type 2 review by Claude Fable 5.2 in a fresh session, record date 2026-12-22. Provisional until the maintainer accepts this framing, since Codex drafted the brief. Reviewed `release/v0.3.0` at `24299fa7` with the uncommitted cycle files. Everything below comes from reading with Read, Grep and Glob. I executed nothing. The witness numbers are the Stage 8 reviewer's and the coordinating agent's executed results as recorded in the [final review](rfc_external_indicator_contract_v0_2_3_final_review.md) (lines 37-55, 138-139).

## F1. SMA-smoothed TTR RSI

### The framing is too narrow

The brief asks about one row. The witness says more about the screen than about the row. Stage 4 compared one 900-bar history, and this row passed all 845 comparisons (`bounded.csv:26`). It also agreed on the ordinary and shifted cases (`probe.csv:60-61`). A residual of one double step changes a decision only when a cell sits on a threshold, so a clean screen cannot support an exact claim. Eighteen other rows keep the bounded label on that same screen.

### What ships today, by reading

- The row is catalogued bounded with width `n + 1` (`R/indicator-ttr.R:722,1057`).
- Every catalogue row is computed by one provider call over each run of available rows (`R/indicator-ttr.R:1152-1177`, `R/history-features.R:314-321`). The class only selects which rows form a run (`R/history-features.R:291-297`). The value already is the provider's series value from the segment start.
- No runtime check compares a catalogue cell with its own window. That comparison runs for custom pairs only (`R/history-features.R:651-656`).
- No package test does either. The adapter test checks the declared label (`tests/testthat/test-context-ttr-adapter.R:143-157`) and equality with direct TTR on the full series (lines 168-178). The contract says rows are certified "on fixed hostile fixtures" (`contracts.md:3094-3097`). A search of `tests/testthat` found `ledgr_ind_ttr(` only in that file and one refusal fixture.

### Supported workflows that fail

- **Strict threshold on RSI at 50.** A colleague starts the data earlier, a vendor revises one old bar, or the snapshot gains history. The 15-bar window is identical and the fill count moves from 0 to 2. Sums of gains and losses on cent-quoted prices can tie, so I judge this plausible supported use. Prevalence is unmeasured.
- **Explaining a decision from a history read.** `used_before_window` reports FALSE for a bounded value whose reach fits the returned window (`R/history-frame.R:1241-1253,1268-1271`, `contracts.md:2878`). For this row that statement is false.
- **Reading the definition.** `print()` shows "History class: bounded (package catalogue)" (`R/indicator.R:264`).

The promise at stake is the bounded rule in [strict features](../contracts.md#contract-context-strict-features) (`contracts.md:3151-3154`) and D1's "exact window independence and validity for every retained bounded claim". A correctness defect in supported use blocks close even if rare (`rfc_cycle.md:377`).

### Alternatives

| Response | Assessment |
| --- | --- |
| Keep bounded and record an exception | Contradicts D1 and the shipped contract. Leaves two false disclosures. |
| Make bounded true with a provider call per window | Both scalar windows gave the same value, so it would work. D2 excludes per-window provider calls. |
| ledgr arithmetic behind the TTR name | D1 forbids it. |
| Drop the catalogue variant | The form falls to the custom defaults with `input_carry = "eligible"` (`R/indicator-history.R:138-140`, test lines 160-165). A return-family indicator would start consuming carried prices. D2 also retains coverage. |
| Reclassify as a provider series | Recommended. It matches what the code already computes. |

### Recommendation and consequences

Reclassify `RSI` with `maType = "SMA"` to `history_dependent`. Keep the width, the generated ID and `input_carry = "excluded"`. Direct strict-window users to native `ledgr_ind_rsi(n)`, which averages gains and losses over the window (`R/indicator-builtins.R:106-118`). WS92 must land first, because today's native series carries its own residue (`probe.csv:17-18`). Teach two differences. Native flat RSI returns 100 (`R/indicator-builtins.R:114`) where TTR stops preparation (`probe.csv:7-8`). Ordinary values differ in the last digits (`probe.csv:60,70`).

- **Counts.** Fourteen rows move and eighteen keep the bounded claim. Both RSI rows become history dependent. Update synthesis lines 39-41, 130 and 134, the Section 6 bar-native check and the Section 11 handoff.
- **Restart.** After a nonterminal lifetime-inactive interval the row warms up again for 15 sessions. A missing raw close already breaks a run in both classes because carry is excluded (`R/history-features.R:284-289,302-305`).
- **Identity.** The declared-session fingerprint and config hash change for this row (`R/features-engine.R:101-119`, `R/backtest-config.R:254-266`). Bar-native identity omits the class (`contracts.md:3132-3139`), so nothing should move there. Cut 53 must show that by test.
- **Evidence.** `used_before_window` becomes TRUE whenever the window starts after the data start (`R/history-frame.R:731-735`). That is the honest answer.
- **Cost.** No preparation work is added. The row has one output and shares no raw call (`R/indicator-ttr.R:1142-1148`).
- **Tests.** The expectation at test line 147 changes. The witness is the failing control that justifies it.
- **Witness.** The vector exists only as prose in the final review. A search of `dev/spikes/external_indicator_*` found no file containing it. Cut 53 should seal it as a named fixture, including the variant with high and low offset from close.

### Authority over future failures

Confirm Section 13 item 2 with one strengthening. A bounded label on an adapter row should rest on a stated reason, for example an output built from extremes or from a fixed pair of bars. "No movement on one history" should no longer be enough. A wrong series label costs a gap restart and one identity change. A wrong bounded label found after release is a correctness defect in supported use. I did not read TTR source, so I cannot sort the eighteen rows. My inference from the definitions alone is that WMA and the three rolling dispersion rows deserve the question first.

## F4. What a reopened run can establish

### The framing merges three kinds of fact

The question covers what the author declared, what ledgr decided at run time, and what actually computed. Synthesis Section 8 promises all three from "resolved metadata or the stored definition" (lines 277-281). Only a live definition has resolved metadata.

### What the record holds, by reading

| Fact | Stored today | Citation |
| --- | --- | --- |
| ID, params, `requires_bars`, `stable_after`, fingerprint | Yes, both clocks | `R/backtest-config.R:247-253` |
| History class, required fields, carry family, tolerance | Declared sessions only | `R/backtest-config.R:254-266` |
| Source, certification outcome, declaration sources | No | Live only, `R/precompute-features.R:664-683` |
| Provider version at construction | Yes, in `params` | `R/indicator-ttr.R:245` |
| Provider version installed at registration | Yes, in run provenance | `R/strategy-provenance.R:59-74`, `R/indicator-ttr.R:1026` |
| Feature values | No table holds them | `R/db-schema-current.R` table list |

No reader lists stored definitions.

- `ledgr_run_open()` returns the parsed config on the handle (`R/run-store.R:1194,1271`).
- `ledgr_run_info()` carries raw `config_json` and prints the feature set hash only (`R/run-store.R:608,1086`).
- `ledgr_run_explain()` returns the set hash and fingerprints (`R/availability-results.R:288-305`).
- `ledgr_feature_contracts()` needs live indicator objects (`R/feature-inspection.R:34-50`).

The kind cannot be recovered at read time. Certification rebuilds the row through the public constructor, which requires TTR, reads the installed version and calls the provider on synthetic bars (`R/indicator-ttr.R:151-156,245,250,868-871,1103-1131`). A custom `ledgr_indicator()` can carry identical TTR-shaped params. Only the opaque fingerprint differs (`R/indicator.R:288-310`).

### Supported workflows that fail

- **The colleague handoff** (`ledgr_roadmap.md:113-120`). The colleague can read a provider name, version and arguments as recorded claims. They cannot tell a verified adapter from a custom lookalike. On a bar-native run they cannot tell whether the effective history was the last N sessions or the whole segment.
- **A renamed feature.** With `id = "fast"` (test line 110) the ID says nothing and params are the only clue.

The promise at stake is D2's "show the provider, version, calculation and history in inspection" and synthesis lines 72-74.

### Alternatives

| Response | Assessment |
| --- | --- |
| A. Narrow the stored-run promise to recorded fields and say status was not rechecked | Cheapest. Fails both cases the final review named. A lookalike reads the same as a verified row. |
| B. Recheck at read time by rebuilding the row | Needs the provider, the same provider version and the same ledgr build. Breaks the no-provider rule. Reject. |
| C. Record at registration what certification already decided | Recommended. |
| D. Store feature values | A new evidence boundary and real storage cost. Out of scope here. |

For C, store three display facts per definition: the kind (native, verified adapter or custom), the history class on both clocks, and the declaration sources. All exist in memory at registration (`R/history-features.R:61-85`). It adds no provider call, no preparation work and no new table. The kind records what ran, because certification decides which functions compute a definition (`R/history-features.R:14-20`).

### Consequences of C

- **Identity.** Display facts must stay outside identity (`contracts.md:3139`). Everything in stored `features$defs` is hashed today unless the payload strips it (`R/config-hash.R:28-61`). C therefore needs either a stripped display block or a run provenance column.
- **Format.** Either home is a stored-format change. The version bumps and older stores refuse (`AGENTS.md:21-25`). This must land before the format freeze (`ledgr_roadmap.md:111`).
- **Idempotence.** A completed run ID still returns its stored record. A repeat with the same config hashes the same.
- **Version wording.** A reader should show the construction version and the installed version as two labelled facts and never merge them. F3 decides what a mismatch means. I do not reopen it.
- **Route.** This changes required disclosures, which the [inspection route](README.md#inspection-reporting-api) sends to focused Type 2 review (`README.md:176`). This record can serve as that review if the maintainer accepts it. The reader surface stays with the WS11 audit.

## Open maintainer choices

1. Confirm that SMA-smoothed TTR RSI becomes a provider series. This extends D1 to a row it did not name.
2. Confirm automatic reclassification during Cut 53 (Section 13 item 2), and decide whether a retained bounded label needs a stated reason.
3. Choose A or C for F4. Under C, choose the home for the display facts and whether the reader lands in Cut 53 or a WS11 cut. Under A, strike kind, declaration source and bar-native history from the stored-run promise in Section 8 and say so in the teaching.
4. Decide whether "explain a fill" includes the feature value at the decision. The store cannot supply it today. I recommend recording that as a stated limit for v0.3.0.

## Limits

- Repository reads only. No probe, test or package code ran. I did not reproduce the witness.
- I did not read TTR source. The cause of the older-bar dependence is not established here.
- Absence claims rest on searches of `tests/testthat` and `dev/spikes`.
- Not checked: stored configs for sweep candidates and walk-forward folds, saved precompute payloads, vignettes and NEWS.
- F2, F3, F5 and the broader provider policy were not reviewed.
- The synthesis author was the same model in a different session. Weigh the independence of this review accordingly.
- This record changes no design, ticket or shipped rule.
