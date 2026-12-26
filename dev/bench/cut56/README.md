# Cut 56 · Native candidate assembly

## Qualification on unchanged ed259ed0

Windows R 4.6.1, debug off, tibble 3.3.1. Same package and schema
as the [investigation](../../spikes/sweep_cost/README.md) C arm. No
change to the fold, clocks, transport policy or persistence. Only the
private one-row container is eligible to disappear.

- Run `columns.R <rows.rds>` against the base. Intercept the arguments
  of the original constructor in an isolated process. Include a caught
  strategy failure, incomplete and completed evaluations, plus six standalone
  and twelve training records. Include signed zero, nested warnings,
  missing cells and ordered affected IDs. `rows.R <rows.rds> base`
  replays the baseline. Use `candidate` on the new installation. Require
  all 46 fields in order, including attributes and clocks, then the
  whole tibble and every column at one, mixed, reversed and 1,000 rows
  (`identical(num.eq = FALSE)`). A deliberately stripped instant fails.
- Sweep and training join at `R/sweep.R:380-395` and
  `R/walk-forward.R:628-685`. Failed feature resolution and caught execution
  errors both use the failure constructor. Completed and stopped evaluations
  share the success path. The warning list is updated before dispatch returns
  (`R/sweep.R:1406-1542,1862-1915,1930-2077` on base). The transport envelope,
  retention and subsequent metadata stay outside the assembler.
- `verify.R <scratch> <sweep|walk> base reference` records actual complete
  native outputs. Repeat in fresh processes with `base check`. The same
  executable with arm and repetition reads the immutable reference after
  measuring. No hooks here or in the [timing protocol](../timing/protocols/cut56-assembly/protocol.md).
  The full public workflows check all 1,000 candidates, both training
  windows, lowest key among 500 exact ties, previous pair, 18 test scores,
  test seeds and ledgers, restored grid and both deterministic work digests.
  `trace.R <arm> <sweep|walk>` alone instruments the two sides of the bind.
  Its four byte counts are current working set, current private commit and
  their respective process peaks. Its times do not qualify anything.
- Fresh stores have distinct paths, live sweep IDs and UTC save/selection
  timestamps. Check their type, presence and applicable owner relationships
  before normalizing. Compare handle contents via run IDs, configs and
  reopened results. Only nonmissing engine, result and fill extraction
  times are zeroed after type and range checks. All keys and test run IDs
  remain exact. Clocks do not determine the expected facts. No historical
  wall time is used as an acceptance threshold. The later replay of the
  Cut 52 ws90-final attempt 2 through the unchanged timing checker passed.
  The shared protocol reader accepted both eight-pair cells. No A/A gate.
- During control development a quoted ranking expression was invalid.
  Use `desc(final_equity)`. The second sweep exposed the saved creation
  time and the issues view's live sweep ID. Both are now checked explicitly.
  These were development probes outside the registered measurements.

Both full-size reference and fresh-process check passed for each workflow
on ed259ed0. Row replay passed. The isolated first training bind increased
working set from 229,924,864 to 509,128,704 bytes. This is attribution only.

## Allocation decision

The [manual](../../../inst/design/manual/optimization_coding_style.qmd)
calls out per-candidate decoration. In collapse 2.1.8 source,
`src/data.table_rbindlist.c:245,520` counts rows and allocates the
target vectors. Use plain named records and one final tibble. No shared
mutable buffer across workers. The changed private worker result requires
H1. Keep input staging and the WS9b transport decision independent.

Starting with the same plain records, mixed to 1,000, five repetitions
per method. Median milliseconds and separate profiled R allocation bytes,
excluding construction of the inputs. Exact results passed on both versions.

| Assembly | collapse 2.1.8 | 2.1.9 | Rprofmem bytes |
| --- | ---: | ---: | ---: |
| Decorate each, bulk bind | 12.910 | 10.550 | 955480 |
| Explicit preallocated columns in R | 8.250 | 9.750 | 339040 |
| Bulk columns, decorate once | 3.323 | 2.902 | 527568 |

Explicit indexed writes allocate less here, but add an interpreted pass
over 46 fields per candidate. Bulk allocation wins on elapsed time and
avoids that pass. These are exploratory assembly costs. Installed workflow
speed and process memory require separate measurements.

## Installed result

