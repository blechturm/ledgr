# Cut 33: snapshot startup evidence

## LDG-3328: installed cold attempt 1

2026-12-07. Windows R 4.6.1 and DuckDB 2.0.1. The source and measured
harness commit was `f5930476`; the installed arms were release rule 4
`71d2684c` (schema 127) and candidate rule 5 `f5930476` (schema 128).
The protocol is [cut33-snapshot-1](../../timing/protocols/cut33-snapshot-1/protocol.md).
The host used the registered High performance plan and `0xFFFF` mask;
the original plan and affinity were restored. Non-default thread slots
used the protocol's harness-only setting on both arms. Every cold slot
measured a fresh public forced-open; no in-process repetition.

[Aggregates](cold-attempt-1.csv): 12 alternating fresh-process pairs per
selected cell in each window, 144/144 slots successful for A/A and for A/B.
The shared checker validated both records. `check-pairs.R` rejected
adoption. A/B paired change is candidate minus base; the peak columns are
medians of the process high-water working set measured before disconnect.
Sharadar arms used separately sealed disposable stores from the same
canonical build and source fingerprint. Store paths and vendor rows are
not part of this record. Raw windows are retained locally under
`.scratch/ws14-cut33/f5930476-cold`, with attempts and observations in
separate directories as required by the protocol.

- Sharadar at one thread: no loss, 3.288 s paired median saving against
  88.585 ms A/A noise; median peak also fell. Four threads are report-only.
- Default Sharadar: 6.074 s paired median saving, but median peak rose
  by 76.896 MiB; the memory condition requires no increase.
- Tiny bars: the A/A window is valid but 14.403 ms noise exceeds the
  5 ms calibration limit. The observed 20.157 ms slowdown is descriptive,
  not a binding slowdown verdict. Tiny facts passes both conditions.

Neither miss is waived. No new cold attempt or dependent ticket was started.

## One-thread growth companion

[Aggregates](growth-attempt-1.csv) for the same installed source commits:
66/66 fresh opens, three observations per arm and size, effective threads
one. From medians at the endpoints, candidate exponents were 0.8950
(instrument-major bars), 0.9725 (date-major bars) and 0.6978 (ordinary
facts). Rule 4 exponents were 0.9536, 0.9594 and 0.9706 respectively.
All three rule-5 exponents are below 1.10. End-of-operation spill bytes
were zero in all slots; they do not prove zero transient spill.

One-thread time disclosure: the synthetic date-major medians were slower
for rule 5 by 2.5 ms at 1M, 5.3 ms at 2M, and 68.7 ms at 5M bars
(5.2001 to 5.2689 s). The 5M median peak fell from 842.2 to 714.3 MiB.
The three-observation growth companion has no per-size A/A calibration;
these timing deltas are descriptive, separate from the installed Sharadar
one-thread result. Raw data is retained locally in
`.scratch/ws14-cut33/f5930476-growth`.

## Correctness checks on the measured candidate

On Ubuntu 24.04 (WSL), the installed `f5930476` pins reproduced with
DuckDB 2.0.0 and 2.0.1. On Windows R 4.6.1, all four focused topics passed
with both versions: snapshot identity and verification, bar validation,
open and trust, and current persistence format. The installed debug
comparison was identical for 11 workloads and 49 outputs; `R CMD build`
succeeded without building the vignettes or manual. The growth pass
resolves the scaling condition from the focused source review.

The ordinary full suite and R CMD check on the final admission candidate,
hosted CI and the fixture and private end-to-end economic comparison are
not claimed by this record. The current candidate is not admitted.

## Maintainer-authorized bounded pass

The maintainer requested one correction and an affected-gate rerun after
`a720dfdf`; the first miss is not waived. Tiny fresh-open traces on the
registered host settings put about 30 to 32 ms in the initial rule-5
hash versus 11 to 12 ms for rule 4. The connection opener cost about 53
ms in both arms. Rule 5 spent around 4 ms constructing qualified names,
8 to 9 ms on catalogue checks, 4 ms counting, and 7 ms executing its
ordinary sections on tiny bars. These are inclusive, exploratory stage
clocks, not binding timing slots.

