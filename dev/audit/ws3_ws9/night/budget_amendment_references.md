# Exact references for the proposed campaign amendment

Role: quotation index for the amendment votes in [the budget paper](budget_2026-12-31.md) and its working appendix. This changes no requirement. Existing obligations stand until the maintainer accepts the amendment.

The fourteen original row titles and order below are retained; the working appendix splits mixed requirements into twenty-one rows. Register cells are quoted verbatim even where they are fragments rather than sentences. Macro-plan passages retain their original line breaks. “Touched” distinguishes a proposed amendment from a retained boundary; quoted surrounding sentences do not authorize their deferral.

Local line numbers refer to the current checkout read for this task. The earlier acceptance record was read with `git show origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md` at `e07a0ce6461fe0502f83e909964a82925e6ae926`. The source record's bracketed question names are preserved.

<a id="row-1"></a>
## Short-book phase costs; obligations 6 and 7

### (a) Governing obligation wording

Obligation 6, register obligation — `dev/audit/ws3_ws9/obligations.md:29`:
> `12x90_N100`: matched v0.2.2 comparison under the shared harness, cold and warm, ms per book, variation, peak; attribute the difference between versions

Obligation 7, register obligation — `dev/audit/ws3_ws9/obligations.md:30`:
> Cut 53 short runs: flat and ordinary prices under controlled load; registration, certification and engine fingerprinting per book (about 96, 71 and 29 ms on an instrumented candidate)

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:671–679`:
> Profile separately from uninstrumented timings. Compare early and late
> books and repeat with a fresh store in a warm process to distinguish
> store growth from warm-up. Attribute the **difference between versions**
> as well as total time per book.
>
> - Time store open and checks, history preparation, registration and
>   resume, P1–P5, terminal publication, result reads and close. Count
>   queries and appends. Measure transactions and checkpoints separately
>   where possible.

Proposed amendment scope: dedicated exclusive phase timing and new exact CPU-side invocation counters only, including diagnostic initialization/validation, registration, certification and fingerprinting. Existing feasible query, append and operation counts remain required, as do matched comparisons, representative profiles and material-cost explanation. This distinguishes existing count evidence from proposed new exact counters.

### (b) Earlier acceptance and campaign questions: Q7; short-book attribution

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:106`:
> Separate alternating phase profiles, at least two processes per arm, cover open/checks, history preparation, registration/resume, P1-P5, terminal publication, result reads and close.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:106`:
> Include flat and ordinary prices and registration/certification/fingerprinting attribution.

not found: an exact sentence requiring CPU-side registration, certification and fingerprinting invocation counts. Searched obligations 6/7, the macro plan's short-run/profile text and measurement_decisions.md:106 for “CPU”, “invocation” and “count”. The phase/profile duty above is the text to qualify; the stronger exact-counter interpretation is not quoted as an existing sentence.

### (c) Reinstatement triggers

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:169`:
> A/A on three cells

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:169`:
> A B ratio for a cell outside the A/A lies between 0.90 and 1.10, or one arm's spread in such a cell exceeds 5%

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:170`:
> The matched grid at 100 x 756

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:170`:
> B's `grid_12x90_n100` or `sweeps_12x90_n100` ratio is above 1.0

Both remain evaluable: the retained matched whole-workload clocks supply the ratios and spreads. Internal phase/CPU attribution is not their input.

<a id="row-2"></a>
## Persistence, feature and version costs; obligations 13 and 17

### (a) Governing obligation wording

Obligation 13, register obligation — `dev/audit/ws3_ws9/obligations.md:41`:
> Short-run persistence: repeated metadata reads, schema discovery on small appends, transactions and checkpoints as the store grows; which protect integrity and which repeat

Obligation 13, register “Needed” wording — `dev/audit/ws3_ws9/obligations.md:41`:
> Elapsed and scaling per operation; interruption checks before calling anything avoidable

Obligation 17, register obligation — `dev/audit/ws3_ws9/obligations.md:45`:
> Cut 53 preparation and storage: the once-per-run feature record (build 0.26 ms, append 9.42 ms), `packageVersion()` calls (17 to 24 per run)

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:993–998`:
>   this decision alone. Use [WS3's short runs](#short-run-costs) to
>   assess repeated metadata reads, schema discovery on small appends,
>   transactions and checkpoints as the store grows. Identify which
>   operations protect durability or integrity and which duplicate work.
>   With WS3, measure [temporary table costs and repeated feature
>   preparation](#outside-fold-costs) in the existing run and grid profiles.

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1043–1054`:
> - **Cut 53 preparation and storage (WS9a).** Use the [WS3 profile](#cut-53-short-runs)
>   to test whether repeated setup can be reduced without changing identity,
>   certification, registration or refusal behavior. Next isolate the
>   once-per-run [feature record](../../../R/run-resume.R#L4-L47). Building
>   eight rows took 0.26 ms and the DuckDB append 9.42 ms at the median.
>   Separate append overhead from transaction cost. Preserve atomic publication
>   with opening events and safe retries. Lower priority is repeated provider
>   lookup. Total `packageVersion()` calls rose from 17 to 24 per run
>   (8.87 to 11.45 ms). Check whether [TTR certification](../../../R/indicator-ttr.R#L1162-L1187)
>   can reuse the installed version within one preparation while still
>   refusing stale definitions before strategy entry. Measure end-to-end
>   benefit before recommending changes.

### (b) Earlier acceptance and campaign questions: Q7; short-book attribution

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:106`:
> Count connections, marker reads, appends by table, diagnostic initialization/validation, reads, transactions, checkpoints, package-version calls and feature-record work.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:106`:
> Isolate transaction and checkpoint costs as the store grows where obtainable, outside the wall-time series.

### (c) Reinstatement triggers

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> Timings of readers R3 to R7

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design, or a cut after the count changes a reader's path, or a claim about read speed is wanted

Still evaluable. Retain the reader SQL statement recount and designed-change attribution; deferring transaction-only clocks and CPU lookup costs does not remove that recount.

<a id="row-3"></a>
## Exhaustive commit interruption controls; obligation 13

### (a) Governing obligation wording

Obligation 13, register obligation — `dev/audit/ws3_ws9/obligations.md:41`:
> Short-run persistence: repeated metadata reads, schema discovery on small appends, transactions and checkpoints as the store grows; which protect integrity and which repeat

Obligation 13, register “Needed” wording — `dev/audit/ws3_ws9/obligations.md:41`:
> Elapsed and scaling per operation; interruption checks before calling anything avoidable

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:684–687`:
> - Identify repeated work within each phase. Count it as avoidable only
>   where the same evidence and guarantees can be preserved. Report
>   overlaps and unresolved costs explicitly. A phase total or a repeated
>   query count alone cannot establish savings.

### (b) Earlier acceptance and campaign questions: Q7; C interruption controls

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:107`:
> Exercise interruption on both sides of every such boundary, not merely at selected book numbers.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:107`:
> Include the reset path.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:107`:
> Check persistent evidence, safe reopening/retry and contracted refusals on disposable stores.

### (c) Reinstatement triggers

No section-6 reinstatement trigger is amended. Checked campaign_minimum.md:169–177; none uses exhaustive before/after-commit experiments as its predicate. The missing-evidence decision remains applicable until amendment acceptance.

<a id="row-4"></a>
## Sweep and fold attribution; obligations 5 and 22

### (a) Governing obligation wording

Obligation 5, register obligation — `dev/audit/ws3_ws9/obligations.md:28`:
> One-worker phase profile on representative grid cells; shareable against book-dependent work

Obligation 22, register obligation — `dev/audit/ws3_ws9/obligations.md:50`:
> Retained panel assembly; residual fold time (5.15 to 5.67 s per 1,000 candidates, exploratory)

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:598–603`:
> - On representative cells of those grids, profile one worker to separate
>   sweep preparation, candidate initialisation, P1 market and valuation
>   work, context construction, strategy calls, portfolio transitions and
>   accounting, and diagnostic and result construction. Distinguish work
>   done once, once per distinct input and once per candidate. Use phase
>   clocks and operation counts alongside uninstrumented wall times.

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1131–1142`:
> - **Residual fold time (WS9a with WS3).** Keep this open independently
>   of assembly. On the short standalone sweep, the instrumented total
>   inside [ledgr_execute_fold](../../../R/sweep.R#L1812) rose from 5.15
>   to 5.67 seconds per 1,000 candidates. [Samples](../../../dev/spikes/sweep_cost/observations/samples.csv)
>   rose from 674 to 739 over two profiles per arm. These are exploratory
>   observations across df69f65b and 8a458b40. Recheck on the retained build
>   under matched conditions. Separate fixed per-candidate work from cost
>   per pulse and per emitted diagnostic using short and longer runs with
>   matched strategies, fills and evidence. Attribute any material increase
>   before proposing a fold change. Report user impact and correct or obtain
>   explicit disposition under rule 16. An overall sweep improvement does
>   not discharge this item. Worker transport stays with WS9b.

### (b) Earlier acceptance and campaign questions: Q7; G4 phase allocation; Q6b (retained assembly oracle)

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:111`:
> Separate preparation, candidate start, P1 market/valuation, context, strategy, transitions/accounting, diagnostics and result construction.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:111`:
> Report fixed per-candidate cost against per-pulse and per-diagnostic cost, with experiment/input/instrument/retained-record normalization where applicable.

Retained maintainer decision — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:78–82`:
> - **Cut 56 digests.** [Q6b] Investigation and preparation are authorized.
>   Actual replacement digests require my explicit approval after every
>   differing field is explained. Preserve the historical oracle, independent
>   arm validation, common useful-work check, unchanged economics, seeds and
>   ordering, and both 1.000 bounds.

### (c) Reinstatement triggers

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:170`:
> The matched grid at 100 x 756

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:170`:
> B's `grid_12x90_n100` or `sweeps_12x90_n100` ratio is above 1.0

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:173`:
> Walk-forward variants (anchored windows, carry against independent openings, extraction at 10 and 1,000)

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:173`:
> G2's walk-forward cell, which reruns the Cut 56 comparison like for like, gives a ratio above 0.85 (0.754 recorded), or a later cut changes the study assembly path

Both remain evaluable using retained version-comparison/assembly ratios and later study-path review. Neither requires exhaustive exclusive phase attribution. Residual fold recheck and sufficient material-cost attribution are not deferred.

<a id="row-5"></a>
## Worker chronology and isolated dispatch; obligation 26

### (a) Governing obligation wording

Obligation 26, register obligation — `dev/audit/ws3_ws9/obligations.md:59`:
> Separate worker start-up, replication and dispatch; job sizes 1, 4, 16, 64 only if dispatch is material

**Proposed replacement of obligation 26, beside its existing text:**
> Retain end-to-end scaling, representative profiles, native memory evidence and practical guidance. Separate worker start-up, replication and dispatch where existing credible evidence permits. Only dedicated isolated-phase observations and chronology, including initial separate start-up/staging observations and their otherwise-needed isolated-phase confirmation, are deferred under the exact dispatch package. Unavailable evidence leaves materiality unresolved; the maintainer alone judges it. Independent confirmation at both worker settings remains required if the initial evidence cannot support that judgment. If the maintainer judges dispatch material, the job-size study is mandatory: compare one-candidate jobs with widths 4 and 16, and 64 only where enough jobs remain to use the workers. Hold grid, workers, staging and retention fixed. Evaluate sequentially within each job, with one live fold per worker, strategy-first order and no forced per-job garbage collection. Preserve exact results/RNG, ordering, warnings/failures, discard-all interruption, cleanup, wall/throughput/parent-worker peak/utilization/finish-spread measurements, defaults and scope-freeze review requirements. No dispatcher change is authorized.


Obligation 4, register obligation — `dev/audit/ws3_ws9/obligations.md:27`:
> Grid of 10, 100 and 1,000 candidates at 1, 2 and 4 workers on one prepared experiment; dispatch, computation, collection and retained output apart

**Proposed replacement of obligation 4, beside its existing text:**
> Retain the grid of 10, 100 and 1,000 candidates at 1, 2 and 4 workers on one prepared experiment. Record computation and retained output separately using existing public clocks and evidence. Separate dispatch and collection where existing credible telemetry permits, and disclose unresolved components. Apply obligation 26's explicitly selected dispatch package to dedicated phase observations; their absence never proves immateriality or waives independent confirmation needed for the maintainer's materiality judgment. All grid, work, parity, memory and guidance duties remain.


Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1176–1185`:
> - Separate worker start-up across folds (H9, daemon reuse), replication
>   of immutable inputs at staging (H1) and dispatch per job. If dispatch
>   has no material effect on WS3 wall time, record that finding and skip
>   the job-size comparison.
> - Where dispatch is material, compare the current one-candidate job with
>   4 and 16 candidates per `mirai` job. Include 64 only where enough jobs
>   remain to use the workers. Hold the grid, worker count, staging and
>   retention fixed. Within each job call the existing candidate evaluator
>   sequentially, with one live fold per worker. Keep strategy-first order
>   and avoid forced garbage collection per job.

### (b) Earlier acceptance and campaign questions: Q4; Q16; Q7

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:74–77`:
> - **Dispatch.** [Q4, Q16] Measure dispatch independently of start-up and
>   staging. Obtain independent confirmation at both worker settings if the
>   initial evidence is insufficient. Materiality remains my judgement. No new
>   numerical threshold or dispatcher change is authorized.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:268`:
> Options: review the initial observations and their attribution before deciding adequacy (+0 launches/minutes beyond the booked night-2 allowance); or independently repeat both settings with the same production route, frozen experiment/job sequence and phase boundaries.

### (c) Reinstatement triggers

No isolated-dispatch trigger appears in section 6 (checked lines 169–177). Its conditional job-size rule is instead quoted from the macro plan above. If isolated dispatch is unavailable, materiality remains unresolved: no immateriality finding or automatic skip is inferred.

<a id="row-6"></a>
## Wire bytes and action use; obligation 27

### (a) Governing obligation wording

Obligation 27, register obligation — `dev/audit/ws3_ws9/obligations.md:60`:
> Action and feature transport: unused native action columns; actual serialized bytes

Obligation 25, register obligation — `dev/audit/ws3_ws9/obligations.md:58`:
> Staged-copy referral and the shared-memory feasibility comparison at 2, 4 and where feasible 8 workers

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1037–1042`:
> - **Action and feature transport (WS9b).** Measure unused native action
>   columns in the execution projection and actual serialized bytes with
>   captures, alongside the Cut 57 staged referral. Distinguish shared
>   inputs from candidate payloads. Keep source evidence and the full
>   ordering contract. WS11a owns selective inspection, with WS9a measuring
>   cold and repeated time and allocations on the same fixtures.

Obligation 25 is touched only as a retained staged-copy/referral boundary. This row does not newly defer its referral or memory evidence; its previously amended shared-memory scope is not reopened.

### (b) Earlier acceptance and campaign questions: Q7; action/feature transport seam

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Q7 — transport measurement seam inventory — `dev/audit/ws3_ws9/night/measurement_decisions.md:180`:
> First attempt non-mutating tracing and separate profiles. If insufficient, return the exact figure. The seam inventory must cover C's transaction/checkpoint-only costs and before/after commit controls (6/13, DBI transaction/checkpoint and product publication boundaries); G4's candidate/pulse/diagnostic attribution (5/22, production fold/diagnostic boundaries); M4 dispatch apart from launch/staging (26, daemon/staging/job boundaries); M7 serialized payload/action usage (27, actual staged object/job payload); R1-R7 proof/decode/statement counts (19/20, reader/proof/decoder and DBI calls); Schur isolated-fold clocks (28, `ledgr_fold_envelope`, historically replaced at `T/protocols/cut52-helpers-1/workloads.R:196-212`); and native H1/M3 coverage (24/29, private observer interface).

not found: a separate sentence requiring wire-level serializer instrumentation or counts of native action-column read invocations. Searched obligations 27/25, macro_plan.md:1037–1042 and measurement_decisions.md:180 for “wire”, “serializer” and “action”. The existing duty is “actual serialized bytes” / “Measure unused native action columns”, quoted above; only the dedicated measurement interpretation is proposed for deferral. Retain feasible serialized-byte captures and unused-column observations alongside staged object sizes/census, distinguishing them from wire traffic and native read-invocation counts. If those retained observations are unavailable, return the specific gap, remedy and price under Q7; do not silently defer them.

### (c) Reinstatement triggers

No section-6 trigger consumes exact wire-byte or action-access counters (checked lines 169–177). Staged-copy referral is retained and is distinct from wire traffic.

<a id="row-7"></a>
## Alternative job-size work; obligation 26

### (a) Governing obligation wording

Obligation 26, register obligation — `dev/audit/ws3_ws9/obligations.md:59`:
> Separate worker start-up, replication and dispatch; job sizes 1, 4, 16, 64 only if dispatch is material

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1176–1194`:
> - Separate worker start-up across folds (H9, daemon reuse), replication
>   of immutable inputs at staging (H1) and dispatch per job. If dispatch
>   has no material effect on WS3 wall time, record that finding and skip
>   the job-size comparison.
> - Where dispatch is material, compare the current one-candidate job with
>   4 and 16 candidates per `mirai` job. Include 64 only where enough jobs
>   remain to use the workers. Hold the grid, worker count, staging and
>   retention fixed. Within each job call the existing candidate evaluator
>   sequentially, with one live fold per worker. Keep strategy-first order
>   and avoid forced garbage collection per job.
> - For that comparison record wall time, candidates per second, parent and
>   worker private peaks, worker utilisation and the spread of finish times.
>   Check exact results and RNG equivalence, grid order, isolation, attribution
>   of warnings and failures on mixed-success jobs, and discard-all interruption
>   with worker cleanup. Weigh dispatch savings against memory and idle time.
>   Retain the existing dispatcher and defaults. Any production change
>   requires a material residual, a separate decision and a cut under the
>   [scope freeze](../ledgr_roadmap.md#scope-freeze). A default change
>   requires Type 2 review. Rerun affected cells after changes.

### (b) Earlier acceptance and campaign questions: Q4; Q16; Q7

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:74–77`:
> - **Dispatch.** [Q4, Q16] Measure dispatch independently of start-up and
>   staging. Obtain independent confirmation at both worker settings if the
>   initial evidence is insufficient. Materiality remains my judgement. No new
>   numerical threshold or dispatcher change is authorized.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:154`:
> If M5 is called, name grid/worker/staging/retention and admissible job counts before pricing launches/minutes.

### (c) Reinstatement triggers

No section-6 job-size trigger is listed (checked lines 169–177). The macro plan's dispatch-materiality condition above is the affected condition. With no isolated result it is unresolved, not false; a materiality finding established otherwise still needs disposition.

<a id="row-8"></a>
## Proof-cache and decoder accounting; obligation 19

### (a) Governing obligation wording

Obligation 19, register obligation — `dev/audit/ws3_ws9/obligations.md:47`:
> Inspection and publication costs: by-ID reads against one open (762 to 863 against 386 to 427 ms at 1,000 candidates, two folds); repeated seed derivation; linked checks; point reads at a million decisions

Obligation 19, register “Needed” wording — `dev/audit/ws3_ws9/obligations.md:47`:
> Cold and repeated time, proofs, rows decoded against used, peak

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1084–1089`:
>   Verify identical answers and corruption refusals before narrowing any
>   route. Teach reuse of one opened value. WS11b owns API overlap.
>   A point at a million decisions decoded two rows for one answer but still
>   built terminal evidence (13–20 ms in instrumented repeats). Compare
>   successive points, histories, stopped and no-action cases. Check overview
>   proof reuse and count rows consumed. No weakened checks or global cache.

### (b) Earlier acceptance and campaign questions: Q7; reader-count acceptance

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:114`:
> Recount R1-R7 statements, proofs and rows decoded against used in five daytime processes.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:114`:
> Attribute designed additions from the actual changes.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:114`:
> Any unexplained difference fires the accepted R3-R7 timing trigger.

not found: a sentence specifically requiring exact proof-cache hit accounting. Searched obligation 19 and macro-plan inspection text for “cache hit”, “proof-cache” and “hit accounting”; the register's “proofs, rows decoded against used” and the macro plan's proof-reuse/count duty are quoted above. They do not name a cache-hit counter.

### (c) Reinstatement triggers

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> Timings of readers R3 to R7

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design, or a cut after the count changes a reader's path, or a claim about read speed is wanted

Still evaluable after the proposed deferral: retain SQL statement counts and attribution, later reader-path review and any read-speed claim. Exact proof-cache/logical-decode counters are not the predicate. If the retained qualified SQL counts are unavailable, the count trigger cannot be evaluated; it remains unresolved and must return for disposition, not be treated as untriggered.

<a id="row-9"></a>
## Seed derivation and linked-proof timing; obligation 19

### (a) Governing obligation wording

Obligation 19, register obligation — `dev/audit/ws3_ws9/obligations.md:47`:
> Inspection and publication costs: by-ID reads against one open (762 to 863 against 386 to 427 ms at 1,000 candidates, two folds); repeated seed derivation; linked checks; point reads at a million decisions

Obligation 19, register “Needed” wording — `dev/audit/ws3_ws9/obligations.md:47`:
> Cold and repeated time, proofs, rows decoded against used, peak

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1077–1085`:
> - **Inspection and publication costs (WS9a).** Use the [Cut 55 baseline and
>   replay](../../../dev/spikes/inspection_cost/observations/notes.md) with
>   [WS3](#ws3-integrated-ledgr-performance-and-parity-x4). At 1,000 candidates
>   and two folds, each by-ID call projected 18,018 scores and verified six
>   linked-run roots. Calling both cost 762–863 ms against 386–427 ms for
>   one open. Isolate repeated seed derivation (2,002 draws cost 152–197 ms
>   separately), linked checks (113–139 ms) and completion projection (3–5 ms).
>   Verify identical answers and corruption refusals before narrowing any
>   route. Teach reuse of one opened value. WS11b owns API overlap.

### (b) Earlier acceptance and campaign questions: Q7; Q5 (historical connection attribution retained)

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:180`:
> The seam inventory must cover C's transaction/checkpoint-only costs and before/after commit controls (6/13, DBI transaction/checkpoint and product publication boundaries); G4's candidate/pulse/diagnostic attribution (5/22, production fold/diagnostic boundaries); M4 dispatch apart from launch/staging (26, daemon/staging/job boundaries); M7 serialized payload/action usage (27, actual staged object/job payload); R1-R7 proof/decode/statement counts (19/20, reader/proof/decoder and DBI calls); Schur isolated-fold clocks (28, `ledgr_fold_envelope`, historically replaced at `T/protocols/cut52-helpers-1/workloads.R:196-212`); and native H1/M3 coverage (24/29, private observer interface).

Retained campaign requirement — `dev/audit/ws3_ws9/night/measurement_decisions.md:160`:
> Add a separate alternating attribution pass, at least two processes per arm, isolating snapshot-connection acquisition/calendar work inside repeated promotion.

### (c) Reinstatement triggers

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> Timings of readers R3 to R7

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design, or a cut after the count changes a reader's path, or a claim about read speed is wanted

Still evaluable through retained SQL counts/path review/speed claims. Individual seed and linked-proof timings are not the statement-count predicate. The Q5 connection attribution quoted above is retained, not deferred.

<a id="row-10"></a>
## Feature preparation and overlapping windows; obligations 3 and 8

### (a) Governing obligation wording

Obligation 3, register obligation — `dev/audit/ws3_ws9/obligations.md:26`:
> Measure fixed baskets and point-in-time Sharadar separately: cold preparation, warm books, feature preparation, durable run through results, reopening, full diagnostics, one explanation, repeated reads

Obligation 8, register obligation — `dev/audit/ws3_ws9/obligations.md:31`:
> Work outside the fold: small fill results; feature cells calculated against distinct cells across overlapping training windows

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:633–635`:
> **WS3 and WS9a · Work outside the fold stages.** Use the existing
> profiles and the [M1 lifecycle findings](#m1-run-lifecycle). Report
> counts and elapsed time separately for each question.

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:644–652`:
> - **Feature preparation.** Across overlapping walk-forward training
>   windows, compare total [feature cells calculated](../../../R/history-features.R)
>   with distinct cells by definition, instrument and time. Separate work
>   that must change with the calculation start, knowledge cutoff, revisions
>   or history policy. Within each window, count how often ledgr rebuilds
>   availability masks and segments for indicators that share required
>   fields, history class and carry rules. Preserve terminal breaks,
>   warm-up, point-in-time visibility and causality checks. Report unresolved
>   overlap separately. Repeated cells alone do not establish safe reuse.

### (b) Earlier acceptance and campaign questions: Q7; real lifecycle; Q5 retained historical comparisons

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:113`:
> Record all four clocks, through owed results.

not found: a sentence expressly requiring a separately timed feature phase inside `ledgr_run()`. Searched obligation 3, macro-plan feature-preparation and outside-fold sections, and measurement_decisions.md:113 for “ledgr_run”, “inside” and “feature”. The quoted public feature-preparation/lifecycle duties and per-window counts are the actual governing wording; their detailed interpretation needs the proposed amendment.

Q5 retained historical comparison — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:99–102`:

> The remaining recommendations are accepted as submitted, including the
> historical signal comparison [Q5], snapshot-growth companion [Q6a], sampler
> sequence and fallback [Q3, Q14], reconstruction evidence [Q11], overlap
> assessment [Q8] and memory investigation requirements [Q10].

### (c) Reinstatement triggers

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:173`:
> Walk-forward variants (anchored windows, carry against independent openings, extraction at 10 and 1,000)

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:173`:
> G2's walk-forward cell, which reruns the Cut 56 comparison like for like, gives a ratio above 0.85 (0.754 recorded), or a later cut changes the study assembly path

Trigger name — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> Timings of readers R3 to R7

Exact reinstatement condition — `dev/audit/ws3_ws9/campaign_minimum.md:174`:
> A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design, or a cut after the count changes a reader's path, or a claim about read speed is wanted

Both remain evaluable: keep the assembly ratio and later study-path review, plus reader SQL counts/path changes/speed claims. Deferring detailed feature reuse and the in-run split does not suspend either trigger.

<a id="row-11"></a>
## Reconstruction workspace; obligations 24 and 20

### (a) Governing obligation wording

Obligation 24, register obligation — `dev/audit/ws3_ws9/obligations.md:57`:
> Phase peaks for parent and concurrent workers; chunk-bounded reconstruction; large cold reads; worker parity; RNG equivalence; the supported worker envelope and guidance

Obligation 20, register obligation — `dev/audit/ws3_ws9/obligations.md:48`:
> Inspection memory and scaling; D3 on long single-name and broad runs; publication across sessions, folds and grid widths

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1070–1076`:
> - **WS9b.** On the WS3 workloads measure phase peaks for the parent and
>   concurrent workers, including private commit and working set. Verify
>   chunk-bounded result reconstruction, large cold reads, worker parity,
>   RNG equivalence and the supported worker envelope. Record admissible
>   counts, workload sizes, limits and practical worker guidance. Apply the
>   [paired H1 gate and shared-memory trigger](../contracts.md#contract-verification-release-gates)
>   where required. A four-worker measurement alone does not extend support.

Macro-plan governing passage — `integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:1090–1098`:
> - **Inspection memory and scaling (WS9a).** Record cold and repeated time,
>   retained heap, transient allocations, process peaks and used versus free
>   DuckDB blocks separately. Check D3 on long single-name and broad runs.
>   Scale publication across sessions and folds, realistic grid widths and
>   replacement. The 1,000-pair grid used 4–5 extra blocks and took 258–314 ms
>   to read explicitly. Ordinary open read no grid payload. Check the full
>   completion block, index costs, typed binding query and eager comparison
>   (2–4 ms repeated on 2,000 rows). Compare against the delivered readers.
>   These synthetic observations are neither ceilings nor H1 evidence.

Obligation 24's chunk-workspace evidence is the proposed amendment. Obligation 20's realistic resource/scaling record is retained. The quotation is a campaign requirement, not a newly inferred product-contract rule.

### (b) Earlier acceptance and campaign questions: Q11; Q7

Q7 — accepted missing-evidence disposition — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:95–97`:
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.

Q7 — specific amendment/exception route — `dev/audit/ws3_ws9/night/measurement_decisions.md:182`:
> Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

Affected or retained campaign wording — `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md:99–102`:
> The remaining recommendations are accepted as submitted, including the
> historical signal comparison [Q5], snapshot-growth companion [Q6a], sampler
> sequence and fallback [Q3, Q14], reconstruction evidence [Q11], overlap
> assessment [Q8] and memory investigation requirements [Q10].

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:216`:
> Options: add a second ledger size with the same content pattern, chunk setting, both workflows and repetitions, and require separate phase/workspace evidence at each size separating retained output growth from reconstruction memory.

Affected or retained campaign wording — `dev/audit/ws3_ws9/night/measurement_decisions.md:216`:
> Record output rows/bytes and phase boundaries with live memory or another qualified workspace measure; do not infer workspace from a difference of lifetime peaks.

### (c) Reinstatement triggers

No section-6 workspace or second-size reinstatement trigger is listed (checked lines 169–177). The accepted Q11 evidence requirement itself is amended; the second size, cold read, answers, peaks and output sizes remain. Obligation 20's resource/scaling record is retained, not removed.

<a id="row-12"></a>
## Memory limits, sampler, overlap and worker guidance; obligations 24, 25 and 29

Defers nothing. No obligation, earlier decision or reinstatement trigger is proposed for amendment in this row.

<a id="row-13"></a>
## Schur rule comparison; obligation 28

Defers nothing. No obligation, earlier decision or reinstatement trigger is proposed for amendment in this row.

<a id="row-14"></a>
## Other comparisons and cold coverage; obligations 3, 4, 6, 15, 18, 19 and 21

Defers nothing. No obligation, earlier decision or reinstatement trigger is proposed for amendment in this row.



## Operative proposals after the independent check

These are proposed replacement texts, not accepted changes. Select the dispatch package and the workspace option independently. All unrelated wording remains in force. Macro-plan locations below refer to `integration/v0.3.0`, whose line numbers differ from this older checkout; the quotations above have been relocated by matching their source lines.

<a id="dispatch-replacement"></a>
### Dispatch package: Q4, Q16 and separate start-up/staging evidence

**Existing — maintainer_decisions_campaign_revision4.md (origin planning branch):74–77**

> - **Dispatch.** [Q4, Q16] Measure dispatch independently of start-up and
>   staging. Obtain independent confirmation at both worker settings if the
>   initial evidence is insufficient. Materiality remains my judgement. No new
>   numerical threshold or dispatcher change is authorized.

**Replace that dispatch clarification and Q4/Q16's isolated-measurement/confirmation settings with:**
> For v0.3.0 retain end-to-end scaling, profiles, native memory evidence and guidance. The maintainer alone judges dispatch materiality. Where isolated evidence cannot be obtained economically it remains unresolved, never immaterial by default. If retained evidence establishes a material dispatch cost and the maintainer judges it material, M5 is mandatory, not a separately optional authorization. Compare one-candidate jobs with widths 4 and 16; include 64 only where enough jobs remain to use the workers. Hold grid, workers, staging and retention fixed. Within each job evaluate the existing candidate evaluator sequentially, with one live fold per worker, strategy-first order and no forced per-job garbage collection. Preserve exact results/RNG, ordering, warnings/failures, discard-all interruption and worker cleanup checks, wall/throughput/parent-worker peak/utilization/finish-spread measurements, defaults and scope-freeze review requirements. Independent confirmation at both worker settings remains required if initial materiality evidence is insufficient. Only dedicated isolated phase observations/chronology with unavailable economic instrumentation, including the initial separate start-up/staging observations and confirmation solely of those isolated-phase observations, are deferred by the exact broader package; the six-minute primary/conditional six-minute reserve savings require accepting that explicit deferral.

**Existing — measurement_decisions.md:266–268**

> The refit of one process at two workers and one at four uses two launches/six minutes. It measures first against later jobs inside each process and supplies only one independent start-up and staging observation per worker setting. Those are different kinds of evidence. Under Q4 the maintainer must decide whether they support the dispatch-materiality decision; the owner does not settle that by fitting J's total.
>
> Options: review the initial observations and their attribution before deciding adequacy (+0 launches/minutes beyond the booked night-2 allowance); or independently repeat both settings with the same production route, frozen experiment/job sequence and phase boundaries. One confirmation of each is a priced option of +2 launches/about six exclusive minutes on reserve, extrapolated from `M:92`, subject to rehearsal. It supplies two independent observations per setting, not a five-process baseline or a new numerical materiality test. More repetitions and M5 itself remain unpriced until specified. Owner recommendation: return the adequacy choice under Q4; book confirmation if the initial evidence cannot support the decision. No confirmation is silently included in J's ten launches or its 372-minute recommended night.

**Replace the Q16 initial/confirmation allocation in those sentences with:**
> The maintainer alone judges dispatch materiality. Where isolated evidence cannot be obtained economically it remains unresolved, never immaterial by default. If retained evidence establishes a material dispatch cost and the maintainer judges it material, M5 is mandatory, not a separately optional authorization. Compare one-candidate jobs with widths 4 and 16; include 64 only where enough jobs remain to use the workers. Hold grid, workers, staging and retention fixed. Within each job evaluate the existing candidate evaluator sequentially, with one live fold per worker, strategy-first order and no forced per-job garbage collection. Preserve exact results/RNG, ordering, warnings/failures, discard-all interruption and worker cleanup checks, wall/throughput/parent-worker peak/utilization/finish-spread measurements, defaults and scope-freeze review requirements. Independent confirmation at both worker settings remains required if initial materiality evidence is insufficient. Only dedicated isolated phase observations/chronology with unavailable economic instrumentation, including the initial separate start-up/staging observations and confirmation solely of those isolated-phase observations, are deferred by the exact broader package; the six-minute primary/conditional six-minute reserve savings require accepting that explicit deferral. If separate phase observations remain required instead, keep the six-minute booking provisionally and qualify/price them; public end-to-end totals do not substitute.

**Existing — integration/v0.3.0:macro_plan.md:595**

> Record dispatch, computation, collection and retained output separately.

**Replace only the phase-separation sentence with:**
> Record computation and retained output separately using existing public clocks and evidence. Separate dispatch and collection where existing credible telemetry permits; disclose unresolved components. Apply the accepted dispatch package to dedicated phase observations, without treating their absence as evidence of immateriality.

**Existing — integration/v0.3.0:macro_plan.md:1176–1185**

> - Separate worker start-up across folds (H9, daemon reuse), replication
>   of immutable inputs at staging (H1) and dispatch per job. If dispatch
>   has no material effect on WS3 wall time, record that finding and skip
>   the job-size comparison.
> - Where dispatch is material, compare the current one-candidate job with
>   4 and 16 candidates per `mirai` job. Include 64 only where enough jobs
>   remain to use the workers. Hold the grid, worker count, staging and
>   retention fixed. Within each job call the existing candidate evaluator
>   sequentially, with one live fold per worker. Keep strategy-first order
>   and avoid forced garbage collection per job.

**Replace those start-up/dispatch and job-size sentences with:**
> Separate worker start-up, immutable-input staging and dispatch using existing credible evidence where available. The maintainer alone judges dispatch materiality. Where isolated evidence cannot be obtained economically it remains unresolved, never immaterial by default. If retained evidence establishes a material dispatch cost and the maintainer judges it material, M5 is mandatory, not a separately optional authorization. Compare one-candidate jobs with widths 4 and 16; include 64 only where enough jobs remain to use the workers. Hold grid, workers, staging and retention fixed. Within each job evaluate the existing candidate evaluator sequentially, with one live fold per worker, strategy-first order and no forced per-job garbage collection. Preserve exact results/RNG, ordering, warnings/failures, discard-all interruption and worker cleanup checks, wall/throughput/parent-worker peak/utilization/finish-spread measurements, defaults and scope-freeze review requirements. Independent confirmation at both worker settings remains required if initial materiality evidence is insufficient. Only dedicated isolated phase observations/chronology with unavailable economic instrumentation, including the initial separate start-up/staging observations and confirmation solely of those isolated-phase observations, are deferred by the exact broader package; the six-minute primary/conditional six-minute reserve savings require accepting that explicit deferral.

<a id="workspace-replacement"></a>
### Separately selectable workspace option: Q11 and obligation 24

**Existing — integration/v0.3.0:macro_plan.md:1070–1076**

> - **WS9b.** On the WS3 workloads measure phase peaks for the parent and
>   concurrent workers, including private commit and working set. Verify
>   chunk-bounded result reconstruction, large cold reads, worker parity,
>   RNG equivalence and the supported worker envelope. Record admissible
>   counts, workload sizes, limits and practical worker guidance. Apply the
>   [paired H1 gate and shared-memory trigger](../contracts.md#contract-verification-release-gates)
>   where required. A four-worker measurement alone does not extend support.

**Replace the sentence beginning “Verify chunk-bounded result reconstruction” with:**
> Verify reconstruction correctness and large cold reads at two realistic sizes, worker parity, RNG equivalence and the supported worker envelope. Record output sizes and lifetime process peaks separately from any workspace interpretation. Independent proof that reconstruction workspace is chunk-bounded is not required for v0.3.0 under this option, and the release must withhold that stronger claim.

**Existing — dev/audit/ws3_ws9/obligations.md:57, obligation 24:**
> Phase peaks for parent and concurrent workers; chunk-bounded reconstruction; large cold reads; worker parity; RNG equivalence; the supported worker envelope and guidance
**Replace that register wording with:**
> Phase peaks for parent and concurrent workers; two-size reconstruction correctness, lifetime process peaks and retained output sizes without an independently demonstrated chunk-workspace bound; large cold reads; worker parity; RNG equivalence; the supported worker envelope and guidance

**Existing — measurement_decisions.md (Q11):214–216**

> Confirm x two means two fresh processes per workflow, hence four launches, rather than two processes shared across workflows. Select the rebuilt long-window ledger and public reconstruction/large-cold-read routes, with exact durable-answer checks and lifetime OS peaks honestly labelled. One size cannot establish a chunk bound.
>
> Options: add a second ledger size with the same content pattern, chunk setting, both workflows and repetitions, and require separate phase/workspace evidence at each size separating retained output growth from reconstruction memory. Record output rows/bytes and phase boundaries with live memory or another qualified workspace measure; do not infer workspace from a difference of lifetime peaks. Inspect native as well as R-side allocation; prescribe other evidence distinguishing output growth from reconstruction workspace; or explicitly except the bound claim. For the second-size option only, reuse the accepted design: **four extra launches/about 20 minutes**, night 2 or reserve, from `M:92`. This allowance is not a measured memory law; size/runtime must be rehearsed. A larger size can cost more. Other evidence is unpriced until specified; an exception is +0/0 and must identify the lost conclusion. **Owner recommendation:** confirm four base launches and add the second-size design, with actual size/phase evidence reviewed before claiming a bound. Lifetime peaks alone do not prove one.

**Replace Q11's separate workspace requirement, leaving its two-workflow/two-size/repetition booking intact, with:**
> Retain two fresh processes per workflow at each of two realistic ledger sizes, with the same pattern and chunk setting, exact independent durable-answer checks, output rows/bytes and lifetime OS peaks honestly labelled. Separate native and R workspace observation and an independent chunk-bound determination are not required under this option. Do not infer workspace bounds from lifetime peaks and do not claim a bounded workspace. Correctness, atomicity, refusals, recovery, native memory limits and resource disclosure remain unchanged.

**Earlier acceptance touched:** maintainer_decisions_campaign_revision4.md:99–102 accepts Q11 reconstruction evidence as submitted. Amend that acceptance only by the separately selected text above; the other accepted recommendations remain intact.

### Q7 remains operative outside each named deferral

> Any still-required figure that cannot be obtained returns to the maintainer with its obligation, exact gap, smallest remedy and price. Reporting its absence leaves the obligation outstanding. This includes fixed snapshot-opening setup versus hash work, proof integrity/corruption refusals, material-regression explanation at a useful resolution, native observer/census and overlap, effective thread/debug disclosure, and any retained separate start-up/staging or confirmation requirement. No blanket instrumentation waiver or silent qualification reduction follows.

### Trigger-by-trigger survival after the amendment

| Trigger and controlling source | Can it still be evaluated? |
| --- | --- |
| A/A on three cells — campaign_minimum.md:169: “A B ratio for a cell outside the A/A lies between 0.90 and 1.10, or one arm's spread in such a cell exceeds 5%” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| The matched grid at 100 x 756 — campaign_minimum.md:170: “B's `grid_12x90_n100` or `sweeps_12x90_n100` ratio is above 1.0” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| The second 100-candidate Sharadar run — campaign_minimum.md:171: “At the same worker count, the 100-candidate time per candidate differs from the 10-candidate median by more than 10%” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| Sharadar 1,000 candidates on one and two workers — campaign_minimum.md:172: “The four-worker run fails, or its time per candidate exceeds the scaled 100-candidate four-worker figure by more than 20%. The scale is measured, not assumed: the 10-candidate cell is run on both windows at four workers, and the ratio of its two per-candidate times scales the 100-candidate figure. Unexpected memory growth or a worker failure is investigated before the record is accepted” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| Walk-forward variants (anchored windows, carry against independent openings, extraction at 10 and 1,000) — campaign_minimum.md:173: “G2's walk-forward cell, which reruns the Cut 56 comparison like for like, gives a ratio above 0.85 (0.754 recorded), or a later cut changes the study assembly path” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| Timings of readers R3 to R7 — campaign_minimum.md:174: “A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design, or a cut after the count changes a reader's path, or a claim about read speed is wanted” | Yes: preserve all three predicates—unexplained SQL recount beyond designed changes, later reader-path change, and a read-speed claim. Missing qualified counts leave the first unresolved, never false. |
| The direct driver (V4) — campaign_minimum.md:175: “Obligation 16's own condition: the behaviour comparison holds first” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| The memory sampler beside timed runs — campaign_minimum.md:176: “Its neutrality check fails: then M3 runs in its own memory window” | Yes: either neutrality OR compatibility failure invokes separate worker-memory fallback; preserve both checks. |
| An eight-worker measurement — campaign_minimum.md:177: “A separate maintainer decision, after feasibility is recorded” | Yes: retained ratios, spreads, path-change review, behaviour prerequisite or explicit maintainer decision survive; no trigger is waived. |
| Dispatch materiality and Q16 confirmation — accepted decisions:74–77; macro plan:1176–1185 | The usual isolated decision/confirmation cannot be made from unavailable measurements. An independently established material finding can still be acted on and must be confirmed sufficiently. No absence-of-bottleneck claim follows. |
| Schur repeat/referral — accepted decisions:30–45 | Yes: full repeat whenever an initial ratio exceeds 1.00; confirmation is variation-aware across two valid records; ambiguity and every confirmed regression return for disposition. |
| H110/H117 material findings | Retained evidence can still trigger referral/research; deferred counters cannot establish the absence of a bottleneck. |
| Workspace option | It relinquishes the bound determination itself; lifetime peaks cannot evaluate it. Two-size correctness/resource evidence remains. |

### Requirement classes after splitting the original fourteen rows

The budget and working record split mixed rows without double-counting block costs: transaction/scaling investigation versus conditional feature/version optimization; retained residual-fold investigation versus exhaustive future detail; present transport counters versus future savings; representative feature qualification versus deeper reuse; five numerical H1 gates versus observer/overlap/parity/sampler qualification; opening/growth bounds versus other qualification and investigative follow-ups. Exhaustive commit-removal safety experiments are conditional optimization research. PMwR obligation 10 retains all four non-gating rows; direct-driver obligation 16/Q12 remains pending, not authorized or waived.



## Retained-row quotation completion (confirmation rows 133–138)

These retained rows defer nothing, but still need governing quotations. All macro-plan and contract quotations below use `origin/integration/v0.3.0`; earlier accepted decisions use `origin/plan/release-v0.3.0`. Line numbers identify those source versions, not this checkout's older copies.

<a id="row-133"></a>
### Five memory-ratio gates — retained, no loss

**contracts.md:4709–4729**

> - Changes to causal-history preparation, worker transport or fold memory
>   require the paired H1 resource check on the registered Sharadar workload
>   and Windows host. For each of a full-history `ledgr_run()` and a
>   two-candidate `ledgr_sweep()` on two local workers, alternate three fresh
>   processes per arm against a freshly built pre-change baseline.
> - **H1 memory revision 3.** For new comparisons the maintainer replaces
>   only the sampling and peak definitions of [history v12 Section 10](rfc/rfc_point_in_time_historical_projection_v0_2_x_synthesis_v12.md#10-detecting-evidence-and-release-gates)
>   and Cut 16 decision (9). Use the same monitor and boundaries on both arms.
>   For each stage take the parent process's Windows lifetime peaks for
>   working set and private commit through completion of all measured work.
>   For the sweep use Windows `PeakJobMemoryUsed` for the whole job from
>   launch through teardown. Never substitute individual peaks or periodic
>   sums. Disclose sampled summed working set separately when available.
>   Apply the [H1 measurement rules](manual/benchmark_methodology.qmd#h1-memory-revision-3)
>   for process coverage, counter reads and record validity.
> - Each of these five limits passes separately when the candidate median of
>   three peaks is at most **1.10 times** the corresponding baseline median,
>   using unrounded bytes. Incomplete evidence blocks certification. Preserve
>   prior records under their original protocol. A miss requires correction or
>   an explicit maintainer exception with a user-visible limit and a routed
>   follow-up.


<a id="row-134"></a>
### Observer, overlap, parity, sampler and guidance — retained, no loss

**macro_plan.md:1070–1076**

> - **WS9b.** On the WS3 workloads measure phase peaks for the parent and
>   concurrent workers, including private commit and working set. Verify
>   chunk-bounded result reconstruction, large cold reads, worker parity,
>   RNG equivalence and the supported worker envelope. Record admissible
>   counts, workload sizes, limits and practical worker guidance. Apply the
>   [paired H1 gate and shared-memory trigger](../contracts.md#contract-verification-release-gates)
>   where required. A four-worker measurement alone does not extend support.


**macro_plan.md:4005–4013**

> Unchanged in v0.3.0: the H1 record and its five limits at 1.10; the
> staged-copy measurement and its referral line at 10% of job commit; parent
> and concurrent worker memory evidence at 1, 2 and 4 workers on the
> synthetic and the real grid; worker parity; RNG equivalence; the supported
> worker envelope and its guidance. Eight-worker feasibility is recorded from
> the two- and four-worker runs: free memory and margin, process and engine
> thread counts. An eight-worker measurement runs only on a separate
> maintainer decision. No dependency, default, backend or support change
> follows from this amendment.


**contracts.md:4730–4739**

> - The same record shows that sequential, current-dispatch and
>   staged-dispatch sweeps agree on final equity, trade count, execution seed
>   and the snapshot, strategy and reproduction-key hashes; reports
>   `(workers - 1) * staged_invariant_bytes / median_sweep_job_commit`, below
>   10 percent of which shared-memory transport stays rejected and at or above
>   which it is routed to a maintainer decision rather than implemented; and
>   records the read-side peak of the full decision trace through
>   `ledgr_results(bt, "diagnostics")` and `ledgr_run_explain()`; a material
>   read cost is routed as performance work and never answered by weakening
>   the trace.


**measurement_decisions.md:280–288**

> ### Sampler sequence to carry into the night sheet
>
> The accepted ordering constraint is confirmed by `M:128-134`: the reference range precedes neutrality, and both neutrality and compatibility precede sampling beside timed grids. `N/night2.csv:3-4` still combines a four-launch neutrality/compatibility placeholder and puts all of D after it. These copy-ready instructions replace that interpretation; the sheet itself is outside this document task's two-file edit scope and still needs the approved commands and prices.
>
> 1. After C, run D's same five unsampled G1 100-candidate/four-worker observations first, saving that cell's own range. They remain five of D's 45, and their time remains in D's 98 minutes.
> 2. Run the four strictly alternating sampler-on/off neutrality observations, same workload, input and grid. Require the absolute median difference to be strictly less than that saved five-process range, as accepted; equality does not pass.
> 3. Under recommended Q3(B), run the separate same-build, sampler-on-in-both-arms 16-slot compatibility record, with `mode=aa`, distinct installed arm libraries, no overlay, shared `check.R --aa`, and the slot-bound sample proof in Q3. Add about 12 minutes and 16 slots to the night sheet before the remaining D cells. Assign this record's qualified sampled phase evidence to the moved D cell; do not reclassify its five unsampled clocks as sampled.
> 4. Only after both checks pass may the remaining D and E timed cells carry the qualified sampler. Preserve private-commit and working-set phase coverage, process/thread counts, overlap evidence and the eight-worker feasibility outputs. Account for D once: move its five processes, do not add five more.
> 5. If either check fails, keep sampling disabled beside D/E timing and invoke the separately scheduled M3 memory window: G1/G3 at 100 candidates on one/two/four workers, about 65 minutes on reserve, with parent/concurrent-worker and overlap evidence. Thirty launches is the six-cell, five-observation option under Q14; confirm its fit. Do not waive M3 or treat the compatibility work as the fallback. Preserve invalid attempts and require disposition before another attempt. The night sheet and reserve plan must carry this branch before launch authorization.


<a id="row-135"></a>
### Schur — retained, no loss

**macro_plan.md:1173–1175**

>   original gap persists. Report isolated fold and full run separately for
>   each comparison. Route any confirmed regression for correction before
>   release. The Cut 52 exception does not carry forward.


**maintainer_decisions_campaign_revision4.md:30–45**

> **Schur confirmation — approved with one clarification.** [Q2]
>
> Retain the proposed initial record and conditional full repeat whenever an
> initial comparison exceeds 1.00.
>
> A regression is confirmed when the same comparison and clock show a
> reproducible slowdown across both valid records that is distinguishable
> from the demonstrated measurement variation.
>
> Two marginal ratios above 1.00 within measurement noise are insufficient by
> themselves to establish a confirmed regression. Return ambiguous cases to
> me with the underlying observations and spread before disposition.
>
> Retain all three comparisons, both clocks, identical economics and referral
> of every confirmed regression for correction before release, including a
> composed-only regression.


<a id="row-136"></a>
### Other qualification, PMwR and pending driver — retained, no loss

**maintainer_decisions_campaign_revision4.md:47–57**

> **Version-comparison protocol — approved as recommended, subject to the
> independent protocol review.** [Q13]
>
> Accept the proposed eight-cell comparison and exact three-cell A/A subset
> covering `run_10x7200`, `book_12x90_cold` and `sweeps_12x90_n100`.
>
> Retain all calibration reinstatement triggers.
>
> The verified-opening protocol proceeds separately through qualification and
> registration after correction and qualification of the attempt association.
> All existing gates and attempt-integrity requirements stand.


**maintainer_decisions_campaign_revision4.md:83–102**

> - **Cold reads.** [Q17] Staged booking is acceptable. Establish the complete
>   applicable surface and scale inventory and its estimated cost before final
>   schedule approval. The initial five cold summaries do not establish
>   complete coverage. Preserve genuinely cold processes, separately
>   attributable peaks and all required repetitions.
> - **Verification clocks.** [Q15] Confirm the proposed whole durable book as
>   the warm experiment workload. Use seven independent processes per tiny
>   fixture with the proposed combined clocks, subject to rehearsal and
>   disclosure of clock-order effects.
> - **Worker parity.** [Q9] Retain complete same-input economic comparisons on
>   both five-year grids. Untimed parity supplies no sequential timing
>   reference or quantitative speedup claim.
> - **Missing evidence.** [Q7] Any required figure that cannot be obtained
>   returns to me with the relevant obligation, proposed remedy and price.
>   Reporting its absence leaves the obligation outstanding.
>
> The remaining recommendations are accepted as submitted, including the
> historical signal comparison [Q5], snapshot-growth companion [Q6a], sampler
> sequence and fallback [Q3, Q14], reconstruction evidence [Q11], overlap
> assessment [Q8] and memory investigation requirements [Q10].


**obligations.md:33–33**

> | 10 | Four PMwR rows, recorded, not gating; validate on the frozen build under the rerun and reuse rules | MP [revision 35](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35) | bench repository | Bench development records at `f40f158e`, PMwR 1.3-1. Class 2 for PMwR rows (image, host and adapter unchanged), 6 for ledgr rows | Plan names 1.3-0. Bench method departs from D7 and D8. Records not at a public commit | ledgr-side amendment; rerun of ledgr rows on the frozen build | Release record; no threshold | R |


**maintainer_decisions_campaign_revision4.md:59–66**

> **Direct driver — leave pending.** [Q12, second part]
>
> Retain the current implementation. No direct-driver behavioural
> investigation, timing or implementation change is authorized at this point.
>
> Keep the conditional obligation visible and return it for disposition if
> the integrated measurements establish a sufficiently material reason to
> pursue it. Do not silently discharge or waive it.


<a id="row-137"></a>
### Opening and growth bounds — retained, no loss

**contracts.md:4768–4774**

> - The production rule-6 encoder must reproduce the independent byte and root
>   pins on Windows and Ubuntu. The [rule-5 amendment, Section 4](rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#4-detecting-evidence-before-adoption)
>   binds local floor-version evidence, tiny/default installed gates and
>   one-thread growth. Report every installed one-thread loss to the
>   maintainer. Hosted-CI clocks do not gate. The [Cut 57 disposition](ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition)
>   accepts the recorded misses for that cut alone. No corrected W1 result
>   or change to the general limits follows.


**origin/prep/ws9-verified-open:dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1/protocol.md:45–63**

> ## Retained rules
>
> Verbatim from `cut57-snapshot/protocol.md:65-71`, annotated by status:
>
> > For each tiny fixture: same-build median absolute paired difference at most
> > 5 ms and comparative paired median slowdown at most 10 ms. For default
> > Sharadar: paired median saving strictly exceeds its A/A median absolute
> > difference and candidate median peak memory is no higher. Report any
> > positive paired median slowdown at one thread for maintainer disposition;
> > four threads, dense and large facts are report-only here. Growth gates are
> > separate. No invalid, dropped, late or retried pair is treated as green.
>
> - **Gate:** each tiny noise <= 5 ms and comparative paired slowdown <= 10 ms.
> - **Gate:** default Sharadar saving strictly exceeds A/A noise and candidate
>   median peak is no higher.
> - **Referral:** positive one-thread paired median slowdown goes to the maintainer.
> - **Report-only:** four threads and large facts; dense is outside this matrix.
> - **Separate gate:** the growth companion retains its 1.10 limit, unchanged.
> - **Validity rule:** no invalid, dropped, late or retried pair counts as green.


**measurement_decisions.md Q6a:168–170**

> (a) Source: "The growth companion" / "and its 1.10 limit are separate and unchanged." (`M:116-117`); `if (any(ans$exponent[ans$arm == "candidate"] > 1.10)) quit(status = 1L)` (`dev/bench/v0_2_3_cut33_snapshot/run-growth.R:59`). The script defines four sizes in each of two bar layouts and three fact sizes, three observations and two arms (`run-growth.R:24-37`): **(4 + 4 + 3) x 3 x 2 = 66 launches**.
>
> Options: after H on night 1 if rehearsal leaves room; or reserve under the same exclusive conditions. Both add 66 launches/**g minutes, unknown until rehearsal**, not zero. Rebuild the registry first. **Owner recommendation:** reserve provisionally, then move after H only when g is known and booked. The binding exponent limit stays unchanged.


<a id="row-138"></a>
### Public inspection/publication — retained, no public-facing measurement relinquished

**macro_plan.md:1090–1112**

> - **Inspection memory and scaling (WS9a).** Record cold and repeated time,
>   retained heap, transient allocations, process peaks and used versus free
>   DuckDB blocks separately. Check D3 on long single-name and broad runs.
>   Scale publication across sessions and folds, realistic grid widths and
>   replacement. The 1,000-pair grid used 4–5 extra blocks and took 258–314 ms
>   to read explicitly. Ordinary open read no grid payload. Check the full
>   completion block, index costs, typed binding query and eager comparison
>   (2–4 ms repeated on 2,000 rows). Compare against the delivered readers.
>   These synthetic observations are neither ceilings nor H1 evidence.
> - **Cut 55 measurements.** [The installed comparison](../../../dev/identity/native-boundary.md#cost-observations)
>   found faster 1,000-row saves and reopens alongside slower synthetic
>   sweep execution. WS3 and WS9a will isolate setup, repeated seed and
>   linked-run checks, grid binding, schedule validation, detached audit
>   records and promotion. With 18,018 scores the expanded native table
>   retained 5.90 MB against 4.27 MB. Price the roughly 90 MB temporary
>   heap estimate separately. On the two-fold 1,000-pair example the
>   process working set rose from 361.5 to 568.0 MB and private peak
>   from 383.0 to 601.7 MB. At Cut 55 close the maintainer accepted
>   this observation and assigned [the investigation](../../../dev/identity/native-boundary.md#session-peak-investigation)
>   to WS9a. The [training investigation](#sweep-assembly) isolated the
>   increase after candidate evaluation, before grid publication and reopening.
>   Include cold cash digests and histories alongside points. Preserve
>   all corruption checks.


**obligations.md:47–47**

> | 19 | Inspection and publication costs: by-ID reads against one open (762 to 863 against 386 to 427 ms at 1,000 candidates, two folds); repeated seed derivation; linked checks; point reads at a million decisions | MP WS9, [revision 57](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-57), [revision 58](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-58) | R1 to R6, WF4 | Cut 55 baseline at `df69f65b`; Cut 58 closeout counts on an installed build equal to the baseline. Counts class 1, times class 6 | WS11b owns overlap and may retire or add readers | Cold and repeated time, proofs, rows decoded against used, peak | WS11b's dispositions cite it | I |


**obligations.md:48–48**

> | 20 | Inspection memory and scaling; D3 on long single-name and broad runs; publication across sessions, folds and grid widths | MP WS9 | R1 to R5 | Synthetic observations, "neither ceilings nor H1 evidence". Class 6 | - | Fresh record | Report | I |


**obligations.md:49–49**

> | 21 | Cut 54 and 55 measurements: save and reopen of 1,000 rows, session peak (361.5 to 568.0 MB working set), grid binding, detached audit records | MP WS9 | G2, WF1, R5 | Paired observations across `df69f65b` and `8a458b40`. Class 4 for the peak (Cut 56 removed the bind), 6 for the rest | Cut 56 changed assembly | Fresh record | Report | I |


## Remaining trigger entries and evidence invalidation

| Trigger | Evaluation after amendment |
| --- | --- |
| Staged-copy share at or above 10% of median job commit — contracts.md:4733–4735 | Retained staged bytes/native job counters evaluate it; route to the maintainer, never implement transport automatically. |
| Unexpected grid memory growth/worker failure — campaign_minimum.md:172 and Q10 | Retained parent/concurrent memory and scaled-cost/failure evidence must be investigated before acceptance; missing coverage remains unresolved. |
| Second memory interval — accepted Q1 attribution need | A second interval remains conditional on attribution need; qualify its own baseline/inputs/observer and register/approve separately. Adds 12 process launches/45 reserve minutes plus unknown qualification. |
| Verified-opening one-thread slowdown — contracts.md:4770–4774 and six-cell protocol | Any positive paired one-thread slowdown returns to the maintainer; traced Cut57 clock is now decided, no gate/referral is waived; 800,000 facts remains report-only. |
All three reader predicates remain independent: missing qualified SQL counts leave only the unexplained-count predicate unresolved; later path changes and a speed claim can still fire. The direct driver remains dormant pending authorization. Changes to measured paths, inputs, environment or protocol require applicability/invalidation review under measurement_matrix.md section 5 and the recorded protocols; a changed commit alone is not blanket invalidation, and unchanged observations are not automatically reusable.
## Full-profile scope reconciliation

Macro-plan:4015–4016 keeps the one-worker profile and short-book attribution/counts/clocked split in full. Retain those public profiles, representative matched attribution and rule-16 explanations; the proposed amendment changes only specifically named dedicated exclusive/count/commit experiments and deeper optimization detail. It must not be read as dropping the retained split. Counter duty and future savings research are separate rows; retained residual-fold investigation gives up no claim.
Wire/action wording search uses macro_plan.md:1037–1042. Feasible existing serialized-object bytes/census and unused-column observations stay; exact wire traffic/action-read counters needing dedicated work are the proposed deferral. No staged-object measurement is relabelled as actual wire traffic.

### Future transport research and retained full-profile boundary

**origin/integration/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:4000–4003**

> For v0.3.0 the shared-memory feasibility comparison (staging against
> shared immutable inputs at 2, 4 and, where feasible, 8 workers) is not
> measured. It moves, with its research questions, to the sweep-architecture
> RFC, which owns any decision on worker transport.

**Same source:4015–4016**

> **Also decided.** The one-worker phase profile and the short-book
> attribution, counts and clocked split, stay in full. Verified opening uses

The first governs conditional comparative transport research, not a waiver of present counter evidence; the second keeps representative profiles and short-book attribution/counts/clocked split unless a named, accepted amendment changes a specific dedicated detail.


## Bounded third-round disposition notes
These replacement texts remain proposals until selected. Obligations 4 and 26 now each have exact replacement wording beside the existing register text. Deferring dedicated isolated-phase confirmation does not defer independent confirmation still needed for the maintainer's materiality judgment. Unpriced triggered M5 remains mandatory, with all retained comparison controls. Rejecting the package retains Q7's exact-gap, remedy and price duty; it does not presume product instrumentation.
Row 118: diagnostic initialization and validation are named; existing feasible operation counts survive, while proposed new exact CPU counters are deferred. Row 125: feasible serialized-byte and unused-column observations survive; unavailable retained evidence returns under Q7. Row 128: missing recounts leave only the unexplained-count predicate unresolved; changed paths and a speed claim can independently trigger timing.
The afternoon direction authorizes one bounded third correction round for dispatcher, reads, grids, short books, verified opening and this paper. Fix findings ordinary execution can produce; hand-edited records may be documented as limitations only where their detection is not explicitly required and their omission does not compromise substantive qualification. The traced Cut57 opening clock is decided; its 800,000-fact cell is report-only, with tiny limits, private obligations and positive one-thread referral intact. The observer's 15-minute slot for synthetic controls only is authorized and scheduled by the release lead; failed controls are reported before committing memory work to a night. These decisions do not accept the dispatch or workspace amendment.
Cut 56's expectation is approved, not yet bound. Its port is in a second correction round; rule-5-to-6 snapshot hash and feature-engine fingerprint are accepted as pinned build-specific values. Other unexplained differences refuse. Obtain a per-record reuse disposition before measurement through the existing owning review, and retain the required D5 disposition at workstream close: [record inventory](record_reuse_table.md). Neither night is authorized.

The afternoon decisions stated here are attributed to the maintainer's message to WS3/WS9 of 2026-12-30; the verbatim record is pending. The synthetic-controls-only slot does not authorize a memory record or either night. Decision 3 adopts the proposed non-workspace deferrals in the working audit: dedicated isolated-phase confirmation only is deferred, surviving materiality confirmation remains owed and unpriced, and the exact in-run feature split is optional only where sufficient independent preparation evidence remains. Decision 4 adopts only the separately selectable reconstruction-workspace proof waiver. All retained requirements and conditional triggers survive.
