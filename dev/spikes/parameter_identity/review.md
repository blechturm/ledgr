# Spike 1 · Independent execution review

**PASS with findings. No execution blocker.** Fresh Claude CLI Fable 5.2,
high effort, Type 1, round 1, 2026-12-22. Condensed by Codex from the
independent review of [Spike 1](README.md) at `e628ff75`. The maintainer
accepted the Codex-drafted [framing](../../../inst/design/rfc_cycle.md#briefs)
on 2026-12-22. The [charter verdict](charter_v2.md#L84)
holds on the ten inputs. Two design questions return `NEEDS_TYPE_2`.

**Independent reproduction.** Claude ran [check.R](check.R) normally and
with `gut`. The first reproduced all three CSVs. The second exited 1 on
[exchange.csv line 22](evidence/exchange.csv#L22). Sorting named weights
after decoding changed quantity from 1 to 2 and equity from 1,003 to
1,006. Value, re-encoding, fills and equity differed. Both invocations
reported unchanged package scope. R 4.6.0 warned about the 4.6.1 build.

## Nonblocking findings

1. **F1 · Equal values.** Only [one equal pair](worker.R#L63) was exercised,
   `1:2` and `c(1L, 2L)`. Both go through [integer conversion](encoding.R#L25).
   This gives limited evidence about construction routes.
2. **F2 · Admitted domain.** The [typed prototype](encoding.R#L9) does
   not cover all shapes the [current encoder](../../../R/config-canonical-json.R#L145)
   handles. A timestamp parameter is a plausible example. POSIXct,
   ordered factors, matrices and non-ASCII text were outside the exercise.
3. **F3 · Economic sensitivity.** The [strategy](worker.R#L39) reads only
   weights. The optional, date, factor and mixed settings have direct value
   and byte checks. Their economic comparisons cannot detect damage to
   the additional fields.
4. **F4 · Reopened promotion.** Prioritize [saving](../../../R/sweep-persistence-schema.R#L153),
   [decoding](../../../R/sweep-persistence.R#L568) and then
   [promoting](../../../R/sweep.R#L860) under PARAM-1. Changed trades on
   that path are a hypothesis, not a demonstrated second defect.
5. **F5 · Inventory.** The links are accurate but need roles. [Grid admission](../../../R/param-grid.R#L253)
   checks JSON and keeps the inputs. [Feature preparation](../../../R/precompute-features.R#L542)
   takes the admission hash while [validation](../../../R/precompute-features.R#L233)
   hashes JSON directly. Saving encodes both parameter lists, reopening
   parses them, promotion passes the restored values into a run, and the
   [audit record](../../../R/promotion-context.R#L260) encodes them again.

**RFC handoff.** Decide whether to bound admission or expand the type
domain, and which equalities justify reuse. Claude raised signed zero as
an untested challenge to default `identical()`. The result says nothing
about removing headers, redesigned JSON or a safe shared-file reader.

**Verification limits.** Claude did not independently verify profiling,
the first fork, build provenance or the commit object. Codex separately
verified the reviewer designation in `e628ff75`, matched the installed R
databases, DLL, DESCRIPTION and NAMESPACE to the WS95 check installation
and compared its R sources to `54fc8c27` ignoring line endings.
Timing and allocation figures remain descriptive executor observations.

**Reconciliation.** [The inventory](README.md) qualifies F1–F3 and maps
F5. The [subsequent probe](../native_persistence/probe_findings.md)
confirmed F4. Both questions remain open for the
[representation RFC](../../../inst/design/rfc/README.md#parameter-decisions).
