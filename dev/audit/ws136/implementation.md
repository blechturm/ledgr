# WS136 implementation record

Base `1c07054f8`, branch `fix/ws136-run-presentation`. The branch uses store
schema 137 and the Cut 64 metric semantics. Update 61 recorded the end of the
exclusive reservation at 11:53:54 local time on 2026-12-30. This verification
used R 4.6.1 and separate installed base and candidate libraries, with
`LEDGR_INTERNAL_DEBUG=1` set before load and one active R job at a time.

## Changes

| File | Requirement |
| --- | --- |
| `R/backtest-results.R` | LDG-3467 moves the warning, run ID, status and completion route ahead of the economics. The header takes its period from the equity headline. It groups the disclosures, keeps closed trades and the achieved-prefix labels, wraps the Point in time entry, and shows held and sealed corporate-action refusal counts by recorded reason. LDG-3468 puts the ID and status on one lead line, shortens the ID when necessary, and tests both ways of spelling the requested window against the lead width. |
| `R/availability-results.R` | LDG-3467 shares a count-first cash refusal line and a callable hint wrapped between arguments. LDG-3468 aligns requested and achieved endpoints in the focused view and prints last valuation and execution separately. At 48 columns the intraday table uses From and Through as rows so the two second-precision instants fit side by side. The existing completion helper and its summary and run-info callers are unchanged under D2(b). |
| `R/valuation-summary.R` | The overview warning headline fits the display width. The declaring arguments retain their verbatim lines. |
| `inst/design/contracts.md` | D1(a) allows indented continuation for the single Point in time entry. Both the summary clause and the no-assumption-label rule are retained. |
| `NEWS.md` | Describes the overview, its refusal counts, the summary lead and focused completion. |
| `man/print.ledgr_backtest.Rd` | Overview details regenerated with roxygen2 8.1.1 from the one source block, with package markdown options applied. The generated Rd parsed and retains its help link. |
| `tests/testthat/test-completion-and-valuation-disclosure.R` | Adds adjacency, long ID, disclosure order, first-refusal identity, zero and unavailable counts, warning placement, lead width, metric basis, withheld reason, per-field date alignment, unknown execution and exposure states. |
| `tests/testthat/test-persistence-completion-evidence.R` | Extends the existing first-pulse stop to check the overview's valued period and the empty-prefix summary fallback. |
| `tests/testthat/test-corporate-actions-and-valuation.R` | Extends the held versus sealed refused-facts case with different count values in the two overview entries. |
| `tests/testthat/test-plan-and-result-disclosure.R` | Checks the joined Point in time entry for fixed and membership universes, and exact schedule lines at each width. |
| `tests/testthat/test-result-reads-and-explanations.R` | Checks the intraday overview headline at all three widths and preserves the closed-trade witness. Extends the offline and saved-value witness to focused completion and adds the forbidden-opener control. |
| `dev/audit/cut58/ws119/gallery_replay.R` | LDG-3467/3468 adds role-specific status, return and cash warning checks. The candidate summary return and basis must appear together in the lead. The base explanation can get an outcome from its tally. The existing withheld and negative valuation-warning checks remain. |
| `dev/audit/ws136/capture.R` | Captures all three changed S3 prints on the clean, intraday, scheduled, fixed and membership, quoted-refusal, held-only stop, empty-prefix, assumptions, refused-actions and unavailable cases. |
| `dev/audit/ws136/verify.R` | Runs the named topic cases against the installed package and plants one formatting fault at a time in memory. Prints the same persisted stopped run with both builds for D2(b). |

The overview's diagnostic validation, connection scope and reads are
unchanged. The full summary and focused completion still print from values
already in memory. The diff touches no finalisation, identity, persistence,
metric calculation, registrations, execution code or ticket register.

Verification removed an extra blank line where a refusal route was absent,
gave an unheld-only corporate-action refusal a zero held-count entry, and
wrapped the overview warning headline at console width. The first attempt at
selective Rd output invoked roxygen's cleanup for the other generated pages.
Those pages were restored byte for byte from the source copy. The final
generation used an isolated folder containing the single roxygen block.

### Production lines

Counts are additions plus deletions in `R/`. Help, contract, NEWS, tests and
audit tooling are excluded. The overview's roxygen block stays in the R
counts because it is in the altered R file.

