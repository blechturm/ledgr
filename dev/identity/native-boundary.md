# Cut 55 verification matrix

LDG-3413 compares df69f65b (B) with 8a458b40 (C) in fresh installations
and on separate stores. No production changes in WS108. The
[field and caller inventory](../../inst/design/ledgr_v0_2_3_spec_packet/cut55_baseline.md)
names the sources, scenarios and per-workstream controls. Keep the
[public field register](../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md)
with the [reconciliation and score amendments](../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md).
Neither the probes nor the old writer define accepted values.

## Ownership and negative controls

The [independent catalogue](../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md)
now covers 42 tables, 3,498 column properties, 504 constraint properties
and 54 index properties. The [binding test](../../tests/testthat/test-verification-store-and-codebase-gates.R)
pins 47 typed values in both locales. The [format test](../../tests/testthat/test-persistence-current-format.R)
checks both constructors, empty-only initialization, transactional failure,
schema changes and missing, stale, extra or retyped keys, including after
warm open. The actual B store refused as older on C on init and verified
open. Checksums held. A damaged split source refused and detached.
The [old staged input](../../tests/testthat/test-verification-store-and-codebase-gates.R)
and the actual B precomputed cache below fail independently of store open.

| Boundary | Delivered evidence and sensitivity |
| --- | --- |
| [Format](../../inst/design/contracts.md#contract-persistence-current-format) | Schema 133 to 134, no compatibility reader. The literal binding oracle covers accessors and the nine omissions from discovery. Changing just the reproduction marker identified the differing binding. No use of runs.schema_version as a store gate. |
| [Execution](../../inst/design/contracts.md#contract-execution-identity) | Rule 8 to 9, strategy 1 to 2. Run records, settings, plans, declarations, requirements, provenance and inventory are native. Ordered required_fields is a typed list. [Hand-built envelopes and copied records](../../tests/testthat/test-native-run-record.R) check values and types. Removing the field check admitted volume in place of close. Recovery refuses conflicting context or version before mutation. |
| [Diagnostics](../../inst/design/contracts.md#contract-persistence-fold-evidence) | Codec 2 to 3. Typed exceptions and implicit coverage retain the logical sequence. Reconciliation has its own keyed read and binding. [Physical and logical controls](../../tests/testthat/test-persistence-fold-evidence.R) include missing, swapped and duplicate associations. Without uniqueness the first fill silently won. [WS104](../../inst/design/ledgr_v0_2_3_spec_packet/ws104_close_review.md) covers final refusal, display and non-ASCII IDs. |
| [Completion](../../inst/design/contracts.md#contract-persistence-completion-evidence) | Project the recorded state once per evaluation into native columns. [D4 controls](../../inst/design/ledgr_v0_2_3_spec_packet/ws105_close_review.md) distinguish absent evaluations from missing metrics, including after failed scoring. Removing the evidence check admitted two contradictions. Prefix-only matching attached a score to a different candidate. Deleting two rows formerly turned a 9.165151 selection into a promoted missing score. |
| [Saved research](../../inst/design/contracts.md#contract-promotion-commit) | Saved schema 9 to 10, provenance and reproduction v4 to v5, promotion v5 to v6. Keep ordered members, settings, warnings, selectors, metrics and first audit even without a parent. Dropping ordered identities from membership exposed a substituted alias. [WS106](../../inst/design/ledgr_v0_2_3_spec_packet/ws106_close_review.md) covers retained empty views and detached records. |
| [Sessions](../../inst/design/contracts.md#contract-execution-walk-forward-folds) | Candidate v4 to v5 and session v3 to v4. One ordered grid per session with an independent binding, retrieved explicitly. [Selection tests](../../tests/testthat/test-native-selection.R) cover strict links and publication rollback. Replaced ledgr_walk_forward_verify_header with a no-op in a disposable installed namespace. Both superset refusals failed, with scores and after interruption before scoring. The genuine reader refuses both. |

### Hash and text census

Repeat the [source inventory](../../inst/design/ledgr_v0_2_3_spec_packet/cut55_baseline.md#identity-and-caller-census)
on C including `ledgr_record_hash`. [Typed projection](../../R/record-identity.R)
feeds the existing identity writer. Its 31 domains cover execution and run ID,
strategy and component, function, schedule, cost, risk, universe, opening,
valuation and corporate action policies, objective, objective evidence,
criterion, metric context, indicator, feature engine, active feature, alias
feature and map, feature set (also the union), worker stage, return panel,
sweep ID, walk candidate, experiment, fold, fold list, selection and session.
Engine v4, active feature v3, stage and panel v2. The domain version
defaults to 1 independently of schema tags inside the record. Raw parameter,
label, membership, bundle and grid domains retain their Cut 54 rules.
Run records and the ordered grid add separate v1 bindings. Preserve the
typed diagnostic summary and reconciliation digests, raw source, file,
adapter data and axis checksums. Parameter, encoding and candidate seed
remain 1, pulse and grid 2, sealed root 5. The feature engine changed
from c2f2299a to b0d3b4d7. See [NEWS](../../NEWS.md) for user impact.

Of 40 original *_json columns, 16 remain, all on sealed inputs. Snapshot
and instrument metadata, family headers, civil evidence and provenance
for actions, lifetime, membership sets and membership, trading status,
session provenance and quarantine original rows and provenance. The
remaining codec calls in availability facts, ingest, persistence, policy
and inspection and snapshot creation, adapters, seal, hash SQL, list
and info are for those inputs. Verification, quarantine, CSV ingest,
the history session shell and precomputation still refer to that shape.
A verified open or request needing sealed metadata may still decode it.
The catalogue digest in db-schema-current.R is a fixture aid. No
production caller. The two canonical_json mentions in fold-engine.R and
fold-loop.R are literal non-finite error messages. Retire that wording,
the catalogue encoding, obsolete condition names, marker, codec, imports
and direct dependency with the sealed work in native cut 3. No new
representation for snapshot evidence here.

## Execution and inspection controls

Windows R 4.6.1, DuckDB 2.0.1, UTC. Use one fresh Rscript --vanilla
process per arm with its installed library first. All paths below are
under dev/identity. Keep output outside the checkout or in ignored scratch.
For paired scripts use a common fresh output directory and B before C.

- Debug off, [store.R](store.R) OUTPUT base capture, then OUTPUT candidate.
  Also run the uninstrumented base separately for timings. The first
  invocation omitted capture, so the first comparison stopped on missing
  writer evidence. Retained it and repeated in a fresh directory with
  capture. Compare the 12 pre-encoding cash records and all 26 decisions,
  including typed absence, fills, ledger, equity and root 8e3ea9d9.
  Live, closed and verified copy agree. [copied-read.R](copied-read.R)
  OUTPUT on C self-tested each counter and, after snapshot verification,
  counted zero calls to six codec entry points or the strategy dispatcher on open, trace, cash, explanation,
  session, scores, grid, sweep and run info. File bytes held and immediate
  rename succeeded. [Lifecycle](../../tests/testthat/test-persistence-connections.R)
  and [recovery](../../tests/testthat/test-state-reconstruction.R) cover
  ownership, interrupted publication and refusals without repair.
- Debug on, [economics.R](economics.R) OUTPUT base then candidate.
  Real stale cache refused with ledgr_precomputed_engine_mismatch.
  Two parameter pairs, seed 42, draws from pulse seeds, same calendar.
  Sequential, cached and two-worker curves agree. Saved-copy promotion
  and direct execution agree for each seed through ledger economics,
  fills, reconstructed cash and positions and exact equity across builds.
  Only run and event labels are excluded from the ledger. A separate
  run store reconstructed the second book with the same rule 5 root
  4d15c2cf6833d03cc6427f2c6e4e316d35094d04512456e02d20815eb38aa825.
- Debug on, [trace.R](trace.R) on C. Four self-tested writer guards
  in each of parent and two workers for nested parameters, captures
  and indicator settings. Both promotions, repeat and verified copy
  passed. Changing only the final test window changed its equity while
  preserving both training histories and the first test.
- Debug off, [selection-keys.R](selection-keys.R) OUTPUT old then new.
  Strict and near (gap 9.126777111845286e-10) select k = 2.
  All eight fixed pairs match exactly. Eight equal finite scores select
  the lowest key, k = 1 then 3 across versions, carrying into the
  no-finite-score fold and ending at 1,003 then 1,009. This is the
  [Section 14 case](../../inst/design/rfc/rfc_native_representation_v0_2_3_synthesis.md#14-exact-ties-across-candidate-key-versions).
  Reversed admission, reopening and checked copy keep each winner.
  Two initial control errors exposed important distinctions. Check the
  fallback pair across folds and the keys within each fold because the
  calendar changes. B reopened named opening vectors as lists in sorted
  records. Use the original live opening as the cross-version oracle.
  Check B cash and quantities, both persisted copies exactly and every
  other economic field. C must also match the complete live opening.

## Cost observations

Descriptive Windows timings in seconds with debug off. Other work overlapped
including package checks. No speed threshold or inference of causation.
In store.R the small book includes a four-pair, two-fold session. Read
includes run, sweep, walk-forward, explanations, promotion context and
candidate extraction, plus the separate reconciliation read on C.
Repeat run means the existing ID. The large sweep executes twice and
publishes under two names. Each reopen returns all 1,000 successful
candidates with matching seeds and independently calculated final equity.

| Operation | B first / repeat | C first / repeat |
| --- | --- | --- |
| Empty create / checked open | 0.26 / 0.06 | 0.22 / 0.07 |
| 500 format checks | 1.52 / 1.53 | 1.17 / 1.30 |
| Small setup | 0.44 | 0.41 |
| Commit through handle / same ID | 1.52 / 0.27 | 1.31 / 0.37 |
| Diagnostics | 0.20 / 0.11 | 0.28 / 0.13 |
| One instrument, full history | 0.19 / 0.18 | 0.19 / 0.21 |
| Session through publication | 2.47 | 2.88 |
| Read / read on verified copy | 1.81 / 1.87 | 2.14 / 2.15 |
| Verify copy | 0.13 | 0.13 |
| Large sweep | 22.35 / 21.19 | 25.54 / 25.09 |
| Save | 1.47 / 1.62 | 0.86 / 0.72 |
| Reopen | 0.81 / 0.88 | 0.73 / 0.66 |

[inspection.R](inspection.R) OUTPUT base or candidate then single, large
or session as the last argument. One process per combination. The first
two shapes have one instrument over 10,000 pulses or 1,000 over 1,000.
Session uses 1,000 pairs over two folds. Each cell below is B then C.
For operations repeated on a checked copy, the slash separates first
and second calls on the same handle. First calls may reuse earlier
snapshot or handle checks. Prices below use the retained runner. The
initial probe also saw higher session cost (46.22 to 51.01 s) but the
single run moved from 4.22 to 7.07 s there. Do not select the faster
observation as a performance claim.

| Operation | Single | Large | Session |
| --- | --- | --- | --- |
| Setup | 0.49 to 0.40 | 2.92 to 2.80 | 0.27 to 0.30 |
| Verify | 0.11 to 0.10 | 0.80 to 0.74 | 0.09 to 0.12 |
| Fold and publish | 3.64 to 3.42 | 7.19 to 7.11 | 41.72 to 47.97 |
| Used + free blocks | 49+0 to 51+0 | 291+0 both | 60+16 to 69+8 |
| Copy bytes | 12857344 to 13381632 | 76296192 both | 19935232 to 20197376 |
| Verify copy | 0.11 both | 0.75 to 0.84 | 0.11 to 0.10 |
| Open | 0.08 to 0.13 | 0.11 to 0.17 | 0.57/0.47 to 0.50/0.46 |
| Point | 0.19/0.09 to 0.29/0.08 | 0.21/0.08 to 0.28/0.07 | |
| History | 0.16/0.12 to 0.14/0.18 | 0.13/0.11 to 0.16/0.19 | |
| Trace | 0.11/0.11 to 0.12/0.11 | 0.92/0.82 to 0.97/0.81 | |
| Cash, C only | 0.08/0.06 | 0.08/0.08 | |
| Scores by ID | | | 0.48/0.41 to 0.52/0.47 |
| Grid, C only | | | 0.45/0.46 |

Blocks are 262,144 bytes. Second call memory in decimal MB. Heap gives
retained and upper estimate above entry (sum of independently observed
R cell maxima). Process gives cumulative working set and private peaks
through that operation. Do not attribute a process lifetime peak to one read.

| Read | Heap B | Heap C | Process B | Process C |
| --- | --- | --- | --- | --- |
| Single trace | 4.76 / 14.40 | 4.06 / 18.19 | 346.9 / 465.9 | 319.5 / 474.8 |
| Large trace | 164.38 / 201.38 | 164.20 / 220.46 | 820.3 / 866.0 | 812.9 / 885.6 |
| Large point | 0.08 / 16.68 | 0.14 / 16.07 | 532.9 / 620.8 | 497.9 / 593.6 |
| Large history | 0.16 / 18.42 | 0.17 / 22.03 | 532.9 / 620.8 | 497.9 / 593.6 |
| Large cash | | 0.08 / 7.03 | | 812.9 / 885.6 |
| Session open | 4.42 / 59.98 | 6.11 / 90.86 | 361.5 / 383.0 | 568.0 / 601.7 |
| Scores | 4.27 / 59.84 | 5.90 / 90.00 | 361.5 / 383.0 | 568.0 / 601.7 |
| Grid | | 0.76 / 94.73 | | 568.0 / 601.7 |

Separate instrumented warm calls, one store entry each. Trace, point,
history and cash each entered the handle and verified once with zero
rehashes. No cold validation on those warm calls. Point and history
each built terminal evidence once and decoded twice. Point used 1 of
2 rows. Histories used 10,000 of 14,691 and 1,000 of 1,167. Every
retained explanation column matched B exactly on both shapes. One
full decode returned 24,692 and 1,001,168 respectively. Cash returned
10,000 and 1,000 with zero trace decode or terminal construction.

Each session call used one run-store open and one session check, zero
snapshot rehashes. Open and scores each projected 18,018 rows and read
6 linked records in four calls on B, 12 in six on C. No grid settings.
Grid alone read 2,000 settings in one call for 1,000 rows. The train
rows, aligned by fold, pair and metric, agree on all 18,000 values,
seeds, labels, status and completion fields common to both. The first
fold has 500 exact top ties. Checked the minimum key independently in
each installation. The chosen strategy setting and derived test seeds
differ across versions, as do the generated test IDs. Each second fold
has no finite selection and retains the pair. All 18 test metric values
agree on this strategy which does not consume k or random draws.

[WS9](../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
owns the extra 1.63 MB retained by the wider score table, temporary
heap and process costs, the slower sweep and history observations and
the grid's per-slot hashes. Isolate evaluation, seed checks and linked
proofs before attributing elapsed differences to publication. See the
[separate publication costs](../../inst/design/ledgr_v0_2_3_spec_packet/cut55_baseline.md#ws107-session-grids).
No new production loop, cache or dependency at close.

### Session peak investigation

Independent close review flagged the rise from 361.5 to 568.0 MB
working set and 383.0 to 601.7 MB private in the uninstrumented session
process. On the first phase probe the new peak preceded publication.
Discarded an incomplete reverse run after editing the runner while it
was active. Used the final inspection.R, LEDGR_INSPECTION_PHASES=2,
on the same fixture in four fresh processes, B C then C B. Read OS
lifetime peaks at entry and exit, with no forced collection during
the trial. Decimal MB, working set / private. These synthetic probes
do not modify or repeat the registered H1 jobs.

| Process | First identities exit | First training sweep exit | Publication entry | Publication exit |
| --- | --- | --- | --- | --- |
| B1 | 230.6 / 240.2 | 241.2 / 250.7 | 328.3 / 352.0 | 392.1 / 417.9 |
| C1 | 228.1 / 238.2 | 501.7 / 512.1 | 545.9 / 563.8 | 545.9 / 563.8 |
| C2 | 227.2 / 237.0 | 504.2 / 514.6 | 580.0 / 606.5 | 580.0 / 606.5 |
| B2 | 231.3 / 240.8 | 241.0 / 250.5 | 329.6 / 357.5 | 376.5 / 392.1 |

The difference is already present before training rows become scores
and before any test, publication or grid read. C publication and the
later reads did not raise the lifetime peak. This locates an interval,
not the allocating function. WS9a should profile ledgr_sweep_window
after candidate identities, separating temporary allocations, live
results and garbage collection on the short training windows. Retain
the full-research check on larger histories. No reader or proof change.

## H1 revision 3

All five limits passed on attempt 1. No exception, retry or change to
the [rules](../../inst/design/contracts.md#contract-verification-release-gates).
Private registration SHA-256
`7ae735921a5550113f8388ca1641f17429587fb42e583fc72ea13f94506c9316`.
The qualified observer and checker were retained. Before registration
the research census expected format_fingerprint on C. Preserved the
failure, changed only the scratch census projection to read the two
typed version markers and reran that census after verified open.
No change to the workload, source data or scored measurements.

Fresh installations, adapter d51ebe63, Windows 11 high performance,
affinity 0xFFFF, debug off, two local workers, no other R processes
observed. Balanced restored. Cold builds and verification matched the
reference census, witness and sealed root. W1, 252 returns, monthly
20 and 40, seed 1. Twelve valid jobs, four descendants per run and
six per sweep including both workers. Private disk replay matched.
Rows below give unrounded bytes. The last column is descriptive.

| Job | Parent working set | Parent private | Job commit | Sampled summed working set | Seconds |
| --- | ---: | ---: | ---: | ---: | ---: |
| Run B1 | 1518342144 | 1789030400 | | | 12.03 |
| Run C1 | 1474220032 | 1785212928 | | | 12.01 |
| Run C2 | 1371897856 | 1772814336 | | | 12.52 |
| Run B2 | 1422774272 | 1868496896 | | | 12.23 |
| Run B3 | 1456164864 | 1774141440 | | | 12.11 |
| Run C3 | 1486057472 | 1824452608 | | | 12.00 |
| Sweep B1 | 2573967360 | 2798641152 | 4458905600 | 3864244224 | 15.90 |
| Sweep C1 | 2575400960 | 2799894528 | 4457431040 | 4098756608 | 15.60 |
| Sweep C2 | 2568925184 | 2660212736 | 4457119744 | 4145311744 | 16.05 |
| Sweep B2 | 2551513088 | 2578726912 | 4458102784 | 3798630400 | 15.99 |
| Sweep B3 | 2571096064 | 2661478400 | 4458283008 | 3641843712 | 15.74 |
| Sweep C3 | 2570866688 | 2663497728 | 4457672704 | 3862102016 | 15.92 |

| Limit | B median | C median | C/B | Limit 1.10 |
| --- | ---: | ---: | ---: | --- |
| Run working set | 1456164864 | 1474220032 | 1.012399 | pass |
| Run private | 1789030400 | 1785212928 | 0.997866 | pass |
| Sweep working set | 2571096064 | 2570866688 | 0.999911 | pass |
| Sweep private | 2661478400 | 2663497728 | 1.000759 | pass |
| Sweep job commit | 4458283008 | 4457431040 | 0.999809 | pass |

Lifetime peaks do not provide simultaneous process attribution. The
summed working set samples may miss a peak or double-count shared pages.
Their medians were 3,798,630,400 and 4,098,756,608. At two workers one
extra copy is 494,800,432 and 494,801,640 bytes, 11.0985% and 11.1006%
of median job commit. Both trigger the separate maintainer referral.
The payload grew by 1,208 bytes. No change to staged transport here.

Sequential, current and staged sweeps agreed within each arm. Across
arms the only changes to the compared records were strategy, feature
union and reproduction-key hashes. Both settings kept their labels,
seeds 873540420 and 110837657, equity, trades and snapshot hash.
Separate sampled read windows, process working set / private MiB, B
then C. Trace (204,405 rows) 471.75 / 600.27 to 478.84 / 615.01,
point (one) 507.34 / 542.25 to 492.52 / 522.37 and history (228)
615.57 / 651.02 to 570.75 / 595.22. Retain the reader costs for WS9.

## Package verification

The Windows R 4.6.1 source build on the product commit rendered all 26
guides, including the affected accounting, sweep and walk-forward guides.
The initial scratch setup attempted to include its own work directory.
Used an isolated Git archive. The next build picked up Linux tidyr and
qlcal from an earlier scratch library. Used the installed Windows library.
R CMD check --no-manual --no-build-vignettes finished with status OK
on Windows and Ubuntu 24.04 WSL (R 4.6.0 and DuckDB 2.0.0). Both used
the same archive with Suggests required, debug enabled before load,
and passed examples, full suite and guide checks. Windows passed
14,919 assertions with no failures, warnings or skips. The Ubuntu
check log records success. Its temporary per-assertion log expired
with the WSL session, so no Linux assertion count is claimed.
Debug comparison on the final installation
matched 63 outputs across 12 workloads. No change to R, src, help,
examples or guides during qualification. Design and dev files are excluded
by .Rbuildignore.

[Governance](../../tools/governance-report.R) on df69f65b returned
1,933 report-only findings across 700 sources. The integrated scan
returned 2,086 across 717 before correcting the baseline header.
Compared by finding, ignoring line movement, 152 additions are from
the parallel R2 cycle including its index, one from the Cut 55 header.
Corrected the status and added its receiving address. The subsequent
focused scan of 29 Markdown files outside R2 and the current tickets
found zero metadata, routing, mapping or ticket-evidence errors.
It reported 70 anchor and one target finding. Seven additional GitHub
line references on the pre-cut inspection probe resolve to existing
ranges but the tool checks heading anchors. The remaining targets were
present on B. No archive or unrelated R2 edits. f6529a40 only adds
design and dev material relative to the tested product.

The [release notes](../../NEWS.md), public help, condition index and
[contracts](../../inst/design/contracts.md) move with the owning changes.
Keep the [remaining work](../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
visible. Native cut 3 owns sealed inputs, D11, the rule 5 successor
and final JSON removal. WS11a owns comparison, summary and display,
session discovery, preparation and role-specific assumption disclosure.
WS11b owns overlap. WS12 and WS13 teach and verify the sharing workflow.
WS3 and WS9 own integrated measurement. The maintainer accepted Cut 55
on 2026-12-22 and assigned the training sweep peak to WS9a. Retain
staged copies and investigate transport under WS9b. All five H1 limits
passed without exception.

## Cut 57 retirement of residual JSON

The preceding census describes Cut 55. Schema 135 replaces all 16 remaining
columns. The [manifest](../bench/cut57/manifest.md) fixes typed fields,
owners and rule 6 bytes. No change to rule 9's writer, seed algorithm or
event representation. Run and experiment identities bind the new root.
The residual codec, marker, caches, strategy dependency entry and direct
dependency are deleted. For catalogue verification compare the independently
specified normalized rows and counts directly, without a second digest.
See [installed checks](../bench/cut57/README.md#ws112-handoffs).
The engine fingerprint also changes through three bound availability
helpers. [H1 key comparison](../bench/cut57/README.md#h1-revision-3)
verified each engine version and reproduction key independently.
