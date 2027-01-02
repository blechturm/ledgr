# ledgr Roadmap

**Role:** living. Release roadmap.
**Status:** working
**Authority:** The roadmap binds release scope and release sequence.
The [macro plan](ledgr_v0_2_3_spec_packet/macro_plan.md#remaining-order)
orders uncut work within a release. [tickets.yml](ledgr_v0_2_3_spec_packet/tickets.yml)
alone sequences an accepted cut.

The maintainer chose v0.3.0 on 2026-12-20 and accepted the
[remaining scope](#next-release) and [dispositions](#next-release-scope-dispositions).
On 2026-12-21 the maintainer chose self-contained files and committed
reusable R functions to v0.3.0. On 2026-12-22 the maintainer
[froze release scope](#scope-freeze) and restored the
[package-wide inspection audit](#inspection-reporting-ux) and the
[terminal publication spike](ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike).
The [indicator contract](#indicator-numerics) addresses demonstrated
correctness defects and the maintainer's explicit adapter decisions.
[Parameter identity and native representation](#native-representation)
are release commitments. Cut 54 resolved PARAM-1.

On 2026-12-22 the maintainer also adopted the [research sequence](#later-direction),
[decoupled PIT fundamentals from CRAN](#pit-fundamentals-and-cran)
and set [PIT correctness by default](#pit-inputs) as the design objective
for v0.3.1. The same release schedules [broader TTR and talib coverage](#indicator-coverage)
as a secondary workstream. The [v0.3.3 reference strategy](#factor-research) extends that
work through portfolio construction and realised exposures.

On 2026-12-24 the maintainer scheduled a bounded [decision preview spike](#decision-preview)
for v0.3.1. Implementation is conditional and the release can ship without it.

On 2026-12-26 the maintainer added a [recurrent allocation policy](#recurrent-policy)
alongside the ranking model and adopted the [ML4T follow-ups](rfc/README.md#ml4t-fit-lessons)
for the research sequence. The v0.3.0 scope freeze stands.

On 2026-12-28 the maintainer scheduled a [private robustness study](#sparse-robustness)
from v0.3.1. [Revision 66](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-66)
keeps the v0.3.0 correction within the existing grid contract.

On 2027-01-02 the maintainer scheduled a bounded [savings plan feasibility
study](#capital-flow-feasibility) for v0.3.1 and [external capital flows](#external-capital-flows)
for v0.3.2, starting with deposits. The v0.3.0 scope and qualification
requirements remain unchanged.

This page answers which releases exist, what each release delivered or owns,
and where its packet lives. It does not duplicate ticket order, RFC
obligations, or parked ideas. Historical planning prose is preserved in
[roadmap history](roadmap_history.md).

**Latest release:** v0.2.2, published 2026-10-27. Its tag and GitHub Release
name commit `7539be45`; its packet is the durable release record.

## Release sequence

| Release | State | Release outcome | Authoritative packet |
| --- | --- | --- | --- |
| v0.1.0 | Released | Deterministic backtest MVP. | [packet](ledgr_v0_1_0_spec_packet/) |
| v0.1.1 | Released | Data ingestion and snapshotting. | [packet](ledgr_v0_1_1_spec_packet/) |
| v0.1.2 | Released | Snapshot correctness and research UX. | [packet](ledgr_v0_1_2_spec_packet/) |
| v0.1.3 | Released | Onboarding release. | [packet](ledgr_v0_1_3_spec_packet/) |
| v0.1.4 | Released | Research workflow stabilisation. | [packet](ledgr_v0_1_4_spec_packet/) |
| v0.1.5 | Released | Experiment-store core. | [packet](ledgr_v0_1_5_spec_packet/) |
| v0.1.6 | Released | Experiment comparison and strategy recovery. | [packet](ledgr_v0_1_6_spec_packet/) |
| v0.1.7 | Released | Core UX overhaul. | [packet](ledgr_v0_1_7_0_spec_packet/) |
| v0.1.7.1 | Released | Installed UX stabilisation. | [packet](ledgr_v0_1_7_1_spec_packet/) |
| v0.1.7.2 | Released | Auditr UX and strategy helpers. | [packet](ledgr_v0_1_7_2_spec_packet/) |
| v0.1.7.3 | Released | Accounting correctness and indicator documentation. | [packet](ledgr_v0_1_7_3_spec_packet/) |
| v0.1.7.4 | Released | External documentation review and auditr report. | [packet](ledgr_v0_1_7_4_spec_packet/) |
| v0.1.7.5 | Released | Indicator, diagnostic, and documentation hardening. | [packet](ledgr_v0_1_7_5_spec_packet/) |
| v0.1.7.6 | Released | DuckDB persistence architecture review. | [packet](ledgr_v0_1_7_6_spec_packet/) |
| v0.1.7.7 | Released | Risk-metrics contract. | [packet](ledgr_v0_1_7_7_spec_packet/) |
| v0.1.7.8 | Released | Strategy reproducibility preflight. | [packet](ledgr_v0_1_7_8_spec_packet/) |
| v0.1.7.9 | Released | Strategy ergonomics and execution stabilisation. | [packet](ledgr_v0_1_7_9_spec_packet/) |
| v0.1.8.00 | Released | Design-document governance and v0.1.8 readiness. | [packet](ledgr_v0_1_8_00_spec_packet/) |
| v0.1.8 | Released | Lightweight sweeps and the first fold-core split. | [packet](ledgr_v0_1_8_0_spec_packet/) |
| v0.1.8.1 | Released | Multi-output indicator authoring. | [packet](ledgr_v0_1_8_1_spec_packet/) |
| v0.1.8.2 | Released | Metric context, risk-free rate, and indicator cleanup. | [packet](ledgr_v0_1_8_2_spec_packet/) |
| v0.1.8.3 | Released | Single-core fold/runtime optimisation. | [packet](ledgr_v0_1_8_3_spec_packet/) |
| v0.1.8.4 | Released | Active feature aliases and parameter-grid helpers. | [packet](ledgr_v0_1_8_4_spec_packet/) |
| v0.1.8.5 | Released | Canonical research workflow and teachability. | [packet](ledgr_v0_1_8_5_spec_packet/) |
| v0.1.8.6 | Released | Feature projection, storage evidence, and performance attribution. | [packet](ledgr_v0_1_8_6_spec_packet/) |
| v0.1.8.7 | Released | Optimisation round two and legacy cleanup. | [packet](ledgr_v0_1_8_7_spec_packet/) |
| v0.1.8.8 | Released | Parallel sweeps and typed execution evidence. | [packet](ledgr_v0_1_8_8_spec_packet/) |
| v0.1.8.9 | Released | Single-core buffer and reconstruction optimisation. | [packet](ledgr_v0_1_8_9_spec_packet/) |
| v0.1.8.10 | Released | Matrix substrate and compiled spot-FIFO opt-in. | [packet](ledgr_v0_1_8_10_spec_packet/) |
| v0.1.8.11 | Released | Documentation, structure, and cleanup. | [packet](ledgr_v0_1_8_11_spec_packet/) |
| v0.1.9.1 | Released | Public transaction-cost API and cost identity. | [packet](ledgr_v0_1_9_1_spec_packet/) |
| v0.1.9.2 | Released | Durable sweep artifacts and retained returns. | [packet](ledgr_v0_1_9_2_spec_packet/) |
| v0.1.9.3 | Released | Target-risk and chainable risk identity. | [packet](ledgr_v0_1_9_3_spec_packet/) |
| v0.1.9.4 | Released | Walk-forward evaluation. | [packet](ledgr_v0_1_9_4_spec_packet/) |
| v0.1.9.5 | Released | Teaching, contract, and naming cleanup. | [packet](ledgr_v0_1_9_5_spec_packet/) |
| v0.1.9.6 | Released | Validation-toolkit substrate and selection diagnostics. | [packet](ledgr_v0_1_9_6_spec_packet/) |
| v0.1.9.7 | Released | Business-objective eligibility and robustness diagnostics. | [packet](ledgr_v0_1_9_7_spec_packet/) |
| v0.2.0.0 | Released | API hardening and point-in-time asset availability. | [packet](ledgr_v0_2_0_0_spec_packet/) |
| v0.2.0.1 | Released | Availability performance, resume repair, and benchmark closeout. | [packet](ledgr_v0_2_0_1_spec_packet/) |
| v0.2.1.0 | Released 2026-10-01 | Accounting consolidation, equity events, strategy context, and release hardening. | [packet](ledgr_v0_2_0_2_spec_packet/) |
| v0.2.2 | Released 2026-10-27 | Long-window point-in-time research, causal history, recursive indicators, scheduling, current-only persistence, and release evidence. | [packet](ledgr_v0_2_2_spec_packet/); [tickets](ledgr_v0_2_2_spec_packet/tickets.yml) |
| v0.3.0 | In development | Reopen a daily equity backtest and explain a trade or a missed purchase from the record. Keep sealed data, experiments and declared R helpers together in one portable file. | [existing v0.2.3 packet](ledgr_v0_2_3_spec_packet/) |

For the planned sequence after v0.3.0, see [fundamentals](#pit-inputs),
[corporate actions and deposits](#equity-continuity), [factor research](#factor-research),
[external predictions](#external-predictions) and [managed ML](#ml-research).

<a id="next-release"></a>

## Current planning release

**v0.3.0 is the next release after v0.2.2.** On 2026-12-20 the maintainer
chose this shipping version for the work opened as v0.2.3 on 2026-10-27.
There is no intervening v0.2.3 release. The packet directory, its
`packet: "v0.2.3"` key, RFCs, review and benchmark paths, cut numbers,
workstream IDs and LDG sequence stay intact. Continue in the same packet.

<a id="scope-freeze"></a>

**Scope frozen, 2026-12-22.** Finish the commitments below. Admit new
work only to fix a demonstrated correctness or data-integrity defect,
remove a material obstacle to one of the [six research tasks](#research-ux-completion)
or meet a requirement for reliable certification or publication. Record
the evidence and the smallest sufficient change in the existing review
process. Park other ideas in [Horizon](horizon.md#open) or a later release.
[Revision 40](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-40) applies
this decision to uncut work. [Revision 41](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-41)
restores the full inspection audit. [Revision 42](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-42)
restores the terminal publication spike. Any resulting proposals remain
subject to this freeze. [Revision 56](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-56)
adds the demonstrated identity repair and the maintainer's explicit
representation decision. [Revision 57](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-57)
records the accepted inspection design. The product and format freeze comes later.
[Revision 61](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-61) records
maintenance evidence in existing reviews only. The automated checks
belong to [v0.3.1](#complexity-checks).
[Revision 62](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-62) routes
74 advisory findings through Cut 58 integration, WS11a, WS12 and WS13.
[Revision 63](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-63) keeps the
current governance process. WS12 checks design guidance across `inst/design/`.
WS13 reconciles changes before certification. Neither review adds a gate.
[Governance consolidation](#governance-consolidation) follows in v0.3.1,
with a bounded [development-process review](#process-review).
[Revision 65](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65) adds
one question and a teaching objective within WS11b and WS12. The same
scope test applies.

**Research use.** ledgr is an R framework for reproducible backtesting
and quantitative investment research. In v0.3.0 a daily, long-only
equity strategy decides at the close for the next open. The researcher
can keep the sealed data, decisions and accounting together in one
DuckDB file and give a closed copy to an authorised colleague. Both can
reopen the experiment, check the inputs and explain a fill or a missed
purchase without running the strategy. A rerun needs compatible code,
data and runtime dependencies.

Build for the maintainer's research first. Use real-data work, independent
agent exercises, adversarial product review and the maintainer's cold read
to find problems. These cannot establish demand or human usability.
External interviews, university sessions and adoption targets do not gate
this release. See the [product review decisions](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36).

| Release outcome | v0.3.0 scope |
| --- | --- |
| Economic evidence | Preserve the Cut 48–50 disclosures, terminal check and settlement decision. |
| Parameter identity and representation | [PARAM-1](#native-representation) closed in Cut 54. Cuts 54, 55 and 57 delivered native R results, typed storage and the private identity writer. Cut 57 removed the codec and direct `yyjsonr` dependency. [Verification follow-up](ledgr_v0_2_3_spec_packet/macro_plan.md#verified-open-follow-up). |
| Research workflow | Deliver [reusable R functions](#reusable-r-functions), repeat the [portable experiments](#portable-experiments) handoff with them, complete the [package-wide inspection and reporting audit](#inspection-reporting-ux), repair material gaps and decide the core and adapter boundary. |
| Correctness and code review | Verify both README claims, review fold state ownership, record the [terminal publication spike verdict](ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike) and resolve the two [research evidence questions](ledgr_v0_2_3_spec_packet/macro_plan.md#research-validation) in M1. |
| Indicators | Correct native calculations, verify [TTR integration and history](#indicator-numerics) and record what each committed run prepared before integrated measurement. |
| Resource guidance | Compare ledgr with v0.2.2, verify parity and report time and memory by workload and worker count. |
| Package teaching | Apply Diátaxis to the existing WS12 pass. Start with a recorded decision. Teach the handoff, the helper script and the personal package path. Execute the retained examples, check [documentation discovery](#teaching-scope) and pass the maintainer's cold read. |
| Publication | Freeze product and data formats, rebuild the Sharadar lake once, rehearse and promote one certified v0.3.0 candidate. |

The [remaining order](ledgr_v0_2_3_spec_packet/macro_plan.md#remaining-order)
and [release criteria](ledgr_v0_2_3_spec_packet/macro_plan.md#7-release-definition-of-done)
apply to this scope. The original theme decision and the changes to its
commitments are listed in the [dispositions](#next-release-scope-dispositions).

<a id="native-representation"></a>
### Parameter identity and native representation

**Release blocker · PARAM-1 (closed in Cut 54, 2026-12-22).** [Two executed examples](../../dev/spikes/parameter_identity/probe_findings.md)
produced the same recorded inputs and configuration hash within each pair
but different trades. Reusing the first run ID returned the wrong result
for the second request. A [saved sweep on a verified copy](../../dev/spikes/native_persistence/probe_findings.md)
also promoted two candidates into different trades from the displayed
results, even with fresh IDs. The [extended probe](../../dev/spikes/native_persistence/probe_findings.md#extension)
also found that reopening can reorder a list and make an accepted feature
window impossible to promote. The release must distinguish inputs that affect
execution, or apply the same explicit admission rule to identity, execution
and recovery. Preserve valid repeat runs. This repair is mandatory whatever
encoding survives. The [Stage 4 probes](../../dev/spikes/parameter_identity/probe_stage4_findings.md)
also reproduced incorrect results under automatic run IDs, with reused
custom indicator features and in walk-forward evaluation.
[Cut 54 verification](../../dev/identity/qualification.md) records the first
repair, its storage costs and the accepted two-worker memory exception.
[Cut 55 verification](../../dev/identity/native-boundary.md) covers typed
experiment evidence and portable session grids. All five H1 limits passed.
The [training sweep investigation](../../dev/spikes/sweep_cost/README.md)
identified a temporary memory peak when combining candidate results.
Cut 56 closed with [lower time and process peaks](../../dev/bench/cut56/README.md#installed-result)
on both short grids. [WS9a](ledgr_v0_2_3_spec_packet/macro_plan.md#sweep-assembly)
retains the separate fold timing follow-up.
WS9b retains worker transport. [Cut 57](ledgr_v0_2_3_spec_packet/tickets.yml)
closed the sealed snapshot boundary and dependency removal.
The [investigation](../../dev/spikes/sealed_inputs/README.md) found that
changing provider evidence can affect simultaneous posting order and
subsequent decisions. The maintainer accepted [economic ordering](rfc/rfc_native_representation_v0_2_3_synthesis.md#15-corporate-action-ordering)
and [separate set and member evidence](rfc/rfc_native_representation_v0_2_3_synthesis.md#16-membership-evidence)
on 2026-12-22. WS111 and WS112 implemented both and removed the codec.
The maintainer [accepted the cold-open misses for this cut](ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition).
[WS3 and WS9a](ledgr_v0_2_3_spec_packet/macro_plan.md#verified-open-follow-up)
retain the realistic comparison. [WS11a](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
resumes on the native results.

**Maintainer decision, 2026-12-22.** Remove JSON from ordinary research
data, public R results and execution paths in v0.3.0. Use typed DuckDB
records and native R values that a researcher can filter, join and inspect.
The maintainer accepted [synthesis revision 4](rfc/rfc_native_representation_v0_2_3_synthesis.md#3-decisions)
on 2026-12-22. Remove JSON entirely and drop the direct `yyjsonr` dependency.
Use pinned R serialization privately for fingerprints. Keep research
records queryable and preserve exact parameter values through reuse,
walk-forward selection and promotion.

[Revision 56](ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
carries the delivery order and [Stage 9](rfc/README.md#native-representation)
tracks the remaining obligations. Preserve portable one-file handoff, causal
execution, verified evidence and read-only inspection without running
strategy code. Current contracts bind until explicitly superseded.

<a id="certified-ttr-corrections"></a>
<a id="ttr-corrections"></a>
<a id="indicator-numerics"></a>
### Indicator numerical correctness

Paired sealed histories changed trades even when the advertised window
was identical. [Cut 53](ledgr_v0_2_3_spec_packet/tickets.yml) closed on 2026-12-22
under the [accepted contract](rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#1-decision)
and [revision 55](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-55).

- Native RSI, EMA and SMA now follow the scalar window rules. Returns
  remained the control.
- TTR adapters preserve provider arithmetic. MACD readiness is corrected.
  Fourteen formerly bounded rows and one-period WMA use eligible segment
  history. [Paired checks](../../dev/feature_parity/evidence/ldg3390/README.md)
  compare each history with its own reference, including validity.
- Adapters refuse stale provider versions and all forms of DPO, SAR and
  ZigZag. Causal custom definitions remain available.
- Store 132 records the calculation and history rules used by each
  committed run. WS11 makes this evidence discoverable without loading
  the provider. WS12 teaches its limits.

WS3 and WS9 retain integrated measurement. New functions and general
certification tooling remain [v0.3.1 work](#indicator-coverage).

### Research UX completion

Use six tasks to decide where the public workflow needs repair.

1. Write a simple indicator strategy and inspect its first trade.
2. Validate a custom indicator against an independent calculation.
3. Rebalance a portfolio and explain the resulting positions.
4. Explain a missing or rejected trade from the stored evidence.
5. Compare candidates on training data and evaluate the selection on
   held-out data.
6. Move a closed store, verify the inputs and explain the same decision
   without running code from the store. Separately reproduce the example
   with its dependencies and add a new experiment on the copy.

<a id="portable-experiments"></a>
**Portable experiments (Option A, 2026-12-21).** A current-format DuckDB
file holds a sealed snapshot alone or together with many experiments.
A closed copy must work without the original machine, directory or filename.
Keep the sealed inputs immutable. Protect existing separate-store use against
source substitution. Public binding of external sources and repository
management are outside v0.3.0. The maintainer accepted the
[portability design](rfc/rfc_snapshot_portability_v0_2_3_synthesis.md)
on 2026-12-21. [Cut 51](ledgr_v0_2_3_spec_packet/tickets.yml) delivered the
[WS11 repair](rfc/README.md#snapshot-portability). WS90 repeated the handoff with
helpers on one host. WS13 still owes independent second-host verification.

Use one redistributable example to show what data was used, why a trade
filled and why another did not. Teach one file per project intended for
sharing. Copying discloses the whole store, including other experiments,
data and code. Explain permissions, current-format limits and the difference
between inspection and running someone else's code before the copy step.
[WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability) owns the
teaching and launch copy. [WS13](ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability)
checks the claims against an independent handoff.

For tasks 4 and 6 start from the executed [missing trim and reopened
explanation](../../vignettes/survivorship-bias.qmd) and its
[reader tests](../../tests/testthat/test-result-reads-and-explanations.R).
The article already distinguishes a missed fill, a hold and a later
request. Check whether a researcher can find and use that evidence for
a cash refusal. For task 5, use `ledgr_results(bt, what = "returns")`
for a single run and the retained sweep returns for candidates.

<a id="reusable-r-functions"></a>
**Reusable R functions (maintainer, 2026-12-21).** Ship a way to reuse
declared functions across strategies and preserve the versions that ran.
Teach sourcing a trusted script locally, explicitly bundling its functions
and inspecting them with a stored result. Teach a small personal R package
as a separate progression, including package source and version management.
A package is optional. The [helper RFC](rfc/README.md#strategy-helper-bundles)
and the [reproducibility RFC](rfc/README.md#strategy-reproducibility)
closed on 2026-12-22. The admitted definition is what runs. A matching
fresh execution establishes reproduction. [Cut 52](ledgr_v0_2_3_spec_packet/tickets.yml)
revision 4 was accepted at `016f03b9`. The maintainer closed WS85 under
the [standard R evaluation boundary](rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#16-supported-r-evaluation).
WS86–89 delivered admission, inspection, publication and helper composition.
WS90 verified the local handoff and worked examples. [Cut 52 closed](ledgr_v0_2_3_spec_packet/ws90_close_review_4.md#maintainer-disposition)
with trusted recovery from runs and saved sweeps. The final candidate
passed all five memory limits. WS9a retains [first signal setup](ledgr_v0_2_3_spec_packet/macro_plan.md#cut-52-signal-setup)
and repeated promotion costs. The maintainer accepted the observed
first-use cost for this cut only.
The [Schur fold exception](../../dev/bench/v0_2_3_cut52_helpers/README.md#schur-fold-exception)
accepts one unresolved timing miss on `e4c46f11`. WS9b will revisit it
on the retained build. The performance limits stay in force.
No automatic script execution or capture of the user's session is implied.
[WS11 tracks MASK-1](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1)
separately in this cycle. WS86 verified unbundled strategies and WS89
repeated the controls with helper composition.

<a id="inspection-reporting-ux"></a>
**Package-wide inspection and reporting UX audit (maintainer, 2026-12-21).**
Researchers should be able to tell what an object represents, what happened
and which caveats matter from a concise display. When a result needs
investigation, show how to reach and reuse the underlying evidence.
Apply this to every `print()` and `summary()` method, public objects that
use R's defaults and the inspection functions behind them.

[WS11a](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
will complete the audit under [inspection revision 3](rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions),
accepted 2026-12-22. A researcher can reuse the planned `summary(bt)` value
or ask for completion, valuation, actions or sizing via `what`. The three
dedicated summary exports retire when those reads land. Keep extraction
and explanations distinct. Show how to investigate a missed purchase,
compare candidates and discover sessions and preparation on a copied file
without rerunning research or parsing console text.

[Section 3.3](rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields) settles public
names for the native rewrite. Each cut must preserve the evidence it moves.
Under [D3](rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation),
read cash and exposure via `ledgr_results(bt, "reconciliation")` without
expanding every decision. The trace keeps its sequence links. Native
explanations gain attempt time and the source of their feature evidence.
[Native cut 2](rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids)
delivered one effective grid per walk-forward session in Cut 55. A recipient can
use `ledgr_walk_forward_grid(snapshot, session_id)` to inspect every admitted candidate, including those
never selected. [WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-inspection-reporting)
will teach the reads and what a copy discloses. WS13 verifies the handoff.
[Quarto reports](horizon.md#h137) and a [read-only Shiny explorer](horizon.md#h067)
remain future consumers.

**Using results in R, 2026-12-28.** [WS11b](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11b-public-workflows)
checks whether the six tasks require knowledge of object internals after
Cut 58. [WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-public-workflows)
teaches the verified routes in the existing guides and help. Preserve
ordinary table analysis and documented fields. The separate
[M1 Q6 decision](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65)
addresses selection provenance under the freeze. Review extraction
follows admission checks and remains subject to M1 review and routing.

- Use the [Research Strategy UX Brief](ledgr_v0_2_2_spec_packet/research_strategy_ux_brief.md)
  as design input, not as a wholesale accepted API. Reconcile its goals with
  the completed v0.2.2 tree before cutting work.
- Consume the existing [Portfolio Method UX Exercises](ledgr_v0_2_2_spec_packet/portfolio_method_ux_exercises.md),
  including the [Momento application case](ledgr_v0_2_2_spec_packet/portfolio_method_ux_exercises.md#application-case-momento-cross-sectional-momentum),
  and the implementation evidence produced by
  [WS7's public estimator proof](ledgr_v0_2_2_spec_packet/macro_plan.md#ws7-one-public-long-only-estimator-strategy).
  Address the remaining demonstrated gaps rather than repeating the broad
  design exercise. History interoperability and interactive inspection checks
  stay with their owning workstreams.
- **Teaching the strategy grammar** remains a priority from 2026-10-28.
  Teach the [accepted API](rfc/README.md#strategy-authoring-api) through
  fixed mix, filtering, ranking and rotation, slots, position rules,
  memory and preservation.
  - One patterns article gives each pattern its plain-English rule, the
    economics of why it is traded, the executed code and what happens to
    holdings it does not mention. The cold-read strategies are its core.
  - Each implementation cut teaches and executes the examples it changes.
    The maintainer's cold read is part of acceptance. For Cut 52 alone,
    the maintainer moved that read to [WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-diataxis)
    on the final API. Sign-off remains due before release.
  - Guides for users of backtrader, bt and zipline follow the deferred
    peer authoring study.

### Existing commitments carried forward

**Baseline through Cut 46** (2026-12-20, [release record at `c1935431`](https://github.com/blechturm/ledgr/blob/c19354310e7a7b6d04c684fa56f9cc8a73dd1af7/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)).
Keep the single execution path for fixed baskets and declared sessions,
one output handler, the typed fold and accounting records, one reader,
flat strategy contexts and deterministic pulse seeds. Cuts 43-46 closed
diagnostic storage, price precision and quantity steps, selective sizing
and exact FIFO agreement at carried openings. Preserve the logical trace
and strategy-free reads. Reopen this work for a demonstrated defect.

The [earlier scope](https://github.com/blechturm/ledgr/blob/c19354310e7a7b6d04c684fa56f9cc8a73dd1af7/inst/design/ledgr_roadmap.md#existing-commitments-carried-forward)
records the reasons for removing the duplicate execution, storage and
reader paths. The original evidence and rejected alternatives still apply.

- **Memory and placement.** Retain the [history-wave resource commitments](rfc/rfc_history_wave_v0_2_2_decisions.md#resume-here).
  Set practical worker budgets from concurrent parent and worker peaks.
  Change worker defaults, daemon reuse or batching only for a material,
  measured problem and a separate decision. Resolve the
  [R and DuckDB placement RFC](rfc/README.md#persisted-data-execution-placement)
  before any broad move of work into DuckDB. The decision is in scope.
  Limit shared-memory work to the existing WS9 measurement and feasibility
  checks. Any implementation or change to defaults must meet the
  [scope freeze](#scope-freeze) and follow its existing decision route.
- <a id="export-tiering"></a>**Explicit export tiering (maintainer, 2026-10-26):** after this release's
  cleanup work (the prove-or-retire pass over thin surfaces, the
  one-result-reader merge and the export-shape repairs) and before the first
  CRAN tag, decide one tier for every export: ordinary research surface,
  low-level and recovery, or fixtures and simulation. Express it through one
  mechanism (`@keywords internal`, a named reference group per tier, or
  unexport) rather than through the pkgdown grouping that holds the
  distinction today, and let the export lock test encode the tier so no
  export lands untiered. Source: the horizon entry
  ["Explicit export tiering before CRAN"](horizon.md#2026-10-26-ux-explicit-export-tiering-before-cran).
  **Result vocabulary (2026-12-29).** WS11b defers C9 to the CRAN decision.
  When that public API review runs, it also takes the
  [result names in H001](horizon.md#h001) as input. Do differently named
  fields represent distinct concepts? Are ordinary research joins
  understandable? Would a renaming cost more in migration than it saves?
  v0.3.0 renames, removes, deprecates and exports nothing for this.
- <a id="companion-boundary"></a>**Core boundary and sister packages (maintainer, 2026-10-26):** measure,
  then decide, what stays in core and what incubates as a private sister
  package in ledgr-research.
  - Measure four inputs: an export census, a coupling and size map per
    candidate sister package, a seam audit of the private adapters and an
    inventory of public seams.
  - Then decide in one core-boundary ADR: the core list, the seams, the
    one-way rule that sister packages use only public API, versioning and
    graduation criteria.
  - The decision precedes export tiering and moves no code by itself.
  - **Companion guidance (2026-12-22).** Keep sealing, point-in-time
    eligibility, the single fold, accounting and reconstruction in core.
    Test vendor mappings and optional integrations privately against public
    functions in `ledgr-research`. In the ADR, weigh independent demand,
    dependency cost and maintenance against keeping a worked example.
    For a public companion, identify who maintains it, supported ledgr
    versions, the minimum installation and a tested example reachable
    from both documentation sites. Core must work without the companion.
    Apply this first to the separate `ledgr.crypto2` project. Keep the
    Sharadar adapter private through v0.3.0.
    [Reassess it after release](#provider-partnerships).
    [Private incubation of ledgr.ml](#ml-companion) starts with v0.3.4.
    Further [package boundaries](horizon.md#h120) stay open.
  - <a id="c10-indicators"></a>**C10 case study, 2026-12-22.** Keep the
    verified TTR and talib adapters in ledgr core. Both backends remain
    optional. Record this placement in the boundary ADR using the
    [feature-engine case study](rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#c10-indicators).
    Measure the public surface, private coupling and maintenance cost against
    a companion using only public functions. C10 records the decision in
    v0.3.0. Adapter expansion belongs to [v0.3.1](#indicator-coverage).

  Source: the horizon entry
  ["Core boundary and incubated sister packages"](horizon.md#2026-10-26-architecture-core-boundary-and-incubated-sister-packages).
- **Affordability (2026-12-20).** Keep the [existing cash priority and
  whole-fill refusal](contracts.md#contract-availability-affordability).
  A next-open gap or fees can prevent a purchase even when the target fit
  at the decision close. [Cut 48](ledgr_v0_2_3_spec_packet/tickets.yml)
  disclosed primary cash refusals in print, summary and run completion,
  with the underlying diagnostics available after reopen.
  Completing the window and filling every request are separate facts.
  Defer proportional scaling, partial fills and their order-lifecycle
  vocabulary to the [execution-policy RFC](rfc/README.md#execution-policy)
  before changing defaults or making a first CRAN release. A new allocation
  rule would change which trades execute.
- **Performance evidence (2026-12-20).** Keep the dense parity oracle,
  the recorded pre-switch outcomes, the v0.2.2 comparison, separate
  fixed-basket and Sharadar results, real parameter grids, warm independent
  books, and durable read and memory measurements. They answer what
  ledgr can reproduce and what a researcher can run on a given machine.
  The six-engine comparison, peer provisioning, authoring study and
  public report move to a separate [benchmark project](rfc/README.md#benchmark-methodology).
  The [accepted suite design](rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes)
  retains the peer selection, evidence requirements and publication rule.
  No public performance claim until the complete suite and reproducible
  report are accepted.
  **Amended 2026-12-21 ([macro plan revision 35](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35)).**
  The benchmark project is the public repository `blechturm/ledgr-bench`.
  One recorded, non-gating slice runs in v0.3.0: ledgr against PMwR on
  four synthetic workloads, with side-by-side clocks. The other peers,
  lanes and the report follow the release.
- **Inventory decisions (maintainer, 2026-10-27):** these come from the
  [inventory reconciliation](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/inventory_reconciliation.md).
  - **CRAN (amended 2026-12-20).** v0.3.0 is a pre-CRAN release.
    The former below-0.3.0 target lapses. Whether to submit remains open.
    [PIT fundamentals](#pit-fundamentals-and-cran) proceed independently.
    Export tiering, the first-release NEWS collapse and CRAN-only preparation
    wait for that decision. Keep the [pre-CRAN policy](rfc_cycle.md#pre-cran-compatibility-policy)
    and the existing platform and minimum-dependency checks.
  - **RNG.** Cut 4 closed the pulse-seed and caller-RNG work. Retain the
    one- and two-worker equivalence check and documented stochastic recipe.
    Wider ambient RNG detection remains parked under Cut 4 decision (11).
  - **Walk-forward settlement.** [Cut 50](ledgr_v0_2_3_spec_packet/tickets.yml)
    closed H10 on 2026-12-21. Keep the existing handover of unpaid
    entitlements after sale and book cash credits in ledger order.
    Recheck [continuous carry](contracts.md#contract-execution-walk-forward-folds)
    against a single run during integrated verification.
  - **Debt:**
    - the defensive-code and complexity audit, including the large test
      files, [README probes](ledgr_v0_2_3_spec_packet/macro_plan.md#readme-execution-checks)
      and [fold ownership review](ledgr_v0_2_3_spec_packet/macro_plan.md#fold-state-audit).
      In M1, compare current publication with one isolated extraction
      after the fold loop. Record the [spike verdict](ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike)
      before integrated measurements. Shipping the extraction is optional
      and requires a separate reviewed cut under the scope freeze.
      Leave other [fold cleanup](horizon.md#h114) parked. Revisit
      [filter validation cost](horizon.md#h110) only if integrated
      measurements show a material problem.
    - the documentation surface: Rd pages without examples, `dontrun` pages,
      `@inheritParams`;
    - the roxygen collation pin.
  - **Print:** the run-list "INCOMPLETE" footer prints only when a run is
    INCOMPLETE. The last-bar no-fill warning is settled within execution-core
    consolidation.
  - <a id="teaching-scope"></a>**Package teaching (2026-12-23).**
    In the [WS12 editorial pass](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-49),
    introduce ledgr in plain prose without a slogan. Describe who can use
    the package and what it supports, then show what a reader can learn
    from the saved decision. Keep claims about the strategy's merits
    separate from what the record establishes.

    Adopt [Diátaxis](https://diataxis.fr/) within [WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-diataxis).
    Tutorials guide a first run and its inspection. How-to guides answer
    specific research tasks. Explanations teach the reasons and limits.
    R help owns exact behaviour and supplies the pkgdown reference.
    Index worked examples by research question, reusing those same pages.
    Keep the audience and supported uses on the homepage, and essential
    workflows discoverable offline in a documented installation. Keep
    Quarto, pkgdown and the existing release checks. [WS12](rfc/README.md#documentation-roles-pin-reset)
    applies the accepted R2 placement, cross-links and tests under the [styleguide](vignette_styleguide.md#article-roles).
    This changes how the frozen work is done. It adds no workstream,
    publishing platform or release gate.

    Keep *Why ledgr is built in R*, *Design Philosophy: From Research to
    Production* and *Who ledgr is for* accessible until each moves to
    blechturm.com. Check links and redirects when moving it.
    [Revision 44](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-44)
    removes the publication deadline.
  - **Plots (M7).** Keep only plots needed to explain one of the six
    tasks, for example the timing of a decision at the close and a fill
    at the next open. Obtain maintainer sign-off at the cut before drawing
    each retained plot. Replace prose or a table with output from executed
    article objects, use the existing ggplot2 style, include a caption and
    alt text and keep source length flat. There is no minimum plot count.
    [H116](horizon.md#h116) retains the other candidates.
- **Private spot-crypto proof.** Keep the adapter, downloader and vendor
  data private for v0.3.0. After the core release, the separate
  `ledgr.crypto2` packet owns a public sister package with a
  user-run downloader, local cache, native snapshot adapter, synthetic tests
  and one point-in-time top-100 article. It publishes no provider rows and is
  release-adjacent promotion evidence, not a blocker for the core tag.

### Deferred maintenance inventory

Use the [original inventory](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/inventory_reconciliation.md)
and the accepted cuts to close the remaining debt. Credit completed work
once. Give any further deferral a maintainer decision, reason and receiving
workstream. Other parked ideas retain their existing triggers.

The [export shape audit](audits/v0_2_2_export_shape_audit.md) of 2026-10-26
is a named input to this inventory. Its nine findings carry their routes in
its Section 6 and in the horizon entry
["Export shape audit findings and their routes"](horizon.md#2026-10-26-ux-export-shape-audit-findings-and-their-routes);
the five that ride the result-reader and symbol-surface work are reconciled
here like every other item, and the tiering follow-up is the carried
commitment above.

<a id="next-release-scope-dispositions"></a>

| Target artifact | Addressed section/group | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| `ledgr_roadmap.md` | Next release: selection from themes | amended | Next release: dated goal, UX scope, carried commitments and maintenance inventory above |
| `ledgr_roadmap.md` | Later direction: portfolio construction | amended | Next release owns bounded research-authoring gaps; Later direction retains broader portfolio construction |
| `rfc/rfc_history_wave_v0_2_2_decisions.md` | Resume here: structural memory reduction and Session E budget work | unchanged | Resume here; memory remains a major next-release outcome and the WS3/WS4 budget decisions stay with Session E |
| `ledgr_roadmap.md` | Active release, first CRAN target and prior v0.2.3 scope | amended | [Current planning release](#next-release) and [carried commitments](#existing-commitments-carried-forward), maintainer 2026-12-20 |
| [OMS synthesis](rfc/rfc_ledgr_oms_seed_synthesis.md#2-roadmap-sequencing) | Section 2 version assignments for OMS, execution policy and paper trading | superseded | [Later direction](#later-direction) retains the dependency order |
| [Peer synthesis](rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes) | D1, D11 and Sections 6 and 8, scheduling of external lanes | amended | [WS3](ledgr_v0_2_3_spec_packet/macro_plan.md#ws3-peer-benchmark-suite-x4-full-scope) retains internal evidence and defers the comparison |
| [Peer synthesis](rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes) | Qualification, completeness and publication requirements | unchanged | D1-D11, Section 6 and Amendment 1 |
| [Execution policy](rfc/README.md#execution-policy) | v0.2.3 delivery of the policy RFC | amended | [Affordability](#existing-commitments-carried-forward) retains disclosure and defers policy design |
| [Peer synthesis](rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes) | Location and v0.3.0 scheduling of the peer study (maintainer, 2026-12-21) | amended | [Macro plan revision 35](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35): `blechturm/ledgr-bench`, with one PMwR slice in v0.3.0 |
| [Product review decisions](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36) | Portable handoff, strategy composition and validation (maintainer, 2026-12-21) | amended | [Research UX completion](#research-ux-completion) commits both outcomes and limits the release to the single-file workflow. |
| [Scope freeze](#scope-freeze) | Inspection, M1 experiments and plotting (2026-12-22) | amended | [Revision 40](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-40) narrowed the audit and plots, retained the blog migration and separated correctness checks from deferred experiments. |
| [Inspection and reporting](#inspection-reporting-ux) | Revision 40 inspection limit (2026-12-22) | superseded | [Revision 41](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-41) restores the full WS11a audit. |
| [Terminal publication spike](ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike) | Revision 40 deferral (2026-12-22) | superseded | [Revision 42](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-42) requires the M1 experiment and verdict. The extraction remains optional. |
| [Package teaching](#teaching-scope) | Revision 40 blog migration deadline (2026-12-22) | superseded | [Revision 44](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-44) retains the documentation checks and separates external publishing from certification. |
| [Certified TTR corrections](#ttr-corrections) | Four existing families (2026-12-22) | amended | [Revision 45](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45) admits demonstrated defects under the freeze. The shared framework follows in v0.3.1. |
| [Indicator numerical correctness](#indicator-numerics) | Revision 45 adapter-only scope (2026-12-22) | amended | [Revision 46](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46) retains the original repairs and adds the built-in and TTR findings. |
| [External indicator contract](rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes) | Revisions 45–46 and v0.3.1 adapter checks (2026-12-22) | amended | [Revision 55](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-55) withdraws local provider repairs and fixed trade outcomes. Retain the cases, native corrections and MACD readiness. Verify adapter integration and record the calculation used. |
| [Parameter identity and native representation](#native-representation) | Scope freeze (2026-12-22) | amended | [Revision 56](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-56) admits PARAM-1 and the bounded representation change. Other additions remain subject to the freeze. |

The [2026-12-20 horizon audit](ledgr_v0_2_3_spec_packet/horizon_open_classification.md)
records the remaining questions and the evidence for retiring earlier
proposals. The [RFC pipeline](rfc/README.md#rfc-pipeline) retains accepted
obligations. That audit changed no release scope. The maintainer closed
[Cut 47](ledgr_v0_2_3_spec_packet/tickets.yml) on 2026-12-20. The release
identity is in place. Cut 48 closed the same day with cash refusal
disclosure and the conditional run-list footer. [Cut 49](ledgr_v0_2_3_spec_packet/tickets.yml)
closed on 2026-12-21. It restored the terminal release check, which
must run again on the final candidate. [Cut 50](ledgr_v0_2_3_spec_packet/tickets.yml)
closed H10 on 2026-12-21. It preserved the handover and aligned live cash
credits with ledger reconstruction. The first independent exercises informed
[WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability).
[Cut 51](ledgr_v0_2_3_spec_packet/tickets.yml) closed on 2026-12-21.
It made embedded runs independent of the original path and verified recovery
against the recorded snapshot. The [helper design](#reusable-r-functions)
was accepted on 2026-12-22. [Cut 52](ledgr_v0_2_3_spec_packet/tickets.yml)
closed with the local handoff verified. The remaining research workflow checks are still due.

## Later direction

**Maintainer decision, 2026-12-22.** The [v0.3.0 freeze](#scope-freeze)
stands. v0.3.1 through v0.3.4 have named research outcomes and a dependency
order. v0.3.5 is conditional. The v0.4.x theme is agreed, with its individual
increments proposed. Beyond that the sequence is indicative. Each design
still needs its own review and cut. No release date, new public API or
stored format follows from this plan.

**Maintainer decision, 2026-12-23.** R is the reference environment for
[model development](#external-predictions). A language-neutral panel lets
other tools use the same observations and splits. Keep training and refits
outside the economic fold. This direction adds no work to v0.3.0.

### PIT fundamentals and CRAN

**Point-in-time (PIT) fundamentals and external regressors are independent
of CRAN.** Their RFC, implementation and release may proceed before any
submission, even if ledgr never goes to CRAN. The first release using them
is planned for [v0.3.1](#pit-inputs). This [scheduling amendment](rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-scheduling)
supersedes the former CRAN prerequisite only.

Review CRAN readiness late in v0.3.x. Submission remains undecided. Retain
the [pre-CRAN policy](rfc_cycle.md#pre-cran-compatibility-policy), export
tiering, compatibility policy, NEWS and platform obligations at their
[existing milestones](#existing-commitments-carried-forward). The
[execution-policy RFC](rfc/README.md#execution-policy) remains due before
a default change or first CRAN release, whichever comes first.

<a id="complexity-containment"></a>
### Complexity containment across v0.3.x

**Maintainer decision, 2026-12-27.** Track how far a change spreads.
For a representative feature in each release, compare the expected owners
with the modules actually changed, repeated edits across modules, follow-up
repairs and unrelated contract changes. Record where a contributor needed
private access or duplicated a rule. Separate deliberate migrations from
recurring work. Read these observations alongside structural trends.
There is no package line budget or aggregate maintainability score.

Use the [extension procedure](rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md#extension-review)
and [follow-up routes](rfc/README.md#complexity-containment) for this work.
Keep one execution path and the public companion boundary through v0.4.x.

<a id="fold-stability"></a>
### Economic fold stability · Maintainer decision, 2026-12-29

Aim to keep the economic execution core substantially stable from
v0.3.3 through v0.4.x if the [v0.3.2 extension](#equity-continuity)
succeeds. Develop factor research, portfolio optimisation, external
predictions, research validation and managed ML primarily through existing
preparation, observation, strategy, research orchestration, evidence and
output boundaries. Ordinary research features, data-provider integrations,
modelling frameworks and companion packages should use those boundaries
without changes to execution semantics, settlement, lot accounting, fill
application or the fundamental fold sequence. This is an architectural
objective, not a prohibition. Use existing governance to revisit affected
components for demonstrated correctness defects, material performance
constraints or genuinely new economic requirements.

Retain the accepted [core extension architecture and observable-data decisions](rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md#amendment-2026-11-04-observable-data).
Extend the smallest necessary set of owners through concrete, package-owned
changes within existing responsibilities. Avoid speculative plugin
frameworks, general-purpose event buses, unused hooks, premature universal
instrument abstractions, alternative economic execution paths and arbitrary
execution-policy callbacks. For each economic extension, identify changed
and unchanged responsibilities, explain added dependencies and verify
economic state ownership. The aim is fewer and narrower changes to the
execution core over time, while it stays safely extensible when a real
economic requirement demands it.

Use the existing [complexity-containment reviews](#complexity-containment)
and [change-impact review](rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md#extension-review)
to see whether representative research and ML extensions change economic
execution, whether those changes were anticipated and whether recurring
edits expose missing or poorly placed boundaries. Use the
[conditional v0.3.5 assessment](#research-consolidation) where warranted.
This adds no review cycle, reporting register, numerical stability
threshold or automated release gate.

Keep canonical R as the executable reference and assess the maturity of
[individual numerical operations](horizon.md#h118) independently of the fold,
considering selective native acceleration only for stable kernels with
measured end-to-end benefits and sustainable verification costs.

| Release range | Architectural maturity objective |
| --- | --- |
| v0.3.0 | Consolidated single fold and explicit execution ownership. |
| v0.3.1 | Causal observation and data-extension boundaries, including PIT fundamentals and external regressors. |
| v0.3.2 | Extend daily equity settlement and support external deposits, then assess fold stability. |
| v0.3.3–v0.4.x | Substantial stability of daily equity execution as quantitative research and ML develop. |
| v0.5.x | Controlled evolution of order lifecycle, execution planning, liquidity and outstanding-order scheduling. |
| v0.6.x–v0.7.x | Controlled evolution of financing, leverage, account state and instrument-specific economic settlement. |
| v0.8.x | Maturation of market clocks, intraday execution and event sequencing. |
| v0.9.x and beyond | Validate the boundary between the economic core and external execution, reconciliation and recovery. |

These indicative milestones confer no feature commitment, implementation
authority or release prerequisite. This amendment adds no work,
qualification requirement or release gate to v0.3.0 and authorises no
compilation work or new runtime dependency.

<a id="benchmark-consolidation"></a>
### Benchmark consolidation across v0.3.x

**Maintainer decision, 2026-12-31.** From v0.3.1, develop a representative
workload alongside each substantial new research capability. Ask what
result a researcher should get, what time and memory it costs, and which
existing workloads could regress. Extend an existing case where it already
exercises the behaviour. Editorial changes need no dedicated benchmark.

Keep the [three uses of ledgr-bench](https://github.com/blechturm/ledgr-bench/blob/06fb7c9ff5ac8fe58b3fcce43a66fdbae2d26ea7/DESIGN.md#what-this-repository-is-for)
together in Docker. Stable synthetic workloads support comparisons across
releases, capability baselines and comparisons with peers that support
the same task. Keep targeted regression checks, internal profiling and
platform-specific qualification in ledgr. Keep licensed inputs and private
studies in ledgr-research. Share public fixtures, expected results and
measurement utilities where the work, clocks and evidence requirements
agree. Keep Linux process memory and Windows worker memory distinct.

Run small cases during development, affected regressions at integration
and the applicable suite on the release build. Preserve the distinction
between development timings and publishable results. Existing qualification,
evidence reuse and publication rules stand. This adds no release gate and
changes no v0.3.0 scope or obligations.

Start with [one PIT workload](#pit-benchmark). From [v0.3.2](#equity-continuity),
carry it forward and apply the same approach to corporate actions, checking
recipient holdings and cash before timing. Retire a superseded script once
its replacement covers the required evidence and historical results remain
reproducible. Use actual preparation time, reruns and maintenance effort
to decide which recurring steps merit automation.

**Maintainer decision, 2027-01-01.** Make measurement windows configurable
in this consolidation, each explicitly authorized. The v0.3.0 campaign
runner starts only between 22:00 and 07:00 and begins no step after 07:00,
whatever was authorized. That restriction stays unchanged for v0.3.0.

### v0.3.x · Quantitative equity research

Build on v0.3.0's inspectable, portable daily equity experiments. Follow
one question through the series. Does a value and momentum strategy still
select the same companies when it uses only the filings available at each
decision and accounts for changes in ownership?

Use the [fold stability objectives](#fold-stability) when reviewing
extensions to the quantitative research workflow.

<a id="pit-inputs"></a>
#### v0.3.1 · Point-in-time fundamentals and external regressors

**PIT correctness by default** is the design objective for v0.3.1. A researcher
supplies observations and revisions once. At each decision ledgr resolves
which values were knowable and eligible from the sealed inputs. Reopening
the run must explain each value or its absence without rebuilding an
as-of join by hand or rerunning the strategy. Preserve enough revision
history to rebuild each later training row at its original decision cutoff.

Start with vendor-neutral numeric observations by instrument. Keep the
private Sharadar adapter as the primary reference implementation for
mapping SF1 into these inputs. Use StockFit as a second design reference.
Before accepting the data RFC, run the [comparative spike](rfc/README.md#pit-provider-spike)
on SF1 as-reported rows and [StockFit’s per-fact revision history](https://developer.stockfit.io/blog/point-in-time-fundamentals-api).
Keep both mappings outside the fold. Use the same synthetic amendment
and incomplete-history cases in ledgr and ML4T to compare researcher
code, responsibility for correctness checks and evidence after reopening.

Test the same fiscal period before and after a later filing changes one
fact and introduces another. Can both representations recover the earlier
value, leave the new fact absent until reported and explain the source
of each version? Distinguish SEC acceptance from availability through
the provider. Record gaps in the evidence. Use synthetic cases for public
tests and distinguish them from checks against licensed data.

Resolve revisions within each fiscal period before selecting recent periods.
An amendment can change what we know today about an earlier quarter.
Features at past decisions retain the information available then. Publishing
a regressor creates no trading pulse and supplies no executable price.

The [data RFC](rfc/README.md#instrument-master-data) decides sealing, identity,
storage and access under the [PIT design requirements](rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-default).
Distinguish documented publication times, conservative date rules and
explicit lag assumptions. Apply the [historical evidence requirements](rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-revision-evidence)
to distinguish an original report from the latest revision knowable
at a cutoff. Report the limits of the captured vendor history.

Check that the [timing evidence](rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#event-time-evidence)
can distinguish an announced date, a revision and the eventual event.
Leave session features to [panel design](#session-features).

Design the share-unit boundary with v0.3.2. Reconcile reported share counts
and per-share values with split-adjusted prices before admitting ratios
that depend on them. Exclude incompatible inputs explicitly. This work can
proceed on the current price basis while [as-traded bars](horizon.md#h076)
remain a separate decision.

Demonstrate book-to-market, profitability and value plus momentum. Show
which ranks change when a filing arrives late or is revised. A later
correction must leave earlier decisions reproducible. Prioritise market-level
macroeconomic series and derived feature inputs where the same design
supports them. Leave categories and sparse events for later needs.

Apply the [teaching approach](#teaching-scope) to these examples in
v0.3.1. Pair short guides to attaching fundamentals and external regressors
with an explanation of availability versus fiscal dates. Reuse the worked
value-plus-momentum example to show how one revision changes a rank.
Link to the exact timing rules in help. For indicators, use the generated
catalogue for reference and teach one representative recipe per task.
Check whether readers can find a supported form without reading a long
catalogue in a tutorial.

<a id="pit-benchmark"></a>
##### First reusable capability benchmark in v0.3.1

Bound the [consolidation work](#benchmark-consolidation) to one synthetic
workload. Reuse the filing amendment in the value-plus-momentum example.
Check the value and rank before and after the amendment, then reopen the
run and verify that the earlier decision still uses the original filing.
Establish the expected answers independently of the timed implementation.

Review only the v0.3.0 campaign components needed for this case. Record
which existing Docker and package checks cover it and any remaining gap.
Adapt the minimum needed to run it through the public API. Rehearse the
complete command early, including setup and checks. Record elapsed time,
memory, launch count and the command needed to repeat it. Use the first
release measurement as the baseline for later versions.

Stop there for v0.3.1. PIT research remains primary. If the case exposes
a need for shared infrastructure beyond a bounded adaptation, bring that
gap back for prioritisation. Leave wholesale migration, a new runner and
general reporting automation outside this release.

<a id="research-read-followups"></a>
##### Research workflows to revisit in v0.3.1

Use the [WS11b findings](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11b-public-workflows)
to compare public recipes with a combined explanation of a rebalance
across instruments and an aligned price and multi-indicator table.
Check whether repeated joins cause errors or lose evidence. Keep recorded
decisions distinct from reconstructed histories and the separate
[decision preview](#decision-preview). Revisit unresolved lookup, cleanup
or settings-table friction only where the examples demonstrate a need.

<a id="ws12-workflow-evidence"></a>
**WS12 examples, 2026-12-29.** Add three executed teaching examples to
the WS11b evidence: the successful purchase in [Quickstart](https://github.com/blechturm/ledgr/blob/dd2465123d4226402b196e817015e23acfdbd1dc/dev/audit/ws12/quickstart.qmd),
the insufficient-cash refusal in [Reading a Run](https://github.com/blechturm/ledgr/blob/dd2465123d4226402b196e817015e23acfdbd1dc/dev/audit/ws12/metrics-and-accounting.qmd)
and the changed opening price in [Experiment Store](https://github.com/blechturm/ledgr/blob/dd2465123d4226402b196e817015e23acfdbd1dc/dev/audit/ws12/experiment-store.qmd).
The [execution record](https://github.com/blechturm/ledgr/blob/ee01b6e809007c6b141f958a20237b5be065fd0d/dev/audit/ws12/evidence.md)
and [handoff](https://github.com/blechturm/ledgr/blob/ee01b6e809007c6b141f958a20237b5be065fd0d/dev/audit/ws12/README.md)
give the results. Each example explains a decision with `ledgr_run_explain()`
and then joins other tables by hand. The fill quantity and price need a
separate lookup in `fills` on the attempt time. Explaining the refusal needs
the execution diagnostics, the reconciliation row joined on the decision
time, the equity row and a cost rebuilt from target, starting position and
price. The changed-price check repeats the diagnostics and reconciliation
reads for a second run, carrying the run ID and decision time across by
hand. Compare these recipes with richer decision explanations and a
combined rebalance-level view. Establish
whether repeated joins, manually transferred identifiers or reconstructed
economic quantities cause mistakes or obscure the evidence. Preserve
execution order, the cash available to each attempt, costs, partial evidence
and the distinction between recorded facts and derived quantities. The open
questions sit in [H141](horizon.md#h141) and [H001](horizon.md#h001).
No reader, function, result field or implementation is committed.

At [M1 routing](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65),
take up Q2’s bounded design spike on linking an investigative
run to its source. Distinguish exact reproduction, diagnostic re-execution
and changed assumptions. Identify which inputs and windows can be proved.
Keep ordinary promotion separate. These are investigations alongside
[PIT](#pit-inputs), which remains primary. No new reader or execution
operation is committed. See the [inspection](horizon.md#h141) and
[reproduction](horizon.md#h125) questions.

<a id="execution-summary"></a>
**Execution conventions view (maintainer, 2026-12-31).** Add
`summary(bt, what = "execution")`, a focused view of the execution clock,
fill timing, quantity steps, decision schedule and metric calendar. The
values already sit in `summary(bt)`; the selector is new public interface.
Until then the financial summary keeps a two-line execution block. Deferred
from the [Cut 72 amendment](https://github.com/blechturm/ledgr/blob/b9f6786f8/dev/release/v0.3.0/ws136_assessment_2026-12-31.md)
as package C2.

<a id="complexity-checks"></a>
##### Automated complexity and dependency checks in v0.3.1

Schedule a development-only checker and change report in v0.3.1. Start
with a focused decision on logical module ownership, allowed directions
and exceptions. Reconcile the [candidate baseline](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-61)
with the release tag. Keep the conventional R package and its runtime
dependencies unchanged. PIT remains primary.

1. Map files to owners with function-level overrides for mixed files.
   Start with foundations, data and storage, inputs and features, accounting,
   fold, output, runs, sweeps, walk-forward, validation, inspection and
   support. Review existing exceptions individually. Flag new prohibited
   dependencies for removal or explicit approval with a reason. Account
   for R dispatch, aliases and local bindings before classifying a call.
   Exercise allowed, forbidden and exempt calls in small fixtures.
2. Compare changed functions and their enclosing scopes with the base
   revision. Report length, nesting, cyclomatic complexity, exact and
   near duplication, cross-module calls and nonlocal writes. Show locations,
   old and new values and the rule used. Check that extracting a local
   helper cannot hide decisions and moving a file cannot erase ownership.
3. Calibrate these **advisory** starting points against the release.
   Review a new function above 15 cyclomatic complexity, ask for a reason
   above 25, and flag an increase above 5 in an existing function.
   Also flag functions over 100 code lines, enclosing scopes over 150
   decision points and new exact repeats of at least 100 tokens. Review
   new nonlocal economic writes against the ownership map. Preserve
   existing correctness and performance checks. Avoid splits just to
   reduce a score.
4. Review `ledgr_carrier_problem()`, `validate_ledgr_config()`, strategy
   scope and walk-forward evidence verification for repeated rules.
   Simplify only where the same rule changes in several places or a
   concrete defect justifies it. Preserve refusal order, classes, debug
   boundaries and measured performance.

After accepting the rules, put the ownership map and examples in the
maintainer manual and a short review instruction in `AGENTS.md`.
Keep the [open calibration questions](horizon.md#h144) separate from
the scheduled checks. Exercise the [PIT boundary](rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-extension-check)
and [catalogue boundary](rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#adapter-extension-check)
in their respective workstreams.

<a id="governance-consolidation"></a>
##### Design document governance in v0.3.1

Review the governance process using findings from the [v0.3.0 consistency pass](ledgr_v0_2_3_spec_packet/macro_plan.md#design-consistency).
Alongside the development checks, consolidate the existing governance
report under the [reference policy](rfc/rfc_governance_lifecycle_v0_2_2_synthesis.md#reference-review).
Keep PIT work primary and the report advisory.

- Standardise role, status and authority on new design records. Distinguish
  current instructions, operative passages of amended records and historical
  evidence. Preserve original verdicts and superseded decisions.
- Recognise named anchors, line ranges and revision-pinned sources separately.
  Exercise moved text, missing files, duplicate anchors, quoted examples,
  valid and invalid ranges and deliberate repeat links. Check the destination
  of an operative citation before treating a parser warning as resolved.
- Report introduced, carried and resolved occurrences relative to a named
  base. Explain new findings in operative documents in the owning review.
  Compare against the [v0.3.0 inventory](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-62)
  to test the classification. Preserve the reviewed baseline separately.
- Reconcile the 18 unclassified Horizon entries at the scan with subsequent
  promotions, redirects and the live register. Review the remaining warnings
  by consequence. Record calibration errors and [open questions](horizon.md#h145)
  before considering enforcement. Activation requires a separate decision
  under the existing prerequisites.

<a id="process-review"></a>
**Development-process review (maintainer, 2026-12-29).** Alongside the
document governance and reporting work, review whether the effort spent on
planning, review, verification and coordination is proportionate to its
contribution to product quality, correctness and long-term maintainability.
Keep it bounded. PIT fundamentals and external regressors stay primary.

- **Review effectiveness.** Which independent reviews found material
  defects, changed substantive decisions, prevented unnecessary
  implementation or improved verification? Which mainly produced
  administrative corrections?
- **Process proportionality.** Do RFCs, spikes, direct tickets, workstreams
  and documentation chores fit changes of different complexity, risk and
  reversibility?
- **Documentation production and retention.** Which design and
  implementation records keep lasting value? Where are accepted decisions
  restated, evidence duplicated or parallel descriptions maintained?
- **Verification economics.** Where can qualification, regression evidence
  and expensive machine runs be shared or reused safely? Separate genuinely
  independent verification from repeated verification of unchanged
  behaviour.
- **Maintainer workload and coordination.** Which decisions need substantive
  maintainer judgement? Where would clearer standing instructions, ownership
  boundaries or delegated authority reduce procedural confirmations and
  coordination overhead?

Distinguish shortcomings in the governance design from shortcomings in how
it is applied; several simplification mechanisms already exist. Use
representative v0.3.0 examples across kinds of work, such as the fold-core
consolidation, the membership correspondence investigation, Cuts 67, 69, 71
and 72, and combined qualifications q1 and q2. These illustrate; they are
not an audit inventory. Reuse existing review statistics, correction
records, findings, maintainer decision turns, qualification records and
development history, and state their limits. Build no substantial new
measurement infrastructure and no new mechanism to evaluate governance.
Consider one simple automated check for personal home-directory prefixes in
committed files (maintainer, 2026-12-29): published evidence, task files and
scripts should use repository-relative paths or `<home>`.

For each process requirement, recommend whether to retain, simplify,
consolidate or retire it. The review may propose explicit risk-proportionate
development and verification routes. Weigh every recommendation against the
correctness defects, unnecessary engineering and weak verification the
current process has prevented. The review authorizes investigation only.
Changing an accepted governance rule needs its own maintainer disposition
under the applicable process. The current v0.3.0 process is unchanged. The
broader question of sustainable agent-assisted development stays a
non-binding [Horizon note](horizon.md#h146).

<a id="planning-assumptions"></a>
**Who challenged the schedule? (2027-01-01).** Include cognitive
offloading in the v0.3.1 process review. The maintainer delegated both
release planning and a second assessment of the plan. The coordinator
and adviser both took “night 1” and “night 2” as given. Their agreement
gave the maintainer little reason to revisit the calendar assumption.

Use the v0.3.0 campaign as a worked example. What would invalidate a
measurement if both groups ran in sequence in one window? The host
had to be quiet. The runner also enforced fixed hours. Once the maintainer
offered the machine all day, a reviewed change allowed daytime starts
while requiring each row’s maximum duration to fit before the deadline. Both rehearsals passed.
The maintainer authorised one launch covering 15 rows across both groups.
The deferred memory work and private walk-forward remained due. Compare
the decisions and updates 107–108 and 117–119 of 1 January. Authorisation
alone tells us neither actual duration nor how much time was saved.

Try three questions in the existing planning discussion. Have the adviser
reconstruct the earliest feasible sequence from the obligations before
comparing dates with the coordinator.

1. Which steps depend on a prior result, a shared resource or an approval?
   What would fail if we moved each apparent dependency earlier?
2. With the same obligations and available resources, what could start
   first, overlap or share a window? Identify any change needing approval
   and distinguish that scenario from the expected finish.
3. Which durations come from comparable runs? Check earlier estimates
   against actuals for the same work. Separate execution, waiting and
   contingency, and account for work moved elsewhere.

Use existing records and handoffs. This adds no role, report, review
round or gate. Scope, governance and qualification requirements stay
unchanged.

<a id="safeguard-proportionality"></a>
**Proportionality of safeguards (maintainer, 2026-12-30).** Part of the
development-process review above. Through v0.3.0, technically valid but
practically irrelevant findings repeatedly led to disproportionate
defensive implementation, added complexity, performance overhead and
repeated correction rounds. Independent review found many genuine defects
and stays; the process must also protect maintainability, simplicity and
proportion. The review develops a proposed amendment to the review and
implementation guidance on this principle:

> The complexity of a safeguard should be proportionate to the credibility,
> likelihood and consequences of the failure it prevents, accounting for the
> safeguards already present and the costs introduced by the remedy itself.

Correctness, maintainability, performance and simplicity are all engineering
objectives. A theoretically possible failure does not by itself justify
preventive implementation.

- **Classes of finding.** Consider distinguishing: silent economic
  corruption, incorrect research results, look-ahead bias and violations of
  substantive product guarantees; plausible mistakes in ordinary supported
  use; credible operational failures such as interruption, incomplete
  persistence and resource exhaustion; unsupported use, deliberate misuse
  and manipulation of internal details; speculative or contrived
  combinations of failures. The class informs the disposition. Economic
  correctness, research integrity, persistence integrity and contracted
  guarantees keep strict treatment, and constructed cases stay valuable
  where they expose credible defects in them. Unsupported use and
  speculative scenarios are generally candidates for a documented limit, an
  explicit API boundary or accepted residual risk, unless the consequences
  justify more.
- **What a blocking finding establishes.** Consider requiring, where
  applicable: a credible route to the failure; its practical consequences
  and likely exposure; why existing safeguards are insufficient; the
  relation to the supported contract or accepted requirement; and the
  proportionality of the proposed remedy.
- **What reviewers also look for.** Unnecessary defensive programming;
  duplicate or redundant validation; repeated verification of invariants
  already established at an appropriate boundary; excessive exception
  handling and fallback paths; protection against explicitly unsupported
  use; safeguards that add more operational risk than they remove;
  opportunities to simplify or remove code while preserving substantive
  guarantees. A reasoned recommendation to change nothing, remove code or
  accept a residual limit is a valued review outcome. Implementing agents
  are encouraged to challenge a disproportionate finding with evidence
  instead of implementing every suggested safeguard.
- **Assurance by component.** Assess whether the process distinguishes
  enough between the economic fold and research semantics; persistence,
  identity and evidence integrity; public API behaviour and usability;
  internal implementation details; development utilities and temporary
  operational tooling; release and measurement machinery. A temporary
  qualification launcher should not attract the defensive engineering of the
  economic fold.
- **Targeted assessment after v0.3.0 publication.** One bounded,
  assessment-only review of unnecessary defensive programming accumulated
  during v0.3.0, as an input to v0.3.1 planning. It is not commissioned
  before publication. Priorities: redundant validation across execution,
  persistence and inspection boundaries; defensive checks on frequently
  executed paths; protection against unsupported manipulation of internal
  objects; overlapping integrity checks and repeated reconstruction;
  disproportionate operational and release tooling; complexity introduced
  through successive review and correction rounds. For each material
  opportunity: the existing protection, the credible failure it addresses,
  the consequences of simplifying, the approximate maintenance or
  performance benefit, and the evidence that would show simplification is
  safe. The product is a prioritised shortlist, not a catalogue of stylistic
  points. It reuses existing review and performance evidence, adds no
  machinery and stays small.

The assessment authorizes no implementation; any change needs separate
consideration under the normal governance process. No closed cut is reopened
and no accepted v0.3.0 decision is reassessed. The v0.3.0 scope freeze,
governance, review obligations and qualification requirements are unchanged.
Verbatim instruction: `dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`
on `plan/release-v0.3.0`, "Twenty-fifth message".

**Extension (maintainer, 2026-12-30, later the same day).** The adversarial
review process stays; the aim is to correct a systematic bias towards
accumulating defensive complexity. Guiding principles to preserve:

> Be adversarial about the guarantees. Be sceptical about the safeguards.
> Validate at the boundaries and trust established invariants within them.
> Require additional complexity to earn its place.

- **Two objectives in the existing review brief**, weighted by component and
  risk. *Correctness adversary*: violations of substantive guarantees;
  economic correctness, research integrity, causality, reproducibility;
  credible failure paths and unsupported assumptions; the strength and
  sensitivity of qualification evidence; whether safeguards detect what they
  claim to prevent. *Simplicity adversary*: unnecessary defensive
  programming and redundant validation; necessity and proportionality of
  proposed safeguards; repeated computation, reconstruction and
  verification; whether existing boundaries already establish the
  invariants; opportunities to remove code, simplify representations and
  reduce maintenance; complexity introduced by earlier correction rounds,
  the reviewer's own recommendations included. A demonstrated opportunity to
  remove unnecessary production code counts as much as a defect that needs
  more code.
- **Dialectical review.** The outcome sought is the best justified
  engineering solution. Implementing agents assess findings and remedies
  critically and may answer with evidence, alternatives or a reasoned
  recommendation to keep existing behaviour. Legitimate resolutions:
  correcting a demonstrated defect; simplifying the implementation;
  strengthening an existing trust boundary; removing redundant protection;
  adding a regression test or development-only assertion; documenting an
  unsupported use; accepting a residual limit under the existing decision
  authority; rejecting a finding on substantive grounds; confirming that no
  change is warranted. Counts of findings, corrections or added safeguards
  do not measure review quality. Reviewer independence and the escalation
  and acceptance authorities are preserved.
- **Trust boundaries and invariant ownership**, as a standing architectural
  principle to develop: validate at trust boundaries; preserve established
  invariants within an operation; revalidate when the underlying evidence
  can credibly have changed. For an important invariant, design and review
  establish its owning component, where it is first established, the scope
  and lifetime of the guarantee, which operations can invalidate it, and
  where renewed validation is necessary. Boundaries include public API
  inputs, external data, user-supplied callbacks, strategy admission,
  mutable objects, persistence, reconstruction, database transactions,
  worker boundaries and externally supplied research evidence. Inside a
  controlled execution path internal helpers ordinarily rely on upstream
  guarantees; calling another internal function is not by itself a trust
  boundary. Account for R's mutable environments, external pointers,
  user-modifiable returned objects and method dispatch. No validation-state
  machinery, extra object hierarchies or general caching framework: clear
  ownership, suitably structured representations and plain internal
  contracts.
- **Simplest adequate remedy** for a finding, as considerations and not a
  mandatory sequence: make the invalid state unrepresentable through a
  simpler design; establish the invariant at an existing boundary; reuse an
  invariant established upstream; add a regression test or development-only
  assertion with existing facilities; document an unsupported use or an
  accepted limit; add production runtime validation where its necessity is
  demonstrated. Expensive consistency assertions that mainly guard against
  internal programming mistakes are candidates for the existing debug
  facilities. Substantive economic guarantees, public input validation and
  integrity requirements stay effective in production. Particular scrutiny
  for safeguards inside the economic fold, per-pulse and per-instrument
  operations, candidate loops and frequently repeated inspection paths.
- **Deletion test**, extending the existing removal controls and applied
  selectively: in an isolated scratch copy, remove a suspected redundant
  check and establish whether tests and relevant qualification witnesses
  still pass, whether invalid inputs are still refused, whether an upstream
  boundary owns the guarantee, whether a supported path can reach the code
  with the invariant violated, what removal gains, and whether any
  substantive behaviour or accepted guarantee would be lost. Passing tests
  alone do not establish redundancy; contracts and execution paths must
  support the conclusion. Not a gate, not a mutation-testing programme, not
  owed for every validation. Production deletions go through the normal
  governance process.
- **Continuous simplification.** Avoiding unnecessary complexity is a
  standing responsibility of implementation and review, so that feature
  releases do not accumulate overhead that later needs a cleanup release.
  Local simplification within the scope of a change; no deletion quotas,
  line-count targets or unrelated cleanup obligations.
- **Initial candidates for the post-publication assessment**, as hypotheses
  only, some inherited from earlier versions: coupling between sweep-review
  presentation consistency and candidate selection; strategy preflight
  complexity and possibly excessive restrictions on ordinary R programming;
  duplicate reconstruction of strategy-state declarations; overlapping
  candidate seed and provenance validation; overlapping retained-history
  validation and downstream panel projection; repeated business-objective
  criterion validation inside candidate loops; repeated walk-forward fold
  validation during identity construction. None is an accepted defect, an
  instruction to remove a safeguard or a commitment. Prioritise by likely
  benefit, architectural significance, risk and cost of verification.
- **The amendment itself stays proportionate.** No additional mandatory
  review rounds, permanent agent roles, separate simplicity review,
  qualification gates or extensive reporting; no dedicated tooling without
  a demonstrated need and separate approval. The principles go into the
  existing review briefs, engineering guidance and decision process as
  economically as possible.

Unchanged by this extension: v0.3.0 scope, qualification requirements,
governance, accepted decisions and schedule; the assessment remains after
publication. Verbatim: the same file, "Twenty-seventh message".

<a id="review-convergence"></a>
**When has review converged? (2026-12-31).** Consider this stopping rule
for *discretionary* inquiry in the v0.3.1 process review. A Hegelian
reading of [dialectic](https://plato.stanford.edu/entries/hegel-dialectics/)
inspires the approach. Let a concrete contradiction expose an assumption
in the design. Preserve what survives the challenge. Challenge the remedy
in turn. A valid objection can still lead to a harmful fix.

Peirce's [account of doubt](https://peirce.org/writings/p107.html) and
his economy of research (Collected Papers 7.139–140) suggest asking which
uncertainty is worth reducing next. [Mayo's severe testing][review-severity]
asks how readily a relevant error could have escaped.
[Rational metareasoning][review-value] asks what another computation could
change. [Assurance cases][review-case] identify challenges to a claim,
its evidence or the inference between them.

> What could another investigation teach us that would change the
> decision, and how would it discover that information?

- **Correctness.** Can we explain why the evidence would expose material
  violations of each guarantee? Address credible counterexamples and
  gaps in the evidence. A missed one-unit error in a parity comparison
  warrants investigation even after thousands of successful comparisons.
  An unmet obligation remains open if time or resources run out.
- **Architecture.** Does the remedy improve the system as a whole?
  Apply the deletion test selectively. Stop simplifying when further
  removal would weaken a guarantee or save too little to justify the
  change. A monitor that could disturb a timing run gives reason to
  reconsider the monitor while retaining the timeout and restoration.
- **Epistemic convergence.** What credible doubt remains? Prefer a
  different way to test it, such as a hand calculation or a planted
  fault. Weigh the likely gain against review, requalification,
  maintenance, new failure risks and work displaced. A fresh reader can
  share the same blind spot.

Once required evidence and reviews are complete, stop discretionary work
when no unresolved credible challenge is likely to change the decision
and the best further inquiry no longer justifies its cost. Only the
existing decision authority can accept a residual risk. Reopen for new
evidence, a changed assumption or an edit that invalidates prior evidence.

Try the question above at the existing escalation after two correction
rounds. A few sentences in the usual handoff suffice. No new round,
round cap, score, role or gate. All governance, independent review,
qualification, escalation and acceptance requirements remain in force.
This proposal leaves v0.3.0 scope and timing unchanged.

[review-severity]: https://errorstatistics.com/wp-content/uploads/2021/02/mayo1997_article_severetestsarguingfromerrorand.pdf
[review-value]: https://arxiv.org/abs/1408.2048
[review-case]: https://www.csl.sri.com/~rushby/papers/confidence22.pdf#page=52

<a id="saved-run-cost"></a>
**First v0.3.1 performance investigation · saved runs (2027-01-01).**
After v0.3.0 publication, start the performance part of the bounded
assessment with [H007](horizon.md#h007), ahead of further fold tuning.
PIT research stays primary. Reuse the WS3/WS9 assessment and statement
counts from [update 122](https://github.com/blechturm/ledgr/blob/6ed4145a079e8bc6d210076e738a891143594efc/dev/release/v0.3.0/messages.md#L3639-L3659).
Which changes explain the extra time to save a Schur run? How much, if
any, of the short independent run regression has the same cause?

The [Schur repeat](https://github.com/blechturm/ledgr/blob/6ed4145a079e8bc6d210076e738a891143594efc/dev/release/v0.3.0/messages.md#L3730-L3755)
confirmed about 90 ms more per saved run against Cut 51. The helper penalty
did not reproduce. The in-memory fold omits durable diagnostic validation.
Keep the short-book comparison separate. It starts at v0.2.2 and includes
experiment construction, fills, equity and close. The [Cut 54 pairs](../../dev/identity/qualification.md#end-to-end-observations)
and [Cut 55 observations](ledgr_v0_2_3_spec_packet/cut55_baseline.md#ws103-installed-comparisons)
used different fixtures under load. Use them to prioritise questions.
Their timings cannot be added or assigned to Schur.

If attribution remains open, use the existing handwritten Schur workload
and timing harness. Check compatibility first. Compare warm, interleaved
fresh IDs on separate stores with equal inputs and economic outcomes.
Time only `ledgr_run()` through return. Start with Cut 53 (`54fc8c27`),
Cut 54 (`df69f65b`) and Cut 55 (`cdbe4b07`). Use Cut 51 (`19c05266`)
and the measured candidate (`ebc9cb24a`) to locate any residual. Stop
once the evidence is sufficient to choose the next action.

- Trace registration, typed owner and node appends, transaction checks
  and configuration reconstruction during validation before commit.
  Separate fresh writes from same-ID reads. Check feature preparation
  and later membership proof costs if the earlier changes fall short.
- Keep diagnostic counts and profiles separate from elapsed comparisons.
  Report the difference per run, variation, overlap and unexplained time.
  Apply the deletion test before proposing fewer checks or batched writes.
  Preserve identity, transaction boundaries, persisted evidence, economic
  results, recovery and contracted refusals.

Bring the smallest supported remedy or a reason to stop to planning.
This schedules investigation only. It adds no v0.3.0 work, measurement
authorisation, release gate or implementation commitment.

<a id="validation-hot-loops"></a>
**Repeated work in hot loops (2026-12-31).** Within the same bounded
assessment after v0.3.0 publication, consider these performance questions
in order. They come from reading `9d0d5e9cf`. Savings remain unmeasured.

1. **Schedules.** In `sweep.R` and `strategy-schedule.R`, can candidates
   share calendar preparation within a window and compile each distinct
   resolved schedule once? Can a fixed rule reuse its validated declaration
   and hash? For mixed cadences, check the cost of parsing and normalising
   explicit dates on every pulse before the compiled schedule lookup.
   Use [H117](horizon.md#h117). The historical Cut 21 timing of 30 ms for
   7,213 sessions measured one compilation. Recheck its relevance today.
2. **Execution specifications.** Trace `ledgr_validate_execution_spec()`
   from construction to fold entry on the direct sweep path. Can one check
   cover both calls, including strategy-state reconstruction and defaults?
3. **Walk-forward identity.** Can both keys share the checked payload and
   the same result when the seed is absent? Establish what stays fixed
   across folds and what depends on the window, parameters or seed.
4. **Business objectives.** In `ledgr_sweep_filter()`, can each criterion
   be checked and prepared once per call while evaluating each candidate's
   evidence separately? See [H110](horizon.md#h110) for this and item 3.
5. **Signals and sizing.** Trace target validation from the signal wrapper
   to the fold. Preserve standalone behaviour and the callback boundary.
   Can sizing reuse instrument positions found while checking names?
   See [H127](horizon.md#h127).
6. **Secondary opportunities.** Where profiles or a straightforward
   deletion warrant it, examine duplicate explicit instrument lookups in
   history requests and repeated compilation of a fixed cost plan per
   candidate. Keep parameter-dependent risk resolution separate.

Use existing workloads and evidence to prioritise the shortlist. Apply
the deletion test above selectively. Check what can invalidate a result
before reuse, especially across callbacks, workers and store reads. Keep
economic results, identity bytes, diagnostics, membership proof and
contracted refusals intact. Where measurements are warranted, compare
elapsed time and allocations alongside complexity. Prefer a simple
deletion over a cache for a marginal gain. Larger ideas stay in Horizon.
This adds no campaign, review round or implementation commitment.

<a id="decision-preview"></a>
##### Preview one portfolio decision

When a revised filing changes a rank in the value-plus-momentum example,
does the strategy request a different position? Does that change survive
the risk limits? Use this case for a bounded [spike](spike_protocol.md).
Keep PIT fundamentals and external regressors primary.

Test the first decision at a specified cutoff given an opening portfolio
and initial strategy state. Try one terminal pulse in memory with no
execution opportunity. Preserve sealed history through the cutoff, the
parent session calendar, the original strategy schedule and the seed.
Reuse the fold for settlement, valuation, sizing, validation and risk.
Keep the ordinary run window rules intact.

Show holdings after settlement, requested and post-risk quantities and
proposed changes by instrument. Retain unchanged positions, restrictions,
valuation warnings and available sizing and intent evidence. Distinguish
a hold from a scheduled skip or a stop. Leave historical state reconstruction,
execution prices, fees, affordability and broker orders outside the preview.

Compare with the first decision of an equivalent ordinary run. Vary the
next open and add a later filing revision. Neither may change the earlier
decision. Check that the strategy runs once when due and never on a skip.
Verify that invalid state updates fail and persistent ledgr state stays
untouched.

**Implement in v0.3.1 only if** a small output extension to the shared fold
passes these checks without slowing ordinary runs or sweeps. Defer the API
if it needs a second decision path, a new execution mode in the loop or a
redesign of state ownership. Record the findings either way.

<a id="capital-flow-feasibility"></a>
##### Can a monthly deposit fund a rebalance?

Limit v0.3.1 to one worked example and a short design note. Trace a monthly
deposit due on a market holiday through the existing calendar, economic
fold, cash ledger, sizing and return calculations. Identify when the cash
becomes spendable and how the first eligible decision sees it. Check what
replay and a walk-forward boundary would need to post it exactly once.

Use the [flat-price example](#external-capital-flows) to distinguish growth
in wealth from investment performance. Record what can be reused, the
smallest changes needed and any unresolved accounting choices for v0.3.2.
Stop there. No implementation, public API or new release gate in v0.3.1.

<a id="indicator-coverage"></a>
##### Expand and consolidate technical indicator coverage

Extend the core `TTR` adapter and add the [`talib` adapter](https://github.com/blechturm/ledgr/issues/2)
under the [C10 decision](#c10-indicators). Keep both packages in `Suggests`.
Users can install ledgr and run built-in indicators without either package.
Researchers choosing a backend should see its input and history requirements
and reproduce its values in a sealed run. This secondary workstream can ship
independently of PIT fundamentals and external regressors, which remain primary.

The [compatibility screen](../../dev/spikes/indicator_compatibility/probe_findings.md)
replaces the preliminary estimates. Count a function once per backend when
at least one form qualifies. The planned totals include earlier rows.

| Stage | TTR | talib | Scope |
| --- | ---: | ---: | --- |
| Current catalogue | 18 | 0 | Retain the [native regressions, MACD readiness and reclassification witnesses](#indicator-numerics). |
| First v0.3.1 batch | 33 | 84 | Add 15 TTR functions and 84 talib candidates, including all seven in issue #2. |
| Further coverage if capacity allows | 40 | 139 | Add 7 and 55 respectively after checking field mappings, outputs and short segments. |

In v0.3.1 apply the [amended verification rules](rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes)
to the [shared framework](rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification).
Check causality, readiness, recovery and execution for every row. Built-ins
retain domain and mathematical checks. For TTR and talib, compare with the
provider on the eligible segment or the isolated window as declared.
Require a recorded basis and exact ordinary and minimum-period checks
before promising bounded history. Preserve the WMA split. Keep sampled
debug comparisons to native and bounded adapter rows. The counts are
candidates. Coverage and tooling remain independent of the PIT release gate.

The [feature-engine amendment](rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-coverage)
covers catalogue consolidation, certification and generated reference
tables. Record [remaining cases](horizon.md#h121) separately.

<a id="sparse-robustness"></a>
##### Private study of parameter robustness from v0.3.1

In `blechturm/ledgr-research`, ask whether a promising setting still works
when deliberately varied, even if a Bayesian optimizer has sampled its
immediate surroundings far more often than other regions. Use the installed
public ledgr API. Record gaps in that API for later review. The study can
continue through v0.3.2 without gating either release or changing the PIT
and corporate action priorities.

Start with a broad plateau and an isolated spike. Add disconnected plateaus
and a noise-only control. Compare full factorial, uniform random,
space-filling and Bayesian searches across repeated seeds and comparable
evaluation budgets. Keep a dense reference separate from the search budget.
Compare the existing lattice where applicable, distance-limited nearest
neighbours, fixed radii, clustering, fresh local perturbations and surrogate
predictions. Apply the [validation study protocol](rfc/rfc_validation_toolkit_v0_1_9_x_synthesis.md#sparse-parameter-study).
Report false declarations of stability, missed regions, abstentions and
cost as density, failures and budget vary. Keep the runner, checks and
evidence private. Return reproducible findings and public API gaps to the
[open questions](horizon.md#h142).

Try promising methods on the [factor strategy](#factor-research) in
v0.3.3, then on random and Bayesian hyperparameter searches for
[externally fitted models](#external-predictions) in v0.3.4. The separate
[private incubation of ledgr.ml](#ml-companion) still starts in v0.3.4.

<a id="equity-continuity"></a>
#### v0.3.2 · Corporate actions, external capital flows and economic continuity

Extend existing dividend and terminal policies to actual recipient holdings
for supported stock acquisitions, mixed acquisitions and spin-offs. The
[exact-quantity RFC](rfc/README.md#exact-equity-quantity-settlement) precedes
the cut. Resolve parent consumption or survival, recipient identity and
valuation outside the universe, basis allocation, fractional entitlements
and cash legs together. Verify atomic posting, refusal, replay and
walk-forward continuity when a held security changes between decisions.

Derive causal total-return features from sealed prices and distributions
without counting cash twice. Keep dividend receivables conditional on a
demonstrated need and reliable payment and knowledge clocks. Treat raw
prices and split events as a separate feasibility decision. Preserve
explicit unsupported outcomes outside the admitted cases. Preserve the
cash, recipient holdings and terminal outcomes needed to construct later
forward-return labels, including for names that leave the universe.
For supported actions, distinguish when an announcement became known
from the effective and settlement dates.

Use the [settlement extension exercise](rfc/rfc_equity_settlement_post_v0_2_0_2_synthesis.md#settlement-extension-check)
to update the ownership map and write the [execution extension guide](horizon.md#h079).
Include behavioural tests for permitted mutations and generated
[accounting and causality cases](horizon.md#h111) for the admitted actions.

Use the exercise, ownership review and extension guide as the first
substantive test of [fold stability](#fold-stability). Assess whether
supported acquisitions, mixed consideration, spin-offs, recipient holdings,
fractional entitlements, basis allocation, external deposits and the associated valuation and
settlement requirements fit the consolidated fold without fundamental
restructuring while preserving:

- One canonical economic fold.
- Existing fundamental phase responsibilities and sequencing where
  applicable.
- Explicit ownership of economic state and permitted mutations.
- Shared execution semantics across durable runs, sweeps and
  walk-forward evaluation.
- One authoritative accounting event stream.
- Consistent publication, reconstruction, recovery and failure semantics.
- Separation of economic execution from providers, research orchestration
  and inspection.

Use the actual extension experience to identify structural deficiencies
and decide which boundaries are mature enough for the stability period.
Avoid speculative preparation or abstractions ahead of demonstrated needs.

<a id="external-capital-flows"></a>
##### External capital flows starting with deposits

Implement dated contributions in the account currency, including a monthly
savings schedule that resolves to the same dated amounts as an explicit
table. Keep funding independent of the strategy's decision schedule. Define
how non-trading days move the posting and order it against settlement,
valuation and decisions at the same instant. Future deposits cannot fund
earlier orders. A deposit adds available cash. The strategy decides whether
to invest it, and ordinary sizing, fees and execution rules apply.

Record deposits separately from opening capital, dividends and trading
profit in the existing ledger. Include the funding inputs and timing rules
in run identity. Use the same fold for runs, sweeps and walk-forward studies.
Verify that recovery, replay and fold transitions preserve each posting
exactly once and that runs without flows retain their existing behaviour.

Show contributed capital, ending wealth and investment gain separately.
Use time-weighted returns adjusted for external flows for strategy comparisons
and derive drawdown, volatility and Sharpe from the adjusted performance
series. Report the investor's money-weighted return from dated investments
and ending wealth when a unique annualised rate exists. Explain unavailable
results when the rate is undefined or ambiguous.

For example, two holdings worth 6,400 and 3,600 become a portfolio worth
11,000 after a 1,000 deposit. With flat prices and no costs, investment gain
and portfolio return are both zero. Leaving the cash idle is valid. Buying
200 of the first holding and 800 of the second restores a 60/40 target
without selling. Keep further [savings and withdrawal questions](horizon.md#h150)
open.

<a id="factor-research"></a>
#### v0.3.3 · Factor research

**Explain how a factor ranking became a portfolio.** Continue the value,
profitability and momentum example with a long-only, sector-constrained
allocation. Compare exposures before the decision, at the requested
weights and after execution. Explain the effect of retained positions,
rounding, prices and rejected trades on the result.

Build [reusable factor panels](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#factor-panels)
that distinguish research and selection masks, native execution
eligibility and held exposure. A stock can leave the ranking while the
portfolio still owns it. Keep missingness explicit. Cover ranks,
percentiles, winsorisation, standardisation, rank-based normal scores,
neutralisation and multi-factor combinations. Group-relative work requires
classifications known at the decision. Preserve optional
[factor and rank evidence](horizon.md#h010)
(LFB-028). A general decision graph still needs its own
[provenance decision](rfc/README.md#strategy-authoring-api).

Use an [external R optimiser](rfc/rfc_portfolio_construction_v0_2_3_synthesis.md#factor-allocation)
with the existing sizing basis. Keep solver choice in the strategy and
execution in the shared fold. Show input coverage, rank persistence and
exposure drift. Evaluate a small further set drawn from quantile migration,
cross-factor correlation, turnover, decay, quantile returns and rank
correlation with forward returns. Apply the core-boundary decision before
placing diagnostics in ledgr or a companion package. Keep future returns
out of strategy inputs.

Review [shared research rules](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#panel-extension-check)
across features, rankings, eligibility, allocation and retained diagnostics.
Revisit [verification reuse](horizon.md#h110) only on measured need.

<a id="session-features"></a>
**Financial calendars.** Design a small, optional set of
[session features](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#session-features)
for strategies and panels. ledgr core owns the venue date, trading-session
index and schedule known at the decision. Start with the last scheduled
session of a month. Leave civil date parts, holiday dummies, cyclical
encodings and Fourier terms to the R ecosystem.

During panel design, [compare existing ML workflows](rfc/README.md#ml-prior-art).
Reuse historical row identities and vintages while keeping training and
scoring populations explicit. Check that the design can express a changing
universe and delayed labels before choosing an interchange format.
Check that an adapter can recover ordered portfolio paths from the
[panel](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#policy-panels)
and represent unequal histories with masks.

<a id="external-predictions"></a>
#### v0.3.4 · Externally trained models

Reuse the [factor panels](#factor-research) as predictors and compare the
imported scores with the factor baseline under the same allocation rules.
Export [causal training rows](rfc/README.md#feature-data-projection-follow-ups)
with a knowledge cutoff per row, forward labels, label availability and
training-window and embargo eligibility. Offer ordinary R data frames and
explicit resampling splits. Keep the choice of estimator and modelling
framework with the researcher.

Demonstrate the [same panel](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#training-interchange)
with a 21-session forward return rank, a quantile regression forest using
`ranger` and a comparable scikit-learn ranking exercise in Python.
Fit both outside ledgr. Compare the two models under identical economic
rules. Separately round-trip one fixed set of scores through both paths
and verify the same eligible ranks, selections and trades.

<a id="recurrent-policy"></a>
**Second reference workflow.** Fit a [recurrent differentiable portfolio
policy](horizon.md#h088) externally in R with torch. Learn a target mix
and how far to move towards it from current holdings, optimising a
portfolio objective after trading costs. Supply frozen coefficients and
their provenance to an ordinary R strategy. Compare with equal weight
and fixed partial rebalancing under the same execution assumptions.
Keep simulated training holdings separate from the actual holdings
used at each test decision. The external producer owns the fit.

Export selected session features with their calendar provenance so
Python can use the same values directly. Show how to derive conventional
predictors in R with `recipes` or `timetk` without adding a core dependency.
Keep dates and indices out of the default predictor set.

Give [imported predictions](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#prediction-identity)
their own identity. Link them to the supplied training and model identities,
training window, checkpoint where applicable, scoring window, input vintage,
producer and availability time. Reopen a decision and identify the eligible
score that drove it.

Test a delayed label, a revised input and a prediction produced too late.
Keep labels training-only and reject ineligible scores. A timestamp on
an imported score cannot prove the external fit was leakage-free. Settle
identity and leakage rules with the [ML design](rfc/README.md#ml-architecture)
before use. The external producer still owns fitting and model storage.

<a id="ml-companion"></a>
**Private incubation, maintainer decision 2026-12-26.** From v0.3.4
onwards, incubate `ledgr.ml` privately in `ledgr-research`. Start with
one optional package for the forest and recurrent policy examples.
Exercise the [public panel and prediction interfaces](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#ml-panel-boundary)
while fitting remains external. Document any missing public capability
for the relevant RFC. The companion may depend on ledgr and use only
its public API. Core must install and run independently.

Continue incubation through [managed fitting](#ml-research). Review
[graduation criteria](#companion-boundary) against maintaining the
examples alone. Publication is a separate decision and no core release
depends on it.

Use both workflows to [test the public boundary](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#companion-extension-check).
Verify that core still works without the companion or a training backend.

<a id="research-consolidation"></a>
#### v0.3.5 · Conditional research validation

Use the preceding experiments to decide whether a consolidation release
is worthwhile. Candidates include comparing factor specifications and
[data vintages](horizon.md#h107), tracing predictions to selections, counting
[related trials](horizon.md#h093) across sweeps and extending selection-bias
diagnostics. Review [infeasible allocations](horizon.md#h042) if the
reference strategy needs constraint relaxation. Any change to execution
policy stays with the [execution RFC](rfc/README.md#execution-policy).
Address [sweep throughput](horizon.md#h117) and memory only
where those workflows demonstrate a material constraint.

Review the [private study](#sparse-robustness) only if it reveals a
recurring need. A worked recipe may suffice. If the evidence warrants a
distinct sparse diagnostic, open a focused validation RFC on neighbourhoods,
coverage, [trial accounting](horizon.md#h093) and selection bias. Apply the
[package boundary review](#companion-boundary) before choosing a home.
Implementation needs separate approval. Keep search algorithms and
surrogate fitting in the R ecosystem.

Compare the [change evidence](#complexity-containment) since v0.3.0
with dependency growth, recurring hotspots, duplication, API growth,
maintainer friction and resource regressions. Use repeated costly changes
or demonstrated workflow problems to select a bounded consolidation.
Skip this release if the evidence supports continuing directly to v0.4.x.

Include the [fold stability observations](#fold-stability) in this
assessment where the preceding experiments provide evidence.

<a id="ml-research"></a>
### v0.4.x · Reproducible machine learning

Move from consuming predictions to managing the fitted artifacts behind
them. Start with a long-only [quantile regression forest](horizon.md#h028)
that predicts the cross-sectional rank of 21-day forward returns. Compare
its selections with the factor baseline, then test monthly refits on a
rolling window. Verify that imported scores and in-process predictions
from the same fit produce the same eligible ranks. The first workflow must enforce
all required cutoff, label, embargo, preprocessing and failure rules from
the start. Later increments generalise them.

From the first managed fit, [reproduce calendar inputs](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#calendar-inference)
and the researcher's preprocessing at scoring time, including across refits.

Before accepting the v0.4.0 architecture, [test synchronous inference](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#inference-spike)
with a portfolio-dependent predictor. For fixed market inputs, prefer
scores prepared per fitted window when causally equivalent. Consider a
`mizu` adapter in `ledgr.ml` only if the comparison warrants it.
Also [compare independent and batched fits](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#policy-fitting)
for the recurrent policy before architecture acceptance. Keep GPU training
optional. An ordinary R learner must work without torch, Python, a GPU or
a worker pool.

Review [ML4T's model planning and family dispatch](rfc/README.md#ml4t-fit-lessons)
before fixing the adapter interface. Compare independent GPU batches with
processing one fold at a time under a memory limit. Both must preserve
the same fitting tasks and their evidence.

| Proposed increment | Research outcome |
| --- | --- |
| v0.4.0 | Identify each fit, persist its artifact and distinguish its predictions. Reproduce the complete supervised strategy, reconstruct inference and check the same lifecycle for the policy. |
| v0.4.1 | [Plan rolling and expanding refits](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-plan) outside the pulse loop. Batch independent fits or process one fold at a time. [Recover completed fits](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-recovery) individually. Record deployment and failures per window. |
| v0.4.2 | Generalise fitted transforms and imputation. Verify isolation across partitions, including within a batch. |
| v0.4.3 | Select models and hyperparameters on inner validation windows. Assess [checkpoint selection](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#fit-checkpoints) there. If separately accepted, assess [local robustness](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#nested-robustness) there too, keeping outer tests untouched. Reuse identical fits across execution-only variants. |
| v0.4.4 | Trace decisions to model versions, predictions or policy coefficients and inspect changes across refits. |

**[Core and companion responsibilities](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#ml-package-boundary).**
Core supplies a minimal R fit and predict interface, the logical
[fitting plan](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#ml-dispatch-boundary),
a sequential runner, eligibility, selection, deployment, recovery and
verifiable evidence. Preserve one economic fold and one strategy API.

The [private companion](#ml-companion) adapts modelling frameworks,
fitted transforms, artifact formats, parallel CPU and GPU training,
optional Python inference and model diagnostics as the corresponding
core interfaces become available. Libraries and user code supply the
estimators, solvers, loss functions, tuning algorithms and serving tools.
Keep the forest and recurrent policy as worked examples. A general
model registry remains outside ledgr and ledgr.ml.

Assess managed fitting and inference against the
[fold stability objectives](#fold-stability) in the existing reviews.

### Indicative direction beyond v0.4.x

| Release family | Research question and likely work |
| --- | --- |
| v0.5.x | Could the strategy execute? Order lifecycle, persistent and partial orders, [average daily volume limits and realised participation](horizon.md#h058), impact, capacity, cash allocation and interactions with corporate actions. Use the [fold maturity objectives](#fold-stability) when planning order scheduling. |
| v0.6.x | What does the portfolio cost to finance? Borrow, shorting, leverage, collateral, margin, gross and net exposures and long-short construction. Explore [joint allocation and internal crossing across sleeves](horizon.md#h011) once ownership is defined. Revisit bounded shorting earlier if factor research requires it, subject to the [shorting contract](rfc/README.md#shorting-leverage-contract). Use the [fold maturity objectives](#fold-stability) to frame financing and settlement across v0.6.x–v0.7.x. |
| v0.7.x | How do mixed assets settle? Currencies, FX, futures, multipliers and rolls. [Non-spot accounting](rfc/README.md#cross-asset-accounting-events) precedes new economic events. Options may need a separate cycle. |
| v0.8.x | What changes within a session? Calendars, time since venue open, time to scheduled close, timestamps, intrabar fills, latency and large histories. Measure scale earlier without promising intraday execution. Use the [fold maturity objectives](#fold-stability) when reviewing clocks and event sequencing. |
| v0.9.x | Can a paper adapter reconcile external orders, fills and account state? |
| v1.0.0 | Can a small live strategy operate reliably? Reassess the core and adapter boundary before committing to live scope. Use the [fold maturity objectives](#fold-stability) when reviewing the paper-to-live boundary. |

The [2026-12-20 decision](#next-release-scope-dispositions) still supersedes
the old [OMS version assignments](rfc/rfc_ledgr_oms_seed_synthesis.md#2-roadmap-sequencing).
Preserve the economic prerequisites. Coordinate execution policy with the
order management system (OMS). The OMS precedes paper trading and reconciliation, which precede
live trading. Version labels alone confer no execution capability.

### Independent work and retained boundaries

The separate public `ledgr.crypto2` adapter and `ledgr-bench` study may
proceed independently after v0.3.0. Neither gates the research series.
The PMwR slice stays in [WS3](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35).
Keep [research organisation](horizon.md#h105), [selective sharing and
import](horizon.md#h106), the [research browser](horizon.md#h067),
[shared storage](horizon.md#h108), [long-lived archives](horizon.md#h103),
[external research sessions](horizon.md#h109) and production observability
open without assigning a release. Revisit shared memory on measured need.

<a id="provider-partnerships"></a>

- **Data provider partnerships (2026-12-23).** Contact Andy at StockFit
  on the second business day after the [post-v0.3.0 pkgdown refresh](#pkgdown-alignment)
  is live and verified. Approach Sharadar second. Use the first conversation
  to agree on the [v0.3.1 comparison](rfc/README.md#pit-provider-spike)
  and clarify retention rights. Before starting the seven-day
  trial, prepare the synthetic cases, SEC filings and runner and set
  aside time to evaluate the results.
  If the evaluation succeeds, discuss [renewable developer access in
  exchange for adapter maintenance](horizon.md#h132).
  Assess each integration separately. Keep adapters private unless written
  permissions, independent demand, maintenance capacity and the
  [companion criteria](#companion-boundary) support publication. Use only
  public ledgr functions. Neither a new agreement nor a public adapter
  is required for core releases or certification.
- **Research evidence.** A stored explanation answers what happened to
  a request. Recovering arbitrary factors or a model decision graph needs
  a [recording decision](rfc/README.md#strategy-authoring-api). External
  predictors need [vintage-aware inputs](rfc/README.md#instrument-master-data).
  Fitting and refitting add a [separate training boundary](rfc/README.md#ml-architecture).
- **Portfolio accounting.** The selective sizing basis leaves capital
  ownership across mandates open. [Separate sleeves](horizon.md#h011)
  need an ownership decision. A quantity step, a fixed-point lot and
  [recipient quantity settlement](rfc/README.md#exact-equity-quantity-settlement)
  solve different problems. Cut 46 settled exact agreement of supplied
  lots with public opening positions. Cut 50 confirmed that unpaid
  entitlements survive a handover even when the holding is sold.
- **Scale and execution.** Worker and intraday measurements can identify
  a bottleneck. They confer no broader execution capability. A new
  [native kernel](rfc/README.md#compiled-execution-envelope) needs fresh
  evidence against the current R kernel. The historical compiled sweep
  numbers cannot qualify it.

<a id="agent-research"></a>
### After v0.3.0 · Agent-assisted research

**Maintainer decision, 2026-12-24.** Revive `auditr` after v0.3.0 ships.
Use it to find where agents using ledgr produce plausible but wrong
research and to test whether focused skills help. This work leaves the
[scope freeze](#scope-freeze) and [inspection audit](#inspection-reporting-ux)
unchanged. The versions below identify opportunities to test against
available capabilities. No package release, certification or CRAN
submission depends on this work.

- **Baseline first.** Reuse the separate [auditr](https://github.com/blechturm/auditr)
  package for versioned tasks, scripts, reports, logs and feedback. Start
  with installed public docs and synthetic data. Have an independent
  reviewer replay the scripts against withheld cases and check the economic
  results. Keep artifact checks and agent feedback separate from that verdict.
- **Pilot three or four user skills.** Version them alongside ledgr. Start
  with recurring failures in strategy authoring, sweep selection, validation
  or run inspection. Point to installed help and runnable examples for the
  tested version. Compare [matched attempts](horizon.md#h134) with and
  without skills. Fix general API and documentation problems at source.
- **v0.3.1–v0.3.2.** Preserve the unaided [PIT adapter experiment](rfc/README.md#pit-agent-adapter).
  Test an adapter skill separately with a fresh agent. Expand coverage only
  where [skills](horizon.md#h135) reduce observed errors or effort without
  sacrificing correctness.
- **v0.3.3–v0.3.4.** Revisit a [local, read-only MCP companion](horizon.md#h136)
  if the public inspection API can answer the questions and direct R access
  leaves a demonstrated gap. No server implementation is scheduled.
- **v0.4.x.** Extend the evaluation to [ML research](#ml-research) as
  training and prediction evidence becomes available.

<a id="pkgdown-alignment"></a>
### Post-release chore · Align pkgdown with blechturm.com

**Maintainer decision, 2026-12-23.** After v0.3.0 ships, refresh the
ledgr documentation site before starting [active promotion](#research-series).
Deploy the styling independently from `main` without waiting for v0.3.1.
This sits outside [WS12](#teaching-scope) and adds no package release,
certification or CRAN gate.

Use the existing pkgdown theme settings and local CSS. Carry over
blechturm.com's typography, colours and navigation styling in light
and dark modes. Keep the hex logo, search, reference index, in-page navigation
and stable links. Use generous spacing for tutorials and explanations.
Keep function signatures and argument tables easy to scan.

Check the rendered homepage, Quickstart, a long article and a function
reference on desktop and mobile. Verify contrast, keyboard focus, code
copying, wide tables and plot legibility in both modes. Keep further
[visual design questions](horizon.md#h129) separate from the refresh.

<a id="research-series"></a>
### Public research series and adoption

Editorial amendment (maintainer, 2026-12-29).

**Editorial guidance only.** No release, certification or CRAN decision
depends on marketing, an external site, a companion launch or audience
response. Keep the existing package demonstrations and claim checks.
Versions below identify capabilities a story can use, with no publication
deadline.

Build the public research series on blechturm.com around substantive
empirical investment questions. Lead with the economic or methodological
problem and use the investigation to show how ledgr helps researchers
construct, execute, inspect, reproduce and challenge a strategy. Each
article should aim for a useful finding regardless of whether it favours
the strategy or ledgr. Negative and inconclusive results are legitimate
outcomes. Follow one equity strategy through successive releases. Extend
the initial momentum portfolio as new capabilities open research questions.

<a id="first-public-study"></a>

**Can you invest more by investing less?** (working title)

The first public empirical study after v0.3.0 builds on the existing
monthly momentum workload and historical Sharadar research infrastructure.
It asks how closely a portfolio constructed at the decision close can be
implemented at the next open, and whether a cash reserve can improve
realised exposure by reducing unaffordable purchases.

Indicative baseline

- Historical point-in-time S&P 500 membership and available daily history
  from 1998 onwards, subject to verified coverage and economic admissibility.
- Long-only, equal-weight top 20 by trailing 252-session price momentum,
  rebalanced monthly without optimising the investment signal.
- Decision-close sizing, next-open execution and USD 100,000 initial capital.
- Explicit assumptions for transaction costs, valuation, dividends, terminal
  events and cash returns.
- Intended cash reserves of 0%, 0.25%, 0.5%, 1%, 2%, 3%, 5% and 10%.

These are proposed specifications to be finalised in `ledgr-research`.

Primary research questions

- How often do intended purchases fail because cash is insufficient at
  execution?
- How far does realised exposure deviate from requested exposure?
- Can a smaller intended investment fraction produce greater realised
  investment?
- How much of the discrepancy comes from overnight price movements,
  transaction costs, rounding, failed sales or existing portfolio constraints?
- How do these effects vary over time and across market conditions?
- What are the consequences for turnover, risk and realised performance?

Prioritise implementation quality and economic attribution. Treat historical
investment performance as secondary. Reopen completed v0.3.0 runs and use
retained evidence to explain actual fills and missed purchases without
rerunning the strategy.

Potential extensions depend on the initial findings. Consider 5, 10, 20, 50
and 100 holdings, different initial portfolio sizes, whole-share and
fractional quantities, transaction costs, rebalancing frequency, drift
bands and partial rebalancing. Distinguish continuous, path-dependent
simulations from matched comparisons of single rebalances with identical
opening states where the public API supports faithful comparison. The
economic effects of deterministic execution priority under insufficient
cash may warrant a separate article and inform future execution-policy and
OMS decisions. It confers no authorisation to alter current execution
semantics. See the [execution-policy RFC](rfc/README.md#execution-policy).

Use the existing research governance and experiment conventions in
`ledgr-research`. Preserve historical membership, decision-time information
boundaries, explicit economic assumptions, incomplete outcomes and
unsuccessful attempts. Distinguish recorded facts from reconstructed
quantities. Take particular care with the limits of split-adjusted share
units when reading portfolio-size and whole-share effects, and with dividend
knowledge and payment assumptions, terminal-event handling, historical
coverage and selection bias. Distinguish exploratory findings from
independent validation. Do not present the historically best-performing
reserve as an optimal investment policy.

Keep licensed vendor data, private snapshots and restricted evidence in the
research environment. Subject to data rights, aim to publish aggregate
findings, reproducible analysis code, a small redistributable synthetic
example, a portable example store and instructions for researchers supplying
compatible historical data. The public example should reproduce the economic
mechanism. Reproducing the full historical findings requires the historical
data.

| Capability available | Question for a worked example | Editorial themes |
| --- | --- | --- |
| [v0.3.0](#first-public-study) | Can I reopen a simple momentum run and explain a fill and a missed purchase without running the strategy again? | Execution feasibility, cash reserves, portfolio concentration, rebalancing and decision reconstruction. |
| [v0.3.1](#pit-inputs) | Which value and profitability ranks change when a late filing or revision becomes known? | Point-in-time value and profitability signals, filing availability and revisions. |
| [v0.3.2](#equity-continuity) | What do I own after a spin-off puts a new security outside my universe? | Corporate actions, recipient holdings and economic continuity. |
| [v0.3.3](#factor-research) | Why did the executed sector exposure exceed the requested cap? Trace the retained holdings, prices and trades. | Factor combinations, portfolio optimisation, sector constraints and realised exposure. |
| [v0.3.4](#external-predictions) | Can an external score beat the factor baseline under the same allocation rules, and was it available in time? | External predictions and learned allocation policies against the factor baseline. |
| [v0.4.x](#ml-research) | Which training data, code and fitted artifact produced that score? | Reproducible training, deployment, refitting and prediction provenance. |
| Later execution releases | Where do implementation constraints limit the strategy at scale? | Liquidity, capacity, persistent orders, financing and increasingly realistic execution constraints. |

An early engineering story could revisit PMwR after the core rewrite.
Wait for the qualified post-release
[comparison](rfc/README.md#benchmark-methodology) in `ledgr-bench` and show
workloads where either engine wins. The internal WS3 record alone cannot
support that article.

Use the ledgr page on blechturm.com as a starting point for reproducible
investment research in R. Offer a first example alongside the article feed
and a short route to installation and help. Link articles to runnable
examples and the relevant pkgdown guides and function help.

After the [pkgdown refresh](#pkgdown-alignment), invite experienced users
to try tagged examples through v0.3.2 under the
[pre-CRAN policy](rfc_cycle.md#pre-cran-compatibility-policy).
Ask whether they can reproduce, explain and change a decision. Consider
broader outreach once the factor workflow works end to end, then reach
ML practitioners with external predictions. Reuse the material before
investing in a [book or separate example repository](horizon.md#h119).

Empirical work, experiment plans, scripts, measurements, results and
research artefacts belong in `blechturm/ledgr-research` after v0.3.0 ships.
Keep the private portfolio-rebalancing research and the independently
scheduled EXP-0004 machine-learning integration exercise. Route product
deficiencies through existing feedback and prioritisation. Research
findings authorise no product changes. This amendment starts no work,
reserves no machine time, allocates no agents and creates no tickets.
The v0.3.0 scope freeze, governance, agent responsibilities, qualification
gates, shipping priorities and publication schedule remain in force.

### Canonical R and native acceleration

Keep one economic fold. Contracts define behaviour and canonical R remains
the executable oracle. Developers must be able to implement, test and ship
every new economic capability in R without waiting for accelerator support.
[Execution policy](rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md#3-mechanisms-and-their-limits)
stays in the fold. A new capability may narrow where an accelerator applies.

Assess [maturity](horizon.md#h118) for each numerical operation. For example,
the arithmetic for consuming an ordered lot can remain stable while rules
for borrowing, settlement or corporate actions evolve. Check the assumptions
about inputs, state and ordering against foreseeable extensions before
committing to a native implementation.

First remove redundant work, share immutable preparation where safe and
improve representation and allocation in R. Pursue a native kernel only
when a measured bottleneck limits a real research workflow and the expected
end-to-end benefit justifies ongoing maintenance and verification. Use the
[compiled execution review](rfc/README.md#compiled-execution-review)
to weigh those costs and plan for withdrawal. [Generation from R](horizon.md#h094)
remains an open question. This direction schedules no implementation and
changes no dependency or runtime default.

## Boundary

The design tree stays under `inst/design` as source-checkout evidence and is
excluded from built packages by `.Rbuildignore`. Cut 14 established and tests
that build boundary. Cut 15 deliberately performs no path rewrite, mirror,
redirect tree, or compatibility shim.
