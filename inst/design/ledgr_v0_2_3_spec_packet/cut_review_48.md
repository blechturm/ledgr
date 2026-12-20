# Cut 48 review, round 1

Role: record, independent ticket-cut review under `inst/design/rfc_cycle.md:268-324`.
Status: accepted, 2026-12-20 (round 1 review framing).
Authority: the maintainer accepted the Codex-drafted framing and requested
all six corrections. See [Cut 48](tickets.yml) for revision 2 and its
separate focused verdict. This record grants no implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Verdict: CHANGES_REQUIRED

## Brief supplied to the reviewer

Mode: Independent ticket-cut review, Type 1 then Type 2. Brief drafted by Codex for the maintainer, who explicitly requested a fresh Claude CLI reviewer for this cut.
Review ledgr v0.3.0 Cut 48 revision 1 on release/v0.3.0 over fb7b36fc5914e3eef16976aa0cff5700cce9785c. Uncommitted inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (blob 6bd4f3fb, lines 9842-9965, 10914-10927, 20934-21007) and its sibling README.md (454b4c25).
Type 1: Are the inputs right, how do you know independently, and does every accepted requirement have an owner? Apply the NEEDS_TYPE_2 stop rule for design concerns.
Type 2: Are the grouping, scope, evidence and review points sensible?
Read AGENTS.md, inst/design/rfc_cycle.md (review rules), roadmap, macro plan and contracts where relevant. Check the draft directly against source and tests. Ignore unrelated untracked work.
Read-only inspection only. No shell, edits, implementation, delegation, commit or push. Use absolute paths based on C:/Users/maxth/Documents/GitHub/ledgr.
Return the review as Markdown in your final answer, with a single verdict, numbered actionable findings if any, file:line evidence and verification limits. Do not write a file.

## Independent review

The inputs are right and every accepted requirement has an owner. One counting edge needs settling in the cut text before implementation (rule 11, `macro_plan.md:218-222`). None of the findings is a design concern, so there is no `NEEDS_TYPE_2`: the decisions already give a definite answer in each case, but some cases are not named, witnessed or documented.

## Type 1: inputs and owners

**Which requirement goes to which ticket**
- Roadmap affordability (`ledgr_roadmap.md:187-196`): showing refusals in print, summary and completion goes to LDG-3360. Diagnostics after reopen are covered by `tickets.yml:20956-20957`. C12a is deferred at `tickets.yml:9862`.
- Roadmap run-list footer (`ledgr_roadmap.md:229-230`): LDG-3361.
- Macro WS10 C12b/M8a (`macro_plan.md:751-759`): all owned. "Distinguish from a strategy that requested nothing" is covered by the hold case (count 0). "From an incomplete run" is covered by the stopped case (count 2). Unchanged fills, cash, equity, status and explanations are acceptance 3 of LDG-3360.
- Stage B's terminal release check (`macro_plan.md:291`) has no ticket in this cut. `remaining_stage_b` (`tickets.yml:9948-9959`) records it with a reproduction. That is acceptable for uncut work.

**What I confirmed against source**
- **14 completion fields.** There are 11 base fields (`R/availability-results.R:51-66`) plus 3 exposure fields (`:166-177`).
- **Every full run writes completion, including bar-native runs.** See `R/fold-loop.R:897-902` and `R/output-handler.R:117-120`. So expected counts on fixed-basket probes (1) and (2) are coherent.
- **The decoder supports the filters the count needs** (`R/diagnostic-decoder.R:679-712`). Clean holds are skipped when those filters exclude them (`:696-698`). Coverage validation runs before any read (`:684-687`).
- **Cash refusals are execution no-fill rows** with `reason_code = rj$primary` (`R/fold-loop.R:1006-1007`).
- **The run-list footer is unconditional.** The line is at `R/run-store.R:950`, and its flag in the `FALSE` block at `:954` keeps it in projections (`:595`). That matches probe (5).
- **The probe counts add up.**
  - (1): 4 × 100 > 50.
  - (2): 5 × 10 + 1 = 51. The final bar's no-fill is a different reason code.
  - (3): 2 decisions × 2 refusals = 4. With targets of 4, AAA takes 40 and BBB is refused twice.
  - (4): the s2 decision executes at the s3 open, which is the stop session.
  - The expected counts 1, 1, 0, 4, 2, 2 match.

## Findings

1. **The count rule ignores a cash refusal that sits behind an execution-view block.** In the affordability scan, a candidate that is both blocked and unaffordable is still marked insufficient (`R/fold-plan.R:89-94`, where `else if (!affordable)` runs for blocked rows too).
   - Its reasons are ordered view code first, then `insufficient_cash` (`R/fold-plan.R:184-186`). So the stored `reason_code` is, for example, `trading_halted`, while `reasons` also contains `insufficient_cash`.
   - This can happen when status changes between the decision close and the next open.
   - Decision (1) counts by `reason_code` only (`tickets.yml:9905-9907`). That excludes these rows, which is defensible because the halt blocked the fill regardless of cash. But nothing in the cut says so. The exclusions list (`tickets.yml:20957`) doesn't name the case, and the help text the cut sends users to won't explain it.
   - A user who filters diagnostics by `reasons` would get a different number from the displayed count.
   - **Required:** state "primary reason only; a cash shortfall listed after a view restriction is not counted" in decision (1). Add a witness, either a planner-level case like `test-affordability-and-reason-codes.R:19-34` or a run-level one. Say it in the completion help. If the maintainer wants these rows counted, that is a different public semantic and must be decided before acceptance.

