# Where the Cut 55 training peak appears

On the existing 1,000-pair walk-forward fixture, `probe.R` ran the installed
product in separate debug-off R processes, C then B. It sampled stacks and
large allocations and observed the process around task preparation and each
training window. No forced collection during the trial. Decimal MB.

| First training window | B before Cut 55 | C after Cut 55 |
| --- | ---: | ---: |
| Working set at entry | 221.0 | 220.4 |
| After preparing candidate tasks | 237.2 | 237.4 |
| At training exit | 234.4 | 503.3 |
| Session lifetime peak | 386.9 | 534.2 |

The first separation precedes scoring, test execution and session publication.
The two R heaps reached similar high-water marks. A 50 kB allocation filter
missed the culprit. The stack samples also implicated row creation, including
tibble name handling. Both are leads, not a conclusion from a single profile.

The cheaper check was to run a standalone 1,000-candidate sweep. The first
matched pair reproduced the increase without any session or grid publication
(239 to 483 MB peak). That justifies isolating the shared result assembly.
See [the investigation](README.md) for phase attribution, smaller allocations,
mixed outcomes and the bounded comparison.
