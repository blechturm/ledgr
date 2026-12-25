# Reuse probe · Can a recorded candidate be replayed independently?

2026-12-22 · Windows R 4.6.1, checked ledgr 0.3.0 at package sources
`54fc8c27` (unchanged at `c4393f9c`), DuckDB 2.0.1. Debug on.
Run `Rscript --vanilla <absolute-path>/probe.R` in a fresh process.

[probe.R](probe.R) took the [existing grid and five sealed bars](../native_persistence/probe.R#L4-L33)
through a live sweep, master seed 12. On the same calendar, direct
`ledgr_run()` with the picked params, feature params and execution seed
under a fresh explicit ID matched `ledgr_promote()` under another ID
on full fills and equity, using `identical(num.eq = FALSE)`. Front and
back ended at 1,003 and 1,006. Vector and list also ended at 1,003 and
1,006. This gives an economic reference without relying on today's lossy
saved candidate reader. It does not exercise promotion from a repaired file.

As an extra strategy argument on a one-share run, typed double NA refused
with `ledgr_invalid_strategy_params`. Integer NA, empty character, NULL,
empty list and Date ran. Keep admission limits visible. Do not coerce a
refused case to pass. The [library probes](../parameter_identity/prior_art.md)
covered header handling and typed columns separately. Their combination
on effective candidate records remains open.
