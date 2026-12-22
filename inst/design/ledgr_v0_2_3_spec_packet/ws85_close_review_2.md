# Workstream 85 close review, round 2

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: full independent Type 1 workstream close. Codex drafted this brief at the maintainer's request under delegation. The framing is provisional.
Can WS85 close on the revised contract? Independently verify the implementation, evidence and inputs. Identify defects with executable counterexamples where possible. If a design problem emerges return NEEDS_TYPE_2 and stop. No activation or later workstream review.
Use the current tracked release/v0.3.0 repository at 1fb32d2f only. Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md (reviews, briefs), inst/design/ledgr_v0_2_3_spec_packet/tickets.yml Cut 52 revision 4 (around 10966-11382), WS85 (12831) and all of LDG-3373 through 3375 (23904-24170), macro_plan.md rule 17 as amended, ws85_close_review.md and cut_review_52_rereview_3.md in the same packet, inst/design/rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md and retained rules of rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md. Check relevant contracts. Read full R/strategy-{scope,definition,bindings}.R, actual referenced code, tests, dev/bench/v0_2_3_cut52_helpers/README.md and evidence and probes. Check the frozen timings, independent economics, stored-path sentinel, workload coverage and costs. Apply slowdown_review independently to clean and planted controls and give both decisions and reasons. Reassess coverage, seven optimization shapes and amended rule 17. Distinguish obligations due at this close from those due at activation, including maintainer disposition of the corpus.
Use only repository file reads and searches. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo. Return concise Markdown with overall verdict, findings numbered with severity, file:line evidence, consequences, corrections and verification limits. No pass by assumption. Say what you could not verify.

## Independent response

# WS85 close review (Type 1, revision 4)

**Verdict: CHANGES_REQUIRED.** No design problem found, so no `NEEDS_TYPE_2`. WS85 cannot close yet: the internal analyser refuses ordinary code that the bound rules do not refuse (findings 1 and 2). The freeze, economics, sentinel, workload admission and cost evidence hold as far as reading can establish.

I ran nothing. Every witness below is a hand trace of the code, not an execution.

## Findings

**1. [Medium] Function slots refuse more than the accepted rule.**
- The accepted rule refuses character `FUN` arguments only (helper synthesis Section 8 item 3, `:487`; reproducibility default 5).
- `R/strategy-scope.R:250-258` marks a slot as dynamic unless it is a symbol, `pkg::name` or a function literal. An omitted slot comes back `NULL` from `R/strategy-preflight.R:455-462` and lands in the same branch.
- Witnesses, both Tier 3 with "dynamic lookup in outer / vapply":
  ```r
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  prepare(function(ctx, params) outer(1:2, 1:2)[1, 1])$preflight$reason
  prepare(function(ctx, params) vapply(ctx$universe, ctx$close, numeric(1)))$preflight$reason
  ```
- Neither performs a name lookup. `tapply(x, g)` refuses the same way. A local alias (`agg <- mean; sapply(x, agg)`) also refuses, while `agg(x)` is admitted.
- Consequence: LDG-3374 item 5 (keep legitimate calls) is not met. The corpus has no such case, so the refusal was never classified.
- Correction: treat only literal strings, and locals visibly assigned one, as dynamic; visit other slot expressions as ordinary code. Add both witnesses.

**2. [Medium] Definite assignments inside a condition or braced argument are read as uncertain.**
- Arguments and `if` conditions are visited with `certain = FALSE` (`R/strategy-scope.R:193-195`, `:223`, `:260-268`). A later read then hits `:25` and refuses.
- Witnesses, both Tier 3 with "Uncertain local binding. Rename or qualify …":
  ```r
  prepare(function(ctx, params) {
    b <- tryCatch({ fit <- stats::lm(y ~ x, data = params); stats::coef(fit)[[2L]] },
                  error = function(e) 0)
    c(AAA = b) })$preflight$reason
  prepare(function(ctx, params) {
    x <- ctx$hold(); if (length(i <- which(x > 0)) > 0) x[i] <- 0; x })$preflight$reason
  ```
- The second is an unconditional assignment before first use, which S2.2 `:115` admits. The first is sequential within one block.
- Consequence: the `tryCatch` around a model fit is the usage SR5 was written to admit. The remedy text is wrong, because renaming does not help. The corpus has no instance.
- Correction: treat conditions as certain, and a braced argument like `branch()` (certain inside, uncertain after). Otherwise record it as a documented limit with a correct remedy for maintainer disposition.

