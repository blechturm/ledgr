# Cut 38: bounded fact-plane work (LDG-3334)

Baseline `c3e0d4af` (R and src equal to `f147b19b`); preregistration
`1962d7d0`; candidate `b9a257e8` (`18379c2e` changed the two helpers,
then the focused test gave the inclusive-end fault an assertion rather
than a secondary error). The direct path writes clipped half-open
ranges to its local state matrix; the original comparison loop is
canonical. The one-row terminal route finds the first hit in the
resolved full-prefix mask. Cutoffs, priority, sparse segments, carry,
full history and all store boundaries are unchanged.

## Exactness and identity (acceptance 1-2)

- Both installed builds pass the two added assertions groups
  (21 expectations). Contiguous versus reverse/repeated requests,
  clipped bounds, ties, late overwrite, missing-plane class/message,
  and a resolved barrier after a correction agree. Use
  `cut38-focused-oracle.R` in the local research scratch directory
  with each installed library and the ordinary test file. The
  inclusive-end fault fails seven interval assertions (and downstream
  terminal assertions); endpoint/length-only proof fails two interval
  assertions; raw-first terminal start fails two terminal assertions.
  No injected fault raised a setup or assertion-evaluation error.
- The frozen repaired feature pin passes separately on both arms:
  694 cases, 99 refusing on the pin, 52 declared differences and
  12,051 baseline/candidate observations byte-identical. Neither
  observed equality nor a new pin substitutes for the pin check.
- `dev/feature_parity/identity_check.R --mode=changed-engine`: 155/155
  identities equal; `09e335e5` -> `ecf366fe` only. Old precompute
  refuses with `ledgr_precomputed_engine_mismatch` at zero strategy
  calls. The old run opens with 30 equity rows, the old saved sweep
  keeps its recorded marker, and the candidate's new saved sweep
  rereads with `ecf366fe`. Census replacement proof passes 323/162
  (reachable/bound); just six source locations changed in the CSV.
- Two baseline repeats versus one candidate on each of the five
  matched cells. All three durable cells: 191/195 identical columns
  across 13 surfaces, including ordered stored events, fills, equity,
  completion, diagnostics and run config. The four named clocks
  already differ within baseline: run_provenance/created_at_utc,
  run_telemetry/elapsed_sec, run_telemetry/updated_at_utc, and
  runs/created_at_utc. Both sweeps: 43/45 exact across candidate rows,
  retained returns and retained trades; only t_engine and t_results
  vary on the baseline. Verify the generated sweep key within each
  arm's retained tables, then exclude only that process/time key;
  all candidate keys and retained values remain compared. This
  untimed sweep parity arm requests retention; the timed sweeps use
  the registered scalar workload unchanged.

The scratch launchers `cut38-verify.ps1` (focused, outputs),
`cut38-output-arm.R` and `cut38-output-check.R` live in ledgr-research
`.scratch/sd2-ledgr-spikes/`. The independent pin is Cut 37's preserved
pin record; neither private result rows nor manifest paths are committed.

## Registered timing and memory (acceptance 3)

120/120 slots in each window, twelve alternating installed-build
pairs per cell, shared checker and frozen `check-pairs.R` both pass.
Use protocol `cut38-fact-intervals-1` with the registered local host,
same R 4.6.1 and DuckDB 2.0.1, debug off, High performance, affinity
0xFFFF. The store is verified before the clock. In scratch,
`run-cut38-window.ps1 -Mode aa` was completed before product edits;
`-Mode gate -Candidate b9a257e8` completed once, with no retries.
See [aggregate-only paired inputs](paired-slots.csv). Signed time
saving denotes faster when positive; peak change is candidate minus
baseline. Differences and ratios are paired medians, not differences
or ratios of marginal medians.

| Cell | Wall saving | Paired time saved | A/A time noise | Peak change | A/A peak noise |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sharadar full-history run | 2.26% | 386.9 ms | 90.8 ms | -141.8 MiB | 13.2 MiB |
| Sharadar short-window run | 3.25% | 294.6 ms | 63.0 ms | -214.9 MiB | 24.8 MiB |
| Sharadar short-window sweep | -0.51% | -48.1 ms | 103.0 ms | -45.5 MiB | 6.1 MiB |
| Dense run | 0.36% | 6.2 ms | 11.6 ms | +6.2 MiB | 9.4 MiB |
| Dense sweep | 0.14% | 3.1 ms | 19.9 ms | -0.5 MiB | 2.5 MiB |

The short-window run beats 2.5% and its A/A noise (11/12 pairs faster).
The other four cells have no slowdown beyond their own noise. No cell
requires a memory disposition; the dense run increase is smaller than
its A/A memory variation. The paired peak spread is in the recorded
240 aggregate slots, not a single lucky peak. Keep on the preregistered
rule. This does not claim a Sharadar sweep speedup or a dense win.

## Retained-build verification and reprofile (acceptance 4)

The installed ordinary suite in debug 0 and debug 1 passes with
627 tests and 8,119 expectations each, no failures, errors or skips.
`tools/debug-comparison.R` reports `DEBUG_COMPARISON_IDENTICAL` (11
workloads, 49 outputs). Blocking formatting lint checks 229 files
with zero findings. `R CMD build --no-build-vignettes` and
`R CMD check --no-manual --no-build-vignettes` finish with exit 0.
The packaged tests pass 8,119 expectations; no errors or notes.
The two warnings are the same as Cut 36's build without built
vignettes: files in `vignettes` and package vignettes.

The [separate attribution samples](stage-attribution.csv) from
`cut38-reprofile.ps1 -Candidate b9a257e8` are untimed-gate probes:
short Sharadar materializer 0.47 -> 0.37 s, terminal reader
0.57 -> 0.45 s, feature inputs 0.99 -> 0.89 s. These stacks overlap
and cannot be summed. The total feature function is 2.09 -> 2.04 s.
In dense, the total feature function samples at 0.04 s both ways;
an absent stack bucket is unsampled, not proof of zero work. Publication
is 0.33 -> 0.33 s on Sharadar and 0.22 -> 0.22 s on dense. No grid
measurement or saving is claimed. The macro-plan grid measurement is
the next separate step after this outcome and review. WS3 receives
the affected point-in-time peer cells before certification.

Seven-shape walk over both changed functions:

1. **One-row frame per element, bound at the end.** No frame or new
   collection; the state remains one typed matrix.
2. **Full-table subset inside a loop over ids.** No new lookup; the
   existing per-instrument offsets and selected fact rows remain.
3. **Per-element parsing or formatting where a vectorised call
   exists.** The original cutoff conversion is still once per
   materialization and no timestamp or string is parsed in a loop.
4. **Per-row JSON on repetitive strings.** No JSON or new hashing.
5. **Work computed and discarded, or recomputed on every call.**
   Replaces full comparison masks per visible row with a once-per-call
   proof and direct range writes, and the one-row terminal hit matrix
   and sort with a first match. No cache or verification bypass.
6. **Quadratic validators.** No new validators over fact pairs;
   the original visibility, precedence and coverage rules remain.
7. **Scalar writes into an environment-held vector.** The matrix
   is local and preallocated, written by index across contiguous
   ranges; no shared, environment-held or by-reference buffer.
