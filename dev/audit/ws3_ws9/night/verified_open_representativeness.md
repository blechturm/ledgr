# Verified opening: does the 800,000-fact slowdown matter for real research stores?

## Owner's answer (WS3/WS9, 2026-12-30)

The one store inspected for counts only on 2026-12-30 had 829 lifetime
rows, 290,811 membership rows and no trading-status rows, with sparse
civil-time fields and partly populated provenance. On historical Cut 57
W1 at default threads, installed verified open went from 3.465 to 3.527
seconds (`be7c1d87` to `e9b46a70`), a paired increase of 54.0 ms against
15.6 ms of same-build noise. Isolated W1 calls show membership cost more
than lifetime, but they cannot allocate the whole-open increase. A
previously sealed snapshot typically pays for verification on first
content use in a new session and on each forced verification, while sweep
workers use inputs staged by the verified parent. Current-build
materiality and the cost in other stores remain open.

**Measured 2026-12-30** (one read-only, counts-only pass over the rule-6
long-window Sharadar-backed store used for the Cut 43 gate; script
`lifetime_density.R`; no timing, no rows read out):

| Table | Rows | Civil-time fields present (of 12) | Provenance fields present (of 5) |
| --- | ---: | --- | --- |
| Lifetime | 829 | none, in every row | `source`, `knowledge`, `source_metadata_id` in every row; `knowledge_reason`, `source_text` in none |
| Membership | 290,811 | none, in every row | `source`, `knowledge` in every row; the other three in none |
| Trading status | 0 | – | – |

Also: 57,593 corporate actions, 10,473 sessions, 580 membership sets. In
membership, `effective_to` is absent in every row.

**What follows.**

- Shape: this store's evidence is sparse in civil time (all twelve fields
  absent) with partly populated provenance. It matches none of the three
  Cut 57 controls exactly, and the synthetic per-row penalty cannot be
  carried over to it.
- Which tables matter: rule 6 widened all three evidence rows, lifetime
  from 9 to 24 hashed fields, membership from 10 to 25, trading status
  from 12 to 26. With 829 lifetime rows and 290,811 membership rows, it is
  membership that carries the rows here. On its W1 fixture, Cut 57's
  isolated comparison used `be7c1d87` and the focused patch on `f8afea4a`.
  At default threads, membership took 319 ms before and 336 ms after,
  and lifetime took about 14 ms on either format. Membership took 880 and
  1,019 ms on one thread. This diagnostic has no paired noise estimate.
- Whole open: on fixture W1 at default threads Cut 57 measured 3.465 s
  on `be7c1d87` and 3.527 s on `e9b46a70`, a paired loss of 54.0 ms
  against 15.6 ms of same-build noise. That is the cost of the whole
  switch on the first native build. No part of it is verified as belonging
  to a section. The corrected build never had a full installed comparison
  in that record.
- Frequency (from contracts and code, not measured): a recomputation runs
  on the first content use per snapshot in a new session, and on each
  forced verification. Repeated runs, walk-forward folds and promotion
  reuse the proof; sweep workers use staged inputs from the verified
  parent.

**When it would become material** (inference only): many wide evidence
rows of any of the three kinds, sparse in the new fields, opened cold
often or with little memory. I give no row count for that; the evidence
does not support one.

**Still unknown:** the same counts for any other private store (only one
rule-6 store was inspected); the share of lifetime or membership
verification inside a real cold open on the current build; how wide the
encoded text is; any store with trading-status facts. The smallest further
steps are listed at the end and are not commissioned.

The sections below are the first pass from public records, written by
Codex before the inspection; where they say the field density is unknown,
the table above now answers it for this one store.

## Evidence from existing public records

