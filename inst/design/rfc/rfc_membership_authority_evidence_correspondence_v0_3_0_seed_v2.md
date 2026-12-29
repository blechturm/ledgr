# Membership authority and the correspondence of decision evidence

RFC stage 5 · Seed v2 by Claude (Fable 5.2) · 2026-12-28 · v0.3.0. Answers
the [response](rfc_membership_authority_evidence_correspondence_v0_3_0_response.md)
(Codex, REVISE_SEED). Replaces [seed v1](rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md)
and its [representation addendum](rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md).
**Proposal only.** No production change, ticket or format number follows.

Decided by the maintainer and taken as given: commit-time verification plus a
stored commitment; old records are rebuilt, nothing is inferred; no stored
holds, no second fold, no execution on read, no migration. Still open, and
asked of this seed: which stored representation, with the publication cost
of each.

Executed on the installed release build `4bbd890d`, DuckDB 2.0.1 and 2.0.0
([probes](../../../dev/spikes/membership_axis/)). The integration baseline
differs from that build in two unrelated files.

## 1. What changed since seed v1

| The response asks | Here |
| --- | --- |
| State the authority rule as necessary and sufficient; six of the nine fixtures refuse, three are admitted | Accepted. Seed v1's "four refuse, five resolve" was wrong |
| Bind the epoch boundaries into the digest | Accepted for an epoch relation. Not needed when each header carries its own digest: there is no boundary (section 4) |
| Verify inside every statement that reconstructs, including a selective read that returns nothing | Accepted, with one executed constraint on how (section 5) |
| Verify the R availability projection | Accepted |
| Keep the held suffix and fixed universes accountable | Accepted |
| Check committed evidence on recovery of a finished run | Accepted |
| Bound the string aggregation in SQL | Accepted. Measured, and it decides the digest (section 4) |
| Put the run key in the digest | Not adopted with a per-header digest: the value is compared with what SQL resolves for that run's header, so a row from another run fails unless its members are the same, in which case it is right |

## 2. What a researcher should be able to trust

If two membership lists for one universe disagree for the same date, ledgr
says so before anything runs. It does not pick one by how the lists are
named. And the decision record names the instruments the strategy was shown,
today and when the run is reopened elsewhere.

On the release build neither holds. With two one-member lists tied on both
clocks, a run under an English collation showed the strategy BBB on 14
pulses, committed, and its record names AAA.

## 3. Authority

For one universe, take the declarations that share both resolved clocks.

- With no complete set among them, the union of the partial sets holds.
- With a complete set, **every tied complete set must list the same
  members, and every tied partial set must stay inside that list.**
  Otherwise refuse.

These conditions are necessary and sufficient for the result not to depend
on processing order (the response forced both orders and confirmed it).
Unchanged: a later effective time wins, then a later knowledge time; a
complete set establishes omission; a partial set never fabricates a
negative; interval assertions and their existing conflicts.

| Where | When | What |
| --- | --- | --- |
| Family settlement, the one place a family's clocks are compared | At construction, after civil labels resolve, and again on rows read back at seal. Whatever the tie's date | A subclass of `ledgr_fact_structural_conflict` naming the universe, both clocks and the conflicting set IDs |

Attribution: cite every tied declaration that asserts the state, including
the complete sets behind an omission, evidence IDs deduplicated and in byte
order. Remaining tie-breaks (`set_id`, `fact_id`) decide attribution only
and use byte order in R, as admission already does.

**What this refuses that a user may think legitimate** (from the response):
an intraday addition and an end-of-day complete file that carry the same
civil date; two alternatives staged in one universe. The first needs
distinct knowledge instants, the second separate universes. A tie outside a
run's window also refuses the whole bundle at seal. That is the price of a
sealed snapshot that means one thing.

## 4. Evidence: what is stored

Committed: the ordered member list handed to the strategy at each pulse
that produces a decision header. Two representations deliver the full
proof. They differ in mechanism and cost, not in what they catch.

| | **A. Digest on the pulse header** | **B. Epoch relation** (the response) |
| --- | --- | --- |
| Stored | One column on `run_diagnostic_pulses`: `member_digest VARCHAR NOT NULL`, 64 hex characters | `run_diagnostic_membership_epochs(run_id, first_ts_utc, digest BLOB NOT NULL)`, one row where the list changes |
| Key | The header's own | `(run_id, first_ts_utc)`; a header finds its row by the latest start at or before it |
| Boundaries | None. Every header states its own list | Each row's digest binds its start and its successor's start, so a deleted or moved row is detected |
| Fixed universe | The same column, one constant value | No rows; the reconstructed list is compared with the configured vector |
| Writer | The existing header append | A second append in the same transaction |
| Restart, recovery | Unchanged: headers are already attempt-owned | One more attempt-owned relation to clear and to keep |
| Point read | Its own header row | The covering row and its successor |
| Versions, either way | Diagnostic codec rule 3 to 4. One store schema number, applied by WS126 once both deltas are known | Same |

