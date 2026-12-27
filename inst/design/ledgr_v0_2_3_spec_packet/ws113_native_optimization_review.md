# WS113 · Native representation optimization audit

Role: record, Type 2 audit with a companion Type 1 conformance review.
Status: accepted, maintainer approved the framing and follow-up recommendations.
Authority: [LDG-3425 and LDG-3426](tickets.yml), [optimization manual](../manual/optimization_coding_style.qmd), [native representation synthesis](../rfc/rfc_native_representation_v0_2_3_synthesis.md).

**Verdict · findings returned.** At review, keep WS113 open. Investigate how DuckDB
orders and groups bars first. The clearest independent waste is in status
ingest. Fixing that cannot improve a verified open. No new release blocker
established, no exception, retry, implementation or change to accepted scope.
See the [subsequent cut disposition](ws113_optimization.md#cut-disposition).

## Briefs and scope

Codex drafted these questions for the maintainer. Fresh Claude Code sessions
used Opus 5.6 at high effort after Fable reached its limit. Static review
of repository source and public evidence only. Codex checked the local WS14
archive separately and ran the diagnostics below. Review point `5be7aa49`,
including setup correction `5359b7d3`. Comparison starts at `b41c7aee^`.
Covers Cuts 54–57, including the intervening assembly correction, against
synthesis sections 3 and 13–16. This is separate from the pending close review.

- **Type 1.** Across admission, execution records, analysis and snapshots,
  where do the seven shapes recur? Which checks have independent authority?
  Identify material callers, scaling, contrary evidence and coverage gaps.
- **Type 2.** Are we pursuing the right cost? Given the prior attempts, what
  remains viable under the exact rule-6 bytes, ordering and verification
  policy? Separate direct corrections, probes and changes needing a decision.
- **Focused Type 2.** Check gaps in capture and feature preparation, run
  registration through recovery, decoding, saved sweeps and transport,
  prepared history, actions and ordering. What work is avoidable there?

## What earlier hashing work actually bought

Archive names below are relative to the local `ledgr-research/.scratch`.
Compare within each experiment only. Different rules, fixtures, threads
and process boundaries make a combined speedup meaningless.

| Route and evidence | Disposition for this implementation |
| --- | --- |
| [Timestamp mapping](../ledgr_v0_2_0_1_spec_packet/batch13-snapshot-hash-evidence.md) lines 19–23 and [fact integrity](../spikes/fact_integrity_verification_spike/closeout.md) lines 10–26 | Format each distinct instant once. Rule 2 sealed 300k went from 3.25 to 0.73 s. Look for analogous R loops on ingest. Today's sealed bars use typed SQL. |
| [Rehash tax](../../../dev/bench/notes/rehash_tax_findings.md) lines 9–35 and [verification policy](../rfc/rfc_snapshot_verification_policy_v0_2_2_synthesis.md) lines 31–57, 217–241 | Avoid repeated complete proofs on ordinary use. The old row/column and duplicate-hash wins are already behind us. A stored digest cannot prove the rows on a fresh open. |
| `ws14-combined-r4-spike`, `ws14-sha-backend-spike`, `ws14-hybrid-backend-spike`, README files | Fewer R copies cut one older cold path from 10.59 to 6.94 s. OpenSSL versus digest on 757 MB took 0.350 vs 1.723 s for SHA alone, 5.30 vs 6.58 s end to end in that comparison. Hybrid setup hurt small cases. Switching R libraries misses today's SQL block digests. |
| `ws14-r-serialize-spike` and [native reuse](../../../dev/spikes/native_reuse/README.md) | XDR won on facts and lost on bars, with different bytes. Use the existing normalized identity writer for small values (`R/identity-encoding.R:15–22`, `R/record-identity.R:4–28`). No R serialization of market tables or new store decoder. |
| `ws14-verification-reuse/summary.csv` lines 2–4 | Sharing the old fact reads traded about 39 MiB for 0.57 s. Full scatter reuse cost about 683 MiB extra. Revisit narrow counts at seal, avoid retaining full tables across operations. |
| `ws14-duckdb-fingerprint-spike`, `ws14-duckdb-no-extension-spike`, `ws14-duckdb-binary` and [rule 5](../rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md) lines 25–76 | The fast single-query prototype peaked at 7,462 MiB. Text shortcuts lacked the required framing or portability. Bounded ordered binary SQL won the default comparison. Early single-thread results varied. |
| [Cut 33 installed evidence](../../../dev/bench/v0_2_3_cut33_snapshot/evidence/README.md) lines 67–88, 107–131 | Prefix planning cut a 1.1452 s planning step to 0.0498 s. Installed rule 5 saved 6.200 s default and 4.254 s at one thread over rule 4. Smaller batches and query rearrangement did not justify adoption. Its tiny exception stays historical. |
| [Identity profile](../../../dev/identity/qualification.md) lines 112–121, [boundary](../../../dev/identity/native-boundary.md) lines 185–211 and [Cut 56](../../../dev/bench/cut56/README.md) lines 77–107 | Candidate reads, reconstruction and assembly matter independently of SHA. The score-read probe had zero snapshot rehashes. Bulk assembly brought the 1,000-candidate sweep from 12.99 to 9.09 s and walk-forward from 32.59 to 24.59 s. |
| [WS113 setup and sections](../../../dev/bench/cut57/README.md#ws113-focused-diagnostics) and [batch experiments](../../../dev/spikes/verification_batches/README.md) | Narrow headers and cursor cleanup are in. Fusing numeric checks gave 4.248 → 4.267 s default. A key-only window followed by a join lowered lifetime peak 592 → 474 MiB but restored aggregate width and slowed ordered sparse cases. Retain the memory result. Neither fork qualifies for speed. |

## WS113 priorities

[Contracts](../contracts.md) lines 1187–1223 and 1392–1413 and the
[manifest](../../../dev/bench/cut57/manifest.md) lines 254–268 bind.
Preserve the engine pin, exact bar and fact bytes, R rounding, total
order, multiplicity, all refusal classes and precedence, attachment
qualification, 10k logical blocks, whole-block batches up to 400k and
caller settings. Only a committed seal or complete successful check can
establish the process-local proof for that source, ID, root and rule.
Explicit verification always rechecks. Preserve recovery, invalidation
and warm-hit comparisons. No altered identities, economics or visibility.

1. **Target the common ordered aggregation.** W1 has 5,481,906 bars.
   Its isolated bar section took 4,043 ms default, including 31 ms of
   planning. Membership took 336 ms and actions 213 ms separately.
   These clocks cannot be added or compared directly to a paired open.
   The 800k lifetime arm is report-only. Its sparse penalty nearly
   vanished with matched populated evidence (1.306 vs 1.311 s).
   `R/snapshot-hash-sql.R:142–146,289–296` numbers ordered wide rows
   and then orders inside grouped lists. The [operator evidence](../../../dev/spikes/verification_batches/evidence/plans.csv)
   implicates the window, aggregate and final encoding. Operator CPU
   times are neither additive wall times nor proof of redundant sorts.

   | Candidate | Decision and falsifier |
   | --- | --- |
   | One explicitly ordered typed list per bounded physical range, then slice at logical boundaries before the unchanged encoder (Codex) | First probe on bars. Avoid window numbering and per-group ordering. Check the actual plan for repeated materialization. Stop on copies that raise peak, lost parallelism or no repeatable total gain including planning. |
   | Find every logical boundary on narrow keys and assign a block by range before ordered aggregation (Type 1) | Second choice if slicing copies the batch. Avoid the late join. Include the extra boundary sorts and up to 40 comparisons per row. Preserve offsets, final short block and exact key semantics. |
   | Encode each row before ordering, concatenate bytes inside list framing (Type 2) | Lower priority. Narrow bars have less to gain. In DuckDB 2.0.1 `string_agg(BLOB, BLOB)` refused and the text separator escaped bytes. A three-row nullable struct matched via ordered BLOB reduction with 01/00 framing. Repeated concatenation risks quadratic copying. No efficient binary aggregate established. Hex doubles the payload. Resolve the rule-5 construction requirement before adoption. |

   Compare complete block bytes and roots to the installed oracle on
   ordered and interleaved rows, boundaries, signed zeros, nulls and
   malformed inputs. Include W1 membership and wide sparse and populated
   facts only after a credible first result. Measure peak and both thread
   settings. No claim that a fork will recover the gap.

2. **Look for small fixed costs separately.** In an installed debug-off
   Windows R 4.6.1 process with DuckDB 2.0.1, wrap the three named ledgr
   namespace functions with forwarding counters after creating the
   test helper `direct_snapshot(instrument_rows("A"), constant_bars(list(A=1:3)))`.
   Reset counters before each explicit-ID open. The observed calls were

   | Open | `store_assert_current` | `snapshot_require_current_hash_rule` | `snapshot_hash` |
   | --- | ---: | ---: | ---: |
   | New connection, verify off | 2 | 0 | 0 |
   | New connection, verify on | 2 | 2 | 1 |
   | Registered held connection, verify on | 1 | 2 | 1 |

   `R/store-gate.R:262`, `R/snapshots-list.R:188–198,212–219` and
   `R/snapshots-info.R:185–186` explain the first pair. Share only the
   fresh connection's established admission within that call if worthwhile.
   `R/snapshot-verification.R:82–97,125–160` reads an envelope and
   `R/snapshots-hash.R:50–60` reads the marker again. The predicates differ
   (ordinary equality versus encoded bytes). Do not merge blindly.
   Keep direct, held, seal and attachment guards. No time saving measured.

   Also consider the existing single-block query for a sole instrument
   block (`R/snapshot-native.R:40–42,99–110`, `R/snapshot-hash-sql.R:298–304`).
   Count-first validation of only populated sections is a weaker bet.
   Empty digests already share a round trip (`R/snapshot-hash-sql.R:238–281`).
   Another query and another scan could cost more, especially on W1.
   Never infer emptiness from the catalogue or omit sibling checks.

3. **Keep the original outcome.** Tiny bars and facts lost 45.1 and
   64.5 ms with 24.3 and 11.3 ms calibration noise against 5 ms.
   Default W1 lost 54.0 ms and one thread lost 56.8 ms. The earlier
   setup observations cannot be subtracted from these pairs. The
   [protocol](../../../dev/bench/timing/protocols/cut57-snapshot/protocol.md)
   requires a default saving above measured noise with no higher peak.
   Check calibration separately before requesting a fresh attempt.
   Retain [all original results](ws113_optimization.md), including the
   508 ms large-fact loss, one-thread points and WS9b transport referral.
   Changing the gate, proof boundary, layout or byte grammar, omitting
   nulls, or persisting verification would require a separate decision.

## Proposed follow-ups outside the cold-open gate

Numbers in parentheses are [manual shapes](../manual/optimization_coding_style.qmd)
1–7. These are ticket proposals only. The first three patterns already
exist in `b41c7aee^`. The audit found them in the current workflow and
does not attribute their introduction to the RFC.

| Priority and caller | Finding | Proposed work and counter-check |
| --- | --- | --- |
| 1 · status ingest (2, 6) | `R/availability-ingest.R:18,281` calls `R/availability-facts.R:2334–2372`. Every instrument scans the full status vector. Active rows are revisited at every boundary. | Group usable indices once, skip singleton and single-status groups after lineage checks. Preserve effective and knowledge cutoffs, half-open ends, supersession, ties, conflicting fact IDs and order. Revisit dense histories only if still costly. |
| 2 · walk-forward (1, 5) | `R/walk-forward.R:508–568,598,639–659` builds a frame per candidate per training fold, then binds. `R/walk-forward-identity.R:120–155` computes a second key. Tracked search found only its construction and copies. | Profile the existing 1,000-candidate case. Allocate typed columns once and decorate once. Check whole-object consumers before deleting the unused unseeded key. Hoist invariant no-alias work. Keep seeded keys, schedule distinctions, list classes, tie results and the seed cross-check at `R/sweep.R:335–348`. |
| 3 · seal (5) | `R/snapshots-seal.R:119–139,228–283` reloads availability after `R/availability-persistence.R:243–247` for two counts. `R/snapshot_adapters.R:366–383` usually supplies those fields. | Compute only missing notes, reuse validated counts within seal or request narrow counts. Exclude derived off-session rows (`R/availability-persistence.R:128–131`). Preserve supplied notes independently of actuals, direct append, full validation and hash. Savings unmeasured. |
| Profile · bar admission (3, 5) | `R/availability-ingest.R:216–233` parses each distinct instant. Lines 118–190 and `R/snapshot_adapters.R:98–148` overlap on bar checks. | Profile intraday POSIXct separately from daily bars. Vectorize only with identical invalid-row handling. Mixed text formats and date/session mapping require special care. Retain independent no-facts and seal checks. |
| WS9 · many-run reads (1, 2) | `R/run-store.R:313–316,363–366,387–390` scans event or equity rows per run. | Index once by run, reuse for both equity statistics. Keep per-run accounting and empty outcomes. Small comparisons may not benefit. |
| Reader follow-up (5) | `R/snapshot-quarantine.R:28–42` requests full info for status. `R/snapshots-info.R:111–139` includes grouped counts. `R/availability-provider.R:113–151,167–191` replays headers through successive complete sets. | Profile the status-only header with equivalent damage refusals. SQL grouping alone does not establish a full physical scan. Test starting at the latest eligible complete set against exact omission reasons, support IDs and interval overrides. These are inspection costs. |

**Status diagnostic.** On the same installed build, construct 50,000 IDs
`sprintf("T%06d", 1:50000)` as in [the shared fixture](../../../dev/bench/cut57/costs.R)
lines 9–42. Give each one active row, a common source and metadata ID,
one effective instant and knowledge time equal to that instant minus
86,400 seconds plus the row index. Time just
`ledgr:::ledgr_status_runtime_conflicts(f$rows)` after construction with
`ledgr_facts_trading_status()`. One observation returned no IDs in 13.36 s
elapsed (11.55 user, 1.41 system). That shape demands 2.5 billion ID
comparisons. The [earlier create times](../../../dev/bench/cut57/evidence/costs.csv)
are separate observations. This measures neither the fraction of that
run nor a projected improvement. No gate was run.

## Focused review of the remaining callers

The third session also returned findings without identifying a new
blocker. It saw the emerging audit note and used its W1 row count.
This pass extends coverage and is not independent replication of the
other two verdicts. All runtime effects in this section are unmeasured.

| Proposed ticket | Evidence and scope | Smallest useful check |
| --- | --- | --- |
| Inspection · sparse consideration marks (5) | `R/backtest-results.R:661,861` reaches `R/corporate-action-results.R:262–288,309–340`. For a held complete acquisition or spin-off the reader fetches and sorts the snapshot's bars, then builds text keys for a few marks. Inherited. | Profile one qualifying print. Fetch only required parent/recipient and effective-time pairs. Preserve unavailable marks, missing-time refusal, ordering and whole-second semantics. This is excess projection, not per-row JSON. |
| WS9 · action staging and candidate plan (5) | `R/corporate-action-settlement.R:1–17` selects all columns, now including civil and source evidence (`R/snapshot-hash-sql.R:53–66`). Rows are shared inputs at `R/sweep.R:1262–1270`. Lines 1700–1710 build a plan per candidate (`R/corporate-action-settlement.R:139–305`). | Inventory consumers and measure projected bytes first. Narrow the execution projection only, keeping every ordering key and the full sealed proof. Price repeated planning separately. Share only immutable indices for identical clocks and policy. Opening events, holdings, entitlements and postings can differ. |
| WS9 · repeated fixed feature identity (5) | `R/precompute-features.R:587–626,721–731` resolves and fingerprints before deduplication. Repeated fixed feature settings can multiply work by grid size. | Trace fingerprints per distinct effective input. Exclude factories receiving strategy parameters (`R/experiment.R:602–605`). Respect mutable capture, label and failure distinctions, worker checks and feature-engine identity. |
| Saved schedules (3, 5) | `R/sweep-persistence-schema.R:113–121` and `R/sweep-persistence.R:549–555` rebuild expected schedules per member. `R/strategy-schedule.R:315–329` hashes authored and resolved declarations. No schedule means an early return. | Profile explicit dates. Reuse an invariant expected value within one operation only. Compare every member and preserve failed and parameter-driven resolutions. |
| Prepared lifetimes (2, 5) | `R/availability-provider-prepared.R:280–302,446–463` matches a winning ID against the full ID vector per nonempty segment. Inherited. | Check row-index propagation for exact winners including absent and duplicate IDs. Price repeated preparation in `R/history-substrate.R:1399–1430`. The 800k hash fixture does not establish a provider cost. |

Lower priority observations are repeated bound config access
(`R/diagnostic-decoder.R:415,732`) and disposition column updates
(`R/corporate-action-settlement.R:561,619`). Check allocation before
claiming copies. WS9b should measure actual serialized task bytes with
captures. `object.size` at `R/sweep.R:1288–1292` cannot establish the
cost of environments. No hot writer was demonstrated for the suspected
feature-evidence deduplication at `R/diagnostic-records.R:100`.

## Coverage and limits

| Surface | Conclusion against the manual |
| --- | --- |
| Cut 54 · construction, identity, RNG and storage | Bounded heterogeneous trees, distinct value hashes, typed projection and bulk appends are justified. Focused review adds the repeated fixed-feature question. |
| Cut 55 · execution, diagnostics and analysis | Keep registration and recovery validation, diagnostic coverage checks and sparse detail reads. `R/run-resume.R:4–15` changed required fields to one ordered list column. Address candidate frames, schedule work and grouped reads above. |
| Cut 56 · assembly | `R/sweep.R:2021–2033` bulk binding and debug checks stand. Retain one evaluation per candidate. Rechecking editable objects at save, promotion and worker boundaries is warranted (`R/sweep-inputs.R:64–100`, `R/promotion-members.R:34–49`). |
| Cut 57 · ingestion, proof and inspection | Keep admission proofs on caller-editable records, ordered action ties and each public quarantine list. Target scans, repeated setup and avoidable wide projections. |
| Across all four | Shapes 1, 2, 3, 5 and 6 have concrete candidates above. No material recurring per-row JSON (4) or scalar environment-vector writes (7) established in reviewed code. |

The reviewers sampled call paths across the RFC. They did not certify
every changed line. The first pass missed some contract and history
reading, covered by the design review and local checks. Strategy
extraction, derived state, history preparation, worker internals and
platform-specific behavior remain only partially covered. No new
end-to-end measurement or cross-platform speed claim. Keep the
[existing decision point](ws113_optimization.md#evidence-required-before-another-attempt)
before another registered comparison.
