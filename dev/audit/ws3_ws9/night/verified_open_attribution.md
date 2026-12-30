# Cold verified open: where the added time comes from

Reviewer's note (WS3/WS9, 2026-12-30). I accept the attribution: one commit
on the path changes the hash queries, and the profile puts the growth
there. Context the text below does not give: the base `be7c1d87` is the
comparator from before Cut 57's switch to snapshot rule 6 (the grandparent
of `e8287b3bd`), so this step compares the old rule with the new one by
design. Cut 57 already recorded the slowdown of this cell: 0.627 against
1.141 s, 508 ms paired, with a same-build difference of 17.8 ms, and
LDG-3425 closed by exception (`dev/bench/cut57/README.md` lines 485 to 513,
`ws113_optimization.md` lines 163 to 167; found by the independent check,
`vo_attribution_check_codex.md`). The corrected Cut 57 build never had a
full installed comparison. Cut 57's own record
(`dev/bench/cut57/README.md`, "Verification") gives the 800,000-fact cell
no limit ("large facts ... report separately"); its limits are on the two
tiny cells (5 ms noise, 10 ms loss) and on the default private cell, which
must save more time than the same-build noise, with a one-thread loss
reported for disposition. Cut 57's first installed comparison missed those
and the maintainer accepted the cut's disposition
(`ws113_optimization.md`, "Cut disposition"). So the growth seen here was already on record and the night's large cell
is report-only; a one-thread loss on the private cell still triggers a
disposition, and the tiny cells keep their limits. These observations
cannot establish that later changes added no further regression. The
times below are DBI wall times on a shared host: the other phases showed
little change relative to the block-query increase; no exclusive DuckDB
time and no scaling curve is claimed.

The added cost is in DuckDB's lifetime block-hash queries, introduced by Cut 57's native rule-6 switch, `e8287b3bd` (WS111, LDG-3420/3421), chiefly LDG-3421's wider hash projection. Connection opening, range planning and R bookkeeping do not explain the growth.
All numbers below are single-machine, untimed observations on a shared host, not timing claims or gate evidence. Seconds are medians of five independent fresh processes per build and mode; nested phase rows must not be added together.

| Phase | Base be7c1d87, format 134 | Integrated 5bec69a3e, format 137 | Source of difference; cut and ticket |
| --- | ---: | ---: | --- |
| Complete unwrapped verified open, Rprof on | 0.927 (range 0.892–0.948) | 1.551 (1.495–1.572) | Whole observation; attribution below |
| Store connection and format gate | 0.106 | 0.109 | Cut 70 adds settings pin/check, `1af33c904`, LDG-3459/3460; fixed work, not the large difference |
| Snapshot header and metadata | 0.020 | 0.020 | Native owner/payload checks replace JSON; Cut 57 LDG-3420/3423; WS113 `5359b7d38` (LDG-3425) trims live inventory and empty-owner setup |
| Complete hash recomputation | 0.769 | 1.452 | Rule 5 to rule 6; Cut 57 LDG-3421, `e8287b3bd` |
| Counts, key and clock/number validation query | 0.009 | 0.022 | Cut 57 LDG-3421 adds typed bad-time/bad-number aggregate results over the expanded projection |
| Range-boundary planning query | 0.036 | 0.035 | Same one lifetime boundary-plan query; no material observed growth |
| Two lifetime block queries together, DBI wall | 0.684 | 1.334 | Nine projected fields become 24; Cut 57 LDG-3420/3421, `e8287b3bd` |
| Catalogue and encoding-engine checks, combined phase medians | 0.021 | 0.019 | Cut 57 LDG-3421 expands fixed table/type coverage; not the large difference |

