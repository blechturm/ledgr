# Membership commitment: the stored representation

**Superseded on 2026-12-28 by [seed v2](rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md).**
Kept as written. Seed v2 keeps the digest column on the pulse header and
replaces this file's XOR digest and separate order rule with one digest that
binds order itself. The numbers below are from the observations as they
stood at commit `ced4564e`; the probe has since changed.

RFC stage 2 · Addendum to [seed v1](rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md)
by its author, Claude (Fable 5.2) · 2026-12-28 · v0.3.0. Executed on the
installed release build `4bbd890d`, DuckDB 2.0.1 and 2.0.0. The integration
baseline `integration/v0.3.0` differs from that build in `R/business-objective.R`
and `R/sweep-retention.R` only. **Proposal only**, written for the Type 2
response to challenge. No production change, ticket or format number follows.

Why now: the maintainer chose commit-time verification plus a stored
commitment, with rebuild and no inference. Seed v1 left the layout and the
encoding to the cut (its sections 3.2 and 10). Cut 64's one format transition
needs them earlier, so they are stated here first. This replaces "one row per
epoch" in seed v1, section 3.2; the rest of the seed stands.

## 1. Proposal

One column on a table that exists. No new relation, no new append.

| Item | Proposed |
| --- | --- |
| Where | `run_diagnostic_pulses` gains `member_digest VARCHAR NOT NULL` |
| Key | The header's own: `(run_id, ts_utc)` |
| Value | The digest of the members the strategy was shown at that pulse |
| Digest | Bitwise XOR, over the members, of SHA-256 of the instrument ID's UTF-8 bytes. 64 lower-case hex characters; 64 zeros for no member |
| Order | A separate rule, because XOR does not bind order: the instrument rank the axis query sorts by must rise in byte order. One row per instrument, checked once per validation |
| Fixed universe | The same column; one constant value per run |
| Writer | The fold's existing header append, inside its one transaction |
| Version | `ledgr_diagnostic_codec_rule_version` 3 to 4. It is already in the store's enumerated set and already stored per run. No new constant |
| Lifecycle | Unchanged. Restart already deletes an attempt's headers; a recovered run keeps them and every read verifies them |
| Check | One comparison inside the axis query the validation and the decoder already share: the digest of the members SQL resolves for a header's epoch against the header's stored digest. Before commit, and on full, filtered and point reads |
| Refusal | The existing `ledgr_diagnostic_corrupt`, naming decision-axis evidence |

In SQL, over the axis query's own relations:

```sql
ah AS (SELECT axis_pos, CAST(from_hex(sha256(instrument_id)) AS BIT) AS b FROM ax),
dg AS (SELECT d.ep, lower(hex(CAST(bit_xor(a.b) AS BLOB))) AS digest
       FROM dict d JOIN ah a ON a.axis_pos = d.axis_pos GROUP BY d.ep)
```

The join is on the integer axis position, never on an identifier.

## 2. Test vectors

R and SQL agree on all ten, also with `default_order = 'DESC'` and
`default_collation = 'nocase'` set, on both DuckDB versions.

| Members | Digest |
| --- | --- |
| none | `0000000000000000000000000000000000000000000000000000000000000000` |
| `AAA` | `cb1ad2119d8fafb69566510ee712661f9f14b83385006ef92aec47f523a38358` |
| `AAA`, `BBB` (either order) | `17c1a250942bfbcedee77393cc179577f63acdb87f33a598faa05c665ab8812b` |
| `AB`, `C` | `53358f68e43d26620f203b44678073e268507b5bf5c6d88ee0137f5a8d11d55e` |
| `A`, `BC` | `2313cb72a9eacc7571c3f7c1e45208f371621c0c881e6307b651124f1ad14536` |
| `Ä€`, `Z` (U+00C4 U+20AC) | `62bfa0802d45f5eb7797e8d9bab79338083224d44a9398e38bcfb8e3688933b6` |

The other three (a colon in an ID, mixed case, 1,000 members) are in the
observations.

## 3. What it catches, executed

Flat strategy, so every decision is a hold the reader regenerates. "Differ"
counts headers whose stored digest is not the digest SQL resolves.

| Case | Strategy was shown | SQL resolves | Today | With the column |
| --- | --- | --- | --- | --- |
| Equal-width tie, English collation | BBB, 14 pulses | AAA | Commits; the record names AAA | 14 of 14 differ: refuses before commit |
| Same tie run under C, read after a caller sets `nocase` | AAA | BBB | Decodes as BBB | 14 of 14 differ |
| No tie at all, read after a caller sets `DESC` | BBB | AAA | Read refuses; which check was not traced | 14 of 14 differ; order rule flags 3 |
| Two membership epochs, `DESC` | 6 × AAA+BBB, 8 × BBB+CCC | 14 × AAA+BBB | Not observed | 8 of 14 differ |
| Members `B1`, `a2`, caller sets `nocase` | B1, a2 | a2, B1 | Not observed | Digest equal; order rule flags 1 |
| Tie run under English, read under `nocase` | BBB | BBB | - | 0 differ: the record now agrees with the strategy |
| Equivalent sets; no-tie control; fixed universe | same | same | - | 0 differ |
| One header given another header's digest | - | - | - | 1 of 14 |
| Every header given another list's digest | - | - | - | 14 of 14 |
| Point read of one header, tie case | BBB | AAA | - | 1 of 1 |

