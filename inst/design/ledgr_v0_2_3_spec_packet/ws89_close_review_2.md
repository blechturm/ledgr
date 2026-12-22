# Workstream 89 close review, round 2

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 focused independent close re-review of Cut 52 WS89, LDG-3382/3383 at d7b070d4. Codex drafted the brief under the maintainer's delegation. Review framing provisional.
Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/ws89_close_review_1.md with the initial brief, response and routing. Verify independently that all five findings are addressed and check for regressions in the corrections. No product files changed after the initial review of e2ef7c3b. Inspect tests/testthat/test-strategy-composition.R, dev/bench/v0_2_3_cut52_helpers/expressions.R and its README.md WS89 and correction 1, plus the same packet's tickets.yml (LDG-3382/3383 and Cut 52 measurement amendment). Consult relevant implementation, SR7 and S11 as needed. Completion status and review result will be entered after green, by design. Formal timing and H1 are WS90. No hostile R or sandbox scope.
Author verified full installed product e2ef7c3b 10770 expectations green, repeated on the only changed test topic 81 expectations green, reran cost table, both inventories and expressions after the corrections, and verified Git scope, YAML and package check. Independently check whether the evidence is credible. Read-only repo files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo. Return PASS, REVISE or NEEDS_TYPE_2. Give concise disposition of each prior finding, any remaining issue with severity, file:line and consequence, and verification limits.

## Independent response

**Disposition: PASS**, with two Low items to settle when the completion record is entered. Nothing was executed; this is a read-only review of the working tree, taken to be d7b070d4. I found no product concern and no design concern.

## Prior findings

1. **Store round trip and malformed evidence (was Medium): addressed, one Low residual (R1).** `test-strategy-composition.R:194-208` runs a composed experiment, inspects kind and capture method with no function, recovers with trust, calls it and re-admits alone with the stored digest. Deleting the composed branch at `R/strategy-identity.R:199-202` would change the kind and fail line 208. The capture-method control at lines 220-221 isolates the pairing check at `R/strategy-identity.R:173-174`.
2. **Source-reference witness (was Medium): addressed.** `test-strategy-composition.R:134-151` uses a braced helper with a function-literal default and a nested function, re-sourced unchanged and then shifted with an inner comment. `ledgr_strategy_same_definition` compares with `ignore.srcref = FALSE`, so the case fails if either `removeSource()` at `R/strategy-composition.R:19,38` is dropped. A pass also implies references inside formal defaults are stripped, which closes the open risk on your run. Lines 152-163 show the same-text wrapper limit (99 visible, 2 composed).
3. **Acceptance record (was Low): addressed, one Low residual (R2).** The README records the commit, command and results; both tickets carry evidence, and the locale finding is in LDG-3383.
4. **Seven shapes (was Low): addressed.** `README.md:1116-1133` matches the seven names in `optimization_coding_style.qmd:96-134` word for word, and rule 17 has its own paragraph at `README.md:1135-1138`.
5. **Refusal witnesses (was Low): addressed.**
   - The partial name refuses through `ledgr_refuse_dots` as `ledgr_invalid_args`.
   - Every reason string at `test-strategy-composition.R:105-106` and `expressions.R:52-53` exists in the product and is reached by the path I traced, including `where = <env>` through the private-context check.
   - `captured <- 17` now gives a bound-data refusal.
   - The listed S3 method is reported unused with nothing reachable.

## Remaining issues

**R1. Low. The wrong-shape control does not isolate the shape check.**
- Where: `test-strategy-composition.R:211`.
- The hand-written text `"function(ctx, params) c(AAA = 3)"` is not the stored deparse form; stored text reads `function (ctx, ...` (`test-strategy-provenance.R:426`).
- Today the refusal does come from `ledgr_composed_names` at `R/strategy-composition.R:167`. With that check removed, the exact-text comparison at `R/strategy-identity.R:208` would refuse the same input with the same class.
- Consequence: the S11 shape refusal still has no witness that fails when it is removed.
- Correction: use the canonical stored text of an ordinary function, so only kind and shape disagree, and rerun the topic. If that input does not refuse, report it as a product defect.

**R2. Low. Six controls have no run on the closing product, and the ticket attributes one of them to it.**
- Where: `README.md:1164-1166` says counts, debug comparison, versions, economics, locale and Cut 51 recovery ran on a preliminary build before scope deduplication and the root-default diagnostic. That build has no commit.
- `tickets.yml:24808-24812` lists `helper-locale.R` under "Same environment", which reads as installed e2ef7c3b. Line 24814 cites `counts.R` without naming the build.
- `helper-locale.R:5-6` passes a helper list, so it goes through `ledgr_helper_declarations`, which the deduplication changed. `counts.R`, `economics.R` and `versions.R` pass no helpers, so the transfer argument is plausible for them, but I cannot verify the difference between the two builds.
- Consequence: the call-count and frozen-economics controls kept by the measurement amendment (`tickets.yml:11246-11247`) are not evidenced on e2ef7c3b, and the sole ticket authority overstates one result.
- Correction: rerun the six on installed e2ef7c3b and record them, or name the preliminary build in the ticket and let the maintainer accept the transfer. I do not attest those results for e2ef7c3b.

Neither item needs another review round unless a rerun differs.

## Observations

- **Counts are consistent.** I counted 81 expectations in the topic file and 78 topic files on disk. 10,708 at WS88 plus 62 gives 10,770, and 10,764 plus six gives the same figure.
- **Test rules.** The new cases follow `tests/README.md`: internal producers build inputs only, expectations are values and refusal classes, and resources close on exit. Line 213 repeats the product's text-hash rule to forge evidence; that is setup, not an assertion.
- **Ticket evidence shape.** LDG-3382 has two evidence entries for three acceptance items. Coverage is complete, but `tickets.yml:11407-11408` asks for one per item.
- **Untested direction.** The reverse pairing (kind `function` with capture `composed_helpers`) has no case; it goes through the same condition.

## Verification limits

- No shell and no Git: I could not confirm that no product file changed after e2ef7c3b, nor the commit scope or YAML validity.
- Suite, topic, probe, corpus, cost and package-check results are yours. I checked only that the scripts and tests assert what the records claim.
- The behaviour of `utils::removeSource()` on formal defaults rests on your 81-expectation run; the test is built so that a pass implies it.
- The cost tables are plausible but unverifiable by reading. Timing and H1 belong to WS90 and were not reviewed.

## Author verification and routing

R1 accepted. Use the ordinary admission's own canonical source and
record, changing only kind and recomputing identity. Verify both wrong
capture pairings and positive ordinary recovery. All 83 composition
expectations passed. A disposable process also ran the same evidence
through a local copy of ledgr_strategy_recover with only
ledgr_composed_names replaced by function(expr) character(). The real
producer refused and the altered one returned AAA = 3. This isolates
the shape check independently of the exact-text check.

R2 accepted. All six controls ran again against the installed e2ef7c3b
product and agreed. Recorded the results in the WS89 close evidence,
including the final 789-input corpus after the new positive control.
Split the LDG-3382 evidence by acceptance item. No changed product or
differing rerun. The review requires no further round.
