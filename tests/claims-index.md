# Claims index

Generated from tests/claims.yml and the in-file claim declarations by
`Rscript --vanilla tools/generate-claims-index.R`. Do not edit.

## LCL-0002 (fast; maintainer)

Decision-to-fill timing and the final-bar no-fill boundary
Source: contracts.md: Execution Contract.

- LTB-0002, test-fold-accounting.R: a decision on the final pulse plans no fill and records the final-pulse reason (negative; contract-execution-decision-and-fill-contexts)

## LCL-0006 (fast; maintainer)

Spot-FIFO selector equality: a spot_fifo run runs the lean R FIFO after the two admission checks (LR-25), so the fold-level comparisons show both selectors agree; compiled-kernel parity is suspended until WS14 installs or retires the compiled FIFO, and the direct ledgr_cpp_spot_fifo_batch-versus-R-kernel witnesses stay (decision 10)
Source: contracts.md: Execution Contract.

- LTB-0006, test-fold-entry.R: the spot_fifo selector equals the R FIFO fold, and the compiled kernel equals the R lot kernel on fractional books (invariant; contract-execution-compiled-accounting)

## LCL-0007 (review; maintainer)

Post-fold failure evidence and deterministic finalization resume
Source: contracts.md: Persistence Contract.

- LTB-0007, test-fold-entry.R: a failure after the fold keeps the ledger, writes no equity, marks the run FAILED, and a rerun finishes it as a clean run (negative; contract-persistence-run-lifecycle)

## LCL-0008 (review; maintainer)

Sweep identity survives persistence and supported row operations
Source: contracts.md: Sweep Promotion Contract.

- LTB-0008, test-result-fills-and-sweep-restoration.R: reopened sweeps survive dplyr and base row operations (reference; contract-result-fills-and-sweep-restoration)

## LCL-0009 (review; maintainer)

Snapshot ingestion and fill inspection preserve caller RNG state
Source: contracts.md: Strategy Contract.

- LTB-0955, test-fold-pulse-seeds.R: storage-facing exports, snapshot ingestion and fill reads included, leave the caller's RNG unchanged (invariant; contract-strategy-reproducibility)

## LCL-0010 (fast; maintainer)

Walk-forward selection rejects ineligible or invalid metric evidence
Source: contracts.md: Execution Contract.

- LTB-0010, test-walk-forward-selection.R: walk-forward selection fails closed on metric classes and eligibility

## LCL-0011 (heavy_protocol; maintainer)

Owned metrics match independent public-table calculations. Summary, completed-run comparison and run-list surfaces agree with those calculations; Sharpe uses geometric scalar risk-free conversion, closed and open-only fills retain their trade-count meaning, and grouped run-equity statistics equal the independent prior calculation at the registered scales.
Source: contracts.md: Result Contract.

- LTB-0011, test-result-standard-metrics.R: standard metrics match independent public-table oracles (reference; contract-result-standard-metrics)

## LCL-0012 (review; maintainer)

Closed durable handles remain read-only locators
Source: contracts.md: Persistence Contract.

- LTB-0012, test-persistence-durability.R: a closed durable handle stays a read-only locator that a new session reopens without running anything (invariant; contract-persistence-durability)

## LCL-0013 (review; maintainer)

Run, sweep and walk-forward production callers build their execution specs through one constructor and share ledgr_execute_fold: one fold per run or sweep candidate, and one per walk-forward training candidate and test run
Source: contracts.md: Execution Contract.

- LTB-0015, test-fold-entry.R: run, sweep and walk-forward build their execution specs through one constructor and enter one fold core (invariant; contract-execution-entry-points)

## LCL-0016 (review; maintainer)

Flat-carrier FIFO transitions preserve opening, reversal, dust, and deep-lot arithmetic, with each fill split into its close and open quantities (signed openings included), no cash computed by the kernel or charged for an opening on replay, and opening lots drained first and kept per instrument in public runs
Source: contracts.md: Execution Contract.

- LTB-0019, test-fold-accounting-replay.R: the lot kernel closes FIFO, reverses, drains deep and fractional queues and opening lots by hand arithmetic (reference; contract-execution-fills-and-lots)

## LCL-0018 (heavy_protocol; maintainer)

Prepared accounting replay is invariant across durable fetch boundaries
Source: contracts.md: Result Contract.

- LTB-0021, test-fold-accounting-replay.R: the chunked fills reader returns the whole replay's rows across its fetch boundary (invariant; contract-result-fills-and-sweep-restoration)

## LCL-0019 (heavy_protocol; maintainer)

Resume and walk-forward carry preserve lot state and opening basis
Source: contracts.md: Persistence Contract.

- LTB-0023, test-fold-accounting.R: a restart after a partial opening liquidation realizes the opening basis exactly once (reference; contract-execution-fold-carrier)

## LCL-0025 (review; maintainer)

Declared bar price basis prevents distribution double counting before execution. A declared split_adjusted basis appears in ledgr_experiment_plan(), the corporate-action summary and print() of the result; a dense snapshot without a basis runs unchanged (the LDG-3012 refusal of an undeclared basis was superseded by LDG-3013, see LCL-0230) An availability-aware experiment on a snapshot without a declared price basis runs on the split-adjusted share-unit model; the plan, the experiment print, the corporate-action summary and print() of the result label split_adjusted as an assumed default, a declared basis is labeled declared, and identity keeps the undeclared basis
Source: Equity-settlement synthesis: section 4.

- LTB-0031, test-snapshot-point-in-time-facts.R: experiment construction enforces the declared price basis (reference; contract-availability-units-and-universe)

## LCL-0026 (review; maintainer)

Corporate-action fact persistence, current-store reopening, and snapshot identity
Source: Equity-settlement synthesis: sections 3.2 and 3.6.

- LTB-0028, test-snapshot-identity.R: corporate-action rows persist, seal, and move identity (reference; contract-snapshot-identity-and-verification)

## LCL-0029 (review; maintainer)

ordinary results distinguish absent from unused facts; an unheld refused fact is counted as sealed and changes neither fidelity nor the outcome; result headlines are asset neutral without API drift; Ordinary results distinguish absent corporate-action evidence from supplied but unused facts; Bars-only output says not_supplied while dividend-only execution needs no availability setup; An unheld refused fact reads 1 in sealed_refusal_counts and 0 in refusal_counts, printed on its own Sealed refusal reasons line, and changes neither fidelity (none) nor the run outcome under the research or the strict preset; The four existing result fidelity states use the asset-neutral 'Economic events' headline while the corporate-action summary API and state vocabulary remain unchanged
Source: Equity-settlement synthesis: section 3.5.

- LTB-0034, test-fold-corporate-actions.R: ordinary results distinguish absent from unused facts (reference; contract-result-corporate-actions)

## LCL-0030 (fast; maintainer)

cash plan fixes entitlement and posts before use; The cash plan binds entitlement once and emits exactly one identified event under the selected clock
Source: Equity-settlement synthesis: section 3.4, gate cases 2, 3, 11, and 12.

- LTB-0035, test-fold-corporate-actions.R: cash plan fixes entitlement and posts before use (reference; contract-result-corporate-actions)

## LCL-0031 (review; maintainer)

public run posts one gross dividend and reports it; Public run, resume and sweep paths preserve ex-date entitlement, compiled refusal, posting order and exact dividend evidence; effective_close and next_open produce exact pulse-level cash, equity and strategy context; Bars-only output says not_supplied while dividend-only execution needs no availability setup; Entitlement, effective and knowledge clocks remain distinct under ex-date fills and late arrival
Source: Equity-settlement synthesis: section 3.4, gate cases 3 and 11.

- LTB-0036, test-fold-corporate-actions.R: public run posts one gross dividend and reports it (reference; contract-result-corporate-actions)

## LCL-0033 (review; maintainer)

Yahoo snapshot construction declares split-adjusted bars by default while retaining an explicit undeclared override
Source: LDG-2812 focused close-review correction.

- LTB-0038, test-snapshot-bar-validation.R: Yahoo snapshots preserve extracted bars and their declared price basis (reference; contract-availability-units-and-universe)

## LCL-0039 (fast; maintainer)

DISPOSITION is prepared, constrained and replays through FIFO; DISPOSITION is a first-class canonical-R accounting event admitted by the current schema with exact FIFO lot consumption
Source: Equity-settlement synthesis section 3.4; LDG-2814.

- LTB-0050, test-fold-corporate-actions.R: DISPOSITION is prepared, constrained and replays through FIFO (reference; contract-result-corporate-actions)

## LCL-0040 (review; maintainer)

terminal mark policy disposes or refuses without mutation; Terminal mark policy distinguishes bounded permissible marks, explicit expired marks and a typed no-mark stop; Terminal marks distinguish current, permitted stale and opt-in beyond-horizon evidence; Strict and research policies diverge explicitly on one held terminal; No finite terminal mark causes no mutation and no fabricated value
Source: Equity-settlement synthesis sections 3.3 and 3.4; gate cases 4 and 6.

- LTB-0051, test-fold-corporate-actions.R: terminal mark policy disposes or refuses without mutation (reference; contract-result-corporate-actions)

## LCL-0041 (review; maintainer)

acquisition composition reports four reconciled quantities; Acquisition composition reports the contractual comparison without crediting a supplied leg beside modeled disposition proceeds; report_only changes fidelity and omitted-value reporting without changing account state; Four acquisition compositions reconcile exact events, cash and signed effective-date quantities
Source: Equity-settlement synthesis sections 3.4 and 3.5; LDG-2815.

- LTB-0052, test-fold-corporate-actions.R: acquisition composition reports four reconciled quantities (reference; contract-result-corporate-actions)

## LCL-0042 (review; maintainer)

quantity refusal and transaction identity fail closed; Unsupported quantity policy refuses before mutation or records a report-only effect under one source-fact identity; report_only changes fidelity and omitted-value reporting without changing account state
Source: Equity-settlement synthesis sections 3.4 and 3.5; gate case 8.

- LTB-0053, test-fold-corporate-actions.R: quantity refusal and transaction identity fail closed (reference; contract-result-corporate-actions)

## LCL-0053 (review; maintainer)

physical recipient closure does not leak before settlement; Physical-axis closure leaves membership, pre-event cross-sectional features and fills unchanged
Source: Equity-settlement synthesis section 6, gate case 9.

- LTB-0056, test-fold-corporate-actions.R: physical recipient closure does not leak before settlement (negative; contract-result-corporate-actions)

## LCL-0061 (fast; maintainer)

ctx$tradable reports the current strategy-sizing axis
Source: Cut 9 LDG-2826.

- LTB-0061, test-fold-context.R: ctx$buyable is eligibility and not a price plane (reference; contract-context-pulse-data)

## LCL-0062 (review; maintainer)

Quarantined observations are inspectable through the snapshot handle
Source: Cut 9 LDG-2827.

- LTB-0062, test-availability-facts.R: explicit quarantine is hashed, reopenable and publicly readable as stored (reference; contract-snapshot-point-in-time-facts)

## LCL-0063 (review; maintainer)

explanation history is durable read-only evidence; fixed baskets expose canonical completion and decision evidence; Run explanation history is the ordered union of scalar explanations; A completed availability-aware run reports one typed completion answer; A scalar run explanation opens one run connection and materializes only the requested instrument's decision, execution and matching availability rows, while remaining exact with the established explanation; Incomplete and complete runs report persisted completion evidence
Source: Cut 9 LDG-2828.

- LTB-0063, test-fold-availability.R: explanation history is durable read-only evidence (reference; contract-result-completion-and-valuation)

## LCL-0067 (review; maintainer)

Composition evidence selects and decodes relevant ledger rows once
Source: Cut 9 LDG-2844.

- LTB-0068, test-corporate-action-composition.R: composition evidence is filtered and prepared once

## LCL-0069 (review; maintainer)

walk-forward preserves incomplete status when prefix metrics fail; An incomplete walk-forward test run keeps its terminal evidence when prefix metrics fail
Source: Cut 12 LDG-2845.

- LTB-0069, test-fold-availability.R: walk-forward preserves incomplete status when prefix metrics fail (reference; contract-execution-walk-forward-folds)

## LCL-0070 (review; maintainer)

Walk-forward terminal cleanup closes completed test handles without masking the original error
Source: Cut 12 LDG-2845.

- LTB-0070, test-execution-walk-forward-folds.R: terminal cleanup closes test handles without masking the terminal error (negative; contract-execution-walk-forward-folds)

## LCL-0073 (review; maintainer)

Strict expected-session feature identity survives every execution route
Source: Cut 10 LDG-2834.

- LTB-0073, test-fold-preparation.R: strict feature matrices survive every execution route (reference; contract-context-feature-resolution)

## LCL-0074 (review; maintainer)

Built-in, public TTR and custom bounded SMA agree on every route, and the published support matrix matches each form's executable history class
Source: Cut 10 LDG-2835.

- LTB-0074, test-fold-preparation.R: public TTR SMA shares the strict-window contract (reference; contract-context-feature-resolution)

## LCL-0076 (fast; maintainer)

Synthetic point-in-time inputs are deterministic, calendar-first and case-locatable
Source: Cut 11 LDG-2839.

- LTB-0076, test-snapshot-point-in-time-facts.R: PIT inputs are calendar-first and case-locatable (reference; contract-availability-fact-inspection)

## LCL-0077 (review; maintainer)

Synthetic point-in-time inputs compose through the public snapshot workflow
Source: Cut 11 LDG-2839.

- LTB-0077, test-snapshot-point-in-time-facts.R: PIT inputs seal, reopen, and run publicly (reference; contract-availability-fact-inspection)

## LCL-0078 (review; maintainer)

The committed point-in-time demo is reproducible and self-contained
Source: Cut 11 LDG-2843.

- LTB-0078, test-snapshot-point-in-time-facts.R: committed PIT inputs regenerate and compose (reference; contract-availability-fact-inspection)

## LCL-0081 (fast; maintainer)

Strategy preflight certifies self-contained strategies, and strategies using base, recommended and exported ledgr calls, as Tier 1 with no dependencies; it resolves priority symbols without eager namespace loading, stopping at the first package that has the symbol, and classifies the demo strategy as Tier 1 without loading a namespace
Source: Cut 14 LDG-2860.

- LTB-1928, test-strategy-reproducibility.R: preflight certifies self-contained strategies using base, recommended and exported ledgr calls as Tier 1, loading nothing (reference; contract-strategy-reproducibility)

## LCL-0083 (fast; maintainer)

Installed checks execute fast evidence from R CMD check's staged source package
Source: Cut 14 LDG-2865.

- LTB-0083, test-verification-release-gates.R: installed checks resolve the source package (reference; contract-verification-release-gates)

## LCL-0084 (fast; maintainer)

The strategy context has one position read surface and candidate rules use the rule family
Source: Cut 13 LDG-2851.

- LTB-0084, test-pulse-context-accessors.R: retired context names stay absent and rule hashes stay stable (reference; contract-context-pulse-data)

## LCL-0085 (fast; maintainer)

Context-first strategy entrances align once to the decision axis and apply eligibility over the whole axis
Source: Cut 13 LDG-2852.

- LTB-0085, test-strategy-context-entrances.R: context entrances bind alignment and eligibility over the axis (invariant; contract-strategy-decision-axis)

## LCL-0088 (fast; maintainer)

Exact zero weights on eligible instruments do not require a sizing close
Source: Cut 13 LDG-2854.

- LTB-0088, test-strategy-context-entrances.R: explicit zero weights never require sizing prices (reference; contract-strategy-outputs)

## LCL-0090 (fast; maintainer)

Empty axis, empty membership and explicit empty selection remain distinct helper states
Source: Cut 13 LDG-2853.

- LTB-0090, test-strategy-context-entrances.R: empty helper domains keep their distinct meanings (reference; contract-strategy-outputs)

## LCL-0093 (review; maintainer)

Lifetime inactivity is structural for features: bounded windows count expected sessions on each instrument's mask and real prints inside a known-inactive interval enter no calculation
Source: Cut 15 LDG-2866; rewritten by Cut 16 LDG-3066 under historical projection synthesis v12 Sections 4 and 6.

- LTB-0093, test-context-strict-features.R: a bounded window counts only expected sessions, and prints inside a known-inactive interval enter no calculation (reference; contract-context-strict-features)

## LCL-0094 (fast; maintainer)

Interactive pulse snapshots reproduce dense fold cash, holdings, valuation, sizing and previous state
Source: Cut 16 LDG-2868.

- LTB-0094, test-pulse-context-accessors.R: pulse snapshots match fold state and valuation (reference; contract-context-inspection)

## LCL-0097 (fast; maintainer)

Target rebalancing preserves named positions and sizes only residual capital
Source: Cut 16 LDG-2872.

- LTB-0097, test-strategy-context-entrances.R: rebalance reserves explicitly kept positions (reference; contract-strategy-outputs)

## LCL-0098 (fast; maintainer)

Missing decisions on eligible instruments require an explicit context-selection policy
Source: Cut 16 LDG-2873.

- LTB-0098, test-strategy-context-entrances.R: missing selection decisions require an explicit policy (reference; contract-strategy-outputs)

## LCL-0104 (fast; maintainer)

Pulse inspection and a run use the same fn-only feature preparation
Source: Cut 17 LDG-2876 correction.

- LTB-0104, test-fold-context.R: fn-only pulse features use the run preparation (negative; contract-context-pulse-data)

## LCL-0105 (fast; maintainer)

The feature-engine version moves when any bound value, bounded-window, output-normalisation, evidence, refusal, prepared-representation, preparation or fingerprint helper changes, so feature-engine identity covers scalar windowing and normalisation semantics
Source: Cut 17 LDG-2876 feature-engine identity correction; Cut 15 LDG-3049 retires its cache consumer.

- LTB-1723, test-context-strict-features.R: the feature-engine version moves when any value, evidence, refusal, representation or identity helper changes (invariant; contract-context-strict-features)

## LCL-0106 (fast; maintainer)

Curated result printers respect a caller-selected schema. Run-list print preserves numeric tibble data and discloses completion horizon, percent display and the full-identity footer.
Source: Cut 18 LDG-2869.

- LTB-0106, test-result-read-surfaces.R: curated result prints respect selected columns (reference; contract-result-read-surfaces)

## LCL-0107 (fast; maintainer)

The ordinary backtest print is a one-screen result read from stored evidence that leaves the handle unchanged, labels an intraday period with full UTC times and counts closed trades from the replay's closing legs
Source: Cut 18 LDG-2880.

- LTB-0107, test-fold-accounting-replay.R: a run's print is read from stored evidence, fits one screen and leaves the handle unchanged (reference; contract-result-read-surfaces)

## LCL-0108 (fast; maintainer)

Backtest summaries answer with metrics before compact unused evidence, report achieved-prefix metrics only when completion evidence says the performance is incomplete, and metrics print as a compact unit-aware table without changing data
Source: Cut 18 LDG-2881.

- LTB-0108, test-fold-accounting-replay.R: metrics print and the summary answer on one screen, results before evidence, and change nothing (reference; contract-result-read-surfaces)

## LCL-0111 (fast; maintainer)

Run metadata prints align values and bound elapsed precision
Source: Cut 18 LDG-2883.

- LTB-0111, test-result-read-surfaces.R: metadata prints align and bound elapsed precision (reference; contract-result-read-surfaces)

## LCL-0112 (fast; maintainer)

Feature-contract inspection and the contract check refuse unresolved parameterized maps and feature factories with the literal message, a pulse snapshot names a missing feature parameter by alias and argument, and a concrete map lists its exact contract rows
Source: Cut 20 LDG-2890.

- LTB-0112, test-context-inspection.R: inspection refuses unresolved parameterized maps and factories with the literal message (negative; contract-context-inspection)

## LCL-0113 (fast; maintainer)

Integer- and double-backed POSIXct bars and facts seal to one canonical snapshot identity
Source: Cut 20 LDG-2891.

- LTB-0113, test-snapshot-bar-validation.R: integer-backed POSIXct seals with canonical identity (reference; contract-snapshot-bar-validation)

## LCL-0114 (fast; maintainer)

Feature maps refuse named bundle entries whose outer aliases would be discarded, and bundles generating duplicate feature IDs name the generated ID and the prefix to change
Source: Cut 20 LDG-2892.

- LTB-0114, test-strategy-feature-maps.R: a feature map refuses a named bundle entry and duplicate generated bundle IDs, naming what to change (negative; contract-strategy-feature-maps)

## LCL-0115 (fast; maintainer)

Feature-map construction refuses missing, empty, invalid and duplicate aliases, non-indicator values, duplicate resolved feature IDs, and an alias naming another entry's concrete feature, also when a parameterized entry resolves into the collision in a run or a sweep candidate
Source: Cut 20 LDG-2894.

- LTB-0115, test-strategy-feature-maps.R: a feature map refuses missing, invalid and colliding aliases, non-indicator values and duplicate feature IDs (negative; contract-strategy-feature-maps)

## LCL-0121 (fast; maintainer)

Selections, rankings and target helpers apply eligibility and keep ineligible holdings
Source: Cut 22 LDG-2912.

- LTB-0121, test-strategy-context-entrances.R: selections, rankings and target helpers apply eligibility (invariant; contract-strategy-decision-axis)

## LCL-0122 (fast; maintainer)

The signal wrapper maps eligible instruments, holds ineligible ones and accepts an empty axis
Source: Cut 22 LDG-2909.

- LTB-0122, test-strategy-context-entrances.R: the signal wrapper maps eligible instruments and holds the rest (invariant; contract-strategy-decision-axis)

## LCL-0123 (fast; maintainer)

The context warmup form checks eligible instruments only and passes when none is eligible
Source: Cut 22 LDG-2910.

- LTB-0123, test-strategy-context-entrances.R: the context warmup form checks eligible instruments only (reference; contract-strategy-decision-axis)

## LCL-0124 (fast; maintainer)

A missing or malformed eligibility plane fails closed in every context helper
Source: Cut 22 Workstream 30 close review.

- LTB-0124, test-strategy-context-entrances.R: a malformed eligibility plane fails closed in every helper (reference; contract-strategy-decision-axis)

## LCL-0126 (review; maintainer)

No rendered article or the README shows stray console output. Article sources also follow the authored ID, chunk-header, feature-read and terminology rules; every chunk executes without error passthrough, local images resolve and published output exposes no local paths or backend startup notices.
Source: Cut 21 LDG-2899.

- LTB-0126, test-documentation-example-style.R: Article sources execute every chunk and published text follows the documentation style (reference; contract-documentation-example-style)

## LCL-0130 (fast; maintainer)

A schema catalogue is validated once per session until it changes: one DuckDB-side signature covers every normalized catalogue dimension and is not keyed by the store
Source: Cut 23 LDG-2916; amended by Cut 12 LDG-3018.

- LTB-0130, test-persistence-current-format.R: a schema catalogue is validated once per session until it changes (invariant; contract-persistence-current-format)

## LCL-0131 (fast; maintainer)

The ordinary run lifecycle (seal, experiment, run, summary, results, close, snapshot info) opens the store once per call and leaves no connection open; a held connection is reused and a borrowed one is not closed (sweeps, precompute, the data-first wrapper, walk-forward, promotion and interactive contexts are LCL-0239, review)
Source: Cut 23 LDG-2915.

- LTB-0131, test-persistence-connections.R: public calls open the store once, plus once per committed run, and leave no connection open (reference; contract-persistence-connections)

## LCL-0132 (review; maintainer)

ledgr opens a store the user holds open with their own DuckDB connection
Source: Cut 23 LDG-2917.

- LTB-0132, test-persistence-connections.R: ledgr opens a store the user holds open with their own DuckDB connection (invariant; contract-persistence-connections)

## LCL-0133 (review; maintainer)

Trusted strategy recovery resolves exactly what Tier 1 allows
Source: Workstream 15 LDG-2918.

- LTB-0133, test-strategy-provenance.R: trusted recovery verifies the hash and resolves what Tier 1 allows and nothing more (reference; contract-strategy-provenance)

## LCL-0136 (fast; maintainer)

Logical commitment is per pulse (LR-20): after each P5 the committed fill count covers that pulse's fills, two same-pulse fills publish as one block of two rows, and a two-pulse run publishes fills produced on its final processed pulse; physical writes are bounded terminal batches
Source: Cut 2 LDG-2935.

- LTB-0136, test-fold-risk.R: the fold commits each pulse's fills, writes two same-pulse fills as one block and publishes its final pulse's fills (reference; contract-execution-event-staging)

## LCL-0138 (fast; maintainer)

An exception diagnostic written after a rolled-back pulse continues the exact durable diagnostic sequence
Source: Cut 2 LDG-2936.

- LTB-0717, test-fold-publication.R: an exception diagnostic after a rolled-back pulse continues the durable diagnostic sequence (negative; contract-execution-fold-core)

## LCL-0140 (review; maintainer)

Prepared feature lookup state is owned by one sweep candidate
Source: Cut 2 LDG-2938.

- LTB-0140, test-context-feature-resolution.R: each sweep candidate prepares its own feature lookup with its own alias map (invariant; contract-context-feature-resolution)

## LCL-0142 (fast; maintainer)

Canonical ledgr SMA and returns preserve exact values and missingness on their declared required field
Source: Cut 2 LDG-2941.

- LTB-0142, test-context-strict-features.R: built-in SMA and returns keep exact values and masks on their required close field, carried or strict (reference; contract-context-strict-features)

## LCL-0143 (fast; maintainer)

Built-in certification recognizes only canonical identities and computes them with the package constructor's functions
Source: Cut 2 LDG-2941.

- LTB-0143, test-context-strict-features.R: only canonical built-ins certify as built-in, and a claimed built-in identity runs the package's functions (negative; contract-context-strict-features)

## LCL-0145 (fast; maintainer)

Declared sessions resolve local wall times in one vectorized timezone pass to the instants of the scalar resolver; session calendars are complete over the civil days, bounded by their knowledge times (or an explicit known-when-effective assumption), DST-safe in closed-day durations, and refuse ambiguous or nonexistent local times while keeping explicit instants
Source: Cut 2 LDG-2943.

- LTB-0145, test-availability-facts.R: session calendars resolve civil times to exact instants, complete, knowledge-bounded and DST-safe (reference; contract-snapshot-point-in-time-facts)

## LCL-0146 (fast; maintainer)

Membership resolution preserves complete-set, later-change and set-less precedence; through the public resolver a complete set omits an unlisted requested ID citing the set header, while a partial set leaves it unknown
Source: Cut 2 LDG-2944.

- LTB-0146, test-availability-fact-inspection.R: membership resolution applies the last complete set, later changes and set-less assertions, citing the set for omissions (reference; contract-availability-fact-inspection)

## LCL-0150 (fast; maintainer)

Constructed timestamp and non-timestamp fact corruption remains fail-closed
Source: Cut 3 LDG-2946.

- LTB-0150, test-snapshot-point-in-time-facts.R: constructed fact corruption fails at the exact boundary (negative; contract-snapshot-point-in-time-facts)

## LCL-0153 (review; maintainer)

Built-in feature inputs grow linearly with public-run history length
Source: Cut 4 LDG-2950.

- LTB-0153, test-fold-entry.R: each strict built-in feature reads its complete history once, so the work doubles exactly with the history (invariant; contract-context-strict-features)

## LCL-0154 (fast; maintainer)

EXP-scale, walk-forward long-window and terminal release cases require an explicit local release invocation: no test or hosted workflow calls the release runner or the terminal release script, the release runner refuses without its flag, and the terminal fixture's flag guard runs before the package is loaded
Source: Cut 4 LDG-2950.

- LTB-0154, test-long-window-regression-control.R: the release-only regression scripts are called from no test or workflow and refuse without the release flag (negative; contract-verification-terminal-and-snapshot-gates)

## LCL-0158 (review; maintainer)

Corporate-action terminal policy schema 2 and the valuation exhaustion choice are closed and versioned; terminal labels, choices, haircut, frozen fallback, each cash policy and the exhaustion choice enter run and experiment identity, and only the current schemas are accepted
Source: Cut 6 LDG-2953.

- LTB-0158, test-fold-finalisation.R: corporate-action and valuation-exhaustion policies are closed, versioned and identity-complete (reference; contract-config-policies)

## LCL-0162 (review; maintainer)

Every ordinary terminal choice disposes once at its declared price before the strategy decision and the run stores the policy it executed
Source: Cut 6 LDG-2955; terminal-outcomes synthesis section 7 case 2.

- LTB-0162, test-fold-finalisation.R: every ordinary terminal choice disposes once at its declared price before the decision, and stores the policy it executed (reference; contract-availability-valuation)

## LCL-0163 (review; maintainer)

Supported settlement evidence pre-empts a modeled lifetime terminal
Source: Cut 6 LDG-2955; terminal-outcomes synthesis section 7 case 1.

- LTB-0163, test-fold-finalisation.R: settlement evidence pre-empts a modeled lifetime terminal, and a refused scheduled settlement blocks the lifetime label (reference; contract-availability-valuation)

## LCL-0164 (review; maintainer)

Unsupported and unpriceable terminals stop typed, and a known-inactive holding never keeps freezing
Source: Cut 6 LDG-2955, LDG-2961; terminal-outcomes synthesis section 7 case 3.

- LTB-0164, test-fold-finalisation.R: an unlabeled, unpriceable or never-marked terminal stops typed, and a known-inactive holding never keeps freezing (negative; contract-availability-valuation)

## LCL-0167 (review; maintainer)

Frozen holdings are visible, restricted, preserved and reserved by strategy helpers
Source: Cut 6 LDG-2957; terminal-outcomes synthesis section 7 case 5.

- LTB-0167, test-fold-finalisation.R: a frozen holding is visible, restricted and carried at its frozen mark, and the helpers reserve it once (reference; contract-availability-valuation)

## LCL-0168 (review; maintainer)

A terminal reached while frozen resolves the declared frozen fallback, with evidence still first
Source: Cut 6 LDG-2958; terminal-outcomes synthesis section 7 case 6.

- LTB-0168, test-fold-finalisation.R: a terminal reached while frozen resolves its exact label or the frozen fallback, with settlement evidence still first (reference; contract-availability-valuation)

## LCL-0169 (review; maintainer)

