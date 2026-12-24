# Spike 2 · External calculation strategy

**Question.** What does replacing one native call per contiguous segment
with independent native calls per ready bounded window change in
provider agreement, mathematical checks, decisions and cost?

**Prerequisite answered.** [The probe](probe_findings.md) exercised both
forms through the shipped custom interface. The direct matrix shortcut
did not produce independent means. A new execution engine is unnecessary.

**Boundary.** Vary only the rows passed to a provider. Preserve native
arithmetic and output selection. Compare the same provider on the same
inputs. Measure the two reference agreements independently. Record domain
exceptions, seeding, restarts, actual trades or refusals and phase cost.
Use separate cold and warm clocks where measuring sealed workflows.
Vary tick prices and offsets as requested in the [Spike 1 review](../external_indicator_behaviour/review.md).
Keep recursive history intact. No tolerance, preferred answer or
production change. [F7](../../../inst/design/rfc/README.md#external-indicator-contract)
belongs to the maintainer's RFC.

**Kill condition.** Stop and recharter if the two arms cannot be given
the same admitted, correctly aligned observations up to the decision
without changing calculator semantics. A provider returning an invalid
value, refusing an input or missing a mathematical tie is a finding.
This is a diagnostic comparison under the [spike protocol](../../../inst/design/spike_protocol.md),
not a performance gate or catalogue certification.
