# PARAM-1 · Different inputs reuse the same completed run

**Open v0.3.0 release blocker, 2026-12-22.** Run
`Rscript --vanilla <absolute-path-to-probe.R>` with ledgr installed.
[probe.R](probe.R) ran on `release/v0.3.0` at `54fc8c27` with R 4.6.1,
ledgr 0.3.0, DuckDB 2.0.1 and yyjsonr 0.1.22 on Windows. The probe
creates a disposable sealed snapshot of one instrument, five bars priced
10 through 14, opening cash 1,000 and zero costs.

Each pair holds the strategy and snapshot fixed. Execute A and B under
separate IDs, repeat A under its own ID, then request B under A's ID.

| Pair | A and B supplied as `params$weights` | Strategy uses |
| --- | --- | --- |
| Order | `c(front = 1, back = 2)` and `c(back = 2, front = 1)` | First element by position |
| Type | `c(1, 2)` and `list(1, 2)` | Two shares for a list, one otherwise |

In **both pairs**, fresh A bought one share and ended at 1,003. Fresh B
bought two and ended at 1,006. A under A returned 1,003. **B under A also
returned 1,003 without refusal.** Both the stored parameter hash and
configuration hash matched within each pair. The recorded parameters were
`{"weights":{"back":2.0,"front":1.0}}` for both orders and
`{"weights":[1.0,2.0]}` for both types.

[Parameter admission](../../../R/strategy-provenance.R#L35) retains the
original R value and hashes its encoding. [Canonicalization](../../../R/config-canonical-json.R#L168)
sorts named vectors and converts them to lists. The [fold](../../../R/fold-loop.R#L444)
can observe distinctions that the [configuration hash](../../../R/config-hash.R#L1)
loses before the [reuse check](../../../R/run-registration.R#L81).
The two inputs already agree as encoded text before hashing.

The defect is demonstrated for committed runs. Impact on feature parameters,
sweeps, promotion and walk-forward needs tracing. This probe neither chooses
an encoding nor defines all equivalent R values. Until repaired, use a fresh
run ID when changing inputs. That avoids this reuse path but cannot repair
lost provenance.
