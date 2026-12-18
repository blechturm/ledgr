# Final review: optional portfolio sizing basis (WS10 / U2)

Role: record; RFC-cycle stage 8 final review (Type 1, verification not design).
Status: complete; verdict `PASS` with one cosmetic patch. Provisional: the
brief was agent-drafted at the maintainer's request, and this verdict binds
only when the maintainer rereads brief and review together and accepts the
framing.
Reviewer: Claude (Fable 5), a different author from the synthesis.
Date: 2026-12-06. Product source baseline: `42405c08` (branch worktree; `R/`
and `inst/design` outside this cycle's new files are unmodified at review
time).
Inputs: [synthesis](rfc_portfolio_construction_v0_2_3_synthesis.md),
[seed v2](rfc_portfolio_construction_v0_2_3_seed_v2.md),
[accepted M1-M3](rfc_portfolio_construction_v0_2_3_maintainer_decisions.md),
[response review](rfc_portfolio_construction_v0_2_3_response_review.md),
[Type 2 response](rfc_portfolio_construction_v0_2_3_response.md),
[seed v1](rfc_portfolio_construction_v0_2_3_seed.md), the two probe scripts,
and the cited product source.

## 1. Verdict

**PASS.** The provisional synthesis is faithful to seed v2 and to accepted
M1-M3; every load-bearing code citation resolves to the claimed behavior at
`42405c08`; every worked number recomputes correctly from the probe fixtures'
book geometry and the existing sizing arithmetic; and the proposed
reference-identity witness can detect each boundary the design relies on. No
design concern was found, so no `NEEDS_TYPE_2`. One cosmetic link patch
(Section 4) and one process observation for the maintainer at acceptance
(Section 6).

## 2. Fidelity to seed v2 and M1-M3

Checked clause by clause; no contradiction found.

- **M1 (direct verb unchanged).** Synthesis D2 leaves omitted/`NULL` basis on
  the untouched direct path and D2/Section 4 preserve the mixed-addition
  transfer witness instead of guarding it. The witness numbers are exact
  against `response_review_probe.R:8-40` and the rotation book: equity
  $10,000; preserved AAA+CCC+EEE = $2,200+$1,200+$1,000 = $4,400; addition
  $5,600; remaining base `max(0, 10000-4400-5600) = 0`; BBB target 0 from a
  zero base; DDD target `floor(5600/100) = 56`; the run sells 30 BBB. This
  matches `ledgr_target_size()`'s base formula at
  `R/strategy-helpers.R:618-622` and the addition path at `:700-712`.
- **M2 (valid zero budget).** Synthesis D1/D2 bind `budget = 0`,
  `current_weights = NULL`, whole refusal of any positive weight before
  targets or sizing records, explicit zeros/exits retained, and
  missing/nonfinite marks refusing rather than becoming zero — the exact M2
  text, decided after the fraction as M2 requires. Seed v2 D1/D2 say the
  same.
- **M3 (instrument input).** Synthesis D1 accepts character IDs or an intact
  native `ledgr_history_matrix`, resolves admitted IDs through the existing
  consistency boundary, and refuses plain matrices and class-preserving
  relabels with no numeric scan, copy, or refetch — the M3 text. The cited
  boundary is real: `ledgr_history_require_result()` checks class plus
  recorded metadata (`R/history-frame.R:1402-1413`) and
  `ledgr_history_require_consistent()` refuses a matrix whose dimnames no
  longer match the recorded axis and instruments
  (`R/history-frame.R:1418-1437`), which is what caught the relabel in the
  spot check; `ledgr_align_weights()` takes IDs from that checked metadata
  (`R/history-frame.R:1766-1768`).
- **Response findings F2-F8** (per the response review's dispositions) all
  land in the bound text: competing `add_value`/`exit`/`invest_fraction`/
  `capital_base` refused alongside a basis (F2, D2); explicit `capital_base`
  required (F3, D1); reference-identity witness with its scope disclaimer
  (F4, D2); history-identity discipline (F5, D1); quote-refusal framed as
  failure to quote, permitted stale marks distinguished (F6, D1); short
  refusal narrowed to the resize set with kept exposure on the existing
  absolute-reservation rule (F7, D1 — matching `reserved <-
  sum(abs(preserved_values))` at `R/strategy-helpers.R:584`); adjust-scoped
  name with rebalance-with-keep speculative (F8, Sections 5 and 7). The
  response's four evidence-plan additions (zero-budget fixtures including
  held resize exposure, `add_value`-alongside-basis refusal, same-timestamp
  cross-snapshot refusal, the F6 mark case or a focused fixture without a
  live-reachability claim) all appear in synthesis Section 4 items 2-3. The
  synthesis's rejected-alternatives list matches response Section 4 and seed
  v2 Section 5, including the one-call solver closure with its preserved
  reason.

