# Measurement decisions, revision 2

This replaces revision 1 of `measurement_decisions.md`, which narrowed owed evidence, overbooked three campaigns and misstated maintainer questions. Revision 2 follows the accepted campaign and the independent check, with source quotations and explicit costs.

Document preparation only, 2026-12-29. Nothing was run, registered or approved here.

Source addresses are repository-relative. `A/` = `dev/audit/ws3_ws9/`; `N/` = `dev/audit/ws3_ws9/night/`; `T/` = `dev/bench/timing/`; `MP` = `inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md`; `O` = `A/obligations.md`; `X` = `A/measurement_matrix.md`; `M` = `A/campaign_minimum.md` revision 3; `F` = `A/campaign.md`. `D` and `I` mean `dev/release/v0.3.0/maintainer_decisions_2026-12-29.md` and `maintainer_instruction_minimum_campaign.md`, read with `git show origin/plan/release-v0.3.0:<path>`. Line numbers refer to those source versions. Quoted fragments are exact; adjacent prose is the owner's disposition.

Prices count fresh measurement processes, including harness slots, rather than parent drivers. Estimates are not limits. Daytime counts, profiles, qualification and rebuilds have no exclusive window. Unknown time is not zero. Recommendations are proposals, not new accepted requirements.

## 1. Settled by the campaign owner

