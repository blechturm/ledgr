# WS90 memory diagnosis

**Both [original failures](README.md#paired-h1-resource-check--fail) stand.**
The registered median peak private commit ratios were 1.132087 for a
single run and 1.139224 for the two-worker tree, against 1.10. The new
observations isolate a transfer overlap in the sweep and a variable
late crest in the run. They do not establish an extra large R allocation
introduced by Cut 52 or rule out a change in how long memory stays live.

## What moved in the original twelve trials

MiB, base `19c05266` against candidate `22613550`. Each entry is one
trial. The sample percentile and second largest sample describe the shape
of a trace. Neither replaces a maximum or changes a gate.

| Observation | Base | Candidate |
| --- | --- | --- |
| Run maximum | 1484.7 / 1277.5 / 1261.4 | 1304.4 / 1524.6 / 1446.3 |
| Run second largest | 1314.9 / 1264.4 / 1251.5 | 1268.3 / 1307.2 / 1266.5 |
| Run OS lifetime high by last observation | 1736.4 / 1720.1 / 1916.1 | 1799.1 / 1650.6 / 1694.8 |
| Sweep tree maximum | 3347.2 / 3729.8 / 3747.6 | 4249.0 / 3740.9 / 4249.3 |
| Sweep tree sample p95 | 3190.7 / 3230.9 / 3205.2 | 3183.0 / 3217.8 / 3186.9 |

**Run.** Late maxima occurred at sample 51 of 56 on base trial 1 and
48 of 53 and 49 of 55 on candidate trials 2 and 3. Every other maximum
was by sample 15. The single largest observation in each of those late
trials exceeded the next largest by about 170–217 MiB. The OS recorded a
higher peak than the sampler on all six runs and a lower median on the
candidate. This is evidence of sensitivity to sampling phase. It does
not distinguish longer lifetimes from a different sampling alignment.

**Sweep.** Compare consecutive observations around candidate trial 1's
peak. Order the two largest children by size at each tick. The small
1.3 MiB descendant is included in totals.

| Sample | Parent | Larger child | Smaller child |
| --- | ---: | ---: | ---: |
| 31 | 2399.1 | 1026.1 | 154.3 |
| 32 | 2458.2 | 1127.4 | 662.2 |
| 33 | 1437.2 | 984.6 | 622.7 |

Trial 3 repeats the pattern one sample earlier. At trial 2's peak the
parent was 2458.1 MiB but the two large children were 662.1 and 619.4.
An individual child also reached 1126.8 MiB at the base trial 1 tree
peak, when the parent was already down to 1435.6. A high individual
worker footprint is shared. Its overlap with the parent's high point
matters. The sampler reads processes successively, so a summed sample
cannot prove an instantaneous maximum.

## Where the allocations occurred

I traced two fresh processes per build per operation on disposable W1
copies, with two fresh daemons in each sweep. Each of the eight summaries
matched its original arm's first trial except the excluded elapsed time
and power-plan annotation. This includes run fills and equity hashes,
sweep equity and trade counts, input root and installed commit. No
launcher, gate scores or timing comparison. The diagnostics used the
ambient power plan (recorded as other), with other host work allowed.

| Profile scope | Profiles | R allocations of at least 4 MiB per process | Cumulative MiB per process |
| --- | ---: | ---: | ---: |
| Run parent | 4 | 119 | 1110.8 |
| Sweep parent | 4 | 116 | 1111.0 |
| Sweep daemon | 8 | 15 | 497.0 |

The exact size histogram matched across all profiles within each role.
104 of the large parent allocations included `ledgr_hydrate` on their
stack (`R/history-prepare.R:51-70`). Cumulative allocation is not live
memory. Rprofmem omits native allocations and this cutoff omits small
ones. Tracing itself can change collection and scheduling.

- Run parent private memory at fold exit was 1496 / 987 MiB on base
  and 1305 / 1501 on the candidate. At finalization exit it was
  1496 / 1035 and 1271 / 1467 respectively. The OS high was already
  reached at verified snapshot open in three profiles. It rose during
  the fold in the fourth. The late crest can precede finalization on
  either build. The data do not support blaming the audit or removing a
  finalization check (`R/backtest-runner.R:688-734`).
- Before the parent sent shared history its OS highs were 1617–1700
  MiB. After the call they were 2441–2513 MiB across the four sweeps.
  `R/sweep.R:352-366` stages the data before submitting candidates.
  `R/parallel-workers.R:402-422` sends them via `mirai::everywhere()`.
  Each daemon had already reached 1128 MiB by entry to
  `ledgr_history_worker_stage()` and held about 622 MiB there, before
  validation or provider construction (`R/history-substrate.R:158-194`).
  Seven large allocations totaling 417.1 MiB per daemon came through
  `collect_aio`. Later fold highs can exceed that earlier peak. Do not
  add independent high-water marks across processes.

**Disposition.** Keep both misses open. A 152-byte larger staged object
cannot by size alone explain the observed gap. Keep the 11.105% transport
decision with the maintainer and the transfer investigation in WS9.
The highest-value follow-up would measure the duration of simultaneous
send and receive buffers, then isolate native versus R memory within
the late fold if needed. No evidence here justifies forced garbage
collection, rewriting the transport or relaxing verification. Only a
correction or an explicit exception with a visible limit and routed
follow-up can resolve a miss under the
[release contract](../../../inst/design/contracts.md#contract-verification-release-gates).

## Private reproduction

Windows x64 R 4.6.1, DuckDB 2.0.1, debug off. Use the private WS90
directory D containing `common.R`, `h1/h1_worker.R`, original `records`
and pinned `base` and `final` installs. Run from a neutral directory
outside a Git tree. B is this benchmark directory. P is a new private
output directory. All paths absolute. Do not publish the inputs or logs.

- Set `H1_DIAG_WORKER_DIR=D/h1`, `LEDGR_EXT_LIB=D/ARM/ext` and
  `R_LIBS=D/ARM/lib;D/ARM/ext` with the same R 4.6 user library.
  Use `ARM=base` then `final` for each pair. The final library is
  the candidate. The earlier preliminary directory named candidate
  has a different commit.
- Run `Rscript --vanilla B/memory-diagnosis.R D/ARM/lib D/ARM/input/build-state.json STAGE P/diagnostic-ARM-STAGE-LABEL`.
  Pairs in order were run/a, sweep/b, run/b, sweep/c. The script injects
  observers into a process-local copy of the private worker. It samples
  current and lifetime private bytes at function boundaries and profiles
  large R allocations. The original worker and records are unchanged.
- Run `Rscript --vanilla B/memory-summary.R D P`. It recomputes original
  sample maxima, checks them against the recorded peaks, verifies each
  profile's summary and prints aggregate counts and stage observations.
  Two exploratory setups are excluded. The first worker observer failed
  before transfer because its callback was out of scope. An early run
  with the preliminary candidate was rejected on the commit check.
  Both remain separate from the matched profiles and certification data.