| Scope | Added | Removed | Gross | Net | Proposal |
| --- | ---: | ---: | ---: | ---: | --- |
| LDG-3467 staged count plus the verification delta | 103 | 70 | 173 | +33 | 100–150 gross and +50 to +100 net for the overview, plus +5 to +10 net for D1(a) |
| LDG-3468 on top of LDG-3467 | 65 | 39 | 104 | +26 | 65–105 gross and +40 to +75 net |
| WS136 combined against the base | 167 | 108 | 275 | +59 | 165–255 gross before D1(a), and +95 to +185 net including D1(a) |

The overview replaces the old padded output and keeps the existing
corporate-action headline and compact sizing renderers. The overview wraps
their display text after those renderers run. The two corporate-action
counts were added by the maintainer after the proposal estimate.
D1(a) changes four contract lines in place, for eight gross and zero net.
The R diff is 20 gross lines over the combined estimate's upper bound
before D1(a), and 10 over with the full D1(a) allowance.
Including D1(a), the net is 36 lines below the combined estimate's lower bound.
The combined count uses the actual base diff and counts overlapping hunks once.

## Topic results

The final candidate ran with internal debug enabled and the Windows UTF-8
locale. Counts are individual expectations and errors. The candidate's
39 failures and one follow-on indexing error are all in legacy layout
assertions described below. All new and extended witnesses passed.

| Topic | Base passed | Candidate passed | Candidate failed | Candidate errors | Candidate skipped | Candidate warnings |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Completion and valuation disclosure | 534 | 750 | 35 | 1 | 0 | 0 |
| Corporate actions and valuation | 154 | 190 | 0 | 0 | 0 | 0 |
| Persistence completion evidence | 150 | 182 | 1 | 0 | 0 | 0 |
| Plan and result disclosure | 74 | 111 | 2 | 0 | 0 | 0 |
| Result reads and explanations | 846 | 862 | 1 | 0 | 0 | 0 |
| Standard metrics | 90 | 90 | 0 | 0 | 0 | 0 |
| Total | 1,848 | 2,185 | 39 | 1 | 0 | 0 |

The base used the six topic files as stored at `1c07054f8` and had zero
failures, errors, skips and warnings. The candidate topics took 237.4
seconds and the base topics took 205.2 seconds.

## Witnesses and fault demonstrations

The [witness log](output/witnesses.txt) records the green expectations and
the failing assertions from planted faults. `verify.R` runs the topic
witnesses against an installed library and replaces one renderer or helper
at a time in memory. Every binding is restored after its fault. Run the
base and candidate roles with sibling output folders under scratch so both
roles can open the same saved stopped run for the D2(b) comparison.
The nine isolated candidate cases passed 418 expectations. All 19
candidate faults failed their intended witnesses. The base corporate-action
count witness supplies the original-overview failure.
The unavailable-evidence case retains four legacy failures in both arms.
Its planted fault adds one focused-header failure.

