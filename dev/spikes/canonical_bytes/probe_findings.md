# Spike 3 probe · Where experiment identity loses information

Run `Rscript --vanilla <absolute-path>/probe.R` with the [Spike 2 build](../native_persistence/probe_findings.md).
[The probe](probe.R) committed two runs through `ledgr_run()` on the same
sealed five bars with the same strategy, seed 12, SMA window 2, opening
cash 1,000, zero costs and distinct explicit IDs. After warmup the strategy
used the first element of a named list. The [public extension](../native_persistence/probe_findings.md#extension)
had already shown order loss during promotion.

| Live weights | Quantity | Final equity |
| --- | ---: | ---: |
| `list(front=1, back=2)` | 1 | 1,002 |
| `list(back=2, front=1)` | 2 | 1,004 |

**A common input is available.** In both cases the current
[identity projection](../../../R/config-hash.R#L5-L63) from the live
configuration preserved the strategy and feature inputs under
`identical(num.eq = FALSE)`. Only `strategy_params` differed at the top
level. Current [canonicalization](../../../R/config-canonical-json.R#L169-L189)
produced the same UTF-8 bytes for both projections. The recorded configuration
hashes also matched. This extends PARAM-1 to a pair of named lists.

**Separate storage from identity.** For each run, `config_hash(bt$config)`
and the default `digest` call on the canonical string both reproduced the
stored configuration hash. Direct SHA-256 on its UTF-8 bytes with
`serialize = FALSE` produced a different value. [Run registration](../../../R/run-registration.R#L12-L18)
stores a separate configuration whose text also differed from the identity
input. Hashing the text in the run row would change the question.

**Boundary for the comparison.** Five JSON-labelled fields remained in
this projection, including the cost and risk plans, alias map and copies
of both parameter sets. [Configuration construction](../../../R/backtest-config.R#L236-L244)
and [parameter fields](../../../R/backtest-config.R#L289-L297) show why.
Encoding the whole current payload would charge both arms for existing
JSON and already-derived identities. Use the same native slice of a live
projection for both. This probe exercised only today's package. It
measured neither candidate and changed no stored rule.
