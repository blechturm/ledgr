# Maintainer decisions, 2026-12-31

Role: record. The maintainer's messages to the release lead, verbatim, in
order. Numbering continues from `maintainer_decisions_2026-12-30.md`.

# Twenty-eighth message to the release lead: reads driver closed, Codex priorities, planning commit (2026-12-31, about 10:49)

Three decisions following your morning checkpoint.

1. Reads driver — close without a sixth correction round.

I accept the residual limitation as described. The existing inventory check is sufficient, provided that its failure prevents subsequent consumption and the validated manifest remains unchanged.

Record the limitation and the required execution order in the night sheet. Do not duplicate the check across the three consumers. Reopen only if evidence emerges that the prescribed execution path can bypass this protection.

2. Codex allocation — approved with revised priorities.

Retain today's 11-point budget, the maximum of three concurrent sessions and the existing model allocation and escalation policy.

Proceed in this order.

1. Operator-held-input driver confirmation, Astra high.
2. Observer driver simplification, real-process exercise and independent confirmation, Sol.
3. WS136 scratch render, ahead of the general documentation refresh, so I can provide visual acceptance promptly.
4. Lint cleanup, with Luna for mechanical edits and Astra for equivalence verification.
5. Cut 74 implementation.
6. Remaining stale vignette updates.

Protect sufficient capacity for the campaign night-sheet wiring in parallel with these priorities. It is now a critical-path dependency and should not be left to whatever capacity happens to remain.

Continue running deterministic qualification work independently of active Codex sessions wherever practical.

I also approve the proposed Claude conservation measures, including reserving Fable for difficult correctness questions.

3. Incorporate planning commit "ac2826fd7".

Please incorporate the remaining planning commit into integration, preserving its authorship where possible. It complements "d5719b543" and covers the proposed convergence criteria for discretionary review, the philosophical foundations and the dual adversarial objectives of correctness and simplicity.

This is planning material for the v0.3.1 process review. It creates no additional v0.3.0 implementation, investigation or review obligation.

Standing requirements

All existing governance, agent responsibilities, independent review requirements, qualification gates, evidence obligations and scope-freeze restrictions remain unchanged. The reads-driver disposition accepts only the specific residual limitation described above.

Please proceed accordingly and record these decisions in the usual place. No additional administrative work is requested.

**Release lead's note.** The limitation in decision 1, as put to the
maintainer: an interrupted manifest build can leave a manifest without its
digest; the inventory step refuses that state; the reads, counts and
reconstruction steps would consume it (fifth confirmation at `0a28bd0df`).
Decision 3 done: `integration/v0.3.0` fast-forwarded to `ac2826fd7`, the
maintainer's own commit, unchanged.

# Twenty-ninth message to the release lead: Claude allocation until Sunday's reset (2026-12-31, about 10:57)

I have reviewed our remaining Claude allowance following yesterday's final Fable reset. We have sufficient capacity to retain Fable selectively through Sunday's weekly reset.

Current allowance, December 31 at 10:55

- Claude weekly allowance, all models — 76% remaining.
- Fable allowance — 93% remaining.
- Weekly reset — Sunday, January 3 at 14:00 Vienna time.
- No further discretionary Fable resets available.

1. Revised model allocation, effective immediately

- Release coordinator — Opus. I will switch this session myself.
- WS3/WS9 — Fable. Remain on Fable for the technically demanding campaign preparation, parity work, private-data boundaries and measurement operations.
- Exceptional independent reviews involving material economic correctness or difficult architectural questions may use Fable where justified under the existing allocation policy.
- Routine independent reviews and delegated execution continue through Codex under the existing model allocation and escalation policy.

2. Claude consumption targets

Until Sunday's reset, target a combined daily consumption across all Claude sessions of approximately:

- 20 percentage points of the weekly all-model allowance.
- 25 percentage points of the weekly Fable allowance.

These are simultaneous consumption targets across the entire account. They leave a contingency for unexpected findings and correction work.

Retain the efficiency measures already introduced, including concise reporting, file-based review handovers, bounded delegation, event-driven coordination and independent execution of deterministic scripts without continuous agent supervision.

WS3/WS9 should remain available for its assigned technical responsibilities but avoid unnecessary activity between actionable tasks.

I will provide updated usage readings at the morning checkpoints. We will reassess allocation against actual consumption tomorrow.

3. Codex budget unchanged

The existing Codex budget, three-session concurrency limit, slot allocation, model selection and escalation rules remain in force through the January 6 reset. The improved Claude position does not authorize an increase in Codex consumption.

4. Governance unchanged

All existing agent responsibilities, decision rights, independent review requirements, correction-round authorization rules, private-data restrictions, qualification obligations and scope-freeze provisions remain unchanged.

This is a resource-allocation adjustment only. Please incorporate it into the existing coordination record without creating additional reporting machinery.

# Thirtieth message to the release lead: fourth correction round on the operator-held-input drivers (2026-12-31, about 11:03)

I authorize the bounded fourth correction round as proposed.

The universe-definition mismatch represents a credible risk to the economic validity of the campaign. An otherwise successful measurement on the wrong universe would constitute invalid evidence.

Authorized scope

- Introduce one shared universe-definition check, called by both the walk-forward and private-grids drivers before any measurement clock starts.
- Verify both the instrument list and the membership rule against the independently prepared reference run.
- Refuse real inputs without the required reference run.
- Preserve the existing separation between reference-run preparation and the input being verified.

Include focused witnesses demonstrating that:

- The intended study definition passes.
- An identical instrument list with the membership rule removed is refused.
- An identical instrument list with a materially different membership rule is refused.

Use one Sol implementation session and one independent Sol confirmation, within the existing Codex budget and slot allocation. Keep the night-sheet wiring allocation intact.

Leave the opening-clock finding disposition unchanged.

This is an appropriate application of validation at a trust boundary. Do not extend the correction into repeated downstream validation, additional infrastructure or unrelated hardening.

All existing qualification requirements, private-data restrictions, governance and scope-freeze provisions remain unchanged. Any further correction round returns to me under the existing rules.

**Release lead's note.** The proposal answered here: the third confirmation
at `040b01814` was NOT CONFIRMED (no leak in 103 consoles; the walk-forward
driver compared the declared instrument list with runs executed from the
same declaration). With a membership rule, an experiment's instrument list
is every instrument of the snapshot and the rule is recorded apart from it,
so a check of the list alone passes a dropped rule. The grids driver has
the same gap by the release lead's own reading; the checker did not report
it. The opening-clock finding (the read path starts its opening clock
before the universe check, refuses all the same) stays as it is.

# Thirty-first message to the release lead: benchmark consolidation planning commit (2026-12-31, about 12:02)

Please incorporate planning commit "e83798207" from "plan/v0.3.1-safeguard-review" into "integration/v0.3.0", preserving authorship where possible.

The amendment establishes a benchmark infrastructure consolidation initiative across v0.3.x, beginning with a deliberately bounded investment in v0.3.1.

The objectives are to:

