# Cut 3 concrete source and detector allocation (accepted)

Accepted with cut 3 revision 2 by the maintainer on 2026-10-28. This is its
source allocation, not a second sequence. `tickets.yml` owns every dependency
and acceptance condition. Workstream 4 implementation is in progress.
Maintainer, 2026-10-28: explicitly allowed the concrete 1639-line cumulative
R estimate to exceed the former 1500 allowance. The cut records an 1800-line
cap (161 reserve), not a per-file reset. No packing or moving R logic into
other languages to hide an overrun. An estimate/actual overrun still stops.

## Maintained R allocation

All helper/child, native extraction, provisioner, recipe and executable Qmd
source counts, wherever stored. Frozen record text is evidence, not a source
of executable helpers. Historical generation bodies remain at their named Git
revision; active files are migrated in place, never maintained as two engines.

| File | Planned physical lines | Responsibility |
| --- | ---: | --- |
| dense/check.R | 22 | Existing accepted helper/runner; counted in full. |
| dense/gut.R | 64 | Existing accepted helper/runner; counted in full. |
| dense/native.R | 249 | Existing accepted helper/runner; counted in full. |
| dense/recipes.R | 173 | Existing accepted helper/runner; counted in full. |
| dense/record.R | 11 | Existing accepted helper/runner; counted in full. |
| dense/timing.R | 124 | Existing accepted helper/runner; counted in full. |
| dense/timing_check.R | 152 | Existing accepted helper/runner; counted in full. |
| suite/records.R | 90 | Native extraction projection, fixed numeric bounds, first divergence; reuse dense_diff. |
| suite/run.R | 20 | Public native-row orchestration; process control stays in the existing/new PS launcher. |
| suite/check.R | 35 | Scratch record diff and shared corruption invocation; no second executor. |
| suite/ledgr.R | 25 | Public ledgr experiment/run/result adapter; reuse existing dense native readers. |
| suite/setup.R | 25 | Isolated pinned R peer provisioning; ordinary dependency metadata. |
| suite/r_peers/pmwr.R | 40 | Native callback/lifecycle/result extraction for qualification. |
| suite/r_peers/quantstrat.R | 70 | Native registration/lifecycle/orderbook result extraction. |
| suite/recipes/ledgr.R | 107 | Seven full authoring recipes/setup; historical physical source baseline 107 lines. |
| suite/recipes/pmwr.R | 77 | Seven full native recipes/setup; historical physical source baseline 77 lines. |
| suite/recipes/quantstrat.R | 200 | Seven native recipe registrations/custom rule/state/setup; no abbreviated hidden code. |
| suite/portfolio.R | 35 | Common portfolio input/selection and ledgr recipe; PyBroker native implementation in its Python source. |
| suite/pit.R | 30 | Coherent factual/survivor native scenario and result capture. |
| suite/geometry.R | 25 | Declared common price/key transformation and input funding envelope. |
| suite/authoring_counts.R | 15 | Source/setup line and conceptual-dependency input collection; human cold-read judgments stay labelled. |
| suite/generations.R | 30 | All-consumer migration inventory/dispatch and cross-generation comparisons; no compatibility engine. |
| peer_suite.qmd executable R chunks | 20 | Read accepted compact record and render figures/tables; includes all executable R. |
| **Total / cap / reserve** | **1639 / 1800 / 161** | Estimates are not permission to exceed the cap. |

The historical 184 ledgr/PMwR recipe lines are evidence for those two entries,
not a limit imposed on readability. Quantstrat has its own explicit 200-line
allocation. Shared setup is shown and counted as an indirection; it cannot
hide uncounted implementation. LDG-3139 checks the estimates against the
smallest runnable native interfaces before expected records. Material scope
changes stop for disposition; no automatic next allowance.

## Other executable/render source