2. **The footer rule doesn't name a FAILED run that kept INCOMPLETE evidence.**
   - A FAILED run whose completion evidence was committed can carry an `INCOMPLETE` completion status (`contracts.md:1914-1918`, `:1996-1997`). It can also have equity rows, so it shows prefix metrics in the list (`R/run-store.R:207-224`).
   - Decision (3) keys on `status` (`tickets.yml:9915-9918`), and acceptance makes "failed-only" absent (`tickets.yml:20995-20996`). Under that rule the footer disappears for such a row.
   - Using `status` is consistent with `ledgr_roadmap.md:229-230` and `vignettes/experiment-store.qmd:148-149`. But the contract wording "an INCOMPLETE row's metrics" (`contracts.md:1999-2000`) is ambiguous.
   - **Required:** name this case and its expected answer in decision (3) and the LDG-3361 acceptance. Absent with a stated reason is fine; `complete_performance` stays visible.

3. **The list of shared completion consumers is incomplete.** The LDG-3360 scope guards `R/run-store.R:1013-1014,1047`. Two more callers go through `ledgr_run_completion_info`:
   - `ledgr_compute_metrics` uses it via `ledgr_backtest_completion_info` (`R/backtest-results.R:439`).
   - The run list projects it via `ledgr_run_completion_info_many` (`R/run-store.R:890-914`).

   If the count goes into `ledgr_run_completion_info` (`R/availability-results.R:68-96`), it would leak into run info, contradicting acceptance 3. It would also add a diagnostic decode to every metrics call. **Required:** cite both callers in the scope.

4. **The experiment-store vignette prose is already wrong.** `vignettes/experiment-store.qmd:146-149` says `complete_performance` and `achieved_end_utc` are `NA`. The rendered output shows `TRUE` and dates (`vignettes/experiment-store.md:109-127`). LDG-3361 already owns this file (`tickets.yml:21005-21006`). **Required:** name this paragraph so the rewrite corrects both claims, not only the footer sentence.

## Type 2: grouping, scope, evidence and review points

- **Grouping:** two independent workstreams with one ticket each is right. Neither uses the other's output, they share only documentation, and final checks run once (`tickets.yml:9929-9933`). Keeping the terminal release repair and H10 out of the cut is sound. They need different evidence (frozen economic checks), and bundling them would mix release-harness repair with read-only reader changes.
- **Review points:** a Type 1 close for each workstream fits. Neither ticket chooses architecture, an oracle or an evidence boundary. The public representation of the count is settled by this cut review together with findings 1 and 5.
- **Evidence:** detection on the base, then a pass on the installed candidate; live and reopened comparisons; the seven-shapes walk; descriptive timing with no threshold (rule 16). This is proportionate.

5. **(Recommendation) The count's type doesn't match its siblings.** Decision (1) makes the count a whole-number double with `NA_real_` (`tickets.yml:9902-9903`). Sibling counts are integers: sizing (`R/sizing-evidence.R:170-173`) and corporate-action refusal counts (`R/corporate-action-results.R:538,572`). Diagnostic sequence numbers are SQL `INTEGER`, so there is no range reason to use a double. Prefer an integer with `NA_integer_`, or record why it is a double.

6. **(Nit) The cut name says "warn".** "warn only for incomplete runs" (`tickets.yml:9843`) conflicts with "No new warning condition" (`:9914`), and the change is to a print footer. The LDG-3361 title says "footer"; use that wording in the cut name too.

## Verification limits

- I only read files; nothing was run. Not checked by execution:
  - the probe results;
  - the 885 expectations;
  - the 0.44 s and 0.56 s base timings;
  - the `WS13` failure at `terminal-straight`.

  The probe counts were checked by arithmetic against the code paths only.
- I did not check the blob hashes (`6bd4f3fb`, `454b4c25`); I reviewed the working-tree content at the given line ranges.
- Finding 1's case comes from reading the code and the existing planner tests. I did not produce a stored diagnostic row with a view code first and `insufficient_cash` second.
- I read `rfc_cycle.md` only at the review sections (`:238-372`) and `contracts.md` only at the cited groups. I did not run the governance report.

## Recorder's checks after review

These checks by Codex preceded the revision 2 corrections and are
separate from Claude's verdict. The maintainer requested Claude CLI in place
of the usual Codex cut reviewer. The first launch failed at DNS before
a review ran. One fresh session returned a verdict. The working-tree
blobs matched the brief before and after that session.

- **F1 reproduced on the unchanged package.** Windows R 4.6.1, installed
  ledgr 0.3.0 from fb7752d1, package code unchanged at fb7b36fc, debug on.
  Source `tests/testthat/helper-data.R` and use `availability_snapshot`
  with AAA prices `c(10, 100)` and one venue's trading status active on
  2020-01-01, halted from 2020-01-02 at 00:00 UTC. Set knowledge times to
  2019-12-31 and 2020-01-02 at 00:00 UTC respectively. Open with 50 cash,
  zero costs and `ledgr_valuation_stale(0, exhausted = "refuse")`.
  Request four AAA at the first close and hold at the second. The one
  execution no-fill had primary `trading_halted` and reasons
  `trading_halted|insufficient_cash`. The full diagnostics were identical
  after `ledgr_run_open()`. Counting the primary cash code yields zero.
- **F2 has an existing fixture.** See
  `tests/testthat/test-persistence-run-discovery.R:70-99` for a failed
  run with retained incomplete evidence.
- **F3 call graph clarification.** Metrics reach the single-run helper.
  The list uses a separate bulk reader at `R/availability-results.R:97-135`
  that shares the empty and from-rows constructors with the single-run
  reader. It does not call `ledgr_run_completion_info()` for each run.
  The two surfaces have different exposure to changes in shared helpers.