| Item | Accepted text | Setting and retained evidence |
| --- | --- | --- |
| H1 controls | "Incomplete evidence blocks certification." (`inst/design/contracts.md:4469`); "Registration; approval per attempt; private input revalidated" (`M:216`) | Reuse the private revision 3 register/measure/replay driver after inspecting its interface. Qualify rebuilt inputs, reader and dispatch controls, native counters and heap controls; freeze a fresh registration. Last-record inputs are a recipe, not automatic qualification. Baseline is Q1. |
| Instrumentation | "Do not time traced runs." (`X:21`); "Separate pass, same workload, alternating arms, at least two processes per arm" (`X:20`); "Maintainer authority over exceptions, material findings and changes to accepted requirements." (`I:22`) | Counts and profiles run outside timed processes. Use non-mutating tracing and `Rprof`; assign no function into an installed namespace. Never discharge a figure as not obtained. If this cannot yield a figure, refer that named figure, its obligation and the required seam under Q7. |
| V2 | "First verified open against repeated forced verification against warm use of a verified preparation" (`X:196`); "V2: first, forced and warm verification (8)." (`M:90`) | Two tiny fixtures. Per fixture, four fresh processes clock the first verified open and then the warm second use in that same process. Three other processes establish a verified preparation before clocking forced re-verification. Thus 2 x (4 + 3) = 14, not 30. Open through useful result is the clock; report public close separately. A separate daytime trace checks actual hash verification and warm reuse against unchanged root/seal identity and equal useful work. This is diagnostic V2, not V1's gates. |
| C repetitions | "early against late books and a fresh store at book 51, clocked" (`M:85`); "matrix.csv pairs must be one integer of at least 8 (found %s)" (`T/protocol.R:77`) | Eight cross-build pairs of 100-book series = 16 harness slots; two reset series per build = four more. Report books 1-10 against 91-100 and ms/book with variation. Retain all durable fills, cash, holdings and equity and verify every trading book. The harness subtotal includes these 16 slots. |
| C attribution | "Kept in full:" (`D:312`); "Matched record on the retained build; profile; disposition" (`O:29`); "Elapsed and scaling per operation; interruption checks before calling anything avoidable" (`O:41`); "In the S6 profile; end-to-end benefit before any proposal" (`O:45`) | Restore obligations 6, 7, 13 and 17 and S4-S7. Separate alternating phase profiles, at least two processes per arm, cover open/checks, history preparation, registration/resume, P1-P5, terminal publication, result reads and close. Count connections, marker reads, appends by table, diagnostic initialization/validation, reads, transactions, checkpoints, package-version calls and feature-record work. Include flat and ordinary prices and registration/certification/fingerprinting attribution. Record rows by evidence category and store bytes at books 0/10/50/100, including used/free blocks. Isolate transaction and checkpoint costs as the store grows where obtainable, outside the wall-time series. Counts and profiles have no window and no speed verdict. |
| C interruption controls | "interruption checks on both sides of each commit before any repeated step is called avoidable." (`X:135-136`) | Inventory the actual commit boundaries on both builds. Exercise interruption on both sides of every such boundary, not merely at selected book numbers. Include the reset path. Check persistent evidence, safe reopening/retry and contracted refusals on disposable stores. Retain unspecified outcomes as findings for disposition. The old book-50 fault is a precedent, not complete coverage. Missing isolation/control seams go to Q7; no integrity repeat is called avoidable meanwhile. |
| Sampler reference and M3 collection | "four extra processes alternate sampler on and off" (`M:130`); "job counter plus sampled working-set sum (disclosure)" (`X:207`); "Never substitute individual peaks or periodic sums." (`inst/design/contracts.md:4463-4464`) | Move the same five unsampled G1 100-candidate/four-worker processes ahead of neutrality, with the same input/grid. They remain part of D's 45. Keep native job peaks, parent peaks, process/thread identities and separately disclosed samples. Seeing every worker once is only a coverage check. It does not establish overlap frequency or peak. See Q8/Q3 before sampling timed D/E. |
| G1/G3 parity | "exact candidate economics/seeds/order across worker counts, allowing only explained product-generated identity/time fields" (`N/measurement_scope.md:24`); "every D and E cell compares its results" (`M:124`) | Freeze the `cut33_momentum` recipe, parameter grid, prepared experiment and retained-output settings before rehearsal. Compare the whole candidate result across 1/2/4 workers, including exact economics, seeds and order. Explain every excluded product-generated identity/time field. Final equity and trade count alone are insufficient. Missing E worker cells are Q9, not a subset waiver. |
| G4 | "fixed per-candidate cost against per pulse and per diagnostic" (`O:50`); "One-worker phase profile on G1 at 100 and G3 at 10" (`X:154`) | Two profiles on each named input, four processes within D's eight minutes. Separate preparation, candidate start, P1 market/valuation, context, strategy, transitions/accounting, diagnostics and result construction. Report fixed per-candidate cost against per-pulse and per-diagnostic cost, with experiment/input/instrument/retained-record normalization where applicable. Profile shares are not available savings. |
| G2 oracle work | "after the cause is confirmed by diffing the four hashed fields" (`A/parity_readiness.md:22`) | Compare fields before proposing new digests; preserve the historical assertion. Explain candidate IDs, execution seeds, final equity and trade counts, plus schema and fold-handle changes. An unexplained difference leaves the oracle unresolved. Q6(b) owns acceptance. |
| J allocation | "phase clocks at 2 and 4 workers (6). The sampler's neutrality check (2)." (`M:92`) | M4 uses two processes: one at two workers and one at four. Compare first against later jobs inside each; separate launch, replication, dispatch and collection on the production route. M8 has four processes, two per workflow provisionally for budgeting, with interpretation/scaling evidence in Q11. Neutrality has four. Thus 2 + 4 + 4 = 10. Payload bytes and native action usage are daytime counts. |
| G allocation and cold boundaries | "19, and 5 for counts" (`M:89`); "successive points, stopped and no-action cases" (`X:180`) | R1 five, real lifecycle five, fill-heavy warm reads five, stopped-run reads two and no-action reads two = 19. Each observation starts in a fresh process. Each R1 process covers the selected synthetic shapes and private largest run, with summary and every focused read; R2 covers full/point/history, successive points and its named status control. Use an independent fixture copy and fresh snapshot/run handle for each required cold surface, then its second call for repeated use. No earlier surface may warm that handle's cache. Label cold-handle and cold-process boundaries; do not call a later surface a cold process. Freeze the surface/scale assignment and full public answer projections before rehearsal. Keep true inactive controls valid. |
| Real lifecycle | "cold preparation, feature preparation, the durable run through its results, reopening, x five (10)" (`M:89`); "It covers neither stopped runs nor no-action cases" (`M:185`) | Use the rebuilt private long-window workload. Record all four clocks, through owed results. Do not duplicate Cut 43's covered completed-real read interval. |
| Reader counts trigger | "A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design" (`M:174`); "No trigger replaces evidence that is required in any case." (`M:179`) | Recount R1-R7 statements, proofs and rows decoded against used in five daytime processes. Attribute designed additions from the actual changes. Any unexplained difference fires the accepted R3-R7 timing trigger. Later reader-path changes or a read-speed claim also fire it. Full G costs about 60 processes/60 minutes (`F:74`), against 19/40 here: the source-level reinstatement allowance is about +41 processes/+20 exclusive minutes on reserve/night 2. That is a full-G envelope, not a measured marginal R3-R7 unit price. |
| F clocks | "the private 26-fold study x two" and "with the repeated promotion" (`M:88`); "A repeated promotion must reuse the same reviewed view" (`X:169`) | Keep rolling synthetic x five, private 26-fold x two, extraction/promotion at 100 x five. Extract by handle; report setup and close alongside the main clock. Check fold sequence, seeds, held-out economics, persisted/reopened equality and same-view reuse. Absolute clocks do not discharge obligation 18. |
| E inputs | "The comparison states both historical windows and accounts for" / "their difference with a scale measured on the 10-candidate cell." (`M:286-287`) | Full representative history and its last five calendar years, same universe and identical ten-candidate grid. State both windows in every comparison; exact dates remain private. Four-worker ten-candidate cells run on both windows x five. This supplies the time scale, not a 1/2-worker parity reference on five years. No representative-workload change is implied. |

## 2. For the maintainer

Costs are incremental unless stated otherwise. Zero increment means reuse accepted observations, not waive unresolved evidence. Proposed command paths below must still be written or qualified; none is claimed to be a working candidate command.

The fourteen questions at a glance; each has its sources, options and arithmetic below.

