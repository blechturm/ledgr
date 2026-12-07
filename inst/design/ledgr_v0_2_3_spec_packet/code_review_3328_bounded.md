# LDG-3328 bounded-pass independent review

Clean-context Claude CLI, Type 1, product commit 8217e462.

**Verdict: not a PASS yet.** There is one Medium finding, and it is a test-only patch. I found no product defect and nothing that needs NEEDS_TYPE_2.

**Limits of this review.** I had no shell, so I couldn't run `git diff a720dfdf..8217e462`. I reviewed the current state of the three files. I picked out the new parts from the commit message and the code comments: the composite boundary planner, the single-block SQL, the empty-section digests in the counts query, catalogue quoting through `DBI::dbQuoteIdentifier`, and the test at `:751`. If anything else in the commit changed rule-5 bytes, I would not have seen it as a change. Nothing was executed, and LDG-3329, timing, economics, pins and installed gates were not in scope.

## What holds up

- **Unchanged invariants.** Rule-5 bytes, framing and the root are as the amendment's Section 2 specifies. Marker and engine-check order, refusal classes, the primary-key trust check (`ledgr_r5_catalogue`) and the unproven-key validation in the counts query look intact. The 400k physical cap, the whole-block batches and the fusing of small tables into one batch are intact. `threads` appears nowhere in `R/`.
- **One-block path** (`R/snapshot-hash-sql.R:242-248`). It produces the same bytes as `ledgr_r5_block_sql` when a table has at most 10,000 rows. With unique keys, `list(... ORDER BY key)` gives the same order as numbering the rows first. The header literal `:0:` matches `0::BIGINT`. The section query checks `n` and `blocks` against the counts query (`:421-425`). The pinned roots and the comparison with `r5_reference_root` at `:665-666` cover this path.
- **Empty section digests** (`:221-230`). They hash `LEDGR-R5-SECTION:<table>:0:0:`, which matches Section 2 and `r5_reference_section` when n = 0. They are used only for tables whose count is 0 in this snapshot. The digests computed for the instrument and quarantine rows are thrown away.
- **Catalogue quoting** (`:154`). The catalogue is the only identifier that depends on the connection, and it now goes through the driver's quoting, which escapes embedded `"`. Schema and table names are still fixed package constants. The catalogue metadata filter still compares exact bytes, so a mismatch makes the hash refuse rather than read the wrong tables.
- **Composite boundary arithmetic** (`:258-274`):
  - `offset_rows` is the number of rows before the group. The group covers positions `[o, o+n-1]` and contains a multiple of B exactly when `(o+n-1)//B > (o-1)//B` with o ≥ 1.
  - `offset_rows = 0` is special-cased, so `(-1)//B` does not matter whether `//` truncates or floors.
  - These cases work: a group starting exactly on a boundary, a skipped group, a group spanning several boundaries, and a final partial batch.
  - Ordering uses the BLOB key with explicit `ASC NULLS LAST`, and the partition sort uses the second key (BLOB for text, raw for TIMESTAMP/DATE).
  - Every function and arithmetic operator is qualified with `system.main.`. Comparisons, `CASE` and `COALESCE` are not catalogue functions.
  - The planner checks itself. `plan$rn` must equal `seq(1, n, by = B)` (`:296`), and each batch's block numbers and counts are checked again (`:374`). A wrong group selection, collation or order therefore refuses; it cannot silently change the root.
- **Disjointness** (`:306-344`). Within the same first key the range is `k2 ∈ [lo2, hi2)`. Otherwise it is three disjoint parts: `= lo1 ∧ k2 ≥ lo2`, then `lo1 < k1 < hi1`, then `= hi1 ∧ k2 < hi2`. The tail has no upper bound. The redundant `COLLATE "binary"` VARCHAR predicate is implied by the BLOB predicate. TIMESTAMP and DATE endpoints are bound as exact integers, and a non-finite key on a boundary row refuses with a class.
- **Test at `:751`.** The fixture is A=10000, B=1500, C=1500, a=10000 rows. At B=10000 it gives a group starting exactly on a boundary (B at 10000), a skipped group (C), a boundary inside a group (a at 20000) and a 3,000-row final partial batch. B=20000 skips both B and C. The first keys `A`/`a` collide under NOCASE, with hostile `default_order` and collation set after the independent reference was computed. Dropping the `offset_rows = 0` arm or the `encode()` on the grouping key makes this test fail.
- **Seven shapes.** Rows stay in DuckDB. The only R loops are over the eight fixed projections and over physical batches, and the batch loop has a stated reason (`:360-361`). Digests are written by index into a pre-sized vector. No new pairwise validators or JSON conversions were added.

## Findings

**F1 (Medium, test failure sensitivity, test-only patch).** The single-block trim removed the multi-block and batched SQL from the hostile-binding witness.
- The operator-shadowing test (`test-snapshot-identity-and-verification.R:642-683`) seals and verifies a 9-row store. That store now takes `ledgr_r5_single_block_sql`, so the shadowed `+`, `-`, `//` and `%` macros never reach:
  - the operators in `ledgr_r5_block_sql` (`:234-236`);
  - `%` and `-` in `ledgr_r5_batch_ranges` (`:293`);
  - the new composite planner (`:264-270`).
- If someone later dropped `system.main.` from `"//"` in `ledgr_r5_block_sql`, no test would fail. This is the qualification that the earlier review's F2 exists to protect, and amendment §3 requires it to be proven.
- **Fix:** call `shadow_operators(con, "TEMP")` and `shadow_operators(con, "")` before the two `ledgr_snapshot_hash` calls at `:767-768`. This covers the composite planner, range selection, `block_sql` and the batched section. To also reach the single-key planner, run one single-key multi-batch hash under the same shadowing, for example the 10,001 lifetime facts with `batch_rows = 10000L` (`:261`).

**F2 (Low, coverage).** The source is correct here, and the self-checks above would refuse rather than mis-hash, but some cases have no witness:
- No composite batch has a DATE second key (`snapshot_sessions`) or a text second key (`snapshot_membership_sets`, `snapshot_fact_families`). In the second case the partition sort runs on a BLOB.
- No group at a nonzero offset holds two boundaries.
- No catalogue name needs escaping. Every test catalogue is `file<hex>`, `memory` or `ledgr_snapshot_src`, so the driver quotes none of them.

A small sessions fixture of about 25k rows at `batch_rows = 10000L`, compared against `r5_reference_root`, would cover the first two. A hyphenated store file name would cover quoting.

**Optional, unrelated to this commit.** `batch_rows` is pasted into SQL as a plain number (`:267`, `:293`). An internal caller that passed the double `400000` would emit `4e+05`. All callers pass integers today (`R/snapshots-hash.R:342`, tests). Wrapping it in `format(..., scientific = FALSE)`, as `ledgr_r5_block_sql` already does for `offset`, would close this off.

F1 is a test-only patch with no product change and no re-pin. After it lands, I see nothing else blocking a source PASS for 8217e462.