Read first: followed `ledgr_snapshot_open()` through held-store lookup, `ledgr_store_open()`, header reads, `ledgr_snapshot_ensure_verified()` and `ledgr_snapshot_hash()`, then catalogue/counts/sections, range planning, block SQL, instrument encoding and close.
The restricted endpoint diffs and history are saved as `E:/ledgr-tmp/night-prep/attrib/verified-path.diff` and `path-history.txt`; there is no changed ledgr `src` implementation on this path. Driver execution is in DuckDB.
Changes that add open work are the native evidence columns and fixed extra tables, typed validation aggregates, native metadata owner checks (all Cut 57), and session-setting protection (Cut 70). Removed JSON decoding and trimmed inventory are offsets, not additions.
Ticket ownership comes from `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`; Cut 70's LDG-3459/3460 entries were read at integrated commit `5bec69a3e`, since this checkout's ticket file predates them.

Profile method: five plain fresh processes per arm called the installed exported open once with `verify=TRUE`, without workload traces, under Rprof at 5 ms. Five separate fresh processes per arm used outside namespace wrappers around the top-level internal phases and DBI's `dbGetQuery`; no product file was edited and no copied execution sequence was used.
Thus 20 processes ran serially: ten plain/profiled opens and ten separately instrumented attribution opens. DuckDB was 2.0.1, debug off, default threads unchanged; no cache flush, power or affinity change. The two original public stores each contain 800,000 lifetime facts, two bars and one instrument.
The phase wrappers show `ledgr_r5_sections()` growing from 0.734 to 1.385 seconds, almost entirely its lifetime batches. DBI wall includes dispatch, binding, execution and fetching; it is a boundary observation, not an engine-only CPU measurement.
The growing queries are generated by `ledgr_r5_batched_section()` / `ledgr_r5_block_sql()`: `WITH numbered`, `row_number() OVER` the fact key, 10,000-row `GROUP BY block_no`, ordered `list(content)`, `create_sort_key`, and SHA-256. Full emitted SQL is in `base-queries-all.csv` and `integrated-queries-all.csv` under scratch.
Both builds issue two such queries, each over a bounded 400,000-row lifetime batch, yielding the same 80 logical blocks. Query count and fact count did not grow; the typed row passed into packing/hashing did.
The old row has seven common fields plus `civil_time_json` and `provenance_json`; the new row has the seven plus twelve civil-clock fields and five source/knowledge fields, including missing-value markers. Family and other empty-table changes are small here.
Rprof's median self samples total 0.300 versus 0.500 seconds; native `rapi_*` boundaries account for 0.270 versus 0.460, chiefly `rapi_bind` (query execution occurs inside that native call). Non-driver self samples are 0.020 versus 0.035 seconds; these are sampled observations, not complete R CPU totals.
Rprof does not account for all DuckDB worker time. The DBI wall growth of about 0.649 seconds in the block queries distinguishes the main cause from R code; neither reading the name `rapi_bind` as R binding overhead nor subtracting these samples from elapsed wall would be valid.

The history of `R/snapshot-hash-sql.R` and `R/snapshots-hash.R` between the endpoints has only `e8287b3bd`: it changes this projection and its queries. Later settings and metadata changes do not change these block queries. With one candidate cut remaining after reading and profiling, step 3 was unnecessary; no intermediate build was installed.
Required versus incidental: [Open and trust](../../../../inst/design/contracts.md#contract-snapshot-open-and-trust) requires a complete current-rule root recomputation for `verify=TRUE`; [identity and verification](../../../../inst/design/contracts.md#contract-snapshot-identity-and-verification) binds rule 6's full field/byte manifest. Covering the additional typed evidence is required, even when many fields are NULL; this particular SQL packing/aggregation cost is an implementation cost, not a required elapsed duration.
The growing work scales with fact rows and their encoded width, not pulses or the one instrument. Catalogue/engine and settings checks are fixed with respect to fact count; metadata work follows the metadata record. No empirical scaling curve was measured.
Not established: which DuckDB operator within packing/sorting/SHA-256 consumes the extra time, an exact cost per added column, effects on private inputs or other sizes, or any registered-night verdict. No intermediate ablation or exclusive timing window was run.
If optimized later, focus on lifetime block construction while preserving rule-6 bytes, bounded memory and every contracted refusal.
Runner, raw profiles, per-call phase/query records and summaries are under `E:/ledgr-tmp/night-prep/attrib/`; the committed verified-opening draft is unchanged and no commit was made.