The default-thread memory peak rose during the key-only window sort of
the full bar axis. Probes of 300k and 200k physical caps and moving bars
before facts did not fix the high-water peak. `8217e462` leaves the cap
at 400k and finds boundary groups with prefix counts, then sorts the
second keys only in those groups. It quotes the catalogue once, returns
empty section digests with counts, and uses the same ordered binary
list without a row-number window for one logical block. No code change
to the rule marker, hash bytes, engine checks, key/type validation,
thread policy or proof lifetime. The scalar catalogue metadata variant
did not help and was not kept.

[Focused review](../../../../inst/design/ledgr_v0_2_3_spec_packet/code_review_3328_bounded.md):
Claude found no product defect and found one test coverage gap. `41e0dccf`
restores warm hostile-operator coverage through the single-key and
composite batch paths. A clean-context confirmation returned PASS. The
installed `8217e462` product passed the focused Windows current checks,
Windows floor pins and both Ubuntu pins. Debug off/on is identical on
11 workloads and 49 outputs. The amended hostile-operator file also
passed on the installed Windows candidate. A scratch witness matched
the independent R root on 21,000 DATE- and text-keyed fact rows per
table at both 10,000- and 20,000-row cap settings.

[One-thread growth rerun](growth-attempt-2.csv): all 66 fresh slots
completed on rule 4 (`71d2684c`) and revised rule 5 (`8217e462`). The rule-5
endpoint exponents are 0.8648 for instrument-major bars, 0.9374 for
date-major bars and 0.7007 for ordinary facts; all pass the 1.10 limit.
Rule-4 exponents are 0.9459, 0.9551 and 0.9705. End-of-operation spill
samples are all zero, not a proof of no earlier spill.

No revised one-thread wall median is slower in these synthetic series.
At 5M date-major bars, rule 4 takes 5.1988 s / 841.5 MiB and revised rule 5
takes 4.1400 s / 387.9 MiB. The revised boundary-plan median is 0.0498 s
(prior rule-5 attempt: 1.1452 s). The smaller bar fixtures can still use
more peak memory than rule 4; the size-specific figures are in the CSV.
Raw data is retained locally in `.scratch/ws14-cut33/8217e462-growth`.

[Installed cold attempt 2](cold-attempt-2.csv), Windows R 4.6.1 and DuckDB
2.0.1, compared exact releases `71d2684c` and `41e0dccf` using the same
separately sealed inputs. The registered disposition reference is
`maintainer-bounded-pass-after-a720dfdf`. The shared checker validated
both windows: 96/96 slots each, twelve alternating fresh-process pairs
per cell. Both default arms used 16 DuckDB threads, and the explicit
one-thread arms used one each. The two tiny calibrations were both below
5 ms; thresholds and the host mechanism are unchanged.

- Default Sharadar passes: 6.200 s paired median saving against 39.859 ms
  A/A noise, with median peak down from 1393.68 to 1301.46 MiB.
- One-thread Sharadar has no loss: 4.254 s paired median saving against
  26.850 ms A/A noise; median peak falls from 1379.92 to 1119.23 MiB.
- Tiny facts passes: 3.467 ms faster, with A/A noise of 2.321 ms.
- Tiny bars is the sole timing miss: 14.534 ms paired median slowdown
  exceeds the 10 ms limit, with a valid 2.663 ms A/A calibration. The
  first attempt was inconclusive for that cell; its descriptive paired
  slowdown was 20.157 ms. Attempt 2 is a measured miss, not a noise miss.

