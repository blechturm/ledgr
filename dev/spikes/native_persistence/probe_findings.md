# Spike 2 probe · Saving a candidate can change its trades

**Confirmed under [PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1).**
[probe.R](probe.R) exercised the current package with a named grid on
Windows R 4.6.1, ledgr 0.3.0, DuckDB 2.0.1 and yyjsonr 0.1.22. The
checked package has the same R sources as `54fc8c27`. Run `Rscript
--vanilla <absolute-path>/probe.R`. All files are disposable.

The same five bars, strategy and opening cash as the [identity study](../parameter_identity/README.md)
served all candidates. The strategy buys two shares for a list. Otherwise
it uses the first weight. Save the sweep, promote from memory, close and
copy the file, query its stored rows read-only, verify the copy, reopen
the sweep and promote by candidate ID with distinct explicit run IDs.

| Candidate | Live weights | Reopened weights | Sweep and saved final equity | Live → reopened promotion |
| --- | --- | --- | ---: | ---: |
| front | `c(front=1, back=2)` | `list(back=2, front=1)` | 1,003 | 1,003 → 1,006 |
| back | `c(back=2, front=1)` | `list(back=2, front=1)` | 1,006 | 1,006 → 1,006 |
| vector | `c(1,2)` | `c(1,2)` | 1,003 | 1,003 → 1,003 |
| pair | `list(1,2)` | `c(1,2)` | 1,006 | 1,006 → 1,003 |
| scalar | `1L` | `1L` | 1,003 | 1,003 → 1,003 |

Seeds matched. The front and pair quantities flipped 1 → 2 and 2 → 1.
The back candidate lost type even though its trade stayed the same.
The [writer](../../../R/sweep-persistence-schema.R#L153) had already
stored identical text within each pair. The [reader](../../../R/sweep-persistence.R#L568)
reconstructed one representation from each string, and [promotion](../../../R/sweep.R#L860)
passed it to `ledgr_run()`. A better parser alone cannot recover the input.
This reproduces the [review's F4](../parameter_identity/review.md) without
an ID collision. Verification and an unchanged displayed score cannot
establish that promotion executes the original parameters.
