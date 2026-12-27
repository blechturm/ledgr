# WS113 · Verification batch experiments

**Recommendation.** Neither fork meets the [repeatable speed criterion](probe_findings.md).
Keep both out of production. The lifetime fork merits consideration if
peak memory becomes the objective. These are exploratory component clocks.
No gate, exception, identity change or claim of cut readiness.

## What ran

Windows R 4.6.1, DuckDB 2.0.1, installed `5359b7d3`. [Fork](fork.R)
copies installed closures into a disposable environment. It changes SQL
at one seam per comparison. Read the [summary](evidence/summary.csv),
[observations](evidence/times.csv) and [first-range plans](evidence/plans.csv).
Numbers below are median seconds and maximum process working set in MiB
before EXPLAIN. Times include block capture on both sides. The peak
includes fixture setup and loaded packages. No paired gate or noise estimate.

| Component | Installed | Fork | Peak installed → fork |
| --- | ---: | ---: | ---: |
| W1, default | 4.248 | 4.267 | 538 → 539 |
| W1, one thread | 5.920 | 5.898 | 558 → 559 |
| Lifetime file, default | 1.259 | 1.253 | 592 → 474 |
| Lifetime file, one thread | 1.851 | 1.681 | 689 → 596 |
| Sparse, ordered / interleaved | 1.166 / 1.254 | 1.192 / 1.252 | 696 → 598 / 710 → 641 |
| Matched, ordered / interleaved | 1.356 / 1.395 | 1.361 / 1.392 | 759 → 652 / 771 → 680 |
| Wide, ordered / interleaved | 1.771 / 1.885 | 1.745 / 1.966 | 968 → 797 / 973 → 831 |

1. **Bars.** All ordinary counts plus the 5,481,906-bar section including
   planning. Keep timestamps in preflight because they define range
   boundaries. Reduce five numeric checks to a typed flag in each block.
   Single-thread count time fell from 165 to 95 ms. Total time improved
   in round one and regressed in round two. Default was slower in both.
   The prototype also repeats counts on small sections to preserve
   validation. Reject it without trying to optimize that fallback.
2. **Lifetime.** Time the planned 800k section only. Sort encoded keys,
   then join on those bytes to a second identical range. The 400k window
   shrank from 127.5 to 9.2 MiB on the retained file. The join restored
   the width and the ordered aggregate still produced 129.3 MiB
   at default threads and 129.2 MiB at one. Peak fell on every shape.
   The one-thread file saved 170 ms but sparse
   ordered rows slowed in both rounds. The old sparse gap remains.
   Synthetic cases use the prior [width controls](../../bench/cut57/README.md#lifetime-width),
   one thread each, with constant timestamps and varying IDs.

## Reproduce and inspect

With the installation on R_LIBS, run `Rscript --vanilla check.R` using
the script's absolute path. It reruns [nine cases](cases.R), diffs
[the oracle and fork answers](evidence/cases.csv), guards package scope,
then disables the numeric flag. This gut returned hashes for first-block
infinity and last-block NaN where ledgr refused. Valid roots and all
captured blocks matched. These are targeted witnesses, not exhaustive
proof of malformed-input parity. Nothing removed from ledgr. Demote
both speed hypotheses, retain the memory observation.

For component replication run `Rscript --vanilla measure.R INPUTS SCRATCH`
with the retained Cut 57 inputs CSV and a new scratch path. [Driver](measure.R)
launches [one process](run.R) per arm and round, reversing order in round
two. Two W1 calls or three lifetime calls per process. The first matched-key
late run was a pilot before the other cells, retained in round one. Treat
that cell as unbalanced. [Comparison](compare.R) diffs all block positions,
counts and digests, including 549 W1 and 80 lifetime blocks per call,
before summarising. It also checks the previous synthetic section digests.
All checks passed. Private blocks, paths and SQL stay in scratch.

## Independent review

Type 1, PASS. Claude CLI authentication had expired on both requested
models. A fresh Codex reviewer ran the checker including the gut and
diff, recalculated all 20 summary rows and reviewed the SQL and decision.
No private inputs or timing reruns. Corrected the wide interleaved peak
rounding and labelled thread-specific aggregate sizes. The executor also
reproduced the synthetic answers on Windows DuckDB 2.0.0 and 2.0.1 and
Ubuntu R 4.6.0 with 2.0.1. WS113 remains open.