- Develop permanent representative benchmarks alongside substantial new research capabilities.
- Consolidate reusable infrastructure across ledgr, ledgr-bench and ledgr-research while preserving their respective responsibilities.
- Establish measurement methods and rehearse workloads during development, reducing late-stage release preparation.
- Maintain longitudinal performance evidence across releases and progressively retire redundant benchmark implementations.

The initial v0.3.1 scope is limited to one reusable PIT fundamentals benchmark and the adaptations necessary to support it. Broader consolidation proceeds incrementally in subsequent releases.

This is exclusively forward-looking planning work.

It changes no v0.3.0 product scope, campaign obligation, qualification requirement, evidence-reuse rule, publication requirement or existing authorization. It creates no additional implementation, investigation or review work for the current release.

Please incorporate the commit into the existing planning record and continue the current release work as scheduled. No separate administrative workstream is required.

**Release lead's note.** Done: `integration/v0.3.0` fast-forwarded to
`e83798207`, the maintainer's own commit, unchanged.

# Thirty-second message to the release lead: private drivers, observer driver, budget decision 3, Cut 65 (2026-12-31, about 12:12)

Decisions 1–4 approved, with the following dispositions.

1. Private drivers — option B approved.

Retain the two driver sets side by side for v0.3.0. Authorize one bounded Sol implementation round incorporating the five previously authorized corrections into the private set, followed by one independent confirmation. Preserve the universe-definition check and all existing private-data safeguards.

Leave broader consolidation to the v0.3.x benchmark infrastructure initiative.

2. Observer driver — approved.

I accept the simplified driver at "54c909196" as it stands, including its documented residual detection limitation and the operator's manual post-run check.

Authorize WS3/WS9 to conduct one trial of the qualification program and the proposed 15-minute exclusive observer control attempt, subject to the existing host, restoration and evidence conditions. Any failure returns to me before another attempt.

I will confirm the host availability separately.

3. Campaign budget — decision 3 approved.

Accept the proposed deferral of dedicated isolated worker-phase measurements and the associated optimization investigations to Horizon.

Remove the six-minute startup allocation from night 2, provided the retained grid measurements cover the required end-to-end worker evidence. If the existing end-to-end startup observation remains necessary, retain that observation and adjust the booking accordingly.

Preserve worker scaling, economic and RNG equivalence, concurrent memory evidence, overlap, staged-copy measurement and its existing referral rule, supported worker guidance and all applicable materiality investigations and confirmation requirements.

An unmeasured dispatch cost remains unresolved. No conclusion of immateriality or change to dispatcher defaults follows.

Retain the existing provisional campaign allowances and the approximately 60 minutes of apparent headroom until the representative rehearsal establishes the actual costs. Neither campaign night is authorized by this decision.

4. Cut 65 — accepted.

I accept Cut 65 at "661c93258", covering WS127, LDG-3450 and LDG-3451, on the independent review and combined q12 qualification record.

Retain the original performance record and my previous cost disposition. Proceed with integration and formal closure in the register. Complete the previously owed integrated revalidations as scheduled.

WS136 remains subject to its separate visual acceptance.

All existing governance, substantive qualification requirements, scope restrictions and resource budgets remain unchanged except for the expressly approved measurement deferrals above.

**Release lead's note on decision 1.** The five rounds missing from the
private set at `6e6f9ed68`, checked by ancestry: grids third round
(`c2a996ea5`), dispatcher third round (`5ab286e6b`), reads family third,
fourth and fifth rounds (`6873bf9f4`, `8edc50d14`, `0a28bd0df`). Each of
their findings is ported or stated as not applicable with its reason; no
measurement clock moves; all private rows, the grids included, wait for
the confirmation.

# Thirty-third message to the release lead: budget decisions 2, 4, 5 and 6, Cut 65 clarification (2026-12-31, about 12:19)

I approve budget decisions 2, 4, 5 and 6 as follows.

**2. Private memory record**

Keep the private memory record in night 1, conditional on successful observer qualification, valid registration and satisfaction of all existing prerequisites before the night's authorization.

Otherwise move it to the reserve night. Retain all five binding memory limits and existing fallback requirements.

**4. Reconstruction workspace**

Approve the proposed amendment to the macro plan, obligation 24 and Q11.

Retain both realistic ledger sizes, both workflows, repetitions, exact reconstruction checks, large cold reads, lifetime process memory peaks and retained output sizes.

Defer independent proof of chunk-bounded reconstruction workspace. Make no bounded-workspace claim for v0.3.0 and preserve this question in Horizon for future investigation.

**5. Noise margin**

Approve option B, with one reporting clarification.

Use twice the absolute deviation of that night's same-build calibration ratio from unity, with a minimum margin of 2.1%, exclusively for calibrated, ungated cells whose baseline median is at least 1.5 seconds.

Report the measured ratio, spread and applied margin. Use wording such as “difference within the measurement resolution” rather than an unqualified “no difference”.

This convention establishes no statistical equivalence. Preserve calibration validity checks, reinstatement rules and all existing binding thresholds. Shorter and uncalibrated cells retain numerical reporting without a no-difference conclusion.

**6. Schur comparison**

Approve the fold-only `t_engine` clock as proposed. Retain the separate full-run measurement, disclose the clock's resolution and its distinction from the historical wrapper, and preserve the complete economic qualification, confirmation and referral requirements.

**Cut 65 clarification**

Retain the integrated functional revalidation specified in the proposal. My previous acceptance of the original descriptive performance measurement without a correction-related repeat remains in force. Please distinguish these obligations in the register and flag any separate requirement for another performance measurement.

**Standing conditions**

These decisions settle the remaining four budget questions. Preserve the existing provisional allowances pending representative rehearsal and confirmation of reserve capacity. Neither campaign night is authorized by this message.

All other qualification requirements, governance, resource limits and scope restrictions remain unchanged.

**Release lead's notes.** The Cut 65 proposal names no further performance
measurement: "Repeat on the integrated pin" is functional, and its one
paired performance record was due before close and is accepted. The
register says so now. On decision 3 of the thirty-second message: the
release lead had described it as the worker start-up measurements only,
while the paper's decision 3 also proposes deferring other internal
attribution. Only the worker-phase and job-size deferrals are installed;
the others are back with the maintainer.

# Thirty-fourth message to the release lead: remaining deferrals of budget decision 3, observer attempt, night 1 priority (2026-12-31, about 12:23)

I approve the remaining non-workspace deferrals under budget decision 3 as proposed in the consolidated amendment.
Move the following detailed investigations to Horizon:

* Exact internal short-book, transaction, checkpoint and feature-persistence timings.
* Exhaustive interruption experiments around every individual internal commit boundary.
* Fine-grained sweep and fold phase attribution.
* Exact worker transport bytes and individual action-column usage.
* Detailed internal reader, proof-cache, decoder and promotion measurements.
* Exact repeated feature-work accounting across overlapping windows.