**The digest.** Two definitions were run on the same stores.

- *List digest* (the response's): SHA-256 over a tag and the ordered,
  length-prefixed IDs. My implementation reproduces the response's two
  published vectors. In SQL it needs an ordered string aggregation per
  resolved list.
- *Sum digest* (new here): SHA-256 over a tag and four position-weighted
  sums. Binds members and order. In SQL it is four plain sums: no ordering,
  no string aggregation.

```text
h(id)   = SHA-256(UTF-8 bytes of id); its first 20 hex digits are four 20-bit numbers h1..h4
S_j     = sum over members k = 1..n, in the order shown, of k * h_j(id_k)      (0 with no member)
digest  = lowercase_hex(SHA-256("ledgr:membership-axis:1" LF S_1 "." S_2 "." S_3 "." S_4))
```

Worked: `AAA` gives 831917, 135581, 588539, 431462; `BBB` gives 904631,
16649, 673095, 543617. For `[AAA, BBB]` the sums are
`2641179.168879.1934729.1518696` and the digest is
`cb8bd962331b7a075fedf18bc500237344b3fe2737d063f338418118ecc362af`. For
`[BBB, AAA]` it is `7d34c996…`, for no member `6f538eb6…`. R and SQL agree
on twelve vectors (empty, framing pairs, mixed case, non-ASCII, the
response's, 1,000 and 5,000 members) under default, `DESC` and `nocase`
settings on both DuckDB versions. The sums are exact in R doubles up to
130,000 members; the 5,000-member vector is there because integer
arithmetic in R overflows from member 2,049, which the first version of
this probe did.

The sum digest is a fingerprint, not a collision-resistant hash of the
list: someone choosing instrument IDs could construct two lists with equal
sums. That is accepted. The evidence guards against settings, collations,
resolver defects and damaged rows; whoever can write the store can rewrite
rows and digests of any kind.

## 5. Evidence: where it is checked

One comparison: the digest of the members SQL resolves for a header against
the digest stored for it. It runs in four places.

1. **Before commit**, inside the validation the fold already runs, in the
   fold's transaction. A difference refuses as `ledgr_diagnostic_corrupt`
   naming decision-axis evidence, with run and pulse.
2. **In every statement that reconstructs**: full, filtered and point
   reads. The statement verifies the very relations it reconstructs from;
   an earlier statement or a cache hit certifies nothing. Executed: a
   refusal written as a condition in the statement's filter is skipped
   when the planner sees an empty result. Written as its own branch of the
   statement it raises, and returns nothing extra when the evidence agrees.
3. **In the R availability projection** behind `ledgr_results(bt,
   "availability")` and `ledgr_run_explain()`, which resolves membership
   again in R. At committed headers it compares its member list, before any
   filter, with the stored digest.
4. **On recovery of a run that already committed**: before replay, repair
   or status publication. Recovery keeps the stored rows and never derives
   them from a reader.

Also required, with evidence the store already owns:

- **Held non-members.** Each generated one has a non-zero decision-time
  position in the verified anchors, is absent from the proved member list,
  is unique, and follows the members in byte order. The header's certified
  width less the proved member count gives how many there are.
- **Fixed universes.** Under A the same comparison covers them. Under B the
  reconstructed list and ordinals are compared with the configured vector.
- **Member ordinals** are unique and contiguous from one. Joins on
  identifiers through projection are byte-exact.

## 6. What each representation costs

Exploratory, shared host, unpinned: orders of magnitude, not records.

**At publication, beside real durable books** on a membership universe
(release build, three runs of the measurement):

| | 12 instruments, 94 headers, 3 lists of 8 | 200 instruments, 514 headers, 24 lists of 100 |
| --- | --- | --- |
| One warm durable book | 0.64 to 0.72 s | 0.97 to 1.14 s |
| Its store appends | 15, taking 0.14 to 0.16 s | 15, taking 0.15 to 0.16 s |
| Whole-trace validation before commit, today | 109 to 141 ms | 151 to 193 ms |
| The comparison added to it, any of the four combinations | Between 2 ms less and 9 ms more; not separable from run-to-run variation | Between 2 ms less and 4 ms more; not separable |
| **A:** the header append with the digest column | 0.3 to 0.9 ms more | 0.7 to 1.3 ms more |
| **B:** one more append | 5.9 to 6.3 ms | 6.3 to 8.7 ms |
| Digests in the fold, whole run | under 0.1 ms | 0.4 to 1.0 ms; the sum digest hashes each instrument once first, 1.3 to 2.4 ms |

The recorded observations are the last run. The two earlier runs, made
while the second digest took its present form, give the ranges.

So B adds about one append, near 1% of a short book and 4% of its append
time, to every durable book on a membership universe, and nothing to a
fixed-universe book. A adds about a millisecond to every durable book.

**On read, at scale** (synthetic, 3,000 members over 2,500 resolved lists,
7.5 million rows; DuckDB 2.0.1 and 2.0.0 agree):

| | Seconds | Process peak |
| --- | --- | --- |
| Count per list, as today | 0.006 | 384 MiB |
| Sum digest | 0.02 | 405 MiB |
| List digest | 0.75 | 912 MiB |
| For scale: any per-list sort, on integers | 0.15 | 852 MiB |

The list digest adds about 0.5 GiB and 0.75 s at that shape. Cut 43's
limits on this validation are 1,536 MiB and 0.75 s on its own workload. At
1,000 members over 1,000 lists the list digest adds 90 MiB and 0.1 s; at
500 over 500, 33 MiB and 0.04 s.

**Stored size.** A: 1.75 MiB more per million headers, dictionary
compressed. B: one row per change.

**Reading the commitment back** at a million headers: 57 to 79 ms for A,
21 to 24 ms for B.

## 7. Recommendation

**A with the sum digest.** One column, no new relation, no second append,
no boundary to bind or to look up, a point read that needs only its own
row, and a read cost that does not grow a string per list.

What it gives up, plainly:

- The digest repeats on every header: 64 characters per header before
  compression, and a slower read-back at very large header counts.
- A fingerprint in place of a hash of the list (section 4).
- Fixed-universe books carry a column they could do without. Leaving it
  null there is possible; it trades one rule for another and saves nothing
  measurable.

B with the list digest is a complete design too. It is smaller on disk and
costs fixed-universe books nothing. It costs every membership book an
append, needs the boundary binding, and its digest needs bounding at scale.
B with the sum digest removes the last point only.

## 8. Existing records, identity and format

- Nothing is inferred about what an old run's strategy was shown. The
  format changes; older stores refuse with `ledgr_store_rebuild_required`
  and are rebuilt from source. A rebuilt snapshot with a contradictory tie
  refuses at seal.
- Fact, snapshot, configuration and run identity are unchanged for
  admitted data. Attribution text can change under a non-C locale.
- For WS126: A is one column on one table WS126 does not otherwise change,
  plus codec rule 4. B is one new relation, plus codec rule 4. Neither
  selects a store schema number.

## 9. Evidence a cut owes

Strategy inputs against persisted decisions: instruments, order,
timestamps, prices, targets. Never final equity alone.

- The nine fixtures under two collations: six refuse at construction, three
  resolve identically; renaming set IDs cannot change members. Civil
  labels, an out-of-window tie, direct append followed by seal.
- On committed runs: the equal-width fault refuses before commit, and with
  the comparison removed it commits, reproducing today's defect.
- Full, filtered and point reads, including a filtered read that returns
  nothing; the availability plane and the point explanation; live,
  reopened and copied stores; explicit and membership universes; held-only
  pulses; partial and interval membership.
- Settings on a shared instance: a changed SQL resolution refuses.
- Damage: a replaced digest, a missing one, another run's rows; under B a
  deleted, moved or missing boundary.
- Stop, rollback, restart, and recovery of an interrupted finished run.
- Cost on the registered harness: a stable wide list, a rotating wide list,
  held non-members; publication, first and repeated full, filtered and
  point reads, bytes and validation peaks, against Cut 43's limits. DuckDB
  2.0.0 and the current release.
- Authority through the one fold: trading runs, sweeps, walk-forward.

## 10. What it does not catch

- The same wrong answer from both resolvers. This compares R with SQL.
- Declaration attribution, prices, positions, targets, restrictions: other
  evidence covers those.
- A coordinated rewrite of rows and digests.

## 11. Questions for the maintainer

1. Representation: A, or B?
2. Digest: sum, or list at its read cost?
3. With A, the same column for fixed universes, or null there?
4. Is the authority rule of section 3 accepted, with what it refuses?
5. Is "both resolvers wrong alike" acceptable as the stated residual?

## 12. Reproduce

```
Rscript --vanilla dev/spikes/membership_axis/commitment.R <ledgr library> <out dir> [pinned DuckDB library]
Rscript --vanilla dev/spikes/membership_axis/commitment_publication.R <ledgr library> <out dir> [pinned DuckDB library]
Rscript --vanilla dev/spikes/membership_axis/commitment_cost.R <out dir> [pinned DuckDB library]
Rscript --vanilla dev/spikes/membership_axis/check.R <recorded csv> <other csv>
```

The candidate rows live in temporary tables beside the product's own axis
query; no product table is altered. The two DuckDB versions give identical
observations (393 rows). The response's own probe, with its boundary
binding and recovery control, is under `response/`.
