# WS113 · Ordering a bounded bar batch

Role: record, non-binding component evidence.
Status: consolidated, both alternatives rejected for this purpose.
Receiver: [LDG-3425 evidence](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
Authority: [Spike charter](probe_findings.md) and [WS113](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md).

**Red under the [charter stop rule](probe_findings.md).** Both forks
preserved the observed answers but lost time and raised peak memory in
both thread settings. Keep the installed ordering. Stop before wider
facts. No gate retry, waiver, product change or claim of cut readiness.

## What ran

Windows R 4.6.1, DuckDB 2.0.1, installed `5359b7d3`. Each [fork](fork.R)
changes only the batched bar section in a private environment. The
[public cases](evidence/cases.csv) compare unmodified installed roots,
captured block payloads, counts and digests against both alternatives.
The first boundary attempt read an empty binding list before R evaluated
the query. Forcing SQL construction first fixed that harness error.
No design or package change was needed.

On the existing W1 store the [driver](profile.R) launched a [fresh process](measure.R)
per arm, round and setting. Two calls each, reversing execution order in
round two. [Comparison](compare.R) checked every section digest and all
549 ordered block numbers, counts and hashes against the first installed
arm. Private rows, parameters and digests stay in scratch. These clocks
include range planning and block capture on each side. They exclude
common preflight and all other sections. Process peak includes setup,
measured before EXPLAIN. No A/A or complete verified open here.

| W1 bars, 5,481,906 rows | Median seconds, default / one | Planning ms, default / one | Peak MiB, default / one |
| --- | ---: | ---: | ---: |
| Installed | 4.110 / 5.388 | 30 / 80 | 538 / 557 |
| Order then slice | 9.251 / 9.582 | 50 / 85 | 1,943 / 1,909 |
| Logical boundaries | 4.711 / 5.733 | 305 / 1,085 | 925 / 688 |

[Raw calls](evidence/times.csv), [summary](evidence/summary.csv) and
[first range plans](evidence/plans.csv). Default used 24 threads.
The plans confirm removal of the payload window. Slicing replaces it
with one ordered aggregate and an expensive UNNEST of the transformed
list (0.354 s default on the first range). Logical boundaries use the
installed prefix planner at 10k instead of 400k and balanced comparisons
within each physical range. That raised planning cost especially at one
thread. Subtracting each call's planning time before taking medians,
boundaries still lost at default (4.406 vs 4.080 s) and saved at one
thread (4.667 vs 5.303 s). The first plan alone does not explain the
default loss. Operator bytes are not process peaks. No extrapolation to other
DuckDB builds or wider evidence.

## Inventory and reproduction

With the focused installation on R_LIBS, run `Rscript --vanilla` with the
absolute path to [check.R](check.R). It reruns [run.R](run.R) in scratch,
diffs the public CSV and checks the package and design tree against their
entry state. Gut the first order key in both forks. All five multi-prefix
fixtures then change payloads and roots for both forks. A single prefix
is insensitive to that reversal. NaN, mixed time and number errors and
duplicate keys refuse before the seam. These are preflight controls.

For the private comparison, give `profile.R` the retained Cut 57 inputs
CSV and a fresh scratch directory, then give `compare.R` that directory
and an existing output directory. Neither command runs the release gate.
Demote both forks to research evidence. Delete no production checks.
Retain the installed 400k bound and 10k blocks. The original WS113
losses and noisy tiny calibration remain open.

## Independent review

Type 1, PASS. Fresh Claude Code Opus 5.6 at high effort, brief drafted
by Codex for the maintainer. The reviewer reran the public checker,
reproduced the gut and diff, and reconciled the retained component
figures. Private block comparisons and the build pin remained executor
evidence. Range mismatch refusals inside the seam were not injected.
Added the planning split and version reporting after review.