Raw windows are retained locally under `.scratch/ws14-cut33/f5930476-cold`
as `aa/attempt-2` and `compare/attempt-2`, with matching `-2-observations`
directories. The four-thread, dense report-only, and warm cells were not
retimed in this bounded pass.

After `0b5b0f76`, the maintainer accepted the measured tiny-bars miss for
the exact `41e0dccf` product. The user-visible cost is about 14.5 ms on one
tiny cold open, 4.5 ms beyond the gate. The 10 ms threshold remains in
force and the CSV still records the miss. This exception is not admission
and does not waive package checks or end-to-end economic parity.
LDG-3329 has not started.

## Admission verification on `41e0dccf`

An exact Git archive built and installed under Windows R 4.6.1 for
`R CMD check --no-manual --no-build-vignettes --ignore-vignettes`, with
the ordinary tests running under `LEDGR_INTERNAL_DEBUG=1`. Both build
and check passed; the check ended `Status: OK`. Across 77 ordinary test
files, testthat reported 8,084 passes and zero failures, warnings or
skips. Vignettes and the manual were outside this local check. The
unabridged logs are in the local `pinned-41e0dccf/check/ledgr.Rcheck`
directory under `.scratch/ws14-cut33`. R 4.6.1 and DuckDB 2.0.1 were
used for the economic comparison. See the hosted CI record below for the
subsequent branch checks.

The exact new installed build refused a schema-127 fixture with
`ledgr_store_rebuild_required` (cause `older`) and a current-format
fixture whose snapshot marker was 99 with
`ledgr_snapshot_hash_rule_unsupported`.

The rule-4 and rule-5 arms use separately sealed stores from the same
inputs. For Sharadar, the earlier schema-128 native adapter rebuild
matched the v004 canonical build ID and input fingerprint of the rule-4
arm. This admission check copies the already rebuilt stores, resets only
the publication envelope on separate seal witnesses, and runs public
`ledgr_snapshot_seal()`; both arms reproduce their own expected roots on
both fixtures. Forced opens and the research workloads use other fresh
copies so a seal cannot warm their first verification. Source stores
are not changed. Private files and detailed logs stay on E:.

On the public 100-instrument, 756-session dense fixture, both arms
completed the run, all three sweep candidates, and all 26 walk-forward
folds. 138 of 168 surface digests match directly. The other 30 were
checked field by field after validating and normalizing generated IDs;
877 compared fields match exactly. Clocks are reported separately from
economic values. The checks verify that sweep locators point to their
own sweep, test score labels point to the correct fold's test run, and
ledger event IDs are their run ID plus event sequence. Train labels,
event sequence and payloads, selected candidates, weights, cash, fills,
equity, trades, and other compared values are not normalized. The R
digest uses ordered typed column vectors, not printed rounding.

On Sharadar, both arms completed all 26 walk-forward folds. Their first
comparison matched the same 138 directly comparable surfaces, and the
field-level comparison of derived identifiers and outcomes matched all
953 fields. Both exact installed arms completed a single non-windowed
run and all three full-history sweep candidates; retained sweep returns
and closed trades and the full run's public economic tables matched.

[Admission aggregates](admission-parity.csv) retain seal, forced-open,
run, sweep and walk-forward clocks separately by fixture. The Sharadar
run/sweep values in this file are from the full-window companion. These
are descriptive clocks from concurrent verification, not the paired
performance gates in `cold-attempt-2.csv`. The economic scripts and
comparator are retained in the local `.scratch/ws14-cut33` directory
as `economic.R`, `economic-diagnose.R`, `seal-copy.R` and
`check-economic.R`; only aggregate evidence is committed.

### Rule-5 identity deltas

The direct format changes are the snapshot root, its
`hash_rule_version` (4 to 5), store schema (127 to 128) and format
fingerprint. The root feeds `data.snapshot_hash` and `config_hash`,
root-bearing feature/precompute reuse identity, the walk-forward
`experiment_hash`, `session_id` and generated fold test-run IDs.
Configured feature fingerprints and the algorithms that consume the
root did not change. The standalone parity run has an explicit run
ID that stays fixed; its configured identity still consumes the new
root. LDG-3329 changes none of these identities.

