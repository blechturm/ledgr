# Draft Horizon entry: wide native snapshot verification
No existing entry directly fits this block-query cost. Propose a new entry;
H007, "Close the gap between the committed run and the ephemeral sweep",
is related public-call/connection context (`inst/design/horizon.md`:1722-1740).
Sources below resolve on `origin/integration/v0.3.0` at `a44bc0134dcf`.

Cut 57's 800k sparse lifetime control rose from .675 s / 475 MiB to
1.103 s / 707 MiB in key order. Equivalent populated evidence was almost
equal in time: 1.306 / 1.311 s, with peak 920 / 755 MiB. Sparse and
equivalently populated evidence are different comparisons, not one universal
regression (`dev/bench/cut57/README.md`:637-670).
The observed growth concentrates in DuckDB's ordered block construction
and encoding of wide native rows, rather than boundary planning; an exclusive
operator attribution remains open (`dev/audit/ws3_ws9/night/verified_open_attribution.md`:38-39,49-59,
on `origin/prep/ws9-verified-open` at `7d5d6514ea1b`).

Candidate investigation: number narrow keys and establish block membership
before retrieving wide payloads (`dev/bench/cut57/README.md`:674-677;
`inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md`:51-62).
Smaller matched native batches traded memory for time: 400k / 200k / 100k
gave 755 / 556 / 447 MiB and 1.311 / 1.536 / 1.873 s; keep the observed
trade-off visible (`dev/bench/cut57/README.md`:672-677).
Sharadar representativeness outcome (WS3/WS9, 2026-12-30, one rule-6
long-window store, counts only): 829 lifetime rows, 290,811 membership
rows, no trading-status rows; all twelve civil-time fields absent in
every row of both tables; two or three of the five provenance fields
filled. The real evidence has the sparse shape that shows the penalty but
not the size: Cut 57 measured a 54 ms loss on a 3.5 s real cold open.
Material only for stores with very many sparse lifetime or status facts
(`dev/audit/ws3_ws9/night/verified_open_representativeness.md`).

Any optimization must preserve exact rule-6 hash bytes and snapshot identity,
complete verification including missing-value semantics, deterministic order
and block boundaries, every corruption refusal and trust guarantee, bounded
memory, and qualification on representative real data. This implementation
is an investigation candidate; other approaches stay open and no release is committed.