Memory, durable reopen and resume agree across freeze, frozen terminal and resumed exit, in their events, equity, diagnostics and completion and in their terminal and valuation reports, including a durable interruption after a DISPOSITION, which resumes exactly once and reopens with the uninterrupted evidence
Source: Cut 6 LDG-2958; terminal-outcomes synthesis section 7 case 7 (events, equity and diagnostics).

- LTB-0169, test-fold-finalisation.R: memory, durable reopen and an interrupted restart agree across a freeze, a frozen terminal and a resumed exit, in their tables and reports (reference; contract-availability-valuation)

## LCL-0172 (review; maintainer)

Terminal outcomes reconcile to DISPOSITION events and name their assumption before metrics
Source: Cut 6 LDG-2959; terminal-outcomes synthesis section 4.

- LTB-0172, test-fold-finalisation.R: terminal outcomes reconcile to their DISPOSITION events and name their assumption before any metric (reference; contract-result-corporate-actions)

## LCL-0173 (review; maintainer)

Valuation evidence matches a pulse-level oracle, each frozen holding enters and leaves its freeze on its own sessions (also when one regains a close after the other), an interrupted attempt restarts to the same events, equity and diagnostics, and the frozen-worthless bound leaves metrics unchanged
Source: Cut 6 LDG-2959; terminal-outcomes synthesis section 4.

- LTB-0173, test-fold-finalisation.R: valuation evidence matches a pulse-level oracle, frozen holdings move independently, and the frozen-worthless bound leaves metrics unchanged (reference; contract-result-completion-and-valuation)

## LCL-0174 (review; maintainer)

Warnings have no materiality threshold and stay off clean, refused, evidence-only and dense runs; a run stopped because a holding never had a mark, exceeded a refusing stale horizon or became terminal without a permissible mark prints and summarizes one exact STOPPED headline with the typed reason and no CURRENT, STALE or FROZEN headline, and ledgr_valuation_summary records the same reason and instrument
Source: Cut 6 LDG-2959.

- LTB-0174, test-fold-finalisation.R: the assumption warning has no materiality threshold, a stopped run's STOPPED headline replaces every mark headline, and clean runs show neither (negative; contract-result-completion-and-valuation)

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

## LCL-0184 (review; maintainer)

Run, pulse-snapshot and sweep lifecycles use the same candidate-local singular resolver
Source: Cut 7 LDG-2962; feature-map read-surface synthesis D1 and D8.

- LTB-0184, test-context-feature-resolution.R: alias, concrete-ID and per-instrument reads agree in a run, a pulse, a sweep and a walk-forward (invariant; contract-context-feature-resolution)

## LCL-0185 (fast; maintainer)

Explicit maps cannot redefine active aliases or registered feature IDs, and no map entry's concrete ID may shadow a reserved context field
Source: Cut 7 LDG-2963; feature-map read-surface synthesis D3 and D4.

- LTB-0185, test-context-feature-resolution.R: an explicit map adds call-local aliases but cannot redefine an active alias or engine ID (negative; contract-context-feature-resolution)

## LCL-0186 (fast; maintainer)

Feature-contract inspection resolves concrete parameters through the execution resolver
Source: Cut 7 LDG-2964; feature-map read-surface synthesis D6.

- LTB-1737, test-context-inspection.R: feature params resolve contracts, checks and pulse snapshots to the same concrete aliases (reference; contract-context-inspection)

## LCL-0190 (review; maintainer)

Run-list and comparison frozen exposure uses constant grouped store reads
Source: Cut 8 LDG-2967; v0.2.2 antipattern audit F3.

- LTB-0190, test-promotion-selection-status.R: frozen flags use a constant number of grouped store reads (reference; contract-promotion-selection-status)

## LCL-0191 (review; maintainer)

Availability feature reads enforce the changing decision axis
Source: Cut 8 LDG-2967 close-review correction.

- LTB-0191, test-context-feature-resolution.R: a feature read for an instrument off the current decision axis fails, and retired readers refuse (negative; contract-context-feature-resolution)

## LCL-0192 (review; maintainer)

Dated and windowed entry points evaluate, execute and record results from the declared scoring start. The same scoring start holds for availability fills and stale valuation, starts before and between bars, persisted sweep scoring ranges and equivalent sliced/windowed executions, including final-pulse no-fill evidence.
Source: Cut 9 LDG-2969.

- LTB-0192, test-scoring-boundary.R: run, backtest, sweep, promotion and walk-forward share the scoring start (reference; contract-execution-window-start)

## LCL-0194 (fast; maintainer)

A distinct execution start is refused rather than recorded
Source: Cut 9 LDG-2969.

- LTB-0194, test-scoring-boundary.R: a distinct execution start refuses before execution (negative; contract-execution-window-start)

## LCL-0196 (review; maintainer)

Availability entry points carry fixed-window feature state from the snapshot data start into every scoring window: run, sweep with and without a precomputed payload, promotion, windowed runs and sweeps, walk-forward training and experiment-derived inspection. Fixed-basket recursive and bounded features obey the same data-start rule, and precomputation reports scoring bounds separately from warmup feasibility.
Source: Cut 9 LDG-2971; rewritten by Cut 16 LDG-3064 and decision (16).

- LTB-0196, test-scoring-boundary.R: availability features carry their state from the data start into every scoring window (reference; contract-execution-window-start)

## LCL-0198 (review; maintainer)

An early exit after run registration records FAILED, keeps the condition and leaves normal endings alone
Source: Cut 10 LDG-2975.

- LTB-0198, test-fold-finalisation.R: an error or interrupt before the fold records FAILED with its condition, which still reaches the caller (negative; contract-persistence-fold-evidence)

## LCL-0199 (review; maintainer)

An availability-aware rebalance skips and records an unpriced eligible member, caps priced members only when held skipped exposure requires it, and fails closed only without a mark
Source: Cut 10 LDG-2973.

- LTB-0199, test-fold-finalisation.R: a rebalance skips an unpriced eligible member, caps priced members only for held skipped exposure, and records each skip (reference; contract-availability-targets)

## LCL-0200 (fast; maintainer)

Walk-forward fold-selection record: previous-fold metrics, none folds in selected rows, identity of the fail policy and the current selection-source constraint
Source: Cut 10 LDG-2974.

- LTB-0200, test-run-continuity.R: a previous or none fold reports no train selection score, and the no-selection policy moves session identity only when it is not fail (reference; contract-execution-walk-forward-folds)

## LCL-0201 (review; maintainer)

A walk-forward fold without a selectable candidate reuses the previous training selection or runs no test window, and fail keeps the refusal
Source: Cut 10 LDG-2974.

- LTB-0201, test-fold-finalisation.R: a walk-forward fold without a selectable candidate reuses the latest training selection or runs no test window, and fail refuses (reference; contract-execution-walk-forward-folds)

## LCL-0205 (review; maintainer)

Rerunning an interrupted walk-forward restarts its unfinished test run and reproduces the uninterrupted session; finished test runs are reopened, not re-executed
Source: Cut 11 LDG-2980.

- LTB-0205, test-fold-finalisation.R: rerunning an interrupted walk-forward restarts its unfinished test run, and a finished session reruns by reopening (reference; contract-execution-walk-forward-folds)

## LCL-0206 (review; maintainer)

Window and precompute boundaries on the first or last sealed date resolve to that session; dates outside the range refuse and name it
Source: Cut 11 LDG-2991.

- LTB-0206, test-fold-finalisation.R: a window or precompute boundary on the first or last sealed date resolves to that session, and one outside the range refuses (reference; contract-execution-window-start)

## LCL-0207 (review; maintainer)

A restarted row posts its configured opening positions exactly once after replacing an empty CREATED, RUNNING or FAILED attempt
Source: Cut 11 Workstream 21 close-review correction.

- LTB-0207, test-fold-finalisation.R: a restart replacing an empty CREATED, RUNNING or FAILED row posts its opening positions exactly once (reference; contract-persistence-fold-evidence)

## LCL-0211 (fast; maintainer)

A memory sweep keeps only the diagnostic rows its candidate row reads and numbers them as if all rows were kept
Source: Cut 11 LDG-2985 (finding F4).

- LTB-0211, test-fold-sweeps-and-walk-forward.R: a memory sweep keeps only the diagnostic rows its candidate row reads and numbers them as if all were kept (invariant; contract-execution-event-staging)

## LCL-0213 (fast; maintainer)

Numeric pair keys keep pasted-key duplicate behavior, including NA text and fall-back timestamps
Source: Cut 11 LDG-2989 (finding F10); Cut 15 LDG-3050 retires the F6 persisted-feature half.

- LTB-0213, test-execution-identity.R: session-local pair keys keep pasted-key duplicates, including NA text and a repeated local clock time (reference; contract-json-session-local-keys)

## LCL-0219 (fast; maintainer)

Reconstruction of an INCOMPLETE availability run whose last fill executed after its last fully valued pulse succeeds and equals the stored equity; the later fill stays outside the rebuilt state
Source: Cut 12 LDG-2995, audit S2-008.

- LTB-0219, test-snapshot-open-and-trust.R: an INCOMPLETE run with a fill after its achieved end reconstructs (reference; contract-persistence-completion-evidence)

## LCL-0221 (fast; maintainer)

ledgr_facts_sessions() refuses an open session whose open or close instant falls off its session_date in the venue zone, and two open sessions sharing an open or close instant, each with its own class
Source: Cut 12 LDG-3000, audit M2.

- LTB-0223, test-snapshot-point-in-time-facts.R: session instants must fall on their date and stay distinct (reference; contract-snapshot-point-in-time-facts)

## LCL-0236 (fast; maintainer)

The dense reconstruction close map is built in one indexed pass as an instrument x pulse matrix whatever the bar order, and keeps the per-pulse checks in their original order: a wrong bar count, a missing instrument, then a non-finite close, reported at the first failing pulse
Source: Cut 12 LDG-3006, held item 1.

- LTB-0238, test-derived-state.R: the dense close map is one indexed pass with per-pulse checks in order (negative; contract-result-reconstruction)

## LCL-0257 (review; maintainer)

The current store format is identified by exactly thirty-one scalar format bindings serialized in radix key order without changing canonical_json().
Source: Cut 14 LDG-3025.

- LTB-0259, test-persistence-current-format.R: the store format is bound by thirty-one scalar constants whose JSON ignores order and collation (reference; contract-verification-store-and-codebase-gates)

## LCL-0258 (fast; maintainer)

Every non-current store marker combination refuses with one classed condition and version classification precedes fingerprint inspection; a refused store keeps its rows, markers, columns and tables, an unmarked runs table is refused before its constraints are read, and the gate reads only the markers, so a store with current markers but a missing table passes the gate and is refused by the validator.
Source: Cut 14 LDG-3025.

- LTB-0260, test-persistence-current-format.R: the store gate refuses every non-current marker state with its cause and leaves the store as it was (negative; contract-persistence-current-format)

## LCL-0259 (review; maintainer)

Only a proven-empty store is created, with the exact current catalogue and both markers committed last in one transaction.
Source: Cut 14 LDG-3025.

- LTB-0261, test-persistence-current-format.R: a store is created only when empty, in one transaction with both markers last (negative; contract-persistence-current-format)

## LCL-0260 (fast; maintainer)

Every package-owned persistent-store path, held or cached connection, caller-supplied public connection and ATTACH route reaches the current-store gate, and no compatibility helper remains.
Source: Cut 14 LDG-3026.

- LTB-0262, test-persistence-current-format.R: every persistent store route reaches the one gate, and the public run entries refuse an unmarked store without changing it (negative; contract-verification-store-and-codebase-gates)

## LCL-0261 (review; maintainer)

Public and saved-sweep validation compare every current-store table, ordered column, type, nullability, default, constraint and index with the one current schema catalogue, while ignoring objects in temporary or attached catalogs; the successful-validation signature covers the same dimensions.
Source: Cut 14 LDG-3027.

- LTB-0263, test-persistence-current-format.R: strict validation compares the complete current catalogue and stored sweep rows keep compact keys (negative; contract-persistence-current-format)

## LCL-0262 (fast; maintainer)

Stored execution records admit only the current identity, policy, sweep, retention, provenance, timing and snapshot-hash rules: validation and resume require the current integer identity rule (6 after Cut 28), causal-history identity and data.snapshot_hash, reopen requires explicit risk and corporate-action identities, missing telemetry is typed and flagged, and missing strategy provenance has its own refusal; Removed fill_model and as_tibble(type =) calls are ordinary unsupported calls, retention accepts only its current schema, metrics require an explicit kernel, and the three compatibility conditions no longer exist
Source: Cut 14 LDG-3028; pre-CRAN legacy-removal synthesis.

- LTB-0264, test-current-records.R: stored record readers are current-only (reference; contract-execution-identity)

## LCL-0264 (review; maintainer)

Canonical identity JSON and config hashes are byte-identical across process locales.
Source: Cut 14 LDG-3036; maintainer follow-up of 2026-10-14.

- LTB-0266, test-json-durable-bytes.R: identity JSON is locale-independent across processes (invariant; contract-json-durable-bytes)

## LCL-0239 (review; maintainer)

Feature-contract checks, precompute, sweeps, the data-first wrapper, walk-forward, its readers and candidates, promotion and the pulse and indicator-dev contexts open the store once per read or committed run and leave no connection open
Source: Cut 23 LDG-2915; split by LDG-3015.

- LTB-0241, test-persistence-connections.R: composite and interactive calls open the store once per read or commit and leave none open (reference; contract-persistence-connections)

## LCL-0243 (review; maintainer)

A run interrupted before the pulse that stops it, and one interrupted at its last pulse, restart to the equity, completion, ledger and diagnostics of the uninterrupted run
Source: Cut 12 LDG-2994, audit S2-002; split by LDG-3015.

- LTB-0245, test-snapshot-open-and-trust.R: interrupted availability runs restart to what the uninterrupted run stores (reference; contract-persistence-completion-evidence)

## LCL-0247 (review; maintainer)

The production rule-4 encoder reproduces the accepted conformance corpus across insertion order, fetch sizes, threads, block boundaries, Unicode, timestamps, numeric edges, populated Sydney and New York civil-time facts, ignored quarantine columns, mutations and hostile order. Rule-4 identity remains byte-exact, insertion-order independent and derived from all current persisted fact tables Rule-4 snapshot identity is independent of the accepted ts_utc input form Vectorized session construction preserves sealed snapshot identity
Source: Cut 13 LDG-3019; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0249, test-snapshot-identity.R: production rule 4 matches the registered corpus (reference; contract-snapshot-identity-and-verification)

## LCL-0248 (review; maintainer)

Every content-reading surface refuses a current-store snapshot whose row carries a missing, old or unknown hash rule instead of executing or rebuilding it
Source: Cut 13 LDG-3019; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0250, test-snapshot-identity.R: every content reader refuses a non-current hash rule (negative; contract-snapshot-identity-and-verification)

## LCL-0250 (fast; maintainer)

A complete current-rule proof is keyed by stable snapshot store, snapshot id, stored root and rule in one PID-bound private set; seal and a matching recomputation populate it, explicit validation recomputes, another locator reuses it, process-generation change clears it, in-memory stores never enter it, and snapshot info reports the current-process state
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0252, test-snapshot-identity.R: complete verification is PID-bound and truthful (reference; contract-snapshot-identity-and-verification)

## LCL-0251 (fast; maintainer)

A failed complete hash or status check removes every proof for the matching store and snapshot, preserves the corruption or status condition, and cannot reactivate an older stored-root proof after the marker is restored
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0253, test-snapshot-identity.R: failure removes every stale proof for a snapshot (negative; contract-snapshot-identity-and-verification)

## LCL-0252 (review; maintainer)

A fresh-process-equivalent run, INCOMPLETE run reopen, three-candidate sweep, walk-forward call, fact inspection and derived-state reconstruction each perform one complete snapshot verification, with no verification per candidate or fold; split-mode run, reconstruction and result-reader guards key only the snapshot store. One opened durable run handle validates one unchanged persisted diagnostic coverage/summary and store-file state at most once across every exported result table, point/history explanation, print, summary, metrics, valuation, completion and corporate-action reporting; direct internal reads, in-memory stores and explicit transactions remain cold, while changed or checkpointed state and a fresh or split-store handle still validate and refuse corrupt compact evidence
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0254, test-snapshot-identity.R: outer execution and reader calls verify once (reference; contract-snapshot-identity-and-verification)

## LCL-0254 (review; maintainer)

A serialized snapshot handle, experiment and result carry no reusable verification proof into a fresh worker; the worker starts cold and becomes warm only after its own complete verification
Source: Cut 13 LDG-3020; rfc_snapshot_verification_policy_v0_2_2_synthesis.md.

- LTB-0256, test-snapshot-identity.R: serialized research objects start cold in a fresh worker (reference; contract-snapshot-identity-and-verification)

## LCL-0255 (review; maintainer)

A sweep whose candidates resolve to exactly one feature fingerprint saves, reopens and promotes without changing candidate rows, the exact fingerprint list including classes, promotion context, provenance or retained evidence; zero- and multi-feature JSON retain their prior array bytes
Source: Cut 13 LDG-3021.

- LTB-0257, test-sweep-single-feature-persistence.R: one-feature sweeps save, reopen and promote exactly

## LCL-0256 (review; maintainer)

The independent current-schema definition exactly reproduces every normalized row of the pre-cut DuckDB catalogue before any production caller uses it
Source: Cut 14 LDG-3024.

- LTB-0258, test-persistence-current-format.R: the current schema definition matches the recorded schema-126 catalogue and a mutated definition names its changed object (reference; contract-persistence-current-format)

## LCL-0266 (review; maintainer)

Seeded and unseeded public runs and sweeps restore the caller's RNG kind and state, or its absence, after success, strategy failure and cooperative interruption (an interrupted run is FAILED); seeded sweep rows are independent of the caller's stream and equal the corresponding seeded run
Source: Cut 14 LDG-3038.

- LTB-0268, test-fold-pulse-seeds.R: seeded and unseeded runs and sweeps restore the caller's RNG on success, failure and interrupt, and seeded sweep rows ignore the caller's stream (invariant; contract-strategy-reproducibility)

## LCL-0268 (fast; maintainer)

Every top-level private helper in R has a static or resolved string caller in R or tests after exports, S3 methods and package hooks are classified separately. The same gate compares every inline schema-version literal by source file and enclosing function with its classified census and preserves the fingerprinted universe-rule constant.
Source: Cut 14 LDG-3034.

- LTB-0270, test-verification-store-and-codebase-gates.R: Private helpers have callers and schema literals keep their declared persistence boundary (invariant; contract-verification-store-and-codebase-gates)

## LCL-0269 (fast; maintainer)

Every statically recoverable public rlang abort or warning class element, including wrapper and positional forms, has both a condition-reference alias and prose description, and the executable scanner equals the report census
Source: Cut 14 LDG-3034.

- LTB-0271, test-verification-store-and-codebase-gates.R: public condition classes remain documented (reference; contract-verification-store-and-codebase-gates)

## LCL-0270 (fast; maintainer)

Every census family can represent a legitimate zero-row result without a row-bind or column-shape failure
Source: Cut 14 LDG-3034.

- LTB-0272, test-verification-store-and-codebase-gates.R: an empty census family remains a valid table (reference; contract-verification-store-and-codebase-gates)

## LCL-0274 (review; maintainer)

Registered TTR catalogue rows compute once per segment with the package constructor's functions: a definition claiming a catalogue identity cannot execute replaced bodies, environments or shadowed symbols, TTR-labelled custom definitions are refuted, the outputs of one multi-output call share one TTR call per segment, and runtime and sweep share one production path and availability engine identity
Source: Cut 15 LDG-3051.

- LTB-0276, test-fold-preparation.R: strict TTR cleanup is exact and provenance-bounded (negative; contract-context-indicator-computation)

## LCL-0277 (review; maintainer)

Each lean stage writes only the entries of its allowed-writes table over the stage_state.R read and write sets, service owners are called at their lean call sites, and each of the 13 mutation kinds is caught as a lean fixture
Source: Cut 15 LDG-3052; rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md Sections 5 and 7.

- LTB-0279, test-fold-carrier.R: each fold stage writes only its allowed state, and the phase checker catches each mutation kind (negative; contract-execution-fold-core)

## LCL-0278 (review; maintainer)

A handler failure during fold application, or a fill failure at a pulse's second fill row, publishes no partial durable execution or successful memory candidate in dense or availability mode, leaves the pulse's publication buffers unchanged, and cannot contaminate a later sweep candidate, including a memory candidate failing after a DISPOSITION, which retains no result artifact and does not harm its sibling
Source: Cut 15 LDG-3054; rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md Section 8.

- LTB-0280, test-fold-risk.R: a handler or fill fault publishes no partial durable rows and no successful candidate in either data mode (negative; contract-execution-event-staging)

## LCL-0279 (review; maintainer)

A pulse traverses the lean stages P1 to P5 in order (a Cut 28 observation point), and the plan batch, fill and rejection groups lean_plan_pulse returns keep their frozen field sets; the observe, decide, apply and commit packet field sets retire as representation-only
Source: Cut 15 LDG-3052/LDG-3054 and Cut 16 LDG-3059; Workstream 38 close-review correction F5.

- LTB-0281, test-fold-risk.R: every pulse enters P1 to P5 and E in order, and the plan batch keeps its fill and rejection field sets (reference; contract-execution-fold-core)

## LCL-0280 (review; maintainer)

availability exception stages retain baseline labels; Availability exception diagnostics retain the pre-refactor stage labels: valuation for a P2 context-build failure and accounting for a P5 state failure
Source: Cut 15 LDG-3053/LDG-3054; Workstream 38 close-review correction F2.

- LTB-0282, test-fold-availability.R: availability exception stages retain baseline labels (reference; contract-persistence-fold-evidence)

## LCL-0282 (review; maintainer)

Date-backed facts and public history boundaries resolve through exactly one declared venue session while retaining civil-date, zone, venue and calendar evidence
Source: Cut 16 LDG-3057; historical projection synthesis v12 Sections 3-4.

- LTB-0284, test-fold-preparation.R: civil fact dates retain venue resolution evidence (reference; contract-context-pulse-data)

## LCL-0283 (review; maintainer)

Trading-status corrections validate one acyclic coverage graph and apply transitive supersession before precedence
Source: Cut 16 LDG-3057; historical projection synthesis v12 Section 4.

- LTB-0285, test-fold-preparation.R: correction chains have one graph policy (reference; contract-context-pulse-data)

## LCL-0284 (review; maintainer)

Corporate-action facts use event time as assumed knowledge, retain clockless facts as audit-only and refuse knowledge without an event clock only when knowable
Source: Cut 16 LDG-3057; historical projection synthesis v12 Section 4.

- LTB-0286, test-fold-preparation.R: corporate-action clocks distinguish three cases (invariant; contract-context-pulse-data)

## LCL-0285 (review; maintainer)

The canonical history policy has independent carry stages, participates in current config identity and is never inferred from NULL at an internal boundary
Source: Cut 16 LDG-3058; historical projection synthesis v12 Sections 5-8.

- LTB-0287, test-current-records.R: history policy is canonical identity input (reference; contract-execution-identity)

## LCL-0286 (review; maintainer)

Effective and knowledge clocks remain distinct through prepared availability resolution
Source: Cut 16 LDG-3057; historical projection synthesis v12 Sections 2 and 4.

- LTB-0288, test-fold-preparation.R: effective and knowledge clocks remain distinct (invariant; contract-context-pulse-data)

## LCL-0289 (review; maintainer)

History treatment separates expectedness, raw missingness, bounded field-local input carry, output carry, calculation validity, readiness and estimator admission, and Date-valued corporate-action events resolve to an executable close distinct from open-time knowledge
Source: Cut 16 LDG-3060; historical projection synthesis v12 Sections 5 and 8.

- LTB-0292, test-fold-preparation.R: history treatment is causal, bounded and disclosed (reference; contract-context-pulse-data)

## LCL-0290 (review; maintainer)

Availability workers stage one immutable history invariant under an owner-scoped descriptor key, send only candidate-varying task payloads and stop their backend after success or worker failure
Source: Cut 16 LDG-3061; historical projection synthesis v12 Sections 2 and 9.

- LTB-0294, test-fold-preparation.R: staged history identity is exact and tasks are lean (negative; contract-context-pulse-data)

## LCL-0292 (review; maintainer)

ledgr_history_frame() returns one fresh cutoff-exact ledgr_history result for one bar field or alias-first feature with explicit full or finite lookback, admissible, decision-axis or explicit selection, finite-observation admission, compact wide or diagnostic long layout, the LDG-3060 evidence vocabulary on long requests, used_before_window and bound empty shapes; the matrix adapter keeps time and instrument provenance; late-known facts change only later reads
Source: Cut 16 LDG-3062; historical projection synthesis v12 Sections 3, 4, 5 and 10 item 2.

- LTB-0297, test-fold-preparation.R: history frame, matrix and scalar reads agree with fixture arithmetic (reference; contract-context-pulse-data)

## LCL-0293 (review; maintainer)

History requests record their finite-observation and included-instrument requirements, ledgr_passed_warmup() returns the recorded panel result without rescanning values, and estimation exclusion creates no target, position, fill, durable artifact or snapshot row
Source: Cut 16 LDG-3062; historical projection synthesis v12 Section 3.

- LTB-0299, test-fold-preparation.R: recorded readiness and estimation exclusion create no execution intent (negative; contract-context-pulse-data)

## LCL-0295 (review; maintainer)

Availability explicit precompute runs through the shared substrate and is reused only on its exact causal axis, cutoff, policy, snapshot and feature identity; stale payloads refuse before any candidate runs; repeated, earlier and reordered requests are pure; and mutated returned results change no later read, pulse or candidate
Source: Cut 16 LDG-3063; historical projection synthesis v12 Section 10 item 16.

- LTB-0301, test-fold-preparation.R: explicit precompute is reused only on its exact causal identity (negative; contract-context-pulse-data)

## LCL-0296 (review; maintainer)

Experiment-derived pulse inspection runs P1 and P2 only, writes no durable row, gives the context no experiment or policy, is called by no package code besides ledgr_pulse_snapshot() and by no documented strategy body, and is refused for dense experiments while the snapshot-and-universe form keeps its dense behavior without history
Source: Cut 16 LDG-3063; historical projection synthesis v12 Section 8; Cut 16 decision 10.

- LTB-0302, test-fold-preparation.R: pulse inspection is external, P1/P2-only and gated to availability (reference; contract-context-inspection)

## LCL-0297 (review; maintainer)

Under carry_test_state an availability walk-forward is one economic chain: each non-final test run executes its last decision at the next session open, and the next window opens from post-fill cash, positions, FIFO lots, every corporate-action row bound but settled later (cash entitlements, dispositions and quantity effects, including rows known only in a later window) and frozen holdings; the chain equals one run on fills, corporate-action postings and dispositions, refusal stops, marks, equity, availability planes and decision diagnostics, ledger reconstruction agrees, and standalone and flat windows keep the terminal rule
Source: Cut 16 LDG-3064; historical projection synthesis v12 Sections 2 and 8; Cut 16 decision 8.

- LTB-0303, test-fold-preparation.R: carry_test_state windows are one economic chain equal to one run (reference; contract-context-pulse-data)

## LCL-0298 (review; maintainer)

Runs, sweeps, explicit precompute, promotion, run and sweep windows and pulse inspection retain data-start feature and mark values while scoring from their own start; promoted availability pins the stale mark's age and source, ledger reconstruction pins the same equity value, walk-forward pins feature history, and one substrate serves a walk-forward session
Source: Cut 16 LDG-3064; historical projection synthesis v12 Section 2.

- LTB-0304, test-fold-preparation.R: scoring starts retain data-start feature and mark values (negative; contract-context-pulse-data)

## LCL-0299 (review; maintainer)

Rolling and anchored calendar-month folds anchored on 2019-12-31 derive every boundary from the anchor and clamp to month end, with no day drift and no pulse gap across twelve folds
Source: Cut 16 LDG-3064; historical projection synthesis v12 Section 8 and Section 10 item 11.

- LTB-0305, test-history-continuity.R: calendar-month folds derive every boundary from the anchor (reference; contract-execution-walk-forward-folds)

## LCL-0301 (review; maintainer)

Indicator definitions carry exact bounded or history-dependent declarations: built-ins and registered TTR forms take package catalogue rows keyed by function, output and algorithm-changing argument; contradictions and invalid declarations refuse with classed conditions; undeclared custom and unregistered TTR forms are disclosed as history-dependent; required-field admission tests only declared fields and names each blocking field; and every catalogue row is certified on hostile fixtures; an undeclared custom definition runs as history-dependent segments in an availability experiment
Source: Cut 16 LDG-3065; historical projection synthesis v12 Section 6.

- LTB-0307, test-context-indicator-computation.R: indicator history declarations are exact catalogue rows, refuse contradictions and default to history-dependent (reference; contract-context-indicator-computation)
- LTB-0308, test-context-indicator-computation.R: every catalogue row is prefix-invariant on hostile fixtures, bounded rows window-exact and dependent rows stateful (invariant; contract-context-indicator-computation)

## LCL-0302 (review; maintainer)

Rule-4 availability-aware feature identity and the stored availability config bind history class, gap behavior, required fields, input-carry family, tolerance, requires_bars, stable_after, TTR version and algorithm arguments while display-only declaration provenance and labels do not, dense fingerprints stay unchanged, and the final rule-4 feature and config golden fixtures are pinned
Source: Cut 16 LDG-3065; historical projection synthesis v12 Section 9.

- LTB-0309, test-context-indicator-computation.R: rule-4 feature identity binds every calculation-affecting declaration and matches the recorded hashes (reference; contract-context-indicator-computation)

## LCL-0303 (review; maintainer)

Bounded indicators use their last requires_bars expected sessions and history-dependent indicators run once per treated segment and restart after a gap, across built-in, TTR single-output, TTR multi-output, algorithm-variant and custom fn, series_fn and paired definitions, with default carry, explicit no-carry, carry expiry, required-field admission, return-family exclusion, inactive-interval prints and late-known lifetime facts
Source: Cut 16 LDG-3066; historical projection synthesis v12 Sections 4-7.

- LTB-0310, test-context-strict-features.R: bounded and history-dependent indicators compute over treated segments with the lifetime mask knowable at each pulse (reference; contract-context-strict-features)