## 3. Load-bearing claims verified on the code and evidence

**Worked numbers, recomputed independently from fixture geometry**
(`dev/spikes/portfolio-sizing-basis/probe.R:171-232` books), not from the
probe's own assertions:

| Claim | Recomputation | Result |
| --- | --- | --- |
| Plain GMV sizes against $90,000 | 0.9 × $100,000 equity, no reservation | ✓ |
| Turnover budget $72,000 | 0.9 × (100,000 − 20,000 CORE) | ✓ |
| Held DROP excluded: stays, reserves $5,000, budget $67,500 | 0.9 × (100,000 − 20,000 − 5,000); DROP's 02-01 mark exists (only its 01-23 bar is removed, failing 12-bar admission) | ✓ |
| Rotation $7,020 / keep-EEE $6,120 | kept AAA $2,200 → 0.9 × 7,800; kept AAA+EEE $3,200 → 0.9 × 6,800 | ✓ |
| Cap $2,000 at $100 close → 20 shares | min(1/3, 2000/7020) × 7020 / 100 = 20 | ✓ |
| Drift `floor(2000/7020 × 6120/100) = 17` without error | 17.4359 → 17; the mismatched call succeeds (probe asserts targets differ, EEE 10) | ✓ |
| Uncapped DDD target 23, then `insufficient_cash` | 1/3 × 7020/100 = 23.4 → 23; cash 2,600 + 700 (BBB) − 1,100 (CCC) = 2,200 < 2,300, EEE's failed sale missing its $1,000 | ✓ |
| EEE `execution_bar_missing` with budget still $7,020 | decision-close marks on 02-01 intact; only the 02-02 execution bar is removed | ✓ |
| Band: renormalizing turns a BBB trim into an increase | 0.27/0.42 × 6,120/100 = 39 shares vs. held 30 and correct 27 | ✓ |
| Partial move α ∈ {0, ½, 1} targets | α=½: (23, 21, 12, 12, 5); α=1: (25, 12, 12, 25, 0); α=0 exact holds | ✓ |

**Code citations**, all resolving to the claimed behavior at `42405c08`:

- `R/strategy-helpers.R:453-470` — ID/eligibility validation incl. non-buyable
  refusal (refusal closes at :471; immaterial). `:551-622` — full-axis logical
  exit mask, resize/exit conflict refusal, exits reserve nothing
  (`preserve[exits] <- FALSE`), preserved holdings reserve absolute marked
  exposure once with a finite-mark refusal, remaining-equity base
  `max(0, equity − reserved − additions)`. `:800-824` — named exit masks must
  cover the axis exactly once and are realigned by ID. `:624-766` — final
  sizing: price admission (`is.finite(price) & price > 0`), the
  unavailable-positive-weight guard scaling *within* the allocation against
  the base rather than deducting from it (`:656-676`, confirming D3's "not an
  extra deduction" sentence), `requested_value = weights × invest_fraction ×
  base` (`:656`, confirming the budget formula and that `current_weights`
  divided by the budget share the denominator of submitted weights), floor
  rounding, and the sizing attributes. `:736-738` — a discarded trial target
  can already leave a `sizing_skipped` note in the run-long notes environment,
  confirming D3's reason to forbid trial-target preparation. The verb refuses
  `keep`/`index_leavers` (`:548-550`), confirming "no new leaver default."
- `R/fold-loop.R:104` — `pulse_notes` created once per fold (run-long);
  `:239-262` — `pulse_context()` builds a fresh `lookup` environment per
  pulse via `list2env(..., parent = emptyenv())` and passes the shared notes
  env at `:262`. So the synthesis is right both that `.pulse_lookup`
  reference identity distinguishes decisions and that `.notes`, timestamp and
  run ID are not witnesses.
- `R/pulse-context.R:26-35` — `.pulse_lookup` carried by reference in the
  context; `:452-457` — accessors read it back. `:162-171` — `holding_value`
  is position × `risk_mark`, independent of any sizing close, with nonfinite
  marks surfacing as `NA`: this confirms both the stale-mark claim and that
  "a held member needs finite permissible marked exposure" is a refusable
  condition (cited range 152-171 starts at `buyable`; the substance is
  162-171 — immaterial).
- `ledgr_target_adjust()` signature (`R/strategy-helpers.R:370-385`) is
  `(ctx, weights, add_value, exit, invest_fraction = 1, capital_base =
  NULL)`, so "append `basis = NULL` after the existing arguments" and the
  competing-input refusal list are coherent; `invest_fraction` has an
  existing validated [0,1] range (`:20-25`).

**Witness detection, per relied-on boundary.** Same prepared context: prepare
and consume read one lookup env held by reference — accepted, correctly.
Later live pulse in the same run: a new env per `pulse_context()` call —
detected. Independent `ledgr_pulse_snapshot()` at the same timestamp:
distinct envs, established by the spot check
(`response_review_probe.R:22-27`) — detected. Another run or a parallel
worker: environment identity does not survive serialization — detected.
Non-basis or foreign object — detected by ordinary input checks. The
synthesis correctly disclaims authentication against fabricated contexts
rather than overclaiming. The prototype's weaker value-equality lifetime
check is correctly labeled as not establishing the implementation.

**Cross-references.** All anchors resolve: contracts
`contract-availability-targets` (:1476), `-valuation` (:1512),
`-affordability` (:1555), `contract-execution-target-risk` (:716),
`contract-execution-walk-forward-folds` (:435); strategy-API synthesis D3
(:133) and Section 7 (:506); macro plan WS10 heading (:643) and the WS16
switch rule (:287, :652-653); optimization style "The Seven Shapes And Their
Replacements" (:94); rfc/README `asset-precision-tradability`,
`execution-policy`, `shorting-leverage-contract`; response Section 5;
horizon sleeves and incremental-sessions entries; seed v1 Section 2 records
the reproduction command, R 4.6.1 and the Cut 30 frozen library as the
synthesis says. The rfc/README pipeline entry correctly shows the synthesis
as provisional with Type 1 final review next and no implementation
authorized.

## 4. Findings and minimum patches

No consequential findings. One cosmetic patch, in-place with a revision note
per the cycle's patch rule:

1. **P1 (cosmetic, link consistency).** Synthesis Section 7 links learned
   policies as `../horizon.md#2026-11-27-research-learned-portfolio-transition-policies`
   (the heading-derived anchor, which GitHub resolves), but the entry's
   explicit anchor is `2026-11-27-research-learned-portfolio-transitions`
   (`inst/design/horizon.md:32`), and the sibling incremental-sessions link
   uses its explicit id. Point the link at the explicit anchor so it resolves
   in renderers that do not auto-anchor headings. No meaning changes.

## 5. Claims I could not verify

- **The recorded run sentinels.** I did not rerun `probe.R` or
  `response_review_probe.R`; this review is read-only. Mitigation: both
  scripts gate the sentinel behind `stopifnot()` assertions, and I recomputed
  every number the synthesis relies on independently from the fixture
  geometry and the sizing source; all agree. The synthesis itself discloses
  it reports no new run.
- **The recorded environment.** That the installed "Cut 30 frozen library"
  behaviorally matches source `42405c08` is seed v1's recorded claim; it is
  not reproducible from this review.
- **Short-position reachability.** Whether a kept or selected short is
  reachable in a valid live book was not established anywhere in the cycle;
  the synthesis correctly routes such cases to focused boundary fixtures
  without a live-reachability claim (Section 4 item 3), so nothing bound
  depends on it.

## 6. Process observation for the maintainer at acceptance

Role rotation: seed v2 and the synthesis are both Codex-authored (the
synthesis by a separate instance, as it discloses), where the cycle's
preferred pattern gives the synthesis to the LLM that did not write v2. The
adversarial cross-model stages were preserved (Type 2 response and this
final review by Claude), and rotation is explicitly maintainer-overridable;
confirming the override at acceptance closes the record. This is an
observation, not a finding against the content.

## 7. Scope kept

This review verified; it opened no design space, re-litigated no decision
(M1-M3 stand), proposed no architecture, and edited no artifact. No file
changes, commits, or product work were made.
