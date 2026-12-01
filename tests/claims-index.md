# Claims index

Generated from tests/claims.yml and the in-file claim declarations by
`Rscript --vanilla tools/generate-claims-index.R`. Do not edit.

## LCL-0001 (review; maintainer)

Sealed snapshot trust and cold-process post-seal tamper detection after an unsupported raw DBI mutation
Source: contracts.md: Snapshot Contract.

- LTB-0001, test-runner-snapshots.R: tamper detection fails loud when SEALED snapshot is mutated after seal

## LCL-0002 (fast; maintainer)

Decision-to-fill timing and the final-bar no-fill boundary
Source: contracts.md: Execution Contract.

- LTB-0002, test-fill-model.R: last-bar policy returns a structured NO_FILL with WARN code

## LCL-0003 (fast; maintainer)

Feature causality and detection of future-data leakage
Source: contracts.md: Context Contract.

- LTB-0003, test-features.R: no-lookahead checker detects a leaking series function

## LCL-0004 (review; maintainer)

Cash, positions, realized PnL, and reversal-fee conservation
Source: contracts.md: Result Contract.

- LTB-0004, test-accounting-consistency.R: reversal fee projection conserves source economics in both directions

## LCL-0005 (heavy_protocol; maintainer)

Cost-chain spread and explicit-fee economics
Source: contracts.md: Execution Contract.

- LTB-0005, test-cost-model.R: cost model applies half-spread price transforms and explicit fees

## LCL-0006 (fast; maintainer)

Spot-FIFO selector equality: a spot_fifo run runs the lean R FIFO after the two admission checks (LR-25), so the fold-level comparisons show both selectors agree; compiled-kernel parity is suspended until WS14 installs or retires the compiled FIFO, and the direct ledgr_cpp_spot_fifo_batch-versus-R-kernel witnesses stay (decision 10)
Source: contracts.md: Execution Contract.

- LTB-0006, test-execution-spec.R: compiled spot FIFO path matches canonical R fold outputs
- LTB-0013, test-execution-spec.R: compiled spot FIFO batches preserve multi-instrument pulse parity

## LCL-0007 (review; maintainer)

Post-fold failure evidence and deterministic finalization resume
Source: contracts.md: Persistence Contract.

- LTB-0007, test-runner.R: post-fold failure preserves evidence and resumes finalization

## LCL-0008 (review; maintainer)

Sweep identity survives persistence and supported row operations
Source: contracts.md: Sweep Promotion Contract.

- LTB-0008, test-result-fills-and-sweep-restoration.R: reopened sweeps survive dplyr and base row operations (reference; contract-result-fills-and-sweep-restoration)

## LCL-0009 (heavy_protocol; maintainer)

Snapshot ingestion and fill inspection preserve caller RNG state
Source: contracts.md: Strategy Contract.

- LTB-0009, test-rng.R: snapshot ingestion and nonempty fill reads preserve caller RNG

## LCL-0010 (fast; maintainer)

Walk-forward selection rejects ineligible or invalid metric evidence
Source: contracts.md: Execution Contract.

- LTB-0010, test-walk-forward-selection.R: walk-forward selection fails closed on metric classes and eligibility

## LCL-0011 (heavy_protocol; maintainer)

Owned metrics match independent public-table calculations
Source: contracts.md: Result Contract.

- LTB-0011, test-metric-oracles.R: standard metrics match independent public-table oracles

## LCL-0012 (heavy_protocol; maintainer)

Closed durable handles remain read-only locators
Source: contracts.md: Persistence Contract.

- LTB-0012, test-backtest-lifecycle.R: closed durable handles remain read-only locators across sessions

## LCL-0013 (review; maintainer)

Run and sweep production callers share ledgr_execute_fold
Source: contracts.md: Execution Contract.

- LTB-0015, test-execution-spec.R: run and sweep share execution construction and fold core

## LCL-0014 (review; maintainer)

Release-only selector equality through persistence and the public sweep boundary; the compiled-arm claim is suspended until WS14 (LR-25)
Source: contracts.md: Execution Contract.

- LTB-0016, test-peer-benchmark-boundary.R: public sweep benchmark boundary is executable

## LCL-0015 (review; maintainer)

Rule-4 snapshot identity is independent of the accepted ts_utc input form
Source: contracts.md: Snapshot Contract.

- LTB-0018, test-snapshot-timestamp-branches.R: the checked-in bars fixture seals to its pinned snapshot hash

## LCL-0016 (review; maintainer)

Flat-carrier FIFO transitions preserve opening, reversal, dust, and deep-lot arithmetic
Source: contracts.md: Execution Contract.

- LTB-0019, test-accounting-core-consolidation.R: flat lot carrier preserves independent FIFO arithmetic

## LCL-0017 (review; maintainer)

Memory and DuckDB event columns prepare to one identical accounting block
Source: contracts.md: Persistence Contract.

- LTB-0020, test-accounting-core-consolidation.R: one preparer gives memory and table sources one block

## LCL-0018 (heavy_protocol; maintainer)

Prepared accounting replay is invariant across durable fetch boundaries
Source: contracts.md: Result Contract.

- LTB-0021, test-accounting-core-consolidation.R: chunked reader is identical across its fetch boundary

## LCL-0019 (heavy_protocol; maintainer)

Resume and walk-forward carry preserve lot state and opening basis
Source: contracts.md: Persistence Contract.

- LTB-0023, test-fifo-opening-positions.R: resume after partial opening-position liquidation does not double-count cost basis
- LTB-0024, test-availability-parity.R: walk-forward hydrates heterogeneous gaps on the session calendar

## LCL-0020 (review; maintainer)

Canonical lot writes have no material positive cost dependence on open-lot depth
Source: Accounting-core synthesis: D5.

- LTB-0022, test-accounting-core-consolidation.R: depth scaling detector rejects a write-path rescan

## LCL-0022 (fast; maintainer)

Every pulse plan declares only kinds its accounting handles: the planner takes its kinds from a literal (no kind, or FILL with fills), guarded by a structural witness; the fold does not check the kinds in production (LR-29), and corporate-action kinds are refused for spot_fifo at fold entry
Source: Execution Contract; equity-settlement synthesis section 3.7.

- LTB-0026, test-execution-spec.R: accounting refuses every unhandled pulse event kind

## LCL-0023 (fast; maintainer)

Corporate-action facts validate independently and remain runtime-inert
Source: Equity-settlement synthesis: sections 3.2 and 3.8.

- LTB-0027, test-equity-corporate-action-facts.R: corporate-action facts validate each sealed field
- LTB-0029, test-equity-corporate-action-facts.R: corporate-action facts do not activate availability

## LCL-0024 (review; maintainer)

A vendor-neutral fictional adapter produces the canonical sealed facts
Source: Equity-settlement synthesis: section 3.8, gate case 1.

- LTB-0030, test-equity-corporate-action-facts.R: a fictional adapter seals the canonical facts

## LCL-0025 (review; maintainer)

Declared bar price basis prevents distribution double counting before execution
Source: Equity-settlement synthesis: section 4.

- LTB-0031, test-equity-corporate-action-facts.R: experiment construction enforces the declared price basis

## LCL-0026 (review; maintainer)

Corporate-action fact persistence, current-store reopening, and snapshot identity
Source: Equity-settlement synthesis: sections 3.2 and 3.6.

- LTB-0028, test-equity-corporate-action-facts.R: corporate-action rows persist, seal, and move identity

## LCL-0027 (fast; maintainer)

Corporate-action policy choices are closed, versioned, and part of new experiment identity
Source: Equity-settlement synthesis: section 3.3.

- LTB-0032, test-corporate-action-policy.R: corporate-action policy is closed and versioned

## LCL-0029 (review; maintainer)

Ordinary results distinguish absent corporate-action evidence from supplied but unused facts
Source: Equity-settlement synthesis: section 3.5.

- LTB-0034, test-corporate-action-results.R: ordinary results distinguish absent from unused facts

## LCL-0030 (fast; maintainer)

The cash plan binds entitlement once and emits exactly one identified event under the selected clock
Source: Equity-settlement synthesis: section 3.4, gate cases 2, 3, 11, and 12.

- LTB-0035, test-corporate-action-cash.R: cash plan fixes entitlement and posts before use

## LCL-0031 (review; maintainer)

Public run, resume and sweep paths preserve ex-date entitlement, compiled refusal, posting order and exact dividend evidence
Source: Equity-settlement synthesis: section 3.4, gate cases 3 and 11.

- LTB-0036, test-corporate-action-cash.R: public run posts one gross dividend and reports it

## LCL-0032 (fast; maintainer)

The cash-distribution vignette executes research settlement and strict refusal
Source: Equity-settlement synthesis: section 3.8 quick path.

- LTB-0037, test-corporate-action-policy.R: cash-distribution vignette records both presets

## LCL-0033 (review; maintainer)

Yahoo snapshot construction declares split-adjusted bars by default while retaining an explicit undeclared override
Source: LDG-2812 focused close-review correction.

- LTB-0038, test-snapshot-adapters.R: Yahoo snapshots declare their adjusted price basis

## LCL-0034 (fast; maintainer)

Schema creation and validation prepare catalogue state once while the marker-pair gate and validator keep distinct refusal boundaries
Source: LDG-2819 schema ceremony.

- LTB-0039, test-schema.R: schema catalogue work is bounded per call
- LTB-0040, test-schema.R: schema gate refuses damaged marker states
- LTB-0041, test-schema.R: current creation keeps its structural boundary

## LCL-0035 (fast; maintainer)

Set-wise fact preparation preserves canonical identity, duplicate outcomes and constructor error precedence
Source: Cut 6 Workstream 14, LDG-2821.

- LTB-0042, test-fact-family-scaling.R: fact preparation preserves frozen identity
- LTB-0043, test-fact-family-scaling.R: fact deduplication retains exact outcomes
- LTB-0044, test-fact-family-scaling.R: constructors retain validation precedence

## LCL-0036 (review; maintainer)

Rule-4 identity remains byte-exact, insertion-order independent and derived from all current persisted fact tables
Source: Cut 6 Workstream 14, LDG-2822.

- LTB-0045, test-fact-family-scaling.R: rule-4 identity retains frozen hashes
- LTB-0048, test-fact-family-scaling.R: every persisted fact table remains corruption-bound
- LTB-0049, test-fact-family-scaling.R: physical fact-row order cannot move identity

## LCL-0037 (review; maintainer)

Rule-4 fact projection performs fixed column-and-table work rather than row-wise R preparation
Source: Cut 6 Workstream 14, LDG-2822.

- LTB-0046, test-fact-family-scaling.R: fact projection performs fixed encoding work

## LCL-0038 (review; maintainer)

The full snapshot adapter validates one fact bundle while standalone ingest and persistence boundaries still fail closed
Source: Cut 6 Workstream 14, LDG-2822.

- LTB-0047, test-fact-family-scaling.R: the full snapshot path asserts facts once

## LCL-0039 (fast; maintainer)

DISPOSITION is a first-class canonical-R accounting event admitted by the current schema with exact FIFO lot consumption
Source: Equity-settlement synthesis section 3.4; LDG-2814.

- LTB-0050, test-corporate-action-disposition.R: DISPOSITION is prepared, constrained and replays through FIFO

## LCL-0040 (review; maintainer)

Terminal mark policy distinguishes bounded permissible marks, explicit expired marks and a typed no-mark stop
Source: Equity-settlement synthesis sections 3.3 and 3.4; gate cases 4 and 6.

- LTB-0051, test-corporate-action-disposition.R: terminal mark policy disposes or refuses without mutation

## LCL-0041 (review; maintainer)

Acquisition composition reports the contractual comparison without crediting a supplied leg beside modeled disposition proceeds
Source: Equity-settlement synthesis sections 3.4 and 3.5; LDG-2815.

- LTB-0052, test-corporate-action-composition.R: acquisition composition reports four reconciled quantities

## LCL-0042 (review; maintainer)

Unsupported quantity policy refuses before mutation or records a report-only effect under one source-fact identity
Source: Equity-settlement synthesis sections 3.4 and 3.5; gate case 8.

- LTB-0053, test-corporate-action-composition.R: quantity refusal and transaction identity fail closed

## LCL-0043 (review; maintainer)

A durable interruption after DISPOSITION resumes exactly once and reopens with the uninterrupted evidence
Source: Equity-settlement synthesis section 6 gate cases 7 and 14; LDG-2816.

- LTB-0054, test-corporate-action-recovery.R: durable resume after disposition is exactly once

## LCL-0044 (review; maintainer)

A memory candidate failing after DISPOSITION retains no result artifact and cannot harm its sibling
Source: Equity-settlement synthesis section 6 gate case 14; LDG-2816.

- LTB-0055, test-corporate-action-recovery.R: memory failure discards disposition artifacts only for that candidate

## LCL-0045 (review; maintainer)

A fictional vendor adapter produces the canonical sealed fact shape
Source: Equity-settlement synthesis section 6, gate case 1.

- LTB-0030, test-equity-corporate-action-facts.R: a fictional adapter seals the canonical facts

## LCL-0046 (review; maintainer)

Dividend terms are normalized to the sealed parent-unit basis across a later split
Source: Equity-settlement synthesis section 6, gate case 2.

- LTB-0030, test-equity-corporate-action-facts.R: a fictional adapter seals the canonical facts

## LCL-0047 (review; maintainer)

effective_close and next_open produce exact pulse-level cash, equity and strategy context
Source: Equity-settlement synthesis section 6, gate case 3.

- LTB-0036, test-corporate-action-cash.R: public run posts one gross dividend and reports it

## LCL-0048 (review; maintainer)

Terminal marks distinguish current, permitted stale and opt-in beyond-horizon evidence
Source: Equity-settlement synthesis section 6, gate case 4.

- LTB-0051, test-corporate-action-disposition.R: terminal mark policy disposes or refuses without mutation

## LCL-0049 (review; maintainer)

Strict and research policies diverge explicitly on one held terminal
Source: Equity-settlement synthesis section 6, gate case 5.

- LTB-0051, test-corporate-action-disposition.R: terminal mark policy disposes or refuses without mutation

## LCL-0050 (review; maintainer)

No finite terminal mark causes no mutation and no fabricated value
Source: Equity-settlement synthesis section 6, gate case 6.

- LTB-0051, test-corporate-action-disposition.R: terminal mark policy disposes or refuses without mutation

## LCL-0051 (review; maintainer)

Interrupted durable disposition resumes, replays and reopens exactly once
Source: Equity-settlement synthesis section 6, gate case 7.

- LTB-0054, test-corporate-action-recovery.R: durable resume after disposition is exactly once

## LCL-0052 (review; maintainer)

report_only changes fidelity and omitted-value reporting without changing account state
Source: Equity-settlement synthesis section 6, gate case 8.

- LTB-0052, test-corporate-action-composition.R: acquisition composition reports four reconciled quantities
- LTB-0053, test-corporate-action-composition.R: quantity refusal and transaction identity fail closed

## LCL-0053 (review; maintainer)

Physical-axis closure leaves membership, pre-event cross-sectional features and fills unchanged
Source: Equity-settlement synthesis section 6, gate case 9.

- LTB-0056, test-corporate-action-axis-closure.R: physical recipient closure does not leak before settlement

## LCL-0054 (fast; maintainer)

Compiled execution refuses every declared non-FILL corporate-action accounting event at fold entry, before accounting; pulse plans declare only FILL by construction (LR-29)
Source: Equity-settlement synthesis section 6, gate case 10.

- LTB-0026, test-execution-spec.R: accounting refuses every unhandled pulse event kind

## LCL-0055 (review; maintainer)

Bars-only output says not_supplied while dividend-only execution needs no availability setup
Source: Equity-settlement synthesis section 6, gate case 11.

- LTB-0034, test-corporate-action-results.R: ordinary results distinguish absent from unused facts
- LTB-0036, test-corporate-action-cash.R: public run posts one gross dividend and reports it

## LCL-0056 (review; maintainer)

Entitlement, effective and knowledge clocks remain distinct under ex-date fills and late arrival
Source: Equity-settlement synthesis section 6, gate case 12.

- LTB-0036, test-corporate-action-cash.R: public run posts one gross dividend and reports it

## LCL-0057 (review; maintainer)

Four acquisition compositions reconcile exact events, cash and signed effective-date quantities
Source: Equity-settlement synthesis section 6, gate case 13.

- LTB-0052, test-corporate-action-composition.R: acquisition composition reports four reconciled quantities

## LCL-0058 (review; maintainer)

Real DISPOSITION recovery is durable while a failed memory candidate retains no artifact
Source: Equity-settlement synthesis section 6, gate case 14.

- LTB-0054, test-corporate-action-recovery.R: durable resume after disposition is exactly once
- LTB-0055, test-corporate-action-recovery.R: memory failure discards disposition artifacts only for that candidate

## LCL-0059 (fast; maintainer)

The vendor-neutral adapter guide executes the fictional private-to-canonical seal
Source: LDG-2817 adapter-authoring article.

- LTB-0057, test-corporate-action-policy.R: adapter-authoring article records a vendor-neutral seal

## LCL-0060 (fast; maintainer)

Every release-facing corporate-action surface states the accepted non-claims
Source: Equity-settlement synthesis section 11; LDG-2818.

- LTB-0060, test-corporate-action-policy.R: release surfaces limit corporate-action claims

## LCL-0061 (fast; maintainer)

ctx$tradable reports the current strategy-sizing axis
Source: Cut 9 LDG-2826.

- LTB-0061, test-pulse-context-accessors.R: ctx$buyable is eligibility and not a price plane

## LCL-0062 (review; maintainer)

Quarantined observations are inspectable through the snapshot handle
Source: Cut 9 LDG-2827.

- LTB-0062, test-availability-facts.R: explicit quarantine is publicly readable and hash verified

## LCL-0063 (review; maintainer)

Run explanation history is the ordered union of scalar explanations
Source: Cut 9 LDG-2828.

- LTB-0063, test-availability-parity.R: explanation history is durable read-only evidence

## LCL-0064 (heavy_protocol; maintainer)

Incomplete and complete runs report persisted completion evidence
Source: Cut 9 LDG-2829.

- LTB-0064, test-availability-parity.R: incomplete completion evidence matches persisted record
- LTB-0065, test-availability-parity.R: fixed baskets expose canonical completion and decision evidence

## LCL-0065 (fast; maintainer)

Strategy signal and sizing helpers use the aligned vector contract
Source: Cut 9 LDG-2831.

- LTB-0066, test-strategy-reference.R: strategy helpers consume only vector accessors

## LCL-0066 (fast; maintainer)

Retired scalar and nested-plane context readers stay absent
Source: Cut 7 LDG-3179; supersedes Cut 9 LDG-2832.

- LTB-0067, test-scalar-accessor-warning.R: retired scalar-loop warnings and readers stay absent

## LCL-0067 (review; maintainer)

Composition evidence selects and decodes relevant ledger rows once
Source: Cut 9 LDG-2844.

- LTB-0068, test-corporate-action-composition.R: composition evidence is filtered and prepared once

## LCL-0068 (review; maintainer)

A completed availability-aware run reports one typed completion answer
Source: Cut 9 LDG-2829.

- LTB-0063, test-availability-parity.R: explanation history is durable read-only evidence

## LCL-0069 (review; maintainer)

An incomplete walk-forward test run keeps its terminal evidence when prefix metrics fail
Source: Cut 12 LDG-2845.

- LTB-0069, test-availability-parity.R: walk-forward preserves incomplete status when prefix metrics fail

## LCL-0070 (review; maintainer)

Walk-forward terminal cleanup closes completed test handles without masking the original error
Source: Cut 12 LDG-2845.

- LTB-0070, test-execution-walk-forward-folds.R: terminal cleanup closes test handles without masking the terminal error (negative; contract-execution-walk-forward-folds)

## LCL-0072 (review; maintainer)

Low-level state reconstruction rebuilds persisted derived artifacts
Source: Cut 12 LDG-2849.

- LTB-0072, test-public-api.R: ledgr_state_reconstruct() rebuilds derived state

## LCL-0073 (review; maintainer)

Strict expected-session feature identity survives every execution route
Source: Cut 10 LDG-2834.

- LTB-0073, test-availability-features.R: strict feature matrices survive every execution route

## LCL-0074 (review; maintainer)

Built-in, public TTR and custom bounded SMA agree on every route, and the published support matrix matches each form's executable history class
Source: Cut 10 LDG-2835.

- LTB-0074, test-availability-features.R: public TTR SMA shares the strict-window contract

## LCL-0075 (review; maintainer)

Published peer SMA rows use public adapters and isolated process clocks
Source: Cut 10 LDG-2836.

- LTB-0075, test-peer-benchmark-boundary.R: peer SMA rows use public fresh-process boundaries

## LCL-0076 (fast; maintainer)

Synthetic point-in-time inputs are deterministic, calendar-first and case-locatable
Source: Cut 11 LDG-2839.

- LTB-0076, test-sim-pit-inputs.R: PIT inputs are calendar-first and case-locatable

## LCL-0077 (review; maintainer)

Synthetic point-in-time inputs compose through the public snapshot workflow
Source: Cut 11 LDG-2839.

- LTB-0077, test-sim-pit-inputs.R: PIT inputs seal, reopen, and run publicly

## LCL-0078 (review; maintainer)

The committed point-in-time demo is reproducible and self-contained
Source: Cut 11 LDG-2843.

- LTB-0078, test-sim-pit-inputs.R: committed PIT inputs regenerate and compose

## LCL-0079 (review; maintainer)

The input documentation spine teaches sealing before the point-in-time model
Source: Cut 11 LDG-2840.

- LTB-0079, test-pit-input-documentation.R: the input documentation spine is progressive

## LCL-0080 (review; maintainer)

Specialist point-in-time articles connect to the point-in-time data model
Source: Cut 11 LDG-2841.

- LTB-0080, test-pit-input-documentation.R: specialist articles join the input map

## LCL-0081 (fast; maintainer)

Strategy preflight resolves priority symbols without eager namespace loading
Source: Cut 14 LDG-2860.

- LTB-0081, test-demo-strategies.R: demo SMA crossover strategy is Tier 1 without loading packages

## LCL-0082 (fast; maintainer)

Profile runner and timing-gate failures are explicit and actionable
Source: Cut 14 LDG-2862.

- LTB-0082, test-test-control-plane.R: profile tools identify the exact failing condition

## LCL-0083 (fast; maintainer)

Installed checks execute fast evidence from R CMD check's staged source package
Source: Cut 14 LDG-2865.

- LTB-0083, test-test-control-plane.R: installed checks resolve the source package

## LCL-0084 (fast; maintainer)

The strategy context has one position read surface and candidate rules use the rule family
Source: Cut 13 LDG-2851.

- LTB-0084, test-strategy-context-surface.R: retired context names stay absent and rule hashes stay stable

## LCL-0085 (fast; maintainer)

Context-first strategy entrances align once to the decision axis and apply eligibility over the whole axis
Source: Cut 13 LDG-2852.

- LTB-0085, test-strategy-context-entrances.R: context entrances bind alignment and eligibility over the axis
- LTB-0086, test-strategy-context-entrances.R: context payload failures are classed before projection
- LTB-0087, test-strategy-context-entrances.R: raw and convenience signals share raw values and eligibility

## LCL-0088 (fast; maintainer)

Exact zero weights on eligible instruments do not require a sizing close
Source: Cut 13 LDG-2854.

- LTB-0088, test-strategy-context-entrances.R: explicit zero weights never require sizing prices

## LCL-0089 (fast; maintainer)

Supported strategy-context operations expose current feature values but no indexable future projection
Source: Cut 13 LDG-2864.

- LTB-0089, test-strategy-context-projection.R: strategy contexts expose only current feature values

## LCL-0090 (fast; maintainer)

Empty axis, empty membership and explicit empty selection remain distinct helper states
Source: Cut 13 LDG-2853.

- LTB-0090, test-strategy-context-entrances.R: empty helper domains keep their distinct meanings

## LCL-0091 (fast; maintainer)

The installed strategy-context table describes the complete dense and availability callback surfaces
Source: Cut 13 LDG-2855.

- LTB-0091, test-strategy-context-surface.R: authored surface table matches real callback contexts

## LCL-0092 (heavy_protocol; maintainer)

Context-first signal, selection, weighting and sizing produce the same economic result through run and sweep
Source: Cut 13 LDG-2856.

- LTB-0092, test-strategy-reference.R: context helper pipeline agrees across run and sweep

## LCL-0093 (fast; maintainer)

Lifetime inactivity is structural for features: bounded windows count expected sessions on each instrument's mask and real prints inside a known-inactive interval enter no calculation
Source: Cut 15 LDG-2866; rewritten by Cut 16 LDG-3066 under historical projection synthesis v12 Sections 4 and 6.

- LTB-0093, test-availability-features.R: lifetime inactivity keeps venue feature sessions

## LCL-0094 (fast; maintainer)

Interactive pulse snapshots reproduce dense fold cash, holdings, valuation, sizing and previous state
Source: Cut 16 LDG-2868.

- LTB-0094, test-pulse-context-accessors.R: pulse snapshots match dense fold state and valuation

## LCL-0095 (fast; maintainer)

Flat feature reads stay plain raw vectors, while explicit signal helpers carry the buyable plane
Source: Cut 16 LDG-2870; v0.2.3 Cut 7 LDG-3183 plain-vector migration.

- LTB-0095, test-strategy-context-entrances.R: feature signals carry the admissibility plane

## LCL-0096 (fast; maintainer)

Short top-N selections require an explicit warning or allowance policy
Source: Cut 16 LDG-2871.

- LTB-0096, test-strategy-reference.R: ledgr_select_top makes short rankings explicit

## LCL-0097 (fast; maintainer)

Target rebalancing preserves named positions and sizes only residual capital
Source: Cut 16 LDG-2872.

- LTB-0097, test-strategy-context-entrances.R: rebalance reserves explicitly kept positions

## LCL-0098 (fast; maintainer)

Missing decisions on eligible instruments require an explicit context-selection policy
Source: Cut 16 LDG-2873.

- LTB-0098, test-strategy-context-entrances.R: missing selection decisions require an explicit policy

## LCL-0099 (review; maintainer)

Strategy teaching uses the shipped helper policies instead of hand-written workarounds
Source: Cut 16 LDG-2874.

- LTB-0099, test-documentation-contracts.R: strategy teaching uses the shipped helper policies

## LCL-0100 (fast; maintainer)

Interactive pulse inspection uses the same feature computation as a real run
Source: Cut 17 LDG-2876.

- LTB-0100, test-pulse-feature-parity.R: pulse inspection uses the run feature path

## LCL-0101 (review; maintainer)

Pulse-inspection teaching states that the run feature path is authoritative for the run mode being demonstrated
Source: Cut 17 LDG-2876.

- LTB-0101, test-documentation-contracts.R: pulse teaching promises the run feature path

## LCL-0103 (review; maintainer)

Feature teaching names flat whole-axis reads and rejects retired loop guidance
Source: Cut 7 LDG-3179; supersedes Cut 17 LDG-2877.

- LTB-0103, test-documentation-contracts.R: feature teaching uses flat whole-axis columns

## LCL-0104 (fast; maintainer)

Pulse inspection and a run use the same fn-only feature preparation
Source: Cut 17 LDG-2876 correction.

- LTB-0104, test-pulse-feature-parity.R: fn-only pulse features use the run preparation

## LCL-0105 (fast; maintainer)

Feature-engine identity covers scalar windowing and normalization semantics
Source: Cut 17 LDG-2876 feature-engine identity correction; Cut 15 LDG-3049 retires its cache consumer.

- LTB-0105, test-fingerprint-stability.R: scalar helpers enter feature-engine identity

## LCL-0106 (fast; maintainer)

Curated result printers respect a caller-selected schema
Source: Cut 18 LDG-2869.

- LTB-0106, test-result-output.R: curated result prints respect selected columns

## LCL-0107 (fast; maintainer)

The ordinary backtest print is a one-screen result
Source: Cut 18 LDG-2880.

- LTB-0107, test-result-output.R: backtest print is a one-screen result

## LCL-0108 (fast; maintainer)

Backtest summaries answer with metrics before compact unused evidence
Source: Cut 18 LDG-2881.

- LTB-0108, test-result-output.R: summary answers before compact evidence

## LCL-0110 (fast; maintainer)

Metrics print as a compact unit-aware table without changing data
Source: Cut 18 LDG-2882.

- LTB-0110, test-result-output.R: metrics print without dumping attributes

## LCL-0111 (fast; maintainer)

Run metadata prints align values and bound elapsed precision
Source: Cut 18 LDG-2883.

- LTB-0111, test-result-output.R: metadata prints align and bound elapsed precision

## LCL-0112 (fast; maintainer)

Feature-contract inspection refuses unresolved parameterized maps and validates a concrete map once
Source: Cut 20 LDG-2890.

- LTB-0112, test-feature-inspection.R: feature inspection refuses unresolved maps

## LCL-0113 (fast; maintainer)

Integer- and double-backed POSIXct bars and facts seal to one canonical snapshot identity
Source: Cut 20 LDG-2891.