Supported inference: This is a bounded assessment of existing records, not a new performance result or an optimization authorization.
Supported inference: Citations resolve on `origin/integration/v0.3.0` at `a44bc0134dcf`, except A on `origin/prep/ws9-verified-open` at `7d5d6514ea1b`, and the explicitly named old comparator `be7c1d87`.
Supported inference: C57 means `dev/bench/cut57/README.md`; W113 means `inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md`; A means `dev/audit/ws3_ws9/night/verified_open_attribution.md`.
Supported inference: S means `dev/bench/cut57/evidence/focus-sharadar.csv`; F means `dev/bench/cut57/evidence/focus-components.csv`; SQL means `R/snapshot-hash-sql.R`; contracts means `inst/design/contracts.md`.

Measured: (1) The synthetic opening cell has 800,000 lifetime facts, two bars and one instrument (A:48); the installed default opening was .627 / 1.141 s, paired loss 508.2 ms, noise 17.8 ms, peak 378 / 570 MiB (C57:505-513).
Supported inference: That is about 82% longer by the two medians; it describes a lifetime-heavy fixture, not a Sharadar population average (C57:513; A:48).
Measured: Cut 57's Sharadar cells report 829 lifetime, 290,811 membership, 57,593 corporate-action and 10,473 session rows, 580 membership sets, four families and four source-metadata records, alongside 5,481,906 bars (S:102-112).
Supported inference: Lifetime is 0.2305% of those four reported row families (829 / 359,706), or 0.0151% of the bar count; neither denominator includes instruments, set headers or metadata (S:102-112).
Measured: Earlier published census counts are 829 lifetime, 290,811 membership, 580 sets, 7,213 open sessions, 1,166 instruments and zero trading-status facts (`dev/bench/v0_2_2_sharadar_run/evidence/run1/census.json`:3-10).
Supported inference: Lifetime is 0.2843% of that earlier membership+lifetime+status fact count; the different session and action coverage must not be silently merged with Cut 57's population (same census:5-10; S:102-112).
Measured: The schema-120 fixture repeats 829 lifetime rows and says its fact counts were compared to the prior record, not independently projected there (`dev/bench/v0_2_2_sharadar_run/evidence/ws39_schema120/README.md`:32-41).
Unknown: These are retained-fixture aggregates, not a census of every existing Sharadar-backed store; their current row counts, lifetime proportions and differences between research universes remain unestablished by these records.

Measured: (2) The twelve lifetime civil-time fields are the following public columns (SQL:46-52).
Measured: `effective_from_civil_date`, `effective_from_calendar_id`, `effective_from_timezone`, `effective_from_venue_id` (SQL:47-49).
Measured: `effective_to_civil_date`, `effective_to_calendar_id`, `effective_to_timezone`, `effective_to_venue_id` (SQL:49-50).
Measured: `knowledge_time_civil_date`, `knowledge_time_calendar_id`, `knowledge_time_timezone`, `knowledge_time_venue_id` (SQL:50-51).
Measured: The five provenance fields are `source`, `knowledge`, `knowledge_reason`, `source_text`, `source_metadata_id` (SQL:51-52).
Supported inference: A daily equity source can supply civil effective dates; declared sessions can supply calendar, zone and venue context for each Date-backed clock. Open-ended intervals can leave the end group absent; exact POSIXct inputs need not carry civil labels (`R/availability-facts.R`:7-19; `R/fact-evidence.R`:42-52,257-266).
Supported inference: All twelve slots are expressible when all three clocks are Date-backed and resolved. Daily frequency alone establishes neither that choice nor their population shares (same sources).
Measured: The public Sharadar account says ACTIONS/TICKERS have no historical first-publication clock; last-modified dates cannot recover it, and the adapter declares assumed effective knowledge (`inst/design/horizon.md`:2228-2245).
Supported inference: An assumed knowledge clock and its civil context can be populated without vendor publication evidence. Feed name, knowledge policy/reason, optional note and shared-source link can also be populated; none authenticates the vendor's claims (`R/availability-facts.R`:13-19,21-29,36-43).
Supported inference: Valid nonempty native lifetime rows require nonmissing `source` and `knowledge`, so all five provenance fields cannot all be missing there; the wholly sparse projection control is not that sealed-store population (`R/db-schema-current.R`:374-386; `dev/bench/cut57/profile-width.R`:36-43).
Unknown: No cited public record gives per-field nonmissing shares or civil-group joint absence for the real native lifetime, membership or status rows; the actual evidence density remains unknown.