Base `ed259ed09d3a11afc1d09ec6399ad7e741a5df32`, candidate
`f7ec41ef5a2b2ae4e6686081e2dfa8928ff63180`. Same Windows R 4.6.1
and current dependencies. All release performance comparisons used
High performance, affinity 0xFFFF and debug off. Use the existing
[shared runner and checker](../timing/runner.R) from the package root,
protocol `dev/bench/timing/protocols/cut56-assembly`, these two commits,
label `installed`. Pass the same protocol and the
[attempt directory](../timing/records/cut56-assembly/installed/attempt-1/session.csv)
to `check.R`. All 32 fresh slots passed in the prescribed alternating
order. No foreign R reported. No retry. Each cell had a single matching
work digest. Median seconds from [raw results](../timing/records/cut56-assembly/installed/attempt-1/raw.csv).

| Warm workflow | Base | Candidate | Ratio | Bound |
| --- | ---: | ---: | ---: | ---: |
| Five bars, 1,000 candidates | 12.988858 | 9.091327 | 0.699933 | 1.000 |
| Two training windows, 1,000 each | 32.589316 | 24.584571 | 0.754375 | 1.000 |

The experiment setup, selection and publication boundaries are in the
[protocol](../timing/protocols/cut56-assembly/protocol.md). These short
workloads amplify setup and collection. No claim about general fold speed.

The pinned installation passed `rows.R` with collapse 2.1.8 and 2.1.9.
The hook-free checks passed against both full native baseline objects.
Session and test IDs, keys, seeds, training, test rows and test ledgers
agreed. This includes the tie and previous-pair fallback. The mixed and
candidate evidence cases also exercise schedule, warnings, retention,
corruption refusals, candidate extraction and promotion. No changes to
the seed, hashes, version markers, admission, no-lookahead rules, fold,
storage, selection or public fields. The schema stays 134, saved sweep
10, identity 9 and sealed snapshot 5.

The only newly introduced candidate loop checks the private scalar
width and storage types in debug mode. In production the existing task
collection feeds one bulk allocation. There is no per-element frame,
table search, string conversion, JSON, second calculation, pairwise
validation or environment-held scalar write.

## Process memory

[All observations](process.csv) in execution order. Run `verify.R` in
a fresh process per row with the matching library and baseline reference,
three alternating pairs per workflow. `ps::ps_memory_info()` lifetime
peaks in bytes through return, before any explicit collection or comparison.
The separate cold clock starts before creating and reopening the snapshot
and ends with the same public return as the warm clock. Each of the 12
post-clock full native comparisons passed.

| Workflow | Cold seconds B / C | Median peak working set B / C | Median peak private B / C |
| --- | ---: | ---: | ---: |
| Sweep | 14.024 / 9.906 | 506298368 / 242360320 | 516018176 / 251527168 |
| Walk-forward | 32.833 / 24.851 | 554483712 / 323727360 | 570810368 / 338223104 |

All four medians fell. Separate `trace.R` readings of current working set
before and after assembly, bytes. No heap samples enter the process gate.

| Bind | B before / after | C before / after |
| --- | ---: | ---: |
| Sweep | 226828288 / 507109376 | 232108032 / 232587264 |
| Training 1 | 229924864 / 509128704 | 233594880 / 234082304 |
| Training 2 | 281534464 / 531976192 | 274837504 / 275230720 |

## Package verification

Installed from separate `git archive` exports. `R CMD build` rendered
26 guides, including sweeps and walk-forward. Windows R 4.6.1 and Ubuntu
24.04 WSL R 4.6.0 checked that same source tarball with
`R CMD check --no-manual --no-build-vignettes`, Suggests required and
debug enabled before load. Both returned status OK, examples and guide
checks passed. Windows 14,933 and Linux 14,928 assertions with no
failures, warnings or skips. The earlier development-mode skip for the
installed-parent case ran in package checks. `tools/debug-comparison.R`
agreed on all 63 outputs across 12 workloads. Help and teaching still
describe the same public tables. NEWS records the narrower improvement.

## H1 revision 3