- LTB-0113, test-snapshot-adapters.R: integer-backed POSIXct seals with canonical identity

## LCL-0114 (fast; maintainer)

Feature maps refuse named bundle entries whose outer aliases would be discarded
Source: Cut 20 LDG-2892.

- LTB-0114, test-feature-map.R: feature maps refuse ignored bundle aliases

## LCL-0115 (fast; maintainer)

A feature-map alias cannot name a different entry's concrete feature
Source: Cut 20 LDG-2894.

- LTB-0115, test-feature-map.R: feature maps refuse cross-entry alias collisions

## LCL-0116 (review; maintainer)

Corrected article claims remain explicit in their canonical teaching homes
Source: Cut 19 LDG-2885 through LDG-2888 correction review.

- LTB-0116, test-documentation-contracts.R: corrected articles keep their teaching claims

## LCL-0117 (fast; maintainer)

A selection becomes a fixed-quantity full-universe target
Source: Cut 21 LDG-2904.

- LTB-0117, test-strategy-context-entrances.R: fixed-quantity targets follow the selection

## LCL-0118 (review; maintainer)

Every article hands off to the next article in the reading flow
Source: Cut 21 LDG-2897.

- LTB-0118, test-documentation-contracts.R: each article hands off to the next article in the reading flow

## LCL-0119 (fast; maintainer)

Every pulse context exposes the eligibility planes, and a dense run builds them once
Source: Cut 22 LDG-2907.

- LTB-0119, test-strategy-context-surface.R: every context exposes the common eligibility planes

## LCL-0120 (fast; maintainer)

Context signals cover the decision axis and carry the eligibility plane
Source: Cut 22 LDG-2908.

- LTB-0120, test-strategy-context-entrances.R: signals cover the decision axis and carry eligibility

## LCL-0121 (fast; maintainer)

Selections, rankings and target helpers apply eligibility and keep ineligible holdings
Source: Cut 22 LDG-2912.

- LTB-0121, test-strategy-context-entrances.R: selections, rankings and target helpers apply eligibility

## LCL-0122 (fast; maintainer)

The signal wrapper maps eligible instruments, holds ineligible ones and accepts an empty axis
Source: Cut 22 LDG-2909.

- LTB-0122, test-strategy-context-entrances.R: the signal wrapper maps eligible instruments and holds the rest

## LCL-0123 (fast; maintainer)

The context warmup form checks eligible instruments only and passes when none is eligible
Source: Cut 22 LDG-2910.

- LTB-0123, test-strategy-context-entrances.R: the context warmup form checks eligible instruments only

## LCL-0124 (fast; maintainer)

A missing or malformed eligibility plane fails closed in every context helper
Source: Cut 22 Workstream 30 close review.

- LTB-0124, test-strategy-context-entrances.R: a malformed eligibility plane fails closed in every helper

## LCL-0125 (review; maintainer)

Article code follows the house idioms for run and snapshot IDs, chunk headers, feature reads and helpers before Strategy Basics
Source: Cut 21 LDG-2898.

- LTB-0125, test-documentation-contracts.R: article code follows the house idioms for IDs, chunk headers and feature reads

## LCL-0126 (review; maintainer)

No rendered article or the README shows stray console output
Source: Cut 21 LDG-2899.

- LTB-0126, test-documentation-contracts.R: no rendered article or the README shows stray console output

## LCL-0127 (review; maintainer)

Each shared fact is stated in its home article and contradicted nowhere
Source: Cut 21 LDG-2900.

- LTB-0127, test-documentation-contracts.R: each shared fact is stated in its home and contradicted nowhere

## LCL-0128 (review; maintainer)

User articles and the README use no maintainer shorthand
Source: Cut 21 LDG-2901.

- LTB-0128, test-documentation-contracts.R: user articles use no maintainer shorthand

## LCL-0129 (review; maintainer)

The ledgr_indicator help page documents both scalar arities
Source: Cut 21 LDG-2903.

- LTB-0129, test-documentation-contracts.R: the ledgr_indicator help documents both scalar arities

## LCL-0130 (fast; maintainer)

A schema catalogue is validated once per session until it changes: one DuckDB-side signature covers every normalized catalogue dimension and is not keyed by the store
Source: Cut 23 LDG-2916; amended by Cut 12 LDG-3018.

- LTB-0130, test-schema.R: a schema catalogue is validated once per session until it changes

## LCL-0131 (fast; maintainer)

The ordinary run lifecycle (seal, experiment, run, summary, results, close, snapshot info) opens the store once per call and leaves no connection open; a held connection is reused and a borrowed one is not closed (sweeps, precompute, the data-first wrapper, walk-forward, promotion and interactive contexts are LCL-0239, review)
Source: Cut 23 LDG-2915.

- LTB-0131, test-connection-lifecycle.R: public calls open the store once, plus once per committed run, and leave no connection open

## LCL-0132 (fast; maintainer)

ledgr opens a store the user holds open with their own DuckDB connection
Source: Cut 23 LDG-2917.

- LTB-0132, test-connection-lifecycle.R: ledgr opens a store the user holds open with their own DuckDB connection

## LCL-0133 (fast; maintainer)

Trusted strategy recovery resolves exactly what Tier 1 allows
Source: Workstream 15 LDG-2918.

- LTB-0133, test-strategy-extract.R: trusted recovery resolves what Tier 1 allows and nothing more

## LCL-0134 (fast; maintainer)

The run list's tags column is character whether or not a run is tagged
Source: Workstream 32 LDG-2922.

- LTB-0134, test-run-compare.R: run tags are character whether or not a run is tagged

## LCL-0135 (fast; maintainer)

Canonical fill rows stay private until one pulse-level handler flush and preserve exact column order
Source: Cut 2 LDG-2935.

- LTB-0135, test-ledger-writer.R: pulse fill rows stay hidden and flush in exact order

## LCL-0136 (fast; maintainer)

Logical commitment is per pulse (LR-20): after each P5 the committed fill count covers that pulse's fills, two same-pulse fills publish as one block of two rows, and a two-pulse run publishes fills produced on its final processed pulse; physical writes are bounded terminal batches
Source: Cut 2 LDG-2935.

- LTB-0136, test-risk-fold.R: the fold flushes its handler once per pulse

## LCL-0137 (review; maintainer)

A second-fill exception publishes no durable prefix and cannot contaminate a later sweep candidate
Source: Cut 2 LDG-2935.

- LTB-0137, test-risk-fold.R: a failed pulse publishes no partial fill rows

## LCL-0138 (fast; maintainer)

An exception diagnostic written after a rolled-back pulse continues the exact durable diagnostic sequence
Source: Cut 2 LDG-2936.

- LTB-0138, test-ledger-writer.R: exception diagnostics continue the durable sequence
- LTB-0717, test-fold-publication.R: an exception diagnostic after a rolled-back pulse continues the durable diagnostic sequence (negative; contract-execution-fold-core)

## LCL-0139 (fast; maintainer)

Scalar and bundled feature accessors prepare run-local lookup state once
Source: Cut 2 LDG-2938.

- LTB-0139, test-feature-accessor-scaling.R: prepared feature accessors preserve calls and prepare once

## LCL-0140 (review; maintainer)

Prepared feature lookup state is owned by one sweep candidate
Source: Cut 2 LDG-2938.

- LTB-0140, test-feature-accessor-scaling.R: prepared feature state stays inside one sweep candidate

## LCL-0141 (fast; maintainer)

An explicit feature map resolves once and only its last identical successful lookup is memoized
Source: Cut 2 LDG-2939.

- LTB-0141, test-feature-accessor-scaling.R: explicit map memo is exact and forgets failures

## LCL-0142 (fast; maintainer)

Canonical ledgr SMA and returns preserve exact values and missingness on their declared required field
Source: Cut 2 LDG-2941.

- LTB-0142, test-strict-feature-acceleration.R: strict built-ins preserve exact values and masks

## LCL-0143 (fast; maintainer)

Built-in certification recognizes only canonical identities and computes them with the package constructor's functions
Source: Cut 2 LDG-2941.

- LTB-0143, test-strict-feature-acceleration.R: strict dispatch is canonical and bounded

## LCL-0144 (fast; maintainer)

The availability feature-engine identity binds every history-feature helper without changing dense provenance or indicator identity
Source: Cut 2 LDG-2941.

- LTB-0144, test-strict-feature-acceleration.R: strict helper provenance is availability-only

## LCL-0145 (fast; maintainer)

Declared sessions resolve local wall times in one vectorized timezone pass
Source: Cut 2 LDG-2943.

- LTB-0145, test-availability-fact-scaling.R: session construction preserves civil-time semantics

## LCL-0146 (fast; maintainer)

Membership resolution preserves complete-set, later-change and set-less precedence
Source: Cut 2 LDG-2944.

- LTB-0146, test-availability-fact-scaling.R: membership resolution preserves set precedence

## LCL-0147 (fast; maintainer)

Membership set rows are indexed once rather than rescanned for every header
Source: Cut 2 LDG-2944.

- LTB-0147, test-availability-fact-scaling.R: membership rows are indexed once

## LCL-0148 (review; maintainer)

Vectorized session construction preserves sealed snapshot identity
Source: Cut 2 LDG-2943.

- LTB-0148, test-availability-fact-scaling.R: vector sessions preserve snapshot identity

## LCL-0149 (fast; maintainer)

Exact canonical bytes and identities for every registered fact-family clock shape
Source: Cut 3 LDG-2946.

- LTB-0149, test-fact-integrity-oracles.R: exact fact bytes and identities are frozen before optimization

## LCL-0150 (fast; maintainer)

Constructed timestamp and non-timestamp fact corruption remains fail-closed
Source: Cut 3 LDG-2946.

- LTB-0150, test-fact-integrity-oracles.R: constructed fact corruption fails at the exact boundary

## LCL-0151 (review; maintainer)

Fresh and reopened sealed facts retain rule-4 identity and reject persisted timestamp corruption
Source: Cut 3 LDG-2946.

- LTB-0151, test-fact-integrity-persistence.R: fresh and reopened facts retain rule-4 identity and detect timestamp tampering

## LCL-0152 (fast; maintainer)

Canonical fact frames format each distinct non-missing timestamp exactly once
Source: Cut 3 LDG-2948.

- LTB-0152, test-fact-integrity-oracles.R: canonical fact clocks format each distinct instant once

## LCL-0153 (review; maintainer)

Built-in feature inputs grow linearly with public-run history length
Source: Cut 4 LDG-2950.

- LTB-0153, test-long-window-regression-control.R: strict built-ins do linear public-run work

## LCL-0154 (fast; maintainer)

EXP-scale and walk-forward long-window cases require an explicit local release invocation
Source: Cut 4 LDG-2950.

- LTB-0154, test-long-window-regression-control.R: release-only regression cases stay explicit

## LCL-0155 (fast; maintainer)

Durable-run preparation does not carry dead intermediates across the feature and fold boundaries
Source: Cut 5 LDG-2951.

- LTB-0155, test-durable-run-preparation-memory.R: durable preparation releases each dead copy at its boundary

## LCL-0157 (review; maintainer)

Built-in certification is resolved once per feature definition
Source: Cut 5 LDG-2952.

- LTB-0157, test-strict-dispatch-hoist.R: strict dispatch resolves once per definition

## LCL-0158 (fast; maintainer)

Corporate-action terminal policy schema 2 is closed and identity-complete
Source: Cut 6 LDG-2953.

- LTB-0158, test-terminal-policy-identity.R: terminal policy schema 2 is closed and identity-complete

## LCL-0159 (fast; maintainer)

Valuation exhaustion choice is versioned and enters run and experiment identity
Source: Cut 6 LDG-2954.

- LTB-0159, test-terminal-policy-identity.R: valuation exhaustion is versioned and identity-complete

## LCL-0161 (fast; maintainer)

Policy help separates evidence from modeled choices
Source: Cut 6 LDG-2953, LDG-2954.

- LTB-0161, test-terminal-policy-identity.R: policy help separates evidence from modeled choices

## LCL-0162 (review; maintainer)

Every ordinary terminal choice disposes once at its declared price before the strategy decision
Source: Cut 6 LDG-2955; terminal-outcomes synthesis section 7 case 2.

- LTB-0162, test-terminal-outcomes.R: modeled terminal choices dispose once before the strategy decision

## LCL-0163 (fast; maintainer)

Supported settlement evidence pre-empts a modeled lifetime terminal
Source: Cut 6 LDG-2955; terminal-outcomes synthesis section 7 case 1.

- LTB-0163, test-terminal-outcomes.R: supported settlement evidence pre-empts a modeled terminal

## LCL-0164 (fast; maintainer)

Unsupported and unpriceable terminals stop typed, and a known-inactive holding never keeps freezing
Source: Cut 6 LDG-2955, LDG-2961; terminal-outcomes synthesis section 7 case 3.

- LTB-0164, test-terminal-outcomes.R: unsupported and unpriceable terminals stop typed

## LCL-0165 (fast; maintainer)

An exhausted mark freezes without inventing transactions
Source: Cut 6 LDG-2956; terminal-outcomes synthesis section 7 case 4.

- LTB-0165, test-terminal-outcomes.R: an exhausted mark freezes without inventing transactions

## LCL-0166 (review; maintainer)

Frozen holdings enter and leave independently and resume deterministically
Source: Cut 6 LDG-2956, LDG-2958.

- LTB-0166, test-terminal-outcomes.R: frozen holdings move independently and resume deterministically

## LCL-0167 (review; maintainer)

Frozen holdings are visible, restricted, preserved and reserved by strategy helpers
Source: Cut 6 LDG-2957; terminal-outcomes synthesis section 7 case 5.

- LTB-0167, test-terminal-outcomes.R: frozen holdings are preserved and reserved by strategy helpers

## LCL-0168 (review; maintainer)

A terminal reached while frozen resolves the declared frozen fallback, with evidence still first
Source: Cut 6 LDG-2958; terminal-outcomes synthesis section 7 case 6.

- LTB-0168, test-terminal-outcomes.R: a terminal reached while frozen resolves its declared fallback

## LCL-0169 (review; maintainer)

Memory, durable reopen and resume agree across freeze, frozen terminal and resumed exit
Source: Cut 6 LDG-2958; terminal-outcomes synthesis section 7 case 7 (events, equity and diagnostics).

- LTB-0169, test-terminal-outcomes.R: memory, durable reopen and resume agree across freeze and terminal

## LCL-0170 (fast; maintainer)

Exact labels, the default entry and haircut arithmetic price one terminal pulse
Source: Cut 6 LDG-2955.

- LTB-0170, test-terminal-outcomes.R: exact labels, the default entry and haircut arithmetic price one pulse

## LCL-0171 (review; maintainer)

A failure before the terminal append commits nothing
Source: Cut 6 LDG-2955, LDG-2958.

- LTB-0171, test-terminal-outcomes.R: a failure before the terminal append commits nothing

## LCL-0172 (fast; maintainer)

Terminal outcomes reconcile to DISPOSITION events and name their assumption before metrics
Source: Cut 6 LDG-2959; terminal-outcomes synthesis section 4.

- LTB-0172, test-terminal-reporting.R: terminal outcomes reconcile to events and name their assumption

## LCL-0173 (fast; maintainer)

Valuation evidence matches a pulse-level oracle and the frozen-worthless bound leaves metrics unchanged
Source: Cut 6 LDG-2959; terminal-outcomes synthesis section 4.

- LTB-0173, test-terminal-reporting.R: valuation evidence matches a pulse-level oracle

## LCL-0174 (review; maintainer)

Warnings have no materiality threshold and stay off clean, refused, evidence-only and dense runs
Source: Cut 6 LDG-2959.

- LTB-0174, test-terminal-reporting.R: warnings have no materiality threshold and stay off clean runs

## LCL-0175 (review; maintainer)

Terminal and valuation reporting is identical from memory, durable reopen and interrupted resume
Source: Cut 6 LDG-2959; terminal-outcomes synthesis section 7 case 7 (summary fields).

- LTB-0175, test-terminal-reporting.R: reporting is identical from memory, reopen and resume

## LCL-0176 (review; maintainer)

A mixed sweep shows exact counts, reasons, affected IDs and valuation flags on every sweep surface
Source: Cut 6 LDG-2960; terminal-outcomes synthesis section 7 case 8 (sweep surfaces).

- LTB-0176, test-promotion-selection-status.R: a mixed sweep shows counts, reasons and flags on every sweep surface (reference; contract-promotion-selection-status)

## LCL-0177 (review; maintainer)

Attempted and incomplete candidates never enter effective-trial or DSR inputs
Source: Cut 6 LDG-2960; terminal-outcomes synthesis section 7 case 8 (validation math).

- LTB-0177, test-promotion-selection-status.R: attempted and incomplete candidates never enter validation math (reference; contract-promotion-selection-status)

## LCL-0178 (review; maintainer)

Run lists and run comparison disclose incomplete runs and carry valuation flags
Source: Cut 6 LDG-2960; terminal-outcomes synthesis section 7 case 8 (run surfaces).

- LTB-0178, test-promotion-selection-status.R: run lists and comparison disclose incomplete runs and carry flags (reference; contract-promotion-selection-status)

## LCL-0179 (review; maintainer)

Walk-forward scores and print carry counts, reasons and flags
Source: Cut 6 LDG-2960; terminal-outcomes synthesis section 7 case 8 (walk-forward).

- LTB-0179, test-promotion-selection-status.R: walk-forward scores and print carry counts, reasons and flags (reference; contract-promotion-selection-status)

## LCL-0181 (fast; maintainer)

The Sharadar carried-bar boundary is pinned and frozen equity is never called exact
Source: Cut 6 LDG-2961; terminal-outcomes synthesis sections 2, 4 and 6; v0.2.2 release definition of done item 9.

- LTB-0181, test-release-claim-boundary.R: the Sharadar boundary is pinned and frozen equity is never called exact

## LCL-0182 (fast; maintainer)

The vendor-neutral terminal release fixture is release-only and its record crosses every promised case
Source: Cut 6 LDG-2961; terminal-outcomes synthesis section 7.

- LTB-0182, test-long-window-regression-control.R: the terminal release fixture stays release-only and recorded

## LCL-0183 (fast; maintainer)

Every singular strategy read resolves active aliases before concrete feature IDs
Source: Cut 7 LDG-2962; feature-map read-surface synthesis D1, D2 and D5.

- LTB-0183, test-feature-map-read-surface.R: singular reads share active-alias resolution

## LCL-0184 (review; maintainer)

Run, pulse-snapshot and sweep lifecycles use the same candidate-local singular resolver
Source: Cut 7 LDG-2962; feature-map read-surface synthesis D1 and D8.

- LTB-0184, test-feature-map-read-surface.R: public execution and pulse inspection agree on aliases

## LCL-0185 (fast; maintainer)

Explicit maps cannot redefine active aliases or registered feature IDs
Source: Cut 7 LDG-2963; feature-map read-surface synthesis D3 and D4.

- LTB-0185, test-feature-map-read-surface.R: explicit maps cannot redefine known names

## LCL-0186 (fast; maintainer)

Feature-contract inspection resolves concrete parameters through the execution resolver
Source: Cut 7 LDG-2964; feature-map read-surface synthesis D6.

- LTB-0186, test-feature-inspection.R: feature params resolve inspection like execution

## LCL-0187 (review; maintainer)

Contracts, public help, demo and four articles teach one singular feature-name rule
Source: Cut 7 LDG-2965; feature-map read-surface synthesis Sections 3 and 4.

- LTB-0187, test-documentation-contracts.R: feature-map read teaching matches the accepted contract

## LCL-0188 (fast; maintainer)

A pulse's fill block write and flush are constant-allocation inside their prepared capacity
Source: Cut 8 LDG-2966; v0.2.2 antipattern audit F1.

- LTB-0188, test-ledger-writer.R: pulse staging writes do not copy with capacity

## LCL-0189 (review; maintainer)

Availability folds prepare hashed feature lookup tables once per run or sweep candidate
Source: Cut 8 LDG-2967; v0.2.2 antipattern audit F2.

- LTB-0189, test-feature-accessor-scaling.R: availability folds prepare hashed feature lookups once

## LCL-0190 (review; maintainer)

Run-list and comparison frozen exposure uses constant grouped store reads
Source: Cut 8 LDG-2967; v0.2.2 antipattern audit F3.

- LTB-0190, test-promotion-selection-status.R: frozen flags use a constant number of grouped store reads (reference; contract-promotion-selection-status)

## LCL-0191 (review; maintainer)

Availability feature reads enforce the changing decision axis
Source: Cut 8 LDG-2967 close-review correction.

- LTB-0191, test-feature-accessor-scaling.R: availability feature reads enforce the current decision axis

## LCL-0192 (review; maintainer)

Dated and windowed entry points evaluate, execute and record results from the declared scoring start
Source: Cut 9 LDG-2969.

- LTB-0192, test-scoring-boundary.R: run, backtest, sweep, promotion and walk-forward share the scoring start

## LCL-0193 (review; maintainer)

A dated availability sweep aligns execution opportunities and stale valuation with a durable run
Source: Cut 9 LDG-2969.

- LTB-0193, test-scoring-boundary.R: a dated availability sweep executes and values like a run

## LCL-0194 (fast; maintainer)

A distinct execution start is refused rather than recorded
Source: Cut 9 LDG-2969.

- LTB-0194, test-scoring-boundary.R: a distinct execution start refuses before execution

## LCL-0195 (review; maintainer)

Run and sweep agree on scoring-boundary edges, and a sweep reports the pulses it scored
Source: Cut 9 LDG-2969 close-review correction.

- LTB-0195, test-scoring-boundary.R: run and sweep agree on boundary edges and keep the scored range on reopen

## LCL-0196 (review; maintainer)

Availability entry points carry fixed-window feature state from the snapshot data start into every scoring window: run, sweep with and without a precomputed payload, promotion, windowed runs and sweeps, walk-forward training and experiment-derived inspection
Source: Cut 9 LDG-2971; rewritten by Cut 16 LDG-3064 and decision (16).

- LTB-0196, test-feature-start.R: availability features carry their state from the data start into every scoring window

## LCL-0197 (fast; maintainer)

History has one start: windows, fold-derived windows, the store, precomputed payloads, R source, man pages and the condition reference carry no hydration seam, and availability inspection and windowed precompute calculate features from the data start
Source: Cut 9 LDG-2971; replaced by Cut 16 LDG-3064 under historical projection synthesis v12 Section 2.

- LTB-0197, test-feature-start.R: history has one start and no hydration seam remains

## LCL-0198 (fast; maintainer)

An early exit after run registration records FAILED, keeps the condition and leaves normal endings alone
Source: Cut 10 LDG-2975.

- LTB-0198, test-run-continuity.R: an early exit after registration records FAILED and still propagates

## LCL-0199 (fast; maintainer)

An availability-aware rebalance skips and records an unpriced eligible member, caps priced members only when held skipped exposure requires it, and fails closed only without a mark
Source: Cut 10 LDG-2973.

- LTB-0199, test-run-continuity.R: an unpriced eligible member is skipped, capped and recorded, not fatal

## LCL-0200 (fast; maintainer)

Walk-forward fold-selection record: previous-fold metrics, none folds in selected rows, identity of the fail policy and the current selection-source constraint
Source: Cut 10 LDG-2974.

- LTB-0200, test-run-continuity.R: the walk-forward no-selection policy and current record

## LCL-0201 (review; maintainer)

A walk-forward fold without a selectable candidate reuses the previous training selection or runs no test window, and fail keeps the refusal
Source: Cut 10 LDG-2974.

- LTB-0201, test-run-continuity.R: walk-forward reuses the previous selection or runs no test window

## LCL-0202 (review; maintainer)

An interrupt inside the durable fold transaction is re-raised after rollback, a nonterminal rerun replaces the attempt from pulse one, and terminal evidence is validated before replacement
Source: Cut 10 LDG-2975, close-review correction.

- LTB-0202, test-run-continuity.R: a mid-loop interrupt restarts cleanly and an INCOMPLETE row is never rewritten

## LCL-0203 (review; maintainer)

ledgr_state_reconstruct() rebuilds a completed or stopped availability-aware run whose members miss bars, matching its stored equity at every pulse
Source: Cut 11 LDG-2978.

- LTB-0203, test-run-continuity-ii.R: reconstruction rebuilds gap-bearing availability runs exactly

## LCL-0204 (fast; maintainer)

the carry-window checker refuses test windows that are not ordered and contiguous, with separate classes for gaps and for overlap or reverse order, and leaves contiguous windows alone
Source: Cut 11 LDG-2979.

- LTB-0204, test-run-continuity-ii.R: the carry-window checker distinguishes gaps, overlaps and contiguous windows

## LCL-0205 (review; maintainer)

Rerunning an interrupted walk-forward restarts its unfinished test run and reproduces the uninterrupted session; finished test runs are reopened, not re-executed
Source: Cut 11 LDG-2980.

- LTB-0205, test-run-continuity-ii.R: an interrupted walk-forward restarts its test run on rerun

## LCL-0206 (fast; maintainer)

Window and precompute boundaries on the first or last sealed date resolve to that session; dates outside the range refuse and name it
Source: Cut 11 LDG-2991.

- LTB-0206, test-run-continuity-ii.R: a boundary on the first or last sealed date resolves to that session

## LCL-0207 (review; maintainer)

A restarted row posts its configured opening positions exactly once after replacing an empty CREATED, RUNNING or FAILED attempt
Source: Cut 11 Workstream 21 close-review correction.

- LTB-0207, test-run-continuity-ii.R: an empty unfinished row restarts with its opening positions

## LCL-0208 (review; maintainer)

flat_test_state keeps running gapped, overlapping and reverse-ordered fold lists
Source: Cut 11 Workstream 21, maintainer Type 2 decision 2026-10-09.

- LTB-0208, test-run-continuity-ii.R: flat_test_state still runs gapped, overlapping and reverse-ordered folds

## LCL-0209 (fast; maintainer)

The availability results plane reads positions from one ledger replay and equals replaying the ledger up to each recorded time
Source: Cut 11 LDG-2983 (finding F1).

- LTB-0209, test-research-cycle-scale.R: the positions timeline equals replaying the ledger up to each time

## LCL-0210 (fast; maintainer)

Fill recording-pulse resolution uses typed fill times and the configured session axis without reading execution diagnostics, returns the unique execution session close, and leaves missing or ambiguous associations unavailable
Source: Cut 11 LDG-2984 (finding F2); v0.2.3 Cut 11 LDG-3207.

- LTB-0210, test-research-cycle-scale.R: fill recording pulses use only the configured session axis

## LCL-0211 (fast; maintainer)

A memory sweep keeps only the diagnostic rows its candidate row reads and numbers them as if all rows were kept
Source: Cut 11 LDG-2985 (finding F4).

- LTB-0211, test-research-cycle-scale.R: a memory sweep keeps only the diagnostic rows its candidate row reads

## LCL-0213 (fast; maintainer)

Numeric pair keys keep pasted-key duplicate behavior, including NA text and fall-back timestamps
Source: Cut 11 LDG-2989 (finding F10); Cut 15 LDG-3050 retires the F6 persisted-feature half.

- LTB-0213, test-research-cycle-scale.R: pair keys keep the original duplicates and order

## LCL-0215 (fast; maintainer)

A complete typed replacement changed through in-place list mutation is persisted with its current value
Source: Cut 11 LDG-2986, WS22 Codex close review F1; Cut 7 LDG-3185.

- LTB-0215, test-research-cycle-scale.R: typed strategy state changed in place is persisted exactly

## LCL-0216 (fast; maintainer)

The dense results plane reads positions from one ledger replay, never per time, and equals replaying each ledger prefix independently
Source: Cut 11 LDG-2983, WS22 Codex close review F2.

- LTB-0216, test-research-cycle-scale.R: the dense results plane replays the ledger once, not per time

## LCL-0217 (fast; maintainer)

A resumed corporate-action plan and the composition report bind each past entitlement to the position after every event at or before the pulse before the entitlement pulse (the opening positions on the first pulse; nothing before the first pulse or after the last pulse processed, which for an INCOMPLETE run is its stop pulse), as the fresh fold does
Source: Cut 12 LDG-2993, audit S2-001.

- LTB-0217, test-corporate-action-cash.R: a resumed plan binds past entitlements like the fresh fold
- LTB-0220, test-corporate-action-composition.R: composition binds each fact at the fold's boundary

## LCL-0218 (fast; maintainer)

An availability run whose invocation values no pulse finalizes through its equity prefix: a first-pulse stop stores no equity rows and opens, prints and reruns (the interrupted-and-resumed permutations are LCL-0243, review)
Source: Cut 12 LDG-2994, audit S2-002.

- LTB-0218, test-pit-consistency.R: a run that values no pulse keeps its prefix, opens and reruns

## LCL-0219 (fast; maintainer)

Reconstruction of an INCOMPLETE availability run whose last fill executed after its last fully valued pulse succeeds and equals the stored equity; the later fill stays outside the rebuilt state
Source: Cut 12 LDG-2995, audit S2-008.

- LTB-0219, test-pit-consistency.R: an INCOMPLETE run with a fill after its achieved end reconstructs