| Candidate witness | Red result |
| --- | --- |
| DONE header, long run ID, whole stop code, and adjacent completion route that evaluates to the completion value | A line inserted before the route fails at all three widths. |
| Held count 1 and sealed count 2 by stored reason | The original overview fails six value checks for each count. The candidate passes with both policies and at every width. |
| Cash refusals appear once in all three views | Duplicating the count fails each view at every width. |
| Parse the complete refusal call and compare it with the independently ordered diagnostic for the quoted instrument | Breaking the quoted instrument yields `ledgr_run_explanation_unavailable` for the altered ID. |
| Economic events, price basis, valuation, point in time, history policy, execution clock, sizing and calendar appear in order. Schedule strings are exact in the scheduled case. | Moving sizing above economic events fails the order assertion at each width. |
| First-pulse stop has empty equity, unknown achieved bounds and two known intraday requested endpoints | Taking the overview period from the requested window removes `no valued pulse` and exposes both requested endpoints. |
| The overview seam has equity bounds intentionally distinct from both completion windows | Taking achieved bounds at the seam changes the header from the equity dates to the achieved dates. |
| Zero and unavailable cash counts have no refusal or diagnostics route | Emitting the diagnostics route for zero fails in the overview, summary and focused completion. |
| Nonblank summary lead of at most eight lines and 80 characters, with the refusal call and declaring arguments after it | Inserting a blank line and inserting a refusal call into the lead fail separately. |
| Full stop code beside a clipped 64-character ID, with the whole ID restored after the lead | Clipping the combined status line loses part of the stop code. |
| F2 renders both empty and nonempty intraday prefixes with `requested window differs`. The expanded forms measure 84 and 88 characters, and the compact forms measure 56 and 80 characters. Completion Evidence retains the full requested and achieved endpoints or explicit unknown values. | Clipping either expanded branch fails its own fixture. |
| Withheld metric names in the lead and their reason in the metric sections | Expanding the withheld line exceeds the lead width. |
| Last fully valued and last executed are separate. On the held-only stop, the former is known and the latter is unknown. | Substituting the valuation instant in the execution field fails at each width. |
| Each requested and achieved endpoint is rendered under its own heading | Swapping the two through endpoints fails in both table orientations. |
| Zero refusals and unavailable refusals differ. Zero exposure, unknown exposure and inapplicable basis have separate text. | Mapping unavailable performance to incomplete fails the focused-header witness. |
| Warning precedes the overview metrics and the summary return. The overview headline fits and the declaring arguments stay verbatim. Clean runs have no warning. | Removing the headline wrap exceeds 48 columns. |
| Saved summary and focused completion print identically after close, rename and RDS round-trip. Both print invisibly. Under the forbidden opener, prints make zero calls and producing the summary raises `forbidden_read` after exactly one call. | A caught read attempt in either print increments the counter and fails the witness. |
| D2(b) full-summary Completion Evidence and full run-info from the same stopped run | Both files match byte for byte across the two installations. |
| F5 first-screen replay at 80 columns, with the recorded facts and role-specific entries | Both roles reject a required return on line 21 and a correct return moved outside the lead. Removing the historical `quick-why-all` tally also fails because two outcomes occur only in the tally. |

[48 columns](output/48-columns.txt), [80 columns](output/80-columns.txt)
and [120 columns](output/120-columns.txt) hold 33 prints at each width
across 11 cases. All captures are ASCII. The overview and focused
completion overflows are indivisible call arguments or verbatim
assumption details. The full summary meets the eight-line, 80-character
bound at each width.

The [role-aware replay](output/gallery-first-screen.csv) and
[gate controls](output/gallery-controls.csv) retain the first-screen rows
for both builds. The final replay passed all 27 applicable base gates
and all 30 candidate gates. Three comparison supplements are candidate-only.
It compared 366 case-widths and classified 51 raw differences. Of these,
38 are WS136 displays, six are comparison supplements, four are elapsed
times across separate runs, and three are scratch database path wraps.
The WS136 base already contains the WS135 explanation layout. The
historical tally control uses the archived Cut 58 candidate capture as
the legacy explanation view. The negative valuation-warning check and the
candidate withheld and return-basis checks remain active.

Verification ran from 12:16 to 12:57 local time on 2026-12-30.

## Measurement matrix

Reviewed the [measurement matrix](../ws3_ws9/measurement_matrix.md), its
[campaign](../ws3_ws9/campaign.md), and the [R1 reference calls](../cut58/ws119/read_boundary.R).
No timing ran. No cell reaches a changed finalisation path because none
changed. Within R1, a value read and an explicit print are separate operations.