Preserve representative profiles, existing feasible operation counts, all binding performance and memory gates, economic correctness, worker parity, user-facing timings, and all existing durability, interruption, recovery, retry and refusal requirements.
Retain the obligation to explain and disposition material regressions. Where a deferred investigation becomes necessary to resolve an actual correctness finding or establish a substantive qualification requirement, bring it back to me with the specific evidence gap and smallest credible remedy.
No conclusion about achievable optimization savings or the safety of removing internal operations follows from these deferrals.
Please consolidate the deferred investigations into existing Horizon entries wherever appropriate. No additional v0.3.0 instrumentation or administrative workstream is requested.
I acknowledge the successful observer trial and the explanation of its short duration. Proceed with preparations for the authorized exclusive qualification attempt. I will confirm host availability separately.
Prioritize night 1 readiness and prepare the proposed partial rehearsal for tonight. Preserve the existing authorization requirements for the rehearsal and campaign nights, all governance rules, resource budgets and the scope freeze.

# Thirty-fifth message to the release lead and WS12: WS136 editorial review, changes requested (2026-12-31, about 12:55)

Verbatim; its section headings are one level lower here.

Coordinator and WS12,

I have completed my editorial review of the WS136 scratch render, including the overview, focused completion, full summary and exceptional cases.

**My disposition is CHANGES REQUESTED. I am withholding visual acceptance of WS136 pending a bounded implementation assessment.**

The current implementation is a substantial improvement, and several elements should be retained. However, the visual review has identified meaningful usability issues that I would like us to address before publication wherever proportionate.

Please hold WS136 integration and closure for now. Independent release work may continue under the existing coordination rules.

### 1. Overall design direction

The organising principle should be progressive disclosure. Each view serves a distinct research purpose.

| View | Research question |
|---|---|
| `print(bt)` | How did my strategy perform, and should I be concerned? |
| `summary(bt)` | What are the financial and statistical characteristics of the result? |
| `summary(bt, what = "completion")` | Did the backtest cover the requested period, and what interrupted it? |
| Focused technical summaries | How were the results produced, and which assumptions and policies applied? |
| `ledgr_results()` | Where can I access the underlying research data? |

The package should remain unusually transparent without requiring researchers to read a technical audit report after every backtest.

The layouts below express my preferred direction. They are editorial mockups. All values, labels and availability states must remain grounded in actual product semantics.

### 2. Default print

The current overview still contains too much routine technical information while omitting two of the most frequently consulted financial metrics, annualized return and Sharpe ratio.

### Completed run

```text
first_run | DONE
2018-01-01 to 2022-10-28 UTC

Initial Equity      $10,000.00
Final Equity        $18,764.75

Total Return             87.65%
Annualized Return        13.43%
Max Drawdown             -7.08%
Sharpe Ratio              1.92

Closed Trades           728

16 cash refusals (insufficient_cash)
Economic events not supplied. Returns may omit distributions.
Price basis undeclared. Distributions may be counted twice.

First cash refusal:
  ledgr_run_explain(bt, "DEMO_08", "2020-04-22")

Use summary(bt) for metrics and evidence.
```

### Incomplete run

```text
held-stopped | INCOMPLETE

Requested    2020-01-01 to 2020-01-04 UTC
Valued       2020-01-01 to 2020-01-02 UTC

Valuation stopped on 2020-01-03.
No permissible price for AAA (valuation_horizon_exhausted).

Performance through last valuation

Initial Equity         $120.00
Final Equity           $120.00

Total Return              0.00%
Annualized Return      withheld
Max Drawdown              0.00%
Sharpe Ratio           withheld

Closed Trades             0

Annualized metrics withheld because the run stopped early.
Economic events not supplied. Returns may omit distributions.

Use summary(bt, what = "completion") for details.
```

### Design decisions

- Retain the run ID and completion status at the beginning, subject to existing mandatory warning precedence.
- Group capital, performance and activity using whitespace.
- Align decimal points. Integer counts align at their implied decimal position, leaving fractional positions empty.
- Use two decimal places for headline percentages and Sharpe, appropriate currency precision, and integer formatting for counts.
- Preserve full numerical precision in stored and programmatically accessible results.
- Retain material warnings, economic disclosures and actionable diagnostic routes.
- Suppress routine zero-count warnings where the distinction between zero and unavailable remains unambiguous.
- Move routine execution, sizing and calendar configuration details out of the default print.

The proposed initial-equity presentation deserves particular attention. One existing capture shows opening cash of $100, final equity of $120 and a total return of 0%. The calculation is correct because the portfolio already owns $20 of securities. The presentation invites an incorrect interpretation.

Establish the correct initial-equity basis before changing the label or value. Preserve access to opening cash and existing opening positions.

Annualized return and Sharpe must use the existing metric calculations and admissibility rules. Assess whether they can be obtained without material additional reads, recomputation or performance cost.

### 3. Focused completion

The requested-versus-achieved table is one of the strongest improvements in WS136. Retain the underlying design.

However, I found `Performance: complete`, `Performance: incomplete` and `Performance: unavailable` confusing. Even as the maintainer, I had to investigate what the field was communicating.

The requested and valued windows already convey most of that information. Exceptional circumstances should be explained directly.

### Completed run

```text
first_run | DONE

UTC          From          Through
Requested    2018-01-01    2022-10-28
Valued       2018-01-01    2022-10-28

Last Fully Valued    2022-10-28
Last Executed        2022-10-27

16 cash refusals (insufficient_cash)

First cash refusal:
  ledgr_run_explain(bt, "DEMO_08", "2020-04-22")

See ledgr_results(bt, "diagnostics") for details.
```

### Incomplete run

```text
held-stopped | INCOMPLETE

UTC          From                   Through
Requested    2020-01-01 16:00:00    2020-01-04 16:00:00
Valued       2020-01-01 16:00:00    2020-01-02 16:00:00

Last Fully Valued    2020-01-02 16:00:00
Last Executed        unknown

Valuation stopped
  Time               2020-01-03 16:00:00 UTC
  Reason             valuation_horizon_exhausted
  Affected IDs       AAA
  Affected Exposure  $20.00
  Exposure Basis     Last accepted close (gross)

Annualized return, volatility and Sharpe ratio withheld.

See ledgr_results(bt, "diagnostics") for details.
```

### Completion evidence unavailable

```text
run_id | DONE

Completion evidence unavailable.
Coverage of the requested period cannot be verified.
```

Preserve the distinction between successful execution, complete valuation coverage, incomplete valuation coverage and unavailable evidence.

Further expectations:

- Remove redundant empty stop-related fields on completed runs.
- Preserve meaningful intraday timestamps and exact endpoints.
- Retain machine-readable reason codes alongside understandable explanations.
- Replace “achieved prefix” with researcher-facing wording wherever semantically accurate.
- Explain explicitly when no portfolio valuation was possible.
- Preserve all existing distinctions between zero, unavailable, unknown and withheld.
- Establish whether `Valued` accurately describes every existing achieved-window case before adopting it.

### 4. Full summary

I would like `summary(bt)` to become a compact financial and statistical report, with technical evidence available through focused views.

### Completed run

