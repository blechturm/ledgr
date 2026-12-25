# Dependency inventory · Before the writer comparison

Source at `54fc8c27`. Search `R/` for `yyjsonr::` and the four [imports](../../../NAMESPACE#L296-L301).
Ten qualified calls sit in two files. Nine configure options or implement
[readers and writers](../../../R/config-canonical-json.R#L12-L99). One
[validates the store fingerprint](../../../R/store-gate.R#L128-L131).
No additional bare imported call was found. A wider search for
`canonical_json(`, `ledgr_json_read`, `ledgr_json_write` or
`ledgr_canonical_json_encode` touched 56 files including definitions and
comments. These are source matches, not invocations or deletion estimates.

| Current purpose | Consequence of native records |
| --- | --- |
| [Reconciliation](../../../R/fold-engine.R#L79), [selection](../../../R/promotion-context.R#L228), [saved inputs](../../../R/sweep-persistence-schema.R#L153-L154), [inspection and completion](../../audit/ws11a/json/README.md) | Typed records displace the ordinary writer and parser. Keep raw source evidence where required. |
| [Strategy admission](../../../R/strategy-provenance.R#L35-L55), [grid validation](../../../R/param-grid.R#L253-L254), [state comparison](../../../R/strategy-state.R#L118-L119) | Replace serialization as a validity or equality test with the accepted native input rule. |
| [Configuration](../../../R/config-hash.R#L2), [signals](../../../R/indicator.R#L310), [feature keys](../../../R/precompute-features.R#L233), [grid labels](../../../R/param-grid.R#L145), [walk-forward](../../../R/walk-forward-identity.R#L5), [random seeds](../../../R/rng.R#L23) | Audit each identity and seed rule. A byte change can alter random draws. Replacing the config writer alone leaves other encoders. |
| [Facts](../../../R/availability-facts.R#L1611-L1632), [sealing](../../../R/snapshot-hash-sql.R#L7-L31), [recovery](../../../R/derived-state.R#L42-L63) and store gate | Replace embedded text and exact re-encoding checks together. Preserve verification and classed refusals. Version the store. |
| [Instrument metadata](../../../R/snapshot_adapters.R#L216-L229), [fact provenance input](../../../R/availability-facts.R#L1778-L1796), [SQL error translation](../../../R/snapshot-hash-sql.R#L50-L68) | Decide external text admission and the error transport explicitly. A writer alone cannot provide these readers. |
| [Dependency record](../../../R/strategy-provenance.R#L61), [package import](../../../DESCRIPTION#L29) | Reconcile provenance and package metadata with the final dependency set. |

No independent need for this particular library emerged **if** these
consumers move to native contracts. Today removing just the import breaks
them. Retaining a private formatter still requires changing ordering,
type preservation and hash input, testing formatter upgrades and keeping
the direct dependency. Native output instead puts framing, endian rules,
string lengths and type tags under ledgr maintenance. Both need versioned
identity semantics. This is a source inventory, not a proof of removal.