| Cell | Call-path disposition |
| --- | --- |
| F1 | Cold end to end and warm through fills and equity do not print the run. |
| F2 | Same F2 cold and warm boundaries through the durable run and result tables. |
| F3 | Same F3 cold and warm boundaries through the durable run and result tables. |
| F4 | Same F4 cold and warm boundaries through the durable run and result tables. |
| F5 | Fill-heavy warm run and result reads do not call the changed prints. |
| S1 cold, S1 warm | Each book goes through fills, cash, holdings and equity. No presentation. |
| S2 | Independent one-candidate sweeps return in-memory records. No changed print. |
| S3 | One grid of 100 candidates. No changed print. |
| S4 | Early and late books use the S1 durable result path. |
| S5 | Opening a fresh store midway adds store work to S1. It adds no print. |
| S6 | Operation counts for S1. The calls use the same durable result path. |
| S7 | Evidence counts and store bytes. No changed print. |
| G1 | All nine worker/candidate cells and the paired arm time the sweep phases through retained output. Any sweep print is outside WS136. |
| G2 | Short-grid candidate timing calls sweep, with no changed print. |
| G3 | Real-data grid measures the same sweep phases as G1. |
| G4 | Preparation, candidate, fold and result-construction profile. No changed print. |
| WF1 | Fresh rolling and anchored runs use the walk-forward execution path. |
| WF2 | Real-data fresh walk-forward uses the same path. |
| WF3 | Carry versus independent opening uses execution and fold results. |
| WF4 | Existing session, folds, scores, comparison, degradation and grid. No changed print. |
| WF5 | Retry and reuse pass through walk-forward storage and execution checks. |
| WF6 | Resume and reopen pass through publication and reconstruction. No new finalisation path or print. |
| WF7 | Counts distinct and calculated feature cells. No presentation. |
| WF8 | Candidate extraction and promotion use run and session values. No changed print. |
| R1 | **Affected when rendering.** Explicit `print(bt)`, overview reprint and focused completion reprint reach WS136. Assigned `summary(bt)` and the focused completion value read use the same producers as the base. Focused valuation, actions and sizing reads and prints are outside WS136. The reference read-boundary runner renders `print(bt)` and the saved overview explicitly. |
| R2 | Diagnostic and explanation calls and their evidence are outside WS136. |
| R3 | By-ID reads and opened session use subsetting and linked-run checks. |
| R4 | Promotion context reads through the existing handle or ID. |
| R5 | Candidate grid is read explicitly. |
| R6 | Run list and run info stay on their existing renderers, including the shared completion helper. |
| R7 | Fill publication and ordered readback use unchanged paths. |
| V1 | All verified-open permutations use snapshot verification. |
| V2 | Warm and repeated verification use snapshot preparation. |
| V3 | Create, ingest, validate, seal and fact reads use snapshot paths. |
| V4 | Caller connection setup and teardown are unchanged. |
| V5 | Mixed-store allocation uses database and store paths. |
| M1 | Full-history run and two-worker sweep measure run/sweep resource use. |
| M2 | Staged copy referral uses the same resource operations. |
| M3 | Grid worker/parent peaks track G1 and G3. |
| M4 | Worker start and replication stop at job delivery and results. |
| M5 | Sweep job-size cells use run data and worker results. |
| M6 | Worker staging and immutable shared inputs do not render results. |
| M7 | Serialized payload and native action column measurements use data. |
| M8 | Bounded ledger reconstruction returns results without these prints. |
| M9 | Schur isolated/full-run comparisons time execution and check economics. |
| PMwR, four workloads | The matrix describes run/sweep timing and trade and balance agreement. The bench checkout was outside this review. No changed print is named in the protocol. |

P1–P5 are untimed parity entries. The combined qualification can reuse the
matrix's existing rerun rule for each cell whose clock actually includes
a changed renderer.

## Existing expectations left in place

Line numbers refer to `1c07054f8`. The topic diff against the base adds
witnesses and removes zero test lines. The rows below need maintainer
disposition.

| File and base line | Result | Old expectation and proposed replacement |
| --- | --- | --- |
| `test-completion-and-valuation-disclosure.R:193,203–205` | 4 failures | Separate `ledgr Backtest Summary:` and `Status:` entries and an expanded `requested to` window. Use one `first-screen \| INCOMPLETE (valuation_horizon_exhausted)` entry and `requested window differs` under F2. |
| `test-completion-and-valuation-disclosure.R:207–208,217–219` | 2 failures | Title-case `Cash refusals (insufficient_cash): 2` or its label once. Check `2 cash refusals (insufficient_cash)` once. The summary valuation instant and holding assertion still passes. |
| `test-completion-and-valuation-disclosure.R:222–229` | 1 failure, 1 error | Standalone `Status:` followed by a labelled `Completion Evidence:` route. Check the combined status entry, then evaluate the bare `summary(bt, what = "completion")` immediately after any status continuation. The old status search returns no index and aborts the case at line 227. |
| `test-completion-and-valuation-disclosure.R:231–234,248–249,263–264` | After the abort | Check the count-first overview entry and the joined STOPPED valuation text. The 64-character frozen DONE ID fits on its new header. Use the stopped 64-character ID to witness clipping and restoration. Check DONE in the overview header and absence of the bare completion route. |
| `test-completion-and-valuation-disclosure.R:288–292` | 4 failures | Standalone DONE status and a cash count ending in `insufficient_cash): unavailable`. Check the status in both headers and `unavailable cash refusals (insufficient_cash)`. |
| `test-completion-and-valuation-disclosure.R:346` | 24 failures | Diagnostics route on the count line in the three prints, live and reopened. Check the count once and the diagnostics route on a separate line. Join all first-refusal call lines before parsing when the call wraps. |
| `test-persistence-completion-evidence.R:107` | 1 failure | Focused completion missing-evidence text contains `not available`. Check `Performance: unavailable` and the unavailable cash count. |
| `test-plan-and-result-disclosure.R:93–94,97` | 2 failures | Complete fixed-basket and membership text occupy one physical line. Under D1(a), compare the same text after joining the single label and its continuations. |
| `test-result-reads-and-explanations.R:503–504` | 1 failure | Standalone `Period:` with two ISO `T…Z` instants. The new status header states both instants to the second with one UTC label. The `Closed Trades:` assertion passes. |

