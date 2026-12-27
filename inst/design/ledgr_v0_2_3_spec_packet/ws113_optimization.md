# WS113 · Cold snapshot verification

Role: record, focused optimization and component diagnostics.
Status: accepted. See the [cut disposition](#cut-disposition) for the limits of the evidence.
Authority: [LDG-3425 and LDG-3426](tickets.yml), [snapshot gates](../contracts.md#contract-verification-terminal-and-snapshot-gates).

Initially the maintainer authorized the metadata and connection changes in items
1–2 and separate profiling of Sharadar and large facts in items 3–4.
[Component evidence](../../../dev/bench/cut57/README.md#ws113-focused-diagnostics)
is descriptive. No timing gate retry, waiver or push.
Keep [both original windows](../../../dev/bench/cut57/README.md#installed-snapshot-comparison),
including the noisy A/A, and [all eleven slower one-thread growth points](../../../dev/bench/cut57/README.md#growth-and-construction).
Passing the exponent proves scaling only. WS9b retains transport.

## Original investigation plan

Use the same installed inputs for component probes outside the timing
runner. Compare one change at a time with the current rule 6 implementation.
A component result cannot substitute for an installed gate.

1. **Remove redundant setup from open.** R/snapshots-list.R:222–239
   asks for a full information report to obtain status and metadata.
   Measure a narrow header read sharing the existing metadata decoder.
   Avoid scanning counts, ranges and off-session rows the handle never
   returns. R/parameter-read.R:145 onward registers keys and issues
   multiple queries even for one snapshot owner. Profile that path first.
   Try one bound request and grouped ownership checks for the common
   empty user record. Require the exact root, descriptor, fingerprint,
   shape and absence of unexpected children in the selected store.
   Keep the general reader for populated notes and the same classed
   refusals for malformed evidence. No cached trust across connections.
2. **Remove avoidable first-use and query costs.** The private engine
   in R/snapshot-native.R:64–105 protects the open streaming cursor.
   For a single bounded block, finish and clear the fetch before encoding.
   Test whether the same connection can safely do that work, including
   read-only and attached cases. Preserve rounding, query qualification,
   cleanup on error and caller settings. Keep the bounded streaming path
   for larger sets. Profile R/snapshot-hash-sql.R:238–288 for repeated
   count and validation work. Share scans only where they check the same
   rows and retain all failure conditions.
3. **Profile W1 separately.** If the common setup correction recovers
   45 ms, default W1 still loses about 9 ms. To beat this A/A noise,
   it needs more than 69.55 ms improvement from this candidate. This
   estimates the size of the problem. A fresh gate uses its own noise.
   Measure the bar count in R/snapshots-info.R:134–139 on W1
   separately. Skipping that report query could matter more at scale.
   Split planning, catalogue, evidence and bar hashing on a held
   connection. Look for redundant scans and wide intermediate data.
   Also isolate the mixed fixture's physical index and allocation costs
   and the ordered evidence read. Preserve the selected original fields.
4. **Isolate width from scale.** At 800k lifetime rows, planning costs
   only 2 ms more, while a single 400k batch costs about 343 ms more
   to encode. The fixture favors the old layout with empty evidence,
   as discussed in the [width comparison](../../../dev/bench/cut57/README.md#installed-snapshot-comparison).
   Include matched populated evidence. Try ordering narrow keys before materializing typed
   payloads or smaller physical batches aligned to whole 10k blocks.
   Check sparse and fully populated civil and source fields, both
   physical layouts, single and multi-block sets, peak working set and
   actual query plans. Keep the current row bytes, total order, SQL
   encoder and digest framing. Do not silently drop all-null fields.
   If a different grammar or persistent layout is needed, stop for
   design review before changing the manifest or any version.

## Component follow-up

The maintainer accepted the [ordering review](../../../dev/spikes/verification_order/README.md#independent-review)
and the [setup and calibration review](../../../dev/spikes/verification_setup/README.md#review).
The maintainer routed [DuckDB driver work to WS9a](macro_plan.md#duckdb-driver-setup).
The original attempts remain on record. See the [subsequent decision](#attempt-2-authorization).
Keep both rejected ordering forks out. Retain the current connection
lifecycle and guards. The simple direct driver failed the held writable
control even with the installed join handler. Equivalent construction
remains open. Same-build variation remains unexplained. Both
execution orders showed a loss in the installed tiny comparison, which
predates the setup patch. No retest or new gate interpretation. WS9a
takes the grouped status measurements separately from verified open.

## Evidence required before another attempt

- Use the independent pins and existing test topics on metadata
  corruption, origin and sibling shadows, read-only/split connections,
  tamper after warm proof, rounding, key uniqueness and thread isolation.
  Require the same direct/replayed values and refusals as WS111. No
  changes to the execution path, user-visible evidence or warm proof
  contract. Inspect construction, larger cases and narrow reads separately.
- Separate repeatable product costs from calibration noise. Diagnose host
  and first-call effects outside the gate. Retain the 5 ms absolute A/A
  and 10 ms paired tiny limits, the default W1 saving above noise and
  peak limit, and the 1.10 growth ceiling. Report any one-thread loss.
  Do not trim pairs, warm the verified open or select the best window.
- Return the component findings and a pinned candidate to the maintainer
  for an explicit prior-attempt disposition before scheduling fresh
  calibration or comparison. Keep the original label history. Apply the
  [registered controls](../../../dev/bench/timing/protocols/cut57-snapshot/protocol.md)
  to both builds with updated pins. Requalify affected surfaces including
  H1 if touched. Repeat independent close review before retiring the
  boundary or starting WS11a presentation.

## Setup review

Type 1, focused on items 1–2. Codex drafted the brief and accepted the
framing under delegated intermediate review. Fable reached its limit.
A fresh Claude Code Opus 5.6 session at high effort inspected public
source, tests and contracts with read-only tools. Verdict PASS. The
reviewer did not run code or certify performance. No design escalation.

- F1. Exercise empty notes under attachment as well as populated notes.
  Added matching and damaged external stores alongside main and TEMP
  decoys. Check the correct empty result and refusal on a missing node.
- F2. Added a damaged CREATED sibling. Selecting the SEALED snapshot
  explicitly still works. Implicit selection checks every sibling.
- F3. Recorded the scope authorized after the original proposal here
  and in LDG-3425. The previous miss and no-retry decision stand.

Windows installed R 4.6.1 and DuckDB 2.0.1 passed eleven distinct debug-on
topics across two runs, including the extended native evidence topic.
Rechecked snapshot identity, native evidence and open/trust on Windows
DuckDB 2.0.0 and Ubuntu R 4.6.0 with 2.0.1. All three installations passed
35 independent digest pins, five ID prefixes and the thread controls.
Windows debug off/on matched 63 outputs across 12 workloads. The earlier
full checks belong to the initial candidate. See the [final build](../../../dev/bench/cut57/README.md#final-scope).

The seven optimization shapes are unchanged on growing collections.
Select recorded columns only. Prove the empty owner in one bound statement
without transferring its payload. The sibling loop is over snapshot
headers as in listing. Instrument verification retains bounded fetches,
vector rounding and indexed digest writes. A single block exhausts and
clears the cursor before registering a temporary relation on the source.
Multiple blocks keep the private encoder. No new cache, format, dependency,
identity or strategy change. Keep the mixed-store allocation and reader
investigation in item 3 open alongside the remaining cost work.

## Attempt 2 authorization

The maintainer retained [attempt 1](../../../dev/bench/cut57/README.md#installed-snapshot-comparison)
under both original labels. Calibration exceeded 5 ms on both tiny cells.
Installed tiny changes of +45.1 and +64.5 ms remain inconclusive and
above budget. Default W1 missed the saving requirement (+54.0 ms despite
lower peak). The one-thread loss (+56.8 ms) remains on record. The 800k
fact observation (+508.2 ms) remains report-only. No exception granted.

The setup correction at `5359b7d3` changes the product under test.
Authorize one fresh full `calibration` on the quiet registered host with
`be7c1d87` against itself. Stop and report if invalid or either tiny
median absolute paired difference exceeds 5 ms. Only if it passes,
authorize one full `installed` comparison of that baseline against
`5359b7d3`. Keep the same inputs, eleven cells, 12 alternating pairs,
[limits and controls](../../../dev/bench/timing/protocols/cut57-snapshot/protocol.md).
Return any miss, inconclusive result or one-thread loss to the maintainer.
No trimming, pooling across attempts, further retry or other gate runs.
WS113 stays open pending evidence and independent review.

## Attempt 2 outcome

[Calibration](../../../dev/bench/cut57/README.md#second-calibration) completed
all 264 slots and passed shared validation. Tiny bars measured 13.217 ms
and tiny facts 26.845 ms of paired absolute noise, both above 5 ms.
Stopped before the installed comparison. No timing verdict on `5359b7d3`.
Both original records stand. Return to the maintainer with WS113 open.

## Cut disposition

The maintainer accepted Cut 57 after the [tiny opening exercise](../../../dev/spikes/tiny_open/README.md).
Close LDG-3425 by exception for this cut. Retain the original installed
misses, both inconclusive tiny calibrations and the one-thread referral.
The corrected build has **no full installed comparison**. No retry,
new timing limit, general waiver or release certification follows.

- On 128 bars without / with sessions, corrected median first opens were
  109 / 116 ms. Within-block changes from baseline were +12.6 / +13.9
  ms with mixed signs. The setup correction saved 39.6 / 43.0 ms against
  the original implementation. The repeated verified-open batches still
  cost +15.3 / +11.6 ms per open against baseline. Accept the residual
  for native evidence. Use first opens to assess responsiveness and
  batches for diagnosis. Neither establishes the original 10 ms bound.
- The [original W1 comparison](../../../dev/bench/cut57/README.md#installed-snapshot-comparison)
  lost 54.0 ms at default and 56.8 ms at one thread. Lower default peak
  did not meet the saving requirement. All eleven one-thread growth
  points were slower even though all three exponents passed. The 800k
  lifetime case cost 508 ms more at default and 759 ms more at one thread.
  These observations and the five passing H1 ratios concern `e9b46a70`.
  Do not subtract the tiny savings or credit them to `5359b7d3` on W1.
- [WS3 and WS9a](macro_plan.md#verified-open-follow-up) own realistic
  verification on the retained build and the mixed-store allocation
  question. WS9b keeps the 11.38% staged-copy referral. The general
  [snapshot controls](../contracts.md#contract-verification-terminal-and-snapshot-gates)
  and release checks stand. No change to proof, identity or economics
  at close.
