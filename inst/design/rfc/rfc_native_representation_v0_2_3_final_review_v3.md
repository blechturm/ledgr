# Native representation · Stage 8 verification of synthesis revision 3

**REVISE · Type 1 · 2026-12-22.** The maintainer accepted the review
framing and F1 on 2026-12-22. [Focused confirmation](#focused-confirmation) records acceptance of revision 4.
Fresh Codex reviewer,
recorded by Codex. Codex drafted the brief for the maintainer. The
reviewer checked [revision 3](rfc_native_representation_v0_2_3_synthesis.md)
against [D1–D15](rfc_native_representation_v0_2_3_maintainer_decisions.md),
[seed v2](rfc_native_representation_v0_2_3_seed_v2.md), the [four accepted
findings](rfc_native_representation_v0_2_3_final_review.md), contracts,
source and executable witnesses. Reviewed `release/v0.3.0` at `90fd1b91`
plus working files. Revision 3 SHA-256
`4a38143c5bb6db97d2f8fb44eef8929298fbf5f825776d7e3835bbeab80807c7`.
Line references below are to that revision. No new product decision needed.

## Four accepted corrections verified

1. The first repair covers both records for previous selection, the
   current fold's train row, test seed and calendar, and both grid orders
   (Sections 3.5, 3.8 and 7.14).
2. The eight slots, explicit NULLs, collision-aware witnesses, actual
   stochastic replay and version changes are covered (Sections 3.5, 7 and 8).
3. Provisional labels are distinguished from effective identity. Each
   record is checked at its own consumer (Sections 3.1 and 7.5–7.7).
4. The linked test run, risk inputs, literal quantity steps, public listing,
   disclosures and CI limits are traced or corrected (Sections 7, 9 and 11).

## F1 · A valid missing metric prevents the promotion audit

A researcher can promote an ordinary trained candidate or one carried
from an earlier training fold. Both committed runs below returned with
`ledgr_promotion_context_write_failed`. Both had NULL promotion context.
Repeating the exact same promotion returned `ledgr_selection_conflict`.

A previous selection requires a missing train metric under the
[fold contract](../contracts.md#L468-L484). An ordinary selection can
have an undefined test metric. [Extraction](../../../R/walk-forward-inspection.R#L213-L218)
puts the values in [walk-forward provenance](../../../R/walk-forward-inspection.R#L250-L262).
The [audit writer](../../../R/promotion-context.R#L168-L170) passes the
[whole provenance record](../../../R/promotion-context.R#L260-L262)
to [an encoder that rejects missing doubles](../../../R/config-canonical-json.R#L161-L166).
The failed write [warns](../../../R/promotion-context.R#L117-L134) and
the next attempt [cannot supply a missing audit](../../../R/promotion-context.R#L56-L81).
Those last two safeguards work as contracted.

**Required correction.** Bind this case to the first repair at lines
107, 175, 259 and 267. Parameter replacement alone leaves the nested
metric failure possible. Require a readable first audit preserving the
missing metric, source fold and both parameter records, then an equal
repeat. Keep the [warning and no-backfill rules](../contracts.md#L1020-L1046)
for genuine write failures. At line 141 distinguish replay of the exact
execution seed from equality of draws on the same calendar. Promotion of
a four-bar test window into a twelve-bar run is expected under the
[pulse contract](../contracts.md#L2665-L2672).

## Reproduction and limits

Windows R 4.6.1, checked WS95 ledgr 0.3.0, UTC, debug on. The reviewer
matched all 148 R sources to the checked source tree ignoring line endings.
Use the [previous verification's library setup](rfc_native_representation_v0_2_3_final_review.md#independent-observations).
In a temporary copy of [probe_previous.R](../../../dev/spikes/parameter_identity/probe_previous.R),
keep only `observe(c(2L, 3L))`, add `seed = 42L` to `ledgr_walk_forward()`
and insert this before closing the test runs. Run `Rscript --vanilla`
with the absolute script path.

```r
for (i in 1:2) {
  a <- ledgr_candidate(wf, i)
  print(a$provenance$walk_forward)
  key <- paste0("full", i)
  b <- ledgr_promote(ex, a, run_id = key)
  print(c(a$execution_seed, b$config$engine$seed))
  print(is.null(ledgr_promotion_context(b)))
  close(b)
  tryCatch(close(ledgr_promote(ex, a, run_id = key)),
           error = function(e) print(class(e)[1]))
}
```

| Fold | Selection | Train / test Sharpe | Execution seed before and after |
| --- | --- | --- | ---: |
| 1 | train | 9.165151 / NA | 945691603 |
| 2 | previous | NA / 9.165151 | 1249728895 |

Both windows used SMA 2, isolating this failure from the grid-order
defect. The walk-forward subrecord alone failed with `ledgr_config_non_finite`.
The remaining provenance encoded successfully. The recording agent
reproduced both results and checked a separate in-memory copy of each
subrecord. Replacing just its missing metric with a finite control allowed
encoding. Both public promotions used the original unchanged candidates.

The reviewer reran the original two-order probe (1,002.25 versus 1,001.25)
and [decision probe](../../../dev/spikes/native_reuse/probe_decisions.R)
(both indicator collisions and five prototype round trips reproduced).
Synthetic sweep, train and test envelopes matched direct XDR v2 body hashing
with `digest` 0.6.39. Unsigned 0, 2147483647 and 4294967294 all reduced
to seed 1. No future writer, integrated persistence or stochastic replay
was qualified.

## Focused confirmation

**PASS · 2026-12-22 · Type 1, accepted.** A fresh Codex reviewer verified
[revision 4](rfc_native_representation_v0_2_3_synthesis.md#L110) at `90fd1b91`
plus working files, SHA-256 `507137c06ba0cc7eaf06016ff80a29b9688ceea9e4af2f14ded9e5e033b3d1c7`.
Codex drafted the brief to check F1 and calendar scope only. The reviewer
found no further issue. The maintainer accepted this focused framing and
revision 4 on 2026-12-22. The hash identifies the reviewed text before
the acceptance annotations. [Stage 9 routing](README.md#native-representation)
closes the cycle. Implementation remains pending.

The reviewer matched all 148 R sources to the checked WS95 tree ignoring
line endings and repeated the [two cases](#reproduction-and-limits) on
temporary snapshots. Both selections used SMA 2 and source fold 1. Both
failures, isolated provenance checks and finite controls reproduced.
[Cut 1](rfc_native_representation_v0_2_3_synthesis.md#L174-L178) now requires
typed selection evidence. [Obligation 6](rfc_native_representation_v0_2_3_synthesis.md#L264)
and [obligation 14](rfc_native_representation_v0_2_3_synthesis.md#L272) cover
the readable first audit, exact repeat and genuine failed-write safeguards.

Both four-bar tests promoted to twelve-bar runs with unchanged execution
seeds. The reviewer checked the [pulse positions](../../../R/fold-loop.R#L85-L90)
and [derivation](../../../R/rng.R#L71-L96). In the first case, positions 1
and 5 gave 1831236786 and 1607838422. In the second, positions 1 and 9
gave 1108007123 and 1623600994. The [replay clarification](rfc_native_representation_v0_2_3_synthesis.md#L144)
agrees with the pulse contract. This verifies the design correction only.
The writer, successful audit round trip and stochastic replay still require
implementation evidence.