The existing default and declared stale-mark horizon checks at lines 64 and
77 of the plan topic pass. The new checks also exercise both joined entries
at 48, 80 and 120 columns.

## Release boundary

The release lead owns the commits, reconciliation on the retained Cut 65
tree and the paired R1 read-boundary rerun. The maintainer owns disposition
of the legacy assertions. The combined qualification owns the full debug
suite, debug comparison, R CMD build and check, and rendered evidence.
WS136 verifies the affected topics, print captures, replay, fault controls
and targeted Rd within the shared-machine scope.

## Correction round 1

Finding 1 replaces the focused affected-ID prose wrapper with width-bounded
continuations. The formatter reserves the split-ID slots once, splits long
IDs in vector batches, and assembles adjacent pieces into lines. The stopped
run witness covers one 64-character held ID and a separate run with 97 held
IDs. It reconstructs the exact ordered IDs and measures every focused print
line at 48, 80 and 120 columns. Against the original formatter, 14
expectations passed and two failed. At width 48 the longest lines were 64
and 60 columns, respectively. All 16 expectations passed with the correction.
The existing 33 prints at each width matched their previous captures after
normalizing line endings.
The focused outputs for both cases are in the [48-column](output/48-columns.txt),
[80-column](output/80-columns.txt) and [120-column](output/120-columns.txt) captures.

Finding 3 qualifies the NEWS and roxygen openings to account for the
assumption warning and its declaring arguments. Roxygen2 8.1.1 regenerated
only `man/print.ledgr_backtest.Rd`, and the generated page parsed.

The six topic files ran in 272.91 seconds with debug enabled in R 4.6.1 and
the Windows UTF-8 locale. Verification used the existing candidate library
and loaded the corrected print method from the worktree.

| Topic | Passed | Failed | Errors |
| --- | ---: | ---: | ---: |
| Completion and valuation disclosure | 766 | 35 | 1 |
| Corporate actions and valuation | 190 | 0 | 0 |
| Persistence completion evidence | 182 | 1 | 0 |
| Plan and result disclosure | 111 | 2 | 0 |
| Result reads and explanations | 862 | 1 | 0 |
| Standard metrics | 90 | 0 | 0 |
| Total | 2,201 | 39 | 1 |

There were zero warnings and skips. The 39 failures and one follow-on error
matched the prior candidate run by file, test name, kind and message.

| Test name | Legacy result |
| --- | ---: |
| both first screens lead with the run status and show each contracted disclosure once | 7 failures, 1 error |
| without completion evidence both prints show the recorded status and an unavailable cash count | 4 failures |
| cash refusals count primary execution reasons on live and reopened runs | 24 failures |
| incomplete terminal evidence reopens and repeats unchanged without replay | 1 failure |
| results name a membership universe and show no assumption label when every applied fact is evidenced | 2 failures |
| the print headline states an intraday period in full UTC instants and the closed-trade count | 1 failure |

The correction adds 48 and removes 4 production lines in
`R/availability-results.R` (52 gross, +44 net). Including the roxygen edit
under the production-count convention above, the correction adds 51 and
removes 6 lines in `R/` (57 gross, +45 net).

## Legacy expectations replaced

The old line numbers are from `1c07054f8`. The test changes follow the nine
groups in the close review approved in the maintainer's fourteenth message
of 2026-12-30.

