# Preparation 20, review 1

Comparisons 1 and 2 are complete. Comparisons 1 and 2 found no unexplained change in their shared fields. Counts below use distinct keys and fields.

| Comparison by distinct key and field | Value agreements | Both missing | Attributed differences | Unavailable | Untested |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1. Stored values and 47 union keys | 2,358 | 566 | 1,910 | 15,179 | 0 |
| 2. Durable recovery | 206 | 46 | 0 | 0 | 0 |

1. Applied. Both-missing flags now separate absence from value agreements in both reports and the regenerated files.
2. Applied. K105, K107 and K108 stay in class 5 for absence only. Ten kinds move for ten fields of one failed-strategy row. Class 1 now has 18 kinds and class 5 has 29.
3. Applied. Of 47 recorded unions in 45 workloads, the product supplied two current unions through public precompute. Both differ at member and hash level. The other 45 were empty on the pin. The current empty-set control differs under Cut 55, LDG-3404, but current emptiness is unobserved because those recipes did not run.
4. Applied with the direction corrected. The review reversed the CSV columns. The [pin check](E:/ledgr-tmp/pin-port-all/prep20/review-1/pin/pin_check.csv) confirms 172240c4 and 68136c1c on the pin. The [current members](E:/ledgr-tmp/pin-port-all/prep20/review-1/unions/union_values.csv) start 22c6d365 and c67c5cfa. The reports quote LDG-3404 and cite the distinct producers.
5. Applied. Separate public pin precompute reproduced both original member sets and hashes. Both arms used ancillary hold and the original grid and declarations. No sweep ran.
6. Applied. Only two product comparisons count. The public empty-set control gives no workload credit.
7. Applied. [Scratch probes](E:/ledgr-tmp/pin-port-all/prep20/review-1/guards-verified/guard_observations.csv) stopped on a changed P&L value and a changed rule witness. A missing key was unavailable and a duplicate refused. All three recovery guards also behaved as expected.
8. Applied. The retained `failures` and `s2_cost_chain` stores lack commit IDs. All ledger columns and five equity columns match the `40343f75` captures. This binds values only. No preparation 6 log located identifies the writer of these folders.

Recovery preserved ledger and completion rows with zero further strategy calls. The [full report](direct_comparisons.md) and [maintainer table](maintainer_table.md#after-the-direct-comparisons) retain the outstanding scope. Comparisons 3 and 4 were not started.