**3. [Low] A locally rebound `~` still gets the model-data exemption.**
- `R/strategy-scope.R:268` sets the formula flag on the name alone. `quote` and `bquote` get a base check at `:179-180`; `~` does not.
- Witness: Tier 1 with note "Model-data names not inspected: pi".
  ```r
  s <- local({ pi <- 9; function(ctx, params) { `~` <- function(a, b) b; c(AAA = 0 ~ pi) } })
  s(NULL, NULL)              # 9
  prepare(s)$fn(NULL, NULL)  # base pi
  ```
- Consequence: a user-data conflict (SR3 item 4) goes unrefused. The built closure stays closed.
- Correction: apply the same base check to `~`.

**4. [Low–Medium] The profile evidence is coarser than recorded.**
- The effective Rprof interval is about 15.6 ms, not 10 ms: 1832 samples over 28.485 s (`README.md:221`), and 39 samples over 0.6205 s (`admission-85-r4.csv:8`).
- Raw profiles are not retained. Only two grep counts per process survive (`plant.R:40-42`).
- The trace counts one known name (`plant.R:29`).
- `plant.R` sets no host controls, and its two clean runs differ by 6.7%.
- Consequence: at activation, a sub-1% cost inside an existing function is invisible to samples. Only invocation counters resolve it.
- Correction: record samples per second, keep per-function tables for both arms, and count the product functions on the path (as `counts.R` does).

**5. [Low] The corpus delta is a lower bound.**
- `corpus.R:30-46` evaluates each literal in a synthetic global scope. A live capture whose name resolves there (for example a test-local `q` or `data`) reads as admitted.
- `classify.R:10-14` can only emit "hazard" or "documented limit". A defect stops the script instead of being classified.
- The before and after tables are not committed, so the 588, 639 and 703 tier counts are not checkable.
- Not blocking here; it bears on the disposition due before activation.

**6. [Low] One test compares infinite-recursion messages.**
- `tests/testthat/test-strategy-reproducibility.R:677` recurses without end, and `:692-696` compares the two messages.
- A C-stack overflow message carries a usage number that can differ between the two calls. Evidence is Windows only.
- Correction: replace with a finite witness.

**7. [Info] Residual reads for maintainer disposition under SR6's closed list.**
- `baseenv()$getOption("ledgr.qty")` and `baseenv()[[".Options"]]` trace to Tier 1 and read the option in the built closure (`R/strategy-scope.R:262-266` checks only two member names).
- A `getOption` symbol in a formula value position, passed to a local head (`~ pick(getOption)`), is treated as model data (`:145-146`).
- `rm()` or `delayedAssign()` on a local the analyser holds certain is not seen.
- These are outside the six spellings, not defects against SR6 as bound.

## slowdown_review, applied independently

| Control | Decision | Reason |
| --- | --- | --- |
| Clean | **Not blocked**, no speed claim | Same build and script, 11,400 preflights per process. Traced entries 0 and 0, plant samples 0 and 0, preflight samples track wall time at the same rate. No added work. The 6.7% spread between identical runs is unresolved noise. |
| Planted | **BLOCKED** | Raw ratio 1.003863 is above 1.000 and inside the 1.007007 bound. Work is matched. The counter shows 20 extra entries per 100 calls (2,280 per run) with no removal on that path. Samples corroborate weakly (1 and 4, against about 5.5 expected). Unexplained added work blocks despite the passing ratio. |

- I recomputed both ratios from `README.md:219-226`; they match.
- The block rests on the counter. The wall ratio carries no weight either way: one planted run was faster than a clean one.

## What I verified by reading