The normalized economic surfaces account for the observed root and
identifier differences: sweep provenance's `snapshot_hash`,
walk-forward `session_id`, fold `test_run_id`, test-score
`candidate_label` derived from that ID, and fold ledger `run_id` and
`event_id`. Generated unsaved `sweep_id` in retained returns and
trades was checked against its own sweep before normalization; it
is a per-invocation locator, not evidence of a rule-5 ID change.
Wall-clock fields and the selection timestamp are operational
metadata, not identity deltas. The comparator found no other
unmatched fields on the declared economic surfaces.

## Hosted CI and formatting correction

The [first full run](https://github.com/blechturm/ledgr/actions/runs/47944850796)
on `c291456d` passed Windows, Ubuntu release, Ubuntu R 4.6.0 and the
minimal-dependency check. It failed the blocking formatting job on five
brace findings in the SQL encoder and the reference-test helper. The
maintainer accepted LDG-3328 on 2026-12-08 with that block to fix.
`571a81d4` adds only the required braces and whitespace; both files have
identical non-brace R parse tokens to the reviewed `41e0dccf`. No change
to rule-5 bytes, SQL statements, refusals or thread policy is intended.
Local formatting passed on all 229 files, and the 77-file debug-on
checkout suite passed. Its installed-only worker regression was skipped
locally as intended and covered by the installed checks.

The [corrected full run](https://github.com/blechturm/ledgr/actions/runs/48035135221)
passed on `6f8e7012da12b10bc2489b646e5b22875365996e`: formatting,
Windows release, Ubuntu release with coverage, Ubuntu R 4.6.0, and the
minimal-dependency check. On 2026-12-08 the maintainer's acceptance and
instruction to merge after green CI admitted that exact commit as the
LDG-3328-only comparison arm for LDG-3329. The 10 ms tiny-bars limit
and the recorded miss are unchanged; this is not Workstream 61 close.

## LDG-3329 warm comparison

Installed `6f8e7012` versus `2bed4a34`, on rule-5 stores with proof
already verified. The A/A and comparison windows each completed all
96 slots, 12 pairs per cell; the shared checker validated both records.
Only aggregate results are reported here.

| Workload | Base median (s) | Candidate median (s) | Paired saving | A/A noise (ms) | Paired saving (ms) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dense run | 1.721 | 1.700 | 0.77% | 26.5 | 13.2 |
| Dense sweep | 2.225 | 2.220 | 0.41% | 10.4 | 8.9 |
| Sharadar run | 10.263 | 10.172 | 1.05% | 102.5 | 111.3 |
| Sharadar sweep | 11.166 | 11.137 | 0.46% | 127.8 | 51.2 |

The registered keep rule was not met. Only the Sharadar run exceeded
its A/A noise, and no cell reached 5%. Median process peak working set
changed from 446.2 to 451.8 MiB (dense run), 295.7 to 294.9 MiB (dense
sweep), 1,532.2 to 1,516.0 MiB (Sharadar run) and 1,336.7 to 1,331.6 MiB
(Sharadar sweep). This record measures `2bed4a34`, not the subsequent
shared-reader refactor at `f9523726`.

On 2026-12-08 the maintainer accepted keeping the shared checked reader
for maintainability despite the 5% miss. This is a candidate-specific
exception, not a pass or a threshold change. Independent code review,
requested before merge, passed on the first review. Final verification
and the separate dense and Sharadar reprofiles are in the
[final-candidate record](final-reprofile.md). The final warm Sharadar
durable-run slowdown was outside this exception and remains a miss. See
the [two direct results and separate maintainer disposition](final-reprofile.md#direct-sharadar-follow-ups-and-maintainer-disposition).
