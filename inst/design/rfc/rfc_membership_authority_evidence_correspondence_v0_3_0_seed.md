# Membership authority and the correspondence of decision evidence

RFC stage 2 · Seed v1 by Claude (Fable 5.2) · 2026-12-29 · v0.3.0. Source
`release/v0.3.0` product at `4bbd890d` (equal to `4168ab82`). **Proposal
only.** A focused Type 2 RFC authorized by the maintainer on 2026-12-29 for
correctness investigation A, a release-blocking obligation routed out of the
[placement RFC, Section 5a](rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md).
The maintainer supports the order-independent ambiguity rule; "the precise
binding mechanism remains subject to review". No production change, ticket,
format change or gate follows from this seed.

The response brief is the maintainer's to write. The seed author does not
define the test for his own design.

**Superseded by [seed v2](rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md)**
after the independent response. Kept as written.

**Addendum, 2026-12-28.** The maintainer chose section 3.2 over 3.3
(commit-time verification plus a stored commitment; old records rebuilt).
The stored layout and the digest, left open in sections 3.2 and 10, are
proposed in the [representation addendum](rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md):
one digest column on the pulse header in place of a row per epoch. Nothing
else in this seed changed.

Research input, all executed on the installed build:
[investigation A](../../../dev/audit/ws3_ws9/correctness_a_membership.md),
its [probe and observations](../../../dev/spikes/membership_axis/), and the
two independent probes under `dev/spikes/persisted_data_placement/`.

## 1. What a researcher should be able to trust

I declare a universe from two vendors' membership lists. If the lists
disagree for the same date, ledgr tells me so before anything runs. It does
not pick one by how I happened to spell the vendors' set names.

When a run finishes, the decision record says which instruments my strategy
was shown at each pulse. That stays true when I reopen the run next month,
on another machine, beside another tool that changed a database setting.

Neither holds today.

## 2. Evidence

On one sealed snapshot, same hash under both collations (release build):

| Two declarations with equal clocks | C collation | English collation |
| --- | --- | --- |
| Complete sets, one member each | strategy shown AAA, record AAA | **shown BBB, record AAA, no refusal** |
| The two set IDs swapped | shown BBB | shown AAA |
| Complete sets of different size | shown AAA | run refuses; a sweep runs on the other set |
| Complete set and a partial set naming an outsider | AAA | AAA and BBB; run refuses |
| Complete sets with equal members; two partial sets; generated IDs; later knowledge time | same in both | same in both |

And on the read side: with a caller's `nocase` collation on the shared
instance, a run recorded correctly under the C collation decodes as the
other instrument.

Two causes, independent of each other:

1. **No rule for a tie.** The contract orders declarations by effective and
   knowledge time and stops. Code breaks the tie on `set_id`: by locale in
   two R sites, by bytes at admission, by the connection's collation in SQL.
2. **The record is rebuilt by the query that checks it.** Clean holds are not
   stored. The reader regenerates them from a SQL resolution of membership,
   and the same resolution validates the trace before commit and on read.
   The stored pulse header carries a width and a hold count. Any
   disagreement that keeps the width passes.

## 3. Proposal

### 3.1 Authority: refuse order-dependent ties

For one universe, take the declarations that share both resolved clocks.

> **Refuse when two orders of those declarations give a different membership
> state for any instrument.**

| Tied declarations | Result |
| --- | --- |
| Two complete sets with different members | Refuse |
| A complete set and a partial set that names an instrument the complete set omits | Refuse |
| A complete set and a partial set naming only its members | Admit |
| Complete sets with equal members | Admit |
| Partial sets only | Admit |

Unchanged: later effective time wins; at equal effective time, later
knowledge time wins; a complete set establishes omission; a partial set
never fabricates a negative; interval assertions and their existing conflict
refusal.

The rule compares membership states, not identifiers. It needs no vendor
priority and cannot be satisfied or defeated by renaming. An explicit source
priority, if ever wanted, is a separate domain decision and a separate RFC.

- **Where.** Family settlement, the one place a family's time comparisons
  run. It runs at construction, in `ledgr_facts()` after civil labels
  resolve, and at seal on rows read back.
- **When.** At construction and seal, whatever the tie's date, as interval
  and lifetime conflicts refuse today.
- **Scope.** One universe. Other universes in the bundle are unaffected.
- **Condition.** A subclass of `ledgr_fact_structural_conflict` naming the
  universe, the instant and the set IDs.
- **Attribution.** Where tied declarations agree, cite every one that
  asserts the state, in byte order. Renaming then changes spelling only.
- **Remaining tie-breaks** (`set_id` among admitted ties, `fact_id` among
  equal intervals) decide attribution only. They use byte order in R, as
  admission and the pinned SQL already do.

### 3.2 Correspondence: a commitment per membership epoch

A *membership epoch* of a run is a maximal stretch of decision pulses whose
ordered member list is the same.

- **Write.** At publication the fold writes one row per epoch: its first
  pulse, the member count, and a digest of the ordered member IDs in an
  unambiguous byte encoding with a pinned test vector. The lists are the
  ones the plan handed to `decision_view()`, so the row states what the
  strategy was shown. It is written with the pulse headers, inside the
  fold's transaction.
- **Check before commit.** The existing validation compares the member list
  SQL resolves for each header pulse with the committed digest of that
  pulse's epoch. A difference refuses before commit, as "decision-axis
  evidence".
