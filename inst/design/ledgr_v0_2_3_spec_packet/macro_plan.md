# ledgr v0.3.0 Macro Plan

<a id="ledgr-v023-macro-plan"></a>

**Role:** living. Within-release planning.
**Status:** accepted 2026-10-28 (revision 8, drafted by Claude and amended
by the maintainer).
**Authority:** [Remaining order](#remaining-order) binds uncut work within
this release. The [roadmap](../ledgr_roadmap.md#next-release) owns release
scope and sequence. [tickets.yml](tickets.yml) alone sequences an accepted cut.

On 2026-12-20 the maintainer chose v0.3.0 for the
existing v0.2.3 cycle and accepted [revision 32](#revision-32).
[Revision 33](#revision-33) adds examples within that scope.
[Revision 34](#revision-34) adds a fold review and a publication spike to M1.
[Revision 35](#revision-35) moves the peer study to `blechturm/ledgr-bench`
and adds a recorded PMwR slice to WS3.
[Revision 36](#revision-36) records the product review, the single-file
scope and reusable R functions in WS11–13.
[Revision 37](#revision-37) adds the package-wide inspection and reporting
UX audit to WS11 and its teaching follow-up to WS12.
[Revision 38](#revision-38) adds two research evidence checks and a
measurement spike to M1.
[Revision 39](#revision-39) adds README verification and explicit fold
state ownership to M1.
[Revision 40](#revision-40) froze scope, narrowed WS11 and M1,
deferred nonessential plots and retained the blog migration.
[Revision 41](#revision-41) restores the full WS11 inspection and
reporting audit.
[Revision 42](#revision-42) restores the terminal publication spike to M1.
[Revision 43](#revision-43) clarifies sweep measurements and the parked
architecture questions within the existing freeze.
[Revision 44](#revision-44) removes external publishing from release
criteria and keeps package teaching in WS12.
[Revision 45](#revision-45) adds the certified TTR corrections to stage D.
[Revision 46](#revision-46) extends that work to built-ins and additional
TTR forms after paired histories changed trades.
[Revision 47](#revision-47) adopts Diátaxis within R2 and WS12.
[Revision 48](#revision-48) separates the cost of retaining research
evidence from avoidable work in short runs.
[Revision 49](#revision-49) sets the tone for the existing WS12 introduction.
[Revision 50](#revision-50) clarifies how WS3 interprets costs across workloads.
[Revision 51](#revision-51) adds three research questions to the WS11 audit.
[Revision 52](#revision-52) clarifies the R2 review and WS12 example checks.
[Revision 53](#revision-53) adds an offline demo project spike to WS12.
[Revision 54](#revision-54) uses Windows lifetime counters for H1 memory.
[Revision 55](#revision-55) applies the accepted external indicator
contract to stage D, inspection, teaching and release evidence.
[Revision 56](#revision-56) records the PARAM-1 blocker and the native
representation decision. [Revision 57](#revision-57) routes the accepted
inspection and reporting design through those boundaries.
[Revision 58](#revision-58) separates reconciliation and routes reader costs.
[Revision 59](#revision-59) accepts the R2 documentation decisions.
[Revision 60](#revision-60) adds first-screen checks and links the WS11a
sweep sensitivity question to the WS12 teaching example.
[Revision 61](#revision-61) uses the remaining reviews to record a
maintainability baseline. Automated checks start in v0.3.1.
[Revision 62](#revision-62) assigns 74 governance findings to existing
reviews. The report stays advisory.
[Revision 63](#revision-63) schedules the design consistency pass in WS12
and WS13. The existing governance process applies throughout v0.3.0.
[Revision 64](#revision-64) adds three questions about work outside the
fold stages to M1, WS3 and WS9a.
[Revision 65](#revision-65) asks WS11b to check how researchers use
public results and WS12 to teach the verified paths.
[Revision 66](#revision-66) separates the M1 grid correction from later
research on sparse parameter searches.
[Revision 67](#revision-67) keeps public-workflow friction found in WS12
as evidence for later reviews.

<a id="pit-scheduling"></a>

**Scheduling clarification, 2026-12-22.** The maintainer's
[observable-data amendment](../rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-scheduling)
changes only the later release sequence. For v0.3.0 apply the separate
[teaching amendment](#revision-44).
See the [release criteria](#7-release-definition-of-done).

Keep `ledgr_v0_2_3_spec_packet/`, `packet: "v0.2.3"`, the RFC and evidence
paths, and every cut, workstream and LDG identifier. Continue the existing
numbering. Older version labels identify the development cycle. This
amendment opens no cut and changes no contract, code, package version or ref.

### Revision history

Revision 2 applies
the [Type 2 review](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/macro_plan_review.md) (RESTRUCTURE) as dispositioned in
the [response](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/macro_plan_response.md), the maintainer's scope answers of
2026-10-28 (Section 6) and the release-process proposal of the same day.
Revision 3 records the accepted typed-accounting synthesis of 2026-10-29 and
moves WS8 into one ordered cut with WS7 after execution-core consolidation.
Revision 4 records the maintainer's 2026-10-29 fold-carrier amendment: the
dense oracle now precedes a focused design and implementation of common typed
stage carriers, which precedes removal of the second execution path.
Revision 5 records the maintainer's 2026-10-31 performance-convergence
amendment: the post-consolidation peer record now leads to one bounded,
evidence-driven optimization cut when the finished core misses its targets.
Revision 6, accepted separately by the maintainer on 2026-10-31 before this
cut was drafted, records the peer-scaling amendment: warm
book lifecycle, real parameter grids, worker-level candidate batching and
feature preparation become named evidence instead of being hidden inside
setup or strategy time.
Revision 7 records the maintainer's 2026-11-01 WS4b decisions after Cut 5:
the implied bar-native pulse clock, strict dense coverage, removal of the
exported `ledgr_backtest()` constructor and one structured final-pulse
non-execution diagnostic, plus the Option B rule that a fixed basket is the
full-membership, always-tradable, never-stale case of the canonical substrate.
Revision 8 records the maintainer's 2026-11-02 entropy amendment: a hot-path
ban-list test that may only shrink (rule 17), and one holistic review of the
core and the test suite with two subtraction cuts (WS14a) between the
WS7/WS8 cut and the WS14 measurement.
Revision 9 records the maintainer's 2026-11-03 acceptance of the per-pulse
durable records synthesis: pulse-level resume is retired, the logical
decision trace stays exact with physical compression only by exact
reconstruction, and the work joins the ordered WS7/WS8 cut as WS15.
Revision 10 records the maintainer's 2026-11-03 acceptance of Cut 11:
workstreams 23, 24 and 25 own macro WS7, WS8 and WS15 in that order, with
LDG-3200 freezing the shared trace before any reader change. tickets.yml now
solely governs their implementation sequence.
Revision 11 records the maintainer's 2026-11-03 acceptance of the lean fold
core synthesis with its amendment: a lean core grows under `dev/lean_core/`
as WS16 after the WS7/WS8/WS15 cut, WS14a's product subtraction cut becomes
the atomic switch cut, and there is no cap.
Revision 12 records the Cut 12 routing (accepted 2026-11-06): workstreams 26, 27 and 28 own
WS16's first checkpoint (interface table and stage recorder, FIFO kernel,
memory preparation), measured from the d5b3a151 pin. The maintainer accepted
the cut on 2026-11-06.
Revision 13 records the
[lean core pulse plumbing synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md),
accepted by the maintainer on 2026-11-06 after the Type 1 final review
(PASS_AFTER_PATCHES, patches applied in 0f531a04): its Section 6 amends rules
15 and 16, WS16, WS14a and WS14 for the pending WS16 lean core only, with
local notices at each amended section.
Revision 14 records the maintainer's 2026-11-14 sequencing for WS16 (point 8
of the compact-state loop): R-floor stage 2b, then a lean-orchestration
simplification cut on `dev/lean_core/`, then slices 3-5 and the switch;
package simplification stays in WS14a after the switch, and the standing
instruction to remove work and abstractions before adding compiled kernels,
caches or fast paths.
Revision 15 records the maintainer's 2026-11-14 decision (Cut 18,
`amendment_lean_owned`): fold-only package checks and computations the lean
loop calls per pulse may be reimplemented in the lean core before the
switch, and the switch cut's resulting obligations are listed under WS14a,
"Lean core switch".
Revision 16 corrects that entry (maintainer, 2026-11-14, after workstream
36's close review round 1): the replaced package functions remain the
lean checks' fallback and differential oracle; a deletion-readiness audit
classifies each fallback dependency before the switch.
Revision 17 records the maintainer's 2026-11-27 direction on portfolio
transition policies: extend the existing U2 and U3 design scenarios and the
post-switch sweep-architecture seed's design inputs, without adding a
workstream or authorizing a learning framework or session API.
Revision 18 records the switch closed (Cut 28, workstreams 48 and 49): the
lean core is the package's one fold engine and the old fold is deleted. The
WS14a test cut is next, then the product cleanup cut, then WS14.
Revision 19 records the maintainer's 2026-12-02 routing of the test-lanes
RFC: the WS14a governance chore becomes a small governance cut that also
implements that RFC's accepted synthesis, after the product cleanup cut and
before WS14.
Revision 20 records the maintainer's 2026-12-02 decision on the size of the
suite after Cut 29: Cut 29 closes as ticketed, and a second test cut with a
keep-list (default delete) follows the product cleanup cut and precedes the
governance cut.
Revision 21, accepted by the maintainer on 2026-12-03 with the plain-test-suite
synthesis, records Cut 29 closed (2026-12-03) and the maintainer's
decisions of 2026-12-03: no time gates for the test suite; the test-lanes
synthesis withdrawn; the keep-list cut replaced by a test rebuild cut that
starts from scratch under the plain-test-suite RFC; and the order test
rebuild cut, then the product cleanup cut, then the governance cut, then
WS14.
Revision 22 records the maintainer's 2026-12-06 WS14 amendment: measure
Sharadar and dense workloads separately, take straightforward measured wins
first, then reprofile before deciding whether another bounded pass is worth
doing. This supersedes the one-pass limit in revision 5.
Revision 23 records the maintainer's 2026-12-06 narrow WS58 exception for
the named Cut 31 defects and their detecting tests. The subtraction rules
remain unchanged for WS57.
Revision 24 puts snapshot hashing and narrower internal metadata reads
first, then fresh profiles before cutting bounded history preparation or
sweep reuse. Revision 25 advanced the binary DuckDB candidate for review;
revision 26 records its acceptance and routes the first pass to Cut 33.
Revision 27 records the maintainer's 2026-12-12 decision that redesigning the
stored diagnostic trace is in scope for this release: WS17 routes it through
the open decisions of the diagnostic-records amendment and orders its
implementation cut after WS14 and before the final format/data freeze.
Revision 28 records the maintainer's 2026-12-12 decision that a stopgap for
the DuckDB storage fault lands as its own one-ticket cut (Cut 42) before
Cut 41's timing.
Revision 29 records the maintainer's 2026-12-13 acceptance of the
diagnostic-records synthesis: WS17's design is decided, its cut may now be
written, and WS17 takes reserved LDG-3210 over from WS9b.
Revision 30 records the maintainer's 2026-12-13 decision that the
disposition refusal found by WS17's rounding work gets its own fix ticket
(reserved LDG-3339).
Revision 31 (recorded 2026-12-18) brings in the maintainer's 2026-12-10
WS9-11 scope and the two accepted WS10 syntheses (optional sizing basis,
2026-12-06; price precision and quantity steps, 2026-12-11). They were
written in planning worktrees on those dates, there under the label
revision 27, and reached this branch only now: measurements decide WS9;
bounded spot capability is part of WS10 with a private adapter; WS11
evidence collection began while Cut 39 ran. It also records the maintainer's
2026-12-18 order for WS10: the precision cut first, then the sizing basis.

Revision 32 (2026-12-20) sets the remaining order from the
[Cut 46 close](https://github.com/blechturm/ledgr/blob/c19354310e7a7b6d04c684fa56f9cc8a73dd1af7/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml#L9405-L9439).
Cuts 28-32 switched to one fold and closed the test, cleanup and governance
work. WS14 ended with Cut 41. Cut 42 protects newly written stores from the
DuckDB fault. Cuts 43-46 closed diagnostic storage, precision and lot
accounting, the optional sizing basis and the carried-opening check.
The [revision map](#revision-32) identifies the changed decisions.

[Revision 33](#revision-33) (2026-12-20) connects the WS10 settlement
review, the WS11 research tasks and the WS12 teaching pass to specific
cases drawn from the ML4T Backtest comparison.

[Revision 34](#revision-34) (2026-12-21) places the
[fold state audit and terminal publication spike](#fold-state-audit)
in stage D, before WS3 and WS9 measure the retained product.

[Revision 35](#revision-35) (2026-12-21) places the peer study in the
public repository `blechturm/ledgr-bench` and starts it inside v0.3.0
with one recorded, non-gating slice: ledgr against PMwR.

[Revision 36](#revision-36) (2026-12-21) leads with explaining a recorded
decision and keeps portability and reusable helpers in v0.3.0.

[Revision 37](#revision-37) (2026-12-21) adds the inspection audit before
the public API is frozen.

[Revision 38](#revision-38) (2026-12-22) places the
[research evidence checks and measurement spike](#research-validation)
in stage D before integrated measurement.

[Revision 39](#revision-39) (2026-12-22) makes the
[README checks](#readme-execution-checks) and
[fold state ownership table](#fold-state-audit) part of the stage D audit.

[Revision 40](#revision-40) (2026-12-22) applies the
[scope freeze](../ledgr_roadmap.md#scope-freeze) to the remaining work
and release criteria.

[Revision 41](#revision-41) (2026-12-22) restores the
[package-wide inspection and reporting audit](#ws11-inspection-reporting)
to stage D.

[Revision 42](#revision-42) (2026-12-22) restores the
[terminal publication spike](#terminal-publication-spike) before the
integrated WS3 and WS9 measurements.

[Revision 43](#revision-43) (2026-12-22) separates repeated candidate
work in WS3 from job dispatch in WS9b and refines the
[sweep architecture seed](#sweep-architecture-seed).

[Revision 44](#revision-44) (2026-12-22) separates package documentation
from the timing of the three essay moves and other outreach.

[Revision 45](#revision-45) (2026-12-22) admits four existing TTR families
under the correctness exception. Wider certification stays in v0.3.1.

[Revision 46](#revision-46) (2026-12-22) adds bounded-window regressions,
scalar equivalence and a focused rolling calculation study to stage D.

[Revision 47](#revision-47) (2026-12-22) clarifies page roles and installed
discovery in the existing stage E pass. Scope and order stay fixed.

[Revision 48](#revision-48) (2026-12-23) connects the M1 lifecycle review
to the existing WS3 and WS9 comparison against v0.2.2.

[Revision 49](#revision-49) (2026-12-23) applies the same descriptive
opening to the README and pkgdown homepage during stage E.

[Revision 50](#revision-50) (2026-12-23) applies the distinction between
retained evidence and avoidable work to the existing stage C workloads.

[Revision 51](#revision-51) (2026-12-23) asks WS11 to assess aligned
series, indicator testing and candidate comparisons across folds.

[Revision 52](#revision-52) (2026-12-23) covers consistency across guides,
visible examples, research iteration and troubleshooting navigation.

[Revision 53](#revision-53) (2026-12-23) asks whether preparing a demo
on first use can simplify setup while preserving independent inspection.

[Revision 54](#revision-54) (2026-12-23) retains the Cut 52 H1 decision
recorded as revision 51 in `1b49b7b6`. Only its number changed at merge.

[Revision 55](#revision-55) records the 2026-12-22 indicator decision
after revision 54 in this checkout. It replaces the proposed provider
repairs in revisions 45 and 46. [Cut 53](tickets.yml) closed that work.

[Revision 56](#revision-56) (2026-12-22) places identity and representation
in stage D. Cut 54 closed [PARAM-1](#param-1).
[Revision 57](#revision-57) records the inspection handoffs at those cuts.
[Revision 58](#revision-58) (2026-12-22) applies inspection D3 after Cut 54.

[Revision 68](#revision-68) (2026-12-29) records the decided release
measurement campaign and amends the Sharadar grid cells and the
shared-memory comparison for v0.3.0.

Inputs: the roadmap and the [inventory reconciliation](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/inventory_reconciliation.md).

**Release goal.** A researcher can build a causal strategy with reusable
R functions, evaluate alternatives and reopen a portable file to explain
why a trade happened or did not. Demonstrate a rerun with the stated
dependencies and certify one candidate on the existing core.

This plan records dependency order and workstream boundaries. It does not
override contracts or accepted RFCs and authorizes no production change. Once
a cut is accepted, `tickets.yml` alone sequences it. Inventory IDs (C1, X3,
...) refer to the reconciliation.

## 1. Planning rules

[Revision 32](#revision-32) updates rules 5, 9 and 16 for release completion.

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

1. **Two tracks.** Decided work is implemented now; the remaining RFCs run
   beside it. A design finishes before the code it governs, not before all
   code.
2. **Measure, cut, review, implement.** Each implementation workstream
   measures its baseline, writes its cut, gets a Codex cut review, then
   implements. Close reviews walk the seven optimization antipatterns and
   record an end-to-end timing.
3. **Hard edges are labelled.** Section 2 marks each edge as a technical
   prerequisite, a binding constraint, an evidence prerequisite or a
   preference. Only the first three block.
4. **Oracles before deletions.** Current native outputs are recorded before
   any handler or engine code changes. Dense-mode removal is checked against
   the peer suite's dense parity lane, those outputs and the frozen v0.2.2
   real-data reference.
5. **Identity is recorded per cut.** Each cut states its impact on snapshot
   content identity, run configuration identity and the store format
   fingerprint, and refuses incompatible artifacts when it lands. No reader
   keeps an old store usable. Development uses fresh fixtures; the private
   Sharadar lake is rebuilt once, at the final format/data freeze after the
   last identity-changing cut. Set `Version: 0.3.0` before the final
   identity-sensitive records. Run registration, strategy provenance and
   saved sweeps record the package version. Walk-forward includes it in
   [session identity](../../../R/walk-forward-identity.R#L222-L236).
   Account for that change when comparing records across versions.
6. **Every cut is release-ready.** Each cut records its release-impact class
   (product tests, documentation, schema/identity, dependencies, performance
   records, none) and updates tests, examples, teaching and `NEWS.md` in the
   same cut.
7. **Teaching is acceptance.** The strategy API is accepted when its pattern
   article executes and every example passes the maintainer's cold read. A
   later cut that changes a taught behavior updates its example in the same
   cut. For Cut 52 alone, the maintainer moved the personal read to WS12
   under [teaching_review](tickets.yml). Execution stays in Cut 52.
8. **The release ends in promotion, not engineering.** A full release
   rehearsal runs before the final cut. The final cut contains only
   candidate preparation, certification and promotion; a product defect
   after certification rejects the candidate.
9. **v0.3.0 is pre-CRAN.** Defer export tiering (C9), the first-release
   NEWS collapse (M6) and submission-only work until CRAN is chosen. Keep
   Windows checks, the R floor, minimum dependencies and the
   [pre-CRAN policy](../rfc_cycle.md#pre-cran-compatibility-policy).
   Rebuild incompatible stores from source. Add no compatibility path.
10. **Measure what is unknown, once.** Probes and spikes measure effects
    nobody knows yet. A cut cites an effect a spike already measured instead
    of measuring it again (maintainer, 2026-10-29, after cut 4).
11. **Measure while drafting the cut.** Before a cut is accepted it runs
    every oracle and checker it relies on against the unchanged base, on a
    later day than the recording when clocks can matter, and settles every
    surprise in the cut text, so implementation raises no new maintainer
    decision (maintainer, 2026-10-29, after cut 4).
12. **No separate A/A ticket.** An A/A timing run is needed only when the
    shared timing harness or the host changes; otherwise a gate's
    alternating pairs carry their own noise evidence (maintainer,
    2026-10-29, after cut 4).
13. **Proportional gates.** A timing gate covers the cells where the cut's
    changes carry real regression risk; an effect a spike already settled
    is cited, not gated (maintainer, 2026-10-29, after cut 4).
14. **Keep the native representation.** The [representation decision](../ledgr_roadmap.md#native-representation)
    supersedes the 2026-10-30 exception for identity and cold records.
    Follow the [native representation contract](../contracts.md#contract-json-durable-bytes)
    for experiment and snapshot identity. Keep typed values on pulse,
    fill and event paths. Apply the [coding rules](../manual/optimization_coding_style.md#rules)
    when reviewing changes to those loops.
15. **Clarity is a design goal, reviewed like performance.** Representation
    changes follow the clarity rule in
    `manual/optimization_coding_style.qmd` (carrier contract, axis
    discipline, external-entry validation, debug assertions and contracted
    economic guards under R1-R5, readable canonical R, small
    explicit stages, commented indexing). The WS4a RFC includes the carrier
    contract table. The close reviews of WS4a, WS4b, WS7 and WS8 carry a
    cold-read item: a clean-context reviewer explains each changed stage
    from its code and the carrier contract alone, and a stage that cannot
    be explained is a finding (maintainer, 2026-10-30).
16. **Measure performance at milestones.** The 2026-10-31 decision
    replaced the timing parts of rules 2 and 13 because intermediate
    representations changed repeatedly. Retain the WS4b and WS7/WS8
    comparisons and the accepted WS16, WS14 and cut-specific gates.
    WS16's 2026-11-05 exception used floor v1, stage isolation, matched
    regression and line budgets to assess the replacement core. Those
    results stand. WS3 and WS9 own the final matched ledgr comparison
    under the shared timing harness. Explain any material miss and obtain
    a correction or an explicit disposition before certification. The
    [resource contract](../contracts.md#contract-verification-release-gates)
    continues to apply to changes that trigger it.
17. **Hot-path bans are enforced by a test, not by prose.** Agents copy the
    nearest existing code more readily than they follow written rules, so
    one surviving instance of a banned pattern becomes the template for the
    next change. A test walks the call graph from the fold stage functions
    and fails on canonical JSON encode or parse, `match()`, `%in%`,
    `setdiff()`, `setNames()`, `unique()`, `data.frame()`,
    `as.data.frame()`, `rbind()` and `all.equal()` in any function reached
    per pulse or per fill. Current instances start in a recorded baseline
    that may only shrink; a new entry needs a stated reason accepted by the
    maintainer, such as the single `collapse::fmatch()` at the strategy
    target boundary (WS14, ID-matching amendment). The test lands in the
    next cut drafted after this amendment (WS6 or a chore cut), not inside
    the accepted Cut 7 (maintainer, 2026-11-02).
    **Amended (maintainer, 2026-11-02, later the same day): no enforcing
    test.** Cut 8 built the test and the maintainer withdrew it as tooling
    the WS14a test cleanup would remove again; the cut is not merged
    (branch `claude/rule17-banlist`). The bans stand and are enforced in
    review: close reviews walk the seven shapes, and code added to per-pulse
    paths may not add these calls. A one-off scan of today's instances
    (`dev/bench/v0_2_3_hot_path_scan/`, 267 calls in 186 function rows) is
    WS14a input. Read "rule-17 baseline" below as that scan, re-run by
    hand.

## 2. Dependency structure

### Remaining order

**Maintainer decision, 2026-12-20, [revision 32](#revision-32).** The
following order governs the remaining work. The letters group outcomes
and do not allocate ticket or workstream numbers.

**Scope frozen, 2026-12-22.** Finish the work below. Under the
[roadmap](../ledgr_roadmap.md#scope-freeze), an addition must address a
demonstrated correctness or data-integrity defect, a material obstacle
to one of the six research tasks, or a requirement for reliable
certification or publication. Record the evidence and smallest remedy
in the existing review. Other findings go to [Horizon](../horizon.md#open)
or a later release. The [full inspection audit](#revision-41) and the
[terminal publication spike](#revision-42) are in scope. The maintainer
also admitted [native representation and PARAM-1](#revision-56). The product
freeze still follows stage C.
Use [revision 61](#revision-61) within these stages. The observations
do not change their order or exit conditions.
Review [the selected references](#revision-62) when integrating Cut 58,
checking inspection, preparing documentation and verifying portability.
Use [revision 63](#revision-63) to reconcile design guidance in stages E and F.
Use [revision 64](#revision-64) in the existing stage D review and stage C profiles.
Carry the [WS11b findings](#ws11b-public-workflows) from D into the
[WS12 examples](#ws12-public-workflows) in E under [revision 65](#revision-65).
Keep [revision 66](#revision-66) within M1 and the existing sweep example.
Keep [revision 67](#revision-67) within the WS12 editorial pass in E.

| Stage | Work and exit condition |
| --- | --- |
| A. Release identity and scope | Closed in [Cut 47](tickets.yml) on 2026-12-20. The active indexes, agent notes, RFC routes, release branch, DESCRIPTION and NEWS use v0.3.0. Historical paths and numbering remain in place. Rule 5 still governs final records. |
| B. Economic transparency and correctness | Disclosure and the run-list footer closed in [Cut 48](tickets.yml). The WS13 terminal check was restored in [Cut 49](tickets.yml). [Cut 50](tickets.yml) closed H10 on 2026-12-21. Resolve any further demonstrated accounting defects before the freeze. |
| D. Research workflow and public API | After [PARAM-1](#param-1) closed in Cut 54, follow the [representation order](#representation-order) with [inspection revision 3](#revision-57) as [amended](#revision-58). Complete WS11's six tasks and the [package-wide inspection and reporting audit](#ws11-inspection-reporting). [Cut 52](tickets.yml) closed on [reusable helpers](#ws11-helpers) and the local [Cut 51 handoff](#ws11-portability). See the [performance decisions](#cut-52-speed). [Cut 53](#revision-55) closed indicator correctness and capture. WS11 retains public inspection. Decide the core boundary, repair material gaps and close M1 including [README verification](#readme-execution-checks), [state ownership](#fold-state-audit), the [terminal publication spike](#terminal-publication-spike) and [both research checks](#research-validation). |
| C. Performance and resources | Prepare WS3 and WS9 early. Measure the retained product after B and D, including [short independent runs](#short-run-costs). Settle worker budgets and resolve material findings under the scope freeze. Repeat affected checks. Complete [revision 35](#revision-35)'s PMwR record and validate it on the frozen build under its rerun and reuse rules. |
| Freeze | After the last product and identity change, freeze the API, economics, version, identities and stored formats. Rebuild the production Sharadar lake once. Record integrated results on that build. |
| E. Documentation and onboarding | Start roxygen work early. [Revision 59](#revision-59) accepts R2 and retires the demo spike. Apply [Diátaxis in WS12](#ws12-diataxis) on the frozen product alongside integrated verification. [Demonstrate the recorded decision](#ws12-portability), execute handoff and helper examples, check [package navigation](../ledgr_roadmap.md#teaching-scope) and obtain the maintainer's cold read. |
| F. Certification and publication | Prepare WS13 alongside B-D. After integrated evidence and E, rehearse end to end. Reserve the final cut for candidate preparation, certification and maintainer-approved promotion. |

A finding that changes the product returns to its owning cut. Refresh
affected evidence before proceeding. No general optimization pass follows
C. An accepted cut continues to own its own tests, help, teaching and NEWS.

### Dependency record

The [earlier phase diagram](https://github.com/blechturm/ledgr/blob/c19354310e7a7b6d04c684fa56f9cc8a73dd1af7/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#2-dependency-structure)
records the path from A0 through the switch. Retain these edges for the
work they govern. The remaining order above replaces the old critical path.

| Edge | Kind |
| --- | --- |
| A0 -> WS1 | evidence prerequisite |
| WS3 dense lane -> WS4a | evidence prerequisite: freeze both current modes before changing the common carrier |
| typed-fold-carrier RFC -> WS4a | binding constraint: the RFC fixes carrier authority, types, validation and allocation gates |
| WS1 -> WS4a | preference (less ownership conflict; the shared handler consumes the fold carrier) |
| WS4a -> WS4b | technical prerequisite: consolidate semantics only after both current modes produce the same typed contract |
| WS4b -> WS5 runtime | binding constraint: dense is frozen and synthesis D3 authorizes no new execution-mode branch |
| WS4b -> WS7/WS8 cut | binding constraint (roadmap: merge readers after one run shape) |
| accepted typed-accounting synthesis -> WS7/WS8 cut | binding constraint: the synthesis binds the authoritative fields, typed replay boundary and ordered workstreams |
| accepted per-pulse durable records synthesis -> WS15 | binding constraint: Sections 2-7 bind what runs store and how diagnostics read; one store version with WS7/WS8 |
| frozen full-trace baseline -> WS7, WS8 and WS15 | evidence prerequisite: record the canonical trace before any reader or writer in the cut changes |
| WS5 -> WS6 | technical prerequisite (synthesis D1 fixes the input layout) |
| WS5, WS6, WS7 -> J | evidence prerequisite for WS5 acceptance |
| WS9b budget decision -> H9 if justified | technical prerequisite for daemon reuse |
| WS4b, WS5, WS6, WS7/WS8/WS15 and execution-sensitive WS10 cuts -> WS14 | evidence prerequisite: optimize the surviving core, not an intermediate representation |
| WS14 close -> WS3 and WS9 final record | evidence prerequisite for certification, using retained ledgr workloads |
| WS6 and the WS7/WS8/WS15 cut -> WS14a review | evidence prerequisite: review the surviving core once, not intermediate shapes |
| WS7/WS8/WS15 cut accepted -> WS16 | binding constraint: its close is the pinned reference build (lean-fold-core synthesis Q2) |
| WS16 families accepted, memory and worker evidence (WS9b) -> WS14a switch cut | binding constraint: lean-fold-core synthesis Section 5 switch gate |
| WS16 open -> execution-sensitive WS10 cuts | binding constraint: wait for the switch, or rebase and reprove the lean core after each accepted change |
| WS14a product subtraction cut -> WS14 checkpoint | evidence prerequisite: measure the core after deletion, so the optimization budget is not spent on waste |
| WS14a product subtraction cut -> test cut | binding constraint: each cut freezes the other side, so tests guard product deletions and the product guards test deletions |
| accepted plain-test-suite synthesis -> WS14a test rebuild cut | binding constraint: the rules exist before any test is written |
| WS14a test rebuild cut -> product cleanup cut | binding constraint: the cleanup runs on the rebuilt suite, which detects the registered faults; the old suite's tests of internals would block the cleanup's removals |
| WS14a product cleanup cut -> governance cut | evidence prerequisite: the governance cut codifies the rules as the rebuilt suite and the cleaned product use them |
| R2 decision, WS11b and WS14 -> editorial pass -> rehearsal | evidence prerequisite: edit the documentation once, for the surviving API and core, before certification |
| WS14a product subtraction cut -> final format/data freeze | binding constraint (rule 5): deletions that change identity land before the freeze |
| each economics RFC -> its implementation | binding constraint |
| accepted synthesis of the diagnostic-records amendment's open decisions -> WS17 cut | binding constraint: the RFC decides the stored form; nothing is implemented before it is accepted |
| WS14's last pass (Cut 41) closed -> WS17 cut | preference: one change at a time on the publication path; the RFC work needs no cut and starts earlier |
| WS17 cut -> final format/data freeze | binding constraint (rule 5): it changes the diagnostic codec rule and the store version |
| R2 -> M5, M7; H4 -> M5 | binding constraint |
| H4 -> C10 ADR -> C9 | binding order, with C9 deferred to a CRAN release |
| last identity-changing cut -> lake rebuild | binding constraint (rule 5) |

## 3. Workstreams

Descriptions of closed workstreams preserve their design and evidence.
Use [remaining order](#remaining-order) for open work and
[tickets.yml](tickets.yml) for cut status.

### WS1. One output handler (C6, R3; H6 measured after)

One handler behind a DuckDB or memory sink replaces the persistent and memory
handlers and their parity suite. R3's fold-phase obligations ride here.
- **Route:** direct tickets; the first cut. **Gate:** byte-identical outputs
  against A0; committed-run versus sweep gap re-measured (H6).

### WS2. RNG reproducibility (X1, absorbs H8)

Pin the RNG kind wherever ledgr seeds; restore the caller's RNG with
`seed = NULL`; widen preflight RNG detection; one documented recipe.
- **Route:** direct tickets. **Gate:** 1- versus 2-worker equivalence for a
  strategy seeded from `ctx$pulse_seed`; the NMOF `LSopt` probe reproduces.
- **Amendment (maintainer, 2026-10-29):** widening preflight RNG detection
  leaves WS2 and is parked in the horizon ("Ambient RNG detection for
  strategies"); cut 4 decision (11) records why (accepted as cut 3, renumbered).

<a id="ws3-peer-benchmark-suite-x4-full-scope"></a>

### WS3. Integrated ledgr performance and parity (X4)

[Revision 69](#revision-69-attribution) defers detailed internal attribution.

Include [verified snapshot opening with WS9a](#verified-open-follow-up)
on the retained product. Preserve the Cut 57 comparison limits and exceptions.
Use the same WS3 and WS9a profiles to [distinguish shared preparation
from repeated checks](#revision-61) in runs and sweeps.

<a id="cut-53-short-runs"></a>

**Cut 53 short runs.** The [original flat bar-native comparison](../../../dev/feature_parity/evidence/ldg3390/README.md#diagnostic-costs)
showed 500 to 570 ms (+14%, three warm runs per build during a package
build). A post-close replay of [cost.R](../../../dev/feature_parity/evidence/ldg3390/cost.R)
alternated the installed `24299fa7` and WS94 builds in both orders. Across
six fresh processes per build with three warm runs each, run medians
were 595 and 585 ms, means 602 and 608 ms and preparation medians 260 ms
on both. With ordinary prices and the same eight outputs (omit BBands),
both builds had a median of 610 ms over 12 warm runs each. The replay did not
reproduce the 14% gap. These diagnostics establish no speed verdict.

Recheck flat and ordinary prices with identical definitions under controlled
load. Keep the original ordinary basket and fragmented histories as separate
controls. In the [short-run profile](#short-run-costs), prioritize repeated
registration, certification and engine fingerprinting across independent
books (about 96, 71 and 29 ms respectively on the instrumented candidate).
Separate those costs from the native EMA calculation (0.54 ms) and the
extra SMA ATR group (11 to 18 provider calls including causality checks,
4.79 to 6.05 ms). Preserve scalar arithmetic and distinct history rules.
The profile used eight warm runs per build. Timings can overlap and do
not explain the original 70 ms difference.

[Revision 32](#revision-32) keeps the ledgr evidence in v0.3.0. Cut 2
closed the dense prerequisite with oracle `cbf25359` and a descriptive
baseline. Keep A0 independent, using the recorded pin outcomes since
Cut 27. Use matched builds for ratios. Preserve the earlier records.

- Compare the retained core with v0.2.2 on equivalent workloads. Reproduce
  the dense oracle, pin outcomes and private real-data reference, or bring
  each difference to the maintainer with its cause and owning decision.
  Distinguish changed execution rules from numerical drift.
  For walk-forward, isolate the package-version effect on the session ID,
  derived fold test run IDs and candidate reproduction keys. Before the
  comparison, WS3 owns reconciliation of the session input list in
  [execution identity](../contracts.md#contract-execution-identity) with
  [the version input](../../../R/walk-forward-identity.R#L222-L236).
  Bring the wording to the maintainer. Keep the existing identity rule.
- Measure fixed baskets and point-in-time Sharadar separately. Include
  cold preparation, warm independent books, feature preparation, a durable
  run through results, reopening, full diagnostics, a single explanation
  and repeated reads. Separate sweep work from durable publication.
- Keep the 2026-10-31 parameter-grid commitment. On one prepared experiment
  run 10, 100 and 1,000 candidates with 1, 2 and 4 workers where admissible.
  [Revision 68](#revision-68-grids) amends the Sharadar cells for v0.3.0.
  Record computation and retained output separately with the existing
  public clocks, and separate dispatch and collection only where existing
  telemetry credibly permits ([revision 69](#revision-69-workers)).
  Preserve strategy-first execution. Repeated one-candidate sessions answer
  a different question from a grid.
- On representative cells of those grids, profile one worker to separate
  sweep preparation, candidate initialisation, P1 market and valuation
  work, context construction, strategy calls, portfolio transitions and
  accounting, and diagnostic and result construction. Distinguish work
  done once, once per distinct input and once per candidate. Use phase
  clocks and operation counts alongside uninstrumented wall times.
  [Cut 41, A-27](../../../dev/bench/v0_2_3_cut41_reading_removals/reading/reading_pass_list.md#2-for-the-sweep-architecture-rfc)
  attributed 10.4 of 25.7 seconds to P1 on one three-candidate workload.
  Separate the shareable part from book-dependent work where measurable.
  Record any unresolved share. P1 time alone cannot establish potential savings.
- Share workloads with WS9, report wall time and process peaks together,
  and refresh affected records after changes. Keep the protocol and
  comparison labels in the [benchmark manual](../manual/benchmark_methodology.qmd)
  current when clocks or labels change.

<a id="workload-costs"></a>

**Interpreting costs across workloads (stage C).** Use the existing
measurements to distinguish costs that grow with pulses, instruments,
distinct features, trading activity or retained records from the cost
of starting each book. Where profiles allow, separate feature preparation
from indicator calls, context construction and access from user strategy
code, order planning from accounting, and terminal publication from replay
during result reads.

Judge potential savings against end-to-end time for that workload.
Report overlapping samples and unresolved costs as such. Apply the
[short-run distinction](#short-run-costs) between work that preserves
research evidence and work that can be removed with the same guarantees.
A gap to a peer alone establishes neither the cause nor the time ledgr
could save. Horizon holds the open questions about [features](../horizon.md#h126),
[context access](../horizon.md#h127) and [accounting replay](../horizon.md#h128).

<a id="outside-fold-costs"></a>

**WS3 and WS9a · Work outside the fold stages.** Use the existing
profiles and the [M1 lifecycle findings](#m1-run-lifecycle). Report
counts and elapsed time separately for each question.

- **Small fill results.** In the [short runs](#short-run-costs), separate
  [accounting replay](../../../R/backtest-fills.R) from counting fills,
  creating the temporary table, appending rows, reading them back in order
  and cleanup. Distinguish empty reads, results that fit in one batch and
  larger reads where observed. Assess which round trips a small result
  could avoid while preserving bounded memory, exact leg order and fees,
  recording pulses and corruption refusals.
- **Feature preparation.** Across overlapping walk-forward training
  windows, compare total [feature cells calculated](../../../R/history-features.R)
  with distinct cells by definition, instrument and time. Separate work
  that must change with the calculation start, knowledge cutoff, revisions
  or history policy. Within each window, count how often ledgr rebuilds
  availability masks and segments for indicators that share required
  fields, history class and carry rules. Preserve terminal breaks,
  warm-up, point-in-time visibility and causality checks. Report unresolved
  overlap separately. Repeated cells alone do not establish safe reuse.

<a id="short-run-costs"></a>

**Short independent runs (stage C).** Include `12x90_N100` in the
matched comparison of installed v0.2.2 and the retained build. Use the
shared timing harness and [revision 35](#revision-35)'s workload and
clock boundaries. Verify equivalent inputs, decisions, fills and balances.
Time 100 independent durable books with distinct IDs on one reusable
preparation per arm. Materialize fills, cash, holdings and equity inside
both clocks. Report cold and warm elapsed times, variation, milliseconds
per book and peak memory.
Keep the peer record separate.

Distinguish these books from 100 separate one-candidate sweeps and the
existing grid of 100 candidates on one prepared experiment. Describe
what each retains. The elapsed difference between workflows with
different outputs cannot isolate the cost of durability.

Profile separately from uninstrumented timings. Compare early and late
books and repeat with a fresh store in a warm process to distinguish
store growth from warm-up. Attribute the **difference between versions**
as well as total time per book.

- Time store open and checks, history preparation, registration and
  resume, P1–P5, terminal publication, result reads and close. Count
  queries and appends. Measure transactions and checkpoints separately
  where possible.
- Record rows by evidence category and average persisted bytes per book
  estimated from store growth at comparable checkpoints. Describe any
  differences in coverage, including diagnostics and provenance. Report
  construction, persistence and integrity verification time separately.
- Identify repeated work within each phase. Count it as avoidable only
  where the same evidence and guarantees can be preserved. Report
  overlaps and unresolved costs explicitly. A phase total or a repeated
  query count alone cannot establish savings.

Assess the effect on [research tasks](../ledgr_roadmap.md#research-ux-completion),
especially editing a strategy, running it and inspecting a trade. Apply
[rule 16](#1-planning-rules) before certification. For a material miss,
record the cause, user impact and correction with repeat measurements,
or the maintainer's explicit disposition of the residual cost. Route
deferred work to [H007](../horizon.md#h007).

The [separate peer project](../rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes)
owns peer provisioning, the full post-consolidation reruns, authoring
comparisons, the Quarto report and eventual driver retirement. Preserve
D1-D11 and Amendment 1 for that work. No peer installation or report gates
v0.3.0. No external performance claims until the complete suite and
reproducible report are accepted.

**Amended by [revision 35](#revision-35) (maintainer, 2026-12-21).** The
peer project lives in the public repository `blechturm/ledgr-bench`.
WS3 owns one recorded, non-gating slice in v0.3.0: ledgr against PMwR on
the four workloads revision 35 defines. The full study and publication
remain after the release.

<a id="ws4-minimal-execution-core-consolidation-c1-m8b"></a>

### WS4. Typed carrier, then minimal execution-core consolidation (C1, M8b)

**WS4a, typed fold carrier.** Before deleting either current execution path,
replace their common hot-path list graph with fixed typed stage contracts. The
public strategy `ctx` and strategy return stay ordinary ergonomic R objects;
P2 normalizes the return once. The internal boundary uses a fixed fold state,
a fixed observation made of atomic vectors, indices and shared references, a
normalized decision, one columnar execution/economic-event batch, a bounded
columnar diagnostic batch, and small typed stop/status and timing results.
It does not preserve list-per-fill entries, wrap the same fills in a second
`accounting_events` list, or repeatedly recover vectors with `lapply()` or
`vapply()`. Validation belongs at carrier construction boundaries rather than
inside each field read. No persisted schema or public API changes here.

- **Route:** a bounded allocation/profile probe, then a focused Type 2 RFC and
  direct tickets. The current dense and availability paths both produce the
  carrier before either is removed. **Gate:** A0, the dense oracle and the
  v0.2.2 reference preserve exact economics and event order; registered
  list-versus-columnar clocks and allocation records cover no-fill,
  sparse-rebalance and wide all-fill shapes; mutations detect reintroduced
  list-per-fill and growing diagnostic-segment representations.
- **Amendment (maintainer, 2026-10-30, shape audit):** the carrier also
  covers four representations the text above does not name. Evidence:
  `dev/spikes/shape-audit/`.
  - **Lot state (F7).** Typed flat segments on the run axis, applied once
    per pulse. Today it is a named list per instrument, with two axis-wide
    name lookups and a copy of the instrument-length vectors on every fill;
    that is 19% of a canonical sweep and 28% of a durable run. Lots stay the
    only position authority (typed-accounting synthesis 3.2).
  - **The event-batch buffer (P18).** It writes by index. Today
    `ledgr_fill_row_buffer_add_many()` copies whole environment-held
    columns on every call.
  - **The strategy return is validated once per pulse (P10).** Today
    `ledgr_validate_post_risk_targets()` repeats the full validation, even
    with an empty risk plan.
  - **The memory sink's equity record (P17)** is typed, with no
    `as.POSIXct` per pulse.
- **Amendment (maintainer, 2026-10-30, typed-fold-carrier acceptance):** the
  [accepted synthesis](../rfc/rfc_typed_fold_carrier_v0_2_3_synthesis.md)
  binds the carrier; the cut follows its Sections 3-5. One fold-owned
  equity record replaces both the availability accumulator (P4, moved here
  from WS4b) and P17. Dense emits the carrier from the normalized decision
  onward; its observation and context path is not retyped. WS4a and WS4b
  are adjacent cuts.

**WS4b, one execution path.** With the carrier fixed, consolidate onto one
execution path on the availability core, settle the disclosed implied
calendar, decide the fate of `ledgr_backtest()`, and add the final-bar no-fill
disclosure (M8b). The carrier is the common contract against which the two
current producers are compared; WS4b does not redesign it.

- **Amendment (maintainer, 2026-11-01):** Cut 6 binds four product choices.
  A fixed-basket snapshot without declared sessions derives a run-local
  bar-native pulse clock from ordered distinct bar timestamps; it invents no
  venue open or close and next-pulse execution keeps the next bar timestamp.
  Such a snapshot remains strictly rectangular over the requested instruments
  and executable range, with any missing bar refusing before the fold; missing
  data policies require declared sessions. The exported `ledgr_backtest()`
  constructor is removed, while the existing run-result class and methods stay.
  The final pulse is observed and decided normally, but a target requiring a
  later pulse produces no fill or accounting event and records the structured
  `final_pulse_no_execution` diagnostic without a warning or refusal. Cut 6 is
  a decision-bearing Type 2 spec cut and introduces no public policy knob.
  A fixed basket is the full-membership, never-stale case of the canonical
  prepared execution substrate; it adopts the declared-session path's history,
  carry, affordability, supported-target, evidence, failure, context, equity
  and finiteness semantics. The cut records every resulting dense-output
  difference explicitly rather than retaining a dense compatibility profile.

- **Route:** direct tickets, Type 2 at cut. **Gate:** dense parity lane, A0
  and the v0.2.2 reference unchanged, or each difference decided.
- **Amendment (maintainer, 2026-10-30):** WS4b also owns the consolidated
  path's per-pulse floor. Its evidence adds a timing comparison against today's
  dense path on the no-fill, sparse-rebalance and wide all-fill shapes. Macro
  rule 16 supersedes the earlier instruction to bind per-workstream timing
  bounds: this is a descriptive post-unification milestone, not a ticket gate.
  Per-pulse state normalization and serialization
  (no per-instrument padding for undeclared asset state), the availability
  context refresh, per-pulse valuation and diagnostic flushing are in scope.
  Evidence: `dev/spikes/ws4a-carrier-probe/` (availability floor 6.6 s
  against dense 2.1 s); a same-strategy no-fill profile attributes about
  2.2 s of the difference to padded state JSON and 1.4 s to context refresh
  (`dev/spikes/pmwr-performance/`).
- **Amendment (maintainer, 2026-10-30, JSON audit):** "diagnostic flushing"
  includes the reconciliation's per-pulse `detail_json` encode
  (`R/fold-engine.R:1462-1483`; audit row H5). The `canonical_json()` cache,
  which serializes and SHA-256-hashes every argument to look itself up (H4),
  is retired in the cut that removes its last per-pulse caller (WS4b or
  WS5, whichever lands last). Retiring it earlier makes the remaining
  callers pay full encodes. Evidence: `dev/spikes/json-hot-path-audit/`.
- **Amendment (maintainer, 2026-10-30, shape audit):** per-pulse valuation
  includes two more items (evidence: `dev/spikes/shape-audit/`):
  - the stale-mark trace's `all.equal()` call per stale instrument
    (`R/fold-engine.R:1002-1007`, I3);
  - the equity-fact accumulator's list per pulse, unpacked with `vapply()`
  at finalisation (`R/fold-phase-contract.R:164-190`, P4). Moved to WS4a
  by the typed-fold-carrier acceptance (2026-10-30).
- **Milestone disposition (2026-11-01):** the final Cut 6 candidate improves
  all three declared-session cells and the bar-native wide cell against
  v0.2.2. Against the post-WS4a attribution base, however, all three
  bar-native cells are red: no-fill and sparse are about 2.7 times slower and
  wide is 1.588 times slower.
  The matched telemetry probe locates the difference in the fold loop rather
  than cold preparation or finalisation: the bar-native no-fill loop moves
  from about 1.27 seconds to 5.46 seconds while the declared-session loop
  improves from about 6.34 seconds to 5.31 seconds. Both arms are installed
  packages; bar-native preparation moves from 0.58 to 0.80 seconds. This is the measured
  semantic premium of routing fixed baskets through the canonical substrate,
  not authority to restore the deleted dense path. WS5 owns the already-bound
  eager context removal; WS14 must reproduce all three red bar-native cells and
  profile the surviving P1/P2 loop before choosing any further optimization.
- Cut 4 closed C4. [Revision 32](#revision-32) routes the H10 settlement
  review to WS10 and makes H9 conditional on WS9's measurements.

### WS5. Strategy authoring API (X3; accepted synthesis)

Implement the [accepted synthesis](../rfc/rfc_strategy_authoring_api_v0_2_3_synthesis.md).
The spec cut resolves its Section 6 and registers its Section 4 evidence in
Phase A; schema, selection and article drafts may start then. The runtime
(flat `ctx`, position facts, verbs, declared state, schedule predicate,
required capital and costs) follows WS4b. H3 is settled in this cut.
- **Acceptance:** at J, on the merged reader: rounding and refusal
  disclosures, the executed pattern article and the maintainer's cold read.
- **Amendment (maintainer, 2026-10-30):** declared state keeps D5's
  author-facing semantics, but its stored form is typed vectors along the
  decision axis, not list-per-ID canonical JSON written every pulse. This
  supersedes D5's "retain list-per-ID asset storage". The WS5 cut decides
  persistence and resume checkpoints under the pre-CRAN refusal policy.
  Evidence: `dev/spikes/pmwr-performance/` (named-list state is about 20% of
  a wide run).
- **Amendment (maintainer, 2026-10-30, JSON audit):** `intent_reason` is
  stored as a typed string column in the diagnostic batch, not encoded as
  `canonical_json(list(intent_reason = ...))` every decision pulse
  (`R/fold-engine.R:886`, audit row H6). `ledgr_run_explain()` reads that
  column instead of parsing JSON (`R/availability-results.R:85-94`, H13).
  Evidence: `dev/spikes/json-hot-path-audit/`.
- **Amendment (maintainer, 2026-10-30, shape audit):** the flat `ctx`
  replaces the eager per-pulse `ctx$vec` / `bar_index` construction and its
  name matching on both producers (`R/pulse-context.R:804-1005`, P9). That
  construction is about 19% of the dense no-fill floor, and the WS4b
  amendment covers only the availability context refresh. Evidence:
  `dev/spikes/shape-audit/`.
- **Amendment (maintainer, 2026-11-02, ID matching):** the WS14 ID-matching
  rule applies already to the code WS5 touches. The close reviews of its
  target and state workstreams check it there: no per-pulse ID matching
  inside the fold, and an identity fast path before one `fmatch()` at the
  strategy's target boundary.
- **Implementation close (2026-11-02):** Cut 7 completed workstreams 15-18
  through `34a06c6d`. The flat lazy context, canonical position facts, plain
  selection and strict weights, ctx-first targets, required investor inputs,
  typed declared state, sizing evidence and executed strategy teaching are
  implemented and independently reviewed. WS6 receives the accepted flat
  layout; WS7 receives the D8 diagnostic fields. Join J remains open until
  the merged WS7 reader consumes those fields.

### WS6. Context frame retirement (C2)

The accepted
[context-frame-retirement synthesis](../rfc/rfc_context_frame_retirement_v0_2_3_synthesis.md)
binds the flat primitive context and the two explicit current-pulse inspection
helpers. Accepted Cut 9 implements it after WS5 and before J: remove the four retained
frame/bar surfaces without aliases, stop P2 constructing frames, preserve the
test-only fixture adapter, and rebuild `ledgr_pulse_features()` and
`ledgr_pulse_wide()` over the frozen primitive lookup. No bars helper, frame
DSL, helper performance promise, hash, seal or durable context is added.

- **Implementation close (2026-11-03):** Cut 9 Workstream 20 implements the
  primitive lookup and on-demand inspection boundary; Workstream 21 migrates
  maintained consumers, contracts and teaching, restores the exact surface
  census and completes final verification. The decision bridge is removed;
  the external-helper and historical-panel owners remain open.
- **Bounded follow-up (2026-11-03):** completed Cut 10 keeps the two inspection
  contracts unchanged and replaces their avoidable general materialization
  work with direct typed output over the frozen lookup. Its independent review
  passed after bounded detector/evidence corrections. It adds no callback cost
  promise and does not reopen WS6 architecture.

### WS7. One result reader and print (C8)

Merge the three reader families behind one chunked, typed accounting projection
and one print path, as WS5's sibling after WS4b. The accepted
[typed-accounting synthesis](../rfc/rfc_typed_accounting_event_boundary_v0_2_3_synthesis.md)
binds the authoritative fields and replay boundary. WS7 consumes WS4a's typed
execution/event carrier rather than defining another one. WS7 is the first
workstream of one cut with WS8: it leaves one typed replay projection, may
temporarily extract typed evidence from current JSON, and may not leave parsed
metadata as a second authority. Gate: every public table and print is
byte-identical or each difference is decided. [Revision 32](#revision-32)
routes M8a and C12b through WS10 on the merged reader.
- **Amendment (maintainer, 2026-10-30, JSON audit):** terminal recovery
  rebuilds positions with one `ledgr_state_asof()` replay per pulse
  (`R/run-finalize.R:164-172`; audit row H10c), which is quadratic in pulses
  times events. WS7 replaces it with one replay scanned across the pulses,
  in addition to removing the JSON parse. Evidence:
  `dev/spikes/json-hot-path-audit/`.

### WS8. Typed P3-P5 execution batch (C7)

WS8 is the second workstream of the same ordered cut as WS7, still after WS4b.
It replaces the temporary extraction with direct typed publication on every
producer and durable write path, removes accounting-critical JSON, bumps the
store format to schema 125 with unconditional old-store refusal, and rebuilds
affected stores once after the cut. The compiled execution envelope is not
edited. Bounded no-fill, sparse-rebalance and wide all-fill comparisons remain
part of its evidence.
- **Gate:** the synthesis's Section 6 evidence, end-to-end runtime and an
  allocation gate named at the cut.
- **Amendment (maintainer, 2026-11-02, fill-heavy baseline):** the WS7/WS8
  cut takes `dev/bench/v0_2_3_fill_heavy_profile/` as its "before" for the
  wide all-fill cell. That cell is the published 500 x 1,260 benchmark
  workload with about 54 fills per pulse. At the Cut 7 head (`e04786ef`)
  `ledgr_run()` takes 9.7 s and the fills read 1.7 s, against 20.1 s and
  3.8 s at v0.2.2. Cut 7's timing gate measured no change because its cells
  have few or no fills. The profile names four costs that this cut already
  owns:
  - per-fill canonical JSON metadata in `ledgr_fill_event_payload()`, most of
    P apply's 2.2 s (WS8; rule 14);
  - DuckDB writes: the per-pulse `ledgr_store_append()` in P commit and the
    envelope flush, about 1.8 s together (WS8; the cut decides whether durable
    writes are batched);
  - the fills reader's FIFO replay, 1.7 s (WS7);
  - the quadratic terminal recovery above (WS7).

  The cut reruns the profile on its candidate and reports each of these
  stages next to the baseline, not only the end-to-end time.

### WS15. Per-pulse durable records (accepted synthesis)

The [accepted synthesis](../rfc/rfc_per_pulse_durable_records_v0_2_3_synthesis.md)
(maintainer, 2026-11-03) retires pulse-level resume and stores per-pulse
diagnostics compactly while every logical row stays exactly as today. WS15 is
the third reviewed workstream of the ordered WS7/WS8 cut and shares its one
store version and rebuild. The cut writer may move it into an adjacent
prerequisite cut with its own identity record, but not into WS14a, which
freezes behavior (synthesis Section 6).

- **Scope (synthesis Sections 2-5):** remove the `strategy_state` cursor
  table, its restore reader, intermediate checkpoints and the
  `ledgr.interrupt` option; keep completion-based publication recovery and
  run-level idempotence; a nonterminal run restarts at pulse 1.
  `ledgr_results(bt, "diagnostics")` and `ledgr_run_explain()` return exactly
  today's rows, rebuilt on read from stored evidence, sealed facts and
  identity-bound rules, never by running strategy code. A row is omitted
  physically only when its presence, fields and sequence position are rebuilt
  exactly. Retention is selected before rows are expanded. The fills reader's
  dependency on execution diagnostics is removed before clean-fill rows go.
- **Order inside the cut:** the frozen full-trace baseline (synthesis Section
  6, cut-entry gate) is recorded before WS7 changes any reader, so all three
  workstreams compare against one canonical record. WS15 builds on WS8's
  typed publication path; WS8's batching decision for P commit covers what
  WS15 leaves to write (today's per-pulse append there is the diagnostic
  flush).
- **Watch item:** strategies that size with helpers emit sizing evidence for
  each instrument on each decision pulse, and that evidence cannot be rebuilt
  (synthesis Section 3). Its storage must be compact, or the authoring style
  ledgr teaches keeps most of today's cost. The cut measures this case.
- **Before:** the 2026-11-03 profile of a hold-only 10 x 7,200 durable run at
  `ae289ce0`: staging and flushing trace rows cost about 360 to 460 us of a
  1.8 ms pulse, the resume cursor about 3 us (seed v1 Section 3). The cut
  reports per-function sample counts against it (benchmark methodology
  manual), plus stored rows and bytes, explanation latency and peak memory on
  quiet, fill-heavy and sweep workloads.
- **Gate:** synthesis Section 6: the field-by-field derivation map and frozen
  baselines at cut entry; at close, exact trace, explanation, summary,
  sequence and economic parity on the seven proof families, including the
  private Sharadar reference.

### WS9. Memory and worker budgets (C5, H9, H11; C3 RFC)

[Revision 69](#revision-69-attribution) defers detailed internal attribution.

Recheck the [Cut 53 run heap increases](../../../dev/feature_parity/evidence/ldg3390/README.md)
under the integrated process and worker budget. Include the native and
declared-session controls. R heap estimates exclude native allocations.

[Revision 32](#revision-32) confirms the 2026-12-10 direction. Measure
before proposing changes. LDG-3210 closed in Cut 43 under WS17. The final
worker budgets and the cost of reading results on the retained build still
belong here.

- **WS9a.** Resolve [C3](../rfc/README.md#persisted-data-execution-placement)
  with the current preparation, retrieval and validation evidence. State
  what stays in R, when DuckDB work is justified, and how parity, identity
  and refusal behavior will be checked. No broad migration follows from
  this decision alone. Use [WS3's short runs](#short-run-costs) to
  assess repeated metadata reads, schema discovery on small appends,
  transactions and checkpoints as the store grows. Identify which
  operations protect durability or integrity and which duplicate work.
  With WS3, measure [temporary table costs and repeated feature
  preparation](#outside-fold-costs) in the existing run and grid profiles.
- <a id="native-optimization-followups"></a>**Cuts 54-57, native representation
  (WS9a).** The maintainer accepted the [optimization audit](ws113_native_optimization_review.md).
  Start with status conflict reporting (50k singleton groups, 13.36 s in
  one isolated call). The [grouping diagnostic](../../../dev/spikes/verification_setup/README.md)
  reproduced the cost. Both indexed base R and collapse avoided the
  full scan per ID. Qualify against mixed encodings, dense histories and full creation
  before choosing. Group indices once and preserve precedence,
  supersession, cutoffs and exact conflict IDs. Profile intraday parsing,
  overlapping admission checks and the second seal read for recorded counts.
  Price walk-forward row construction and unused key work, fixed-feature
  fingerprints and repeated schedule resolution on large grids. Check
  lifetime winner lookup and repeated history preparation. Separate
  invariant action planning from per-candidate state and opening events.
  Retain mutable-input checks, failures, ordered ties and seed comparisons.
  Check disposition allocation before changing it.
- <a id="verified-open-follow-up"></a>**Verified snapshot opening (WS3 and WS9a).**
  [Cut 57 closed by exception](ws113_optimization.md#cut-disposition).
  The full W1 and growth comparison predates the setup correction.
  In integrated measurement compare matched verified opens with the
  pre-cut baseline on real W1 at default and one thread, retaining
  paired wall, noise, peak and the one-thread referral. Separate fixed
  setup from hash work, the wide 800k lifetime case and the unexplained
  [mixed-store allocation](../../../dev/bench/cut57/README.md#growth-and-construction).
  Keep tiny first-use responsiveness distinct from repeated forced
  verification. Neither estimates warm experiment cost. Preserve all
  [attempts](../../../dev/bench/cut57/README.md#second-calibration).
  No threshold change or automatic rerun. WS9b keeps worker transport.
- <a id="duckdb-driver-setup"></a>**DuckDB connection setup (WS9a).**
  The maintainer deferred the [direct file driver lead](../../../dev/spikes/verification_setup/README.md#fixed-work)
  from WS113. The exploratory first connections took 55.21 ms with the
  seed driver and 41.35 ms with the direct driver. The latter refused
  an existing writable instance even with the installed join handler.
  Investigate whether one driver can preserve storage isolation, held
  and borrowed connections, read-only refusals, lock retries, attachment
  and cleanup on success and failure. Compare first and repeated costs
  including the full caller lifecycle on supported DuckDB versions.
  Keep the current implementation unless behavior matches and the
  saving survives that comparison. No change to Cut 57 or its gates.
- **Action and feature transport (WS9b).** Measure unused native action
  columns in the execution projection and actual serialized bytes with
  captures, alongside the Cut 57 staged referral. Distinguish shared
  inputs from candidate payloads. Keep source evidence and the full
  ordering contract. WS11a owns selective inspection, with WS9a measuring
  cold and repeated time and allocations on the same fixtures.
- **Cut 53 preparation and storage (WS9a).** Use the [WS3 profile](#cut-53-short-runs)
  to test whether repeated setup can be reduced without changing identity,
  certification, registration or refusal behavior. Next isolate the
  once-per-run [feature record](../../../R/run-resume.R#L4-L47). Building
  eight rows took 0.26 ms and the DuckDB append 9.42 ms at the median.
  Separate append overhead from transaction cost. Preserve atomic publication
  with opening events and safe retries. Lower priority is repeated provider
  lookup. Total `packageVersion()` calls rose from 17 to 24 per run
  (8.87 to 11.45 ms). Check whether [TTR certification](../../../R/indicator-ttr.R#L1162-L1187)
  can reuse the installed version within one preparation while still
  refusing stale definitions before strategy entry. Measure end-to-end
  benefit before recommending changes.
- <a id="cut-52-signal-setup"></a>**Cut 52 first signal setup.** WS9a
  compares the first `ledgr_experiment()` with `ledgr_signal_strategy()`
  in fresh processes on `19c05266` and the retained build. Separate
  first use from warm repeats and plain construction. Keep inner signal
  checks. The maintainer accepted the [observed first-use cost](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws90-close-dispositions)
  for Cut 52 only. Check the sourced script on the retained build with
  `dev/bench/v0_2_3_cut52_helpers/call-probe.R script verify` as well.
  The nested timing harness cannot establish compilation at first call.
- **Cut 52 repeated promotion.** As part of WS9a, measure the cost of
  [reacquiring the snapshot connection](../../../dev/bench/v0_2_3_cut52_helpers/repeat-diagnosis.md#maintainer-decision)
  when promoting the same selection to an already completed run. Consider
  using the checked connection for the calendar query only if the measured
  benefit warrants it. Preserve store checks at every connection boundary,
  independent completion verification, the first audit, all refusals and
  identical economics. If the cost is negligible, leave the path alone.
- **WS9b.** On the WS3 workloads measure phase peaks for the parent and
  concurrent workers, including private commit and working set. Verify
  reconstruction correctness and large cold reads at two realistic sizes,
  worker parity, RNG equivalence and the supported worker envelope. Record
  output sizes and lifetime process peaks; [revision 69](#revision-69-workspace)
  withholds the chunk-bounded workspace claim. Record admissible
  counts, workload sizes, limits and practical worker guidance. Apply the
  [paired H1 gate and shared-memory trigger](../contracts.md#contract-verification-release-gates)
  where required. A four-worker measurement alone does not extend support.
- **Inspection and publication costs (WS9a).** Use the [Cut 55 baseline and
  replay](../../../dev/spikes/inspection_cost/observations/notes.md) with
  [WS3](#ws3-integrated-ledgr-performance-and-parity-x4). At 1,000 candidates
  and two folds, each by-ID call projected 18,018 scores and verified six
  linked-run roots. Calling both cost 762–863 ms against 386–427 ms for
  one open. Isolate repeated seed derivation (2,002 draws cost 152–197 ms
  separately), linked checks (113–139 ms) and completion projection (3–5 ms).
  Verify identical answers and corruption refusals before narrowing any
  route. Teach reuse of one opened value. WS11b owns API overlap.
  A point at a million decisions decoded two rows for one answer but still
  built terminal evidence (13–20 ms in instrumented repeats). Compare
  successive points, histories, stopped and no-action cases. Check overview
  proof reuse and count rows consumed. No weakened checks or global cache.
- **Inspection memory and scaling (WS9a).** Record cold and repeated time,
  retained heap, transient allocations, process peaks and used versus free
  DuckDB blocks separately. Check D3 on long single-name and broad runs.
  Scale publication across sessions and folds, realistic grid widths and
  replacement. The 1,000-pair grid used 4–5 extra blocks and took 258–314 ms
  to read explicitly. Ordinary open read no grid payload. Check the full
  completion block, index costs, typed binding query and eager comparison
  (2–4 ms repeated on 2,000 rows). Compare against the delivered readers.
  These synthetic observations are neither ceilings nor H1 evidence.
- **Cut 55 measurements.** [The installed comparison](../../../dev/identity/native-boundary.md#cost-observations)
  found faster 1,000-row saves and reopens alongside slower synthetic
  sweep execution. WS3 and WS9a will isolate setup, repeated seed and
  linked-run checks, grid binding, schedule validation, detached audit
  records and promotion. With 18,018 scores the expanded native table
  retained 5.90 MB against 4.27 MB. Price the roughly 90 MB temporary
  heap estimate separately. On the two-fold 1,000-pair example the
  process working set rose from 361.5 to 568.0 MB and private peak
  from 383.0 to 601.7 MB. At Cut 55 close the maintainer accepted
  this observation and assigned [the investigation](../../../dev/identity/native-boundary.md#session-peak-investigation)
  to WS9a. The [training investigation](#sweep-assembly) isolated the
  increase after candidate evaluation, before grid publication and reopening.
  Include cold cash digests and histories alongside points. Preserve
  all corruption checks.
  [H1](../../../dev/identity/native-boundary.md#h1-revision-3) passed all
  five limits. The extra staged copy is 11.10% of job commit on both
  installations. The maintainer retained staged copies and assigned
  the transport assessment to WS9b. Investigate worker overlap,
  capacity and shared memory. No exception or change in thresholds.
- <a id="sweep-assembly"></a>**Sweep result assembly (WS9a).** The
  [paired investigation](../../../dev/spikes/sweep_cost/README.md)
  reproduced the increase without a session. The standalone 1,000-row
  sweep took 11.03 to 12.94 seconds across Cut 55. In the first training
  window, working set rose from 230 to 479 MB at the [final bind](../../../R/sweep.R#L394).
  [Cut 56](tickets.yml) closed on 2026-12-22. Sweeps and training
  now assemble plain records into typed columns once. [Installed checks](../../../dev/bench/cut56/README.md#installed-result)
  show warm ratios 0.700 and 0.754 on the two short grids with default
  retention. All four process peaks fell. Retained panel assembly remains
  unmeasured. WS9b retains staged transport at 11.08% of job commit.
  [Cut 57 H1](../../../dev/bench/cut57/README.md#h1-revision-3) again exceeds
  the referral line at 499,764,776 bytes, 11.38% of job commit.
  The [representation order](#representation-order) and WS11a stand.
- **Residual fold time (WS9a with WS3).** Keep this open independently
  of assembly. On the short standalone sweep, the instrumented total
  inside [ledgr_execute_fold](../../../R/sweep.R#L1812) rose from 5.15
  to 5.67 seconds per 1,000 candidates. [Samples](../../../dev/spikes/sweep_cost/observations/samples.csv)
  rose from 674 to 739 over two profiles per arm. These are exploratory
  observations across df69f65b and 8a458b40. Recheck on the retained build
  under matched conditions. Separate fixed per-candidate work from cost
  per pulse and per emitted diagnostic using short and longer runs with
  matched strategies, fills and evidence. Attribute any material increase
  before proposing a fold change. Report user impact and correct or obtain
  explicit disposition under rule 16. An overall sweep improvement does
  not discharge this item. Worker transport stays with WS9b.
- **Cut 54 measurements.** [The paired observations](../../../dev/identity/qualification.md#end-to-end-observations)
  put 1,000-row save at 1.07 to 1.34 seconds and reopen at 0.30 to
  0.78 on a short synthetic sweep. WS3 and WS9 own realistic grid,
  publication and restoration costs, including repeated fingerprint
  work and measured file growth. Preserve full mapping and refusals.
  [H1 attempt 1](../../../dev/identity/qualification.md#h1-attempt-1)
  missed two-worker job commit at 1.1330. The maintainer accepted this
  result by exception for Cut 54 only. The 10% limit stands. [NEWS](../../../NEWS.md)
  advises one worker when memory is tight. WS9b owns the overlap
  investigation with the existing shared-memory assessment. One extra
  staged copy is 12.57% of baseline and 11.10% of candidate job peak.
  Measure the overlap frequency, peak and worker envelope before
  recommending a change. No new transport or dependency is authorized.
- **Cut 52 transport decision.** Retain staged copies in Cut 52. The
  [two-worker H1 comparison](../../../dev/bench/v0_2_3_cut52_helpers/README.md#h1-revision-3-attempt-1)
  put one extra copy at 11.1090% of baseline and 11.1021% of candidate
  sweep job commit. WS9b will assess shared memory against measured
  replication cost, worker capacity and elapsed time on the retained
  workloads. Account separately for shared mappings that escape job
  commit or appear in several working sets. Recommend a change only
  for a material benefit under the scope freeze. No implementation
  or dependency is authorized by the referral.
- **Cut 52 Schur follow-up.** WS9b will revisit the
  [isolated Schur fold miss](../../../dev/bench/v0_2_3_cut52_helpers/README.md#schur-fold-exception)
  during integrated measurements. Use the same Schur fixture and require
  identical economics across [three comparisons](ws90_timing_attribution_review.md#maintainer-disposition).
  Measure the handwritten rule on `19c05266` and the retained release build
  to isolate the build change. Compare handwritten and composed rules on
  the retained build to isolate helper composition. Compare the baseline
  handwritten rule with the retained composed rule to see whether the
  original gap persists. Report isolated fold and full run separately for
  each comparison. Route any confirmed regression for correction before
  release. The Cut 52 exception does not carry forward.
- Separate worker start-up, staging of immutable inputs and dispatch where
  existing credible evidence allows it. [Revision 69](#revision-69-workers)
  defers dedicated isolated measurement. The maintainer alone judges
  whether dispatch is material; an unmeasured cost stays unresolved.
- Where dispatch is judged material, compare the current one-candidate job with
  4 and 16 candidates per `mirai` job. Include 64 only where enough jobs
  remain to use the workers. Hold the grid, worker count, staging and
  retention fixed. Within each job call the existing candidate evaluator
  sequentially, with one live fold per worker. Keep strategy-first order
  and avoid forced garbage collection per job.
- For that comparison record wall time, candidates per second, parent and
  worker private peaks, worker utilisation and the spread of finish times.
  Check exact results and RNG equivalence, grid order, isolation, attribution
  of warnings and failures on mixed-success jobs, and discard-all interruption
  with worker cleanup. Weigh dispatch savings against memory and idle time.
  Retain the existing dispatcher and defaults. Any production change
  requires a material residual, a separate decision and a cut under the
  [scope freeze](../ledgr_roadmap.md#scope-freeze). A default change
  requires Type 2 review. Rerun affected cells after changes.
- The [historical spike](../../../dev/spikes/pulse-first-batch/REPORT.md)
  found workload-dependent gains from shared pulse preparation and larger
  jobs. Pulse-first execution missed its integration threshold. The
  [harness](../../../dev/spikes/pulse-first-batch/benchmarks/run-benchmarks.R#L57-L65)
  used pulse-first execution at every width and the
  [worker](../../../dev/spikes/pulse-first-batch/R/parallel.R#L71-L87)
  forced garbage collection twice per job. Changing width also changed
  market reuse and collection frequency. The dispatch saving alone remains
  unmeasured on the retained fold.

**Prior measurements and routing**

- **Cut 51, WS82 (2026-12-21).** The maintainer routed both
  [H1 observations](tickets.yml) here. WS9b reopens the
  [mori feasibility question](../spikes/history_mori_feasibility/closeout.md)
  with the current fold and mirai. At two workers the staged object was
  494,773,720 bytes, one extra copy estimated at 11.16% of summed peak
  private commit. This crosses the 10% trigger. It measures neither wire
  bytes nor attainable savings. Compare staging and shared immutable
  inputs at two, four and, where feasible, eight workers with enough
  candidates to use them. Check private peaks, shared pages, elapsed time,
  materialisation during lookup, interruption cleanup and exact results.
  Stop at the existing feasibility comparison and worker guidance.
  No dependency, support or default change is authorised.
  [Revision 68](#revision-68-shared-memory) moves the comparison to the
  sweep-architecture RFC for v0.3.0 and keeps the staged-copy measurement
  and its referral.
- **Inspection (same decision).** WS9a investigates repeated preparation
  of availability data and selective retrieval. WS9b measures cold and
  repeated reads. Full diagnostics took 0.588 s for 204,405 rows, one
  decision 1.073 s and its instrument history 0.973 s. Use LDG-3370's
  final repeat as well. On corrected WS83 the same calls took 0.677,
  1.099 and 0.996 s with observed private peaks of 650, 554 and 696 MiB.
  These individual samples do not establish a regression.
  A separate warm profile on the corrected WS82 build put
  about 0.74 s of a 1.005 s point call in availability reconstruction
  (four traced calls, inclusive medians). Treat that as a lead only.
  Retain point-in-time semantics, source proof, invalidation and whole-trace
  validation even for one decision. Price inventory discovery against
  the number of runs and stored slots too. One H1 run listed in 0.30 s
  on both the WS82 and corrected WS83 installs during concurrent checks.
  The grouped interval check sorts slots even without frozen positions.
- **Lean core (2026-11-03).** WS9b measures parent and worker peak memory
  on the WS16 lean core before the switch, including whether sweep workers
  share prepared planes ([lean core skeleton RFC](../rfc/README.md#lean-core-skeleton),
  memory checkpoint).
- **LDG-3210, reserved for the later WS9b cut (maintainer, 2026-11-05);
  moved to WS17 on 2026-12-13 (revision 29).**
  Reduce cold full-trace diagnostic validation/decode memory and time without
  weakening exact corruption refusal or adding a second reader. The accepted
  WS25 exception is the measured input: private largest-workload peak rises
  from about 2.4 to 4.9 GiB against cut-entry base `0d6c0b11` (LDG-3200);
  the public dense cold read rises from 320 to 1,445 MiB and from 0.13 to
  1.52 seconds.
  `ledgr_run()` pays store-wide validation three times: registration and
  restart over an empty trace, then publication over the full trace; the first
  public read on the opened handle validates once more. The H1 private-commit
  peak rises inside registration and publication. The ID was routed here for
  the next WS9b cut. Since revision 29 WS17 owns this diagnostic repair; WS9's
  other memory and worker obligations stay here. It is not operative
  implementation authority before WS17's cut is written and accepted.

### WS10. Economics (C11, C12a, U2, X2): design and implementation

[Revision 32](#revision-32) settles affordability for this release. The
private spot-crypto replay in Cut 44 used the ordinary snapshot, sizing
and execution paths. Keep the adapter, downloader and vendor rows private.
The maintainer
ordered [precision](../rfc/rfc_asset_precision_tradability_v0_2_3_synthesis.md)
before the [sizing basis](../rfc/rfc_portfolio_construction_v0_2_3_synthesis.md)
on 2026-12-18. Both are closed.

**Cut 44 (accepted 2026-12-18, closed 2026-12-19)** is the precision cut;
`tickets.yml` records it. Prices are stored exactly, an instrument may
declare a quantity step, and a whole close leaves the lot book exactly
flat. The private crypto replay completes, the private Sharadar count
found no stored price changed, and the final timing window passed every
whole-unit cell.

**Cut 45 (accepted and closed 2026-12-19)** is the sizing-basis cut;
`tickets.yml` records it. `ledgr_adjust_basis()` quotes one selective
adjustment's budget and current weights from the resolver both target
verbs share, and `ledgr_target_adjust(basis = )` sizes against exactly
that quote. Both verbs remain usable without a basis.

**[Cut 48](tickets.yml) (closed 2026-12-20)** completed C12b and M8a.
Print, summary and `ledgr_run_completion()` disclose primary
`insufficient_cash` refusals independently of run status. The run-list
prefix footer follows the supplied statuses before display truncation.
The [cash priority, tolerance and whole-fill refusal](../contracts.md#contract-availability-affordability)
are unchanged.

**Remaining work (2026-12-20)**

- **C12a.** Defer the [execution-policy RFC](../rfc/README.md#execution-policy),
  including proportional scaling, partial fills and OMS Q16/Q18. The
  disclosure uses the existing decision and needs no new execution rule.
  The RFC remains due before a default change or first CRAN release.
- **H10. Closed in [Cut 50](tickets.yml) on 2026-12-21.**
  `ledgr_walk_forward_pending_entitlements()` preserves the bound quantity
  and posting time after a sale under the
  [continuous-carry contract](../contracts.md#contract-execution-walk-forward-folds).
  The Type 2 decision retained that handover and identity rule 7. Live
  settlement now adds credits in ledger order to match reconstruction,
  including on-time dividends. See the [close review](ws81_close_review.md).
  Cut 46 settled FIFO agreement, a separate question.

  The review adapted [ML4T’s entitlement examples](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/corporate-actions.md)
  to ledgr’s clocks. A cash entitlement binds in one test window. The
  entire holding sells at the handover open and late knowledge makes cash
  due in the next window. The original quantity earns exactly one credit
  on the same pulse as in a continuous run, even though the position is
  flat. The comparison covers cash and equity across the boundary.

**Portfolio transition policies (maintainer, 2026-11-27; U2 design
scenario).** In addition to the existing Momento and NMOF cases, the
portfolio-construction RFC demonstrates full adjustment, partial adjustment,
no-trade bands and a parameterized state-dependent adjustment of a reference
allocation. A reference allocation is an estimator's or optimizer's desired
weights; a transition may use current weights, the reference, declared
parameters and causal market/portfolio inputs to produce intended weights.
Turnover- and cost-aware allocation, including solving allocation and
transition jointly, remain expressible. A learned policy is a future instance
of the same operation, not a new execution mechanism.

Use ordinary R composition, identified weight vectors and the existing
`ledgr_target_rebalance()` / `ledgr_target_adjust()` boundary. The RFC must
settle the current-weight denominator and cash treatment, instrument identity,
held nonmembers and omitted holdings, stale/frozen or unavailable marks,
reserved exposure and the interaction with sizing and rounding. An
intentional hold must not become an accidental liquidation or a risk refusal.
The decision schedule still owns when a strategy is called; an allocation
policy decides its intended change at that call. Hard risk constraints and
execution/affordability policy retain their existing owners. No mandatory
controller class, extra weights class, registry, strategy grammar stage or
execution path is authorized. The RFC settles the exact API and examples;
this input changes neither implementation order nor the WS16 switch rule.

### WS11. Surface and CRAN preparation (H4, H1, C10, C9, U3)

[Revision 32](#revision-32) continues the [first audit](ws11_surface_audit.md).
Use the six [research tasks](../ledgr_roadmap.md#research-ux-completion)
with actual callers, including a Sharadar sweep, promotion and recovery.
Trace one rejected trade from the decision close to the next open. Check
what a second researcher can recover using public functions alone.

The [research exercise](ws11_research_exercise.md) describes the initial
assignments. Agents distinguished no request from an unaffordable purchase,
explained the five rotation cases and reproduced the portfolio results on
fresh inputs. The reader could identify the winning candidate but could
only infer the author's reason. Show where a promotion note records it.
Recreating the author's directory layout let the reader proceed. That
workaround failed the portability requirement. Continue the settings,
composition and independent move checks below. These observations establish
neither human usability nor market demand.

Use one portfolio across tasks 3, 4 and 6. The distinction between
requested and realised weights in [ML4T’s rebalancing guide](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/rebalancing.md)
suggests the following checks within the existing audit.

- **Task 3.** Start with the estimator’s reference weights and the
  strategy’s intended weights. Reconcile the sizing budget and closing
  prices with rounded target quantities, actual holdings and spare cash.
  Compare exposures at a common mark so price moves and rounding can be
  explained separately.
- **Task 4.** Vary one fact at a time. A purchase sized at the close may
  fail because the open gaps up, costs consume the headroom or a sale
  fails to release cash. Trace proceeds actually received and cash left
  when the purchase is evaluated. Distinguish a primary cash refusal from a
  secondary shortfall on an order already blocked for another reason.
- **Task 6.** Have a colleague reopen the run and identify the effective
  execution settings, their sources and which source takes precedence.
  Check equivalent calls for agreement and explain intentional differences
  such as how rebalance and adjust treat omitted holdings. Check run
  identity against the contract for both equivalent settings and changed
  assumptions. Record what the public evidence establishes and what
  needs the original strategy.

<a id="ws11-portability"></a>

**Task 6. [Portable experiments](../ledgr_roadmap.md#portable-experiments).**
The maintainer accepted [synthesis revision 2](../rfc/rfc_snapshot_portability_v0_2_3_synthesis.md)
on 2026-12-21. [Cut 51](tickets.yml) closed the same day. It delivered the
[repair](../rfc/README.md#snapshot-portability) and recorded local evidence for Sections 6–8.
WS90 repeated the combined handoff locally. Retain independent verification at WS13.
On Cut 50, a verified copy could list old runs and
execute a new one while completion and explanations consulted the author's
path. Changing the working directory alone broke a relative-path case.

- Test a closed current-format snapshot alone and with completed and
  incomplete runs, a saved sweep, promotion and walk-forward evidence.
  Change both directory and filename. In fresh processes leave the original
  present, remove it and substitute an unrelated valid store at the old path.
  An embedded source must never consult that location.
- Compare identities, completion, fills, cash, equity, diagnostics,
  explanations and selection evidence without strategy execution. Check
  same-ID idempotence and conflicting requests. Run a variation separately.
  Verify unchanged sealed inputs and original history.
- Protect the existing internal [split-store boundary](../contracts.md#contract-snapshot-open-and-trust).
  In a synthetic control, replacing the source with a valid same-ID snapshot
  of different content changed persisted ending equity from 1,001 to 1,031
  on reconstruction, even in a fresh process. Preserve the valid case and
  independent result reads. Refuse missing, damaged or wrongly identified
  inputs when required, before changing results. Check again after reconnect.
  No public shared-store API, file search, migration or compatibility path.

Give [WS12](#ws12-portability) the smallest redistributable example that
passes both the move and the independent read. Keep the failed relocation
case as a regression test. A reader given a stable path to the original
store can assess discoverability but cannot verify the portability claim.

- **WS11a.** Reconcile the export census, coupling map and private adapter
  evidence with the current API. For each H4 area record what to keep,
  simplify, retire or defer, with a working replacement for any removal.
  Check indicator development, result readers and selection inspection.
  A count of tutorial uses alone cannot justify removal.

<a id="ws11-inspection-reporting"></a>

> [Revision 59](#revision-59) adds two candidates for this audit:
> - `run_id` on every result table, since only `ledger` and `diagnostics` carry it today;
> - compact settings in the sweep print, consistent with the walk-forward grid.

**WS11a. Package-wide inspection and reporting UX audit.** Extend the
[surface audit](ws11_surface_audit.md) across the six research tasks.
Give this audit its own [Type 2 brief](../rfc_cycle.md#review-modes-workstreams-and-routes).
Ask what a researcher needs to notice, which public call answers their
next question and how they obtain the evidence in R. Review the API as well
as the console output.

Check the [six inspection references](#revision-62) against the current
contract groups when reconciling the gallery and reader inventory.

**Selective reads from the [native optimization audit](ws113_native_optimization_review.md).**
Check print and summary for a held acquisition or spin-off against a
large snapshot. Price fetching only the required parent and recipient
marks. Exercise many-run comparisons with grouped run indices, quarantine
reads without unrelated live counts, membership at the last eligible
complete set and repeated diagnostic configuration reads. Keep exact
missing marks, timing, omission reasons, support IDs, empty-run results,
damage refusals and verification. Coordinate the measurements with
[WS9a](#native-optimization-followups) before changing any reader.

The [accepted representation rules](#representation-order) constrain the
[accepted inspection design](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions).
[Revision 57](#revision-57) maps the joint obligations.
[Decision D1](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d1-a-bounded-hybrid)
adopts `summary(bt, what = ...)` and retires the three focused exports at
implementation. The [JSON audit](../../../dev/audit/ws11a/json/README.md)
and [Round 2](../../../dev/audit/ws11a/round2.md) establish the starting point.
[Decision D2](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-retain-the-effective-walk-forward-grid) requires explicit grid access on a copied
walk-forward session. [D3](#revision-58) settles the public spelling,
presentation, separate reconciliation read and explanation grouping.
Teach how to connect scores to settings and what the copy
shares in WS12. Check the handoff in WS13.

**Interactive consumption is a design goal.** Starting with the
[Round 1 gallery](../../../dev/audit/ws11a/README.md), ask whether a
researcher can reuse the same public R values in a script, a report and
a responsive explorer. Keep formatting separate from evidence. A caller
should be able to change the date range, instrument, run or candidate
without parsing console text, reading internal tables or repeating the
experiment. Preserve warm-up history, decision-time meaning, identifiers,
material warnings and reasons for missing evidence when narrowing a view.

Collect an unaided account before asking each researcher to change one
selection. Record the calls, what can be reused, what gets fetched again
and how much comes back compared with what is displayed. Distinguish an
initial verified open from successive reads, and filtering in R from work
avoided by the reader. A short display alone says nothing about read cost.
Route demonstrated performance questions to WS3 and WS9. Keep verification
intact and apply the [scope freeze](../ledgr_roadmap.md#scope-freeze).
[Quarto reports](../horizon.md#h137) and a [Shiny explorer](../horizon.md#h067)
are future consumers. Neither is a v0.3.0 deliverable.

Under [revision 55](#revision-55), include discovery and the user-facing
reader for the committed run's prepared features. Start from the
[format 132 record and inspection limits](../../../dev/feature_parity/evidence/ldg3390/README.md).
On a copied file with
no TTR installed, identify the actual kind, provider and version evidence,
parameters, selected output, period, readiness, history, inputs and carry.
Distinguish custom claims from attested facts. Read stored evidence only.
Apply the [preparation rules](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#36-inspect-a-colleagues-file)
to `ledgr_run_preparation(snapshot, run_id)`. Prove the distinction between
an empty set, unavailable preparation and missing required evidence. If
status and configuration cannot distinguish the cases, report unavailable
and take any proposed storage marker to the maintainer.

1. Inventory all `print()`, `summary()` and related formatting methods,
   public objects that fall back to default display, and specialised
   inspection exports. Recount at audit time. Cut 50 registers 61 print,
   two summary and one format method in [NAMESPACE](../../../NAMESPACE).
   Include inputs, strategies, experiments, snapshots, runs, result tables,
   sweeps, walk-forward and validation objects.
2. Capture actual output and return values at 80 columns and wider.
   Include ordinary, empty, large, filtered and truncated examples, failures,
   incomplete runs and reopened results. Check which facts disappear at
   narrow widths and which sections grow with instruments or candidates.
   Revisit a three-bar run without supplied corporate actions and compare
   a flat target, an open holding and a cash refusal. All three can have
   zero closed trades. Can a reader tell them apart and find out why?
3. Map each research question to the default display, focused detail,
   retained evidence and public extraction path. Record return class,
   visibility, units, ordering, missingness and the cost and source
   dependencies of each read. Check that the user can reuse values
   without parsing console text. Prefer short, relevant guidance when
   an exception warrants investigation. Keep large tables, identifiers
   and detailed provenance accessible without crowding the first view.
4. Verify the [chosen overview and focused reads](#revision-57) against
   the dedicated readers and the caller inventory. Trace completion,
   valuation, corporate actions, sizing and metrics alongside
   `ledgr_results()` and `ledgr_run_explain()`. Assess discoverability,
   naming, autocomplete, programmatic use and unnecessary reads.
   A focused request should not load unrelated evidence. Check actual
   callers and distinctive semantics before removing any export.
   Use the [spike protocol](../spike_protocol.md) for any runnable comparison.

**What can a reader see on the first screen?** In the before-and-after
gallery, aim to answer these questions in the first 15–20 lines at 80
columns. Compare with 120 columns. Record what moves out of view. The
line count is a design target. Keep all required disclosures.

- **Backtest.** Did the requested window finish? What happened to equity
  and exposure? Can the reader spot a cash refusal or withheld performance?
- **Sweep.** How many candidates finished, failed or remain incomplete?
  Which settings and metrics are shown, and what determines row order?
  Can a reader find an issue outside the visible rows?
- **Walk-forward.** Which criterion governed selection? For each visible
  fold, keep the selected candidate, selection source and held-out outcome
  visible together. Flag reuse, missing tests and material window warnings.

Check alignment, precision and consistent terms across these views. Show
returns and drawdowns as percentages and differences between returns in
percentage points. Keep ratios in their own units. Prefer compact settings
and economic outcomes in the first view. Preserve full identifiers,
numerical values and evidence states in the public R objects.

Test whether a reader can follow a short hint to the relevant public
evidence. Try a refused purchase, an incomplete run, a truncated sweep
and a reused selection. For a refusal, check both decision keys in the
`ledgr_run_explain()` hint. For an incomplete run, try
`summary(bt, what = "completion")`. Can the reader find hidden issues
in `review$issues` after `ledgr_sweep_review()` and trace a reused choice
in `wf$candidate_comparison`? Verify the calls against the returned
values without adding unrelated reads to a printer.

<a id="ws11-research-questions"></a>

**Four questions for the inspection audit.** Revisit the
[earlier exercises](../../../dev/spikes/research_ux/design_inputs.md)
for questions 1–3 on the current build. Start each comparison with a
working example using only the public API.

1. **Can I plot prices and several indicators together?** Compare separate
   history reads with one dated table of closes and both
   [Bollinger bands](../../../dev/spikes/research_ux/technical.R).
   Align by instrument and session. Check that narrowing the displayed
   range preserves earlier warm-up inputs, missing sessions and the
   experiment's carry policy. Distinguish prices restated at the cutoff
   from feature values as known at each decision.
2. **Can I test an indicator on the inputs my strategy will see?** Use the
   [missing-session median](../../../dev/spikes/research_ux/indicator.R)
   to compare `ledgr_indicator_dev()` with an experiment pulse at the same
   cutoff, first without carry and then under defaults. Show which bars or
   expected sessions each window uses. Can the author explain a different
   value or an `NA` and reproduce the strategy's inputs? Decide whether
   clearer guidance suffices or the workflow needs a change.
3. **Can I see which candidates were tested out of sample?** Extend the
   [selection exercise](../../../dev/spikes/research_ux/selection.R)
   across multiple folds, varying both strategy and feature parameters.
   Compare the current recipe with a table by fold and candidate showing
   the selection criterion, training score, selection status and held-out
   result. Verify candidate identity across windows and distinguish an
   unevaluated candidate from a failed test or a zero return.
4. **Can I understand the parameter space beyond the best candidate?**
   Start with a small sweep over two ordered parameters and repeat the
   analysis on the reopened sweep. Describe the distribution of a chosen
   metric across completed candidates with an observed value. Account for
   failed and incomplete rows, unavailable scores and warnings, including
   warnings on completed rows. Vary one parameter at a time with the other
   fixed. Can a reader distinguish an isolated peak from a region of
   similar scores? Try a heatmap with ordinary R tools. Distinguish
   untested combinations from failed trials and observed zeroes. Compare
   the settings, scores and exceptions before and after reopening. Pass
   the recipe and its limits to [WS12](#ws12-sweep-sensitivity).

For each question, record the evidence and a reasoned decision in the
WS11 findings table. Verify the accepted comparison. For gaps outside
the accepted scope, teach an existing recipe, propose the
smallest justified repair, or defer it under the [scope freeze](../ledgr_roadmap.md#scope-freeze).

Preserve [selection disclosures](../contracts.md#contract-promotion-selection-status),
[completion and valuation evidence](../contracts.md#contract-result-completion-and-valuation),
and [result and explanation semantics](../contracts.md#contract-result-read-surfaces).
Keep zero, unknown, withheld and inapplicable values distinct. Check that
material warnings survive display truncation and reflect the filtered
object. Apply the [accepted source rules](../rfc/rfc_snapshot_portability_v0_2_3_synthesis.md#reader-dependencies).
Inspection executes no user code and changes no persistent evidence.

Return a findings table with representative before-and-after displays,
reasons to keep, simplify, consolidate or defer each surface, and proposed
tickets. Recheck the portable and helper workflows before WS11b settles
the API. Route presentation fixes within existing contracts through
reviewed cuts. The [inspection RFC](../rfc/README.md#inspection-reporting-api)
closed through Stage 9. Apply the evidence boundaries, proofs and remaining
spec questions in [revision 57](#revision-57).

<a id="ws11-helpers"></a>

**U3 and R4. Reusable R functions.** The [Cut 51 probe](../../../dev/spikes/strategy_helpers/probe_findings.md)
repeated the Cut 50 checks with a transition function and a Schur-complement
estimator. Sourced names failed preflight. Package calls worked with matching
installations. Changing a private function changed purchases under the old
identity. The [helper RFC](../rfc/README.md#strategy-helper-bundles) opened
on 2026-12-21. The maintainer accepted the framing of the [Type 2 response](../rfc/rfc_strategy_helper_bundles_v0_2_3_response.md)
to [seed v1](../rfc/rfc_strategy_helper_bundles_v0_2_3_seed.md) that day.
Following [stage 4](../rfc/rfc_strategy_helper_bundles_v0_2_3_response_review.md),
the maintainer accepted one readable source block for inspection on 2026-12-21.
The maintainer accepted the [first charter review](../../../dev/spikes/strategy_helpers/charter_review.md)
framing, [composition charter revision 2](../../../dev/spikes/strategy_helpers/charter_v2.md)
and the [focused re-review](../../../dev/spikes/strategy_helpers/charter_v2_review.md)
framing on 2026-12-21. The [spike](../../../dev/spikes/strategy_helpers/composition/README.md)
preserved the transition pair's behavior in two callers through a nested
edit, fresh recovery and workers. Removing the private scope changed trades.
The maintainer accepted the [independent review](../../../dev/spikes/strategy_helpers/composition/review.md)
framing on 2026-12-21. [Seed v2](../rfc/rfc_strategy_helper_bundles_v0_2_3_seed_v2.md)
proposes one composed function. The [additional Type 2 response](../rfc/rfc_strategy_helper_bundles_v0_2_3_response_v2.md)
is provisional and based on a summary only. The maintainer's [Stage 6 decisions](../rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md)
replace the seed's implicit data exception and source-based walk-forward draws.
They require exact direct research package versions for execution, readable
source once per saved sweep and a separate path to finish verified publication
without executing code. [Stage 8](../rfc/rfc_strategy_helper_bundles_v0_2_3_final_review.md)
found seven issues in the first draft. The maintainer accepted the
[focused Type 2 framing](../rfc/rfc_strategy_helper_bundles_v0_2_3_response_v3.md)
and [D7–D9](../rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions_v2.md)
on 2026-12-21. Keep signal wrappers recoverable. Promotion uses the supplied
experiment's strategy and preserves the first selection audit. Recover
saved strategy code separately through explicit trust.
[Independent verification](../rfc/rfc_strategy_helper_bundles_v0_2_3_final_review_v2.md) of
[revision 2](../rfc/rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md)
returned **PASS_AFTER_PATCHES**. The maintainer accepted the review framing,
revision 2 and [U1–U3](../rfc/rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md#helper-decisions-u1-u3)
on 2026-12-22. The RFC is closed. Verified empty-prefix recovery returns
opening positions and empty series. Draw coordinates use strategy and feature
parameters and exclude wrapper quantities. Count `ledgr_sweep_strategy()` in WS11b.

<a id="cut-52-speed"></a>

**Cut 52 performance requirement.** The maintainer requires no speed
regressions in this work. [Cut 52](tickets.yml) retains the 1.000 target and uses
measured noise for each comparable operation. Investigate every slowdown and block any confirmed regression.
Rule 16 continues to govern other work.

[Cut 52](tickets.yml) revision 3 was accepted on 2026-12-22 and paused
after [WS85 round 1](ws85_close_review.md). The maintainer accepted the
[reproducibility decision](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)
the same day. Run the admitted definition from the start. Check direct
conflicts on every listed helper and carry only reachable code. The
maintainer accepted the [revision 4 review](cut_review_52_rereview_3.md)
framing, F1–F5 and patched revision 4 at `016f03b9`. The maintainer
closed WS85 after [round 5](ws85_close_review_5.md) under the
[standard R evaluation boundary](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#16-supported-r-evaluation).
Teach that preflight can miss unsupported syntax redefinitions.
The 2026-12-22 amendment kept correctness, invocation counts, architecture
checks and independent review at each workstream. WS90 ran the full
calibrated comparison and H1 memory gate. The WS86 wide-fold miss did
not recur. [Cut 52 closed](ws90_close_review_4.md#maintainer-disposition)
with a separate [first signal setup decision](#cut-52-signal-setup).
The maintainer accepted one unresolved calibrated miss, `fold_schur` on
`e4c46f11` under Cut 52 `schur_fold_exception` in [tickets.yml](tickets.yml).
The result stays FAIL. WS9 retains the integrated measurements under rule 16.
The [first WS90 H1 comparison](../../../dev/bench/v0_2_3_cut52_helpers/README.md#paired-h1-resource-check--fail)
failed on run parent and sweep tree private commit. The revision 2 attempt
was invalid. Both records stand. The [authorized revision 3 comparison](../../../dev/bench/v0_2_3_cut52_helpers/README.md#h1-revision-3-attempt-1)
on `e4c46f11` passed all five 10% limits. The maintainer retained staged
copies and assigned the shared-memory assessment to [WS9b](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc).
See Cut 52 `memory_amendment` and `timing_certification` in [tickets.yml](tickets.yml).

WS90 repeated the closed-file handoff locally, including a sweep-only copy.
See [the recipient instructions](../../../vignettes/experiment-store.md#check-the-copy-on-another-computer).
WS12 teaches both workflows and WS13 repeats them independently on a second
host using the installed package and rendered instructions.
The causal estimator and wider WS11 checks remain due.

<a id="ws11-mask-1"></a>

**MASK-1. Tier 1 function masking. Unbundled repair verified in WS86.**
See the [activation checks](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws86-activation-2026-12-22).
WS89 repeated the relevant cases with composed helpers.
WS11 owns this defect separately within the helper cycle. The unbundled
[reproducer](../rfc/rfc_strategy_helper_bundles_v0_2_3_seed.md#mask-1) bought two shares locally and one
after trusted recovery under the same hashes. Serial and two-worker sweeps
also diverged. Apply S2 and S18 as revised by
[SR3–SR4](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#3-decisions)
and [Section 8](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#8-evidence-owed-before-freeze).
Require independent unbundled evidence before the v0.3.0 freeze even if
helper scope changes. Check admission, fresh workers and fresh execution
after recovery. Refuse conflicting or unsafe fallbacks before side effects.
For uncertain local calls admit the same verified function or absence on
both sides. Preserve unmasked, qualified and local definitions.
Reusing an existing completed ID proves no replay.
The [stage 4 probe](../../../dev/spikes/strategy_helpers/response_review_findings.md)
extends the evidence to attached packages, operators, defaults, same-name
assignments and value captures. Check active and lazy bindings without
triggering them.

<a id="ws11-source-1"></a>

**SOURCE-1. Numeric source precision. Unbundled repair verified in WS86.**
The activation checks reject the lossy literal and recover the exact
expression. WS89 repeated the composed checks.
[Distinct strategies](../../../dev/spikes/strategy_helpers/response_evidence/literals.csv)
bought two shares and one with identical stored text and run config hashes.
Same-ID reuse returned the first result for the second request. Trusted
recovery changed the first trade. Keep the lossless source round-trip controls
and unbundled reproduction independent of MASK-1.

**Promotion audit. Storage and repeat guard activated in WS86.**
WS87 verified the [selection and promotion workflow](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws87-inspection-and-promotion-2026-12-22).
A [changed Tier 2 capture](../../../dev/spikes/strategy_helpers/response_evidence/promotion.csv)
changed the promoted trade without warning. [D2 and D3](../rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d2-refuse-implicit-user-data-consistently)
require refusal of that capture at admission and a separate audit witness
for different valid experiments. Keep execution identity distinct from
the inputs that determine [walk-forward draws](../../../dev/spikes/strategy_helpers/response_evidence/walk.csv).

**Bundle checks.** Demonstrate two strategies reusing an explicitly
declared bundle. Change a nested function and remove the author's script.
Check that old code remains inspectable, changes to effective code affect
identity and fresh sessions and workers use the intended definitions.
Test dependency reporting, recursive preflight, mutable-state rejection,
causal access, recovery, run restart, sweeps and walk-forward. Preserve
identical economics for unchanged inputs and code. Neither inspection nor
reopening may execute user code. No wholesale environment capture.

- **WS11b.** Use H4 to settle the core and sister-package boundary (C10)
  and cut only export repairs (H1) justified under the scope freeze.
  Keep the one-way public API boundary for private adapters. Include
  [companion compatibility and discovery](../ledgr_roadmap.md#companion-boundary)
  in the same ADR. The decision moves no code and requires no package launch.
  Defer the export-tier mechanism and rollout (C9) to the CRAN decision.
  Compare `ledgr_walk_forward_folds()` and `ledgr_walk_forward_scores()`
  with one session open, including work and strict refusals. Assess the
  experiment-bound `ledgr_run_promotion_context()` separately. Settle
  `strategy_identity` naming for digest and record. Require a working
  alternative before removing any of these readers.
  Record [module ownership](#revision-61) alongside the boundary decision.
  Distinguish an internal helper's responsibility from its file location.

<a id="ws11b-public-workflows"></a>

**WS11b audit question.** Can a researcher complete each of the
[six tasks](../ledgr_roadmap.md#research-ux-completion) using documented
public operations and ordinary R table manipulation without reconstructing
relationships between objects, navigating nested implementation records,
interpreting private attributes or managing internal resource ownership?

Replay the [six exercises](../../../dev/spikes/research_ux/design_inputs.md)
against the integrated readers. Reuse Cut 58 evidence and the
[four WS11a questions](#ws11-research-questions). A documented field,
a table column or a join on documented keys is ordinary R. Flag the step
where a reader must guess an association, recover evidence lost in a
projection or know how an object is stored. In particular, check the following.

- **Follow a fold to its test.** Compare live and reopened sessions. Include
  an earlier fold with no test and a scoring failure after execution.
  Use the verified session and fold to follow `test_run_id`. List position
  and matching a training key to a test key can both mislead. Distinguish
  candidate extraction from opening the test run. Can the reader release
  resources safely without walking a list of handles or closing a borrowed
  store? Assess lookup by fold and `close(wf)` only if a gap remains.
- **Analyse a sweep.** Can the researcher build the sensitivity plot from
  returned values when settings appear in the print? Try strategy and
  feature settings with overlapping names and a non-scalar setting.
  Preserve row order, identity, status and warnings. Separate a useful
  table for plotting from the evidence needed to select a candidate.
- **Explain a promotion.** Check what WS11a makes available alongside
  `ledgr_run_promotion_context()`. Can a reader identify what
  was compared and selected without unpacking the full audit? A source
  ID alone does not guarantee a saved sweep. Use the
  [M1 decision](#revision-65) for selection from a review.

In the existing WS11 findings table, record the shortest working example,
any unsupported step and its consequence, and the disposition for each
task. Pass verified recipes to WS12. Require evidence under the
[scope freeze](../ledgr_roadmap.md#scope-freeze) for the smallest repair.
Defer conveniences and record recurring gaps for [v0.3.1](../ledgr_roadmap.md#research-read-followups).
This question adds no export requirement.

### WS12. Documentation and debt (R2, M1, M5, M7, H5b, U1, M6)

Reconcile [design guidance](#design-consistency) with the integrated product.
Use the [38 R2 items](#revision-62) when checking which teaching and
artifact instructions still apply. Keep the superseded directions distinct.

Use [revision 55](#revision-55) and the [dated examples](../../../vignettes/ttr-indicators.qmd) in the WS12 teaching pass. Start with a
saved run and show how to read its feature record. Separate the provider
version at resolution from the installed environment, and preparation from
proof of what drove a trade. Keep the contract examples in the implementing
cut. Check the final reader and teaching together.

[Revision 32](#revision-32) retains the teaching and debt commitments.
Apply the [accepted R2 roles](#revision-59) to the surviving articles,
reconcile the research UX brief (U1) and pin roxygen
collation (H5b) before regenerating help. Credit existing work in the
defensive-code and complexity audit (M1), including tolerances, store-open
retry and large tests. Complete any product corrections before the freeze.
Reuse the [revision 61 baseline](#revision-61) and M1 ownership evidence
in the existing review and the maintainer documentation handoff.

<a id="m1-run-lifecycle"></a>

**M1 run lifecycle review (stage D).** Trace a fresh book from registration
through execution alongside a restart. Check when a restart needs to reset
diagnostic summaries and whether a fresh book repeats registration's
initialization. Trace repeated store marker reads within one operation.
Identify which checks protect a new trust boundary. Pass the counts
and [publication measurements](#terminal-publication-spike)
to [WS3](#short-run-costs) without widening the extraction spike.
Preserve recovery after interruption, atomic writes, corruption detection
and independent verification on new calls and store reads.

Follow both paths through [equity finalization](../../../R/run-finalize.R).
When a new run has no stored equity rows and already supplies the exact
achieved prefix, which steps still merge, sort, check for duplicates or
replace rows? Identify how the caller establishes that the run is
fresh. Send operation counts to [WS3 and WS9a](#outside-fold-costs).
Preserve exact prefixes for partial runs, rejection of conflicting rows,
atomic status updates and recovery after interruption.

<a id="readme-execution-checks"></a>

**M1 README verification (stage D).** Check the two fixed-basket claims
in [README.Rmd](../../../README.Rmd) against the installed candidate and
the [execution contract](../contracts.md#contract-availability-targets).
Use `ledgr_snapshot_from_df()`, `ledgr_experiment()` and `ledgr_run()`.
Repeat each case with equivalent declared sessions. Start flat with
known cash, one tradable instrument, a valid next open, zero costs and
no risk steps. Return literal named quantities so sizing cannot mask
either result. Show that a funded purchase fills as a control.

- Request a new short. Expect `ledgr_short_exposure_unsupported` before
  any fill on that pulse.
- Separately request a purchase costing more than the available cash.
  Expect `no_fill` with `insufficient_cash`, unchanged cash and holdings,
  and the corresponding count in `ledgr_run_completion()`.

Record the candidate, inputs, observed error or decision and what can be
reopened for each case. Distinguish a failed run from a rejected fill.
If the prose is stale, correct the source and regenerate
[README.md](../../../README.md). If behaviour conflicts with the contract,
route the defect for review, add regression coverage and repeat the probes
before freeze. Use these results for the stage E site check.

<a id="fold-state-audit"></a>

**M1 fold state audit (stage D).** Keep the
[hashed execution frame](../../../dev/spikes/hashed_frame/closeout.md)
and the fold’s ownership of run-long buffers. The
[Cut 27 experiments](../../../dev/spikes/explicit_state/README.md)
found repeated copies when stages passed those buffers in a list or
updated them through environment fields. Bound this review to ownership
and handoffs in the current [fold](../../../R/fold-loop.R).

- Adapt the [stage analysis](../../../dev/lean_core/parity/stage_state.R)
  to the production envelope. Record a compact ownership table from
  initialisation through P1–P5 and terminal publication. For each state
  group, name its owner, authoritative value, derived views, permitted
  writers by phase, readers and handoff invariant. Cover the lot book,
  positions and cash, entitlements and settlements, marks and equity,
  declared strategy state, fill and rejection buffers, diagnostics and
  progress counters.
- Compare that table with actual writes, including `<<-`, conditional
  paths, local helpers and environment fields. For example, trace how P1
  installs settled balances and P4 updates the book, refreshes affected
  positions from `book$net_by_inst` and applies fill cash flows. Explain
  shared writes by phase, resolve unexpected writers and refresh the
  stage headers. Keep the table and source inspection in development
  review. Add no runtime ownership layer or source-based product tests.
- Record which writes survive each stop. Under the
  [counting rules](../contracts.md#contract-execution-fold-core), a P1
  stop precedes the equity row and does not count as processed. P2 and
  P3 stops count. Distinguish exceptions that roll back the transaction.

Record the table and disposition of unexpected writes. Use the ownership
map to identify which completed records publication needs. Other fold
cleanup remains in [H114](../horizon.md#h114).

<a id="terminal-publication-spike"></a>

**Terminal publication spike (stage D, v0.3.0).** Can publication leave
the shared execution frame without changing results or costing time or
memory? Follow the [spike protocol](../spike_protocol.md). Probe the
current package before writing a charter. First establish whether a
publisher can receive a read-only view of the completed records once
after the loop without copying whole buffers or retaining the execution
frame.

Compare the existing path with one isolated extraction. Keep the hashed
pulse loop and P1–P5 unchanged. Move layout, diagnostic expansion and
bounded writes together, still inside the fold’s single transaction.
Preserve [event staging](../contracts.md#contract-execution-event-staging),
including the 65,536-row batch bound, event order and rollback. Check
durable runs and sweeps for exact parity in the evidence each retains,
including stops and runs limited by `max_pulses`. Use paired measurements
of publication time, end-to-end time, allocations and peak memory to
distinguish regressions from baseline variation. Assess whether the
extraction reduces shared dependencies.

Record the verdict in the M1 audit. Retain the current implementation
if outputs differ, performance regresses or the result is inconclusive.
A green result can inform a separately reviewed cut. Any product change
needs accepted tickets and the applicable parity and performance checks
before the integrated measurements.
[H104](../horizon.md#h104) keeps incremental stage results separate.

<a id="research-validation"></a>

**M1 research evidence checks (stage D, v0.3.0).**
Resolve two open correctness questions independently of timing. Both
come from source inspection. Neither has a recorded reproduction yet.

1. **Panel candidate order.** Starting with a valid two-candidate panel,
   change only `candidate_ids` (swap the IDs), leaving matrix columns,
   labels and hash intact. Does a public diagnostic accept contradictory
   IDs or report a statistic against the wrong candidate? Trace
   [panel validation](../../../R/sweep-retention.R) and check an unchanged
   panel and a legitimate reordered subset as controls. Require agreement
   with the ordered matrix columns at entry.
2. **Mixed diagnostic sources.** Change only a later summary row's
   `panel_hash` to a different valid panel's hash. Can
   [a diagnostic threshold](../../../R/business-objective.R) record the
   first hash and pass [filtering](../../../R/sweep-filter.R) against
   that first panel? Exercise DSR and minimum track record, including
   missing hashes and a valid single-source control. Require one
   non-empty, non-missing panel identity across the rows before taking
   the snapshot. Keep the separate comparison with the sweep's actual panel.

Record the public calls and observed results for each question. For a
confirmed defect, add a failing regression case and route the smallest
correction through a reviewed cut before freeze. Otherwise record what
rules it out or what remains unresolved. Preserve the [panel identity
definition](../contracts.md#contract-result-return-panels) and
[objective provenance](../contracts.md#contract-result-business-objectives).
Repeat affected measurements on the corrected build.

Record a verdict for each correctness question in M1. Defer the
[filter validation experiment](../horizon.md#h110). Revisit it in v0.3.0
only if integrated WS3 or WS9 evidence shows material time or memory
cost from repeated validation. Apply rule 16 and the scope freeze to
that finding. No dedicated filter benchmark or prototype is required
to close M1 or to establish whether the trigger fired.

<a id="ws12-site-repair"></a>

[Cut 47 review](ws77_close_review.md) follow-ups for WS12:
- Repair the pkgdown reference index before the early WS13 site check.
  Check the retired `LEDGR_LAST_BAR_NO_FILL` and `ledgr_backtest` topics
  in `_pkgdown.yml` against current help and retain the result methods.
- During the stage E editorial pass, update the current research layer
  description in `vignettes/research-to-production.qmd` and its rendered
  article. Preserve version labels on historical measurements.

During the same editorial pass, refresh the rendered run lists in
`vignettes/sweeps.md` and `vignettes/survivorship-bias.md` from their
Quarto sources. Cut 48 workstream 79 found both still showing the prefix
footer for DONE-only lists. Check the cash refusal line on single-run
displays when refreshing the articles.

Cut 51 compared both installed builds with the same article sources.
The 14 remaining stale Markdown renders also differed on fcf2cab1.
Refresh them together during WS12 and rerun
`Rscript --vanilla tools/render-vignettes-gfm.R --check --all`.
They cover causal history, corporate-action cash, custom indicators,
data input and snapshots, metric contexts and conventions, minimum
variance, missing data and sessions, quickstart, research workflow,
strategy authoring tools, strategy development, survivorship bias,
sweeps and walk-forward. Cut 51 refreshed Experiment Store and
Reproducibility, which display the new run information.

Extend the Cut 48 single-instrument example in
[How Targets Become Fills](../../../vignettes/execution-semantics.qmd)
with one reproducible multi-asset case from WS11. Show the example’s
input weights, rounded targets, realised weights and residual cash on
the same valuation basis. Follow a failed sale through to the refused
purchase. Explain why `ledgr_run_completion(bt)` can report `DONE` and
a positive `insufficient_cash_count` together. Reopen the run and use
`ledgr_results(bt, "diagnostics")` to explain the same refusal. Label
weights supplied by the example separately from facts read back.

After WS11, close the reference-help audit (M5). Apply the
[teaching and plot rules](../ledgr_roadmap.md#teaching-scope) to M7.
Keep only essential illustrations of the six tasks with maintainer
sign-off. Defer the rest to [H116](../horizon.md#h116).
Update the design manual for the switched core. Check the rendered README
and site against the [M1 results](#readme-execution-checks) for short
targets and unaffordable purchases. Teach how to find a refusal,
compare candidates, read a held-out result and
reopen the same evidence. Execute every retained article, verify installed
help and site links, and obtain the maintainer's cold read described below.
Include upgrade and rebuild guidance and the
[required Sharadar disclosure](../contracts.md#contract-documentation-terminal-disclosure)
in the numbered v0.3.0 NEWS entry. M6 waits for CRAN.

- **`ledgr_utc()` vectorisation chore (maintainer, 2026-11-03).** The
  exported parser handles character input one element at a time: a
  `vapply()` over a closure that calls `grepl()`, `ledgr_iso_utc()` and
  `as.POSIXct()` for each value. One string costs about 230 us; 500 strings
  cost about 60 ms, against about 1.3 ms for one vectorised
  `as.POSIXct(format = )` over the same 500. A small chore cut rewrites the
  character branch as whole-vector passes: classify each element's accepted
  form with one regex per form, parse each form's subset once, and reject
  the first invalid value with the current condition class and message.
  Accepted inputs, errors and output stay unchanged. The existing tests are
  the oracle, plus one 500-element equality check against the current
  per-element results. No identity impact; the chore may land any time
  before the editorial pass. This is not hot-path work: per-pulse, per-fill
  and per-event code still never calls `ledgr_utc()` or any other POSIXct
  conversion (optimization manual, "No POSIXct in the hot loop").
  **Done in Cut 25 (LDG-3268, closed 2026-11-26).**
- **Post-warmup `NA` in indicator output (maintainer, 2026-11-04).** A
  custom indicator that returns `NA` after warmup behaves differently by
  path. Through `fn` alone the run continues, the strategy reads `NA` and
  history evidence reports `calculation_non_finite` (v0.2.2 Cut 16 decision
  21; registered test in `test-indicator-evidence.R`). The same values
  through `series_fn` refuse the run with `ledgr_invalid_feature_output`
  (`ledgr_normalize_feature_series_output()`), as the Indicator Computation
  rule group and `vignettes/custom-indicators.qmd` state. Claude confirmed
  both by probe in both modes on 2026-11-04; the observable-data RFC
  response (finding 4) surfaced it. The maintainer chose to accept
  post-warmup `NA` in both paths: `series_fn` output follows the `fn` path,
  `NaN` and infinite values still refuse in both, and the contract sentence
  and the vignette's three passages say so. A small chore cut owns it, with
  tests for both paths in both modes; registered tests are not weakened.
  Identity: none (fingerprints, config and store format unchanged); runs
  that refused now complete. One NEWS line. If it lands after the WS16
  reference pin, the lean core records it as a deliberate oracle
  difference in the rules ledger.
  **Done in Cut 25 (LDG-3269, closed 2026-11-26)**, TTR rows included; the
  engine version changes because the normaliser is bound (census row 89),
  so the identity note above is corrected: old precompute payloads refuse.
  Rules ledger LR-24; the feature oracle declares the 52 changed cases.
- **DuckDB version pin in the schema golden test (maintainer,
  2026-11-26).** LTB-0258 (`tests/testthat/test-schema-current.R`) requires
  the installed duckdb to equal the version stamped in
  `schema-current-golden.csv` and `schema-current-golden-rows.csv` (2.0.0).
  The test's real guard is the catalogue-row comparison that follows: under
  duckdb 2.0.1, on CRAN and on the maintainer's host since 2026-11-24, the
  rows are identical and only the two version checks fail (Cut 24, LDG-3261
  evidence). CRAN and the CI checks install the newest duckdb, so every
  duckdb patch release would fail ledgr's check until the fixtures are
  regenerated. A small chore cut removes the two exact-version expectations;
  the fixtures keep their `duckdb_version` column as a record of the
  version that generated them, and the schema-version checks and the row
  comparison stay unchanged. Reason for the registered-test change: the two
  checks assert the test environment, not product behavior. Witnesses: the
  test passes under duckdb 2.0.0 and 2.0.1, and still fails when one
  catalogue row is altered. The `DESCRIPTION` floor stays
  `duckdb (>= 2.0.0)`; no other minimum version changes. Identity: none.
  **Done in Cut 25 (LDG-3267, closed 2026-11-26).**
- **Per-instrument mask construction in feature preparation (maintainer,
  2026-11-26; Cut 24, LDG-3265 evidence).** `ledgr_history_feature_inputs()`
  builds the expected-session mask and the terminal planes one instrument
  and knowledge range at a time inside the preparation loop of
  `ledgr_history_compute_feature_series()`. On the 500 x 1,260 admission
  fixture it costs about 97 ms on ffe19415 in the fresh descriptive probe,
  with compute about 0.6 s (`dev/bench/v0_2_3_cut24_feature/probes_ldg3265/`;
  measured while stage 3 held it in a separate helper; stage 3 was dropped). It is an R-level loop over
  instruments on a preparation path (optimization coding style); the
  candidate is one panel-wide computation of the expected and terminal
  planes, read per instrument by index. Measure first, then a later
  feature-engine or optimization cut. Identity: the engine version changes
  (the function is hashed); prepared values do not.
- **WS4b close note, 2026-11-01:** refresh the `ledgr_pulse_snapshot()` help
  so its experiment form teaches both bar-native fixed baskets and declared
  sessions; only the snapshot-and-universe form lacks causal history.
- **Amendment (maintainer, 2026-11-02, editorial pass):** the documentation
  accumulated the same sediment as the core and the tests. On 2026-11-02 it
  held 26 vignettes and 2 articles (about 13,500 `.qmd` lines, each with a
  rendered `.md` twin) and 157 help pages for 180 exports. One focused
  editorial pass over the whole documentation runs at the end of the plan,
  after WS11b settles the surviving API and after WS14, before the release
  rehearsal, so every executed article runs against the final core. Its
  input is the accepted [R2 design](#revision-59). Apply its page
  dispositions and follow [revision 44](#revision-44) for background
  writing.
  The pass works deletion first, reads every kept page as a
  first-time learner, gives each kept page one role and keeps all code
  executed. Cuts before it still teach what they change (rule 7); the pass
  reorganizes and prunes rather than re-teaching each cut.
- **Cut 58 handoffs (maintainer, 2026-12-28).** Resolve the
  [pkgdown home-page exception](../../../dev/audit/cut58/ws119/pkgdown/README.md)
  before publication: the full local site build stops when downlit
  highlights the README install block `pak::pak("blechturm/ledgr")`, also
  on the pre-Cut 58 base; reference pages, all articles and NEWS build.
  Apply the five WS11a citation repair proposals, rows 26–30 of the
  [revision 62 record](../../../dev/audit/cut58/ws119/revision62_rows.md#repair),
  in the [inspection synthesis](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md):
  replace each line-range target with the stable address the record names
  and leave the sentence unchanged. Row 30's open point 5, a sentence
  fragment in the `recording_pulse_ts_utc` bullet of
  [Completion and valuation](../contracts.md#contract-result-completion-and-valuation),
  goes with them.

<a id="ws12-diataxis"></a>

> [Revision 59](#revision-59) applies the [R2 synthesis](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md) D1 and D5 here. Retire tracked Markdown renders only once the D5 output checks pass on the candidate.

**Diátaxis in the existing editorial pass.** Use the [styleguide](../vignette_styleguide.md#article-roles)
and the [accepted disposition map](../rfc/rfc_documentation_roles_v0_2_3_seed_v2.md#7-article-disposition)
to give each page one primary reader question under [R2](#revision-59).
Apply those decisions once after WS11b and WS14. Keep one executable
Quarto source per example and check the existing Markdown renders.
Use the same pkgdown site for a short learning path, task links,
explanations and the generated reference. An Examples index can point
to Minimum Variance and Survivorship Bias in place.

During the existing discovery check, compare the documented install
routes outside the checkout. Verify the essential guides in an archive
built with vignettes. On a development install that omits them, verify
package help and the instructions for obtaining the guides. Check both
the site and installed paths before retiring a page. A site redirect
cannot repair a broken installed lookup. The [WS12 cut](../rfc/README.md#documentation-roles-pin-reset)
owns the documentation contract amendments and their tests.

<a id="r2-research-teaching"></a>

> [Revision 59](#revision-59) records the R2 decisions on placement, checks and troubleshooting navigation. The checks below stand and are refined by the [synthesis](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md) D3–D5.

**WS12 verification of R2.** Check the placement of each research lesson
and the evidence for its claims on the installed candidate. Use the
accepted R2 decisions and the final public API.

- **Check shared claims.** Check that articles agree with each other,
  R help and the execution contracts. Correct the claim in
  [Walk-Forward Evaluation](../../../vignettes/walk-forward.qmd) that
  every window restarts indicator warm-up. Reconcile it with
  [Reading Causal History](../../../vignettes/causal-history.qmd),
  [walk-forward help](../../../man/ledgr_walk_forward.Rd) and the
  [history and scoring rules](../contracts.md#contract-execution-window-start).
  Show a feature that uses eligible history before scoring begins.
  Explain separately how the opening policy affects portfolio carry.
  Check the same behaviour as the [regression test](../../../tests/testthat/test-scoring-and-feature-start.R).
- **Run what readers see.** Run each essential example in a fresh R session
  outside the checkout using only visible code and documented prerequisites.
  Check the advertised result independently of rendering.
  In Reading Causal History and [Minimum Variance](../../../vignettes/minimum-variance.qmd),
  show how to obtain the exact snapshot and define `snapshot_path`.
  A visible, expandable setup chunk can keep that step brief.
- **Preserve research iteration.** Keep the worked comparison and
  research note from [Research Workflow](../../../vignettes/research-workflow.qmd)
  together in Strategy Basics. Change a rule on the same sealed inputs, label
  and compare both committed runs, then distinguish a code change from a
  parameter sweep. Show how to record the hypothesis, reason for the
  change and limits of an in-sample comparison.
- **Review the teaching and navigation.** For each proposed article,
  ask which research question it answers, which mistake it helps prevent,
  what readers can verify and how they could apply it to their own data.
  Use [WS11 findings](#ws11-inspection-reporting) to test the symptom
  table on the article index and the offline routes in `?ledgr`. Start
  with a missing trade or an all-`NA` indicator and verify that the
  reader can find the relevant evidence.

<a id="ws12-inspection-reporting"></a>

**Teach inspection through the research examples.** Use the
[WS11 findings](#ws11-inspection-reporting) and the final public API.
Show the ordinary console view first. Follow a material warning or
surprising result to its explanation, then extract the underlying values
for analysis. Include a reopened run and a filtered candidate table.
Execute the advertised calls and check their return values, rendered
output and help links. Keep specialist detail in focused examples and
reference help. Check the path in the maintainer's cold read.
Teach the reusable overview, four focused reads and explicit printing in
functions and loops. Show the guarded lookup from execution to decision,
window and carry limits, comparison qualifiers, session discovery,
preparation and the explicit grid read. Explain what sharing discloses,
including settings for candidates never selected.

<a id="ws12-public-workflows"></a>

**WS12 teaching objective.** A reader can follow a result to the evidence
needed for the next decision using only public help, visible code and
ordinary R. Apply the [WS11b findings](#ws11b-public-workflows) in the
existing examples after WS11b and WS14. Prefer documented reads for
settings, completion and promotion context. Use named columns directly.
Replace unnecessary nested indexing, private attributes and manual handle
traversal wherever the integrated API supplies a public route. Explain
remaining limitations and who closes any resource the example opens.

Show how to follow a comparison row to the held-out run and how to keep
the evidence behind a plot or filtered table. Once delivered, teach
`review |> ledgr_candidate(1)` and selection by unique ID on that review.
Show why the display limit does not bound selection and why first place
alone cannot establish a valid winner. Distinguish a withheld statistic
from an undefined one and investigation from promotion. Execute the visible
steps on the frozen API, check identities and outcomes after reopening
where supported, and use the existing R2 cold read to check discoverability.

**Workflow friction, [revision 67](#revision-67).** During the editorial
pass, keep any material API friction that the executed examples expose.
Record the research question, the current public recipe, the remaining
difficulty and whether better teaching resolves it. Reuse the article and
its executed evidence. Separate correctness defects, which follow the
[scope freeze](../ledgr_roadmap.md#scope-freeze), from later usability
opportunities. Reconcile what remains with the [inspection follow-ups](../horizon.md#h141),
the [conceptual-surface question](../horizon.md#h001) and the eventual
[pre-CRAN API review](../ledgr_roadmap.md#export-tiering). This adds no
audit, gate, register or production scope.

<a id="ws12-sweep-sensitivity"></a>

**How sensitive is the best result to the settings?** In the existing
sweep and promotion guide, use the [WS11a recipe](#ws11-research-questions)
to compare two settings with similar peak scores but different neighbours.
Show the explicit ranking criterion, then vary one parameter while holding
the others fixed. Use the public result rows to explain which trials
contribute to the comparison and how to inspect exclusions and warnings.
Ask what selecting the highest in-sample score hides. Explain selection
bias and why a broad region of strong scores still needs held-out evaluation.
Use the [grid example](#revision-66) to distinguish a failed evaluation,
an untried setting and a measured zero. Explain why filtering rows cannot
establish support across a gap. Teach only the verified public behaviour.
Check the conclusions against the returned values under the R2 example rules.

<a id="ws12-demo-project"></a>

> [Revision 59](#revision-59) retires this spike. Quickstart seals the bundled `ledgr_demo_bars` in one visible line, so the question is answered ([M3](../rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md#decisions)).

**WS12 spike · First-use demo project.** Can a reader start an example
offline in one call and repeat it without inheriting another run's state?
Follow the [spike protocol](../spike_protocol.md). Probe the installed
package outside the checkout before proposing any helper.

- Compare fresh setup with building a template once per R session in
  `tempdir()`. Use the small synthetic teaching case and bundled
  `ledgr_demo_bars` with deterministic recipes. Use the existing snapshot,
  run and sweep paths. Prepare only what the example requests. Opening a
  snapshot must never trigger a strategy or sweep.
- Close the template before copying. Give each example a fresh writable
  copy. Repeat fixed IDs, change one copy and check that the template and
  the next copy retain the original answers. Leave the package library
  and user projects untouched.
- Measure cold preparation through the first useful result and repeat
  use separately, including copy, open and verification costs. Record
  closed DuckDB size, temporary disk use and the impact on the source
  tarball and installed package.
- Show exactly when a recipe executes strategy code. Preparing a run
  locally cannot satisfy the [inspection-first handoff](#ws12-portability).
  Verify the fill and missed purchase from the supplied closed copy in
  a fresh session without the original, regeneration or strategy execution.

Keep visible setup if reuse offers little benefit or compromises isolation
or inspection. Record the recommendation for R2. Leave persistent caching
for a demonstrated need and [real market data](../horizon.md#h131) for
later investigation.

<a id="ws12-portability"></a>

**Run first in Quickstart and teach receipt in Experiment Store.**
Use one redistributable example throughout the [portable handoff](../ledgr_roadmap.md#portable-experiments).
The implementing cuts supply working help, examples and NEWS under rule 6.
The editorial pass applies R2 on the final API.

- **README and pkgdown homepage.** Follow the package name with a short
  description in ordinary prose. Omit the slogan. For example, “ledgr is
  an R framework for reproducible backtesting and quantitative investment
  research.” State the current scope of daily long-only equities, decisions
  at the close and execution at the next open.
- **First example.** Show what a reader can inspect in one saved DuckDB
  file without rerunning the strategy. Use the same example as Quickstart
  to connect the sealed inputs and requested quantity to a fill or a
  missed purchase. Read the outcome and any refusal reason from the
  reopened run. Link authors and reviewers to the same walkthrough and
  check the rendered links.
- **Quickstart.** Under [revision 59](#revision-59), seal the bundled
  `ledgr_demo_bars`, show the strategy and run it. Explain a fill and a cash
  refusal from the record. Show the decision and attempt times, quantity,
  price where present and reason. Keep sweeps and promotion in their own guide.
- **Receipt.** In Experiment Store, follow [D2](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md#d2-run-first-in-quickstart-and-receive-first-in-experiment-store-q1)
  and [M7](../rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md#decisions)
  in one session. Close all handles, make a renamed writable copy and
  remove the original demo file. Reopen the copy and recover the same
  answers. [WS13](#ws13-portability) verifies receipt on a second host.
- **Experiment Store.** Before copying, show how to inventory what travels
  using existing public readers. Distinguish a snapshot alone from a file
  with runs, source, helpers, notes and other studies. Explain what the
  inventory cannot establish. Teach a separate file per shareable project,
  rights to redistribute the data, backing up a closed store and using a
  compatible version. Archiving a run does not remove it. Investigate a
  missing disclosure before proposing a new summary API. Add a run to the
  copy and verify isolation. Show how to create a fresh snapshot after a
  data update and rerun an explicit recipe. Explain why changed history and
  an extended period can both change the result.
- **Authoring and reproducibility.** Show a trusted local script, explicit
  helper declaration, reuse and inspection of the version that ran. In a
  separate advanced example teach a small personal package, qualified
  functions, tests, installation and version or source preservation.
  Explain what ledgr records, which dependencies the reader supplies and
  when code executes. Link both routes from the article index.
- **Launch copy.** Align NEWS and the draft GitHub Release with this example.
  Say what a stored decision establishes and what remains unknown, including
  author intent and investment merit. Avoid claims of universal replay,
  arbitrary R support, safe execution of others' code, indefinite archives,
  selective sharing, shared services or automatic dependency restoration.

For the maintainer's cold read, start at the homepage. Find both outcomes,
explain them from the copy and identify what would be disclosed and what
is needed for a rerun.

- **Cut 52 cold read.** During this editorial pass on the final API, the
  maintainer reads the examples in Strategy Authoring Tools, Reproducibility
  and Experiment Store. Record the sign-off in WS12 before release. This
  replaces the separate LDG-3384 read. Cut 52 retains the technical checks
  and disclosures. WS13 retains independent second-host verification.
- **Dedicated teaching editorial pass (maintainer, 2026-11-27).** WS12 owns
  a continuous first-reader pass through Quickstart, Strategy Basics,
  Strategy Authoring Tools and their handoffs to Causal History, Minimum
  Variance and Survivorship Bias. Apply the existing late editorial timing
  above. Review each page for its teaching job, the order concepts appear,
  and consistency with the final public API. Reconcile outdated API examples
  in the [vignette styleguide](../vignette_styleguide.md) with the final
  contracts before applying its rules. Give each key concept one teaching
  home and link to it from later examples.
  - **Article routing (maintainer, 2026-11-28, updated by [revision 59](#revision-59)).**
    Apply the roles and destinations in the accepted
    [R2 decision](../rfc/README.md#documentation-roles-pin-reset). Give each
    page one teaching job. Place exact behavior in reference help before
    removing it from a tutorial, and preserve its detecting checks.
    - Keep a short statement of audience and supported uses on the pkgdown
      homepage. Preserve browser-free discovery of the essential installed
      guides. Apply the [R2 review questions](../rfc/README.md#documentation-review)
      to the existing pages. Keep the [three essays](../ledgr_roadmap.md#teaching-scope)
      reachable at their current URLs until each move can be verified.
    > Apply [revision 59](#revision-59) and [D1–D2](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md#binding-decisions) to the learning path and article placements.
    - Build one learning path with the same small dataset and strategy.
      Run the strategy in [Quickstart](#ws12-portability) and inspect both outcomes.
      Edit that rule in Strategy Basics and connect the context and parameters
      to desired holdings. Move sizing and intent from Strategy Authoring
      Tools to Portfolio Targets. In Reading a Run trace a target to the next
      open and explain the actual outcome. Then link to comparing candidates,
      promotion, held-out evaluation and handoff. These are learning steps.
      Combine them where useful and make each page runnable on its own.
      Reuse the example for the [research series](../ledgr_roadmap.md#research-series)
      without requiring another strategy, data licence or external project.
    - Keep Minimum Variance focused on causal returns, optimizer weights and
      share targets. Introduce declarative scheduling there. Keep Survivorship
      Bias focused on the same strategy across two universes and one held
      index leaver. Teach strategy memory in an optional worked pattern after
      the first stateless strategy.
    - Verify the installed Indicators task before moving the separate TTR
      how-to to the site. Keep the catalogue in help. In Reading a Run,
      preserve the target-to-next-open-fill example from How Targets Become Fills and one
      worked metric-convention comparison. Move exact execution rules and
      metric formulas and options into help. Preserve a linked explanation
      of why a target can differ from a fill, including timing, affordability,
      price basis and the failed-sale case above. Explain why a metric can
      change with its context. Verify replacement coverage, links and
      checks before retiring each guide. Keep a focused section where a
      full page adds little.
    - Link single runs, code comparisons, sweeps and held-out evaluation
      through a short map on the article index. Move the worked comparison
      and research note to [Strategy Basics](#r2-research-teaching). Retitle Research Workflow
      as What A Comparison Establishes. Keep routes to data import, indicators
      and custom indicators, causal history, point-in-time inputs, sessions,
      corporate actions and adapter authoring, risk and costs, the experiment
      store, sweeps, selection integrity, walk-forward, look-ahead and
      reproducibility. Use task names readers can recognize in navigation.
      In Sweeps, let readers compare and promote a candidate directly.
      Link to help for exact arguments and result fields and to Selection
      Integrity for why a chosen winner can mislead.
  - In Portfolio Targets, use one starting book with cash, a holding
    to keep and holdings to resize or sell. Show the resulting share targets
    for a full rebalance, a rebalance around a named holding and an adjustment
    to selected positions. Hold the weights and `invest_fraction` fixed while
    comparing `total_equity` and `remaining_equity`. Show that a name in both
    `keep` and `weights` refuses, including a zero weight. Prefer a named
    `weights` intermediate in the first example. Teach index-leaver policy
    on the actual membership change in Survivorship Bias.
  - Teach the split-adjusted price and share model in Importing And Sealing
    Market Data. Replace the README's blanket split wording with a short
    statement that splits are represented through adjusted units, and that
    historical fills and positions are reported in those units. Show a
    2-for-1 split: 10 shares at the as-traded $100 become 20 shares at $50,
    with $1,000 of exposure in either representation. The adjusted history
    already shows $50 before the split, so a $75 minimum-price screen can
    make a different decision while split-adjusted returns remain comparable.
    Name the implications for whole-share sizing, per-share fees and
    reverse-split cash in lieu. Link to the [price-basis contract](../contracts.md#contract-availability-units-and-universe)
    and the [as-traded model in Horizon](../horizon.md#2026-10-20-data-raw-bars-with-point-in-time-adjustment).
  - Render and execute the changed articles on the final core and run the
    documentation contracts. Check site and installed vignette links, and
    redirect moved article URLs when their destinations are ready. In the
    maintainer's cold read, check that a reader can explain the first fill,
    predict which holdings are kept, resized or targeted to zero and why,
    explain the budget before seeing the output, and find the guide for
    importing their own data.

### WS13. Release-candidate certification (R1, M4)

[Revision 32](#revision-32) separates early repair of the release checks
from the final publication cut.
Record the [advisory comparison](#revision-61) against the frozen source
alongside existing evidence. It has no bearing on certification.
Reconcile the [six portability notices](#revision-62) when verifying
the independent handoff. Preserve the existing evidence requirements.
Check [changes since the WS12 pass](#design-consistency) against the candidate.

Before making a cross-platform indicator claim, verify the
[accepted evidence obligation](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#16-later-obligations-and-handoffs)
on a second runtime and real data. WS13 takes the first opportunity.
Carry any unclaimed scope to first CRAN preparation. A same-runtime
comparison alone supports no cross-platform assertion.

<a id="ws13-portability"></a>

**Verify the product claims.** Rehearse on another supported machine
with a clean session, installed candidate, closed public example and
rendered instructions. An independent agent may perform this check.
Without the sender's paths, scripts or R session, verify the inputs, locate
the run and explain both the fill and missed purchase before any execution.
Inspect the declared helpers. Discover the walk-forward session, read its
comparison and explicit grid, and inspect run preparation without research
dependencies. Check unchanged bytes, released connections and no callbacks
or repairs. Then explicitly rerun the trusted example
with its stated dependencies and add a separate run. Compare identity,
trade evidence and source isolation with [WS11](#ws11-portability).
Check the README, built homepage, installed guides, NEWS and draft GitHub
Release against that demonstration. Record the outcome with the existing
candidate evidence. A failed handoff returns to its owning cut before
certification. Publish only through the approved release process.

- **Early site check.** After WS12 repairs the reference index flagged
  by [Cut 47](ws77_close_review.md), run `dev/build-site.R` in a clean
  checkout and verify the site before the final rehearsal.
- **Early release check.** [Cut 49](tickets.yml) closed on 2026-12-21.
  Two clean builds of bdf950b9 passed the [required terminal fixture](../release_ci_playbook.md#standing-release-claim-gates)
  and its standalone checker after the [bounded update](ws80_close_review.md).
  The historical comparison preserved all economic outputs. On the final
  committed candidate repeat [both commands](../../../dev/bench/v0_2_2_long_window_regression/README.md#terminal-release-check-ldg-2961-repaired-by-ldg-3362-and-ldg-3363)
  without `--accept` and retain both success markers. Review the
  [shared helpers](../../../dev/bench/v0_2_2_long_window_regression/helpers.R#L268-L309)
  before relying on ordinary, scale or walk-forward profiles. Those
  profiles remain outside the terminal check.
- **Before final verification.** Align `release/v0.3.0`, DESCRIPTION,
  NEWS and current routing documents under A. Resolve the certification
  amendment before cutting the tooling. Use the
  [accepted certification design](../rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#3-bound-design)
  for the rehearsal, artifact checks and publication approval. Keep the
  [current playbook](../release_ci_playbook.md) in force until replaced.

Settle the [disputed gates](../decisions.md#release-candidate-ci-evidence)
with the maintainer against the plain suite. Retain the current platform,
minimum-dependency and coverage rules. Retired test profiles and thresholds
cannot certify a candidate. Build the source archive and site once from
one commit with a declared toolchain. Check that archive on Ubuntu with
current and minimum dependencies, at the R floor and on Windows. Bind lint,
coverage, documentation, pkgdown and registered records to that commit.
Certify the commit, tarball and site bundle together. Rehearse a non-public
promotion and rejection of a changed artifact. With maintainer approval,
promote that exact SHA to `main` and `v0.3.0` and publish the verified
artifacts without rebuilding.

- Registered-host timings and Sharadar real-data checks run locally when
  their declared invalidation set changes; CI validates their committed
  records, not their timings.
- Use the completed [M4 floor measurement](../../../dev/bench/v0_2_3_install_floor/closeout.md)
  as the minimum-dependency input. Refresh its retired test command in WS13.
- Process targets (certification critical path, release-day human time) are
  bound after the first rehearsal measures them.
- WS13 implementation replaces the playbook's release order.
- The release-certification owner carries the
  [rule-5 engine-dependency reassessment](../rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#5-alternatives-and-routing)
  to the first CRAN release. If this release is not that release, retain the
  obligation for its successor; installed rule-5 pins do not discharge it.

### WS16. Lean fold core (accepted synthesis)

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

The maintainer accepted the
[lean fold core synthesis](../rfc/rfc_lean_fold_core_v0_2_3_synthesis.md)
on 2026-11-03 with its acceptance amendment (A1 to A4, no cap); the
independent [final review](../rfc/rfc_lean_fold_core_v0_2_3_final_review.md)
passed after patch P1, which is applied. The current fold is replaced by a
lean core with the same public behavior, grown and proven family by family
against the current core and switched in one cut. The lean core preserves
public behavior except the explicit pulse-plumbing ledger differences.

- **Where.** `dev/lean_core/`, excluded from the package. Nothing in `R/`
  imports, calls, dispatches to or falls back to it before the switch.
- **When.** After the WS7/WS8/WS15 cut is accepted; its close is the pinned
  reference build. Lean-core evidence before that close is provisional.
- **Skeleton first (A1).** The skeleton and the first family are written by
  the maintainer or under a tight maintainer brief with line-by-line
  review, from the
  accepted [lean core skeleton synthesis](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md), before agents
  extend them.
- **Family order (synthesis Q1).** The first checkpoint is two workstreams:
  memory-bounded preparation, and the complete lean FIFO kernel (openings,
  dispositions, refusals). Failing either stops the work for maintainer
  disposition. Then P1 settlement, valuation and terminals; P2 authoring,
  state, sizing and risk; P3 restrictions, costs and affordability with
  P4/P5 publication; schedules and RNG; carry windows; sweep, workers and
  promotion.
- **Stage parity before end-to-end (maintainer, 2026-11-04; superseded for
  families after the first checkpoint by the family method below).** The lean
  core cannot run a strategy end to end until P1 to P3 exist, so earlier
  families are proven at their stage boundaries: each stage's inputs and
  outputs are recorded once from the pinned build and the lean stage must
  reproduce the outputs exactly from the same inputs. The first checkpoint
  builds that stage recorder under `dev/lean_core/`, observing `R/` from
  outside without changing it; later families reuse it. Public end-to-end
  parity starts with the P3 family and grows from there.
- **[Pulse plumbing](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
  (maintainer, 2026-11-06).** R1-R13 govern validation, ownership, compact
  publication and debug mode. Module tests cover the Section 4 property
  census; suite debug-on and parity debug-on/off, including workers, are
  mandatory. Floor v1 stays frozen until post-switch WS14. The switch owns
  this synthesis's Sections 4-7; the pin d5b3a151 is unchanged.
- **Extension architecture first (maintainer, 2026-11-04).** No lean-core
  code is written until the
  [core extension architecture RFC](../rfc/README.md#core-extension-architecture)
  is accepted; it decides how the core is later extended (OMS and order
  types, short selling, asset classes, accounting events). If it changes a
  structure the skeleton RFC binds, the skeleton synthesis is amended
  before coding. **Cleared 2026-11-04:** the
  [synthesis](../rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md) was accepted and amended skeleton
  Section 2.1 and D1. Its Section 4 procedure, including the
  affected-owner check, applies at every family close.
- **Observable data guard (2026-11-04).** Acceptance of the
  [observable-data synthesis](../rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md)
  clears this RFC's hold on memory-preparation code and the interface
  table's preparation, P1 and P2-view rows. Install its Section 4 design
  amendments at acceptance before coding those interfaces. Its written
  guard and fifth scenario apply at every family close through the existing
  affected-owner procedure. No hold remains. Under the
  [2026-12-22 clarification](#pit-scheduling) the External Data RFC owns
  the later design independently of CRAN. FIFO and the stage recorder
  were not held. Other WS16 prerequisites remain in force.
- **One family per cut (maintainer, 2026-11-04).** Each family after the
  first checkpoint is its own cut (measure, cut, Codex cut review,
  implement), so each closes with its own budgets and review before the
  next starts.
- **History-read kernels spike (maintainer, 2026-11-08).**
  `src/history_compact.cpp` (`ledgr_cpp_history_bar_compact`,
  `ledgr_cpp_history_gap_runs`, `ledgr_cpp_history_false_runs`) entered in
  v0.2.2 with LDG-3105 (`a22381d5`) to meet a 0.75 ms read gate; no
  maintainer decision chose compiled code for it. The maintainer prefers as
  little compiled code as possible. Before the P2 family is cut (P2 owns the
  strategy's history reads), a spike under the spike protocol writes the
  three in plain R (collapse allowed), proves them exact against the kernels
  on the registered history reads (the preparation fixture, the portable
  shapes and the H1 digest stream) and measures the per-read cost against the
  kernels at 500 x 252 and on the registered workloads. The maintainer then
  decides: plain R replaces the kernels and the C++ file is deleted, or the
  kernels stay as a recorded decision.
- **Family measurement approach (maintainer, 2026-11-08).** Cut 12 keeps its
  full measurement plan. Before the P1 family is cut, the maintainer
  revisits how each family close measures (A2/A4: per-family timing records,
  probes and repeats) to move faster through the remaining families.
  **Resolved** by the family method below.
- **Family method (accepted by the maintainer on 2026-11-08).** The first checkpoint (preparation and FIFO) took five days
  and produced no whole-run measurement; under stage parity before
  end-to-end the first one would come only after P1 to P3, weeks away. The
  tile design passed its RFC and was overturned only by a late measurement.
  Every family after the first checkpoint therefore works as follows, and
  this supersedes the clauses named in each point:
  1. **Swap into the pinned run.** The pinned loop calls each stage through
     a namespace binding (`ledgr_fold_stage_observe_settle`, `_decide`,
     `_plan`, `_apply`, `_commit` at `R/fold-engine.R`, pin d5b3a151). A
     lean family replaces its stage binding inside an otherwise pinned run,
     from `dev/lean_core/` only, as lean preparation does
     (`lean_prepare_install()`). Nothing in `R/` changes; this is a
     development harness, not a hybrid or fallback path, and the switch
     stays one atomic cut. A lean stage reads and writes the pin's fold
     state and stage groups unchanged; a representation change to fold
     state waits until every stage that reads or writes it is lean. The
     lean loop swaps in the same way (`ledgr_fold_envelope`, which holds
     the run loop). Its position is set by the per-stage profile (point 2),
     which reports each stage's time and the loop's own time per pulse: if
     the loop is a large share it comes early, keeping the pin's fold state
     and stage interfaces; if small, it comes after the stages, when it can
     also change the fold state. Either way A1 applies to it: the loop is
     written by the maintainer or under a tight maintainer brief.
     Supersedes "Stage parity before
     end-to-end" for these families; the stage recorder stays as a
     debugging tool.
  2. **Rough first, timed within hours.** A family starts with a rough lean
     stage, swapped in and timed on the reference workloads before it is
     hardened. If it does not pay, the maintainer hears before the
     hardening, not after. A per-stage profile of the pin on the reference
     workloads comes before the first family; the maintainer may order the
     P1-P3 families by measured stage cost instead of the fixed order above
     (the macro plan owns within-release order).
  3. **Gate: whole-run parity and a quick timing run.** A family closes
     when the pinned run with the lean stage is bit-identical to the pin
     (results, events, diagnostics) on the fixture, the portable shapes and
     the published workloads, with debug on and off, and a quick
     alternating timing run (about five pairs on the shared harness)
     reports the whole-run ratio and the stage's own microseconds per
     pulse. The line budget and the subtraction review stay. Private H1
     parity, memory runs and full timing records run only at milestones:
     the P3 family close and the switch cut. Supersedes A2/A4's per-family
     floor-v1 cost-above-floor budgets and probes ("Every family close"
     below) for these families; floor v1 stays as the reference figure.
  4. **RFC only on a trigger.** A family needs an RFC only if it (a) changes
     behavior relative to the pin or `contracts.md`, including a deliberate
     rules-ledger change; (b) changes a public API or a stored format;
     (c) adds compiled code, which also needs the maintainer's named
     decision; or (d) changes an accepted architecture boundary (the core
     extension architecture's fixed boundaries or owner map). Otherwise its
     design is a cut note.
  5. **Where design lives.** A family's cut note is its section of
     [`lean_core_interface.md`](lean_core_interface.md), committed with the
     code. It binds once its status line names the maintainer's acceptance
     and date, as Section 12.3 does for preparation. It may not contradict
     `contracts.md`, the pin or an accepted synthesis; a family that needs
     to goes to an RFC under point 4. The family's Codex review checks the
     code against its section. A section changes only by a newly accepted
     version of that section. Authority order: `contracts.md` and the pin
     for behavior; accepted syntheses for architecture; the interface
     document for each family's internals; `tickets.yml` for order, status
     and evidence. When the P1 family starts, the interface document's
     title and header drop "First Checkpoint".
  6. **Review and parallel work.** One Codex review per family at close, no
     per-ticket rounds; the third correction round still goes to the
     maintainer. Families that swap into different stages may be built at
     the same time in separate worktrees, each closing as its own cut. Only
     timing runs need the machine to themselves; long parity and memory
     runs overlap with other work.
  Unchanged: bit-identical parity against the pin, no second execution path
  in `R/`, the contracts, pulse plumbing's debug-on/off requirement, the
  rules ledger, escalation and the history-read kernels spike before P2.
- **Compact-state loop (accepted by the maintainer on 2026-11-09).** The
  first family showed the limit of point 1: lean P3 swapped into the pinned
  run cut P3 from 639 to 213 us per pulse on crossover 10 x 7,200
  (`dev/bench/timing/records/ws16-p3-1/p3-rough/`), yet that one stage
  alone is above the stretch objective for the whole pulse (WS14: 100-200 us
  per no-fill pulse; about 3x PMwR, PMwR 19 us there). The cost left is the
  pin's interfaces each swapped stage must speak: carriers, diagnostic
  segments, staging and per-pulse writer blocks. The R-floor spike
  (`dev/spikes/r_floor/`) reproduced the published runs bit for bit, full
  trace included, at 26 and 103 us per pulse (10 x 7,200; 500 x 1,260) in a
  compact-state shape. This supersedes point 1 and the loop clause of point
  2:
  1. The lean core is one loop with its own compact state: E and P1-P5 stay
     named functions with explicit inputs and outputs (skeleton synthesis
     Section 2), but pass integer positions and typed vectors and write by
     index into preallocated run-long state (positions, cash, the lot book,
     fills, equity, exception rows and per-pulse hold counts). The loop is
     written under A1: its design is an interface-document section the
     maintainer reviews before code.
  2. Coverage grows by feature, in slices, not by stage. A workload runs on
     the lean loop only if every feature it uses is covered; the lean core
     refuses an uncovered feature explicitly (inside `dev/lean_core/` only)
     and the harness runs that workload on the pin. Slices: (1) fixed basket,
     daily bars, no costs or risk, every pulse decided (the published
     crossover workloads); (2) costs, risk chain, sizing helpers; (3)
     schedules, declared sessions, stale and frozen marks, valuation
     policies; (4) membership universes, restrictions, terminal
     dispositions, corporate actions, opening imports; (5) sweeps and
     workers, compiled FIFO, restart and abort, walk-forward; then the
     switch cut.
  3. Each slice closes on point 3's gate over the workloads it covers
     (whole-run parity, debug on and off, registered mutations, a quick
     timing run) with one Codex review (point 6); the PMwR comparison starts
     with slice 1.
  4. Diagnostics: per pulse the loop records exception rows and one
     certified hold count; after the last pulse it rebuilds the hold rows in
     one pass (exact on six workloads, `dev/spikes/diagnostic_records/`) and
     writes the current store format once. No DuckDB write inside the loop.
     Whether the store keeps hold rows at all is the diagnostic-records
     amendment RFC's decision.
  5. Lean preparation (LDG-3216), the FIFO kernel (LDG-3213), lean P3's
     planner logic, the parity and timing harnesses and the recorder carry
     over. Points 3-6 and the "Unchanged" list above stay in force.
  6. **Between slices 1 and 2 (maintainer, 2026-11-12).** Slice 1 closed
     at about 0.18 of the pin on narrow long runs and 11-27x PMwR. Before
     slice 2: Cut 14 restructures the slice-1 loop into the named stage
     functions of point 1, with no behaviour change, and maps the whole
     run's cost against the R-floor stage-2 figures; then Cut 15 tunes the
     loop, scoped from that map, and a feature-engine RFC seed follows the
     map's feature numbers. Cut 15's measuring step starts with a
     skeleton-floor spike (maintainer, 2026-11-12): the lean skeleton (state
     containers, stage functions and hand-offs, recording, hooks) with each
     stage's work cut to the R-floor's, timed against the floor, and the
     suspect mechanisms (`<<-` column writes, list hand-offs, per-pulse hook
     calls) timed alone, so the skeleton's own cost is known before helpers
     or later slices build on it. Each slice claims only what its workloads need.
     Close reviews from Cut 14 on get one correction pass, with a further
     round only for a wrong answer on a covered workload (maintainer,
     2026-11-11).
  7. **Slice 2, then tuning (maintainer, 2026-11-13).** Cut 16 implements
     slice 2 (costs, the risk chain, sizing helpers) as one workstream,
     then tunes the loop as a second, by Cut 15's method: the cost map's
     lean arm rerun on the slice-2 code scopes the tuning, Cut 15's keep
     and stop rules apply, and a timing record closes the cut.
  8. **Measure, then simplify, then slices 3-5 (maintainer, 2026-11-14).**
     After Cut 16 closed and the spikes of 2026-11-14 (compiled FIFO and
     planner: `dev/spikes/lean_fifo_cpp`, `dev/spikes/lean_plan_cpp`; the
     ephemeral lane: `dev/spikes/ephemeral_lane`), the order is:
     a. R-floor stage 2b (`dev/spikes/r_floor/CHARTER_stage2b.md`): a
        guarantee-preserving plain-R reference on matched workloads, the
        implementation overhead ratio, and a three-way attribution
        (guarantee, package implementation, stage hand-offs).
     b. A lean-orchestration simplification cut on `dev/lean_core/` only,
        scoped from stage 2b's closeout and written after it, with no
        behaviour change and proven by the existing gate and variant driver.
        For each wrapper or intermediate representation it asks whether it
        owns an invariant, isolates a contract, or only forwards data, and
        removes the last kind. It precedes slices 3-5 so they build on the
        simplified shape and fit `loop.R`'s line budget.
     c. Slices 3-5, then the switch.
     Package code in `R/` is simplified after the switch, in WS14a as
     planned: the switch deletes the current fold, so the surviving core is
     reviewed once. The exception is a package function the lean loop keeps
     calling after the switch and whose cost is measured, which may get a
     focused cut before it (as Cut 17 did for the sizing helper). Standing
     instruction for this work: prefer removing unnecessary work and
     abstractions before introducing compiled kernels, caches or fast-path
     frameworks; compiled execution stays a WS14 decision through a focused
     Type 2 review.
- **Hashed-frame spike (maintainer, 2026-11-15).** Cut 19's close found
  that `lean_fold_envelope`'s frame binds about 140 names and that R
  searches a function frame one binding at a time for every name a pulse
  stage looks up, its own state and every base or package function it
  calls. Twelve empty bindings added to Cut 18's loop cost 12.4 us per pulse
  on 20 x 23,400, spread over every stage; Cut 19 holds its slice-3 state in
  one environment instead. A hashed environment finds a name in constant
  time (a scratch demo: 310 ns per call at no extra bindings, 2,220 at 140
  plain, 360 hashed at any count). Question: does running the envelope in a
  hashed environment remove a material share of the per-pulse cost, with
  identical results? Under the spike protocol, after Cut 19 closes and
  before slice 4 is cut: the smallest change on a copy of `dev/lean_core`
  (the envelope's setup and stage functions bound in a hashed environment,
  every stage byte-compiled as today; `on.exit` and the error and rollback
  paths unchanged); a runner timing each stage (P1-P5) and the pulse loop
  against the unchanged loop on the four comparison shapes, alternating
  arms; a diff checker showing every gate table identical with debug off
  and on on a gate subset, the frozen paths included; and a gut
  demonstration that the checker fails on a planted difference. It also
  reports what the change does to the tooling that parses the envelope
  (variant anchors, census and line counts). No product or lean-core change
  in the spike. The maintainer then decides: a tuning cut, folding it into
  the switch, or dropping it. Outcome (2026-11-16,
  `dev/spikes/hashed_frame/closeout.md`): green, 40-47 us per pulse saved
  (7-17 percent of the pulse loop on the four shapes), identical results on
  54 gate workloads with debug off and on.
- **Hashed-frame cut (maintainer, 2026-11-16).** A tuning cut on
  `dev/lean_core` only, after the optimization manual update and before
  slice 4 is cut, so slices 4-5 are written and timed on the hashed frame.
  The maintainer chose the spike's form: `loop.R` keeps the envelope as an
  ordinary function, its body compiled once at load and evaluated in a
  hashed environment whose parent is the call frame; with the lean debug
  flag on, the envelope runs as the plain function, so `debug()` and
  `debugonce()` step through it and every parity run exercises both forms
  (hashed with debug off, plain with debug on). The wrapper is defined in
  `loop.R` itself, with inline documentation of why it exists, what
  changes inside the body (`on.exit()` attaches to `eval()`; `missing()`,
  `sys.call()` and `parent.frame()` must not be used at its top level) and
  how to debug it. The cut updates the tooling that reads the envelope's
  body or identity (`loop_shortcuts.R`, `loop_workloads.R`, the frame
  census), adds a witness that `debugonce()` steps into the plain envelope,
  runs the full check set once on the final code and a timing record, and
  records the switch obligation: the body compiled at package install once
  the loop moves into `R/`. Measure, cut, Codex cut review, implement.
  Cut 20 (workstream 38) carried it, closed 2026-11-16 with the change kept
  (about 40 to 56 us per pulse saved; LDG-3242); its cut
  preparation found that only the variant edits naming the envelope and
  the frame census need the new name (`loop_shortcuts.R` and
  `loop_workloads.R` read the unchanged seat).
- **Order after Cut 20 (maintainer, 2026-11-16).** The cost map on Cut 20's
  code (`dev/bench/v0_2_3_lean_tuning_profile/results/cost_map_cut20`, at
  381c0d0c) shows the time outside the pulse loop unchanged since Cut 16
  (3.15 of 3.79 s on 500 x 1,260, 2.37 of 2.56 s on 1,166 x 252): the store
  write after the loop 0.6-1.3 s (the R floor's batched write took 0.08-0.10
  s; it wrote no per-holding trace), features 0.4-1.0 s, envelope setup and
  commit 0.3-0.9 s. The feature path is not code the switch rewrites; the
  store write's levers turned out to sit behind the pin's interfaces (item a). The order:
  a. **Store-write tuning cut** (closed without a cut; see below) on `dev/lean_core` (the write after the loop,
     `lean_loop_publish` and the record expansion), before slice 4, so
     slice 4's new record kinds (corporate-action events, terminal
     dispositions) extend the tuned writer. Measure (a drill splitting R
     row building from the DuckDB append), cut, Codex cut review, implement.
     Drill (2026-11-16, `results/store_drill_cut20`, 60d9ce97): on
     500 x 1,260 the write is about 1.37 s: appends 45 percent (mostly about
     630,000 implicit diagnostic rows), the diagnostic summary's read-back
     22 percent (`ledgr_diagnostic_summary_from_store` rebuilds the logical
     rows in SQL to count them), ledgr R about 25 percent. The cut's scope
     (maintainer, 2026-11-16) is what needs no stored-format change: the
     summary from the loop's own records, fewer and larger appends, the R
     side. **Moved to the switch (maintainer, 2026-11-16):** cut preparation
     found that these levers sit behind the pin's interfaces, not in
     lean-core code: the summary runs inside the package writer's
     `drain()` through a handler method that takes no row and keeps the
     connection private; the appends are bounded by the D3 batch bound and
     carry duckdb's per-call metadata queries; the fill-event and
     accounting work is package code. The lean-owned part
     (`lean_loop_expand`, `lean_loop_positions_at`) is about 7 percent of
     the write. They are switch obligation 7 below, and item a closes
     without a cut. **Parked as a separate RFC question, not blocking slice 4:** the
     implicit table's two indexes (`R/db-schema-current.R:346-347`; a probe
     put them at about 0.28 s of 0.66 s for 630,000 rows) and a more compact
     certified hold encoding (the durable-records synthesis, Section 3,
     allows absence as a hold assertion only within a valid encoding). Both
     change the stored format, so a schema version bump and an RFC.
  b. **Slice 4** (membership, terminals, corporate actions, imports), next:
     Cut 21 (workstreams 39 and 40), written on the probe
     (`dev/spikes/slice4_probe`). The maintainer chose (2026-11-16) one
     cut with two workstreams and to port every slice-4 feature, none left
     refused. The **feature-engine RFC seed** (owed since point 6) is
     drafted alongside it: the feature path is package code read by the
     loop only through the projection (`R/runtime-projection.R:10-36`), so
     it does not conflict with slice 4's `dev/lean_core` work. The seed
     keeps adapters pluggable (TTR now, TA-Lib later) and settles how sweeps
     prepare and reuse features across candidates.
  c. **Feature cut** implementing the accepted RFC, with its own oracle
     against the pin (as Cut 17), before slice 5. The maintainer chose
     (2026-11-16, seed Section 7) to run the seed's stage 1 (removals with
     the same values and no contract change, including the engine-version
     fix) as its own cut right after Cut 21, before the RFC's stages 2-3
     (an internal adapter registry; a plain-R path for simple instruments).
     Stage 1 is Cut 22 (workstream 41, LDG-3249 to LDG-3255), written on
     the measuring step `dev/spikes/feature_stage1_probe/`. Stages 2-3 are
     Cut 24 (closed 2026-11-26): stage 2, the adapter registry, shipped;
     stage 3, the gated direct path, was dropped at measurement (LDG-3265).
  d. **Slice 5** (sweeps and workers, restart, walk-forward) on the new
     feature path, since the sweep's feature preparation (precompute
     payload, per-instrument split and rebuild) is what the RFC may change.
  e. The switch.
  f. <a id="sweep-architecture-seed"></a>**Sweep-architecture RFC (maintainer, 2026-11-16).** After the switch
     makes the lean core the only engine, a seed on making large sweeps and
     simulations fast with every guarantee kept. Its design principle: pay
     for each guarantee once, at the narrowest point that still enforces it
     (preparation, promotion or the boundary), and not per pulse when that
     is not needed. Measure first, on a large sweep shape (thousands of
     candidates) and the WS14 checkpoint's phase clocks, before any design
     is chosen. The [RFC register](../rfc/README.md#sweep-architecture)
     keeps the trigger and load-test protocol. [Revision 43](#revision-43)
     distinguishes five options for [independent books](../horizon.md#h117).
     Evaluate the simplest option that addresses the measured cost.

     1. **Worker jobs.** Use WS9b's evidence on grouping sequential
        evaluations. Job size can change without keeping several books live.
     2. **Candidate initialisation.** Identify immutable work repeated for
        identical resolved schedules, feature projections and corporate-action
        clock mappings. Reuse it only for matching inputs and causal cutoffs.
     3. **Market and context inputs.** Test sharing immutable membership and
        lifetime facts, price-source indices, market slices and static execution
        inputs. Each book must include held nonmembers in its context
        axis when required. Keep frozen marks, entitlements, settlement,
        mutable provider cursors and strategy contexts local to each book.
     4. **Numerical operations within stages.** If material cost remains,
        test individual operations over independent books. Use the same
        implementation for one book and for many. Check numerical order,
        exact parity, memory and single-book performance.
     5. **Pulse-first execution.** Require evidence of additional benefit
        before changing loop order or holding multiple portfolios live as
        arrays over a shared pulse axis. Account for the peak cost of all
        live books and the historical spike's failed integration threshold.

     Preserve one economic fold and the strategy API throughout. Keep
     individual callbacks and their observable order, strategy state, RNG,
     orders, fills, costs, accounting and evidence isolated per candidate.
     Preserve causal access, refusals and reconstruction.

     - **Results:** metrics by default for a sweep, with a candidate's full
       durable record produced by an exact deterministic rerun at
       promotion. This must have a product reason, not a benchmark one
       (WS14: no public ephemeral mode merely to create a benchmark
       counterfactual).
     - **Order.** Address single-core cost before scaling workers. Compiled
       kernels require the maintainer's named decision.
     - **Future simulation use (maintainer, 2026-11-27; design input
       only):** consider repeated episodes and learning environments when
       evaluating reusable preparation, isolated mutable candidate state,
       worker reuse, batching and result retention. A sweep is not an
       interactive environment: independent resets, externally supplied
       actions and online policy updates would need their own design.
       Do not add these capabilities or change the registered load-test
       protocol for this scenario. Preserve one fold and the existing
       evidence/reconstruction guarantees; no new ephemeral public mode
       is implied. See the [parked session idea](../horizon.md#2026-11-27-execution-incremental-simulation-sessions).
- **Optimization manual update (maintainer, 2026-11-15).** Right after the
  hashed-frame spike, one documentation pass brings
  `inst/design/manual/optimization_coding_style.qmd` (last changed
  2026-11-06) and, where a finding is about measuring,
  `benchmark_methodology.qmd` up to what the lean-core work found since,
  each rule with its evidence: frame size as a per-pulse cost (Cut 19's
  close and the spike's result), with an entry for the hashed-frame pattern
  the maintainer chose (2026-11-16: when to use it, its cost and saving, its
  debug-flag fallback to the plain frame, and what changes inside the
  evaluated body); byte compilation in timings (sourced lean
  code compiled before the clock, as the installed pin is); set-operation
  fast paths admitted only on plain character caller operands, ledgr's own
  universe trusted (workstream 35, Cut 17); the skeleton's own costs
  (`<<-` column writes, list hand-offs, per-pulse hook calls;
  `dev/spikes/skeleton_floor`, Cut 15); exact-by-construction replacements,
  a plain accept path with everything else delegated to the pin's function
  (Cut 18, lean_core_interface.md Section 19.10); run-level constants
  filled at publish rather than written per row (Cut 19); stage 2b's
  attribution of the remaining cost (`dev/spikes/r_floor/stage2b`); and the
  standing instruction to remove work before adding kernels, caches or fast
  paths. Rules only, with evidence links; no new measurement and no code
  change.
- **Every family close (A2, A4).** For the first checkpoint; families after
  it use the family method above. WS16 uses frozen floor v1 and stage
  isolation under R11: each cut sets cost-above-floor budgets on both
  reference workloads, a pinned matched no-regression bar and a line budget;
  close reports all three, profile samples and subtraction; any miss is fixed
  or explicitly accepted. A subtraction review comes first.
- **Rules ledger (A3).** Every ledgr rule a parity failure surfaces goes
  into the [rules ledger](lean_core_rules_ledger.md). Before the switch each
  entry is written into `contracts.md` or changed deliberately with a
  recorded oracle difference.
- **Escalation.** A family that cannot reach parity after two correction
  rounds goes to the maintainer, who may assign it option A: a
  release-ready change in the current core, after which the lean core is
  rebased. No hybrid or fallback path.
- **Switch.** WS14a's product subtraction cut becomes the switch cut
  (WS14a, "Lean core switch").

### WS14a. Holistic core and test-suite review, subtraction cuts

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

Each cut so far was reviewed on its own diff, and each fix added code: a
check, a normalizer, a cache guard. No review has asked what the whole core
no longer needs. WS14a does that once, after WS6 and the WS7/WS8 cut, when
the fold has reached its surviving v0.2.3 shape. It does not wait for WS10;
execution-sensitive economics cuts are held to rule 17 instead.

- **Review.** Two independent clean-context reviewers, one Claude and one
  Codex, each under a maintainer-written Type 2 brief, read the whole run
  path in one pass: entry (`ledgr_run()`, `ledgr_sweep()`, walk-forward),
  preparation, the fold stages, publication, finalisation and the result
  reader. Deletion comes first: what can be removed with every registered
  test, oracle and the v0.2.2 reference unchanged? The reviewers look for
  validation repeated after a trusted boundary, two representations of one
  concept, helpers that duplicate each other (starting from the census
  `helpers.csv`) and every remaining rule-17 baseline entry. The rule 15
  cold read extends to the whole fold: a stage the reviewer cannot explain
  from its code and the carrier contract is a finding. Each reviewer writes
  one findings file; the maintainer dispositions both together.
- **Unowned per-pulse costs (maintainer, 2026-11-02).** The fill-heavy
  profile (`dev/bench/v0_2_3_fill_heavy_profile/`) shows two costs that grew
  after v0.2.2 and that no workstream owns. Cuts 5 and 6 added them, and they
  stayed hidden behind larger per-fill gains:
  - `ledgr_carrier_problem()` validation, reached from every fold stage on
    every pulse (from LDG-3165);
  - E observe/settle, which grew from 0.08 s to 0.8 s per run.

  P decide also grew, from 1.2 s to 1.7 s. Its per-pulse frames belong to
  WS6, and the reviewers check what remains after WS6. The reviewers decide
  for each check whether it is validation repeated after a trusted boundary,
  which can then be done once at construction or in tests, or a guard that
  must stay per pulse. They also set a per-stage budget so that no stage can
  grow unnoticed inside a smaller total. The profile is rerun after the
  subtraction cut, and its per-stage table is part of that cut's evidence.
- **Measured per-pulse premium (2026-11-03), review input.** A hold-only
  10 x 7,200 durable run costs about 1.8 ms per pulse at the Cut 9 head
  (`ae289ce0`) against about 0.6 ms in v0.2.2. Profile samples scaled to wall
  time (v0.2.2 against head, us per pulse): carrier validation 0 against 380;
  decision-trace staging and flush 0 against 347 (WS15 owns it); availability
  provider view 1 against 312 (for a fixed basket without status or lifetime
  facts it recomputes the same answer every pulse, with ID matching and two
  ISO cutoff parses); availability pulse plan 0 against 135; context helper
  refresh 0 against 119; carrier packets and history bars 0 against 93.
  Timestamp parsing sits on 133 us of every pulse against the
  optimization manual's "No POSIXct in the hot loop". The published
  crossover workloads show the same premium end to end: 10 x 7,200 takes
  20.1 s against 9.9 s in v0.2.2, and a 20 x 23,400 analogue of the
  intraday-shaped cell 74.9 s against 42.4 s (1.77x, `0d6c0b11`), while the
  fill-heavy 500 x 1,260 cell runs about twice as fast as v0.2.2. The
  reviewers start from these buckets; the probes are scratch and are
  re-recorded by whichever cut relies on them.
- **Lean core switch (maintainer, 2026-11-03).** With WS16 open, the two
  holistic reviews read the integrated path including the lean core, before
  the switch. The product subtraction cut becomes the atomic switch cut: it
  moves the lean core into `R/`, deletes the current fold and FIFO kernel
  with no shim, and removes the temporary AGENTS.md note, with the test
  suite frozen. Its gate is the synthesis's Section 5: full public parity
  against the pinned reference, the proof families, the witnesses while
  both cores exist, parent and worker memory, and the private Sharadar
  reference. Structural tests that only detect old helper shapes may be
  remapped individually under synthesis Q3, each approved by the
  maintainer. The test cut follows as below.
  **Closed by Cut 28** (workstreams 48 and 49, LDG-3284 to LDG-3293): the
  switch, its gate and the obligations are recorded in
  [interface Section 19.16](lean_core_interface.md#1916-the-switch-cut-28).
  The test cut is next.
- **Switch obligations from lean-owned replacements (maintainer,
  2026-11-14; Cut 18 `amendment_lean_owned`; corrected after workstream 36's
  close review round 1).** Before the switch, the lean core owns fast paths
  for fold-only package functions it called on the pin: the strategy-target
  check at the lean strategy boundary, the sizing-evidence check, the risk
  plan with its post-risk and short-exposure checks, the cost-resolver call,
  and the state patch path. The package functions they replaced stay: each
  is the fallback for every input outside the fast path and for every
  refusal and error, and the differential oracle with debug on
  (`lean_core_interface.md` Section 19.10 lists each with its fallback
  calls). Cut 18 deletes and merges none of them. The intended post-switch
  architecture is one authoritative implementation per semantic rule, with
  optimised common paths and complete fallback behaviour. Before the
  switch:
  1. a deletion-readiness audit classifies every fallback dependency in
     Section 19.10, refusal and error paths included, not only successful
     execution, as one of: retain as an independent semantic owner; merge
     fast path and fallback into one implementation; replace with a
     lean-owned implementation after full parity proof; or delete because
     it is genuinely obsolete. Done: the
     [deletion-readiness seed v2](../rfc/rfc_lean_core_deletion_readiness_v0_2_3_seed_v2.md),
     accepted 2026-11-15, classifies them and binds the switch cut;
  2. the switch cut applies that classification; no function is deleted
     while a fallback, a refusal path or another caller still needs it
     (`ledgr_validate_strategy_targets()` also serves
     `ledgr_signal_strategy()` and the strategy contracts);
  3. a rule implemented twice without a classification in the audit is a
     switch blocker;
  4. (maintainer, 2026-11-15) the recorded pin outcomes that replace the
     in-loop oracle after the switch (deletion-readiness Q1) cover the
     lean fold core synthesis Section 5 parity families, not only the
     Cut 18 witness cases. They are recorded from the live pin while both
     cores exist;
  5. (maintainer, 2026-11-15) the setup refusal of an unresolved risk
     parameter (deletion-readiness Q3) is shown through `ledgr_run()` and
     `ledgr_sweep()`, one case each, plus one case where another input is
     also invalid, to fix the refusal precedence. It is recorded as a
     deliberate difference from the pin;
  6. (maintainer, 2026-11-16) the body of the lean envelope compiled at
     package install (Cut 20, Section 19.12);
  7. (maintainer, 2026-11-16) the store-write levers the drill found behind
     the pin's interfaces (`results/store_drill_cut20`; "Order after Cut
     20", item a): the diagnostic summary computed from the fold's own
     records and handed to the handler, in place of
     `ledgr_diagnostic_summary_from_store()`'s read-back, which stays as the
     test oracle (identical row and hash, sums in diagnostic sequence
     order); the append path (per-call metadata queries in duckdb's
     `dbAppendTable()`, the batch bound of the D3 synthesis); and the
     package R work in fill events and accounting rows. The parked
     stored-format RFC question (implicit-table indexes, compact hold
     encoding) is decided before or with this item. Moved out of the
     switch by the Cut 27 amendment below.

  Order (unchanged, revision 14, reconfirmed 2026-11-15): slices 3-5 port
  the remaining features against the live pin; then the full public parity
  gate; then the switch. Duplication between the lean fast paths and their
  package fallbacks stays until the switch, as the differential oracle.
- **Amendment (maintainer, 2026-11-27, Cut 27 decision 10 and
  amendment_fee_split).**
  - **A0 retires as an anchor.** The parity gate runs A0's eight workloads
    live against the pin. Cut 27's recorded pin outcomes (decision 7,
    LDG-3282: `dev/lean_core/parity/evidence/ldg3282`, records under
    `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f`) replace its records.
    The test cut's external anchors become those outcomes and the v0.2.2
    real-data reference. A0's retirement replaces its anchor role only, not
    unrelated negative proofs.
  - **Obligation 7 leaves the switch.** The store-write levers, with the
    parked stored-format question, move to their own cut after the switch,
    with their RFC.
  - **The compiled FIFO stays inert until WS14 (unchanged).** Its R
    wrappers and `spot_fifo.cpp` remain, and only the selector's two
    admission checks run (LR-25).
  - **The private Sharadar reference** runs at Cut 28's gate, by the
    maintainer.
  - **The deferred resource gates are not claimed by Cut 27.** WS9b's
    integrated parent, worker and resource evidence, the first
    checkpoint's residuals, and the D3 capacity, terminal, finalization and
    reader peaks are taken on the final switch candidate and the new pin
    before deletion is accepted (Cut 28). The earlier single-cell memory
    waiver is not generalized.
  - **One fee split (Cut 28).** The stored-run fills reader
    (`R/accounting-replay.R`) calls `ledgr_fill_leg_fees()`, the one
    implementation of the split rule that the fold uses. A witness compares
    a run's fold leg fees with its stored fills reader exactly. The
    LDG-3279 probe found that 34% of two-leg fills differ in the last bit,
    and 13 of 222 pure closes split differently. Stored readers' leg fees
    may change in the last bit; that is Cut 28's identity and release
    impact.
- **Amendment (maintainer, 2026-11-28, after the two holistic reviews and
  the inventory row review).** The reviews are in the packet:
  `holistic_review_codex.md` (A), `holistic_review_claude.md` (B), and
  `inventory_row_review.md` with re-reviews 1 and 2 (closed
  PASS_AFTER_PATCHES at `5dd9e3ae`).
  - **Decided.** Rules-ledger entry LR-29 is approved. Deletion-readiness
    [addendum 1](../rfc/rfc_lean_core_deletion_readiness_v0_2_3_addendum.md)
    is accepted: it classifies the eight rules implemented twice that the
    reviews found, so switch obligation 3 is met for them. Inventory row
    R135 takes option (a): D25 scans the whole fold kernel.
  - **The lot kernels merge in Cut 28** (addendum Section 3, option (b)).
    fifo.R's kernel becomes the package kernel under the package names.
    Opening import, replay and terminal dispositions move onto it, and the
    old body goes. That keeps contract-execution-fold-carrier's "one typed
    lot implementation" and rule 6 at every cut. The FIFO parity check is
    extended to the opening-import and terminal-disposition streams.
  - **Into Cut 28**, besides the addendum's eight classifications:
    - LR-29's debug-only kind check in lean P3, with
      `ledgr_fold_plan_event_kinds()` moved out of R/fold-engine.R;
    - the hydration helpers in the feature-engine fingerprint (A H1);
    - the deletion list redone, with debug comparators and the old P3 seat
      counted (B H2);
    - the runner's second preparation path deleted (A H4, B H7);
    - the bar-packet arm and read counter of the fold history service
      (A H5);
    - the dead execution-spec fields (A H6, B H6);
    - the duplicated risk-plan and spec validation (A H8);
    - the quadratic rejection buffer (A H9, B H4);
    - the terminal indexes, prepared once (A H10);
    - the diagnostic-writer buffers (B H5);
    - the stage headers, recording writes made through helper closures
      (B H12).
  - **A product cleanup cut after the test rebuild cut (revision 21),
    before the WS14 checkpoint.** It runs on the rebuilt suite. The
    package-side items not tied to the switch:
    - the feature payload round trip (A H2);
    - the dead context accessors (A H3);
    - the membership guard's pairwise work (A H11);
    - the walk-forward score frames (A H12);
    - the second carry replay (A H13);
    - the per-row timestamp formatting (A H14);
    - the output handler's second append boundary and dead methods (B H8);
    - finalisation's re-reading and re-validation (B H9);
    - the shadowed names and design-history vocabulary (B H11, H13, H14).

    WS57 follows the subtraction cut's rules below: no behavior, test,
    fixture or oracle changes. Record removed lines and identity impact
    under rule 5. WS58 is the only exception: it may fix the defects named
    in Cut 31 and re-enable or add the focused tests that detect them. The
    row-local schedule-evidence flag and the saved scoring-range format
    change are the only planned contract changes; follow their named
    decisions. Do not weaken existing oracles or alter unrelated behavior
    or tests. New findings go to their owners. WS59 finishes the named
    handoffs and verifies the cut; WS14 measures the cleaned product after
    the governance cut.
  - **Test cost and the CRAN option (maintainer, 2026-12-06).** The rebuilt
    suite takes about 15 minutes with debug off, spread flat (median test
    1.03 s; the slowest 20 tests are 21 %; Cut 30 record
    dev/test_cut/evidence/ldg3311/timing/). Scheduled after the test rebuild
    cut: first measure where the per-test time goes (snapshot and store
    setup, in-memory against on-disk stores, shared small builders), then
    decide. All options stay open until the measurement is in: a CRAN subset
    (a rule change), cheaper setup, a few skip_on_cran() lines for genuinely
    heavy workloads with their reasons, or a combination. No option is
    pre-selected; the measurement and the choice come back to the maintainer
    before any change. With it, CI wall time: the full tier takes about 55
    minutes because the Linux release job runs the whole suite twice (R CMD
    check, then coverage under covr); moving coverage into its own parallel
    job should bring the run near the Windows job's ~35 minutes with nothing
    dropped (maintainer, 2026-12-06).
- **Old-code citations (maintainer, 2026-11-04).** Before the switch cut
  deletes the current fold, it tags the last commit with the old core as
  `pre-lean-core` and adds one sentence to `inst/design/README.md`: code
  citations in RFCs, packets and reviews dated before the switch refer to
  that tag. Historical artifacts stay where they are; nothing is archived.
  Living indexes such as `decisions.md` are repointed in the switch cut.
  The design manual (`inst/design/manual/`) is not repointed; it is
  rewritten against the new core after the switch, as its own
  documentation workstream.
- **Subtraction cut.** One cut implements the accepted deletions. It adds
  no behavior and changes no registered test, fixture or oracle. Its
  evidence is the removed line count, the rule-17 baseline after the cut
  (empty, or each remaining entry with an accepted reason) and its identity
  impact under rule 5. A finding that needs a behavior or contract change is
  routed to its owner, not done here.
  The switch's frozen-test rule permits only individually approved mechanical
  remaps and the semantic test dispositions explicitly authorized by pulse
  plumbing Sections 4 and 7, with unchanged fixtures and retained witness
  strength. Its enumerated behavior/identity/contract changes are an explicit
  exception to the subtraction cut's no-behavior rule. Historical test and
  evidence records are not rewritten.
- **Historical test-suite review input (maintainer, 2026-11-02).** The
  claims-based deletion rule below was superseded by revision 21. At the time,
  2026-11-02 it held 221 test files and 81,023 test lines against 65,287
  product lines, about 1,300 blocks and 10,500 expectations, and the
  ordinary fast lane ran about 211 s against its 112 s bound. Every ticket
  and review round added blocks and witnesses; none removed any. The same
  two reviewers also read the suite, organized by contract through the
  claims registry rather than by the workstream that added each block. A
  block is kept when it detects a registered claim or a registered mutation
  that no other kept block detects; otherwise it is a deletion candidate.
  The reviewers look in particular at tests of the build process rather
  than the product (for example the governance-report and ticket-evidence
  tests), tests that read or parse source text where a rule-17 detector or
  an executed vignette already covers the drift, documentation text checks
  that executed articles already gate, and files named after a workstream
  or version rather than a contract.
- **A0 no longer runs cleanly (finding, 2026-11-02).** The A0 output-freeze
  harness (`dev/bench/v0_2_3_output_freeze/`), one of the external anchors
  below, has been stale since Cut 7. Its `run_db_live` path calls the
  removed `ledgr_backtest()`. The `avail_incomplete` and `failures` fixtures
  call `ledgr_experiment()` without the now-required `opening`. The
  `dense_risk_features` strategy reads the retired `ctx$feature`, and
  `dense_dividend_state` returns an undeclared state field, so every run and
  sweep candidate of those two fails at its first pulse instead of the
  recorded DONE. Found by the withdrawn cut 8 runtime prototype. A0 is
  repaired, or explicitly retired as an anchor, before the test cut relies
  on it; the repair is a small chore cut of its own and re-records A0 only
  where an accepted change explains the difference.
- **Fold-core tests are rebuilt, not pruned (maintainer, 2026-11-02; superseded by revision 21, the plain-test-suite synthesis; historical for Cut 29).** The
  tests of the fold core (entry, preparation, the E/P1-P5 stages, the
  carrier, accounting replay, publication and finalisation) are written
  again from the contracts; the rest of the suite is pruned as above. The
  new fold-core suite has three layers: reference runs on a small set of
  fixtures compared byte for byte with recorded results (the v0.2.2
  real-data reference, A0 and the dense oracle stay the external anchors;
  since the Cut 27 amendment above, Cut 27's recorded pin outcomes take A0's
  place);
  invariants checked on every such run (cash conservation, positions equal
  to their lots, fee reconciliation, and no lookahead: perturbing later bars
  changes no earlier decision); and one negative witness per registered
  claim, named for its contract. The first test file and the shared fixture
  helpers are written deliberately, by the maintainer or under a tight
  brief, before agents extend them, because later tests copy the first ones.
- **Self-documenting (maintainer, 2026-11-02; superseded by revision 21, the plain-test-suite synthesis; historical for Cut 29).** A reader, human or agent,
  can tell from the suite alone what each test checks and why. One file per
  contract topic, named after it. Each block's title states the claim as a
  sentence, and the block declares its metadata in code at its head: claim
  ID, contract address, oracle kind (reference, invariant or negative
  witness), the mutants it is expected to detect and, where it guards a
  past defect, one line on that defect. Fixtures are few, named for what
  they contain and described where they are built. Test names and files
  carry no ticket, workstream or version IDs; history stays in git. A
  failing assertion says which contract rule broke. The in-file metadata is
  the single source: the contract-to-test-to-mutant index is generated from
  it and checked for drift, and it replaces the hand-maintained claims
  registry for the fold core rather than adding a second record. The pruned
  remainder of the suite adopts the same form wherever the test cut merges
  or rewrites a file.
- **Proof before retirement (superseded by revision 21, the plain-test-suite synthesis; historical for Cut 29).** A recorded mutant set covers the fold core:
  the registered mutations plus a generated batch (for example off-by-one
  positions, a dropped fee, a flipped comparison, a missed carry). The old
  suite's detected set is recorded first. The rebuilt suite must detect
  every mutant the old one detects, or carry an accepted reason for each
  miss (such as an equivalent mutant). Only then are the old fold-core files
  retired and the claims registry remapped to the new blocks; that record is
  the stated reason AGENTS.md requires for the test change.
- **Order (historical for Cut 29; revision 21 sets the order after it).** The product subtraction cut runs with the test suite frozen,
  so the old tests are the safety net for the deletions. The test cut
  follows with the product frozen: the fold-core rebuild with its mutant
  proof, and the subtraction of the rest, where each removed or merged
  block carries its stated reason in the ticket evidence. Both cuts precede
  the WS14 checkpoint, and so does the product cleanup cut, which since
  revision 21 follows the test rebuild cut (amendment of 2026-11-28, "Lean
  core switch" above). The test cut's evidence is the mutant record, the
  removed and added block and line counts, every registered claim still
  detected and the fast-lane time against its bound.
- **Test rules in governance (maintainer, 2026-11-30; amended by
  revision 21).** The old suite grew without design: agents add a test per
  ticket because their workflow says so (AGENTS.md "Ticket Workflow" step
  2: "Add or update tests for the acceptance criteria"), each written from
  inside that ticket. Revision 21 moves the rules themselves into the
  [plain-test-suite synthesis](../rfc/README.md#test-suite-plain), which the
  test rebuild cut applies from its first file. The governance cut, after the
  product cleanup cut, codifies them where later work reads them:
  AGENTS.md (an agent rule replacing step 2: add a test only for a contract
  rule or a found defect, and first extend the existing test of that
  topic) and `rfc_cycle.md` where it describes ticket
  evidence; `tests/README.md` is rewritten by the test rebuild cut. Enforcement is ordinary review; no checker polices tests, no
  claims view, no budgets in a gate file. The chore changes no product code.
- **Test lanes (maintainer, 2026-12-02; withdrawn 2026-12-03, revision
  21).** The test-lanes synthesis is withdrawn: it added lanes, ceilings and
  control-plane checks. Test times are recorded, never gated; the CRAN check
  time is checked before a CRAN submission. Its routing to the governance
  cut lapses, and so does its M1.
- **Test rebuild cut (maintainer, 2026-12-03; revision 21).** It replaces
  revision 20's keep-list cut. Cut 29 closed with 72,365 maintained test
  lines against 66,290 in `R/`, about 23,700 of them machinery around the
  tests (helpers, the claims registry and index, the control plane,
  recorders, runners). Pruning stalled because each removal had to pass that
  machinery, and every CI failure at Cut 29's close came from it. The
  [plain-test-suite RFC](../rfc/README.md#test-suite-plain) settles the
  design; its accepted synthesis binds the cut.
  - **Start from scratch.** The old suite moves out of `tests/` (a git tag
    plus `dev/old-tests/`, outside the package and CI) as a read-only
    reference, never edited or copied. `tests/testthat/` starts empty under
    the synthesis's rules, written before any test. Agents copy what is in
    the repository; old tests left in place would stay templates.
  - **Each topic from its contract.** A topic file is written from its
    contract section plus a short list mined deliberately from the old suite
    (named defects, ticket-sourced cases, public defaults and shapes),
    recorded in ordinary cut evidence.
  - **Data moves, machinery does not.** The pin fixtures move over as data;
    contracted byte formats keep literal oracles. The claims registry, its
    IDs, view and index, the profiles, the control plane, the time gates and
    gate tools, and the fold probe go with the old suite. No new organising
    concept (registry, ID scheme, lane, gate).
  - **Pilot first.** Config construction, fold accounting and canonical
    JSON. The maintainer reads them and decides: continue, adjust or stop.
    Size is measured by the pilot, not set in advance.
  - **Acceptance,** as the synthesis states it: one run of the registered
    faults on the new suite under run 2's conditions; every contract rule
    group read once, gaps recorded in plain evidence; R CMD check and CI
    green on Linux, Windows and the R floor, with debug parity; then the old
    suite is deleted.
  - **Order.** Cut 29 (closed), then this cut, then the product cleanup cut
    on the new suite, then the governance cut, then WS14. The old suite's
    tests of internals read what the cleanup removes and would block it; the
    rebuilt suite used the one full campaign in Cut 30. The former
    post-cleanup re-anchoring instruction was superseded by the
    [2026-12-04 amendment](../rfc/rfc_test_suite_plain_v0_2_x_synthesis.md#amendment-maintainer-2026-12-04-one-full-fault-campaign):
    campaign tooling is retired, and later reviewers plant targeted
    faults in scratch copies as needed.
  - Revision 20's keep-list plan, its confirmation run and its lane
    ceilings are superseded. Its run-2 readings stay in the history at
    02c8bffe.

### WS14. Performance convergence checkpoint

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

**Closed with Cut 41.** [Revision 32](#revision-32) assigns final ledgr
measurements to WS3 and WS9. Keep the shared timing harness and separate
cold setup, warm no-fill pulse cost, strategy work, book construction and
teardown, feature preparation, candidate dispatch, fill cost, publication
and reads. Report ephemeral and durable costs separately. Attribute the
difference with internal clocks. Keep a single fold for runs, sweeps and
walk-forward. The rest of this section records the completed passes and
their design inputs.

Keep two separate workload records: Sharadar point-in-time workloads and
dense fixed-basket workloads on the same core. Profile cold and warm runs,
and record wall time, stage costs and peak memory (including workers where
applicable). Include a Sharadar sweep and dense shapes that distinguish
many pulses, wide payloads and high fill volume. Do not pool ratios across
the two families or use a win on one as evidence for the other.

The provisional stretch objectives are 100-200 microseconds per ordinary
no-fill pulse, at most 10 microseconds of marginal work per fill, an ephemeral
array-friendly lane within about 3x PMwR, and a durable lane within about 2x
its matched ephemeral lane. These are design objectives, not claims or gates,
until the post-consolidation record fixes the exact workload boundaries and
noise protocol at the cut.

WS14 preparation owns reconciling the superseded fast-profile test-gate
instructions in the [benchmark manual](../manual/benchmark_methodology.qmd)
before using it. Existing product timing protocols are separate and unchanged.

**First bounded pass (maintainer, 2026-12-06; reconciled 2026-12-07).**
[Cut 33](tickets.yml), accepted 2026-12-07 and closed 2026-12-08, completed
these two items in order. Rule 5 is now the sole rule in the v0.2.3
release branch. Both warm Sharadar diagnostics and the admitted timing
misses are preserved in the
[final reprofile](../../../dev/bench/v0_2_3_cut33_snapshot/evidence/final-reprofile.md).

1. LDG-3328 implements the [accepted snapshot hash rule-5 amendment](../rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md).
   DuckDB hashes bounded binary bar and ordinary fact blocks; R keeps the
   instrument and counted quarantine sections and the proof. Never set
   DuckDB threads for this work; use the instance reached by the existing
   opener or caller connection, including the run-store instance in split
   mode. The runtime compatibility check fails closed. Keep full-snapshot
   proof, refusals and reuse. The installed default-thread Sharadar gate
   compares to installed rule 4; any measured one-thread loss against that
   baseline returns to the maintainer. The one-buffer and R hybrid paths
   remain spike evidence, not implementations.
2. LDG-3329 removes redundant internal snapshot metadata work. Read only the fields
   the caller uses and pass checked values to the next internal step in the
  same operation. Before LDG-3329, feature preparation called
   `ledgr_snapshot_info()` twice even though it only needs the sealed status,
   hash and dates. Keep public summary counts, independent entry guards and
   refusal behavior. Measure the warm effect separately from the hash change.

The first-pass reprofile covers both families on the resulting build,
with separate output and noise records. Its
[remaining options](../../../dev/bench/v0_2_3_cut33_snapshot/evidence/final-reprofile.md#remaining-options-and-disposition)
are inputs to the maintainer's choice, not a second-pass cut. For history,
preserve causal and pre-score values and the full-history path where no
bound can be proved. For sweeps, distinguish invariant setup (for example
corporate-action clock mapping) from candidate-local holdings, entitlement
quantities and settlement state. A second bounded pass is optional: bring
the maintainer a named remaining bottleneck with a reproducible, material
wall-time or peak-memory cost on at least one
release workload, a credible fix, and a stopping criterion. Check the other
family for regressions. If the remaining opportunity is within noise or not
worth the change, record the disposition and move to release rehearsal.

**Second bounded pass (Cut 34, closed 2026-12-08).** [Cut 34](tickets.yml)
took the durable-publication item below: a durable run's ledger events are
appended once per row batch, no longer once per switch between fills and
corporate-action rows. The
[record](../../../dev/bench/v0_2_3_cut34_publication/evidence/README.md)
holds the paired result, the profile beside Cut 33's and the remaining
options. Whether another bounded pass follows is the maintainer's choice.

**Third bounded pass (Cut 35, closed 2026-12-09).** [Cut 35](tickets.yml)
took the P1 valuation item: five values that are fixed for the run, or
computed on empty sets, are no longer recomputed at every pulse. The
[record](../../../dev/bench/v0_2_3_cut35_p1_valuation/evidence/README.md)
holds the paired result, the profile beside Cut 34's and the remaining
options. Whether another bounded pass follows is the maintainer's choice.

**Fourth bounded pass (Cut 36, closed 2026-12-10).** [Cut 36](tickets.yml)
took two removals inside feature input preparation: the lifetime and
terminal fact reader builds only the plane that is read, and the
price-carry indices are built without `ifelse()`. The feature-engine
version changes. The
[record](../../../dev/bench/v0_2_3_cut36_feature_inputs/evidence/README.md)
holds the paired result, the report-only peak working set increases the
maintainer kept the change with, the profile beside the baseline's and the
remaining options. Whether another bounded pass follows is the
maintainer's choice.

**Fifth bounded pass (Cut 38, closed 2026-12-10).** LDG-3334 in
[Cut 38](tickets.yml) takes contiguous fact-interval writes and the
single-instrument terminal first-hit shortcut together, after Cut 36.
Write each clipped half-open observation
range directly instead of scanning the requested axis per visible segment;
keep the comparison path for non-contiguous, reordered or repeated requests.
Derive the sticky barrier from the first hit in the resolved terminal mask,
not from raw fact starts. Preserve cutoff, winner order, terminal and relist
semantics, exact feature values and evidence, and all refusals. Do not change
the history start or verification rules. The cut must name the feature-engine
version disposition explicitly.

On the verified schema-128 Sharadar workload, all 1,166 instruments had a
single feature calculation range and at most three segments per family.
Six paired blocks on installed `f147b19b` saved 195 ms (5.8%) in feature
preparation with direct writes and 320 ms (9.7%) with both changes; median
absolute same-build noise was 58 ms. All 24 output digests agreed. The phase
peak working-set difference was within same-build noise. Local aggregate
records and runner: ledgr-research `.scratch/sd2-ledgr-spikes/`,
`interval-follow-up.md` and `sharadar-interval-pairs/summary.csv`.

The feature-only gain projects to 3.0-3.5% against Cut 36's 9.10 s short
Sharadar run (271 ms against the unchanged control, 320 ms against base),
below Cut 36's 5% bar. The maintainer sets the Cut 38-only bar at a 2.5%
paired median saving on the short-window Sharadar run before registration.
The saving must still beat same-build noise, and the other cells keep their
no-regression gates. The projection is not an end-to-end pass.

After cut acceptance, preregister LDG-3334's paired installed-build rule.
Check exact outputs and refusals, attribute feature prep, and measure wall
and peak working set for runs and sweeps on Sharadar and dense separately.
A feature-only gain does not pass an end-to-end gate; return a miss to the
maintainer instead of assuming an exception.

**Next measurement after the Cut 38 reprofile: diagnostic publication.**
On the retained build measure the implicit-hold rectangle at
`R/fold-loop.R` (`loop_expand()`): compare scheduled wide/sparse durable
runs with a dense control, and count tested cells, emitted holds and the
time and peak working set attributable to constructing the grid. Check
whether enumerating only eligible per-pulse ranges is worth a later cut.
It must preserve pulse-major order, explicit/fill/rejection exclusions,
diagnostic coverage and stored outputs. No implementation in Cut 38; if
the attributed cost is within noise, record that and stop.

**Result (2026-12-10, measurement only).** On release `3ff5b7fb`
(installed `b9a257e8`, identical product files), three timed observations
per shape were alternated with unmodified runs; working set was sampled
separately. The scheduled Sharadar short and full runs tested 783,552 and
8,410,358 cells, with about 98% outside the eligible decision ranges, and
emitted 16,183 and 168,116 implicit holds. The unscheduled dense control
tested 75,600 cells and emitted 70,988 holds. The grid through `which()`
took 4.2, 44.5 and 0.65 ms respectively (0.05%, 0.27% and 0.04% of the
warm run), below each cell's Cut 38 A/A wall noise. The greatest sampled
working-set rises during the grid were 7.3, 32.7 and 1.1 MiB; it did not
raise the Sharadar process peaks. Diagnostic rows in stored order,
coverage, summary, completion, ledger, fills and equity were identical
for all seven observations per shape. Stop here: no grid ticket or
product change. Eliminating this scan would not eliminate the cost of
materializing and writing the real rows. Aggregate record and runner:
ledgr-research `.scratch/sd2-ledgr-spikes/grid-publication-3ff5b7fb/summary.csv`
and `run-diagnostic-grid.ps1` in its parent directory.

**Sixth bounded pass (Cut 39, closed 2026-12-11).** LDG-3335 in [Cut
39](tickets.yml) implements the accepted [held-valuation
amendment](../rfc/rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment.md).
On an eligible scheduled skip P1 hands downstream one valuation entry per
holding instead of the decision packet. The full ordered axis is still
resolved and valuation state still advances over every prepared instrument on
every pulse. The full view stays on deciding and unscheduled pulses, with a
pending corporate-action refusal, when a frozen holding has left the book, and
on the re-read after a disposition. The corporate-action plan's five column
writes go by index. No pulse is skipped and no stage moves; scheduling, stored
outputs, identity and the public API are unchanged. Registered result against
`cd056d51`: full-history Sharadar run 16.41 to 13.82 s (15.72%, 12 of 12
pairs), short-window run 3.57%, short-window sweep 8.86%, dense clocks within
noise. Peak working set rose 117.4 and 70.6 MiB on the two runs; the checker
returned that and the maintainer kept the change. Evidence:
[README](../../../dev/bench/v0_2_3_cut39_quiet_pulses/evidence/README.md).

**Next measurement after Cut 39: the per-pulse loop on dense shapes
(maintainer, 2026-12-11; not ticketed).** The dense many-pulse shapes are
there to make intraday use plausible and to check that the engine itself
is efficient; they are not only peer-benchmark cells. On the build Cut 39
leaves, take one profile per shape of the 10 x 7,200 and 20 x 23,400
crossover runs and of the registered dense cells. Attribute the pulse loop
to the order planner, the declared-state update, the context build and
call wrapper, the stage hand-offs, the lot kernel and the strategy call,
and report the loop alone per pulse beside the fold. Read it beside the
November attribution in `dev/spikes/r_floor/stage2b/README.md` (lean loop
286 and 611 us per pulse; the hashed frame of Cut 20 took 40 to 56 off).
That record's reference figures, 108 and 345 us, are descriptive and not
an attainable floor: its reference omits some guarantees (cut review 18).
Nothing has measured the loop alone since the switch. Measurement only,
with no product change. A named item with a material, reproducible cost
returns to the maintainer as a candidate for one more bounded pass; a cost
spread across the stage hand-offs is routed to the sweep-architecture RFC,
which reshapes the same code.

**Result (2026-12-11, measurement only).** Scratch profiles of the Cut 39
candidate `6e516740`, repeated full runs with distinct run identifiers. They
are sample decompositions, not gate records, and the registered dense cells
were not profiled separately. On 10 x 7,200 a run takes 3.14 s and the five
stages 266 us per pulse: P2 111.5 (strategy call 61.8, context 29.9), P4 69.2
(lot kernel 41.1), P3 49.7 (planner 38.4), P5 28.1 (state update 10.3);
publication adds 45.7 per pulse. On 20 x 23,400 a run takes 10.53 s and the
stages 317 us per pulse. Outside the stages, formatting pulse names takes 0.16
and 0.53 s (about 5% of each run; they are formatted five times per run), the
diagnostic summary read back from the store 0.18 and 0.28 s, and the store
append 0.13 s on the smaller shape. No single stage item dominates: the stage
cost is spread over many small calls and hand-offs and is routed to the
sweep-architecture RFC as stated above. The named items outside the stages
returned to the maintainer with those of the full-history Sharadar profile
(the dividend rows' frame construction at about 0.45 s, settlement on pulses
that posted nothing, per-pulse class conversion of mark source times). The
maintainer directed one more bounded pass on 2026-12-11; it is not yet cut.
Whether the diagnostic re-check at publication may run in debug only is an
open maintainer question.

**Seventh bounded pass (Cut 40, closed 2026-12-11).** LDG-3336 in [Cut
40](tickets.yml) removes four pieces of repeated or discarded per-pulse work
and adds no kernel, cache or stage. The envelope and the fold reader read
pulse columns by the names the calendar already formatted; corporate-action
cash rows are framed directly when every column is plain, and go through
`as.data.frame()` otherwise; P1 installs the settled state only after a post
that wrote events; mark source times are built from numbers and classed once.
Two checks run in debug only. Stored outputs, identity, contract text and the
public API are unchanged. Registered result against `3e570a11`: full-history
Sharadar run 14.04 to 13.09 s (7.09%, 12 of 12 pairs), short-window sweep
3.21%, short-window run 1.14%, dense sweep 2.03%, dense run within noise. Peak
working set rose 23.9 MiB on the short-window sweep; the checker returned that
and the maintainer kept the change. The full-history run's peak fell 137.4
MiB. The windows ran twice by the maintainer's decision, and the record's
comparison window shared the host, which the evidence discloses. Evidence:
[README](../../../dev/bench/v0_2_3_cut40_removals/evidence/README.md).

**Next measurement after Cut 40: a reading pass of the fold core (maintainer,
2026-12-11; not ticketed).** The core unification leaves one fold to read, and
the wins a profile can point at are largely taken. The aim is the leanest fold
the guarantees allow. Read the fold core and its direct helpers function by
function and list everything computed per pulse that the pulse's result does
not need: values nobody reads, work done more than once, checks that repeat an
earlier check, and names or classes carried only for convenience. There is no
size floor: small items are listed too. Contracted refusals, stored outputs
and the debug checks stay. For the paths the profiled workloads do not
exercise, take one profile each of a sweep and of an unscheduled real-data
run. Claude and Codex split the files and cross-check each other's lists. Each
item carries a measured size (profile samples or allocation counts), its kind
(plain deletion, skip when not needed, or second path beside an existing one)
and the net production lines it adds or removes. Deletions are preferred, a
skip needs a clear saving, and a second path is the exception that needs a
real number behind it. Measurement only, with no product change. The
maintainer's four conditions bind it: (1) the reading is time-boxed to about a
day across both agents, then the list returns to the maintainer; (2) the list
is sorted into plain removals, items the sweep-architecture RFC should decide
(anything about the shape of what stages hand each other) and items that need
a contract change; (3) only the plain removals become a cut, as one batch,
with its keep rule set by the maintainer after the list (small items cannot
each pass a 5% gate); (4) it is the last WS14 pass, whatever the list shows.

**Eighth and last bounded pass (Cut 41, closed 2026-12-13).** The reading
pass returned 36 plain removals; LDG-3337 in [Cut 41](tickets.yml) kept 31
of them as one batch under the maintainer's keep rule ("Faster beyond
noise") with a sixth cell, the full-history Sharadar run with no schedule.
The batch removes unread context lookups and counters, the provider's
cursor scan when no boundary is passed, repeated conversions and lookups in
the provider's views, and writes the scalar cash comparison out; four debug
comparisons guard the rewrites. Stored outputs, identity, contract text and
the public API are unchanged. Registered result of B `0b2525b1` against C
`131f0c71` under successor protocol `cut41-reading-removals-2`: unscheduled
full-history run 32.99 to 31.62 s (4.07%, 12 of 12 pairs), scheduled
full-history run 2.72%, short-window sweep 1.34%, dense sweep 4.20%,
short-window run and dense run within noise. Peak working set rose 163.3
and 36.6 MiB on the two scheduled Sharadar runs; the checker returned that
and the maintainer kept the batch. Five gate windows under the first
protocol were lost to the DuckDB storage fault before Cut 42's stopgap. The
close review's first finding was overruled by the maintainer (the
provider's views are an internal hand-off) and its second, a debug
comparison, was applied after the timing; the maintainer kept the timing
record. Evidence:
[README](../../../dev/bench/v0_2_3_cut41_reading_removals/evidence/README.md).
WS14 ends with this cut. The list's section 2 is input to the
sweep-architecture RFC and its section 3 needs a contract or amendment
change. See the [remaining order](#remaining-order) for subsequent work.

**DuckDB follow-ups for the reprofile (2026-12-07; not ticketed).** Keep
the first pass above unchanged. Use separate Sharadar and dense records;
do not infer a warm or dense improvement from the full-window Sharadar probe.

- **Durable publication first if it still dominates.** The long Sharadar
  profile attributed about 6.45 s to append/commit, which is not a measured
  saving. The writer already batches appends. Time each table's append,
  diagnostic validation and summary, and commit/checkpoint separately before
  choosing a change. Preserve transaction boundaries, fail-closed checks,
  result ordering and exact durable outputs.
- **Seal metadata only.** Replace the full fact-table fetch for the family
  and counted-quarantine counts with two SQL scalars. A three-pair Sharadar
  probe measured 884 ms versus 4.7 ms for this step, with equal counts.
  Preserve metadata defaults, the derived off-session exclusion and all
  admission/refusal behavior. Measure the effect on seal or rebuild wall
  and peak memory; it is not a run or sweep saving. Test counted and
  excluded quarantine separately: both probe arms had zero counted rows.
- **Bar hydration ordering.** Evaluate dropping the SQL sort where
  `ledgr_hydrate()` writes by mapped instrument and session index. Removing
  only that sort measured 2.52 s versus 2.32 s in the same three-pair probe;
  all six hydration matrices were exact. Recheck dense and bounded windows,
  and prove insertion-order independence and unchanged duplicate handling
  before cutting. Do not remove sorting from other readers by analogy.
- **Lower priority: snapshot ingest.** Benchmark the existing registered
  frame -> temporary Parquet -> DuckDB path against direct typed ingest only
  if rebuild profiling makes it material. Keep identical sealed roots and
  refusals; no staging rewrite without a measured wall or peak-memory win.

Probe inputs: installed `71d2684c`, DuckDB 2.0.1 (16 observed threads),
5,481,906 Sharadar bars, read-only on the verified store. Aggregate clocks
and hashes are in ledgr-research `.scratch/ws14-rule5-route/scan.csv`;
the publication attribution is in
`.scratch/ws14-profile-71d2684c/sharadar/sharadar_long_stages.csv`.

Either pass may introduce a compiled kernel only when the profile shows
ordinary R representation and allocation work is no longer the dominant
cost. Compiled-by-default execution or a change to the verification trust
boundary or execution semantics requires a focused Type 2 decision before
implementation. The R implementation remains the executable oracle. Neither
pass may create a second execution path, relax point-in-time or accounting
rules, or weaken evidence and reproducibility.

WS3 reruns the affected ledgr measurements after product changes. Record
the final targets, results and explicitly accepted costs at certification.
The historical PMwR comparison remains with the separate peer study.
[Revision 35](#revision-35) (2026-12-21) places that study in
`blechturm/ledgr-bench`; its v0.3.0 PMwR slice reports to WS3.

**Sharadar stage profile (2026-11-29).** Use the Cut 28 H1 profile
(ledgr-research commit 8d65a09,
`experiments/v0_2_2-reference/data/h1_cut28/profile.csv`) to pick measurements
for the final checkpoint. One profiled monthly momentum run on the switched
core took 43.1 s end to end. Three costs account for about 26 s:

- Cold snapshot open and verification, 10.4 s. Separate DuckDB ordering and
  retrieval from encoding and hashing. Compare a fresh process with repeats on
  the same open snapshot to measure proof reuse. If a part-wise approach would
  change the guarantee of a verified open, route it through a focused design
  decision before implementation.
- P1 valuation and settlement, 9.1 s in the single run and 9.84 s of the
  slower worker's 14.53 s task in the corrected sweep profile
  (ledgr-research commit 2905c4a,
  `experiments/v0_2_2-reference/data/h1_cut28/profile_workers.csv`). Profile
  mark preparation, corporate actions and strategy-view construction
  separately. Measure these R changes against the same workload:
  - Prepare the plan's disposition eligibility once and consult the due-pulse
    index before entering disposition posting. The current per-pulse
    `any(disposition_eligible)` scans a fixed vector. On the 57,593-row
    Sharadar cash-dividend plan over 7,213 sessions, an all-false vector
    costs about 415 million flag inspections per worker.
  - Skip settlement installation when the plan returns the unchanged book.
    On cash-only postings, update cash and the event sequence directly.
    Preserve clock refusals, posting order and position-change records.
  - Build the full named strategy view only when a decision is due. Use
    prepared mark columns for valuation and scheduled-skip evidence.
  - Carry integer instrument positions and mark/restriction codes through
    P1 so provider and valuation outputs need one representation. Measure
    summing held positions directly in the existing run-axis order.
  Check exact marks, ledger, equity, stop conditions and diagnostic records
  on the single run and sweep. Consider a narrow compiled mark kernel if
  mark computation still dominates after these R changes.
- Feature and history preparation, about 6.5 s (4.17 s feature calculation and
  evidence, 2.35 s bar/history substrate). Attribute gap treatment, evidence
  construction and causality checks. Compare warm sweeps with and without
  reusing the output of `ledgr_precompute_features()`.

Recheck the attribution on a real-data minimum-variance run and include it
in the existing cold, warm and sweep comparisons before choosing work for
the first bounded pass.

[Revision 32](#revision-32) supersedes the earlier direction to publish
the peer benchmark on blechturm.com with the release announcement. Keep
the methodology, comparability and reproducibility requirements for the
separate study. [Revision 44](#revision-44) also separates the essays
from WS12 completion.

- **Amendment (maintainer, 2026-11-02, ID matching):** no per-pulse ID
  matching inside the fold. Internal reads use integer positions prepared once
  per run or candidate (the run axis and `context_pos`); `match()`,
  name-indexed `x[ids]`, `setNames()`, `setdiff()` and `unique()` on
  instrument IDs do not run per pulse. The one unavoidable boundary, the
  strategy's named target vector, first checks
  `identical(names(targets), axis_ids)` and skips matching when it holds;
  otherwise it matches once with `collapse::fmatch()`. Evidence: a local probe
  (500 IDs, collapse 2.1.8, 2026-11-02) measured per call base `match()` 8.5,
  `fmatch()` 2.5, name-indexed `x[ids]` 11.0 and a prepared integer read 3.0
  microseconds. The shape audit (`dev/spikes/shape-audit/`, P1, P9, P11, P12)
  counts about 25 name-indexed lookups per pulse, roughly 0.3-0.5 ms or a
  tenth of the post-WS4b no-fill loop. At the stretch target, 25 `fmatch()`
  calls alone would use a third to half of the pulse budget, so the rule is
  removal, with `fmatch()` only at the boundary.
- **Amendment (maintainer, 2026-11-03, quiet pulses and R options):** on most
  pulses of an ordinary strategy nothing changes: targets equal holdings and
  nothing fills. Today such a pulse still runs planning, applying, commit and
  per-pulse valuation. The checkpoint considers, alongside the options
  above:
  - exact quiet-pulse skipping: a pulse with unchanged targets, no fill and
    no event does no planning, apply or commit work beyond what its
    evidence requires;
  - valuation over a stretch without fills as one product of held
    quantities and the prepared price matrix, instead of per-pulse
    bookkeeping;
  - computing once per run what a fixed basket without status or lifetime
    facts would otherwise recompute every pulse (membership, availability
    views, masks);
  - a declared path-independent strategy form whose signals are computed
    over the whole run, which changes the strategy contract and needs its
    own RFC.

  The maintainer parked the first two on 2026-11-02 until the waste is gone;
  they are raised here, at the checkpoint, not in earlier cuts. Each option
  is evaluated by a bounded spike under `spike_protocol.md`, measure first:
  the first probe counts quiet pulses on the peer workloads and what each
  costs. The R implementation stays the oracle, and a compiled stage is
  considered only for a stage that still dominates after these R options.
- **Lean-core cap (maintainer, 2026-11-03): none.** v0.2.3 ships with the
  WS16 lean core however long it takes ("correct and fast" over an earlier
  release). The quality escalations stay: failing the memory or kernel
  prerequisite, or a third correction round on any workstream, stops that
  work for maintainer disposition. The re-estimate after the first memory
  and kernel checkpoint is a progress report, not a gate. With the lean
  core, the objectives above are aspirations measured on the switched core
  (lean-fold-core synthesis Section 7).
- **Amendment (maintainer, 2026-11-03, FIFO kernel and dependencies):** the
  R-floor and lean-FIFO spikes (`dev/spikes/r_floor/`,
  `dev/spikes/lean_fifo/`) show the one FIFO lot kernel is the largest cost
  of a lean fold on trading workloads. Book copies cost nothing measurable,
  so copy-on-modify stays; per-call validation, the dust helper and generic
  arithmetic are the cost. Decisions:
  - the lean core takes a lean R implementation of the same kernel,
    bit-identical to today's (2.2 to 2.5 times faster in the spike), with
    validation once at a trusted boundary (subject to R1-R5; contracted lot
    refusals stay), and keeps the lot book in a typed
    representation inside the fold, converting only at its edges;
  - no new dependency for compiled kernels. quickr matched bit for bit and
    was 5 to 6 times faster, but adds Fortran, a young build-time tool and
    cross-compiler exactness risk; it is parked on the horizon;
  - if WS14 still finds the FIFO kernel dominant after the R options, its
    compiled form is C++ through the existing cpp11 dependency, built with
    `-ffp-contract=off`, with the lean R kernel as its oracle and the Type 2
    decision this section already requires; that same change retires the
    opt-in `spot_fifo.cpp`, so ledgr keeps one R oracle and at most one
    compiled FIFO.
  - Rebaseline floor v1 here after switch, retaining its frozen WS16 record;
    compiled FIFO follows R12 and this section's existing Type 2 gate.
- **Measured history-read cost (2026-11-03), review input.** On a real
  context from `ledgr_pulse_snapshot()`, `ledgr_history_matrix()` costs
  about 240 us for a 5-session bar window over 10 instruments and 450 us
  for the same feature window; a 252-session feature window over 500
  instruments costs 12.6 ms, against 750 us for the same bar window
  (`dev/spikes/data_layout/q7_history_read.R`). A strategy reading one
  feature window per pulse pays more for that read than the whole lean
  pulse budget. The lean core replaces this path (lean core skeleton RFC,
  history admission); until the switch, the feature-window growth is a known
  cost of the current core.

### WS17. Stored diagnostic trace redesign (maintainer, 2026-12-12)

The maintainer decided on 2026-12-12 that redesigning how a run stores its
decision trace is in scope for v0.2.3 (revision 27). The logical trace and
every public read stay as they are. What changes is the stored form. This
section routes and orders the work; it decides no design and authorizes no
implementation.

- **Why.** Measured on 2026-12-11 and 2026-12-12 at `fb4b2113` on the
  full-history Sharadar run without a schedule (7,213 pulses):
  - the run stores 3,619,427 compact trace rows in `run_diagnostic_implicit`.
    3,542,315 of them (97.9%) record an instrument that was not held and not
    wanted, 74,638 are decisions with a fill and 2,474 are kept positions;
  - building and writing those rows took about 3.7 s, and reading the trace
    back for the summary and the check before commit about 2.8 s, of a
    43.1 s profiled run (one profile; shares, not exact seconds). The
    monthly-scheduled run pays about 1.1 s of 17.6 s, nearly all of it the
    read-back;
  - the store grew by about 304 MiB per run. The table's data is about
    36 MiB of that; the rest is presumed to be its keys and index, which
    were not measured separately.
- **Related defect, not fixed by this workstream.** DuckDB 2.0.1
  intermittently produces a Roaring segment it then rejects as corrupt, for
  partly-null columns whose filled rows come in blocks. That is this table's
  layout. It reproduces without ledgr and with made-up data; DuckDB 2.0.0
  showed no failure in the same tests. Fewer stored rows reduce the exposure
  and do not remove it. The stopgap is Cut 42 (revision 28, closed 2026-12-12): ledgr turns
  that compression off on the store connections it opens. It is temporary
  and is removed when the DESCRIPTION floor for duckdb reaches a release
  that fixes the fault. The upstream report is a separate maintainer
  decision and is not scheduled here.
- **Second related defect, its own ticket (maintainer, 2026-12-13;
  revision 30): LDG-3339, reserved.** A terminal disposition takes the
  position the run shows as its quantity. After ordinary fractional trading
  that position can differ from the lots by more than the lot kernel's dust
  tolerance; the kernel then refuses the disposition with
  `ledgr_lot_state_invariant`, and a valid run aborts at a delisting.
  Witness, debug on and off: targets `c(.1, 1000.1, .1, .3, 10.1, 1000.1, .3)`
  on ten daily sessions at a price of 10 complete without a terminal fact
  and abort with one on day 9
  (`dev/spikes/diagnostic_records/rounding_bound/review_round1.md`, item 5).
  This predated WS17. The correction retains the disposition's
  [cash, quantity and realization rules](../contracts.md#contract-execution-accounting-events).
  **Placed as Cut 46 (accepted and closed 2026-12-20).** Measured
  on 85fbbd32: Cut 44's lot-derived position and whole close already fixed
  this witness (no test held it); a carried opening whose stated position
  differs from its lots' net still refused at a delisting or left a short
  lot on a sale to zero, because entry validation allowed a 1e-12 relative
  difference. Cut 46 makes that check exact at entry and holds both
  witnesses; the kernel and disposition are unchanged.
- **Route.** The open decisions of the
  [diagnostic-records amendment](../rfc/README.md#diagnostic-records): D1
  (clean holds stored as counts), D2, D4 (the summary from the fold's own
  counts), D5 (the reader rebuilds holds) and seed Section 4 (trace by
  default or on request). A revised seed is due and the maintainer names its
  review mode. The
  [Type 2 response](../rfc/rfc_diagnostic_records_v0_2_3_response.md)'s
  objections are inputs the revision answers: an exact owner for rebuilt
  positions, read-cost parity for full and point reads, an explicit
  per-pulse certificate in place of placement by the next stored row, and
  the corrected D4 count rule.
- **Design inputs from the 2026-12-12 discussion (not decisions).** Store
  zero-position clean holds as one certified count per decided pulse, since
  a zero position needs no exact position owner; keep holds of open
  positions as rows at first; consider separate storage for fills and kept
  positions so that no column is partly null; take the summary from the
  fold's counts so that publication does not read the trace back.
- **Decided, 2026-12-13 (revision 29).** The maintainer accepted the
  [diagnostic-records synthesis](../rfc/rfc_diagnostic_records_v0_2_3_synthesis.md) with
  three changes, after its Type 1 final review. It decides D1 (events,
  pulse headers and exact position anchors in place of hold rows), D4, D5,
  D8 (the validation reads the stored events and trusts the anchors) and
  the trace on by default. D2 is implemented by the lean core, D6 is
  withdrawn and D7 keeps its separate route. The Route and Design inputs
  bullets above are the record of 2026-12-12, superseded where they differ.
  WS17 owns reserved LDG-3210's diagnostic validation and decode repair.
- **Order.** The RFC work needs no cut and starts now. The implementation
  cut follows the accepted synthesis and the close of Cut 41, WS14's last
  pass, and precedes the final format/data freeze (rule 5), because it
  changes the diagnostic codec rule and the store version. Older stores
  refuse; no migration (pre-CRAN policy). It is not a WS14 pass.
- **Gate.** The synthesis sets it, in its Section 5 as changed at
  acceptance; the cut settles the rounding bound of its Section 2.3 before
  implementation tickets are accepted. It includes at least: exact logical
  trace, explanation, summary, sequence and economic parity on WS15's proof
  families, with the private Sharadar reference and the unscheduled
  full-history run; the corruption refusals kept; no strategy code run on
  read; stored rows, bytes, publication time and explanation latency
  recorded before and after.
- **Implemented by [Cut 43](tickets.yml) (workstreams 71 and 72, LDG-3340 to
  LDG-3344 and LDG-3210; closed 2026-12-17).** Diagnostic codec
  rule 2 and store schema 129: a clean hold is no longer a stored row, each
  decided pulse stores one header and each position boundary one exact
  anchor, the summary comes from the fold's own records, and one validation
  of the whole stored trace runs before commit and before every diagnostic
  read. Older stores refuse. Discharged: the rounding bound of synthesis 2.3
  (Cut 43 decision (5)); partial and interval membership, exits and
  relisting, resolved as the provider resolves them; the gate above (every
  frozen record of the 50 proof families and of the two private runs is
  equal on a first read and after reopen, the refusals are kept and
  extended, no callback runs on a read); and LDG-3210's one valid paired
  record, on which every gate of the synthesis's Section 5 passed. The
  figures, what got slower or larger, and the findings returned to the
  maintainer are in the
  [evidence record](../../../dev/bench/v0_2_3_cut43_diagnostic_records/README.md).
  Not built: keeping the prepared provider between reads. LDG-3339 and the
  DuckDB stopgap of Cut 42 are unchanged. No speed, size or memory claim is
  published from these records. Workstream 72's close review found three
  gaps in the validation after the gate window (a header's time, the summary
  before commit, one row's recording time); they are closed with witnesses,
  round 3 passed, and the maintainer kept the timing record for the
  corrected build. With the close he also had the hold-buffer sentence of
  the fold-core contract passage replaced. Cut 46 subsequently closed
  LDG-3339. See [remaining order](#remaining-order) for the freeze.

## 4. Cut strategy

[Revision 32](#revision-32) continues the same packet after Cut 46.
Follow [remaining order](#remaining-order) and the existing measure, cut,
review and acceptance process. Only accepted tickets authorize implementation.
The earlier cut structure below explains the existing numbering.

- WS1 followed A0. Cut 4 combined WS2 and C4.
- Each later workstream gets its own cut; a cut may split one when its
  evidence is independent. The accepted typed-accounting synthesis is the
  named exception: WS7 and WS8 are two reviewed workstreams in one ordered
  cut and one store rebuild. The accepted per-pulse durable records synthesis
  adds WS15 as a third reviewed workstream of that cut, sharing its store
  version; the cut writer may move WS15 into an adjacent prerequisite cut.
  Low-stakes choices are batched for the maintainer at acceptance.
- Completed Cut 11 is the named WS7 -> WS8 -> WS15 packet: workstreams 23-25
  and nine operative tickets across LDG-3200-LDG-3209, closed by the
  maintainer on 2026-11-05.
- WS4a and WS4b are separately reviewed workstreams. Their focused design
  decides whether they use adjacent cuts or one ordered packet; either way,
  WS4b cannot begin or inherit evidence until WS4a is accepted.
- RFC-track work needs no cut; its implementation does.
- The final cut is the release cut of rule 8.
- WS14a is one review round and two cuts (product subtraction with tests
  frozen, then the fold-core test rebuild and remaining test subtraction
  with product frozen), after the WS7/WS8 cut and before the WS14
  checkpoint. With WS16, the product cut is the lean core switch cut.
  Three cuts follow the test cut (Cut 29, closed 2026-12-03), in this
  order, before WS14 (revision 21): the test rebuild cut (2026-12-03), the
  product cleanup cut (2026-11-28) and the governance cut (2026-11-30,
  amended 2026-12-03).
- WS16 runs as reviewed workstreams under `dev/lean_core/`, each cut on its
  own; none changes `R/` until the switch cut.
- Cut 12 is WS16's first checkpoint: workstreams 26-28 and
  LDG-3211-LDG-3217, accepted by the maintainer on 2026-11-06.
- Cut 41 closed WS14. Cut 43 closed WS17 before the format and data
  freeze. Neither requires a further optimization cut.

## 5. Explicit non-goals

[Revision 32](#revision-32) keeps proportional scaling, partial fills,
the external benchmark project and CRAN-only work outside v0.3.0.
[Revision 35](#revision-35) admits one exception: the recorded PMwR slice
in WS3.
Shared memory and further compiled acceleration stay with later measured
needs. The release number does not bring paper or live trading forward.

[Revision 36](#revision-36) keeps shared repositories, incremental
snapshots, selective export and import, collections, a browser and
cross-vintage re-evaluation in [later direction](../ledgr_roadmap.md#later-direction).
The one-file handoff includes all research in the store.

The [2026-12-22 clarification](#pit-scheduling) places PIT fundamentals
and external regressors in [v0.3.1](../ledgr_roadmap.md#pit-inputs),
independently of CRAN. They remain outside v0.3.0, as do shorting and
leverage, orders and the OMS (after PIT fundamentals), trained model
lifecycle, derivatives and FX, compiled-default changes, public
`ledgr.crypto2` (separate packet), a cash default (demand-driven), a
decision-graph recorder, state-storage redesign without a measured case,
telemetry redesign (H7) and vectorbt or LEAN rows.

The 2026-11-27 transition-policy scenarios do not add RL algorithms, a torch
dependency, fitted-policy artifact support, interactive simulation sessions,
or an additional execution mode. These remain outside this release.

## 6. Maintainer decisions recorded in this revision

<a id="revision-69"></a>

### Revision 69, 2026-12-31

The maintainer decided the campaign's budget questions. Sources: the
[decision record](https://github.com/blechturm/ledgr/blob/plan/release-v0.3.0/dev/release/v0.3.0/maintainer_decisions_2026-12-31.md)
(thirty-second to thirty-fourth messages), the
[budget paper](https://github.com/blechturm/ledgr/blob/637519b0a/dev/audit/ws3_ws9/night/budget_2026-12-31.md)
and its [amendment texts](https://github.com/blechturm/ledgr/blob/637519b0a/dev/audit/ws3_ws9/night/budget_amendment_references.md).
No binding gate or threshold changes, and no campaign night is authorized.

<a id="revision-69-workers"></a>
**Worker phases** ([WS9b](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)).
Dedicated isolated measurements of worker start-up, staging and dispatch,
their confirmation and the associated optimization investigations move to
[Horizon](../horizon.md#h117). End-to-end worker scaling, profiles,
economic and RNG equivalence, concurrent memory, overlap, the staged-copy
measurement with its referral rule, worker guidance and the materiality
investigations stay. An unmeasured dispatch cost is unresolved, never
immaterial by default, and supports no change to dispatcher defaults. If
retained evidence establishes a dispatch cost the maintainer judges
material, the job-size comparison is mandatory, with confirmation at both
worker settings where the first evidence is insufficient.

<a id="revision-69-workspace"></a>
**Reconstruction workspace** ([WS9b](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)).
Both realistic ledger sizes, both workflows, the repetitions, exact
reconstruction checks, large cold reads, lifetime process peaks and
retained output sizes stay. Independent proof that reconstruction
workspace is bounded by chunks is not required for v0.3.0, and the release
makes no such claim. The question moves to [Horizon](../horizon.md#h128).

<a id="revision-69-attribution"></a>
**Internal attribution** ([WS3](#ws3-integrated-ledgr-performance-and-parity-x4)
and [WS9](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)). These detailed
investigations are not required for v0.3.0 and move to Horizon:

- exact timings inside short books, transactions, checkpoints and feature
  persistence, and interruption experiments around every internal commit
  ([H007](../horizon.md#h007));
- fine-grained sweep and fold phases ([H117](../horizon.md#h117));
- exact transport bytes to workers and use of single action columns
  ([H092](../horizon.md#h092));
- internal reader, proof-cache, decoder and promotion measurements
  ([H110](../horizon.md#h110));
- exact repeated feature work across overlapping windows
  ([H126](../horizon.md#h126)).

Representative profiles, existing feasible operation counts, all
performance and memory gates, economic correctness, worker parity,
user-facing timings and every durability, interruption, recovery, retry
and refusal requirement stay. Material regressions are still explained and
returned for disposition. A deferred item that a correctness finding or a
substantive qualification requirement needs goes back to the maintainer
with the exact gap and the smallest credible remedy. No conclusion follows
about possible savings or about removing internal operations safely.

**Noise in ungated cells.** For calibrated, ungated cells with a baseline
median of at least 1.5 s, the margin is twice the absolute deviation of
that night's same-build calibration ratio from one, and at least 2.1%.
Report the ratio, the spread and the applied margin, and write "difference
within the measurement resolution". This establishes no statistical
equivalence and never applies to a gate. Other cells report numbers only.

**Schur comparison.** The isolated clock is the fold-only `t_engine` time.
The full-run measurement stays separate. Reports disclose the clock's
resolution and its difference from the historical wrapper.

<a id="revision-68"></a>

### Revision 68, 2026-12-29

The maintainer decided the shape of the release measurement campaign and
amended two measurement obligations for v0.3.0. Sources: his
[instruction](https://github.com/blechturm/ledgr/blob/plan/release-v0.3.0/dev/release/v0.3.0/maintainer_instruction_minimum_campaign.md),
the [priced campaign](https://github.com/blechturm/ledgr/blob/bf20f734/dev/audit/ws3_ws9/campaign_minimum.md),
its [independent check](https://github.com/blechturm/ledgr/blob/plan/release-v0.3.0/dev/release/v0.3.0/campaign_minimum_check.md)
and the [decision record](https://github.com/blechturm/ledgr/blob/plan/release-v0.3.0/dev/release/v0.3.0/maintainer_decisions_2026-12-29.md).
No binding gate, parity requirement or measurement-integrity rule changes.

<a id="revision-68-grids"></a>
**Parameter grids** ([WS3](#ws3-integrated-ledgr-performance-and-parity-x4)).

For v0.3.0 the synthetic grid keeps all nine cells: 10, 100 and 1,000
candidates on 1, 2 and 4 workers. The point-in-time Sharadar grid is
measured at 10 and 100 candidates on 1, 2 and 4 workers, and at 1,000
candidates on four workers only, once, on five years of the
representative workload. The 100-candidate Sharadar cells are single
observations and are labelled so.

The 1,000-candidate Sharadar cells on one and two workers return if the
four-worker run fails, or if its cost per candidate exceeds the
100-candidate four-worker figure, scaled to the five-year window, by more
than 20%. The comparison states both historical windows and accounts for
their difference with a scale measured on the 10-candidate cell. Unexpected
memory growth or a worker failure in that run is investigated before the
record is accepted. No quantitative real-data speedup at 1,000 candidates
is claimed without a measured one-worker reference.

The matched v0.2.2 grid cell is the matched comparison's 100-candidate
sweep on the 12 x 90 geometry. The release's cost at 100 x 756 is reported
separately and is not presented as a version comparison.

<a id="revision-68-shared-memory"></a>
**Staged copy and shared memory** ([WS9](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)).

For v0.3.0 the shared-memory feasibility comparison (staging against
shared immutable inputs at 2, 4 and, where feasible, 8 workers) is not
measured. It moves, with its research questions, to the sweep-architecture
RFC, which owns any decision on worker transport.

Unchanged in v0.3.0: the H1 record and its five limits at 1.10; the
staged-copy measurement and its referral line at 10% of job commit; parent
and concurrent worker memory evidence at 1, 2 and 4 workers on the
synthetic and the real grid; worker parity; RNG equivalence; the supported
worker envelope and its guidance. Eight-worker feasibility is recorded from
the two- and four-worker runs: free memory and margin, process and engine
thread counts. An eight-worker measurement runs only on a separate
maintainer decision. No dependency, default, backend or support change
follows from this amendment.

**Also decided.** The one-worker phase profile and the short-book
attribution, counts and clocked split, stay in full. Verified opening uses
a six-cell successor protocol for the retained build that keeps every gate
and named case, in a calibration window and a comparison window. The
memory sampler runs beside timed processes only after a neutrality check.
The campaign runs unattended overnight, on the maintainer's go-ahead per
night, after the integrated Cut 64 candidate exists.

<a id="revision-67"></a>

### Revision 67, 2026-12-29

The maintainer asked WS12 to [keep workflow friction](#ws12-public-workflows)
found while teaching the accepted examples. The [first WS12 examples](../ledgr_roadmap.md#ws12-workflow-evidence)
go to the v0.3.1 research-workflow review, [H141](../horizon.md#h141),
[H001](../horizon.md#h001) and the eventual [C9 review](../ledgr_roadmap.md#export-tiering).
See the [inspection note](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#ws12-workflow-evidence)
and the [R2 clarification](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md#ws12-workflow-friction).
This revision adds no audit, gate, register, workstream, ticket, cut or
product scope. v0.3.0 renames, removes, deprecates and exports nothing
as a result. The [scope freeze](../ledgr_roadmap.md#scope-freeze) and
stage order stand.

<a id="revision-66"></a>

### Revision 66, 2026-12-28

The maintainer retained the [scope freeze](../ledgr_roadmap.md#scope-freeze).
M1 owns the demonstrated false eligibility under the existing
[strict lattice contract](../contracts.md#contract-result-business-objectives).
For `x = 1:4`, if 2 fails, 1 and 3 cannot become neighbours. Review the
eligible grid against the original supplied levels. Allow exclusions at
the edges only when the remainder is a complete Cartesian product of
contiguous level ranges with at least two levels per axis. Refuse interior
gaps, missing combinations and collapsed axes. Use level order even when
numeric spacing is uneven. Preserve the tolerance and support rules.

Keep the correction and its verification in the existing M1 admission
review. Check both the interior failure and a valid edge exclusion.
[WS12](#ws12-sweep-sensitivity) explains the limit in the existing example.
The [private study](../ledgr_roadmap.md#sparse-robustness) starts from
v0.3.1. No sparse scoring, optimizer, new public surface, cut allocation
or release gate follows from this revision. Stage order stays unchanged.

<a id="revision-65"></a>

### Revision 65, 2026-12-28

The maintainer added a [public workflow question](#ws11b-public-workflows)
to WS11b and a [teaching objective](#ws12-public-workflows) to WS12.
See the [inspection amendment](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#public-workflow-audit)
and [R2 amendment](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md#public-workflow-teaching).
Keep the six tasks, Cut 58 scope, stage order, governance and release
gates unchanged. No general accessor expansion or new cut is authorized.

**M1 dependency.** The [Stage 6 decisions at be46d98b](https://github.com/blechturm/ledgr/blob/be46d98b8bdfce8f20c40e14f27a13c9017026ed/inst/design/rfc/rfc_performance_admissibility_v0_3_0_maintainer_decisions.md)
include Q6 for v0.3.0, separately verifiable after Q1. The
[retry reproduction](https://github.com/blechturm/ledgr/blob/be46d98b8bdfce8f20c40e14f27a13c9017026ed/dev/spikes/performance_admissibility/review.R)
shows why selecting the same ID from the original sweep can change the
selection audit. For `ledgr_candidate(review, which)`, require an explicit
position or unique ID in the full ranked population, even for one row.
The preview limit `n` affects only display. Preserve Q1 checks at extraction
and promotion, refuse stale displays and never reevaluate the ranking.
M1 owns synthesis, independent verification and subsequent routing. This plan
neither closes that cycle nor authorizes implementation. Keep the
[scope freeze](../ledgr_roadmap.md#scope-freeze) in force throughout.

<a id="revision-64"></a>

### Revision 64, 2026-12-28

The maintainer extended the [M1 lifecycle review](#m1-run-lifecycle)
through equity finalization and assigned [small fill reads and repeated
feature preparation](#outside-fold-costs) to WS3 and WS9a. Use existing
workloads and record findings in the owning reviews. Apply rule 16 and
the [scope freeze](../ledgr_roadmap.md#scope-freeze) to any proposed remedy.
This decision authorizes investigation only. It adds no implementation,
workstream, workload, cut or release gate. The release order stands.

<a id="revision-63"></a>
<a id="design-consistency"></a>

### Revision 63, 2026-12-27

**Design consistency before publication.** The maintainer retained the
v0.3.0 governance process. Use the existing WS12 editorial pass and
[WS13 closeout](../release_ci_playbook.md#release-closeout-design-memory-duties)
to check all of `inst/design/`, including the manual, RFCs, older packets
and supporting evidence. The [scope freeze](../ledgr_roadmap.md#scope-freeze),
review modes, stage order and certification criteria stand.

- **Preparation.** The first pass on [`960934bd`](https://github.com/blechturm/ledgr/tree/960934bd9c7a5a6d59359bd80810a4f00a98e0b7)
  inventoried 1,397 files and checked local references in 1,237 Markdown
  and Quarto documents. This counts coverage only. Recheck affected
  passages after Cut 58 and M1 integration.
- **WS12.** Follow the [authority map](../README.md#what-can-bind-work)
  in both directions. Compare live guidance with contracts and accepted
  decisions. Trace obligations to the pipeline, plan or tickets. Check
  examples, manual sources and rendered guidance against the final API.
  Record corrections and unresolved matters in the existing review.
- **WS13.** Check subsequent changes against the candidate before
  certification. Reconcile the decision index, outstanding obligations and
  Horizon redirects. Apply the [conflict rules](../README.md#conflict-rules)
  and refer disputed decisions to the maintainer.

Preserve dated proposals, reviews and evidence. Use the [reference policy](../rfc/rfc_governance_lifecycle_v0_2_2_synthesis.md#reference-review)
to distinguish an operative rule from a historical observation. Credit
repairs to the [74 selected occurrences](#revision-62) in their assigned
reviews. The wider pass adds no cut, warning quota or gate. Review the
process and consolidate reporting in [v0.3.1](../ledgr_roadmap.md#governance-consolidation).

<a id="revision-62"></a>

### Revision 62, 2026-12-27

**Review the references that inform this release.** The maintainer
selected [74 occurrences](../../../dev/governance_guard/v0_3_0_review.csv)
from 2,089 advisory findings across 732 sources at
[`5d0a114a`](https://github.com/blechturm/ledgr/tree/5d0a114a64e2b318cda2d6d9f1f8445e0560d1f0).
Use the existing reviews below. The [scope freeze](../ledgr_roadmap.md#scope-freeze),
stage order and certification criteria stand. No new cut, closure quota
or checker activation follows.

| Existing review | Count | Question for the reviewer |
| --- | ---: | --- |
| [Cut 58 integration](#representation-order) | 24 | Does the [native synthesis](../rfc/rfc_native_representation_v0_2_3_synthesis.md) cite earlier behaviour or a rule that must hold after integration? |
| [WS11a](#ws11-inspection-reporting) | 6 | Does the [inspection design](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md) lead to the right contracts for the evidence and readers now under review? |
| [WS12](#ws12-diataxis) | 35 + 2 + 1 | Check 35 [R2 synthesis](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md) references and two [maintainer decision](../rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md) references. Confirm the explicit trigger and route in the [R2 pipeline row](../rfc/README.md#documentation-roles-pin-reset) against [revision 59](#revision-59). |
| [WS13](#ws13-portability) | 6 | Reconcile the contract notice, three decision-index references and two pipeline references with [four Cut 51 amendments at the scan](https://github.com/blechturm/ledgr/blob/5d0a114a64e2b318cda2d6d9f1f8445e0560d1f0/inst/design/rfc/rfc_snapshot_portability_v0_2_3_synthesis.md#7-amendments-to-accepted-texts) and their [verification evidence](../rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#portability-notices). |

**How to use the inventory.** Filter by review. Keep kind, source, literal
target and occurrence together. Line numbers locate the scan revision only.
For the 67 range citations, the same range held different text at the
commit last touching the citing line and at the scan. Use the cited
baseline where stated. Git attribution is a clue, not proof of intent.
The other seven entries concern routing or amendment mappings.

In the existing review record, group entries with the same disposition
and identify their rows. Retain accurate or historical references, repair
misleading live guidance or refer an unsupported claim to its owner.
Use [stable addresses](../rfc/rfc_governance_lifecycle_v0_2_2_synthesis.md#reference-review)
and record the destination or evidence. Credit corrections already made.
A missing witness for a required claim still needs evidence before that
claim can stand. The remaining 2,015 findings stay outside this targeted
review. They receive no blanket exemption or baseline change.

<a id="revision-61"></a>

### Revision 61, 2026-12-27

**Complexity containment within the existing reviews.** The maintainer
retained the [scope freeze](../ledgr_roadmap.md#scope-freeze). Use the
following evidence to plan [v0.3.1](../ledgr_roadmap.md#complexity-checks).
No new cut, automation, dependency, product change or release gate follows.

- **D · M1 and WS11b.** Compare production R with v0.2.2. Record both
  revisions, source exclusions, measurement method and limitations.
  Distinguish individual functions from decisions across nested bodies.
  Note length, nesting, duplication, direct dependencies, nonlocal writes
  and files frequently changed together. Use the existing ownership map
  and export review to identify intentional dependencies and unresolved
  questions. A statically inferred call is a lead to check against source.
- **C · WS3 and WS9a.** In the existing short-run and sweep work, identify
  who prepares each input and where fresh verification is required. Keep
  independent reads, recovery and corruption checks. A shared callee alone
  justifies neither extraction nor caching.
- **E · WS12.** Point maintainers from the execution notes to the M1 map,
  handoffs, stop behaviour and tests. Leave the extension guide to
  [H079](../horizon.md#h079) and the next economic extension.
- **F · WS13.** Identify the integrated candidate in the comparison.
  Reuse unchanged evidence and refresh affected figures where available.
  Mark gaps explicitly and carry them to v0.3.1. A Cut 57 measurement
  cannot describe later unmerged work.

For remaining changes, ask in the owning review which other owners must
change and whether a rule now has two implementations. Apply the existing
admission criteria to demonstrated defects. Defer structural cleanup,
including validator splits. Retain the fold, publication and recovery
decisions and the existing performance and verification obligations.

<a id="revision-60"></a>

### Revision 60, 2026-12-26

**Stages D and E · Inspection and teaching.** Extend the existing
[WS11a gallery](#ws11-inspection-reporting) with first-screen, unit and
navigation checks. Add the [fourth audit question](#ws11-research-questions)
on sweep sensitivity and carry its findings into the
[WS12 example](#ws12-sweep-sensitivity). Reuse completed audit work and
record any remaining checks in the same findings table.

[Parameter-space diagnostics](../horizon.md#h142) and
[flexible metric summaries](../horizon.md#h143) remain open questions.
The [scope freeze](../ledgr_roadmap.md#scope-freeze) stands. This adds
no API, dependency, cut or release gate.

<a id="revision-59"></a>

### Revision 59, 2026-12-26

**Stage E · Documentation roles (R2).** The maintainer accepted the
[R2 synthesis](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md) with
[M1–M7](../rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md) after the
[Stage 8 review](../rfc/rfc_documentation_roles_v0_2_3_final_review.md) and its patches.

What the synthesis supersedes:
- The WS12 Quickstart and reading-order passages, the [R2 working map](../rfc/README.md#r2-article-map)
  and styleguide §12, where they say a recorded example is inspected before one is built.
  Quickstart runs first; Experiment Store teaches receipt.
- The old article placements.
- The R2 direction to exclude `vignettes/articles/` with `.Rbuildignore`. Site-only sources stay
  in the source archive and are checked as absent from installed guides and `inst/doc`.

The Markdown twin directions and the playbook's freshness steps are replaced once the synthesis D5
output checks pass on the candidate.

WS11a reviews two candidates:
- `run_id` on every result table;
- compact settings in the sweep print, consistent with the walk-forward grid.

purrr joins Suggests in the WS12 cut. The [revision 53 demo spike](#ws12-demo-project) is retired
because visible setup on bundled data answers its question. The maintainer adopted the R2
documentation rules in the [styleguide](../vignette_styleguide.md#documentation-rules) on
2026-12-26, so earlier cuts write to them. Page moves follow at the WS12 cut.

This revision opens no cut and adds no release gate. The contract amendments land with the WS12 cut.

<a id="revision-58"></a>

### Revision 58, 2026-12-22

**Stage D · Inspection D3.** The maintainer accepted the
[separate reconciliation decision](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation)
after the [measured escalation](../../../dev/spikes/inspection_cost/observations/notes.md#retained-memory).
Amend revision 57's handoff. Keep revision 56's storage boundaries and
all earlier review records. This decision settles the public projection.
Only [tickets.yml](tickets.yml) sequences implementation after acceptance.

**Cut 55 review clarification.** Keep [ascending-key selection](../rfc/rfc_native_representation_v0_2_3_synthesis.md#14-exact-ties-across-candidate-key-versions).
A new key version can select another exactly tied optimum. Prove each
fixed candidate reproduces, isolate any downstream divergence and disclose
the change. No such allowance within one version or for an untied winner.

| Target | Disposition | Scope |
| --- | --- | --- |
| Revision 57, before native cut 2 | Resolved | Use `ledgr_walk_forward_grid(snapshot, session_id)` with the six ordered fields and bounded display in [Section 6](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#6-choice-for-the-maintainer). Keep ordinary reads free of grid payload. |
| Native cut 2 | Amended | Project reconciliation separately with the [D3 keys and fields](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#diagnostic-detail). Retain logical trace rows and candidate retention. Land the explanation class, attempt time and native feature evidence together. Prove integrity, copied-file access and memory on both shapes. |
| WS11a before WS11b | Retained with earlier delivery of the explanation | Keep eager comparison, discovery, preparation, summary dispatch, display and caller audit. Include the new raw result, explanation and grid in that audit. WS12 teaches keys and sharing. WS13 verifies the handoff. |
| [WS9](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc) | Added observations | Own repeated validation, terminal reads, grid and trace memory, typed binding and completion costs with WS3. No new gate or inherited exception. |

<a id="revision-57"></a>

### Revision 57, 2026-12-22

**Stage D · Inspection and reporting.** The maintainer accepted
[revision 3](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions) and the
[F1-only verification](../rfc/rfc_inspection_reporting_api_v0_2_3_final_review_v3.md).
[Stage 9](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#stage-9-acceptance)
closes design. [Revision 56](#representation-order) still sets the native
boundaries. Cut 54 resolved [PARAM-1](#param-1). Only [tickets.yml](tickets.yml)
sequences a cut.

[Section 3.3](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields) settles the public names.
Its five rulings govern where the register differs. In particular,
`feature_identity_source` appears only on explanations.
At each native cut prove parity for every moved field in the
[register](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md). Add any newly found path
before removal. Keep internal fields private and preserve missingness,
ordering, types and refusal behavior on live and reopened results.

| Trigger | Required work |
| --- | --- |
| Native cut 1 | Repair effective selection including both previous-selection records. Apply D15 to public parameters and promotion evidence. Distinguish `candidate_seed_contract` and `pulse_seed_contract` on both scopes, reproduction keys and promotion evidence. Include the session grid owner in the relation probe. |
| With or after that repair | Deliver `wf$candidate_comparison` with the [row qualifiers and link checks](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#35-see-who-reached-the-test). Any recorded test requires one test evaluation, the selected training evaluation and the linked run to agree on both fingerprints, even after scoring fails. Verify before opening, by-ID reads or extraction expose results. Retain the valid invocation failure with training rows only. Exercise damaged copies too. Measure eager construction at 1,000 candidates. |
| Before native cut 2 freezes layouts | [Revision 58](#revision-58) resolves the memory return, explanation grouping and grid presentation under D3. |
| Native cut 2 | Deliver the typed experiment results and [D2 grid](../rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) together. Prove explicit access, ordinary reads without grid payload, integrity and copied-file behavior. |
| Native cut 3 | Apply the snapshot names. Resolve the proposed `source_metadata` layout through the D11 adapter probe. |
| WS11a before WS11b | Deliver the overview, four independent reads, bounded displays, the audit of the earlier explanation change, session list and preparation reader. Record callers and live and reopened displays at 80 and 120 columns. Route the fallback prints, `time_in_market` error and warm-up help through direct reviewed work under [Section 3.7](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#37-routes-outside-this-rfc). |
| WS11b, WS12 and WS13 | Settle overlap and naming, teach the workflow and verify the copy under [Section 10](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#10-future-obligations-and-horizon). |

Use all eight [spec questions](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#9-open-questions-promoted-to-the-spec-cut)
at the receiving cuts. Apply [Section 7](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#7-proof-and-measurement-before-the-cut)
including refusal before I/O, component parity and independent failure,
silent assignment and zero store entries on offline reprint. Escalate a
legitimate second execution for one decision to the maintainer. Measure
cold and repeated reads, proofs, decoded and used rows, time and memory.
Route redundant overview work and repeated explanation costs to WS3 and
WS9. Record ratios without gating. At implementation update the
[affected contracts](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#8-contracts-to-amend-on-implementation)
and [NEWS](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#11-disclosures-for-news) with each change.

<a id="revision-56"></a>

### Revision 56, 2026-12-22

**Stage D · Parameter identity and native representation.** The
[roadmap decision](../ledgr_roadmap.md#native-representation) admits the
repair under the correctness exception and adds the broader representation
work explicitly. Retain the rest of the freeze. This is planning authority.
The [execution](../contracts.md#contract-execution-identity),
[canonical bytes](../contracts.md#contract-json-durable-bytes) and
[result](../contracts.md#contract-result-read-surfaces) contracts still bind.

<a id="param-1"></a>

**PARAM-1 · Closed in Cut 54.** The maintainer accepted the
[first-boundary evidence](../../../dev/identity/qualification.md).
The following records the original defect and required checks.

The [installed-package probe](../../../dev/spikes/parameter_identity/probe_findings.md)
changed the order of a named vector, then separately changed a numeric
vector to a list. Within each pair, the recorded parameter bytes,
parameter hash and config hash agreed. Fresh runs bought one and two
shares, ending at 1,003 and 1,006. Asking for B under A's completed ID
silently returned A. The identity input lost information before hashing.

**Saved-candidate reproduction, confirmed 2026-12-22.** The
[Spike 2 probe](../../../dev/spikes/native_persistence/probe_findings.md)
reproduced [Spike 1 review F4](../../../dev/spikes/parameter_identity/review.md)
using the public named grid, save, reopen and promote path. On a verified
copy the displayed scores and seeds survived, yet two promoted quantities
changed in opposite directions and a third candidate lost parameter type.
The [public extension](../../../dev/spikes/native_persistence/probe_findings.md#extension)
isolated named-list reordering and a labelled SMA window that worked live
but refused after reopening. Retain the successful plain scalar controls.
The [identity probe](../../../dev/spikes/canonical_bytes/probe_findings.md)
also found equal config hashes for the two list orders despite different trades.
Use explicit fresh run IDs to separate this defect from reuse. Require
the same admitted inputs and economic results across live and reopened
promotion under unchanged settings, or a clear refusal before execution for
inputs excluded by the accepted contract. Check derived IDs separately.

**Stage 4 evidence, 2026-12-22.** The [extended probes](../../../dev/spikes/parameter_identity/probe_stage4_findings.md)
confirmed incorrect reuse with omitted IDs, divergent field order across
grid paths, class loss on promotion and stale walk-forward test runs.
Include custom indicator parameters and direct captures in the repair.
Each reproduced incorrect run reuse and acceptance of stale precomputed
features. Keep the changed-scalar controls. Address duplicate walk-forward
evaluations alongside candidate identity. Two labels for equal inputs
produced duplicate score keys and a database error after a test run was
written. Resolve their admission before any write.

**Walk-forward carry, 2026-12-22.** The [previous-selection probe](../../../dev/spikes/parameter_identity/probe_previous.R)
found two distinct feature settings sharing strategy arguments. After a
training selection of SMA 2, the default fallback chose SMA 3 or SMA 2
by grid order under one session identity. Final equity was 1,002.25 or
1,001.25. Include this in PARAM-1. Verify the [existing previous-selection
rule](../contracts.md#L468-L474) against both effective records in both
orders. Duplicate rejection alone cannot distinguish these candidates.

**Promotion audit, 2026-12-22.** [Revision 3 verification](../rfc/rfc_native_representation_v0_2_3_final_review_v3.md)
reproduced successful walk-forward promotions without an audit when either
selected metric is missing. Equal repeats then refuse. Track alongside
PARAM-1 for the first repair. Preserve missing metrics, source fold and
both parameter records on the first write. Keep genuine failed-write and
no-backfill behavior. The maintainer accepted the review framing and F1.

Close only with a reviewed repair. For each case, prove that accepted
inputs reaching the strategy with different meaning have distinct identity
and a conflicting ID refuses before mutation. If the accepted contract
normalizes or rejects an input, demonstrate that at admission and apply
the same semantics throughout. Verify valid identical repeats, recovery,
and agreement between recorded inputs and actual execution. Trace shared
parameter handling into feature preparation, schedules, sweeps, promotion,
workers and walk-forward. Check affected paths without assuming they all
reproduce the run defect. A spike verdict cannot clear this blocker.

<a id="representation-order"></a>

**Order within D.**

At Cut 58 integration, use the [24 native references](#revision-62)
when checking the retained identity, reader and storage obligations.

1. [Spike 1](../../../dev/spikes/parameter_identity/README.md) closed with
   a bounded green verdict. The maintainer accepted the independent review
   framing. The [equality and recovery questions](../rfc/README.md#parameter-decisions)
   are resolved in [Section 3](../rfc/rfc_native_representation_v0_2_3_synthesis.md#3-decisions).
2. [Spike 2 on native persistence](../../../dev/spikes/native_persistence/README.md)
   used Spike 1 and the [WS11a JSON audit](../../../dev/audit/ws11a/json/README.md).
   Selective reads preserved the tested numeric inputs in the typed projection.
   The maintainer accepted the [review](../../../dev/spikes/native_persistence/review.md)
   framing. The synthesis covers typed reconciliation, completion at
   evaluation scope, promotion evidence, parameters and sealed facts.
   Check repeated work, size, read and write
   costs and evidence fidelity. Keep the M1 [publication study](#terminal-publication-spike)
   separate and refresh any overlapping measurements on the retained path.
3. [Spike 3](../../../dev/spikes/canonical_bytes/README.md) ran under
   [revision 2](../../../dev/spikes/canonical_bytes/charter_v2.md), accepted with
   the [five clarifications](../../../dev/spikes/canonical_bytes/charter_v2_review.md).
   Both writers qualified on nine plain inputs. The observed speed gap
   did not justify JSON solely for identity on the priced calls. The
   maintainer accepted the [execution review framing](../../../dev/spikes/canonical_bytes/review.md).
   Findings are reconciled. The [dependency inventory](../../../dev/spikes/canonical_bytes/dependencies.md)
   and Latin-1 refusal inform the seed. [Batching observations](../../../dev/spikes/canonical_bytes/serialization_notes.md)
   are exploratory only.
4. The [representation RFC](../rfc/README.md#native-representation) closed
   through Stage 9 on 2026-12-22.
   The independent [Stage 3 response](../rfc/rfc_native_representation_v0_2_3_response.md)
   recommends revising the [seed](../rfc/rfc_native_representation_v0_2_3_seed.md).
   The maintainer accepted the Stage 3 framing. The [Stage 4 review](../rfc/rfc_native_representation_v0_2_3_response_review.md)
   informed [seven accepted product decisions](../rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md).
   The [prior-art research](../../../dev/spikes/parameter_identity/prior_art.md)
   led to a [bounded green reuse spike](../../../dev/spikes/native_reuse/README.md).
   The maintainer accepted the [execution review](../../../dev/spikes/native_reuse/review.md)
   framing and chose fixed construction for all admitted values (D8).
   [Follow-up observations](../../../dev/spikes/native_reuse/probe_review_findings.md)
   and [Stage 5 seed v2](../rfc/rfc_native_representation_v0_2_3_seed_v2.md)
   informed the [synthesis](../rfc/rfc_native_representation_v0_2_3_synthesis.md).
   The maintainer accepted the original synthesis framing and [D9–D15](../rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md#stage-7-resolutions).
   The maintainer accepted the [Stage 8 framing and four findings](../rfc/rfc_native_representation_v0_2_3_final_review.md)
   against revision 2. [Revision 3 verification](../rfc/rfc_native_representation_v0_2_3_final_review_v3.md)
   confirmed those corrections. The maintainer accepted its framing and
   the missing-metric finding. Revision 4 passed [focused verification](../rfc/rfc_native_representation_v0_2_3_final_review_v3.md#focused-confirmation).
   The maintainer accepted that framing and revision 4 on 2026-12-22.
   [Section 3](../rfc/rfc_native_representation_v0_2_3_synthesis.md#3-decisions)
   binds with [amendment 1](../rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids).
   Include the session grid owner in the existing relation layout probe.
   Use the proof gates, amendment map, open
   spec questions and release disclosures in Sections 7–9 and 11. The
   [pipeline](../rfc/README.md#native-representation) carries Section 10.
   The three boundaries below are relative to the synthesis. They assign
   no ticket numbers or implementation authority.

   - Completed in Cut 54, the first repair of [PARAM-1](#param-1). Use constructed effective records,
     one bounded typed parameter relation and pinned XDR version 2 bodies
     hashed with `digest` and SHA-256. Require the fail-closed engine check.
     Verify candidate draws, reuse, recovery, both previous-selection
     records, promotion audit with missing train or test metrics and exact
     repeat. Probe snapshot risk alongside this first repair (D7).
     Replace exposed parameter text under D15. Disclose changed
     identities and draws under the same master seed. Preserve replay at
     fixed execution seed and calendar. Close the blocker only after proof.
   - Completed in [Cut 55](../../../dev/identity/native-boundary.md).
     Move remaining experiment evidence and results to typed records.
     Apply the [accepted names](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields)
     and prove parity. Probe layouts before freezing them. Cover the
     [store gate](../../../R/store-gate.R#L14), pulse reconciliation,
     evaluation completion, selective reads and copied-file inspection.
     Store the complete effective walk-forward grid once per published
     session and deliver explicit native R access. Verify membership, copy,
     partial sessions, atomic replacement and corruption refusals. Measure
     save, file size, memory, ordinary open and explicit grid read under
     [the grid amendment](../rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids). No payload on ordinary reads.
   - [Cut 57 revision 2](tickets.yml) closed the snapshot boundary.
     [Adapter and cost evidence](../../../dev/spikes/sealed_inputs/README.md)
     supports shared typed lineage and explicit observation links. Keep
     bounded SQL market hashing, verify sealing and portability and remove
     remaining JSON and the direct `yyjsonr` dependency. Retain the
     [snapshot gates](../contracts.md#contract-verification-terminal-and-snapshot-gates).
     Apply the accepted [economic ordering](../rfc/rfc_native_representation_v0_2_3_synthesis.md#15-corporate-action-ordering)
     and [membership evidence rules](../rfc/rfc_native_representation_v0_2_3_synthesis.md#16-membership-evidence)
     before re-keying facts. Escalate disproportionate cost before changing
     scope. [Revision 2](cut57_design.md) addresses [F1–F4](cut_review_57.md).
     [Focused review](cut_review_57_rereview_1.md) passed. [Base qualification](../../../dev/bench/cut57/README.md)
     passed. The maintainer accepted [manifest review](ws110_design_review.md) and [WS110](ws110_close_review.md).
     [WS111](ws111_close_review.md) and [WS112](ws112_close_review.md)
     implemented the switch and removed the codec. [WS113 evidence](../../../dev/bench/cut57/README.md#installed-snapshot-comparison)
     missed the cold-open gate. After the setup correction and tiny
     diagnostic the maintainer [accepted the cut by exception](ws113_optimization.md#cut-disposition).
     [WS3 and WS9a](#verified-open-follow-up) retain comparative work.
     Resume [WS11a](#ws11-inspection-reporting) on the installed native
     surfaces, including [revision 60](#revision-60).
     Before the frozen lake rebuild or publishing compatible adapters,
     confirm the [external handoff](../../../dev/bench/cut57/README.md#ws112-handoffs)
     with the companion owners. Sharadar needs typed build, dividend
     projection and audit reads. FMP needs the four instrument fields.
     Record compatible versions and rehearse the real handoff. Synthetic
     adapters prove the mapping only. Universe needs no writer change.
5. Name superseded rules and preserved guarantees explicitly, including
   diagnostic bytes, snapshot verification, promotion equality, seed
   coordinates and identity versions. No silent loss of evidence or change
   to economics for unchanged effective inputs. Verify the surviving
   R values against the [Round 2 findings](../../../dev/audit/ws11a/round2.md)
   and [accepted inspection design](#revision-57) before WS11b.
6. Land approved changes through reviewed cuts before integrated WS3/WS9
   measurement and the format freeze. Coordinate version bumps and classed
   refusal of older stores, without migration or fallback readers. Repeat
   the one-file handoff, filtered explanation and identity checks. WS12
   teaches the retained surfaces. The single production lake rebuild
   stays after freeze.

<a id="revision-55"></a>

### Revision 55, 2026-12-22

**Stage D · Which indicator did the run prepare?** This entry follows
revision 54 in the merged plan. The date is the maintainer's acceptance
of [external indicator contract revision 3](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md).
Its [authority table](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes)
and [N1–N2](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#14-confirmed-interpretations) bind.
[Cut 53](tickets.yml) closed under revision 3 on 2026-12-22.
The [integrated evidence](../../../dev/feature_parity/evidence/ldg3390/README.md)
covers correctness and identity. WS3 and WS9 retain integrated measurement.
The trade witnesses justify the correctness changes.
The maintainer explicitly included all argument forms of the three
non-causal TTR names in this release.

| Target artifact | Addressed section or group | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| [Revision 45](#revision-45) | Four local TTR repairs and adapter-only limit | superseded | Compare each sealed history with its own eligible TTR series. Preserve the cases, generic validator, parity, identity and cost evidence. |
| [Revision 46](#revision-46) | Item 1, retained repairs and MFI correction | superseded | Keep native RSI, EMA, SMA, returns control and MACD readiness. Withdraw provider repairs and fixed arithmetic targets. Items 2 and 3 stand. [Section 5](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#5-ttr-support-in-v030) gives the reviewed dispositions. |
| [Release criteria](#7-release-definition-of-done) | Identical invalid CMF cells and no fills | superseded | Verify decisions against the applicable reference. Retain the paired trade witness without fixing its outcome. |

1. Validate native windows against scalar R and adapters against the
   requested provider. Reclassify fourteen TTR rows and one-period WMA.
   Verify exact bounded independence of value and validity, segment
   restarts, minimum periods, MACD readiness, all execution paths and
   the two clocks. Bring a new bounded counterexample to the maintainer.
   No local provider arithmetic fixes or extra per-window production calls.
2. Refuse stale provider versions at the first existing certification
   opportunity and every adapter form of TTR DPO, SAR and ZigZag. Keep the
   optional dependency boundary, strategy API and one fold.
3. Record what preparation selected per resolved feature in a committed
   run. Bump the store format, reject older stores and keep snapshot
   content identity. Verify identity effects separately from the format
   bump. Measure matched preparation, memory and an end-to-end control
   under rule 16. WS11 owns discovery, WS12 teaching and WS13 independent
   evidence under [Section 16](../rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#16-later-obligations-and-handoffs).
   The general framework and new adapter functions stay in v0.3.1.

<a id="revision-54"></a>

### Revision 54, 2026-12-23

**Cut 52 · H1 measurement.** Keep the four Windows parent peaks and
use the native job commit peak for the sweep. The [controlled exercise](../../../dev/bench/v0_2_3_cut52_helpers/README.md#native-h1-memory-counters)
distinguished staggered and overlapping allocations after worker exit.
Observer scheduling no longer gates memory. Keep the paired setup, all
five limits, transport referral, reader checks and separate speed gates.
No prior verdict changes. A new attempt needs separate authorization.

<a id="revision-53"></a>

### Revision 53, 2026-12-23

**WS12 · Demo preparation.** Compare [offline setup on first use](#ws12-demo-project)
with fresh setup for the existing learning path. The spike selects no
public API, bundled database or stored format. The [scope freeze](../ledgr_roadmap.md#scope-freeze)
stands. No new cut or release gate.

<a id="revision-52"></a>

### Revision 52, 2026-12-23

**Stage E · Research teaching.** Apply the [R2 and WS12 checks](#r2-research-teaching)
within the existing Diátaxis review and editorial pass. R2 decides article
placement and troubleshooting navigation. The [scope freeze](../ledgr_roadmap.md#scope-freeze)
stands. This adds no workstream, cut or release gate.

<a id="revision-51"></a>

### Revision 51, 2026-12-23

**Stage D · Research inspection.** Include [three research questions](#ws11-research-questions)
in the existing [WS11 audit](#ws11-inspection-reporting) for tasks 1, 2
and 5. Carry the chosen recipes into [WS12](#ws12-inspection-reporting).
This amendment selects no API and adds no workstream, cut or release gate.

<a id="revision-50"></a>

### Revision 50, 2026-12-23

**Stage C · Workload costs.** Exploratory sampling at `f40f158` covered
one warm run for each of two [revision 35](#revision-35) workloads.
P1–P5 accounted for about 61% of samples on `10x7200` and 9% on
`1166x252`. Feature series computation accounted for about 4% and 40%
respectively. Both profiles include result retrieval and predate Cut 52.
They suggest [questions for WS3](#workload-costs). They cannot establish
the cause of the PMwR gap or the later strategy invocation regression.

Use the evidence already planned for stage C. This adds no workload, profiling
run, implementation cut, speed target or release gate. All [Cut 52](#cut-52-speed)
and WS90 acceptance criteria remain unchanged. Rule 16 and the
[scope freeze](../ledgr_roadmap.md#scope-freeze) still apply.

<a id="revision-49"></a>

### Revision 49, 2026-12-23

**Stage E · Package introduction.** Use an understated description
without a slogan. Let the [recorded decision](#ws12-portability) show
what the reader can verify. Apply this direction in the existing
[R2 review](../rfc/README.md#documentation-review) and WS12 cold read.
The wording is illustrative. Keep the planned example, checks and
[publication boundaries](#revision-44). This adds no cut, release gate
or marketing deliverable.

<a id="revision-48"></a>

### Revision 48, 2026-12-23

**Stages D and C · Short runs.** Preliminary development timings at
`f40f158` suggest a warm regression against v0.2.2 on `12x90_N100`.
Recheck it on the retained build. M1 identifies repeated lifecycle work.
[WS3](#short-run-costs) measures what the research record costs to build,
retain and verify, and WS9a uses the findings for C3.

The [scope freeze](../ledgr_roadmap.md#scope-freeze) governs any remedy.
Record the evidence and smallest justified change in the existing review.
Preserve the single fold and the full durable record. This clarification
opens no cut or general optimization pass and adds no speed threshold
or release gate. [Revision 35](#revision-35)'s peer clocks and
[revision 43](#revision-43)'s grid measurements stand.

<a id="revision-47"></a>

### Revision 47, 2026-12-22

**Stage E · Diátaxis.** The maintainer adopts [four reader needs](../ledgr_roadmap.md#teaching-scope)
for the existing [WS12 pass](#ws12-diataxis). R2 still decides individual
page destinations, checks and contract amendments. Review installed
coverage separately from editorial role. Keep essential explanations
when pruning pages. Reuse the current toolchain, execution checks and
cold read. No additional cut, release gate or external publication
requirement. [Revision 44](#revision-44) still applies.

<a id="revision-46"></a>

### Revision 46, 2026-12-22

> [Revision 55](#revision-55) supersedes item 1's local TTR repairs
> including MFI. The native work, MACD readiness and items 2–3 stand.

**Stage D · Indicator numerical correctness.** Extend [revision 45](#revision-45)
under the [correctness exception](../ledgr_roadmap.md#scope-freeze).
Changing one older bar caused a built-in RSI trade. On a flat window,
rounding in built-in EMA(10) also triggered a purchase. The [feature-engine
amendment](../rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics)
records the cases and which comparisons must be exact.

1. Reproduce the failures in permanent tests. Retain the four TTR repairs.
   Correct MFI and MACD period handling. Repair built-in RSI, reconcile
   EMA with its scalar calculation and constant inputs, and consolidate
   SMA on the strict window calculation. Keep returns as a control.
2. Run a focused [spike](../spike_protocol.md) on bounded TTR SMA,
   runMean, SMA-smoothed ATR and SMA-based MACD. Compare candidate
   calculations with isolated windows on ordinary data and exact ties.
   Record preparation time and peak memory. Require a reviewed disposition
   for each affected form before stage C. A form that still depends on
   older observations cannot retain bounded certification unchanged.
3. Record the flat native RSI convention, MACD period policy, changes to
   feature identity and any authorised differences from the existing pin.
   Recheck affected run, sweep, precompute and inspection evidence before
   integrated measurement. Keep the strategy API and fold unchanged.

This extends the earlier adapter-only scope. The shared framework, new
catalogue rows and wider debug checks remain in v0.3.1. Use the existing
cut review and ticket process.

<a id="revision-45"></a>

### Revision 45, 2026-12-22

> [Revision 55](#revision-55) withdraws the repairs and adapter-only
> scope. The dated witnesses and verification obligations remain.

**Stage D · Certified TTR corrections.** The maintainer admits a reviewed
correctness cut under the [scope freeze](../ledgr_roadmap.md#scope-freeze).
In two sealed runs, changing only volume before the CMF window reversed
the sign of the signal and changed the fills. The [feature-engine amendment](../rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#ttr-degenerate-windows)
records the reproduction and expected results for CMF, RSI, CCI and
Bollinger %B. Include the failing cases in the cut and verify the repair
before stage C measures the retained product.

Keep the change in the TTR adapter. Check the existing feature parity
evidence, record the identity impact and measure preparation cost on
ordinary and degenerate inputs. Refresh affected evidence. Preserve the
generic validator, strategy API and fold. Leave new catalogue rows and
the [shared certification tests](../rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification)
to v0.3.1.

<a id="revision-44"></a>

### Revision 44, 2026-12-22

The maintainer removed marketing deliverables from all release gates.
This supersedes [revision 40](#revision-40)'s requirement to publish and
link three essays before the tag, including earlier WS12 directions.
WS12 and WS13 still verify the documentation that ships, its navigation,
executed examples and claims in NEWS and the draft GitHub Release.
If no essay has moved, the existing pages suffice. When an essay moves,
check its destination, update incoming links and verify the old URL redirects.

The [editorial plan](../ledgr_roadmap.md#research-series) runs independently.
Keep the [WS3 PMwR record](#revision-35) and all conditions on external
benchmark claims. Neither a public comparison nor audience feedback is
required for certification. This change opens no cut and changes no contract.

<a id="revision-43"></a>

### Revision 43, 2026-12-22

The maintainer clarified stage C within the existing release scope.
[WS3](#ws3-peer-benchmark-suite-x4-full-scope) attributes repeated work on
the existing grids. [WS9b](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
isolates job size only if dispatch costs are material. These are measurements
only. This revision opens no cut, adds no release gate and changes no
contract, strategy API, execution order, worker support or default.

The [sweep architecture seed](#sweep-architecture-seed) remains parked
until WS9 identifies a material bottleneck requiring a design decision.
[H117](../horizon.md#h117) records the open question. The large sweep
protocol and the separate peer comparison retain their existing routes.

<a id="revision-42"></a>

### Revision 42, 2026-12-22

The maintainer restored [revision 34](#revision-34)'s
[terminal publication spike](#terminal-publication-spike) to WS12 M1.
Record the verdict in stage D before WS3 and WS9 measure the retained
product. Shipping the extraction is optional. A favourable result alone
does not authorise a product change.

This supersedes only [revision 40](#revision-40)'s deferral of the spike.
The [scope freeze](../ledgr_roadmap.md#scope-freeze) and
[revision 41](#revision-41) stand. Other [fold cleanup](../horizon.md#h114)
stays parked and the [filter experiment](#research-validation) remains
conditional. This revision opens no cut and changes no contract.

<a id="revision-41"></a>

### Revision 41, 2026-12-22

The maintainer restored [revision 37](#revision-37)'s full
[WS11a inspection and reporting audit](#ws11-inspection-reporting)
for v0.3.0. Use the six research tasks to test the package-wide inventory
and compare reporting alternatives. Record the findings and RFC decision
before WS11b settles the API. WS12 teaches the retained paths.

This supersedes only the inspection row of [revision 40](#revision-40).
The [scope freeze](../ledgr_roadmap.md#scope-freeze) still governs
proposed changes arising from the audit. This decision opens no cut
and selects no API redesign or export removal.

<a id="revision-40"></a>

### Revision 40, 2026-12-22

The maintainer [froze v0.3.0 scope](../ledgr_roadmap.md#scope-freeze).
The [remaining order](#remaining-order) and [release criteria](#7-release-definition-of-done)
apply these changes. Earlier revision entries below describe the scope at
that time.

| Earlier commitment | Disposition |
| --- | --- |
| Revisions 34 and 39 | Keep README probes and explicit fold ownership. [Revision 42](#revision-42) restores the publication spike. Optional cleanup stays in [H114](../horizon.md#h114). |
| Revision 37 inspection | The limit to six tasks and deferral to [H115](../horizon.md#h115) were superseded by [revision 41](#revision-41). |
| Revision 38 research validation | Resolve both correctness questions before freeze. [H110](../horizon.md#h110) holds the experiment unless integrated evidence shows material cost. |
| WS12 teaching | The three blog moves and links were retained here. [Revision 44](#revision-44) removes that deadline. Apply the [M7 sign-off rule](../ledgr_roadmap.md#teaching-scope) only to essential plots. Defer others to [H116](../horizon.md#h116). |

Retain helpers, portable handoff, integrated parity and resource checks,
the existing shared-memory measurements, the four PMwR rows and full
certification. No new cut, contract change or general optimisation pass.

<a id="revision-39"></a>

### Revision 39, 2026-12-22

WS12 M1 verifies [two README claims](#readme-execution-checks) through
the public API and records [who may change fold state](#fold-state-audit)
before integrated measurement. [Revision 40](#revision-40) retained
the execution frame. [Revision 42](#revision-42) restored the publication
spike. Revision 39 opened no cut and changed no contract.
[Generated tests](../horizon.md#h111), [future corporate action cases](../horizon.md#h112),
[interface snapshots](../horizon.md#h113) and additional
[peer comparison checks](../horizon.md#h024) remain outside v0.3.0.

<a id="revision-38"></a>

### Revision 38, 2026-12-22

Stage D added [two correctness probes and a measurement spike](https://github.com/blechturm/ledgr/blob/899403b8873e5a9bdb84a1ec25aa4fce482cde46/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#research-validation)
to the WS12 audit. [Revision 40](#revision-40) retains both probes
and makes the experiment conditional on integrated measurements.
The public API, format, identity and performance thresholds stand.

<a id="revision-37"></a>

### Revision 37, 2026-12-21

The maintainer added the [package-wide inspection and reporting UX audit](https://github.com/blechturm/ledgr/blob/899403b8873e5a9bdb84a1ec25aa4fce482cde46/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
to v0.3.0. [Revision 41](#revision-41) restores the full
[stage D audit](#ws11-inspection-reporting) after revision 40 narrowed it.
Stage E owns [teaching the retained paths](#ws12-inspection-reporting).
The [possible RFC](../rfc/README.md#inspection-reporting-api) stays parked
until the audit establishes a design question. This decision opens no cut
and selects no new `summary()` behaviour, dispatcher or export changes.

<a id="revision-36"></a>

### Revision 36, 2026-12-21

The maintainer chose self-contained current-format files and reusable R
functions for [v0.3.0](../ledgr_roadmap.md#next-release). This amends
stages D and E and their verification. No cut, API or contract is accepted
here. Two independent design cycles are due. Take source integrity first.
Helper research can proceed in parallel. Recheck the combined handoff
after both land and before the format freeze.

**Product review disposition.** Claude Fable 5.2 reviewed the concept in
one Type 2 round using a Codex-drafted brief. The review remains advisory.
It did not inspect code or establish customer demand. Its strongest
audience hypothesis is an R researcher who needs to justify a result to
someone else. Teach both sides of that exchange, starting with a reader
revisiting their own work. The roadmap governs scope.

The working note and review are in `dev/notes/portable_research_v0_3_0.md`
and `dev/notes/portable_research_v0_3_0_product_review.md`. The measurements
are in `dev/spikes/snapshot_storage/probe_findings.md`.

| Finding | Direction and reason |
| --- | --- |
| 1. The pitch hides the strongest benefit | Lead with explaining a trade or its absence from stored evidence. Show the answer before asking a newcomer to port a strategy. Keep portability prominent as the way the evidence travels. |
| 2. Sharing can disclose unrelated work | Teach the whole-file boundary and a contents check at the copy step. Share only authorised data. Defer selective export because preserving linked evidence and controlling disclosure need their own design. |
| 3. Ordinary R can hide dependencies | Commit explicit reusable helpers. Teach scripts first and personal packages separately. A package name alone cannot recreate a runtime. |
| 4. The trading scope is easy to miss | Name the daily long-only use case and execution clock near the headline. |
| 5. Longevity depends on the reader | Retain current-format guarantees and backup guidance. Reject a one-year promise and defer archival export under [H103](../horizon.md#h103). |
| 6. Inputs change | Teach an explicit fresh-snapshot recipe within today's capabilities. Keep attribution and batch re-evaluation under [H107](../horizon.md#h107). |
| 7. Internal vocabulary obscures the workflow | Write the example around what was requested, what happened and why. Introduce terms where readers use them. |

The storage probe found that adding one month to an eleven-year research
slice produced two files of about 209 MiB each, with every earlier bar
unchanged. Much of the local footprint came from development copies.
This supports reusing one snapshot within a file and measuring more
vintages before taking on [repository infrastructure](../horizon.md#h108).

The maintainer's research, real-data exercises, agent handoffs, product
challenge and editorial cold read supply the present feedback. External
interviews, timed usability studies, university access, pitch tests and
adoption thresholds are [future opportunities](../horizon.md#h109).
None is a release gate. Retain the independent technical rehearsal.

<a id="revision-35"></a>

### Revision 35, 2026-12-21

Drafted by Claude as "revision 33" on 2026-12-20 and reviewed by Codex
(Type 1: round 1 CHANGES_REQUIRED, all patches applied; round 2
PASS_AFTER_PATCHES, one source pin applied). The maintainer chose the
repository name and side-by-side PMwR clocks without a comparable ratio
on 2026-12-20, and accepted the revision on 2026-12-21. It is numbered 35
because revisions 33 and 34 were accepted meanwhile; the row for revision
33 below is the only change from the reviewed text.

Revision 32 moved every external comparison out of v0.3.0. That left the
release without a measure of the gap the maintainer still intends to close,
and left the separate peer project without a home. This revision places the
peer study in its own public repository, `blechturm/ledgr-bench`, and starts
it with one slice inside v0.3.0: ledgr against PMwR. PMwR is the
maintainer-selected R peer for this slice and needs no Python environment.
This revision changes no execution contract, adds no peer-performance
threshold, and leaves the publication rule intact.

| Target artifact | Addressed section or group | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| Macro plan | WS3; WS14's historical PMwR route; Remaining order stages C, Freeze and F; Section 5 external-project exclusion; revision 32's peer scheduling; Section 7 integrated evidence | amended | [Revision 35](#revision-35): the PMwR slice runs in the bench repository and reports to WS3; the full study and publication remain separate |
| Macro plan | [Revision 33](#revision-33), "external peer comparisons stay after release" | amended | [Revision 35](#revision-35): one recorded PMwR slice in v0.3.0; the other external comparisons stay after release |
| Macro plan | WS13 registered-record integration | amended | [Revision 35](#revision-35), Record, not gate; retain [WS13](#ws13-release-candidate-certification-r1-m4)'s candidate and record checks |
| Macro plan | Rules 4 and 16; no general optimization pass after C | unchanged | [Planning rules](#1-planning-rules) and [Remaining order](#remaining-order); peer ratios add no threshold or automatic optimization work |
| [Roadmap](../ledgr_roadmap.md) | Performance evidence; peer scheduling in scope dispositions; Later direction's post-release peer route | amended | [Revision 35](#revision-35): one PMwR slice in v0.3.0, remaining peer study after it |
| [Peer synthesis](../rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md) | D1 scheduling, D5 provisioning location, D10 report/record location, D11 delivery ownership; Sections 4, 5, 6 items 2, 3 and 5, and 8 delivery routes | amended | [Revision 35](#revision-35): peer provisioning, records and report move to the bench repository; WS3 owns the v0.3.0 slice and ledgr integration; full native-row completion stays owned by the separate study; update the ledgr benchmark manual with the first changed clocks or labels |
| [Peer synthesis](../rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#3-bound-design) | D1 peer set and completion; D2-D3, D6-D9; D10 evidence and rendering requirements; Section 6 item 4 | unchanged | Those named clauses retain their scope, agreement, clocks, memory, budgets and publication requirements |
| [Peer synthesis](../rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#d4-internal-deletion-oracle-full-native-evidence-fail-closed-differences) | D4 and Section 6 item 1 | unchanged | D4 and [Section 6 item 1](../rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes); dense oracle and A0 remain in ledgr |
| [Peer synthesis](../rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md#peer-suite-amendment-1) | Amendment 1 replacement/retirement ownership | amended | [Revision 35](#revision-35): a ledgr retirement cut follows bench replacement coverage and consumer review; retain the inventory, equivalent/improved coverage or reviewed retirement reason, caller/documentation redirects, historical records and independent A0; no permanent second peer driver |
| [RFC index](../rfc/README.md#benchmark-methodology) | Benchmark-methodology trigger, routes and outstanding owners | amended | [Revision 35](#revision-35): v0.3.0 PMwR slice under WS3, full study in the bench repository; preserve every unowned obligation until transferred or explicitly dropped |
| [Benchmark manual](../manual/benchmark_methodology.qmd) | Peer-driver commands, result locations, clocks and labels | amended | [Revision 35](#revision-35): current peer commands and records belong to the bench repository; identify old ledgr commands and reports as historical when retired |
| [Benchmark manual](../manual/benchmark_methodology.qmd), Before/After Regression Gates; [AGENTS.md](../../../AGENTS.md), optimization-work entry | Shared ledgr before/after harness | unchanged | Retain `dev/bench/timing/` and one protocol folder per cut, never a copy |
| [Horizon](../horizon.md), H016 and H024 | Suite destination and separate-repository proposal | amended | [Revision 35](#revision-35): H016 points peer work to the bench repository and internal evidence to WS3; only H024's repository separation is promoted, with container packaging still parked |
| [Release playbook](../release_ci_playbook.md), release-gate and standing claim checks; [release-gates contract](../contracts.md#contract-verification-release-gates) | Existing verification and claim limits | unchanged | Retain those checks; [Revision 35](#revision-35) supplies the external record reference without a peer-performance threshold |

On acceptance, apply the dated notices and affected-section links required
by the RFC cycle. Keep the peer synthesis's unchanged requirements and
consequential rejection reasons. Acceptance records this direction;
implementation still needs the accepted ticket cut.

**Two homes.**

- **ledgr keeps internal evidence:** the dense oracle and A0, the shared
  timing harness `dev/bench/timing/`, and WS3 and WS9's ledgr-only
  measurements. Rule 4 and D4 still read the dense oracle here.
- **A public bench repository, `blechturm/ledgr-bench`, holds the peer
  study.** It installs ledgr at a tag or commit and uses only the public
  API. It never loads ledgr from source. It holds no Sharadar or other
  private data; real-data comparisons stay in ledgr-research.

**Bench repository shape.**

- Keep the existing fresh harness's process isolation, lossless native
  captures, comparison checks, dependency pins and offline report rendering
  where they fit. Add only what the PMwR slice needs. No new layout,
  universal CSV capture format or environment manager is required.
- Commit D10's compact inputs, assignments, classifications, decisive
  residuals, raw timing repetitions, memory and environment evidence under a
  unique record ID. Preserve every attempt and its disposition; retain bulky
  native traces separately as D10 allows. Each record identifies both the
  harness and measured ledgr commits.
- CI checks small native qualifications and evidence integrity; it does not
  time. Host measurements enforce High performance and inherited P-core
  affinity and observe background load and other R sessions without vetoing
  them, following the active host policy. The self-contained Quarto report
  reads one explicit record offline. Preliminary slice records confer no
  external performance or comparative-memory claim readiness.
- Preserve the peer history and October records from
  `16cd4c1f5018cc7388204f37fd4b89cc02a4cae8` on `codex/ws3-peer-oracle`,
  with their original source identities and limitations. Port only the
  needed fresh-suite code and helpers to the current installed public API,
  and requalify it. Replace retired context access and schema-dependent
  extraction with public surfaces; any missing public capability is a
  separate finding. Keep ledgr's dense oracle and A0 independently owned in
  ledgr. Historical vectorbt rows remain evidence; they add no peer,
  workload, source allowance or implementation authority to this revision.

**v0.3.0 slice: ledgr against PMwR.**

- **Engines.** ledgr at the commit WS3 measures; PMwR from CRAN at a
  pinned version. The cut records its exact PMwR version and native
  workflow before qualification. The existing qualification pin is 1.3-0;
  a different pin needs fresh qualification and cannot inherit an assumed
  journal fix. The cut also records D6's field bounds and D9's total host
  budget before comparative outcomes or timing. These choices do not change
  D2's ratio rule.
- **Workloads.** Use the three scaling cases 10x7200, 1166x252 and
  20x23400, and the session case 12x90_N100, defined by
  `e29407b1:dev/bench/peer_benchmark/suite/geometry.R`,
  `suite/assignments.csv` and the 2026-10-31 section of
  `suite/protocol.md`. Preserve the seed 20260530, scaling low-price repair
  and 100+log(price) transform, eight-decimal common normalization, and
  input content hashes. The minute case has 60 synthetic 390-minute
  sessions, 14:31-21:00 UTC; it tests geometry only. Use SMA5/10 on closes,
  initially flat, USD10m cash, zero costs and risk, and zero/one-share
  targets. The first usable pair seeds state; later usable transitions
  trade; unknown scores hold. Signals execute at the next input open, with
  no final-pulse fill or forced liquidation. Compare decision intent through
  the penultimate pulse and final native holdings and balances separately.
  N100 means 100 fresh independent public runs on one reusable preparation
  per arm, not a 100-candidate sweep. Requalify timing and balance alignment
  on the current ledgr commit without relabelling native evidence.
- **Agreement first.** Qualify each pinned native workflow under D5 before
  timing, then classify its outputs under D2 and D6. The October PMwR 1.3-0
  records show matching decisions, quantities, holdings and balances within
  the declared checks, but different native journal prices. Recheck that
  limitation on the selected versions. A decision-only or classified row may
  report absolute cold and warm workflow clocks with its difference beside
  them; only a same-trades-and-balances row may give a comparable ratio.
  Preserve native prices and accounting. No adapter correction, restamping
  or wider tolerance creates agreement.
- **Clocks.** Use D7's cold public end-to-end and warm public iteration,
  ledgr through public `ledgr_run()`, with five fresh process repetitions
  and the warm arm in its warmed process. Each independent ledgr book has a
  distinct run ID and verified execution. Recompute strategy-dependent
  preparation inside the warm clock and materialize fills, cash, holdings
  and equity inside both clocks. Report median, min and max; apply D8's
  per-engine memory sampling. Before timing, the cut declares the PMwR
  version, warmup, commands and total host budget under D5, D7 and D9.
  Failed, unavailable, censored and unrun rows remain explicit.
- **Record, not gate.** WS3 owns the four attempted rows and links each
  record by bench repository, full evidence commit and record path. The
  record names the measured ledgr commit, pinned engine/environment, input
  hashes, reproduction command, outcomes, clocks and checker result.
  Register its owner and invalidation set in the owning cut; certification
  validates the committed record without running timings. At stage C and
  certification, record rerun or justified reuse under WS13; an undeclared
  changed dependency requires rerun. Missing or non-equivalent peer rows
  retain their status and no ratio, and do not block certification merely
  for that status. Existing evidence-integrity checks remain binding. No
  peer ratio has a pass threshold or opens optimization work; rule 16 and
  no general optimization pass after C remain in force.

**After v0.3.0.** The other five peers, the remaining lanes and the report
proceed in the bench repository under the peer synthesis. The old peer
driver in ledgr retires through Amendment 1's gate, as amended above.

<a id="revision-34"></a>

### Revision 34, 2026-12-21

Stage D includes the [M1 fold state audit](#fold-state-audit) and
[terminal publication spike](#terminal-publication-spike). [Revision 42](#revision-42)
restores the experiment deferred by [revision 40](#revision-40).
Shipping the extraction is optional. WS14 and WS17 remain closed.

<a id="revision-33"></a>

### Revision 33, 2026-12-20

These examples refine H10 in WS10, three of the six research tasks in
WS11 and one existing article in WS12. [Revision 32](#revision-32) still
governs scope, order and release criteria. Cut 48 remains closed, C12a
stays deferred and external peer comparisons stay after release.
[Revision 35](#revision-35) admits one recorded PMwR slice in WS3.
[Horizon](../horizon.md#open) holds the longer-term questions.

<a id="revision-32"></a>

### Revision 32, 2026-12-20

The maintainer accepted v0.3.0 and the release-completion recommendations.
This map replaces only the named scope and sequencing clauses. Earlier
decisions below explain the work already done. The [roadmap dispositions](../ledgr_roadmap.md#next-release-scope-dispositions)
record the cross-release effects.

| Target artifact | Addressed section or group | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| Macro plan | Title, rules 5 and 9, Sections 2, 4 and 7 | amended | [Remaining order](#remaining-order) and [release criteria](#7-release-definition-of-done) for the existing packet |
| Macro plan | Rule 16, WS3, WS14, Section 6 scope of 2026-10-28 and peer timing and publication directions | amended | [WS3](#ws3-peer-benchmark-suite-x4-full-scope) and WS9 retain internal parity, scaling and resource evidence. External comparisons and publication move together. |
| Macro plan | WS4 H10, WS7 M8a and C12b, WS10 C12a and open December affordability choice | superseded | [WS10](#ws10-economics-c11-c12a-u2-x2-design-and-implementation) keeps the economics and requires disclosure and a settlement review |
| Macro plan | WS9 H9 and batching, WS11 U3 and C9 | amended | [WS9](#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc) and [WS11](#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) require evidence before new machinery. C9 waits for CRAN. |
| Macro plan | WS12, WS13 and Section 5 | amended | [Remaining order](#remaining-order) stages E and F, with release-check repair starting in B |
| [Contracts](../contracts.md) | [Affordability](../contracts.md#contract-availability-affordability), [continuous carry](../contracts.md#contract-execution-walk-forward-folds) and [release gates](../contracts.md#contract-verification-release-gates) | unchanged | Those contract groups and the current playbook remain binding. The WS13 amendment is still due. |
| [Ticket authority](tickets.yml) | Packet key, numbering, accepted cuts and evidence | unchanged | [tickets.yml](tickets.yml) |

[Revision 35](#revision-35) (2026-12-21) amends this revision's peer
scheduling: one recorded PMwR slice runs in v0.3.0 from
`blechturm/ledgr-bench`; the other external comparisons and publication
stay after release.

### Earlier decisions

- **A.** Consolidation precedes the strategy API runtime (dense freeze and
  synthesis D3); preparation starts earlier.
- **B.** Inventory proposals accepted as proposed: C13 separate packet; M3
  keep path; H4 per-block decisions; H7 deferred; R4 absorbed by U3 with its
  obligations; D1 and D2 deferred, Q16/Q18 to execution policy.
- **Scope, 2026-10-28:** WS8 stays; economics implementation stays; the full
  peer suite stays, with timings after WS4b and WS8; CRAN-only chores are
  conditional on v0.2.3 becoming the CRAN release.
- **Typed accounting, 2026-10-29:** the maintainer accepted the focused
  synthesis after Type 2 response and Type 1 final review. One wide typed
  ledger, cash authority, lot-derived position authority, one validator and
  replay, the named `inline_summary()` exception and schema-125 refusal bind.
  WS7 then WS8 form one cut after WS4b with one rebuild; WS3 and WS9 verify the
  full-workflow runtime and bounded-memory claims.
- **Typed fold carrier, 2026-10-29:** the maintainer decided that the common
  P1-P5 representation must be typed and cleaned before the execution paths
  are consolidated, not after. The dense oracle is frozen first. WS4a then
  establishes one fixed state/decision/event/diagnostic contract for both
  existing modes; WS4b removes the redundant path against that contract.
  WS7 and WS8 consume the carrier but retain ownership of reader consolidation,
  typed durable storage, schema 125 and removal of accounting-critical JSON.
- **Performance convergence, 2026-10-31:** the maintainer made PMwR a serious
  performance constraint rather than a report-only peer. After the surviving
  v0.2.3 core is measured, WS14 owns one bounded response to the largest
  remaining costs while preserving one execution semantics and ledgr's
  point-in-time, accounting, evidence and reproducibility guarantees.
  Revision 22 supersedes the one-pass limit, not those guarantees.
- **Peer scaling, 2026-10-31:** the observed suite distinguishes process-cold
  setup from the large warm lifecycle cost of every independent book. WS3 now
  measures actual parameter grids, WS9b owns bounded candidate batching, and
  WS14 attributes warm lifecycle and feature preparation explicitly. A
  compiled default remains out of scope unless a measured miss passes the
  named Type 2 escalation.
- **WS4b behavior, 2026-11-01:** the Cut 6 choices are the bar-native
  pulse clock, strict dense completeness, removal of `ledgr_backtest()` and
  structured final-pulse non-execution, plus the Option B rule that a fixed
  basket is the full-membership, always-tradable, never-stale case of the
  canonical substrate. They preserve one execution semantics and do not
  authorize an alternate dense policy or inferred venue clock.
- **Entropy, 2026-11-02:** cleanup rounds kept losing ground because agents
  copy the nearest existing pattern, and per-diff reviews add code but
  rarely remove a layer. Rule 17 enforces the hot-path bans with a
  shrink-only test from the next drafted cut; WS14a reviews the surviving
  core once for deletion and lands one subtraction cut before WS14 measures.
  The documentation gets one editorial pass at the end of the plan (WS12),
  fed by a widened R2 decision. [Revision 44](#revision-44) governs the
  timing of background article moves. The test suite gets the same review
  and its own cut, run with the product
  frozen, after the product cut: the fold-core tests are rebuilt from the
  contracts and retire the old ones only after a mutant comparison shows
  the new suite detects everything the old one did; the rest is pruned.
- **Per-pulse durable records, 2026-11-03:** ledgr is a research
  backtester, so a run keeps what cannot be rebuilt and rebuilds the rest.
  The maintainer accepted the synthesis after a PASS final review:
  pulse-level resume is retired (a crash already restarted at pulse 1), the
  logical decision trace and every explanation stay exactly as today, rows
  are omitted physically only when rebuilt exactly, and no read executes
  strategy code. Routed as WS15 into the ordered WS7/WS8 cut.
- **Post-warmup `NA` in indicator output, 2026-11-04:** an indicator that
  is undefined at a cell says so with `NA`; ledgr discloses it with
  `calculation_non_finite` rather than refusing the run, so authors are not
  pushed toward sentinel values. `NaN` and infinite values still refuse.
  `series_fn` output follows the `fn` path. Routed as a WS12 chore cut.
- **Portfolio transition policies, 2026-11-27:** the maintainer directed
  U2 to cover state-dependent adjustment through the existing strategy
  grammar, U3 to exercise reusable transition functions, and the post-switch
  sweep seed to consider future repeated simulation. No new workstream,
  implementation ticket, model lifecycle or session API is authorized. The
  remaining research ideas stay in the horizon.
- **Test rules in governance, 2026-11-30 (historical proposal):** the test suite grew without
  design because agents write a test per ticket. After the test cut and the
  product cleanup cut, one governance chore codifies the test cut's rules
  (topic files, a named rule per block, fixed oracle kinds, a not-tested
  list, shared fixtures, per-layer budgets, and an agent rule replacing
  "add tests for the acceptance criteria"). Revision 21 replaces the
  proposed per-block metadata and budgets with the plain-suite synthesis
  Section 2; Cut 32 implements that narrower route.
- **Test lanes, 2026-12-02:** the fast lane is also CRAN's set and grows
  with every feature. The test-lanes RFC (two memberships, explicit profile
  failing closed, a binding local ceiling frozen after Cut 29, a CI cost
  report) is implemented by the WS14a governance chore, which becomes a
  small governance cut after the product cleanup cut and before WS14.
  Routed in WS14a. Withdrawn by revision 21.
- **Second test cut, 2026-12-02:** Cut 29 took the suite from 96,764 to
  59,397 lines, and 39 of its 821 blocks detect every registered fault.
  Pruning block by block has reached its floor because each block carries
  its own claim. Cut 29 closes as ticketed. A second test cut, after the
  product cleanup cut and before the governance cut, measures per-block
  coverage once and keeps only a keep-list (the fault cover, the cheapest
  detectors per contract rule group, the end-to-end references and the
  maintainer's named blocks); the rest is deleted by class, and the claims
  view shrinks with it. One confirmation run of the registered faults on
  the kept selection, after the cleanup and before deletion, proves the
  cover; no fault is added. Routed in WS14a. Superseded by revision 21.
- **Plain test suite, 2026-12-03 (revision 21):** Cut 29 closed with the
  suite still above `R/`, and its close showed the cost of the test
  machinery: every CI failure came from it and none found a product bug.
  The maintainer decided: no time gates (times are recorded; the CRAN check
  time is checked before a CRAN submission); ledgr is the product, not the
  test suite; tests compare values and do not read source layout, file
  bytes, printed numbers or code hashes, except the contracted byte formats;
  the test-lanes synthesis is withdrawn. After the Type 2 response argued
  for selective rewrites, the maintainer chose to start from scratch with
  the old suite out of `tests/` as a read-only reference, a pilot first,
  and the test rebuild cut before the product cleanup cut. The
  plain-test-suite synthesis binds the cut. Routed in WS14a.
- **WS14 staged optimization, 2026-12-06 (revision 22):** The maintainer
  directed separate Sharadar and dense measurements, a first bounded pass
  for straightforward measured wins, and reprofiling of both workload
  families before an optional second bounded pass. The second pass requires
  a material measured residual and maintainer agreement on the scope.
- **Cut 31 defect lane, 2026-12-06 (revision 23):** The maintainer kept the
  named defects in WS58 of the product cleanup cut, with their focused
  tests, rather than broadening subtraction or making a separate cut. The
  unchanged-test and unchanged-behavior rules still bind WS57. This change
  does not accept Cut 31 or authorize implementation.
- **WS14 first-pass order, 2026-12-06 (revision 24):** The maintainer put
  the hybrid hash candidate and redundant metadata reads first. Reprofile
  Sharadar and dense separately before cutting bounded history preparation
  or sweep reuse. This routes work only; it does not bind a new hash rule,
  accept a cut or authorize implementation.
- **WS14 binary hash candidate, 2026-12-07 (revision 25):** Advance binary
  DuckDB for review after the default-thread Sharadar comparison. Keep
  DuckDB's default for an owned fresh instance absent an explicit budget;
  honor borrowed settings and leave sweep workers alone. This updates the
  candidate, not the work order or the proof boundary. Rule 4 still ships;
  this does not accept a rule, cut a ticket or authorize implementation.
- **WS14 accepted snapshot hash rule-5 design, 2026-12-07 (revision 26):**
  The maintainer accepted the focused amendment after confirmation and
  the four patches. Cut 33 replaces the one-buffer draft with LDG-3328 and
  adds metadata ticket LDG-3329, serial, before the separate reprofiles.
  No thread override or rule-4 fallback. Rule 4 remains shipped. The cut
  was accepted separately on 2026-12-07 after the cut review and F1-F8.
- **Stored diagnostic trace redesign in scope, 2026-12-12 (revision 27):**
  After the Cut 41 investigation showed what the unscheduled full-history
  run stores, the maintainer said: "okay I am deciding that this redesign is
  in scope for this version. please schedule it in the macro plan". WS17
  owns it. The decision sets scope and order only: the diagnostic-records
  amendment decides the design, and no contract, codec or store change is
  accepted or authorized by this entry.
- **Stopgap for the DuckDB storage fault, 2026-12-12 (revision 28):** Five
  Cut 41 gate windows in a row each lost a slot to the fault. Asked "Draft
  the Roaring stopgap as a one-ticket cut and send that draft to Codex for
  the cut review, to land before Cut 41's timing?", the maintainer answered
  "agreed". Cut 42 owns it. The decision orders the cut; the cut itself is
  accepted separately after its review.
- **Diagnostic-records synthesis accepted, 2026-12-13 (revision 29):** After
  the Type 1 final review (PASS with corrections) the maintainer was asked
  "Do you accept the decision document with my three changes (the two
  memory limits become record-only, and the cache needs your yes first),
  accept it as written, or send it back?" and answered "accepted", read as
  the first option. WS17's design is decided and its cut may be written;
  WS17 takes reserved LDG-3210 over from WS9b. No contract, codec or store
  change ships by this entry; the cut is accepted separately.
- **Disposition refusal gets its own ticket, 2026-12-13 (revision 30):** The
  review of WS17's rounding bound reproduced a product defect through
  `ledgr_run()` (WS17, second related defect). Asked "Do you agree with all
  three recommendations: refuse the overflow case, check the opening
  position against the configuration, and open a separate fix ticket for
  the delisting bug?", the maintainer answered "yes". LDG-3339 is reserved
  for the fix. The other two answers settle open points of the rounding
  bound; its derivation records them and WS17's cut adopts them. Nothing
  ships by this entry.


A, B and the scope answers were accepted with this plan on 2026-10-28. The
typed-accounting and typed-fold-carrier amendments were accepted on
2026-10-29; the performance-convergence and peer-scaling amendments were
accepted on 2026-10-31; the WS4b behavior amendment was accepted on
2026-11-01; the entropy amendment was accepted on 2026-11-02; the
per-pulse durable records routing was accepted on 2026-11-03; the test-lanes routing (revision 19) and the second test cut (revision 20) were directed by the maintainer on 2026-12-02; the plain test suite and the test rebuild cut (revision 21) on 2026-12-03.

## 7. Release definition of done

Apply [revision 32](#revision-32) and its amendments, including [R2](#revision-59)
and [inspection and teaching](#revision-60). Credit closeouts and refresh changed evidence.
The [maintenance](#revision-61) and [reference](#revision-62) reviews add no gates.

- **Product.** Every accepted cut is closed with evidence in `tickets.yml`.
  Retain one execution core, output handler, typed carrier, result reader
  and durable accounting batch. Preserve snapshot verification, causal
  decisions, run-level idempotence, RNG equivalence, exact logical
  diagnostics and explanations without strategy execution on read.
  WS14a, the plain-suite rebuild and WS17 remain closed. Retain the
  contract review, fault-campaign decisions and accepted reasons for
  remaining rule-17 findings.
- **Identity and representation.** Retain the [PARAM-1](#param-1)
  execution and reuse evidence from Cut 54 and [Cut 55 experiment
  evidence](../../../dev/identity/native-boundary.md). Complete the
  sealed snapshot work in [revision 56](#revision-56).
  Verify typed research results and selective reads on a closed copy.
  Verify removal of JSON and the direct `yyjsonr` dependency.
  Refresh affected performance evidence.
- **Indicator correctness.** Close [revision 55](#revision-55) with
  native regressions, MACD readiness, the reclassification witnesses,
  version and non-causal refusals, and verified feature records in the
  new format. Check recovery and valid siblings. Compare each history's
  values, decisions and fills with its own applicable reference. Account
  for identity changes and preparation costs before measurement.
- **Research workflow.** Verify cash refusals and the run-list warning.
  The H10 decision is recorded in [Cut 50](tickets.yml). Resolve material
  findings from the six workflows under the [scope freeze](../ledgr_roadmap.md#scope-freeze).
  Demonstrate the [portable handoff](#ws11-portability) without the original
  path and refusal of mismatched reconstruction without changing results.
  Retain independent [Tier 1 masking evidence](#ws11-mask-1).
  Deliver [reusable R functions](#ws11-helpers) with the accepted identity
  and recovery checks. Complete the [package-wide inspection and reporting
  audit](#ws11-inspection-reporting), deliver its findings table and
  verify the [revision 57 proofs](#revision-57). Record C3 placement and C10 boundary
  decisions and close justified API repairs and the M1 audit. Record
  [both README outcomes and any corrections](#readme-execution-checks),
  the [ownership table and resolution of unexpected writes](#fold-state-audit),
  the [terminal publication spike verdict](#terminal-publication-spike)
  and the outcome of [both research evidence checks](#research-validation).
  Close confirmed defects with regression evidence before freeze.
- **Integrated evidence.** Freeze the v0.3.0 product and formats, rebuild
  the production lake once and verify the resulting stores. Reproduce
  the dense oracle, recorded pin outcomes and v0.2.2 reference or record
  explicit dispositions. Accept the WS3 and WS9 record, including warm
  books, [short-run costs and their disposition](#short-run-costs), real
  grids, read costs, worker budgets and any remaining material costs.
  Check the terminal fixture on the committed candidate.
  Validate [revision 35](#revision-35)'s PMwR record; it sets no
  threshold.
- **Teaching.** Implement [R2](#revision-59), close U1, M5 and H5b, update help and the
  manual and obtain sign-off for any retained M7 plots. Apply the
  [package teaching scope](../ledgr_roadmap.md#teaching-scope) even if
  nothing has been published externally.
  Verify the README, rendered articles, [site and installed discovery](#ws12-diataxis),
  v0.3.0 NEWS and standing claim limits. Pass the maintainer's cold read
  on the executed strategy examples and [portable experiment](#ws12-portability).
  Verify the [inspection examples](#ws12-inspection-reporting), helper
  script and personal package examples and the whole-file
  disclosure. Check the [headline and release copy](#ws13-portability) in rehearsal.
- **Release.** Resolve the WS13 amendment and pass the full rehearsal.
  Verify the whole suite in both debug modes and debug parity, blocking
  lint, package build and checks, Linux, Windows, R floor, minimum
  dependencies, coverage reporting, documentation and registered records.
  No suite time gate. Reconcile [design guidance](#design-consistency), indexes and outstanding
  obligations under the [playbook](../release_ci_playbook.md#release-closeout-design-memory-duties).
  Certify one commit and archive, obtain maintainer approval, promote
  that exact candidate to `main` and `v0.3.0` and verify publication.