## LCL-0220 (fast; maintainer)

No zero or negative open, high, low or close (after rounding to 8 digits) is stored: a fact-bearing ingest reports ohlc_non_positive and refuses or quarantines the row, the seal check refuses one written by any other path, and zero volume with positive prices seals and fills
Source: Cut 12 LDG-2999, audit S2-010, cut decision 2.

- LTB-0221, test-pit-consistency.R: ingest refuses non-positive prices and keeps zero volume
- LTB-0222, test-snapshots-seal.R: seal refuses non-positive prices written by any path

## LCL-0221 (fast; maintainer)

ledgr_facts_sessions() refuses an open session whose open or close instant falls off its session_date in the venue zone, and two open sessions sharing an open or close instant, each with its own class
Source: Cut 12 LDG-3000, audit M2.

- LTB-0223, test-pit-consistency.R: session instants must fall on their date and stay distinct

## LCL-0222 (fast; maintainer)

An availability-aware run, sweep and walk-forward refuse with ledgr_sessions_incomplete when the declared calendar ends before the last sealed bar of the request; a run refuses when the calendar starts after the first; on New York bars starting a day before the calendar the full run and a bare window over the uncovered day refuse; a covered window runs (the variants on further entry points and calendars are LCL-0238, review)
Source: Cut 12 LDG-2998, audit S2-005.

- LTB-0224, test-pit-consistency.R: a calendar that does not cover the requested range refuses

## LCL-0223 (fast; maintainer)

A declared split_adjusted basis appears in ledgr_experiment_plan(), the corporate-action summary and print() of the result; a dense snapshot without a basis runs unchanged (the LDG-3012 refusal of an undeclared basis was superseded by LDG-3013, see LCL-0230)
Source: Cut 12 LDG-3012, audit Stage 3 G-009, cut decision 8.

- LTB-0225, test-pit-consistency.R: availability-aware experiments disclose their price basis

## LCL-0224 (fast; maintainer)

A valid bar on no declared open-session close is sealed, never a pulse of an availability-aware run, recorded in the quarantine table under off_session_bar with disposition sealed_not_a_pulse, counted by ledgr_snapshot_info() (0 when absent) and reported by summary() of an availability-aware run; the record is outside the hash and the quarantine acknowledgement, and its rows are serialized in one NDJSON write that keeps latin1 and infinite values (end-to-end quarantine and latin1/Inf snapshots are LCL-0245, review)
Source: Cut 12 LDG-3011, audit Stage 3 G-008, cut decision 10.

- LTB-0226, test-pit-consistency.R: an off-session bar is sealed, recorded and reported, never a pulse

## LCL-0225 (fast; maintainer)

A held complete corporate-action fact ledgr does not model (an unknown subtype, or an acquisition in a dense run or dense sweep) is counted in unsupported_facts with fidelity unsupported under the research preset and refused under the strict preset; an unheld one is not reported
Source: Cut 12 LDG-2996, audit S2-003 D1 and M1, cut decision 5.

- LTB-0227, test-pit-consistency.R: a held corporate action ledgr does not model is reported or refused

## LCL-0226 (fast; maintainer)

A corporate-action cash or quantity settlement refused by policy ends an availability run INCOMPLETE with its accepted prefix, the exact reason token, a stopped diagnostic and fidelity unsupported; the run opens and reruns unchanged; a dense run still raises the classed refusal
Source: Cut 12 LDG-2997, audit S2-009, cut decision 1.

- LTB-0228, test-pit-consistency.R: a declared corporate-action refusal stops the run typed
- LTB-0227, test-pit-consistency.R: a held corporate action ledgr does not model is reported or refused

## LCL-0227 (fast; maintainer)

ledgr_select_top() breaks ties by instrument ID in C-locale (radix) order under any session collation
Source: Cut 12 LDG-3002, audit S2-013.

- LTB-0229, test-pit-consistency.R: top-n ties break in C-locale order under any collation

## LCL-0228 (fast; maintainer)

ledgr_compute_metrics() withholds annualized return, volatility and Sharpe ratio for a run whose achieved window is shorter than requested, as summary() does, and keeps them for complete performance
Source: Cut 12 LDG-3003, audit S2-014, cut decision 3.

- LTB-0230, test-pit-consistency.R: ledgr_compute_metrics() withholds annualized figures for incomplete performance

## LCL-0230 (fast; maintainer)

An availability-aware experiment on a snapshot without a declared price basis runs on the split-adjusted share-unit model; the plan, the experiment print, the corporate-action summary and print() of the result label split_adjusted as an assumed default, a declared basis is labeled declared, and identity keeps the undeclared basis
Source: Cut 12 LDG-3013, amended cut decision 8.

- LTB-0232, test-pit-consistency.R: an undeclared price basis runs as a disclosed split_adjusted default

## LCL-0231 (fast; maintainer)

ledgr_valuation_stale() defaults to max_sessions = 5; an availability-aware experiment without a valuation policy runs under ledgr_valuation_stale() with the same config identity as declaring it; the plan, the valuation summary, summary() and print() mark a horizon of 5 as the default (a declared horizon and the dense default are LCL-0244, review)
Source: Cut 12 LDG-3014.

- LTB-0233, test-pit-consistency.R: availability-aware experiments default to a disclosed 5-session horizon

## LCL-0232 (fast; maintainer)

Results of an availability-aware run name the universe kind (membership rule or fixed basket, noting membership facts a fixed basket does not apply) and the applied assumption-backed fact families in ledgr_valuation_summary(), print() and summary(); an evidenced run shows no assumption label (two universes of different knowledge in one snapshot are LCL-0241, review)
Source: Cut 12 LDG-3010, audit Stage 3 G-007, cut decision 9.

- LTB-0234, test-pit-consistency.R: results name the universe kind and the assumption-backed fact families

## LCL-0233 (fast; maintainer)

ledgr_promote() records the candidate's and the promoting run's identities, warns with ledgr_promote_identity_mismatch naming the differing identity for a strategy and a feature-set variant, stays silent for the same experiment, and refuses a non-current promotion record (the universe, valuation, corporate-action and opening variants are LCL-0240, review)
Source: Cut 12 LDG-3005, audit S2-006, cut decision 4.

- LTB-0235, test-pit-consistency.R: promotion records both identities and warns on a mismatch

## LCL-0234 (fast; maintainer)

Run identity requires the current identity_rule_version (6 after Cut 28), causal-history identity and the sealed snapshot hash: identical content under two snapshot IDs gives equal config hashes, different content under one reused ID does not, and missing current identity fields refuse; a run records the clamped scoring start (walk-forward session identity is LCL-0242, review)
Source: Cut 12 LDG-3004, audit S2-015 and S2-016, cut decision 7.

- LTB-0236, test-pit-consistency.R: run and session identity bind snapshot content under identity rule 6
- LTB-0264, test-current-only-records.R: stored record readers are current-only

## LCL-0235 (review; maintainer)

tools/check-test-gate.R --records accepts one run within the ordinary fast bound or three runs judged by their median, refuses two runs or a single over-bound run as incomplete, and fails a three-run set whose median exceeds the bound
Source: Cut 12 LDG-3009, held item 4.

- LTB-0237, test-test-control-plane.R: check-test-gate accepts the documented record set and refuses an incomplete one

## LCL-0236 (fast; maintainer)

The dense reconstruction close map is built in one indexed pass as an instrument x pulse matrix whatever the bar order, and keeps the per-pulse checks in their original order: a wrong bar count, a missing instrument, then a non-finite close, reported at the first failing pulse
Source: Cut 12 LDG-3006, held item 1.

- LTB-0238, test-derived-state.R: the dense close map is one indexed pass with per-pulse checks in order

## LCL-0237 (fast; maintainer)

A proven-empty store receives the exact current schema and both format markers without entering any legacy builder, migration or generated-template helper
Source: Cut 12 LDG-3016.

- LTB-0239, test-schema.R: current creation bypasses every legacy helper

## LCL-0257 (review; maintainer)

The current store format is identified by exactly twenty scalar format bindings serialized in radix key order without changing canonical_json().
Source: Cut 14 LDG-3025.

- LTB-0259, test-store-gate-contracts.R: store-format bindings and JSON are exact

## LCL-0258 (fast; maintainer)

Every non-current store marker combination refuses with one classed condition and version classification precedes fingerprint inspection.
Source: Cut 14 LDG-3025.

- LTB-0260, test-store-gate-contracts.R: store gate classifies every marker failure

## LCL-0259 (review; maintainer)

Only a proven-empty store is created, with the exact current catalogue and both markers committed last in one transaction.
Source: Cut 14 LDG-3025.

- LTB-0261, test-store-gate-contracts.R: store creation is empty-only and transactional

## LCL-0260 (fast; maintainer)

Every package-owned persistent-store path, held or cached connection, caller-supplied public connection and ATTACH route reaches the current-store gate, and no compatibility helper remains.
Source: Cut 14 LDG-3026.

- LTB-0262, test-store-gate-contracts.R: every persistent store route reaches one gate

## LCL-0261 (review; maintainer)

Public and saved-sweep validation compare every current-store table, ordered column, type, nullability, default, constraint and index with the one current schema catalogue, while ignoring objects in temporary or attached catalogs; the successful-validation signature covers the same dimensions.
Source: Cut 14 LDG-3027.

- LTB-0263, test-schema-current.R: strict validation uses the complete current catalogue

## LCL-0262 (fast; maintainer)

Stored execution records admit only the current identity, policy, sweep, retention, provenance, timing and snapshot-hash rules: validation and resume require the current integer identity rule (6 after Cut 28), causal-history identity and data.snapshot_hash, reopen requires explicit risk and corporate-action identities, missing telemetry is typed and flagged, and missing strategy provenance has its own refusal
Source: Cut 14 LDG-3028; pre-CRAN legacy-removal synthesis.

- LTB-0264, test-current-only-records.R: stored record readers are current-only

## LCL-0263 (fast; maintainer)

Removed fill_model and as_tibble(type =) calls are ordinary unsupported calls, retention accepts only its current schema, metrics require an explicit kernel, and the three compatibility conditions no longer exist
Source: Cut 14 LDG-3029; pre-CRAN legacy-removal synthesis.

- LTB-0265, test-current-only-records.R: removed public call forms have no compatibility path

## LCL-0264 (review; maintainer)

Canonical identity JSON and config hashes are byte-identical across process locales.
Source: Cut 14 LDG-3036; maintainer follow-up of 2026-10-14.

- LTB-0266, test-identity-locale.R: identity JSON is locale-independent across processes

## LCL-0238 (review; maintainer)

A calendar starting after the first sealed bar also refuses on sweep and walk-forward and leaves a covered window running; on New York calendars an opening dated on or before the first session runs with run and sweep agreeing, and a request from the calendar's first civil day runs when bars start a day earlier
Source: Cut 12 LDG-2998, audit S2-005; split by LDG-3015.

- LTB-0240, test-pit-consistency.R: calendar coverage holds on every entry point and on New York calendars

## LCL-0239 (review; maintainer)

Feature-contract checks, precompute, sweeps, the data-first wrapper, walk-forward, its readers and candidates, promotion and the pulse and indicator-dev contexts open the store once per read or committed run and leave no connection open
Source: Cut 23 LDG-2915; split by LDG-3015.

- LTB-0241, test-connection-lifecycle.R: composite and interactive calls open the store once per read or commit and leave none open

## LCL-0240 (review; maintainer)

ledgr_promote() warns naming exactly the differing identity for a universe, a valuation-policy, a corporate-action-policy and an opening variant
Source: Cut 12 LDG-3005; split by LDG-3015.

- LTB-0242, test-pit-consistency.R: promotion warns on each policy, universe and opening identity

## LCL-0241 (review; maintainer)

A membership rule rests only on its own universe: an assumed second universe in the same snapshot does not label an evidenced one, and its own rule run is labeled
Source: Cut 12 LDG-3010 review F1; split by LDG-3015.

- LTB-0243, test-pit-consistency.R: a membership rule rests only on its own universe's assumptions

## LCL-0242 (review; maintainer)

A walk-forward session records the current identity rule (6 after Cut 28) in its meta and rerunning identical arguments reuses the same current session
Source: Cut 12 LDG-3004; split by LDG-3015.

- LTB-0244, test-pit-consistency.R: walk-forward sessions use current content identity

## LCL-0243 (review; maintainer)

A run interrupted before the pulse that stops it, and one interrupted at its last pulse, restart to the equity, completion, ledger and diagnostics of the uninterrupted run
Source: Cut 12 LDG-2994, audit S2-002; split by LDG-3015.

- LTB-0245, test-pit-consistency.R: interrupted availability runs restart to what the uninterrupted run stores

## LCL-0244 (review; maintainer)

A declared horizon other than 5 carries no default marker on summary() or print(), and a snapshot without availability facts stays dense with no valuation policy in its config
Source: Cut 12 LDG-3014; split by LDG-3015.

- LTB-0246, test-pit-consistency.R: a declared horizon carries no default marker and the default never activates availability

## LCL-0245 (review; maintainer)

Under quarantine an off-session record sits beside a quarantined row and the acknowledgement counts only the quarantined one; sealed records keep latin1 text as UTF-8 and infinite extra values as strings, both as canonical JSON
Source: Cut 12 LDG-3011; split by LDG-3015.

- LTB-0247, test-pit-consistency.R: off-session records sit beside quarantine and keep latin1 and infinite values

## LCL-0246 (fast; maintainer)

ledgr_snapshot_availability_read() finds the existing availability tables with one catalogue query per call and returns the same frames as per-table reads, including empty frames for missing tables
Source: Cut 12 LDG-3017.

- LTB-0248, test-fact-family-scaling.R: availability tables are found with one catalogue read per call

## LCL-0247 (review; maintainer)

The production rule-4 encoder reproduces the accepted conformance corpus across insertion order, fetch sizes, threads, block boundaries, Unicode, timestamps, numeric edges, populated Sydney and New York civil-time facts, ignored quarantine columns, mutations and hostile order
Source: Cut 13 LDG-3019; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0249, test-snapshot-hash-rule4.R: production rule 4 matches the registered corpus

## LCL-0248 (review; maintainer)

Every content-reading surface refuses a current-store snapshot whose row carries a missing, old or unknown hash rule instead of executing or rebuilding it
Source: Cut 13 LDG-3019; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0250, test-snapshot-hash-deduplication.R: every content reader refuses a non-current hash rule

## LCL-0249 (review; maintainer)

Rule-4 retrieval retains one fixed 10,000-row logical block, stays independent of diagnostic fetch size and asserts canonical source order in R
Source: Cut 13 LDG-3019; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0251, test-snapshot-hash-deduplication.R: rule-4 blocks are fixed and order checked

## LCL-0250 (fast; maintainer)

A complete current-rule proof is keyed by stable snapshot store, snapshot id, stored root and rule in one PID-bound private set; seal and a matching recomputation populate it, explicit validation recomputes, another locator reuses it, process-generation change clears it, in-memory stores never enter it, and snapshot info reports the current-process state
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0252, test-snapshot-verification-reuse.R: complete verification is PID-bound and truthful

## LCL-0251 (fast; maintainer)

A failed complete hash or status check removes every proof for the matching store and snapshot, preserves the corruption or status condition, and cannot reactivate an older stored-root proof after the marker is restored
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0253, test-snapshot-verification-reuse.R: failure removes every stale proof for a snapshot

## LCL-0252 (review; maintainer)

A fresh-process-equivalent run, INCOMPLETE run reopen, three-candidate sweep, walk-forward call, fact inspection and derived-state reconstruction each perform one complete snapshot verification, with no verification per candidate or fold; split-mode run, reconstruction and result-reader guards key only the snapshot store
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0254, test-snapshot-verification-reuse.R: outer execution and reader calls verify once

## LCL-0253 (fast; maintainer)

Every R source file that names a snapshot content table is classified as metadata-only, durable-result-only, snapshot-dependent, verifier, writer or schema plumbing; public surfaces that now reach those tables only through the common prepared substrate are owned by their route tests rather than represented as direct table readers
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0255, test-snapshot-verification-reuse.R: every snapshot-table source file is classified

## LCL-0254 (review; maintainer)

A serialized snapshot handle, experiment and result carry no reusable verification proof into a fresh worker; the worker starts cold and becomes warm only after its own complete verification
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0256, test-snapshot-verification-reuse.R: serialized research objects start cold in a fresh worker

## LCL-0255 (review; maintainer)

A sweep whose candidates resolve to exactly one feature fingerprint saves, reopens and promotes without changing candidate rows, the exact fingerprint list including classes, promotion context, provenance or retained evidence; zero- and multi-feature JSON retain their prior array bytes
Source: Cut 13 LDG-3021.

- LTB-0257, test-sweep-single-feature-persistence.R: one-feature sweeps save, reopen and promote exactly

## LCL-0256 (review; maintainer)

The independent current-schema definition exactly reproduces every normalized row of the pre-cut DuckDB catalogue before any production caller uses it
Source: Cut 14 LDG-3024.

- LTB-0258, test-schema-current.R: current schema definition matches the schema-126 catalogue

## LCL-0265 (fast; maintainer)

The source-only design-memory tree is required in a checkout and absent from every built package, while inst/design-only changes retain their CI path-filter behavior
Source: Cut 14 LDG-3037.

- LTB-0267, test-build-boundary.R: design memory stays source-only

## LCL-0266 (review; maintainer)

Seeded public runs restore the caller's global RNG exactly after success, strategy failure and cooperative interruption; seeded sweep rows are independent of ambient RNG and equal the corresponding seeded run
Source: Cut 14 LDG-3038.

- LTB-0268, test-rng.R: seeded ledgr_run preserves caller RNG

## LCL-0267 (fast; maintainer)

Every inline schema-version writer, default and validator in R is classified as ledgr-persisted or memory-only, and the one persisted inline literal is fingerprinted
Source: Cut 14 LDG-3039.

- LTB-0269, test-schema-version-literals.R: inline schema-version literals match their census

## LCL-0268 (fast; maintainer)

Every top-level private helper in R has a static or resolved string caller in R or tests after exports, S3 methods and package hooks are classified separately
Source: Cut 14 LDG-3034.

- LTB-0270, test-codebase-contracts.R: private helpers retain an executable caller

## LCL-0269 (fast; maintainer)

Every statically recoverable public rlang abort or warning class element, including wrapper and positional forms, has both a condition-reference alias and prose description, and the executable scanner equals the report census
Source: Cut 14 LDG-3034.

- LTB-0271, test-codebase-contracts.R: public condition classes remain documented

## LCL-0270 (fast; maintainer)

Every census family can represent a legitimate zero-row result without a row-bind or column-shape failure
Source: Cut 14 LDG-3034.

- LTB-0272, test-codebase-contracts.R: an empty census family remains a valid table

## LCL-0271 (review; maintainer)

The governance report scans its exact tracked population, current-cut evidence and claims input, preserves occurrence-specific baseline debt, and reports every accepted structural, lifecycle, routing and evidence-form failure class without acquiring a check mode
Source: Cut 15 LDG-3042; rfc_governance_lifecycle_v0_2_2_synthesis.md Section 6.

- LTB-0273, test-governance-report.R: governance report stays deterministic, failure-sensitive, and report-only

## LCL-0273 (review; maintainer)

In the current packet, every dated horizon Open entry is classified, every moved entry keeps an exact redirect and nonempty archived body, and archived bodies are not presented as current parking
Source: Cut 15 LDG-3046; rfc_governance_lifecycle_v0_2_2_synthesis.md Section 7.

- LTB-0275, test-governance-report.R: horizon classification drift stays report-only and mutation-sensitive

## LCL-0274 (review; maintainer)

Registered TTR catalogue rows compute once per segment with the package constructor's functions: a definition claiming a catalogue identity cannot execute replaced bodies, environments or shadowed symbols, TTR-labelled custom definitions are refuted, the outputs of one multi-output call share one TTR call per segment, and runtime and sweep share one production path and availability engine identity
Source: Cut 15 LDG-3051.

- LTB-0276, test-strict-ttr-cleanup.R: strict TTR cleanup is exact and provenance-bounded

## LCL-0275 (review; maintainer)

The real-data scale recorder writes exactly the declared families for each selected phase and lane, replaces the deleted persisted-feature reads with one callback-time momentum feature-plane hash family, and never recreates the removed features table
Source: Cut 15 LDG-3052.

- LTB-0277, test-scale-recorder-contract.R: the scale recorder has an exact schema-120 family manifest

## LCL-0277 (review; maintainer)

Each lean stage writes only the entries of its allowed-writes table over the stage_state.R read and write sets, service owners are called at their lean call sites, and each of the 13 mutation kinds is caught as a lean fixture
Source: Cut 15 LDG-3052; rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md Sections 5 and 7.

- LTB-0279, test-fold-phase-contract.R: fold phase ownership rejects structural boundary drift

## LCL-0278 (review; maintainer)

A handler failure during fold application publishes no partial durable execution or successful memory candidate in dense or availability mode
Source: Cut 15 LDG-3054; rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md Section 8.

- LTB-0280, test-risk-fold.R: handler faults preserve fold atomicity in both data modes

## LCL-0279 (review; maintainer)

A pulse traverses the lean stages P1 to P5 in order (a Cut 28 observation point), and the plan batch, fill and rejection groups lean_plan_pulse returns keep their frozen field sets; the observe, decide, apply and commit packet field sets retire as representation-only
Source: Cut 15 LDG-3052/LDG-3054 and Cut 16 LDG-3059; Workstream 38 close-review correction F5.

- LTB-0281, test-risk-fold.R: the envelope calls five typed stage packets in order

## LCL-0280 (review; maintainer)

Availability exception diagnostics retain the pre-refactor stage labels: valuation for a P2 context-build failure and accounting for a P5 state failure
Source: Cut 15 LDG-3053/LDG-3054; Workstream 38 close-review correction F2.

- LTB-0282, test-availability-economics.R: availability exception stages retain baseline labels

## LCL-0281 (review; maintainer)

The fold carrier restores a declared typed portfolio scalar across dense run resume
Source: Cut 15 LDG-3052; Workstream 38 close-review correction F3; Cut 7 LDG-3185.

- LTB-0283, test-experiment-run.R: dense runs carry a typed portfolio scalar in memory

## LCL-0282 (review; maintainer)

Date-backed facts and public history boundaries resolve through exactly one declared venue session while retaining civil-date, zone, venue and calendar evidence
Source: Cut 16 LDG-3057; historical projection synthesis v12 Sections 3-4.

- LTB-0284, test-history-foundation.R: civil fact dates retain venue resolution evidence

## LCL-0283 (review; maintainer)

Trading-status corrections validate one acyclic coverage graph and apply transitive supersession before precedence
Source: Cut 16 LDG-3057; historical projection synthesis v12 Section 4.

- LTB-0285, test-history-foundation.R: correction chains have one graph policy

## LCL-0284 (review; maintainer)

Corporate-action facts use event time as assumed knowledge, retain clockless facts as audit-only and refuse knowledge without an event clock only when knowable
Source: Cut 16 LDG-3057; historical projection synthesis v12 Section 4.

- LTB-0286, test-history-foundation.R: corporate-action clocks distinguish three cases

## LCL-0285 (review; maintainer)

The canonical history policy has independent carry stages, participates in current config identity and is never inferred from NULL at an internal boundary
Source: Cut 16 LDG-3058; historical projection synthesis v12 Sections 5-8.

- LTB-0287, test-history-foundation.R: history policy is canonical identity input
- LTB-0290, test-history-foundation.R: precomputed features bind causal history identity

## LCL-0286 (review; maintainer)

Effective and knowledge clocks remain distinct through prepared availability resolution
Source: Cut 16 LDG-3057; historical projection synthesis v12 Sections 2 and 4.

- LTB-0288, test-history-foundation.R: effective and knowledge clocks remain distinct

## LCL-0287 (review; maintainer)

Civil-time evidence uses a fixed number of vectorized field-wise timestamp and NDJSON calls, while POSIX-only bundles bypass civil re-resolution
Source: Cut 16 LDG-3057; optimization coding style.

- LTB-0289, test-history-foundation.R: civil metadata encoding is field-wise

## LCL-0288 (review; maintainer)

Availability execution has one immutable causal-history substrate with separate observation and knowledge clocks, exact winning evidence, per-instrument segment compilation for status, lifetime, terminal and interval-only membership, linear complete and incomplete membership advancement, one unsplit bars frame, path-identical observation planes and one fold history reader built at entry, with the stages reading prepared planes by index
Source: Cut 16 LDG-3059; historical projection synthesis v12 Sections 2, 4 and 8.

- LTB-0291, test-history-substrate.R: causal history substrate preserves two-clock facts
- LTB-0293, test-history-substrate.R: availability fold ownership has one history reader

## LCL-0289 (review; maintainer)

History treatment separates expectedness, raw missingness, bounded field-local input carry, output carry, calculation validity, readiness and estimator admission, and Date-valued corporate-action events resolve to an executable close distinct from open-time knowledge
Source: Cut 16 LDG-3060; historical projection synthesis v12 Sections 5 and 8.

- LTB-0292, test-history-substrate.R: history treatment is causal, bounded and disclosed

## LCL-0290 (review; maintainer)

Availability workers stage one immutable history invariant under an owner-scoped descriptor key, send only candidate-varying task payloads and stop their backend after success or worker failure
Source: Cut 16 LDG-3061; historical projection synthesis v12 Sections 2 and 9.

- LTB-0294, test-history-substrate.R: staged history identity is exact and tasks are lean

## LCL-0291 (heavy_protocol; maintainer)

Availability sweep and walk-forward workers preserve outcomes, hashes, ordering and caller RNG across one, two and three workers; each parallel fold stages its history invariant; and run, sweep and walk-forward features are calculated from the data start (LDG-3064) only to their own window end while addressing the matching columns of the shared projection
Source: Cut 16 LDG-3061; historical projection synthesis v12 Sections 2 and 9.

- LTB-0295, test-history-substrate.R: availability sweeps stage history without semantic drift
- LTB-0296, test-history-substrate.R: availability walk-forward accepts staged workers

## LCL-0292 (review; maintainer)

ledgr_history_frame() returns one fresh cutoff-exact ledgr_history result for one bar field or alias-first feature with explicit full or finite lookback, admissible, decision-axis or explicit selection, finite-observation admission, compact wide or diagnostic long layout, the LDG-3060 evidence vocabulary on long requests, used_before_window and bound empty shapes; the matrix adapter keeps time and instrument provenance; late-known facts change only later reads
Source: Cut 16 LDG-3062; historical projection synthesis v12 Sections 3, 4, 5 and 10 item 2.

- LTB-0297, test-history-frame.R: history frame, matrix and scalar reads agree with fixture arithmetic
- LTB-0298, test-history-frame.R: history results are cutoff-exact suffixes and stay immutable

## LCL-0293 (review; maintainer)

History requests record their finite-observation and included-instrument requirements, ledgr_passed_warmup() returns the recorded panel result without rescanning values, and estimation exclusion creates no target, position, fill, durable artifact or snapshot row
Source: Cut 16 LDG-3062; historical projection synthesis v12 Section 3.

- LTB-0299, test-history-frame.R: recorded readiness and estimation exclusion create no execution intent

## LCL-0294 (review; maintainer)

ledgr_run(), ledgr_sweep() with and without an explicit precompute, run and sweep windows and experiment-derived ledgr_pulse_snapshot() read one causal history at every cutoff: bar, feature, mask, treatment and exclusion planes agree, inspection equals the first pulse of a run starting at the cutoff including P1 corporate-action settlement, and the experiment alone configures inspection
Source: Cut 16 LDG-3063; historical projection synthesis v12 Sections 2, 3, 8 and 10 item 9; Cut 16 decision 10.

- LTB-0300, test-history-integration.R: run, sweep, window, precompute and inspection read one causal history

## LCL-0295 (review; maintainer)

Availability explicit precompute runs through the shared substrate and is reused only on its exact causal axis, cutoff, policy, snapshot and feature identity; stale payloads refuse before any candidate runs; repeated, earlier and reordered requests are pure; and mutated returned results change no later read, pulse or candidate
Source: Cut 16 LDG-3063; historical projection synthesis v12 Section 10 item 16.

- LTB-0301, test-history-integration.R: explicit precompute is reused only on its exact causal identity

## LCL-0296 (review; maintainer)

Experiment-derived pulse inspection runs P1 and P2 only, writes no durable row, gives the context no experiment or policy, is called by no package code besides ledgr_pulse_snapshot() and by no documented strategy body, and is refused for dense experiments while the snapshot-and-universe form keeps its dense behavior without history
Source: Cut 16 LDG-3063; historical projection synthesis v12 Section 8; Cut 16 decision 10.

- LTB-0302, test-history-integration.R: pulse inspection is external, P1/P2-only and gated to availability

## LCL-0297 (review; maintainer)

Under carry_test_state an availability walk-forward is one economic chain: each non-final test run executes its last decision at the next session open, and the next window opens from post-fill cash, positions, FIFO lots, every corporate-action row bound but settled later (cash entitlements, dispositions and quantity effects, including rows known only in a later window) and frozen holdings; the chain equals one run on fills, corporate-action postings and dispositions, refusal stops, marks, equity, availability planes and decision diagnostics, ledger reconstruction agrees, and standalone and flat windows keep the terminal rule
Source: Cut 16 LDG-3064; historical projection synthesis v12 Sections 2 and 8; Cut 16 decision 8.