| File and old lines | Old assertion | New assertion | Evidence retained |
| --- | --- | --- | --- |
| `test-completion-and-valuation-disclosure.R:193,203–205` | Separate summary ID and status lines, then an expanded requested-window line. | Exact `first-screen \| INCOMPLETE (valuation_horizon_exhausted)` and compact window in the lead. The ordered requested and achieved windows are exact in Completion Evidence. | Full stop code and both UTC endpoints of each window. The lead remains nonblank and within eight lines and 80 columns. |
| `test-completion-and-valuation-disclosure.R:207–208,217–219` | Title-case cash label with count last and a once-only label check. | Exact `2 cash refusals (insufficient_cash)` in the summary lead and one occurrence of the reason code in the print. | Exact refusal count, the separate STOPPED pulse `2020-01-03T16:00:00Z` and holding `AAA`, and the other once-only disclosures. |
| `test-completion-and-valuation-disclosure.R:222–229` | Standalone `Status:` followed by a labelled completion route. | Join the status and UTC period through the last continuation. The unique bare `summary(bt, what = "completion")` immediately follows. | Exact incomplete status, stop code and valued endpoints. Parsing and evaluating the printed route returns the completion value. |
| `test-completion-and-valuation-disclosure.R:231–234,248–249,263–264` | Old cash label, separate STOPPED heading and pulse checks, clipping and restored ID for the frozen summary, and standalone DONE overview status. | Check the exact count-first entry after the completion route and the joined STOPPED entry. The frozen DONE lead fits the full ID. The existing long stopped-run witness checks clipping and restoration. The DONE overview has the exact header and no completion call. | STOPPED holding count, pulse, affected holding and once-only disclosures. The existing warning order and details, long-ID coverage and DONE status remain. |
| `test-completion-and-valuation-disclosure.R:288–292` | Standalone DONE status and a count with `unavailable` at the end. | Exact summary header and reconstructed overview header with `DONE (completion evidence unavailable)`. Each view has one exact `unavailable cash refusals (insufficient_cash)` entry. | Persisted DONE status, typed missing instant and count, explicit unavailable evidence, and absent refusal routes. |
| `test-completion-and-valuation-disclosure.R:343–355` (failure at 346) | Diagnostics route on the count line and explanation call extracted from one line. | Exact count-first entry. Compare the separate diagnostics route and the complete joined explanation call. Parse and evaluate the call with its original line breaks. Zero has neither route. | Live and reopened diagnostic parity, exact counts, primary-reason selection, first instrument and decision instant, and the explained execution outcome and reason. |
| `test-persistence-completion-evidence.R:107` | Focused print contains `not available`. | Exact `INCOMPLETE \| Performance: unavailable` and `unavailable cash refusals (insufficient_cash)` lines. | Typed missing count, persisted INCOMPLETE status, live and reopened evidence, and every corruption refusal. |
| `test-plan-and-result-disclosure.R:93–94,97` | Each complete `Point in time:` entry must fit on one physical line. | Join the labelled line and its continuations up to History policy. Compare the complete fixed-basket and membership entries verbatim. | Exact universe names and stale-mark horizon, including the default marker, and absence of an assumption label for evidenced facts. |
| `test-result-reads-and-explanations.R:503–504` | Standalone `Period:` with two ISO instants. | Compare the joined `intraday \| DONE` header with both endpoints to the second and one UTC label. | Both exact UTC instants and the independent closed-trades count of one. |

The six affected topics passed in 283.65 seconds with debug enabled in
R 4.6.1 and the Windows UTF-8 locale. Verification used the existing
candidate library with the corrected focused print method loaded from the
worktree. The first run inherited a locale Windows rejected and reported
seven warnings in the encoding witness. The UTF-8 rerun finished at 13:55:35
local time.

| Topic | Passed |
| --- | ---: |
| Completion and valuation disclosure | 919 |
| Corporate actions and valuation | 190 |
| Persistence completion evidence | 183 |
| Plan and result disclosure | 113 |
| Result reads and explanations | 863 |
| Standard metrics | 90 |
| Total | 2,358 |

The rerun recorded zero failures, errors, skips and warnings. The diff
against the first correction changes only the nine assertion groups and
this audit entry.

## Correction round 2

The controls use the real fixtures and alter the captured lines in scratch
copies of the selected topic cases. Each control ran with its unmodified
output alongside it. The group numbers and line references follow the
nine groups in the [close review](close_review.md).

