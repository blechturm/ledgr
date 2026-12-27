# Horizon classification for v0.3.0

**Role:** record. Planning reconciliation on 2026-12-20.
**Status:** working
**Authority:** Evidence only. The [roadmap](../ledgr_roadmap.md#next-release)
sets scope and the [RFC pipeline](../rfc/README.md#rfc-pipeline) routes
obligations. This audit opens no cut and makes no product decision.

The baseline is `f99b4d00` on the release branch. The
[original LDG-3126 table](https://github.com/blechturm/ledgr/blob/1f0a2b0c557bc4d86cf4b368da366c7b41ead5bf/inst/design/ledgr_v0_2_3_spec_packet/horizon_open_classification.md#classification-table)
preserves the earlier classifications and their reasons. H001-H086 keep
their IDs. H087-H100 follow the 14 additional open headings in source
order. Six older redirects and twelve later promotions were already
outside Open. The November progress/state redirect predates this audit.
Its archive anchor `v023-h084` is a historical locator. H084 in this
table has always identified the crypto adapter.

## What changed

Of 82 open entries, 75 still have a genuine question. Two are implemented
on the branch (H037, H095), one has a roadmap destination (H084), and four
are superseded (H030, H045, H060, H097). All seven have exact-heading
redirects and verbatim archived notes. Mixed entries stay open whenever
part of the question lacks an owner. The 100 rows total 75 genuine,
16 promoted, four shipped and five superseded. Here `shipped` includes
implemented branch behavior. The latest published version is v0.2.2.

- For the six research tasks, reuse the returns view and the executed
  missing-fill story. An explanation of a stored outcome does not recover
  a strategy's unrecorded factors (H010).
- For economics, distinguish exact public FIFO validation (H098) from
  unsettled entitlements (inventory H10), fixed-point storage (H087) and
  recipient quantities. The [fold-carrier wording](../contracts.md#contract-execution-fold-carrier)
  now distinguishes the internal import check from Cut 46's
  [continuous carry rule](../contracts.md#contract-execution-walk-forward-folds).
  The earlier rationale allowed last-bit mismatches that configuration
  validation now refuses. See `tests/testthat/test-walk-forward-fold-lifecycle.R:131-191`
  for mismatches, exact FIFO arithmetic and reopening.
- For performance, the R lot kernel is the current comparison point.
  Preserve the old B2 measurements as history. H007, H066, H092 and H096
  remain hypotheses beyond the agreed measurements and placement decision.

## Classification

Evidence paths start at the repository root or this packet. References
are to the baseline above. For genuine entries, follow the last column
for the remaining question and original note. Related decisions constrain
only their own scope. A link does not promote the entire idea.
Earlier promotions retain their handoff classification even if the
receiving work has since closed.

<a id="classification-table"></a>

| ID | Original heading | Class | Evidence | Destination |
| --- | --- | --- | --- | --- |
| H001 | 2026-10-14 [ux] Compress the conceptual surface without erasing semantics | genuine | `R/strategy-helpers.R:345,405` and roadmap tasks 1-6 | [Question](../horizon.md#h001) |
| H002 | 2026-10-13 [adapters] Exchange archives as a free, survivorship-complete real-data source | genuine | `dev/spikes/crypto-readiness/closeout.md` and Cut 44 LDG-3351 | [Question](../horizon.md#h002) / [Spot proof](../rfc/README.md#spot-crypto-readiness) |
| H003 | 2026-10-12 [research] Prove or retire the thinly used product surfaces with real data | promoted | WS11 owns the surface audit and boundary decision. | [WS11](macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) |
| H004 | 2026-10-12 [infrastructure] Structural gates deferred to the release after v0.2.2 | promoted | WS12 retains the collation review. Export tiering waits for the CRAN decision. | [Scope](../ledgr_roadmap.md#existing-commitments-carried-forward) |
| H005 | 2026-10-12 [architecture] Where the package's weight is, and the four levers that reduce it | promoted | The single core and output handler are implemented. WS11 and WS12 retain the surface and documentation reviews. | [Remaining order](macro_plan.md#remaining-order) |
| H006 | 2026-10-12 [adapters] Sharadar dividend-fact mapping before the WS7 lake rebuild | promoted | LFB-013 and the v0.2.2 packet record the vendor handoff. The current rebuild follows the v0.3.0 freeze. | [post-gate live routes](../ledgr_v0_2_2_spec_packet/macro_plan.md#post-gate-live-routes) |
| H007 | 2026-10-12 [execution] Close the gap between the committed run and the ephemeral sweep | genuine | `R/run-store.R:60` and `R/walk-forward.R:1126,1185,1196` | [Question](../horizon.md#h007) / [Native execution](../rfc/README.md#compiled-execution-envelope) |
| H008 | 2026-10-11 [data] Derive off-session bar evidence live instead of storing it | genuine | `R/availability-ingest.R:198-209` and `R/snapshot-quarantine.R:20` | [Question](../horizon.md#h008) / [Availability](../rfc/README.md#availability-follow-ups) |
| H009 | 2026-10-11 [execution] One execution mode: dense as a special case of availability | promoted | The fixed basket and declared sessions share the fold. Cuts 6 and 28 replaced the older execution split. | [Fold core](../contracts.md#contract-execution-fold-core) |
| H010 | 2026-10-10 [research] Durable factor and decision evidence | genuine | `R/strategy-state.R:388` and `R/availability-results.R:698` | [Question](../horizon.md#h010) / [Authoring](../rfc/README.md#strategy-authoring-api) |
| H011 | 2026-10-05 [ux] Non-fungible portfolio sleeves and mandate attribution | genuine | `R/strategy-helpers.R:504` and Cut 45 synthesis Section 7 | [Question](../horizon.md#h011) / [Authoring](../rfc/README.md#strategy-authoring-api) |
| H012 | 2026-10-04 [infrastructure] Long-window memory and parallel workers | promoted | WS9 retains integrated peak-memory and worker measurements. | [WS9](macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc) |
| H013 | 2026-10-04 [research] Sweeping experiment assumptions, not only strategy parameters | genuine | `R/sweep.R:101` and `R/walk-forward.R:83-88` | [Question](../horizon.md#h013) / [Costs](../rfc/README.md#cost-model-follow-ups) |
| H014 | 2026-10-04 [ux] Experiment templates that carry opinionated defaults | genuine | `R/availability-policy.R:314,424` and `R/experiment.R:260` | [Question](../horizon.md#h014) |
| H015 | 2026-10-02 [research] Research-side findings index and the EXP-0003 handoff | promoted | The research README identifies the findings index as the living handoff front door. | [research findings index](../research/ledgr-research-findings-index.md) |
| H016 | 2026-10-01 [benchmark] A suite of peer workloads, not one | promoted | Revision 32 separates internal comparisons from the post-release suite. Public claims still require full evidence. | [Benchmark obligations](../rfc/README.md#benchmark-methodology) |
| H017 | 2026-09-29 [execution] Design homework: where intent meets the universe and the market | genuine | `R/strategy-helpers.R:317-356` and `R/availability-economics.R:253-278` | [Question](../horizon.md#h017) / [Execution policy](../rfc/README.md#execution-policy) |
| H018 | 2026-09-29 [ux] Sensible defaults versus required configuration | genuine | `R/experiment.R:260` and `R/availability-policy.R:314` | [Question](../horizon.md#h018) |
| H019 | 2026-09-28 [ux] Pilot runtime estimates for large experiments | genuine | `R/backtest-results.R:329` and `R/sweep.R:101` | [Question](../horizon.md#h019) |
| H020 | 2026-09-27 [data] Interval facts cannot express per-endpoint knowledge | genuine | `R/availability-facts.R:113` and `R/availability-inspection.R:42` | [Question](../horizon.md#h020) / [Availability](../rfc/README.md#availability-follow-ups) |
| H021 | 2026-09-26 [research] Fitted imputers after the simple missingness policy | genuine | `R/history-treatment.R` and `R/history-policy.R` | [Question](../horizon.md#h021) / [Model lifecycle](../rfc/README.md#ml-architecture) |
| H022 | 2026-09-25 [ux] Availability evidence has no convenient reader | shipped | Cut 9 LDG-2826 through LDG-2830 shipped quarantine, explain-history, completion and `ctx$tradable()` accessors. | [Cut 9 closeout](../ledgr_v0_2_0_2_spec_packet/availability_accessors_closeout.md#what-shipped) |
| H023 | 2026-09-18 [ux] Public single-evaluation memory surface | genuine | `R/backtest.R:90` and `R/sweep.R:101` | [Question](../horizon.md#h023) |
| H024 | 2026-09-15 [infrastructure] Containerized reproducible benchmark laboratory | genuine | dev/bench/timing/ and macro plan WS3 | [Question](../horizon.md#h024) / [Benchmarks](../rfc/README.md#benchmark-methodology) |
| H025 | 2026-09-14 [research] Spot-crypto readiness and Austrian tax handoff | genuine | Cut 44 LDG-3351 and `R/corporate-action-settlement.R:75-79` | [Question](../horizon.md#h025) / [Tax](../rfc/README.md#tax-accounting) |
| H026 | 2026-09-13 [research] Minimum evidence for annualized summary metrics | genuine | `R/backtest-results.R:97-133,425` and `R/availability-results.R:154` | [Question](../horizon.md#h026) / [Evaluation](../rfc/README.md#validation-toolkit-follow-ups) |
| H027 | 2026-06-26 [evaluation] Business-objective completion and robustness arc (deferred from v0.1.9.7) | genuine | `R/business-objective.R:22` and `R/sweep-filter.R:30` | [Question](../horizon.md#h027) / [Selection identity](../rfc/README.md#objective-filtered-walk-forward-identity) |
| H028 | 2026-06-14 [architecture] General ML-strategy preparedness (QRF ranking as the motivating spike) | genuine | `R/history-frame.R:969,1479` and `R/walk-forward-selection.R:133` | [Question](../horizon.md#h028) / [Model lifecycle](../rfc/README.md#ml-architecture) |
| H029 | 2026-06-13 [architecture] Async I/O belongs at the live edge, not the kernel | genuine | `R/fold-loop.R` and `R/parallel-workers.R:237` | [Question](../horizon.md#h029) / [Order lifecycle](../rfc/README.md#oms-order-lifecycle) |
| H030 | 2026-06-13 [execution] Decide whether compiled spot-FIFO should become the default | superseded | Cut 28, LR-25 and `inst/design/contracts.md:689-708`. The old B2 accounting arm no longer executes. The admitted sweep selector uses the same R lot kernel. A future native default requires fresh measurements and an envelope decision. | [Compiled execution](../rfc/README.md#compiled-execution-envelope) / [note](../horizon_archive.md#v030-h030) |
| H031 | 2026-06-13 [risk] User-defined cost and risk steps: extensibility against the identity and bounded-stance constraints | genuine | `R/cost-model.R:85` and `R/risk-model.R:41` | [Question](../horizon.md#h031) / [Costs](../rfc/README.md#cost-model-follow-ups) |
| H032 | 2026-06-13 [risk] Portfolio optimization placement: optimizers emit intent, but optimization is risk-flavored | genuine | `vignettes/minimum-variance.qmd:432-457` and `R/strategy-helpers.R:504` | [Question](../horizon.md#h032) / [Sizing basis](../rfc/README.md#portfolio-construction) |
| H033 | 2026-10-05 [strategy] Declared source bundles for reusable user strategy helpers | promoted | WS11 tests ordinary composition first. A new bundle surface requires an accepted RFC and a demonstrated gap. | [Helper decision](../rfc/README.md#strategy-helper-bundles) |
| H034 | 2026-06-13 [ux] Walk-forward fold visualization helper and plotting dependency posture | genuine | `R/plot.R:36` and `vignettes/walk-forward.qmd` | [Question](../horizon.md#h034) |
| H035 | 2026-06-12 [evaluation] Per-fold train-sweep PBO column in the walk-forward degradation table | genuine | `R/validation-pbo.R:33` and `R/walk-forward-inspection.R:86-92` | [Question](../horizon.md#h035) / [Retention](../rfc/README.md#sweep-persistence-follow-ups) |
| H036 | 2026-06-11 [strategy] Unscheduled strategy-family gaps: intra-bar exits, lot-selection policies, time-accrual costs, and the unscoped shorting contract | genuine | `R/execution-timing.R`, `R/lot-accounting.R:605` and `R/cost-model.R:85` | [Question](../horizon.md#h036) / [Execution policy](../rfc/README.md#execution-policy) |
| H037 | 2026-06-11 [adapters] Canonical run return stream before reporting adapters | shipped | `R/backtest-results.R:14-29,1230` and `tests/testthat/test-result-reads-and-explanations.R:9`. `ledgr_results(bt, what = "returns")` supplies time, equity and adjacent period returns with an initial missing value. Reporting adapters can consume it directly. | [Result reads](../contracts.md#contract-result-read-surfaces) / [note](../horizon_archive.md#v030-h037) |
| H038 | 2026-06-09 [research] Selection-session archive / evaluation registry is parked, not committed | genuine | `R/sweep-persistence.R:45` and `R/promotion-context.R:300` | [Question](../horizon.md#h038) / [Retention](../rfc/README.md#sweep-persistence-follow-ups) |
| H039 | 2026-06-09 [research] ML-first capability shape for v0.2.x | genuine | `R/walk-forward.R` and `R/strategy-provenance.R` | [Question](../horizon.md#h039) / [Model lifecycle](../rfc/README.md#ml-architecture) |
| H040 | 2026-06-09 [research] Post-sweep candidate clustering as selection-integrity input | genuine | `R/sweep-retention.R:413` and `R/validation-dsr.R:155` | [Question](../horizon.md#h040) / [Evaluation](../rfc/README.md#validation-toolkit-follow-ups) |
| H041 | 2026-06-09 [research] Cross-sectional indicators are a v0.2.x capability cluster | genuine | `R/feature-adapters.R` and `R/history-frame.R:1479` | [Question](../horizon.md#h041) |
| H042 | 2026-06-09 [risk] Risk-chain constraint expansion RFC family (Palomar-anchored) | genuine | `R/risk-model.R:41,68-77` | [Question](../horizon.md#h042) / [Shorting](../rfc/README.md#shorting-leverage-contract) |
| H043 | 2026-06-09 [ux] Weight-strategy wrapper as alternative authoring surface | genuine | `R/strategy-schedule.R:133,315` and `R/strategy-helpers.R:345,405` | [Question](../horizon.md#h043) / [Authoring](../rfc/README.md#strategy-authoring-api) |
| H044 | 2026-06-04 [infrastructure] Installed design-tree footprint review | shipped | Cut 14 LDG-3037/LCL-0265/LTB-0267 excludes `inst/design`; Cut 15 decision 2 keeps its source-checkout path. | [archived body](../horizon_archive.md#ws34-open-044) |
| H045 | 2026-06-02 [verification] macOS parity gate for B2 spot-FIFO opt-in | superseded | Cut 28, LR-25 and `R/compiled-spot-fifo.R:54-69`. A selector run on macOS cannot prove parity of the removed B2 arithmetic. Preserve platform and unavailable-symbol checks for any future native proposal. Keep ordinary release checks. | [Compiled execution](../rfc/README.md#compiled-execution-envelope) / [note](../horizon_archive.md#v030-h045) |
| H046 | 2026-06-07 [research] MAE / MFE per-trade excursion analytics | genuine | `R/sweep-retention.R:278` and `R/backtest-results.R` | [Question](../horizon.md#h046) / [Trade definitions](../rfc/README.md#multi-asset-trade-definitions) |
| H047 | 2026-05-29 [research] Snapshot administration and research-loop helpers deferred | genuine | `R/sweep-review.R:29`, `R/promotion-context.R:300` and `R/snapshots-info.R:57` | [Question](../horizon.md#h047) / [Data boundary](../rfc/README.md#instrument-master-data) |
| H048 | 2026-05-13 [ux] Future tune-wrapper naming | genuine | `R/sweep-review.R:29` and `R/sweep.R:751` | [Question](../horizon.md#h048) |
| H049 | 2026-05-26 [ux] Tidy/vectorized strategy authoring layer | superseded | The body names accepted context and authoring syntheses as the binding replacement. | [archived body](../horizon_archive.md#ws34-open-049) |
| H050 | 2026-05-13 [ux] Research workflow scaffolds and companion templates | genuine | `vignettes/research-workflow.qmd` and `R/param-grid.R:114` | [Question](../horizon.md#h050) |
| H051 | 2026-05-26 [storage] Snapshot lineage and live data logs | genuine | `R/snapshots-seal.R` and `R/snapshot-verification.R` | [Question](../horizon.md#h051) / [Data boundary](../rfc/README.md#instrument-master-data) |
| H052 | 2026-05-26 [data] External point-in-time regressor snapshots | genuine | `R/availability-facts.R` and `R/history-prepare.R` | [Question](../horizon.md#h052) / [Data boundary](../rfc/README.md#instrument-master-data) |
| H053 | 2026-05-25 [education] Strategy family field guides | genuine | `vignettes/strategy-development.qmd` and `vignettes/minimum-variance.qmd` | [Question](../horizon.md#h053) |
| H054 | 2026-05-13 [research] Deferred strategy and integration families | genuine | `R/strategy-schedule.R:42-133` and `R/feature-adapters.R` | [Question](../horizon.md#h054) |
| H055 | 2026-05-16 [research] Randomized and blocked slice diagnostics | genuine | `R/walk-forward-folds.R` and `R/validation-pbo.R:33` | [Question](../horizon.md#h055) / [Evaluation](../rfc/README.md#validation-toolkit-follow-ups) |
| H056 | 2026-05-13 [infrastructure] Parallel interrupt and partial-result semantics | genuine | `R/parallel-workers.R` and `R/sweep-persistence.R:45` | [Question](../horizon.md#h056) / [Retention](../rfc/README.md#sweep-persistence-follow-ups) |
| H057 | 2026-05-13 [cost] Broker and exchange cost templates | genuine | `R/cost-model.R:85` | [Question](../horizon.md#h057) / [Costs](../rfc/README.md#cost-model-follow-ups) |
| H058 | 2026-05-25 [execution] Liquidity and capacity are not transaction cost | genuine | `R/cost-model.R` and `R/fold-plan.R` | [Question](../horizon.md#h058) / [Execution policy](../rfc/README.md#execution-policy) |
| H059 | 2026-05-14 [execution] Structured RNG preflight metadata | genuine | `R/strategy-preflight.R:120-121,207-219,263-270` | [Question](../horizon.md#h059) / [Authoring](../rfc/README.md#strategy-authoring-api) |
| H060 | 2026-05-14 [execution] Broader ambient RNG detection | superseded | `R/strategy-preflight.R:683-685` and Cut 4 decision (11). H086 covers this wider draw list together with seeded scopes, hidden draws and worker behavior. The detection gap survives there. | [Wider detection](../horizon.md#h086) / [note](../horizon_archive.md#v030-h060) |
| H061 | 2026-05-25 [strategy] Target construction helper extensions | genuine | `R/strategy-helpers.R:102,224,345,405,504` and `R/sizing-evidence.R` | [Question](../horizon.md#h061) / [Sizing basis](../rfc/README.md#portfolio-construction) |
| H062 | 2026-05-24 [research] Beta as three distinct uses | genuine | `R/metric-context.R:410-420` | [Question](../horizon.md#h062) |
| H063 | 2026-05-24 [data] External benchmark first, universe-derived later | genuine | `R/metric-context.R:419-420,445-446` | [Question](../horizon.md#h063) |
| H064 | 2026-06-28 [data] Cross-asset accounting-critical economic events | genuine | `R/corporate-action-settlement.R:75-79` and `R/accounting-replay.R` | [Question](../horizon.md#h064) / [Event types](../rfc/README.md#cross-asset-accounting-events) |
| H065 | 2026-05-24 [adapters] External reference-data adapter provenance pattern | genuine | `R/metric-context.R:110` and `R/availability-facts.R` | [Question](../horizon.md#h065) / [Data boundary](../rfc/README.md#instrument-master-data) |
| H066 | 2026-05-25 [infrastructure] DuckDB-backed feature storage and out-of-core projection | genuine | `R/precompute-features.R:55` and `R/runtime-projection.R` | [Question](../horizon.md#h066) / [Placement](../rfc/README.md#persisted-data-execution-placement) |
| H067 | 2026-05-26 [ui] Shiny research-store exploration UI (opt-in companion package) | genuine | `R/sweep-review.R:29` and `R/promotion-context.R:70,300` | [Question](../horizon.md#h067) |
| H068 | 2026-05-26 [ui] Shiny operations dashboard for production deployments | genuine | `R/run-store.R:1117` and `R/run-tags.R` | [Question](../horizon.md#h068) / [Order lifecycle](../rfc/README.md#oms-order-lifecycle) |
| H069 | 2026-05-27 [evaluation] Baseline strategies and opinionated comparison | genuine | `R/demo-strategies.R`, `R/param-grid.R:114` and `R/run-store.R:709` | [Question](../horizon.md#h069) |
| H070 | 2026-05-27 [infrastructure] Snapshot administration surface and ETL provenance metadata | genuine | `R/snapshots-info.R:57`, `R/snapshots-list.R` and `R/run-store.R:1297` | [Question](../horizon.md#h070) / [Data boundary](../rfc/README.md#instrument-master-data) |
| H071 | 2026-05-27 [execution] Intraday support arc and pre-v0.2.x architectural footguns | genuine | `R/availability-facts.R`, `R/strategy-schedule.R` and `R/execution-timing.R` | [Question](../horizon.md#h071) / [Order lifecycle](../rfc/README.md#oms-order-lifecycle) |
| H072 | 2026-05-28 [data] Live bad-data resilience and sim-to-real backtest fidelity | genuine | `R/availability-ingest.R:191-209` and `R/availability-policy.R` | [Question](../horizon.md#h072) / [Availability](../rfc/README.md#availability-follow-ups) |
| H073 | 2026-05-28 [adapters] External-package output adapters (PerformanceAnalytics first) | genuine | `R/backtest-results.R:14-29,1230` and `R/sweep-retention.R:270` | [Question](../horizon.md#h073) |
| H074 | 2026-10-21 [execution] Cheap, versioned pulse-seed derivation | promoted | Cut 4 implemented pulse seeds and caller isolation. Wider detection remains in H086. | [Pulse seeds](../ledgr_roadmap.md#existing-commitments-carried-forward) |
| H075 | 2026-10-21 [execution] Typed P3-P5 execution batch | promoted | Cuts 5 and 11 established the typed stage and accounting records. Further compiled work retains its own gate. | [Typed carrier](../rfc/README.md#typed-fold-carrier) |
| H076 | 2026-10-20 [data] Raw bars with point-in-time adjustment | genuine | `R/snapshot_adapters.R:761` and `R/corporate-action-settlement.R` | [Question](../horizon.md#h076) / [Event types](../rfc/README.md#cross-asset-accounting-events) |
| H077 | 2026-10-15 [execution] Fused plan-plus-apply compiled kernel and a unified stop-or-abort type | genuine | `R/fold-engine.R` and `R/lot-accounting.R:605` | [Question](../horizon.md#h077) / [Native execution](../rfc/README.md#compiled-execution-envelope) |
| H078 | 2026-10-21 [execution] Cutoff-bound context internals or a strategy sandbox | genuine | `R/strategy-preflight.R:252-257` and `R/pulse-context.R` | [Question](../horizon.md#h078) / [Callback checks](../rfc/README.md#strategy-callback-follow-ups) |
| H079 | 2026-10-21 [infrastructure] Execution extension guide after consolidation | genuine | `inst/design/manual/execution_fold_core.qmd` and Cut 28 interface Section 19.16 | [Question](../horizon.md#h079) |
| H080 | 2026-10-26 [architecture] Core boundary and incubated sister packages | promoted | WS11 retains the four measurements and the core-boundary ADR for v0.3.0. | [WS11](macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) |
| H081 | 2026-10-26 [ux] Export shape audit findings and their routes | promoted | The export audit findings keep their individual routes. WS11 reviews remaining gaps and WS12 owns documentation. | [Inventory](../ledgr_roadmap.md#deferred-maintenance-inventory) |
| H082 | 2026-10-26 [ux] Explicit export tiering before CRAN | promoted | The boundary decision precedes the tiering mechanism. Tiering waits for a decision to submit to CRAN. | [Scope](../ledgr_roadmap.md#existing-commitments-carried-forward) |
| H083 | 2026-10-25 [data] Cross-asset price precision and tradability | promoted | Cut 44 implemented exact prices and sizing steps. H087 concerns a different quantity representation. | [Precision](../rfc/README.md#asset-precision-tradability) |
| H084 | 2026-10-25 [adapters] Public `ledgr.crypto2` after the promotion-ready core | promoted | Cut 44 LDG-3351 and roadmap, private spot-crypto proof. The roadmap assigns the public adapter and top-100 study to a separate ledgr.crypto2 packet after v0.3.0. Keep the current proof private and provider rows unpublished. | [Public adapter](../rfc/README.md#spot-crypto-readiness) / [note](../horizon_archive.md#v030-h084) |
| H085 | 2026-10-25 [ux] Advanced portfolio-construction teaching arc | genuine | `vignettes/minimum-variance.qmd:432-457` and Cut 45 | [Question](../horizon.md#h085) / [Sizing basis](../rfc/README.md#portfolio-construction) |
| H086 | 2026-10-29 [execution] Ambient RNG detection for strategies | genuine | `R/strategy-preflight.R:683-685` and `R/rng.R` | [Question](../horizon.md#h086) |
| H087 | 2026-12-19 [execution] Fixed-point quantities per instrument | genuine | `R/quantity-step.R:1-4` and `R/lot-accounting.R:751-755` | [Question](../horizon.md#h087) / [Precision](../rfc/README.md#asset-precision-tradability) |
| H088 | 2026-11-27 [research] Learned portfolio transition policies | genuine | `R/strategy-helpers.R:504` and `vignettes/minimum-variance.qmd:432` | [Question](../horizon.md#h088) / [Model lifecycle](../rfc/README.md#ml-architecture) |
| H089 | 2026-11-27 [execution] Incrementally controlled simulation sessions | genuine | `R/backtest.R:90` and `R/fold-loop.R` | [Question](../horizon.md#h089) / [Order lifecycle](../rfc/README.md#oms-order-lifecycle) |
| H090 | 2026-11-27 [research] Financial RL methodology and R-native training | genuine | `R/walk-forward-selection.R:133` and `R/strategy-schedule.R` | [Question](../horizon.md#h090) / [Model lifecycle](../rfc/README.md#ml-architecture) |
| H091 | 2026-11-17 [ux] Instrument inspection: price, indicators and fills on one chart | genuine | `R/plot.R:36` and `R/feature-inspection.R:354` | [Question](../horizon.md#h091) |
| H092 | 2026-11-05 [adapters] mizu: shared-memory sweep staging and a Python model bridge | genuine | `R/parallel-workers.R:237` and macro plan WS9 | [Question](../horizon.md#h092) / [Worker evidence](../rfc/README.md#sweep-architecture) |
| H093 | 2026-11-04 [research] Snapshot-scoped trial accounting and snapshot-chain holdout | genuine | `R/sweep-persistence.R:45` and `R/validation-dsr.R:155` | [Question](../horizon.md#h093) / [Retention](../rfc/README.md#sweep-persistence-follow-ups) |
| H094 | 2026-11-03 [execution] quickr as a build-time generator for numerical kernels | genuine | `dev/spikes/lean_fifo/README.md` and `R/lot-accounting.R:605` | [Question](../horizon.md#h094) / [Native execution](../rfc/README.md#compiled-execution-envelope) |
| H095 | 2026-11-03 [ux] Showcase exact decision explanations with a worked example | shipped | `vignettes/survivorship-bias.qmd:1132-1188` and Cut 43 LDG-3343, LDG-3210. A worked example explains a missed trim, a hold and a later fill, then compares an explanation after reopen. WS11 can test discoverability without commissioning another showcase. | [Worked example](../../../vignettes/survivorship-bias.qmd) / [note](../horizon_archive.md#v030-h095) |
| H096 | 2026-11-02 [execution] Intraday speed and memory readiness | genuine | `R/history-prepare.R` and macro plan WS9 | [Question](../horizon.md#h096) / [Worker evidence](../rfc/README.md#sweep-architecture) |
| H097 | 2026-10-31 [infrastructure] Coverage collection fails on the Windows host | superseded | LDG-3311, `tickets.yml:16183,16188` and `ws56_close_rereview_1.md:17-34`. Later local and hosted coverage succeeded at 82.70% and 82.83% on different builds. The earlier failure no longer blocks collection. Its cause is unproven and candidate evidence is still required. | [Certification](../rfc/README.md#release-candidate-ci-evidence) / [note](../horizon_archive.md#v030-h097) |
| H098 | 2026-10-30 [execution] Imported positions versus the lot-derived net | genuine | `R/config-validate.R:249-260`, `R/fold-engine.R:158-172` and Cut 46 | [Question](../horizon.md#h098) |
| H099 | 2026-10-30 [data] Per-row JSON loops on the snapshot seal path | genuine | `R/availability-ingest.R:230-235` and `R/availability-persistence.R:491,612,628` | [Question](../horizon.md#h099) / [Placement](../rfc/README.md#persisted-data-execution-placement) |
| H100 | 2026-10-29 [execution] Companion layout for typed accounting evidence | genuine | `R/accounting-replay.R` and `R/ledger-writer.R` | [Question](../horizon.md#h100) / [Ledger](../rfc/README.md#typed-accounting-event-boundary) |

## Supplement, 2026-12-21

These headings arrived after the 100-row audit. Its baseline and counts
above stand. Each row covers only the open question, including where a
related, narrower outcome belongs to [v0.3.0](../ledgr_roadmap.md#next-release).

| ID | Original heading | Class | Post-audit evidence | Destination |
| --- | --- | --- | --- | --- |
| H101 | 2026-12-20 [execution] Deferred portfolio-weight execution | genuine | Current close decision and next-open timing leave auction feasibility open. | [Question](../horizon.md#h101) |
| H102 | 2026-12-20 [research] Portfolio-wide discrete allocation | genuine | Independent quantity steps do not settle joint lot selection. | [Question](../horizon.md#h102) |
| H103 | 2026-12-20 [infrastructure] Portable experiment archives | genuine | [Current-format copies](macro_plan.md#ws11-portability) do not address long-term reading or omitted inputs. | [Question](../horizon.md#h103) |
| H104 | 2026-12-21 [execution] Incremental stage results in the fold | genuine | [Cut 27 experiments](../../../dev/spikes/explicit_state/README.md) leave a row-only return untested. | [Question](../horizon.md#h104) |
| H105 | 2026-12-21 [ux] Organising and comparing a research workspace | genuine | Existing run management in `R/run-store.R` and `R/run-tags.R` leaves collection and lineage questions open. | [Question](../horizon.md#h105) |
| H106 | 2026-12-21 [ux] Selective research export, import and consolidation | genuine | [Whole-file disclosure](macro_plan.md#revision-36) leaves selective transfer unresolved. | [Question](../horizon.md#h106) |
| H107 | 2026-12-21 [research] Re-evaluate old experiments on a new data vintage | genuine | [Updating data](macro_plan.md#ws12-portability) leaves attribution across revisions and periods open. | [Question](../horizon.md#h107) |
| H108 | 2026-12-21 [infrastructure] Shared inputs and incremental snapshots | genuine | [Storage observations](macro_plan.md#revision-36) establish overlap without measuring the cost of alternative layouts. | [Question](../horizon.md#h108) |
| H109 | 2026-12-21 [research] External feedback and university teaching | genuine | [Product review](macro_plan.md#revision-36) supplies hypotheses about adoption, with no external study committed. | [Question](../horizon.md#h109) |

## Supplement, 2026-12-22

H110–H121 retain their release-branch numbers. The parallel Cut 52 notes
originally numbered H110–H113 at `ae180ca9` are H122–H125 in the same order.

| ID | Original heading | Class | Post-audit evidence | Destination |
| --- | --- | --- | --- | --- |
| H110 | 2026-12-22 [research] Reuse verified evidence within one operation | genuine | [Revision 40](macro_plan.md#revision-40) keeps the two correctness probes and defers the filter experiment unless integrated evidence shows material cost. | [Question](../horizon.md#h110) |
| H111 | 2026-12-22 [infrastructure] Generated tests for accounting and causality | genuine | [M1](macro_plan.md#revision-39) checks specific examples. Generated economic cases and independent oracles remain open. | [Question](../horizon.md#h111) |
| H112 | 2026-12-22 [execution] Positions and pending trades across corporate actions | genuine | [H076](../horizon.md#h076) covers price basis. Interactions between future actions, pending trades and recovery remain open. | [Question](../horizon.md#h112) |
| H113 | 2026-12-22 [infrastructure] Detecting changes to the public R interface | genuine | The [M1 review](macro_plan.md#revision-39) creates no compatibility guarantee. The scope of future public interface checks remains open. | [Question](../horizon.md#h113) |
| H114 | 2026-12-22 [execution] Extract terminal publication after the fold | genuine | [Revision 42](macro_plan.md#revision-42) restores the experiment and verdict to M1. Other fold cleanup remains open. | [Question](../horizon.md#h114) / [M1 spike](macro_plan.md#terminal-publication-spike) |
| H115 | 2026-12-22 [ux] Inspection and reporting beyond the six workflows | promoted | [Revision 41](macro_plan.md#revision-41) restores the package-wide inventory and comparison of reporting alternatives to v0.3.0. | [WS11a](macro_plan.md#ws11-inspection-reporting) / [note](../horizon_archive.md#v030-h115) |
| H116 | 2026-12-22 [ux] Additional teaching plots | genuine | [Revision 40](macro_plan.md#revision-40). Only essential, signed-off workflow plots stay in scope. The remaining candidates have no scheduled release. | [Question](../horizon.md#h116) |
| H117 | 2026-12-22 [execution] Shared preparation and partial batching across independent books | genuine | [Revision 43](macro_plan.md#revision-43) separates worker dispatch from repeated candidate work. The benefit of sharing inputs or individual stage operations remains open. | [Question](../horizon.md#h117) / [Sweep architecture](../rfc/README.md#sweep-architecture) |
| H118 | 2026-12-22 [execution] Economic maturity and selective native acceleration | genuine | The [roadmap](../ledgr_roadmap.md#canonical-r-and-native-acceleration) keeps new capabilities shippable in R. Which operations justify acceleration remains open. | [Question](../horizon.md#h118) / [Compiled execution](../rfc/README.md#compiled-execution-envelope) |
| H119 | 2026-12-22 [ux] A Quarto book and reusable research examples | genuine | The [research series](../ledgr_roadmap.md#research-series) can reuse package examples. A book and separate repository remain optional. | [Question](../horizon.md#h119) |
| H120 | 2026-12-22 [adapters] Finding and maintaining companion packages | genuine | [C10](../ledgr_roadmap.md#companion-boundary) owns the boundary decision. Further packages and a common site remain open. | [Question](../horizon.md#h120) |
| H121 | 2026-12-22 [adapters] Which indicators need a different treatment? | genuine | The [v0.3.1 plan](../ledgr_roadmap.md#indicator-coverage) expands TTR and talib coverage. The case for special handling of additional forms remains open. | [Question](../horizon.md#h121) |
| H122 | 2026-12-21 [research] Common random numbers across candidates | genuine | [D3](../rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d3-separate-evidence-identity-from-random-draws) retains candidate-specific draws. Deliberate pairing across candidates remains open. | [Question](../horizon.md#h122) |
| H123 | 2026-12-21 [research] Repeated-seed studies | genuine | [D3](../rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d3-separate-evidence-identity-from-random-draws) separates draw assignment from identity. Grouping and interpreting repeated realizations is a separate question. | [Question](../horizon.md#h123) |
| H124 | 2026-12-21 [infrastructure] Detect same-version research package changes | genuine | [D4](../rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d4-require-exact-direct-research-package-versions) records the limits of direct version checks. Detecting local rebuilds remains open. | [Question](../horizon.md#h124) |
| H125 | 2026-12-22 [research] Explaining differences between fresh strategy runs | genuine | [Section 11](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#11-open-questions-obligations-and-speculation) leaves process metadata, method detection, model syntax and dependency freshness open. | [Question](../horizon.md#h125) |

## Supplement 2026-12-27

| ID | Original heading | Class | Post-audit evidence | Destination |
| --- | --- | --- | --- | --- |
| H144 | 2026-12-27 [infrastructure] Which changes predict maintenance work? | genuine | The [v0.3.1 checks](../ledgr_roadmap.md#complexity-checks) leave the predictive value of warnings open. | [H144](../horizon.md#h144) |
| H145 | 2026-12-27 [infrastructure] When does a changed citation mislead a reviewer? | genuine | [Governance consolidation](../ledgr_roadmap.md#governance-consolidation) leaves the value of semantic checks open. | [H145](../horizon.md#h145) |
