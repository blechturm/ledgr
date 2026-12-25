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

<a id="extension"></a>
## Public extension after review · F2–F4

Run `Rscript --vanilla <absolute-path>/probe_extension.R` on the same
build. The [extension](probe_extension.R) uses the same five bars. After
the first available SMA, target ten times the decimal weight or the first
list element. Sweep the SMA window, save, promote live, close, copy, verify,
reopen and promote under fresh IDs. All execution seeds and scores matched.

| Weight | Window supplied | Reopened input | Live → reopened final equity |
| --- | --- | --- | --- |
| `0.1` | `2L` | Both exact | 1,002 → 1,002 |
| `0.1` | `3L` | Both exact | 1,001 → 1,001 |
| `list(front=1, back=2)` | `2L` | `list(back=2, front=1)` | 1,002 → 1,004 |
| `0.1` | `c(window=2L)` | `n = list(window=2L)` | 1,002 → refused |

The two controls matched under `identical(num.eq = FALSE)` on parameters
and agreed on full fills and equity. The longer window changed timing.
The list remained a list. Reordering alone doubled quantity from one to two.
A named scalar, as returned by a single-bracket lookup in a named vector,
passed [feature resolution](../../../R/feature-parameters.R#L118-L136)
and both live executions. After [reopening](../../../R/sweep-persistence.R#L569),
promotion refused with `ledgr_param_non_scalar`. This is a loss of a
previously accepted input, independent of silent changes to trades.
These observations extend the public probe only. They do not expand
the isolated typed comparison or establish general decimal fidelity.