## LCL-0304 (review; maintainer)

Feature evidence keeps raw missingness, input carry, required-field admission and its blocking field, readiness, calculation validity, output carry with source age, exclusion reasons and carried-input share as separate, independently observable planes; history frames report the same planes, identically on the run, sweep and explicit-precompute routes; the frame reader separates outside_calculation, required_input_missing, carried_input_excluded, not_ready, output_carried, output_carry_expired and calculation_non_finite, agrees with the internal per-instrument reader, and limits input carry to the definition's own required fields
Source: Cut 16 LDG-3066; historical projection synthesis v12 Sections 5, 6 and 10 group 6.

- LTB-0311, test-context-strict-features.R: raw missingness, input carry, admission, readiness, validity and output carry are separate planes on every route (reference; contract-context-strict-features)

## LCL-0305 (review; maintainer)

Feature values reach strategies byte-identically through a public run, a sequential sweep and a two-worker sweep, and a custom bounded mismatch refuses with the same class on each route before a candidate runs
Source: Cut 16 LDG-3066; historical projection synthesis v12 Sections 7 and 10.

- LTB-0312, test-context-strict-features.R: feature values reach strategies byte-identically, and a refusal keeps its class, in a run, a sweep and two workers (invariant; contract-context-strict-features)

## LCL-0306 (review; maintainer)

A custom definition declaring input_carry = excluded never consumes a policy-carried price while its undeclared twin does; the undeclared default is disclosed; the declaration enters rule-4 feature identity but not the dense fingerprint; and declaring a family on a built-in or registered TTR row refuses before execution
Source: Cut 16 LDG-3065 and LDG-3066; Cut 16 decision (13), 2026-10-18.

- LTB-0314, test-context-indicator-computation.R: a custom input_carry = excluded declaration never consumes a carried price and enters rule-4 identity (reference; contract-context-indicator-computation)

## LCL-0307 (review; maintainer)

Availability-aware feature preparation refuses a definition whose value at a sampled position changes when recomputed from the history ending there, for series_fn and fn-only definitions, before any run strategy call, sweep candidate or precompute payload; fn-only bounded definitions receive exactly requires_bars rows; valid custom, built-in and series_fn definitions pass unchanged; sweep and precompute refusals write nothing and a durable run refusal is recorded FAILED with no ledger or equity row (Cut 16 decision 18)
Source: Cut 16 LDG-3067; v12 Section 6 causality and Section 10 test 8.

- LTB-0315, test-context-feature-path.R: preparation refuses a definition that reads later history, before any strategy call, candidate or payload (negative; contract-context-feature-path)

## LCL-0308 (review; maintainer)

The causality checker probes one instrument per concrete definition, including built-ins and catalogue rows, at no more than four fixed deterministic positions (first, last and two interior thirds of the calculated cells with later history), so its prefix recomputations do not grow with history length or instrument count, and the probe is the instrument with the most calculated cells
Source: Cut 16 LDG-3067; v12 Section 6 (causality checks may not turn into quadratic all-prefix validation).

- LTB-0316, test-context-feature-path.R: the causality check probes one instrument per definition at no more than four fixed positions (invariant; contract-context-feature-path)

## LCL-0309 (review; maintainer)

A custom bounded definition supplying fn and series_fn is refuted at the sampled positions, exactly unless a fingerprinted nonzero tolerance is declared, naming the definition, instrument and session; a history-dependent pair is not refuted; built-ins and catalogue rows never call fn for runtime refutation
Source: Cut 16 LDG-3067; v12 Section 6 window-versus-prefix refutation.

- LTB-0317, test-context-feature-path.R: a custom bounded fn/series_fn pair is refuted at the sampled positions unless a tolerance is declared (negative; contract-context-feature-path)

## LCL-0312 (review; maintainer)

Feature input carry never crosses a terminal interval, even after a relisting, and a terminal interval ends bounded windows and segments: after every relisting, not only the first, a bounded or history-dependent definition restarts and is ready only after its rows from the relisting; the internal reader's carried-input window counts follow the same rule
Source: WS43 close review 43 F4; Cut 16 decision (20); WS41 sticky terminal barrier.

- LTB-0320, test-context-strict-features.R: a terminal interval ends feature carry and bounded windows, after every relisting (reference; contract-context-strict-features)

## LCL-0313 (review; maintainer)

A custom indicator whose id matches a built-in pattern (sma_<n>, return_1) runs its own function in dense and availability-aware public runs and is never replaced by the built-in; the built-ins under the same ids still compute their own values; in a default session and in either call order (built-in and custom sma_3), with runs, sweeps and two-worker sweeps never writing the session indicator registry and an explicit user registration of sma_200 left unchanged by a run; two different definitions under one id in one experiment refuse; a stored fingerprint matching neither the built-in nor a resolvable indicator refuses with ledgr_run_hash_mismatch, and a reopened config without the carried indicators whose stored fingerprint differs from the registered definition refuses with ledgr_run_hash_mismatch
Source: WS43 close review 43 F3; Cut 16 decision (19).

- LTB-0321, test-fold-preparation.R: a custom indicator with a built-in id runs its own function (negative; contract-context-indicator-computation)

## LCL-0314 (review; maintainer)

used_before_window is TRUE when any returned feature value used history before the returned window: an output-carried value whose source precedes the window, a value computed from a carried input whose source precedes the window, a bounded window that spans a lifetime-inactive interval, and a bounded value with stable_after > requires_bars whose segment readiness began before the window; it is FALSE when every value's dependency lies inside the window
Source: WS43 re-review 1 R2; contracts.md Inspection (used_before_window).

- LTB-0322, test-fold-preparation.R: used_before_window reports every returned value that used earlier history (reference; contract-context-indicator-computation)

## LCL-0322 (fast; maintainer)

The history substrate holds no diagonal expected, halted, missing-bar or inactive-print plane, no gap_type or is_synthetic bar plane, no unread families, universe_rule or valuation_policy field and one session calendar, and stores no membership or trading-status segments (only their per-instrument counts) and none of the five compilers that built them (Cut 16 decision 22); the fold keeps no per-pulse bar packet: it reads the prepared bar planes by index and feeds the flat current-pulse columns without a frame; the provider has no bar-history closure; candidate tasks and the staged invariant carry no precomputed_features object; readers that need only the session calendar compile no provider
Source: Cut 16 LDG-3075; Cut 16 decision (17); history_representation_map.md Section 3.

- LTB-0332, test-fold-preparation.R: removed history representations stay removed (negative; contract-context-pulse-data)

## LCL-0324 (review; maintainer)

The fact compilers that remain under every LDG-3075 segment option agree with their canonical resolvers on random families: the per-instrument (L-2) and sparse (L-3) two-clock lifetime compilers and the terminal compiler (T-1) against ledgr_history_lifetime_resolve_applicable() at every observation and at cutoffs on, between and after sessions; the provider plan's diagonal lifetime state, terminal label and winner (L-4) and status (S-3) against the canonical lifetime and status rules; and the prepared membership cursor (M-2) against ledgr_membership_resolve_prepared() for complete, incomplete and lagged headers mixed with interval rows, read forward, backward and shuffled; Availability execution has one immutable causal-history substrate with separate observation and knowledge clocks, exact winning evidence, per-instrument segment compilation for status, lifetime, terminal and interval-only membership, linear complete and incomplete membership advancement, one unsplit bars frame, path-identical observation planes and one fold history reader built at entry, with the stages reading prepared planes by index
Source: Cut 16 LDG-3076; history_representation_map.md Section 2 (fast-path rule).

- LTB-0334, test-fold-preparation.R: surviving fact compilers match the canonical resolvers on random families (invariant; contract-context-pulse-data)

## LCL-0326 (review; maintainer)

A snapshot whose membership, trading-status or lifetime facts include one with no knowledge time is refused with ledgr_fact_knowledge_missing (naming the family) by ledgr_run, ledgr_sweep, ledgr_precompute_features, ledgr_walk_forward and experiment-derived ledgr_pulse_snapshot, and no run, ledger event, sweep or walk-forward session row is written
Source: Cut 16 decision (23); WS46 close review F1.

- LTB-0336, test-fold-preparation.R: facts without a knowledge time are refused before any side effect (negative; contract-context-pulse-data)

## LCL-0327 (review; maintainer)

Membership segment counts equal the canonical two-clock count for every shape, including same-clock families whose facts take effect between the same two sessions; a literal family the removed same-clock counter undercounted (3 and 2) counts 4 and 3 and is refused at limit 3 with a literal message; a literal tie family (a complete and an incomplete set with identical clocks between two sessions) counts 2 per instrument and runs at limit 2; a literal family of four complete sets sharing one knowledge time counts 4 per instrument, runs at limit 4 and is refused at limit 3; Membership and trading-status segment counts derived without stored segments equal, per instrument, the fact counts, segment counts, ratios and limits the BASE b9d098c8 compilers stored, for complete, incomplete, mixed, interval-only and lagged membership families and for one-fact and multi-fact status families; a declared segment_limit breach refuses with the same condition class, message and fields; a whole substrate refuses with the same first family and instrument; and literal one-fact and multi-fact status families pin their counts and default limits max(4 * facts, 16). Same-clock membership is compared with the canonical resolver by LTB-0337 under Cut 16 decision (24).
Source: Cut 16 decision (24); WS46 close review F3.

- LTB-0337, test-fold-preparation.R: every membership shape is counted canonically (reference; contract-context-pulse-data)

## LCL-0341 (review; maintainer)

Trading-status correction lineage gives exactly the literal supersession ancestry on randomized forests, refuses every closed chain, returns the trivial numbering without supersession, and is built once per family: once for a corrected family at construction or at civil resolution, never for a family without supersession
Source: Cut 16 LDG-3073 (WS45 item 1); Cut 16 antipattern review finding 11.

- LTB-0351, test-snapshot-point-in-time-facts.R: Correction lineage matches the ancestry oracle and is constructed once per corrected family (reference; contract-snapshot-point-in-time-facts)

## LCL-0342 (review; maintainer)

With supersession present, the tied-source conflict validator refuses exactly when two rows of one instrument, source and precedence assert different statuses over overlapping half-open intervals without either superseding the other
Source: Cut 16 LDG-3073 (WS45 item 1); optimization coding style shape 6.

- LTB-0352, test-snapshot-point-in-time-facts.R: tied-source conflicts with corrections equal a pairwise ancestry oracle (reference; contract-snapshot-point-in-time-facts)

## LCL-0344 (review; maintainer)

A fact family edited after construction is refused identically whether or not the bundle holds civil evidence: an edited exact family is refused by bundle validation with or without a civil family beside it, an edited family awaiting civil resolution is refused when bundled, and an edited sessions family is refused before a Date family resolves against it (close review 45 F2)
Source: Cut 16 LDG-3073 (WS45 item 3); Cut 16 antipattern review finding 13.

- LTB-0354, test-snapshot-point-in-time-facts.R: an edited family is refused whatever else the bundle holds (negative; contract-snapshot-point-in-time-facts)

## LCL-0345 (review; maintainer)

Mixed Date and POSIXct clocks are validated on resolved instants: a Date entitlement whose session close follows a same-day POSIXct effective time refuses (the former false accept), a POSIXct entitlement before a same-day Date effective close is accepted (the former false refusal), and a Date interval end resolves to its session open before it is compared with a POSIXct start
Source: Cut 16 LDG-3073 (WS45 item 4); Cut 16 antipattern review finding 15.

- LTB-0355, test-snapshot-point-in-time-facts.R: mixed Date and POSIXct clocks are validated on resolved instants (reference; contract-snapshot-point-in-time-facts)

## LCL-0346 (review; maintainer)

one known-when-effective rule follows the entitlement and knowledge clocks; one known-when-effective rule follows decisions 11 and 27; One known-when-effective rule: a corporate-action row with an event clock and no knowledge clock is known when its event (effective, else entitlement) becomes effective; a Date event is known at its declared session open and stays effective at its close; a POSIXct event is known at its instant; a supplied knowledge time is never replaced; the sealed row keeps those instants and a run posts the cash on the entitlement session without a late arrival
Source: Cut 16 LDG-3073 (WS45 item 5); Cut 16 decisions (11), (12) and (27).

- LTB-0356, test-fold-corporate-actions.R: one known-when-effective rule follows the entitlement and knowledge clocks (reference; contract-snapshot-point-in-time-facts)

## LCL-0347 (review; maintainer)

A complete cash_acquisition, stock_acquisition, mixed_acquisition or spin_off row with an effective clock and no entitlement clock refuses with ledgr_corporate_action_entitlement_missing at the pulse it would act on, carrying its fact, instrument, subtype, effective and knowledge clocks, in a single availability run, in the carried walk-forward chain (including a row effective in one window and known in the next) and in a dense run, and posts no disposition. A complete ordinary_cash_dividend row with an effective clock and no entitlement clock refuses with ledgr_corporate_action_entitlement_missing in a single availability run, in the carried walk-forward chain when its effective and knowledge clocks fall in different windows, and in a dense run
Source: Cut 16 LDG-3073; Cut 16 decision (28).

- LTB-0357, test-snapshot-point-in-time-facts.R: An effective event without entitlement refuses before it can post (negative; contract-snapshot-point-in-time-facts)

## LCL-0348 (review; maintainer)

Under knowledge = assume_effective, membership intervals, membership snapshots, trading status and lifetime keep a supplied POSIXct knowledge time beside a Date effective time, with no knowledge civil label, and fill only a missing knowledge time from the effective time, which then resolves to the effective session's open
Source: Cut 16 LDG-3073; Cut 16 decision (32).

- LTB-0358, test-snapshot-point-in-time-facts.R: Assumed effective knowledge fills only missing knowledge times (reference; contract-snapshot-point-in-time-facts)

## LCL-0350 (review; maintainer)

Membership-snapshot headers are ordered by resolved effective and knowledge times after civil resolution: a set with an assumed POSIXct knowledge time precedes a set whose Date knowledge resolves to the later session open, whatever the input order
Source: Cut 16 LDG-3073 item 4; Cut 16 decision (34); close review 45 F1.

- LTB-0360, test-snapshot-point-in-time-facts.R: Snapshot headers follow resolved knowledge times (reference; contract-snapshot-point-in-time-facts)

## LCL-0361 (review; maintainer)