- **Check on read.** The same comparison runs wherever holds are
  regenerated: full reads, filtered reads and point reads (a point read
  compares its one epoch).
- **Not covered by the row, and why that is safe.** Held non-members are
  bound through position anchors and the ledger chain, which validation
  already checks. A fixed universe has no epochs: its axis is the
  experiment's universe, bound by configuration identity.
- **Sweeps** store no trace. Their locale dependence ends with 3.1.

Cost: rows equal to the membership changes inside the run window; one more
append at publication; one comparison folded into a query that already runs.
No per-pulse row, no stored hold, no second fold, no second execution on read.

### 3.3 The alternative without a stored row

Compare at commit only: the fold passes its epoch digests to the validation
as a registered frame and stores nothing. This stops a false record from
being committed and changes no format. It proves nothing on a later read,
where a different engine, a setting or a defect in either resolver would
again show another instrument without refusal. Its read-side protection
would rest on setting-invariant SQL alone
([investigation B](../../../dev/audit/ws3_ws9/correctness_b_shared_settings.md)).

Recommendation: 3.2. The Stage 6 clarification of the placement RFC asks for
"an effective independent runtime safeguard" where "research evidence could
otherwise silently diverge from execution". Reads are where this evidence is
rebuilt.

## 4. Existing records

- Nothing is inferred about what an old run's strategy was shown.
- 3.2 changes the stored format. Under the pre-CRAN rule every older store
  refuses and is rebuilt. A rebuilt snapshot with an order-dependent tie
  refuses at seal. No migration, no reader for the old format, no backfill.
- With 3.3 instead, old stores stay readable, so experiment preparation and
  the diagnostic reader must both refuse a snapshot that holds such a tie
  for the universe in question, through the same one function as settlement.

## 5. Identity, format and coordination

| Change | Fact and snapshot identity | Run identity | Stored format |
| --- | --- | --- | --- |
| 3.1 refusal | None for admitted data | None | None |
| 3.1 byte order for attribution | None | None; attribution text can change under a non-C locale | None |
| 3.2 commitment | None | None | **Bump** |
| 3.3 commit-time comparison | None | None | None |

M1's WS126 owns the format transition of Cut 64. One coordinated transition
is preferable to two; ownership and review of this change stay separate. The
[coordination note](../../../dev/audit/ws3_ws9/ws126_format_note.md) states
what this RFC would add and when it must be known.

## 6. How this meets the placement criteria

| Question (placement RFC, Section 3) | Answer here |
| --- | --- |
| What can change? | Which declaration wins (authority: decided in 3.1 by refusal). What a reader sees for omitted cells (evidence boundary: 3.2). |
| Where should it run? | Unchanged. The fold resolves membership in R. SQL keeps regenerating holds. |
| How would disagreement surface? | By refusal, before commit and on every read, against a value the producer's query did not compute. |
| What improves? | Correctness only. No timing claim. Cost to be measured on a point-in-time workload. |

## 7. Evidence a cut would owe

Strategy inputs compared with persisted decisions: instruments, order,
timestamps, prices, targets. Never final equity alone.

- The nine fixtures of the probe under two collations: four refuse at
  construction, five resolve identically; swapped IDs cannot change members.
- Flat and trading strategies; committed runs; serial and two-worker sweeps;
  walk-forward; live, reopened and copied stores; full, filtered and point
  reads; explicit and membership universes; ordered and reordered input.
- DuckDB collation and direction settings on a shared instance: a changed
  SQL resolution refuses instead of showing another instrument.
- **Positive control:** in a scratch build, make one resolver pick the other
  admitted set of equal width. The run must refuse before commit; with the
  commitment removed it must pass, reproducing today's defect.
- Recovery and restart: an interrupted attempt leaves no commitment rows; a
  recovered run keeps and verifies them.
- DuckDB floor and current release.

## 8. Strongest objections

- **"Refusal is too strict."** Two vendors often publish the same day. Reply:
  equal lists, and a partial list inside a complete one, are admitted. Only
  a real contradiction refuses, and the researcher resolves it by stating
  which declaration is known later.
- **"Refusing at construction blocks runs that never reach the tie."**
  True. It matches the other families and keeps a sealed snapshot
  unambiguous. Refusing at the first affected pulse is the alternative.
- **"A digest detects and cannot repair."** Intended. Repair would mean
  inferring strategy inputs.
- **"The row could be wrong in the same way as the query."** It is computed
  in R from the lists the strategy was given, not by the SQL it is compared
  with. The two would have to fail identically.
- **"Another format change before the freeze."** Yes. That is why it should
  ride the one transition M1 already plans, or fall back to 3.3 with the
  read-side residual disposed explicitly.
- **"Commit-time comparison is enough."** It would have stopped the write
  shown in section 2. It would not have stopped the read under `nocase`.

## 9. Questions for the maintainer after the response

1. Is the order-independence rule of 3.1 the authority rule, including the
   complete-and-partial case?
2. Attribution for agreeing declarations: all of them, or one by byte order?
3. Refuse at construction and seal, or at the first affected pulse?
4. 3.2, or 3.3 with an explicit disposition of the read-side residual?
5. If 3.2: in the Cut 64 transition?
6. Old records: is "rebuild, no inference" the whole answer?

## 10. Not decided here

- A source-priority rule between vendors.
- The byte encoding and the table or column layout of the commitment; that
  is the cut's, under review.
- Caller settings on shared instances (investigation B).
- Any change to trading-status, lifetime or interval-membership semantics.