| Group | Planted incorrect output | Before | After | Final assertion |
| --- | --- | --- | --- | --- |
| 1 · Completion 193, 203–205 | Repeat the compact `Window:` entry immediately below the original. | Passes | Fails | The exact compact window is line 2 and is the only `Window:` entry. Both full windows still compare in order below the lead. |
| 2 · Completion 207–208, 217–219 | Swap `2 cash refusals (insufficient_cash)` with `Withheld:` in the summary lead. | Passes | Fails | The exact count immediately precedes `Economic events:` and the reason code occurs once. |
| 3 · Completion 222–229 | Append `Completion Evidence: summary(bt,what="completion")` after the existing route. | Passes | Fails | One completion call in the whole output, allowing whitespace and quote variants for detection. The exact bare call immediately follows the full status and evaluates to the expected value. |
| 4 · Completion 231–234, 248–249, 263–264 | Append a second `Run ID:` with the same full 64-character ID to the stopped summary. | Passes | Fails | The full ID is restored exactly once at the expected line below the clipped lead. |
| 4 · Completion 231–234, 248–249, 263–264 | Insert `Completion Evidence: summary(bt,what="completion")` below the DONE overview header. | Passes | Fails | The DONE overview has the exact header and zero completion calls. |
| 4 · Completion 231–234, 248–249, 263–264 | Move `Price basis:` before `Economic events:` in the stopped overview. | Passes | Fails | Economic events, price basis and the exact joined STOPPED headline occur in that order. |
| 5 · Completion 288–292 | Drop the overview's valued period, start with `unevidenced \| DONE (completion evidence unavailable)`, and append `Performance Metrics:`. | Passes | Fails | Choose the overview by the printed object. Compare the ID and full joined status and period before the unavailable count, with indented continuations within 80 columns. |
| 5 · Completion 288–292 | Repeat the unavailable-evidence summary header after the metric sections. | Passes | Fails | Choose the summary by the printed object. Its exact header appears once at line 1. |
| 6 · Completion 346 | Omit `First cash refusal:` and leave the bare explanation call. | Passes | Fails | The unique label starts the explanation call and the complete joined labelled entry compares exactly. The call still parses and evaluates. |
| 6 · Completion 346 | At 80 columns, break immediately after `First cash refusal: ledgr_run_explain(` and put `bt,` on its own indented line. | Passes | Fails | Compare the exact reconstructed labelled command, require indented continuations, and check each physical line against the width. The accepted layout exempts the indivisible quoted instrument argument when it exceeds the width. |
| 6 · Completion 346 | Append a second `First cash refusal:` label without a call. | Passes | Fails | The label and the call identify the same single entry. |
| 8 · Plan 93–94, 97 | Pad the fixed-basket continuation with 48 extra spaces at width 48. | Passes | Fails | The exact joined disclosure retains its indentation and each physical line fits the width. |
| 9 · Result reads 503–504 | At 80 columns, put `intraday` on its own line and place `DONE` and the full UTC period on the next. | Passes | Fails | The complete header occupies the first physical line and the cash count immediately follows. The independent closed-trade count remains exact. |
| 9 · Result reads 503–504 | Append a second complete intraday header. | Passes | Fails | The intraday header starts exactly once at line 1. |

Group 7's control swapped `INCOMPLETE | Performance: unavailable` and
`unavailable cash refusals (insufficient_cash)` in the focused persistence
print. The existing exact two-line vector rejected it before and after.

The pre-existing intraday width sweep accepted the status entry
`FAILED 2020-01-01 09:30:00 to 2020-01-01 12:30:00 UTC` at width 48,
with the original ID, wrapping and cash count. It accepted the control
before and after this correction. The sweep checks the timestamp suffix
and the number of cash count entries. It remains outside the nine
replacement groups.

The stopped-run overview prints `Valuation: STOPPED`. The roxygen source
now lists `STOPPED`, and the regenerated `print.ledgr_backtest.Rd` parsed.

All real-output controls passed before and after. The after-control runner
reported a trailing parse error after saving its complete results. A fresh
R process verified both saved control runs.

The six topics ran in 263.59 seconds in R 4.6.1 with debug enabled and a
UTF-8 locale. The topic run finished at 2026-12-30 14:22:32 CET. Across
80 cases there were zero failures, errors, warnings and skips.