| Q | What is to be decided | Owner's recommendation | Added cost if taken |
| --- | --- | --- | --- |
| 1 | Which changes the H1 record qualifies, and so its baseline | None until the interval is named | None: 12 launches, 45 minutes are booked |
| 2 | What confirms a Schur regression, for all three comparisons | Review all three and both clocks; refer any confirmed regression. No number proposed | None at first |
| 3 | A sampler record the checker accepts | Keep the four on/off launches; add an eight-pair same-build record with the sampler on in both arms | +16 launches, +12 minutes, night 2 |
| 4 | When dispatch is material | Review the isolated dispatch figure after M4. No number proposed | None; M5 is unpriced if called |
| 5 | Obligation 18's comparison with `19c05266` | Four paired cells with the warm and plain controls and the connection attribution | +64 slots; 7.2 minutes plus workload time unknown until rehearsed; reserve |
| 6a | A slot for the growth companion (1.10 limit) | Reserve; move to night 1 once its time is known | +66 launches; time unknown |
| 6b | New digests for the Cut 56 recheck | Approve only when every field difference is explained | None |
| 7 | Figures that tracing cannot supply | Return each such figure with the seam it needs | Daytime, unpriced |
| 8 | What shows the sampler caught worker overlap | Rehearse first, then set the rule | One daytime launch |
| 9 | Worker parity on the five-year cells | Untimed one- and two-worker runs of both cells, for results only | 4 launches, about 112 minutes by day |
| 10 | How memory growth at 1,000 candidates is judged | Agree the review method before the record is accepted | None at first |
| 11 | Evidence for chunk-bounded reconstruction | Confirm four launches; add a second ledger size | +4 launches, +20 minutes |
| 12 | Owners and commands for V3, V5 and conditional V4 | The campaign owner takes all three; V4 stays conditional | Daytime, unpriced |
| 13 | Acceptance of `ws3-integrated-1` with its A/A subset; registration of the six-cell V1 protocol | Accept and register after inspection | None |
| 14 | The fallback memory window if a sampler check fails | Reserve it now | 65 minutes, only if it fires |

With every recommendation taken, night 2 goes from 340 to 372 minutes and the two nights from 629 to 642 to about 668 to 681, plus the growth companion's and obligation 18's workload time, which only a rehearsal can price (section 3).

### Q1. H1 baseline and what the comparison qualifies

Source: "processes per arm against a freshly built pre-change baseline." (`inst/design/contracts.md:4456`); "These observations and the five passing H1 ratios concern `e9b46a70`." and "Do not subtract the tiny savings or credit them to `5359b7d3` on W1." (`inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md:181-182`).

Name the intended change interval, then its baseline. Source-supported candidates are `e9b46a70`, the last passing H1 candidate; `5359b7d3`, the corrected Cut 57 build with no full installed comparison (`O:43`); and `4bbd890d`, the current baseline whose product equals Cut 58 (`X:69`). The first also measures the correction. The second isolates later changes only after fresh baseline qualification. The third qualifies changes after the current baseline, not earlier cuts. `be7c1d87` is explicitly the pre-Cut-57 snapshot comparator (`X:72`); v0.2.2 `7539be45` is a historical release arm (`X:68`). Either could be chosen for that broader interval only after demonstrating H1 workload/observer compatibility. None is automatically the required H1 baseline.

Each alternative uses the already booked 12 processes/45 minutes on night 1; fresh qualification/registration takes unpriced daytime work. A second interval adds another 12/45 plus qualification. **Owner recommendation: no recommendation on the commit until the intended interval is named.** Qualify rebuilt inputs and all controls and register before attempt approval.

### Q2. Schur confirmation and referral for all three comparisons

Source: "Report isolated fold and full run separately for" / "each comparison. Route any confirmed regression for correction before" / "release. The Cut 52 exception does not carry forward." (`MP:1162-1164`). The checker computes `cells$ratio <- cells$median_candidate / cells$median_base` (`T/check.R:287`); Cut 56 thresholds are `sweep,1.000` and `walk,1.000` (`T/protocols/cut56-assembly/thresholds.csv:2-3`).

Options: approve an explicit review rule using the existing 32 handwritten slots and ten composed observations for all three comparisons; or prescribe additional confirmation measurements before referral. The historical 1.000 ratio screen is only a screen. It does not define confirmation. A composed-only regression must also enter the rule. Descriptive clocks can support a reviewed verdict; they are not automatically exempt from referral.

**Owner recommendation:** review all three comparisons and both clocks, referring any confirmed regression, including a composed-only one. No quantitative confirmation rule is recommended from these sources. Initial work remains 42 processes/12 minutes, night 1, +0. Extra confirmation depends on the rule: repeating the complete existing design would be a +42/12 option on reserve; a narrower design must be priced when named. Q7 covers the isolated-fold figure without historical namespace replacement.

### Q3. A sampler record that actually passes `--aa`

Source: "if the two medians differ by less than the cell's own five-process range," / "and compatible if the harness checker accepts a record made with it" / "running." (`M:131-133`); "--aa needs both arms on one commit" (`T/check.R:104`); "matrix.csv pairs must be one integer of at least 8 (found %s)" (`T/protocol.R:77`).

Option A: replace the four-launch on/off check with eight same-build on/off pairs, retaining the strict comparison against the original five-process range. Use one commit on both arms, no overlay, distinct installed arm libraries, `mode=aa`, and `check.R --aa`. The proposed protocol wrapper reads the existing child `--arm` argument (`T/measure.R:11-13`) and selects on/off by that recorded arm. Save slot/PID/state/sample evidence and qualify the toggle before use. `measure.R` supplies `args$.arm` only for an overlay (`T/measure.R:57-59`), so the wrapper must not assume that field exists in A/A. An overlay is not an A/A shortcut. Cost: 16 instead of four launches, **+12 launches/+10 minutes**, night 2: 16 x (2/4) + 4 - 2 = 10. The 2/4 minutes per launch comes from the accepted four-launch/two-minute check (`M:130,259`); four install minutes are from `F:51`.

