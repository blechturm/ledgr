# WS113 · Cold snapshot verification

Role: record, proposed optimization work.
Status: draft, no implementation authority.
Authority: [LDG-3425 and LDG-3426](tickets.yml), [snapshot gates](../contracts.md#contract-verification-terminal-and-snapshot-gates).

The maintainer chose to keep WS113 open and plan a focused optimization
before any retry. Neither a waiver nor a new measurement is authorized.
Keep [both original windows](../../../dev/bench/cut57/README.md#installed-snapshot-comparison),
including the noisy A/A, and [all eleven slower one-thread growth points](../../../dev/bench/cut57/README.md#growth-and-construction).
Passing the exponent proves scaling only. WS9b retains transport.

## What to try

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
