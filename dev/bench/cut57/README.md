# Cut 57 · Installed base and predicted native bytes

Role: record, qualification of LDG-3417 and LDG-3418
Status: accepted. All product behavior here is the unchanged base.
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