Option B: retain four on/off neutrality launches, and add an eight-pair same-build compatibility record with sampling on in both arms. Same commit, no overlay, distinct arm libraries, mode A/A, unchanged shared checker with `--aa`. Save sampler start/stop, process identity and nonempty sample coverage per slot, bound to that record. Sampler state belongs in sidecars; the useful-work string stays equal. Cost: **+16 launches/+12 minutes**, night 2 before sampled D/E: 16 x (2/4) + 4 = 12.

Option C: an explicit exception to protocol compatibility, +0 launches/+0 minutes, changes the accepted requirement. **Owner recommendation: B**, preserving the four-launch neutrality design without arm-dependent toggling. No work-check-only substitution is proposed. Either failed check invokes Q14.

### Q4. Material dispatch, measured separately

Source: "Separate worker start-up across folds (H9, daemon reuse), replication" / "of immutable inputs at staging (H1) and dispatch per job." (`MP:1165-1166`); "Include 64 only where enough jobs" / "remain to use the workers." (`MP:1170-1171`). The staged-copy line instead divides by `median_sweep_job_commit` (`inst/design/contracts.md:4476`).

Options: maintainer review of dispatch's separate effect on WS3 wall time; or a maintainer-specified dispatch-only numeric trigger with its own rationale. The sources give no number for the latter. Startup plus replication plus dispatch is not the trigger. Keep the staged-copy 10% share of job commit separate.

Both trigger-review choices use the accepted two M4 processes/six minutes, night 2, +0. If M5 is called, name grid/worker/staging/retention and admissible job counts before pricing launches/minutes. Price is presently unknown, reserve, not absorbed into J. **Owner recommendation:** review the isolated dispatch finding first; no numerical threshold recommendation. Retain current dispatcher/defaults unless separately authorized.

### Q5. Obligation 18, controls and connection attribution

Source: "Separate" / "first use from warm repeats and plain construction. Keep inner signal" / "checks." (`MP:1046-1048`); "measure the cost of" / "reacquiring the snapshot connection" (`MP:1052-1053`); "If the cost is negligible, leave the path alone." (`MP:1058`). `O:46` requires "Fresh-process comparison on `19c05266` and the retained build".

Option A: a new four-cell paired protocol: first signal experiment setup, warm signal setup, plain construction, and repeated promotion of the same reviewed selection to its completed run. Eight pairs each: **4 x 8 x 2 = 64 slots**. Separate cold first use, warm calls and setup; never prewarm the first-use signal cell. Add a separate alternating attribution pass, at least two processes per arm, isolating snapshot-connection acquisition/calendar work inside repeated promotion. Preserve independent completion verification, first audit, refusals and identical economics. Verify the sourced script on the retained build with the `call-probe.R script verify` invocation required at `MP:1050`; inspect its interface before giving the installed command.

Price A: +64 timed launches, at least four daytime profile launches and the sourced-script verification process. One protocol install is four minutes (`F:51`); slot overhead is 64 x 3/60 = 3.2 minutes (`F:50`). Let W18 be total whole-process workload seconds over those slots, excluding that overhead. Exclusive price is **7.2 + W18/60 minutes**, reserve after F on night 2. Daytime attribution/verification time is additional and unpriced. The source gives first-signal observations of 50/50 and 80/100 ms but says installed cold cost remains uncertain (`dev/bench/v0_2_3_cut52_helpers/README.md:2355-2362`). It does not price current repeated-promotion setup, warm controls or whole slot work. The old +10-minute estimate is withdrawn; a numerical workload price needs rehearsal. Profile samples are not a speed estimate.

Option B: explicitly defer the named historical comparison: +0 launches/+0 minutes, but obligation 18 remains pending until that deferral is granted. F's 12/30 absolute record stays in either case. **Owner recommendation: A, subject to pricing W18 before booking.** Do not omit warm/plain controls or connection isolation.

### Q6. Growth slot and G2 digest approval

(a) Source: "The growth companion" / "and its 1.10 limit are separate and unchanged." (`M:116-117`); `if (any(ans$exponent[ans$arm == "candidate"] > 1.10)) quit(status = 1L)` (`dev/bench/v0_2_3_cut33_snapshot/run-growth.R:59`). The script defines four sizes in each of two bar layouts and three fact sizes, three observations and two arms (`run-growth.R:24-37`): **(4 + 4 + 3) x 3 x 2 = 66 launches**.