- LTB-0303, test-history-continuity.R: carry_test_state windows are one economic chain equal to one run

## LCL-0298 (review; maintainer)

Runs, sweeps, explicit precompute, promotion, run and sweep windows and pulse inspection retain data-start feature and mark values while scoring from their own start; promoted availability pins the stale mark's age and source, ledger reconstruction pins the same equity value, walk-forward pins feature history, and one substrate serves a walk-forward session
Source: Cut 16 LDG-3064; historical projection synthesis v12 Section 2.

- LTB-0304, test-history-continuity.R: scoring starts retain data-start feature and mark values

## LCL-0299 (review; maintainer)

Rolling and anchored calendar-month folds anchored on 2019-12-31 derive every boundary from the anchor and clamp to month end, with no day drift and no pulse gap across twelve folds
Source: Cut 16 LDG-3064; historical projection synthesis v12 Section 8 and Section 10 item 11.

- LTB-0305, test-history-continuity.R: calendar-month folds derive every boundary from the anchor

## LCL-0301 (review; maintainer)

Indicator definitions carry exact bounded or history-dependent declarations: built-ins and registered TTR forms take package catalogue rows keyed by function, output and algorithm-changing argument; contradictions and invalid declarations refuse with classed conditions; undeclared custom and unregistered TTR forms are disclosed as history-dependent; required-field admission tests only declared fields and names each blocking field; and every catalogue row is certified on hostile fixtures
Source: Cut 16 LDG-3065; historical projection synthesis v12 Section 6.

- LTB-0307, test-indicator-history.R: indicator history declarations are exact and refuse contradictions
- LTB-0308, test-indicator-history.R: catalogue rows are certified on hostile fixtures

## LCL-0302 (review; maintainer)

Rule-4 availability-aware feature identity and the stored availability config bind history class, gap behavior, required fields, input-carry family, tolerance, requires_bars, stable_after, TTR version and algorithm arguments while display-only declaration provenance and labels do not, dense fingerprints stay unchanged, and the final rule-4 feature and config golden fixtures are pinned
Source: Cut 16 LDG-3065; historical projection synthesis v12 Section 9.

- LTB-0309, test-indicator-history.R: rule-4 feature identity binds every history declaration

## LCL-0303 (review; maintainer)

Bounded indicators use their last requires_bars expected sessions and history-dependent indicators run once per treated segment and restart after a gap, across built-in, TTR single-output, TTR multi-output, algorithm-variant and custom fn, series_fn and paired definitions, with default carry, explicit no-carry, carry expiry, required-field admission, return-family exclusion, inactive-interval prints and late-known lifetime facts
Source: Cut 16 LDG-3066; historical projection synthesis v12 Sections 4-7.

- LTB-0310, test-indicator-history-calculation.R: bounded and history-dependent indicators compute over treated segments
- LTB-0313, test-indicator-history-calculation.R: features use the lifetime mask knowable at each pulse

## LCL-0304 (review; maintainer)

Feature evidence keeps raw missingness, input carry, required-field admission and its blocking field, readiness, calculation validity, output carry with source age, exclusion reasons and carried-input share as separate, independently observable planes
Source: Cut 16 LDG-3066; historical projection synthesis v12 Sections 5, 6 and 10 group 6.

- LTB-0311, test-indicator-history-calculation.R: input carry, calculation, readiness and output carry are separate planes

## LCL-0305 (review; maintainer)

Feature values reach strategies byte-identically through a public run, a sequential sweep and a two-worker sweep, and a custom bounded mismatch refuses with the same class on each route before a candidate runs
Source: Cut 16 LDG-3066; historical projection synthesis v12 Sections 7 and 10.

- LTB-0312, test-indicator-history-calculation.R: feature bytes and failure classes match across run, sweep and workers

## LCL-0306 (review; maintainer)

A custom definition declaring input_carry = excluded never consumes a policy-carried price while its undeclared twin does; the undeclared default is disclosed; the declaration enters rule-4 feature identity but not the dense fingerprint; and declaring a family on a built-in or registered TTR row refuses before execution
Source: Cut 16 LDG-3065 and LDG-3066; Cut 16 decision (13), 2026-10-18.

- LTB-0314, test-indicator-history-calculation.R: a custom input_carry declaration excludes carried prices

## LCL-0307 (review; maintainer)

Availability-aware feature preparation refuses a definition whose value at a sampled position changes when recomputed from the history ending there, for series_fn and fn-only definitions, before any run strategy call, sweep candidate or precompute payload; fn-only bounded definitions receive exactly requires_bars rows; valid custom, built-in and series_fn definitions pass unchanged; sweep and precompute refusals write nothing and a durable run refusal is recorded FAILED with no ledger or equity row (Cut 16 decision 18)
Source: Cut 16 LDG-3067; v12 Section 6 causality and Section 10 test 8.

- LTB-0315, test-indicator-causality.R: sampled prefix invariance refuses look-ahead before side effects

## LCL-0308 (review; maintainer)

The causality checker probes one instrument per concrete definition, including built-ins and catalogue rows, at no more than four fixed deterministic positions (first, last and two interior thirds of the calculated cells with later history), so its prefix recomputations do not grow with history length or instrument count, and the probe is the instrument with the most calculated cells
Source: Cut 16 LDG-3067; v12 Section 6 (causality checks may not turn into quadratic all-prefix validation).

- LTB-0316, test-indicator-causality.R: the causality checker samples a fixed bounded set of positions

## LCL-0309 (review; maintainer)

A custom bounded definition supplying fn and series_fn is refuted at the sampled positions, exactly unless a fingerprinted nonzero tolerance is declared, naming the definition, instrument and session; a history-dependent pair is not refuted; built-ins and catalogue rows never call fn for runtime refutation
Source: Cut 16 LDG-3067; v12 Section 6 window-versus-prefix refutation.

- LTB-0317, test-indicator-causality.R: custom bounded fn/series_fn pairs are refuted at the sampled positions

## LCL-0310 (review; maintainer)

History frames on a feature report the evidence feature preparation produced: input_carried where the cell's own required input was policy-carried (never for an excluded family), output_carried with the source time and age of the carried value, calculated as admission, ready as first-valid readiness and calculation_valid as a ready finite value (close review F2 meanings); the run, sweep and explicit-precompute routes report identical planes
Source: Cut 16 LDG-3067; maintainer instruction 2026-10-18 (feature evidence fixed in WS43); v12 Section 5 separate planes.

- LTB-0318, test-indicator-causality.R: history frames report the prepared feature carry planes

## LCL-0311 (review; maintainer)

History-frame feature evidence separates every v12 feature state through the retained planes: outside_calculation, required_input_missing (also beyond the carry horizon without output carry), carried_input_excluded for return and volatility rows, not_ready for warm-up and re-warming, output_carried with source and age, and output_carry_expired; calculated is admission, ready is first-valid readiness, calculation_valid a ready finite value; a ready cell whose calculation is not finite reads calculation_non_finite (Cut 16 decision 21); the internal per-instrument reader reports the same columns cell for cell when no lifetime or terminal fact is learned after the column it changes (later-known facts follow LTB-0313: each pulse keeps the answer knowable at it); input carry is limited to the definition's own required fields
Source: WS43 close review 43 F2 and F6; v12 Sections 5-6; Cut 16 decision (4).

- LTB-0319, test-indicator-evidence.R: frame feature evidence separates every v12 feature state

## LCL-0312 (review; maintainer)

Feature input carry never crosses a terminal interval, even after a relisting, and a terminal interval ends bounded windows and segments: after every relisting, not only the first, a bounded or history-dependent definition restarts and is ready only after its rows from the relisting; the internal reader's carried-input window counts follow the same rule
Source: WS43 close review 43 F4; Cut 16 decision (20); WS41 sticky terminal barrier.

- LTB-0320, test-indicator-evidence.R: a terminal interval ends feature carry and bounded windows

## LCL-0313 (review; maintainer)

A custom indicator whose id matches a built-in pattern (sma_<n>, return_1) runs its own function in dense and availability-aware public runs and is never replaced by the built-in; the built-ins under the same ids still compute their own values; in a default session and in either call order (built-in and custom sma_3), with runs, sweeps and two-worker sweeps never writing the session indicator registry and an explicit user registration of sma_200 left unchanged by a run; two different definitions under one id in one experiment refuse; a stored fingerprint matching neither the built-in nor a resolvable indicator refuses with ledgr_run_hash_mismatch, and a reopened config without the carried indicators whose stored fingerprint differs from the registered definition refuses with ledgr_run_hash_mismatch
Source: WS43 close review 43 F3; Cut 16 decision (19).

- LTB-0321, test-indicator-dispatch.R: a custom indicator with a built-in id runs its own function in both modes

## LCL-0314 (review; maintainer)

used_before_window is TRUE when any returned feature value used history before the returned window: an output-carried value whose source precedes the window, a value computed from a carried input whose source precedes the window, a bounded window that spans a lifetime-inactive interval, and a bounded value with stable_after > requires_bars whose segment readiness began before the window; it is FALSE when every value's dependency lies inside the window
Source: WS43 re-review 1 R2; contracts.md Inspection (used_before_window).

- LTB-0322, test-indicator-evidence.R: used_before_window reports every returned value that used earlier history

## LCL-0321 (fast; maintainer)

Every execution-mode switch site in R/ (availability_active, availability$active, clock_kind, $clock_kind, the availability-active and execution-clock helpers, is.null(history_substrate) or is.null(availability_provider), and function-local aliases of them) matches the committed census record, so adding or removing a branch is visible in review
Source: Cut 16 LDG-3074; Cut 16 decision (17); macro plan Execution-core consolidation.

- LTB-0331, test-codebase-contracts.R: execution-mode branches match the committed census record

## LCL-0322 (fast; maintainer)

The history substrate holds no diagonal expected, halted, missing-bar or inactive-print plane, no gap_type or is_synthetic bar plane, no unread families, universe_rule or valuation_policy field and one session calendar, and stores no membership or trading-status segments (only their per-instrument counts) and none of the five compilers that built them (Cut 16 decision 22); the fold keeps no per-pulse bar packet: it reads the prepared bar planes by index and feeds the flat current-pulse columns without a frame; the provider has no bar-history closure; candidate tasks and the staged invariant carry no precomputed_features object; readers that need only the session calendar compile no provider
Source: Cut 16 LDG-3075; Cut 16 decision (17); history_representation_map.md Section 3.

- LTB-0332, test-history-substrate.R: removed history representations stay removed

## LCL-0323 (fast; maintainer)

The 48-row indicator history catalogue is built at most once per R session; built-in and TTR constructors look their row up by source, family, output and variant in the cached catalogue, and an ambiguous or unknown key has no row
Source: Cut 16 LDG-3077; Workstream 43 acceptance route (2026-10-19).

- LTB-0333, test-indicator-history.R: the indicator history catalogue is built once per session

## LCL-0324 (review; maintainer)

The fact compilers that remain under every LDG-3075 segment option agree with their canonical resolvers on random families: the per-instrument (L-2) and sparse (L-3) two-clock lifetime compilers and the terminal compiler (T-1) against ledgr_history_lifetime_resolve_applicable() at every observation and at cutoffs on, between and after sessions; the provider plan's diagonal lifetime state, terminal label and winner (L-4) and status (S-3) against the canonical lifetime and status rules; and the prepared membership cursor (M-2) against ledgr_membership_resolve_prepared() for complete, incomplete and lagged headers mixed with interval rows, read forward, backward and shuffled
Source: Cut 16 LDG-3076; history_representation_map.md Section 2 (fast-path rule).

- LTB-0334, test-history-substrate.R: surviving fact compilers match the canonical resolvers on random families

## LCL-0325 (review; maintainer)

Membership and trading-status segment counts derived without stored segments equal, per instrument, the fact counts, segment counts, ratios and limits the BASE b9d098c8 compilers stored, for complete, incomplete, mixed, interval-only and lagged membership families and for one-fact and multi-fact status families; a declared segment_limit breach refuses with the same condition class, message and fields; a whole substrate refuses with the same first family and instrument; and literal one-fact and multi-fact status families pin their counts and default limits max(4 * facts, 16). Same-clock membership is compared with the canonical resolver by LTB-0337 under Cut 16 decision (24).
Source: Cut 16 decision (22); LDG-3075; LDG-3076.

- LTB-0335, test-history-substrate.R: counted membership and status segments refuse exactly as the stored compilers did

## LCL-0326 (review; maintainer)

A snapshot whose membership, trading-status or lifetime facts include one with no knowledge time is refused with ledgr_fact_knowledge_missing (naming the family) by ledgr_run, ledgr_sweep, ledgr_precompute_features, ledgr_walk_forward and experiment-derived ledgr_pulse_snapshot, and no run, ledger event, sweep or walk-forward session row is written
Source: Cut 16 decision (23); WS46 close review F1.

- LTB-0336, test-history-substrate.R: facts without a knowledge time are refused before any side effect

## LCL-0327 (review; maintainer)

Membership segment counts equal the canonical two-clock count for every shape, including same-clock families whose facts take effect between the same two sessions; a literal family the removed same-clock counter undercounted (3 and 2) counts 4 and 3 and is refused at limit 3 with a literal message; a literal tie family (a complete and an incomplete set with identical clocks between two sessions) counts 2 per instrument and runs at limit 2; a literal family of four complete sets sharing one knowledge time counts 4 per instrument, runs at limit 4 and is refused at limit 3
Source: Cut 16 decision (24); WS46 close review F3.

- LTB-0337, test-history-substrate.R: every membership shape is counted canonically

## LCL-0341 (review; maintainer)

Trading-status correction lineage gives exactly the literal supersession ancestry on randomized forests, refuses every closed chain, returns the trivial numbering without supersession, and is built once per family: once for a corrected family at construction or at civil resolution, never for a family without supersession
Source: Cut 16 LDG-3073 (WS45 item 1); Cut 16 antipattern review finding 11.

- LTB-0351, test-fact-pipeline-followups.R: correction lineage is built once per family and read by index

## LCL-0342 (review; maintainer)

With supersession present, the tied-source conflict validator refuses exactly when two rows of one instrument, source and precedence assert different statuses over overlapping half-open intervals without either superseding the other
Source: Cut 16 LDG-3073 (WS45 item 1); optimization coding style shape 6.

- LTB-0352, test-fact-pipeline-followups.R: tied-source conflicts with corrections equal a pairwise ancestry oracle

## LCL-0343 (review; maintainer)

Civil resolution formats each declared session instant once and writes each session's venue, calendar, zone and instant evidence once, so no timestamp format or evidence write grows with fact rows, and the stored evidence bytes are unchanged
Source: Cut 16 LDG-3073 (WS45 item 2); Cut 16 antipattern review finding 12.

- LTB-0353, test-fact-pipeline-followups.R: civil resolution formats and encodes each session once

## LCL-0344 (review; maintainer)

A fact family edited after construction is refused identically whether or not the bundle holds civil evidence: an edited exact family is refused by bundle validation with or without a civil family beside it, an edited family awaiting civil resolution is refused when bundled, and an edited sessions family is refused before a Date family resolves against it (close review 45 F2)
Source: Cut 16 LDG-3073 (WS45 item 3); Cut 16 antipattern review finding 13.

- LTB-0354, test-fact-pipeline-followups.R: an edited family is refused whatever else the bundle holds

## LCL-0345 (review; maintainer)

Mixed Date and POSIXct clocks are validated on resolved instants: a Date entitlement whose session close follows a same-day POSIXct effective time refuses (the former false accept), a POSIXct entitlement before a same-day Date effective close is accepted (the former false refusal), and a Date interval end resolves to its session open before it is compared with a POSIXct start
Source: Cut 16 LDG-3073 (WS45 item 4); Cut 16 antipattern review finding 15.

- LTB-0355, test-fact-pipeline-followups.R: mixed Date and POSIXct clocks are validated on resolved instants

## LCL-0346 (review; maintainer)

One known-when-effective rule: a corporate-action row with an event clock and no knowledge clock is known when its event (effective, else entitlement) becomes effective; a Date event is known at its declared session open and stays effective at its close; a POSIXct event is known at its instant; a supplied knowledge time is never replaced; the sealed row keeps those instants and a run posts the cash on the entitlement session without a late arrival
Source: Cut 16 LDG-3073 (WS45 item 5); Cut 16 decisions (11), (12) and (27).

- LTB-0356, test-fact-pipeline-followups.R: one known-when-effective rule follows decisions 11 and 27

## LCL-0347 (review; maintainer)

A complete cash_acquisition, stock_acquisition, mixed_acquisition or spin_off row with an effective clock and no entitlement clock refuses with ledgr_corporate_action_entitlement_missing at the pulse it would act on, carrying its fact, instrument, subtype, effective and knowledge clocks, in a single availability run, in the carried walk-forward chain (including a row effective in one window and known in the next) and in a dense run, and posts no disposition
Source: Cut 16 LDG-3073; Cut 16 decision (28).

- LTB-0357, test-fact-pipeline-followups.R: an effective-only disposition or quantity effect refuses (decision 28)

## LCL-0348 (review; maintainer)

Under knowledge = assume_effective, membership intervals, membership snapshots, trading status and lifetime keep a supplied POSIXct knowledge time beside a Date effective time, with no knowledge civil label, and fill only a missing knowledge time from the effective time, which then resolves to the effective session's open
Source: Cut 16 LDG-3073; Cut 16 decision (32).

- LTB-0358, test-fact-pipeline-followups.R: assume_effective fills only missing knowledge times (decision 32)

## LCL-0349 (review; maintainer)

A complete ordinary_cash_dividend row with an effective clock and no entitlement clock refuses with ledgr_corporate_action_entitlement_missing in a single availability run, in the carried walk-forward chain when its effective and knowledge clocks fall in different windows, and in a dense run
Source: Cut 16 LDG-3073; Cut 16 decisions (33) and (35).

- LTB-0359, test-fact-pipeline-followups.R: an effective-only cash dividend refuses in every mode (decisions 33, 35)

## LCL-0350 (review; maintainer)

Membership-snapshot headers are ordered by resolved effective and knowledge times after civil resolution: a set with an assumed POSIXct knowledge time precedes a set whose Date knowledge resolves to the later session open, whatever the input order
Source: Cut 16 LDG-3073 item 4; Cut 16 decision (34); close review 45 F1.

- LTB-0360, test-fact-pipeline-followups.R: snapshot headers follow resolved knowledge times (decision 34)

## LCL-0361 (review; maintainer)