[Recorded peaks](h1.csv), unrounded bytes. Private registration
`h1-rev3-56-ed259ed0`, SHA-256
`af9ef2664a516ea9880987eed983f6e22fa7ba2194d8487e65c68cb5129b7f31`.
Fresh builds of W1 on both arms, adapter repository d51ebe63. Same cold
verified root b66c3a9b, census and witness. Monthly 252-session momentum,
20/40, seed 1, two local workers. Same qualified observer and thresholds
as [Cut 55](../../identity/native-boundary.md#h1-revision-3). All 12 jobs
validated including descendants, reference economics and on-disk replay.
No other R processes observed. Original power plan restored.

| Median peak | Base | Candidate | Ratio | Bound |
| --- | ---: | ---: | ---: | ---: |
| Run parent working set | 1481773056 | 1369198592 | 0.924027 | 1.10 |
| Run parent private | 1782755328 | 1777147904 | 0.996855 | 1.10 |
| Sweep parent working set | 2550927360 | 2559193088 | 1.003240 | 1.10 |
| Sweep parent private | 2659491840 | 2586632192 | 0.972604 | 1.10 |
| Sweep job commit | 4458491904 | 4466659328 | 1.001832 | 1.10 |

Separately, median sampled summed working set 4102107136 / 4252618752.
Samples can double-count shared pages or miss peaks. Run elapsed medians
12.13 / 12.36 seconds, sweep 15.82 / 15.82. These memory trials do not
certify speed. Staged copy unchanged at 494801640 bytes, 11.098% / 11.078%
of job commit. Both cross the 10% referral line. Retain the existing
maintainer decision to investigate in WS9b. No transport change beyond
the returned container.

**Supplemental assertion failure and resolution.** Within each arm the
sequential, staged and current-dispatch records agreed. The cross-arm
comparison failed only for the two reproduction-key digests. Fresh builds
generate distinct snapshot IDs. The check removed the generated sweep ID
but still compared the snapshot ID in `R/sweep.R:673-676`. A shared
snapshot hash alone cannot imply equal reproduction keys.

The failed assertion was in the registered supplement (`parity.R`).
The assertion incorrectly required cross-build equality with unequal
input IDs. The measured work, registered input pins, economics, within-arm
dispatch comparisons and five independently replayed counters all passed.
The original supplement still exits with failure and is preserved as run.
The registration pins `parity.R` at SHA-256
`d9012a153aa4dadf33418ea05c067732ee058118bca68d9b634be2d93ce120bf`.
The supplement and fixed control both remove the generated source sweep
ID before the harness digests the key with `digest::digest`. These are
comparison digests for verification only.

In an additional unmeasured check, both installations independently ran
the sequential control on copies of the *same* verified base snapshot. The complete
reproduction keys (apart from the same generated sweep ID exclusion)
were identical with `num.eq = FALSE`. Setting only each key's
`snapshot$snapshot_id` to its own registered input ID reproduced both
original hashes and every other comparison field for both arms in all
three dispatch modes. This accounts for every difference without removing
snapshot identity or repeating any measured job. [Replay](keys.R) emits
[all six pairs of original and reconstructed digests](key-comparison.csv)
from the preserved private records. The shared-input digests agree across
arms. Every reconstructed digest matches its original. Future fixed-input
checks should share a sealed source or account for both registered IDs.

Read counts matched. Separate sampled working set / private MiB, B then C.
Diagnostics (204405 rows) 471.52 / 655.04 to 467.23 / 688.21, point (one)
491.62 / 519.16 to 499.75 / 536.69, history (228) 578.09 / 609.16 to
587.75 / 627.98. Retain reader costs in WS9. No relaxation of evidence.

## Review follow-up

[Multi-part strategy errors](condition.R) ran with debug off against
both pinned installations. A two-element custom condition message became
one failure cell containing both parts via `R/backtest-runner.R:25-47`.
Failure first, in the middle and alone kept all column lengths correct.
[Digests](condition.csv) of status, error class and message matched for all
three grids. The suspected supported-path regression did not reproduce.
No new check on the production candidate path.

The timed grids use default retention. Retained panels are verified
for correctness only. Their separate assembly and the residual fold
measurement stay outside these speed claims. H1's standalone run never
uses this assembler. Its lower observed working set is not attributed to it.

The governance scan initially found missing metadata on both review
records and incomplete itemization of the baseline evidence. After
correction `tools/governance-report.R` returned the same 2,085 historical
findings on 721 sources as the base on 718. No added or removed finding
when comparing by content apart from line movement.