```text
first_run | DONE
2018-01-01 to 2022-10-28 UTC

Performance
  Initial Equity              $10,000.00
  Final Equity                $18,764.75

  Total Return                    87.65%
  Annualized Return               13.43%
  Max Drawdown                    -7.08%

Risk
  Annualized Volatility            6.67%
  Sharpe Ratio                     1.923
  Risk-Free Rate                   0.00%

Trading
  Closed Trades                  728
  Win Rate                        31.73%
  Average Trade                   $9.13

Exposure
  Time in Market                  98.41%
  Final Invested Exposure         98.60%

Annualization: 252 periods/year (US equity daily)

Warnings
  16 cash refusals (insufficient_cash)
  Economic events not supplied. Returns may omit distributions.
  Price basis undeclared. Distributions may be counted twice.

First cash refusal:
  ledgr_run_explain(bt, "DEMO_08", "2020-04-22")

Further details:
  summary(bt, what = "completion")
  summary(bt, what = "actions")
  ledgr_results(bt, "diagnostics")
```

### Incomplete run

```text
held-stopped | INCOMPLETE

Requested    2020-01-01 to 2020-01-04 UTC
Valued       2020-01-01 to 2020-01-02 UTC

Valuation stopped on 2020-01-03.
No permissible price for AAA (valuation_horizon_exhausted).

Performance through last valuation
  Initial Equity                 $120.00
  Final Equity                   $120.00

  Total Return                      0.00%
  Annualized Return             withheld
  Max Drawdown                      0.00%

Risk
  Annualized Volatility         withheld
  Sharpe Ratio                  withheld
  Risk-Free Rate                    0.00%

Trading
  Closed Trades                    0
  Win Rate                      unavailable
  Average Trade                 unavailable

Exposure
  Time in Market                 100.00%
  Final Invested Exposure         16.67%

Annualization: 252 periods/year (US equity daily)

Warnings
  Annualized metrics withheld because the run stopped early.
  Economic events not supplied. Returns may omit distributions.

Further details:
  summary(bt, what = "completion")
  summary(bt, what = "valuation")
  summary(bt, what = "actions")
  ledgr_results(bt, "diagnostics")
```

The summary should avoid unnecessary repetition and retain sufficient information to interpret financial results correctly. Mandatory assumption warnings and material limitations must remain prominent, including those required before any reported return.

I would like the following technical details moved into appropriate focused views wherever existing interfaces permit:

- Execution conventions and fill timing.
- Quantity increments and rounding.
- Sizing coverage and detailed sizing evidence.
- Detailed valuation and history policies.
- Detailed completion evidence.
- Corporate-action policy records.

**No existing evidence may become inaccessible.** Establish where every displaced item remains available and how a researcher discovers it. If this requires a new public interface or a substantial architectural change, identify that separately for my decision.

### 5. Requested bounded assessment

Coordinator, please coordinate one focused implementation assessment with WS12's editorial input.

Group the assessment into three independently decidable packages.

**A. Presentation and terminology**

- Numerical formatting and decimal alignment.
- Semantic grouping.
- Clearer wording and removal of redundant display elements.
- Focused completion refinements.

**B. Financial overview**

- Initial equity and its correct calculation basis.
- Annualized return and Sharpe ratio.
- Simplification of the default print while retaining required disclosures.

**C. Financial summary and technical evidence**

- Restructuring `summary(bt)`.
- Relocating technical evidence through existing interfaces.
- Identifying any genuinely missing focused access routes.

For each package, provide:

1. What can be accomplished by changing presentation alone.
2. Any additional reads, calculations, public interfaces or changes to returned objects required.
3. The affected contracts, acceptance lines and existing test expectations, with proposed amendments.
4. The performance implications and whether previous qualification or campaign evidence would be affected.
5. The smallest sufficient implementation, estimated effort, review and qualification requirements, and effect on the critical path.
6. Your recommendation for v0.3.0 versus v0.3.1.

My preference is to implement A and B in v0.3.0 where technically proportionate, and as much of C as can be achieved cleanly using existing infrastructure.

Please assess the actual cost before recommending deferral.

### 6. Scope and qualification boundaries

This message authorizes the assessment. Implementation beyond the accepted WS136 scope requires my subsequent disposition.

All substantive qualification requirements remain unchanged.

In particular:

- Preserve economic semantics, metric calculations, annualization rules and performance admissibility.
- Preserve all material disclosures, evidence accessibility, refusal behaviour and diagnostic discoverability.
- Preserve offline printing, live-versus-reopened consistency, supported terminal widths and replay requirements.
- Preserve all existing performance gates, independent review requirements and combined qualification.
- Identify any previous evidence whose applicability would need reconsideration.
- Bring changes to existing test expectations to me through the established process.
- Retain the existing division of responsibilities between product implementation, coordination and WS12.
- No new formatting framework, mandatory dependency, configurable precision system or unrelated cleanup.

Additional statistics such as turnover, profit factor and average winning and losing trades are future product questions. Terminal styling and optional colour can also wait for v0.3.1 or later.

Please keep the assessment proportionate to a console presentation refinement, reuse the existing gallery and evidence wherever possible, and respect the current Codex budget and concurrency limits.

WS12 should hold the affected production documentation refresh until the presentation is settled. A revised scratch render will be needed for my visual acceptance if the implementation changes.

**The objective is to publish a coherent, researcher-friendly console experience with v0.3.0 while retaining ledgr's full standard of correctness and auditability.**

Please return one consolidated assessment with a recommended implementation boundary and the resulting release forecast.

# Thirty-sixth message to the release lead and WS12: WS136 amendment approved, tonight's two windows (2026-12-31, about 13:05)

Verbatim.

Coordinator and WS12,

I have reviewed the WS136 assessment at "b9f6786f8" and accept the recommended implementation boundary.

1. WS136 implementation approval

I authorize A, B and C1 for v0.3.0, implemented together as one bounded amendment to the existing Cut 72 presentation scope.

- A — Presentation and focused completion. Implement the proposed formatting, decimal alignment, terminology, grouping and completion-view refinements.
- B — Financial overview. Implement initial equity, annualized return and Sharpe ratio, together with the proposed simplification of the default print.
- C1 — Financial summary. Restructure "summary(bt)" into the financial report we discussed, using existing focused views for displaced technical evidence and retaining the two-line execution block.

C2 is deferred to v0.3.1. Please record the proposed "summary(bt, what = "execution")" selector in the forward planning record. No implementation or further investigation is required for this release.

I accept the estimated additional day on the critical path. This is a meaningful improvement to one of the most frequently encountered surfaces of the package.

2. Decisions on the assessment

I accept the coordinator's proposed departures from my editorial mockups:

- Initial equity uses the first valued pulse, consistent with the total-return calculation. Opening cash is displayed separately when it differs.
- Interruption wording follows the recorded stop reason, with a neutral fallback where necessary.
- Material disclosures concerning stale or frozen valuations, assumed knowledge times and other economic limitations remain prominent.
- Inconsistent calendar warnings apply equally to the overview when annualized metrics are displayed.
- Missing completion evidence is explicitly disclosed, with existing metric admissibility rules unchanged.
- Zero cash-refusal counts may be silent. Unavailable evidence remains explicit.
- Execution clock and quantity-step policy remain in the financial summary until an appropriate focused view exists.