ledgr_strategy_preflight(), a best-effort static check (decision 30), classifies as tier_3, with a reason naming the access, a strategy that: extracts a literal private context field name with $, @, [[ or [ on any object (ctx$.history, an aliased context, ctx@.notes, ctx$.notes written); names a future-bearing carrier anywhere, as a string (getElement, .subset2, mget, a name in a variable) or as a symbol, including inside quote(), bquote() and substitute() (do.call(with, ...), do.call(evalq, ...)); names a non-exported ledgr object as a symbol (also quoted; not as the member after $ or @ and not a name the body binds itself) or as ledgr:::name; uses an environment-reaching function (environment(), parent.frame(), sys.function(), asNamespace(), getNamespace(), getFromNamespace(), getAnywhere(), get0(), mget(), body<-, formals<-, as.function(), unserialize() and rlang equivalents such as ns_env(), fn_env() and fn_body<-), whether called (also attached), qualified, assigned through with or without a package prefix (base::body(f) <-, base::formals(f) <-, rlang::fn_body(f) <-), passed as a value, extracted and called (baseenv()$environment(...), [[ 'environment' ]](...)) or named as a string or member in a functional's function slot (lapply, sapply, Map, match.fun, do.call); or calls substitute() with an environment or list or bquote() with where, by name or position. ledgr_run(), ledgr_sweep() and ledgr_walk_forward() refuse such a strategy with ledgr_strategy_tier3 and leave every store table's row count unchanged. Public reads, the history API, a qualified exported ledgr helper, a strategy's own dot-prefixed data (list $.fitted, data frame .pred, lm $.fitted), strings naming pulse-local private fields (.notes, .positions) an ordinary field, column or label called environment (also as data handed to tapply, sapply, lapply or mapply outside the function slot), the strategy's own names equal to ledgr internals (config_hash, res$config_hash, compute_sharpe_ratio, snapshot_state) and bquote() splicing without an environment stay tier_1 as at BASE, a package-qualified call stays tier_2, and the private field list covers every dot-prefixed field the package places on a context
Source: Cut 16 LDG-3072; WS42 close review F4; close review 44a F1 and F2; re-review 1 R1-R3; re-review 2 S1-S4; Cut 16 decision (30).

- LTB-0371, test-strategy-private-context.R: strategy preflight refuses private context internals before any side effect (reference; contract-strategy-reproducibility)

## LCL-0382 (fast; maintainer)

The canonical carry rule is one calculation, ledgr_history_input_carry_calculation(), returning only the treated value, the input-carried flag and the positions its manifestation needs; ledgr_history_input_carry() manifests evidence from it; feature preparation never calls the manifestation when output carry is off; and carry disclosure survives on the production evidence path (a level definition flags the carried input, a return definition reports carried_input_excluded)
Source: Cut 16 LDG-3079; Cut 16 decision (25); cut16_architecture_audit.md F02.

- LTB-0392, test-result-read-surfaces.R: feature inputs take the narrow carry calculation and keep carry disclosure (reference; contract-context-pulse-data)

## LCL-0397 (review; maintainer)

ledgr_history_info() returns a ledgr_history_info list with the result's source, cutoff, data and window starts, requested and available lookback, selector, recorded sample and panel requirements, readiness, layout, used_before_window, included and excluded instrument IDs, the selection table as a tibble, policy identity and snapshot hash, after the same structural consistency check as ledgr_history_matrix(); print() of a ledgr_history names it in a footer; ledgr_align_weights(solution, history) turns an unnamed vector (matrix column order), a named vector in any order or a one-column or one-row matrix into ledgr_weights named by the included instruments and refuses a wrong length, wrong or duplicated names, a wider matrix or non-numeric input with ledgr_weight_alignment_mismatch, matching three cyclically named weights by name; excluded_ids lists only requested instruments (an inadmissible instrument the admissible selector did not request is not listed); ledgr_passed_warmup() accepts structurally intact history frames and matrices, registered ledgr transformations drop provenance, and attribute-preserving transformations are not authenticated; a strategy using all three is tier_1 and its weights reach ledgr_target_rebalance(); ledgr_align_weights() takes the solution first, so it pipes and takes named arguments with origin ledgr_align_weights; a missing (empty or NA) name among named weights refuses with ledgr_weight_alignment_mismatch, also ledgr_invalid_args; a three-dimensional array and character input are alignment mismatches; a missing or non-finite weight in an aligned solution refuses with ledgr_invalid_strategy_type and never with the alignment class; the history is validated before the solution
Source: Cut 16 LDG-3071 (API items added 2026-10-20).

- LTB-0407, test-public-name-shapes.R: history results expose their requirements, align solver weights by name and share one readiness decision (reference; contract-context-inspection)

## LCL-0399 (review; maintainer)

On a fixture whose lifetime-inactive interval (sessions 5-6) becomes known at session 7, history reads match a hand oracle: before knowledge every session is expected, a missing close carries (43, age 1), and SMA(2) reads NA, 42, 43, 46.5, 52.5, 58; from session 7 the interval's prints stay readable as inactive_interval_print with barrier lifetime_inactive and are never valid, earlier expected cells keep their values, and SMA(2) at session 7 spans the interval to session 4 (59) and is 72 at session 8; scalar and vector reads agree; with input carry disabled the missing close is raw_missing, the SMA reads NA, 42, NA, NA, 52.5, 58 and 59 at session 7; with output carry alone only the session whose own input is missing is filled (42, age 1); the session-6 results are byte-identical after later reads; and feature history is a vintage view (Cut 16 decision 29): after knowledge the interval's feature cells keep their at-pulse values (52.5, 58) and evidence (expected, valid, every plane identical to the session-6 read) while bar history restates them as inactive prints.
Source: Cut 16 LDG-3068; v12 Section 10 item 15; Cut 16 decision (29).

- LTB-0409, test-fold-preparation.R: a late-known lifetime fact changes later reads only, against a hand oracle (negative; contract-context-pulse-data)

## LCL-0400 (review; maintainer)

At sessions 6, 7 and 8 of the late-known lifetime fixture, ledgr_run(), ledgr_sweep(), ledgr_sweep() with an explicit ledgr_precompute_features() payload, the test windows of a two-fold carried ledgr_walk_forward() and experiment-derived ledgr_pulse_snapshot() each return the hand-oracle close history, SMA(2) frame values, matrix with ISO row and instrument column names, scalar ctx$feature(), ctx$vec$feature() and current close; ledgr_run(), ledgr_sweep() with and without an explicit precompute, run and sweep windows and experiment-derived ledgr_pulse_snapshot() read one causal history at every cutoff: bar, feature, mask, treatment and exclusion planes agree, inspection equals the first pulse of a run starting at the cutoff including P1 corporate-action settlement, and the experiment alone configures inspection
Source: Cut 16 LDG-3068; v12 Section 10 items 2, 9 and 15.

- LTB-0410, test-fold-preparation.R: every entry point and read surface agrees with the hand oracle at one cutoff (reference; contract-context-pulse-data)

## LCL-0401 (review; maintainer)

Under split_adjusted, a cash dividend entitled before a 2:1 split is credited as gross_cash_per_parent_unit times the held split-adjusted quantity, with nothing converted at the split: 0.50 per adjusted share on 10 shares posts 5 at its entitlement session and cash stays 1005 with no fill or position change across the split; the same dividend supplied as 1.00 per as-traded share posts 10, twice the economic amount
Source: Cut 16 LDG-3068 (added 2026-10-20).

- LTB-0411, test-history-integrated-proof.R: a cash dividend is credited per split-adjusted share across a split (reference; contract-context-pulse-data)

## LCL-0403 (review; maintainer)

On a fixture with an inactive interval learned at a session open, a delisting learned exactly at a pulse instant and a later relisting, feature history read at the last cutoff keeps every cell as computed at its own pulse (values NA, 40, 42, 45, 45, 52, 57, NA, NA, NA, 85, 95, the at-pulse expected mask, reasons and a sticky terminal barrier from the knowledge pulse on), each cell equal to the cell read at its own pulse, while bar history is restated with the cutoff's knowledge; and a three-session read whose last bounded value (59) used a session before the window reports used_before_window under each cell's own mask
Source: Cut 16 LDG-3068; Cut 16 decision (29); close review 44a F5.

- LTB-0413, test-fold-preparation.R: vintage feature evidence follows each pulse's knowledge at a pulse-instant fact, a relisting and the bounded reach (reference; contract-context-pulse-data)

## LCL-0425 (review; maintainer)

On a fixture where CCC moves as three times AAA's return plus a small term, the unconstrained minimum-variance weight of CCC is negative; the independently enumerated long-only solution gives CCC zero weight, sums to one and matches the strategy's targets within one share, while clipping and renormalizing the unconstrained solution gives targets more than one share away. Before a complete sample the strategy returns the exact hold vector with insufficient_sample, and a declared one-instrument minimum solves; without input carry, missing DDD sessions make its window incomplete, so the one return-matrix read excludes DDD, which gets a zero target while AAA, BBB and CCC get positive ones; on the weekday fixture from Wednesday 13 January 2021 the month-start schedule decides only on 2021-02-01, 2021-03-01 and 2021-04-01 with one rebalanced reason each (kept after reopen) and every other pulse a scheduled skip, fills only on 2021-02-02, 2021-03-02 and 2021-04-02, and DDD, leaving the membership effective 15 February after being bought on 2 February, is sold in full after the 1 March decision and not bought again
Source: Cut 17 LDG-3083; Cut 17 decision (2).

- LTB-0435, test-strategy-outputs.R: the minimum-variance article solves the long-only problem on month starts, holds an insufficient sample, excludes incomplete windows and sells a leaver (reference; contract-documentation-strategy-context)

## LCL-0461 (review; maintainer)

a walk-forward carries two pending dividend postings across a fold boundary; A carry_test_state walk-forward whose fold boundary has two pending cash-dividend rows, each with a recorded posting instant, completes DONE; the next window opens with both rows at their bound quantities and posting instants and posts both at the pulse one run uses, equal to one run over the same pulses
Source: Cut 17 decision (23), LDG-3091.

- LTB-0471, test-fold-corporate-actions.R: a walk-forward carries two pending dividend postings across a fold boundary (reference; contract-execution-walk-forward-folds)

## LCL-0471 (review; maintainer)

carry_test_state checks the public availability and dense walk-forward axes before any training sweep or store write, refuses gaps (ledgr_walk_forward_gapped_carry), overlap, touching and reverse order (ledgr_walk_forward_overlapping_carry), both as ledgr_walk_forward_invalid_fold_window, and accepts contiguous and single-fold layouts; flat_test_state still runs a gapped layout
Source: Cut 18 LDG-3092; split from Cut 11 LCL-0204.

- LTB-0481, test-fold-finalisation.R: carry_test_state refuses gapped, overlapping, reverse and touching test windows before any work, and flat_test_state runs them (negative; contract-execution-walk-forward-folds)

## LCL-0472 (review; maintainer)

assumed corporate-action knowledge is disclosed by public results; assumed corporate-action knowledge reads assumed and is disclosed; sealed corporate-action provenance preserves assumed versus evidenced knowledge, and availability-aware results for both membership and fixed-basket universes list and print equity_corporate_actions only when its knowledge was assumption-backed; A corporate-action row whose knowledge time is filled known-when-effective records knowledge assumed with reason knowledge_assume_effective in its provenance and its family records knowledge = assume_effective in metadata; a row with a supplied knowledge time records evidenced
Source: Cut 18 LDG-3092; split from Cut 17 LCL-0444.

- LTB-0482, test-fold-corporate-actions.R: assumed corporate-action knowledge is disclosed by public results (reference; contract-snapshot-point-in-time-facts)

## LCL-0477 (fast; maintainer)

Corporate-action composition formats all bar and effective POSIXct instants through one vector call, preserving canonical UTC strings and invalid-time refusal at three registered scales
Source: Cut 18 LDG-3093.

- LTB-0487, test-result-read-surfaces.R: composition timestamps use one vector formatter (reference; contract-result-corporate-actions)

## LCL-0479 (review; maintainer)

The direct causal-history matrix and wide frame are sibling ordinary manifestations of one bounded causal request; both retain structural provenance and compact selection metadata but no cell evidence or transient value seal, while explicit long retains diagnostic evidence; empty shapes, adapters and mutation isolation remain exact
Source: Cut 19 LDG-3099 and LDG-3105.

- LTB-0488, test-history-api-cleanup.R: direct history matrices share one causal read and keep estimator identity

## LCL-0480 (review; maintainer)

History admission counts finite values in the returned treated plane, including finite input and output carry, records sample and panel requirements once, and ledgr_passed_warmup reads that result without a second value scan; the old sufficiency and na_action surfaces are absent
Source: Cut 19 LDG-3100.

- LTB-0489, test-history-api-cleanup.R: history requirements count treated finite values and drive one readiness predicate

## LCL-0481 (review; maintainer)

An optional structured strategy intent reason is retained once at portfolio level for each invoked fixed-basket pulse, uses the closed strategy_intent diagnostic literals, stores the reason directly in reasons with constant empty detail JSON, survives reopen exactly, allocates no strategy-intent row when omitted and appears as a typed optional column in the common explanation schema; on declared sessions the explanation joins it by decision pulse, with a typed missing value where absent, and keeps the same rows after reopen
Source: Cut 19 LDG-3101.

- LTB-0490, test-strategy-intent-evidence.R: an intent reason is one durable portfolio row per invoked pulse, joins explanations by decision pulse on either clock, and changes no economics or identity (reference; contract-strategy-outputs)

## LCL-0483 (review; maintainer)

Intent reasons accept only NULL or one non-empty character scalar and malformed values refuse before any economic or strategy-intent row commits
Source: Cut 19 LDG-3101.

- LTB-0492, test-fold-strategy-outputs.R: a malformed intent reason refuses before any ledger or strategy-intent row commits (negative; contract-strategy-outputs)

## LCL-0484 (review; maintainer)

A failed attempt leaves no intent rows, its fresh restart records every invoked reason once, and committed walk-forward test runs retain one reason for every invoked test pulse
Source: Cut 19 LDG-3101.

- LTB-0493, test-fold-strategy-outputs.R: an interrupted attempt keeps no intent rows, its restart records every invoked reason once, and walk-forward test runs keep theirs (reference; contract-strategy-outputs)

## LCL-0485 (review; maintainer)

Ordinary rectangular strategy grids normalize once into strategy-only candidates in their authored order, preserve primitive row values and identity against corresponding ledgr_strategy_grid candidates, survive save/reopen and promotion, and never leak strategy columns into feature parameters
Source: Cut 19 LDG-3102.

- LTB-0494, test-promotion-candidate-evidence.R: rectangular strategy grids keep identity and namespaces (reference; contract-promotion-candidate-evidence)

## LCL-0488 (review; maintainer)

fractional lot dust closes one canonical position; R and compiled FIFO share the dust boundary; Canonical position is projected from post-transition FIFO state, so fractional multi-lot arithmetic cannot leave position and lot ownership in disagreement across dense and availability execution, replay, reopen and reconstruction; Canonical R and the compiled spot-FIFO wrappers project position from the same post-transition FIFO state without altering literal events, cash or realized P&L (direct wrapper witnesses, kept until WS14 by decision 10); the public spot_fifo sweep half is a selector-equality witness under LR-25
Source: Cut 20 LDG-3106.

- LTB-0497, test-fold-corporate-actions.R: fractional lot dust closes one canonical position (reference; contract-execution-fills-and-lots)

## LCL-0490 (review; maintainer)

omitted metric calendars remain visibly defaulted; Every omitted public metric-calendar form carries a durable hash-excluded '(default)' display label while explicit US-equity and crypto calendars remain unmarked and metric identity is unchanged
Source: Cut 20 LDG-3107.

- LTB-0499, test-fold-corporate-actions.R: omitted metric calendars remain visibly defaulted (reference; contract-result-standard-metrics)

## LCL-0492 (review; maintainer)

Public schedule constructors produce inert serializable declarations attached to an otherwise unchanged strategy function
Source: Cut 21 LDG-3109.

- LTB-0501, test-strategy-schedule.R: public schedule constructors make inert declarations that survive serialization and JSON, and malformed ones refuse (invariant; contract-execution-fold-core)

## LCL-0493 (review; maintainer)

One compiler maps fixed, date and parameter schedules onto the authoritative parent session axis with exact boundary and refusal semantics; weekday and numbered month-day declarations resolve to the first open session on or after their anchor only inside the same civil period, normalized arguments change identity and every earlier declaration remains byte-identical
Source: Cut 21 LDG-3109.

- LTB-0502, test-strategy-schedule.R: one compiler maps fixed, date, parameter, weekday and month-day schedules onto the parent session axis with exact boundaries and refusals (reference; contract-execution-fold-core)

## LCL-0494 (review; maintainer)

Schedule identity changes independently of the undecorated strategy source, registry key and preflight classification
Source: Cut 21 LDG-3110.

- LTB-0503, test-strategy-schedule.R: a schedule changes schedule identity while the strategy's ID, parameters, provenance and preflight stay those of the undecorated function (invariant; contract-execution-identity)

## LCL-0495 (review; maintainer)

Direct runs and sweep candidates compile the same schedule once before fold entry, while dense scheduled experiments refuse
Source: Cut 21 LDG-3110.

- LTB-0504, test-fold-strategy-outputs.R: a run and a sweep candidate compile the same schedule once before the fold, and a dense experiment refuses a schedule (invariant; contract-execution-fold-core)

## LCL-0496 (review; maintainer)

A scheduled skip bypasses only P2 decision construction and P3 planning while P1 observation, P4 application and P5 commit continue on every pulse
Source: Cut 21 LDG-3111.

- LTB-0505, test-fold-strategy-outputs.R: a scheduled skip bypasses only the decision and plan stages while every pulse is valued, applied and committed (invariant; contract-execution-fold-core)

## LCL-0497 (review; maintainer)

Schema 124 stores the canonical schedule declaration and hash plus compiled decision and skip counts, and current readers recover and disclose them; trusted recovery returns a bare function and the separate declaration needed to rebuild publicly
Source: Cut 21 LDG-3112.

- LTB-0506, test-strategy-schedule.R: the current schema stores, reopens and discloses a run's schedule and counts, and readers refuse tampered schedule evidence (reference; contract-persistence-run-discovery)

## LCL-0499 (review; maintainer)

Saved sweeps, reproduction keys, promotion, walk-forward candidates and parallel workers preserve authored and candidate-resolved schedule identity without transporting a compiled mask; weekday and month-day declarations travel through the same run, recovery, sweep, worker, saved-sweep, promotion and walk-forward carriers
Source: Cut 21 LDG-3113.

- LTB-0508, test-fold-strategy-outputs.R: saved sweeps, reproduction keys, promotion, walk-forward and workers keep authored and resolved schedule identity without a compiled mask (reference; contract-execution-identity)

## LCL-0503 (review; maintainer)

A scheduled skip preserves every held stale and frozen mark needed by single-run, grouped and in-memory sweep valuation readers without changing economics (corporate-action cash included), schedule counts or the reason-code vocabulary, and a failed scheduled attempt restarts to the same completed equity and accounting records as an uninterrupted run
Source: Cut 23 LDG-3119.

- LTB-0512, test-fold-strategy-outputs.R: scheduled skips keep the manual run's economics, dividends and stale or frozen valuation evidence, and a restart reproduces them (reference; contract-execution-fold-core)

## LCL-0504 (review; maintainer)

Fresh R subprocess tests execute during Windows coverage without contributing truncated child trace shards to the parent covr collector. Coverage collection also honors its default and explicit retry budgets, refuses permanent failures and restores an ordinary caller environment after a CRAN-profile invocation.
Source: Cut 23 LDG-3120.

- LTB-0513, test-verification-release-gates.R: Coverage collection isolates child traces and caller settings while enforcing its retry budget (reference; contract-verification-release-gates)

## LCL-0506 (fast; maintainer)

Every canonical-R fill-row publication path (durable DuckDB and memory) takes its cash and position deltas from the one ledgr_fill_publication_deltas() computation, NO_OP rows never reach it, and a failed pulse's rows roll back with the durable fold transaction
Source: v0.2.3 Cut 1 LDG-3129; rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md Sections 5.6 and 11 (R3); contracts.md Cost Resolution And Accounting Events; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0515, test-fold-publication.R: every fill publication path takes its cash and position deltas from the one computation (reference; contract-execution-accounting-events)

## LCL-0507 (fast; maintainer)

The compiled spot-FIFO dispatch guard admits exactly the handlers it admitted before WS1: a DuckDB handler has no append_compiled_spot_batch binding and is refused, while the memory handler is admitted under the same spec (LR-12 drops the buffered-mode precondition); at fold entry the FILL-only check refuses every non-FILL plan kind (CASHFLOW, DISPOSITION and an unknown kind) for spot_fifo with ledgr_compiled_spot_fifo_unavailable
Source: v0.2.3 Cut 1 LDG-3130; ws1_output_handler_design.md Sections 4 and 7; contracts.md Compiled Accounting Dispatch; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0517, test-fold-entry.R: the spot_fifo dispatch guard admits only the memory handler and only FILL plan kinds (negative; contract-execution-compiled-accounting)

## LCL-0509 (fast; maintainer)

The typed stores that replaced per-pulse frames and environment-held lists (the fold's preallocated equity record read through its frozen prefix by the memory summary since LDG-3168 and retained diagnostic chunks) produce today's values, classes and row order on both sides of their growth boundaries, and the equity record exposes only its valued rows
Source: v0.2.3 Cut 1 LDG-3130; ws1_output_handler_design.md Section 12; inst/design/manual/optimization_coding_style.qmd shapes 1 and 7.

- LTB-0521, test-fold-publication.R: the memory summary reads the fold's equity record prefix with its values, UTC times and final equity (reference; contract-execution-fold-core)

## LCL-0510 (review; maintainer)

A memory sink executed inside ledgr's own two-worker sweep path delivers, per candidate, the same typed event table with its five ledgr_event_* attributes, retained diagnostics and diagnostic_seq numbering, and completion as the same declared inputs in-process
Source: v0.2.3 Cut 1 LDG-3131; ws1_parity_coverage_map.md, worker native-buffer witness.

- LTB-0519, test-fold-publication.R: a worker-executed memory sink delivers the same native events, diagnostics and completion as in process (invariant; contract-execution-event-staging)

## LCL-0511 (review; maintainer)

A committed run's persisted ledger and the same candidate's memory-sink event stream agree on every event's type, instrument, side, quantity, price, fee, sequence and timestamp, and every fill's typed cash and position deltas equal the persisted meta_json deltas, with nonzero fills
Source: v0.2.3 Cut 1 LDG-3131; contracts.md Fold Core And Output Handlers (semantic equivalence of persisted rows and sweep event streams).

- LTB-0520, test-fold-publication.R: a committed run's ledger and the same candidate's native memory events agree on every event (invariant; contract-execution-fold-core)

## LCL-0513 (review; maintainer)

Durable runs and memory-sink sweep candidates validate strategy state at the same pulse and refuse non-finite or non-deterministic state with the same class
Source: v0.2.3 Cut 6 LDG-3174; contract-execution-strategy-state.

- LTB-0523, test-fold-entry.R: a run and a sweep candidate refuse the same invalid strategy state with the same class (negative; contract-strategy-outputs)

## LCL-0514 (review; maintainer)

Bar-native rectangular coverage is required exactly over the executable range: an earlier history gap is admitted, while a post-opening gap refuses the public run
Source: v0.2.3 Cut 6 LDG-3171; Cut 6 decision (2).

- LTB-0524, test-fold-entry.R: bar coverage is required from the executable start: an earlier gap runs, a later gap is refused (negative; contract-execution-entry-points)

## LCL-0515 (review; maintainer)

The memory and durable sinks retain the same final_pulse_no_execution row with the same logical diagnostic_seq and payload
Source: v0.2.3 Cut 6 LDG-3174; contract-execution-final-pulse.

- LTB-0525, test-fold-entry.R: the memory and durable sinks keep the same final-pulse no-execution row with the same sequence (invariant; contract-execution-event-staging)

## LCL-0516 (fast; maintainer)

The typed target-change predicate uses an absolute tolerance at small magnitude and a target-relative tolerance above it
Source: v0.2.3 Cut 6 LDG-3177; all.equal.numeric scalar boundary.

- LTB-0526, test-fold-entry.R: the target-change test is absolute at small magnitude and relative to the target above it (reference; contract-execution-fold-core)

## LCL-0518 (review; maintainer)

Identity-rule-4 saved sweeps, walk-forward sessions and stores refuse at their current-only boundaries with the bound class; the store refusal names ledgr_identity_rule_version as the differing binding
Source: v0.2.3 Cut 6 LDG-3174; identity rule 5 current-only boundaries.

- LTB-0528, test-fold-entry.R: a saved sweep, a walk-forward session and a store under identity rule four are refused at their boundaries (negative; contract-persistence-current-format)

## LCL-0519 (fast; maintainer)

Plain named scores select by count or fraction through a declared pool with byte-order tie breaking under any session collation, missing/unknown exclusion and plain empty shapes; a count beyond the scored names takes them all, an all-missing ranking is an empty selection whose equal weights rebalance to full-axis zero targets carrying the invest_fraction origin; equal weighting returns strict plain named doubles without normalization
Source: v0.2.3 Cut 7 LDG-3182; strategy-authoring synthesis D4.

- LTB-0529, test-strategy-outputs.R: selection ranks plain scores by count or fraction within a pool, ties in C-locale order, and weights equally (reference; contract-strategy-outputs)

## LCL-0520 (fast; maintainer)

The two ctx-first target verbs share one sizing path, return full-axis targets and bind explicit leaver precedence, contradictions, capital-base origins, once-only reservations and unavailable-price preservation; on a runtime context they read the aligned close plane to floor weight times equity over close for every axis ID, an empty rebalance is all zero, an unpriced member is skipped silently with evidence, and negative, overallocated or unknown-ID weights refuse
Source: v0.2.3 Cut 7 LDG-3183; strategy-authoring synthesis D3 and final-review FR1.

- LTB-0530, test-strategy-outputs.R: the ctx-first target verbs size full-axis targets once, with explicit leaver policy and unpriced members held (reference; contract-strategy-outputs)

## LCL-0522 (fast; maintainer)

Declared asset and portfolio scalar defaults preserve their atomic type and explicit missingness in memory; asset fields align by stable ID across a changed decision axis and unknown/off-axis fields refuse; pulse inspection accepts declared asset and portfolio defaults, exposes ctx$state, and refuses the retired state_prev argument without an alias; the state view constructor and every live callback of a stateful run expose ctx$state with the class vector ledgr_strategy_state_view, list
Source: v0.2.3 Cut 7 LDG-3185; strategy-authoring synthesis D5.

- LTB-0532, test-fold-strategy-outputs.R: declared state keeps its type, missingness and stable-ID axis, refuses off-axis or unknown values, and pulse inspection takes the declarations (reference; contract-availability-context-and-state)

## LCL-0523 (review; maintainer)

ledgr_strategy_result patches declared fields, raw state_update is complete replacement, reset_state restores every default, and intent metadata does not become state
Source: v0.2.3 Cut 7 LDG-3186; strategy-authoring synthesis D5.

- LTB-0533, test-fold-strategy-outputs.R: a helper patch updates named fields, a raw state update replaces all, and a reset restores defaults (reference; contract-availability-context-and-state)

## LCL-0524 (review; maintainer)

A nonterminal rerun starts declared strategy state from defaults and the current store contains no persistent strategy-state table or checkpoint codec
Source: v0.2.3 Cut 11 LDG-3206; supersedes the Cut 7 cursor/checkpoint design.

- LTB-0534, test-fold-strategy-outputs.R: a restarted attempt starts declared state from its defaults and the store keeps no strategy-state table (negative; contract-availability-context-and-state)

## LCL-0526 (review; maintainer)

Declared in-memory asset state preserves shared IDs, drops departures and defaults new or re-entering IDs on every changed decision axis
Source: v0.2.3 Cut 7 LDG-3185/LDG-3186; strategy-authoring synthesis D5.

- LTB-0536, test-fold-strategy-outputs.R: declared asset state keeps shared IDs and defaults new IDs whenever the decision axis changes (invariant; contract-availability-context-and-state)

## LCL-0527 (heavy_protocol; maintainer)

Declared strategy state is isolated across sequential and parallel sweep candidates
Source: v0.2.3 Cut 7 LDG-3186; strategy-authoring synthesis D5.

- LTB-0537, test-fold-strategy-outputs.R: identical stateful sweep candidates keep their own declared state, sequentially and on two workers (invariant; contract-availability-context-and-state)

## LCL-0528 (heavy_protocol; maintainer)

Every walk-forward test run starts from declared strategy-state defaults
Source: v0.2.3 Cut 7 LDG-3186; strategy-authoring synthesis D5.

- LTB-0538, test-fold-strategy-outputs.R: every walk-forward test run starts its declared state from the defaults (invariant; contract-availability-context-and-state)

## LCL-0529 (fast; maintainer)

The two public target helpers attach one typed evidence row per effective sized instrument with distinct requested, post-guard, rounded, price, held-quantity and reason fields, including a binding guard, ordinary, rounded-to-zero addition, rounded-to-zero liquidation, zero/liquidation and unavailable outcomes; a flat exit emits no liquidation evidence
Source: v0.2.3 Cut 7 LDG-3187; strategy-authoring synthesis D8.

- LTB-0539, test-strategy-sizing-evidence.R: the target helpers attach exact typed sizing evidence for rounded, rounded-to-zero, liquidated, unavailable and guard-bound instruments (reference; contract-strategy-outputs)

## LCL-0530 (review; maintainer)

Helper sizing facts and optional intent reasons persist in typed diagnostic columns, edits to evidenced or unevidenced target positions make stale helper attributes fall back to one raw-intent notice, explanations avoid JSON parsing, summaries separate no-instruction decisions and overlapping unavailable intent from exposure-weighted coverage and final actual exposure, and raw quantity strategies disclose unavailable sizing intent once per run
Source: v0.2.3 Cut 7 LDG-3187; strategy-authoring synthesis D8.

- LTB-0540, test-fold-strategy-outputs.R: runs persist sizing evidence and intent in typed columns, edited targets fall back to one raw notice, and summaries keep requested and post-guard value apart (reference; contract-strategy-outputs)

## LCL-0532 (review; maintainer)

Risk-chain changes and later affordability rejection do not relabel the helper's pre-risk sizing evidence as unavailable or rounding failure
Source: v0.2.3 Cut 7 LDG-3187; D8 boundary ownership.

- LTB-0542, test-fold-strategy-outputs.R: a binding risk cap and a later cash rejection leave the helper's sizing rows labelled as rounded (negative; contract-strategy-outputs)

## LCL-0533 (review; maintainer)

The maintained trailing-stop and Turtle ports preserve the frozen 58- and 741-fill outcomes, the Turtle fill-sequence digest and their typed declared-state grammar on the original fixture shape
Source: v0.2.3 Cut 7 LDG-3188; frozen strategy-grammar semantic ports.

- LTB-0543, test-availability-context.R: the trailing-stop and Turtle ports keep their recorded fills under the declared state grammar (reference; contract-availability-context-and-state)

## LCL-0537 (review; maintainer)

A known mapped feature over an empty real decision axis returns typed empty long output and a three-column wide result, while an unknown mapped feature still refuses
Source: v0.2.3 Cut 9 LDG-3195; context-frame-retirement synthesis B4.

- LTB-0548, test-pulse-context-accessors.R: mapped inspection returns typed empty axes (reference; contract-context-inspection)

## LCL-0538 (fast; maintainer)

Long and wide pulse inspection name and order rows and columns as contracted (decision-axis rows, map-declaration feature order, radix wide instrument blocks), equal the context's flat reads and refuse an unregistered mapped feature ID
Source: v0.2.3 Cut 10 LDG-3198-LDG-3199; direct pulse inspection materialization.

- LTB-1736, test-context-inspection.R: long and wide pulse views name and order rows and columns as contracted and equal the flat reads (reference; contract-context-inspection)

## LCL-0539 (review; maintainer)

The current store schema (the successor of 125) binds the literal wide ledger catalogue and direct typed producers; one prepared typed carrier validates those rows as grouped blocks, carries ordering state across fetch boundaries, exposes every effect and evidence field without a meta list, and replays partial closes, reversals, corporate cash and lifetime write-off with exact reconciliation; contracts, the fold manual and source comments contain no schema-124 accounting publication teaching
Source: v0.2.3 Cut 11 LDG-3201 and LDG-3204; typed-accounting synthesis Sections 3.3-3.4 and 4; pending WS16 pulse-plumbing Sections 4 and 7, current shipped detector unchanged until switch.

- LTB-0550, test-fold-carrier.R: typed accounting rows carry every field in literal columns and replay as grouped blocks across fetch boundaries (negative; contract-execution-accounting-events)

## LCL-0541 (review; maintainer)

incomplete sweep metrics stay typed missing; ledgr_compute_metrics() withholds annualized figures for incomplete performance; An INCOMPLETE availability sweep stores annualized_return as typed NA in memory and after reopen, matching the durable run metric; ledgr_compute_metrics() withholds annualized return, volatility and Sharpe ratio for a run whose achieved window is shorter than requested, as summary() does, and keeps them for complete performance
Source: v0.2.3 Cut 11 LDG-3202; accepted A0 avail_incomplete correction.

- LTB-0552, test-fold-availability.R: incomplete sweep metrics stay typed missing (reference; contract-result-completion-and-valuation)

## LCL-0542 (review; maintainer)

A complete heterogeneous typed event block retains evidence fields first present after row 100, so a late DISPOSITION remains aligned and readable through run info, corporate-action summary and metrics; disposition mark provenance retains the exact non-midnight source pulse
Source: v0.2.3 Cut 11 WS23 private-gate correction and LDG-3204; complete typed accounting evidence.

- LTB-0553, test-fold-finalisation.R: run readers retain disposition fields first present after the hundredth event and its non-midnight mark source (reference; contract-result-read-surfaces)

## LCL-0543 (review; maintainer)

One logical diagnostic decoder preserves the exact all-explicit trace through physical omission, bounded instrument/time reads agree with the corresponding logical subset, detail inspection invokes no strategy code, hashed store-wide summaries do not decode or revalidate the full trace, nonterminal runs publish empty summary evidence, and no production consumer reads run_diagnostics outside the decoder-owned boundary
Source: v0.2.3 Cut 11 LDG-3207; per-pulse durable-record synthesis D1-D5.

- LTB-0554, test-fold-publication.R: the one decoder owns the logical trace, bounded reads and summaries, and refuses corrupt evidence (negative; contract-result-read-surfaces)

## LCL-0545 (review; maintainer)

Only exact clean decision/fill pairs become compact implicit evidence; certification follows P2 and precedes residual expansion; memory sinks allocate no durable implicit buffer; sub-tolerance risk changes and missing comparisons remain explicit; physical omission reduces rows; and corrupt, missing, duplicated or permuted coverage/association evidence refuses with one exact decision-order token pairing an independently derived context ordinal and stored run-axis ordinal
Source: v0.2.3 Cut 11 LDG-3208; per-pulse durable-record synthesis D1-D4.

- LTB-0556, test-fold-publication.R: a decision cell is certified clean only on an exact current-close mark, after P2 and before expansion (negative; contract-persistence-fold-evidence)

## LCL-0548 (fast; maintainer)

ledgr_utc() parses a character vector in whole-vector passes with the values and refusals of parsing each element alone: the four accepted forms, the same canonical UTC instant, ledgr_invalid_timestamp with the one invalid-timestamp message wherever an invalid element sits, unnamed output with tzone UTC, and an empty UTC POSIXct for empty input
Source: ?ledgr_utc (its documented accepted forms); macro_plan.md WS12 ledgr_utc() vectorisation chore; v0.2.3 Cut 25 decision 2 (LDG-3268).

- LTB-0566, test-snapshot-bar-validation.R: Vector UTC parsing matches the recorded scalar values and refusals (reference; contract-snapshot-bar-validation)

## LCL-0549 (review; maintainer)

Post-warmup NA_real_ from the scalar fn path, a custom series_fn or a TTR row is accepted on both clocks: a durable run completes and the strategy reads NA, a sweep completes, and the cell is ready but not calculation-valid with calculation_non_finite, neither filled by output carry nor a carry source; NaN and infinite values still refuse on both paths with the run FAILED; the causality checks still refuse a prefix mismatch (ledgr_feature_lookahead_detected) and a sampled fn/series_fn disagreement (ledgr_indicator_gap_parity) and sample only finite calculated cells; the NA cell survives the projection, the precompute payload, a sweep reusing it, pulse inspection, both history-reader forms and a two-worker sweep
Source: contracts.md: Indicator Computation And Identity; macro_plan.md Section 6, Post-warmup NA in indicator output, 2026-11-04; v0.2.3 Cut 25 decision 3 (LDG-3269).

- LTB-0567, test-context-strict-features.R: post-warmup NA is accepted on the fn and series_fn paths on both clocks, while NaN and Inf refuse (reference; contract-context-indicator-computation)

## LCL-0550 (review; maintainer)

A durable run that stops INCOMPLETE before any pulse is fully valued (an opening holding with no mark under a zero-pulse stale horizon that refuses exhaustion) finalizes INCOMPLETE with no error, one completion row (valuation_horizon_exhausted, intended INCOMPLETE, no last fully valued or executed pulse, no achieved window, complete_performance FALSE), no equity row and no fill; the equity reader returns zero rows, ledgr_compute_metrics withholds annualized_return, volatility and sharpe_ratio (NA, named in its withheld attribute), summary() prints them as withheld; an opening dated on a session where its holding has no bar, after one where it had a bar, likewise stops at its first pulse with no equity row and no achieved end, reopens, prints that it has no valued pulse and reruns
Source: contracts.md: Fold Evidence And Early Exit; contracts.md: Completion And Valuation Disclosure; rfc_diagnostic_records D3 synthesis Section 5 (zero-valued-row INCOMPLETE); v0.2.3 Cut 28 amendment_ws49d (5) (LDG-3292 O8).

- LTB-0568, test-fold-finalisation.R: a run that stops before any pulse is fully valued finalizes INCOMPLETE with an empty valued prefix, then opens, prints and reruns (reference; contract-persistence-completion-evidence)

## LCL-0551 (review; maintainer)

When an output handler leg method raises during the terminal transfer (write_fill_events of a durable handler after its rows were appended inside the fold transaction; record_accounting_fact of a sweep candidate memory handler), the caller gets the original condition with its class and message, the durable run is FAILED with that message and keeps no ledger event, equity row or completion row, and the sweep candidate is a FAILED row carrying the original class and message with no retained returns or trades
Source: contracts.md: Event Staging And Parallel Sweeps; contracts.md: Fold Evidence And Early Exit; rfc_diagnostic_records D3 synthesis Section 5 (leg-level handler exceptions); v0.2.3 Cut 28 amendment_ws49d (7) (LDG-3292 O8).

- LTB-0720, test-fold-publication.R: a raising handler leg method reaches the caller and nothing of the run is kept (negative; contract-execution-fold-core)

## LCL-0552 (fast; maintainer)

ctx$hold() has one semantic owner: the aligned finite-positions fast path is the first branch of ledgr_pulse_context_current_targets(), both helper constructors (ledgr_pulse_context_helpers() in the fold and ledgr_pulse_context_helper_bundle()) call that owner once per hold() call, and every other input reaches its alignment and its refusals with their classes and messages
Source: inst/design/rfc/rfc_lean_core_deletion_readiness_v0_2_3_addendum.md rule 3 (the hold merge); v0.2.3 Cut 28 workstream 49 close review round 1, finding C1 (maintainer decision 2026-11-29, amendment_ws49h).

- LTB-0570, test-fold-context.R: ctx$hold() reaches its one owner through both helper constructors (negative; contract-context-pulse-data)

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

The stored fills reader replays recorded fill and opening streams (reversals, dust, negative-basis openings) into exactly the recorded CLOSE and OPEN legs, in its own order (events in sequence, a reversal's CLOSE leg before its OPEN leg): quantities, prices, pro rata leg fees and realized P&L, so each event's leg fees sum to its source fee and its legs conserve its quantity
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

A carried opening accepts several ISO 8601 UTC pending posting instants (empty or NA reads as none) and refuses one invalid instant among valid ones, or a single invalid one, with ledgr_invalid_opening and ledgr_invalid_config and the literal message; A carried opening accepts several pending posting instants in the ISO8601 UTC form (empty or NA reads as no instant) and refuses one invalid instant among valid ones (another form, a date that does not exist, a time out of range) with ledgr_invalid_opening and ledgr_invalid_config, as it refuses a single invalid instant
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

## LCL-0900 (fast; maintainer)

A hand-built execution spec carries exactly the canonical fields, an empty compiled risk plan and no accounting selector, and refuses a malformed spec, strategy, feature projection, risk plan, unknown compiled risk step or availability opening opportunity before any fold with its class
Source: contracts.md#contract-execution-fold-core.

- LTB-0900, test-fold-entry.R: an execution spec carries only the canonical payload and refuses malformed fields before any fold (negative; contract-execution-fold-core)

## LCL-0901 (fast; maintainer)

Targets returned in another instrument order are aligned by instrument ID, so the fold buys each instrument's own target
Source: contracts.md#contract-strategy-outputs.

- LTB-0901, test-fold-entry.R: the fold aligns targets returned in another instrument order by instrument ID (reference; contract-strategy-outputs)

## LCL-0902 (fast; maintainer)

A fold started from unnamed positions shows the strategy positions named by instrument, its own last fill on the next pulse, and universe indices with NA for an unknown instrument and no error
Source: contracts.md#contract-context-pulse-data.

- LTB-0902, test-fold-entry.R: a fold started from unnamed positions shows the strategy named positions and a universe index (reference; contract-context-pulse-data)

## LCL-0903 (review; maintainer)

A public run on a sealed snapshot with a universe smaller than its instrument table and fixed features completes, fills, and stores DONE and the snapshot's ID in its run row
Source: contracts.md#contract-execution-entry-points.

- LTB-0903, test-fold-entry.R: a run on a sealed snapshot with a subset universe and fixed features completes and stores the snapshot ID (reference; contract-execution-entry-points)

## LCL-0904 (heavy_protocol; maintainer)

A run evaluates its experiment's feature function exactly once
Source: contracts.md#contract-context-feature-path.

- LTB-0904, test-fold-entry.R: a run evaluates its experiment's feature function exactly once (reference; contract-context-feature-path)

## LCL-0905 (heavy_protocol; maintainer)

ledgr_run() on an experiment and ledgr_backtest() on the same input give the same equity and cash curves
Source: contracts.md#contract-execution-entry-points.

- LTB-0905, test-fold-entry.R: ledgr_run and ledgr_backtest give the same equity and cash on the same input (invariant; contract-execution-entry-points)

## LCL-0906 (heavy_protocol; maintainer)

An opening book enters as one opening_position ledger row that the store reconstructs, and its cost basis seeds FIFO so that selling it realizes the hand-computed PnL in fills, trades, equity, metrics, run comparison, the stored equity curve and reconstruction
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-0906, test-fold-entry.R: an opening book enters as an opening ledger row, reconstructs from the store and seeds FIFO cost basis (reference; contract-execution-decision-and-fill-contexts)

## LCL-0907 (heavy_protocol; maintainer)

A run without params hands the strategy an empty list on every pulse
Source: contracts.md#contract-execution-entry-points.

- LTB-0907, test-fold-entry.R: a run without params hands the strategy an empty list (reference; contract-execution-entry-points)

## LCL-0908 (review; maintainer)

The private runner completes a run with a DONE run row and no error, one equity row per pulse and no persisted feature table
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-0908, test-fold-entry.R: the private runner completes a run, writing its run row and one equity row per pulse and no feature table (reference; contract-persistence-run-lifecycle)

## LCL-0909 (review; maintainer)

Resuming a run stopped after one pulse appends its ledger after the stored row with consecutive event sequence numbers and writes its equity
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-0909, test-fold-entry.R: resuming a stopped run appends its ledger after the stored rows without a repeated event sequence (reference; contract-persistence-run-lifecycle)

## LCL-0910 (heavy_protocol; maintainer)

Run info reports the recorded risk-chain hash of direct, riskless and promoted runs, NA for a stored configuration without a risk chain, never its plan JSON, and reads without writing any store row or calling the strategy
Source: contracts.md#contract-persistence-run-discovery.

- LTB-0910, test-fold-entry.R: run info reports the recorded risk-chain hash, or NA for a config without one, and reads without side effects (reference; contract-persistence-run-discovery)

## LCL-0911 (fast; maintainer)

The internal config constructor returns a ledgr_config that validates and prints its class and timing model
Source: contracts.md#contract-config-construction.

- LTB-0911, test-fold-entry.R: the internal config constructor returns a validated ledgr_config that prints its timing model (reference; contract-config-construction)

## LCL-0912 (fast; maintainer)

ledgr_config() refuses each retired control, as an argument or inside control, with ledgr_retired_control naming the key, and a stored configuration with an engine execution mode is refused with its literal message
Source: contracts.md#contract-config-construction.

- LTB-0912, test-fold-entry.R: the internal config constructor refuses every retired control by name, and a stored mode field is refused (negative; contract-config-construction)

## LCL-0913 (review; maintainer)

A run in its own store over a sealed snapshot in another is validated once per opened handle across summary and diagnostics, refuses a later change to a referenced snapshot close or a compact diagnostic price with ledgr_diagnostic_corrupt, and reattaches the snapshot on a fresh connection
Source: contracts.md#contract-result-read-surfaces.

- LTB-0564, test-runner-snapshots.R: a split run and snapshot store is validated once per handle and refuses a later change to either (negative; contract-result-read-surfaces)

## LCL-0914 (fast; maintainer)

An experiment keeps a feature function unevaluated and records its features as a function
Source: contracts.md#contract-context-feature-path.

- LTB-0914, test-fold-entry.R: an experiment keeps its feature function unevaluated (reference; contract-context-feature-path)

## LCL-0209 (fast; maintainer)

The availability results plane reads positions from one ledger replay and equals replaying the ledger up to each recorded time
Source: Cut 11 LDG-2983 (finding F1).

- LTB-0209, test-fold-sweeps-and-walk-forward.R: the availability positions timeline comes from one ledger replay and equals replaying the ledger up to each time, dust and all (invariant; contract-result-reconstruction)

## LCL-0210 (fast; maintainer)

Fill recording-pulse resolution uses typed fill times and the configured session axis without reading execution diagnostics, returns the unique execution session close, and leaves missing or ambiguous associations unavailable
Source: Cut 11 LDG-2984 (finding F2); v0.2.3 Cut 11 LDG-3207.

- LTB-0210, test-fold-execution-timing.R: fill recording pulses resolved from the session axis alone equal an independent per-fill rule on random fills (invariant; contract-result-completion-and-valuation)

## LCL-0216 (fast; maintainer)

The dense results plane reads positions from one ledger replay, never per time, and equals replaying each ledger prefix independently
Source: Cut 11 LDG-2983, WS22 Codex close review F2.

- LTB-0216, test-fold-sweeps-and-walk-forward.R: a dense run's results plane replays the ledger once and its held flags equal replaying each ledger prefix (invariant; contract-result-reconstruction)

## LCL-0940 (fast; maintainer)

Pulse-seed rule 2 equals the independent golden table at every recorded execution seed and pulse index, stays within [1, 2147483647] at the integer limits, and refuses a missing, non-integer or out-of-range seed or pulse index with ledgr_invalid_args
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0940, test-fold-pulse-seeds.R: pulse-seed rule 2 reproduces the independent golden table and refuses malformed seeds and pulse indices (reference; contract-strategy-reproducibility)

## LCL-0941 (review; maintainer)

For one execution seed and calendar, a straight run hands every pulse the rule-2 seed of its position and the execution seed, an unseeded run hands NULL, and a fresh rerun of a failed attempt, a run window and a scheduled skip read the same seeds at the same positions and draw the same recipe stream
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0941, test-fold-pulse-seeds.R: a straight run, a fresh rerun, a run window and a scheduled skip read the rule-2 seeds of their own calendar (invariant; contract-strategy-reproducibility)

## LCL-0942 (review; maintainer)

A seeded fold computes its pulse-seed vector once and an unseeded fold none, with no derived-seed hash, and the JSON work a seed adds does not grow with the calendar
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0942, test-fold-pulse-seeds.R: a seeded fold computes its pulse-seed vector once, with no derived-seed hash and no per-pulse JSON (negative; contract-strategy-reproducibility)

## LCL-0943 (review; maintainer)

A fresh rerun of a failed seeded attempt replays the ambient strategy stream from pulse one, so its ledger and equity equal the straight run's apart from run and event IDs
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0943, test-fold-pulse-seeds.R: a fresh rerun of a failed seeded attempt replays the ambient stream from pulse one, so its ledger and equity equal the straight run's (invariant; contract-strategy-reproducibility)

## LCL-0944 (review; maintainer)

Sweep candidates and their promotions read the pulse seeds of a straight run with the candidate's execution seed on the same calendar, and one-worker sweeps, two-worker sweeps and the straight run give the same pulse-seed-driven results
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0944, test-fold-pulse-seeds.R: sweep candidates with one and two workers and their promotions read a straight run's pulse seeds (invariant; contract-strategy-reproducibility)

## LCL-0945 (review; maintainer)

Promotion refuses a sweep candidate whose seed_contract is old or missing with ledgr_seed_rule_mismatch before any snapshot hold, run or run row, and a current candidate promotes with its seed, rule and promotion-context markers
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0945, test-fold-pulse-seeds.R: promotion refuses a sweep candidate with an old or missing seed marker before any hold or run, and a current one promotes with the markers (negative; contract-strategy-reproducibility)

## LCL-0946 (review; maintainer)

Walk-forward candidates copy the results' pulse_seed_contract beside the walk-forward seed derivation marker; old, missing or changed markers are refused with ledgr_seed_rule_mismatch before any hold or run, and a reopened session restamps the current marker
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0946, test-fold-pulse-seeds.R: walk-forward candidates copy the results' pulse-seed marker, and old, missing or changed markers are refused before any run (negative; contract-strategy-reproducibility)

## LCL-0947 (fast; maintainer)

An experiment store whose format fingerprint lacks the pulse-seed rule constant is refused when opened with ledgr_store_rebuild_required, naming that constant
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0947, test-fold-pulse-seeds.R: an experiment store whose format fingerprint lacks the pulse-seed rule constant is refused when opened (negative; contract-strategy-reproducibility)

## LCL-0948 (fast; maintainer)

Identical canonical bar input keeps its recorded snapshot hash in two stores under content hash rule 4
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0948, test-fold-pulse-seeds.R: identical canonical bar input keeps its recorded snapshot hash under the unchanged content hash rule (reference; contract-strategy-reproducibility)

## LCL-0949 (review; maintainer)

A seeded and an unseeded run's configuration hashes and run IDs equal the recorded identity-rule-6 values, and removing engine.pulse_seed_rule from the seeded configuration restores the base seeded hash
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0949, test-fold-pulse-seeds.R: a seeded configuration's identity differs from its base form by the pulse-seed rule field only, at the recorded hashes and run IDs (reference; contract-strategy-reproducibility)

## LCL-0950 (review; maintainer)

Seeded folds and the simulators give the same draws under any caller RNG kind; a signal strategy draws like any strategy inside a run, which restores the caller, and direct calls of a signal strategy or an adapter indicator advance the caller's stream
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0950, test-fold-pulse-seeds.R: seeded folds and simulators do not depend on the caller's kind, and signal strategies and adapter indicators draw like the caller's own code (invariant; contract-strategy-reproducibility)

## LCL-0951 (review; maintainer)

The contract recipe gives identical trades and returns with one and two workers, and the committed run on a candidate's execution seed gives the same trades
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0951, test-fold-pulse-seeds.R: the contract recipe gives identical fills with one and two workers and in the committed run (invariant; contract-strategy-reproducibility)

## LCL-0952 (review; maintainer)

An ambient-RNG strategy gives identical fills and equity through ledgr_backtest, ledgr_run and ledgr_sweep from one caller seed, so store writes do not move its stream
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0952, test-fold-pulse-seeds.R: an ambient-RNG strategy gives identical results through ledgr_backtest, ledgr_run and ledgr_sweep from one caller seed (invariant; contract-strategy-reproducibility)

## LCL-0953 (review; maintainer)

Every wrapped export restores the caller's RNG kind, .Random.seed and next uniform and sample draws on success under four caller states, including user S3 methods dispatched after entry
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0953, test-fold-pulse-seeds.R: every wrapped export restores the caller's RNG kind, seed and next draws on success (invariant; contract-strategy-reproducibility)

## LCL-0954 (review; maintainer)

Two-worker sweeps restore the caller's RNG after daemon start and stop on success, on a worker-side failure and on a setup failure after the workers started
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0954, test-fold-pulse-seeds.R: two-worker sweeps restore the caller's RNG after daemon start and stop, on success and on worker and setup failures (invariant; contract-strategy-reproducibility)

## LCL-0956 (review; maintainer)

Captured service expressions, user S3 methods dispatched after entry and the indicator-dev helpers restore the caller's RNG on success, error and interrupt
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0956, test-fold-pulse-seeds.R: captured service expressions, user S3 methods dispatched after entry and returned helpers restore the caller's RNG (invariant; contract-strategy-reproducibility)

## LCL-0957 (review; maintainer)

Draws in ordinary arguments, including seed, retain and the indicator-dev helpers' arguments, advance the caller's stream, and an argument error comes before any run row
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0957, test-fold-pulse-seeds.R: draws in ordinary arguments advance the caller's stream, and an argument error comes before any run row (invariant; contract-strategy-reproducibility)

## LCL-0958 (review; maintainer)

The package source has no unguarded store write or unowned RNG-kind, seed or worker call and every wrapped export keeps its shape (injected violations are reported), and RNG-relevant sites run only under a wrapped export or a returned helper (an internal entry reached directly is reported)
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0958, test-rng-isolation.R: the package source has no unguarded RNG site or broken wrapper shape, and RNG-relevant sites run only under a wrapped export or returned helper (negative; contract-strategy-reproducibility)

## LCL-0959 (fast; maintainer)

The RNG helpers pin the Mersenne-Twister/Inversion/Rejection kind when seeding and restore a present or absent caller state on success, error and interrupt
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0959, test-rng-isolation.R: rng helpers pin the kind and restore present and absent caller state (invariant; contract-strategy-reproducibility)

## LCL-0960 (fast; maintainer)

The store-append helper leaves a present .Random.seed, or its absence, as it was on normal and error exits, where the raw DuckDB append moves it
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0960, test-rng-isolation.R: ledgr_store_append keeps the caller seed on normal and error exits (invariant; contract-strategy-reproducibility)

## LCL-0961 (fast; maintainer)

Unwrapped exports evaluate draws in their arguments and in user methods as the caller's own code
Source: contracts.md#contract-strategy-reproducibility.

- LTB-0961, test-rng-isolation.R: unwrapped exports evaluate draws in arguments and user methods as the caller's code (invariant; contract-strategy-reproducibility)

## LCL-0975 (review; maintainer)

A fill's recording pulse comes from the configured session axis in one match on session openings (a unique opening maps to its session close; a missing or ambiguous one stays NA), is not persisted, and a stored declared-session run's ledger and reopened handle reproduce the live fills, equity and timing convention without calling the strategy
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-0975, test-fold-execution-timing.R: a fill's recording pulse comes from the session axis alone, and a stored run's readers return the live fills and equity (reference; contract-result-completion-and-valuation)

## LCL-0976 (heavy_protocol; maintainer)

Execution timing version 2 enters a declared-session run's configuration hash, the walk-forward experiment hash, a sweep's execution assumptions, its candidates' reproduction keys, a saved and reopened sweep and the fills its retained trades are built from, while a dense run records no version and the dense bar-timestamp convention
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-0976, test-fold-execution-timing.R: timing version 2 enters run, walk-forward and sweep identity and a sweep's retained fills, and a dense run records none (reference; contract-availability-provider-and-timing)

## LCL-0977 (fast; maintainer)

Timing evidence from another provider, version 1, no provider or no availability reads as an unknown version and convention, and an active configuration with such evidence is refused, never promoted to version 2
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-0977, test-fold-execution-timing.R: unknown or older timing evidence reads as version unknown and is refused, never promoted to version 2 (negative; contract-availability-provider-and-timing)

## LCL-0978 (heavy_protocol; maintainer)

A ranked review of a saved and reopened sweep keeps the sweep's ID and risk identity on its ranked view (not on its plain top view, which is refused as candidate input) and leaves the reopened sweep unchanged, and promotion from it records the reopened sweep, the ranked candidate order and the candidate's risk chain hash
Source: contracts.md#contract-promotion-commit.

- LTB-0978, test-fold-sweeps-and-walk-forward.R: a ranked review of a reopened sweep keeps its lineage, and promotion from it records the sweep, the ranked order and its risk (reference; contract-promotion-commit)

## LCL-0980 (heavy_protocol; maintainer)

A two-worker sweep with a parameterised risk chain returns the sequential candidate rows, row order, risk chain hash and reproduction key
Source: contracts.md#contract-execution-event-staging.

- LTB-0980, test-fold-sweeps-and-walk-forward.R: a two-worker sweep keeps a parameterised risk chain's identity, its row order and the sequential results (invariant; contract-execution-event-staging)

## LCL-0981 (fast; maintainer)

The configuration hash of a fixed scalar execution payload with a cost chain, risk, corporate-action and history identities stays its recorded literal
Source: contracts.md#contract-execution-identity.

- LTB-0981, test-fold-sweeps-and-walk-forward.R: the configuration hash of a fixed scalar execution payload stays the recorded literal (reference; contract-execution-identity)

## LCL-0982 (heavy_protocol; maintainer)

Promoting a saved and reopened sweep's candidate into an experiment without risk replays the candidate's risk plan, records its risk identity in the configuration and promotion context, and reaches the candidate's final equity
Source: contracts.md#contract-promotion-commit.

- LTB-0982, test-fold-sweeps-and-walk-forward.R: promoting a reopened sweep's candidate replays its risk plan and reaches its final equity (reference; contract-promotion-commit)

## LCL-0983 (fast; maintainer)

A memory sink stores typed events equal to the durable builder's rows (opening row visible before the flush, no metadata column, fills equal from typed and plain events) and keeps every event column across growth past its first capacity
Source: contracts.md#contract-execution-event-staging.

- LTB-0983, test-fold-sweeps-and-walk-forward.R: a memory sink stores typed events equal to the durable rows, before and after a flush and across buffer growth (reference; contract-execution-event-staging)

## LCL-0984 (fast; maintainer)

The inline sweep summary of an opening position and a reversing fill equals the summary rebuilt from its ordered events and splits the fill into a 2 CLOSE and a 1 OPEN leg
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-0984, test-fold-sweeps-and-walk-forward.R: the inline sweep summary of an opening and a reversing fill equals the summary rebuilt from its events (invariant; contract-result-fills-and-sweep-restoration)

## LCL-0985 (heavy_protocol; maintainer)

A sweep records the spot_fifo selector only when it is passed as an argument (an option neither sets nor leaks it), equals the R path, and refuses an unknown accounting model
Source: contracts.md#contract-execution-compiled-accounting.

- LTB-0985, test-fold-sweeps-and-walk-forward.R: a sweep records the spot_fifo selector only when passed as an argument, refuses an unknown model and equals the R path (reference; contract-execution-compiled-accounting)

## LCL-0986 (fast; maintainer)

The fills reader returns the same fills from the same events under hostile caller collapse settings
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-0986, test-fold-sweeps-and-walk-forward.R: the fills reader returns the same fills under hostile collapse settings (invariant; contract-result-fills-and-sweep-restoration)

## LCL-0987 (heavy_protocol; maintainer)

A walk-forward candidate needs a fold and a rationale for the latest fold, carries its cost and risk identities into promotion, extracts the same parameters after reopening, and its locator accepts a store copy as override while refusing a snapshot with other bars, a changed recorded hash and a missing store
Source: contracts.md#contract-promotion-candidate-evidence.

- LTB-0987, test-fold-sweeps-and-walk-forward.R: a walk-forward candidate carries its cost and risk into promotion, and its locator checks overrides and stores (reference; contract-promotion-candidate-evidence)

## LCL-1000 (fast; maintainer)

A wrong fold probe specification (unknown closure, site, field or function, an anchor matching the wrong number of times) refuses before any run, a probe wrapper runs and keeps the original closure, and the function probe records invocations, return kinds, marks and replaces, an observed environment is captured as a frozen copy, and a second identical probe is a cache hit
Source: contracts.md#contract-execution-fold-core.

- LTB-1000, test-fold-carrier.R: a wrong fold probe specification refuses before any run, and a probe wrapper runs the original closure (negative; contract-execution-fold-core)

## LCL-1001 (review; maintainer)

A no-action fold probe gives the unprobed run's results and condition, its wraps, marks and replaces fire on a trading run, its observations are frozen copies, an error inside a probed run propagates unchanged and restores the seat, and a probe built before a mutation refuses
Source: contracts.md#contract-execution-fold-core.

- LTB-1001, test-fold-carrier.R: the fold probe observes the product's own runs: equal results, firing hooks, frozen values, unwinding and fresh caches (negative; contract-execution-fold-core)

## LCL-1002 (review; maintainer)

The fold checks the planned pulse's carrier only with debug on: a stop in the guard's debug branch fails the run with debug on and changes nothing with debug off, and the check is called once per planned pulse with debug on and never with debug off
Source: contracts.md#contract-execution-fold-core.

- LTB-1002, test-fold-carrier.R: the fold checks the planned pulse's carrier only with debug on (negative; contract-execution-fold-core)

## LCL-1003 (fast; maintainer)

Fold-entry import keeps cash, maps openings onto the run axis, builds an empty book without lot state and truncates a flat extension, accepts a fill-reached drifted book, and refuses malformed books (storage types, lengths, bounds, overlapping segments, non-scalar totals, inexact opening reductions)
Source: contracts.md#contract-execution-fold-carrier.

- LTB-1003, test-fold-carrier.R: an imported lot book keeps cash, maps openings onto the run axis and refuses malformed books (negative; contract-execution-fold-carrier)

## LCL-1004 (fast; maintainer)

Lot input refuses each operation's invalid rows (fill storage and bounds, opening side and zero quantity, disposition fee and negative price) and, with debug on, malformed shapes and duplicate instruments in one kernel call
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-1004, test-fold-carrier.R: lot input refuses each operation's invalid rows and, with debug on, malformed shapes and duplicate instruments (negative; contract-execution-fills-and-lots)

## LCL-1005 (review; maintainer)

No lot kernel operation writes a book column by reference: the kernel sources hold no by-reference setter, and a batch leaves its input book unchanged
Source: contracts.md#contract-execution-fold-carrier.

- LTB-1005, test-fold-carrier.R: no lot kernel operation writes its input book by reference (negative; contract-execution-fold-carrier)

## LCL-1006 (fast; maintainer)

Stored block replay, including openings and a corporate cash row, equals one kernel operation per event and adds each published cash effect once in event order
Source: contracts.md#contract-execution-fold-carrier.

- LTB-1006, test-fold-carrier.R: stored block replay equals one kernel operation per event and adds each cash effect once (reference; contract-execution-fold-carrier)

## LCL-1007 (fast; maintainer)

Stored replay refuses an earlier disposition witness error before a later malformed disposition quantity, and a malformed disposition before a later witness error
Source: contracts.md#contract-execution-fold-carrier.

- LTB-1007, test-fold-carrier.R: stored replay refuses an earlier witness error before a later malformed disposition, in either order (negative; contract-execution-fold-carrier)

## LCL-1008 (review; maintainer)

The strategy context built in P2 carries no next-bar value under any name, and the planner takes the next open from the execution data without the observation or the context
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-1008, test-fold-carrier.R: the strategy context carries no next-bar value and the planner takes the next open without the context (negative; contract-execution-decision-and-fill-contexts)

## LCL-1009 (review; maintainer)

A strategy return missing an instrument refuses on the fixed-basket and the availability producer instead of being zero-filled, and a missing post-risk quantity refuses
Source: contracts.md#contract-strategy-outputs.

- LTB-1009, test-fold-carrier.R: a strategy return missing an instrument refuses on both producers instead of being zero-filled (negative; contract-strategy-outputs)

## LCL-1010 (fast; maintainer)

The planner maps a shuffled decision axis to run positions with membership-change information, rejects a missing execution bar before later rejections and every final-pulse row without an opportunity, accepts only finite, NA or positive infinite expected cash, and the execution view adapter refuses unknown tokens and keeps first occurrences
Source: contracts.md#contract-execution-fold-carrier.

- LTB-1010, test-fold-carrier.R: the planner maps a shuffled decision axis to run positions, rejects missing bars early and keeps the execution view's reasons (reference; contract-execution-fold-carrier)

## LCL-1011 (fast; maintainer)

The planner and the next-open inputs refuse non-finite quantities and opens, sub-second epochs, short exposure and negative spreads with their canonical class and message, the earliest row first, and turn an absent open or fee overflow into typed rejections
Source: contracts.md#contract-execution-fold-core.

- LTB-1011, test-fold-carrier.R: the planner refuses invalid inputs with the canonical class and message, the earliest row first (negative; contract-execution-fold-core)

## LCL-1012 (review; maintainer)

Published fill blocks and legs are typed and hand each committed fill once in order with consecutive sequences per fold, and the publication and leg validators refuse their malformed controls, including an empty block with sequence 0
Source: contracts.md#contract-execution-fold-carrier.

- LTB-1012, test-fold-carrier.R: published fill blocks and legs are typed, hand each committed fill once in order and refuse malformed controls (negative; contract-execution-fold-carrier)

## LCL-1013 (review; maintainer)

A fill whose lot accounting overflows in any field refuses as invalid fill input, a corrupt book keeps the applied-row invariant, and the earliest failing row refuses in the kernel, the batch bisection and the compiled spot_fifo wrapper
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-1013, test-fold-carrier.R: a fill whose lot accounting overflows refuses as invalid fill input, at the earliest failing row on every path (negative; contract-execution-fills-and-lots)

## LCL-1014 (review; maintainer)

A non-finite valuation of a finite holding refuses at the reconciliation on runs and sweeps of both producers, and an overflowing sale refuses at the fill's effect or its lot accounting
Source: contracts.md#contract-execution-accounting-events.

- LTB-1014, test-fold-carrier.R: a non-finite valuation of a finite holding refuses at the reconciliation, and an overflowing sale at the fill (negative; contract-execution-accounting-events)

## LCL-1015 (review; maintainer)

The fold stages no list segments, and its terminal transfer hands each committed diagnostic row to the writer once on both producers
Source: contracts.md#contract-execution-event-staging.

- LTB-1015, test-fold-carrier.R: the fold stages no list segments and hands each committed diagnostic row to the writer once (negative; contract-execution-event-staging)

## LCL-1016 (review; maintainer)

Each stop result is applied once: its stopped rows and processed count are installed once, P3 stops count their pulse and a P1 valuation stop does not
Source: contracts.md#contract-execution-fold-core.

- LTB-1016, test-fold-carrier.R: each stop result is applied once: its stopped rows and processed count are installed once (invariant; contract-execution-fold-core)

## LCL-1040 (fast; maintainer)

The fills extraction returns exactly the empty fills table for a run without fills and every stored row, in event order, when it reads through a borrowed connection
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1040, test-fold-publication.R: the fills extraction returns the empty fills table for an empty run and every row on a borrowed connection (reference; contract-result-fills-and-sweep-restoration)

## LCL-1041 (review; maintainer)

The memory fold's own fill legs and the stored fills reader's legs of the same experiment have identical event sequence, action, quantity and fee, bit for bit, on fees that do not divide exactly
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1041, test-fold-accounting-replay.R: the fold's own legs and the stored fills reader split each fill's fee identically (invariant; contract-result-fills-and-sweep-restoration)

## LCL-1042 (review; maintainer)

The full summary of a stored run reads line by line as recorded, and its S3 result surfaces (equity, returns, fills, trades, ledger, bench) are tidy tables that refuse invalid arguments and handles with their classes
Source: contracts.md#contract-result-read-surfaces.

- LTB-1042, test-fold-accounting-replay.R: a stored run's summary reads line by line as recorded and its S3 result surfaces are tidy tables (reference; contract-result-read-surfaces)

## LCL-0540 (fast; maintainer)

Accounting-semantic result and reconstruction readers use the typed preparation/replay boundary; terminal recovery replays once and projects forward across pulses; the memory candidate retains inline_summary as its live projection
Source: contracts.md#contract-execution-accounting-events.

- LTB-0551, test-fold-accounting-replay.R: result and recovery readers reach stored events only through the one preparer and one forward replay (negative; contract-execution-accounting-events)

## LCL-1070 (fast; maintainer)

Cost constructors store their canonical type, stage and arguments, refuse a negative spread or fee and non-finite amounts, pass a fixed fee to the fill, and describe a chain in one line naming its steps
Source: contracts.md#contract-execution-cost-model.

- LTB-1070, test-execution-cost-model.R: cost constructors store their canonical type, stage and arguments and refuse invalid amounts (reference; contract-execution-cost-model)

## LCL-1071 (fast; maintainer)

A cost chain keeps its step order, refuses a fee before a price transform, flattens nested and zero-interleaved chains, and has a 64-digit identity equal for equal content and different for different content
Source: contracts.md#contract-execution-cost-model.

- LTB-1071, test-execution-cost-model.R: a cost chain keeps its step order, refuses a fee before a price transform and has a content identity (invariant; contract-execution-cost-model)

## LCL-1072 (fast; maintainer)

An experiment and the test-run wrapper refuse an omitted cost model, and an experiment keeps a classed timing model and refuses an unclassed one
Source: contracts.md#contract-config-construction.

- LTB-1072, test-execution-cost-model.R: an experiment refuses an omitted cost model and an unclassed timing model (negative; contract-config-construction)

## LCL-1073 (fast; maintainer)

A notional fee is charged on the spread-adjusted price before that price is rounded to the resolver's digits
Source: contracts.md#contract-execution-cost-model.

- LTB-1073, test-fold-accounting.R: a notional fee is charged on the spread-adjusted price before the price is rounded (reference; contract-execution-cost-model)

## LCL-1074 (heavy_protocol; maintainer)

An experiment, its direct run, its sweep and its promoted run, and sweep provenance carry one cost model hash and canonical cost plan, and the promoted run reproduces the direct run's equity
Source: contracts.md#contract-execution-cost-model.

- LTB-1074, test-fold-accounting.R: an experiment, its direct run, its sweep and its promoted run carry one cost identity (reference; contract-execution-cost-model)

## LCL-1075 (review; maintainer)

An opening position sold under a fixed fee keeps its gross realized P&L on the fill and in trade metrics while equity realizes it net of the fee
Source: contracts.md#contract-execution-accounting-events.

- LTB-1075, test-fold-accounting.R: an opening liquidation's fill keeps its gross P&L while equity realizes it net of the fee (reference; contract-execution-accounting-events)

## LCL-1076 (review; maintainer)

A target through zero from an opening long refuses with ledgr_short_exposure_unsupported instead of opening a short lot
Source: contracts.md#contract-execution-fold-core.

- LTB-1076, test-fold-accounting.R: a target through zero from an opening long refuses as short exposure instead of opening a short lot (negative; contract-execution-fold-core)

## LCL-1077 (fast; maintainer)

The stored fills reader splits a reversal's fee pro rata over its CLOSE and OPEN legs and realizes FIFO P&L per instrument over multi-lot and multi-instrument sequences
Source: contracts.md#contract-result-fills-and-sweep-restoration.

- LTB-1077, test-fold-accounting.R: the fills reader splits a reversal's fee and realizes FIFO P&L per instrument over stress sequences (reference; contract-result-fills-and-sweep-restoration)

## LCL-1078 (fast; maintainer)

A next-open plan takes its own instrument's projected next bar (all five fields) and resolves the same side, quantity, price, fee, deltas and time as the one-row batch at that bar
Source: contracts.md#contract-execution-decision-and-fill-contexts.

- LTB-1078, test-fold-accounting.R: the next-open plan takes the projected next bar of its own instrument and resolves its cost (reference; contract-execution-decision-and-fill-contexts)

## LCL-1079 (fast; maintainer)

Fractional long and short lots opened as 0.1 and 0.2 and closed by 0.3 leave no live lot and no cost basis
Source: contracts.md#contract-execution-fills-and-lots.

- LTB-1079, test-fold-accounting.R: fractional long and short lots closed to zero leave no live lot and no basis (reference; contract-execution-fills-and-lots)

## LCL-1080 (review; maintainer)

Availability results read their marks with one query bounded by its cutoff and report each pulse's priced flag, mark source and age as an inclusive-prefix oracle over the sealed bars does, which a strict cutoff does not
Source: contracts.md#contract-availability-valuation.

- LTB-1080, test-availability-marks.R: availability results read their marks with one bounded query and match the inclusive-prefix oracle (reference; contract-availability-valuation)

## LCL-1105 (fast; maintainer)

non-fill transitions invalidate entry without fabricating exit
Source: contracts.md#contract-context-pulse-data.

- LTB-1104, test-pulse-context-accessors.R: non-fill transitions invalidate entry without fabricating exit (reference; contract-context-pulse-data)

## LCL-1107 (fast; maintainer)

plain, uncarried and carried configuration hashes bind exact provenance
Source: contracts.md#contract-execution-identity.

- LTB-1106, test-current-records.R: plain, uncarried and carried configuration hashes bind exact provenance (reference; contract-execution-identity)

## LCL-1109 (fast; maintainer)

projection contexts manifest inspection only on demand
Source: contracts.md#contract-context-inspection.

- LTB-1108, test-pulse-context-accessors.R: projection contexts manifest inspection only on demand (invariant; contract-context-inspection)

## LCL-1111 (fast; maintainer)

pulse context exposes active aliases as flat columns
Source: contracts.md#contract-context-pulse-data.

- LTB-1110, test-pulse-context-accessors.R: pulse context exposes active aliases as flat columns (reference; contract-context-pulse-data)

## LCL-1113 (fast; maintainer)

interactive pulse snapshots expose strategy authoring helpers
Source: contracts.md#contract-context-pulse-data.

- LTB-1112, test-pulse-context-accessors.R: interactive pulse snapshots expose strategy authoring helpers (invariant; contract-context-pulse-data)

## LCL-1116 (fast; maintainer)

context payload failures are classed before projection
Source: contracts.md#contract-strategy-outputs.

- LTB-0086, test-strategy-context-entrances.R: context payload failures are classed before projection (negative; contract-strategy-outputs)

## LCL-1117 (fast; maintainer)

raw and convenience signals share raw values and eligibility; Flat feature reads stay plain raw vectors, while explicit signal helpers carry the buyable plane; Context signals cover the decision axis and carry the eligibility plane
Source: contracts.md#contract-strategy-decision-axis.

- LTB-0087, test-strategy-context-entrances.R: raw and convenience signals share raw values and eligibility (invariant; contract-strategy-decision-axis)

## LCL-1129 (review; maintainer)

flat context columns are named, lazy, strict and frozen; Runtime, experiment and snapshot pulse contexts expose one flat primitive surface, refuse all four retired frame names, preserve declared alias and unmapped radix order, agree on names and inspection values, omit snapshot-only alias metadata, expose missing bars as NA close values, and keep an independently valued retained context/helper result frozen
Source: contracts.md#contract-context-pulse-data.

- LTB-1128, test-fold-context.R: flat context columns are named, lazy, strict and frozen (negative; contract-context-pulse-data)

## LCL-1137 (review; maintainer)

history results are cutoff-exact suffixes and stay immutable
Source: contracts.md#contract-context-pulse-data.

- LTB-0298, test-fold-preparation.R: history results are cutoff-exact suffixes and stay immutable (negative; contract-context-pulse-data)

## LCL-1146 (review; maintainer)

availability sweeps stage history without semantic drift; Availability sweep and walk-forward workers preserve outcomes, hashes, ordering and caller RNG across one, two and three workers; each parallel fold stages its history invariant; and run, sweep and walk-forward features are calculated from the data start (LDG-3064) only to their own window end while addressing the matching columns of the shared projection
Source: contracts.md#contract-context-pulse-data.

- LTB-0295, test-fold-preparation.R: availability sweeps stage history without semantic drift (negative; contract-context-pulse-data)

## LCL-1147 (review; maintainer)

availability walk-forward accepts staged workers; Availability sweep and walk-forward workers preserve outcomes, hashes, ordering and caller RNG across one, two and three workers; each parallel fold stages its history invariant; and run, sweep and walk-forward features are calculated from the data start (LDG-3064) only to their own window end while addressing the matching columns of the shared projection
Source: contracts.md#contract-context-pulse-data.

- LTB-0296, test-fold-preparation.R: availability walk-forward accepts staged workers (negative; contract-context-pulse-data)

## LCL-1154 (fast; maintainer)

canonical fill transitions maintain flat context position facts
Source: contracts.md#contract-context-pulse-data.

- LTB-1153, test-fold-context.R: canonical fill transitions maintain flat context position facts (reference; contract-context-pulse-data)

## LCL-1156 (fast; maintainer)

canonical replay preserves real same-bar order and non-fill semantics
Source: contracts.md#contract-context-pulse-data.

- LTB-1155, test-fold-context.R: canonical replay preserves real same-bar order and non-fill semantics (negative; contract-context-pulse-data)

## LCL-1158 (review; maintainer)

restart rebuilds position facts from pulse one
Source: contracts.md#contract-context-pulse-data.

- LTB-1157, test-fold-context.R: restart rebuilds position facts from pulse one (reference; contract-context-pulse-data)

## LCL-1160 (review; maintainer)

durable restart preserves carried opening anchors
Source: contracts.md#contract-context-pulse-data.

- LTB-1159, test-fold-context.R: durable restart preserves carried opening anchors (reference; contract-context-pulse-data)

## LCL-1162 (review; maintainer)

three contiguous walk-forward windows retain entry and exit facts
Source: contracts.md#contract-context-pulse-data.

- LTB-1161, test-fold-context.R: three contiguous walk-forward windows retain entry and exit facts (invariant; contract-context-pulse-data)

## LCL-1164 (fast; maintainer)

preparation counters increment at one site per run and candidate
Source: contracts.md#contract-context-pulse-data.

- LTB-1163, test-fold-context.R: preparation counters increment at one site per run and candidate (negative; contract-context-pulse-data)

## LCL-1166 (fast; maintainer)

scheduled decision skips still count absolute entry age
Source: contracts.md#contract-context-pulse-data.

- LTB-1165, test-fold-context.R: scheduled decision skips still count absolute entry age (reference; contract-context-pulse-data)

## LCL-1169 (heavy_protocol; maintainer)

runtime strategy contexts expose strategy authoring helpers
Source: contracts.md#contract-context-pulse-data.

- LTB-1168, test-fold-context.R: runtime strategy contexts expose strategy authoring helpers (invariant; contract-context-pulse-data)

## LCL-1171 (heavy_protocol; maintainer)

feature-map strategies match across execution entrances
Source: contracts.md#contract-context-pulse-data.

- LTB-1170, test-fold-context.R: feature-map strategies match across execution entrances (reference; contract-context-pulse-data)

## LCL-1172 (review; maintainer)

pulse inspection uses the run feature path; Context-first signal, selection, weighting and sizing produce the same economic result through run and sweep; Interactive pulse inspection uses the same feature computation as a real run
Source: contracts.md#contract-context-pulse-data.

- LTB-0100, test-fold-context.R: pulse inspection uses the run feature path (reference; contract-context-pulse-data)

## LCL-1175 (review; maintainer)

strategy contexts expose only current feature values; Supported strategy-context operations expose current feature values but no indexable future projection
Source: contracts.md#contract-context-pulse-data.

- LTB-0089, test-fold-context.R: strategy contexts expose only current feature values (negative; contract-context-pulse-data)

## LCL-1176 (review; maintainer)

authored surface table matches real callback contexts; The installed strategy-context table describes the complete dense and availability callback surfaces; Every pulse context exposes the eligibility planes, and a dense run builds them once
Source: contracts.md#contract-context-pulse-data.

- LTB-0091, test-fold-context.R: authored surface table matches real callback contexts (invariant; contract-context-pulse-data)

## LCL-1182 (heavy_protocol; maintainer)

precomputed features refuse after a direct capture changes
Source: contracts.md#contract-context-feature-resolution.

- LTB-1181, test-fold-preparation.R: precomputed features refuse after a direct capture changes (negative; contract-context-feature-resolution)

## LCL-1183 (review; maintainer)

construction requires investor inputs and schedule queries are pure; Experiment construction requires explicit investor opening and costs, admits an evidenced zero-cash book, refuses pre-attached schedules, discloses costs and every-pulse scheduling, and gives run and sweep the same authoritative mixed-cadence query service
Source: contracts.md#contract-context-pulse-data.

- LTB-0531, test-fold-context.R: construction requires investor inputs and schedule queries are pure (negative; contract-context-pulse-data)

## LCL-1185 (fast; maintainer)

ledgr_target unwraps through the strategy target validator
Source: contracts.md#contract-strategy-outputs.

- LTB-1184, test-fold-context.R: ledgr_target unwraps through the strategy target validator (reference; contract-strategy-outputs)

## LCL-1187 (review; maintainer)

A selection becomes a fixed-quantity full-universe target
Source: contracts.md#contract-strategy-decision-axis.

- LTB-0117, test-fold-context.R: fixed-quantity targets follow the selection (reference; contract-strategy-decision-axis)

## LCL-1201 (fast; maintainer)

Availability conflicts respect half-open intervals, exact scope fields and source-correction ancestry.
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1200, test-availability-validators.R: validator adversaries preserve interval and scope semantics (reference; contract-snapshot-point-in-time-facts)

## LCL-1203 (fast; maintainer)

Persisted missing membership, lifetime and trading-status states raise the structural-conflict condition and name the missing state.
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1202, test-availability-validators.R: persisted missing states raise the domain condition (negative; contract-snapshot-point-in-time-facts)

## LCL-1205 (fast; maintainer)

Complete membership-set rows must satisfy header identity, clocks, completeness, membership and provenance before bypass, while interval conflicts remain visible.
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1204, test-availability-validators.R: setwise membership bypass validates every persisted invariant (negative; contract-snapshot-point-in-time-facts)

## LCL-1207 (review; maintainer)

Effective and knowledge clocks gate availability and features, while future facts change descendant identity without rewriting earlier context.
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1206, test-fold-availability.R: provider resolves facts only after effective and knowledge time (reference; contract-availability-provider-and-timing)

## LCL-1209 (review; maintainer)

Declared-session execution applies status and lifetime gates at the next open, keeps the terminal decision unexecuted and agrees between direct and sweep routes.
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1208, test-fold-availability.R: execution facts resolve at the declared next opening (reference; contract-availability-provider-and-timing)

## LCL-1211 (fast; maintainer)

availability target rules and post-risk closure fail closed; existing short holdings may hold or consume cash to cover
Source: contracts.md#contract-availability-targets.

- LTB-1210, test-fold-availability.R: availability target rules and post-risk closure fail closed (negative; contract-availability-targets)

## LCL-1213 (fast; maintainer)

affordability credits accepted reductions before purchases; a rejected sale never funds an unrelated purchase
Source: contracts.md#contract-availability-affordability.

- LTB-1212, test-fold-availability.R: affordability credits accepted reductions before purchases (reference; contract-availability-affordability)

## LCL-1215 (review; maintainer)

availability short guard runs after explicit long-only risk
Source: contracts.md#contract-availability-targets.

- LTB-1214, test-fold-availability.R: availability short guard runs after explicit long-only risk (negative; contract-availability-targets)

## LCL-1217 (review; maintainer)

stale valuation marks feed max-weight without pricing execution
Source: contracts.md#contract-availability-valuation.

- LTB-1216, test-fold-availability.R: stale valuation marks feed max-weight without pricing execution (reference; contract-availability-valuation)

## LCL-1218 (review; maintainer)

incomplete completion evidence matches persisted record; valuation exhaustion commits an incomplete direct-run prefix; venue sessions age marks across a whole-feed outage; completion affected IDs come only from stopped diagnostics; Incomplete and complete runs report persisted completion evidence
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-0064, test-fold-availability.R: incomplete completion evidence matches persisted record (reference; contract-result-completion-and-valuation)

## LCL-1220 (review; maintainer)

current-mark-only valuation stops on the first missing session
Source: contracts.md#contract-availability-valuation.

- LTB-1219, test-fold-availability.R: current-mark-only valuation stops on the first missing session (reference; contract-availability-valuation)

## LCL-1222 (review; maintainer)

an unlabeled known-inactive holding stops before it can freeze
Source: contracts.md#contract-availability-valuation.

- LTB-1221, test-fold-availability.R: an unlabeled known-inactive holding stops before it can freeze (reference; contract-availability-valuation)

## LCL-1224 (review; maintainer)

prepared valuation and linear event growth coexist in one eventful fold; execution-time membership changes are diagnostic only; terminal assertions stop without fabricated settlement
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1223, test-fold-availability.R: prepared valuation and linear event growth coexist in one eventful fold (reference; contract-availability-provider-and-timing)

## LCL-1226 (fast; maintainer)

affected exposure is gross and missing references fail closed
Source: contracts.md#contract-availability-valuation.

- LTB-1225, test-fold-availability.R: affected exposure is gross and missing references fail closed (reference; contract-availability-valuation)

## LCL-1228 (review; maintainer)

a blocked exit executes only after a new zero target; execution diagnostics retain ordered gate reasons
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1227, test-fold-availability.R: a blocked exit executes only after a new zero target (reference; contract-availability-provider-and-timing)

## LCL-1230 (review; maintainer)

decision traces replace a failed attempt on fresh restart
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-1229, test-fold-availability.R: decision traces replace a failed attempt on fresh restart (negative; contract-persistence-fold-evidence)

## LCL-1232 (review; maintainer)

unexpected fold errors roll back economics and retain error diagnostics
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-1231, test-fold-availability.R: unexpected fold errors roll back economics and retain error diagnostics (negative; contract-persistence-fold-evidence)

## LCL-1234 (review; maintainer)

Committed diagnostic, ledger, equity, completion and identity surfaces preserve their frozen baseline, and interruption, exception and nonmember failures roll back or restart with their original evidence.
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-1233, test-fold-availability.R: direct persisted rows match the recorded baseline (reference; contract-persistence-fold-evidence)

## LCL-1236 (review; maintainer)

terminal completion recovers projections without strategy replay; complete availability runs recover finalization without strategy replay
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-1235, test-fold-availability.R: terminal completion recovers projections without strategy replay (reference; contract-result-completion-and-valuation)

## LCL-1238 (review; maintainer)

terminal completion validation rejects invalid incomplete bounds; malformed terminal completion evidence fails closed
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-1237, test-fold-availability.R: terminal completion validation rejects invalid incomplete bounds (negative; contract-result-completion-and-valuation)

## LCL-1240 (review; maintainer)

achieved incomplete shortcuts require their finalized prefix
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-1239, test-fold-availability.R: achieved incomplete shortcuts require their finalized prefix (negative; contract-result-completion-and-valuation)

## LCL-1242 (review; maintainer)

parallel availability sweeps return the same compact terminal evidence
Source: contracts.md#contract-persistence-fold-evidence.

- LTB-1241, test-fold-availability.R: parallel availability sweeps return the same compact terminal evidence (reference; contract-persistence-fold-evidence)

## LCL-1244 (review; maintainer)

walk-forward stops a carry-state chain on incomplete test evidence
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-1243, test-fold-availability.R: walk-forward stops a carry-state chain on incomplete test evidence (reference; contract-execution-walk-forward-folds)

## LCL-1245 (review; maintainer)

walk-forward hydrates heterogeneous gaps on the session calendar; Resume and walk-forward carry preserve lot state and opening basis
Source: contracts.md#contract-execution-walk-forward-folds.

- LTB-0024, test-fold-availability.R: walk-forward hydrates heterogeneous gaps on the session calendar (reference; contract-execution-walk-forward-folds)

## LCL-1247 (review; maintainer)

Prepared availability views preserve literal bitemporal membership, status and lifetime outcomes, default an empty declared status family to active and reproduce durable inspection evidence after reopen.
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1246, test-fold-availability.R: prepared provider preserves the frozen provider witnesses (reference; contract-availability-provider-and-timing)

## LCL-1249 (fast; maintainer)

the production provider is query-order independent
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1248, test-fold-availability.R: the production provider is query-order independent (invariant; contract-availability-provider-and-timing)

## LCL-1251 (review; maintainer)

public membership resolution agrees with prepared views
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1250, test-fold-availability.R: public membership resolution agrees with prepared views (reference; contract-availability-provider-and-timing)

## LCL-1253 (review; maintainer)

provider orders members before stable held nonmembers
Source: contracts.md#contract-availability-context-and-state.

- LTB-1252, test-fold-availability.R: provider orders members before stable held nonmembers (reference; contract-availability-context-and-state)

## LCL-1255 (fast; maintainer)

prepared valuation advances finite closes without rescanning prefixes
Source: contracts.md#contract-availability-valuation.

- LTB-1254, test-fold-availability.R: prepared valuation advances finite closes without rescanning prefixes (reference; contract-availability-valuation)

## LCL-1257 (fast; maintainer)

seal validates complete sets before bypassing their rows
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1256, test-fold-availability.R: seal validates complete sets before bypassing their rows (reference; contract-snapshot-point-in-time-facts)

## LCL-1258 (review; maintainer)

a resumed plan binds past entitlements like the fresh fold; composition binds each fact at the fold's boundary; A resumed corporate-action plan and the composition report bind each past entitlement to the position after every event at or before the pulse before the entitlement pulse (the opening positions on the first pulse; nothing before the first pulse or after the last pulse processed, which for an INCOMPLETE run is its stop pulse), as the fresh fold does
Source: contracts.md#contract-result-corporate-actions.

- LTB-0217, test-fold-corporate-actions.R: a resumed plan binds past entitlements like the fresh fold (reference; contract-result-corporate-actions)

## LCL-1259 (review; maintainer)

a held refused dividend is counted and reads unsupported; a held refused dividend is counted and reads unsupported (LFB-014); the report_only choice count is the held facts on the unsupported route (LDG-3091); a held corporate action ledgr does not model is reported or refused; A refused (complete = FALSE) corporate-action fact whose parent the run held at entitlement is counted under its sealed reason in refusal_counts with its absolute entitled quantity in refusal_entitled_quantity, counts in unsupported_facts and makes corporate_action_fidelity read unsupported under the research preset, in an availability-aware and a dense run; nothing posts for it; sealed_refusal_counts counts every sealed refused fact; print() shows both counts; Under unsupported_quantity = "report_only" the summary's unsupported_quantity.report_only choice count equals unsupported_facts, the held facts on the unsupported-quantity route with refused facts included (one held refused fact reads 1; with a held unmodeled fact, 2; or a held spin-off on the composition side, 2), in an availability-aware and a dense run, and prints on the Exercised choices block; under the strict preset both unsupported_quantity choice counts read 0; A held complete corporate-action fact ledgr does not model (an unknown subtype, or an acquisition in a dense run or dense sweep) is counted in unsupported_facts with fidelity unsupported under the research preset and refused under the strict preset; an unheld one is not reported; A corporate-action cash or quantity settlement refused by policy ends an availability run INCOMPLETE with its accepted prefix, the exact reason token, a stopped diagnostic and fidelity unsupported; the run opens and reruns unchanged; a dense run still raises the classed refusal
Source: contracts.md#contract-result-corporate-actions.

- LTB-0451, test-fold-corporate-actions.R: a held refused dividend is counted and reads unsupported (reference; contract-result-corporate-actions)

## LCL-1260 (review; maintainer)

the strict preset refuses a held refused fact in each mode's existing form; a declared corporate-action refusal stops the run typed; Under unsupported_quantity = "refuse" a held refused fact that is the fixture's only held corporate-action fact stops both a declared-session and fixed-basket run INCOMPLETE with corporate_action_quantity_refused; the unsupported_quantity identities read v002; A corporate-action cash or quantity settlement refused by policy ends an availability run INCOMPLETE with its accepted prefix, the exact reason token, a stopped diagnostic and fidelity unsupported; the run opens and reruns unchanged; a dense run still raises the classed refusal
Source: contracts.md#contract-result-corporate-actions.

- LTB-0452, test-fold-corporate-actions.R: the strict preset refuses a held refused fact in each mode's existing form (negative; contract-result-corporate-actions)

## LCL-1262 (review; maintainer)

opening events preserve normalized timestamp instants
Source: contracts.md#contract-availability-provider-and-timing.

- LTB-1261, test-fold-availability.R: opening events preserve normalized timestamp instants (reference; contract-availability-provider-and-timing)

## LCL-1300 (fast; maintainer)

The public risk constructors store their canonical type and weight fields or a parameter reference, print their steps, and refuse a weight that is not one finite number in (0, 1]
Source: contracts.md#contract-execution-target-risk.

- LTB-1300, test-risk-model.R: risk constructors store their canonical fields, print their steps and refuse invalid weights (reference; contract-execution-target-risk)

## LCL-1301 (fast; maintainer)

A risk chain flattens nested and no-op steps, an empty chain is the no-op model, and a callback or an unclassed lookalike refuses with ledgr_invalid_risk_model
Source: contracts.md#contract-execution-target-risk.

- LTB-1301, test-risk-model.R: risk chains flatten nested and no-op steps and accept only ledgr risk objects (negative; contract-execution-target-risk)

## LCL-1302 (fast; maintainer)

risk_chain_hash is a 64-digit SHA-256 identity, equal for equal chains and different for a changed weight or step order; risk_plan_json carries the schema and step type IDs; omitted, NULL, ledgr_risk_none() and an empty chain have one plan and one hash
Source: contracts.md#contract-execution-target-risk.

- LTB-1302, test-risk-model.R: risk identity is a deterministic content hash, and every no-op form has the same plan (invariant; contract-execution-target-risk)

## LCL-1303 (fast; maintainer)

A risk plan's JSON rebuilds a public risk object with the same JSON bytes and hash, keeping a parameter reference's kind and name, and the plan payload is an unclassed list without functions that serializes
Source: contracts.md#contract-execution-target-risk.

- LTB-1303, test-risk-model.R: a risk plan's JSON rebuilds the same public risk object and is a plain serializable value (invariant; contract-execution-target-risk)

## LCL-1304 (fast; maintainer)

Compiling a parameterized risk plan binds the candidate's value into its one compiled step, and an absent parameter refuses with ledgr_risk_plan_parameter_missing
Source: contracts.md#contract-execution-target-risk.

- LTB-1304, test-risk-model.R: a compiled risk plan binds its parameter once and refuses an absent one (reference; contract-execution-target-risk)

## LCL-1305 (fast; maintainer)

A pulse's fills are cost-resolved in one batch call before any P4 fill record of the pulse, no hold pulse resolves, and the pulse's two fill rows publish in decision-axis order as one block (at the default publication bound)
Source: contracts.md#contract-execution-event-staging.

- LTB-1305, test-fold-risk.R: a pulse's fills are cost-resolved in one batch before any fill record and publish as one ordered block (reference; contract-execution-event-staging)

## LCL-1306 (fast; maintainer)

With zero cash, a same-pulse sale funds a buy that precedes it on the decision axis: both fill, in axis order, with net cash delta 2 and final positions BBB 1 and AAA 0
Source: contracts.md#contract-availability-affordability.

- LTB-1306, test-fold-risk.R: with zero cash, a same-pulse sale funds a buy earlier on the decision axis (reference; contract-availability-affordability)

## LCL-1307 (fast; maintainer)

A binding max-weight cap keeps a short target's sign: -50 units at price 10 under a 10 percent cap of 1000 equity become -10
Source: contracts.md#contract-execution-target-risk.

- LTB-1307, test-fold-risk.R: a binding max-weight cap keeps a short target's sign (reference; contract-execution-target-risk)

## LCL-1308 (heavy_protocol; maintainer)

A public ledgr_run() applies the long-only step: a requested short target commits no ledger row
Source: contracts.md#contract-execution-target-risk.

- LTB-1308, test-fold-risk.R: a public run applies the long-only step to a negative target (reference; contract-execution-target-risk)

## LCL-1309 (review; maintainer)

Risk parameters resolve through sweep candidate params (a higher cap completes with more final equity), an invalid resolved value fails only its candidate or stops the sweep with ledgr_invalid_risk_model, and every row keeps the parameterized plan's hash and JSON
Source: contracts.md#contract-execution-target-risk.

- LTB-1309, test-fold-risk.R: risk parameters resolve per sweep candidate, and a bad value fails its candidate or stops the sweep (negative; contract-execution-target-risk)

## LCL-1310 (fast; maintainer)

A strategy return missing an instrument refuses as ledgr_invalid_strategy_result, while a non-finite post-risk quantity refuses with the distinct ledgr_invalid_post_risk_targets class whose parent is ledgr_invalid_strategy_result
Source: contracts.md#contract-execution-target-risk.

- LTB-1310, test-fold-risk.R: a missing target and a non-finite post-risk quantity refuse with distinct classes (negative; contract-execution-target-risk)

## LCL-1311 (fast; maintainer)

The derived-state rebuild replays two stored fills into position 1, fee-adjusted cash and marked equity rows, a second rebuild changes nothing and the ledger is not written, and an empty ledger yields no positions and opening-cash equity rows on every bar; this low-level reconstruction rebuilds the persisted derived artifacts, and the public ledgr_state_reconstruct() returns positions (one row per universe instrument), cash, pnl and the equity curve, with the three equity rows persisted
Source: contracts.md#contract-result-reconstruction.

- LTB-1311, test-derived-state.R: a rebuild replays stored fills into positions, fee-adjusted cash and marked equity, idempotently; an empty ledger keeps the opening cash, also through ledgr_state_reconstruct() (reference; contract-result-reconstruction)

## LCL-1312 (fast; maintainer)

A rebuild that refuses invalid typed fill effects with ledgr_invalid_ledger_meta deletes no stored equity row
Source: contracts.md#contract-result-reconstruction.

- LTB-1312, test-derived-state.R: a rebuild that refuses invalid typed fill effects keeps the stored equity rows (negative; contract-result-reconstruction)

## LCL-1313 (fast; maintainer)

A risk parameter whose value is itself an unresolved ledgr_param() refuses with ledgr_invalid_risk_plan before any fold: on a run, as a sweep candidate's setup failure, and before a later step's invalid weight
Source: contracts.md#contract-execution-target-risk.

- LTB-1313, test-fold-risk.R: a risk parameter whose value is an unresolved ledgr_param() refuses at setup, before any fold (negative; contract-execution-target-risk)

## LCL-0170 (fast; maintainer)

Exact labels, the default entry and haircut arithmetic price one terminal pulse
Source: Cut 6 LDG-2955.

- LTB-0170, test-fold-finalisation.R: an exact label and the default entry price two terminals on one pulse, with haircut arithmetic (reference; contract-availability-valuation)

## LCL-0215 (fast; maintainer)

A complete typed replacement changed through in-place list mutation is persisted with its current value
Source: Cut 11 LDG-2986, WS22 Codex close review F1; Cut 7 LDG-3185.

- LTB-0215, test-fold-strategy-outputs.R: a complete typed replacement changed in place before it is returned is carried with its current value (reference; contract-availability-context-and-state)

## LCL-1365 (fast; maintainer)

Strategy targets naming a missing and an extra instrument, an infinite quantity or a returned helper selection refuse with the recorded class and message, while a reordered plain vector and a ledgr_target come back bare in axis order
Source: contracts.md#contract-strategy-outputs.

- LTB-1365, test-fold-strategy-outputs.R: targets with a missing and an extra name, an infinite quantity or a returned selection refuse; a ledgr_target unwraps in axis order (negative; contract-strategy-outputs)

## LCL-1366 (review; maintainer)

A run configuration hash ignores the order of state declarations but changes with a declared default or type, and every live strategy callback sees ctx$state as a ledgr_strategy_state_view list
Source: contracts.md#contract-availability-context-and-state.

- LTB-1366, test-fold-strategy-outputs.R: declaration order leaves a run's configuration hash unchanged, a changed default or type changes it, and every live callback sees a state view list (invariant; contract-availability-context-and-state)

## LCL-1400 (review; maintainer)

restart replaces attempt output and matches a clean run
Source: contracts.md#contract-persistence-completion-evidence.

- LTB-1400, test-snapshot-open-and-trust.R: restart replaces attempt output and matches a clean run (invariant; contract-persistence-completion-evidence)

## LCL-1401 (fast; maintainer)

Canonical JSON preserves literal bytes, key order and reader shapes
Source: contracts.md#contract-json-durable-bytes.

- LTB-1401, test-json-durable-bytes.R: Canonical JSON preserves literal bytes, key order and reader shapes (reference; contract-json-durable-bytes)

## LCL-1402 (review; maintainer)

the reader rejects a bad path and a non-UTF-8 encoding
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1402, test-snapshot-bar-validation.R: the reader rejects a bad path and a non-UTF-8 encoding (reference; contract-snapshot-bar-validation)

## LCL-1403 (review; maintainer)

every persisted instrument text column keeps an all-numeric value verbatim
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1403, test-snapshot-bar-validation.R: every persisted instrument text column keeps an all-numeric value verbatim (reference; contract-snapshot-bar-validation)

## LCL-1404 (review; maintainer)

an empty field is missing and a literal NA is text
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1404, test-snapshot-bar-validation.R: an empty field is missing and a literal NA is text (reference; contract-snapshot-bar-validation)

## LCL-1405 (review; maintainer)

each malformed file fails with its recorded class and message
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1405, test-snapshot-bar-validation.R: each malformed file fails with its recorded class and message (reference; contract-snapshot-bar-validation)

## LCL-1406 (review; maintainer)

a malformed numeric past the type sample still fails, at the reader
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1406, test-snapshot-bar-validation.R: a malformed numeric past the type sample still fails, at the reader (reference; contract-snapshot-bar-validation)

## LCL-1407 (review; maintainer)

a quarantined row's extra columns do not reach the snapshot hash
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1407, test-snapshot-bar-validation.R: a quarantined row's extra columns do not reach the snapshot hash (reference; contract-snapshot-bar-validation)

## LCL-1408 (review; maintainer)

a quarantined row's saved copy must be an object with the bar keys
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1408, test-snapshot-bar-validation.R: a quarantined row's saved copy must be an object with the bar keys (reference; contract-snapshot-bar-validation)

## LCL-1409 (fast; maintainer)

Synthetic bars are deterministic, schema compatible and argument checked
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1409, test-snapshot-bar-validation.R: Synthetic bars are deterministic, schema compatible and argument checked (invariant; contract-snapshot-bar-validation)

## LCL-1410 (fast; maintainer)

corporate-action facts validate each sealed field
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-0027, test-snapshot-point-in-time-facts.R: corporate-action facts validate each sealed field (reference; contract-snapshot-point-in-time-facts)

## LCL-1411 (fast; maintainer)

Fact preparation preserves the frozen family bytes, identities and bundle hashes. Exact canonical bytes and identities for every registered fact-family clock shape
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-0042, test-snapshot-point-in-time-facts.R: Fact preparation preserves the frozen family bytes, identities and bundle hashes (reference; contract-snapshot-point-in-time-facts)

## LCL-1412 (fast; maintainer)

fact deduplication retains exact outcomes
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-0043, test-snapshot-point-in-time-facts.R: fact deduplication retains exact outcomes (negative; contract-snapshot-point-in-time-facts)

## LCL-1413 (fast; maintainer)

constructors retain validation precedence
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-0044, test-snapshot-point-in-time-facts.R: constructors retain validation precedence (negative; contract-snapshot-point-in-time-facts)

## LCL-1414 (review; maintainer)

every persisted fact table remains corruption-bound. Fresh and reopened sealed facts retain rule-4 identity and reject persisted timestamp corruption
Source: contracts.md#contract-snapshot-identity-and-verification.

- LTB-0048, test-snapshot-identity.R: every persisted fact table remains corruption-bound (reference; contract-snapshot-identity-and-verification)

## LCL-1415 (fast; maintainer)

core indicator fingerprints remain stable
Source: contracts.md#contract-execution-identity.

- LTB-1410, test-json-durable-bytes.R: core indicator fingerprints remain stable (reference; contract-execution-identity)

## LCL-1416 (review; maintainer)

TTR indicator fingerprints remain stable by TTR version
Source: contracts.md#contract-execution-identity.

- LTB-1411, test-json-durable-bytes.R: TTR indicator fingerprints remain stable by TTR version (reference; contract-execution-identity)

## LCL-1417 (review; maintainer)

Every entry point enforces calendar coverage and resolves New York opening dates. A calendar starting after the first sealed bar also refuses on sweep and walk-forward and leaves a covered window running; on New York calendars an opening dated on or before the first session runs with run and sweep agreeing, and a request from the calendar's first civil day runs when bars start a day earlier
Source: contracts.md#contract-availability-activation-and-calendar.

- LTB-0224, test-snapshot-point-in-time-facts.R: Every entry point enforces calendar coverage and resolves New York opening dates (reference; contract-availability-activation-and-calendar)

## LCL-1418 (review; maintainer)

an off-session bar is sealed, recorded and reported, never a pulse. Under quarantine an off-session record sits beside a quarantined row and the acknowledgement counts only the quarantined one; sealed records keep latin1 text as UTF-8 and infinite extra values as strings, both as canonical JSON
Source: contracts.md#contract-snapshot-off-session-bars.

- LTB-0226, test-snapshot-off-session-bars.R: an off-session bar is sealed, recorded and reported, never a pulse (reference; contract-snapshot-off-session-bars)

## LCL-1419 (review; maintainer)

results name the universe kind and the assumption-backed fact families. A membership rule rests only on its own universe: an assumed second universe in the same snapshot does not label an evidenced one, and its own rule run is labeled
Source: contracts.md#contract-availability-disclosure.

- LTB-0234, test-snapshot-point-in-time-facts.R: results name the universe kind and the assumption-backed fact families (reference; contract-availability-disclosure)

## LCL-1420 (review; maintainer)

Promotion records every execution identity and warns on each mismatching field. ledgr_promote() warns naming exactly the differing identity for a universe, a valuation-policy, a corporate-action-policy and an opening variant
Source: contracts.md#contract-promotion-commit.

- LTB-0235, test-snapshot-identity.R: Promotion records every execution identity and warns on each mismatching field (reference; contract-promotion-commit)

## LCL-1421 (review; maintainer)

run and session identity bind snapshot content under identity rule 6. A walk-forward session records the current identity rule (6 after Cut 28) in its meta and rerunning identical arguments reuses the same current session
Source: contracts.md#contract-execution-identity.

- LTB-0236, test-snapshot-identity.R: run and session identity bind snapshot content under identity rule 6 (invariant; contract-execution-identity)

## LCL-1422 (fast; maintainer)

ledgr_snapshot_from_df rejects sub-second POSIXct bars
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1412, test-snapshot-bar-validation.R: ledgr_snapshot_from_df rejects sub-second POSIXct bars (negative; contract-snapshot-bar-validation)

## LCL-1423 (review; maintainer)

ledgr_snapshot_from_df allows custom snapshot IDs and warns on malformed generated-style IDs
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1413, test-snapshot-open-and-trust.R: ledgr_snapshot_from_df allows custom snapshot IDs and warns on malformed generated-style IDs (reference; contract-snapshot-open-and-trust)

## LCL-1424 (fast; maintainer)

ledgr_snapshot_from_df requires chronological bars per instrument
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1414, test-snapshot-bar-validation.R: ledgr_snapshot_from_df requires chronological bars per instrument (negative; contract-snapshot-bar-validation)

## LCL-1425 (review; maintainer)

Direct construction infers metadata and runs without rehashing selector bars
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1415, test-snapshot-open-and-trust.R: Direct construction infers metadata and runs without rehashing selector bars (reference; contract-snapshot-open-and-trust)

## LCL-1426 (review; maintainer)

bars CSV rounds OHLCV to 8 decimals
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1416, test-snapshot-bar-validation.R: bars CSV rounds OHLCV to 8 decimals (reference; contract-snapshot-bar-validation)

## LCL-1427 (review; maintainer)

a timestamp without a trailing Z is accepted and normalized
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1417, test-snapshot-bar-validation.R: a timestamp without a trailing Z is accepted and normalized (reference; contract-snapshot-bar-validation)

## LCL-1428 (review; maintainer)

UTF-8 BOM in bars CSV header is tolerated
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1418, test-snapshot-bar-validation.R: UTF-8 BOM in bars CSV header is tolerated (reference; contract-snapshot-bar-validation)

## LCL-1429 (review; maintainer)

the mixed-form fallback produces literal canonical timestamps
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1419, test-snapshot-bar-validation.R: the mixed-form fallback produces literal canonical timestamps (reference; contract-snapshot-bar-validation)

## LCL-1430 (review; maintainer)

Invalid timestamp inputs refuse with the declared classes and messages
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1420, test-snapshot-bar-validation.R: Invalid timestamp inputs refuse with the declared classes and messages (negative; contract-snapshot-bar-validation)

## LCL-1431 (fast; maintainer)

Snapshot creation persists metadata, generates IDs and refuses duplicates
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1421, test-snapshot-open-and-trust.R: Snapshot creation persists metadata, generates IDs and refuses duplicates (reference; contract-snapshot-open-and-trust)

## LCL-1432 (fast; maintainer)

Snapshot discovery returns metadata and counts through connections and paths
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1422, test-snapshot-open-and-trust.R: Snapshot discovery returns metadata and counts through connections and paths (reference; contract-snapshot-open-and-trust)

## LCL-1433 (fast; maintainer)

snapshot hash timestamp encoding fails closed on invalid input
Source: contracts.md#contract-snapshot-identity-and-verification.

- LTB-1423, test-snapshot-identity.R: snapshot hash timestamp encoding fails closed on invalid input (reference; contract-snapshot-identity-and-verification)

## LCL-1434 (fast; maintainer)

ledgr_snapshot_info returns required columns and counts
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1424, test-snapshot-open-and-trust.R: ledgr_snapshot_info returns required columns and counts (reference; contract-snapshot-open-and-trust)

## LCL-1435 (review; maintainer)

Opening without an ID selects exactly one sealed snapshot or refuses ambiguity
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1425, test-snapshot-open-and-trust.R: Opening without an ID selects exactly one sealed snapshot or refuses ambiguity (reference; contract-snapshot-open-and-trust)

## LCL-1436 (review; maintainer)

snapshot_load refuses missing and unsealed snapshots
Source: contracts.md#contract-snapshot-open-and-trust.

- LTB-1426, test-snapshot-open-and-trust.R: snapshot_load refuses missing and unsealed snapshots (reference; contract-snapshot-open-and-trust)

## LCL-1437 (fast; maintainer)

successful seal flips status and stores hash + sealed_at_utc
Source: contracts.md#contract-snapshot-identity-and-verification.

- LTB-1427, test-snapshot-identity.R: successful seal flips status and stores hash + sealed_at_utc (invariant; contract-snapshot-identity-and-verification)

## LCL-1438 (fast; maintainer)

hashing error during seal marks snapshot FAILED with no partial seal
Source: contracts.md#contract-snapshot-identity-and-verification.

- LTB-1428, test-snapshot-identity.R: hashing error during seal marks snapshot FAILED with no partial seal (reference; contract-snapshot-identity-and-verification)

## LCL-1439 (review; maintainer)

Invalid bars refuse sealing without publishing a hash or sealed status. No zero or negative open, high, low or close (after rounding to 8 digits) is stored: a fact-bearing ingest reports ohlc_non_positive and refuses or quarantines the row, the seal check refuses one written by any other path, and zero volume with positive prices seals and fills
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-0222, test-snapshot-bar-validation.R: Invalid bars refuse sealing without publishing a hash or sealed status (negative; contract-snapshot-bar-validation)

## LCL-1440 (fast; maintainer)

UTC conversion preserves supported instants and refuses invalid timestamp strings
Source: contracts.md#contract-snapshot-bar-validation.

- LTB-1429, test-snapshot-bar-validation.R: UTC conversion preserves supported instants and refuses invalid timestamp strings (reference; contract-snapshot-bar-validation)

## LCL-1500 (fast; maintainer)

The namespace exports exactly the locked list of public names, with the recorded formals of ledgr_universe_members(), ledgr_valuation_stale(), ledgr_experiment_plan() and ledgr_snapshot_open(), and qlcal is a suggested dependency that is never imported
Source: contracts.md#contract-public-name-shapes.

- LTB-1500, test-public-name-shapes.R: the package exports exactly the locked list of public names and keeps qlcal a suggested dependency (reference; contract-public-name-shapes)

## LCL-1501 (review; maintainer)

ledgr_state_reconstruct() refuses a backtest object with ledgr_invalid_args and a run_id without a connection with ledgr_invalid_con, each message naming the supported ledgr_state_reconstruct(run_id, con) call
Source: contracts.md#contract-result-reconstruction.

- LTB-1501, test-public-name-shapes.R: ledgr_state_reconstruct refuses a backtest object or a missing connection and names the supported call (negative; contract-result-reconstruction)

## LCL-1502 (fast; maintainer)

ledgr_opening() normalises its date to ISO UTC and sorts position and cost-basis names, and refuses non-positive or missing cash, unnamed or negative positions and a cost basis without a matching position with ledgr_invalid_opening
Source: contracts.md#contract-config-construction.

- LTB-1502, test-config-construction.R: ledgr_opening normalises its date and names and refuses invalid cash, positions and cost basis (negative; contract-config-construction)

## LCL-1503 (fast; maintainer)

ledgr_experiment() builds a ledgr_experiment on a sealed snapshot with the given universe or, without one, every snapshot instrument, list features, next-open timing, the cost model's hash and plan, no execution_mode and the zero risk-free metric context, and writes no run row
Source: contracts.md#contract-config-construction.

- LTB-1503, test-config-construction.R: ledgr_experiment builds a validated experiment with the documented defaults and writes no run row (reference; contract-config-construction)

## LCL-1504 (fast; maintainer)

ledgr_experiment() refuses an unsealed snapshot with ledgr_invalid_experiment
Source: contracts.md#contract-config-construction.

- LTB-1504, test-config-construction.R: ledgr_experiment refuses an unsealed snapshot (negative; contract-config-construction)

## LCL-1505 (heavy_protocol; maintainer)

ledgr_experiment() refuses a strategy without exactly (ctx, params), an unknown or duplicated universe, features that are not indicators or a feature function, and an opening position outside the universe, with their contracted classes
Source: contracts.md#contract-config-construction.

- LTB-1505, test-config-construction.R: ledgr_experiment refuses a malformed strategy, universe, feature set or opening (negative; contract-config-construction)

## LCL-1506 (fast; maintainer)

ledgr_opening_from_broker() is a reserved hook that refuses every call with ledgr_broker_adapter_not_supported
Source: contracts.md#contract-config-construction.

- LTB-1506, test-config-construction.R: ledgr_opening_from_broker refuses every call as a reserved hook (negative; contract-config-construction)

## LCL-1507 (fast; maintainer)

The config validator refuses each missing or invalid required field (initial cash, universe, date range, time zone, cost and timing identity, pulse, seed, universe-rule schema) naming the field, refuses a config without sealed-snapshot data with ledgr_snapshot_required before any fold, and accepts a current config as a list and as its canonical JSON
Source: contracts.md#contract-config-construction.

- LTB-1507, test-config-construction.R: config validation names each missing or invalid required field, refuses raw data and accepts a current config as a list or JSON (negative; contract-config-construction)

## LCL-1508 (fast; maintainer)

Canonical JSON contains no environment address or serialized environment and refuses an environment value
Source: contracts.md#contract-json-durable-bytes.

- LTB-1508, test-execution-identity.R: canonical JSON carries no environment address and refuses an environment value (negative; contract-json-durable-bytes)

## LCL-1510 (fast; maintainer)

config_hash excludes db_path, run_id, alias declaration order, snapshot_db_path, the store-local snapshot_id, the derived feature_set_hash and any sweep retention policy, and changes with the seed and a feature fingerprint
Source: contracts.md#contract-execution-identity.

- LTB-1510, test-execution-identity.R: config_hash ignores store paths, run-local diagnostics, the derived feature-set hash and sweep retention, and changes with the seed or a feature fingerprint (invariant; contract-execution-identity)

## LCL-1511 (fast; maintainer)

A fixed cost-chain config under identity rule 6 hashes to its recorded config_hash literal
Source: contracts.md#contract-execution-identity.

- LTB-1511, test-execution-identity.R: a cost-chain config under identity rule 6 hashes to its recorded literal (reference; contract-execution-identity)

## LCL-1512 (heavy_protocol; maintainer)

An experiment without a risk chain carries the no-op risk model, hash and plan JSON, and its committed run's config carries the same
Source: contracts.md#contract-execution-target-risk.

- LTB-1512, test-execution-identity.R: an experiment and its committed run carry the no-op risk identity when risk is omitted (reference; contract-execution-target-risk)

## LCL-1513 (fast; maintainer)

config_hash refuses a config without risk identity with ledgr_invalid_config, equates the NULL risk plan with the no-op plan, and changes with the cost or risk chain
Source: contracts.md#contract-execution-target-risk.

- LTB-1513, test-execution-identity.R: config_hash refuses a config without risk identity, equates NULL risk with the no-op plan and changes with the cost or risk chain (invariant; contract-execution-target-risk)

## LCL-1514 (fast; maintainer)

The config validator accepts current risk identity and refuses a risk hash that does not match its plan, or a malformed plan, naming risk_chain.risk_chain_hash
Source: contracts.md#contract-execution-target-risk.

- LTB-1514, test-execution-identity.R: config validation accepts current risk identity and refuses a mismatched risk hash or plan (negative; contract-execution-target-risk)

## LCL-1515 (heavy_protocol; maintainer)

A run's feature_set_hash is the hash of its feature fingerprints and is the same on its config, run info, run list and reopened handle
Source: contracts.md#contract-execution-identity.

- LTB-1515, test-execution-identity.R: a run exposes the hash of its feature fingerprints on its config, run info, run list and reopened handle (invariant; contract-execution-identity)

## LCL-1516 (fast; maintainer)

Schema creation, repeated creation and validation return TRUE and issue no write statement against the store
Source: contracts.md#contract-persistence-current-format.

- LTB-0039, test-persistence-current-format.R: schema creation, repeated, and validation write nothing to the store (negative; contract-persistence-current-format)

## LCL-1517 (heavy_protocol; maintainer)

A completed run's row (DONE, config JSON and hash, its snapshot, no error), its ledger and equity rows, and its label, archive and tags are visible from a fresh connection
Source: contracts.md#contract-persistence-connections.

- LTB-1517, test-persistence-connections.R: a completed run, its ledger and equity rows and its label, archive and tags are visible from a fresh connection (invariant; contract-persistence-connections)

## LCL-1518 (review; maintainer)

summary() reports a feature whose warmup exceeds an instrument's own bar count and leaves fills, trades, metrics and the run row unchanged
Source: contracts.md#contract-result-read-surfaces.

- LTB-1518, test-persistence-durability.R: summary reports a warmup the data cannot reach and changes no result, metric or run row (reference; contract-result-read-surfaces)

## LCL-1519 (review; maintainer)

ledgr_run_label() sets and clears a label on runs of any status without changing run_id, config_hash, snapshot_id or the status, and refuses a missing run or an NA label; ledgr_run_archive() keeps a running run's status
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-1519, test-persistence-run-lifecycle.R: ledgr_run_label sets and clears a label on runs of any status without changing identity (invariant; contract-persistence-run-lifecycle)

## LCL-1520 (review; maintainer)

The run list shows every run as a tibble with its identity columns but no JSON payloads and ends with the sixteen completion and valuation fields; ledgr_run_archive() records its reason and time once, hides the run from the default list, keeps identity and run open, and refuses a missing run or an NA reason
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-1520, test-persistence-run-lifecycle.R: the run list shows every run with its completion projection, and an idempotent archive hides a run without changing identity (invariant; contract-persistence-run-lifecycle)

## LCL-1521 (review; maintainer)

ledgr_run_open() opens an archived completed run and refuses a failed run with ledgr_run_not_complete
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-1521, test-persistence-run-lifecycle.R: ledgr_run_open refuses a failed run and opens an archived completed run (negative; contract-persistence-run-lifecycle)

## LCL-1522 (review; maintainer)

Run tags are trimmed and deduplicated, read back by run and in total, character-typed in run info and the run list before and after tagging, removed one by one or all, and never change identity
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-1522, test-persistence-run-lifecycle.R: run tags are trimmed, deduplicated, character-typed metadata that leaves identity unchanged (invariant; contract-persistence-run-lifecycle)

## LCL-1523 (review; maintainer)

Run tag calls refuse an empty or comma-bearing tag and an empty untag with ledgr_invalid_args, and a missing run with ledgr_run_not_found
Source: contracts.md#contract-persistence-run-lifecycle.

- LTB-1523, test-persistence-run-lifecycle.R: run tag calls refuse empty or comma-bearing tags, an empty untag and a missing run (negative; contract-persistence-run-lifecycle)

## LCL-1524 (fast; maintainer)

Experiment-store APIs refuse a db_path where a snapshot is required with ledgr_snapshot_required, naming ledgr_snapshot_open()
Source: contracts.md#contract-persistence-snapshot-workflows.

- LTB-1524, test-persistence-run-lifecycle.R: experiment-store APIs refuse a db_path where a snapshot is required and name ledgr_snapshot_open (negative; contract-persistence-snapshot-workflows)

## LCL-1525 (review; maintainer)

A completed run persists telemetry that run info reports (finite elapsed seconds, five pulses on five days, no execution mode) with its completion evidence and printable diagnostics, and run info of a run marked failed prints its error
Source: contracts.md#contract-persistence-telemetry-and-recovery.

- LTB-1525, test-persistence-telemetry-and-recovery.R: a completed run persists compact telemetry that run info reports with its completion evidence (reference; contract-persistence-telemetry-and-recovery)

## LCL-1526 (review; maintainer)

A failed run persists one run_telemetry row with FAILED and finite elapsed seconds, and run info reports the strategy's original error
Source: contracts.md#contract-persistence-telemetry-and-recovery.

- LTB-1526, test-persistence-telemetry-and-recovery.R: a failed run persists its telemetry row and run info reports the original error (reference; contract-persistence-telemetry-and-recovery)

## LCL-1527 (review; maintainer)

ledgr's scoped collapse settings are its declared deterministic state inside the scope, restore the caller's settings on success and on error, and keep a scoped value unchanged under hostile caller settings
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1527, test-persistence-telemetry-and-recovery.R: ledgr's scoped collapse settings restore the caller's on success and on error, and hostile settings cannot change a scoped value (invariant; contract-strategy-reproducibility)

## LCL-0072 (review; maintainer)

Low-level state reconstruction rebuilds persisted derived artifacts
Source: Cut 12 LDG-2849.

- LTB-0072, test-public-name-shapes.R: ledgr_state_reconstruct rebuilds positions, cash, pnl and the persisted equity curve of a run with no events (reference; contract-result-reconstruction)

## LCL-0134 (fast; maintainer)

The run list's tags column is character whether or not a run is tagged
Source: Workstream 32 LDG-2922.

- LTB-0134, test-persistence-run-lifecycle.R: the run list and run info carry tags as character whether or not a run is tagged (reference; contract-persistence-run-discovery)

## LCL-1528 (fast; maintainer)

A store created by ledgr_db_init() on a file or ledgr_create_schema() in memory has exactly the current definition's catalogue, the current store version, and validates; saved sweeps are schema 6; the catalogue has no features or strategy_state table and no feature-cache telemetry columns, has the availability tables and the snapshots hash_rule_version column, keeps walk-forward rows to compact identity keys without cost or risk plan JSON, and gives sweep candidates their risk identity but no run_id
Source: contracts.md#contract-persistence-current-format.

- LTB-1528, test-persistence-current-format.R: a store created through either public entry has exactly the current catalogue, its markers and the catalogue shape rules (invariant; contract-persistence-current-format)

## LCL-1529 (fast; maintainer)

Validation refuses a store missing run_diagnostics and a runs table whose status check does not admit DONE with their literal messages, and DuckDB enforces the catalogue's run and snapshot status checks, the snapshots, snapshot_bars and bars primary keys, the snapshot_bars NOT NULL close and the unique (run_id, event_seq) of ledger_events
Source: contracts.md#contract-persistence-current-format.

- LTB-1529, test-persistence-current-format.R: validation refuses a missing evidence table or a runs status check without DONE, and DuckDB enforces the catalogue's keys, NOT NULL columns and status checks (negative; contract-persistence-current-format)

## LCL-1530 (fast; maintainer)

Warmup diagnostics match each instrument with its own bar count: of two features on two instruments, only the feature whose warmup exceeds the shorter instrument's bars is reported, for that instrument
Source: contracts.md#contract-result-read-surfaces.

- LTB-1530, test-persistence-durability.R: warmup diagnostics match each instrument with its own bar count (reference; contract-result-read-surfaces)

## LCL-1531 (fast; maintainer)

The store format binds the sizing-evidence rule at version 1
Source: contracts.md#contract-verification-store-and-codebase-gates.

- LTB-1531, test-persistence-current-format.R: the store format binds the sizing-evidence rule at version 1 (reference; contract-verification-store-and-codebase-gates)

## LCL-1600 (review; maintainer)

Every execution-mode switch site in R/ (availability_active, availability$active, clock_kind, $clock_kind, the availability-active and execution-clock helpers, is.null(history_substrate) or is.null(availability_provider), and function-local aliases of them) matches the committed census record, so adding or removing a branch is visible in review
Source: contracts.md#contract-verification-store-and-codebase-gates.

- LTB-0331, test-verification-store-and-codebase-gates.R: execution-mode branches match the committed census record (reference; contract-verification-store-and-codebase-gates)

## LCL-1601 (review; maintainer)

Registered nonterminal runs publish empty evidence.
Source: contracts.md#contract-result-read-surfaces.

- LTB-0557, test-result-read-surfaces.R: registered nonterminal runs publish empty evidence (reference; contract-result-read-surfaces)

## LCL-1602 (review; maintainer)

In-pulse implicit sequence order is exact.
Source: contracts.md#contract-result-read-surfaces.

- LTB-0558, test-result-read-surfaces.R: in-pulse implicit sequence order is exact (reference; contract-result-read-surfaces)

## LCL-1603 (review; maintainer)

Dynamic context order has an independent anchor.
Source: contracts.md#contract-result-read-surfaces.

- LTB-0560, test-result-read-surfaces.R: dynamic context order has an independent anchor (reference; contract-result-read-surfaces)

## LCL-1604 (review; maintainer)

Diagnostic query preserves caller memory setting.
Source: contracts.md#contract-result-read-surfaces.

- LTB-0563, test-result-read-surfaces.R: diagnostic query preserves caller memory setting (invariant; contract-result-read-surfaces)

## LCL-1605 (review; maintainer)

Every diagnostic query maps real DuckDB exhaustion.
Source: contracts.md#contract-result-read-surfaces.

- LTB-0565, test-result-read-surfaces.R: every diagnostic query maps real DuckDB exhaustion (negative; contract-result-read-surfaces)

## LCL-1606 (review; maintainer)

Help pages provide browser-free paths to installed articles.
Source: contracts.md#contract-documentation-discovery.

- LTB-1606, test-documentation-discovery.R: help pages provide browser-free paths to installed articles (reference; contract-documentation-discovery)

## LCL-1607 (heavy_protocol; maintainer)

Ledgr_run stores recoverable metric context outside execution identity.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1607, test-result-standard-metrics.R: ledgr_run stores recoverable metric context outside execution identity (reference; contract-result-standard-metrics)

## LCL-1608 (heavy_protocol; maintainer)

Comparison tables carry exactly one metric context.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1608, test-result-standard-metrics.R: comparison tables carry exactly one metric context (reference; contract-result-standard-metrics)

## LCL-1609 (heavy_protocol; maintainer)

Sweep and promotion disclose source sweep metric context separately.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1609, test-result-standard-metrics.R: sweep and promotion disclose source sweep metric context separately (reference; contract-result-standard-metrics)

## LCL-1610 (fast; maintainer)

Calendar constructors validate annualization policy.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1610, test-result-standard-metrics.R: calendar constructors validate annualization policy (reference; contract-result-standard-metrics)

## LCL-1611 (fast; maintainer)

Calendar mismatch warning explains intraday fix.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1611, test-result-standard-metrics.R: calendar mismatch warning explains intraday fix (reference; contract-result-standard-metrics)

## LCL-1612 (fast; maintainer)

Risk-free-rate objects normalize manual scalar provenance.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1612, test-result-standard-metrics.R: risk-free-rate objects normalize manual scalar provenance (reference; contract-result-standard-metrics)

## LCL-1613 (fast; maintainer)

Metric contexts validate reserved fields and templates.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1613, test-result-standard-metrics.R: metric contexts validate reserved fields and templates (reference; contract-result-standard-metrics)

## LCL-1614 (fast; maintainer)

Metric context hashes are canonical and omit NULL reserved fields.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1614, test-result-standard-metrics.R: metric context hashes are canonical and omit NULL reserved fields (invariant; contract-result-standard-metrics)

## LCL-1615 (heavy_protocol; maintainer)

Single-run cadence warning is honesty-only and identity-neutral.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1615, test-result-standard-metrics.R: single-run cadence warning is honesty-only and identity-neutral (reference; contract-result-standard-metrics)

## LCL-1616 (heavy_protocol; maintainer)

Single-run metrics use stored context by default and support ephemeral overrides.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1616, test-result-standard-metrics.R: single-run metrics use stored context by default and support ephemeral overrides (reference; contract-result-standard-metrics)

## LCL-1617 (fast; maintainer)

Sharpe ratio edge cases return NA instead of Inf.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1617, test-result-standard-metrics.R: sharpe ratio edge cases return NA instead of Inf (reference; contract-result-standard-metrics)

## LCL-1618 (review; maintainer)

Optional PerformanceAnalytics parity matches aligned ledgr metric definitions.
Source: contracts.md#contract-result-standard-metrics.

- LTB-1618, test-result-standard-metrics.R: optional PerformanceAnalytics parity matches aligned ledgr metric definitions (reference; contract-result-standard-metrics)

## LCL-1619 (review; maintainer)

Plot.ledgr_backtest dispatches and returns a plot object.
Source: contracts.md#contract-result-read-surfaces.

- LTB-1619, test-result-read-surfaces.R: plot.ledgr_backtest dispatches and returns a plot object (reference; contract-result-read-surfaces)

## LCL-1620 (fast; maintainer)

Membership and history barrier reasons follow the facts knowable at each cutoff.
Source: contracts.md#contract-context-pulse-data.

- LTB-0391, test-result-read-surfaces.R: Membership and history barrier reasons follow the facts knowable at each cutoff (reference; contract-context-pulse-data)

## LCL-1621 (fast; maintainer)

Ledgr result table timestamp display is compact for EOD only.
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-1621, test-result-completion-and-valuation.R: ledgr result table timestamp display is compact for EOD only (reference; contract-result-completion-and-valuation)

## LCL-1622 (heavy_protocol; maintainer)

Ledgr_run_compare compares stored completed runs without recomputation.
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-1622, test-result-completion-and-valuation.R: ledgr_run_compare compares stored completed runs without recomputation (reference; contract-result-completion-and-valuation)

## LCL-1623 (review; maintainer)

Ledgr_run_compare respects archive and incomplete-run rules.
Source: contracts.md#contract-result-completion-and-valuation.

- LTB-1623, test-result-completion-and-valuation.R: ledgr_run_compare respects archive and incomplete-run rules (reference; contract-result-completion-and-valuation)

## LCL-1624 (fast; maintainer)

Control-plane metadata fails closed.
Source: contracts.md#contract-verification-release-gates.

- LTB-1624, test-verification-release-gates.R: control-plane metadata fails closed (negative; contract-verification-release-gates)

## LCL-1625 (fast; maintainer)

Claims use stable prefixes and fail when every detector skips.
Source: contracts.md#contract-verification-release-gates.

- LTB-1625, test-verification-release-gates.R: claims use stable prefixes and fail when every detector skips (reference; contract-verification-release-gates)

## LCL-1626 (fast; maintainer)

Deliberately slow timing and missing release evidence fail gates.
Source: contracts.md#contract-verification-release-gates.

- LTB-1626, test-verification-release-gates.R: deliberately slow timing and missing release evidence fail gates (negative; contract-verification-release-gates)

## LCL-1627 (review; maintainer)

Profile runner and timing-gate failures are explicit and actionable
Source: contracts.md#contract-verification-release-gates.

- LTB-0082, test-verification-release-gates.R: profile tools identify the exact failing condition (reference; contract-verification-release-gates)

## LCL-1628 (fast; maintainer)

Effective-trial clustering is deterministic and reports membership.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1628, test-result-validation-diagnostics.R: effective-trial clustering is deterministic and reports membership (reference; contract-result-validation-diagnostics)

## LCL-1629 (fast; maintainer)

Deflated Sharpe arithmetic and diagnostic panel resolution preserve their independent evidence.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1629, test-result-validation-diagnostics.R: Deflated Sharpe arithmetic and diagnostic panel resolution preserve their independent evidence (reference; contract-result-validation-diagnostics)

## LCL-1630 (fast; maintainer)

DSR and clustering fail closed on invalid evidence and arguments.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1630, test-result-validation-diagnostics.R: DSR and clustering fail closed on invalid evidence and arguments (negative; contract-result-validation-diagnostics)

## LCL-1631 (fast; maintainer)

K-Ratio matches the pinned Kestner 2013 formula.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1631, test-result-validation-diagnostics.R: K-Ratio matches the pinned Kestner 2013 formula (reference; contract-result-validation-diagnostics)

## LCL-1632 (fast; maintainer)

K-Ratio fails closed on invalid arguments and degenerate evidence.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1632, test-result-validation-diagnostics.R: K-Ratio fails closed on invalid arguments and degenerate evidence (negative; contract-result-validation-diagnostics)

## LCL-1633 (fast; maintainer)

Minimum track record length matches the reference formula.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1633, test-result-validation-diagnostics.R: minimum track record length matches the reference formula (reference; contract-result-validation-diagnostics)

## LCL-1634 (review; maintainer)

Minimum track record length cross-checks against PerformanceAnalytics.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1634, test-result-validation-diagnostics.R: minimum track record length cross-checks against PerformanceAnalytics (reference; contract-result-validation-diagnostics)

## LCL-1635 (fast; maintainer)

Minimum track record length fails closed on invalid evidence and arguments.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1635, test-result-validation-diagnostics.R: minimum track record length fails closed on invalid evidence and arguments (negative; contract-result-validation-diagnostics)

## LCL-1636 (fast; maintainer)

Native PBO matches the spike reference fixture.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1636, test-result-validation-diagnostics.R: native PBO matches the spike reference fixture (reference; contract-result-validation-diagnostics)

## LCL-1637 (review; maintainer)

Native PBO can cross-check against pbo when it is installed.
Source: contracts.md#contract-result-validation-diagnostics.

- LTB-1637, test-result-validation-diagnostics.R: native PBO can cross-check against pbo when it is installed (reference; contract-result-validation-diagnostics)

## LCL-1638 (fast; maintainer)

Native PBO fails closed on invalid evidence and arguments.
Source: contracts.md#contract-result-return-panels.

- LTB-1638, test-result-validation-diagnostics.R: native PBO fails closed on invalid evidence and arguments (negative; contract-result-return-panels)

## LCL-1639 (fast; maintainer)

The claims view joins declarations with the registry and refuses every inconsistency.
Source: contracts.md#contract-verification-release-gates.

- LTB-1639, test-verification-release-gates.R: the claims view joins declarations with the registry and refuses every inconsistency (negative; contract-verification-release-gates)

## LCL-1700 (fast; maintainer)

A feature map carries its aliases, indicators and concrete feature IDs, prints unresolved parameterized entries, ledgr_feature_id() reads existing IDs in list order and refuses non-indicators, and an experiment materializes a map to the same IDs as the equivalent list
Source: contracts.md#contract-strategy-feature-maps.

- LTB-1700, test-strategy-feature-maps.R: a feature map carries its aliases, indicators and concrete IDs and materializes like a feature list (reference; contract-strategy-feature-maps)

## LCL-1701 (fast; maintainer)

A parameterized feature map resolves to concrete IDs only with concrete scalar feature params, reports every parameter reference as its own row, a feature function returning a map materializes to a plain list, and TTR bundles resolve and flatten to one concrete feature per output in maps, feature contracts and static or factory experiments
Source: contracts.md#contract-strategy-feature-maps.

- LTB-1738, test-strategy-feature-maps.R: a parameterized feature map resolves to concrete IDs only with concrete feature params (reference; contract-strategy-feature-maps)

## LCL-1702 (fast; maintainer)

An experiment copies its feature map at construction, so later edits to the caller's map do not reach it
Source: contracts.md#contract-strategy-feature-maps.

- LTB-1702, test-strategy-feature-maps.R: an experiment copies its feature map at construction, so later edits to the map do not reach it (negative; contract-strategy-feature-maps)

## LCL-1703 (heavy_protocol; maintainer)

A feature factory refuses a separate feature grid in sweeps and precompute with its class, while a strategy grid runs
Source: contracts.md#contract-strategy-feature-maps.

- LTB-1703, test-strategy-feature-maps.R: a feature factory refuses a separate feature grid in sweeps and precompute but runs a strategy grid (negative; contract-strategy-feature-maps)

## LCL-1704 (heavy_protocol; maintainer)

alias_map_hash and config identity ignore alias declaration order, and alias_map_hash does not change when a parameterized declaration resolves to a different value, which only the feature set hash binds
Source: contracts.md#contract-execution-identity.

- LTB-1704, test-strategy-feature-maps.R: alias identity ignores declaration order and resolved values, which only the feature set hash binds (invariant; contract-execution-identity)

## LCL-1705 (fast; maintainer)

ledgr_feature_contracts() lists alias, feature ID, source and warmup for maps, named and unnamed lists and single indicators, labels custom and TTR sources, and refuses non-indicators
Source: contracts.md#contract-context-inspection.

- LTB-1705, test-context-inspection.R: feature contracts list alias, ID, source and warmup for maps, named and unnamed lists and indicators (reference; contract-context-inspection)

## LCL-1706 (fast; maintainer)

ledgr_feature_contract_check() reports each instrument's available bars and warmup feasibility for maps, lists and single indicators without changing the snapshot
Source: contracts.md#contract-context-inspection.

- LTB-1706, test-context-inspection.R: the contract check reports each instrument's available bars and warmup feasibility without changing the snapshot (reference; contract-context-inspection)

## LCL-1708 (fast; maintainer)

The indicator development window holds exactly the lookback rows and evaluates functions on chosen dates
Source: contracts.md#contract-context-feature-path.

- LTB-1708, test-context-inspection.R: the indicator development window holds exactly the lookback rows and evaluates functions on dates (reference; contract-context-feature-path)

## LCL-1709 (review; maintainer)

A pulse snapshot computes features in memory, reads them by concrete ID or alias consistently with the long and wide views, refuses unregistered IDs and retired readers, and prints as a pulse snapshot
Source: contracts.md#contract-context-inspection.

- LTB-1709, test-context-inspection.R: a pulse snapshot computes features in memory, reads them by ID or alias and refuses retired readers (reference; contract-context-inspection)

## LCL-1710 (fast; maintainer)

An indicator definition refuses invalid IDs, functions, widths, params, non-deterministic params and impure assignment, the identity helpers refuse unstable payloads, and the registry refuses malformed registrations and lookups
Source: contracts.md#contract-context-indicator-computation.

- LTB-1710, test-context-indicator-computation.R: an indicator definition refuses invalid IDs, functions, widths, params and unstable payloads (negative; contract-context-indicator-computation)

## LCL-1711 (fast; maintainer)

The indicator purity scan refuses a non-deterministic call in fn or series_fn
Source: contracts.md#contract-context-indicator-computation.

- LTB-1711, test-context-indicator-computation.R: the purity scan refuses a non-deterministic call in fn or series_fn (negative; contract-context-indicator-computation)

## LCL-1712 (fast; maintainer)

Parameter references are stable named references accepted only in built-in scalar tuning arguments; a custom indicator refuses them, an unresolved reference has no feature ID, and built-in windows above the integer range refuse
Source: contracts.md#contract-context-indicator-computation.

- LTB-1712, test-context-indicator-computation.R: parameter references are accepted only in built-in scalar tuning arguments within integer range (reference; contract-context-indicator-computation)

## LCL-1713 (fast; maintainer)

The session indicator registry registers, finds, lists and removes definitions, re-registers an identical definition silently and refuses a different one without overwrite, naming the way out
Source: contracts.md#contract-context-indicator-computation.

- LTB-1713, test-context-indicator-computation.R: the indicator registry registers, finds, lists and removes, and never overwrites silently (reference; contract-context-indicator-computation)

## LCL-1714 (fast; maintainer)

Equal direct captures give equal indicator, feature-definition, active and feature-set fingerprints and changed captures change them; a captured function enters by its own identity; series_fn enters the fingerprint
Source: contracts.md#contract-context-indicator-computation.

- LTB-1714, test-context-indicator-computation.R: equal direct captures give equal fingerprints at every identity layer and changed ones do not (invariant; contract-context-indicator-computation)

## LCL-1715 (fast; maintainer)

Atomic and list captures are accepted and an environment capture refuses as non-deterministic at the indicator and feature-definition layers
Source: contracts.md#contract-context-indicator-computation.

- LTB-1715, test-context-indicator-computation.R: atomic and list captures are accepted and an environment capture refuses as non-deterministic (negative; contract-context-indicator-computation)

## LCL-1716 (fast; maintainer)

The CSV adapter's identity is its params data_hash, including missing rows and independent of edits to the captured values, and a CSV label without the adapter's capture refuses
Source: contracts.md#contract-context-indicator-computation.

- LTB-1716, test-context-indicator-computation.R: a CSV adapter's identity is its params data_hash, and a CSV label alone authorizes nothing (invariant; contract-context-indicator-computation)

## LCL-1717 (fast; maintainer)

The R adapter wraps a function into an indicator with the function's value and refuses a missing package
Source: contracts.md#contract-context-indicator-computation.

- LTB-1739, test-context-indicator-computation.R: the R adapter wraps a function into an indicator with that function's value, and refuses a missing package (reference; contract-context-indicator-computation)

## LCL-1718 (fast; maintainer)

The CSV adapter looks values up by time and instrument and returns typed NA with a warning for a missing key, also for a text column
Source: contracts.md#contract-context-indicator-computation.

- LTB-1740, test-context-indicator-computation.R: the CSV adapter looks values up by time and instrument and returns typed NA with a warning for a missing key (reference; contract-context-indicator-computation)

## LCL-1719 (fast; maintainer)

series_fn output replaces fn and must be numeric, aligned and finite after warmup; warmup Inf and NaN normalise to NA and post-warmup NA is accepted
Source: contracts.md#contract-context-indicator-computation.

- LTB-1719, test-context-indicator-computation.R: series_fn output is used once in place of fn and must be numeric, aligned and finite after warmup (reference; contract-context-indicator-computation)

## LCL-1720 (fast; maintainer)

Every catalogue row and hostile definition certifies or refuses exactly as recorded, and the matched adapter's segment computes a certified definition; the built-in rows and edited built-in claims are also checked where TTR is not installed
Source: contracts.md#contract-context-strict-features.

- LTB-1720, test-context-strict-features.R: every catalogue row and hostile definition certifies or refuses exactly as recorded (reference; contract-context-strict-features)
- LTB-1743, test-context-strict-features.R: built-in catalogue rows and edited built-in claims certify or refuse as recorded without TTR (reference; contract-context-strict-features)

## LCL-1721 (review; maintainer)

A stored built-in ID rebuilds from the built-in constructor with the stored declaration overlay and fingerprint (or the built-in's own without one), certifies as the canonical built-in and keeps its history-read width on both clocks
Source: contracts.md#contract-context-strict-features.

- LTB-1721, test-context-strict-features.R: a stored built-in ID rebuilds and certifies as the built-in with its stored overlay, fingerprint and width (reference; contract-context-strict-features)

## LCL-1722 (review; maintainer)

A malformed stored SMA ID refuses as the built-in constructor does, with or without a fingerprint, a fractional ID as an invalid config, and an unknown fingerprint as a run-hash mismatch
Source: contracts.md#contract-context-strict-features.

- LTB-1722, test-context-strict-features.R: a malformed stored SMA ID refuses as the constructor does, and an unknown fingerprint as a run-hash mismatch (negative; contract-context-strict-features)

## LCL-1724 (heavy_protocol; maintainer)

A change to a read-only evidence decoder or bar-history reader leaves the feature-engine version and an existing explicit precompute valid
Source: contracts.md#contract-context-strict-features.

- LTB-1724, test-context-strict-features.R: a change to a read-only evidence decoder leaves the engine version and an explicit precompute valid (invariant; contract-context-strict-features)

## LCL-1725 (review; maintainer)

Feature computation is one uncached path: a changed direct capture recomputes values and changes config identity, and no feature-retention switch exists in a run's config
Source: contracts.md#contract-context-feature-path.

- LTB-1725, test-context-feature-path.R: a changed direct capture recomputes feature values and changes config identity (reference; contract-context-feature-path)

## LCL-1726 (heavy_protocol; maintainer)

An explicit precompute resolves feature factories per candidate, dedupes by fingerprint, binds the snapshot hash and holds the projection's values
Source: contracts.md#contract-context-feature-path.

- LTB-1726, test-context-feature-path.R: a precompute resolves feature factories per candidate and dedupes them by fingerprint (reference; contract-context-feature-path)

## LCL-1727 (heavy_protocol; maintainer)

A precompute payload is reused only for its snapshot, universe, labels, engine version and feature union, refusing each mismatch with its recorded class and message; a payload serves any contained scoring window; a coverage gap aborts the precompute; and factory sweeps record the recorded fingerprints and hashes
Source: contracts.md#contract-context-feature-path.

- LTB-1727, test-context-feature-path.R: a precompute payload is reused only for its snapshot, universe, labels, engine and feature union (negative; contract-context-feature-path)

## LCL-1728 (fast; maintainer)

A grid of more than twenty candidates without a precompute payload warns with ledgr_missing_precomputed_features_warning
Source: contracts.md#contract-context-feature-path.

- LTB-1728, test-context-feature-path.R: a grid of more than twenty candidates without a precompute payload warns with its class (reference; contract-context-feature-path)

## LCL-1729 (heavy_protocol; maintainer)

Changing only later bars leaves every earlier prepared feature value unchanged
Source: contracts.md#contract-context-feature-path.

- LTB-1729, test-context-feature-path.R: changing only later bars leaves every earlier prepared feature value unchanged (invariant; contract-context-feature-path)

## LCL-1730 (review; maintainer)

ledgr_ind_ttr() IDs use the rule's ID arguments then the other scalar arguments, store the args, input and TTR version, and keep an explicit width
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1730, test-context-ttr-adapter.R: ledgr_ind_ttr builds IDs from the rule's ID arguments, then the other scalar arguments, and stores its params (reference; contract-context-ttr-adapter)

## LCL-1731 (review; maintainer)

The TTR constructor refuses missing widths, unlisted functions, unsupported inputs and unknown outputs with a message naming the fix
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1731, test-context-ttr-adapter.R: the TTR constructor refuses missing widths, unlisted functions, unsupported inputs and unknown outputs, naming the fix (negative; contract-context-ttr-adapter)

## LCL-1732 (fast; maintainer)

Warmup inference gives every listed rule, and each MACD output, its catalogue width, and the rules table has its documented columns
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1732, test-context-ttr-adapter.R: warmup inference gives every listed rule its catalogue width, and the rules table has its documented columns (reference; contract-context-ttr-adapter)

## LCL-1733 (review; maintainer)

ledgr's TTR values equal direct TTR output after normalisation for every listed rule, every documented output (MACD histogram by its derivation) and both MACD percent forms, with first-valid rows at the declared width
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1733, test-context-ttr-adapter.R: ledgr's TTR values equal direct TTR output for every listed rule, every documented output and both MACD percent forms (reference; contract-context-ttr-adapter)

## LCL-1734 (review; maintainer)

Supported TTR indicators return aligned warmup NA on samples shorter than their width instead of TTR errors
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1734, test-context-ttr-adapter.R: a supported TTR indicator returns aligned warmup NA on a short sample instead of a TTR error (reference; contract-context-ttr-adapter)

## LCL-1735 (review; maintainer)

A TTR output bundle materializes one ordinary indicator per selected output under stable, filterable, prefixable and renamable names, including MACD's derived histogram
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1735, test-context-ttr-adapter.R: a TTR output bundle materializes one ordinary indicator per selected output under stable names (reference; contract-context-ttr-adapter)

## LCL-1742 (fast; maintainer)

TTR input mappings hl, hlc, ohlc and hlcv build TTR's own column names
Source: contracts.md#contract-context-ttr-adapter.

- LTB-1742, test-context-ttr-adapter.R: TTR input mappings build TTR's own column names (reference; contract-context-ttr-adapter)

## LCL-1741 (fast; maintainer)

A sweep validates a precompute payload against the feature factory's current output, calling it once per candidate, before its candidates run
Source: contracts.md#contract-context-feature-path.

- LTB-1741, test-context-feature-path.R: a sweep validates a precompute payload against the factory's current output before its candidates run (reference; contract-context-feature-path)

## LCL-1740 (review; maintainer)

A run's strategy reads the CSV adapter's value of each instrument at each pulse
Source: contracts.md#contract-context-indicator-computation.

- LTB-1718, test-context-indicator-computation.R: a run's strategy reads the CSV adapter's value for each instrument (reference; contract-context-indicator-computation)

## LCL-1739 (review; maintainer)

A package function named by string through the R adapter feeds a durable run in which every instrument's value is finite after warmup
Source: contracts.md#contract-context-indicator-computation.

- LTB-1717, test-context-indicator-computation.R: a package function named by string through the R adapter feeds a durable run with finite values (reference; contract-context-indicator-computation)

## LCL-1738 (review; maintainer)

A TTR bundle flattens to its concrete IDs in a precompute payload, and a parameterized bundle sweep resolves each candidate's outputs to their aliases and records them in its provenance
Source: contracts.md#contract-strategy-feature-maps.

- LTB-1701, test-strategy-feature-maps.R: a TTR bundle flattens in a precompute payload, and a parameterized bundle sweep resolves each candidate (reference; contract-strategy-feature-maps)

## LCL-1737 (review; maintainer)

A run resolves the same feature params to the same concrete aliases that inspection reports
Source: contracts.md#contract-context-inspection.

- LTB-0186, test-context-inspection.R: a run resolves the same feature params to the same concrete aliases as inspection (reference; contract-context-inspection)

## LCL-1736 (review; maintainer)

Long and wide pulse views, with and without an explicit map, work on a strategy's own context during a run
Source: contracts.md#contract-context-inspection.

- LTB-0549, test-context-inspection.R: long and wide views work on a strategy's own context during a run (reference; contract-context-inspection)

## LCL-0474 (fast; maintainer)

Sweep candidate feature rows are grouped once, preserving candidate order, duplicate candidate rows, positional fallback and empty input at three registered scales
Source: Cut 18 LDG-3093.

- LTB-0484, test-context-feature-path.R: stored candidate feature rows are grouped once, in request order, positionally and when empty (reference; contract-promotion-candidate-evidence)

## LCL-0003 (fast; maintainer)

Feature causality and detection of future-data leakage
Source: contracts.md: Context Contract.

- LTB-0003, test-context-feature-path.R: the causality probe refuses a series_fn that leaks the final close and passes its causal twin (negative; contract-context-feature-path)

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

## LCL-1900 (fast; maintainer)

Fact constructors keep membership completeness per set, lifetime knowledge absent or assumed known-when-effective, and validation reports equal-precedence trading-status disagreement as a runtime conflict that a higher precedence resolves only over its own interval
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1900, test-availability-facts.R: fact constructors keep completeness and knowledge, and validation reports status conflicts (reference; contract-snapshot-point-in-time-facts)

## LCL-1901 (fast; maintainer)

Trading-status supersession links facts of one source; two same-key statuses without supersession refuse as a structural conflict and a supersession naming no existing fact refuses
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1901, test-availability-facts.R: trading-status supersession is source-local and names an existing fact (negative; contract-snapshot-point-in-time-facts)

## LCL-1902 (fast; maintainer)

Row-per-member and members list-column inputs normalize to identical set headers, member rows and fact hash; character(0) is an empty set, a partial set asserts members only, and mixed shapes, duplicate members or inconsistent completeness refuse
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1902, test-availability-facts.R: row and list membership inputs normalize to the same canonical sets (invariant; contract-snapshot-point-in-time-facts)

## LCL-1903 (fast; maintainer)

Daily vendor labels map to the declared session close instants, the decision pulses and execution opportunities follow the declared calendar independently of observation presence, and a bar off the calendar is accepted as outside the expectation
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1903, test-availability-facts.R: daily labels map to declared session closes and the expected clock keeps sessions without bars (reference; contract-snapshot-point-in-time-facts)

## LCL-1904 (fast; maintainer)

Fact validation is a dry run with no store: an invalid observation makes it unsealable unless quarantine is requested, an undeclared instrument makes it unsealable, and an invalid timestamp is classified for its own row only
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1904, test-availability-facts.R: validation is a dry run that fails closed and classifies each invalid observation row (negative; contract-snapshot-point-in-time-facts)

## LCL-1905 (fast; maintainer)

Quarantine refuses without declared sessions and still refuses structural duplicates and an empty valid partition
Source: contracts.md#contract-snapshot-point-in-time-facts.

- LTB-1905, test-availability-facts.R: quarantine requires declared sessions and never hides duplicates or an empty valid partition (negative; contract-snapshot-point-in-time-facts)

## LCL-1906 (fast; maintainer)

Fact history returns every supplied assertion in its bounds while cutoff resolution answers each requested ID in order from evidence both effective and knowable at the cutoff, citing only that evidence, and default resolution lists current members only
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1906, test-availability-fact-inspection.R: history is retrospective while cutoff resolution uses only knowable evidence (reference; contract-availability-fact-inspection)

## LCL-1907 (fast; maintainer)

Session history filters by civil date, session resolution asserts the session at an exact cutoff instant, and a Date cutoff, an instrument filter or an unknown venue refuses
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1907, test-availability-fact-inspection.R: session history and resolution read civil dates and need an exact cutoff instant (reference; contract-availability-fact-inspection)

## LCL-1908 (fast; maintainer)

Inspection prints name the curated columns per family and operation, the full row count and the omitted columns without changing the result; session resolution shows a knowledge time derived only from the evidence its row cites, disclosed as not stored in $rows
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1908, test-availability-fact-inspection.R: inspection prints curated columns without mutating results, deriving knowledge time from supporting evidence only (reference; contract-availability-fact-inspection)

## LCL-1909 (fast; maintainer)

Invalid inspection arguments (an unsupported family, empty instruments, a reversed range, a Date-only cutoff, a non-fact input) refuse with ledgr_facts_inspection_invalid_args
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1909, test-availability-fact-inspection.R: invalid inspection argument combinations refuse with the typed inspection error (negative; contract-availability-fact-inspection)

## LCL-1910 (review; maintainer)

Snapshot inspection equals in-memory inspection, leaves the snapshot tables, the RNG state and the caller's connection unchanged, closes only connections it opened, refuses a tampered snapshot by hash and an unsealed one
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1910, test-availability-fact-inspection.R: sealed snapshot inspection verifies its evidence, writes nothing and closes only its own connections (invariant; contract-availability-fact-inspection)

## LCL-1911 (review; maintainer)

The qlcal adapter materializes every civil date with complete overrides, leaves the qlcal global calendar unchanged, records hashed metadata without generation time or pointers, refuses invalid overrides and a non-calendar input, and its knowledge basis, hours, overrides and provider version each change the fact and snapshot hash while the plan discloses the generated schedule as assumption-backed
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1911, test-availability-fact-inspection.R: the qlcal adapter materializes closures and complete overrides into hashed calendar metadata (reference; contract-availability-fact-inspection)

## LCL-1912 (review; maintainer)

A snapshot of materialized qlcal sessions reopens, inspects and runs in a fresh process without loading qlcal
Source: contracts.md#contract-availability-fact-inspection.

- LTB-1912, test-availability-fact-inspection.R: materialized qlcal sessions reopen, inspect and run in a fresh process that never loads qlcal (negative; contract-availability-fact-inspection)

## LCL-1913 (heavy_protocol; maintainer)

Facts declaring sessions activate the declared-session clock while a fact-free snapshot stays dense with no availability or valuation policy in its config; assumed knowledge clocks are disclosed as assumption-backed; spot_fifo refuses an active experiment; a run under the omitted valuation policy has the config identity of declaring ledgr_valuation_stale(5) and its valuation summary, summary() and print() mark the horizon as default, while a declared horizon is not marked
Source: contracts.md#contract-availability-activation-and-calendar.

- LTB-1913, test-availability-activation.R: facts activate the declared-session clock while fact-free runs stay dense, and a default-horizon run has the declared identity (reference; contract-availability-activation-and-calendar)

## LCL-1914 (review; maintainer)

A character-vector universe stays a fixed basket, whose context members are the basket, even when the snapshot declares membership facts
Source: contracts.md#contract-availability-units-and-universe.

- LTB-1914, test-availability-activation.R: a character-vector universe stays a fixed basket when the snapshot declares membership facts (reference; contract-availability-units-and-universe)

## LCL-1915 (heavy_protocol; maintainer)

Active construction refuses without declared sessions and with a membership rule naming an undeclared universe
Source: contracts.md#contract-availability-activation-and-calendar.

- LTB-1915, test-availability-activation.R: active construction refuses without declared sessions or with an undeclared membership universe (negative; contract-availability-activation-and-calendar)

## LCL-1916 (fast; maintainer)

ISO run window bounds keep their time of day: the last session close on the end date is a pulse and a start bound after a session close excludes that session
Source: contracts.md#contract-availability-activation-and-calendar.

- LTB-1916, test-availability-activation.R: run window bounds keep their time of day, so the last session close stays a pulse (reference; contract-availability-activation-and-calendar)

## LCL-1917 (fast; maintainer)

ledgr_signal_return() returns a named signal of a registered return feature aligned to the context universe order, keeping missing values, and refuses an unregistered lookback with ledgr_unknown_context_field
Source: contracts.md#contract-strategy-outputs.

- LTB-1917, test-strategy-outputs.R: ledgr_signal_return reads a registered return feature and refuses an unregistered lookback (reference; contract-strategy-outputs)

## LCL-1918 (fast; maintainer)

The helper value types construct with their class and print it, and refuse infinite or unnamed signals, missing selections or weights, and a target missing axis instruments
Source: contracts.md#contract-strategy-outputs.

- LTB-1918, test-strategy-outputs.R: the four helper value types validate their shape and print their class (negative; contract-strategy-outputs)

## LCL-1919 (fast; maintainer)

ledgr_signal_strategy() maps a scalar LONG on one instrument and named LONG/FLAT codes to the configured quantities, accepted by the target validator
Source: contracts.md#contract-strategy-supported-surface.

- LTB-1919, test-strategy-supported-surface.R: ledgr_signal_strategy maps scalar and named signals to the configured target quantities (reference; contract-strategy-supported-surface)

## LCL-1920 (fast; maintainer)

ledgr_signal_strategy() refuses a scalar signal on several instruments and an unknown signal code with ledgr_invalid_strategy_result
Source: contracts.md#contract-strategy-supported-surface.

- LTB-1920, test-strategy-supported-surface.R: ledgr_signal_strategy refuses a scalar signal on several instruments and an unknown signal code (negative; contract-strategy-supported-surface)

## LCL-1921 (review; maintainer)

A strategy whose signature is not function(ctx, params), or params holding a function, refuses at construction
Source: contracts.md#contract-strategy-supported-surface.

- LTB-1921, test-strategy-supported-surface.R: a strategy with another signature, or params holding a function, refuses at construction (negative; contract-strategy-supported-surface)

## LCL-1922 (fast; maintainer)

A legacy list strategy object refuses with ledgr_invalid_experiment_strategy and the literal function(ctx, params) message
Source: contracts.md#contract-strategy-supported-surface.

- LTB-1922, test-strategy-supported-surface.R: a legacy strategy object refuses with the function(ctx, params) message instead of being stored (negative; contract-strategy-supported-surface)

## LCL-1923 (heavy_protocol; maintainer)

A strategy reading an alias its experiment does not declare refuses at run with ledgr_unknown_context_field naming the field
Source: contracts.md#contract-context-pulse-data.

- LTB-1923, test-strategy-supported-surface.R: the demo SMA crossover strategy refuses at run when its fast alias is undeclared (negative; contract-context-pulse-data)

## LCL-1924 (review; maintainer)

A run passes its params as the second argument, list() when omitted, and stores functional type, tier, capture method, source, source and params hashes, params JSON, package and R versions, and the run's creation time
Source: contracts.md#contract-strategy-provenance.

- LTB-1924, test-strategy-provenance.R: a run passes its params to function(ctx, params), list() by default, and stores the strategy's provenance (reference; contract-strategy-provenance)

## LCL-1925 (heavy_protocol; maintainer)

Changing params changes the params hash and changing source changes the source hash
Source: contracts.md#contract-strategy-provenance.

- LTB-1925, test-strategy-provenance.R: changing params changes the params hash and changing source changes the source hash (invariant; contract-strategy-provenance)

## LCL-1926 (review; maintainer)

Without trust ledgr_run_strategy() returns the stored source, params, tier and verified hash with no function, prints no source, carries a Tier 2 record's warning with and without trust, and returns unparsable source as text
Source: contracts.md#contract-strategy-provenance.

- LTB-1926, test-strategy-provenance.R: without trust ledgr_run_strategy returns the stored source and tier warnings without parsing or evaluating it (reference; contract-strategy-provenance)

## LCL-1927 (review; maintainer)

ledgr_run_strategy() refuses a stored source whose hash does not match, and a trusted source that cannot parse
Source: contracts.md#contract-strategy-provenance.

- LTB-1927, test-strategy-provenance.R: ledgr_run_strategy refuses a stored source whose hash does not match, and a trusted source that cannot parse (negative; contract-strategy-provenance)

## LCL-1929 (fast; maintainer)

Qualified calls to packages outside the R distribution are Tier 2 and allowed, recorded as qualified and worker namespace dependencies with no attach dependency
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1929, test-strategy-reproducibility.R: qualified calls to packages outside the R distribution are Tier 2 namespace dependencies of workers (reference; contract-strategy-reproducibility)

## LCL-1930 (fast; maintainer)

Resolved captured values, captured mutable environments and the ledgr_signal_strategy() wrapper are Tier 2 and allowed, with notes or a reason naming them
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1930, test-strategy-reproducibility.R: resolved captured values, mutable environments and the signal wrapper are Tier 2 with a note naming them (reference; contract-strategy-reproducibility)

## LCL-1931 (fast; maintainer)

Unresolved user helpers, forbidden nondeterministic calls direct or through do.call(), RNG state mutation, global assignment and context attribute mutation are Tier 3, not allowed, with a reason naming the cause
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1931, test-strategy-reproducibility.R: unresolved helpers, forbidden nondeterministic calls, RNG mutation, global assignment and context mutation are Tier 3 (negative; contract-strategy-reproducibility)

## LCL-1932 (fast; maintainer)

Ambient RNG draws are Tier 2, recorded as ambient RNG symbols with a note, not certified Tier 1
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1932, test-strategy-reproducibility.R: ambient RNG draws are Tier 2 with a note, not certified Tier 1 (reference; contract-strategy-reproducibility)

## LCL-1933 (heavy_protocol; maintainer)

ledgr_run() refuses Tier 3 strategies (an unresolved helper, a forbidden call direct or through do.call(), context attribute mutation, global assignment) with the recorded class chain and literal message, not a config nondeterminism error, before writing a run row or calling the strategy
Source: contracts.md#contract-execution-preflight.

- LTB-1933, test-strategy-reproducibility.R: ledgr_run refuses Tier 3 strategies before writing a run row or calling the strategy (negative; contract-execution-preflight)

## LCL-1935 (fast; maintainer)

ledgr_valuation_stale() is the five-session freeze, and an availability-aware experiment that omits a valuation policy carries that policy, disclosed as the default valuation.max_sessions 5 in the plan's assumptions and print
Source: contracts.md#contract-availability-activation-and-calendar.

- LTB-1935, test-availability-activation.R: an omitted valuation policy on an availability-aware experiment is the five-session freeze, disclosed as the plan default (reference; contract-availability-activation-and-calendar)

## LCL-1936 (fast; maintainer)

A snapshot whose only facts are corporate actions does not activate the declared-session clock: activation and experiment validation stay inactive with no declared family
Source: contracts.md#contract-availability-activation-and-calendar.

- LTB-1936, test-availability-activation.R: corporate-action facts alone do not activate the declared-session clock (negative; contract-availability-activation-and-calendar)

## LCL-1937 (fast; maintainer)

An unqualified captured package function is Tier 2 and allowed, recorded as an attach dependency for workers with a note that parallel workers must attach it
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1937, test-strategy-reproducibility.R: an unqualified captured package function is Tier 2, attached on workers with a note (reference; contract-strategy-reproducibility)

## LCL-1938 (fast; maintainer)

Neither ledgr_run() nor ledgr_strategy_preflight() has a force argument that could accept a Tier 3 strategy
Source: contracts.md#contract-strategy-reproducibility.

- LTB-1938, test-strategy-reproducibility.R: neither ledgr_run nor ledgr_strategy_preflight offers a force override (negative; contract-strategy-reproducibility)

## LCL-1939 (review; maintainer)

A ledgr_signal_strategy() wrapper runs through the backtest path as an ordinary strategy, every fill buying the configured long quantity
Source: contracts.md#contract-strategy-supported-surface.

- LTB-1939, test-strategy-supported-surface.R: a ledgr_signal_strategy wrapper runs through the backtest path, every fill buying the long quantity (reference; contract-strategy-supported-surface)