Options: after H on night 1 if rehearsal leaves room; or reserve under the same exclusive conditions. Both add 66 launches/**g minutes, unknown until rehearsal**, not zero. Rebuild the registry first. **Owner recommendation:** reserve provisionally, then move after H only when g is known and booked. The binding exponent limit stays unchanged.

(b) Source: CSV records `simpleError identical(hash, expected[[kind]]) is not TRUE` for sweep and `ok` for walk (`A/runner_readiness_4bbd890d.csv:3-4`). Both rows name build `4bbd890dea8bb6af5346f38cb29ade6b1a1013da`. `facts <- list(v$candidate_id, v$execution_seed, v$final_equity, v$n_trades)` (`T/protocols/cut56-assembly/workloads.R:43`).

Options: approve justified new expectations on a field-by-field explanation at registration; or withhold approval and investigate. The retained build was not rerun here. The recorded failure is on `4bbd890d`, not a demonstrated new candidate failure. Both choices add zero night launches/minutes; daytime comparison/qualification is unpriced, and withholding blocks G2. **Owner recommendation:** approval only after every difference is explained. Preserve the historical oracle and attempts.

### Q7. Instrumentation figures and permitted seams

Source: "Phase clocks, counts, storage growth" are "Missing." (`X:47`); "Incomplete evidence blocks certification." (`inst/design/contracts.md:4469`); "Existing measurement integrity, calibration and reproducibility requirements." (`I:20`).

First attempt non-mutating tracing and separate profiles. If insufficient, return the exact figure. The seam inventory must cover C's transaction/checkpoint-only costs and before/after commit controls (6/13, DBI transaction/checkpoint and product publication boundaries); G4's candidate/pulse/diagnostic attribution (5/22, production fold/diagnostic boundaries); M4 dispatch apart from launch/staging (26, daemon/staging/job boundaries); M7 serialized payload/action usage (27, actual staged object/job payload); R1-R7 proof/decode/statement counts (19/20, reader/proof/decoder and DBI calls); Schur isolated-fold clocks (28, `ledgr_fold_envelope`, historically replaced at `T/protocols/cut52-helpers-1/workloads.R:196-212`); and native H1/M3 coverage (24/29, private observer interface).

Options per missing figure: qualify a non-mutating seam; separately authorize the smallest needed instrumentation; or explicitly amend/except its obligation. No silent missing-figure disposition or blanket permission to mutate namespaces. Daytime tracing/profiles add unpriced launches/minutes; any new timed pass needs its own price/slot. Refusing a reduction adds no launches by itself and leaves readiness blocked. **Owner recommendation:** return the specific seam question if the permitted approach fails; no recommendation for a replacement figure before inspection.

### Q8. M3 overlap capture adequacy

Source: "frequency and peak of two-worker overlap behind the 1.1330 miss" (`O:62`); "parent" / "and concurrent worker memory evidence at 1, 2 and 4 workers" (`M:305-306`).

First, a daytime rehearsal reports the gap between the sampled maximum and the native job peak, with counter definitions and phase coverage. These are not interchangeable; a working-set sum against job commit has a metric difference as well as a cadence difference. A small gap alone cannot prove overlap frequency. One sample per second is a proposed starting cadence, not an accepted adequacy rule.

Options: agree what gap together with phase/process evidence establishes adequacy; request denser/event-based overlap evidence; or grant an explicit exception to missing overlap evidence. Reuse an observer qualification rehearsal if available (+0 campaign launches); a dedicated two-worker rehearsal is a **one-extra-launch option**, daytime, time unknown. Denser collection/observer work and repetitions are unpriced until specified. No new timed-run sampling starts before Q3. **Owner recommendation:** return the rehearsal, then obtain the adequacy rule; no numerical gap recommendation. Keep native and parent/concurrent-worker evidence.

### Q9. E parity on the same five-year input

Source: "every D and E cell compares its results" / "across 1, 2 and 4 workers" (`M:124-125`); "No quantitative real-data speedup at 1,000 candidates" / "is claimed without a measured one-worker reference." (`M:289-290`).

Withdraw revision 1's 100-candidate subset: it crossed full-history and five-year windows, omitted 900 candidates and checked no two-worker reference. Options for the 1,000-candidate five-year cell: untimed one-/two-worker runs by day for complete result parity; or an explicit parity exception. Options for the five-year ten-candidate cell: the same missing one-/two-worker result runs; or an explicit exception. Neither full-history references nor ten against 1,000 substitutes for same-input worker parity. Full-history ten/100 cells still compare their complete results.

For a planning option only, scale the priced four-worker 18-minute run (`M:87`) by worker count: one worker 18 x 4 = 72; two 18 x 2 = 36; **two extra launches/108 daytime minutes**. For ten candidates, the priced four-worker cell is five launches/three minutes: per run 3/5; missing runs (3/5) x (4 + 2) = **two launches/3.6 daytime minutes**. These assume inverse worker scaling for an option, not an observed reference or guarantee. `F:72` prices all three worker configurations at 1,000 candidates together at about 106 minutes; it supplies no reliable split and does not reconcile with this extrapolation (108 + 18 = 126). Rehearsal must replace the estimate.

An exception costs zero launches/minutes for that cell but changes owed parity. **Owner recommendation:** both same-input result pairs: **four launches/about 111.6 shared-machine minutes**, outside the nights. Untimed parity establishes correctness only. It is not a measured sequential timing reference and authorizes no 1,000-candidate speedup claim. If a speedup is wanted, request a measured one-worker reference and book exclusive time separately; the planning option is 72 minutes for that one run, not authorization.

### Q10. E memory and the two windows

Source: "Unexpected" / "memory growth or a worker failure in that run is investigated before the" / "record is accepted." (`M:287-289`); "parent" / "and concurrent worker memory evidence at 1, 2 and 4 workers" (`M:305-306`).

Keep parent, native job and concurrent-worker evidence. Ten candidates at four workers on both windows can show a window effect at fixed candidates/workers. On five years, ten against 1,000 at four workers shows a candidate-count effect conditional on that window. Full-history ten against 100 also helps there. These do not identify the window-by-candidate interaction at 1,000 or substitute individual peaks for aggregate concurrency. They supply no numerical memory ceiling.

Options: approve a review rule using those conditional comparisons and investigate unexplained growth; or request additional same-input/matched-count evidence before acceptance. Initial review uses booked E/D observations (+0 launches/+0 minutes, night 2); additional cells, observer repetitions and time are unknown until named, reserve. Q9's untimed results may carry disclosed memory evidence if qualified, without becoming timings. **Owner recommendation:** agree the review/referral method before acceptance; no ceiling or claim that window effects are separated at every count.

### Q11. M8 reconstruction evidence and the meaning of x two

Source: "chunk-bounded reconstruction" (`O:57`); "The reconstruction and large-cold-read peak (M8) x two (20)." (`M:92`); "Measure a ledgr reader on a large ledger before relying on \"chunk-bounded\"." (`X:212`).

Confirm x two means two fresh processes per workflow, hence four launches, rather than two processes shared across workflows. Select the rebuilt long-window ledger and public reconstruction/large-cold-read routes, with exact durable-answer checks and lifetime OS peaks honestly labelled. One size cannot establish a chunk bound.

Options: add a second ledger size with the same content pattern, chunk setting, two workflows and repetitions, and inspect live/phase memory plus output size; prescribe other evidence distinguishing output growth from reconstruction workspace; or explicitly except the bound claim. For the second-size option only, reuse the accepted design: **four extra launches/about 20 minutes**, night 2 or reserve, from `M:92`. This allowance is not a measured memory law; size/runtime must be rehearsed. A larger size can cost more. Other evidence is unpriced until specified; an exception is +0/0 and must identify the lost conclusion. **Owner recommendation:** confirm four base launches and add the second-size design, with actual size/phase evidence reviewed before claiming a bound. Lifetime peaks alone do not prove one.

### Q12. V3, V5 and conditional V4: owners and commands

Source: "Create-and-seal (V3) is recorded while the stores are rebuilt after Cut 64; mixed-store allocation (V5) is counts. The direct driver (V4) stays conditional, as obligation 16 is" (`M:90`); "Behaviour comparison first, then cost over the full caller lifecycle" (`O:44`).

The campaign owner takes V3/V5. Write and qualify candidate-format companions rather than blindly executing schema-135 scripts: proposed `N/measure/snapshot-rebuild.R <local-input-registry> <new-record>` and `N/measure/mixed-allocation.R <local-input-registry> <new-record>`. V3 must record build/input identity, ingest, validation, seal/hash times, facts read-back counts, and verified rebuilt outputs against `be7c1d87`, the V3 baseline named at `X:197`. V5 must read the rebuilt mixed fixture, record rows/bytes and used/free blocks by category and explain the 7.6 MB allocation question. Old `dev/bench/cut57/costs.R:8,35` branches on schema 135; `mixed-cost.R:7-14` gives a read-only count precedent. Neither is asserted compatible unchanged.

V3 is piggybacked on daytime rebuild processes: **zero extra launches/windows if integrated into them**, rebuild minutes unpriced. V5 needs separately named daytime count invocations: launches/minutes unpriced until fixture/arm allocation is fixed. These cannot be silently included in H's 302 timed launches.

V4 owner is also the campaign owner, proposed for confirmation. Options: retain the current driver, with conditional cost work unlaunched until the behaviour comparison holds; or authorize/assign that prerequisite and, only after it passes, qualify a lifecycle cost command covering held/borrowed isolation, refusals, retries and cleanup. First choice adds zero launches/minutes and records the condition pending; second has unpriced daytime behaviour work and unpriced exclusive timing if triggered, reserve. **Owner recommendation:** confirm these owners and command deliverables; retain the current driver until both behaviour and full-lifecycle cost evidence support a separate decision. Do not call the prerequisite discharged or permanently waived.

### Q13. Protocol acceptance and registration

Source: "The draft protocol `ws3-integrated-1`" (`M:335`); "acceptance; the A/A subset is part of what he accepts." (`M:336`); "The retained build's protocol accepted" (`M:215`); "accepted in shape" (`M:337-338`).

Request acceptance of the revised eight-cell `A/protocol_draft/ws3-integrated-1/` and its exact A/A subset. `M:83` fixes `sweeps_12x90_n100`, `book_12x90_cold` and one shape cell. **Owner recommendation:** offer `run_10x7200` as that shape-cell option. None of the four shape cells read near one in the draft exercise (`A/protocol_draft/README.md:61-64`), so the choice does not follow from the near-one rule that selected the other two cells; it is a choice of one representative shape. Exact proposed selection: `--cells=run_10x7200,book_12x90_cold,sweeps_12x90_n100`, in matrix order. A different shape is an option at the same three-cell allocation, subject to rehearsal changing its minutes. Acceptance is not registration or execution.

Register the existing six-cell `A/protocol_draft/ws9-verified-open-1/` and adjacent pair checker after candidate/input qualification. The draft says "They must be committed" / "at the harness commit before a window." (`A/protocol_draft/ws9-verified-open-1/protocol.md:5-6`). Preserve twelve pairs, calibration on `be7c1d87` on both arms, then comparison against the candidate, same gates and separate growth companion. No commit is made by this document task.

Options: accept/register qualified drafts; or return them for revision, leaving windows blocked. Both add zero measurement launches/minutes; booked A/A is 48/22-26, B 128/78-87 and V1 288/54 on night 1. Review/registration and qualification effort is unpriced by day. A different shape adds no launch by itself. **Owner recommendation:** acceptance on inspected drafts and exact subset, then registration through the existing process. Shape acceptance is not a registered folder.

### Q14. Fallback M3 window

Source: "If either fails, M3 gets its own memory window: G1 and G3 at 100" / "candidates on 1, 2 and 4 workers, about 65 minutes more." (`M:133-134`).

Options: prebook reserve capacity and invoke it on neutrality or compatibility failure; or return scheduling to the maintainer when it fires, with M3 still owed and sampled D/E timing disabled. **Owner recommendation:** reserve capacity now. It is not automatically added to a successful two-night run. Six cells are fixed. Five observations each would be a **proposed 6 x 5 = 30 launches**, using the existing descriptive design, with the accepted **about 65 exclusive minutes** on reserve. The accepted fallback paragraph fixes no repetition count. Confirm that allocation; an alternative must preserve parent/concurrent-worker and overlap evidence and be priced. A failed sampler never permits omitting M3.

## 3. Budgets

| Campaign | Accepted launches and exclusive minutes | Part 1 allocation and derivation | If every part 2 recommendation is taken |
| --- | --- | --- | --- |
| C | About 20; 30 minutes (`M:85`, `F:70`) | Eight pairs x two arms = 16 harness slots; two resets x two builds = four; 16 + 4 = 20. Clocked split stays 30. Separate counts/profiles/interruption series have no window; their launches/time are not priced in the sources. | Same 20/30 clocked. Q7 adds no specified timed pass; unresolved observation/control work is a daytime unknown, not zero. |
| G | 19 timing plus five count processes; 40 minutes (`M:89`) | R1 5/15 minutes + real lifecycle 5/10 + fill-heavy 5/5 + stopped/no-action (2 + 2)/10 = 19/40. Five count processes stay outside the window. | Same 19 + 5/40 initially. If the reader trigger fires: full-G envelope about 60/60 (`F:74`), about +41/+20; marginal R3-R7 allocation still needs rehearsal. |
| H | 302; 62 minutes (`M:90`) | V1: six cells x twelve pairs x two arms x two windows = 288 slots; 27 + 27 = 54 minutes. V2: 302 - 288 = 14; 2 x (4 first/warm + 3 forced) = 14/eight minutes. Total 288 + 14 = 302; 54 + 8 = 62. V3/V5 outside window; V4 conditional. | Q6(a) adds 66/g on reserve: **368 launches, 62 + g minutes** including growth, not relabelled as accepted H. V3/V5 daytime work and conditional V4 remain unpriced under Q12. |
| J | 10; 28 minutes (`M:92`) | M8: two workflows x two = four/20 minutes. M4: two worker settings x one = two/6. Neutrality: four/2. Total 4 + 2 + 4 = 10; 20 + 6 + 2 = 28. M3 rides D/E only after both checks. | Q3(B) +16/12 and Q11 +4/20: **30 launches/60 minutes**. Q8 rehearsal adds a one-launch daytime option, time unknown. Conditional Q14 adds a proposed 30/65: **60 launches/125 minutes** with fallback. Q4's possible M5 is additional/unpriced. |

The full campaign fixed no extra repetitions for M4, M8 or stopped/no-action reads (`F:74,77`); revision 3 supplies totals and first/later design. The allocations fit without dropping a required surface. V2's first/warm clocks use same-process sidecars because the shared raw row holds one clock (`X:45`). C's profile minimum comes from `X:20`; it is not folded into its 20 clocked launches.

Harness subtotal correction: `M:39` prints 688. Its listed harness allocation is Cut 43 160 + A/A 48 + B 128 + G2 32 + V1 288 + K 32 = 688. **Adding C's 16 paired slots gives 704**, with no added C timing launches/minutes because its 20 are already booked. Q3(B) adds 16 compatibility slots; Q5 adds 64: **704 + 16 + 64 = 784 proposed harness slots**, before confirmation/reinstatement windows. This corrects classification, not authorization.

Q9 adds four daytime parity launches/about 111.6 minutes under its scaling option. Q5 adds 64 timed launches/7.2 + W18/60 exclusive minutes, at least four daytime profile launches and the sourced-script verification process. These are additional to C/G/H/J. Source estimates supply neither W18 nor growth time g nor all daytime launch counts. The expanded campaign total cannot honestly be a single number.

| Night or reserve | Accepted arithmetic | Part 1 | All recommended additions, with unknowns exposed |
| --- | --- | --- | --- |
| Night 1 | 70 Cut 43 + 45 H1 + 12 K + 27 calibration + 27 V1 comparison + 8 V2 + (22-26) A/A + (78-87) B = **289-302 minutes** (`M:258`) | Same **289-302**. No extra V2 process. | Same if growth stays in reserve. If Q6(a) is booked here after rehearsal: **289-302 + g**. Q1/Q2 add no initial window; confirmation remains conditional. |
| Night 2 | 30 C + 2 neutrality + 98 D + 6 M4 + 40 G + 30 F + 114 E + 20 M8 = **340 minutes** (`M:259`) | Same **340**. Move D's five reference processes, do not duplicate them. | +12 compatibility +20 second-size M8 = **372 minutes**. Q5 is provisionally reserve; if booked after F here: **379.2 + W18/60**. |
| Reserve | No fixed total (`M:260`) | No pre-authorized extension. | Growth **g**; Q5 **7.2 + W18/60**. Conditional M3 **65**, reader reinstatement allowance **20**, and confirmation/M5/V4/investigation only when required and priced. |
| Both nights plus recommended reserve work, without triggers | (289-302) + 340 = **629-642** | **629-642** | (289-302) + 372 + g + 7.2 + W18/60 = **668.2-681.2 + g + W18/60 exclusive minutes**. Daytime work is separate. With fallback M3: **733.2-746.2 + g + W18/60**; with reader reinstatement too: **753.2-766.2 + g + W18/60**, still excluding unpriced investigations. |

Accepted fresh processes are 893 (`M:38`). Priced initial additions: growth 66 + compatibility 16 + second-size M8 4 + obligation-18 slots 64 + parity 4 = 154; **893 + 154 = 1,047**, plus at least four Q5 profile processes, its verification process, a proposed Q8 rehearsal and unpriced daytime audits/rebuild/count work. Fallback's proposed 30 and reader envelope's about 41 are conditional. This is not a claim that 1,047 covers every owed count/profile. The sources do not reconcile all those daytime processes into 893. No zero-added-time claim survives the recommendations.

## 4. Answer to the check

The check is `dev/release/v0.3.0/campaign_decisions_check.md` on `origin/plan/release-v0.3.0`, read in full. Rows follow its order. No substantive finding is rebutted.

| Check item | Disposition | Answer |
| --- | --- | --- |
| Part 1: H1 controls | Restored; baseline Q1 | Reuse driver; requalify rebuilt inputs, controls and registration; attempt approval stays. |
| Instrumentation seams | Restored; missing figures Q7 | Separate non-mutating counts/profiles; no missing-figure discharge. |
| V2 fixtures/clocks | Restored | Tiny-only V2 with 14 launches. Real default/one/four stays in V1; first/forced/warm all retained. |
| C repetitions | Restored | 16 paired slots plus four reset series; 16 shown in harness subtotal. |
| C attribution | Restored | Separate profile, rows/categories, bytes, isolated transaction/checkpoint costs where obtainable and both sides of every commit. |
| Sampler reference | Restored | Same five unsampled G1 runs moved, not duplicated. |
| M3 collection | Moved to Q8/Q3 | Native/sample distinction kept; cadence/coverage alone cannot establish overlap. |
| G1/G3 settings | Restored | Whole candidate result, exact economics/seeds/order; only explained generated identity/time differences. |
| G4 allocation | Restored | Two profiles per named input; fixed candidate versus pulse versus diagnostic split. |
| G2 digest work | Restored; approval Q6(b) | Field diff first; historical oracle stays. |
| M4 repetitions | Restored | Two M4 processes, four sampler, four M8 = J's ten. |
| Reads allocation | Restored | 5 + 5 + 5 + 2 + 2 = 19; explicit cold-process/cold-handle boundaries. |
| Real lifecycle | Restored | Four owed clocks; no duplicate Cut 43 interval. |
| Reader counts | Restored | Unexplained difference fires accepted trigger. Full-G envelope priced; no invented delta allowance. |
| F clocks | Restored; comparator Q5 | Private 26-fold cell and same-view reuse stay. |
| E inputs | Restored | Both representative windows identified, same ten candidates. |
| E parity at 1,000 | Moved to Q9 | Cross-window subset withdrawn; same-input 1/2-worker options for both five-year cells or explicit exceptions, no unmeasured speedup. |
| E memory | Moved to Q10 | Parent/concurrent evidence stays; conditional comparisons and acceptance review explicit. |
| M8 | Moved to Q11 | Confirm x two; second size priced; lifetime peaks alone establish no chunk bound. |
| Part 2: H1 baseline | Moved to Q1, corrected | `e9b46a70` predates correction; name interval and qualify baseline; v0.2.2 is not the sole alternative. |
| Schur | Moved to Q2, corrected | All three comparisons, including composed-only regression; checker ratio only screens. |
| Sampler | Moved to Q3, corrected | Same-build `--aa`, no overlay, sampler-on evidence; separate compatibility option keeps four neutrality runs. |
| Dispatch | Moved to Q4, corrected | Dispatch apart from startup/replication; 10% staged-copy line is job-commit share. Size 64 needs enough jobs. |
| Obligation 18 | Moved to Q5, corrected | Historical comparator, warm/plain controls and connection isolation; +10 minutes withdrawn pending workload pricing. |
| Growth and digests (a) | Moved to Q6(a) | Binding 1.10, 66 launches, rehearsal-priced slot. |
| Growth and digests (b) | Moved to Q6(b), corrected | Recorded failure on `4bbd890d`; retained build not rerun. |
| Missing: V3/V5 | Moved to Q12 | Owner takes both; commands and daytime pricing gaps stated. |
| Missing: V4 | Moved to Q12 | Owner proposed; behaviour prerequisite pending; current driver kept. |
| Missing: integrated protocol/A/A subset | Moved to Q13 | Exact three-cell subset offered for acceptance, not claimed accepted. |
| Missing: V1 registration | Moved to Q13 | Existing six-cell draft needs qualified registration; shape accepted only. |
| Missing: fallback M3 | Moved to Q14 | Reserve 65 minutes; proposed repetitions/launch price require confirmation. |
| Time | Restored/corrected | H/G/J fit initial launch budgets; C harness slots included. Expanded totals expose additions/unknowns. |