The existing assumption-warning precedence remains in force.

3. Two additional requirements for the implementation

Initial-equity semantics

Please document precisely that initial equity represents portfolio equity at the first recorded valuation and constitutes the denominator of total return. Depending on the simulation, this can differ from wealth immediately before execution begins.

Use the existing calculation basis consistently throughout the overview and summary. No new economic calculation or alternative definition.

Net printing cost

The preliminary estimate of an additional 70 ms on a 450 ms print represents approximately 16%. Removing routine sizing, schedule and calendar reads may recover some of that cost.

Once implemented, please perform a modest before-and-after measurement on the existing representative fixture, covering the net cost of the revised overview and full summary.

Reuse existing measurement infrastructure. This is a descriptive assessment to inform acceptance. It creates no additional benchmark framework, campaign obligation or performance gate. Bring any material unexpected regression to me.

4. WS12 editorial work

WS12, please pick up update 79 and proceed with the requested editorial contribution.

In particular:

- Supply researcher-facing wording for each supported stop reason and evidence state.
- Confirm that the proposed focused evidence routes are discoverable and accurately described.
- Check consistency of terminology across the overview, financial summary, focused completion view and documentation.
- Preserve the distinction between incomplete coverage, unavailable evidence, withheld metrics and genuinely unavailable calculations.
- Prepare the revised scratch render once the implementation is ready, using genuine installed package output.

The intended hierarchy remains overview → financial report → focused investigation.

The affected production documentation refresh remains held until visual acceptance. Preserve the single planned production render.

5. Governance and qualification

This is authorization to implement the assessed amendment. WS136 visual acceptance remains outstanding.

Please proceed through the existing governance process:

- Record the bounded Cut 72 amendment and affected contract changes.
- Bring the exact test expectation changes to me for disposition before merge.
- Preserve every substantive economic, persistence, disclosure and evidence assertion.
- Retain the proposed new witnesses, including opening positions, each stop category, absent valuations, unavailable evidence and equality with the existing metric calculations.
- Preserve offline printing, live-versus-reopened consistency, supported terminal widths and replay requirements.
- Complete the independent review, revised scratch render, my visual acceptance and the required combined qualification on both platforms.
- Preserve all existing performance gates, campaign requirements and evidence-applicability rules.

The existing Cut 65 acceptance stands.

Please plan the campaign against the final candidate. Running night 1 before WS136 integrates remains a fallback requiring a separate decision from me.

No further expansion of v0.3.0 scope is authorized. The existing Codex budget, concurrency limits, model allocation and agent responsibilities remain unchanged.

6. Tonight's exclusive windows

I authorize both proposed bookings for tonight, December 31, Vienna time.

21:30–21:45 — Observer qualification

- One attempt under the approved protocol.
- Existing host, power-plan, affinity and restoration requirements remain in force.
- Any failure returns to me before another attempt.

22:00 — Five-row campaign rehearsal

- Authorized for the proposed five rows, with an expected duration of 90 minutes and a hard booking limit of three hours, ending no later than 01:00 on January 1.
- Proceed only when the applicable prerequisites and host checks are satisfied.
- Preserve the distinction between rehearsal and binding qualification evidence.
- Record actual elapsed time, preparation overhead, outstanding measurement gaps and implications for the campaign budget.

Coordinate both windows through the established numbered updates, suspend competing work during exclusivity and verify restoration at hand-back.

Neither booking authorizes a binding campaign night or a relaxation of any existing requirement.

Please proceed and include the revised implementation schedule, rehearsal findings and updated critical path in the next checkpoint.

# Thirty-seventh message to the release lead: bounded profiling of print and summary (2026-12-31, about 13:16)

Verbatim.

Please extend the already authorized WS136 before-and-after performance assessment with a small, bounded profiling exercise.

The default backtest print is one of the first interactions a new researcher has with ledgr. Its responsiveness deserves attention alongside its presentation.

The preliminary measurement of approximately 450 ms on the existing fixture, with another 70 ms estimated for annualized return and Sharpe, warrants understanding where that time actually goes.

1. Bounded assessment within WS136

Please cover two existing workloads:

- The genuine Quickstart backtest, representing the new-user experience.
- The existing 5,000-pulse, 20-instrument, 9,997-fill measurement fixture.

For both, distinguish first and subsequent calls to "print(bt)" and "summary(bt)", before and after the revised implementation. Where convenient, include the cost of reprinting an already materialized summary as a reference.

Obtain a lightweight component-level breakdown covering, as far as readily measurable:

- Connection management and snapshot verification.
- Headline equity metrics.
- Accounting replay for the closed-trade count.
- Diagnostic validation and cash-refusal retrieval.
- Corporate-action and valuation evidence.
- Sizing and schedule evidence.
- The additional annualized return and Sharpe calculations.
- Actual formatting and console output.

Use existing profiling facilities, separate diagnostic passes where necessary and the existing measurement fixtures. Approximate attribution is sufficient for this purpose.

Please specifically investigate whether the revised overview can reuse equity data already being read, and whether removing routine disclosures from the overview also eliminates their underlying reads.

Keep the exercise proportionate. If individual components cannot readily be isolated, report that limitation. Do not build instrumentation to obtain every figure.

2. Implementation boundary for v0.3.0

Within the authorized WS136 amendment, prefer straightforward reuse and avoidance of demonstrably redundant work where this requires no architectural change.

Preserve the existing metric kernels, validation boundaries, economic semantics, evidence availability and refusal behaviour.

Any material unexpected regression, broader optimization or change to a correctness boundary comes back to me for disposition.

Do not introduce a new cache, persisted summary, accounting implementation, storage format or benchmark framework within this cut.

3. Horizon — result presentation and read efficiency

Please record the following opportunities together in Horizon for assessment alongside the planned v0.3.1 review of redundant defensive programming and repeated work.

Accounting replay for headline statistics

The current overview retrieves accounting events and invokes the accounting replay machinery to establish a single closed-trade count. Investigate whether an authoritative result already established during execution can be reused, preserving exact trade semantics for partial closures, reversals, opening positions and corporate actions.

Shared equity retrieval

Investigate consolidating overlapping equity reads across headline metrics, valuation evidence, sizing evidence and financial metrics.

Proportionate diagnostic retrieval

Assess the cost of establishing diagnostic coverage and retrieving refusal counts for routine overview requests. Preserve every substantive integrity guarantee while investigating opportunities to reuse valid evidence.

Lightweight result presentation

Assess whether the separation of computation and offline presentation already used by materialized summaries could inform a lightweight reusable overview. Explicitly consider invalidation, reopened stores, consistency and memory costs before proposing an implementation.

User-facing latency

Consider including the responsiveness of common interactive result operations in the future benchmark infrastructure consolidation.

These are investigation candidates without an implementation commitment. Prioritize them by measured cost, researcher impact and maintenance burden.

4. Governance and qualification

This is a small extension of the existing descriptive WS136 measurement.

- No new performance gate or binding latency target.
- No relaxation of existing qualification requirements or evidence obligations.
- No additional mandatory review round.
- No expansion of the campaign or new exclusive measurement window.
- No change to agent responsibilities, concurrency limits or the existing resource budget.