| File group | Planned lines | Cap accounting |
| --- | ---: | --- |
| suite/python/backtrader.py | 230 | Native adapter and seven recipes/setup. |
| suite/python/bt.py | 230 | Native adapter and seven recipes/setup. |
| suite/python/zipline.py | 260 | Native bundle adapter and seven recipes/setup. |
| suite/python/pybroker.py | 250 | Native adapter, portfolio and seven recipes/setup. |
| suite/python/record_io.py and setup_check.py | 90 | Native interchange/setup checks; no R replacement engine. |
| **Python total / cap** | **1060 / 1200** | All child/helpers included. |
| existing dense/run_timing.ps1 | 157 | Inherited process launcher counted. |
| suite/run_suite.ps1 | 170 | Per-engine launch/counterbalance/time limits/collection. |
| suite/memory.ps1 | 160 | One descendant/phase memory sampler and native allocation witness. |
| suite/setup.ps1 | 60 | Isolated environment commands, no external service. |
| **PowerShell total / cap** | **547 / 650** | Includes inherited and new scripts. |
| peer_suite.qmd non-R markup/CSS | 350 | Cap450; executable R counted above. |

Dependency lockfiles, emitted records/logs and rendered HTML are ordinary
inputs/artifacts, not loopholes for executable logic. New helpers must be
assigned here before they are authored. Counts are reported at each close.

## Ten new seam-derived corruption detectors

Each control/fork runs before its expected data is frozen. These are shared
failure checks, not ten new expected-answer tables. Existing cut-2 detectors
remain intact. Native experimental assignments are bound by the cut matrix.

| Detector | Owning seam / source | Native failure to expose |
| --- | --- | --- |
| D1 | suite/records.R + check.R | Change a fill quantity/order key with aggregate equity unchanged. |
| D2 | suite/records.R + report input validator | Promote decision-only/residual output into an eligible ratio. |
| D3 | suite/ledgr.R + native adapters | Reuse prior book state in an actually executed warm callback. |
| D4 | suite/memory.ps1 | Omit a real allocating descendant from its engine/phase tree. |
| D5 | suite/portfolio.R + python/pybroker.py | Reverse native equal-score tie selection. |
| D6 | suite/pit.R | Remove/alter the survivor-selection hindsight distinction. |
| D7 | peer_suite.qmd + record validator | Use a different/implicit latest record from the explicit parameter. |
| D8 | report input validator | Remove a required peer from its coverage denominator. |
| D9 | suite/generations.R | Present stale WS4/WS8/WS5 evidence as the final generation. |
| D10 | retirement inventory/caller check | Leave a maintained legacy caller unmapped. |

Where two consumers use a validator they share its detector; none is hidden
in an uncounted script or called a row merely to evade the limit. Each lane's
inventory names its real rerun/diff/gut evidence and relevant shared detector.

## Complete WS5 migration ownership (LDG-3150)

Inventory every active consumer before migration: dense/recipes.R (including
historical rule semantics), dense/timing.R and its PS source selection;
suite ledgr/geometry/session/portfolio/PIT/authoring callbacks; feature-map,
params/state/schedule/opening/cost/experiment setup; public inspection/result
readers used for evidence; and executable report/article source consumers.
The inventory names old/new source generation, product revision, public API
replacement, owning rule, exact native-economic diff and permitted identity/
representation decisions. Seven authoring examples alone do not discharge it.

Old source runs only on its pinned old product. Current sources use accepted
WS5 APIs; no ctx$vec/state_prev/retired-reader fallback is restored on current
product. Historical first-state bodies and full oracle data stay at 2499dc58.
New generation records preserve all new source/config identities and compare
unchanged economics exactly; only already-decided owning-cut field changes
are allowed. The accepted all-consumer inventory and workstream-8 review are
hard prerequisites of LDG-3152. WS4 reruns may use their correct old generation
before WS5; WS8 final runs must use the fully migrated one.

## Workstream 4 implementation allocation check

The minimal native interfaces have now executed for all six peers. Current
maintained R plus executable report chunks: 1265 lines before measurement
collection; remaining unimplemented recipe/portfolio/PIT/count/generation
allocations total494. Combined current forecast1759, under1800 with41 reserve.
The larger worker and comparator use reserve; no helper is omitted, packed,
or moved to another language to evade the cap. Measure collection/session
extensions must fit the remaining reserve or stop for disposition. Python
and PowerShell remain below their cumulative caps. Final close records actuals.