- **Freeze.** The archived protocol copy in the calibration record matches the current `workloads.R`, `protocol.md` and `matrix.csv`. The session shows base equal to candidate at `19c05266`, no overlay, affinity 65535. `limits.csv` has 75 rows, rising with k and capped at 1.02.
- **Economics.** The expectations in `economics.R:36-59` are independent arithmetic; I recomputed them. In `economics.txt`, plain, signal2 and promotion share one hash, as do sweep1 and sweep2.
- **Sentinel.** `inert.R:10-22` puts the marker in the stored function. It fires on the run and on the recovered call, and stays absent after inspection and trust. This meets F2 if it ran on both arms as claimed.
- **Workloads.** I traced plain, signal inner, both references and `r_floor_transition` through the analyser. All are Tier 1 with providers 0, 0, 0, 4 and 1, matching `README.md:210`.
- **Costs.** The medians, the 0.751 maximum pair ratio and the sample totals in `README.md:307-322` reconcile with `admission-85-r4.csv`.
- **Corpus.** 48 rows: 47 hazards and one limit, with eight `getOption`. Four spot-checked rows are real observer environments.
- **Rules.** The round 1 witnesses (Recall, dispatch, error-handler trap) refuse by trace. The SR5 and SR6 test cases trace as written.
- **Seven shapes and rule 17.** I agree with the README walk, with one note: shape 7 appears in form (`f$calls <- c(f$calls, name)` on environment frames), bounded by definition size. No other R file references the new functions, so nothing reaches a pulse or fill path.

## Due now and due later

| Due at this close | Due at activation (86 onwards) |
| --- | --- |
| Corrections 1–3 with witnesses | Maintainer disposition of the 48 refusals, before the LDG-3377 fixture conversion. None is recorded |
| Replace the test in finding 6 | Matched call counts and per-call offsets on both arms for every path |
| | M1 windows, with slowdown_review on each ratio above 1.000 and the retention in finding 4 |
| | Trusted-read locale checks, S12 rechecks, signal-wrapper kind, live-enclosure refusals |
| | The re-admission cost on trusted recovery (1269 against 1096 microseconds, `README.md:326-330`) |

## Verification limits

- **No execution.** The 956 expectations, the probe passes and the Windows and WSL locale results are the authors' claims.
- **No Git access.** I could not check the pins, the order of freeze and product commits, the "diff empty" claim or any SHA-256.
- **Not read.**
  - The private H1 strategy.
  - All but two rows of `raw.csv`.
  - The 16 historical cases in `response_review_probe.R`.
  - Helper synthesis S6–S11 and S13–S17.
  - Contract groups other than reproducibility.
  - The archived `thresholds.csv` and harness copies.
- **Not confirmed.** Whether `utils::removeSource()` clears source references on a nested function literal used as a formal default. The test at `tests/testthat/test-strategy-provenance.R:226-237` covers a body-nested literal only.

## Author verification and routing

Correction 1 at 2e8e2df5. Round 1 was escalated before corrections and
the accepted reproducibility RFC settled its design question.

1. Reproduced all four refusals on 5a8ebeb7. With the correction,
   outer, vapply, tapply and the mean alias returned 1, 1/2, 1/2/3 and
   1/2 directly and built. Retain refusals for visible non-functions
   under the cut, including numeric locals. Omitted slots carry no
   expression. Check ordinary expressions in the usual walk.
2. Reproduced both refusals. The model now returns 1 and the holding
   example 0/0 on both sides. A block establishes its own sequential
   bindings. Do not export them from an unforced promise. Propagate
   certainty through a condition and common strict primitives. Unknown
   evaluation and short-circuit operands do not establish later bindings.
   Three negative controls retain those refusals.
3. Reproduced 9 versus base pi. With the correction the shadowed call
   refuses captured pi. Genuine formulas keep the separate pi control.
4. Retained the original plant decision. Requested 10 ms does not mean
   achieved 100 Hz. Added per-function samples and untimed product
   counters to the repeated before/after study. See the benchmark README.
   Carry the same retention and rate check to activation. No M1 result.
5. The literal inventory cannot infer live enclosures. Added compact
   paired tier records for all four inventories. Unexpected classifications
   still stop the checker and require investigation, never an automatic
   hazard label. Live tests separately exercise actual captures.
6. Reproduced expressionStackOverflowError. Keep the historical literal
   for the required admission check only. Run a terminating alias control
   and compare errors on the other five finite fixtures.
7. Confirmed the two baseenv member reads in the installed build. SR6
   explicitly limits spellings. No expansion without maintainer disposition.
   Model values and arbitrary frame changes remain outside the guarantee.
   A function literal in a default also prepared and returned 3 on both
   sides in a separate check. This does not certify every source attribute.