The two DuckDB versions give identical observations (371 rows, 0 differences).

## 4. What it does not catch

| Case | Why, and what covers it |
| --- | --- |
| The same wrong answer from both resolvers | The digest compares R with SQL. Nothing here is a third opinion |
| Held non-members | Not in the digest. Bound by position anchors and the ledger chain, as today; their order by the order rule |
| A writer with access to the store | Can rewrite rows and digests alike. This is integrity evidence, not tamper-proofing. For the same reason XOR's weakness against chosen IDs is accepted |
| A copied store | Not executed. Nothing in the value depends on a path or a connection |

## 5. Alternatives, measured

Synthetic, exploratory, shared host: orders of magnitude, not records.

**Digest definition.** The plain alternative is SHA-256 over the ordered,
length-prefixed IDs. It binds order by itself and needs no order rule. It
costs the read side a sorted string aggregation per epoch:

| Members × epochs | Count per epoch (today) | List digest | Set digest (proposed) |
| --- | --- | --- | --- |
| 500 × 500 | 0.003 s, 119 MiB | 0.05 s, 152 MiB | 0.01 s, 121 MiB |
| 1,000 × 1,000 | 0.005 s, 148 MiB | 0.18 s, 238 MiB | 0.01 s, 150 MiB |
| 3,000 × 2,500 | 0.007 s, 383 MiB | 0.94 s, 904 MiB | 0.02 s, 392 MiB |

Peaks are whole-process and include building the input. The list digest adds
about 0.5 GiB at the largest shape. The validation's peak was the subject of
Cut 43, so the set digest is proposed.

On the fold side the set digest hashes each instrument once per prepared plan
(0.1 ms for 12 instruments, 7 to 8 ms for 1,000, about 0.1 s for 10,000) and
then costs 1 to 5 microseconds per membership change. The list digest costs
0.01 ms (12), 0.2 ms (1,000) or 2 ms (10,000) per change and nothing up
front. Detecting "unchanged" costs under 2 microseconds a pulse.

**Layout.** The alternative is seed v1's relation with one row per epoch.

| | Column on the header (proposed) | Epoch relation |
| --- | --- | --- |
| Appends per run | None added. Header append unchanged within noise, 90 to 23,400 headers | One more, 6 to 9 ms. About 1% of a 12 × 90 warm run, in the lane already under regression review |
| Attaching the commitment on read, 1,000,000 headers | 71 to 79 ms | 23 to 24 ms |
| Stored, 1,000,000 headers and 2,500 lists | 1.75 MiB more, dictionary-compressed | 2,500 rows |
| Point read | The row itself | The latest epoch row at or before the pulse |
| Other code | None | Attempt clearing, schema validation, a second writer |

## 6. What the one transition needs to know

- **DDL:** one column on `run_diagnostic_pulses` (`R/db-schema-current.R`) and
  its rows in the current-format fixtures.
- **Versions:** the codec rule goes 3 to 4 (`R/diagnostic-codec.R`). The store
  schema number moves once for the combined DDL, applied by the one owner the
  release lead names.
- **Not touched:** the store gate's enumerated list, attempt clearing, the
  output handler, snapshot, fact, run and configuration identity, candidate
  keys, sweep relations.
- **This change's own files:** the fold's header fields (`R/fold-loop.R`), the
  axis query, validation and decoder (`R/diagnostic-decoder.R`), the prepared
  provider for the per-instrument hashes and the change signal, contract text.
- **One statement, two moments.** With the digest on the header, the check
  before commit and the check on read are the same comparison. A commit-time
  comparison built first without storage would be replaced days later.

## 7. Open for the response

1. Column or epoch relation?
2. Set digest with the order rule, or the list digest at its read cost?
3. The same column for fixed universes, or null there?
4. Hash every instrument per plan, or only those that become members; and
   never for a sweep, which keeps no trace?
5. Is "both resolvers wrong alike" acceptable as the stated residual?

## 8. Reproduce

Runner, checker and observations are in
[`dev/spikes/membership_axis/`](../../../dev/spikes/membership_axis/):

```
Rscript --vanilla dev/spikes/membership_axis/commitment.R <ledgr library> <out dir> [pinned DuckDB library]
Rscript --vanilla dev/spikes/membership_axis/commitment_cost.R <out dir> [pinned DuckDB library]
Rscript --vanilla dev/spikes/membership_axis/check.R <recorded csv> <fresh csv>
```

The commitment is held in temporary tables beside the product's own axis
query; no product table is altered. The checker passes on a fresh run and
fails on a planted difference.
