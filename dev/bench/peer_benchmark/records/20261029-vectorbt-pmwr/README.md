# Optional vectorbt versus PMwR dense diagnostic

**Current budget disposition:** the maintainer approved Python2000 on2026-10-29;
the earlier source-cap stop is cleared. Independent scoped review passed after
correction; full-suite integration and current headline timing remain pending. Historical stop/attempt records below are preserved.

Maintainer requested an additional vectorbt measurement,2026-10-29.
Native qualification exists before timing: small and large control JSON/CSV
come from actual native forks. Small scratch diff is empty; actual same-bar
execution corruption is detected. The large cash/equity paths are exactly
identical; holdings/decisions/fill keys/quantities match, reported journal
prices do not. No full-trade-equivalent ratio will be published.

Runtime source will be frozen before controlled measurement; planned reviewer
is independent Codex /root/ws4_review. See suite/protocol.md optional section
and the concrete file-plan allocation. Five isolated process pairs per engine,
cold/warm with all full results and fresh signals/books. Native classes own
all fills/accounting. Core vectorbt1.2.0/Numba only; optional Rust/PRO absent.
Raw captures remain under TEMP/ledgr-vectorbt-*; TEMP is
C:/Users/maxth/AppData/Local/Temp. Common normalized inputs use the same
public-simulation seed20260530 and fixed500x1260 fixture as the original suite.
The required six-peer suite/105 denominator and outstanding WS4 repetitions
are unchanged. New pair window precharges11200 seconds against the same14400
second dense budget, with no automatic retry. Product/frozen dense sources
and oracles remain unchanged. This is internal preliminary evidence.


## Stop disposition: timing INCONCLUSIVE, native qualification passes

The controlled8ebe2ac5 pair window stopped at the first PMwR postflight:
background CPU1.484024623 cores exceeded the fixed one-core limit. No other R
process or affinity violation was reported. One pair is host_invalid and
nine slots explicitly unrun; zero clocks are promoted. stopped_window_1
retains the complete status/session/failure metadata and an honest zero-valid
summary. No subsequent timing window is launched automatically.

A full Python-budget audit found the initial allocation omitted714 lines of
already planned suite work. Current575 plus that allocation gives1289 against
the accepted1200 cap (the optional full estimate would give1370). The maintainer
has been asked to allow1400; no increase is assumed. R stays1498/current,
2000/full-cut forecast; PS522 and non-R Qmd155 stay within their caps. There
has been no independent optional-diagnostic close review; request it only
after budget disposition, as the spike protocol requires.

The Python checker now handles empty measurements without invented zero
runtimes. Trace-only vectorbt intent-index extraction is conditional; native
rule/economic outputs are unchanged. No measured existing library, required
assignment, product R/src, frozen oracle or pre-C1 baseline was changed.
The native reported journal-price difference remains classified; no speed
ratio, winner or publication-ready comparison is claimed.

### Executed commands and evidence

Shared runner: suite/run_suite.ps1 -DiagnosticPair vectorbt, with -Mode qualify
(or -Mode measure once the host is reserved), the separate -Python executable,
new -Out directory and cumulative -PriorLaneSeconds. Raw small and large
qualification directories are TEMP/ledgr-vectorbt-qualification-2 and
TEMP/ledgr-vectorbt-large-qualification-1. The first stopped API-extraction
trial remains TEMP/ledgr-vectorbt-qualification-1.

Checker: suite/python/vectorbt_check.py --raw <qualification-directory>
--out <new-directory> [--scratch <new-directory> --gut] [--measure <raw-window>].
The recorded small scratch diff is empty. The gut executes the actual native
same-bar variant; its fills/hash differ from the proper next-open control.
The checker protects package/design source and uses exactly the frozen numeric
contract. Source/environment pins and native workflow links are in protocol.md.

The claimed2008 PMwR date was not substantiated; the oldest entry found in
https://cloud.r-project.org/src/contrib/Archive/PMwR/ is dated2018-10-28.
That is archive evidence, not a claim about the project's first development.


