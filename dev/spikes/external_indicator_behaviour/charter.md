# Spike 1 · External indicator behaviour

**Question.** Which tested external outputs contradict the history or
mathematical assumptions ledgr would make by accepting their native
series directly?

**Prerequisite answered.** [The probe](probe_findings.md) passed each
backend's SMA through a sealed run. Series arithmetic reached the pulse
and changed a strict decision. A fresh call can also miss a tie.

**One seam.** Call each installed backend on the same synthetic OHLCV
facts in its own R process. Compare each output to its own earlier
prefix, changed past and fresh start. Check mathematical identities
where independent of conventions. A recursive series may retain state
within a segment. Preserve differences in missingness, initialization,
domains and backend conventions. Separate strict predicate changes
from actual ledgr trades. Use the existing compatibility screen as
the starting point. Limit the investigation to ten representative
indicator families, with no attempt to certify a catalogue.

**Kill condition.** Stop and recharter if the observed rows cannot be
aligned with the supplying bars and selected output unambiguously.
Otherwise report counterexamples and the limits of negative results.
An observed failure is evidence, not a reason to discard a provider.

No production changes, performance comparison, policy change, new
backend integration or proposed repair. The result informs the next
calculation experiment and the external indicator RFC. Follow
[the spike protocol](../../../inst/design/spike_protocol.md).
