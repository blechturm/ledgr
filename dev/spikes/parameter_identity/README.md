# Spike 1 · Parameter identity and R types

**Green on the [revision 2 rule](charter_v2.md#L84).** The bounded typed
prototype preserved identity and restoration on the ten tested inputs.
Whole R serialization version 2 restored the values and economics but
failed the cross-version byte and re-encoding requirements.
The maintainer accepted the [independent review](review.md) framing.

## Observations

The [runner](runner.R) launched separate sending and receiving processes
on [Windows R 4.6.0 and 4.6.1](evidence/environment.csv) using the same
checked ledgr build at `54fc8c27`. R 4.6.0 warned about the 4.6.1 build.
The [in-memory observation](observe.R#L4) took `params_info$value` after
unchanged [strategy admission](../../../R/backtest.R#L176). Each receiver
ran the originals and both senders' decoded values with explicit distinct
IDs, seed 12 and one sealed five-bar snapshot. Compare full fills and
equity within each receiver. Only `weights` drove trades. For optional,
date, factor and mixed settings the extra fields are covered by value
and re-encoding checks alone. Their trades cannot establish fidelity.

- [Pairs](evidence/pairs.csv). Both arms distinguished reversed named
  weights and vector versus list. Each difference moved quantity from
  one to two and final equity from 1,003 to 1,006. `1:2` and `c(1L, 2L)`
  were the only equal construction pair. Both pass through the same
  integer conversion in the typed arm. This leaves equality policy open.
- [Exchange](evidence/exchange.csv). Both arms preserved R values,
  re-admission, fills and equity across both directions and same-version
  repeats. Only byte 10 differed for every cross-version base comparison,
  matching the writer patch version in the header. Each receiver wrote
  its own version back. No bytes were removed. The typed arm reproduced
  every source byte. Neither candidate was used for package identity.
- [Implementation](encoding.R). Base uses binary XDR and no hooks. The
  typed prototype uses tags, big-endian lengths and numbers, ordered names
  and UTF-8 strings. The first fork rejected nested NULL, Date and factor.
  Explicit handling restored those inputs, including unused factor levels.
  This cost about 60 lines for a narrow trusted domain. The encoder has
  no POSIXct, ordered-factor or matrix support. These and non-ASCII text
  were untested. The comparison never required changing admission.

## Cost observations

The named vector occupied 139 base and 56 typed bytes. The nested settings
occupied 333 and 220. In one `profile` run on 4.6.1 the nested case took
3.3/1.5 µs for base encode/decode and 159/150 µs for typed encode/decode.
`Rprofmem` reported 9,224/1,072 and 920/272 bytes per call respectively
(2/1 and 4/1 counted allocations). Small allocations can escape this
counter. Medians of five warmed batches per operation, separate from execution,
give local scale only. No ranking or end-to-end speed claim.

## Implications and reproduction

Demote successful reads as proof of stable identity. Discard the prototype
as a production reader. No package code was removed. The [RFC](../../../inst/design/rfc/README.md#native-representation)
can use the type, order and header observations. It still owns equivalence,
supported types and whether JSON has one compelling role. No conclusion
about untrusted files, other operating systems, R versions beyond this
pair or [storage](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order).

[PARAM-1](probe_findings.md) stays open. [Derived IDs](../../../R/run-registration.R#L20)
can reuse the affected hash. [Grid admission](../../../R/param-grid.R#L253)
checks JSON and keeps the inputs. [Feature checks](../../../R/precompute-features.R#L233)
hash JSON directly while [preparation](../../../R/precompute-features.R#L542)
takes the admission hash. [Saving](../../../R/sweep-persistence-schema.R#L153)
encodes both parameter lists, [reopening](../../../R/sweep-persistence.R#L568)
parses them and [promotion](../../../R/sweep.R#L860) passes them to a new run.
The [selection record](../../../R/promotion-context.R#L260) encodes them again.
The [Spike 2 probe](../native_persistence/probe_findings.md) confirmed
that promotion after reopening can trade differently.

Use the recorded versions and locale, R library paths visible to both
children and Windows R under `ProgramFiles`. Run `Rscript --vanilla
<absolute-path>/check.R` and repeat with `gut`. For fresh evidence use
`runner.R <absolute-output-directory> [profile]`.
The [checker](check.R) reproduced all three CSVs unchanged. The
[gutted decoder](worker.R#L16) sorted weights by name on read.
[Exchange line 22](evidence/exchange.csv#L22) changed from one share
and 1,003 to two shares and 1,006. Value, re-encoding, fills and equity
checks failed. Both runs left package scope unchanged.
