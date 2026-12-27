# Cut 57 · Native snapshot qualification

Role: record, baseline and installed qualification of LDG-3417 through LDG-3426.
Status: accepted with a [cut-specific timing exception](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition).
The opening sections describe the unchanged base. See [final scope](#final-scope) for build attribution.
Authority: [Tickets](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml) and [manifest](manifest.md).

## Execution

Export commit `be7c1d873846ff886f0a34719b5d038ce62e952c` with
`git -C <repo> archive` and install that archive into a new private library.
Windows x64, i9-12900K, R 4.6.1, DuckDB 2.0.1, qlcal 0.1.4, UTC,
debug off, no source loading. Rtools shell locale warnings at install.
Use absolute paths and fresh `Rscript --vanilla` processes. Keep the
base archive, library, genuine schema-134 files, v1 RDS and raw RDS
answers in private scratch through WS113. Never install a fixture reader
or submit a database. At the switch run the base harness from this
revision against the old install. Translate the declared inputs in a
separate candidate harness. Do not compare only matching digests.

```text
<spike>/check.R <matching companion packages> <closed W1>
<spike>/check.R gut
<bench>/v0_2_3_cut33_snapshot/worker-isolation.R <library> <workers.csv>
<here>/base.R <new-base-dir>
<here>/posting.R <new-posting-dir>
<here>/edges.R <new-edges-dir>
<here>/ties.R <new-ties-dir>
<here>/check.R <base-dir> <posting-dir> <workers.csv> <edges-dir> <ties-dir> [clock|source|credits|tie|extra|envelope]
<here>/links.R <new-cost-dir>
<here>/check-links.R <new-cost-dir>/links.csv
<here>/prior.R <closed earlier Cut 52 candidate W1>
<here>/repeat.R <base1> <base2> <posting1> <posting2>
<here>/shape.R <new-matched-inputs.rds>
<here>/oracle.R <new-temporary-file> --draft
<here>/oracle.R <reviewed-predictions> [--gut]
```

- [Prior probes](../../spikes/sealed_inputs/README.md) reproduced eight
  CSVs exactly including the companion tests and read-only inventory.
  Misassigning a link failed projection line 5 for the expected reason.
  No scope writes. Fixed Cut 56 candidate W1, 627,060,736 bytes,
  5,481,906 bars, rule 5 root
  `b66c3a9be3e3e97e43a8794df18161ce8fd676f3abf1591b03a6353f394c1596`.
  Both full hashes agreed (4.42 s each, four threads), bars 3.97 and
  3.83 s. Companion revision `d51ebe6332a66457d9a28cce145644a529313b6a`.
- [Base](base.R) and [postings](posting.R) ran twice in independent
  processes. After close review we reran both plus [edges](edges.R),
  [ties](ties.R) and worker isolation on the same installed base.
  The [diff](check.R) matched all 11 CSVs in full, excluding only process
  IDs after checking distinct workers. The separate repeat check also
  matched the original run. Each optional fault exited 1 with its specific
  mismatch. Clock, source and credits hit `clock`, `header` and both delta
  columns. Substituting tie1 IDs on tie2 hit `facts` despite equal cash
  and positions. Dropping the invalid raw value hit `invalid`. Replacing
  the bounded Date with old text hit `bounded`. Require those messages,
  never the final argument guard alone.
- On the same installed build with debug enabled before loading,
  `testthat::test_dir`, `package="ledgr", load_package="installed"`,
  on the archived tests passed 1,586 expectations across
  snapshot-identity-and-verification, snapshot-point-in-time-facts,
  snapshot-bar-validation, snapshot-off-session-bars, corporate-actions-and-valuation,
  valuation-and-terminal-outcomes, walk-forward-fold-lifecycle and
  fact-inspection-and-calendar-adapters. No skips or warnings. Includes
  independent rule 5 byte and root pins, clocks and refusal fixtures.
- Run the isolation witness outside the checkout with this library on
  R_LIBS. [One parent proof](evidence/workers.csv) for each of 1 and
  4 threads, two workers each, traps for store/driver opens and proofs
  silent, 24 worker DuckDB threads, OMP and OpenBLAS 1, identical outcomes.
  [Caller and sibling](evidence/threads.csv) stayed at 2 through seal,
  verified open and forced attached proof on a separate run store.
- Later replay of the earlier dated [shared checker record](../timing/records/cut52-helpers-1/ws90-final/attempt-2/session.csv)
  passed via `timing/check.R --protocol=<cut52-helpers-1> --record=<attempt-2>`.
  The unchanged protocol reader planned 264 slots for [the reference
  matrix](../timing/protocols/cut33-snapshot-1/matrix.csv). Neither result
  is a timing comparison. The new outputs use literal historical inputs,
  never creation time, today's date, elapsed time or a generated run ID
  as expected values. No claim of a next-day repeat of new probes.
  File rename tests remove the old locator before reopening.

## Controls to carry forward

In WS111 and installed verification require three independent envelope
checks. Plant same-ID decoys in split run-store and temporary tables.
Read the source owner despite the shadows. Relocate a closed file, remove
the original locator and require identical metadata and fingerprint.
Attach a copy beside the original, give each a distinguishable valid
envelope under the same ID, and check each resolves its own owner.

[Membership](evidence/sets.csv) agrees across equivalent shapes without
notes. Reversing different notes changes the header and hash. Neither
mixed order seals. Reversing conflicting duplicate AAA changes the fact
cited. Both seal attempts fail. Section 16 requires mixed success,
no inferred set note, and early conflicting-duplicate refusal.
[Cutoffs](evidence/cutoffs.csv) compare independently supplied IDs with
actual scoped evidence on four routes. Twelve future headers, eight for
the complete case and four for present AAA under partial membership.
No prefix loses the real header. Interval facts retain their derived ID.
CCC is false only under complete omission. [Calendar and corrections](evidence/records.csv)
pin the missing displayed knowledge despite 08:00 evidence, resolved
09:30 UTC, NYSE early close, explicit revision chain and quarantine.
[Versions](evidence/versions.csv) pin observed permissive cases, including
the missing-child error. Pin the v1 objects separately from a marker
mutation. These defects must disappear in WS111. During probe development
a path string failed as expected (use a verified handle), and a quarantine
request without declared sessions refused (retain that negative case).

[Action results](evidence/postings.csv) retain ordered source IDs, credits,
decision consequences and sweep terminal equity. One note alone exchanges
.01 then .12 for .12 then .01 at initial cash 1. Both clocks cross 1.13
only in the reverse case, selling both units on the next pulse. Nine
cases matched exact committed and reconstructed equity and cash and
the sweep terminal value. Include same-parent, late and joint acquisition
effects. In the successor test the reverse input against forward economics
including fills, never normalize the old decisions. Also exercise the
other economic tie terms and refusals from the manifest. Compare retained
ledger records and diagnostics by source on the same input.
[Prepared intervals](../../../R/availability-provider-prepared.R#L75)
and [historical intervals](../../../R/history-substrate.R#L899) break ties
on fact ID, but opposing overlaps [refuse](../../../R/availability-facts.R#L2572-L2584).
[Status](../../../R/history-substrate.R#L383-L391) chooses state by precedence
and agreement, sorting IDs for evidence. Remap references, preserve state.
No license to change economic results from re-keying alone.

## Link costs and comparison plan

[Actual-width probe](links.R) uses observed W1 widths 49, 36 and 36
bytes for build, policy and membership source. No private values.
[One pass](evidence/links.csv) on 50,000 rows, 4 threads. Shared
checkpoint grew 536,576 to 798,720 bytes. Distinct shrank 2,633,728 to
1,847,296. Two owners and distinct 1 KiB-plus notes shrank 8,925,184 to
7,352,320. Timings in seconds. Zero means below resolution. Construction
includes payload list creation on the old side. Read includes decoding
or joining 100 rows verified against original strings. Join alone counts
all matches. The hash column is a block-cost proxy, no rule 6 seal.
Real base create through seal on 1,000 corresponding rows took .41,
.44 and .52 seconds. Full matched seal costs belong to WS113. Observations
do not establish a performance improvement. Use the character links for
explicit ownership. Reject a compression-only dictionary.

Use the same host, High performance, affinity 0xFFFF, release debug off,
unchanged libraries and frozen private input as [Cut 56](../cut56/README.md).
Adopt the eleven cells and work in the linked Cut 33 matrix under a new
protocol, substituting separately sealed matched W1 and these releases.
Twelve alternating fresh pairs, matched A/A. Tiny cells each require
A/A median absolute difference at most 5 ms, paired median loss at most
10 ms. Default W1 must save more time than A/A noise with no higher median peak RSS.
Report positive one-thread loss for disposition. Four threads, dense,
large facts and warm cells report separately. One thread, three fresh
opens per growth point and order, 0.5/1/2/5M bars and 100/400/800k facts,
endpoint exponent at most 1.10 separately including planning.
Keep LDG-3425's construction and memory cells and [H1 revision 3](../../identity/native-boundary.md#h1-revision-3)
including all five limits, 252-session monthly momentum, 20/40, seed 1,
two workers. Match snapshot IDs or validate and remap them before comparing
keys. No timing gate retried or waived. Use no prior timing as a threshold.

## Pre-freeze review controls

[Earlier W1](prior.R) returned true for creation date before DB current
date. The pinned install recomputed the identical rule 5 root on the
Cut 52 file, read-only. This checks only common sealed projections, never
an old-store product reader. [Repeat](repeat.R) matched both v1 and input
RDS files, nine complete ledgers, direct and rebuilt curves, diagnostics,
retained sweep returns and trades, with numeric bits preserved. Validate
owner IDs and nonnegative timings before normalizing transient attributes.
[Explicit set declarations](shape.R) give the same base family with and
without the new fields. The old API ignores them. Use the actual declarations
for the switch, not the silently stripped answer.

[Additional probes](edges.R) record the actual [envelope readback](evidence/envelope.csv)
versus the native admission stand-in, including Latin-1, factor levels,
empty versus missing, nonfinite, nested and temporal values. The named
reserved count 999 on 3 bars survived seal without changing bar_count.
[Extras](evidence/extras.csv) retained values while stripping classes.
bit64 and hms are probe dependencies only. The first raw probe failed in
fixture construction. Repeating to exactly two elements reached ledgr
and recovered the second byte as integer 2 on both retained paths. The maintainer disposition
covers retained evidence separately from the optional envelope. Teach
in WS112 that an integer64 extra ignored on ordinary bars will refuse
when a row needs retaining. Convert it to decimal text before ingest.
The instrument conversion guide must include named metadata to explicit
typed fields or user-supplied verbatim source text. No automatic encoding.

[Additional posting cases](ties.R) and [observations](evidence/ties.csv)
show same-parent .12 first, .01 second and threshold sale. Under Section 15
expect .01 then .12 and a hold, also in the carried pair crossing a
walk-forward handover. Refusal reports both parents BBB, AAA, expected
AAA, BBB going forward. Missing amount posts nothing for that fact.
The signed-zero case must reverse +0 then -0. Generate signs at runtime
with division by infinity, because the initial literal pair was pooled
by R. The two tied pairs carry different IDs but both post .01 twice.
Replay and retained sweep curves matched for every completed variant.

## Hand framing checks

The first 37 [predictions](evidence/predictions.txt) were frozen after
the [Type 2 disposition](../../../inst/design/ledgr_v0_2_3_spec_packet/ws110_design_review.md).
The three additions passed [focused review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws110_close_review.md). Run oracle.R on
that file. The draft writer refuses to overwrite an existing file.
All 40 values reproduced. The gut changed the NULL pin and failed at
`null`. In a scratch copy of oracle.R, replacing `status_id("a")` with
`status_id("b")` left the pins intact and failed only at `trading_status`.

Bar A at second -1 starts row 01, text 01 42 00, second
01 7fffffffffffffff. Add five present double words bff0000000000000,
c000000000000000, bfe0000000000000, bff0000000000000 and 8000000000000000,
each preceded by 01. Negative zero on volume alone gives mask 01 90.
Wrap the row in 01 and 00 and prefix `LEDGR-R5-BLOCK:snapshot_bars:0:1:`.
The block starts 7b1b484d, section faad9c50 as independently pinned.

Lifetime in scope instrument uses staged midnight then resolved +3600.
The generated ID prefix is fact_ plus 32 hex characters starting e635e9ba.
Its resolved row in grouped hex, each byte of text incremented before the
terminator, is

```text
01
01 6762647560 66373436663a63623638363939366336336535326234653939673a3438373934 00
01 42 00
01 8000000000000e10 02 01 7fffffffffffffff
01 6c6f70786f606264756a7766 00 02
01 8000000000000000 01 59 00 01 565544 00 01 59 00
02 02 02 02 02 02 02 02
01 74 00 01 66776a65666f646665 00 02 01 6f 00 02
```

No double mask. Prefix `LEDGR-R6-BLOCK:snapshot_lifetime:0:1:` and
the same list framing, then `LEDGR-R6-SECTION:snapshot_lifetime:1:1:`
and the ASCII block digest to obtain section 305b2070. The negative
recipient zero pin checks only the second mask position, never admission.
An independent scratch calculation using Python struct and hashlib
also matched the two hand rows for the bar and set header and the three
populated root variants. No Python dependency in the oracle.

The three additional predictions are standalone wire examples. They do
not populate the empty sets or change any earlier root. Separate scratch
Python calculations built each row directly from the manifest using
big-endian biased integers, incremented UTF-8 bytes and SHA-256. All
bytes agreed with the independent R draft before appending the rows.

- Membership (121 bytes) uses A, U, set one. Hash the staged row without
  ID under ASSERTION and scope membership/U at second 0, with civil day 0
  and three absent resolution fields. The ID starts `fact_06776a2c`.
  Encode the open at +3600, absent end, knowledge at -1, true, day 0,
  X, UTC, X, eight NULLs and provenance s, evidenced, NULL, m, x.
- Trading status (161 bytes) maps feed/b and feed/a under SUPPLIED for
  trading_status to `fact_e642719b…` and `fact_22d1d93e…`. After the
  first ID come A, second 0, NULL, second 1, active, feed, precedence
  `01 80000002`, r2 and the second ID. Twelve absent civil fields precede
  evidenced, NULL, revision, y. There is only one source field.
- Session override (61 bytes) uses X, day 0, open, wall strings 09:30:00
  and 13:00:00, knowledge at -1, s, early, z. No double mask on any row.

## WS111 candidate checks

Run in fresh Windows R 4.6.1 sessions with the candidate first on R_LIBS,
DuckDB 2.0.1 and qlcal available. Use the original base directory from
base.R, the exact RDS from shape.R and an empty scratch output directory.
Arguments are absolute. No provider data is needed.

```text
Rscript --vanilla <here>/candidate.R <here>/evidence/predictions.txt
Rscript --vanilla <here>/candidate-archive.R <base-output> <shapes.rds>
Rscript --vanilla <here>/candidate-orders.R <repo> <empty-directory>
```

All 35 full values and five public ID prefixes match. The full digest
of a shortened ID is not a public field. Schema 134 and saved v1 families
and bundles refused. The copied old file was byte-identical after refusal.
Both forms of the frozen membership declaration and reversed rows agree.
The empty set still owns its note. Absent set text remains missing.

Nine posting and seven tie cases ran. The switch reuses the base cases
with the removed nested note represented by its version text. The new
expected order follows the [decision](../../../inst/design/ledgr_v0_2_3_spec_packet/cut57_design.md#3-economic-order).
In the threshold case the first changed credit was 0.01 instead of 0.12.
The resulting cash was 0x1.2147ae147ae14p+0 instead of
0x1.2147ae147ae15p+0. The comparison to 1.13 now holds both positions
(value 20) instead of liquidating. The carried credits follow the same
order. Cash refusal reports AAA then BBB. Negative zero precedes positive
zero. Both clocks, scalar replay and sweep agree within the candidate.
The unmodified controls remain the cross-version reference.

## WS112 handoffs

Use Rscript --vanilla with an installed candidate. For [no-codec.R](no-codec.R)
set both R_LIBS and R_LIBS_USER to a fresh library containing ledgr and
only its recursive Depends, Imports and LinkingTo packages, with no site
library. The namespace and live DuckDB catalogue passed, including a real
seal and verified reopen (46 tables, 737 columns, no yyjsonr available).
A source scan of R, src, NAMESPACE and DESCRIPTION found only refusal
names and their documentation. Installed debug-on identity, native
evidence, catalogue, provenance, strategy and codebase topics passed.
The first source-loaded pass refused the two-worker test for mismatched
code. Repeating with one fixed installation on both sides passed.

Run [companions.R](companions.R) with the parent directory of the three
companion sources at d51ebe6332a66457d9a28cce145644a529313b6a and the
matching Sharadar package installed. All adaptations exist only in the
test environments. No source patches, network, provider data or changed
pins. The synthetic fixture supplies its own ACTIONTYPES pin. The build
produced three scoped dictionaries. The alternate membership boundary
matched UTC before removal. Lifetime and NYSE calendar clocks passed.
The typed dividend audit read the family and row clocks, reasons, amounts,
vintages and tiers for eight actions including five refusals. Two universe
IDs matched. FMP preserved four text fields and three flat equity rows.

**External release prerequisite.** The Sharadar owner must update both
translators, build and dividend projection, and replace the dividend-build
audit's parsing with typed reads. The FMP owner must project the four
instrument fields directly. Refresh and coordinate compatible versions
before using these paths with schema 135. Universe needs no writer change.
The synthetic handoff cannot certify the deployed companions or replace
the private refresh.

## WS113 installed qualification

Base `be7c1d873846ff886f0a34719b5d038ce62e952c` and candidate
`e9b46a706d289c61f5067b06dd21232bb70d761f`. The later harness,
documentation and regression test updates leave both installed products
unchanged. No old reader, new engine or migration.

- Installed Windows R 4.6.1 and Ubuntu 24.04 R 4.6.0 with DuckDB
  2.0.0 and 2.0.1. On all four, [candidate.R](candidate.R) matched
  35 full pins and five shortened IDs. Both snapshot identity/verification
  and native evidence topics passed. Windows current also repeated the
  archived-input and ordering checks above.
- [Caller and sibling](thread-check.R) matched [all five readings](evidence/threads.csv)
  exactly across seal, cold verification and split proof. The first
  comparison inferred integer CSV types for double settings. Read numeric
  explicitly, then required exact frame equality. No store thread change
  in open or verifier. R/snapshot-native.R sets one thread when creating
  the separate, private admission connection. The installed
  [worker control](../v0_2_3_cut33_snapshot/worker-isolation.R)
  passed with [one and four parent threads](evidence/workers-135.csv).
  One cold proof, two distinct workers per case. Driver/open and verification
  traps silent, worker DuckDB 24, OMP and BLAS 1, same outcomes.
- Run [workflows.R](workflows.R) on each arm with repository and common
  scratch directory arguments, baseline first. The fixed sweep, promotion,
  repeat and two-fold walk matched including ledger, fills, diagnostic
  decisions, curves and completion. Validate IDs before excluding generated
  coordinates. Repeat within each version, reconstruct, move without
  original, reopen and explain. No root change on experiment writes.
- [Compare the two posting directories](compare-orders.R) from posting.R
  and candidate-orders.R by action terms. Seven identical cases and two
  explained changes. Both clocks first differ at event three of reverse.
  Old .12 then .01 at cash 1 crosses 1.13, selling both units next pulse.
  New .01 then .12 does not. New reverse equals both forward controls,
  including diagnostics, replay and fixed sweep economics.
- W1 at research revision `d51ebe6332a66457d9a28cce145644a529313b6a`.
  Same canonical build, independently sealed. The private candidate build
  uses the typed companion projections, including a typed dividend audit.
  [Matched inputs](matched.R) checks the source witness and maps 57,593
  dividend keys to both stores from the provider key, comparing 20 fields
  exactly. Run on the old installation with the private scratch root
  followed by the directory containing oracle.R.
  Then run [matched-events.R](matched-events.R) on each arm in turn
  (`<root> base` then `<root> candidate`) after separate unmeasured H1
  runs. Of 9,974 events, 1,128 credits and 48 terminal references mapped
  by action key or lifetime terms. Only 129 credits at 62 clocks moved,
  starting at event 899. Each sequence agrees with its declared key.
  Replaying each addition changed 70 intermediate cash balances. Every
  observed balance and equity point matched exactly including reconstruction.
  All other event fields matched under that permutation. Identical completion,
  diagnostic tables, 8,798 fills and 7,213 equity rows. No private records
  or working stores in this repository.

### Package checks

The initial installed debug run and both preliminary Windows checks
identified the same five failures in three test topics. A build skipping
guide generation also had two missing-document warnings. The snapshot
metadata owner now exists before execution. Compare the exact existing
owner before and after refused run or sweep, and distinguish that owner
from the three expected configuration owners on restart. The split-store
shadow fixture names the typed lifetime fields explicitly. Keep the
challenging data and refusal checks. Each changed topic passed separately.
No test exclusion or product change. `tools/debug-comparison.R` matched
12 workloads and 63 outputs. Rebuilt eight changed GFM guides and checked
the ninth unchanged. Corrected two obsolete pkgdown entries and included
`ledgr_strategy_result`. After the initial render failure, running the
article pass and then `dev/build-site.R` in a clean source copy with its
temporary directory on the same drive succeeded. No site output tracked.

The tested archive was built from the candidate plus exactly the three
test topics, eight rendered guides and site index in `882a5922`. All
12 input files matched the build copy byte for byte. Archive SHA-256
`1ecabe630a4ee9497571a020e73cbe27fff9696ffa4c6b1a6a015192a92844c2`.
Full `R CMD build`, then `R CMD check --no-manual --no-build-vignettes`
on that archive, debug on, Suggests required, examples and vignette
code included. Windows R 4.6.1 and Ubuntu R 4.6.0 both returned OK,
15,310 and 15,305 assertions respectively, zero failures, warnings or
skips. This is cut qualification. Repeat the final release rehearsals.

### H1 revision 3

[Recorded peaks](evidence/h1.csv), private registration
`1c0331fd86ee8d05e54132ad57d493a8b904923c52aa1333f4989edf2ebcffad`.
Same qualified observer, with separate root pins, common canonical source
and the action witness above. All 12 processes valid, no other R seen.
Disk replay matched, no measurement retry. Median bytes, each limit 1.10.

| Peak | Base | Candidate | Ratio |
| --- | ---: | ---: | ---: |
| Run parent working set | 1477476352 | 1329143808 | 0.900 |
| Run parent private | 1774284800 | 1792626688 | 1.010 |
| Sweep parent working set | 2559123456 | 2477662208 | 0.968 |
| Sweep parent private | 2586488832 | 2658963456 | 1.028 |
| Sweep job commit | 4465758208 | 4389879808 | 0.983 |

Median run and sweep seconds 12.58 → 12.23 and 15.95 → 15.48.
Sampled summed sweep working set 3,865,362,432 → 3,988,299,776 bytes
can double-count shared pages or miss peaks. Staged bytes 494,801,640
→ 499,764,776 are 11.08% → 11.38% of median job commitment. Both
exceed the 10% referral line. Keep worker transport in WS9b.

Separate dispatch seconds for sequential, staged and unstaged were
17.47 / 15.09 / 14.69 and 16.91 / 15.16 / 15.08. All three routes
agreed exactly within each build. Trace, point and history reads
returned 204,405 / 1 / 228 rows in 0.632 / 1.074 / 1.036 seconds and
0.650 / 1.007 / 0.979 seconds. Sampled working-set peaks 466.7 /
490.2 / 572.1 and 492.8 / 468.2 / 545.6 MiB. Individual observations.

The original cross-build check stopped on the reproduction-key digest
after mapping the snapshot. Its assumption of unchanged engine code was
wrong. On both installed arms, save the two keys before hashing on an
untimed sequential sweep. [Check against every original digest](dispatch-keys.R)
before comparing the remaining key fields. The only other difference
was the independently pinned feature engine version. Comparing the named
code bound by R/features-engine.R identified exactly three changed helpers,
`ledgr_availability_read_table`, `ledgr_availability_provider_data` and
`ledgr_bar_native_sessions`. Both candidate IDs, seeds, strategies, feature
unions, trades and final equity matched. Preserve the failed comparison
and its evidence. No change to a timing or resource threshold.

### Growth and construction

[Raw one-thread observations](evidence/growth.csv) and
[endpoint exponents](evidence/growth-exponents.csv). Three fresh opens
per size per arm. All three series pass 1.10. Candidate date major
0.896, instrument major 0.846, facts 0.758. All eleven candidate
medians were slower, including the 800k fact case by 759 ms.
Each pair below gives base / candidate. No temporary bytes observed at
disconnect, which does not rule out earlier spill.

| Series | Rows | Wall seconds | Planner ms | Peak working set MiB |
| --- | ---: | ---: | ---: | ---: |
| Instrument | 500k | .435 / .465 | 11 / 10 | 380 / 382 |
| Instrument | 1M | .742 / .784 | 16 / 15 | 383 / 385 |
| Instrument | 2M | 1.369 / 1.420 | 28 / 25 | 390 / 392 |
| Instrument | 5M | 3.257 / 3.261 | 62 / 56 | 394 / 396 |
| Date | 500k | .474 / .536 | 8 / 9 | 378 / 381 |
| Date | 1M | .864 / .902 | 14 / 13 | 379 / 381 |
| Date | 2M | 1.637 / 1.661 | 22 / 21 | 380 / 384 |
| Date | 5M | 4.187 / 4.220 | 49 / 49 | 389 / 391 |
| Lifetime | 100k | .192 / .336 | 0 / 0 | 236 / 321 |
| Lifetime | 400k | .443 / .856 | 0 / 0 | 447 / 685 |
| Lifetime | 800k | .866 / 1.625 | 90 / 92 | 450 / 692 |

[Construction observations](evidence/costs.csv) from [costs.R](costs.R)
with case, fresh directory and row count arguments. One isolated process
per cell under the registered plan, affinity and release settings. Three
50k status fixtures vary source cardinality or 1 KiB notes. Mixed uses
4,000 instruments, revisions, later knowledge, full and empty sets,
4,000 actions, 4,000 invalid and 4,000 off-session rows. Create includes
checkpoint and close. Move without original, verify, then read metadata
or the mixed quarantine and compare the first 100 source records by SQL
join or old payload decode. First calls include setup.

Construction plus create seconds fell from 31.67 to 13.53 shared, 42.93
to 13.94 distinct, 44.60 to 14.50 long and 6.78 to 1.91 mixed. All
four process peaks were lower. Checkpoint bytes rose 9% shared, 27%
distinct and 72% mixed, falling 1% long. Do not extrapolate dictionary
compression to full files. Moved verification took .217 → .282 seconds
shared, .217 → .266 distinct, .271 → .351 long and .328 → .244 mixed.
Moved read seconds rose .068 → .175 shared,
.040 → .059 distinct, .039 → .075 long and .045 → .204 mixed. Narrow
source reads took 31 → 42, 32 → 50, 38 → 83 and 84 → 32 ms respectively.

Separate W1 build observation under concurrent verification, outside
the gate. 225.15 → 67.80 seconds adapter through seal, 2,522.7 → 2,226.5
MiB R heap, 5,138.2 → 5,116.6 MiB OS peak working set and 627,322,880 →
624,177,152 checkpoint bytes. No speed claim from this sample.

### Installed snapshot comparison

**Attempt 1, missed.** Registered [protocol](../timing/protocols/cut57-snapshot/protocol.md)
at `fdc084ef`. [A/A](../timing/records/cut57-snapshot/calibration/attempt-1/session.csv)
and [installed](../timing/records/cut57-snapshot/installed/attempt-1/session.csv)
each completed all 264 slots. No foreign R reported. No retry. Each
[observation](evidence/installed-observations.csv) and [control](evidence/calibration-observations.csv)
records the effective thread count and peak bytes. To replay, split
each CSV by slot into `<slot>.csv` with header, and pass its directory
and corresponding attempt to [check-pairs.R](check-pairs.R) per usage.
Both records pass the shared validity checks. Both snapshot checks exit
nonzero. No saving on default W1. One-thread loss referred. Both tiny
comparisons are inconclusive under the 5 ms noise rule. Observed losses
also exceeded 10 ms, with 10 of 12 bars and all 12 fact pairs slower.
[Cut 33](../v0_2_3_cut33_snapshot/evidence/README.md) achieved 2.663 and
2.321 ms noise on its second attempt. Its 14.534 ms tiny-bars exception
was specific to `41e0dccf`. It cannot cover this additional loss. The maintainer kept WS113 open for
[focused optimization](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md).
No waiver or retry.

| Work | Base / candidate median seconds | Paired change ms | A/A noise ms | Median peak MiB |
| --- | ---: | ---: | ---: | ---: |
| Tiny bars | .117 / .159 | +45.1 | 24.3 | 154 / 161 |
| Tiny facts | .113 / .177 | +64.5 | 11.3 | 155 / 163 |
| W1 default | 3.465 / 3.527 | +54.0 | 15.6 | 1215 / 1182 |
| W1 one | 5.865 / 5.922 | +56.8 | 24.1 | 1116 / 1082 |
| W1 four | 3.712 / 3.778 | +52.7 | 31.1 | 1122 / 1125 |
| Dense | .141 / .192 | +45.6 | 9.5 | 211 / 212 |
| 800k lifetime | .627 / 1.141 | +508.2 | 17.8 | 378 / 570 |
| Warm dense run | 1.483 / 1.473 | −10.8 | 44.7 | 345 / 365 |
| Warm dense sweep | 2.156 / 2.157 | +16.9 | 18.2 | 307 / 313 |
| Warm W1 run | 7.928 / 7.872 | −44.4 | 72.1 | 1366 / 1410 |
| Warm W1 sweep | 8.200 / 8.012 | −187.3 | 93.7 | 1247 / 1212 |

**Attribution.** Two separate diagnostics after the comparison, no
repeated cold gate. Both take the input CSV and an output path per arm.

- [Held connection](inspect-cost.R), [nested clocks](evidence/inspect-cost.csv).
  First tiny header and metadata inspection took 20 → 49 ms, including
  25.5 ms to read the new parameter owner. First hash took 35 → 70 ms.
  Counts rose 5 → 17 ms and opening the private admission connection
  took 16.8 ms. Times include tracing. Do not sum nested clocks. Look
  first at typed metadata reads, SQL validation setup and the instrument
  path that opens another instance. Keep the tamper and isolation checks.
  Two requested exit traces, ledgr_instrument_section and ledgr_native_query,
  emitted no rows. Both helpers set their own exit handlers. Only the
  connection component was observed there. No total for either helper.
- [One physical batch](attribution.R), [four observations per projection](evidence/attribution.csv).
  Same 400k lifetime rows, production block query, one thread. Median
  cost projecting the seven shared fields was .263 / .258 seconds.
  Full rows took .327 / .670 seconds. The 24-field typed layout carries
  nullable civil and evidence fields even here, where the old nine-field
  layout carries two empty objects. The new fixture also records a
  source and knowledge value, which biases this cost comparison against
  the new layout. Neither peak nor time is an equal-information estimate
  for a populated feed. The scaling result still applies to each fixture. Widening the row passed to the
  ordered list and sort-key encoder explains much of the loss. Planning
  alone does not. This isolates a cost, without certifying a different
  byte grammar or weakening verification.

- **W1 inference.** Losses are similar for tiny bars, dense and W1 at
  all three thread counts. Much of the loss looks fixed. Recovering
  45 ms would leave about 9 ms loss at default. Beating this window's
  noise would require more than 69.55 ms improvement. Profile W1 and
  avoid assuming the metadata change alone could clear the gate.
- [Inspect mixed stores](mixed-cost.R) with the moved database path
  and a fresh output prefix. The [old](evidence/mixed-base-storage.csv)
  8,000 descriptions now have [64,000 typed children](evidence/mixed-candidate-storage.csv).
  [Four held calls](evidence/mixed-candidate-read.csv) spent 44–72 ms
  reading metadata and 80–113 ms fetching, ordering and validating
  observation evidence before public list assembly. These are separate
  observations. Field expansion adds work, but the per-table block counts
  do not fully explain the 7.6 MB file growth. They exclude indexes and
  cannot allocate shared blocks uniquely. The optimization plan retains
  this unresolved cost.

### Optimization review

Across the seven shapes, snapshot-native.R builds columns in bulk and
writes bounded block hashes by index. Source references use matches and
scoped SQL joins. Civil fields and numeric checks use typed columns.
There is no per-row JSON. Metadata and count work on open remains a
measured setup cost. Observation checks group columns and keys in one pass. Hash vectors are local, with no scalar mutation
through an environment. Bounded fetch loops retain the memory cap.
Only the public original-record reader assembles requested lists.
Dev-only old-format comparisons run on the separate baseline install.
No fold branch or product code added in the initial WS113 qualification.

## WS113 focused diagnostics

The maintainer authorized a setup correction and separate component
profiles. See the [scope and review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md).
No release timing, growth or H1 retry. Keep the original misses. These
are single-process observations per cell on Windows R 4.6.1 and DuckDB
2.0.1. Host activity, first use, allocation and cache state can move
them. No paired inference, no exclusions and no prediction of a pass.

### Setup on held connections

[Component runner](profile-open.R) and [all observations](evidence/focus-components.csv).
Use a fresh Rscript with the retained inputs CSV, fixture, threads
(`default` or `1`) and output CSV. Repeat separately with installed base
`be7c1d87`, initial `e9b46a70` and the setup patch on `f8afea4a`.
Each reads its own immutable file on a held connection, checks the root
on every iteration and times installed components through process-local
wrappers. The focused run also checks the report against the handle
metadata. Six calls for each tiny fixture and four for each large one.
Nested timings include children. The table shows first calls in ms at
default threads, initial rule 6 → focused rule 6.

| Fixture | Handle record | Of which metadata | Instrument section | Of which private connection before |
| --- | ---: | ---: | ---: | ---: |
| Tiny bars | 67.9 → 24.2 | 33.2 → 9.3 | 32.1 → 10.9 | 22.1 |
| Tiny facts | 99.9 → 23.3 | 54.2 → 10.5 | 27.0 → 11.5 | 19.1 |
| Sharadar | 61.3 → 27.2 | 33.4 → 12.5 | 39.5 → 9.4 | 26.0 |
| Large facts | 114.7 → 28.0 | 60.7 → 13.6 | 32.1 → 10.2 | 21.0 |

The private connection was absent on all four focused inputs. These
cases have empty user notes. Populated notes retain the general reader.
The header and decoder changed together. There is no separate build
estimating their individual effects. The first call is not a steady
state estimate. For example, on one thread the first tiny-facts record
fell only 50.1 → 41.3 ms, with six-call medians 46.2 → 18.3 ms.
Default tiny bars still spent a median 13.7 ms in validation and counts
versus 5.8 on rule 5. Nothing here resolves the original A/A noise.

### Sharadar

[Isolation runner](profile-sharadar.R) takes the same inputs CSV, thread
setting and output CSV under base then focus. [Four observations per component](evidence/focus-sharadar.csv).
Reverse component order on alternate calls. Compare each isolated small
section digest with the installed fused result. Only the bar section
exceeds 400k rows. Its batch clock includes planning. Isolated SQL calls
include their own overhead and cannot be summed to infer a fused clock.

- The focused 5,481,906-bar section took a median 4,043 ms default and
  5,760 ms single-threaded, including 31 and 117 ms planning. The old
  report's bar grouping alone took 6.6 and 15.7 ms on the focused store.
- The full count and validation query took 34.8 and 180.9 ms versus
  11.8 and 12.3 on base. Isolating bars, counting alone took 4.5 and
  9.1 ms. Including both time and numeric checks took 17.0 and 131.1 ms.
  Numeric checks alone with count took 13.7 and 114.2 ms. Rule 5 checked
  values inside encoding. The difference in counts alone overstates
  the net penalty of moving those checks.
- Membership (290,811 rows) was the largest isolated evidence cost,
  336 / 1,019 ms versus 319 / 880 on base. Actions (57,593 rows) took
  213 / 352 versus 193 / 391. Directly compare moving bar checks into
  ordered encoding next, preserving timestamp/number refusals and their
  precedence. Measure membership independently before changing it.

### Lifetime width

[Width runner](profile-width.R), [all timings and digests](evidence/focus-width.csv)
and [physical plans](evidence/focus-plans.csv). Use one fresh process per
schema, shape, physical order, batch and row count in the CSV. Arguments
are shape, order, batch, n and output prefix. Three calls to the installed
batched section helper, one thread, in-memory synthetic inputs. Peak is
the Windows process high-water mark including construction through the
third call, before EXPLAIN ANALYZE. The plan covers the first range.
The single-block control also uses the batched helper to isolate width.
All 69 digests agree within each schema, shape and row count across
orders and batch sizes. No cross-version digest equality is expected.

Repeat constant timestamps with distinct IDs to isolate width. This is
a projection control, not a sealable lifetime history. Sparse has no
civil or provenance values. Matched carries three civil dates, source
and knowledge in both formats using the old helpers for base. Wide
fills the remaining native slots as a stress case with no base claim.
Medians in seconds and process peak in MiB for 800k rows, 400k batches.

| Shape and order | Base seconds / MiB | Focus seconds / MiB |
| --- | ---: | ---: |
| Sparse, key | 0.675 / 475 | 1.103 / 707 |
| Sparse, interleaved | 0.730 / 475 | 1.267 / 708 |
| Matched, key | 1.306 / 920 | 1.311 / 755 |
| Matched, interleaved | 1.398 / 924 | 1.381 / 750 |
| Wide, key | — | 1.791 / 966 |
| Wide, interleaved | — | 1.862 / 964 |

The original retained large-fact section still costs 1,193 versus
692 ms default and 1,941 versus 997 ms on one thread (focused versus
base medians). Its payloads differ. Equal sparse projections confirm
a substantial width cost. With populated evidence the gap largely
disappeared in these controls. The matched key-order window produced
127.3 versus 48.9 MiB of intermediate data. Operator bytes are not peak
memory. The ordered aggregate and final encoding also matter.

For matched native key order, 400k → 200k → 100k reduced peak
755 → 556 → 447 MiB and increased time 1.311 → 1.536 → 1.873 s.
Every tested 100k case was slower. Keep the 400k default. Next probe
numbering only keys before fetching the wide payload, with exact block
comparisons and both physical orders. Do not elide nulls, change the
grammar or alter a gate on these observations.

### Second calibration

The [decision](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#attempt-2-authorization)
registered at `099ff42a` retained both original attempts. The second
[baseline calibration](../timing/records/cut57-snapshot/calibration/attempt-2/session.csv)
ran `be7c1d87` on both arms. All 264 slots completed in 42 min 8 s.
Shared validation passed. No foreign R reported. Replay the
[observations](evidence/calibration-2-observations.csv) by splitting by
slot as for [attempt 1](#installed-snapshot-comparison) and running
`check-pairs.R` with the calibration record and observation directory.

| Work | Median absolute paired difference | Pairs above 5 ms | Limit | Result |
| --- | ---: | ---: | ---: | --- |
| Tiny bars | 13.217 ms | 10/12 | 5 ms | MISS |
| Tiny facts | 26.845 ms | 9/12 | 5 ms | MISS |

The cut checker exited 1. Both misses span most pairs. The conditional
installed comparison did not run. No new candidate timing or waiver.

## Final scope

The maintainer accepted the [cut disposition](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition)
after the [tiny exercise](../../spikes/tiny_open/README.md). Retain
`e9b46a70` as measured for installed W1, growth, construction, economics
and H1. The setup correction at `5359b7d3` changed metadata selection
and single-block connection use. Its only subsequent comparative open
measurements are the focused tiny diagnostics. No full timing or memory
retry. Release-wide comparisons and the external [adapter handoff](#ws112-handoffs)
remain separate.

Repeated on the corrected Windows install with debug on, DuckDB 2.0.1:
[candidate.R](candidate.R) matched all 35 full predictions and five
prefixes. [thread-check.R](thread-check.R) matched all five caller and
sibling readings. The [worker witness](../v0_2_3_cut33_snapshot/worker-isolation.R)
again recorded [one proof and two distinct workers per case](evidence/workers-setup.csv),
worker settings 24/1/1 and zero worker proofs. [workflows.R](workflows.R)
against a fresh baseline run matched promotion, repeat, walk-forward,
replay and moved reads. See [setup review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#setup-review)
for cross-platform pins, topic coverage and debug parity.

The release-branch merge `5abc47e6` adds planning only. The Windows build
of that tree produced archive SHA-256
`175cba9d813a54b391f2dd4af7d250b5a6a67d1370f3d811f982b98310b14c52`.
On Ubuntu 24.04 with R 4.6.0 the archive install matched all 35 pins,
five ID prefixes and five caller/sibling observations under both DuckDB
2.0.0 and 2.0.1. The minimum-version identity/verification, native
evidence and open/trust topics also passed. The Windows floor and
debug comparison above use the identical corrected package sources.

Final `R CMD build` rendered the guides. Both systems checked the same
archive with `R CMD check --no-manual --no-build-vignettes`, debug on,
Suggests required, examples and vignette code included. Both returned
OK. Windows R 4.6.1 passed 15,342 assertions and Ubuntu R 4.6.0 passed
15,337, with zero failures, warnings or skips. The full governance report
against `5abc47e6` had the same 2,089 advisory findings after ignoring
line offsets. No new or removed finding. All ten tickets have evidence
aligned with their acceptance items. The [independent review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_close_review.md)
passed after the documentation corrections. The close edits affect
only excluded development evidence and design files.