ledgr_strategy_preflight(), a best-effort static check (decision 30), classifies as tier_3, with a reason naming the access, a strategy that: extracts a literal private context field name with $, @, [[ or [ on any object (ctx$.history, an aliased context, ctx@.notes, ctx$.notes written); names a future-bearing carrier anywhere, as a string (getElement, .subset2, mget, a name in a variable) or as a symbol, including inside quote(), bquote() and substitute() (do.call(with, ...), do.call(evalq, ...)); names a non-exported ledgr object as a symbol (also quoted; not as the member after $ or @ and not a name the body binds itself) or as ledgr:::name; uses an environment-reaching function (environment(), parent.frame(), sys.function(), asNamespace(), getNamespace(), getFromNamespace(), getAnywhere(), get0(), mget(), body<-, formals<-, as.function(), unserialize() and rlang equivalents such as ns_env(), fn_env() and fn_body<-), whether called (also attached), qualified, assigned through with or without a package prefix (base::body(f) <-, base::formals(f) <-, rlang::fn_body(f) <-), passed as a value, extracted and called (baseenv()$environment(...), [[ 'environment' ]](...)) or named as a string or member in a functional's function slot (lapply, sapply, Map, match.fun, do.call); or calls substitute() with an environment or list or bquote() with where, by name or position. ledgr_run(), ledgr_sweep() and ledgr_walk_forward() refuse such a strategy with ledgr_strategy_tier3 and leave every store table's row count unchanged. Public reads, the history API, a qualified exported ledgr helper, a strategy's own dot-prefixed data (list $.fitted, data frame .pred, lm $.fitted), strings naming pulse-local private fields (.notes, .positions) an ordinary field, column or label called environment (also as data handed to tapply, sapply, lapply or mapply outside the function slot), the strategy's own names equal to ledgr internals (config_hash, res$config_hash, compute_sharpe_ratio, snapshot_state) and bquote() splicing without an environment stay tier_1 as at BASE, a package-qualified call stays tier_2, and the private field list covers every dot-prefixed field the package places on a context
Source: Cut 16 LDG-3072; WS42 close review F4; close review 44a F1 and F2; re-review 1 R1-R3; re-review 2 S1-S4; Cut 16 decision (30).

- LTB-0371, test-strategy-private-context.R: strategy preflight refuses private context internals before any side effect

## LCL-0381 (fast; maintainer)

The prepared membership plan keeps only the columns its cursor and attached resolver read (instrument_id and fact_id in set rows, set_id in headers, fact_id in intervals) and still answers members and winners for complete, incomplete and interval rows; the history-read memo keeps one last-barrier plane per mask (base and each late overlay), added on the first bar-field read, and every per-field entry holds only its source plane; each mask's own barrier decides barrier reasons, so a gap after a late-known inactive session reads as a lifetime restart after the fact is known and as leading missingness before
Source: Cut 16 LDG-3078; Cut 16 decision (25); cut16_architecture_audit.md F03 and F04.

- LTB-0391, test-proof-baseline-trims.R: unread membership columns and per-field barrier copies stay removed

## LCL-0382 (fast; maintainer)

The canonical carry rule is one calculation, ledgr_history_input_carry_calculation(), returning only the treated value, the input-carried flag and the positions its manifestation needs; ledgr_history_input_carry() manifests evidence from it; feature preparation never calls the manifestation when output carry is off; and carry disclosure survives on the production evidence path (a level definition flags the carried input, a return definition reports carried_input_excluded)
Source: Cut 16 LDG-3079; Cut 16 decision (25); cut16_architecture_audit.md F02.

- LTB-0392, test-proof-baseline-trims.R: feature inputs take the narrow carry calculation and keep carry disclosure

## LCL-0383 (review; maintainer)

A fresh ledgr_sweep() and an experiment-derived ledgr_pulse_snapshot() hold the runtime projection and no feature payload in their own frame once the projection is built, and a fresh sweep that stages two or more workers collects garbage once right after the release, before staging, while a sequential fresh sweep runs no collection (Cut 16 decision 26 as amended after close review 47 F1)
Source: Cut 16 LDG-3078; Cut 16 decision (25); cut16_architecture_audit.md F01.

- LTB-0393, test-proof-baseline-trims.R: a fresh sweep and a pulse inspection release the feature payload

## LCL-0397 (review; maintainer)

ledgr_history_info() returns a ledgr_history_info list with the result's source, cutoff, data and window starts, requested and available lookback, selector, recorded sample and panel requirements, readiness, layout, used_before_window, included and excluded instrument IDs, the selection table as a tibble, policy identity and snapshot hash, after the same structural consistency check as ledgr_history_matrix(); print() of a ledgr_history names it in a footer; ledgr_align_weights(solution, history) turns an unnamed vector (matrix column order), a named vector in any order or a one-column or one-row matrix into ledgr_weights named by the included instruments and refuses a wrong length, wrong or duplicated names, a wider matrix or non-numeric input with ledgr_weight_alignment_mismatch, matching three cyclically named weights by name; excluded_ids lists only requested instruments (an inadmissible instrument the admissible selector did not request is not listed); ledgr_passed_warmup() accepts structurally intact history frames and matrices, registered ledgr transformations drop provenance, and attribute-preserving transformations are not authenticated; a strategy using all three is tier_1 and its weights reach ledgr_target_rebalance()
Source: Cut 16 LDG-3071 (API items added 2026-10-20).

- LTB-0407, test-history-api-bridge.R: history results expose requirements, align weights and share readiness

## LCL-0398 (review; maintainer)

Every v12 Section 10 item named in Cut 16 evidence_owners (1-17, 18a, 18b) appears once with one primary owner that exists in tickets.yml; its contributing and routed owners match the expected map; every detecting block the map assigns to a primary, contributing or integration owner is cited in that ticket's evidence, registered in claims.yml and defined by exactly one [LTB] test block; items whose owner has not closed (14 LDG-3070, 17 LDG-3069, 18b routed to WS7 and recorded by LDG-3071) are pending only while that owner is open
Source: Cut 16 LDG-3068; Cut 16 evidence_owners.

- LTB-0408, test-history-integrated-proof.R: the Cut 16 evidence-owner map resolves to registered detecting blocks

## LCL-0399 (review; maintainer)

On a fixture whose lifetime-inactive interval (sessions 5-6) becomes known at session 7, history reads match a hand oracle: before knowledge every session is expected, a missing close carries (43, age 1), and SMA(2) reads NA, 42, 43, 46.5, 52.5, 58; from session 7 the interval's prints stay readable as inactive_interval_print with barrier lifetime_inactive and are never valid, earlier expected cells keep their values, and SMA(2) at session 7 spans the interval to session 4 (59) and is 72 at session 8; scalar and vector reads agree; with input carry disabled the missing close is raw_missing, the SMA reads NA, 42, NA, NA, 52.5, 58 and 59 at session 7; with output carry alone only the session whose own input is missing is filled (42, age 1); the session-6 results are byte-identical after later reads; and feature history is a vintage view (Cut 16 decision 29): after knowledge the interval's feature cells keep their at-pulse values (52.5, 58) and evidence (expected, valid, every plane identical to the session-6 read) while bar history restates them as inactive prints.
Source: Cut 16 LDG-3068; v12 Section 10 item 15; Cut 16 decision (29).

- LTB-0409, test-history-integrated-proof.R: a late-known lifetime fact changes later reads only, against a hand oracle

## LCL-0400 (review; maintainer)

At sessions 6, 7 and 8 of the late-known lifetime fixture, ledgr_run(), ledgr_sweep(), ledgr_sweep() with an explicit ledgr_precompute_features() payload, the test windows of a two-fold carried ledgr_walk_forward() and experiment-derived ledgr_pulse_snapshot() each return the hand-oracle close history, SMA(2) frame values, matrix with ISO row and instrument column names, scalar ctx$feature(), ctx$vec$feature() and current close
Source: Cut 16 LDG-3068; v12 Section 10 items 2, 9 and 15.

- LTB-0410, test-history-integrated-proof.R: every entry point and read surface agrees with the hand oracle at one cutoff

## LCL-0401 (review; maintainer)

Under split_adjusted, a cash dividend entitled before a 2:1 split is credited as gross_cash_per_parent_unit times the held split-adjusted quantity, with nothing converted at the split: 0.50 per adjusted share on 10 shares posts 5 at its entitlement session and cash stays 1005 with no fill or position change across the split; the same dividend supplied as 1.00 per as-traded share posts 10, twice the economic amount
Source: Cut 16 LDG-3068 (added 2026-10-20).

- LTB-0411, test-history-integrated-proof.R: a cash dividend is credited per split-adjusted share across a split

## LCL-0402 (review; maintainer)

No package or test source names the deleted test-only sweep feature-matrix helper and the namespace does not define it; the three direct-fold fixtures in test-sweep.R take their projection from ledgr_sweep_test_precomputed(), which calls ledgr_precompute_features()
Source: Cut 16 LDG-3068; v12 Section 10 item 18a (owner LDG-3067).

- LTB-0412, test-history-integrated-proof.R: the test-only sweep feature matrix stays deleted and sweeps use the production substrate

## LCL-0403 (review; maintainer)

On a fixture with an inactive interval learned at a session open, a delisting learned exactly at a pulse instant and a later relisting, feature history read at the last cutoff keeps every cell as computed at its own pulse (values NA, 40, 42, 45, 45, 52, 57, NA, NA, NA, 85, 95, the at-pulse expected mask, reasons and a sticky terminal barrier from the knowledge pulse on), each cell equal to the cell read at its own pulse, while bar history is restated with the cutoff's knowledge; and a three-session read whose last bounded value (59) used a session before the window reports used_before_window under each cell's own mask
Source: Cut 16 LDG-3068; Cut 16 decision (29); close review 44a F5.

- LTB-0413, test-history-integrated-proof.R: vintage feature evidence follows each pulse's knowledge at a pulse-instant fact, a relisting and the bounded reach

## LCL-0404 (review; maintainer)

The causal-history article executes every chunk (no eval opt-out or error passthrough); its first shown chunk opens an existing snapshot and completes a run before any shown chunk ingests facts or builds a snapshot; the default read precedes the explicit decision-axis and drop-instruments choices; it teaches the long layout, the matrix adapter, ledgr_history_info(), structural sufficiency, indicator history classes, carry evidence with carried_input_share, return features instead of differenced closes, the vintage feature view, walk-forward, finite lookback and preflight; its portfolio chunk reads history once and reaches ledgr_target_rebalance() through ledgr_align_weights() with keep, without colnames(), rownames(), any names( or dimnames( use, setNames(), ts_utc handling or a second reader, checked on whitespace-stripped code; the late-fact chunk reads both restated bars and vintage features after the fact is known, and its rendered output shows inactive-interval prints for the bars and the at-pulse values 52.5 and 58.0 for the features; the walk-forward chunk reads history from the strategy context inside the test runs, and its rendered first fills show each test window read more sessions than a window holds, the later window more; the rendered keep comparison shows the held DEMO_04 kept at the 9 January gap with keep and sold on 10 January without it; the rendered article holds the other executed outputs; and the history help pages link it with a browser-free path
Source: Cut 16 LDG-3071 (teaching items; decisions 17, 29 and 30; close review 44a N4).

- LTB-0414, test-history-teaching.R: the causal-history article teaches the history flow with executed output

## LCL-0405 (review; maintainer)

Every contracts.md receiver anchor named in the v12 receiver map resolves, no contracts.md receiver still carries an Accepted change pending link to the point-in-time historical projection or recursive-indicator rows, no contracts.md sentence states snapshot hash rule 3, identity rule 3 or schema 120/121 as current, the two decisions bridge rows remain until release closeout and the three RFC redirect anchors resolve
Source: Cut 16 LDG-3071; v12 Section 12 receiver map.

- LTB-0415, test-history-teaching.R: Cut 16 contract receivers are present tense and no v12 pending link remains

## LCL-0406 (review; maintainer)

At the Cut 16 close every owner named in the Cut 16 evidence_owners map exists and is complete, item 18b is the only routed item and its WS7 consumer-proof entry is in macro_plan.md, no contracts.md receiver carries a v12 pending back-link, no contracts.md sentence states snapshot hash rule 3, identity rule 3 or schema 120/121 as current, and every numbered Cut 16 decision has exactly one row in cut16_decision_reconciliation.md whose contracts.md anchors resolve (at least one when the status is stated or fixed here, otherwise a routed owner) and whose cited blocks are registered and defined once
Source: Cut 16 LDG-3071 (decision reconciliation and cut close; maintainer approval 2026-10-22).

- LTB-0416, test-history-teaching.R: Cut 16 closes with every evidence owner, receiver and decision reconciled

## LCL-0407 (review; maintainer)

ledgr_align_weights() takes the solver output as its first argument (formals solution, history), so solution |> ledgr_align_weights(history) and a by-name call return the same ledgr_weights with origin ledgr_align_weights; named weights with an empty or NA name, including a one-row matrix with an empty column name, refuse with ledgr_weight_alignment_mismatch, which is also ledgr_invalid_args; a missing or non-finite weight (NA, NaN, Inf, -Inf) in an otherwise aligned solution refuses with ledgr_invalid_strategy_type through ledgr_weights() and never with the alignment class; a three-dimensional array and a character vector whose length matches the included instruments refuse with ledgr_weight_alignment_mismatch, and a non-numeric solution with a stale history refuses with ledgr_invalid_history_result because the history is validated first
Source: Cut 16 LDG-3071 (ledgr_align_weights rename, maintainer scope change 2026-10-22).

- LTB-0417, test-history-api-bridge.R: ledgr_align_weights takes the solution first and refuses missing names and non-finite weights by their own classes

## LCL-0408 (review; maintainer)

The superseded bridge name, and so its mismatch class, is not defined or exported in the ledgr namespace and does not appear in NAMESPACE, man/, R/, vignettes/, _pkgdown.yml, NEWS.md or inst/design/contracts.md; no help page for it exists; ledgr_align_weights is exported and the scan finds it in NAMESPACE and ledgr_weight_alignment_mismatch in contracts.md
Source: Cut 16 LDG-3071 (ledgr_align_weights rename, maintainer scope change 2026-10-22).

- LTB-0418, test-history-api-bridge.R: the superseded weights bridge name is absent from every current surface

## LCL-0421 (review; maintainer)

On a weekday fixture whose data start is Wednesday 13 January 2021, the scheduled minimum-variance article strategy waits for true boundaries, decides exactly on 2021-02-01, 2021-03-01 and 2021-04-01, records three rebalanced reasons only on those decisions, records every other pulse as a scheduled skip without invoking the callback, fills only on 2021-02-02, 2021-03-02 and 2021-04-02, and preserves the three sparse reasons after reopen
Source: Cut 19 LDG-3104; maintainer teaching amendment 2026-10-25.

- LTB-0431, test-minimum-variance-proof.R: the strategy acts on month starts and writes sparse decision reasons

## LCL-0423 (review; maintainer)

Without input carry, missing DDD sessions make its ten-session daily-return window incomplete; the article's one return-matrix read excludes DDD, retains AAA, BBB and CCC and assigns zero to the flat omitted instrument while producing positive targets for the admitted sample
Source: Cut 19 LDG-3104; maintainer teaching amendment 2026-10-25.

- LTB-0433, test-minimum-variance-proof.R: incomplete return windows are excluded and receive zero targets

## LCL-0425 (review; maintainer)

On a fixture where CCC moves as three times AAA's return plus a small term, the unconstrained minimum-variance weight of CCC is negative; the independently enumerated long-only solution gives CCC zero weight, sums to one and matches the strategy's targets within one share, while clipping and renormalizing the unconstrained solution gives targets more than one share away
Source: Cut 17 LDG-3083; Cut 17 decision (2).

- LTB-0435, test-minimum-variance-proof.R: the article solves the constrained long-only minimum

## LCL-0426 (review; maintainer)

Before the matrix has a complete sample the article strategy returns the exact hold vector with insufficient_sample; a declared one-instrument minimum solves without the base-R diag scalar-dimension footgun; and the shown code does not catch optimizer errors and explicitly stops if the optimizer returns non-finite, materially negative or non-unit weights
Source: Cut 19 LDG-3104; maintainer teaching amendment 2026-10-25.

- LTB-0436, test-minimum-variance-proof.R: sample insufficiency holds and genuine optimizer errors are not swallowed

## LCL-0427 (review; maintainer)

The minimum-variance article teaches one identified return matrix, ledgr_passed_warmup(), ordinary R covariance and quadprog solving, ledgr_align_weights(), ledgr_target_rebalance() and a structured result with only insufficient_sample or rebalanced; the shown strategy has four visible choices, no ledgr_history_info() call, carry screen, kept-exclusion branch, manual ID plumbing, second estimator read or swallowed optimizer error; the rendered output and horizon routing remain current
Source: Cut 19 LDG-3104; maintainer teaching amendment 2026-10-25.

- LTB-0437, test-minimum-variance-proof.R: the article teaches one focused causal optimization path

## LCL-0428 (review; maintainer)

Runs stopped because a holding never had a mark, exceeded a refusing stale horizon or became terminal without a permissible mark print and summarize one exact STOPPED headline with the typed reason and no CURRENT, STALE or FROZEN headline; ledgr_valuation_summary records the same reason and instrument; a clean run retains the CURRENT headline
Source: Cut 17 LDG-3090; moved from the minimum-variance proof during the 2026-10-25 teaching amendment.

- LTB-0438, test-terminal-reporting.R: stopped valuation headlines replace ordinary mark headlines

## LCL-0430 (review; maintainer)

DDD leaves the point-in-time membership universe effective 15 February; after being bought on 2 February it is sold in full at the open after the 1 March solved decision and is not bought again
Source: Cut 17 decision (19); Cut 19 LDG-3104; maintainer teaching amendment 2026-10-25.

- LTB-0440, test-minimum-variance-proof.R: a held index leaver is sold on the next solved decision

## LCL-0441 (fast; maintainer)

A refused (complete = FALSE) corporate-action fact whose parent the run held at entitlement is counted under its sealed reason in refusal_counts with its absolute entitled quantity in refusal_entitled_quantity, counts in unsupported_facts and makes corporate_action_fidelity read unsupported under the research preset, in an availability-aware and a dense run; nothing posts for it; sealed_refusal_counts counts every sealed refused fact; print() shows both counts
Source: Cut 17 LDG-3089, decision 12, ledgr-research LFB-014.

- LTB-0451, test-corporate-action-refused-facts.R: a held refused dividend is counted and reads unsupported (LFB-014)

## LCL-0442 (fast; maintainer)

Under unsupported_quantity = "refuse" a held refused fact that is the fixture's only held corporate-action fact stops both a declared-session and fixed-basket run INCOMPLETE with corporate_action_quantity_refused; the unsupported_quantity identities read v002
Source: Cut 17 LDG-3089, decision 12 as confirmed at acceptance (N1).

- LTB-0452, test-corporate-action-refused-facts.R: the strict preset refuses a held refused fact in each mode's existing form

## LCL-0443 (review; maintainer)

An unheld refused fact reads 1 in sealed_refusal_counts and 0 in refusal_counts, printed on its own Sealed refusal reasons line, and changes neither fidelity (none) nor the run outcome under the research or the strict preset
Source: Cut 17 LDG-3089, cut_review_17_rereview_1.md N2.

- LTB-0453, test-corporate-action-results.R: an unheld refused fact is counted as sealed and changes neither fidelity nor the outcome

## LCL-0444 (fast; maintainer)

A corporate-action row whose knowledge time is filled known-when-effective records knowledge assumed with reason knowledge_assume_effective in its provenance and its family records knowledge = assume_effective in metadata; a row with a supplied knowledge time records evidenced
Source: Cut 17 LDG-3085, decisions 6 and 13, register D1-F7, ledgr-research LFB-013.

- LTB-0454, test-corporate-action-assumed-knowledge.R: assumed corporate-action knowledge reads assumed and is disclosed

## LCL-0461 (review; maintainer)

A carry_test_state walk-forward whose fold boundary has two pending cash-dividend rows, each with a recorded posting instant, completes DONE; the next window opens with both rows at their bound quantities and posting instants and posts both at the pulse one run uses, equal to one run over the same pulses
Source: Cut 17 decision (23), LDG-3091.

- LTB-0471, test-carried-pending-postings.R: a walk-forward carries two pending dividend postings across a fold boundary

## LCL-0462 (review; maintainer)

A carried opening accepts several pending posting instants in the ISO8601 UTC form (empty or NA reads as no instant) and refuses one invalid instant among valid ones (another form, a date that does not exist, a time out of range) with ledgr_invalid_opening and ledgr_invalid_config, as it refuses a single invalid instant
Source: Cut 17 decision (23), LDG-3091.

- LTB-0472, test-carried-pending-postings.R: a carried opening validates many posting instants and refuses an invalid one among them

## LCL-0463 (review; maintainer)

Under unsupported_quantity = "report_only" the summary's unsupported_quantity.report_only choice count equals unsupported_facts, the held facts on the unsupported-quantity route with refused facts included (one held refused fact reads 1; with a held unmodeled fact, 2; or a held spin-off on the composition side, 2), in an availability-aware and a dense run, and prints on the Exercised choices block; under the strict preset both unsupported_quantity choice counts read 0
Source: Cut 17 decision (23), LDG-3091, LDG-3088 record.

- LTB-0473, test-corporate-action-refused-facts.R: the report_only choice count is the held facts on the unsupported route (LDG-3091)

## LCL-0471 (review; maintainer)

carry_test_state checks the public availability and dense walk-forward axes before any training sweep or store write, refuses gaps, overlap and reverse order, and accepts contiguous and single-fold layouts
Source: Cut 18 LDG-3092; split from Cut 11 LCL-0204.

- LTB-0481, test-run-continuity-ii.R: public carry_test_state refuses invalid windows before work

## LCL-0472 (review; maintainer)

sealed corporate-action provenance preserves assumed versus evidenced knowledge, and availability-aware results for both membership and fixed-basket universes list and print equity_corporate_actions only when its knowledge was assumption-backed
Source: Cut 18 LDG-3092; split from Cut 17 LCL-0444.

- LTB-0482, test-corporate-action-assumed-knowledge.R: assumed corporate-action knowledge is disclosed by public results

## LCL-0473 (fast; maintainer)

The two Cut 18 fast-lane claim splits each retain one named cheap fast detector and one named review-profile public integration witness, with both blocks present in their source files
Source: Cut 18 LDG-3092.

- LTB-0483, test-test-control-plane.R: fast claim splits retain their integration witnesses

## LCL-0474 (fast; maintainer)

Sweep candidate feature rows are grouped once, preserving candidate order, duplicate candidate rows, positional fallback and empty input at three registered scales
Source: Cut 18 LDG-3093.

- LTB-0484, test-setwise-scale-repairs.R: candidate features are grouped once with exact rows

## LCL-0475 (fast; maintainer)

Run-store equity statistics group the fetched equity table once and preserve first equity, final equity and maximum drawdown for populated and empty runs at three registered scales
Source: Cut 18 LDG-3093.

- LTB-0485, test-setwise-scale-repairs.R: run equity is grouped once with exact statistics

## LCL-0477 (fast; maintainer)

Corporate-action composition formats all bar and effective POSIXct instants through one vector call, preserving canonical UTC strings and invalid-time refusal at three registered scales
Source: Cut 18 LDG-3093.

- LTB-0487, test-setwise-scale-repairs.R: composition timestamps use one vector formatter

## LCL-0478 (review; maintainer)

A scalar run explanation opens one run connection and materializes only the requested instrument's decision, execution and matching availability rows, while remaining exact with the established explanation
Source: Cut 18 LDG-3094.

- LTB-0063, test-availability-parity.R: explanation history is durable read-only evidence

## LCL-0479 (review; maintainer)

The direct causal-history matrix and wide frame are sibling ordinary manifestations of one bounded causal request; both retain structural provenance and compact selection metadata but no cell evidence or transient value seal, while explicit long retains diagnostic evidence; empty shapes, adapters and mutation isolation remain exact
Source: Cut 19 LDG-3099 and LDG-3105.

- LTB-0488, test-history-api-cleanup.R: direct history matrices share one causal read and keep estimator identity

## LCL-0480 (review; maintainer)

History admission counts finite values in the returned treated plane, including finite input and output carry, records sample and panel requirements once, and ledgr_passed_warmup reads that result without a second value scan; the old sufficiency and na_action surfaces are absent
Source: Cut 19 LDG-3100.

- LTB-0489, test-history-api-cleanup.R: history requirements count treated finite values and drive one readiness predicate

## LCL-0481 (review; maintainer)

An optional structured strategy intent reason is retained once at portfolio level for each invoked fixed-basket pulse, uses the closed strategy_intent diagnostic literals, stores the reason directly in reasons with constant empty detail JSON, survives reopen exactly, allocates no strategy-intent row when omitted and appears as a typed optional column in the common explanation schema
Source: Cut 19 LDG-3101.

- LTB-0490, test-strategy-intent-evidence.R: structured intent reasons use one durable portfolio row

## LCL-0482 (review; maintainer)

Availability explanations join the optional portfolio intent reason directly from the reasons column by decision pulse, perform no JSON parse, return typed missing character values when absent and preserve the same rows after reopen
Source: Cut 19 LDG-3101.

- LTB-0491, test-strategy-intent-evidence.R: availability explanations join intent by decision pulse

## LCL-0483 (review; maintainer)

Intent reasons accept only NULL or one non-empty character scalar and malformed values refuse before any economic or strategy-intent row commits
Source: Cut 19 LDG-3101.

- LTB-0492, test-strategy-intent-evidence.R: malformed intent reasons refuse before economic commit

## LCL-0484 (review; maintainer)

A failed attempt leaves no intent rows, its fresh restart records every invoked reason once, and committed walk-forward test runs retain one reason for every invoked test pulse
Source: Cut 19 LDG-3101.

- LTB-0493, test-strategy-intent-evidence.R: fresh restart and committed walk-forward runs retain invoked reasons once

## LCL-0485 (review; maintainer)

Ordinary rectangular strategy grids normalize once into strategy-only candidates in their authored order, preserve primitive row values and identity against corresponding ledgr_strategy_grid candidates, survive save/reopen and promotion, and never leak strategy columns into feature parameters
Source: Cut 19 LDG-3102.

- LTB-0494, test-promotion-candidate-evidence.R: rectangular strategy grids keep identity and namespaces (reference; contract-promotion-candidate-evidence)

## LCL-0488 (review; maintainer)

Canonical position is projected from post-transition FIFO state, so fractional multi-lot arithmetic cannot leave position and lot ownership in disagreement across dense and availability execution, replay, reopen and reconstruction
Source: Cut 20 LDG-3106.

- LTB-0497, test-cross-asset-corrections.R: fractional lot dust closes one canonical position

## LCL-0489 (review; maintainer)

Canonical R and the compiled spot-FIFO wrappers project position from the same post-transition FIFO state without altering literal events, cash or realized P&L (direct wrapper witnesses, kept until WS14 by decision 10); the public spot_fifo sweep half is a selector-equality witness under LR-25
Source: Cut 20 LDG-3106.

- LTB-0498, test-cross-asset-corrections.R: R and compiled FIFO share the dust boundary

## LCL-0490 (review; maintainer)

Every omitted public metric-calendar form carries a durable hash-excluded '(default)' display label while explicit US-equity and crypto calendars remain unmarked and metric identity is unchanged
Source: Cut 20 LDG-3107.

- LTB-0499, test-cross-asset-corrections.R: omitted metric calendars remain visibly defaulted

## LCL-0491 (review; maintainer)

The four existing result fidelity states use the asset-neutral 'Economic events' headline while the corporate-action summary API and state vocabulary remain unchanged
Source: Cut 20 LDG-3108.

- LTB-0500, test-cross-asset-corrections.R: result headlines are asset neutral without API drift

## LCL-0492 (review; maintainer)

Public schedule constructors produce inert serializable declarations attached to an otherwise unchanged strategy function
Source: Cut 21 LDG-3109.

- LTB-0501, test-strategy-schedule.R: experiment schedules are inert and serializable

## LCL-0493 (review; maintainer)

One compiler maps fixed, date and parameter schedules onto the authoritative parent session axis with exact boundary and refusal semantics
Source: Cut 21 LDG-3109.

- LTB-0502, test-strategy-schedule.R: compiler binds parent-axis boundary semantics

## LCL-0494 (review; maintainer)

Schedule identity changes independently of the undecorated strategy source, registry key and preflight classification
Source: Cut 21 LDG-3110.

- LTB-0503, test-strategy-schedule.R: schedule identity is separate from strategy source

## LCL-0495 (review; maintainer)

Direct runs and sweep candidates compile the same schedule once before fold entry, while dense scheduled experiments refuse
Source: Cut 21 LDG-3110.

- LTB-0504, test-strategy-schedule.R: run and sweep compile the same schedule once

## LCL-0496 (review; maintainer)

A scheduled skip bypasses only P2 decision construction and P3 planning while P1 observation, P4 application and P5 commit continue on every pulse
Source: Cut 21 LDG-3111.

- LTB-0505, test-strategy-schedule.R: scheduled skips bypass only decision and plan stages

## LCL-0497 (review; maintainer)

Schema 124 stores the canonical schedule declaration and hash plus compiled decision and skip counts, and current readers recover and disclose them; trusted recovery returns a bare function and the separate declaration needed to rebuild publicly
Source: Cut 21 LDG-3112.

- LTB-0506, test-strategy-schedule.R: current schema persists, reopens and discloses schedules

## LCL-0498 (review; maintainer)

Scheduled skips preserve corporate-action economics and a failed scheduled attempt restarts to the same completed equity and accounting records as an uninterrupted run
Source: Cut 21 LDG-3111.

- LTB-0507, test-strategy-schedule.R: skipped pulses preserve economics across fresh restart

## LCL-0499 (review; maintainer)

Saved sweeps, reproduction keys, promotion, walk-forward candidates and parallel workers preserve authored and candidate-resolved schedule identity without transporting a compiled mask
Source: Cut 21 LDG-3113.

- LTB-0508, test-strategy-schedule.R: orchestration formats preserve schedule identity

## LCL-0500 (review; maintainer)

Public scheduler teaching uses declarative schedules, explains their execution and identity boundary, and names the current scheduler-aware formats
Source: Cut 21 LDG-3114.

- LTB-0509, test-documentation-contracts.R: scheduler teaching uses the declared public surface

## LCL-0501 (review; maintainer)

Weekday and numbered month-day declarations resolve to the first open session on or after their anchor only inside the same civil period, while normalized arguments change identity and every pre-Cut-22 declaration remains byte-identical
Source: Cut 22 LDG-3115.

- LTB-0510, test-strategy-schedule.R: common calendar schedules stay inside their period

## LCL-0502 (review; maintainer)

The two additive calendar declarations travel through the existing run, recovery, sweep, worker, saved-sweep, promotion, walk-forward and reproduction-key carriers without a format change
Source: Cut 22 LDG-3115.

- LTB-0511, test-strategy-schedule.R: common calendar schedules use generic orchestration carriers

## LCL-0503 (review; maintainer)

A scheduled skip preserves every held stale and frozen mark needed by single-run, grouped and in-memory sweep valuation readers without changing economics, schedule counts or the reason-code vocabulary
Source: Cut 23 LDG-3119.

- LTB-0512, test-strategy-schedule.R: scheduled skips retain valuation evidence

## LCL-0504 (review; maintainer)

Fresh R subprocess tests execute during Windows coverage without contributing truncated child trace shards to the parent covr collector
Source: Cut 23 LDG-3120.

- LTB-0513, test-test-control-plane.R: fresh-process coverage traces are isolated

## LCL-0505 (review; maintainer)

Both governance report entry points, governance_report() and the command-line governance_main(), scan the v0.2.3 packet by default, so current-cut ticket evidence is checked without a current_packet override
Source: v0.2.3 Cut 1 LDG-3126; rfc_governance_lifecycle_v0_2_2_synthesis.md Section 6.

- LTB-0514, test-governance-report.R: both governance report entry points default to the v0.2.3 packet

## LCL-0512 (review; maintainer)

Ticket evidence validation scans the union of workstreams owned by every cut whose status is not closed, regardless of cut number, while closed-cut history stays outside the active scan
Source: v0.2.3 Cut 2 LDG-3138.

- LTB-0522, test-governance-report.R: ticket evidence scans every open cut and no closed cut

## LCL-0506 (fast; maintainer)

Every canonical-R fill-row publication path (durable DuckDB and memory) takes its cash and position deltas from the one ledgr_fill_publication_deltas() computation, NO_OP rows never reach it, and a failed pulse's rows roll back with the durable fold transaction
Source: v0.2.3 Cut 1 LDG-3129; rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md Sections 5.6 and 11 (R3); contracts.md Cost Resolution And Accounting Events; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0515, test-ledger-writer.R: fill-row publication deltas are computed once for every publication path

## LCL-0507 (fast; maintainer)

The compiled spot-FIFO dispatch guard admits exactly the handlers it admitted before WS1: a DuckDB handler has no append_compiled_spot_batch binding and is refused, while the memory handler is admitted under the same spec (LR-12 drops the buffered-mode precondition)
Source: v0.2.3 Cut 1 LDG-3130; ws1_output_handler_design.md Sections 4 and 7; contracts.md Compiled Accounting Dispatch; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0517, test-execution-spec.R: the compiled dispatch guard refuses a buffered DuckDB handler

## LCL-0508 (fast; maintainer)

One output handler exposes exactly the post-switch method sets on the durable DuckDB sink and the memory sink (recorded at Cut 28, with every method removed with db_live named), every member is a function, and the shared mechanisms (event column buffer, growth, fill staging, payload building) live only in the handler, not in either sink
Source: v0.2.3 Cut 1 LDG-3130; ws1_output_handler_design.md Sections 3 to 5; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0518, test-ledger-writer.R: one output handler exposes exactly each storage kind's methods and owns the shared mechanisms

## LCL-0509 (fast; maintainer)

The typed stores that replaced per-pulse frames and environment-held lists (the fold's preallocated equity record read through its frozen prefix by the memory summary since LDG-3168 and retained diagnostic chunks) produce today's values, classes and row order on both sides of their growth boundaries, and the equity record exposes only its valued rows
Source: v0.2.3 Cut 1 LDG-3130; ws1_output_handler_design.md Section 12; inst/design/manual/optimization_coding_style.qmd shapes 1 and 7.

- LTB-0521, test-ledger-writer.R: typed equity and diagnostic stores keep values, classes and order across growth

## LCL-0510 (review; maintainer)

A memory sink executed inside ledgr's own two-worker sweep path delivers, per candidate, the same typed event table with its five ledgr_event_* attributes, retained diagnostics and diagnostic_seq numbering, and completion as the same declared inputs in-process
Source: v0.2.3 Cut 1 LDG-3131; ws1_parity_coverage_map.md, worker native-buffer witness.

- LTB-0519, test-output-handler-sinks.R: a worker-executed memory sink delivers the in-process native surfaces

## LCL-0511 (review; maintainer)

A committed run's persisted ledger and the same candidate's memory-sink event stream agree on every event's type, instrument, side, quantity, price, fee, sequence and timestamp, and every fill's typed cash and position deltas equal the persisted meta_json deltas, with nonzero fills
Source: v0.2.3 Cut 1 LDG-3131; contracts.md Fold Core And Output Handlers (semantic equivalence of persisted rows and sweep event streams).

- LTB-0520, test-output-handler-sinks.R: a persisted run and a sweep candidate publish the same fill events

## LCL-0513 (review; maintainer)

Durable runs and memory-sink sweep candidates validate strategy state at the same pulse and refuse non-finite or non-deterministic state with the same class
Source: v0.2.3 Cut 6 LDG-3174; contract-execution-strategy-state.

- LTB-0523, test-one-execution-path.R: run and sweep refuse the same invalid strategy state

## LCL-0514 (review; maintainer)

Bar-native rectangular coverage is required exactly over the executable range: an earlier history gap is admitted, while a post-opening gap refuses the public run
Source: v0.2.3 Cut 6 LDG-3171; Cut 6 decision (2).

- LTB-0524, test-one-execution-path.R: bar-native coverage starts at the executable boundary

## LCL-0515 (review; maintainer)

The memory and durable sinks retain the same final_pulse_no_execution row with the same logical diagnostic_seq and payload
Source: v0.2.3 Cut 6 LDG-3174; contract-execution-final-pulse.

- LTB-0525, test-one-execution-path.R: final-pulse diagnostic sequences match memory and durable sinks

## LCL-0516 (fast; maintainer)

The typed target-change predicate uses an absolute tolerance at small magnitude and a target-relative tolerance above it
Source: v0.2.3 Cut 6 LDG-3177; all.equal.numeric scalar boundary.

- LTB-0526, test-one-execution-path.R: target-change tolerance keeps its relative and absolute boundary

## LCL-0517 (fast; maintainer)

The surviving fold stage performs only the typed reconciliation finiteness check; canonical reconciliation JSON is created by the diagnostic drain, and target-change detection uses the vectorized typed tolerance predicate rather than all.equal()
Source: v0.2.3 Cut 6 LDG-3177; typed reconciliation boundary.

- LTB-0527, test-one-execution-path.R: reconciliation formatting stays outside the pulse stage

## LCL-0518 (review; maintainer)

Identity-rule-4 saved sweeps, walk-forward sessions and stores refuse at their current-only boundaries with the bound class; the store refusal names ledgr_identity_rule_version as the differing binding
Source: v0.2.3 Cut 6 LDG-3174; identity rule 5 current-only boundaries.

- LTB-0528, test-one-execution-path.R: identity rule four artifacts refuse at each current boundary

## LCL-0519 (fast; maintainer)

Plain named scores select by count or fraction through a declared pool with byte-order tie breaking, missing/unknown exclusion and plain empty shapes; equal weighting returns strict plain named doubles without normalization
Source: v0.2.3 Cut 7 LDG-3182; strategy-authoring synthesis D4.

- LTB-0529, test-strategy-authoring-ws16.R: plain selection and weights bind rank, pool and empty rules

## LCL-0520 (fast; maintainer)

The two ctx-first target verbs share one sizing path, return full-axis targets and bind explicit leaver precedence, contradictions, capital-base origins, once-only reservations and unavailable-price preservation
Source: v0.2.3 Cut 7 LDG-3183; strategy-authoring synthesis D3 and final-review FR1.

- LTB-0530, test-strategy-authoring-ws16.R: ctx-first target verbs share sizing and make book policy explicit

## LCL-0521 (fast; maintainer)

Experiment construction requires explicit investor opening and costs, admits an evidenced zero-cash book, refuses pre-attached schedules, discloses costs and every-pulse scheduling, and gives run and sweep the same authoritative mixed-cadence query service
Source: v0.2.3 Cut 7 LDG-3184; strategy-authoring synthesis D6-D7.

- LTB-0531, test-strategy-authoring-ws16.R: construction requires investor inputs and schedule queries are pure

## LCL-0522 (fast; maintainer)

Declared asset and portfolio scalar defaults preserve their atomic type and explicit missingness in memory; asset fields align by stable ID across a changed decision axis and unknown/off-axis fields refuse
Source: v0.2.3 Cut 7 LDG-3185; strategy-authoring synthesis D5.

- LTB-0532, test-strategy-state-ws17.R: declared state preserves type, missingness and axis

## LCL-0523 (review; maintainer)

ledgr_strategy_result patches declared fields, raw state_update is complete replacement, reset_state restores every default, and intent metadata does not become state
Source: v0.2.3 Cut 7 LDG-3186; strategy-authoring synthesis D5.

- LTB-0533, test-strategy-state-ws17.R: helper patches and raw replacements stay distinct

## LCL-0524 (review; maintainer)

A nonterminal rerun starts declared strategy state from defaults and the current store contains no persistent strategy-state table or checkpoint codec
Source: v0.2.3 Cut 11 LDG-3206; supersedes the Cut 7 cursor/checkpoint design.

- LTB-0534, test-strategy-state-ws17.R: a restarted attempt starts declared state from defaults

## LCL-0525 (fast; maintainer)

Pulse inspection accepts declared asset and portfolio defaults, exposes ctx$state, and refuses the retired state_prev argument without an alias
Source: v0.2.3 Cut 7 LDG-3185; pulse inspection migration.

- LTB-0535, test-strategy-state-ws17.R: pulse inspection uses declarations and retires state_prev

## LCL-0526 (review; maintainer)

Declared in-memory asset state preserves shared IDs, drops departures and defaults new or re-entering IDs on every changed decision axis
Source: v0.2.3 Cut 7 LDG-3185/LDG-3186; strategy-authoring synthesis D5.

- LTB-0536, test-strategy-state-ws17.R: in-memory asset state follows ID lifecycle

## LCL-0527 (heavy_protocol; maintainer)

Declared strategy state is isolated across sequential and parallel sweep candidates
Source: v0.2.3 Cut 7 LDG-3186; strategy-authoring synthesis D5.

- LTB-0537, test-strategy-state-ws17.R: sweep candidates isolate declared state across workers

## LCL-0528 (heavy_protocol; maintainer)

Every walk-forward test run starts from declared strategy-state defaults
Source: v0.2.3 Cut 7 LDG-3186; strategy-authoring synthesis D5.

- LTB-0538, test-strategy-state-ws17.R: walk-forward resets declared state for every run

## LCL-0529 (fast; maintainer)

The two public target helpers attach one typed evidence row per effective sized instrument with distinct requested, post-guard, rounded, price, held-quantity and reason fields, including a binding guard, ordinary, rounded-to-zero addition, rounded-to-zero liquidation, zero/liquidation and unavailable outcomes; a flat exit emits no liquidation evidence
Source: v0.2.3 Cut 7 LDG-3187; strategy-authoring synthesis D8.

- LTB-0539, test-strategy-sizing-evidence.R: target helpers carry exact typed sizing evidence

## LCL-0530 (review; maintainer)

Helper sizing facts and optional intent reasons persist in typed diagnostic columns, edits to evidenced or unevidenced target positions make stale helper attributes fall back to one raw-intent notice, explanations avoid JSON parsing, summaries separate no-instruction decisions and overlapping unavailable intent from exposure-weighted coverage and final actual exposure, and raw quantity strategies disclose unavailable sizing intent once per run
Source: v0.2.3 Cut 7 LDG-3187; strategy-authoring synthesis D8.

- LTB-0540, test-strategy-sizing-evidence.R: runs persist and report sizing evidence without JSON
- LTB-0545, test-strategy-sizing-evidence.R: binding guards keep requested and post-guard sizing distinct

## LCL-0531 (fast; maintainer)

Sizing evidence has a strict store-format rule binding and both sizing and intent rows use typed columns plus constant empty detail JSON without a strategy-intent JSON helper
Source: v0.2.3 Cut 7 LDG-3187; store binding and hot-path shape.

- LTB-0541, test-strategy-sizing-evidence.R: sizing evidence is bound and stays out of the pulse JSON path

## LCL-0532 (review; maintainer)

Risk-chain changes and later affordability rejection do not relabel the helper's pre-risk sizing evidence as unavailable or rounding failure
Source: v0.2.3 Cut 7 LDG-3187; D8 boundary ownership.

- LTB-0542, test-strategy-sizing-evidence.R: risk and cash rejection do not relabel sizing intent

## LCL-0533 (review; maintainer)

The maintained trailing-stop and Turtle ports preserve the frozen 58- and 741-fill outcomes, the Turtle fill-sequence digest and their typed declared-state grammar on the original fixture shape
Source: v0.2.3 Cut 7 LDG-3188; frozen strategy-grammar semantic ports.

- LTB-0543, test-strategy-ports-ws18.R: frozen strategy ports keep fills and declared state grammar

## LCL-0534 (review; maintainer)

The strategy-authoring article teaches six executable public-grammar patterns, including explicit fixed slots, leaver policy, remaining-equity sizing, position facts, declared asset memory and reset semantics; the sixth recipe runs with its parameters, exposes fills and closes, without retired context readers
Source: v0.2.3 Cut 7 LDG-3189; strategy-authoring synthesis D9.

- LTB-0544, test-documentation-contracts.R: strategy pattern teaching stays complete and current

## LCL-0535 (fast; maintainer)

Runtime, experiment and snapshot pulse contexts expose one flat primitive surface, refuse all four retired frame names, preserve declared alias and unmapped radix order, agree on names and inspection values, omit snapshot-only alias metadata, expose missing bars as NA close values, and keep an independently valued retained context/helper result frozen
Source: v0.2.3 Cut 9 LDG-3195; context-frame-retirement synthesis B1-B7.

- LTB-0546, test-context-frame-retirement.R: flat contexts retire frames across all entrances

## LCL-0536 (fast; maintainer)

P2 contains no frame constructor, directly retired frame builders are absent, the exact maintained-source census requires every declared source root, scans a nonzero file population and pins the exact retired-name hit count in each targeted refusal or forbidden-string test, readable-name preparation occurs once per run and candidate, repeated reads reuse hashed membership, fixture feature timestamps normalize vectorially, and inspection/print/error closures contain no growing-row assembly, identity work or frame read
Source: v0.2.3 Cut 9 LDG-3195; context-frame-retirement synthesis B6/B9/B10.

- LTB-0547, test-context-frame-retirement.R: P2 reuses prepared primitives and manifests no frame

## LCL-0537 (review; maintainer)

A known mapped feature over an empty real decision axis returns typed empty long output and a three-column wide result, while an unknown mapped feature still refuses
Source: v0.2.3 Cut 9 LDG-3195; context-frame-retirement synthesis B4.

- LTB-0548, test-context-frame-retirement.R: mapped inspection returns typed empty axes

## LCL-0538 (fast; maintainer)

Long and wide pulse inspection preserve exact prepared values, aliases and ordering while reading each requested feature vector once, reusing the prepared numeric cutoff, and constructing wide output without the long helper or a generic pivot
Source: v0.2.3 Cut 10 LDG-3198-LDG-3199; direct pulse inspection materialization.

- LTB-0549, test-feature-inspection.R: pulse inspection manifests prepared primitives directly

## LCL-0539 (review; maintainer)

The current store schema (the successor of 125) binds the literal wide ledger catalogue and direct typed producers; one prepared typed carrier validates those rows as grouped blocks, carries ordering state across fetch boundaries, exposes every effect and evidence field without a meta list, and replays partial closes, reversals, corporate cash and lifetime write-off with exact reconciliation; contracts, the fold manual and source comments contain no schema-124 accounting publication teaching
Source: v0.2.3 Cut 11 LDG-3201 and LDG-3204; typed-accounting synthesis Sections 3.3-3.4 and 4; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0550, test-typed-accounting-boundary.R: typed accounting carrier owns fields and block boundaries

## LCL-0540 (review; maintainer)

Accounting-semantic result and reconstruction readers use the typed preparation/replay boundary; terminal recovery replays once and projects forward across pulses; the memory candidate retains inline_summary as its live projection
Source: v0.2.3 Cut 11 LDG-3202; typed-accounting synthesis Sections 3.5-3.6.

- LTB-0551, test-accounting-reader-convergence.R: accounting readers converge on one typed replay

## LCL-0541 (review; maintainer)

An INCOMPLETE availability sweep stores annualized_return as typed NA in memory and after reopen, matching the durable run metric
Source: v0.2.3 Cut 11 LDG-3202; accepted A0 avail_incomplete correction.

- LTB-0552, test-availability-parity.R: incomplete sweep metrics stay typed missing

## LCL-0542 (review; maintainer)

A complete heterogeneous typed event block retains evidence fields first present after row 100, so a late DISPOSITION remains aligned and readable through run info, corporate-action summary and metrics; disposition mark provenance retains the exact non-midnight source pulse
Source: v0.2.3 Cut 11 WS23 private-gate correction and LDG-3204; complete typed accounting evidence.

- LTB-0553, test-terminal-reporting.R: run readers retain late heterogeneous disposition fields

## LCL-0543 (review; maintainer)

One logical diagnostic decoder preserves the exact all-explicit trace through physical omission, bounded instrument/time reads agree with the corresponding logical subset, detail inspection invokes no strategy code, hashed store-wide summaries do not decode or revalidate the full trace, nonterminal runs publish empty summary evidence, and no production consumer reads run_diagnostics outside the decoder-owned boundary
Source: v0.2.3 Cut 11 LDG-3207; per-pulse durable-record synthesis D1-D5.

- LTB-0554, test-diagnostic-decoder.R: logical diagnostics own every production read
- LTB-0557, test-diagnostic-decoder.R: registered nonterminal runs publish empty evidence

## LCL-0545 (review; maintainer)

Only exact clean decision/fill pairs become compact implicit evidence; certification follows P2 and precedes residual expansion; memory sinks allocate no durable implicit buffer; sub-tolerance risk changes and missing comparisons remain explicit; physical omission reduces rows; and corrupt, missing, duplicated or permuted coverage/association evidence refuses with one exact decision-order token pairing an independently derived context ordinal and stored run-axis ordinal
Source: v0.2.3 Cut 11 LDG-3208; per-pulse durable-record synthesis D1-D4.

- LTB-0554, test-diagnostic-decoder.R: logical diagnostics own every production read
- LTB-0556, test-diagnostic-decoder.R: implicit certification is exact and missing-safe
- LTB-0558, test-diagnostic-decoder.R: in-pulse implicit sequence order is exact
- LTB-0560, test-diagnostic-decoder.R: dynamic context order has an independent anchor

## LCL-0544 (review; maintainer)

Pulse-level durable strategy state, its resume cursor/codecs, the old resume helper, stale continuation teaching and the ledgr.interrupt soft stop are absent while declared strategy state remains an in-memory fold value; opening events seed the first fold boundary after every fresh attempt
Source: v0.2.3 Cut 11 LDG-3206; per-pulse durable-record synthesis D5.

- LTB-0555, test-run-continuity.R: pulse-level persistence and soft-stop seams are absent

## LCL-0546 (review; maintainer)

Fill recording pulses are associated with the unique configured session in one vectorized match, preserving missing and ambiguous cases
Source: v0.2.3 Cut 11 LDG-3207; WS25 close-review correction.

- LTB-0559, test-availability-execution-timing.R: recording-pulse derivation is vectorized and exact

## LCL-0547 (review; maintainer)

One opened durable run handle validates one unchanged persisted diagnostic coverage/summary and store-file state at most once across every exported result table, point/history explanation, print, summary, metrics, valuation, completion and corporate-action reporting; direct internal reads, in-memory stores and explicit transactions remain cold, while changed or checkpointed state and a fresh or split-store handle still validate and refuse corrupt compact evidence
Source: v0.2.3 Cut 11 LDG-3209; private-gate reader correction.

- LTB-0561, test-diagnostic-decoder.R: public readers validate one stored diagnostic state once
- LTB-0562, test-diagnostic-decoder.R: availability readers share one exact handle proof
- LTB-0563, test-diagnostic-decoder.R: diagnostic query preserves caller memory setting
- LTB-0564, test-runner-snapshots.R: runner validates split run and snapshot stores once
- LTB-0565, test-diagnostic-decoder.R: every diagnostic query maps real DuckDB exhaustion

## LCL-0548 (fast; maintainer)

ledgr_utc() parses a character vector in whole-vector passes with the values and refusals of parsing each element alone: the four accepted forms, the same canonical UTC instant, ledgr_invalid_timestamp with the one invalid-timestamp message wherever an invalid element sits, unnamed output with tzone UTC, and an empty UTC POSIXct for empty input
Source: ?ledgr_utc (its documented accepted forms); macro_plan.md WS12 ledgr_utc() vectorisation chore; v0.2.3 Cut 25 decision 2 (LDG-3268).

- LTB-0566, test-timestamp.R: ledgr_utc parses character vectors exactly as one value at a time

## LCL-0549 (review; maintainer)

Post-warmup NA_real_ from the scalar fn path, a custom series_fn or a TTR row is accepted on both clocks: a durable run completes and the strategy reads NA, a sweep completes, and the cell is ready but not calculation-valid with calculation_non_finite, neither filled by output carry nor a carry source; NaN and infinite values still refuse on both paths with the run FAILED; the causality checks still refuse a prefix mismatch (ledgr_feature_lookahead_detected) and a sampled fn/series_fn disagreement (ledgr_indicator_gap_parity) and sample only finite calculated cells; the NA cell survives the projection, the precompute payload, a sweep reusing it, pulse inspection, both history-reader forms and a two-worker sweep
Source: contracts.md: Indicator Computation And Identity; macro_plan.md Section 6, Post-warmup NA in indicator output, 2026-11-04; v0.2.3 Cut 25 decision 3 (LDG-3269).

- LTB-0567, test-indicator-evidence.R: post-warmup NA is accepted on the fn and series_fn paths on both clocks

## LCL-0550 (review; maintainer)

A durable run that stops INCOMPLETE before any pulse is fully valued (an opening holding with no mark under a zero-pulse stale horizon that refuses exhaustion) finalizes INCOMPLETE with no error, one completion row (valuation_horizon_exhausted, intended INCOMPLETE, no last fully valued or executed pulse, no achieved window, complete_performance FALSE), no equity row and no fill; the equity reader returns zero rows, ledgr_compute_metrics withholds annualized_return, volatility and sharpe_ratio (NA, named in its withheld attribute) and summary() prints them as withheld
Source: contracts.md: Fold Evidence And Early Exit; contracts.md: Completion And Valuation Disclosure; rfc_diagnostic_records D3 synthesis Section 5 (zero-valued-row INCOMPLETE); v0.2.3 Cut 28 amendment_ws49d (5) (LDG-3292 O8).

- LTB-0568, test-incomplete-zero-valued-prefix.R: an INCOMPLETE run with no fully valued pulse keeps an empty valued prefix

## LCL-0551 (review; maintainer)

When an output handler leg method raises during the terminal transfer (write_fill_events of a durable handler after its rows were appended inside the fold transaction; record_accounting_fact of a sweep candidate memory handler), the caller gets the original condition with its class and message, the durable run is FAILED with that message and keeps no ledger event, equity row or completion row, and the sweep candidate is a FAILED row carrying the original class and message with no retained returns or trades
Source: contracts.md: Event Staging And Parallel Sweeps; contracts.md: Fold Evidence And Early Exit; rfc_diagnostic_records D3 synthesis Section 5 (leg-level handler exceptions); v0.2.3 Cut 28 amendment_ws49d (7) (LDG-3292 O8).

- LTB-0569, test-handler-leg-failure.R: a raising handler leg method reaches the caller and nothing of the run is kept
- LTB-0720, test-fold-publication.R: a raising handler leg method reaches the caller and nothing of the run is kept (negative; contract-execution-fold-core)

## LCL-0552 (fast; maintainer)

ctx$hold() has one semantic owner: the aligned finite-positions fast path is the first branch of ledgr_pulse_context_current_targets(), both helper constructors (ledgr_pulse_context_helpers() in the fold and ledgr_pulse_context_helper_bundle()) call that owner once per hold() call, and every other input reaches its alignment and its refusals with their classes and messages
Source: inst/design/rfc/rfc_lean_core_deletion_readiness_v0_2_3_addendum.md rule 3 (the hold merge); v0.2.3 Cut 28 workstream 49 close review round 1, finding C1 (maintainer decision 2026-11-29, amendment_ws49h).

- LTB-0570, test-hold-owner.R: ctx$hold() reaches its one owner through both helper constructors

## LCL-0553 (fast; maintainer)

A cost model resolves a fill's price and fee in step order: spreads move the execution price, then fixed and notional fees add in the chain's order, each notional fee on the transformed unrounded notional
Source: contracts.md#contract-execution-accounting-events.

- LTB-0571, test-fold-accounting.R: a cost chain resolves each fill's price and fee as the pin recorded them (reference; contract-execution-accounting-events)

## LCL-0554 (fast; maintainer)

A costed run publishes exactly the fills, ledger events and equity cash and values of the recorded pin run of the same workload
Source: contracts.md#contract-execution-accounting-events.

- LTB-0572, test-fold-accounting.R: a costed run publishes the fills, ledger and equity the pin recorded (reference; contract-execution-accounting-events)

## LCL-0555 (fast; maintainer)

A run's equity cash is its opening cash plus its cash deltas, each fill's cash delta is minus its signed notional minus its fee and its legs add up to its quantity and fee, and positions equal their lots
Source: contracts.md#contract-execution-accounting-events.

- LTB-0573, test-fold-accounting.R: a costed run conserves cash, reconciles its fees and keeps positions equal to their lots (invariant; contract-execution-accounting-events)

## LCL-0556 (review; maintainer)

No lookahead: changing bars after a time changes no decision made up to it (its execution fields aside) and no fill, ledger row or equity row up to it
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0574, test-fold-accounting.R: halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0557 (fast; maintainer)

The lot kernel's fills, openings, dispositions and blocks give, per row, the recorded positions, closed and opened quantities, realized P&L, event-order realized and cost-basis totals and leg fees, and per step the recorded book totals or refusal
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-0575, test-fold-accounting.R: the lot kernel replays the pin's recorded streams row for row (reference; contract-execution-fills-and-lots)

## LCL-0558 (fast; maintainer)

When a pulse's lot calculation fails at fill row j, an earlier row's non-finite cash or position delta refuses first, with ledgr_invalid_accounting_event (secondary ledgr_invalid_ledger_meta) and the contracted message
Source: contracts.md#contract-execution-accounting-events.

- LTB-0576, test-fold-accounting.R: an earlier fill's non-finite cash delta refuses before a later fill's lot overflow (negative; contract-execution-accounting-events)

## LCL-0559 (fast; maintainer)

A fill whose lot accounting overflows from finite inputs refuses as ledgr_invalid_lot_fill with the contracted message, before any publication check on its row or a later row
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-0577, test-fold-accounting.R: a fill whose lot accounting overflows refuses as invalid fill input before any later delta check (negative; contract-execution-fills-and-lots)

## LCL-0600 (fast; maintainer)

A seeded run's strategy reads the recorded rule-v2 pulse seed as ctx$pulse_seed on the pulses whose intents record it (2, 3, 8, 9 and 14 of the surface witness), and its stream, seeded once per fold under the pinned kind, gives the recorded draws on every pulse: the intents, fills and equity those reads and draws set are the recorded ones
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0600, test-fold-pulse-seeds.R: a seeded run hands its recorded pulses their rule-v2 seeds and draws the recorded seeded stream (reference; contract-strategy-reproducibility)

## LCL-0601 (review; maintainer)

An unseeded run's strategy reads a NULL ctx$pulse_seed on the pulses whose intents record it (2, 3, 8, 9 and 14 of the surface witness) and draws from the caller's stream on every pulse: its intents, fills and equity are the recorded ones
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0601, test-fold-pulse-seeds.R: an unseeded run hands its recorded pulses a NULL seed and draws from the caller's own stream (reference; contract-strategy-reproducibility)

## LCL-0602 (review; maintainer)

After a seeded and after an unseeded run whose strategy draws, the caller's RNG kind and .Random.seed are those it had before the call
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0602, test-fold-pulse-seeds.R: seeded and unseeded runs leave the caller's RNG kind and seed as the pin recorded them (reference; contract-strategy-reproducibility)

## LCL-0603 (review; maintainer)

A seeded run's stored config_json records engine.pulse_seed_rule = 2 and its seed; an unseeded run's stored configuration carries no rule field and a null seed
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0603, test-fold-pulse-seeds.R: a seeded run's stored configuration records pulse-seed rule 2 and its seed, an unseeded one neither (reference; contract-strategy-reproducibility)

## LCL-0604 (fast; maintainer)

A seeded run configuration whose engine.pulse_seed_rule is 1 or missing is refused with ledgr_seed_rule_mismatch (also ledgr_invalid_config) and the recorded message
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0604, test-fold-pulse-seeds.R: a seeded configuration under another pulse-seed rule, or none, is refused with the recorded condition (negative; contract-strategy-reproducibility)

## LCL-0605 (review; maintainer)

The seeded and unseeded surface runs conserve cash, reconcile every fill's fee and legs, and keep positions equal to their lots
Source: contracts.md#contract-execution-accounting-events.

- LTB-0605, test-fold-pulse-seeds.R: the seeded and unseeded runs conserve cash, reconcile their fees and keep positions equal to their lots (invariant; contract-execution-accounting-events)

## LCL-0606 (fast; maintainer)

A sweep that selects spot_fifo while the native routine is missing is refused by the dispatch admission check at fold entry with ledgr_compiled_spot_fifo_unavailable (also ledgr_invalid_fold_execution) and the recorded message, as a FAILED candidate row and as the condition that escapes with stop_on_error
Source: contracts.md#contract-execution-compiled-accounting.

- LTB-0606, test-fold-entry.R: a spot_fifo sweep whose native routine is missing refuses at fold entry with the recorded condition (negative; contract-execution-compiled-accounting)

## LCL-0607 (fast; maintainer)

A spot_fifo sweep whose corporate-action plan carries a non-FILL kind is refused at fold entry with ledgr_compiled_spot_fifo_unavailable and the recorded message naming the kind, as a FAILED candidate row and as the escaping condition
Source: contracts.md#contract-execution-compiled-accounting.

- LTB-0607, test-fold-entry.R: a spot_fifo sweep refuses a corporate-action plan's non-FILL kind at fold entry (negative; contract-execution-compiled-accounting)

## LCL-0608 (fast; maintainer)

A committed durable ledgr_run() under spot_fifo is refused at entry with ledgr_compiled_spot_fifo_unavailable and the recorded message, and writes no run row
Source: contracts.md#contract-execution-compiled-accounting.

- LTB-0608, test-fold-entry.R: a committed durable run refuses the spot_fifo selector at entry and writes no run row (negative; contract-execution-compiled-accounting)

## LCL-0609 (fast; maintainer)

An accounting-model value other than NULL or spot_fifo is refused as ledgr_unsupported_accounting_model with the recorded class chain and message before any fold is entered
Source: contracts.md#contract-execution-compiled-accounting.

- LTB-0609, test-fold-entry.R: an accounting model other than spot_fifo fails closed as unsupported before any fold (negative; contract-execution-compiled-accounting)

## LCL-0610 (fast; maintainer)

A validated execution spec with no pulses returns the recorded empty result (status, processed count, state, strategy state, next event sequence, equity facts, no diagnostics, no completion) both on the run's own state axis and on a reordered incoming state axis, which it does not align
Source: contracts.md#contract-execution-fold-core.

- LTB-0610, test-fold-entry.R: a fold with no pulses returns the recorded empty result on its own state axis and on a reordered one (reference; contract-execution-fold-core)

## LCL-0611 (review; maintainer)

An explicit opening book enters a run as one opening ledger row per position at its cost basis, and later sales close those opening lots first in FIFO order: fills, realized P&L, ledger events and equity are the recorded ones
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0611, test-fold-entry.R: an opening book enters as opening ledger rows whose lots the later sales close first, as recorded (reference; contract-execution-decision-and-fill-contexts)

## LCL-0612 (review; maintainer)

The opening run's equity cash is its opening cash plus its cash deltas, each fill's cash delta and legs reconcile with its notional and fee, and each position equals its open lots after every event
Source: contracts.md#contract-execution-accounting-events.

- LTB-0612, test-fold-entry.R: the opening run conserves cash, reconciles its fees and keeps every position equal to its lots (invariant; contract-execution-accounting-events)

## LCL-0613 (fast; maintainer)

Each retired run control (execution_mode, event_mode, db_live, checkpoint_every, telemetry_stride), with a value or NULL, is refused by name with ledgr_retired_control (also ledgr_invalid_args) as an argument to ledgr_experiment() and ledgr_walk_forward() and in an experiment's control at the run, sweep and walk-forward entries, before any fold or run row
Source: contracts.md#contract-config-construction.

- LTB-0613, test-fold-entry.R: every retired run control is refused by name at the experiment, run, sweep and walk-forward entries (negative; contract-config-construction)

## LCL-0614 (fast; maintainer)

ledgr_run() refuses an empty run_id and non-list params with ledgr_invalid_args and the recorded messages before any fold is entered or run row written
Source: contracts.md#contract-execution-entry-points.

- LTB-0614, test-fold-entry.R: ledgr_run refuses an empty run_id and non-list params with the recorded conditions before any fold or run row (negative; contract-execution-entry-points)

## LCL-0615 (fast; maintainer)

A sealed snapshot whose bars were changed after sealing, in a process with no verified entry for it, is refused with LEDGR_SNAPSHOT_CORRUPTED and the recorded message before any run reads it, and no run row is written
Source: contracts.md#contract-execution-snapshot-trust.

- LTB-0615, test-fold-entry.R: a sealed snapshot changed after sealing is refused with the recorded condition before any run reads it (negative; contract-execution-snapshot-trust)

## LCL-0616 (review; maintainer)

A declared-session run decides at session closes and fills at the next declared session opening; each public fill carries its recording pulse, that session's close, and the ledger and equity are the recorded ones
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-0616, test-fold-execution-timing.R: a declared-session run fills at the next session opening and records each fill at that session's close (reference; contract-availability-provider-and-timing)

## LCL-0617 (review; maintainer)

On a declared-session run every fill's recording pulse is an equity time and its execution time is not, so fills align to equity only through the recording pulse
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-0617, test-fold-execution-timing.R: each fill's recording pulse is an equity time while its execution time is not (invariant; contract-result-completion-and-valuation)

## LCL-0618 (review; maintainer)

The declared-session run's equity cash is its opening cash plus its cash deltas, each fill's cash delta and legs reconcile with its notional and fee, and each position equals its open lots after every event
Source: contracts.md#contract-execution-accounting-events.

- LTB-0618, test-fold-execution-timing.R: the declared-session run conserves cash, reconciles its fees and keeps every position equal to its lots (invariant; contract-execution-accounting-events)

## LCL-0619 (review; maintainer)

A declared-session run's stored config_json records availability.execution_timing_version = 2; an active configuration without it, or with version 1, is refused with ledgr_invalid_config and the recorded message
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-0619, test-fold-execution-timing.R: a declared-session run's stored configuration records execution timing version 2, and one without it is refused (reference; contract-availability-provider-and-timing)

## LCL-0620 (review; maintainer)

A sweep's candidates publish the recorded compact rows (status, metrics, derived execution seeds), retained returns and closed trades
Source: contracts.md#contract-execution-event-staging.

- LTB-0620, test-fold-sweeps-and-walk-forward.R: a sweep's candidates publish the recorded rows, returns and closed trades (reference; contract-execution-event-staging)

## LCL-0621 (review; maintainer)

Each sweep candidate's memory sink holds the recorded typed events with their carried cash and position effects, and of the surface witness's diagnostics keeps only the recorded final_pulse_no_execution rows, numbered as if all rows were kept
Source: contracts.md#contract-execution-event-staging.

- LTB-0621, test-fold-sweeps-and-walk-forward.R: each candidate's memory sink holds the recorded typed events and keeps only the recorded diagnostic rows (reference; contract-execution-event-staging)

## LCL-0622 (review; maintainer)

ledgr_promote() refuses a sweep candidate whose seed_contract is old or missing with ledgr_seed_rule_mismatch (also ledgr_invalid_args) and the recorded message, and no run row is written
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0622, test-fold-sweeps-and-walk-forward.R: promotion refuses a sweep candidate with an old or missing seed-rule marker, as recorded, before any run row (negative; contract-strategy-reproducibility)

## LCL-0623 (review; maintainer)

Promoting a sweep candidate reruns it with its execution seed on the same calendar, so the promoted run's equity is the candidate's recorded equity
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0623, test-fold-sweeps-and-walk-forward.R: promoting a candidate reruns it on the same calendar with the recorded candidate equity (reference; contract-strategy-reproducibility)

## LCL-0624 (fast; maintainer)

A spot_fifo sweep passes its admission checks, and its candidate row, returns and closed trades over multi-lot partial closes are those the pin's compiled arm recorded
Source: contracts.md#contract-execution-compiled-accounting.

- LTB-0624, test-fold-sweeps-and-walk-forward.R: a spot_fifo sweep accounts multi-lot partial closes as the pin's compiled arm recorded them (reference; contract-execution-compiled-accounting)

## LCL-0625 (review; maintainer)

A carried walk-forward session's fold windows, selections, scores and test runs (the carried opening of the second window included) are the recorded ones
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-0625, test-fold-sweeps-and-walk-forward.R: a carried walk-forward session selects, scores and runs its test windows as the pin recorded (reference; contract-execution-walk-forward-folds)

## LCL-0626 (review; maintainer)

A fresh rerun of a failed seeded attempt under the same run ID restarts the seeded stream at pulse one and completes with the recorded fills and equity
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0626, test-fold-pulse-seeds.R: a fresh rerun of a failed seeded attempt restarts the seeded stream at pulse one, as recorded (reference; contract-strategy-reproducibility)

## LCL-0627 (review; maintainer)

The opening run, run again with every bar after day 6 halved, keeps every decision, fill, ledger row and equity row up to that time, and the halved bars reach the run
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0627, test-fold-entry.R: halving the opening run's bars after day 6 changes no decision, fill, ledger row or equity row up to it (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0628 (review; maintainer)

The completed rerun of a failed seeded attempt conserves cash, reconciles every fill's fee and legs, and keeps positions equal to their lots
Source: contracts.md#contract-execution-accounting-events.

- LTB-0628, test-fold-pulse-seeds.R: the restarted run conserves cash, reconciles its fees and keeps every position equal to its lots (invariant; contract-execution-accounting-events)

## LCL-0629 (review; maintainer)

The seeded and unseeded surface runs and the restart sequence (an attempt that fails on day 5, then a fresh rerun under the same run ID), each run again with every bar after a cutoff halved, keep every decision, fill, ledger row and equity row up to the cutoff, and the halved bars reach each run
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0629, test-fold-pulse-seeds.R: halving later bars changes nothing up to the cutoff in the seeded, unseeded and restart runs (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0630 (review; maintainer)

The declared-session run, run again with every bar after day 6 halved, keeps every decision, fill, ledger row and equity row up to that time, and the halved bars reach the run
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0630, test-fold-execution-timing.R: halving the declared-session run's bars after day 6 changes no decision, fill, ledger row or equity row up to it (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0631 (review; maintainer)

The promoted sweep candidate's run conserves cash, reconciles every fill's fee and legs, and keeps positions equal to their lots
Source: contracts.md#contract-execution-accounting-events.

- LTB-0631, test-fold-sweeps-and-walk-forward.R: the promoted candidate's run conserves cash, reconciles its fees and keeps every position equal to its lots (invariant; contract-execution-accounting-events)

## LCL-0632 (review; maintainer)

The promoted candidate's run (the surface witness under candidate a's execution seed), run again with every bar after a cutoff halved, keeps every decision, fill, ledger row and equity row up to the cutoff, and the halved bars reach the run
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0632, test-fold-sweeps-and-walk-forward.R: halving later bars changes nothing up to the cutoff in the promoted candidate's run (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0633 (review; maintainer)

Each test run of a carried walk-forward session conserves cash from its configured (carried) opening cash, reconciles every fill's fee and legs, and keeps positions, carried opening positions included, equal to their lots
Source: contracts.md#contract-execution-accounting-events.

- LTB-0633, test-fold-sweeps-and-walk-forward.R: each carried walk-forward test run conserves cash, reconciles its fees and keeps positions equal to its lots (invariant; contract-execution-accounting-events)

## LCL-0634 (review; maintainer)

A carried walk-forward session, run again with every bar after a cutoff inside its carried second test window halved, keeps every decision, fill, ledger row and equity row of its test runs up to the cutoff (which both selections set), and the halved bars reach the session
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0634, test-fold-sweeps-and-walk-forward.R: halving later bars changes nothing up to the cutoff in a carried walk-forward session's test runs (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0700 (fast; maintainer)

Opening import (ledgr_lot_book_from_opening) maps opening positions, bases and lots onto the run axis as the recorded typed lot book (segments, live lots, nets, bases and totals), and refuses unusable or off-axis openings with the recorded class and message
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0700, test-fold-carrier.R: opening import builds the pin's lot books and refuses what the pin refused (reference; contract-execution-fold-carrier)

## LCL-0701 (fast; maintainer)

At fold entry an imported lot book with a non-finite live lot, a nonzero net on a flat instrument or lots held off the run axis refuses with the recorded class chain and message, while imported positions are kept as given and a fill-reached book is accepted (the accepted validation limits)
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0701, test-fold-carrier.R: a corrupt imported lot book refuses at fold entry, while positions are kept as given (negative; contract-execution-fold-carrier)

## LCL-0702 (fast; maintainer)

One fill on a recorded book (ledgr_lot_fill, the single-fill path where it applies) gives the recorded book, applied row (positions, closed and opened quantities, realized amounts, event-order totals) or refusal
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0702, test-fold-carrier.R: the single-fill kernel path gives the pin's books, applied rows and refusals (reference; contract-execution-fold-carrier)

## LCL-0703 (fast; maintainer)

The lot kernel's openings, fills, dispositions and conflict-free blocks replay the recorded streams from their recorded books: openings take no Kahan step and keep a carried compensation, repeated instruments split into blocks, dust snaps, and every refusal (earliest row, overflow, opening through an opposing lot, disposition exhaustion and witness, non-finite applied rows) has the recorded class and message
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0703, test-fold-carrier.R: the lot kernel replays the pin's opening, block, dust and refusal streams step for step (reference; contract-execution-fold-carrier)

## LCL-0704 (fast; maintainer)

Stored-ledger replay refuses at the earliest failing event across events and blocks, and within one DISPOSITION event refuses lot exhaustion before a realized-P&L witness mismatch, with the recorded classes and messages
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0704, test-fold-carrier.R: stored replay refuses at the earliest failing event, and within an event exhaustion first (negative; contract-execution-fold-carrier)

## LCL-0705 (fast; maintainer)

The affordability scan (ledgr_plan_affordability) accepts generators before consumers in the run's ID order, blocks what the cash cannot cover and leaves the recorded final cash
Source: contracts.md#contract-execution-fold-core.

- LTB-0705, test-fold-carrier.R: the affordability scan accepts and rejects candidates as the pin recorded (reference; contract-execution-fold-core)

## LCL-0706 (fast; maintainer)

The restriction, mark-source, P3-reason and event-kind dictionaries hold exactly the contract's tokens in its order, and code 0 decodes to the empty string
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0706, test-fold-carrier.R: the carrier's code dictionaries hold the contract's tokens in order, and code 0 is empty (invariant; contract-execution-fold-carrier)

## LCL-0707 (review; maintainer)

At publication bound 1 a run publishes exactly the recorded ledger, equity, logical diagnostics and implicit evidence, keeps the shared checker's invariants, expands each pulse wider than the bound alone and once, in pulse order, and expands only inside the terminal transfer, never during P5
Source: contracts.md#contract-execution-fold-core.

- LTB-0707, test-fold-carrier.R: at publication bound one a run publishes the pin's tables, expanding each pulse alone after the loop (reference; contract-execution-fold-core)

## LCL-0708 (review; maintainer)

At publication bound 1 every ledger append of the terminal transfer, corporate-action rows included, holds at most one row, and the run publishes the recorded ledger and keeps the shared checker's invariants
Source: contracts.md#contract-execution-event-staging.

- LTB-0708, test-fold-carrier.R: at publication bound one every corporate-action append holds at most one row (negative; contract-execution-event-staging)

## LCL-0709 (review; maintainer)

A P1 valuation stop and a P1 terminal-settlement stop end the run INCOMPLETE without counting the stopped pulse as processed, with the recorded telemetry, completion row (achieved window, stop reason, affected exposure, last-valued and last-executed clocks) and equity prefix, and each run keeps the shared checker's invariants
Source: contracts.md#contract-execution-fold-core.

- LTB-0709, test-fold-carrier.R: a P1 valuation stop and a terminal-settlement stop leave the pin's prefix, count and clocks (reference; contract-execution-fold-core)

## LCL-0710 (review; maintainer)

A corporate-action posting whose cash delta overflows refuses where P1 accepts it, with ledgr_invalid_accounting_event (secondary ledgr_invalid_ledger_meta) and the contracted message, the run FAILED and only its opening row kept
Source: contracts.md#contract-execution-accounting-events.

- LTB-0710, test-fold-carrier.R: a dividend whose cash overflows refuses where P1 accepts it, with the pin's condition (negative; contract-execution-accounting-events)

## LCL-0711 (review; maintainer)

Holding 1e308 units at a finite mark refuses at P5's reconciliation (ledgr_config_non_finite), selling them for infinite proceeds refuses at the fill's deltas (ledgr_invalid_accounting_event) and selling them at an overflowing realized P&L refuses as invalid fill input (ledgr_invalid_lot_fill), each with the recorded class vector and message
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-0711, test-fold-carrier.R: a non-finite valuation and an overflowing fill reach the pin's refusal points (negative; contract-execution-fills-and-lots)

## LCL-0712 (review; maintainer)

P5 commits a pulse's fills before its reconciliation: the committed fill count at each reconciliation and at each strategy call is the recorded one, and the run keeps the shared checker's invariants
Source: contracts.md#contract-execution-fold-core.

- LTB-0712, test-fold-carrier.R: a pulse's fills are committed before its reconciliation, as the pin's prefix reads record (reference; contract-execution-fold-core)

## LCL-0713 (fast; maintainer)

The tight-cash run's equity cash is its opening cash plus its cash deltas, each fill's cash delta and legs reconcile with its quantity, price and fee, and positions equal their lots
Source: contracts.md#contract-execution-fold-carrier.

- LTB-0713, test-fold-carrier.R: the tight-cash run conserves cash, reconciles its fees and keeps positions equal to their lots (invariant; contract-execution-fold-carrier)

## LCL-0714 (fast; maintainer)

The diagnostic writer holds a small block until drained, writes a block wider than its chunk in full chunks with every row in order, keeps a chunk whose append failed so the retry writes it once, has nothing to drain after release, and refuses a chunk size that is not one positive integer with the recorded class chain and message; the memory handler keeps 70 written diagnostic chunks in order past its initial slots
Source: contracts.md#contract-execution-fold-core.

- LTB-0714, test-fold-publication.R: the diagnostic writer splits blocks into bounded chunks in order and keeps a chunk whose append failed (negative; contract-execution-fold-core)

## LCL-0715 (fast; maintainer)

The memory and durable output handlers keep every buffered event row, its values and order, across forced buffer growth from an initial capacity of 2, through buffered events and through the per-pulse fill blocks; the durable handler counts its pending rows until the flush, and the memory handler's events are a ledgr_memory_events frame
Source: contracts.md#contract-execution-event-staging.

- LTB-0715, test-fold-publication.R: both event handlers keep every row and its order across two forced buffer growths (negative; contract-execution-event-staging)

## LCL-0716 (fast; maintainer)

The run store refuses a second publication of a stored event and a new event repeating a run's event sequence with its own constraint condition (class duckdb_error; the message is the database engine's, not a ledgr literal), and keeps no row of either
Source: contracts.md#contract-execution-event-staging.

- LTB-0716, test-fold-publication.R: the store refuses a second event with a run's event sequence and keeps no row of it (negative; contract-execution-event-staging)

## LCL-0718 (review; maintainer)

A run whose run-long mark record grows several times (70 instruments, many gaps) publishes exactly the recorded stale-mark valuation and risk rows and equity curve, and keeps the shared checker's invariants
Source: contracts.md#contract-execution-fold-core.

- LTB-0718, test-fold-publication.R: a run whose mark record grows several times publishes the pin's stale-mark rows and equity (reference; contract-execution-fold-core)

## LCL-0719 (review; maintainer)

A retaining handler's room is its entry rows plus the run's event allowance: twelve dividends beyond it refuse at their append before any strategy call, three that fill it exactly reach the day-1 strategy call and the day-1 fill refuses at its commit, each with the recorded ledgr_event_buffer_capacity_exceeded row and message
Source: contracts.md#contract-execution-event-staging.

- LTB-0719, test-fold-publication.R: the retaining handler's room counts the opening row and refuses the first event beyond it (negative; contract-execution-event-staging)

## LCL-0721 (fast; maintainer)

The stored fills reader replays recorded fill and opening streams (reversals, dust, negative-basis openings) into exactly the recorded CLOSE and OPEN legs, in its own order (events in sequence, a reversal's CLOSE leg before its OPEN leg): quantities, prices, pro rata leg fees and realized P&L
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-0721, test-fold-accounting-replay.R: the stored fills reader projects the pin's recorded closes, opens, realized P&L and leg fees (reference; contract-result-fills-and-sweep-restoration)

## LCL-0722 (fast; maintainer)

The one accounting preparer gives memory and table rows one identical block, takes openings of any basis sign as openings, refuses malformed stored rows (unknown type or side, nonpositive quantity or price, negative fee, an opening whose position delta differs from its quantity) with the recorded class chain and message, and replay projects positions forward across pulses
Source: contracts.md#contract-execution-accounting-events.

- LTB-0722, test-fold-accounting-replay.R: the one preparer gives memory and table rows one block and refuses malformed stored rows (negative; contract-execution-accounting-events)

## LCL-0723 (fast; maintainer)

ledgr_run_fills(bt) has one formal and returns the full fills-schema tibble eagerly for an empty run, with the populated read's columns and classes
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-0723, test-fold-accounting-replay.R: the stored fills reader returns the full fills schema eagerly for an empty run (negative; contract-result-fills-and-sweep-restoration)

## LCL-0724 (review; maintainer)

Every run test-fold-carrier.R compares with the pin and that completes (tight_cash, also at publication bound 1; s4_dividend_mixed at bound 1; s3_stop_refuse; s4_terminal_refuse; sell_buy_same_pulse), run again with every bar after a cutoff halved, keeps every decision, fill, ledger row and equity row up to the cutoff, and the halved bars reach the run
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0724, test-fold-carrier.R: halving later bars leaves the earlier decisions, fills, ledger and equity of every compared run unchanged (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0725 (review; maintainer)

The s3_many_gaps run, run again with every bar after a cutoff halved, keeps every decision, fill, ledger row and equity row up to the cutoff, and the halved bars reach the run
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0725, test-fold-publication.R: halving later bars leaves the earlier decisions, fills, ledger and equity of the many-gaps run unchanged (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0750 (review; maintainer)

Changing membership prunes asset state and defaults reentry while portfolio state advances; an empty public decision domain still records its complete portfolio diagnostic sequence and the run keeps the pin's cash and completion evidence
Source: contracts.md#contract-availability-context-and-state.

- LTB-0750, test-fold-availability.R: empty decision domains retain their portfolio rows and reentry restores asset defaults (reference; contract-availability-context-and-state)

## LCL-0752 (fast; maintainer)

Restricted targets can only hold or exit; held nonmembers cannot increase or reverse exposure; invalid targets refuse with their exact domain class and message
Source: contracts.md#contract-availability-targets.

- LTB-0752, test-fold-availability.R: restricted and nonmember targets refuse exposure changes with their domain conditions (negative; contract-availability-targets)

## LCL-0754 (fast; maintainer)

Existing shorts can hold or cover; even a tiny new short or an enlarged short refuses with the domain class and literal message
Source: contracts.md#contract-availability-targets.

- LTB-0754, test-fold-availability.R: short holdings can hold or cover while any new short exposure refuses (negative; contract-availability-targets)

## LCL-0755 (review; maintainer)

The pin's halted, changing-membership and stale-status workloads preserve exact decision and execution diagnostics, event order, lot legs, cash, equity and completion
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-0755, test-fold-availability.R: opening gates membership changes and stale marks preserve the recorded economic prefixes (reference; contract-availability-provider-and-timing)

## LCL-0756 (review; maintainer)

Stale-mark risk caps, valuation exhaustion and never-marked positive exposure preserve the pin's exact valued prefixes, ordered diagnostics, risk marks, INCOMPLETE bounds and gross affected exposure
Source: contracts.md#contract-availability-valuation.

- LTB-0756, test-fold-availability.R: stale risk caps and valuation stops preserve the recorded marks and economic prefixes (reference; contract-availability-valuation)

## LCL-0757 (review; maintainer)

A strategy failure wraps after on.exit cleanup with the pin's full condition class vector, literal message, parent and signal ordering, and rolls back every event, equity and completion row
Source: contracts.md#contract-context-inspection.

- LTB-0757, test-fold-availability.R: strategy errors wrap after cleanup and roll back the complete invocation (negative; contract-context-inspection)

## LCL-0761 (review; maintainer)

All seven odd-input availability reference runs satisfy every shared cash, fee and lot invariant
Source: contracts.md#contract-execution-accounting-events.

- LTB-0761, test-fold-availability.R: the availability reference runs conserve cash reconcile fees and keep positions equal to lots (invariant; contract-execution-accounting-events)

## LCL-0762 (review; maintainer)

Halving bars after the cutoff with facts unchanged preserves earlier decisions, fills, ledger and equity in the six availability scenarios with economic exposure
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0762, test-fold-availability.R: later prices leave earlier availability decisions fills ledger and equity unchanged (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0800 (review; maintainer)

Each modeled lifetime terminal choice (an exact label to last_mark, write_off or haircut, an unmatched label to the default last_permissible, a terminal known late) disposes its holding with one DISPOSITION at its declared price, basis, policy id, mark source and realized result before that pulse's strategy decision, and the run publishes exactly the pin's events, equity, completion, diagnostics and counters
Source: contracts.md#contract-availability-valuation.

- LTB-0800, test-fold-finalisation.R: each modeled terminal choice disposes its holding once, at its declared price, before that pulse's decision (reference; contract-availability-valuation)

## LCL-0801 (review; maintainer)

An unlabeled terminal, a refused terminal choice, a terminal without a permissible mark and a terminal group with one blocked member stop the run INCOMPLETE with the typed stop reason and reasons, the accepted prefix, the processed-pulse count and no DISPOSITION for any member, exactly as the pin recorded
Source: contracts.md#contract-availability-valuation.

- LTB-0801, test-fold-finalisation.R: an unlabeled, refused, unpriceable or partly blocked terminal stops typed with its prefix and disposes nothing (reference; contract-availability-valuation)

## LCL-0802 (review; maintainer)

A supported settlement fact disposes a holding at its evidenced terms before a labeled lifetime terminal of the same holding can, and a refused scheduled disposition row is a precedence barrier: the run stops typed and the lifetime path disposes nothing, exactly as the pin recorded
Source: contracts.md#contract-availability-valuation.

- LTB-0802, test-fold-finalisation.R: settlement evidence disposes before a lifetime terminal and a refused scheduled row blocks it (reference; contract-availability-valuation)

## LCL-0803 (review; maintainer)

A terminal reached while the holding is frozen resolves the declared frozen fallback: write_off disposes at zero, last_mark at the frozen close, refuse stops terminal_settlement_unsupported with the accepted prefix, with the freeze entry, disposal and exit diagnostics the pin recorded
Source: contracts.md#contract-availability-valuation.

- LTB-0803, test-fold-finalisation.R: a terminal reached while frozen resolves the declared frozen fallback (reference; contract-availability-valuation)

## LCL-0804 (review; maintainer)

Under exhausted = freeze a held mark ages from current to stale to frozen_close and back to current_close at the next bar, with cash and quantity unchanged and no transaction, freeze entry and exit as diagnostics; a persistent zero target fills only at the resumption bar and a one-shot exit is not queued; under exhausted = refuse the same holding stops valuation_horizon_exhausted with the accepted prefix and no frozen state, exactly as the pin recorded
Source: contracts.md#contract-availability-valuation.

- LTB-0804, test-fold-finalisation.R: an exhausted mark freezes and resumes without a transaction, and a refusing horizon stops typed instead (reference; contract-availability-valuation)

## LCL-0805 (review; maintainer)

Holdings with overlapping gaps freeze and resume on their own sessions, and each pulse's freeze entry and exit rows appear in the recorded group order and diagnostic sequence
Source: contracts.md#contract-availability-valuation.

- LTB-0805, test-fold-finalisation.R: holdings freeze and resume on their own sessions, in the recorded group order (reference; contract-availability-valuation)

## LCL-0806 (review; maintainer)

A lifetime terminal with no corporate-action plan disposes a position the run bought, after the fills that bought it, with the event order, cash and equity the pin recorded
Source: contracts.md#contract-availability-valuation.

- LTB-0806, test-fold-finalisation.R: a lifetime terminal disposes a position the run bought, after the fills that bought it (reference; contract-availability-valuation)

## LCL-0807 (review; maintainer)

A strategy target that increases a frozen holding refuses with ledgr_restricted_target (secondary ledgr_invalid_strategy_result) and the recorded message, the run is FAILED with that message, and no event is written
Source: contracts.md#contract-availability-valuation.

- LTB-0807, test-fold-finalisation.R: a target that increases a frozen holding refuses as a restricted target and fails the run (negative; contract-availability-valuation)

## LCL-0808 (review; maintainer)

An attempt ended by a strategy error records FAILED with the condition's message and keeps the condition for the caller; rerunning the same run ID replaces the attempt from pulse one, posts the opening positions exactly once, and publishes the pin's restarted run
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-0808, test-fold-finalisation.R: a failed attempt is recorded FAILED with its condition and the rerun replaces it from pulse one (reference; contract-persistence-fold-evidence)

## LCL-0809 (review; maintainer)

An interrupt raised inside the fold reaches the caller, the row records FAILED with 'Run interrupted before completion.', and the rerun replaces the attempt and publishes the pin's restarted run
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-0809, test-fold-finalisation.R: an interrupt inside the fold reaches the caller, records the contracted FAILED message and leaves a clean restart (negative; contract-persistence-fold-evidence)

## LCL-0810 (review; maintainer)

Repeating an achieved INCOMPLETE run ID validates its evidence and returns without a strategy call or a rewrite; with its completion row removed the repeat refuses ledgr_run_terminal_evidence_invalid with the recorded message before any deletion, and status, events and equity stay
Source: contracts.md#contract-persistence-completion-evidence.

- LTB-0810, test-fold-finalisation.R: an INCOMPLETE run is returned unchanged without replay, and its evidence is validated before any rewrite (negative; contract-persistence-completion-evidence)

## LCL-0811 (review; maintainer)

A validated execution spec with no pulses, on the fold's state axis or a reordered one, returns the pin's empty result (status, processed, state, strategy state, next event sequence, equity facts) and writes no diagnostics and no completion evidence
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-0811, test-fold-finalisation.R: a fold with no pulses returns the recorded empty result and writes no completion evidence (reference; contract-persistence-fold-evidence)

## LCL-0812 (fast; maintainer)

Merging stored and current equity evidence collapses identical overlap only; conflicting duplicates, a missing or extra pulse, non-monotone or out-of-calendar rows and rows of another run refuse with ledgr_run_terminal_evidence_invalid and their literal messages
Source: contracts.md#contract-persistence-completion-evidence.

- LTB-0812, test-fold-finalisation.R: an equity-prefix merge collapses only identical overlap and refuses every malformed prefix (negative; contract-persistence-completion-evidence)

## LCL-0813 (fast; maintainer)

A refused equity-prefix commit leaves the stored equity rows and the run status unchanged
Source: contracts.md#contract-persistence-completion-evidence.

- LTB-0813, test-fold-finalisation.R: a refused equity-prefix commit keeps the stored rows and the run status (negative; contract-persistence-completion-evidence)

## LCL-0814 (review; maintainer)

ledgr_state_reconstruct() rebuilds a declared-session run whose members miss bars (completed with a freeze, completed under a rebalance that skips an unpriced member, or stopped by a refusing horizon) on its open-session calendar through its last fully valued pulse, equal to the pin's recorded equity, and the stored run equals the pin's
Source: contracts.md#contract-result-reconstruction.

- LTB-0814, test-fold-finalisation.R: reconstruction rebuilds a declared-session run whose members miss bars exactly as the pin recorded it (reference; contract-result-reconstruction)

## LCL-0815 (review; maintainer)

Ordinary cash dividends on eight holdings bind the holding before each entitlement, beside and after the pulse's fills, and post their gross cash once at the effective close, as the corporate-action capture grows past its first blocks, exactly as the pin recorded
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-0815, test-fold-corporate-actions.R: cash dividends bind the holding before entitlement and post their gross cash once, as the capture grows (reference; contract-persistence-fold-evidence)

## LCL-0816 (review; maintainer)

A dividend posts at the pulse its clock selects: the effective close, the next open, the first pulse after late knowledge, a pulse the schedule skips, and under a declared calendar at the run-start boundary; a buy between entitlement and payment and an unheld parent receive nothing, exactly as the pin recorded
Source: contracts.md#contract-result-corporate-actions.

- LTB-0816, test-fold-corporate-actions.R: each posting clock posts at its recorded pulse: effective close, next open, late knowledge, a skipped decision pulse (reference; contract-result-corporate-actions)

## LCL-0817 (review; maintainer)

An entitlement binds the holding after the pulse's scheduled dispositions and before its fills, also on a skipped decision pulse, so a disposed and re-bought holding binds zero, exactly as the pin recorded
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-0817, test-fold-corporate-actions.R: an entitlement binds after the pulse's dispositions and before its fills (reference; contract-persistence-fold-evidence)

## LCL-0818 (review; maintainer)

Held cash, stock and mixed acquisitions dispose through one DISPOSITION each at their marks with fills before and after, security legs and a spin-off stay report-only without changing the account, and unheld facts post nothing, exactly as the pin recorded
Source: contracts.md#contract-result-corporate-actions.

- LTB-0818, test-fold-corporate-actions.R: held acquisitions dispose at their marks, security legs and spin-offs stay report-only, and unheld facts post nothing (reference; contract-result-corporate-actions)

## LCL-0819 (review; maintainer)

A held dividend under cash_amount = refuse, a held unmodeled quantity effect under unsupported_quantity = refuse and both under the strict preset stop INCOMPLETE with the typed reason before posting; report_only leaves cash and positions unchanged, exactly as the pin recorded
Source: contracts.md#contract-result-corporate-actions.

- LTB-0819, test-fold-corporate-actions.R: a refused cash amount or unsupported quantity stops typed before posting, and report_only leaves the account unchanged (reference; contract-result-corporate-actions)

## LCL-0820 (review; maintainer)

A carried test window opens with its carried FIFO lots and frozen holding and posts its pending entitlement at the bound quantity and recorded instant, exactly as the pin recorded
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-0820, test-fold-corporate-actions.R: a carried opening keeps its lots and posts its pending entitlement at the recorded quantity and instant (reference; contract-execution-walk-forward-folds)

## LCL-0821 (review; maintainer)

A knowable corporate-action fact without an event clock and an effect without an entitlement clock refuse with their recorded classes and messages, the run is FAILED with that message and nothing is posted
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-0821, test-fold-corporate-actions.R: a knowable fact without an event clock, or an effect without an entitlement clock, refuses and posts nothing (negative; contract-snapshot-point-in-time-facts)

## LCL-0823 (fast; maintainer)

A carried opening accepts several ISO 8601 UTC pending posting instants (empty or NA reads as none) and refuses one invalid instant among valid ones, or a single invalid one, with ledgr_invalid_opening and ledgr_invalid_config and the literal message
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-0823, test-fold-corporate-actions.R: a carried opening accepts many valid posting instants and refuses one invalid instant among them (negative; contract-execution-walk-forward-folds)

## LCL-0824 (review; maintainer)

No lookahead in any finalisation reference run (terminal choices and stops, settlement before lifetime, frozen fallbacks, freezes and resumptions, reconstruction inputs, the restart rerun and the INCOMPLETE repeat): halving every bar after a cutoff changes no decision made up to it (its execution fields aside) and no fill, ledger row or equity row up to it
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0824, test-fold-finalisation.R: halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it in any finalisation reference run (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0825 (review; maintainer)

No lookahead in any corporate-action reference run (dividends on every posting clock, entitlement binding, acquisitions, refused and reported quantity effects, the carried opening): halving every bar after a cutoff changes no decision made up to it (its execution fields aside) and no fill, ledger row or equity row up to it
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0825, test-fold-corporate-actions.R: halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it in any corporate-action reference run (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0826 (review; maintainer)

A dividend whose cash delta overflows refuses when P1 accepts its posting with ledgr_invalid_accounting_event (secondary ledgr_invalid_ledger_meta) and the contracted message, the run is FAILED with that message and nothing is posted
Source: contracts.md#contract-execution-accounting-events.

- LTB-0826, test-fold-corporate-actions.R: a dividend whose cash delta overflows refuses as a non-finite accounting event and posts nothing (negative; contract-execution-accounting-events)

## LCL-0827 (review; maintainer)

A run with lifetime facts and no corporate-action plan counts its held fills, with its entry events, against the capture budget: with the budget lowered to 2 events the session-4 terminal disposition refuses with ledgr_event_buffer_capacity_exceeded, and at 3 it is accepted and the strategy is reached, exactly as the pin recorded s4_life_capacity_p1_run and its control
Source: contracts.md#contract-execution-event-staging.

- LTB-0827, test-fold-finalisation.R: a lifetime-only run counts its held fills against the capture budget, so a terminal disposition over it refuses (negative; contract-execution-event-staging)

## LCL-0653 (fast; maintainer)

A context owns its alias resolver and returned feature columns; another binding and edits cannot mutate earlier reads
Source: contracts.md#contract-context-feature-resolution.

- LTB-0653, test-fold-preparation.R: binding a second context's aliases cannot change an earlier resolver (negative; contract-context-feature-resolution)

## LCL-0660 (review; maintainer)

Saved views keep the pin-recorded cash state positions bars features and unforced columns after later fills and state updates
Source: contracts.md#contract-context-pulse-data.

- LTB-0660, test-fold-context.R: saved views retain the pin's cash state positions features and unforced columns (reference; contract-context-pulse-data)

## LCL-0661 (review; maintainer)

The retained-context reference conserves cash reconciles fees and keeps positions equal to lots
Source: contracts.md#contract-context-pulse-data.

- LTB-0661, test-fold-context.R: the retained-context reference conserves cash and reconciles fees and lot positions (invariant; contract-context-pulse-data)

## LCL-0662 (review; maintainer)

Later input perturbation changes no earlier retained-context decision fill ledger or equity row
Source: contracts.md#contract-context-pulse-data.

- LTB-0662, test-fold-context.R: halving later bars leaves retained-context decisions and economics before the cutoff intact (invariant; contract-context-pulse-data)

## LCL-0663 (review; maintainer)

Non-fill position history retains the pin-recorded quantities and order across growth and publication
Source: contracts.md#contract-context-pulse-data.

- LTB-0663, test-fold-context.R: non-fill changes and growing position history preserve the pin's publication quantities and order (reference; contract-context-pulse-data)

## LCL-0664 (fast; maintainer)

A duplicate decision axis refuses before a classed target can bypass axis validation
Source: contracts.md#contract-strategy-outputs.

- LTB-0664, test-fold-context.R: a duplicate decision axis refuses before a classed target can take the fast path (negative; contract-strategy-outputs)

## LCL-0665 (fast; maintainer)

Mutating input bars positions or returned columns and hold targets cannot change the pulse view
Source: contracts.md#contract-context-pulse-data.

- LTB-0665, test-fold-context.R: editing returned columns and hold targets cannot mutate the pulse's positions or bars (negative; contract-context-pulse-data)

## LCL-0666 (fast; maintainer)

A held instrument without a permissible mark keeps an unknown holding value
Source: contracts.md#contract-context-pulse-data.

- LTB-0666, test-fold-context.R: an unpriced holding cannot acquire a fabricated holding value (negative; contract-context-pulse-data)

## LCL-0667 (fast; maintainer)

A changed or holdings-only decision axis keeps exactly its own names positions and membership
Source: contracts.md#contract-context-pulse-data.

- LTB-0667, test-fold-context.R: changing the decision axis cannot leak names or membership from an earlier context (negative; contract-context-pulse-data)

## LCL-0668 (fast; maintainer)

Growing primitive context and non-fill position history buffers preserves all earlier entries at both growth boundaries
Source: contracts.md#contract-context-pulse-data.

- LTB-0668, test-fold-context.R: growing context and non-fill history buffers cannot overwrite their earlier entries (negative; contract-context-pulse-data)

## LCL-0654 (fast; maintainer)

Feature maps refuse reserved context aliases and cross-entry alias-to-feature collisions
Source: contracts.md#contract-context-feature-resolution.

- LTB-0654, test-fold-preparation.R: feature maps refuse reserved names and aliases that name another feature (negative; contract-context-feature-resolution)

## LCL-0655 (fast; maintainer)

Invalid history fields and tolerance declarations and contradictory strict-window or tolerance declarations refuse
Source: contracts.md#contract-context-indicator-computation.

- LTB-0655, test-fold-preparation.R: invalid and contradictory indicator declarations retain the pin's refusal classes and messages (negative; contract-context-indicator-computation)

## LCL-0669 (review; maintainer)

Both supplied-opening non-fill reference runs satisfy every shared cash fee and lot invariant including dispositions
Source: contracts.md#contract-context-pulse-data.

- LTB-0669, test-fold-context.R: both non-fill references conserve cash reconcile fees and reconcile opening and disposed lots (invariant; contract-context-pulse-data)

## LCL-0670 (review; maintainer)

Later bars change no earlier decision fill ledger or equity prefix in either non-fill reference
Source: contracts.md#contract-context-pulse-data.

- LTB-0670, test-fold-context.R: halving later bars preserves both non-fill references' earlier decisions and economics (invariant; contract-context-pulse-data)

## LCL-0671 (fast; maintainer)

Unknown and retired flat context fields refuse with the pin-recorded class chains and literal messages
Source: contracts.md#contract-context-pulse-data.

- LTB-0671, test-fold-context.R: unknown and retired context names retain the pin's refusal classes and messages (negative; contract-context-pulse-data)

## LCL-0850 (fast; maintainer)

Risk caps retain exact recorded floating-point quantities, negative targets within the cap pass unchanged, and zero-equity behavior and order-sensitive long-only then max-weight application match the pin
Source: contracts.md#contract-execution-target-risk.

- LTB-0850, test-fold-risk.R: risk caps and ordered steps preserve the pin's exact quantities (reference; contract-execution-target-risk)

## LCL-0851 (fast; maintainer)

Invalid equity, a missing or nonpositive mark on a nonzero risk target, and new short exposure retain the recorded refusal class and literal message
Source: contracts.md#contract-execution-target-risk.

- LTB-0851, test-fold-risk.R: invalid risk marks, equity and new shorts retain the pin's refusal (negative; contract-execution-target-risk)

## LCL-0852 (fast; maintainer)

The fold records exact strategy and capped target quantities in decision order on the costed reference run
Source: contracts.md#contract-execution-target-risk.

- LTB-0852, test-fold-risk.R: the fold records the pin's targets before and after the binding risk cap (reference; contract-execution-target-risk)

## LCL-0853 (fast; maintainer)

An events-capable handler with opaque init and append closures refuses four captured rows beyond its entry-relative room and leaves its prefix unchanged
Source: contracts.md#contract-execution-event-staging.

- LTB-0853, test-fold-risk.R: an events-capable handler with opaque closures refuses capture beyond its entry-relative room (negative; contract-execution-event-staging)

## LCL-0860 (fast; maintainer)

Plain and helper targets normalize to the recorded exact typed vectors including axis ordering, stripped helper attributes and the empty-axis origin
Source: contracts.md#contract-strategy-outputs.

- LTB-0860, test-fold-strategy-outputs.R: plain and helper targets normalize to the pin's exact values and attributes (reference; contract-strategy-outputs)

## LCL-0861 (fast; maintainer)

Malformed, unnamed, nonfinite, incomplete, duplicate and intermediate strategy outputs retain recorded refusal classes and literal messages
Source: contracts.md#contract-strategy-outputs.

- LTB-0861, test-fold-strategy-outputs.R: malformed, incomplete and intermediate targets retain their recorded refusal (negative; contract-strategy-outputs)

## LCL-0862 (fast; maintainer)

Sizing validation preserves recorded valid/classed evidence and discards stale quantities, positions and marks exactly
Source: contracts.md#contract-strategy-outputs.

- LTB-0862, test-fold-strategy-outputs.R: valid, stale and classed sizing evidence preserves the recorded outcome (reference; contract-strategy-outputs)

## LCL-0863 (fast; maintainer)

Malformed sizing containers and columns, nonfinite requested quantities and invalid unavailable rows retain domain refusals before incidental field access
Source: contracts.md#contract-strategy-outputs.

- LTB-0863, test-fold-strategy-outputs.R: malformed sizing shape and values refuse before incidental field access (negative; contract-strategy-outputs)

## LCL-0864 (fast; maintainer)

State values, scalar broadcasts, reordered and subset patches, and typed missing resets preserve recorded exact types, attributes, full-axis names and declared defaults
Source: contracts.md#contract-availability-context-and-state.

- LTB-0864, test-fold-strategy-outputs.R: state values, broadcasts, reordered patches and missing resets preserve the pin's exact axes and types (reference; contract-availability-context-and-state)

## LCL-0865 (fast; maintainer)

Invalid state values, unknown fields, data-frame and atomic state patches retain recorded refusal classes and literal messages
Source: contracts.md#contract-availability-context-and-state.

- LTB-0865, test-fold-strategy-outputs.R: invalid state values, fields and patch containers retain their recorded refusals (negative; contract-availability-context-and-state)

## LCL-0866 (fast; maintainer)

The sizing-notice workload retains exact sizing quantities, reasons, portfolio intent and diagnostic order through its first four pulses, and exact complete fills, ledger and equity
Source: contracts.md#contract-strategy-outputs.

- LTB-0866, test-fold-strategy-outputs.R: sizing rows and portfolio intent retain the pin's values, reasons and order (reference; contract-strategy-outputs)

## LCL-0867 (fast; maintainer)

The sizing-notice reference run conserves cash, reconciles fees and keeps positions equal to their lots after every event
Source: contracts.md#contract-strategy-outputs.

- LTB-0867, test-fold-strategy-outputs.R: the sizing reference conserves cash and fees and reconciles positions with lots (invariant; contract-strategy-outputs)

## LCL-0868 (review; maintainer)

Halving later sizing-notice bars preserves earlier decisions, fills, ledger rows and equity
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0868, test-fold-strategy-outputs.R: halving later sizing bars changes no earlier decision, fill, ledger row or equity row (invariant; contract-execution-decision-and-fill-contexts)

## LCL-0870 (fast; maintainer)

Invalid fill side, quantity, price and fee retain the contracted invalid-lot-fill class and literal message without mutating the input book
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-0870, test-fold-accounting.R: invalid fill quantities, prices, sides and fees leave the input book unchanged (negative; contract-execution-fills-and-lots)

## LCL-0871 (fast; maintainer)

Exact long/short closes, over-closes including one ulp, and multiple live lots match the complete recorded books and applied rows without mutating inputs
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-0871, test-fold-accounting.R: exact closes, over-closes and multiple live lots match the pin's complete books (reference; contract-execution-fills-and-lots)

## LCL-1800 (fast; maintainer)

business objectives are deterministic all-pass plans
Source: contracts.md#contract-result-business-objectives.

- LTB-1800, test-promotion-selection-status.R: business objectives are deterministic all-pass plans (reference; contract-result-business-objectives)

## LCL-1801 (fast; maintainer)

business objectives reject unowned or malformed criteria
Source: contracts.md#contract-result-business-objectives.

- LTB-1801, test-promotion-selection-status.R: business objectives reject unowned or malformed criteria (negative; contract-result-business-objectives)

## LCL-1802 (fast; maintainer)

feature and strategy grids build deterministic cross products
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1802, test-promotion-candidate-evidence.R: feature and strategy grids build deterministic cross products (reference; contract-promotion-candidate-evidence)

## LCL-1803 (fast; maintainer)

grid filters are deliberately narrow
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1803, test-promotion-candidate-evidence.R: grid filters are deliberately narrow (negative; contract-promotion-candidate-evidence)

## LCL-1804 (fast; maintainer)

grid_cross composes namespaces and handles omitted sides
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1804, test-promotion-candidate-evidence.R: grid_cross composes namespaces and handles omitted sides (reference; contract-promotion-candidate-evidence)

## LCL-1805 (fast; maintainer)

named executable grids and baselines preserve explicit labels
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1805, test-promotion-candidate-evidence.R: named executable grids and baselines preserve explicit labels (reference; contract-promotion-candidate-evidence)

## LCL-1806 (fast; maintainer)

executable grids feed feature params to feature resolution
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1806, test-promotion-candidate-evidence.R: executable grids feed feature params to feature resolution (reference; contract-promotion-candidate-evidence)

## LCL-1807 (review; maintainer)

workers > 1 without mirai fails loudly and actionably
Source: contracts.md#contract-execution-event-staging.

- LTB-1807, test-execution-event-staging.R: workers > 1 without mirai fails loudly and actionably (negative; contract-execution-event-staging)

## LCL-1808 (review; maintainer)

worker setup dry runs report setup actions and missing packages
Source: contracts.md#contract-execution-event-staging.

- LTB-1808, test-execution-event-staging.R: worker setup dry runs report setup actions and missing packages (reference; contract-execution-event-staging)

## LCL-1809 (fast; maintainer)

rectangular strategy grids preserve row order and primitive types
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1809, test-promotion-candidate-evidence.R: rectangular strategy grids preserve row order and primitive types (reference; contract-promotion-candidate-evidence)

## LCL-1810 (fast; maintainer)

rectangular strategy-grid boundaries fail before execution
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1810, test-promotion-candidate-evidence.R: rectangular strategy-grid boundaries fail before execution (negative; contract-promotion-candidate-evidence)

## LCL-1812 (heavy_protocol; maintainer)

promoted runs write and read durable promotion context
Source: contracts.md#contract-promotion-commit.

- LTB-1812, test-promotion-commit.R: promoted runs write and read durable promotion context (reference; contract-promotion-commit)

## LCL-1813 (heavy_protocol; maintainer)

promotion context write failures warn without rolling back the run
Source: contracts.md#contract-promotion-commit.

- LTB-1813, test-promotion-commit.R: promotion context write failures warn without rolling back the run (reference; contract-promotion-commit)

## LCL-1819 (review; maintainer)

plans, experiments and runs disclose valuation and history assumptions with default markers; The experiment plan lists declared valuation and terminal assumptions with default markers; For an availability-aware run, print() shows the valuation horizon as 'valuation stale-mark horizon N sessions (default|declared)' on the Point in time line and a History policy line with price carry, output carry and segment limit each marked default or declared; summary() shows 'Stale-mark horizon' in the valuation evidence and a History Policy section; ledgr_experiment_plan() prints Valuation and History lines and adds history.price_carry, history.output_carry and history.segment_limit rows with default flags to its assumptions; print() of the experiment shows both beside the price basis; a dense run, experiment and plan show no history policy
Source: contracts.md#contract-promotion-selection-status.

- LTB-0180, test-promotion-selection-status.R: plans, experiments and runs disclose valuation and history assumptions with default markers (reference; contract-promotion-selection-status)

## LCL-1820 (fast; maintainer)

ledgr_sweep_filter preserves all candidates and criterion rows
Source: contracts.md#contract-result-business-objectives.

- LTB-1820, test-promotion-selection-status.R: ledgr_sweep_filter preserves all candidates and criterion rows (reference; contract-result-business-objectives)

## LCL-1821 (fast; maintainer)

ledgr_sweep_filter adapts all owned criterion evidence
Source: contracts.md#contract-result-business-objectives.

- LTB-1821, test-promotion-selection-status.R: ledgr_sweep_filter adapts all owned criterion evidence (reference; contract-result-business-objectives)

## LCL-1822 (fast; maintainer)

ledgr_sweep_filter fails closed on missing or mismatched evidence
Source: contracts.md#contract-result-business-objectives.

- LTB-1822, test-promotion-selection-status.R: ledgr_sweep_filter fails closed on missing or mismatched evidence (negative; contract-result-business-objectives)

## LCL-1823 (fast; maintainer)

sweep-filter evidence is rejected by selection surfaces
Source: contracts.md#contract-result-business-objectives.

- LTB-1823, test-promotion-selection-status.R: sweep-filter evidence is rejected by selection surfaces (negative; contract-result-business-objectives)

## LCL-1824 (review; maintainer)

parallel sweep constructs opening lots identically to sequential; Parallel sweep workers construct non-empty opening lot state identically to sequential execution
Source: contracts.md#contract-execution-event-staging.

- LTB-0025, test-execution-event-staging.R: parallel sweep constructs opening lots identically to sequential (reference; contract-execution-event-staging)

## LCL-1825 (review; maintainer)

parallel sweep preserves warning and failure row association
Source: contracts.md#contract-execution-event-staging.

- LTB-1825, test-execution-event-staging.R: parallel sweep preserves warning and failure row association (reference; contract-execution-event-staging)

## LCL-1826 (review; maintainer)

parallel sweep workers do not write persistent artifacts
Source: contracts.md#contract-execution-event-staging.

- LTB-1826, test-execution-event-staging.R: parallel sweep workers do not write persistent artifacts (reference; contract-execution-event-staging)

## LCL-1827 (heavy_protocol; maintainer)

parallel sweep rejects ambient RNG strategies
Source: contracts.md#contract-execution-event-staging.

- LTB-1827, test-execution-event-staging.R: parallel sweep rejects ambient RNG strategies (negative; contract-execution-event-staging)

## LCL-1828 (fast; maintainer)

parallel task interruption discards partial results
Source: contracts.md#contract-execution-event-staging.

- LTB-1828, test-execution-event-staging.R: parallel task interruption discards partial results (negative; contract-execution-event-staging)

## LCL-1829 (heavy_protocol; maintainer)

sweep candidates match persistent run and promoted run artifacts
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1829, test-promotion-candidate-evidence.R: sweep candidates match persistent run and promoted run artifacts (invariant; contract-promotion-candidate-evidence)

## LCL-1830 (heavy_protocol; maintainer)

feature-factory sweep parity covers candidate-varying feature sets and warmup
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1830, test-promotion-candidate-evidence.R: feature-factory sweep parity covers candidate-varying feature sets and warmup (invariant; contract-promotion-candidate-evidence)

## LCL-1831 (review; maintainer)

saved sweeps save, list, open, and inspect compact artifacts
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1831, test-result-fills-and-sweep-restoration.R: saved sweeps save, list, open, and inspect compact artifacts (reference; contract-result-fills-and-sweep-restoration)

## LCL-1832 (review; maintainer)

saved sweep validation fails before partial writes
Source: contracts.md#contract-persistence-current-format.

- LTB-1832, test-result-fills-and-sweep-restoration.R: saved sweep validation fails before partial writes (negative; contract-persistence-current-format)

## LCL-1833 (review; maintainer)

saved sweep open validates snapshot identity and schema compatibility
Source: contracts.md#contract-persistence-current-format.

- LTB-1833, test-result-fills-and-sweep-restoration.R: saved sweep open validates snapshot identity and schema compatibility (negative; contract-persistence-current-format)

## LCL-1834 (heavy_protocol; maintainer)

retained series match ordered-event reconstruction on R accounting
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1834, test-result-fills-and-sweep-restoration.R: retained series match ordered-event reconstruction on R accounting (invariant; contract-result-fills-and-sweep-restoration)

## LCL-1835 (review; maintainer)

reopened sweeps round-trip scalar rows, identity, and retained series
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1835, test-result-fills-and-sweep-restoration.R: reopened sweeps round-trip scalar rows, identity, and retained series (reference; contract-result-fills-and-sweep-restoration)

## LCL-1836 (review; maintainer)

saved sweeps fail closed on provenance risk drift
Source: contracts.md#contract-execution-target-risk.

- LTB-1836, test-result-fills-and-sweep-restoration.R: saved sweeps fail closed on provenance risk drift (negative; contract-execution-target-risk)

## LCL-1838 (review; maintainer)

saved sweep storage projections use canonical JSON and validate denormalized identity
Source: contracts.md#contract-execution-target-risk.

- LTB-1838, test-result-fills-and-sweep-restoration.R: saved sweep storage projections use canonical JSON and validate denormalized identity (reference; contract-execution-target-risk)

## LCL-1839 (fast; maintainer)

ledgr_sweep_retention constructs stable retention objects
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1839, test-result-fills-and-sweep-restoration.R: ledgr_sweep_retention constructs stable retention objects (reference; contract-result-fills-and-sweep-restoration)

## LCL-1840 (heavy_protocol; maintainer)

completed retention is accepted without changing scalar identity
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1840, test-result-fills-and-sweep-restoration.R: completed retention is accepted without changing scalar identity (invariant; contract-result-fills-and-sweep-restoration)

## LCL-1841 (heavy_protocol; maintainer)

completed retention exposes long and wide return series
Source: contracts.md#contract-result-return-panels.

- LTB-1841, test-result-fills-and-sweep-restoration.R: completed retention exposes long and wide return series (reference; contract-result-return-panels)

## LCL-1842 (fast; maintainer)

ledgr_return_panel constructs source-neutral return evidence
Source: contracts.md#contract-result-return-panels.

- LTB-1842, test-result-fills-and-sweep-restoration.R: ledgr_return_panel constructs source-neutral return evidence (reference; contract-result-return-panels)

## LCL-1843 (fast; maintainer)

ledgr_return_panel fails loudly on malformed input
Source: contracts.md#contract-result-return-panels.

- LTB-1843, test-result-fills-and-sweep-restoration.R: ledgr_return_panel fails loudly on malformed input (negative; contract-result-return-panels)

## LCL-1844 (heavy_protocol; maintainer)

closed-trade retention exposes deterministic minimal trade evidence
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1844, test-result-fills-and-sweep-restoration.R: closed-trade retention exposes deterministic minimal trade evidence (reference; contract-result-fills-and-sweep-restoration)

## LCL-1845 (heavy_protocol; maintainer)

retained return accessors fail loudly for unretained, missing, and failed candidates
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1845, test-result-fills-and-sweep-restoration.R: retained return accessors fail loudly for unretained, missing, and failed candidates (negative; contract-result-fills-and-sweep-restoration)

## LCL-1846 (heavy_protocol; maintainer)

retained-return panels fail closed for ragged complete grids
Source: contracts.md#contract-result-return-panels.

- LTB-1846, test-result-fills-and-sweep-restoration.R: retained-return panels fail closed for ragged complete grids (negative; contract-result-return-panels)

## LCL-1847 (review; maintainer)

xts retained-return projection labels external evidence when available
Source: contracts.md#contract-result-return-panels.

- LTB-1847, test-result-fills-and-sweep-restoration.R: xts retained-return projection labels external evidence when available (reference; contract-result-return-panels)

## LCL-1848 (review; maintainer)

return projection adapters remain optional and out of imports
Source: contracts.md#contract-result-return-panels.

- LTB-1848, test-result-fills-and-sweep-restoration.R: return projection adapters remain optional and out of imports (reference; contract-result-return-panels)

## LCL-1849 (heavy_protocol; maintainer)

retained returns keep final equity row with final-bar no-fill warning
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1849, test-result-fills-and-sweep-restoration.R: retained returns keep final equity row with final-bar no-fill warning (reference; contract-result-fills-and-sweep-restoration)

## LCL-1850 (heavy_protocol; maintainer)

wide return projections reversibly escape reserved candidate ids
Source: contracts.md#contract-result-return-panels.

- LTB-1850, test-result-fills-and-sweep-restoration.R: wide return projections reversibly escape reserved candidate ids (invariant; contract-result-return-panels)

## LCL-1851 (fast; maintainer)

ledgr_sweep_review ranks completed rows and separates issues
Source: contracts.md#contract-promotion-selection-status.

- LTB-1851, test-promotion-selection-status.R: ledgr_sweep_review ranks completed rows and separates issues (reference; contract-promotion-selection-status)

## LCL-1852 (fast; maintainer)

ledgr_temp_store returns a disposable path and clears stale files
Source: contracts.md#contract-promotion-selection-status.

- LTB-1852, test-promotion-selection-status.R: ledgr_temp_store returns a disposable path and clears stale files (reference; contract-promotion-selection-status)

## LCL-1853 (heavy_protocol; maintainer)

ledgr_sweep returns ordered summary rows without store writes
Source: contracts.md#contract-execution-event-staging.

- LTB-1853, test-execution-event-staging.R: ledgr_sweep returns ordered summary rows without store writes (reference; contract-execution-event-staging)

## LCL-1854 (heavy_protocol; maintainer)

ledgr_sweep_results has the declared column and metadata contract
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1854, test-promotion-candidate-evidence.R: ledgr_sweep_results has the declared column and metadata contract (reference; contract-promotion-candidate-evidence)

## LCL-1855 (review; maintainer)

sweep, reopened and review output preserves parameter namespaces and shows a curated view; Live, reopened and review sweep output shows compact strategy and feature parameter namespaces before candidate_id without mutating candidate rows, identity or stored parameter objects
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-1855, test-promotion-candidate-evidence.R: sweep, reopened and review output preserves parameter namespaces and shows a curated view (reference; contract-promotion-candidate-evidence)

## LCL-1856 (heavy_protocol; maintainer)

ledgr_candidate selects by label or position and handles failures
Source: contracts.md#contract-promotion-selection-status.

- LTB-1856, test-promotion-selection-status.R: ledgr_candidate selects by label or position and handles failures (reference; contract-promotion-selection-status)

## LCL-1857 (heavy_protocol; maintainer)

sweep candidate key supports later durable materialization
Source: contracts.md#contract-promotion-commit.

- LTB-1857, test-promotion-commit.R: sweep candidate key supports later durable materialization (reference; contract-promotion-commit)

## LCL-1858 (heavy_protocol; maintainer)

ledgr_promote validates same-snapshot provenance when requested
Source: contracts.md#contract-promotion-commit.

- LTB-1858, test-promotion-commit.R: ledgr_promote validates same-snapshot provenance when requested (reference; contract-promotion-commit)

## LCL-1859 (heavy_protocol; maintainer)

derived execution seeds are stable across sweep invocations
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1859, test-promotion-candidate-evidence.R: derived execution seeds are stable across sweep invocations (invariant; contract-strategy-reproducibility)

## LCL-1860 (heavy_protocol; maintainer)

ledgr_sweep captures candidate failures and stop_on_error rethrows
Source: contracts.md#contract-execution-preflight.

- LTB-1860, test-promotion-selection-status.R: ledgr_sweep captures candidate failures and stop_on_error rethrows (negative; contract-execution-preflight)

## LCL-1861 (fast; maintainer)

ledgr_sweep rejects Tier 3 strategies before candidate execution
Source: contracts.md#contract-execution-preflight.

- LTB-1861, test-promotion-selection-status.R: ledgr_sweep rejects Tier 3 strategies before candidate execution (negative; contract-execution-preflight)

## LCL-1862 (fast; maintainer)

walk-forward fold constructor validates and hashes canonical fields
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1862, test-execution-walk-forward-folds.R: walk-forward fold constructor validates and hashes canonical fields (reference; contract-execution-walk-forward-folds)

## LCL-1863 (fast; maintainer)

rolling and anchored fold lists preserve full train windows
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1863, test-execution-walk-forward-folds.R: rolling and anchored fold lists preserve full train windows (reference; contract-execution-walk-forward-folds)

## LCL-1864 (heavy_protocol; maintainer)

experiment windows validate pulse coverage and derive fold windows
Source: contracts.md#contract-execution-window-start.

- LTB-1864, test-execution-window-start.R: experiment windows validate pulse coverage and derive fold windows (reference; contract-execution-window-start)

## LCL-1865 (fast; maintainer)

walk-forward candidate identity uses canonical fields and deterministic seeds
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1865, test-execution-walk-forward-folds.R: walk-forward candidate identity uses canonical fields and deterministic seeds (invariant; contract-execution-walk-forward-folds)

## LCL-1866 (fast; maintainer)

walk-forward param grid hash excludes labels and row order
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1866, test-execution-walk-forward-folds.R: walk-forward param grid hash excludes labels and row order (invariant; contract-execution-walk-forward-folds)

## LCL-1867 (fast; maintainer)

walk-forward session IDs consume session-level identities
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1867, test-execution-walk-forward-folds.R: walk-forward session IDs consume session-level identities (invariant; contract-execution-walk-forward-folds)

## LCL-1868 (fast; maintainer)

walk-forward experiment hash excludes separately carried identities
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1868, test-execution-walk-forward-folds.R: walk-forward experiment hash excludes separately carried identities (invariant; contract-execution-walk-forward-folds)

## LCL-1869 (review; maintainer)

walk-forward orchestrates train sweeps, selected test runs, and persisted happy-path rows
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1869, test-execution-walk-forward-folds.R: walk-forward orchestrates train sweeps, selected test runs, and persisted happy-path rows (reference; contract-execution-walk-forward-folds)

## LCL-1870 (heavy_protocol; maintainer)

walk-forward exposes cadence warnings through existing metric boundaries
Source: contracts.md#contract-result-standard-metrics.

- LTB-1870, test-execution-walk-forward-folds.R: walk-forward exposes cadence warnings through existing metric boundaries (reference; contract-result-standard-metrics)

## LCL-1871 (review; maintainer)

flat-test state is explicit and marked cold-start distorted
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1871, test-execution-walk-forward-folds.R: flat-test state is explicit and marked cold-start distorted (reference; contract-execution-walk-forward-folds)

## LCL-1872 (review; maintainer)

walk-forward preserves failed train candidate score rows while selecting survivors
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1872, test-execution-walk-forward-folds.R: walk-forward preserves failed train candidate score rows while selecting survivors (reference; contract-execution-walk-forward-folds)

## LCL-1873 (review; maintainer)

walk-forward persists no-selection failure evidence
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1873, test-execution-walk-forward-folds.R: walk-forward persists no-selection failure evidence (negative; contract-execution-walk-forward-folds)

## LCL-1874 (review; maintainer)

walk-forward test-run failure preserves train rows and fails the session
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1874, test-execution-walk-forward-folds.R: walk-forward test-run failure preserves train rows and fails the session (negative; contract-execution-walk-forward-folds)

## LCL-1876 (heavy_protocol; maintainer)

walk-forward inspection helpers reopen completed and partial sessions read-only
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1876, test-execution-walk-forward-folds.R: walk-forward inspection helpers reopen completed and partial sessions read-only (reference; contract-execution-walk-forward-folds)

## LCL-1877 (fast; maintainer)

session provenance keeps the creation time of day
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1877, test-execution-walk-forward-folds.R: session provenance keeps the creation time of day (reference; contract-execution-walk-forward-folds)