## Maintainer-authorized retry: five valid pairs per framework

The maintainer said "lets try again" on2026-10-29. This authorizes one new
execution attempt with the existing code/thresholds; it does not silently
increase the global Python cap or close the original WS4 lane. Runtime6abce650,
raw TEMP/ledgr-vectorbt-measured-6abce650-retry1, precharged11212.1608375
seconds against the original14400-second lane budget, including the first
failed12.1608375-second pair window. Both windows remain separate; no clocks
are pooled, replaced or silently discarded.

All10 new processes complete: five pairs per framework,20 valid arm clocks,
zero host violations/censors/unrun slots. Existing collector confirms every
native financial control, and its recomputed qualification controls match
the committed qualification_large/controls.json exactly. Cash/equity/holdings
and decisions match across frameworks; native reported journal prices do not.
The disjoint label stays same decisions only; no trade-equivalent ratio.

| Framework | Warm median seconds | Cold median seconds |
| --- | ---: | ---: |
| PMwR1.3-0 | 0.260000 | 6.058735 |
| vectorbt1.2.0/Numba | 0.178938 | 6.946035 |

Measured_retry1 holds exact clocks, min/median/max summaries, session/attempt
metadata and a static report/figure from observed data. Cold is process-cold,
not empty disk/Numba cache; warm recomputes MA/signals and constructs a fresh
native portfolio, materializing all four output surfaces. Five repetitions
support these workload-specific observations, not a language-wide claim.
Source-cap disposition, independent optional-comparison review and full-suite
integration remain pending. No new implementation or helper was added for
the authorized retry. Original six-peer/105 scope and WS4's missing clocks
remain unchanged; the earlier host failure is not rewritten.


Rendered static evidence: [standalone Quarto HTML](../../reports/20261029-vectorbt-pmwr/peer_comparison.html).
It renders the committed measured_retry1/report.md and embedded observed
figure without running/installing a benchmark. It labels independent review
and integration pending. Both numerical medians and absence of remote runtime
resource attributes were checked after render.


Maintainer budget amendment,2026-10-29: "python also gets 2K" authorizes a
cumulative2000-line Python cap. The recorded full forecast1289 has711 reserve;
R stays2000. This clears only the source-budget blocker. It neither accepts
this optional comparison nor relaxes timing/host/review requirements or
changes the required peer/assignment set.


## Independent optional review and report correction,2026-10-29

Independent clean-context Codex /root/optional_pair_close_review returned
CHANGES_REQUIRED for two presentation findings, preserved in
cut3_workstream4_optional_review.md: the visible HTML must disclose that all
five historical repetitions ran PMwR first, and the generator must render
actual attempt statuses instead of a literal expression. Generator/source
and report text now disclose the non-counterbalanced historical order and
absence of measured PMwR cleanup speedup; original clocks/controls remain
unchanged. Focused presentation verification and actual native scratch/gut
remain pending while another session's R timing checks occupy the host.

The generator correction adds7 Python lines in an already allocated file:
Python582 actual plus714 remaining planned gives1296 full forecast,704
reserve under2000. R1498/full2000 and other limits are unchanged. The
requested WS4 finish is separately blocked by the cumulative dense timing
allowance; records/20261029-native-csv/README.md gives the retained-run
estimate and proposed narrow disposition. No new benchmark window launched.


Final scoped review: PASS after one correction, independent clean-context
Codex /root/optional_pair_close_review. The small native scratch rerun has an
empty exact five-surface diff; the real same-bar gut changes the first P05
fill from January16/open74.21064469 to January15/open74.09008862. Independent
HTML inspection finds one embedded image, zero remote runtime resources, all
20 original clocks and displayed summaries unchanged, actual complete:10
status, and visible PMwR-first/non-counterbalanced/no-cleanup-speedup caveats.
The initial findings and final review are preserved in the packet review.
No new controlled timing was performed; full integration and WS4's missing
headline evidence remain open.
