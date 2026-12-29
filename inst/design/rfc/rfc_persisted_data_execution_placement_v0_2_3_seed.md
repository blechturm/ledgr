# Where work on persisted data runs: R, DuckDB and the boundary between them

RFC stage 2 · Seed v1 by Claude (Fable 5.2) · 2026-12-28 · v0.3.0, retained
v0.2.3 packet. Source `release/v0.3.0` at `4bbd890d`. **Proposal only.**
Answers the due [C3 entry](README.md#persisted-data-execution-placement) under
[WS9a](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc).
The maintainer wrote the operative brief and the Type 2 response brief.
Independent [Type 2 response](../rfc_cycle.md#review-modes-workstreams-and-routes)
next. No production change, ticket, gate or migration follows from this seed.

Inputs, all on the audit branch: the [executed probe](../../../dev/spikes/persisted_data_placement/probe_findings.md),
the [boundary map](../../../dev/audit/ws3_ws9/c3_boundary_map.md) of today's
code and the [reconciliation of earlier experiments](../../../dev/audit/ws3_ws9/c3_historical_evidence.md).
Statements about package behaviour below were executed in the probe or are
cited to code that the boundary map read. "Probe" means that file.

## 1. The question has moved

The C3 entry asks for criteria "before any broad migration of hashing, fact
resolution, validation, data preparation or result projection into DuckDB".
Three of those moved already, each by its own focused decision:

- Bar and fact hashing runs in DuckDB (rule 5 in Cut 33, rule 6 in Cut 57).
- Fact identities of in-memory R objects go through a private DuckDB connection.
- The stored diagnostic trace is validated in SQL before commit (Cut 43).

Each move kept exact identity, and two of them lowered memory. None followed
a general policy. So the open question is no longer "may work move". It is:
**what made those moves safe, what made the failed ones fail, and how does a
contributor tell the difference before writing code.**

## 2. What the evidence shows

**"R or DuckDB" is the wrong axis.** Three things decide the outcome, and
they vary independently.

1. **Who owns the rule.** Point-in-time membership exists four times today:
   three R copies and one SQL copy inside the trace validator
   ([map, section 3](../../../dev/audit/ws3_ws9/c3_boundary_map.md#3-fact-availability-and-point-in-time-resolution)).
   The copies break one tie four ways. On one sealed snapshot the probe got
   different members from `ledgr_facts_resolve()` under two collations, a
   refused committed run under one of them, and two different final equities
   from the same one-candidate sweep (probe, section 1). The membership spike
   of October failed its exactness review on this same tie. The defect is
   not that some work runs in SQL. It is that one rule has four authors.
2. **How often and by what route data crosses.** One committed 12 x 90 run
   makes 18 appends, 18 marker reads and about 65 other statements. The R
   work inside its transactions, the fold included, takes about 0.07 s; the
   run takes 0.67 s (probe, section 2). An
   append costs 7 ms through `dbAppendTable`, 3 ms as a registered frame and
   1 ms as a bound insert of one row, for the same rows (probe, section 3).
   For 278 rows R grouping took 0.86 ms and the SQL route 8.06 ms
   ([verification_setup](../../../dev/spikes/verification_setup/README.md)).
   On small operations nothing is gained or lost by where the arithmetic
   runs. The count and route of crossings is the cost.
3. **What crosses at scale.** A whole bar-shaped result costs about 200 MiB
   of process peak per million rows. Fetching it in chunks costs the same
   (probe, section 4). Reducing it in the engine halves the growth. But one
   in-engine statement also set a 5.6 GiB run peak
   ([Cut 43](../../../dev/bench/v0_2_3_cut43_diagnostic_records/README.md)),
   a memory limit did not bound it, and thread count moved both time and
   peak. Query shape decides memory. Placement alone does not.

**Plain R and DuckDB disagree on ordinary questions** (probe, section 5):
the order of text, the order of tied rows, the bits of a sum, what NaN is,
what `0.1 + 0.2` equals. Every disagreement is silent. The hash path handles
each one explicitly. Other reads use a bare `ORDER BY` on text and rely on
the default.

**Earlier findings, as they stand today.**

| Finding | Status |
| --- | --- |
| "About 125 MB per million bars at retrieval" (LDG-3019) | The code path is gone. The magnitude holds for any reader that still fetches a relation (probe, section 4). |
| Membership pruning in SQL passed timing, failed exactness | The tie is live in the product (probe, section 1). Never rerun after correction. |
| Fact-integrity verification got 4 to 5 times faster inside R | Still the pattern: the cost was repeated R work, not the side it ran on. |
| Small persistence is dominated by setup and transfer | Confirmed and sharpened: by statement count and append route. |
| In-engine hashing saved seconds and memory at scale, cost 12 to 65 ms on tiny stores | Stands. Cut 57's corrected build has no full installed comparison. |

## 3. Proposal

Adopt five rules. They are ordered: a contributor stops at the first one
that settles the case.

### Rule 1. One owner per rule

A *rule* is anything that decides an economic outcome, what a strategy may
see, whether an input is valid, or an identity. Each rule has one normative
implementation. Today that is canonical R for the fold, accounting,
valuation, point-in-time resolution and metrics, and the pinned SQL encoder
for identity bytes.

A second implementation may exist only as a **checker**: it produces no
result a user sees, and any disagreement refuses. It must be shown to agree
on ties, missing values and non-finite values, because that is where copies
drift. The trace validator's SQL membership is such a checker and stays. The
three R copies and the two SQL drawdown forms beside the R kernel are not
checkers. They are second producers.

Moving an operation never creates a second producer. If the meaning has to
move, it moves whole, with its tests, and the old producer is deleted in the
same cut.

### Rule 2. Mechanics may run where the data is

Selecting rows by key, filtering by key or range, projecting columns, a
total order on a declared key and counting carry no economic meaning. They
run in DuckDB. A reader asks for the rows and columns it uses, not for the
relation.

Set-shaped integrity checks over stored evidence (uniqueness, coverage,
anti-joins, counts) may also run in DuckDB, in the existing form: SQL
returns counts and example rows as data, and R raises the classed refusal.
"Validation is data, never exception text."

Nothing runs in SQL per pulse or per fill. The fold stages rows in typed
buffers and writes once. That is contract today and stays.

### Rule 3. Six conditions for anything placed in SQL

1. **Order.** If code consumes the row order, the `ORDER BY` is total on a
   declared key. Text keys are compared as bytes on both sides: explicit
   binary comparison in SQL, radix in R. Locale `order()`, `sort()` and
   `split()` never touch an identifier that reaches a result.
2. **No incidental order.** No result depends on row order without
   `ORDER BY`, on thread count or on the order of tied rows.
3. **Sums.** A floating-point aggregate computed in SQL does not enter
   identity, an economic value or an equality check, unless its order is
   fixed inside the aggregate or the comparison states a tolerance and why.
4. **Missing and non-finite.** The mapping of NA, NaN, NULL, infinities and
   signed zero at the crossing is written down and tested in both directions.
5. **Caller settings.** ledgr never changes a caller's threads, memory limit
   or collation, and never depends on them: what matters is stated in the
   statement.
6. **Errors.** SQL returns data and R raises conditions. New code does not
   recognise a failure by matching driver message text.

### Rule 4. A move needs a measured reason and exact parity

Leave an operation where it is unless all of this holds:

- **Material.** The cost is material on a retained WS3 workload, end to end,
  on installed builds, paired, on the registered host
  ([rule 16](../ledgr_v0_2_3_spec_packet/macro_plan.md#1-planning-rules)).
  A profile share or a statement count is a lead.
- **Cheaper remedy ruled out.** Fewer crossings, a cheaper route or less
  repeated work on the same side was tried first. Every large win on record
  came from one of these.
- **Exact.** Outputs, identities and refusals are equal on a fixture that
  contains ties, missing values, non-finite values and one corrupted input
  per refusal class. A reviewer guts one path and sees the check fail.
- **Both ends.** Time and peak memory are recorded at one thread and at the
  default, on a tiny store and a large one, and under the supported worker
  count. A large-store saving does not excuse a small-store loss; both go
  to the maintainer.
- **Both versions.** The DuckDB floor and the current release agree.

### Rule 5. No runtime fallback

A placed operation has one path. If the engine stops behaving as pinned,
ledgr refuses with a classed condition, as rule 6 hashing does. Canonical R
remains the reference in tests and debug runs. It is not a second shipped
route.

## 4. Applying the rules to today's code

| Operation | Verdict | Route |
| --- | --- | --- |
| Snapshot hashing in DuckDB | Conforms to rules 1, 3 and 5 | Keep. WS3 and WS9a still owe the realistic verified-open comparison. |
| Membership tie-break | Breaks rule 3.1; four orderings of one tie | Correctness finding, reported. Remedy is the maintainer's: refuse tied complete sets, or order by bytes everywhere. |
| SQL membership inside the trace validator | Allowed as a checker under rule 1 | Keep. It caught the defect on the committed path. The sweep path has no checker. |
| Drawdown and total return in R and in two SQL forms | Second producers | Record. Consolidate only with a measured reason; edge cases (zero peak, NaN) differ today. |
| Whole fact tables read at preparation and twice at seal | Rule 2 not applied | Measure in WS9a on a point-in-time universe before proposing anything. |
| Whole ledgers replayed for `n_trades` in listings | Rule 2 not applied | Measure with the inspection work; WS11b owns reader overlap. |
| 18 appends, 18 marker reads, a connection per public call | Crossing count and route | WS3 short-run profile. The marker reads are contract-bound per entry; the append route is not. |
| Fills through a temporary table and back | Crossing count | WS3, revision 64 item. |
| "Chunk-bounded" reads through `dbFetch` | Assumption does not hold for process memory | WS9b: bound by key range, as hashing does, where a bound is claimed. |
| Bare `ORDER BY` on text outside the hash path | Rule 3.1 and 3.5 at risk | Probe a caller `default_collation` before deciding. |

## 5. Recommendation for v0.3.0

1. Accept the five rules as the placement criteria and close C3 on them.
2. Make **no production placement change** in v0.3.0 on the strength of
   this RFC. Nothing measured so far meets rule 4.
3. Treat the membership tie as a correctness defect on its own route.
4. Let WS3 and WS9 measure the cost findings in section 4 on their existing
   workloads. Each returns as an unnumbered proposal or as a recorded
   decision to leave the code alone.

## 6. The strongest objections

- **"This is five rules where none was needed."** Three placement moves
  succeeded without a policy, by focused RFC and independent pins. A policy
  may add ceremony to the next good idea. Reply: the fourth attempt failed
  on a tie no one listed, and the tie is in the product today.
- **"Rule 1 freezes meaning in R."** Future point-in-time fundamentals may
  need set-based resolution over tables too large to fetch. Reply: rule 1
  allows the meaning to move whole. It forbids two producers. The cost is
  that such a move is a full RFC, not an optimization.
- **"Rule 3.3 is too strict."** The anchor chain check already sums in SQL
  under a tolerance. Reply: that is the stated-tolerance case. The rule
  bars silent equality on unordered sums.
- **"Rule 4 makes small fixes impossible."** Reply: rule 4 governs moves
  across the boundary. Fewer crossings on the same side need only the
  ordinary cut evidence.
- **"DuckDB-first would be simpler."** One language for everything
  set-shaped. Reply: the probe shows five silent disagreements with R's
  arithmetic and ordering, a non-reproducible parallel sum, and peaks that
  a memory limit does not bound.

## 7. Questions for the maintainer after the response

1. Is "one owner per rule, a second implementation only as a fail-closed
   checker" a binding rule?
2. Is byte order the only order for identifiers that reach a result?
3. May a SQL floating-point aggregate ever enter identity, economics or an
   equality check without a fixed order or a stated tolerance?
4. Is "no runtime fallback, refuse on drift" the rule for every placed
   operation, or only for identity?
5. Is the evidence bar in rule 4 right, in particular the two-ended and
   one-thread requirements?
6. Does v0.3.0 close C3 with criteria and routed findings and no placement
   change?
7. Where do the accepted rules live: a contract group, the optimization
   manual, or both?

## 8. Not decided here

- The remedy for the membership tie.
- Any reader retirement or API change (WS11b).
- Worker transport and shared memory (WS9b).
- A feature store or persisted feature values (a later placement question).
- How point-in-time fundamentals or external regressors are stored.
- Whether DuckDB's sort-key encoder stays the identity dependency before a
  CRAN release (open maintainer decision from the rule-5 amendment).
