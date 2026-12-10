# Cut 38: bounded fact-plane work (LDG-3334)

Use the shared timing runner and checker on the registered maintainer
host: High performance, affinity 0xFFFF, debug off, same R and libraries
for both arms. Baseline is c3e0d4af (product code f147b19b; feature engine
09e335e5). Before any product edit run the same-build A/A on that commit.
Compare it with the installed candidate once. Each window is twelve
alternating fresh-process pairs per cell; do not drop or retry slots.

The matrix, workload and host bindings are exactly those of
cut36-feature-inputs-1. Retain the same registered fixture manifest and
verified-open warm lifecycle (verification, experiment setup and
disposable store copying outside the clock). The unchanged workloads
file is frozen in this protocol; neither the private manifest nor the
store enters the repository. The per-slot sidecar gives whole-process
peak working set, sampled after the call. Keep both windows separate:

| Workload | Durable run | Three-candidate serial sweep |
| --- | --- | --- |
| Sharadar, one returns-252 feature | full and short (2024-01-02) | short |
| Dense, fixed basket, 100 x 756 | all | all |

Use process wall seconds. For a cell let A/A noise be the median
absolute paired difference in milliseconds. Use the median paired
difference and median of pair-wise percentage savings; do not divide
the marginal medians to obtain the gate statistic. The short Sharadar
run must save at least 2.5% and more than its own A/A noise. The median
slowdown in any other cell may not exceed its own A/A noise. Report
memory per cell as baseline/candidate medians and paired change/spread;
a median paired increase above the median absolute paired A/A memory
difference is returned to the maintainer before retention. There is no
carried memory exception. A timing miss, tie, contradictory record,
output mismatch or invalid harness result reverts the candidate and is
reported, not retried. The shared harness bounds are validity-only
sentinels. The cut's checker owns the materiality decision.

Use dev/bench/v0_2_3_cut38_fact_intervals/check-pairs.R after the runner.
Correctness, output digests and phase attribution use untimed, separate
slots; they do not contribute to any timing result.