Please include the findings and recommendations in the WS136 implementation report and bring any decision-worthy finding to me with the revised visual review.

The objective is to understand the cost of the new-user experience, capture inexpensive improvements where justified and leave larger architectural work for a properly evidenced future decision.

# Thirty-eighth message to the release lead: feasibility of the closed-trade count without replay (2026-12-31, about 13:20)

Verbatim.

Please include one additional bounded feasibility question in the already authorized WS136 print profiling exercise.

1. Closed-trade count

My review of the qualified implementation identified an apparent opportunity to avoid redundant computation.

- "R/fold-loop.R:680–682" already records the exact closing quantity, opening quantity and realized closing P&L for each applied fill.
- "R/output-handler.R:692–701" retains the fill-leg projection for in-memory sweep candidates.
- The durable backtest path persists the ledger events without retaining those aggregate trade statistics.
- "R/backtest-results.R:502–563" subsequently retrieves all accounting event columns and invokes the accounting replay machinery to establish the single closed-trade count displayed by "print(bt)".

Execution diagnostics also retain position information before and after fills, including the compactly encoded clean-fill cases.

Please establish two things within the existing profiling exercise:

1. How much of the observed printing cost is attributable to retrieving, preparing and replaying accounting events for the closed-trade count?
2. Can the exact count be obtained from already persisted, validated information through an existing read path or a narrow database aggregation, without reconstructing the entire accounting state?

One hypothesis worth examining is whether the direction of a fill relative to the existing position establishes the presence of a closing leg. The lot-accounting implementation already contains a related invariant at "R/lot-accounting.R:284–300".

Treat this as a hypothesis requiring verification. The canonical accounting kernel remains authoritative.

Consider opening positions, partial closures, multiple lots, reversals, fractional quantities, numerical residuals, corporate-action dispositions and incomplete runs. Preserve the existing corruption refusals and evidence requirements.

Reuse existing tests, fixtures and profiling facilities. If equivalence cannot be established cheaply, record the reason and stop.

This is a feasibility assessment only. Bring any worthwhile implementation opportunity to me before changing the product.

2. Horizon — fold-derived aggregate trade statistics

Please record a related investigation for consideration in v0.3.1, alongside the previously requested result-presentation and read-efficiency work.

The objective is to extend the compute-once principle already implemented for sweep candidates to ordinary durable backtests.

Investigate whether the canonical fold can retain a minimal set of authoritative aggregate trade statistics during execution, such as:

- Number of closing fills.
- Number of profitable closing fills.
- Aggregate gross realized P&L attributable to closing fills.

These could support closed-trade counts, win rates and average trade values without repeated accounting reconstruction across:

- "print(bt)"
- "summary(bt)"
- "ledgr_compute_metrics(bt)"
- "ledgr_run_compare()"

Examine the existing "run_diagnostic_summary" mechanism as an architectural precedent. Evaluate whether an existing persistence or finalization mechanism can be reused.

The investigation should consider numerical equivalence, interrupted runs, recovery, reconstruction, reopened stores, transaction consistency, evidence integrity, execution overhead and any storage-format implications.

Avoid introducing a second accounting implementation or an independently maintained economic authority. The ledger and canonical accounting semantics must remain authoritative.

This is a Horizon investigation candidate, without an implementation commitment. Its priority should follow the measured cost and expected benefit across the affected research workflows.

3. Boundaries

- No new storage format, persisted aggregate, cache or economic shortcut in v0.3.0 under this instruction.
- No relaxation of existing correctness, validation, disclosure or performance requirements.
- No additional mandatory review round, campaign measurement, exclusive window or benchmark infrastructure.
- No change to agent responsibilities, concurrency limits or the existing resource budget.

Please consolidate the findings into the existing WS136 profiling report. If the replay cost is immaterial, that is a useful result in itself and sufficient reason to leave the implementation alone for this release.

# Thirty-ninth message to the release lead: closed-trade count deferred, H148 direction (2026-12-31, about 13:32)

Verbatim.

I accept your recommendation to defer the closed-trade count optimization to v0.3.1.

The profiling exercise has established a meaningful optimization opportunity. Approximately 250 ms of a 390 ms print on the fill-heavy fixture is sufficient evidence to justify prioritizing further investigation.

For v0.3.0

- Retain the existing canonical accounting replay and all integrity checks.
- Do not introduce the sell-count shortcut or another economic counting algorithm.
- Complete WS136 as authorized, including the before-and-after measurements.
- No further feasibility investigation or correction round is required for this question.

For H148 and v0.3.1

Please prioritize fold-derived aggregate trade statistics within H148 as the preferred architectural direction for investigation.

The canonical accounting kernel already establishes closing quantities and realized closing P&L during execution. Investigate retaining the minimal authoritative aggregates needed to serve closed-trade counts, win rates and average trade values across all four identified result surfaces.

This approach aligns with our compute-once principle and should remain applicable as we extend the accounting model to support short selling and other transaction types.

The sell-count shortcut is useful feasibility evidence under today's restrictions, but I do not want to introduce an additional economic rule whose correctness depends on the absence of short positions.

One clarification for the investigation record

Your finding of 260 rather than 213 closed trades with fractional quantities is important. Please distinguish explicitly between:

1. Reconstructing the position before each fill by cumulatively summing recorded position changes.
2. Reading the existing "position_before" values recorded in explicit and compact execution diagnostics.

My original hypothesis concerned the second approach.

If the experiment tested only cumulative reconstruction, please record the fractional-rounding counterexample against that approach specifically. Leave the direct use of recorded positions as an unverified alternative. If both were tested, record their respective outcomes.

No additional experiment is requested now. This clarification is to prevent a future investigation from treating an untested alternative as disproven.

Please retain the distinction between planner-recorded positions and authoritative applied lot quantities in the Horizon assessment.

H148 remains an investigation candidate for v0.3.1, without an implementation commitment. All existing qualification requirements, governance, resource limits and the v0.3.0 scope freeze remain unchanged.

Proceed with WS136 and the existing release schedule.

# Fortieth message to the release lead: corporate-action knowledge-time disclosure on price-bar runs included in WS136 (2026-12-31, about 14:32)

Verbatim.

Please include the missing corporate-action knowledge-time disclosure for plain price-bar runs in v0.3.0 as a bounded extension of WS136.

Although this is an inherited omission, it concerns a substantive point-in-time research assumption. Researchers should receive consistent disclosure regardless of the execution calendar.

Use the existing recorded assumption provenance and reuse the established disclosure mechanism wherever possible.

Suggested wording:

Corporate actions: some knowledge times were assumed from event dates.

Please refine this with WS12 for accuracy and consistency with the existing terminology.

The disclosure should appear in both the default overview and financial summary when applicable. It should accurately describe the recorded assumption without implying that an actual look-ahead violation or economic impact has been established.

Preserve evidenced knowledge times and distinguish genuinely missing or audit-only evidence from assumed knowledge times. Avoid duplicate warnings on declared-session runs.

