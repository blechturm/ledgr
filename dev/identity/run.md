# WS98 · Run and feature identity

Windows x64, R 4.6.1, DuckDB 2.0.1, TTR 0.24.4. Disposable byte-compiled
installation over c5914141. The [ticket](../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
owns scope. [WS97](storage.md) covers the isolated relation.

## Product evidence

Run [the original explicit-ID probe](../spikes/parameter_identity/probe.R)
and [Stage 4](../spikes/parameter_identity/probe_stage4.R) in fresh
installed processes. Ignore the first probe's blank display of the retired
text field. Read the actual settings through the [run topic](../../tests/testthat/test-native-run-parameters.R).

- First fill at 11 and final mark at 14. For order and container changes
  A buys one share and ends at 1,003. B buys two and ends at 1,006.
  Repeats agree. B under A refuses. With seed 12, B's derived ID differs
  and the result equals fresh B. Scalar controls buy 3 and 4 for 1,009
  and 1,012. Top-level permutations agree. Direct and captured settings
  separate all three pairs. A's precompute works for A and refuses B.
- Fault in a fresh process only. Replace the strategy arm of
  `ledgr_parameter_fingerprint` with
  `digest::digest(canonical_json(value), algo = "sha256", raw = TRUE)`
  on write and read. Reversing the named vector under A returned **one**
  share, violating the refusal check. Reverting just the writer made
  even a valid repeat fail storage verification.
- With a mapped SMA and the same unused named scalar, both
  `c(window = 2L)` and `2L` produced `run_a391198c7a47cc8d` on the
  six-bar example below. In a separate process replace
  `ledgr_effective_features` with construction alone. The named input
  then produced `run_bd72c3ecb70d23a3` and the plain input retained the
  first ID. These observed IDs illustrate sensitivity, not frozen values.
- Trace a distinct text sentinel nested in both run records, an indicator
  argument and a direct capture. Trap it in `canonical_json` and both
  canonical v2 writers. Admission, repeat, info, extraction, open and
  publication after deleting derived equity passed. The direct injection
  fired. This exercise covers the run path. Grid, selection and promotion
  checks remain with their owners.
- The DuckDB controls use a real null byte, a missing table and a 1 MB
  query budget. Only the first error becomes invalid evidence, retaining
  the driver condition. See also the stored LIST damage in the
  [storage topic](../../tests/testthat/test-native-parameter-storage.R).

## Installed tests and outstanding controls

Set `LEDGR_INTERNAL_DEBUG=1` before loading ledgr. Use the
[suite instructions](../../tests/README.md) with the following topic
filter (join lines without spaces), then its complement in `tests/testthat`.
The initial 49 files passed 9,326 checks, including 182 in the revised
run topic. The remaining 32 passed 4,319. [Per-file results](run_tests.csv)
count the latest installed debug run of each file once across batches.
The file set matches all 81 `test-*.R` files. All 13,645 checks passed
without errors, failures, warnings or skips. WS101 retains the continuous
release run and package check.

Two initial errors in the second group prompted a rerun. The scratch
installation had omitted `data/`. Reinstalling with the demo data fixed
the calendar topic. The disclosure fixture passed a classed schedule in
`params`, outside the admitted domain. It now tests the refusal and path,
then passes dates, constructs the rule inside the callback, checks exact
date recovery and retains both due queries and the original target and
display assertions. Reran these topics together with context inspection
and native run parameters on the corrected installation (414 checks).

```text
candidate-evidence|config-construction|config-policies|context-feature-path|
context-feature-resolution|context-indicator-computation|context-planes-and-strategy-state|
context-pulse-data|context-strict-features|context-ttr-adapter|documentation-discovery|
documentation-example-style|documentation-indicators|documentation-strategy-context|
event-staging-and-parallel-sweeps|execution-and-feature-identity|execution-entry-points|
fills-and-sweep-restoration|json-durable-bytes|json-feature-map-objects|json-session-local-keys|
native-parameter-identity|native-parameter-storage|native-run-parameters|
persistence-completion-evidence|persistence-connections|persistence-current-format|
persistence-durability|persistence-run-discovery|persistence-run-lifecycle|
persistence-telemetry-and-recovery|promotion-commit-and-audit|return-panels-and-retained-evidence|
scoring-and-feature-start|selection-status-and-eligibility|snapshot-open-and-trust|
state-reconstruction|strategy-composition|strategy-decision-axis|strategy-feature-maps|
strategy-outputs|strategy-preflight|strategy-provenance|strategy-reproducibility|
strategy-supported-surface|target-risk-transformation|verification-store-and-codebase-gates|
verification-terminal-and-snapshot-gates|walk-forward-fold-lifecycle
```

Separately replayed these unresolved controls on the WS98 installation.
No failing package test was skipped or deferred.

- **LDG-3398.** [Grid](../spikes/native_layout/grid.R) reopens 3,2
  as 2,3. With distinct SMA settings, reversal and subset refuse with
  `ledgr_sweep_storage_identity_mismatch`. [Baseline](../spikes/native_layout/baseline.R)
  loses a nested empty vector. The old grid copy is still unused.
- **LDG-3399.** [Previous selection](../spikes/parameter_identity/probe_previous.R)
  still picks different SMA windows under one session ID after reordering,
  ending at 1,002.25 versus 1,001.25.
- **LDG-3400.** The seeded baseline still reports two promotion audit
  warnings, NULL contexts and two repeat conflicts when Sharpe is missing.
  The selected and executed seeds agree at 1,771,731,514 and 252,305,061.
  The existing walk-forward seed computation consumes the changed role
  fingerprints, so these numbers differ from the pre-cut baseline.
  LDG-3398 switches the draw rule and markers together. No intermediate
  store is a release format.

## Feature controls

[Debug comparison](../../tools/debug-comparison.R) matched all 57 outputs
across 12 workloads with debug off and on in fresh processes.

Run the [census and full-price runner](../feature_parity/README.md)
with the candidate library, debug off. Census replacement PASS, 340
reachable, 174 engine-bound, 166 excluded. Compare 694 cases and 12,051
observations with the [Cut 53 record](../feature_parity/evidence/ldg3390/README.md).
The unchanged `--pair=current` comparator **refuses** ten renamed cases.
No historical pin or comparator was changed. The runner also reports
the provider's undefined single-observation covariance warnings.

1. A separate installed WS95 run matched all 12,051 historical observations.
   Replacing only the literal suffix `_p30b2ab76` with `_pf3123f19` in
   keys and values leaves 188 differences, including digests of named
   outputs. Verify the new suffix independently from the body of
   `serialize(list("ledgr.bundle", 1L, constructor, args), NULL, version = 2L)`
   after discarding 14 header bytes.
2. In a disposable runner wrap the resolver after loading the namespace.
   Assert that suffix before substituting the old suffix on the two BBands
   IDs at source. Keep every calculation. All observations except the two
   end-to-end precompute digests now match. This control isolates the
   name change. It is not a pass of the frozen comparator.
3. Save both arms' `precompute_logical()` values before digesting them.
   Compare with `identical(num.eq = FALSE)` after sorting the top-level
   strategy keys and setting aside the changed identity fields. These
   are the union, warmup and payload fingerprints, payload keys, candidate
   parameter hashes, feature fingerprints and set hashes. Both clocks
   agree including values, missingness, planes, ordered IDs and histories.

## Cost and scope

With debug off, use six daily bars (prices 10 through 15, one asset),
1,000 cash, zero cost, mapped two-bar SMA, one named two-element weight
vector and a positional strategy. After one warmup, three distinct IDs
took 0.54–0.63 seconds each including equity and close. Repeats took
0.22–0.24, reopen and close 0.14–0.16 and info 0.13–0.18. Other checks
were active. A second observation ran the same fixture in separate
processes, WS95 first and WS98 second. Median seconds over three IDs
were 0.52 to 0.60 for execution, 0.19 to 0.23 for repeat, 0.09 to 0.12
for reopen and 0.11 to 0.13 for info. These include real added work.
One two-role read and one batched definition read each require a shape
query and a payload query. The full matched measurements belong to WS101.
This short, busy-machine sample cannot establish a release ratio.

Input construction handles heterogeneous records before dispatch. Batch
the two roots and all definition ordinals separately. Alias, bundle and
provider keys are prepared outside calculation windows. Payload recovery
uses the grouped WS97 checks. Only conflicts walk differing paths. No
new bar, event or pulse loop, candidate query or second fold. WS99 owns
the remaining grid handoff and WS101 the matched measurements.
