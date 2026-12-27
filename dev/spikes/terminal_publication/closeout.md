# Inconclusive · retain current publication

The [charter](README.md) requires credible time and memory neutrality as
well as parity and a smaller dependency surface. A shallow handoff worked.
The small paired sample cannot resolve durable execution cost. No product
extraction recommended for v0.3.0.

**What moved.** core.R and fork.R reuse the installed compiled-body recipe,
replace the single terminal call and move all helpers at R/fold-loop.R:843-1149
together. P1-P5, transaction and event bound are unchanged. The new function
can see 37 list entries and the handler instead of the full hashed frame.
They include the close plane, context indices, movements, captured blocks,
mark records, completion inputs and diagnostic columns. No book, strategy,
live plan, provider, stage closure or equity record crosses. The function
has namespace parent and returns no reference to the view. Its output sink
is deliberately writable. This is narrower access, **not fewer logical
dependencies**. Maintaining a second field inventory has a real cost.

**What matched.** [Observed rows](evidence/parity.csv) from eight cases.
Exact R equality on the two arms' nine ordered stored tables, batch lengths,
status and pulse counts, applicable public results, completion, reopen class
and retained sweep rows, trades and returns excluding clocks. Same sealed
file copied before execution, same run ID, one product-generated sweep ID
supplied to both arms because sweep.R:1202-1210 includes wall time. Action,
rejection, P1/P2/P3 stops, 3-pulse prefix, and 65,792 fills in 65,278 + 514
rows agreed. Failure on append two left zero events, equity and completion,
one exception diagnostic. A sweep always requests Inf (sweep.R:1722), so
the finite memory prefix uses the same handler directly. No fictitious
sweep persistence rollback. Both arms refused P3 reopen. See the [audit](../../audit/m1/README.md).

**Paired medians in milliseconds.** A is the original cluster, B the
extraction. Differences are computed per pair. Noise is the largest absolute
difference in two A/A controls, not a threshold.

| Workflow | A publication | B minus A | A/A noise | A total | B minus A | A/A noise |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Run cold | 294.8 | -7.1 | 42.5 | 1995.6 | -73.4 | 153.9 |
| Run warm | 294.7 | +1.0 | 54.1 | 1219.8 | +49.8 | 154.7 |
| Sweep cold | 20.0 | -0.2 | 4.8 | 1262.6 | -70.2 | 122.5 |
| Sweep warm | 19.7 | -5.0 | 3.8 | 468.6 | -59.8 | 47.4 |

Four alternating pairs on 8 x 257. Warm run total differences ranged from
-56.6 to +89.9 ms. All four warm sweep pairs favored B. Across workflows,
paired median process peak changes ranged from -6.24 to +0.11 MB, vector
peaks fell 67-105 kB. In the two allocation pairs whole-workflow recorded
allocation rose 360-1320 bytes. No whole-buffer copy signal. Process peaks
are cumulative, jobs shared a host with Cut 58 tests, and one shape cannot
bound native or wide-workload costs. See [measurements](evidence/measure.csv).
These are diagnostic observations only. WS3 should separate terminal writes
and validation from earlier setup in its own clocks.
