# Persisted-data execution placement · independent C3 response

RFC stage 3 · Type 2 · Codex · 2026-12-28 · **REVISE_SEED**

[Seed v1](rfc_persisted_data_execution_placement_v0_2_3_seed.md) asks the right
cost question. Stopping at the first applicable rule (lines 82–83) lets a
checker or a supposedly mechanical sort skip parity and failure checks.
Applying all five instead makes even a correctness move pay the timing gate.
Revise [C3](README.md#persisted-data-execution-placement) before closing it
in v0.3.0. Authorize no migration here.

**The urgent finding is independent of adoption.** A supported flat strategy
received BBB nine times. Its committed record reports nine decisions on AAA
at AAA prices. This blocks correctness close under [Briefs](../rfc_cycle.md#briefs).
Route F1 for correction now. Bring the caller-setting boundary in F2 to the
maintainer separately. Neither should wait for WS3 timings.

I read all three seed inputs and checked their claims against the cited source
and primary records. Code lines refer to `4bbd890d`. I ran a new
[probe and diff checker](../../../dev/spikes/persisted_data_placement/response/probe_findings.md)
on the installed Windows builds, including `7539be45` (v0.2.2) for the historical
control. That inventory gives the command, versions, inputs, scope check and
gut. CSV references below are relative to that directory. These are small
correctness and representation observations. No performance gate ran.

## F1 · Blocking · The same SQL decides what happened and checks itself

**Ran** `probe.R:15–52,68–77`, both holds CSVs and current settings CSV.
Two sources declare different complete sets with the same effective and
knowledge instants. I changed the seed's asymmetric case to one member per
set, sealed once per build, and used a flat strategy that prints the names
of its full targets. The first resolved member and every strategy call agree.

| Build | R collation | Strategy axis | Decoded decision IDs |
| --- | --- | --- | --- |
| v0.2.2 | C / English | AAA / BBB | AAA / BBB |
| 4bbd890d | C / English | AAA / BBB | AAA / AAA |

The two current runs share the full snapshot root. Each omitted nine of nine
cells as clean holds. At the first English decision, sequence 2, BBB closed
at 54.3803234. The decoder supplied AAA at 48.2704294. No refusal. This
violates [fold evidence](../contracts.md#contract-persistence-fold-evidence)
and [result reads](../contracts.md#contract-result-read-surfaces) regardless
of which set should win. Equal economics on this flat book conceal the loss.

**Read** `R/fold-loop.R:905–918`, `R/db-schema-current.R:483–490` and
`R/diagnostic-decoder.R:227–244,470–498,634–675,731–749`. The pulse header
has extent and hold count. The validator places stored decisions and counts
eligible closes. The hold producer calls the **same** axis CTE, subtracts
stored decisions and supplies IDs, sequence, price and target. Two axes of
equal width with finite bars can satisfy those checks. The validator's
success cannot establish agreement with the invoked axis. Reopening the
same English run under DuckDB `nocase` returned nine BBBs, then nine AAAs
after reset. Even a consistent validator and decoder can agree on a fiction.

The seed's “four orderings” also overstates the evidence. Admission already
uses radix (`R/availability-facts.R:1172–1189`). Inspection and the prepared
plan both reorder by locale (`R/availability-provider.R:73–85`,
`R/availability-provider-prepared.R:54–75`). The history function counts
segments (`R/history-substrate.R:846–875,897–901`). Audit its rank as a
dependency. I found no evidence of a fourth user-visible winner.

**Disposition.** [Fact ordering](../contracts.md#contract-snapshot-point-in-time-facts)
specifies the two clocks. [Member order](../contracts.md#contract-availability-provider-and-timing)
orders the winners. Neither establishes vendor priority. Prefer refusing
ambiguous competing complete declarations until the maintainer chooses a
precedence rule. Renaming a supplied ID should not silently choose a vendor.
If ID priority is intended, define direction, equal-clock partials, interval
overrides and support attribution explicitly. Share the resolved rank or
prepared spans across consumers. Require an independent comparison to the
invoked axis for compact evidence, including equal-width substitutions,
full and filtered reads and reopen. Keep the whole-trace refusal. Do not
infer a historical axis from today's default. Account for already ambiguous
records and version any changed format under the pre-CRAN rule.

## F2 · High · A total key can still reverse returns or select two runs

**Ran** `probe.R:53–100` on a separate sessions-only snapshot in the same file.
A normal DBI connection changed one setting at a time after the runs.
`settings-4bbd890d.csv` records public reads, resets and a scratch control.

- With `default_order='DESC'` the default universe reversed, the returns
  series began on January 12 instead of January 2, and the January 3 return
  changed from +8.1421e-8 to −1.0965e-6. Minimum drawdown changed from
  −5.369e-7 to −3.2114e-6. No tie, missing price or SQL sum was required.
- With `default_collation='nocase'`, ordinary equality matched both `Alpha`
  and `alpha`. The valid Alpha handle refused `ledgr_run_not_found`.
  Reset restored both reads. Byte equality and explicit ascending time
  reproduced the original equity in all cases. Gut only the direction
  and that comparison fails under DESC.

**Read** `R/public-api.R:10–33,56–83`, `R/experiment.R:316–327,497–514`,
`R/snapshot-source.R:138–143`, `R/backtest-handle.R:215–219` and
`R/backtest-results.R:1–29,276–290`. SQL supplies the order. R computes
adjacent returns and cumulative peaks in that order. Rules 2 and 3.1
would miss the effect of implicit direction on a unique timestamp key.
Rule 3.5 states a worthwhile goal without a way to establish it.

Treat shared instances as a real advanced workflow. Prefer invariant reads.
If a setting cannot be supported, require an explicit admission decision
and early classed refusal before effects. Silent changes to
[standard metrics](../contracts.md#contract-result-standard-metrics) are
unacceptable. Cover equality, joins, grouping, partitions and ranges as well
as sorting. Pin directions, null placement where relevant, and tie keys.
Use unsigned UTF-8 bytes for ID comparisons requiring stable ordering.
Preserve explicit request order, declared universe order and economic
priority. A split indexed back by key need not expose group order.

## F3 · High · Correct selection includes discarded evidence

**Read** the [membership closeout](../spikes/duckdb_membership_resolution_spike/closeout.md)
lines 19–28 and 34–62 alongside `R/availability-provider.R:75–85,124–155,185–215`
and `R/availability-inspection.R:106–114,127–143`. The original SQL cut of
history passed timing and failed on ties. The corrected *baseline* did run,
with eight exact cases and 1.64× / 1.61× at 300k. The later
post-verification rerun remains outstanding. Correct seed line 75.

A last-complete boundary is itself a resolution decision. A complete
omission can supply a negative and its header. A later eligible interval
can change the answer. Filtering to positive rows, or pruning before
settling effective **and** knowledge cutoffs, can lose the distinction
between unknown and false. A point query's safe suffix need not serve
earlier pulses in a whole experiment. Require a reason each discarded
class cannot affect any requested cutoff, supporting IDs, order or refusal.
Retain the canonical resolver over a proven superset when that is cheaper.
Exercise future-only facts, a too-late boundary and explicit requests
against [fact inspection](../contracts.md#contract-availability-fact-inspection).
Parity on final holdings alone would also have passed F1.

## F4 · High · Fixed order does not specify arithmetic

**Ran** `probe.R:101–107`, `prefix-4bbd890d.csv`. On the same stored AAA
doubles, ascending timestamp inside SUM and in the window, prefix six was
`0x1.2993f54a6328bp+8` in SQL and `0x1.2993f54a6328cp+8` in R `sum()`.
Four of nine prefixes differ. This tests the proposed permission for
arithmetic. It makes no claim about a shipped price sum. The seed's ordered
comparator was a plain loop (`semantics.R:79–81,97–102`).

**Read** `R/diagnostic-codec.R:149–181` and
`R/diagnostic-decoder.R:449–463`. Replacing an R reduction with an ordered
SQL one still needs its exact oracle. The anchor consistency check has
a specific arithmetic bound and refuses non-finite error. That bound
cannot license different recorded anchors, rank changes, identity bytes
or acceptance at another threshold. Delete rule 3.3's general tolerance
escape. Only the owning contract can define a tolerance, its inputs and
the decision at the boundary. Test both sides and require the same
classification under supported plans. Specify types, precision, missing
and non-finite values and signed zero where they actually cross.

## F5 · High · Identity needs an authority, a scope and a failure action

**Read** `R/snapshots-hash.R:50–73`, `R/snapshot-native.R:5–18,116–153`,
`R/snapshot-hash-sql.R:150–183,285–311,434–475` and the
[rule-5 reference](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md) lines 135–139.
The SQL encoder is an implementation. The independent grammar and pins
judge it. R still assembles the root. Empty, single-block and batched plans
coexist. A generation-scoped witness detects particular byte drift. It
does not certify every query, connection setting or snapshot.

“Each move kept exact identity” conflates conformance within a version with
preservation across versions. [Rule 6](../contracts.md#contract-snapshot-identity-and-verification)
retains bar bytes and changes the root even on an unchanged panel.
[Cut 43](../../../dev/bench/v0_2_3_cut43_diagnostic_records/README.md)
lines 931–940 preserved the compared economics and config hash while
changing the codec and store versions. Require a disposition per affected
identity, including fact, snapshot, config, candidate and stored evidence.
An optimization must preserve them exactly. Intentional changes go through
the owning RFC, version change and incompatible-store refusal. No old reader.

Keep the prohibition on retrying after disagreement, failed proof,
corruption or partial writes. Require a named detector where engine-specific
behaviour is essential, with the right scope and refusal before reliance.
Use conformance tests for ordinary SQL. Propagate unrelated driver errors
([store gates](../contracts.md#contract-verification-store-and-codebase-gates)).
Do not promise a universal drift detector. Preselected equivalent plans
are distinct from recovery after an error. For example, read the opening
proof and replay choice in `R/availability-results.R:382–437`. Banning all
such choices would also put the seed's own hash example in doubt.

## F6 · High · A cheaper route can change the experiment

**Read** `R/rng.R:225–242`, `R/output-handler.R:78–93`,
`R/backtest-handle.R:215–237`, the [RNG baseline](../../../dev/bench/v0_2_3_rng_baseline/findings.md)
lines 45–48 and [driver comparison](../../../dev/spikes/verification_setup/README.md)
lines 65–74. A write once changed strategy draws. A faster driver refused
a shared writable instance. Both could escape the seed's same-side exemption.
The append probe times the call between begin and commit on a toy table
(`append.R:16–48`). It establishes no net saving for a durable publication.

Keep [store entry](../contracts.md#contract-verification-store-and-codebase-gates)
and [proof classes](../contracts.md#contract-snapshot-identity-and-verification)
intact. Qualify the actual source and run catalogues, including split stores,
and keep snapshot proof ahead of dependent values. Preserve read consistency,
read-only inspection, RNG state including absence, transaction extent, first
error, rollback, cleanup, checkpoint and fresh-connection visibility.
[Event staging](../contracts.md#contract-execution-event-staging) fixes
one terminal transfer in bounded batches. It does not specify one statement.
Exercise failed writes and compound faults in refusal order. The
[lost numeric check](../../../dev/spikes/verification_batches/README.md)
(lines 48–54) escaped valid-root parity. Isolated faults cannot establish
which refusal wins when a duplicate and a bad number coexist (cases.csv:14–15).

## F7 · Medium · Chunk size and peak memory answer different questions

**Ran** `probe.R:108–122`, `fetch-4bbd890d.csv`. Before the first fetch,
DuckDB R 2.0.1 already held a 90,000 or 180,000 row **R data frame** in
the default result object (5,042,096 or 10,082,096 bytes by `object.size`).
Fetching 10,000 retained the whole frame. The seed probe's R heap bound
does not follow. Only the returned chunk is bounded. Keep this inspection
of driver internals out of production. Check actual readers such as
`R/backtest-fills.R:116–143` and `R/snapshot-native.R:69–84` before claiming
a bound. Range plans must also bound intermediates and preserve a consistent
view across batches.

**Read** [LDG-3019](../../../dev/bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3019/summary.md)
lines 14–23 and `retrieval.R:31–53`. The old 125 MB/M estimate belongs
to a retired path. The seed's whole and chunk arms sum close. Its reduction
weights close by row number modulo seven and projects fewer columns.
At 2M, one thread, the answers are 3.41419e8 and 1.02426e9. Retain the
observed peaks as warnings. Drop the portable slope, causal split and
equal-work inference. Cut 43 lines 798,832,837–838,870–875 describe a
representation and query redesign with fewer validations. They cannot
isolate the gain from placement.

## F8 · Medium · Match the cost test to the decision

**Read** [macro rule 16 and WS9a](../ledgr_v0_2_3_spec_packet/macro_plan.md)
lines 391–401,978–1014. They assign milestone comparisons and specific
obligations. They do not require a WS3 worker matrix for a serial listing.
A new supported workload or memory failure may be absent from WS3.
Conversely a query rewrite entirely inside SQL can set the process peak.

- [Fact integrity](../spikes/fact_integrity_verification_spike/closeout.md)
  lines 16–21,40–43 showed a 5.28× win on repeated inputs and a loss on
  low repetition. The serializer changed. Recheck the relevant distribution.
- At one thread the [prototype](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md)
  lost to an R hybrid. [Installed Cut 33](../../../dev/bench/v0_2_3_cut33_snapshot/evidence/README.md)
  lines 114–140 saved 4.254 s against shipped rule 4 and lost 14.534 ms
  on tiny bars. Different comparators. Cut 57 compared two SQL layouts.
  Keep its [exception](../contracts.md#contract-verification-terminal-and-snapshot-gates)
  local and the corrected W1 comparison open.
- Inspect duplication first. `R/run-store.R:238–242,295–324,679–687,732–735`
  requests fill statistics twice on comparison and subsets per run. Count
  closes by accounting semantics. Counting fills would change the question.
  At seal compare reusing validated counts with another full read
  (`R/availability-persistence.R:99–125,243–247`, `R/snapshots-seal.R:265–277`).
  These are leads. Neither warrants a forced rewrite.
- The SQL drawdowns (`R/run-store.R:207–214`, `R/backtest-results.R:519–540`)
  and R kernel (lines 60–65) warrant parity review. The seed shows no
  admitted zero-peak or NaN run. F2 gives a reachable ordering failure.

## Replacement decision procedure

The strongest alternative is to keep focused RFCs and existing gates alone.
They already stopped unsafe pruning and qualified a difficult hash change.
That avoids a second governance system. Yet F1 survived those controls.
Apply these questions together to new code, rewrites and transfer changes.

1. **What can change?** Trace one public call from source admission through
   the last dependent read. Include omitted rows, side effects and failures.
   If precedence, authority, identity, public semantics or the evidence
   boundary needs deciding, stop for the owning RFC. Route supported defects
   immediately. Do not rank incorrect implementations by speed.
2. **Where should it run?** Default to the existing owner. Keep causal state,
   strategy callbacks, accounting and economic decisions in the shared
   [fold](../contracts.md#contract-execution-fold-core). Prefer set operations
   near persisted data when they demonstrably reduce work or transfer.
   Prefer R for data already admitted there. A projection, ordering or
   predicate that determines a winner, hides invalid data or reconstructs
   evidence inherits the full rule. One specification and canonical R oracle
   can govern specialized physical plans. Require one answer per input,
   independent checking and no second fold. Reject unproved duplication.
3. **How would disagreement surface?** Require F1–F6 wherever applicable.
   Compare exact typed results, sequence, evidence, identities and refusal
   effects with an independent reference at the affected public boundaries.
   Include run versus sweep and durable reopen when shared. Perturb the
   relevant settings and data, including invalid cases, on supported DuckDB
   floor and current versions for changed SQL semantics. For a disputed
   detector, remove the risky step in scratch and show the check fails.
   A mismatch blocks adoption. Never route around it.
4. **What improves?** For optimization require material benefit over the
   installed baseline on the affected workflow. Compare the cheapest credible
   alternative or explain its exclusion. Use the shared paired harness and
   noise estimate, matched outputs, cold and verified warm clocks where
   applicable, tiny overhead and realistic scale, time and process peak.
   Include one/default threads for plan sensitivity and concurrency where
   workers participate. Preserve all [H1 and release gates](../contracts.md#contract-verification-release-gates).
   Bring losses to the maintainer. With inconclusive evidence leave it alone.

Put binding guarantees in the relevant contract groups when shipped and
worked examples in the optimization manual. Keep the decision in synthesis.
I would drop the extra review rule if existing reviews independently caught
the equal-width and caller-setting failures before adoption. I would support
a broader SQL producer given exact independent parity including those cases,
a bounded resource record and a material matched gain. None is established here.