Measured: (3) The width controls use 800k synthetic rows, one thread and 400k physical batches; three section calls per process, with peak process memory including construction, before plan inspection. They are projection controls, not sealable histories (C57:637-653).
Measured: Sparse, key order: base .675 s / 475 MiB; native 1.103 s / 707 MiB (C57:657).
Measured: Sparse, interleaved: base .730 s / 475 MiB; native 1.267 s / 708 MiB (C57:658).
Measured: Matched, key order: base 1.306 s / 920 MiB; native 1.311 s / 755 MiB (C57:659).
Measured: Matched, interleaved: base 1.398 s / 924 MiB; native 1.381 s / 750 MiB (C57:660).
Measured: Wide, key order: native 1.791 s / 966 MiB; interleaved 1.862 s / 964 MiB; no old-format comparator (C57:661-662).
Measured: Sparse has none of the 17 values; matched has three civil dates plus source and knowledge in both formats; wide fills every native slot, including context the old constructor cannot express (`dev/bench/cut57/profile-width.R`:19-43).
Supported inference: Sparse evidence exposes a substantial width penalty; equivalent populated evidence nearly removes the time gap here. Wide measures greater absolute work, not a demonstrated regression against equally populated old evidence (C57:648-670).
Unknown: Which control resembles each real store depends on field density and joint absence, encoded text lengths, row count and physical key order; daily bars alone do not decide. Density counts will narrow the answer but cannot measure text width or order.

Measured: (4) Membership hashes 25 fields now versus 10 before; trading status 26 versus 12; lifetime 24 versus 9. Status already had a separate source field (SQL:30-52; `be7c1d87:R/snapshot-hash-sql.R`:11-20).
Supported inference: Similar costs are plausible for substantial membership/status populations because they use the same wide-row block construction; their magnitude cannot be copied from lifetime (SQL:122-145,289-303,418-441).
Measured: Membership was the largest isolated Sharadar evidence cost: native 336 / 1,019 ms versus old 319 / 880 ms, default / one thread; actions were 213 / 352 versus 193 / 391 ms (C57:629-633).
Unknown: The recorded Sharadar fixture offers no substantial status population to qualify that risk; the earlier public census reports zero status facts (census above:9-10).

Measured: (5) Real-data installed total opening medians, `be7c1d87` / initial native `e9b46a70`, are W1 default 3.465 / 3.527 s (54.0 ms paired loss), one thread 5.865 / 5.922 s (56.8 ms), four threads 3.712 / 3.778 s (52.7 ms); peaks are 1215 / 1182, 1116 / 1082, 1122 / 1125 MiB (C57:505-511).
Supported inference: On the isolated W1 comparison (`be7c1d87` and the focused patch on `f8afea4a`), lifetime calls have medians of 14.15 / 14.44 ms default and 7.62 / 9.01 ms one thread, calculated from four calls per arm. This diagnostic has no paired noise estimate (S:6,11,20,25,34,39,48,53,66,71,88,93,110,115,132,137).
Measured: Focused native bar-section medians are 4,043 / 5,760 ms default / one thread (C57:620-621); full hash component observations span 4.458-4.627 s default and 6.971-7.600 s one thread (F:413,427,441,455,469,483,497,511).
Supported inference: Lifetime is small beside bars and membership in this retained fixture. Separate isolated calls include their own overhead and cannot be summed into a fused opening or divided by a different installed window to claim an exact lifetime share (C57:613-618).
Unknown: There is no matched cold-open lifetime fraction for real stores in these records, nor a full installed comparison of the corrected build; subtracting tiny setup savings from W1 would invent evidence (W113:163-182).
Measured: Synthetic attribution localizes growth to the two lifetime block queries, .684 to 1.334 s, while range planning is .036 to .035 s (A:38-39,49-54).
Supported inference: Ordered block construction and wide-row encoding concentrate the observed cost; attribution does not identify a single exclusive DuckDB operator or a per-column price (A:50-59).

