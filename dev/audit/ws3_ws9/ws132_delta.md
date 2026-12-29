# WS132 inside Cut 64: the delta WS126 needs

Role: coordination record for M1 and the release coordinator, 2026-12-29,
answering M1's request (`dev/audit/m1/release-lead.md` on
`plan/m1-v0.3.0`, update 35, item 4): "the reviewed column and catalogue
delta, codec and cost evidence on the common pin before final fixtures".

Authority: the approved WS132 proposal, [cut64_ws132.md](cut64_ws132.md),
with its review dispositions. This note adds nothing to it; it states the
delta in the form WS126 applies, with what was measured and on which build.
**WS132 is not implemented.** It joins the register with Cut 64, and I
start its production work only on the maintainer's direct go-ahead.

## 1. Column and catalogue delta

One table changes: `run_diagnostic_pulses` gains one column and one check.

```sql
CREATE TABLE run_diagnostic_pulses(
  run_id VARCHAR, ts_utc TIMESTAMP, base_seq INTEGER NOT NULL,
  cells INTEGER NOT NULL, holds INTEGER NOT NULL,
  member_digest VARCHAR NOT NULL,
  CHECK((base_seq >= 0)), CHECK((cells >= 1)),
  CHECK(((holds >= 0) AND (holds <= cells))),
  CHECK(regexp_full_match(member_digest, '[0-9a-f]{64}')),
  PRIMARY KEY(run_id, ts_utc))
```

Measured, not derived: [`catalogue_delta.R`](../../spikes/membership_axis/catalogue_delta.R)
renders ledgr's current schema definition twice in private in-memory
databases, as it is and with the statement above, and compares the two
through `ledgr_schema_normalized_catalogue()`. On the integration build
`b5f06b03` the delta is the same two rows under DuckDB 2.0.1 and 2.0.0
([2.0.1](../../spikes/membership_axis/observations/catalogue_delta_b5f06b03_duckdb2.0.1.csv),
[2.0.0](../../spikes/membership_axis/observations/catalogue_delta_b5f06b03_duckdb2.0.0.csv)):

| Part | Added row |
| --- | --- |
| columns | `table_name=run_diagnostic_pulses`, `column_name=member_digest`, `ordinal_position=6`, `data_type=VARCHAR`, `is_nullable=NO`, no default |
| constraints | `table_name=run_diagnostic_pulses`, `constraint_type=CHECK`, `column_names=member_digest`, `expression=regexp_full_match(member_digest, '[0-9a-f]{64}')`, `constraint_text=CHECK(regexp_full_match(member_digest, '[0-9a-f]{64}'))` |

No row is removed or changed; no table, index, key or other column moves.
In the golden fixture the new column takes the next position after
`run_diagnostic_pulses.holds` and the new check sorts after the `holds`
check and before the primary key, so the later running ordinals shift by
one in each block.

The check as DuckDB enforces it, on both versions: the empty-list digest is
accepted; upper case, 63 characters, 65 characters, a non-hex character and
NULL are refused.

The check's spelling is a choice within the approved text ("exactly 64
lower-case hexadecimal characters, with a format check"). If the Cut 64
review prefers another spelling, the constraint row changes with it and the
column row does not.

## 2. Codec and typed bindings

- `ledgr_diagnostic_codec_rule_version` goes from 3 to 4
  (`R/diagnostic-codec.R:6`). It is already one of the store's enumerated
  bindings and is stored per run, so WS126's combined binding set carries
  the new value; WS132 adds no new key.
- The digest: lower-case hex of SHA-256 over the ASCII text
  `ledgr:membership-axis:1`, a line feed (byte `0a`), and for each member
  ID, in the order handed to the strategy, the shortest unsigned decimal of
  its UTF-8 byte length, a colon, and those bytes. The empty list is
  `9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2`. The
  five pinned vectors are in the accepted synthesis; the
  [prototype](../../spikes/membership_axis/commitment_real.R) computes the
  digest in R and in SQL and both agree.
- WS132 assigns no schema number. WS126 fixes it at the coordinated Cut 64
  review and applies the marker and the golden fixtures once.

## 3. Files, so the overlap table can be reconciled

| File | WS132 hunk | Other owner on that file |
| --- | --- | --- |
| `R/db-schema-current.R` | The statement in section 1 | WS126 applies marker and fixtures after both deltas |
| `R/diagnostic-codec.R` | Rule 3 to 4 | - |
| `R/fold-loop.R` | Capture at P2 and the header field | None. M1 confirms WS126 has no fold-loop hunk |
| `R/diagnostic-decoder.R` | The axis statement, the validator, the reconstructing reads | Cut 70 leaves these statements alone |
| `R/availability-results.R` | The R view check | - |
| `R/availability-provider-prepared.R` | The "same prefix" signal | Cut 69, already on its branch |
| `R/derived-state.R` | The recovery check | WS123 first, then Cut 70's one hunk, then this |

## 4. Cost evidence, and its pins

| What | Build | Conditions | Result |
| --- | --- | --- | --- |
| The digest comparison beside the stored run, long window (7,213 decision headers, 580 member lists, 290,811 dictionary rows) | integration `b5f06b03` | Preparation: Balanced plan, one call each, the prototype beside the product, not the fused statement | 0.21 s cold and 0.18 s warm against 0.13 s for the axis query alone: about 0.05 s added, no added process peak. The capture side digests all 580 lists in 0.14 s |
| The same on a three-year preparation store | release build `4bbd890d` | Preparation, as above | 0.065 s against 0.054 s, no added peak |
| The Cut 43 protocol as a same-build baseline (the record the gate window is read against) | integration `a4813f38` | Registered conditions, 160 slots, A/A valid | Validation before commit 0.35 s (limit 0.75), on a first read 0.40 s (0.75), peak 1,190 MiB (1,536), later decision 0.68 s (1.00), first decision 1.42 s (2.00); history and full reads 2.2 to 3.3 s |

Read together: about 0.05 s is some 2 percent of a history or full read, so
the two 1.05 history gates are the ones to watch, and the absolute limits
are not at risk. This is preparation evidence. **It is not on the common
pin and it is not the fused statement.** The evidence that counts is the
Cut 43 gate window on the integrated candidate (WS126 and WS132 with Cuts
69 and 70 and WS123), before WS126 fixes the marker. It is in the release
campaign's first night ([campaign_minimum.md](campaign_minimum.md)).

## 5. What M1 can use now, and what is still to come

Now, for the Cut 64 proposal and for sizing the fixtures: sections 1 to 3.

Still to come, in this order:

1. Cut 64 registered with WS132 in it, and the maintainer's go-ahead to me.
2. WS132 implemented on the common pin, with its own independent review.
   The measured catalogue rows of the implementation replace section 1 if
   they differ; I expect them not to.
3. The Cut 43 gate window on the integrated candidate.
4. WS126 applies the marker and the golden fixtures once.

## 6. The dense input

M1 knows no producer for the old dense store. It is not needed: the dense
input for the Cut 43 cells was rebuilt with the Cut 57 recipe
([`tools/cut43_dense_input.R`](tools/cut43_dense_input.R),
`ledgr_sim_bars(100L, 756L, seed = 420L)`, split-adjusted prices) on the
integration build, and its sealed root is recorded as "rebuilt, not
reproduced" in
[`protocol_draft/cut43_dense_input_b5f06b03.csv`](protocol_draft/cut43_dense_input_b5f06b03.csv):
`4fae688da836aca5f11fed6b3e97e9f43d7035a4832ebe950d2e0d104dc0e01b`, 75,600
bars, 100 instruments. It is rebuilt again on the new format after Cut 64.