Include positive and negative witnesses within the existing correction and confirmation work, and update the relevant help text.

No changes to corporate-action ingestion semantics, settlement, economic calculations, stored formats or admissibility rules are authorized. If the disclosure requires substantially broader machinery than anticipated, return to me before proceeding.

I support the other thirteen accepted findings and their correction. Please retain all existing qualification requirements and repeat the planned print measurements after restoring the required integrity checks.

The release schedule and tonight's exclusive windows remain unchanged.

## Short decisions on WS136 (15:39)

1. About 14:55, on a third correction round: the maintainer dismissed the
   precision of balances from $1 trillion ("one trillion? [...] think elon is
   gonna use our package?") and approved a smaller round with "yes": tests,
   expectation table and records only, no package code. The display above
   $1 trillion is a known limit.
2. About 15:35, on this question: "Do you approve the 39 test changes in the
   table for WS136, together with the reviewer's one-line test fix?" Answer:
   "yes". Applied at `c038ad440`.

Still with the maintainer: visual acceptance of the revised render, before
the merge into integration.

## Forty-first message to the release lead: three presentation refinements for WS136, Horizon item on applicability (16:15)

The revised WS136 presentation is a substantial improvement. I am satisfied with the overall layout, financial information, hierarchy and treatment of incomplete results.
I would like three bounded refinements before final visual acceptance.
1. Asset-neutral warnings
The current warnings implicitly assume an equity backtest. A researcher backtesting Bitcoin, for example, should not routinely be warned about missing dividends.
Please distinguish execution outcomes from limitations of the supplied data. Use asset-neutral language wherever the recorded evidence does not establish that a specific economic event is relevant.
For missing economic-event data and an undeclared price basis, my preferred wording is:

```
Data limitations
  No economic events were supplied.
  Price adjustments are unknown.

  Check whether your price data captures all relevant
  economic events before interpreting returns.
```

Where corporate-action evidence is actually supplied, retain specific disclosures about its treatment, including any applicable risk of double counting.
Preserve all substantive disclosures, including the distinction between declared, assumed and undeclared price bases. Preserve the visibility and prominence of material valuation and terminal assumptions.
WS12 should refine the wording against the actual recorded semantics and ensure consistency across the overview, financial summary, focused views and affected documentation.
2. Right alignment of missing values
Right-align `withheld`, `unavailable` and `N/A` consistently with the numerical values in the financial overview and summary.
For example:

```
Opening Cash           $100.00
Initial Equity         $120.00
Final Equity           $120.00

Total Return              0.00%
Annualized Return      withheld
Max Drawdown              0.00%
Sharpe Ratio           withheld

Closed Trades             0
```

Preserve the semantic distinction between these three labels. Existing explanatory qualifications must remain available. Retain the agreed treatment of integer counts.
3. Singular cash-refusal count
Correct the defect WS12 identified.

```
1 cash refusal (insufficient_cash)
2 cash refusals (insufficient_cash)
```

Keep the existing treatment of zero and unavailable counts, the technical reason code and the diagnostic routes.
4. Horizon — economic-event applicability
Please record a separate Horizon item for the broader architectural question of economic-event applicability, linked to future multi-asset support.
The investigation should consider:

* The distinction between evidence that was supplied, evidence that was not supplied and evidence explicitly established as inapplicable.
* The relationship between asset class, research objective and relevant economic events.
* Equity distributions, ETF distributions, crypto-specific events, bond coupons and other asset-specific economic effects.
* Mixed-asset universes and the distinction between explicitly declared and defaulted asset classifications.
* The implications for reproducibility, disclosure and total-return claims.

Do not infer applicability from ticker symbols, metric calendars or defaulted asset classifications.
This is Horizon work only, without an implementation commitment.
Scope and qualification
I authorize the three bounded presentation refinements above within WS136.
No changes to economic calculations, accounting, storage, public API, evidence semantics or asset-class modeling. No new classification or validation machinery.
Preserve all existing qualification requirements, governance, review responsibilities and test-disposition rules. Keep the correction and its confirmation proportionate to the actual changes.
Once confirmed, WS12 should prepare the revised scratch render for my final visual acceptance. The remaining layout decisions stand.
WS136 remains unmerged pending that acceptance. All other v0.3.0 scope restrictions remain unchanged.

## Forty-second message to the release lead: three refinements of the focused completion view (16:45)

Following my review of the focused completion view and its underlying implementation, I authorize three additional presentation refinements within WS136.
1. Remove the redundant Last Fully Valued line
The implementation in `R/availability-economics.R` assigns `achieved_end_utc` and `last_fully_valued_ts_utc` from the same variable. The terminal evidence validator in `R/run-finalize.R` explicitly requires their equality.
The Valued Through column therefore already communicates this information.
Remove the separate Last Fully Valued line from the focused completion print. Retain both underlying fields, their validation and their public accessibility unchanged.
2. Improve execution disclosure
Rename `Last Executed` to `Last Execution`.
The fold core initializes the execution timestamp as missing and advances it only when actual fills occur. The completion record already distinguishes available from unavailable evidence.
Use the following display semantics.

* Available completion evidence and a recorded execution timestamp — display the timestamp.
* Available completion evidence and a missing execution timestamp — display `none recorded`.
* Unavailable completion evidence — retain the existing explicit evidence-unavailable disclosure.

No additional database queries, ledger reconstruction or validation machinery are authorized for this distinction.
3. Explain stop reasons in plain language
The focused completion view should explain the recorded stop reason alongside its technical reason code.
Reuse the existing reason-specific wording and translation logic from the overview wherever possible. Avoid introducing a second independent mapping of stop reasons.
Retain the precise technical code for programmatic investigation and documentation.
Target presentation
Completed run:

```
intraday | DONE

UTC         From                  Through
Requested   2020-01-01 09:30:07   2020-01-01 12:30:07
Valued      2020-01-01 09:30:07   2020-01-01 12:30:07

Last Execution     2020-01-01 12:30:07

See ledgr_results(bt, "diagnostics") for details.
```

Incomplete run:

```
held-stopped | INCOMPLETE

UTC         From                  Through
Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
Valued      2020-01-01 16:00:00   2020-01-02 16:00:00

Last Execution     none recorded

Valuation stopped
  Time               2020-01-03 16:00:00 UTC
  Reason             No permissible price available
  Reason Code        valuation_horizon_exhausted
  Affected IDs       AAA
  Affected Exposure  $20.00
  Exposure Basis     Last accepted close (gross)

Annualized return, volatility and Sharpe ratio withheld.

See ledgr_results(bt, "diagnostics") for details.
```

Apply the same principles to first-pulse stops, other stop reasons, cash refusals, unavailable evidence and narrow terminal widths. WS12 should ensure the wording accurately reflects each recorded condition.
Scope and qualification
Please consolidate these refinements with the previously authorized warning, alignment and singular-count corrections wherever practical.
Preserve all existing qualification requirements, governance, independent review requirements and test-disposition rules. Retain every substantive evidence assertion, even where a redundant display assertion moves or disappears.
No changes to economic semantics, accounting, storage, public API, completion evidence or validation requirements.
Keep implementation and confirmation proportionate to the affected presentation paths. Avoid additional discretionary review rounds unless a concrete material finding warrants one.
WS12 should include these changes in the next consolidated scratch render for my visual acceptance.
WS136 remains unmerged pending that acceptance. All other v0.3.0 scope restrictions remain unchanged.

## Short decision on the second WS136 test table (17:57)

Question: "Do you approve the 15 test changes in the table 'Changes since the
approval' for WS136?" Answer: "approved". State: `36e892cf4`. The final visual
acceptance is still with the maintainer.

## Forty-third message to the release lead and WS12: final visual acceptance of WS136 (18:12)

I give final visual acceptance of WS136 on `36e892cf4`, based on the consolidated review and evidence published by WS12 at `2e2bc4541`.
The revised presentation meets my expectations across all ten review points. I explicitly accept the financial overview and summary, focused completion view, narrow-terminal layouts, missing-value alignment, stop-reason descriptions, cash-refusal wording and economic-event disclosures.
Thank you both. The additional refinement was worthwhile, particularly given that this is the first interaction many researchers will have with ledgr.
Coordinator
Proceed with the remaining qualification, integration and closure of WS136 and Cut 72 through the established process.

* Preserve all existing qualification requirements, independent reviews, evidence obligations and test-disposition rules.
* Record my final visual acceptance against the reviewed commit.
* Verify the integrated result through the existing qualification process.
* Retain all previously agreed Horizon items and deferred v0.3.1 work.
* Release dependent work, including the lint cleanup, as soon as its existing prerequisites are satisfied.

No further discretionary presentation refinements or review rounds are requested. Any newly discovered substantive defect remains subject to existing governance.
WS12
The consolidated visual review is accepted. Resume the remaining authorized documentation and vignette refresh when the coordinator releases the relevant slot.
Incorporate the identified editorial adjustments, preserve genuine package output and regenerate affected examples from the appropriate integrated build. Production rendering remains subject to the established release sequence.
Scope and governance
This acceptance closes the outstanding maintainer visual decision. It does not waive any technical qualification, authorize unrelated product changes or alter the scope freeze, resource budget or agent responsibilities.
Please record this decision and proceed.

## Forty-fourth message to the release lead: bounded reassessment of Cut 74 and the rehearsal (recorded 19:03)

Before we invest further in Cut 74 and the disposable rehearsal, I would like one bounded reassessment of the architecture and remaining implementation.

We already have an established release playbook and a coordinator capable of following documented procedures, collecting evidence, interpreting failures and escalating decisions. I want us to make deliberate use of that capability.

The governing principle should be:

Automate deterministic invariants. Document procedures. Delegate orchestration. Reserve consequential decisions for the maintainer.

ledgr is the product. Release infrastructure should remain proportionate to a single-maintainer open-source R package.

1. Move orchestration back into the release playbook

Use the existing Markdown release playbook as the primary procedural specification for the coordinator.

Where compatible with our accepted requirements, this should cover:

- Release preparation and sequencing.
- Collecting and reviewing qualification evidence.
- Initiating and monitoring certification workflows.
- Failure classification and permitted retries.
- Preparing the maintainer's publication decision.
- Post-publication verification.
- Interruption handling and recovery procedures.
- Recording completion and outstanding obligations.

Prefer documented commands and existing tools over additional orchestration software.

2. Retain automated certification and a minimal protected publisher

Keep the substantive safeguards we have established, including:

- Building the release archive once and qualifying that exact archive.
- All existing platform, dependency-floor, economic identity and certification completeness checks.
- Exact candidate, artifact, evidence and publisher identity.
- Explicit maintainer approval before publication.
- Verification after approval and before any publication write.
- Fast-forward-only promotion, immutable release tags and effective repository protections.
- Publication of the certified archive and website contents unchanged.
- Durable evidence of completed and outstanding publication steps.

The protected publisher should remain a small GitHub Actions workflow using existing tools and straightforward steps.

Please identify any remaining custom machinery whose purpose could be served equally well by the coordinator following the playbook.

3. Reassess the disposable rehearsal

The current proposal of up to 20 manual dispatches and 18 maintainer approvals appears disproportionate.

Please distinguish three categories of evidence:

- Deterministic verification logic that can be exercised against controlled fixtures using the actual production verification code.
- GitHub-specific behaviour that genuinely requires a hosted execution.
- End-to-end publication behaviour that requires real writes in the disposable repository.

I expect the live rehearsal to retain genuine evidence of approval protection, permissions, workflow provenance, all six ruleset outcomes, actual publication, interruption, controlled recovery and final verification.

For individual refusal cases, investigate whether exercising the actual verification code against fixtures can establish the same substantive guarantee without repeatedly passing through the entire protected publication workflow.

Explore whether approximately four to six protected approvals are achievable. This is a working objective, not a binding limit. Retain additional executions wherever necessary and explain why.

Do not build a new rehearsal framework merely to reduce the number of manual approvals. Consider the engineering cost against the actual saving in maintainer time, particularly for one-time exercises.

4. Assessment requested

Please return one consolidated assessment covering:

1. What is already implemented, what remains and what can be eliminated.
2. Which responsibilities move into the release playbook.
3. A mapping of every existing rehearsal obligation to its proposed evidence, identifying unchanged, replaced and genuinely lost guarantees.
4. The revised number of dispatches, approvals, hosted runs and estimated maintainer involvement.
5. Remaining implementation and review effort, recurring release effort and ongoing maintenance.
6. The effect on the critical path to freeze and publication.
7. Any exact amendments to accepted decisions that would require my approval.

Base the comparison on the current implementation and remaining work. Avoid restarting the architecture from scratch or discarding functioning code without a concrete benefit.

5. Boundaries

All substantive qualification requirements remain in force. Existing governance, agent responsibilities, independent review requirements, publication authority and the v0.3.0 product scope remain unchanged.

This is authorization for the reassessment. It does not authorize amendments to accepted requirements, creation of a disposable repository, publication writes or relaxation of any existing safeguard.

Continue unaffected work in parallel. Hold further investment in machinery whose necessity is being reassessed until I have seen the result.

The objective is a release process that is trustworthy, repeatable and inexpensive to operate and maintain across future ledgr releases.

**Release lead's note.** Publisher and rehearsal implementation is held. Answer: `cut74_reassessment_2026-12-31.md`, submitted after an independent check.

## Two approvals (19:12)

Asked "Do you approve the six amendments to the accepted Cut 74 and
certification decisions, so that I can resume work on the publisher and the
playbook? This doesn't authorize the disposable repository, any setting or any
publication." and "Separately, do you approve the changes to the existing test
expectations from my earlier table, so that I can commit them, merge them into
the integration branch and rerun the qualification on Windows and Linux?", the
maintainer answered, verbatim:

> I approve

**Release lead's note.** Taken as approval of both. The amendments are those
of `cut74_reassessment_2026-12-31.md`, section 7. The test changes are at
`0e2f0fe89`, merged at `a919d16d1`; the first qualification, on `1f6825de9`,
failed on both platforms on the five lines this corrects.