| Topic | Passed |
| --- | ---: |
| Completion and valuation disclosure | 987 |
| Corporate actions and valuation | 190 |
| Persistence completion evidence | 183 |
| Plan and result disclosure | 119 |
| Result reads and explanations | 865 |
| Standard metrics | 90 |
| **Total** | **2,434** |

## Correction round 3

Each affected print is compared as one exact vector of physical lines,
including blank lines and continuations. The unchanged persistence
assertion already does this. The seven reported controls were reproduced
in the original tests before editing. The corrected assertions were
then run with their real fixture output and with the seven reported
controls and 27 additional substitutions. Each reported control passed
before and failed after. The additional substitutions were run against
the corrected assertions and all failed.

| Approved group | Exact print and console widths | Reported case before → after | Three additional cases rejected | Values supplied by the fixture |
| --- | --- | --- | --- | --- |
| 1 · Completion 193, 203–205 | Stopped summary at 80 | — | Merge run and compact window, duplicate requested window, rename achieved window | Fixed run ID and UTC bounds |
| 2 · Completion 207–208, 217–219 | Same stopped summary at 80 | — | Change count to four, move count below economic events, pad count | Fixed count, stop pulse and holding |
| 3 · Completion 222–229 | Stopped overview at 80 | Merged 87-column status and valued period passes → fails | Move completion route below count, relabel route, split route | Fixed run ID and valued period. The printed route is evaluated against the completion value |
| 4 · Completion 231–234, 248–249, 263–264 | Stopped and DONE overviews and frozen summary at 80. Long stopped summary at 48, 80 and 120 | Named-object completion call on DONE and indented duplicate full Run ID both pass → fail | Merge frozen warning and return, move DONE price basis below execution clock, rename restored ID | Frozen ID from `long_id`. The clipped and restored lines use the stopped run's `id` |
| 5 · Completion 288–292 | Unavailable overview and summary at 48, 80 and 120. Focused two-line print is width-independent | Duplicate overview header, cash count moved out of the summary lead and indented status line all pass → fail | Merge status and total return, relabel focused performance, pad overview status continuation | Fixed ID, persisted status and fixture UTC period. Typed missing values remain separate assertions |
| 6 · Completion 346 | All three prints for the six live and reopened cases at 80, plus the long-instrument witness at 48, 80 and 120 | — | Merge explanation timestamp and diagnostics route, duplicate positive count, change only the explanation timestamp's seconds | Run ID and independently expected count, first instrument and decision time. The long witness uses its existing run ID, quoted argument and UTC stamp |
| 7 · Persistence 107 | Existing exact, width-independent two-line focused print | — | Duplicate performance line, claim zero instead of unavailable, pad performance line | Fixed persisted status and unavailable count. Refusal and typed-missing assertions remain |
| 8 · Plan 93–94, 97 | Fixed-basket and membership overviews at 48, 80 and 120 | — | Remove fixed continuation indent, duplicate membership entry, change default horizon marker to declared | Run ID selected by the fixture and fixed universe, horizon and UTC bounds |
| 9 · Result reads 503–504 | Intraday overview at 48, 80 and 120 | Seven instead of zero cash refusals at 80 passes → fails | Change closed trades to two, pad split valued period, move calendar above economic events | Fixed fixture endpoints and independently checked closed-trade count |

The 80-column settings for the unavailable and intraday overviews now
live inside the 48, 80 and 120 sweeps because their header wrapping depends
on console width. The first-screen fixture retains its 80-column setting.
The live and reopened cash checks also set width 80 because their
physical overview, explanation call and completion table are compared at
that width. The long stopped summary matches the same 80-column lead at
all three console widths. No generated run ID, timestamp or temporary
path varies in the compared output.

The six topics ran serially in R 4.6.1 with debug enabled and a UTF-8
locale in 254.17 seconds. Across 80 cases there were zero failures,
errors, warnings and skips. The focused independent confirmation also
verified the seven before-and-after controls and the 27 additional controls.

| Topic | Passed |
| --- | ---: |
| Completion and valuation disclosure | 612 |
| Corporate actions and valuation | 190 |
| Persistence completion evidence | 183 |
| Plan and result disclosure | 97 |
| Result reads and explanations | 861 |
| Standard metrics | 90 |
| **Total** | **2,033** |
