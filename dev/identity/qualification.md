# Cut 54 verification matrix

LDG-3401 covers [native Section 7, cut 1](../../inst/design/rfc/rfc_native_representation_v0_2_3_synthesis.md#7-proof-obligations).
Compare unchanged product `54fc8c27` with `b41c7aee` on new stores.
Use the [original defects and ownership inventory](../../inst/design/ledgr_v0_2_3_spec_packet/cut54_baseline.md)
as controls. Earlier workstream observations below belong to their named
installations. The integrated checks use the final product. No shipping
code or extra dependency in WS101.

## Evidence by obligation

| # | Independent check and outcome |
| --- | --- |
| 1 | [Run](run.md) and [grid](../../tests/testthat/test-native-sweep-inputs.R) cases cover direct, frame, strategy, crossed, named and baseline inputs. Compare actual orders, seed envelopes and callback inputs. Late bad inputs refuse before any candidate starts. |
| 2 | [Writer qualification](README.md) passed all eight combinations of Windows/Linux, R 4.6.0/4.6.1 and C/UTF-8. [Construction tests](../../tests/testthat/test-native-parameter-identity.R) distinguish types, names, order, missingness and signed zero. |
| 3 | Same topic checks hand-assembled bodies, both seed layouts, unsigned reduction and refusal on planted drift. Larger literals were calculated outside the writer. |
| 4 | [Run controls](run.md) separate one and two shares on both collision families, including automatic IDs. Equal requests repeat. Conflicts preserve the first result. Reinstating the old key returned one share for two. |
| 5 | [Run topic](../../tests/testthat/test-native-run-parameters.R) compares window and series arguments, direct and captured values, stale precompute and refusal paths. [Feature comparison](run.md#feature-controls) records the historical comparator's ten refusals and isolates renamed IDs and changed fingerprints. It did not bless new golden output. |
| 6 | [Combined exercise](trace.R) below plus [selection](selection.md) cover the copied sweep, linked test and both missing metrics. The audit survives repeat. A forced write failure still warns and never backfills. |
| 7 | [Seed vectors](README.md), [actual trades on one and two workers](sweep.md) and [same-calendar promotion](../../tests/testthat/test-native-selection.R) are distinct controls. Draws depend on the pair, master seed and fold coordinates. Four to twelve bars checks execution seed only. |
| 8 | [Sweep inputs](../../tests/testthat/test-native-sweep-inputs.R) trap evaluation and check empty run inventory on effective duplicates. Two SMA settings sharing one strategy run in both scopes. |
| 9 | [Run controls](run.md) include terminal reuse, incomplete evidence, finalization-only repair and pulse-one restart. The debug suite exercises linked reads and split stores too. |
| 10 | [Storage](storage.md) covers malformed trees, bounds, hashes and owner substitution before returning data. Replacing the parent binding broke the wrong-parent check. [Independent format rows](../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md) and the old install below exercise different failure modes. |
| 11 | Search, planted writer traps and real worker execution below. Reverting saved membership to view position failed publication in [WS99](sweep.md). |
| 12 | [Paired exercise](compare.R) compares entire fixed-seed fills and equity, an independently priced trade and sealed hashes. H1 adds a full-calendar check. |
| 13 | [Physical probe](../spikes/native_layout/README.md) preceded the freeze. Replayed `check.R` against both CSVs. With `gut`, reversed doubles broke both sets of 1,000 pairs. [Product](../spikes/native_layout/product.R) on the final installation recovered all 2,000 records, 21,000 nodes, selective read and unchanged root after copy. File 2,633,728 to 4,468,736 bytes. Admission, write, read and selection took 0.68, 0.33, 1.03 and 0.05 seconds. This is separate from the real sweep. |
| 14 | [Previous selection](selection.md) gives 1,001.25 in both orders. Strategy-only match produced 1,002.25, no match failed the fold. Fold 2 uses fold 1's pair on its own calendar. The tested fold remains candidate row 2. First audit retains missing training score and origin. |

## Carriers and causality

Run `Rscript --vanilla dev/identity/trace.R` from the repository root with
the installed package and `LEDGR_INTERNAL_DEBUG=1`. Its disposable hooks
test each of the four text entry points by direct injection in the parent
and both workers. Requiring a strategy call from each PID guards against
tracing idle workers. No marked value reached a writer in normal execution.

Both roles carry nested lists with repeated names on vectors and lists,
both zero signs, NULL, Date and UTC time with both storage types, and a
factor with missing code, missing level and unused level. Compare the
strategy record at the call and the effective feature record at the
consumer. Only the registered window loses its name. SMA receives integer
2. A second custom indicator reads a distinct marker in its params and
a marked capture in both callback bodies. Its value gates actual orders.
Verify both indicator configurations live, through info and after open.
With precompute, the parent calculates the features. Workers carry
the definitions under the traps and execute the strategy. Their status
is checked here. The separate draw exercise checks worker economics.
Check live and restored lists, complete feature map, candidate, key,
audit, run configuration, info, open and extracted strategy. User keys
ending in `_json` survive. The closed copy verifies and both promotions
repeat with identical complete fill and equity tables. Expected fills at
12, 14, 14.75, 16, 17 give final equity 1,003.25. Changing only bars 9-12
changes the second test curve but neither training table, the first test
curve nor the fallback setting. Also see [future-only membership](../../tests/testthat/test-provider-knowledge-and-timing.R#L268).

Searched R sources for parameter and grid JSON fields, old seed markers,
canonical wrappers and direct JSON calls. The three direct writes are in
[config-canonical-json.R](../../R/config-canonical-json.R). Followed values
in both directions against the inventory.

- [Config](../../R/config-hash.R) projects [run records](../../R/run-parameters.R)
  to fingerprints. The [indicator](../../R/indicator.R) and [capture](../../R/determinism.R)
  projections carry hashes. [WS98](run.md) separately marked both, including
  repeat and finalization repair.
- [Resolution](../../R/feature-parameters.R) precedes dispatch. The
  [mapping](../../R/feature-alias-map.R) and [sweep inputs](../../R/sweep-inputs.R)
  keep definition ownership independent of view order. The residual
  candidate-feature text describes declarations and resolution. Settings
  restore from typed owners. Worker transport uses R values.
- [Linked tests](../../R/walk-forward-inspection.R) own the executed pair.
  [Promotion members](../../R/promotion-members.R) own the selected view.
  The public records are hydrated after verification. No strategy call
  on inspection. No extra per-pulse parameter encoder, validation loop or
  candidate query. The harness hooks are confined to this exercise.

[draws.R](draws.R) repeats the saved path from scratch with a strategy
trading on actual draws. Both one and two workers gave 788588218 and
1110264370, eight fills each and equity 1,017.75 and 1,016. After setting
the expected sweep ID to the name supplied at save, all 24 retained rows
matched the verified copy. Both promotions matched explicit-seed runs
on every fill, equity and diagnostic field except run and event IDs.

## End-to-end observations

Run [compare.R](compare.R) in fresh processes with debug off, an installed
arm on R_LIBS, and arguments repository root, one empty shared scratch
directory, arm and pair. Use [recorded order](observations.csv). Windows
R 4.6.1, DuckDB 2.0.1. Elapsed medians in seconds under load, descriptive
only. A pair uses the same fixed fixtures and fresh stores. Comparison
uses base pair 1 as the economic reference throughout.

| Operation | Before | After |
| --- | ---: | ---: |
| Experiment setup, two-window precompute, reuse | 0.11 / 0.34 / 0.31 | 0.11 / 0.31 / 0.27 |
| Fixed run, equal repeat | 0.84 / 0.11 | 0.92 / 0.15 |
| Two folds, extract previous, promote | 2.00 / 0.20 / 0.61 | 2.13 / 0.29 / 0.69 |
| Promotion repeat, different outcomes | 0.09 refusal | 0.29 success |
| 1,000 candidates, save, verify copy, reopen | 21.01 / 1.07 / 0.12 / 0.30 | 20.33 / 1.34 / 0.12 / 0.78 |

Seed 123 buys two at 11. Equity 1000, 1000, 1002, 1004, 1006. Both arms
seal to `0aa84b16e92067f423ab72243da59d5b97eb7d04006eae1ec381a70a8689a5bc`.
The actual old store refuses with `ledgr_store_rebuild_required` and the
old precompute with `ledgr_precomputed_engine_mismatch`. The old promotion
committed without its audit, so neither promotion timing buys equal work.

Five bars times 1,000 completed candidates give zero closed trades and
1,003,000 summed final equity on each side. The sealed file is 2,633,728
bytes. After save and close it is 3,944,448 versus 6,828,032. The opened
R table including attributes measures 9,065,272 versus 10,002,400 bytes
by `object.size`, not peak memory. This small database pays for extra
relations and indexes. Avoid extrapolating its ratio to large snapshots.

The new save publishes 2,000 owners and 3,000 nodes. Reopen verifies and
reconstructs the complete map without rerunning 5,000 candidate bars.
Six more candidate opens under Rprof (5 ms) put 43% of sampled time in
input reads including 34% in parameter reads and 23% in restoration.
Building sweep inputs took 23%, seed derivation 13%. These inclusive
shares overlap. WS3 and WS9 should price repeated validation and allocation
on real grids, preserving corrupted-owner refusals and one full mapping.
The [1,000-member audit observation](selection.md) separately measures
selection and promotion at scale.

## H1 attempt 1

**Maintainer decision, 2026-12-22.** Accept an exception for the Cut 54
two-worker job commit result below only. Keep the 10% limit for future
checks. The baseline also reached the higher peak and the staged payload
did not grow. This does not rule out more frequent overlap. [NEWS](../../NEWS.md)
reports the measured increase and recommends one worker when memory is
tight. [WS9b](../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
owns overlap, worker sizing and the existing shared-memory assessment.

**Four parent limits passed. The two-worker job limit failed.** No retries
or threshold changes. Retain the registered result under [revision 3](../../inst/design/manual/benchmark_methodology.qmd#h1-memory-revision-3).
Private registration SHA-256
`bfe505b61745b4edb0bbad6721efeaaf54ac2b2abf5ce7ad7d8aadb3bfd7f235`.
Corrected a reference-summary path before registration and before any
trial. Reused the qualified Cut 52 observer and checker. Fresh installed
arms, Windows 11 high performance, affinity 0xFFFF, debug off, two local
workers, balanced plan restored. Five to eight unrelated R processes were
present including package checks. Keep elapsed time descriptive.

Cold build and verification on each side with the same Sharadar adapter
`d51ebe63`, W1 at 252 returns, monthly n = 20, 40 and seed 1. Identical
witness and census, 5,481,906 bars, 1,166 instruments, 7,213 sessions.
Root `b66c3a9be3e3e97e43a8794df18161ce8fd676f3abf1591b03a6353f394c1596`.
The run matched the reference digests for 8,798 fills and 7,213 equity
rows. Within each arm sequential, current and staged dispatch agreed
including seeds and hashes after excluding the transient sweep ID.
Across arms final equity and trades matched. Generated labels, seeds,
feature union identity and reproduction keys changed as expected. A
separate public-input reproduction with the same settings pinned seeds
578231579 and 449210643 before, 873540420 and 110837657 after.

All twelve fresh jobs valid. Four descendants per run, six per sweep,
both R workers accounted for. Independent replay of the retained private
records matched. Each stage ran B1 C1 C2 B2 B3 C3. Bytes below.

| Stage, arm | Parent working set | Parent private | Job commit | Sampled summed working set | Seconds |
| --- | ---: | ---: | ---: | ---: | ---: |
| Run B1 | 1488310272 | 1775157248 | | | 13.85 |
| Run C1 | 1513639936 | 1786351616 | | | 13.63 |
| Run C2 | 1507479552 | 1780342784 | | | 13.53 |
| Run B2 | 1494048768 | 1746104320 | | | 13.71 |
| Run B3 | 1400864768 | 1773998080 | | | 13.46 |
| Run C3 | 1523761152 | 1780338688 | | | 13.89 |
| Sweep B1 | 2535841792 | 2655375360 | 3934146560 | 3610677248 | 18.90 |
| Sweep C1 | 2536005632 | 2574290944 | 4442570752 | 3698266112 | 17.77 |
| Sweep C2 | 2561425408 | 2588651520 | 4467744768 | 3686133760 | 17.82 |
| Sweep B2 | 2560151552 | 2587475968 | 3936083968 | 3607240704 | 18.04 |
| Sweep B3 | 2552516608 | 2664562688 | 4458131456 | 3854958592 | 17.76 |
| Sweep C3 | 2552946688 | 2668269568 | 4459560960 | 3754934272 | 17.64 |

Median ratios in table order for the two parent metrics were 1.01702 and
1.00358 on run, 1.00017 and 0.97487 on sweep. The OS lifetime job peak
rose from 3,936,083,968 to 4,459,560,960 bytes (1.132994 versus 1.10).
One staged copy was 494,800,432 bytes on both sides, 12.57% and 11.10%.
Both exceed the referral threshold. WS9b owns the existing shared-memory
assessment, worker overlap and practical worker limits. No transport
change authorized.

In B1 and B2 the first worker shed about 505 MiB as the second acquired
about 508 MiB. B3, C1 and C3 sampled both allocations together with
similar job peaks. C2's high native peak escaped the samples. This is
consistent with transfer overlap. It cannot establish the cause or rule
out more frequent overlap. The sampled sums can double-count pages.
They cannot substitute for lifetime job commit.

Read disclosures, sampled peaks in MiB, working set / private. Full trace
204,405 rows, 482 / 648 to 482 / 618. Single explanation one row,
482 / 505 to 501 / 529. Instrument history 228 rows, 608 / 635 to
617 / 642. Preserve the existing WS9 reader investigation.

## Package checks

Windows 11 x64, R 4.6.1, DuckDB 2.0.1, mirai 2.7.4, UTC. Set
`LEDGR_INTERNAL_DEBUG=1` before loading. `R CMD build` created guides.
`R CMD check --no-manual --no-build-vignettes` finished with status OK,
including all 26 guides, examples and 14,124 checks with zero failures, warnings
or skips. [Debug comparison](../../tools/debug-comparison.R) matched all
57 outputs on 12 workloads with debug off and on. Repackaging after the
memory disclosure changed only NEWS and the packaging timestamp across
651 archive members. Evidence and design files are excluded from builds.

Supplementary Linux check on the same archive, Ubuntu 24.04 under WSL,
R 4.6.0, DuckDB 2.0.0, mirai 2.7.0. The minimal image had no English
locale. Generated one for the unchanged collation test. All 1,296 focused
checks passed. The first full run with missing Suggests passed 14,096
checks with six skips, one package warning and a vignette note. It lacked
PerformanceAnalytics, pbo, qlcal, quadprog, quarto and tidyr. Installed
all six in disposable libraries. The initial warning said "Cannot process
vignettes" and named the unavailable packages and missing Quarto builder.
The note reported no apparent vignettes. Final check with required
Suggests enabled finished with status OK. All 14,122 checks passed with
zero skips, failures or warnings. Examples and all 26 guides passed.
Probed LC_COLLATE on both hosts. Windows accepted C, en_US.UTF-8 and
English_United States.utf8. Linux accepted the first two. Both
[parameter ordering](../../tests/testthat/test-native-parameter-identity.R#L87)
and [store formatting](../../tests/testthat/test-verification-store-and-codebase-gates.R#L35)
check once per accepted name, accounting for the difference of two.

The [governance tool](../../tools/governance-report.R) returned zero
ticket-evidence or mapping findings in focused checks. Cut 54 YAML keys,
order, dependencies, ticket IDs and the unchanged preceding packet
matched the pre-cut record. The full report-only scan over 700 sources
reported 1,936 findings against the historical 313-source baseline.
Three were missing metadata headers on the new review. Added them.
A focused header, link, verdict and mapping rescan of that review
returned zero findings. No site-wide or archive-wide cleanup claimed.

The local pkgdown 2.2.1 build reproduced [WS12's known reference index
issue](../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-site-repair).
The index still names retired `LEDGR_LAST_BAR_NO_FILL`. Built NEWS
and the sweep article separately on a disposable source copy, using
the same temporary vignette project manifest as the full article builder.
Both rendered. The full site remains open for WS12.

## Version and release boundary

[Format and engine checks](../../tests/testthat/test-verification-store-and-codebase-gates.R)
and [store gates](../../tests/testthat/test-persistence-current-format.R)
cover the version census. Schema 132 to 133, sweep 8 to 9, execution
identity 7 to 8, provenance and key 3 to 4, promotion 4 to 5,
walk-forward session 2 to 3, candidate 3 to 4, inline grid 1 to 2.
Parameter, encoding and candidate seed rules start at 1. Retire the
walk-forward seed marker. Preserve pulse rule 2 and sealed rule 5.

[NEWS](../../NEWS.md) and the [sweep guide](../../vignettes/sweeps.qmd)
explain sorted roots, alias and seed choices, missing scores and first
audit, refusals, candidate settings, changed outcomes and rebuilds.
[Representation order](../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
keeps full session grids and their explicit read, remaining experiment
records and typed bindings, completion and diagnostics for native cut 2.
WS11a owns comparison and broader inspection. Sealed provenance, provider
changes and JSON removal remain in native cut 3. WS12 retains teaching
and handoff. This qualification covers only the first boundary.
