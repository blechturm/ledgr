# Stage 4 probes · Where different requests share a result

2026-12-22 · [PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1)
remains open. Current package and unchanged Spike 2 projection only.
Windows R 4.6.1, checked ledgr 0.3.0, DuckDB 2.0.1, yyjsonr 0.1.22.
Checkout `c4393f9c` has the same package sources as `54fc8c27`.
With that installation on the R library path, run `Rscript --vanilla`
followed by each absolute script path below. Use `LEDGR_INTERNAL_DEBUG=1`
before startup, then `0` for the two package probes. These are observations,
including caught errors. Judge the printed outcomes, not process exit alone.

## Reuse and precomputation

[probe_stage4.R](probe_stage4.R#L21) uses the [five sealed bars](../native_persistence/probe.R#L4),
cash 1,000, zero costs and seed 12. Run A twice, request B without an ID,
then force fresh B under a unique ID. Every legitimate A repeat matched.

| Changed input | Shares A / B / fresh B | Final equity A / B / fresh B |
| --- | --- | --- |
| Reverse named weights or change vector to list | 1 / 1 / 2 | 1,003 / 1,003 / 1,006 |
| Reverse top-level fields, read position 1 | 1 / 1 / 2 | 1,003 / 1,003 / 1,006 |
| Both weight changes separately in indicator params and direct capture | 1 / 1 / 2 | 1,003 / 1,003 / 1,006 |
| Scalar 3 → 4 in strategy, indicator params or capture | 3 / 4 / 4 | 1,009 / 1,012 / 1,012 |

All failing pairs had equal config hashes and default IDs. In all four
[custom indicator cases](probe_stage4.R#L43) the indicator and feature-set
hashes also matched. Fresh B swept to 1,006. With A's precomputation it
returned 1,003. A with its own payload matched. Both scalar indicator
controls refused A's payload for B with `ledgr_precomputed_feature_mismatch`.

## Routes, classes and draws

- [Grid paths](probe_stage4.R#L77). For `list(z = 1, a = 2)`, frame and
  strategy grids delivered `a,z` and 1,006. Crossing either, using a named
  grid or running directly delivered `z,a` and 1,003. Starting with `a,z`
  yielded 1,006 on all sweep routes. Reversal retained each route's label
  and seed. The strategy reads `params[[1L]]` and ignores draws.
- [Values](probe_choices.R#L13). Direct, named and strategy routes retained
  factor and UTC POSIXct live. Frame columns refused both. Each class shared
  an ID with its text equivalent. Reopened named candidates promoted as text,
  moving 1,006 and 1,009 respectively to 1,003. Nested `w$risk$max` worked
  directly and through named promotion (1,012). The strategy constructor
  refused the list column. Positive and negative zero kept distinct IDs and
  promoted to 1,003 and 1,015. The rule deliberately reads the reciprocal.
- [Feature names](probe_choices.R#L40). `2L` versus `c(window = 2L)` changed
  both run IDs. SMA kept `sma_2` and its feature-set hash. BBands changed
  all four engine ID suffixes and the set hash. The strategy held flat.
- [Draws](probe_choices.R#L58). With `base + ctx$pulse_seed %% 5L`, red and
  blue yielded 1,005 and 1,013 in either row order. Holding the label and
  effective value fixed, frame and named routes gave seeds 1590891810 and
  1650992014 and equity 1,007 and 1,011. Separate single-label walk-forward
  runs shared train seed 920105104 and test seed 562121889.
- [Walk-forward](probe_choices.R#L85). One two-day train and two-day test
  fold. Field reversal reused the same session and test ID, buying one
  share against two on a verified clean copy. With both labels on identical
  inputs, nine of 27 pending score keys repeated. DuckDB aborted. Read-only
  counts after close showed one run, zero sessions and zero scores. Changing
  blue's base to 2 gave one run, one session and 27 scores.

[Spike 2 selective reads](../native_persistence/probe_stage4.R) restored
both records exactly with `num.eq = FALSE`, including out-of-order fields,
a named mixed numeric list, integers, partial names, decimals and both
zero signs (reciprocals −Inf and Inf). One local database, debug on.
No new codec, cross-platform, hostile-file or performance claim.