Supported inference: (6) First metadata-only open with default `verify = FALSE` does not recompute. The first content-dependent read on a proof miss does; experiment construction can already pay it (`R/snapshots-list.R`:178-211; `R/experiment.R`:478-490; contracts:1338-1352).
Supported inference: Explicit `ledgr_snapshot_open(..., verify = TRUE)` always recomputes, even warm; explicit snapshot validation also forces it (contracts, Open/List/Trust:1539-1542; `R/snapshots-list.R`:201-208; `R/snapshots-hash.R`:94-100).
Supported inference: Holding/reusing a handle shares the connection, not a fresh proof obligation. Ordinary ensures recheck sealed status, root and rule, then reuse the process entry; closing a handle does not remove that entry (`R/snapshot.R`:148-167,199-217; `R/snapshot-verification.R`:119-166).
Supported inference: Repeated committed runs reuse a matching proof rather than rehashing each run; misses still recompute the full snapshot, not only the selected run window (contracts, Snapshot Trust:688-699; Open/List/Trust:1558-1560; `R/run-registration.R`:148-150).
Supported inference: Sweeps ensure in the parent before candidate execution; each worker consumes staged prepared inputs rather than recomputing the store root (`R/sweep.R`:229,379-393; `R/parallel-workers.R`:402-419; `R/history-substrate.R`:154-190).
Measured: The corrected Cut 57 worker witness records one proof and two distinct workers per case, with zero worker proofs (C57:709-714).
Supported inference: Walk-forward ensures at its outer content read; inner train/test fold guards reuse the same proof, not a rehash per fold (contracts:695-697; `R/walk-forward.R`:163-169,242-259).
Supported inference: Promotion holds and ensures with the expected root without forcing, then calls the ordinary runner; matching warm proof is reusable (`R/sweep.R`:892-909,943-955).
Supported inference: A new session has no carried proof; first content use must establish it. Entries are PID-guarded, never serialized, keyed by source store/snapshot/root/rule; committed sealing can establish one, and failed checks invalidate it (contracts:1345-1352; `R/snapshot-verification.R`:3-14,24-41,121-164).

Supported inference: Answer: the synthetic regression is real, but does not establish a material lifetime penalty for intended Sharadar workflows. The retained real fixture has only 829 lifetime rows and millisecond isolated lifetime work; its roughly 50 ms installed loss cannot be assigned to lifetime alone (S and C57 above).
Supported inference: Cost becomes consequential with many wide evidence rows, especially sparsely populated added fields, unfavorable physical order, limited memory, and frequent cold sessions or forced verification. Matched populated evidence can narrow the relative gap; long warm runs amortize opening work (C57:657-677; contracts:688-699,1541-1542).
Unknown: The materiality threshold for the intended workflows and their actual cold/forced-open frequency are not specified; a maintainer wait/memory budget and a description of session reuse would settle that part without timing.
Unknown: Smallest uncommissioned follow-up for population and density: an authorized operator runs `lifetime_density.R` once per relevant existing native sealed store and compares aggregate counts/shares, with explicit denominators; no rebuild or import is needed.
Unknown: Smallest uncommissioned follow-up for exact control resemblance: add aggregate encoded-length and key-order summaries only if density leaves ambiguity, then choose a synthetic control with that shape; no private rows need be published.
Unknown: Smallest uncommissioned follow-up for lifetime's true opening share and current-build materiality: separately authorize one matched real-store cold-open component attribution with total, lifetime, membership and bars in the same window, recording peak memory; it has not been run here.
